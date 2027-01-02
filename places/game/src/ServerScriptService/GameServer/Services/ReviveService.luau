--!nonstrict
-- THE DEATH SCREEN, server half (Nov 22 e - Nov 26, Ryan). Client half: GameClient.Controllers.ReviveOfferController +
-- StarterGui.ReviveOffer.
-- When you DIE (downed and nobody reached you in SurvivalConfig.DownedSeconds, or hit again after your revive):
--   * the EXTRA LIFE (FOREVER) gamepass (TokenConfig.LifePassId), unused this run: you are stood straight back up -
--     no screen, nothing to press (Nov 25 g / Nov 26)
--   * otherwise the screen: an Extra Life Token (TokenConfig 'Life') - used from the screen, or bought there first
--     (Developer Product, delivered by TokenService through CoinService). Once per run.
--   * while a crew mate is still standing the screen has no clock (the run goes on; you can spectate and come back to
--     it). With nobody standing you get SurvivalConfig.ReviveOfferSeconds, and the run waits for you that long.
-- You come back where you fell - or at the area's CHECKPOINT if it has one (a floor model's ReviveCheckpoint CFrame,
-- e.g. Floor 4's core room once the final chase has started) - with a few seconds' protection.
-- Network.ReviveOffer (RemoteFunction):
--   Invoke('Revive') -> ok, reason ('NeedPurchase': nothing to pay with; 'NotForSaleHere': the same, on a floor that sells
--     none, player attribute EHNoPurchase)
--   Invoke('Revive','Free') -> the one free revive of this account (Services.FreeRevive, attribute EHFreeRevive)
--   Invoke('Leave', playAgain) -> true: out of the run, back to the lobby (playAgain: straight into a new lift)
--   Invoke('Decline') -> true (kept for old clients)
local Players = game:GetService('Players')
local MarketplaceService = game:GetService('MarketplaceService')
local Shared = game.ReplicatedStorage.Game.Shared
local Scope = require(Shared.Utilities.CleanupScope)
local SurvivalConfig = require(Shared.Config.SurvivalConfig)
local TokenConfig = require(Shared.Config.TokenConfig)
-- (Dec 4 c) where you stand back up is decided by Floors.ReviveSpot (modular: any floor, checkpoints, waits for Marty)
-- (R111) one free revive per account, ever
local Free = require(script.Parent.FreeRevive)
local ReviveSpot = require(game.ServerScriptService.GameServer.Floors.ReviveSpot)
local Level4 = require(Shared.Config.Level4)
-- (R64, both owners) Floor 4 sells no way back until its chase has passed its test (Config.Level4.PaidReviveHere). A
-- token, life or gamepass the player already owns still works there: only the offer to buy one is gone.
local function soldHere()
	local floor = ReviveSpot.Floor()
	return not (floor and floor:GetAttribute('EncounterId') == 'Level4' and Level4.PaidReviveHere ~= true)
end
-- the client's side of soldHere: no price and no button (EHNoPurchase) for someone who lies dead on such a floor
local function markSale(p)
	local want = if p:GetAttribute('EHDeadAt') ~= nil and not soldHere() then true else nil
	if p:GetAttribute('EHNoPurchase') ~= want then
		p:SetAttribute('EHNoPurchase', want)
	end
end
local TRAVEL = { Transit = true, PreparingFloor = true } -- (R54) nobody can be stood up in these phases
local TRAVEL_WAIT = 90 -- longest a paid revive waits for the next floor before it is given back
local Service = {}
Service.__index = Service

function Service.new()
	return setmetatable({
		Name = 'ReviveService',
		Dependencies = { 'SurvivalService', 'TokenService', 'GameRunService', 'SessionService' },
		_declined = {},
		_passUsed = {},
		_tokenUsed = {},
		_heldToken = {}, -- (R49) [player] = true while a spent Life token waits for its revive
		_moving = 0, -- (R57) token payments and refunds still being saved: a closing server waits for them
		_closing = false,
		_owns = {},
		_busy = {},
		_leaving = {},
		_autoFailed = {},
		_spot = {}, -- (Dec 4 c) [player] = CFrame where this death happened (Marty's grab spot wins)
	}, Service)
end
function Service:Init(deps)
	self._survival = deps.SurvivalService
	self._tokens = deps.TokenService
	self._runs = deps.GameRunService
	self._sessions = deps.SessionService
	self._scope = Scope.new()
	local network = game.ReplicatedStorage.Game.Network
	local remote = network:FindFirstChild('ReviveOffer')
	if not remote then
		remote = Instance.new('RemoteFunction')
		remote.Name = 'ReviveOffer'
		remote.Parent = network
	end
	self._remote = remote
end
local function now()
	return workspace:GetServerTimeNow()
end
function Service:_RunId()
	local s = self._runs:GetSnapshot()
	return s and s.runId
end
function Service:_Others(p)
	for _, o in Players:GetPlayers() do
		if
			o ~= p
			and o:GetAttribute('EHRunId') == p:GetAttribute('EHRunId')
			and self._survival:GetLifeState(o.UserId) == 'Alive'
		then
			return true
		end
	end
	return false
end
-- is this player's revive screen still open?
function Service:_Open(p)
	local at = p:GetAttribute('EHDeadAt')
	if type(at) ~= 'number' or self._declined[p] == at then
		return false
	end
	if self._survival:GetLifeState(p.UserId) ~= 'Dead' then
		return false
	end
	if self:_Others(p) then
		return true
	end
	return now() - at < SurvivalConfig.ReviveOfferSeconds
end
function Service:_OwnsPass(p)
	local id = TokenConfig.LifePassId or 0
	if id <= 0 then
		return false
	end
	if game:GetService('RunService'):IsStudio() and workspace:GetAttribute('BWDebugOwnLifePass') == true then
		self._owns[p] = true
		return true
	end -- (Studio test only)
	if self._owns[p] ~= nil then
		return self._owns[p]
	end
	local ok, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(p.UserId, id)
	end)
	if ok then
		self._owns[p] = owns == true
	end
	return ok and owns == true
end
function Service:_PublishPass(p)
	local run = self:_RunId()
	p:SetAttribute('EHLifePassOwned', self._owns[p] == true)
	-- (an auto revive that gave up also shows the screen, without spending the pass: it can still be chosen there)
	p:SetAttribute('EHLifePassUsed', run ~= nil and (self._passUsed[p] == run or self._autoFailed[p] == run))
	p:SetAttribute('EHLifeTokenUsed', run ~= nil and self._tokenUsed[p] == run)
end
-- where you stand back up: the area's checkpoint if it has one, else where you fell
function Service:_Frame(p)
	local rt = workspace:FindFirstChild('Runtime')
	local env = rt and rt:FindFirstChild('DescentEnvironment')
	if env then
		for _, m in env:GetChildren() do
			local cp = m:GetAttribute('ReviveCheckpoint')
			if typeof(cp) == 'CFrame' then
				return cp
			end
		end
	end
	local r = p.Character and p.Character:FindFirstChild('HumanoidRootPart')
	-- (R110) exactly standing on the floor under you: it used to be a foot and a half up, and you dropped
	local h = p.Character and p.Character:FindFirstChildOfClass('Humanoid')
	local lift = .1
	if r and h then
		local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude rp.RespectCanCollide = true
		local ex = {} for _, o in Players:GetPlayers() do if o.Character then table.insert(ex, o.Character) end end
		rp.FilterDescendantsInstances = ex
		local hit = workspace:Raycast(r.Position + Vector3.new(0, 1, 0), Vector3.new(0, -9, 0), rp)
		if hit then lift = hit.Position.Y + h.HipHeight + r.Size.Y / 2 + .05 - r.Position.Y end
	end
	return r
			and CFrame.new(r.Position + Vector3.new(0, lift, 0)) * CFrame.Angles(
				0,
				select(2, r.CFrame:ToEulerAnglesYXZ()),
				0
			)
		or nil
end
-- (R57) give a Life token back in the background; BindToClose waits until it is saved
function Service:_Refund(p, kind)
	self._moving += 1
	task.spawn(function()
		if kind == 'Free' then
			pcall(Free.GiveBack, p)
		else
			pcall(self._tokens.Refund, self._tokens, p, 'Life')
		end
		self._moving -= 1
	end)
end
function Service:_Revive(p, kind)
	if self._busy[p] then
		return false, 'Busy'
	end
	-- (Dec 4) one decision per death: a Play Again / Lobby trip already under way wins
	if self._leaving[p] then
		return false, 'Leaving'
	end
	if not self:_Open(p) then
		return false, 'Closed'
	end
	local ok, why = self._survival:CanResurrect(p.UserId)
	if not ok then
		return false, why
	end
	self._busy[p] = true
	local run = self:_RunId()
	local paid
	if kind == 'Pass' then
		if run ~= nil and self._passUsed[p] ~= run and self:_OwnsPass(p) then
			self._passUsed[p] = run
			paid = 'Pass'
		end
	elseif kind == 'Free' then
		-- (R111, Ryan: 'FREE REVIVE ... after it is used once it goes back to tokens') claimed in the saved record before anybody stands up.
		-- A refusal never falls through to a token: the screen changes to the token button and the player decides
		if self._closing then
			self._busy[p] = nil
			return false, 'TokensUnavailable'
		end
		self._moving += 1
		local okFree, got, freeWhy = pcall(Free.Claim, p)
		self._moving -= 1
		if not (okFree and got) then
			if not okFree then
				warn('[ElevatorHorror] Free revive failed: ' .. tostring(got))
			end
			self._busy[p] = nil
			return false, okFree and freeWhy or 'TokensUnavailable'
		end
		if self._closing then
			self:_Refund(p, 'Free')
			self._busy[p] = nil
			return false, 'TokensUnavailable'
		end
		paid = 'Free'
		self._heldToken[p] = 'Free'
	else
		-- (Nov 30, Ryan: 'if the player has more than one revive token ... use one and do -1; if they run out THEN
		-- prompt them to buy') every token is one life: no once-per-run limit. The token data may still be loading
		-- right after joining: wait for it (a few seconds) before ever answering NeedPurchase.
		local t0 = os.clock()
		while p.Parent == Players and p:GetAttribute('EHTokensReady') ~= true and os.clock() - t0 < 6 do
			task.wait(0.2)
		end
		if p:GetAttribute('EHTokensReady') ~= true then
			-- (Dec 4) still loading after the wait: the balance is unknown, so never prompt a purchase
			self._busy[p] = nil
			return false, 'TokensUnavailable'
		end
		if self._closing then
			self._busy[p] = nil
			return false, 'TokensUnavailable'
		end
		self._moving += 1
		local okUse, used, useWhy = pcall(self._tokens.Use, self._tokens, p, 'Life')
		self._moving -= 1
		if not okUse then
			warn('[ElevatorHorror] Life token use failed: ' .. tostring(used))
			used, useWhy = false, 'SaveFailed'
		end
		if used and self._closing then
			-- (R57) the server began to close while the payment was being saved: straight back, no revive
			self:_Refund(p)
			self._busy[p] = nil
			return false, 'TokensUnavailable'
		end
		if used then
			paid = 'Token'
			self._heldToken[p] = 'Token'
		elseif useWhy == 'SaveFailed' or p:GetAttribute('EHTokensFailed') then
			-- (Dec 4) the balance could not be read or saved: never answer NeedPurchase (that prompts a Robux buy)
			self._busy[p] = nil
			return false, 'TokensUnavailable'
		end
	end
	if not paid then
		self._busy[p] = nil
		if kind == 'Pass' then
			return false, 'PassUnavailable'
		end
		return false, soldHere() and 'NeedPurchase' or 'NotForSaleHere'
	end
	-- (Dec 4 c) wait in black (the client covers the screen on EHReviveHold) until the spot where you fell - or the
	-- nearest checkpoint - is far enough from Marty, then stand up there
	p:SetAttribute('EHReviveHold', paid) -- (Dec 5) 'Pass', 'Token' or (R111) 'Free': the client shows the right black card
	local at = p:GetAttribute('EHDeadAt')
	local function floorId()
		local s = self._runs:GetSnapshot()
		return s and s.currentFloorInstanceId or nil
	end
	local function travelling()
		local s = self._runs:GetSnapshot()
		return s ~= nil and TRAVEL[s.phase] == true
	end
	-- (a shutdown that took the token back, BindToClose below, also ends the wait: refunded means not revived)
	local function waiting()
		return p.Parent == Players
			and (paid == 'Pass' or self._heldToken[p] ~= nil)
			and p:GetAttribute('EHDeadAt') == at
			and self._survival:GetLifeState(p.UserId) == 'Dead'
	end
	-- (R54) the wait can outlast the floor: if the lift leaves meanwhile, that spot is inside the next floor, so choose
	-- again from where the floor change put the body (its cabin slot, see Start), once the next floor is open
	local okSpot, frame, fid
	local giveUp = os.clock() + TRAVEL_WAIT
	repeat
		while travelling() and waiting() and os.clock() < giveUp do
			task.wait(0.25)
		end
		fid = floorId()
		okSpot, frame = pcall(ReviveSpot.Choose, self._spot[p] and self._spot[p].cf, function()
			return waiting() and floorId() == fid and not travelling()
		end, self:_Frame(p))
	until (floorId() == fid and not travelling()) or not waiting() or os.clock() >= giveUp
	if not okSpot then
		warn('[ElevatorHorror] ReviveSpot failed: ' .. tostring(frame))
		frame = self:_Frame(p)
	end
	if not waiting() then
		frame = nil
	end
	local done, reason = false, 'NoSpot'
	if frame then
		done, reason = self._survival:Resurrect(p.UserId, frame)
	end
	p:SetAttribute('EHReviveHold', nil)
	-- (R49) false when a shutdown already gave the token back (BindToClose below): never refund it twice
	local tokenHeld = self._heldToken[p] ~= nil
	self._heldToken[p] = nil
	if done then
		self._spot[p] = nil
		-- (R54) only now: a revive that did not happen leaves the body held where it is
		local held = p.Character and p.Character:FindFirstChild('HumanoidRootPart')
		if held and held.Anchored then
			held.Anchored = false
		end
	end
	if not done then
		if paid == 'Token' or paid == 'Free' then
			-- (Dec 4) retried, and saved by user id even if the player has already left
			if tokenHeld then
				self:_Refund(p, paid)
			end
			self._tokenUsed[p] = nil
		else
			self._passUsed[p] = nil
		end
	end -- (never charge for a revive that did not happen)
	self._busy[p] = nil
	self:_PublishPass(p)
	return done == true, reason
end
-- PLAY AGAIN / LOBBY: out of this run. With a crew still going you leave now; alone, once the run has ended
function Service:_Leave(p, again)
	-- (Dec 4) only from the screen the client shows (you are dead), and one trip at a time: each request starts a
	-- retry loop of up to 20 s, so repeats are refused until it ends
	if self._survival:GetLifeState(p.UserId) ~= 'Dead' then
		return false, 'NotDead'
	end
	if self._leaving[p] then
		return false, 'Leaving'
	end
	if self._busy[p] then
		return false, 'Busy' -- (a revive is being decided: it wins)
	end
	self._leaving[p] = true
	local at = p:GetAttribute('EHDeadAt')
	if type(at) == 'number' then
		self._declined[p] = at
	end
	task.spawn(function()
		local ok, res = pcall(self._LeaveTrip, self, p, again)
		if not ok then
			warn('[ElevatorHorror] Leave trip failed: ' .. tostring(res))
		end
		if res ~= true and p.Parent == Players and self._declined[p] == at then
			self._declined[p] = nil -- (Dec 4) the trip never went: the revive offer for this death opens again
		end
		self._leaving[p] = nil -- (always, or the player could never ask again)
	end)
	return true
end
function Service:_LeaveTrip(p, again)
	do
		-- (Nov 30) PLAY AGAIN: a new run straight from here (SessionService:PlayAgain); only if that keeps failing
		-- does it fall back to the lobby's play-again
		if again == true then
			for _ = 1, 2 do
				local ok, code = self._sessions:PlayAgain(p)
				if ok or code == 'PublishedClientRequired' or p.Parent ~= Players then
					return true
				end
				task.wait(1.5)
			end
		end
		local t0 = os.clock()
		while p.Parent == Players and os.clock() - t0 < 20 do
			local ok, code = self._sessions:ReturnLobby(p, { force = self:_Others(p), playAgain = again == true })
			if ok or code == 'PublishedClientRequired' or code == 'Launching' then
				return true
			end
			task.wait(1)
		end
	end
end
function Service:Start()
	self._remote.OnServerInvoke = function(p, action, arg)
		if action == 'Revive' then
			return self:_Revive(p, (arg == 'Pass' or arg == 'Free') and arg or 'Token')
		end
		if action == 'Leave' then
			return self:_Leave(p, arg == true)
		end
		if action == 'Decline' then
			local at = p:GetAttribute('EHDeadAt')
			if type(at) == 'number' then
				self._declined[p] = at
			end
			return true
		end
		return false, 'Invalid'
	end
	self._scope:Add(function()
		self._remote.OnServerInvoke = nil
	end)
	-- the run waits while someone is still choosing
	self._survival:SetWipeGrace(function()
		for _, p in Players:GetPlayers() do
			-- (Dec 4) also while a revive is being paid for and carried out, or a solo run could wipe under it
			if self._busy[p] or self:_Open(p) then
				return true
			end
		end
		return false
	end)
	-- (Nov 25 g, Ryan: 'if you have the Extra Life gamepass it automatically gives you a revive and doesn't bring you
	-- that screen') the moment you die with the pass unused this run you are stood back up, after a short beat
	local AUTO_BEAT = 1.6
	-- (R62) Floor 4's catch lasts 4.5 s, so by then his scene has played: straight up again. Floor 3 kills at 3.6 s with the
	-- older cut still on screen, and keeps the longer beat
	local CATCH_BEAT, CATCH_SCENE = 0.15, 4.3
	local caughtAt = setmetatable({}, { __mode = 'k' }) -- player -> when Marty last took hold of them
	local function autoPass(p)
		local at = p:GetAttribute('EHDeadAt')
		if type(at) ~= 'number' then
			return
		end
		if self._autoFailed[p] ~= nil then
			self._autoFailed[p] = nil -- (a new death: the pass gets its own try)
			self:_PublishPass(p)
		end
		local tries = 0
		local function attempt()
			if not p.Parent or p:GetAttribute('EHDeadAt') ~= at then
				return
			end
			local run = self:_RunId()
			if run == nil or self._passUsed[p] == run or not self:_OwnsPass(p) then
				return
			end
			local ok, why = self:_Revive(p, 'Pass')
			if not ok and (why == 'Busy' or why == 'Leaving') and tries < 60 then
				-- (Dec 4) a token revive is in progress: try again shortly, do not spend the pass on nothing
				tries += 1
				task.delay(0.75, attempt)
				return
			end
			if not ok then
				-- (Dec 4) the pass is not marked used (nothing was spent, and a failed Resurrect already rolled it back):
				-- the screen is shown instead, where the pass or a token can still be picked
				warn('[ElevatorHorror] Extra Life auto revive failed: ' .. tostring(why))
				self._autoFailed[p] = run
				self:_PublishPass(p) -- (the screen offers the token instead)
			end
		end
		-- (Dec 4 c) a Marty catch: let his whole scare play out first (it ends in black at ~3.6 s)
		-- (R62) the floor clears EHMartyKillAt in the same step as the death, so the time is remembered here
		local k = p:GetAttribute('EHMartyKillAt') or caughtAt[p]
		local since = if type(k) == 'number' then now() - k else math.huge
		local beat = if since >= CATCH_SCENE and since < 8 then CATCH_BEAT else AUTO_BEAT
		task.delay(beat, attempt)
	end
	-- (Dec 2) a body that dies in mid-air over a drop keeps falling (bodies are only held still once they are on the
	-- ground) - below the map Roblox deletes it and the revive could never happen (the token was refunded, nothing else).
	-- While you are dead, if your body drops 25 studs below where you died it is put back at the last place you were
	-- standing safely (SessionService) - or where you died - and held there.
	local function guardBody(p)
		local at = p:GetAttribute('EHDeadAt')
		if type(at) ~= 'number' then
			return
		end
		local r0 = p.Character and p.Character:FindFirstChild('HumanoidRootPart')
		if not r0 then
			return
		end
		local died = r0.CFrame
		task.spawn(function()
			while
				p.Parent == Players
				and p:GetAttribute('EHDeadAt') == at
				and self._survival:GetLifeState(p.UserId) == 'Dead'
			do
				local c = p.Character
				local r = c and c:FindFirstChild('HumanoidRootPart')
				if r and r.Position.Y < died.Y - 25 then
					-- (Dec 4 c) never another floor's 'last safe' spot: back to where you died on THIS floor
					local s = self._spot[p]
					local f = s and s.cf or died
					r.AssemblyLinearVelocity = Vector3.zero
					c:PivotTo(f)
					r.Anchored = true
					warn('[ElevatorHorror] caught ' .. p.Name .. "'s body falling while dead - put back for the revive")
					break
				end
				task.wait(0.2)
			end
		end)
	end
	-- (Dec 4 c) remember where this death happened: Marty's grab spot (force) or where the body was when it died
	local function record(p, grab)
		local r = p.Character and p.Character:FindFirstChild('HumanoidRootPart')
		if not r then
			return
		end
		self._spot[p] = { cf = r.CFrame, t = os.clock(), grab = grab == true }
	end
	local function watch(p)
		task.spawn(Free.Load, p)
		self._scope:Add(p:GetAttributeChangedSignal('EHMartyHeldAt'):Connect(function()
			if p:GetAttribute('EHMartyHeldAt') ~= nil then
				record(p, true)
			end
		end))
		task.spawn(function()
			self:_OwnsPass(p)
			if p.Parent then
				self:_PublishPass(p)
			end
		end)
		self._scope:Add(p:GetAttributeChangedSignal('EHMartyKillAt'):Connect(function()
			caughtAt[p] = p:GetAttribute('EHMartyKillAt') or caughtAt[p]
		end))
		self._scope:Add(p:GetAttributeChangedSignal('EHDeadAt'):Connect(function()
			markSale(p)
			if p:GetAttribute('EHDeadAt') ~= nil then
				local s = self._spot[p]
				if not (s and s.grab and os.clock() - s.t < 20) then
					record(p, false)
				end
			end
			autoPass(p)
			guardBody(p)
		end))
	end
	for _, p in Players:GetPlayers() do
		watch(p)
	end
	self._scope:Add(Players.PlayerAdded:Connect(watch))
	-- (R49, Codex audit) a server that shuts down while a spent Life token waits for its revive gives it back
	game:BindToClose(function()
		self._closing = true
		local held = self._heldToken
		self._heldToken = {}
		for p, kind in held do
			self:_Refund(p, kind)
		end
		-- (R57) also a payment still being saved, and a refund already on its way for someone who just left
		local t0 = os.clock()
		while self._moving > 0 and os.clock() - t0 < 25 do
			task.wait(0.2)
		end
	end)
	self._scope:Add(Players.PlayerRemoving:Connect(function(p)
		Free.Forget(p)
		self._declined[p] = nil
		self._passUsed[p] = nil
		self._autoFailed[p] = nil
		self._tokenUsed[p] = nil
		self._owns[p] = nil
		self._busy[p] = nil
		self._leaving[p] = nil
		self._spot[p] = nil
	end))
	self._scope:Add(MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p, passId, bought)
		if bought and passId == (TokenConfig.LifePassId or 0) and passId > 0 then
			self._owns[p] = true
			self:_PublishPass(p)
		end
	end))
	-- (Dec 13 multiplayer) a crew member still dead when the lift leaves their floor: every floor stands in the same place
	-- round the shaft, so the body (invisible, but still solid) was put back at its old death spot inside the NEXT floor,
	-- and a later revive stood them up there (in a wall, a closed room or mid-air). When the floor changes, each dead
	-- crew member's body goes to their own cabin slot and their revive spot with it: a revive stands them up in the lift.
	self._scope:Add(self._runs:Subscribe(function()
		local s = self._runs:GetSnapshot()
		local fid = s and s.currentFloorInstanceId or nil
		if fid == self._floorSeen then
			return
		end
		self._floorSeen = fid
		if not fid then
			return
		end
		local rt = workspace:FindFirstChild('Runtime')
		local env = rt and rt:FindFirstChild('DescentEnvironment')
		local spawn = env and env:FindFirstChild('GameSpawn')
		if not spawn then
			return
		end
		local Slots = require(Shared.Utilities.CabinSlots)
		for _, p in Players:GetPlayers() do
			local c = p.Character
			local r = c and c:FindFirstChild('HumanoidRootPart')
			if r and self._survival:GetLifeState(p.UserId) == 'Dead' then
				local f = Slots.Frame(spawn.CFrame, p.UserId, s.originalRoster)
				r.AssemblyLinearVelocity = Vector3.zero
				c:PivotTo(f)
				r.Anchored = true
				self._spot[p] = { cf = f, t = os.clock(), grab = false }
			end
		end
	end))
	-- a new run: the pass is fresh again; a new floor: the dead ride along, so what is sold may have changed
	self._scope:Add(self._runs:Subscribe(function()
		for _, p in Players:GetPlayers() do
			if p.Parent then
				markSale(p)
				self:_PublishPass(p)
			end
		end
	end))
end
function Service:Destroy()
	if self._survival then
		self._survival:SetWipeGrace(nil)
	end
	if self._scope then
		self._scope:Destroy()
	end
end
return table.freeze(Service)
