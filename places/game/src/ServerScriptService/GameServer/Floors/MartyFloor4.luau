--!nonstrict
-- MARTY ON LEVEL 4 (Nov 21, Ryan; plan in the vault: "Floor 4 - Marty Plan (Nov 21).md"). Server side.
-- Stage 2 of Marty: he still looks completely human, he only ever WALKS, and he never kills.
--   * Three of the five jobs done: the control room screens show one wrong line (StayLineAt, ControlRoom clients).
--   * All five jobs done (the moment the crew "fixed" the floor): EVERYTHING SHUTS OFF (BlackoutAt). Ceiling
--     lights, monitors and hum die with one clunk, torches stutter out for a second, a few dim red emergency
--     lamps come on. The objective becomes the existing core restart (Core Room button, stay close while it loads).
--   * A few seconds in, Marty is standing at the end of a hall under a red lamp. THE RULE: while any torch beam is
--     on him he does not move at all; when no beam is on him he walks towards the nearest crew member (each
--     client reports whether its own beam is on him - MartyF4Lit - and whether it can see him at all).
--     Out of everybody's sight he walks a little faster: he is always closer than you think.
--   * If he reaches you: his arms come up to your face, black, and you wake on the floor of a nearby room with
--     your torch knocked out of your hand (it lies beside you: PICK UP). No death, no damage.
--   * The core restart finishes: the power comes back (PowerBackAt) hall by hall, he is gone, and wet
--     footprints lead from where he stood towards the lift. If the restart is never finished, after
--     MAX_BLACKOUT seconds he simply stops coming (he is never seen again on this floor).
-- Everything players see (his body and its animation, the lights, the footprints) is drawn by every client
-- from the floor attributes below (Utilities.MartyFloor4); the server only keeps the truth:
--   BlackoutAt, PowerBackAt, StayLineAt              (server time)
--   MartyState  'Hidden' | 'Standing' | 'Walking' | 'Frozen' | 'Grab' | 'Gone'
--   MartyPos (Vector3, feet), MartyYaw (radians), MartySpeed (studs/s), MartyAt (server time of the sample)
--   MartyGrabUserId, MartyGrabAt
local Players = game:GetService('Players')
local PathfindingService = game:GetService('PathfindingService')
local Refs = require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
local Poses = require(game.ReplicatedStorage.Game.Shared.Config.MartyF4Poses)
local Motion = require(game.ReplicatedStorage.Game.Shared.Utilities.ClientMotion)
local M = {}
M.__index = M
-- his walk is played so his feet never slide: one cycle (two steps) covers 2*Stride metres, at his scale
local SCALE = 3.57 -- studs per metre at his 7.5-stud height (MartyRig fits the rig to that)
local WALK = 2 * Poses.Stride * SCALE / Poses.CycleSeconds -- ~3.4 studs/s
local UNSEEN = 1.75 -- out of everybody's sight he covers ground this much faster
local APPEAR = 4.5 -- seconds after the lights die that he is standing at the end of a hall
local FIRST_HOLD = 0.9 -- he stands still this long once he appears (the crew gets to see him), then comes
-- (Nov 21 b, Ryan: 'he's there for too long and it isn't scary') he never just stands there to be stared at:
local STARE_LIMIT = 2.2 -- held in a beam this long, his head starts turning round on its own (the Neck)...
-- (Nov 21 d, Ryan: 'he should only creak his neck once' / 'him standing in front of you doesn't scare - quick acts')
-- the Neck happens ONCE on the floor; after that, a beam held on him this long and he glitches out and is gone
local STARE_AGAIN = 1.6
local GLITCH_SECONDS = 0.5
local NECK_SECONDS = 2.3 -- ...and once it has turned all the way, the lamps dip and he is gone
local BLINK_EVERY = { 9, 15 } -- while someone is watching him (and no beam is on him), every so often the lamps
local BLINK_STEP = 6.5 -- dip for half a second - and when they come back he is this much closer, bent
local LEAN_SECONDS = 1.6 -- forward at you (the Lean), before he walks on
local AWAY_AFTER_NECK = { 4, 7 }
local REACH = 3.1 -- studs (flat) to the target's body: the grab
local GRAB_SECONDS = 1.05 -- the lunge, then the cut to black
local AWAY_SECONDS = 7 -- after a grab he is gone this long, then back at the far end of a hall
local LIT_HOLD = 0.45 -- a beam report keeps him frozen this long (covers the network)
local MAX_BLACKOUT = 180
local RED_APPEAR, RED_SHOW, RED_DIP = 6, 1.4, 24 -- (Nov 24) the red phase's three beats (see M:Step)
local RED_FAR, RED_NEAR = 50, 32 -- (Nov 24 c) he appears at least this far from everyone; anyone this close and he is gone
local KNOCK_SECONDS = 3.4
-- (Nov 22, Ryan: 'he chases you after it's 100%; when he catches you, a cutscene you can't skip - after a few seconds
-- you die') THE FINAL CHASE, after the core restart (FinalChase):
local CHASE_HOLD = 0.35 -- (Nov 22 f, Ryan: 'he stands still then does it - he should just start') a blink, then he runs
-- (Nov 22 c, Ryan: 'make him a bit slower - mathematically the player should be able to outrun him with room to
-- spare when all sprint is used') players walk 12 and sprint 18 for 5 s (100 stamina, -20/s), and are then held to a
-- walk for ~3 s (1.5 s rest + 20 stamina at 12.5/s) before they can sprint again. From the core to the lift is ~160
-- studs. He stands 1.8 s, starts at 10 and reaches 13.5 over 4 s: a full sprint opens ~45 studs on him (you gain
-- 4.5/s), walking while exhausted gives back 1.5/s, and each short re-sprint wins 4.5/s again - so someone who runs
-- for the lift the moment he appears gets there with 40+ studs to spare. He catches people who stop, hesitate, turn
-- back or run into a dead end - never someone who just runs.
-- (Nov 22 e, Ryan: 'make him a bit faster as he is too slow') top speed 15: a full sprint still opens 15 studs on him,
-- exhausted walking gives back 3/s, so per sprint+rest cycle you are still ~6 studs ahead - plus the 1.8 s he stands
-- and his ramp: someone who runs straight for the lift gets there ~25 studs clear. Stop or turn back and he has you.
-- (Nov 25 g, Ryan: 'he should be like 5% slower') 10,15 -> 9.5,14.25
local CHASE_SPEED0, CHASE_SPEED = 9.5, 14.25
local CHASE_RAMP = 4
local CHASE_REACH = 3.6 -- (Nov 23 b) his arms' reach: the moment you touch him
-- (Nov 22 b, Ryan: 'if he sees you he runs after you... he cannot go in the elevator... he will vanish smoothly')
local SIGHT_RANGE = 140 -- he spots you down a whole hall, if nothing is in the way
local SIGHT_MEMORY = 5 -- lost you round a corner: he runs to where he last saw you for this long
local LIFT_GUARD = 3 -- studs short of the lift threshold he will never cross
local LIFT_BEHIND = 16 -- someone gets in the lift with him this close behind: he vanishes
local VANISH_SECONDS = 1.0 -- (Nov 22 e) the clients glitch him out over 0.85 s (Utilities.MartyGlitchFx)
local KILL_SECONDS = 4.5 -- (Nov 26 b: grab, smirk, scream - quicker; = MartyDeathCut LEN) (Nov 25: the scream is held longer; = MartyDeathCut LEN) (the hold; then you drop, DOWN) (Nov 24: matches MartyDeathCut LEN)    -- the death cut (client: Utilities.MartyDeathCut) runs this long, then you are dead
-- (R57, Chinmay) a catch leaves you DOWN while a teammate can still come. He is gone this long afterwards, or nobody
-- could ever stand still for the 4 s hold (SurvivalConfig.ReviveHoldSeconds)
local DOWN_AWAY = 7
local PROTECT_GAP = 8 -- (R57) he waits this far from someone just revived, when there is nobody else to go for
local CHASE_AWAY = 3 -- after a kill he is gone this long, then comes again out of sight
-- (Nov 25 f, Ryan: 'when you get out of the core room Marty goes after you, but it takes him a few seconds to get to
-- you') THE CORE HUNT, while the restart is running: anyone out of the core room this long and the REAL Marty comes
-- for them (seen by everyone, the same catch and scream as the final chase), from out of sight at least HUNT_FAR away.
-- Everyone back inside the core room: he glitches out where he stands and the dark goes quiet again.
local HUNT_DELAY = 3.5
local HUNT_FAR = 30
local HUNT_COOL = 4 -- after he glitches out, at least this long before he can come again
local okPolicy, Policy = pcall(require, game.ServerScriptService.GameServer.Data.ElevatorPolicy)
-- (Dec 14 martymech) a catch needs a clear line between his body and yours: no catches through a wall or a door
local catchParams = RaycastParams.new()
catchParams.FilterType = Enum.RaycastFilterType.Exclude
catchParams.RespectCanCollide = true
local function bodiesClear(self, root)
	local ex = {}
	for _, p in self.context.GetPlayers() do
		if p.Character then
			table.insert(ex, p.Character)
		end
	end
	catchParams.FilterDescendantsInstances = ex
	local from = self.pos + Vector3.new(0, 3.5, 0)
	return workspace:Raycast(from, root - from, catchParams) == nil
end
local function inCabin(pos)
	return okPolicy and Policy.InCabin and Policy.InCabin(pos) or false
end
local function now()
	return workspace:GetServerTimeNow()
end
-- (R57) just revived: a catch now would do nothing at first and then land the moment the protection ran out
local function protected(p)
	local untilAt = p:GetAttribute('EHProtectionUntil')
	return type(untilAt) == 'number' and now() < untilAt
end
local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

function M.new(floor)
	local self =
		setmetatable({ floor = floor, model = floor.Model, state = 'Idle', lit = {}, seen = {}, torches = {}, noWay = {} }, M)
	local root = self.model:FindFirstChild('MartyF4')
	self.root = root
	return self
end

-- called once from Level4Floor:Prepare
function M:Prepare(context)
	self.context = context
	local m = self.model
	m:SetAttribute('MartyState', 'Hidden')
	-- (Dec 23b) the floor steps 5 times a second: at a run that is 3 studs a step, too coarse for corners and for catching
	-- up. In the chase he steps 20 times a second on his own clock (same conditions as Level4Floor:_Step)
	local acc = 0
	self.ownClock = true
	self.floor._scope:Add(game:GetService('RunService').Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.05 then
			return
		end
		local step = math.min(acc, 0.2)
		acc = 0
		local st, fs = self.state, self.floor._state
		if
			(st == 'Chase' or st == 'ChaseAway' or st == 'Kill' or st == 'Vanish')
			and (fs == 'Active' or fs == 'Completed')
			and not (context.IsSuspended and context.IsSuspended())
		then
			local ok, err = pcall(self._ChaseStep, self, step)
			if not ok then
				warn('[ElevatorHorror] Level 4 Marty: ' .. tostring(err))
			end
		end
	end))
	-- the remote every client reports its beam / sight on
	local net = game.ReplicatedStorage.Game:FindFirstChild('Network')
	if net then
		local r = net:FindFirstChild('MartyF4Lit')
		if not r then
			r = Instance.new('RemoteEvent')
			r.Name = 'MartyF4Lit'
			r.Parent = net
		end
		local last = setmetatable({}, { __mode = 'k' })
		self.floor._scope:Add(r.OnServerEvent:Connect(function(player, lit, seen)
			if os.clock() - (last[player] or 0) < 0.08 then
				return
			end
			last[player] = os.clock()
			if type(lit) ~= 'boolean' or type(seen) ~= 'boolean' then
				return
			end
			-- a beam only counts from someone whose torch is really on and who is close enough to light him
			local pos = m:GetAttribute('MartyPos')
			local rootPart = player.Character and player.Character:FindFirstChild('HumanoidRootPart')
			if
				lit
				and (
					player:GetAttribute('EHFlashlightOn') ~= true
					or not pos
					or not rootPart
					or (rootPart.Position - pos).Magnitude > 70
				)
			then
				lit = false
			end
			if lit then
				self.lit[player] = os.clock()
			end
			if seen then
				self.seen[player] = os.clock()
			end
		end))
		-- (Nov 23 b, Ryan: 'I collided with him and it got me after a bit - it should be clean, as soon as we touch') your
		-- own screen says the moment you touch him (no network lag in it); the server checks it is believable (he really
		-- is chasing and within 7 studs of you here) and the catch is instant
		local touch = net:FindFirstChild('MartyF4Touch')
		if not touch then
			touch = Instance.new('RemoteEvent')
			touch.Name = 'MartyF4Touch'
			touch.Parent = net
		end
		local lastT = setmetatable({}, { __mode = 'k' })
		self.floor._scope:Add(touch.OnServerEvent:Connect(function(player)
			if os.clock() - (lastT[player] or 0) < 0.25 then
				return
			end
			lastT[player] = os.clock()
			if
				self.state ~= 'Chase'
				or os.clock() - (self.chaseAt or 0) < CHASE_HOLD
				or player:GetAttribute('EHMartyKillAt')
				or protected(player)
			then
				return
			end
			for _, c in self:_Players() do
				if
					c.p == player
					and not self.scene
					and os.clock() >= (self.noCatchUntil or 0)
					and (self.liftOpen or not inCabin(c.pos))
					and flat(c.pos - self.pos).Magnitude <= 7
					and math.abs(c.pos.Y - 3 - self.pos.Y) < 5
					and bodiesClear(self, c.pos)
				then
					self:_Kill(c)
					return
				end
			end
		end))
	end
	-- the torches that get knocked out of your hand (one per crew slot), picked up again with PICK UP
	local dropped = self.root and self.root:FindFirstChild('DroppedTorches')
	if dropped then
		for _, t in dropped:GetChildren() do
			local hit = t.PrimaryPart
			local rec = { model = t, hit = hit, owner = nil, home = t:GetPivot() }
			table.insert(self.torches, rec)
			local id = 'BW4Torch_' .. t.Name
			rec.id = id
			context.RegisterInteraction({
				interactionId = id,
				target = hit,
				interactionType = 'Panel',
				label = 'PICK UP',
				holdDuration = 0.35,
				quick = true,
				lineOfSightModel = t,
				allowedRunPhases = { FloorActive = true },
				canUse = function(player)
					if rec.owner ~= player then
						return false, 'Unavailable'
					end
					return true
				end,
				complete = function(player)
					if rec.owner ~= player then
						return false, 'Unavailable'
					end
					rec.owner = nil
					t:PivotTo(rec.home)
					player:SetAttribute('EHLightBlocked', nil) -- the torch is back in your hand (switch it on again)
					if context.SetInteractionEnabled then
						context.SetInteractionEnabled(id, false)
					end
					return true, 'PickedUp'
				end,
			})
			if context.SetInteractionEnabled then
				context.SetInteractionEnabled(id, false)
			end
		end
	end
end

-- three of the five jobs done: the wrong line on the control room screens
function M:JobsProgress(done)
	if done >= 3 and not self.model:GetAttribute('StayLineAt') then
		self.model:SetAttribute('StayLineAt', now())
	end
end

function M:Blackout()
	if self.state ~= 'Idle' then
		return
	end
	self.state = 'Dark'
	self.darkAt = os.clock()
	self.model:SetAttribute('BlackoutAt', now())
	-- (Nov 21 b) a while into the dark the radios crackle: he says the name of whoever hears it (each screen puts in
	-- its own player's name), and that he can see their light
	task.delay(16, function()
		if self.state == 'Done' or self.floor._state ~= 'Active' then
			return
		end
		pcall(
			self.floor._Radio,
			self.floor,
			{ who = 'Marty', style = 'creepy', text = '...{name}. I can see your light from here.' },
			'All'
		)
		-- (Nov 21 c) and for a while after he says it, his footsteps stop. He has not stopped walking.
		self.model:SetAttribute('MartySilentUntil', now() + 14)
	end)
end

function M:PowerBack()
	if self.state == 'Done' then
		return
	end
	local m = self.model
	self.powerBack = true
	self.coreHunt = false
	m:SetAttribute('MartyGlow', nil)
	-- he leaves footprints from where he last stood (clients draw them towards the lift)
	m:SetAttribute('MartyLastPos', m:GetAttribute('MartyPos'))
	-- (Nov 25 f) mid-catch (core hunt) he finishes the catch first; he is put away when it ends (see _Kill)
	if self.state ~= 'Kill' then
		self.state = 'Done'
		self:_Set('Gone')
	end
	m:SetAttribute('PowerBackAt', now())
	for _, r in self.torches do
		if r.owner then
			local p = r.owner
			r.owner = nil
			r.model:PivotTo(r.home)
			if p.Parent then
				p:SetAttribute('EHLightBlocked', nil)
			end
			if self.context.SetInteractionEnabled then
				self.context.SetInteractionEnabled(r.id, false)
			end
		end
	end
end

function M:Stop()
	self.stopped = true -- (Dec 4) a grab still waiting on its delay does nothing once the floor has stopped
	if self.scene ~= 'Closed' then
		pcall(self._SceneClear, self) -- (Dec 24) the lift scene lets go of everyone (Closed goes on: the doors are being hit)
	end
	for _, p in Players:GetPlayers() do
		local r = p.Character and p.Character:FindFirstChild('HumanoidRootPart')
		if p:GetAttribute('EHMartyKillAt') then
			if r then
				r.Anchored = false
			end
			p:SetAttribute('EHMartyKillAt', nil)
		end
	end
	for _, r in self.torches do
		if r.owner and r.owner.Parent then
			r.owner:SetAttribute('EHLightBlocked', nil)
		end
	end
	for _, p in Players:GetPlayers() do
		if p:GetAttribute('EHMartyGrabbed') then
			p:SetAttribute('EHMartyGrabbed', nil)
		end
	end
end

------------------------------------------------------------------ helpers
-- the lamps dip on every screen (BlinkAt); anything he does during it is hidden in the dark
function M:_Blink()
	self.model:SetAttribute('BlinkAt', now())
end
-- a jump in his position the clients must not glide across (they snap him, in the dark)
function M:_Snap()
	self.model:SetAttribute('MartySnapAt', now())
end
-- a spawn out of everyone's sight but not far away: between 22 and 60 studs from the nearest crew member
function M:_NearSpawn()
	local list = self.root and self.root:FindFirstChild('Spawns')
	if not list then
		return nil
	end
	local crew = self:_Players()
	local best, bd = nil, math.huge
	for _, s in list:GetChildren() do
		local d = math.huge
		for _, c in crew do
			d = math.min(d, (c.pos - s.Position).Magnitude)
		end
		if d >= 22 and d <= 60 and d < bd then
			best, bd = s, d
		end
	end
	return best or self:_FarSpawn()
end
-- (Nov 24) a hall spawn someone can actually see from where they stand (22-70 studs off): the one appearance
-- (Nov 24 c, Ryan: 'going into the core room I can see him behind a wall') a STRICT line of sight: every visible part
-- blocks it (not just collidable ones - some walls are art with separate invisible colliders), see-through parts don't
local visParams = RaycastParams.new()
visParams.FilterType = Enum.RaycastFilterType.Exclude
visParams.RespectCanCollide = false
local function clearSight(self, from, to)
	local ex = {}
	for _, p in self.context.GetPlayers() do
		if p.Character then
			table.insert(ex, p.Character)
		end
	end
	for _ = 1, 6 do
		visParams.FilterDescendantsInstances = ex
		local h = workspace:Raycast(from, to - from, visParams)
		if not h then
			return true
		end
		if h.Instance.Transparency < 0.9 then
			return false
		end
		table.insert(ex, h.Instance) -- (glass, invisible colliders, triggers: look past them)
	end
	return false
end
function M:_FullyInView(feet)
	for _, p in self.context.GetPlayers() do
		local h = p.Character and p.Character:FindFirstChild('Head')
		local r = p.Character and p.Character:FindFirstChild('HumanoidRootPart')
		if h and r then
			local d = feet + Vector3.new(0, 4, 0) - h.Position
			local look = Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
			local inView = Vector3.new(d.X, 0, d.Z).Unit:Dot(look.Magnitude > 0.1 and look.Unit or Vector3.zAxis) > 0.55
			if
				inView
				and clearSight(self, h.Position, feet + Vector3.new(0, 6.4, 0))
				and clearSight(self, h.Position, feet + Vector3.new(0, 4, 0))
			then
				return true
			end
		end
	end
	return false
end
-- could anyone see a body standing here at all (any direction they face, within 160 studs)?
function M:_AnyoneSees(feet)
	for _, p in self.context.GetPlayers() do
		local h = p.Character and p.Character:FindFirstChild('Head')
		if h and (h.Position - feet).Magnitude < 160 then
			for _, y in { 6.4, 4, 1.5 } do
				if clearSight(self, h.Position, feet + Vector3.new(0, y, 0)) then
					return true
				end
			end
		end
	end
	return false
end
function M:_SeenSpawn(minDist)
	minDist = minDist or 22
	if not self.root then
		return nil
	end
	-- (Nov 24 c) every authored floor spot he can stand on: hall ends, chase spawns, the rooms' wake spots
	local list = {}
	for _, fn in { 'Spawns', 'ChaseSpawns', 'WakeSpots' } do
		local f = self.root:FindFirstChild(fn)
		if f then
			for _, s in f:GetChildren() do
				if s:IsA('BasePart') and s.Name ~= 'Wake_Locker' then
					table.insert(list, s)
				end
			end
		end
	end -- (Wake_Locker: he'd stand in the cot)
	if #list == 0 then
		return nil
	end
	local crew = self:_Players()
	local best, bd = nil, math.huge
	for _, s in list do
		local d = math.huge
		for _, c in crew do
			d = math.min(d, (c.pos - s.Position).Magnitude)
		end
		if d >= minDist and d <= minDist + 60 and d < bd and self:_FullyInView(s.Position) then
			best, bd = s, d
		end
	end
	return best
end
function M:_Players()
	local out = {}
	for _, p in self.context.GetPlayers() do
		local c = p.Character
		local r = c and c:FindFirstChild('HumanoidRootPart')
		local h = c and c:FindFirstChildOfClass('Humanoid')
		-- (Nov 22 e) someone already down (waiting to be revived) is not his any more
		local life = p:GetAttribute('EHLifeState')
		if
			r
			and h
			and h.Health > 0
			and life ~= 'Dead'
			and life ~= 'Downed'
			and not p:GetAttribute('EHMartyGrabbed')
			and not p:GetAttribute('EHMartyHeldAt')
			and p:GetAttribute('EHInVent') == nil
		then
			table.insert(out, { p = p, pos = r.Position })
		end
	end
	return out
end
function M:_Set(state)
	if self.model:GetAttribute('MartyState') ~= state then
		self.model:SetAttribute('MartyState', state)
	end
end
function M:_Publish(pos, yaw, speed)
	local m = self.model
	self.pos, self.yaw = pos, yaw
	m:SetAttribute('MartyPos', pos)
	m:SetAttribute('MartyYaw', yaw)
	m:SetAttribute('MartySpeed', speed or 0)
	if not speed or speed == 0 then
		self.pace, self.turn = 0, 0 -- (Dec 23b: he starts again from standing)
	end
	m:SetAttribute('MartyAt', now())
end
-- the spawn at the end of a hall farthest from (and out of sight of) everyone
function M:_FarSpawn()
	local list = self.root and self.root:FindFirstChild('Spawns')
	if not list then
		return nil
	end
	local crew = self:_Players()
	local best, score = nil, -1
	for _, s in list:GetChildren() do
		local d = math.huge
		for _, c in crew do
			d = math.min(d, (c.pos - s.Position).Magnitude)
		end
		if #crew == 0 then
			d = 0
		end
		if d > score then
			best, score = s, d
		end
	end
	return best
end
------------------------------------------------------------------ the chase line (Dec 23b)
-- (Ryan: 'he turns too much, he should go straight, and he should be able to go everywhere') he runs at the farthest point
-- of his route he can reach in a straight line at his real width, turns like a heavy man (a limited turn rate that builds up
-- and dies away) and slows for a sharp corner. He always runs where he faces.
-- (Dec 23e, Ryan: 'sometimes he randomly stands still') HE NEVER WAITS: while a route is worked out he runs on (to where he
-- last had a clear line, or whichever way is open: _Roam); where no route goes he takes the nearest place one does; someone
-- he can't get at (tight behind a desk, up on one, just revived) he reaches for, or keeps running round (_Prowl).
-- He stands only on purpose: looking into the lift, banging, a catch, the vanish.
local BODY = 3 -- studs of free width he wants on a straight line (his run is that wide, elbows included)
local BODY_MIN = 1.8 -- the tightest gap he will squeeze through
local PACE_MIN = 4 -- studs/s: his slowest, in the middle of turning right round
local REACH_OVER, REACH_OVER_WAIT = 5.8, 0.12 -- his way ends beside you with only furniture between: he reaches over it
local MAX_ROUTES = 7 -- how many places near you he tries a route to before he takes the nearest known one
local TURN_MAX, TURN_NEAR, TURN_ACC = 4.2, 6, 26 -- rad/s (NEAR: within 10 studs of where he is going), rad/s2
local RUN_ACC, RUN_BRAKE = 15, 30 -- studs/s2
local lineParams = RaycastParams.new()
lineParams.FilterType = Enum.RaycastFilterType.Exclude
lineParams.RespectCanCollide = true
local function lineReady(self)
	local ex = {}
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(ex, p.Character)
		end
	end
	lineParams.FilterDescendantsInstances = ex
end
-- could he run from a to b (feet) without touching anything, on floor all the way? (lineReady first)
local function walkLine(a, b, width)
	local d = b - a
	local f = flat(d)
	if f.Magnitude < 0.2 then
		return true
	end
	if math.abs(d.Y) > 1.2 then
		return false
	end
	local at = a + Vector3.new(0, 4.2, 0)
	if workspace:Blockcast(CFrame.lookAt(at, at + f), Vector3.new(width, 5, 0.4), d, lineParams) then
		return false
	end
	-- (Dec 23e) and what stands on the floor below that: cones, buckets, crates
	local low = Vector3.new(a.X, math.max(a.Y, b.Y) + 1, a.Z)
	if workspace:Blockcast(CFrame.lookAt(low, low + f), Vector3.new(math.min(width, 1.8), 1.3, 0.4), f, lineParams) then
		return false
	end
	-- (a cast ignores what it starts inside of: two plain rays catch a wall he is already touching)
	for _, h in { 1.9, 5.4 } do
		if workspace:Raycast(a + Vector3.new(0, h, 0), d, lineParams) then
			return false
		end
	end
	local n = math.floor(f.Magnitude / 4)
	for i = 1, n do
		if not workspace:Raycast(a + d * (i / (n + 1)) + Vector3.new(0, 2, 0), Vector3.new(0, -3.6, 0), lineParams) then
			return false
		end
	end
	return true
end
-- string pulling: only the corners of a route are left
local function straighten(self, pts)
	if #pts < 3 then
		return pts
	end
	lineReady(self)
	local out, i = { pts[1] }, 1
	while i < #pts do
		local far, miss = i + 1, 0
		for j = i + 2, #pts do
			if walkLine(pts[i], pts[j], BODY) then
				far, miss = j, 0
			else
				miss += 1
				if miss >= 4 then
					break
				end
			end
		end
		table.insert(out, pts[far])
		i = far
	end
	return out
end
local function wrap(a)
	return (a + math.pi) % (2 * math.pi) - math.pi
end
local function heading(yaw)
	return Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
end
-- the floor at (x, z) near height y, if his body fits there (nil: something stands there)
local freeParams = OverlapParams.new()
freeParams.FilterType = Enum.RaycastFilterType.Exclude
freeParams.RespectCanCollide = true
local function freeSpot(x, y, z)
	local hit = workspace:Raycast(Vector3.new(x, y + 2.5, z), Vector3.new(0, -9, 0), lineParams)
	if not hit then
		return nil
	end
	freeParams.FilterDescendantsInstances = lineParams.FilterDescendantsInstances
	local box = CFrame.new(x, hit.Position.Y + 3, z)
	if #workspace:GetPartBoundsInBox(box, Vector3.new(2.2, 4.4, 2.2), freeParams) > 0 then
		return nil
	end
	return hit.Position
end
-- where in a new route he joins it: the farthest point he can run straight to from where he is by now
local function joinAt(self, route)
	lineReady(self)
	for _, width in { BODY, BODY_MIN } do
		for i = #route, 1, -1 do
			if walkLine(self.pos, route[i], width) then
				return i
			end
		end
	end
	return math.min(#route, 2)
end
-- the point of his route he heads for now (nil: the route is used up)
function M:_Aim()
	local p = self.path
	if not p or not p[self.wp] then
		return nil
	end
	if self.aim and self.aimPath == p and os.clock() < (self.aimAt or 0) then
		return self.aim
	end
	self.aimAt, self.aimPath = os.clock() + 0.06, p
	lineReady(self)
	while p[self.wp + 1] and walkLine(self.pos, p[self.wp + 1], BODY) do
		self.wp += 1
	end
	local aim, nxt = p[self.wp], p[self.wp + 1]
	local d = flat(aim - self.pos).Magnitude
	if d < 1.2 then
		self.wp += 1
		aim = nxt
	elseif nxt and d < 9 then
		-- coming up to a corner: he looks round it and cuts it as far as there is room
		local leg = math.min(1, 9 / math.max(0.1, flat(nxt - aim).Magnitude))
		for _, k in { 0.8, 0.5, 0.25 } do
			local q = aim:Lerp(nxt, leg * k)
			if walkLine(self.pos, q, BODY) then
				aim = q
				break
			end
		end
	end
	self.aim = aim
	return aim
end
-- one step of running towards aim: returns his new position and heading
function M:_Run(dt, aim, top)
	local to = flat(aim - self.pos)
	local dist = to.Magnitude
	if dist < 0.05 then
		return self.pos, self.yaw, 0
	end
	lineReady(self)
	-- (going round something: he faces the way he really runs)
	local face = self.steer and os.clock() < self.steerUntil and self.steer or to
	local err = wrap(math.atan2(-face.X, -face.Z) - self.yaw)
	local cap = dist < 10 and TURN_NEAR or TURN_MAX
	local want = math.clamp(err * 6, -cap, cap)
	self.turn = (self.turn or 0) + math.clamp(want - (self.turn or 0), -TURN_ACC * dt, TURN_ACC * dt)
	local dy = self.turn * dt
	if math.abs(err) < 0.004 or (dy * err > 0 and math.abs(dy) > math.abs(err)) then
		dy, self.turn = err, 0
	end
	local yaw = self.yaw + dy
	-- a sharp corner costs him speed; turning right round, he all but stops first
	local goal = math.max(PACE_MIN, top * (1 - 0.7 * math.clamp((math.abs(err) - 0.4) / 1.3, 0, 1)))
	self.pace = (self.pace or 0) + math.clamp(goal - (self.pace or 0), -RUN_BRAKE * dt, RUN_ACC * dt)
	local step = math.min(self.pace * dt, dist)
	local fwd = heading(yaw)
	-- (Dec 23e) never through anything: if the way he swings is not clear he takes the clear line, or the way round
	local lowY = math.abs(aim.Y - self.pos.Y) < 1.5 and math.max(aim.Y, self.pos.Y) or self.pos.Y
	local function clear(dir, width)
		local at = self.pos + Vector3.new(0, 4.2, 0)
		local go = dir * math.min(step + 0.7, math.max(dist, 0.1))
		if workspace:Blockcast(CFrame.lookAt(at, at + dir), Vector3.new(width, 5, 0.3), go, lineParams) then
			return false
		end
		at = Vector3.new(self.pos.X, lowY + 1, self.pos.Z)
		return not workspace:Blockcast(
			CFrame.lookAt(at, at + dir),
			Vector3.new(math.min(width, 1.8), 1.3, 0.3),
			go,
			lineParams
		)
	end
	if not clear(fwd, BODY - 0.1) then
		local way, base = nil, math.atan2(-to.X, -to.Z)
		local side = self.side or 1
		for _, width in { BODY - 0.1, 2.3, BODY_MIN - 0.1 } do
			for _, turn in { 0, 0.35, -0.35, 0.7, -0.7, 1.05, -1.05, 1.4, -1.4 } do
				local dir = heading(base + turn * side)
				if clear(dir, width) then
					way = dir
					if turn ~= 0 then
						self.side = turn > 0 and side or -side
						self.steer, self.steerUntil = dir, os.clock() + 0.15
					end
					break
				end
			end
			if way then
				break
			end
		end
		if not way then
			self.path, self.repath, self.roam = nil, 0, nil
			self.boxed = true -- (another way out: _Roam)
			return self.pos, yaw, 0
		end
		fwd = way
	end
	local pos = self.pos + fwd * step
	return Vector3.new(pos.X, self.pos.Y + (aim.Y - self.pos.Y) * math.min(1, step / dist), pos.Z), yaw, self.pace
end
function M:_Path(from, to, exact)
	local path = PathfindingService:CreatePath({
		AgentRadius = 1.4,
		AgentHeight = 6.6, -- (Dec 23b: 7.4 found no way through the server room door, so that whole room was safe)
		AgentCanJump = false,
		AgentCanClimb = false,
		WaypointSpacing = 3,
	})
	-- (someone standing tight against a desk or console has no free floor under them: the nearest free spot round them is
	-- used instead, on their side of the wall or cabinet first)
	-- (Dec 23e: only spots his body fits on are tried, the ones on his side first. Before, up to 49 routes were asked for
	-- one after the other, some seconds in which he had none)
	lineReady(self)
	local found, tries, partial = false, 0, false
	local function try(goal)
		tries += 1
		local ok = pcall(function()
			path:ComputeAsync(from + Vector3.new(0, 2.5, 0), goal)
		end)
		found = ok and path.Status == Enum.PathStatus.Success
		return found
	end
	if exact or freeSpot(to.X, to.Y, to.Z) then
		try(to)
	end
	if exact and not found then
		return nil
	end
	local chest = Vector3.new(0, 3.5, 0)
	for _, r in { 2, 3.2, 5, 7.5, -3, -5 } do
		if found or tries >= MAX_ROUTES then
			break
		end
		local ring = {}
		for k = 0, 7 do
			local a = k * math.pi / 4
			local x, z = to.X + math.cos(a) * math.abs(r), to.Z + math.sin(a) * math.abs(r)
			local goal = freeSpot(x, to.Y, z)
			if goal and (r < 0 or not workspace:Raycast(to + chest, Vector3.new(x - to.X, 0, z - to.Z), lineParams)) then
				table.insert(ring, goal)
			end
		end
		table.sort(ring, function(a, b)
			return (a - from).Magnitude < (b - from).Magnitude
		end)
		for i = 1, math.min(2, #ring) do
			if tries < MAX_ROUTES and try(ring[i]) then
				break
			end
		end
	end
	if not found then
		-- no way to them at all: the known floor spot nearest to them that he can get to
		partial = true
		local known = {}
		for _, fn in { 'WakeSpots', 'Spawns', 'ChaseSpawns' } do
			local f = self.root and self.root:FindFirstChild(fn)
			for _, s in f and f:GetChildren() or {} do
				if s:IsA('BasePart') and s.Name ~= 'Wake_Locker' and flat(s.Position - from).Magnitude > 8 then
					table.insert(known, s.Position)
				end
			end
		end
		table.sort(known, function(a, b)
			return (a - to).Magnitude < (b - to).Magnitude
		end)
		for i = 1, math.min(3, #known) do
			if try(known[i]) then
				break
			end
		end
	end
	if not found then
		return nil
	end
	local pts = {}
	for _, w in path:GetWaypoints() do
		table.insert(pts, w.Position + Vector3.new(0, 0.1, 0))
	end -- (feet on the ground: up the steps into the core room too)
	-- (Nov 25 g, Ryan: 'he can't go through the middle parts') pathfinder routes hug walls and clip corners: each point
	-- in a hall or doorway narrower than 18 studs moves to the middle between the walls either side (at most 4 studs,
	-- never through anything); the first point and the last two stay put
	local ex = {}
	for _, p in self.context.GetPlayers() do
		if p.Character then
			table.insert(ex, p.Character)
		end
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = ex
	rp.RespectCanCollide = true
	for i = 2, #pts - 2 do
		local d = flat(pts[i + 1] - pts[i - 1])
		if d.Magnitude > 0.5 then
			local side = Vector3.new(-d.Unit.Z, 0, d.Unit.X)
			local at = pts[i] + Vector3.new(0, 3, 0)
			local l = workspace:Raycast(at, side * 9, rp)
			local r = workspace:Raycast(at, -side * 9, rp)
			if l and r then
				local mid = (l.Position + r.Position) / 2
				local shift = flat(mid - at)
				if shift.Magnitude > 4 then
					shift = shift.Unit * 4
				end
				if not workspace:Raycast(at, shift, rp) then
					pts[i] = pts[i] + shift
				end
			end
		end
	end
	return straighten(self, pts), partial
end
function M:_WakeSpot(victimPos)
	local list = self.root and self.root:FindFirstChild('WakeSpots')
	if not list then
		return nil
	end
	-- a nearby room, but never the one he is standing in
	local best, bd = nil, math.huge
	for _, s in list:GetChildren() do
		local dv = (s.Position - victimPos).Magnitude
		local dm = self.pos and (s.Position - self.pos).Magnitude or 99
		if dm > 18 and dv < bd then
			best, bd = s, dv
		end
	end
	return best
end

------------------------------------------------------------------ the grab
function M:_Grab(victim)
	local m = self.model
	local p = victim.p
	self.state = 'Grab'
	self.grabAt = os.clock()
	self.victim = p
	local face = flat(victim.pos - self.pos)
	local yaw = face.Magnitude > 0.01 and math.atan2(-face.X, -face.Z) or self.yaw
	self:_Publish(self.pos, yaw, 0)
	m:SetAttribute('MartyGrabUserId', p.UserId)
	m:SetAttribute('MartyGrabAt', now())
	p:SetAttribute('EHMartyGrabbed', true)
	self:_Set('Grab')
	task.delay(GRAB_SECONDS, function()
		if self.state == 'Done' or self.stopped then
			return
		end
		-- (Dec 4) a victim who left mid-grab skips only their own wake-up: Marty still lets go and moves on, or he
		-- would stay in Grab for the rest of the floor (Step skips Grab)
		local c = p.Parent and p.Character
		local r = c and c:FindFirstChild('HumanoidRootPart')
		local spot = r and self:_WakeSpot(r.Position)
		if r and spot then
			-- you come to on the floor of a nearby room
			local look = flat(spot.CFrame.LookVector)
			if look.Magnitude < 0.1 then
				look = Vector3.new(0, 0, -1)
			end
			c:PivotTo(CFrame.lookAt(spot.Position + Vector3.new(0, 3, 0), spot.Position + Vector3.new(0, 3, 0) + look))
			r.AssemblyLinearVelocity = Vector3.zero
			local t = now()
			p:SetAttribute('EHKnockStyle', nil)
			p:SetAttribute('EHKnockedAt', t)
			p:SetAttribute('EHKnockedUntil', t + KNOCK_SECONDS)
			-- your torch was knocked out of your hand: it lies on the floor beside you
			p:SetAttribute('EHLightBlocked', true)
			for _, rec in self.torches do
				if not rec.owner then
					rec.owner = p
					local side = Vector3.new(math.cos(p.UserId % 7), 0, math.sin(p.UserId % 7)) * 2.2
					rec.model:PivotTo(
						CFrame.new(spot.Position + side + Vector3.new(0, 0.17, 0))
							* CFrame.Angles(0, (p.UserId % 13) * 0.4, math.rad(90))
					)
					if self.context.SetInteractionEnabled then
						self.context.SetInteractionEnabled(rec.id, true)
					end
					break
				end
			end
		end
		p:SetAttribute('EHMartyGrabbed', nil)
		m:SetAttribute('MartyGrabUserId', nil)
		-- he is gone for a while, then stands at the far end of a hall again
		self.state = 'Away'
		self.awayUntil = os.clock() + AWAY_SECONDS
		self:_Set('Hidden')
	end)
end

------------------------------------------------------------------ the final chase
-- the lift and its doorway, with a margin: Marty never sets foot in there (ElevatorPolicy's cabin box, doors on -Z)
-- (Dec 24, Ryan: 'if not everyone is in the elevator Marty can go in the elevator and still get you') liftFree: while somebody
-- is still outside there is no line, he may run straight in (set every chase step, see THE LIFT SCENE)
local liftFree = false
local function nearLift(feet)
	if liftFree then
		return false
	end
	return math.abs(feet.X) < 9.5 and feet.Z > -8 - LIFT_GUARD and feet.Y > 12 and feet.Y < 34
end
-- (Dec 4 c, Ryan: 'make an animation where he bangs on the elevator door') the lift's DoorState (ElevatorService sets it
-- on the cabin): once the doors are shutting on the crew he steps up and POUNDS on them (state 'Bang', clients play
-- Utilities.MartyAnim.Bang) until they open again or the lift leaves
-- (Dec 23b, Ryan: 'if all players make it on time in the elevator before getting caught do loud banging noises and him
-- physically banging on the elevator door as it closes and you depart') the whole crew alive and in: one plan of uneven
-- blows for everybody, on server time ({seconds after the first, weight, fist}); the last heavy one lands as the lift starts
-- to move, then two muffled ones (M) fall away above. Utilities.MartyLiftBang plays it from the cabin.
-- (Dec 23e) timed on the doors: until 1.2 s the gap is too wide to hit anything, so he glares in, then both fists catch the
-- closing leaves (B), one flat palm (P) with his face in the gap, one shoulder (S) as it shuts; the rest on the shut doors
local BANG_PLANS = {
	{ { 1.34, 0.95, 'B' }, { 1.61, 0.8, 'P' }, { 1.9, 1.15, 'S' }, { 2.42, 0.75, 'L' }, { 2.68, 0.85, 'R' }, { 3.65, 1.3, 'B' } },
	{ { 1.36, 1.05, 'B' }, { 1.74, 1.15, 'S' }, { 2.3, 0.75, 'P' }, { 2.75, 0.8, 'R' }, { 2.98, 0.8, 'L' }, { 3.65, 1.3, 'B' } },
	{ { 1.36, 0.9, 'B' }, { 1.63, 0.8, 'P' }, { 1.92, 1.1, 'S' }, { 2.5, 1.0, 'B' }, { 3.0, 0.75, 'L' }, { 3.65, 1.3, 'B' } },
}
local LOOK_SECONDS, LOOK_IN, LOOK_WITHIN = 1.5, 0.95, 42 -- at the lift: how long he looks in, then away; how near he must be
local BANG_LAST = 3.65 -- the last heavy blow, seconds after the doors start to close (they take 2)
local BANG_AFTER = { { 0.6, 0.8, 'M' }, { 1.15, 0.6, 'M' } }
local BANG_Z = -8 - 2.45 -- his feet: an arm's length from the door leaves (they close on z = -8, facing -Z)
local liftCabin = nil
local function liftDoorState()
	if not (liftCabin and liftCabin.Parent) then
		liftCabin = nil
		local rt = workspace:FindFirstChild('Runtime')
		if rt then
			for _, d in rt:GetDescendants() do
				if d:GetAttribute('DoorState') ~= nil then
					liftCabin = d
					break
				end
			end
		end
	end
	return liftCabin and liftCabin:GetAttribute('DoorState')
end
-- (Dec 23b) everybody still in the run is standing and in the lift
function M:_AllSafe()
	local n = 0
	for _, p in self.context.GetPlayers() do
		local r = p.Character and p.Character:FindFirstChild('HumanoidRootPart')
		local life = p:GetAttribute('EHLifeState')
		if not r or life == 'Dead' or life == 'Downed' or p:GetAttribute('EHMartyKillAt') or not inCabin(r.Position) then
			return false
		end
		n += 1
	end
	return n > 0
end
function M:_PlanBang(spot)
	local cabin = liftCabin
	if not cabin then
		return
	end
	local t0 = cabin:GetAttribute('DoorStartedAt') or now()
	local plan = BANG_PLANS[math.random(1, #BANG_PLANS)]
	-- the first blow lands when he gets there; if he is far off, the first ones are left out, never moved past the end
	local arrive = (now() - t0) + math.max(0.4, flat(spot - self.pos).Magnitude / CHASE_SPEED + math.max(0, CHASE_SPEED - (self.pace or 0)) / RUN_ACC * 0.5 + 0.25)
	local last = plan[#plan][1]
	local shift = math.max(BANG_LAST - last, 0)
	local out = {}
	for i, h in plan do
		local t = h[1] + shift
		if t >= arrive or i >= #plan - 2 then
			table.insert(out, string.format('%.2f:%.2f:%s', t, h[2], h[3]))
		end
	end
	for _, h in BANG_AFTER do
		table.insert(out, string.format('%.2f:%.2f:%s', BANG_LAST + h[1], h[2], h[3]))
	end
	cabin:SetAttribute('MartyBangPlan', table.concat(out, ','))
	cabin:SetAttribute('MartyBangAt', t0)
	self.bangSet = true
	task.delay(12, function()
		if cabin.Parent and cabin:GetAttribute('MartyBangAt') == t0 then
			cabin:SetAttribute('MartyBangAt', nil)
			cabin:SetAttribute('MartyBangPlan', nil)
		end
	end)
end
function M:_DropBang()
	if self.bangSet then
		self.bangSet = nil
		if liftCabin then
			liftCabin:SetAttribute('MartyBangAt', nil)
			liftCabin:SetAttribute('MartyBangPlan', nil)
		end
	end
end
-- can Marty see this crew member? eyes to their head, nothing solid between (other people do not block him)
local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude
sightParams.RespectCanCollide = true
local function canSee(self, c)
	local eye = self.pos + Vector3.new(0, 7, 0)
	local head = c.pos + Vector3.new(0, 1.5, 0)
	local d = head - eye
	if d.Magnitude > SIGHT_RANGE then
		return false
	end
	local ex = {}
	for _, p in self.context.GetPlayers() do
		if p.Character then
			table.insert(ex, p.Character)
		end
	end
	sightParams.FilterDescendantsInstances = ex
	return workspace:Raycast(eye, d, sightParams) == nil
end
local function seenByAnyone(point, ignore)
	local okD, Dir = pcall(require, game.ServerScriptService.GameServer.Services.MartyDirector)
	return okD and Dir.Seen and Dir.Seen(point, ignore) or false
end
function M:_ChaseSpawn(minD)
	local list = self.root and self.root:FindFirstChild('ChaseSpawns')
	local crew = self:_Players()
	local best, bd = nil, math.huge
	for _, sp in list and list:GetChildren() or {} do
		local d = math.huge
		for _, c in crew do
			d = math.min(d, (c.pos - sp.Position).Magnitude)
		end
		if d >= (minD or 18) and d < bd and not self:_AnyoneSees(sp.Position) then
			best, bd = sp, d
		end -- (Nov 24 c: strict sight, any direction)
	end
	return best or self:_NearSpawn() or self:_FarSpawn()
end
-- (Nov 25 f) the core hunt, driven by Level4Floor:_RebootStep: out = someone standing is outside the core room
function M:CoreWatch(out)
	if self.state ~= 'Dark' then
		return
	end
	if not out then
		self.outSince = nil
		return
	end
	self.outSince = self.outSince or os.clock()
	if os.clock() - self.outSince < HUNT_DELAY or os.clock() < (self.huntCool or 0) then
		return
	end
	local sp = self:_HuntSpawn()
	if not sp then
		return
	end
	self.coreHunt = true
	self.state = 'Chase'
	self.chaseAt = os.clock()
	self.path = nil
	self.repath = 0
	self.computing = false
	self.hunt = nil
	self.model:SetAttribute('MartyGlow', true) -- (his eyes burn: you see him coming in the dark)
	local face = sp.face
	self:_Snap()
	self:_Publish(sp.pos, math.atan2(-face.X, -face.Z), 0)
	self:_Set('Chase')
	self.model:SetAttribute('HuntAt', now())
end
-- (Nov 26, Ryan: 'if a player goes out he should spawn in an area where no players can see him, in the back, and then
-- start to run towards them') a floor spot nobody can see, 26-75 studs from the nearest crew member, BEHIND whoever
-- is out of the core room if there is one (else the nearest such spot)
function M:_HuntSpawn()
	if not self.root then
		return nil
	end
	local list = {}
	for _, fn in { 'ChaseSpawns', 'Spawns', 'WakeSpots' } do
		local f = self.root:FindFirstChild(fn)
		if f then
			for _, x in f:GetChildren() do
				if x:IsA('BasePart') and x.Name ~= 'Wake_Locker' then
					table.insert(list, x)
				end
			end
		end
	end
	local crew = self:_Players()
	if #crew == 0 then
		return nil
	end
	local target = nil
	for _, c in crew do
		if not self.floor:_InCore(c.p) then
			target = c
			break
		end
	end
	target = target or crew[1]
	local r = target.p.Character and target.p.Character:FindFirstChild('HumanoidRootPart')
	local look = r and flat(r.CFrame.LookVector) or Vector3.zAxis
	look = look.Magnitude > 0.1 and look.Unit or Vector3.zAxis
	local best, bs = nil, math.huge
	-- (Dec 5, Ryan: 'spawn him in the middle where nobody can see him, not behind you - only RARELY behind, like 1 in 10')
	-- a spot nobody can see, at a MIDDLE distance (~45 studs: far enough to run, near enough to matter), ahead of or
	-- beside whoever is out; one hunt in ten he comes from behind instead
	local fromBehind = math.random() < 0.1
	for _, s in list do
		local d = math.huge
		for _, c in crew do
			d = math.min(d, (c.pos - s.Position).Magnitude)
		end
		if d >= 26 and d <= 75 and not self:_AnyoneSees(s.Position) then
			local rel = flat(s.Position - target.pos)
			local dot = rel.Magnitude > 0.1 and look:Dot(rel.Unit) or 0
			local dir
			if fromBehind then
				dir = dot < -0.35 and 0 or dot < 0.2 and 60 or 120
			else
				dir = dot > 0.35 and 0 or dot > -0.2 and 25 or 400
			end
			local score = math.abs(d - 45) + dir
			if score < bs then
				best, bs = s, score
			end
		end
	end
	if not best then
		return nil
	end
	return {
		pos = best.Position,
		face = flat(target.pos - best.Position).Magnitude > 0.1 and flat(target.pos - best.Position).Unit
			or Vector3.zAxis,
	}
end
-- (Nov 26, Ryan: 'checkpoints - not just restarting') a revive (ReviveService) stands you up here: the core room,
-- from the moment the restart begins (and through the final chase)
function M:SetCheckpoint()
	pcall(function()
		local z = Refs.Find(self.model, 'RebootZone')
		if not z then
			return
		end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = { self.model }
		local hit = workspace:Raycast(z.Position + Vector3.new(0, 2, 0), Vector3.new(0, -20, 0), rp)
		local y = hit and hit.Position.Y + 3 or z.Position.Y
		local face = flat(-z.CFrame.LookVector)
		if face.Magnitude < 0.1 then
			face = Vector3.new(0, 0, 1)
		end
		local at = Vector3.new(z.Position.X, y, z.Position.Z)
		self.model:SetAttribute('ReviveCheckpoint', CFrame.lookAt(at, at + face.Unit))
	end)
end
function M:FinalChase()
	-- (Nov 26, Ryan: 'checkpoints - respawn getting chased by him in the fuse room right after the cutscene') from here a
	-- revive (ReviveService) stands you up in the core room, and he comes for you again
	self:SetCheckpoint()
	self.finalChase = true
	self.coreHunt = false
	if self.state == 'Chase' or self.state == 'Kill' then
		self.model:SetAttribute('ChaseAt', now())
		return
	end
	local sp = self:_ChaseSpawn()
	if not sp then
		return
	end
	self.state = 'Chase'
	self.chaseAt = os.clock()
	self.path = nil
	self.repath = 0
	self.computing = false
	local look = sp.CFrame.LookVector
	self:_Snap()
	self:_Publish(sp.Position, math.atan2(-look.X, -look.Z), 0)
	self:_Set('Chase')
	self.model:SetAttribute('ChaseAt', now())
end
-- (Nov 22 e, Ryan: 'Marty shall hold them by their neck so other people can see - include that in the cutscene; once
-- the player is down he should get back to chasing others, SMOOTH; a revival system like Fortnite')
-- THE CATCH, seen by everyone: he takes you by the neck in his right hand and lifts you off the floor at arm's length
-- (Hold1), you hang there kicking, then he draws you in to his face (Hold2). Only YOU see his smirk and his mouth
-- (Utilities.MartyDeathCut). Then he drops you - you are DOWN (SurvivalService: 30 s for a teammate to hold E and
-- revive you) - and he glitches out for DOWN_AWAY s before he comes for the others (R57). If that was your death he
-- turns straight back to the chase.
-- Where the neck sits in his hand, in his feet frame (studs; X = his right, -Z = ahead), measured on the rig:
local HOLD_NECK = { Vector3.new(1.28, 4.25, -2.88), Vector3.new(1.23, 4.5, -2.8) } -- your root, held (Hold1 / Hold2)
local HOLD_IN = 1.15 -- (Nov 26 b: = MartyDeathCut T_PULL) seconds into the catch when he draws you in (Nov 24: quicker, matches MartyDeathCut T_PULL)
-- (R62) where the body is put down: under his hand if a body fits there with nothing between it and where the player
-- stood, else that spot itself, else the nearest free floor a step or two from it (a teammate has to reach them)
local function dropSpot(hand, stood, floorY, characters)
	local over = OverlapParams.new()
	over.FilterType = Enum.RaycastFilterType.Exclude
	over.FilterDescendantsInstances = characters
	over.RespectCanCollide = true
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Exclude
	ray.FilterDescendantsInstances = characters
	ray.RespectCanCollide = true
	-- the floor they stood on (they may be on a landing above him, or in mid-jump)
	local below = workspace:Raycast(stood, Vector3.new(0, -14, 0), ray)
	local bodyY = (if below then below.Position.Y else floorY) + 3
	local from = Vector3.new(stood.X, bodyY, stood.Z)
	local function free(x, z)
		local under = workspace:Raycast(Vector3.new(x, bodyY, z), Vector3.new(0, -5, 0), ray)
		if not under then
			return nil
		end
		local at = Vector3.new(x, under.Position.Y + 3, z)
		if
			#workspace:GetPartBoundsInBox(CFrame.new(at + Vector3.new(0, 0.3, 0)), Vector3.new(1.8, 3.2, 1.8), over) > 0
		then
			return nil
		end
		local way = at - from
		return if way.Magnitude < 0.05 or not workspace:Raycast(from, way, ray) then at else nil
	end
	local spot = free(hand.X, hand.Z) or free(stood.X, stood.Z)
	if spot then
		return spot
	end
	for _, reach in { 1.5, 3, 4.5, 6 } do
		for i = 0, 11 do
			local a = i * math.pi / 6
			spot = free(stood.X + math.cos(a) * reach, stood.Z + math.sin(a) * reach)
			if spot then
				return spot
			end
		end
	end
	return from
end
function M:_Kill(victim)
	self:_SceneClear()
	self:_SceneRate(1)
	local m = self.model
	local p = victim.p
	local c = p.Character
	local r = c and c:FindFirstChild('HumanoidRootPart')
	if not r then
		return
	end
	self.state = 'Kill'
	self.killAt = os.clock()
	local f = flat(r.Position - self.pos)
	if f.Magnitude < 0.1 then
		f = Vector3.new(0, 0, -1)
	end
	f = f.Unit
	local rv = f:Cross(Vector3.yAxis)
	local floorY = self.pos.Y
	-- he steps in so his hand is at your neck (never through a wall: if there is no room he takes you where he is)
	local mp = Vector3.new(r.Position.X, floorY, r.Position.Z) - f * 2.88 - rv * 1.28
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = {}
	for _, pl in self.context.GetPlayers() do
		if pl.Character then
			table.insert(ex, pl.Character)
		end
	end
	rp.FilterDescendantsInstances = ex
	lineReady(self)
	if workspace:Raycast(self.pos + Vector3.new(0, 3, 0), (mp - self.pos), rp) or not walkLine(self.pos, mp, 1.2) then
		mp = self.pos -- (Dec 23e: nor into the desk between you)
	end
	local yaw = math.atan2(-f.X, -f.Z)
	local frame = CFrame.lookAt(mp, mp + f)
	local function held(i)
		local o = HOLD_NECK[i]
		return frame * Vector3.new(o.X, o.Y, o.Z)
	end
	self:_Publish(mp, yaw, 0) -- (R62) no _Snap: every screen eases him the last step in
	local t0 = now()
	m:SetAttribute('MartyKillAt', t0)
	m:SetAttribute('MartyKillUserId', p.UserId)
	-- (R54) the lift, the hold and the drop are drawn by every screen (ClientMotion); written here each frame they
	-- arrived in network steps. The server only puts the body on the floor once the drop is over.
	local a, b = held(1), held(2)
	local ground = dropSpot(b, r.Position, floorY, ex)
	local groundFrame = CFrame.lookAt(ground, ground - f)
	Motion.Hold(p, {
		a = CFrame.lookAt(a, a - f),
		b = CFrame.lookAt(b, b - f),
		ground = groundFrame,
		pullAt = HOLD_IN,
		dropAt = KILL_SECONDS,
	})
	r.Anchored = true
	p:SetAttribute('EHMartyHeldAt', t0)
	p:SetAttribute('EHMartyKillAt', t0)
	self:_Set('Kill')
	-- you: anchored, facing him, lifted by the neck (a smooth rise), drawn in, and at the end dropped to the floor
	task.spawn(function()
		-- still this catch: same body, same floor. Anything else lets go without the drop or the damage
		local function holding()
			return not self.stopped
				and self.state == 'Kill'
				and p.Parent ~= nil
				and r.Parent ~= nil
				and p.Character == c
		end
		while holding() and now() - t0 < KILL_SECONDS + Motion.DROP do
			task.wait()
		end
		local caught = holding()
		if caught then
			r.CFrame = groundFrame
		end
		p:SetAttribute('EHMartyHeldAt', nil)
		Motion.Release(p)
		local ok, code = false, 'NoContext'
		if caught then
			-- (R57, Chinmay: 'reinstate the revive on that floor') you go DOWN, not dead (was Dec 4 c: straight to the
			-- death screen). Alone, with nobody left standing, or already revived once on this floor, it is still death
			-- (SurvivalService.Damage): the death screen / Extra Life, once he has moved off (Floors.ReviveSpot)
			if self.context.Damage then
				ok, code = self.context.Damage({
					targetUserId = p.UserId,
					sourceId = 'MartyF4',
					damageType = 'Attack',
					lethal = true,
					bypassDowned = false,
				})
			end
			if not ok then
				warn('[ElevatorHorror] Marty catch not applied: ' .. tostring(code))
			end
		end
		if r.Parent and not self.stopped then
			r.Anchored = false -- (Stop lets go of them itself)
		end
		p:SetAttribute('EHMartyKillAt', nil)
		m:SetAttribute('MartyKillUserId', nil)
		-- someone died: straight back to the chase, a breath, then he runs again from right where he stands
		if self.state == 'Kill' and not self.stopped then
			if self.powerBack and not self.finalChase then
				self.state = 'Done'
				self:_Set('Hidden') -- (the core came back mid-catch)
			elseif ok and code == 'Downed' then
				self:_Vanish(DOWN_AWAY) -- (R57) room for a teammate to reach you and hold E
			elseif #self:_Players() == 0 then
				self:_Leave(CHASE_AWAY) -- (Dec 24) nobody is left standing: he is not there any more when they get up again
			elseif nearLift(self.pos) or inCabin(self.pos + Vector3.new(0, 3, 0)) then
				self:_Vanish() -- (Dec 24: never left standing in the lift)
			else
				self.state = 'Chase'
				self.chaseAt = os.clock() - CHASE_HOLD
				self.path = nil
				self.repath = 0
				self.hunt = nil
				self.noCatchUntil = os.clock() + 1
				self:_Set('Chase')
			end
		end
	end)
end
-- (Dec 24, Ryan: 'when I respawned Marty didn't chase me anywhere, he was in the elevator') gone, all of it: hidden first, then
-- really somewhere else, with a clean slate for the next chase. Every way out of a catch comes through here
function M:_Leave(awayFor, keepScene)
	self.state = 'ChaseAway'
	self.awayUntil = os.clock() + awayFor
	self:_Set('Hidden')
	if not keepScene then
		self:_SceneClear()
	end
	self:_SceneRate(1)
	self.path, self.hunt, self.prowl, self.roam, self.look, self.steer, self.boxed = nil, nil, nil, nil, nil, nil, nil
	self.slowUsed, self.slowLeft, self.repath, self.noRouteFor, self.overAt = 0, nil, 0, 0, nil
	table.clear(self.noWay)
	self.model:SetAttribute('MartyLook', nil)
	local f = self.root and self.root:FindFirstChild('ChaseSpawns')
	local park = f and f:FindFirstChildWhichIsA('BasePart')
	if park then
		self:_Snap()
		self:_Publish(park.Position, self.yaw or 0, 0)
	end
end
-- where he comes from after he was gone: round a corner nobody can see, near enough to be on them soon, far enough to run
local NO_ROUTE = { Wake_Locker = true, Spawn_SpineN = true, ChaseSpawn_East = true }
function M:_ReturnSpawn()
	local crew, best, score = self:_Players(), nil, math.huge
	for _, fn in { 'Spawns', 'WakeSpots', 'ChaseSpawns' } do
		local f = self.root and self.root:FindFirstChild(fn)
		for _, s in f and f:GetChildren() or {} do
			if s:IsA('BasePart') and not NO_ROUTE[s.Name] and not nearLift(s.Position) then
				local d = math.huge
				for _, c in crew do
					d = math.min(d, (c.pos - s.Position).Magnitude)
				end
				if d >= 38 and d <= 130 and math.abs(d - 60) < score and not self:_AnyoneSees(s.Position) then
					best, score = s, math.abs(d - 60)
				end
			end
		end
	end
	return best or self:_ChaseSpawn(30)
end
function M:_Vanish(awayFor)
	-- a soft dissolve right where he stands (clients: 'Vanish'), then he is away and comes again out of sight
	self.state = 'Vanish'
	self.awayFor = awayFor -- (nil: the usual CHASE_AWAY / HUNT_COOL)
	self.vanishAt = os.clock()
	self.path = nil
	self.hunt = nil
	self.model:SetAttribute('MartyVanishAt', now())
	self:_Publish(self.pos, self.yaw, 0)
	self:_Set('Vanish')
end
------------------------------------------------------------------ THE LIFT SCENE (Dec 24, Ryan)
-- 'after everyone gets to the elevator Marty moves in slow motion; if you don't interact with the elevator on time he comes in
-- and grabs all of you at once; if closed then he speeds back up and bangs on the door; even if he's right next to them give
-- them enough time to hold down the button, as long as they all go'
--   (nothing)  somebody standing is still outside: the lift is not safe, he runs in like anywhere else (liftFree)
--   Slow       everybody standing is in, doors open: his time runs slow, theirs does not. SCENE.WINDOW s, whatever his distance
--   Closed     they pressed: his time snaps back and he hits the doors (the Bang branch below)
--   Grab       they did not: he bursts in and takes everyone at once, through the same death as any catch
-- For the screens (Utilities.LiftScene), on the floor model: LiftScene, LiftSceneAt, LiftSceneEnd, LiftSceneRate, LiftGrabAt.
-- Any error, or a crew member lying down (the lift does not leave without them), and it is the plain chase with the line at
-- the lift again.
local SCENE = {
	WINDOW = 7, -- s: the button's hold is 1 s
	STABLE = 0.25, -- s everybody has to be in
	BACK_MIN = 3, -- s: at least this much is left when they step out and in again
	TOTAL = 14, -- s of slow motion in one chase, all together
	RATE = { 0.18, 0.45 }, -- his time rate: close by / far off (his ground speed goes with it, so his feet do not slide)
	WAIT = 12, -- s: the longest they stand in there before it begins, wherever he is
	AFTER = 0.8, -- s after it breaks off before he can catch anyone
	RUSH = 0.7, -- s from the burst to the moment he has them
	ARM = 3, -- studs: as near as he comes in slow motion
	DOOR_Z = -9.4, -- the doorway he is making for
}
local function grabLength()
	local ok, len = pcall(function()
		return require(game.ReplicatedStorage.Game.Shared.Utilities.LiftScene).GRAB_LEN
	end)
	return ok and type(len) == 'number' and math.clamp(len, 1, 6) or 3
end
function M:_SetScene(scene)
	local m = self.model
	self.scene, self.sceneAt = scene, now()
	m:SetAttribute('LiftSceneAt', self.sceneAt)
	if scene ~= 'Slow' then
		self.sceneEnd, self.sceneHold = nil, nil
		m:SetAttribute('LiftSceneEnd', nil)
	end
	if scene ~= 'Grab' then
		self.grab = nil
		m:SetAttribute('LiftGrabAt', nil)
	end
	m:SetAttribute('LiftScene', scene)
end
function M:_SceneRate(rate)
	rate = math.floor(rate * 1000 + 0.5) / 1000
	self.rate = rate
	if self.model:GetAttribute('LiftSceneRate') ~= rate then
		self.model:SetAttribute('LiftSceneRate', rate)
	end
end
-- it is over, or broken: whoever the grab holds is let go, and it is the plain chase
function M:_SceneClear()
	for _, v in self.grab and self.grab.held or {} do
		if v.r.Parent then
			v.r.Anchored = false
		end
	end
	if self.scene then
		self:_SetScene(nil)
	end
	self.allSince, self.pull = nil, nil
end
-- the crew and the cabin: 'all' in, somebody 'out', 'downed' (the lift will not leave), nobody standing (nil)
function M:_LiftCrew()
	local list, out, down = {}, false, false
	for _, p in self.context.GetPlayers() do
		local life = p:GetAttribute('EHLifeState')
		local c = p.Character
		local r = c and c:FindFirstChild('HumanoidRootPart')
		if life == 'Downed' then
			down = true
		elseif life ~= 'Dead' then
			if r and not p:GetAttribute('EHMartyKillAt') and inCabin(r.Position) then
				table.insert(list, { p = p, c = c, r = r, pos = r.Position })
			else
				out = true
			end
		end
	end
	if out then
		return 'out', list
	elseif down then
		return 'downed', list
	end
	return #list > 0 and 'all' or nil, list
end
-- the lift button is refused while he is in there taking someone (ElevatorService asks)
function M:LiftBusy()
	return self.scene == 'Grab'
		or (self.state == 'Kill' and self.finalChase and self.pos ~= nil and inCabin(self.pos + Vector3.new(0, 3, 0)))
		or false
end
-- somebody has the button down: until when it can still count (nil: nobody)
local function holdingUntil(list)
	local till = nil
	for _, c in list do
		if c.p:GetAttribute('EHInteractionState') == 'Holding' and c.p:GetAttribute('EHActiveInteraction') == 'ElevatorClose' then
			local at, len = c.p:GetAttribute('EHInteractionStarted'), c.p:GetAttribute('EHInteractionDuration')
			if type(at) == 'number' then
				till = math.max(till or 0, at + (type(len) == 'number' and math.clamp(len, 0.5, 4) or 1) + 0.5)
			end
		end
	end
	return till
end
function M:_StartGrab(list)
	local mid = Vector3.zero
	for _, c in list do
		mid += c.pos / #list
	end
	-- where he ends up: an arm's length on the doorway side of them
	lineReady(self)
	local hit = workspace:Raycast(list[1].pos, Vector3.new(0, -8, 0), lineParams)
	mid = Vector3.new(mid.X, hit and hit.Position.Y or list[1].pos.Y - 3, mid.Z)
	local from = flat(Vector3.new(math.clamp(self.pos.X, -1.2, 1.2), 0, SCENE.DOOR_Z) - mid)
	local spot = mid + (from.Magnitude > 0.1 and from.Unit or Vector3.new(0, 0, -1)) * 2.9
	spot = Vector3.new(math.clamp(spot.X, -5.5, 5.5), mid.Y, math.clamp(spot.Z, -7.5, 5))
	-- (every screen draws its own him from here on; this one only has to be with them)
	local start = self.pos.Z < SCENE.DOOR_Z - 12 and Vector3.new(math.clamp(self.pos.X, -1.2, 1.2), self.pos.Y, SCENE.DOOR_Z - 12)
		or self.pos
	self:_SetScene('Grab')
	local g = { from = start, to = spot, mid = mid, at = self.sceneAt + SCENE.RUSH, long = grabLength() }
	self.grab = g
	self.path, self.roam, self.prowl, self.hunt, self.look = nil, nil, nil, nil, nil
	self.model:SetAttribute('LiftGrabAt', g.at)
	-- (whatever happens - a suspended run, an error - nobody stays held)
	task.delay(SCENE.RUSH + g.long + 8, function()
		if self.grab == g and not self.stopped then
			self:_SceneClear()
		end
	end)
end
function M:_GrabStep(dt)
	local g, t = self.grab, now()
	self:_SceneRate(math.min(1, (self.rate or 1) + dt * 6))
	if not g.held then
		if liftDoorState() ~= 'Open' then
			return false -- (the button went through in the very same moment: _LiftStep makes it Closed)
		end
		local u = math.clamp((t - self.sceneAt) / SCENE.RUSH, 0, 1)
		local pos = g.from:Lerp(g.to, u * (0.35 + 0.65 * u))
		local face = flat(g.mid - pos)
		local yaw = self.yaw
		if face.Magnitude > 0.1 then
			yaw += math.clamp(wrap(math.atan2(-face.X, -face.Z) - yaw), -14 * dt, 14 * dt)
		end
		self:_Publish(pos, yaw, math.min(30, flat(pos - self.pos).Magnitude / dt))
		self:_Set('Chase')
		if t < g.at then
			return true
		end
		-- contact: everyone who is standing in here at that moment (someone just revived cannot be taken yet)
		g.held = {}
		local _, list = self:_LiftCrew()
		for _, v in list do
			if not protected(v.p) then
				v.r.Anchored = true
				table.insert(g.held, v)
			end
		end
		if #g.held == 0 then
			self:_SceneClear()
			self.noCatchUntil = os.clock() + SCENE.AFTER
			return false
		end
		return true
	end
	self:_Publish(self.pos, self.yaw, 0)
	if t < g.at + g.long then
		return true
	end
	-- the same death as any other catch, all of them in one step. When nobody is left standing they are dead at once (as the
	-- last one of a crew always is): not 'down, waiting for a teammate' for the ones who happened to be first
	local held, taken = g.held, {}
	for _, v in held do
		local life = v.p:GetAttribute('EHLifeState')
		if v.p.Parent and v.p.Character == v.c and v.r.Parent and life ~= 'Dead' and life ~= 'Downed' then
			taken[v.p] = true
		end
	end
	local left = false
	for _, p in self.context.GetPlayers() do
		local life = p:GetAttribute('EHLifeState')
		if not taken[p] and life ~= 'Dead' and life ~= 'Downed' then
			left = true
		end
	end
	for p in taken do
		-- (when the scare began, for ReviveService: it has played out, Extra Life need not wait again. Long past, so no
		-- screen starts its own single catch for it)
		p:SetAttribute('EHMartyKillAt', t - 5)
		local ok, code = false, 'NoContext'
		if self.context.Damage then
			ok, code = self.context.Damage({
				targetUserId = p.UserId,
				sourceId = 'MartyF4',
				damageType = 'Attack',
				lethal = true,
				bypassDowned = not left,
			})
		end
		if not ok then
			warn('[ElevatorHorror] Marty lift grab not applied: ' .. tostring(code))
		end
		task.delay(0.4, function()
			if p.Parent then
				p:SetAttribute('EHMartyKillAt', nil)
			end
		end)
	end
	for _, v in held do
		if v.r.Parent then
			v.r.Anchored = false
		end
	end
	g.held, g.done = {}, t
	-- gone behind the black, and he comes again for whoever gets up
	self:_Leave(left and DOWN_AWAY or CHASE_AWAY + 1, true)
	task.delay(1, function()
		if self.grab == g and not self.stopped then
			self:_SceneClear()
		end
	end)
	return true
end
-- one step in slow motion: he makes for the doorway so that he is there when the window ends
function M:_SlowStep(dt, list)
	lineReady(self)
	local left = math.max(0.3, self.sceneEnd - now())
	local near, nd = list[1], math.huge
	for _, c in list do
		local d = flat(c.pos - self.pos).Magnitude
		if d < nd then
			near, nd = c, d
		end
	end
	local door = Vector3.new(math.clamp(self.pos.X, -1.2, 1.2), self.pos.Y, SCENE.DOOR_Z)
	local aim, v, room
	if nd < SCENE.ARM + 2 or self.pos.Z > SCENE.DOOR_Z - 0.4 then
		-- beside them or inside already: he hangs there, one long step
		aim, room = Vector3.new(near.pos.X, self.pos.Y, near.pos.Z), nd - SCENE.ARM
		v = room > 0 and math.min(0.6, room / left) or 0
	else
		local rem
		if walkLine(self.pos, door, BODY_MIN) then
			aim, rem = door, flat(door - self.pos).Magnitude
		else
			if not self.slowRoute and not self.computing then
				self.slowRoute, self.computing = true, true
				task.spawn(function()
					local ok, route = pcall(self._Path, self, self.pos, door, true)
					self.computing = false
					if ok and route and self.scene == 'Slow' then
						self.path, self.wp = route, joinAt(self, route)
					end
				end)
			end
			aim = self.path and self:_Aim()
			if aim then
				rem = flat(aim - self.pos).Magnitude
				for i = self.wp + 1, #self.path do
					rem += flat(self.path[i] - self.path[i - 1]).Magnitude
				end
			end
		end
		if not aim then
			aim, rem = self.pos + heading(self.yaw) * 4, 20
			if not walkLine(self.pos, aim, BODY_MIN) then
				rem = 0
			end
		end
		room, v = rem, math.min(rem / left, SCENE.RATE[2] * CHASE_SPEED)
	end
	-- his clock: down to slow in a third of a second (at once when he is on top of them)
	local want = math.clamp(v / CHASE_SPEED, SCENE.RATE[1], SCENE.RATE[2])
	local rate = (self.rate or 1) + (want - (self.rate or 1)) * (1 - math.exp(-dt * (nd < 9 and 30 or 9)))
	self:_SceneRate(rate)
	local k = math.min(v / CHASE_SPEED + math.max(0, rate - want), math.max(0, room) / (CHASE_SPEED * dt))
	self.pace = CHASE_SPEED
	local pos, yaw = self.pos, self.yaw
	if k > 0.001 then
		pos, yaw = self:_Run(dt * k, aim, CHASE_SPEED)
		self.boxed = nil
	else
		local face = flat(near.pos - self.pos)
		if face.Magnitude > 0.3 then
			yaw += math.clamp(wrap(math.atan2(-face.X, -face.Z) - yaw), -4 * rate * dt, 4 * rate * dt)
		end
	end
	self:_Publish(pos, yaw, flat(pos - self.pos).Magnitude / dt)
	self.pace = CHASE_SPEED * rate
	self:_Set('Chase')
end
-- every chase step, first. true: he is done for this step
function M:_LiftStep(dt)
	liftFree, self.liftOpen = false, false
	if self.scene == 'Grab' and self.grab and self.grab.done then
		return false -- (the last second of it, behind the black)
	end
	if self.state ~= 'Chase' or not self.finalChase or self.coreHunt or self.sceneOff then
		self:_SceneClear()
		self:_SceneRate(1)
		return false
	end
	local t = now()
	if self.sceneSeen and t - self.sceneSeen > 0.6 and self.scene == 'Slow' then
		self.sceneEnd += t - self.sceneSeen -- (the run was held up: their time was not running)
		self.model:SetAttribute('LiftSceneEnd', self.sceneEnd)
	end
	self.sceneSeen = t
	if self.scene == 'Grab' and self:_GrabStep(dt) then
		return true
	end
	local door = liftDoorState()
	local who, list = self:_LiftCrew()
	local shut = door == 'Closing' or door == 'Closed'
	if self.scene == 'Closed' and not shut then
		self:_SceneClear() -- (someone stepped back into the doorway: the doors open again)
	elseif self.scene ~= 'Closed' and shut and who == 'all' then
		self:_SetScene('Closed')
		self.path, self.roam, self.prowl, self.allSince = nil, nil, nil, nil
	end
	if self.scene == 'Closed' then
		self:_SceneRate(math.min(1, (self.rate or 1) + dt / 0.3))
		-- still in the doorway or inside: he is dragged back out before the leaves meet, facing them all the way
		if self.pos.Z > BANG_Z + 0.4 and math.abs(self.pos.X) < 9.5 and (self.pull or door == 'Closing') then
			if not self.pull then
				local out = Vector3.new(math.clamp(self.pos.X, -0.6, 0.6), self.pos.Y, BANG_Z)
				self.pull = { from = self.pos, to = out, t = t, take = math.max(0.45, flat(out - self.pos).Magnitude / 17) }
			end
			local q = self.pull
			local u = math.clamp((t - q.t) / q.take, 0, 1)
			local pos = q.from:Lerp(q.to, u * u * (3 - 2 * u))
			local yaw = self.yaw + math.clamp(wrap(math.pi - self.yaw), -9 * dt, 9 * dt)
			self:_Publish(pos, yaw, -flat(pos - self.pos).Magnitude / dt) -- (backwards)
			self.pace = 0
			self:_Set('Chase')
			return true
		end
		self.pull = nil
		return false
	end
	if self.scene == 'Slow' then
		self.slowUsed = (self.slowUsed or 0) + dt
		if who ~= 'all' or door ~= 'Open' then
			-- somebody stepped out (or left, or went down): his time runs again
			self.slowLeft = math.max(0, self.sceneEnd - t)
			self:_SceneClear()
			self.noCatchUntil = os.clock() + SCENE.AFTER
			self.path, self.repath = nil, 0
		else
			local over = self.sceneEnd
			for _, c in list do
				if protected(c.p) then -- (just revived: their time starts to count when they can be caught)
					over = math.max(over, c.p:GetAttribute('EHProtectionUntil') + 0.1)
				end
			end
			if t >= over - 0.1 and not self.sceneHold then
				-- a hold that is running when the time is up still counts (one of them, not a string of taps)
				self.sceneHold = holdingUntil(list)
			end
			if self.sceneHold and holdingUntil(list) then
				over = math.max(over, self.sceneHold)
			elseif self.sceneHold then
				over = math.min(over, t) -- (they let go)
			end
			if over ~= self.sceneEnd then
				self.sceneEnd = over
				self.model:SetAttribute('LiftSceneEnd', over)
			end
			if t >= over then
				self:_StartGrab(list)
				return self:_GrabStep(dt)
			end
			self:_SlowStep(dt, list)
			return true
		end
	elseif self.scene then
		self:_SceneClear()
	end
	self:_SceneRate(math.min(1, (self.rate or 1) + dt / 0.4))
	-- somebody got up again (a teammate, Extra Life): a new chance, the full time
	local up = 0
	for _, p in self.context.GetPlayers() do
		local life = p:GetAttribute('EHLifeState')
		if life ~= 'Dead' and life ~= 'Downed' then
			up += 1
		end
	end
	if self.upCount and up > self.upCount then
		self.slowUsed, self.slowLeft = 0, nil
	end
	self.upCount = up
	local budget = SCENE.TOTAL - (self.slowUsed or 0)
	local spent = budget < SCENE.BACK_MIN
	-- (Dec 24 c) with the whole crew in it is always one of three: slow, the grab, or doors closing. All his slow time used up:
	-- he comes at full speed, and it is the grab as soon as he is at the doorway (or after WAIT, wherever he got to)
	if who == 'all' and door == 'Open' and spent then
		self.allSince = self.allSince or t
		self.noCatchUntil = os.clock() + 0.3
		local ready = true
		for _, c in list do
			ready = ready and not protected(c.p)
		end
		local near = flat(Vector3.new(0, 0, SCENE.DOOR_Z) - self.pos).Magnitude < 16
		local till = holdingUntil(list)
		if ready and (near or t - self.allSince > SCENE.WAIT) and t - self.allSince > SCENE.BACK_MIN + 0.5 and not (till and till > t and t - self.allSince < SCENE.WAIT + 4) then
			self:_StartGrab(list)
			return self:_GrabStep(dt)
		end
		return false
	end
	if who == 'all' and door == 'Open' and not spent then
		self.allSince = self.allSince or t
		self.noCatchUntil = os.clock() + 0.3
		-- (Dec 24 b) it starts when he is there to be seen (after a respawn he comes from round a corner). Until then he runs
		-- at his normal speed, they are safe in there and the button works
		local far = flat(Vector3.new(0, 0, -8) - self.pos).Magnitude
		local there = far < 34
		for _, c in list do
			there = there or (far < 75 and canSee(self, c)) -- (not a hundred studs off through two windows)
		end
		if (there or t - self.allSince > SCENE.WAIT) and t - self.allSince >= SCENE.STABLE then
			self:_SetScene('Slow')
			self.sceneEnd = t + math.min(budget, self.slowLeft and math.max(SCENE.BACK_MIN, self.slowLeft) or SCENE.WINDOW)
			self.model:SetAttribute('LiftSceneEnd', self.sceneEnd)
			self.allSince, self.slowRoute, self.look, self.prowl, self.roam = nil, nil, nil, nil, nil
			self.model:SetAttribute('MartyLook', nil)
			self:_SlowStep(dt, list)
			return true
		end
	else
		self.allSince = nil
	end
	liftFree = (door == 'Open' or door == 'Opening') and who == 'out'
	if not liftFree and not self.allSince and self.pos.Z > SCENE.DOOR_Z and nearLift(self.pos) then
		self:_Vanish() -- (Dec 24: in there with nobody he may take: he does not stay)
		return true
	end
	self.liftOpen = liftFree
	return false
end
-- (Dec 23e) no route yet: he runs on, the open way that leads nearest to goal
function M:_Roam(dt, goal, speed)
	lineReady(self)
	local to = flat(goal - self.pos)
	local want = to.Magnitude > 0.5 and math.atan2(-to.X, -to.Z) or self.yaw
	local r = self.roam
	self.boxed = nil
	if r and (os.clock() > r.t or not walkLine(self.pos, self.pos + heading(r.yaw) * 3, BODY_MIN)) then
		r = nil
	end
	if not r then
		local cost = math.huge
		for _, far in { 8, 3.5 } do
			for k = 0, 11 do
				local yaw = want + k * math.pi / 6
				local at = self.pos + heading(yaw) * far
				local c = math.abs(wrap(yaw - want)) + 0.6 * math.abs(wrap(yaw - self.yaw))
				if c < cost and not nearLift(at) and walkLine(self.pos, at, BODY_MIN) then
					r, cost = { yaw = yaw, t = os.clock() + 0.5 }, c
				end
			end
			if r then
				break
			end
		end
		self.roam = r
	end
	if not r then
		self:_Publish(self.pos, self.yaw, 0)
		return false
	end
	local pos, yaw, pace = self:_Run(dt, self.pos + heading(r.yaw) * 6, speed)
	if nearLift(pos) then
		self.roam = nil
		pos, pace = self.pos, 0
	end
	self:_Publish(pos, yaw, pace)
	self:_Set('Chase')
	return true
end
-- (Dec 23e) he can't have them right now: he keeps running round them, from one side to another. false: start over
function M:_Prowl(dt, center, speed, near)
	local pr = self.prowl
	if pr and (pr.done or os.clock() > pr.t or flat(center - pr.center).Magnitude > 6) then
		self.prowl, self.path = nil, nil
		return false
	end
	if not pr then
		lineReady(self)
		pr = { center = center, t = os.clock() + 5 }
		self.prowl, self.path = pr, nil
		local from = flat(self.pos - center)
		local a0 = math.atan2(from.Z, from.X)
		for _ = 1, 14 do
			local a = a0 + (0.7 + math.random() * 2) * (math.random() < 0.5 and -1 or 1)
			local r = near + math.random() * 6
			local spot = freeSpot(center.X + math.cos(a) * r, self.pos.Y, center.Z + math.sin(a) * r)
			if spot and math.abs(spot.Y - self.pos.Y) < 3 and not nearLift(spot) then
				pr.spot = spot
				break
			end
		end
		if pr.spot then
			task.spawn(function()
				local route = self:_Path(self.pos, pr.spot, true)
				if self.prowl ~= pr or self.state ~= 'Chase' then
					return
				end
				if route then
					self.path, self.wp = route, joinAt(self, route)
					pr.on = true
				else
					pr.done = true
				end
			end)
		else
			pr.t = os.clock() + 0.6
		end
	end
	if pr.on then
		local aim = self.path and self:_Aim()
		if aim then
			local pos, yaw, pace = self:_Run(dt, aim, speed)
			if not nearLift(pos) then
				self:_Publish(pos, yaw, pace)
				self:_Set('Chase')
				return true
			end
		end
		pr.done = true
	end
	self:_Roam(dt, pr.spot or self.pos + heading(self.yaw) * 10, speed)
	return true
end
function M:_ChaseStep(dt)
	local st = self.state
	if self.bangSet then
		local ds = liftDoorState()
		if ds == 'Opening' or ds == 'Open' then
			self:_DropBang() -- (Dec 23b: someone stepped back into the doorway)
		end
	end
	if st == 'Kill' then
		return
	end
	if st == 'Vanish' then
		if os.clock() - self.vanishAt >= (self.liftGone and 1.9 or VANISH_SECONDS) then
			if self.coreHunt then
				self.coreHunt = false
				self.state = 'Dark'
				self.outSince = nil
				self.huntCool = os.clock() + (self.awayFor or HUNT_COOL)
				self:_Set('Hidden')
				self.model:SetAttribute('MartyGlow', nil)
			elseif self.liftGone then
				-- (Dec 5) gone at the closed lift: he does not come back while the crew rides away
				self.liftGone = nil
				self.state = 'Done'
				self:_Set('Hidden')
			else
				self:_Leave(self.awayFor or CHASE_AWAY)
			end
		end
		return
	end
	do -- (Dec 24) the lift scene
		local ok, busy = pcall(self._LiftStep, self, dt)
		if not ok then
			warn('[ElevatorHorror] Marty lift scene: ' .. tostring(busy))
			self.sceneOff, liftFree, self.liftOpen = true, false, false
			pcall(self._SceneClear, self)
			self:_SceneRate(1)
		elseif busy then
			return
		end
	end
	-- (Nov 24 d, Ryan: 'if you go outside the room he can run and get you there too, but he can't cross the line if
	-- players are inside') the lift is the only safe place, and it is safe ONLY while you are in it: he no longer
	-- vanishes when you get in. He runs up to the line and stands there, staring in - step back out and he has you.
	local crew, caged = {}, {}
	for _, c in self:_Players() do
		if c.p:GetAttribute('EHMartyKillAt') then -- (being caught)
		elseif inCabin(c.pos) then
			table.insert(caged, c)
		else
			table.insert(crew, c)
		end
	end
	-- (Nov 22 d, Ryan: 'if you go in the vent he cannot get you, but if you get out he can') people in a vent are not in
	-- _Players (he can't reach them) - but they still count: he does not give up, he waits where he lost them
	-- (Nov 25 f) the core hunt: only people OUT of the core room are his; all back inside and he is gone
	local inside = caged
	if liftFree then -- (Dec 24) no safe place while one of them is out
		for _, c in caged do
			table.insert(crew, c)
		end
		caged = {}
	end
	if self.coreHunt then
		local f = {}
		for _, c in crew do
			if not self.floor:_InCore(c.p) then
				table.insert(f, c)
			end
		end
		crew, caged = f, {}
		local beingCaught = false
		for _, p in self.context.GetPlayers() do
			if p:GetAttribute('EHMartyKillAt') then
				beingCaught = true
			end
		end
		if #crew == 0 and not beingCaught and st == 'Chase' then
			self:_Vanish()
			return
		end
	end
	local vented = {}
	for _, p in self.context.GetPlayers() do
		local ch = p.Character
		local r = ch and ch:FindFirstChild('HumanoidRootPart')
		local h = ch and ch:FindFirstChildOfClass('Humanoid')
		if
			r
			and h
			and h.Health > 0
			and p:GetAttribute('EHInVent') ~= nil
			and p:GetAttribute('EHLifeState') ~= 'Dead'
		then
			table.insert(vented, { p = p, pos = r.Position })
		end
	end
	local waitAt = nil
	if #crew == 0 and #vented > 0 and st == 'Chase' then
		self.emptyFor = 0
		if not self.ventWait then
			local w = self.hunt and self.hunt.pos
			if not w then
				local bd = math.huge
				for _, v in vented do
					local d = (v.pos - self.pos).Magnitude
					if d < bd then
						w, bd = v.pos, d
					end
				end
			end
			self.ventWait = w
		end
		waitAt = self.ventWait
		if flat(waitAt - self.pos).Magnitude < 5 or (os.clock() - self.chaseAt) < CHASE_HOLD then
			-- at the vent: he stands there, facing it, waiting for you to come out
			local face = flat(waitAt - self.pos)
			local yaw = face.Magnitude > 0.3 and math.atan2(-face.X, -face.Z) or self.yaw
			self:_Publish(self.pos, yaw, 0)
			self:_Set('Chase')
			return
		end
	elseif #crew > 0 then
		self.ventWait = nil
	end
	local lineGoal = nil
	if #crew == 0 and not waitAt and #caged > 0 then
		-- everyone left is in the lift: he comes to the line and waits there, facing them
		self.emptyFor = 0
		local bd = math.huge
		for _, c in caged do
			local d = (c.pos - self.pos).Magnitude
			if d < bd then
				lineGoal, bd = c.pos, d
			end
		end
	end
	if #crew == 0 and not waitAt and not lineGoal then
		if st == 'ChaseAway' then
			self.awayUntil = math.max(self.awayUntil or 0, os.clock() + 3) -- (Dec 24: counted from when somebody is up again)
			return
		end
		-- (Nov 26) everyone is down, but someone's death screen is still open: he slips away and comes again for whoever
		-- comes back (ReviveService stands them up at the checkpoint) - out of sight, then running
		local pending = false
		for _, p in self.context.GetPlayers() do
			if p:GetAttribute('EHLifeState') == 'Dead' and type(p:GetAttribute('EHDeadAt')) == 'number' then
				pending = true
			end
		end
		if pending and st == 'Chase' then
			self.emptyFor = (self.emptyFor or 0) + dt
			if self.emptyFor > 1.5 then
				self.state = 'ChaseAway'
				self.awayUntil = os.clock() + 4
				self.path = nil
				self.hunt = nil
				self:_Set('Hidden')
				self:_Publish(self.pos, self.yaw, 0)
			else
				self:_Roam(dt, self.pos + heading(self.yaw) * 20, CHASE_SPEED0)
			end
			return
		end
		-- everyone is gone: he stops - and is not there any more once nobody is looking
		self.emptyFor = (self.emptyFor or 0) + dt
		if self.emptyFor > 1 and st ~= 'ChaseAway' and not seenByAnyone(self.pos + Vector3.new(0, 5, 0)) then
			self:_Set('Hidden')
			self.state = 'Done'
		end
		if st == 'Chase' then
			self:_Publish(self.pos, self.yaw, 0)
		end
		return
	end
	self.emptyFor = 0
	if st == 'ChaseAway' then
		if os.clock() >= self.awayUntil then
			local sp = self:_ReturnSpawn()
			if sp and nearLift(sp.Position) then
				sp = nil
			end
			if sp then
				self.state = 'Chase'
				self.chaseAt = os.clock() - CHASE_HOLD
				self.path = nil
				self.repath = 0
				local look = sp.CFrame.LookVector
				self:_Snap()
				self:_Publish(sp.Position, math.atan2(-look.X, -look.Z), 0)
				self:_Set('Chase')
			end
		end
		return
	end
	-- (Dec 4 c) everyone is in the lift and the doors are shutting / shut: he walks the last step up to them and bangs
	if lineGoal and not waitAt then
		local ds = liftDoorState()
		local spot = Vector3.new(math.clamp(self.pos.X, -3, 3), self.pos.Y, BANG_Z)
		-- (Dec 5, Ryan: 'when you go into the cutscene THEN make him disappear') the doors are fully shut and the ride
		-- begins: one last beat, then he poofs (Vanish) - he never just stands outside a closed lift
		if ds == 'Closed' and self.model:GetAttribute('MartyState') == 'Bang' then
			self.closedAt = self.closedAt or os.clock()
			-- (Dec 25) he stays on the doors to his last heavy blow, the one the lift starts down on; then it leaves him behind
			local bangAt = self.bangSet and liftCabin and liftCabin:GetAttribute('MartyBangAt')
			local over = os.clock() - self.closedAt > 0.6
			if type(bangAt) == 'number' then
				over = now() - bangAt > BANG_LAST + 0.3
			end
			if over then
				self.closedAt = nil
				self.liftGone = true
				self.model:SetAttribute('MartyLeftBehind', now())
				self:_Vanish()
				return
			end
		else
			self.closedAt = nil
		end
		-- (Dec 23b) the whole crew made it: he runs right up to the leaves and hits them, on one plan for every screen
		if (ds == 'Closing' or ds == 'Closed') and (self.bangSet or self:_AllSafe()) then
			spot = Vector3.new(math.clamp(self.pos.X, -0.6, 0.6), self.pos.Y, BANG_Z)
			if not self.bangSet then
				self:_PlanBang(spot)
			end
			local d = flat(spot - self.pos)
			lineReady(self)
			if d.Magnitude < 0.5 then
				self.path = nil
				self:_Publish(self.pos, self.yaw + math.clamp(wrap(math.pi - self.yaw), -8 * dt, 8 * dt), 0)
				self:_Set('Bang')
				return
			elseif walkLine(self.pos, spot, 1.6) then
				local pos, yaw, pace = self:_Run(dt, spot, CHASE_SPEED)
				self.path = nil
				self:_Publish(pos, yaw, pace)
				self:_Set('Chase')
				return
			end
		elseif ds ~= nil and ds ~= 'Open' and ds ~= 'Opening' and flat(spot - self.pos).Magnitude < 7 then
			local d = flat(spot - self.pos)
			local p = d.Magnitude > 0.05 and self.pos + d.Unit * math.min(d.Magnitude, 5 * dt) or spot
			self.path = nil
			self:_Publish(p, math.pi, d.Magnitude > 0.05 and 5 or 0)
			if self.model:GetAttribute('MartyState') ~= 'Bang' then
				self.model:SetAttribute('MartyBangAt', now())
			end
			self:_Set('Bang')
			return
		end
	end
	-- anyone in arm's reach is caught
	for _, c in crew do
		if
			os.clock() >= (self.noCatchUntil or 0)
			and not protected(c.p)
			and flat(c.pos - self.pos).Magnitude <= CHASE_REACH
			and math.abs(c.pos.Y - 3 - self.pos.Y) < 5
			and bodiesClear(self, c.pos)
		then
			self:_Kill(c)
			return
		end
	end
	-- (Dec 23b, Ryan: 'you get to the elevator, make Marty go look for someone else') the one he was after is safe in the lift
	-- and somebody else is still out: he pulls up, looks in at them, turns his head away and goes for the other one. (Before,
	-- he ran on to where he last saw them and stood at the lift for up to SIGHT_MEMORY seconds.)
	if self.hunt and #crew > 0 then
		-- (Dec 24) he only turns away from the lift when somebody outside is clearly nearer: he can go in now
		local outNear = math.huge
		if liftFree then
			for _, c in crew do
				if not inCabin(c.pos) then
					outNear = math.min(outNear, flat(c.pos - self.pos).Magnitude)
				end
			end
		end
		for _, c in inside do
			if c.p == self.hunt.p and (not liftFree or outNear + 10 < flat(c.pos - self.pos).Magnitude) then
				self.hunt, self.path = nil, nil
				if flat(self.pos - Vector3.new(0, 0, -8)).Magnitude < LOOK_WITHIN and canSee(self, c) then
					self.look = { t = os.clock(), pos = c.pos }
				end
				break
			end
		end
	end
	if self.look then
		local e = os.clock() - self.look.t
		if e < LOOK_SECONDS and #crew > 0 then
			local at, near = self.look.pos, math.huge
			if e > LOOK_IN then
				for _, c in crew do
					local d = (c.pos - self.pos).Magnitude
					if d < near then
						at, near = c.pos, d
					end
				end
			end
			self.model:SetAttribute('MartyLook', at)
			local face = flat(self.look.pos - self.pos)
			local yaw = self.yaw
			if face.Magnitude > 0.3 then
				yaw += math.clamp(wrap(math.atan2(-face.X, -face.Z) - yaw), -5 * dt, 5 * dt)
			end
			local pace = math.max(0, (self.pace or 0) - RUN_BRAKE * dt)
			local pos = self.pos + Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)) * pace * dt
			lineReady(self)
			if nearLift(pos) or not walkLine(self.pos, pos, 1.6) then
				pos, pace = self.pos, 0
			end
			self.pace = pace
			self:_Publish(pos, yaw, pace)
			self:_Set('Chase')
			return
		end
		self.look = nil
		self.model:SetAttribute('MartyLook', nil)
	end
	-- WHO he runs after: the nearest one he can SEE. Lost sight: he runs to where he last saw them (for a few
	-- seconds); nobody seen at all: the nearest one (he still knows roughly where you are)
	local target, td = nil, math.huge
	local goalPos
	if waitAt then
		goalPos = waitAt + Vector3.new(0, 3, 0) -- (walking to the vent to wait there)
	elseif lineGoal then
		goalPos = lineGoal -- (walking up to the lift line)
	else
		-- (R57) someone just revived cannot be caught yet: he goes for the others first
		local prey = {}
		for _, c in crew do
			-- (Dec 23b) nor anyone he just found no way to, while there is somebody else
			if not protected(c.p) and os.clock() >= (self.noWay[c.p] or 0) then
				table.insert(prey, c)
			end
		end
		if #prey == 0 then
			prey = crew
		end
		for _, c in prey do
			local d = (c.pos - self.pos).Magnitude
			if self.hunt and self.hunt.p == c.p then
				d -= 8 -- (Dec 23e: he sticks to the one he is after; between two as near as each other he turned to and fro)
			end
			if d < td and canSee(self, c) then
				target, td = c, d
			end
		end
		if target then
			self.hunt = { p = target.p, pos = target.pos, t = os.clock() }
			goalPos = target.pos
		elseif
			self.hunt
			and os.clock() - self.hunt.t < SIGHT_MEMORY
			and flat(self.hunt.pos - self.pos).Magnitude > 9 -- (Dec 23b: was 3; he plans on before he gets there, no stop)
		then
			for _, c in prey do
				if c.p == self.hunt.p then
					target = c
				end
			end
			goalPos = self.hunt.pos
		end
		if not goalPos then
			self.hunt = nil
			for _, c in prey do
				local d = (c.pos - self.pos).Magnitude
				if d < td then
					target, td = c, d
				end
			end
			goalPos = target.pos
		end
	end
	-- he never runs into the lift (or its doorway): if they are standing at it he stops at the edge
	local lifted = nearLift(goalPos - Vector3.new(0, 3, 0))
	local t = os.clock() - self.chaseAt
	if t < CHASE_HOLD then
		local face = flat(goalPos - self.pos)
		local yaw = face.Magnitude > 0.1 and math.atan2(-face.X, -face.Z) or self.yaw
		self:_Publish(self.pos, yaw, 0)
		self:_Set('Chase')
		return
	end
	local speed = CHASE_SPEED0 + (CHASE_SPEED - CHASE_SPEED0) * math.clamp((t - CHASE_HOLD) / CHASE_RAMP, 0, 1)
	if target and not waitAt then
		local feet = target.pos - Vector3.new(0, 3, 0)
		local d = flat(feet - self.pos)
		-- (Dec 23e) just revived and nobody else to go for: he circles them until they can be caught (he stood and stared)
		if protected(target.p) and d.Magnitude > 0.05 and d.Magnitude <= PROTECT_GAP + 6 then
			if self:_Prowl(dt, target.pos, speed, PROTECT_GAP) or self:_Prowl(dt, target.pos, speed, PROTECT_GAP) then
				return
			end
		end
		-- (R57) nobody to go for but someone just revived: he stands off and faces them until they can be caught. He
		-- must never run right onto them (d.Unit of nothing is not a number, and his position would stay broken)
		if
			d.Magnitude < 0.05 or (protected(target.p) and d.Magnitude <= PROTECT_GAP and bodiesClear(self, target.pos))
		then
			local yaw = d.Magnitude > 0.3 and math.atan2(-d.X, -d.Z) or self.yaw
			self.path = nil
			self:_Publish(self.pos, yaw, 0)
			self:_Set('Chase')
			return
		end
		-- (Dec 23b) a clear line at any distance: straight at them (was: within 18 studs). Close in he squeezes through
		-- narrower gaps, and a jump does not send him back to his route
		if math.abs(feet.Y - self.pos.Y) < 6 and not nearLift(feet) then
			local ground = Vector3.new(feet.X, self.pos.Y, feet.Z)
			lineReady(self)
			if walkLine(self.pos, ground, (d.Magnitude < 7 or (liftFree and self.pos.Z > -20 and inCabin(target.pos))) and BODY_MIN or BODY) then
				local pos, yaw, pace = self:_Run(dt, ground, speed)
				if not nearLift(pos) then
					-- (Dec 23e) kept as his route: the moment they are round a corner he runs on to here while the next is
					-- worked out (it was thrown away, and he stood still at every corner until there was a new one)
					self.path, self.wp = { self.pos, ground }, 2
					self.pathGoal, self.repath = goalPos, 0
					self.prowl, self.roam, self.noRouteFor, self.overAt = nil, nil, 0, nil
					self:_Publish(pos, yaw, pace)
					self:_Set('Chase')
					return
				end
			end
		end
		if self.prowl and not lifted and self:_Prowl(dt, target.pos, speed, 5) then
			return
		end
	end
	-- (Dec 23e) they are in the lift or its doorway: he runs to the line in front of it (never looks for a way in) and stands
	-- there on purpose, staring at them
	local lineSpot = nil
	if lifted or lineGoal then
		lineSpot = Vector3.new(math.clamp(goalPos.X, -4, 4), self.pos.Y, -8 - LIFT_GUARD - 1)
		if flat(lineSpot - self.pos).Magnitude < 2 then
			local face = flat(goalPos - self.pos)
			local yaw = self.yaw
			if face.Magnitude > 0.3 then
				yaw += math.clamp(wrap(math.atan2(-face.X, -face.Z) - yaw), -6 * dt, 6 * dt)
			end
			local pace = math.max(0, (self.pace or 0) - RUN_BRAKE * dt)
			local pos = self.pos + heading(self.yaw) * pace * dt
			lineReady(self)
			if nearLift(pos) or not walkLine(self.pos, pos, BODY_MIN) then
				pos, pace = self.pos, 0
			end
			self.path, self.repath, self.noRouteFor = nil, 0, 0
			self:_Publish(pos, yaw, pace)
			self:_Set('Chase')
			return
		end
	end
	self.repath -= dt
	if not self.path or self.repath <= 0 or (self.pathGoal and (self.pathGoal - goalPos).Magnitude > 5) then
		self.repath = 0.3
		self.pathGoal = goalPos
		if not self.computing then
			self.computing = true
			-- (the floor under them: in mid-jump there was no route to where they were)
			lineReady(self)
			local under = workspace:Raycast(goalPos, Vector3.new(0, -14, 0), lineParams)
			local goal = lineSpot or under and under.Position or goalPos - Vector3.new(0, 3, 0)
			if liftFree and inCabin(goalPos) then
				-- (Dec 24 c) the pathfinder knows no way into the lift itself: to the doorway, then straight in (before, he took the
				-- nearest places he did know and ran in circles between them)
				goal = Vector3.new(math.clamp(goalPos.X, -4, 4), self.pos.Y, -8 - LIFT_GUARD - 1)
			end
			local from, after = self.pos, target and target.p
			task.spawn(function()
				local ok, route, partial = pcall(self._Path, self, from, goal)
				self.computing = false
				if not ok then
					route = nil
				end
				if (not route or partial) and after then
					self.noWay[after] = os.clock() + 3
				end
				if route and self.state == 'Chase' and not self.prowl then
					self.path, self.wp = route, joinAt(self, route)
				end
			end)
		end
	end
	if not self.path then
		-- (Dec 14 martymech) no route for 3 s (the pathfinder failed): he comes again from out of sight, never frozen
		self.noRouteFor = (self.noRouteFor or 0) + dt
		if self.noRouteFor > 3 and not self.computing and not seenByAnyone(self.pos + Vector3.new(0, 5, 0)) then
			self.noRouteFor = 0
			local sp = self:_ChaseSpawn(18)
			if sp and not nearLift(sp.Position) then
				self.path = nil
				self.repath = 0
				self:_Snap()
				local look = sp.CFrame.LookVector
				self:_Publish(sp.Position, math.atan2(-look.X, -look.Z), 0)
				return
			end
		end
		self:_Roam(dt, goalPos, speed)
		return
	end
	self.noRouteFor = 0
	local aim = self:_Aim()
	if not aim then
		-- (Dec 23b) the route ends beside them (they are tight in a corner or against a desk): the last steps, straight in
		local last = target and not waitAt and Vector3.new(target.pos.X, self.pos.Y, target.pos.Z)
		lineReady(self)
		if last and flat(last - self.pos).Magnitude < 9 and walkLine(self.pos, last, 1.2) then
			aim = last
		elseif not lineGoal and not lifted then
			-- (Dec 23e) as near as he can get. Only furniture between: he reaches over it. Else he goes round them
			self.repath = 0
			local d = target and flat(target.pos - self.pos).Magnitude or math.huge
			if
				d <= REACH_OVER
				and os.clock() >= (self.noCatchUntil or 0)
				and not protected(target.p)
				and math.abs(target.pos.Y - 3 - self.pos.Y) < 5
				and bodiesClear(self, target.pos)
			then
				self.overAt = self.overAt or os.clock()
				if os.clock() - self.overAt >= REACH_OVER_WAIT then
					self.overAt = nil
					self:_Kill(target)
					return
				end
			else
				self.overAt = nil
			end
			if d < 14 and self:_Prowl(dt, target.pos, speed, 5) then
				return
			end
			self:_Roam(dt, goalPos, speed)
			return
		else
			local face = flat(goalPos - self.pos)
			local yaw = self.yaw
			if face.Magnitude > 0.3 then
				yaw += math.clamp(wrap(math.atan2(-face.X, -face.Z) - yaw), -6 * dt, 6 * dt)
			end
			-- (still running while the next route is worked out: he slows, he does not stop dead)
			local pace = math.max(0, (self.pace or 0) - 12 * dt)
			local pos = self.pos + Vector3.new(-math.sin(yaw), 0, -math.cos(yaw)) * pace * dt
			self.repath = 0
			if nearLift(pos) or not walkLine(self.pos, pos + (pos - self.pos) * 4, 1.6) then
				pos, pace = self.pos, 0
			end
			self:_Publish(pos, yaw, pace)
			self.pace = pace
			self:_Set('Chase')
			return
		end
	end
	local pos, yaw, pace = self:_Run(dt, aim, speed)
	if self.boxed then
		self.boxed = nil
		self:_Roam(dt, goalPos, speed)
		return
	end
	-- the lift edge: he will not take that step. He stops on the line and turns to stare in at them
	if nearLift(pos) then
		local face = flat(goalPos - self.pos)
		local yaw = self.yaw
		if face.Magnitude > 0.3 then
			local want = math.atan2(-face.X, -face.Z)
			local dd = (want - yaw + math.pi) % (2 * math.pi) - math.pi
			yaw += math.clamp(dd, -6 * dt, 6 * dt)
		end
		self.path = nil
		self.repath = 0
		self:_Publish(self.pos, yaw, 0)
		self:_Set('Chase')
		return
	end
	self:_Publish(pos, yaw, pace)
	self:_Set('Chase')
end

------------------------------------------------------------------ every server step (Level4Floor:_Step)
function M:Step(dt)
	local st = self.state
	if st == 'Chase' or st == 'ChaseAway' or st == 'Kill' or st == 'Vanish' then
		if self.ownClock then
			return
		end
		return self:_ChaseStep(dt)
	end
	if st == 'Idle' or st == 'Done' or st == 'Grab' then
		return
	end
	local m = self.model
	if os.clock() - (self.darkAt or os.clock()) > MAX_BLACKOUT then
		-- the restart was never finished: he stops coming (never seen again on this floor)
		if m:GetAttribute('MartyState') ~= 'Gone' then
			m:SetAttribute('MartyLastPos', nil)
			self:_Set('Gone')
		end
		return
	end
	-- (Nov 24, Ryan: 'when it turns red it shouldn't scare you OTHER than the two fade outs and one where he appears and
	-- the next moment he is gone'; 'you shouldn't be able to get captured by Marty until you go to the room') THE RED
	-- PHASE IS NOW EXACTLY THREE BEATS, and he never walks, grabs or hunts in it:
	--   1  the lights die (the blackout itself - fade out one)
	--   2  RED_APPEAR s in: he is standing where someone can see him, for RED_SHOW s - then glitches out. Gone.
	--   3  RED_DIP s in: the lamps dip once more (fade out two). Nothing is there.
	-- He is only dangerous again in the final chase, which starts in the core room once the restart is done.
	-- (Nov 24 c, Ryan: 'calculate in every possible area so Marty cannot be touched even if you sprint - a bit farther
	-- away, with glowing eyes') he only appears on a spot at least RED_FAR studs from EVERY crew member (and seen by
	-- someone), his eyes burning (MartyGlow); the moment anyone is within RED_NEAR he glitches out on the spot. If no
	-- spot is far enough he keeps trying for a few seconds, then simply does not appear.
	if st == 'Dark' then
		local t = os.clock() - self.darkAt
		-- (Dec 4 c, Ryan: 'make it so he doesn't stand there in the red hallways - just remove it, when the camera fades
		-- and he's at the end of the hall') beat 2 is GONE: the red halls stay empty until the core room
		if false and t >= RED_APPEAR and not self.redShown and t < RED_APPEAR + 8 then
			local s = self:_SeenSpawn(RED_FAR)
			if s then
				self.redShown = true
				self.redAt = os.clock()
				local crew = self:_Players()
				local face = crew[1] and flat(crew[1].pos - s.Position) or s.CFrame.LookVector
				local yaw = face.Magnitude > 0.1 and math.atan2(-face.X, -face.Z) or 0
				m:SetAttribute('MartyGlow', true)
				self:_Snap()
				self:_Publish(s.Position, yaw, 0)
				self:_Set('Standing')
			end
		end
		if self.redAt and not self.redGone then
			local close = false
			for _, c in self:_Players() do
				if flat(c.pos - self.pos).Magnitude < RED_NEAR then
					close = true
				end
			end
			if close or os.clock() - self.redAt >= RED_SHOW then
				self.redGone = true
				self:_Set('Glitch')
				task.delay(GLITCH_SECONDS, function()
					if self.state == 'Dark' then
						self:_Set('Hidden')
						m:SetAttribute('MartyGlow', nil)
					end
				end)
			end
		end
		if t >= RED_DIP and not self.redDipped then
			self.redDipped = true
			self:_Blink()
		end
		return
	end
	if st == 'Away' then
		if os.clock() >= self.awayUntil then
			local s = self.nearNext and self:_NearSpawn() or self:_FarSpawn()
			self.nearNext = false
			if s then
				self:_Publish(s.Position, math.atan2(-s.CFrame.LookVector.X, -s.CFrame.LookVector.Z), 0)
				self:_Set('Standing')
				self.state = 'Hunt'
				self.holdUntil = os.clock() + 0.8
				self.path = nil
				self.repath = 0
			end
		end
		return
	end
	-- HUNT
	local crew = self:_Players()
	if #crew == 0 then
		return
	end
	local litNow = false
	for p, t in self.lit do
		if not p.Parent then
			self.lit[p] = nil
		elseif os.clock() - t <= LIT_HOLD then
			litNow = true
		end
	end
	local seenNow = false
	for p, t in self.seen do
		if not p.Parent then
			self.seen[p] = nil
		elseif os.clock() - t <= 0.6 then
			seenNow = true
		end
	end
	-- the nearest crew member
	local target, td = nil, math.huge
	for _, c in crew do
		local d = (c.pos - self.pos).Magnitude
		if d < td then
			target, td = c, d
		end
	end
	if
		flat(target.pos - self.pos).Magnitude <= REACH
		and math.abs(target.pos.Y - 3 - self.pos.Y) < 5
		and not litNow
	then
		self:_Grab(target)
		return
	end
	-- the Neck: stared at too long, his head turns all the way round on its own; then the lamps dip and he is gone
	if self.neckAt then
		self:_Publish(self.pos, self.yaw, 0)
		self:_Set('Neck')
		if os.clock() - self.neckAt >= NECK_SECONDS then
			self.neckAt = nil
			self:_Blink()
			task.delay(0.28, function()
				if self.state ~= 'Hunt' then
					return
				end
				self:_Set('Hidden')
				self:_Snap()
				self.state = 'Away'
				self.nearNext = true
				self.awayUntil = os.clock() + math.random(AWAY_AFTER_NECK[1] * 10, AWAY_AFTER_NECK[2] * 10) / 10
				self.path = nil
				self.frozenSince = nil
			end)
		end
		return
	end
	-- the glitch out (every stare after the first Neck): he stutters on the spot and is gone
	if self.glitchAt then
		self:_Publish(self.pos, self.yaw, 0)
		self:_Set('Glitch')
		if os.clock() - self.glitchAt >= GLITCH_SECONDS then
			self.glitchAt = nil
			self:_Set('Hidden')
			self:_Snap()
			self.state = 'Away'
			self.nearNext = true
			self.awayUntil = os.clock() + math.random(AWAY_AFTER_NECK[1] * 10, AWAY_AFTER_NECK[2] * 10) / 10
			self.path = nil
			self.frozenSince = nil
		end
		return
	end
	if litNow then
		self.frozenSince = self.frozenSince or os.clock()
		if os.clock() - self.frozenSince >= (self.neckDone and STARE_AGAIN or STARE_LIMIT) then
			self.frozenSince = nil
			-- (Nov 22 c, Ryan: 'the part where he stands still and his neck turns - he just stays there, it's not scary')
			-- no more Neck or Glitch: held in a beam too long, the lamps dip - and in the dip he is simply gone
			self:_Blink()
			task.delay(0.28, function()
				if self.state ~= 'Hunt' then
					return
				end
				self:_Set('Hidden')
				self:_Snap()
				self.state = 'Away'
				self.nearNext = true
				self.awayUntil = os.clock() + math.random(AWAY_AFTER_NECK[1] * 10, AWAY_AFTER_NECK[2] * 10) / 10
				self.path = nil
				self.frozenSince = nil
			end)
		end
	else
		self.frozenSince = nil
	end
	-- the Lean: just reappeared closer after a dip - he holds it a moment before he walks on
	if self.leanUntil and os.clock() < self.leanUntil then
		self:_Publish(self.pos, self.yaw, 0)
		self:_Set(litNow and 'Frozen' or 'Lean')
		return
	end
	self.leanUntil = nil
	if litNow or os.clock() < (self.holdUntil or 0) then
		-- in a beam he is completely still (a lit stop mid-step: the clients hold his pose where it is)
		self:_Publish(self.pos, self.yaw, 0)
		self:_Set(litNow and 'Frozen' or 'Standing')
		self.nextBlink = self.nextBlink or os.clock() + math.random(BLINK_EVERY[1], BLINK_EVERY[2])
		return
	end
	-- the dip: someone is watching him, nobody is lighting him - the lamps dip and he is suddenly closer
	self.nextBlink = self.nextBlink or os.clock() + math.random(BLINK_EVERY[1], BLINK_EVERY[2])
	if seenNow and os.clock() >= self.nextBlink and td > 14 and self.path and self.path[self.wp] then
		self.nextBlink = os.clock() + math.random(BLINK_EVERY[1], BLINK_EVERY[2])
		self:_Blink()
		task.delay(0.28, function()
			if self.state ~= 'Hunt' or not self.path then
				return
			end
			-- along his route (never through a wall), BLINK_STEP further, turned to face the one he is after
			local pos, left = self.pos, BLINK_STEP
			while left > 0 and self.path[self.wp] do
				local goal = self.path[self.wp]
				local to = flat(goal - pos)
				if to.Magnitude <= left then
					pos = goal
					left -= to.Magnitude
					self.wp += 1
				else
					pos = pos:Lerp(goal, left / to.Magnitude)
					left = 0
				end
			end
			local tgt = self:_Players()[1]
			local face = tgt and flat(tgt.pos - pos) or Vector3.zero
			local yaw = face.Magnitude > 0.1 and math.atan2(-face.X, -face.Z) or self.yaw
			self:_Snap()
			self:_Publish(pos, yaw, 0)
			self:_Set('Lean')
			self.leanUntil = os.clock() + LEAN_SECONDS
		end)
		return
	end
	-- walking: follow a path to the target, re-planned now and then
	self.repath -= dt
	if not self.path or self.repath <= 0 or (self.pathGoal and (self.pathGoal - target.pos).Magnitude > 6) then
		self.repath = 0.9
		self.pathGoal = target.pos
		-- (planned off the server step - ComputeAsync waits - and used once it is ready)
		if not self.computing then
			self.computing = true
			local from, goal = self.pos, target.pos - Vector3.new(0, 3, 0)
			task.spawn(function()
				local route = self:_Path(from, goal)
				self.computing = false
				if route and self.state == 'Hunt' then
					-- start from the waypoint nearest where he is now (he kept walking while it was planned)
					local best, bd = 1, math.huge
					for i, pt in route do
						local d = flat(pt - self.pos).Magnitude
						if d < bd then
							best, bd = i, d
						end
					end
					self.path = route
					self.wp = math.min(#route, best + 1)
				end
			end)
		end
	end
	-- (no route yet - he never walks through a wall: he waits where he is until there is one)
	if not self.path then
		self:_Publish(self.pos, self.yaw, 0)
		self:_Set('Standing')
		return
	end
	-- (at the end of a route: wait for the next plan)
	if not self.path[self.wp] then
		self:_Publish(self.pos, self.yaw, 0)
		self:_Set('Standing')
		self.repath = 0
		return
	end
	local speed = WALK * (seenNow and 1 or UNSEEN)
	local left = speed * dt
	local pos = self.pos
	local dir = nil
	while left > 0 and self.path and self.path[self.wp] do
		local goal = self.path[self.wp]
		local to = flat(goal - pos)
		if to.Magnitude <= left then
			pos = goal
			left -= to.Magnitude
			self.wp += 1
			if to.Magnitude > 0.01 then
				dir = to.Unit
			end
		else
			dir = to.Unit
			pos = pos:Lerp(goal, left / to.Magnitude)
			left = 0
		end
	end
	local yaw = self.yaw
	if dir then
		-- he turns smoothly towards where he walks (never snaps round)
		local want = math.atan2(-dir.X, -dir.Z)
		local d = (want - yaw + math.pi) % (2 * math.pi) - math.pi
		yaw += math.clamp(d, -3.2 * dt, 3.2 * dt)
	end
	self:_Publish(pos, yaw, speed)
	self:_Set('Walking')
end

return M
