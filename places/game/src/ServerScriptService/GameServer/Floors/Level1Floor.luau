--!nonstrict
-- LEVEL 1: THE MAIN VALVE, and the game's ending (design: vault Floors/Floor 1.md; build sheet: repo
-- tasks/Floor1_build_sheet.md; tuning and text: Config.Level1; camera cuts: Config.Cinematics.Level1).
-- One stage machine, run in the FinaleActive phase (RunStateMachine puts Floor 1 there, not FloorActive).
--   Arrival  The doors open on an empty, flooded landing: Marty is not there (he has left them). A radio line
--            comes in under one of the crew's own names.
--   Drain    Hold the two sump pumps; the flood (RisingWater) falls from knee to ankle deep.
--   Power    Hold the two pod feed breakers in the dark gallery. The black water there (BlackWaterReach,
--            Floor 3's light rule) wakes and goes for lit torches. When both are on, the valve hall lights up.
--   Valve    Go to the main valve. When the whole crew is in ValveHallZone (or WaitForCrew after the first)
--            the reveal cut plays: Marty ankle deep in black water, three lines, the cough, every pipe knocking.
--   Choice   Two ways out, chosen by doing:
--              A  both valve wheels held to the end within SyncWindow of each other (a lone player: in turn)
--              B  the isolator pulled once (one player can do it alone, even against the crew)
--            Whichever lands first decides. Marty is gone from the valve either way: he has what he came for,
--            or he has nothing more to say to them.
--   Pod      (A) The main runs black, the pod powers up. Everyone into PodZone -> the EndingA cut.
--   Climb    (B) The alarm, the lights die, the plant floods. The water climbs the overflow shaft in stages;
--            reaching FailRise pushes the crew back to ClimbCheckpoint and drops the water a stage (nobody is hurt).
--            Anyone in ShaftExitZone (the rest within WaitForCrew) -> the EndingB cut.
--   Ending   The end cut shows the town (the ONLY place the town is ever shown). While its last fade is black,
--            every living crew member is set down at ObjectivePanel (a sealed end room) and the floor calls the
--            usual context.Escape: ElevatorService pays the floor and the escape bonus, resolves the run,
--            puts everyone in the lift ("SURFACE REACHED") and the results screen offers LOBBY.
-- Each player gets EHEnding = 'A' | 'B' (kept after the floor is gone) for the results screen and badges.
local Config = require(game.ReplicatedStorage.Game.Shared.Config.Level1)
local Cinematics = require(game.ReplicatedStorage.Game.Shared.Config.Cinematics)
local Scope = require(game.ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local Refs = require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
local Cinematic = require(game.ReplicatedStorage.Game.Shared.Utilities.Cinematic)
local RisingWater = require(script.Parent.RisingWater)
local PushBack = require(script.Parent.PushBack)
local BlackWater = require(script.Parent.BlackWaterReach)
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')

local STAGES = Config.Stages
local CUTS = Cinematics.Level1
local ARRIVAL_SECONDS = 7 -- the empty landing, before the first job shows
local SPEED_KEY = 'Level1Flood'

local function Ref(root, name)
	return Refs.Find(root, name)
end
local function rootOf(p)
	return p.Character and p.Character:FindFirstChild('HumanoidRootPart')
end
local function inside(zone, pos)
	if not zone or not pos then
		return false
	end
	local l = zone.CFrame:PointToObjectSpace(pos)
	local h = zone.Size / 2
	return math.abs(l.X) <= h.X and math.abs(l.Y) <= h.Y and math.abs(l.Z) <= h.Z
end
local function ground(pos, ignore)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	local hit = workspace:Raycast(pos + Vector3.new(0, 6, 0), Vector3.new(0, -20, 0), params)
	return hit and hit.Position or nil
end

local Floor = {}
Floor.__index = Floor
-- seconds a cut holds the screen (shots + fades + the replication lead)
function Floor.CutSeconds(id)
	local def = CUTS[id]
	if not def then
		return 0
	end
	return Cinematic.LEAD + Cinematic.Length(def)
end

function Floor.new(model, number)
	return setmetatable({
		_pushBack = PushBack, -- (dev checks swap in a stand-in)
		Model = model,
		Number = number,
		_state = 'Inactive',
		_stage = 'Arrival',
		_scope = Scope.new(),
		_rng = Random.new(),
		_pumps = {},
		_wheelBy = {},
		_feeds = {},
		_wheels = {},
		_choice = nil,
		_said = {},
		_queue = setmetatable({}, { __mode = 'k' }),
	}, Floor)
end
function Floor:_Now()
	return workspace:GetServerTimeNow()
end
function Floor:_Live()
	return self._state == 'Active' and not self._context.IsSuspended()
end
function Floor:_StageIndex()
	return table.find(STAGES, self._stage) or 1
end
function Floor:_Crew()
	local out = {}
	for _, p in self._context.GetPlayers() do
		if typeof(p) == 'Instance' and p:IsA('Player') and p:GetAttribute('EHLifeState') == 'Alive' and rootOf(p) then
			table.insert(out, p)
		end
	end
	return out
end
function Floor:_Beat(name)
	self.Model:SetAttribute('Beat_' .. name, self:_Now())
end
function Floor:_Count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end

------------------------------------------------------------------ radio (RadioLine client protocol, as on Floor 3)
function Floor:_Line(player, who, text)
	do return end -- (Dec 13, Ryan: 'remove the whole radio thing, I only want it on floor 3 and ONLY once at the beginning')
	if self._state == 'Stopped' or typeof(player) ~= 'Instance' or not player.Parent then
		return
	end
	local t = os.clock()
	local free = self._queue[player] or 0
	local wait = math.max(0, free - t)
	local len = 2.2 + #text * 0.055
	self._queue[player] = math.max(free, t + wait + len + 0.4)
	task.delay(wait, function()
		if self._state == 'Stopped' or not player.Parent then
			return
		end
		player:SetAttribute('EHRadioLine', text)
		player:SetAttribute('EHRadioWho', who)
		player:SetAttribute('EHRadioFace', 0)
		player:SetAttribute('EHRadioKind', 'Old')
		player:SetAttribute('EHRadioSeconds', len)
		player:SetAttribute('EHRadioAt', self:_Now())
	end)
end
-- a radio line to the whole crew. A who of '%s' is spoken in one crew member's own name (the voice copies what it
-- has heard); that player hears it too, under their own name.
function Floor:_Radio(key)
	if self._said[key] then
		return
	end
	self._said[key] = true
	local e = Config.Radio[key]
	if not e then
		return
	end
	local crew = self:_Crew()
	if #crew == 0 then
		return
	end
	local who = e.who
	if who == '%s' then
		who = crew[self._rng:NextInteger(1, #crew)].DisplayName
	end
	for _, p in crew do
		self:_Line(p, who, e.text)
	end
end

------------------------------------------------------------------ stages
function Floor:_SetStage(stage)
	if self._stage == stage then
		return
	end
	self._stage = stage
	local m = self.Model
	m:SetAttribute('Stage', stage)
	m:SetAttribute('StageAt', self:_Now())
	if stage == 'Power' then
		self:_Reaches('Gallery', 'Wake')
	end
	if stage == 'Valve' then
		self:_Reaches('Gallery', 'Settle')
		self:_Beat('PowerUp')
		-- (critic panel) the last tape plays on the walk to the valve, so nobody chooses before it ends
		self:_PlayTapes()
	end
	if stage == 'Choice' then
		task.delay(Config.Choice.IsolatorLockSeconds + 0.1, function()
			if self._state == 'Active' then
				self:_Publish()
			end
		end)
		self:_Reaches('Valve', 'Wake')
		self._riseIdx = 0
		self._riseAt = os.clock()
	end
	if stage == 'Pod' or stage == 'Climb' or stage == 'Ending' then
		self:_Reaches('Valve', 'Settle')
	end
	self:_Publish()
end
-- wake or settle every reach in a zone (Gallery, Valve)
function Floor:_Reaches(zone, what)
	if not self._reach then
		return
	end
	for _, r in self._reach._reaches do
		if r.folder:GetAttribute('Zone') == zone then
			if what == 'Wake' then
				self._reach:Wake(r.id)
			else
				self._reach:SetRest(r.id, 0)
			end
		end
	end
end
-- is a valve wheel under the film right now?
function Floor:_WheelCovered(k)
	if not self._reach or self._stage ~= 'Choice' then
		return false
	end
	local w = Ref(self.Model, 'MainWheel' .. k)
	if not w then
		return false
	end
	for _, r in self._reach._reaches do
		if r.folder:GetAttribute('Zone') == 'Valve' and self._reach:Covers(r, w.Position, Config.WheelCover) then
			return true
		end
	end
	return false
end
function Floor:_LureLit(name)
	local l = Ref(self.Model, name)
	return l ~= nil and l:GetAttribute('Lit') == true
end
function Floor:_Next()
	local i = self:_StageIndex()
	if STAGES[i + 1] then
		self:_SetStage(STAGES[i + 1])
	end
end

-- camera cuts. Nothing on the floor can be worked while one plays.
function Floor:_Cut(id)
	local ok, err = pcall(Cinematic.Play, self.Model, id)
	if not ok then
		warn('[ElevatorHorror] Level 1 cut ' .. id .. ': ' .. tostring(err))
		return 0
	end
	local seconds = Floor.CutSeconds(id)
	self._cutUntil = os.clock() + seconds + 0.8 -- (Codex) a client is busy for a moment after a cut ends
	return seconds
end
function Floor:InCut()
	return os.clock() < (self._cutUntil or 0)
end

-- the crew-gather rule used by the reveal and both ends: true once every living crew member is inside the zone,
-- or `wait` seconds after the first one entered it (stamped in `key`)
function Floor:_CrewIn(zoneName, wait, key)
	local zone = Ref(self.Model, zoneName)
	if not zone then
		return false
	end
	local crew = self:_Crew()
	if #crew == 0 then
		return false
	end
	local any, all = false, true
	for _, p in crew do
		if inside(zone, rootOf(p).Position) then
			any = true
		else
			all = false
		end
	end
	if any and not self[key] then
		self[key] = os.clock()
	elseif not any then
		self[key] = nil -- (Codex) an old entry never ends the floor after everyone left the zone
	end
	return all or (self[key] ~= nil and os.clock() - self[key] >= wait)
end

------------------------------------------------------------------ the choice
function Floor:_ChoiceOpen()
	return self._stage == 'Choice' and self._choice == nil
end
function Floor:_Solo()
	return #self:_Crew() <= 1
end
function Floor:_WheelDone(player, key)
	local other = key == 'A' and 'B' or 'A'
	local solo = Config.Choice.SoloNoWindow and self:_Solo()
	-- (Codex) with 2+ crew the two wheels need two different people, and a wheel turned too late starts over
	-- instead of locking both
	local t = self._wheels[other]
	if t and not solo and (self._wheelBy[other] == player or os.clock() - t > Config.Choice.SyncWindow) then
		self._wheels[other] = nil
		self._wheelBy[other] = nil
	end
	self._wheels[key] = os.clock()
	self._wheelBy[key] = player
	local a, b = self._wheels.A, self._wheels.B
	if a and b and (math.abs(a - b) <= Config.Choice.SyncWindow or (Config.Choice.SoloNoWindow and self:_Solo())) then
		self:_ChooseA(player)
	else
		self:_Publish()
	end
	return true, 'Turned'
end
function Floor:_ChooseA(_player)
	if self._choice then
		return
	end
	self._choice = 'A'
	self.Model:SetAttribute('Ending', 'A')
	self:_Beat('ValveOpen')
	-- (critic panel) never vanish in plain view: he goes while ValveA's first shot looks down the main
	task.delay(Cinematic.LEAD + (CUTS.ValveA.fade or 0.35) + 0.3, function()
		if self._state == 'Active' then
			self:_MartyGone()
		end
	end)
	task.delay(Cinematic.LEAD + 1.2, function()
		if self._state == 'Active' then
			self:_Beat('MainSurge')
		end
	end)
	if self._water then
		self._water:ToStage(Config.Flood.Gone, 8)
	end
	local seconds = self:_Cut('ValveA')
	self:_SetStage('Pod')
	task.delay(seconds, function()
		if self._state == 'Active' then
			self:_Publish()
		end
	end)
end
function Floor:_ChooseB(_player)
	if self._choice then
		return
	end
	self._choice = 'B'
	self.Model:SetAttribute('Ending', 'B')
	self:_Beat('FloodStart')
	-- (critic panel) he goes once the light chain has put his end of the hall in the dark
	task.delay(1.8, function()
		if self._state == 'Active' then
			self:_MartyGone()
		end
	end)
	self:_SetStage('Climb')
	self._climb = { idx = 1, at = os.clock(), held = false }
	self:_ClimbTo(1)
	task.delay(4, function()
		if self._state == 'Active' then
			self:_Radio('Leave')
		end
	end)
end
-- ending B: the flood climbs the overflow shaft. Config.Flood.Climb = {stage, seconds to rise, seconds held}
function Floor:_ClimbTo(idx)
	local c = self._climb
	local step = Config.Flood.Climb[idx]
	if not (c and step and self._water) then
		return
	end
	c.idx = idx
	c.at = os.clock()
	self._water:ToStage(step[1], step[2])
end
function Floor:_ClimbStep()
	local c = self._climb
	if not c or self._ending or c.held then
		return
	end
	local step = Config.Flood.Climb[c.idx]
	if not step then
		return
	end
	if os.clock() - c.at >= step[2] + step[3] and Config.Flood.Climb[c.idx + 1] then
		self:_ClimbTo(c.idx + 1)
	end
end
-- the water reached the push-back line: back to the checkpoint, the water falls a stage, the climb resumes there
function Floor:_ClimbFail()
	if self._choice ~= 'B' or self._ending or self._state ~= 'Active' then
		return
	end
	-- (Codex) one flood failure is one push-back: the water is still above the line while it falls back
	if os.clock() < (self._pushLock or 0) then
		return
	end
	self._pushLock = os.clock() + PushBack.FadeIn + PushBack.Hold + 4
	-- (critic panel) nobody already out (in the exit zone) is pulled back down
	local exit = Ref(self.Model, 'ShaftExitZone')
	local crew = {}
	for _, p in self:_Crew() do
		if not inside(exit, rootOf(p).Position) then
			table.insert(crew, p)
		end
	end
	self._pushBacks = (self._pushBacks or 0) + 1
	if #crew > 0 then
		self._pushBack.Run(crew, Ref(self.Model, 'ClimbCheckpoint'))
	end
	local back = math.max(1, (self._climb and self._climb.idx or 1) - Config.Flood.PushBackDrop)
	task.delay(PushBack.FadeIn, function()
		if self._state == 'Active' then
			self:_ClimbTo(back)
			-- after MaxPushBacks the water holds where it is now: no endless loop for a slow crew
			if self._pushBacks >= Config.Flood.MaxPushBacks and self._climb then
				self._climb.held = true
			end
		end
	end)
end

------------------------------------------------------------------ Marty, the tapes, the crew board
-- (Floor 3's test) can any of the crew see this point: 65 degree view, clear line, under 140 studs
local VIEW_COS = math.cos(math.rad(65))
function Floor:_Seen(point, ignore)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local list = { ignore }
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(list, p.Character)
		end
	end
	params.FilterDescendantsInstances = list
	params.RespectCanCollide = true
	for _, p in self:_Crew() do
		local head = p.Character:FindFirstChild('Head')
		local root = rootOf(p)
		if head and root then
			local d = point - head.Position
			local flat = Vector3.new(d.X, 0, d.Z)
			local look = root.CFrame.LookVector
			local inView = flat.Magnitude < 4 or Vector3.new(look.X, 0, look.Z).Unit:Dot(flat.Unit) > VIEW_COS
			if d.Magnitude < 140 and inView then
				local hit = workspace:Raycast(head.Position, d, params)
				if not hit or (hit.Position - point).Magnitude < 1 then
					return true
				end
			end
		end
	end
	return false
end
-- both valve-room Martys (the normal one and the grey one the cough swaps in) leave the world for good
function Floor:_MartyGone()
	if self._martyGone then
		return
	end
	self._martyGone = true
	self.Model:SetAttribute('MartyGoneAt', self:_Now())
	for _, name in { 'MartyStand', 'MartyGrey' } do
		local mk = Ref(self.Model, name)
		if mk then
			mk.Parent = nil -- (replicates as gone; the floor model is destroyed with the run, nothing to restore)
		end
	end
	self:_Publish()
end
-- during the choice he stays while watched; unseen for MartyLeave.Unseen seconds and he is gone
function Floor:_MartyWatch()
	if self._martyGone then
		return
	end
	local L = Config.MartyLeave
	if os.clock() - (self._choiceAt or os.clock()) < L.NotBefore then
		return
	end
	local mk = Ref(self.Model, 'MartyGrey') or Ref(self.Model, 'MartyStand')
	if not mk then
		return
	end
	local point = (mk:IsA('Model') and mk:GetPivot().Position or mk.Position) + Vector3.new(0, 2, 0)
	if self:_Seen(point, mk) then
		self._martyUnseen = nil
	else
		self._martyUnseen = self._martyUnseen or os.clock()
		if os.clock() - self._martyUnseen >= L.Unseen then
			self:_MartyGone()
		end
	end
end
function Floor:_PlayTapes()
	for i, t in Config.Tapes do
		task.delay(t.at, function()
			if self._state ~= 'Active' or self._ending or self._said['Tape' .. i] then
				return
			end
			self._said['Tape' .. i] = true
			for _, p in self:_Crew() do
				self:_Line(p, t.who, t.text)
			end
		end)
	end
end
-- the TODAY sheet on the crew board: a TextLabel under the CrewBoardToday part (server text replicates)
function Floor:_FillCrewBoard()
	local board = Ref(self.Model, 'CrewBoardToday')
	local label = board and board:FindFirstChildWhichIsA('TextLabel', true)
	if not label then
		return
	end
	local names = {}
	for _, p in self._context.GetPlayers() do
		if typeof(p) == 'Instance' and p:IsA('Player') and #names < Config.CrewBoard.Max then
			table.insert(names, string.upper(p.DisplayName))
		end
	end
	label.Text = Config.CrewBoard.Title .. '\n\n' .. table.concat(names, '\n')
end

------------------------------------------------------------------ the end
function Floor:_End(ending)
	if self._ending then
		return
	end
	self._ending = ending
	self._state = 'Ending'
	self:_SetStage('Ending')
	self:_Beat(ending == 'A' and 'TownA' or 'TownB')
	local seconds = self:_Cut(ending == 'A' and 'EndingA' or 'EndingB')
	local fade = (CUTS[ending == 'A' and 'EndingA' or 'EndingB'].fade or 0.35)
	-- ending B: while the first fade is black the crew is set down on the dam (DawnMark), so the dawn shot shows
	-- them, soaked, watching a new crew's van pull in at the gate below
	if ending == 'B' then
		task.delay(Cinematic.LEAD + fade * 0.8, function()
			if self._state ~= 'Stopped' then
				self:_Gather('DawnMark')
			end
		end)
	end
	-- while the last fade is black: everyone to the end room, then the run ends the usual way
	task.delay(math.max(0, seconds - fade * 0.5), function()
		if self._state == 'Stopped' then
			return
		end
		self:_Gather()
		task.delay(0.25, function()
			if self._state ~= 'Stopped' then
				self:_Escape()
			end
		end)
	end)
end
-- set every living crew member down around ObjectivePanel (context.Escape counts players within 8 studs of it)
function Floor:_Gather(markName)
	local mark = Ref(self.Model, markName or 'ObjectivePanel')
	if not mark then
		return
	end
	local crew = self:_Crew()
	local ignore = {}
	for _, p in crew do
		if typeof(p.Character) == 'Instance' then
			table.insert(ignore, p.Character)
		end
	end
	for i, p in crew do
		local angle = (i - 1) / math.max(1, #crew) * math.pi * 2
		local spot = mark.Position + Vector3.new(math.cos(angle) * 3, 0, math.sin(angle) * 3)
		local g = ground(spot, ignore) or spot
		local at = g + Vector3.new(0, 3.1, 0)
		p.Character:PivotTo(CFrame.lookAt(at, Vector3.new(mark.Position.X, at.Y, mark.Position.Z)))
		local r = rootOf(p)
		if r then
			r.AssemblyLinearVelocity = Vector3.zero
		end
	end
end
function Floor:_Escape(attempt)
	attempt = attempt or 1
	if self._state == 'Completed' or self._state == 'Stopped' then
		return false
	end
	local function retry(nextAttempt)
		-- (Codex) a suspended run (the last player reconnecting, a revive vote) never uses up the retries:
		-- keep trying every second until it resumes, for up to two minutes
		if nextAttempt > 120 then
			warn('[ElevatorHorror] Level 1 escape: gave up')
			return
		end
		task.delay(1, function()
			if self._state ~= 'Stopped' and self._state ~= 'Completed' then
				self:_Gather()
				self:_Escape(nextAttempt)
			end
		end)
	end
	local crew = self:_Crew()
	if #crew == 0 or self._context.IsSuspended() then
		retry(attempt + 1)
		return false
	end
	-- the ending bonus (Config.Level1.EndingBonus) rides on the escape itself: ElevatorService pays it to exactly
	-- the crew the run accepts, once per run (a key per run and ending)
	local amount = Config.EndingBonus[self._ending] or 0
	local bonus = amount > 0 and { name = 'Ending' .. self._ending, amount = amount } or nil
	local ok, code, ids = self._context.Escape(crew[1], bonus)
	if ok then
		self._state = 'Completed'
		-- the ending marker, only for those who left (results screen, badges)
		for _, p in self._context.GetPlayers() do
			if typeof(p) == 'Instance' and p:IsA('Player') and (not ids or table.find(ids, p.UserId)) then
				p:SetAttribute('EHEnding', self._ending)
			end
		end
		return true
	end
	warn('[ElevatorHorror] Level 1 escape: ' .. tostring(code))
	retry(attempt + 1)
	return false
end

------------------------------------------------------------------ publish (task bar + which jobs show)
function Floor:_Publish()
	local m = self.Model
	local st = self._stage
	local T = Config.Text
	local text, targets = '', {}
	if st == 'Arrival' then
		text = T.Arrival
	elseif st == 'Drain' then
		text = string.format(T.Drain, self:_Count(self._pumps))
		for i = 1, 2 do
			if not self._pumps[i] then
				table.insert(targets, 'SumpPump' .. i)
			end
		end
	elseif st == 'Power' then
		text = string.format(T.Power, self:_Count(self._feeds))
		for i = 1, 2 do
			if not self._feeds[i] then
				table.insert(targets, 'PodFeed' .. i)
			end
		end
	elseif st == 'Valve' then
		text = self._revealAt and T.Reveal or T.Valve
		if not self._revealAt then
			targets = { 'MainValve' }
		end
	elseif st == 'Choice' then
		local a, b = self._wheels.A, self._wheels.B
		if (a or b) and not (a and b) then
			text = string.format(T.ChoiceOne, 1)
		else
			text = T.Choice
		end
		if (self:_WheelCovered('A') or self:_WheelCovered('B')) and not self:_LureLit('ValveLure') then
			text = T.ValveFilm
			table.insert(targets, 'ValveLampSwitch')
		end
		if not a then
			table.insert(targets, 'MainWheelA')
		end
		if not b then
			table.insert(targets, 'MainWheelB')
		end
	elseif st == 'Pod' then
		text = T.Pod
		targets = { 'PodDoor' }
	elseif st == 'Climb' then
		text = T.Climb
		targets = { 'ShaftExit' }
	else
		text = T.Ending
	end
	if self:InCut() and st ~= 'Choice' then
		targets = {}
	end
	local enable = self._context.SetInteractionEnabled
	if enable then
		local live = self._state == 'Active'
		for i = 1, 2 do
			enable('L1SumpPump' .. i, live and st == 'Drain' and not self._pumps[i])
			enable('L1PodFeed' .. i, live and st == 'Power' and not self._feeds[i])
		end
		local open = live and self:_ChoiceOpen()
		enable('L1WheelA', open and not self._wheels.A and not self:_WheelCovered('A'))
		enable('L1WheelB', open and not self._wheels.B and not self:_WheelCovered('B'))
		enable('L1Isolator', open and os.clock() >= (self._choiceAt or 0) + Config.Choice.IsolatorLockSeconds)
		enable('L1ValveLamp', open and not self:_LureLit('ValveLure'))
	end
	m:SetAttribute('TaskText', text)
	m:SetAttribute('TaskTargets', table.concat(targets, ','))
	m:SetAttribute('TaskTarget', targets[1] or '')
	m:SetAttribute('TaskCount', #STAGES)
	m:SetAttribute('TaskIndex', self:_StageIndex())
	m:SetAttribute('TaskActive', self._state == 'Active')
	m:SetAttribute('Stage', st)
	m:SetAttribute('TaskRevision', (m:GetAttribute('TaskRevision') or 0) + 1)
end

------------------------------------------------------------------ setup
function Floor:Prepare(context)
	assert(not self._context, 'Already prepared')
	self._context = context
	local m = self.Model
	local W = Config.Work
	m:SetAttribute('Stage', 'Arrival')
	m:SetAttribute('Ending', nil)
	-- (Codex) a marker from an earlier run never carries into this one
	for _, p in context.GetPlayers() do
		if typeof(p) == 'Instance' and p:IsA('Player') then
			p:SetAttribute('EHEnding', nil)
		end
	end
	-- the flood: the authored Flood folder (tagged BWRisingWater), with Config defaults for any attribute not set
	local folder = RisingWater.All(m)[1]
	if folder then
		local F = Config.Flood
		for k, v in { Stages = F.Stages, FailRise = F.FailRise, Drain = F.Drain, Slow = F.Slow } do
			if folder:GetAttribute(k) == nil then
				folder:SetAttribute(k, v)
			end
		end
		self._water = RisingWater.new(folder, {
			crew = function()
				return self:_Crew()
			end,
			drain = function(p, amount)
				if context.DrainStamina then
					context.DrainStamina(p, amount)
				end
			end,
			slow = function(p, mult)
				if context.SetSpeedModifier then
					context.SetSpeedModifier(p, SPEED_KEY, mult)
				end
			end,
			onFail = function()
				self:_ClimbFail()
			end,
		})
		self._water:ToStage(F.Start, 0)
	end
	-- the black water in the gallery (Floor 3's reach system; it sleeps until Power)
	self._reach = BlackWater.new(m)
	self._reach:Prepare(context)
	if self._reach:Count() == 0 then
		self._reach = nil
	end
	-- plain holds (Ryan, Dec 6: no circles or pumps, just hold), all in the FinaleActive phase
	local function job(id, refName, label, hold, can, done)
		local def = {
			interactionId = id,
			target = Refs.Get(m, refName),
			label = label,
			holdDuration = hold,
			allowedRunPhases = { FinaleActive = true },
		}
		local sz = def.target.Size
		if math.max(sz.X, sz.Y, sz.Z) < 2.5 and def.target:GetAttribute('EHAimAssist') == nil then
			def.target:SetAttribute('EHAimAssist', 0.8)
		end
		def.canUse = function(player)
			if self._state ~= 'Active' or context.IsSuspended() then
				return false, 'Unavailable'
			end
			if self:InCut() then
				return false, 'Unavailable'
			end
			return can(player)
		end
		def.complete = function(player)
			if self._state ~= 'Active' or context.IsSuspended() then
				return false, 'Unavailable'
			end
			local ok, why = can(player)
			if not ok then
				return false, why or 'Unavailable'
			end
			return done(player)
		end
		self._jobs = self._jobs or {}
		self._jobs[id] = def
		context.RegisterInteraction(def)
	end
	for i = 1, 2 do
		job('L1SumpPump' .. i, 'SumpPump' .. i, 'Start pump', W.SumpPump, function()
			if self._stage ~= 'Drain' or self._pumps[i] then
				return false, 'Unavailable'
			end
			return true
		end, function()
			self._pumps[i] = true
			if self:_Count(self._pumps) >= 2 then
				self:_Beat('PumpsOn')
				if self._water then
					self._water:ToStage(Config.Flood.Drained, 6)
				end
				self:_SetStage('Power')
			else
				self:_Publish()
			end
			return true, 'Started'
		end)
		job('L1PodFeed' .. i, 'PodFeed' .. i, 'Close breaker', W.PodFeed, function()
			if self._stage ~= 'Power' or self._feeds[i] or self:_Count(self._feeds) >= 2 then
				return false, 'Unavailable'
			end
			return true
		end, function()
			self._feeds[i] = true
			if self:_Count(self._feeds) >= 2 then
				-- (critic panel) every torch on the floor dies at once; three seconds of dark, then the hall lights
				if self._reach then
					for _, p in self:_Crew() do
						self._reach:Snuff(p)
					end
				end
				self.Model:SetAttribute('FeedsOnAt', self:_Now())
				self:_Publish()
				task.delay(3, function()
					if self._state == 'Active' and self._stage == 'Power' then
						self:_SetStage('Valve')
					end
				end)
			else
				self:_Publish()
			end
			return true, 'Closed'
		end)
	end
	for _, k in { 'A', 'B' } do
		job('L1Wheel' .. k, 'MainWheel' .. k, 'Open valve', W.Wheel, function()
			if not self:_ChoiceOpen() or self._wheels[k] then
				return false, 'Unavailable'
			end
			if self:_WheelCovered(k) then
				return false, 'BlackWater'
			end
			return true
		end, function(player)
			return self:_WheelDone(player, k)
		end)
	end
	job('L1ValveLamp', 'ValveLampSwitch', 'Valve lamp', W.ValveLamp, function()
		if not self:_ChoiceOpen() or self:_LureLit('ValveLure') then
			return false, 'Unavailable'
		end
		return true
	end, function()
		local lamp = Ref(m, 'ValveLure')
		if lamp then
			BlackWater.SetLure(lamp, true)
		end
		self:_Publish()
		return true, 'Lit'
	end)
	job('L1Isolator', 'Isolator', 'Pull isolator', W.Isolator, function()
		if not self:_ChoiceOpen() then
			return false, 'Unavailable'
		end
		if os.clock() < (self._choiceAt or 0) + Config.Choice.IsolatorLockSeconds then
			return false, 'Unavailable'
		end
		return true
	end, function(player)
		self:_ChooseB(player)
		return true, 'Pulled'
	end)
	self._scope:Add(RunService.Heartbeat:Connect(function(dt)
		local ok, err = pcall(self._Step, self, math.min(dt, 1 / 15))
		if not ok and not self._warned then
			self._warned = true
			warn('[ElevatorHorror] Level 1 step: ' .. tostring(err))
		end
	end))
end

function Floor:_Step(dt)
	if self._state == 'Stopped' or self._state == 'Inactive' or self._state == 'Completed' then
		return
	end
	if self._context.IsSuspended() then
		return
	end
	if self._water then
		self._water:Step(dt)
	end
	if self._state == 'Ending' then
		return
	end
	if self._reach then
		self._reach:Step(dt)
		-- (the film moves: re-publish when a wheel's cover or the valve lamp changes)
		local cover = tostring(self:_WheelCovered('A'))
			.. tostring(self:_WheelCovered('B'))
			.. tostring(self:_LureLit('ValveLure'))
		if cover ~= self._lastCover then
			self._lastCover = cover
			self:_Publish()
		end
	end
	local st = self._stage
	if st == 'Arrival' then
		if os.clock() - (self._activeAt or 0) >= ARRIVAL_SECONDS then
			self:_SetStage('Drain')
		end
	elseif st == 'Valve' then
		if not self._revealAt and self:_CrewIn('ValveHallZone', Config.Valve.WaitForCrew, '_valveFirst') then
			self._revealAt = os.clock()
			local seconds = self:_Cut('Reveal')
			task.delay(Cinematic.LEAD + (CUTS.Reveal.fade or 0.35) + CUTS.Reveal.shots[1].dur + 0.8, function()
				if self._state == 'Active' then
					self:_Beat('Cough')
				end
			end)
			task.delay(Cinematic.LEAD + (CUTS.Reveal.jolts and CUTS.Reveal.jolts[1].t or 8.8), function()
				if self._state == 'Active' then
					self:_Beat('Knocks')
				end
			end)
			task.delay(seconds, function()
				if self._state == 'Active' and self._stage == 'Valve' then
					self._choiceAt = os.clock()
					self:_Beat('ReflectGone')
					self:_SetStage('Choice')
				end
			end)
			self:_Publish()
		end
	elseif st == 'Choice' then
		self:_MartyWatch()
		-- (critic panel) the choice has a clock: the hall floods a stage at a time, never to the push-back line
		local R = Config.Flood.ChoiceRise
		if
			self._water
			and self._riseAt
			and R.stages[(self._riseIdx or 0) + 1]
			and os.clock() - self._riseAt >= R.every
		then
			self._riseIdx = (self._riseIdx or 0) + 1
			self._riseAt = os.clock()
			self._water:ToStage(R.stages[self._riseIdx], 10)
		end
		-- with 2+ crew a lone wheel unwinds once the window has passed
		local a, b = self._wheels.A, self._wheels.B
		if not self:_Solo() and ((a and not b) or (b and not a)) then
			local t = a or b
			if os.clock() - t > Config.Choice.SyncWindow then
				self._wheels = {}
				self._wheelBy = {}
				self:_Publish()
			end
		end
	elseif st == 'Pod' then
		if not self:InCut() and self:_CrewIn('PodZone', Config.Escape.WaitForCrew, '_podFirst') then
			self:_End('A')
		end
	elseif st == 'Climb' then
		self:_ClimbStep()
		if self:_CrewIn('ShaftExitZone', Config.Escape.WaitForCrew, '_exitFirst') then
			if self._water then
				self._water:ToHeight(self._water:Rise(), 0)
			end -- (hold the water where it is)
			self:_End('B')
		end
	end
end

------------------------------------------------------------------ lifecycle
function Floor:Activate()
	assert(self._context and self._state == 'Inactive')
	self._state = 'Active'
	self._activeAt = os.clock()
	self.Model:SetAttribute('ActivatedAt', self:_Now())
	if self._context.SetStatus then
		self._context.SetStatus('LEVEL 1')
	end
	self:_Beat('TownHide')
	self:_FillCrewBoard()
	task.delay(2, function()
		if self._state == 'Active' then
			self:_Radio('Empty')
		end
	end)
	task.delay(5.5, function()
		if self._state == 'Active' then
			self:_Radio('Mimic')
		end
	end)
	self:_Publish()
end
function Floor:GetObjectiveSnapshot()
	return {
		status = self._state == 'Completed' and 'Completed' or self._state,
		progress = self:_StageIndex() - 1,
		ending = self._ending,
	}
end
function Floor:OnParticipantStateChanged(snapshot)
	self._participants = snapshot.participants
end
function Floor:Stop()
	if self._state == 'Stopped' then
		return
	end
	if self._water then
		pcall(function()
			self._water:Stop()
		end)
	end
	if self._reach then
		pcall(function()
			self._reach:Stop()
		end)
	end
	if self._context and self._context.SetSpeedModifier then
		for _, p in Players:GetPlayers() do
			pcall(self._context.SetSpeedModifier, p, SPEED_KEY, nil)
		end
	end
	self._state = 'Stopped'
	self.Model:SetAttribute('TaskActive', false)
	self._scope:Destroy()
end
function Floor:Destroy()
	self:Stop()
end

-- STUDIO ONLY (ElevatorDebug "L1:<cmd>"):
--   Stage=<name>   jump to a stage (Arrival..Choice; earlier jobs count as done)
--   Do=<interactionId>  finish that job as the first player (L1SumpPump1, L1PodFeed2, L1WheelA, L1Isolator)
--   A / B          take that ending now (skips the wheels / isolator)     End=A|B  play that end cut now
--   Reveal         play the reveal cut now                                State    one-line dump
function Floor:Debug(cmd)
	if not RunService:IsStudio() then
		return 'StudioOnly'
	end
	local k, v = string.match(cmd, '^(%w+)=(%w+)$')
	if k == 'Stage' and table.find(STAGES, v) and table.find(STAGES, v) <= table.find(STAGES, 'Choice') then
		local idx = table.find(STAGES, v)
		if idx > table.find(STAGES, 'Drain') then
			self._pumps = { true, true }
			if self._water then
				self._water:ToStage(Config.Flood.Drained, 0)
			end
		end
		if idx > table.find(STAGES, 'Power') then
			self._feeds = { true, true }
		end
		if v == 'Choice' then
			self._revealAt = os.clock()
			self._choiceAt = os.clock() - 60
		end
		self:_SetStage(v)
		return 'Stage ' .. v
	elseif k == 'Do' and self._jobs and self._jobs[v] then
		local p = Players:GetPlayers()[1]
		if not p then
			return 'NoPlayer'
		end
		return tostring((self._jobs[v].complete(p)))
	elseif k == 'End' and (v == 'A' or v == 'B') then
		self._choice = v
		self:_End(v)
		return 'End ' .. v
	elseif (cmd == 'A' or cmd == 'B') and self._choice then
		return 'AlreadyChose ' .. self._choice
	elseif cmd == 'A' then
		self:_SetStage('Choice')
		self:_ChooseA()
		return 'A'
	elseif cmd == 'B' then
		self:_SetStage('Choice')
		self:_ChooseB()
		return 'B'
	elseif cmd == 'Reveal' then
		self:_Cut('Reveal')
		return 'Reveal'
	elseif cmd == 'State' then
		return string.format(
			'stage=%s state=%s pumps=%d feeds=%d wheels=%s/%s choice=%s ending=%s flood=%.1f',
			self._stage,
			self._state,
			self:_Count(self._pumps),
			self:_Count(self._feeds),
			tostring(self._wheels.A ~= nil),
			tostring(self._wheels.B ~= nil),
			tostring(self._choice),
			tostring(self._ending),
			self._water and self._water:Rise() or 0
		)
	end
	return 'Unknown'
end
return Floor
