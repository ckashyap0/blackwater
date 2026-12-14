--!nonstrict
-- LEVEL 2: THE CLEARWELL (design: vault Floors/Floor 2.md; build sheet: repo tasks/Floor2_build_sheet.md).
-- One stage machine, same shape as Level3Floor. Jobs are StepHold jobs (short holds judged against the prop's gauge),
-- so E, ButtonX and the touch button all work with no new input code.
--   Arrival   the lift opens on the gallery over the full clearwell. "Control" (Marty, never named) comes on the radio.
--   Drain     two drain valves at opposite ends of the gallery (StepHold turns; a turn in the air lock kicks back).
--             When both are open the clearwell drains (Floors.RisingWater, stage 2). The floor-channel black water
--             wakes; PILLAR LAMP switches draw it off (the light rule, Floors.BlackWaterReach). Marty is seen once
--             between the pillars, then gone.
--   Chlorine  Control says the chlorinator is overdosing: shut both cylinder valves (holds), pull the isolator lever.
--             The 1962 notice on the wall says never to do it.
--   Pumps     three high-lift pumps: primer strokes, then START in the green, in the order on the pump card.
--             A wrong pump trips all three. When the last one runs, the inlet opens by itself (cut 'Flood').
--   Flood     the clearwell refills in stages; the crew climbs to the gallery. Everyone in GalleryZone ends it.
--             If the water reaches FailRise first, Floors.PushBack fades the crew stuck below up to GalleryCheckpoint.
--   Outlet    two penstock wheels on the gallery. With 2+ crew a wheel slips back if the other is not worked
--             (the two-man rule); solo nothing slips. Open: cut 'MainPrimed', the clearwell turns black, Control's last line.
--   Lift      back to the lift (objective completes on entering this stage, as on Level 3).
-- Nothing here hurts anyone: wading drains stamina and slows, black water snuffs torches.
local Config = require(game.ReplicatedStorage.Game.Shared.Config.Level2)
local Scope = require(game.ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local Refs = require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
local Cinematic = require(game.ReplicatedStorage.Game.Shared.Utilities.Cinematic)
local BlackWater = require(script.Parent.BlackWaterReach)
local RisingWater = require(script.Parent.RisingWater)
local PushBack = require(script.Parent.PushBack)
local StepHold = require(script.Parent.StepHold)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CS = game:GetService("CollectionService")
local CUT = { Flood = 4.6, MainPrimed = 6.2 } -- shot seconds + fades (Config.Cinematics.Level2)
local STAGES = Config.Stages
local VIEW_COS = math.cos(math.rad(65))
local ARRIVAL_SECONDS = 7
local function Ref(root, name)
	return Refs.Find(root, name)
end
local function inside(zone, pos)
	if not zone then
		return false
	end
	local l = zone.CFrame:PointToObjectSpace(pos)
	local h = zone.Size / 2
	return math.abs(l.X) <= h.X and math.abs(l.Y) <= h.Y and math.abs(l.Z) <= h.Z
end
local function rootOf(p)
	return p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end
local Floor = {}
Floor.__index = Floor

function Floor.new(model, number)
	return setmetatable({
		Model = model,
		Number = number,
		_state = "Inactive",
		_stage = "Arrival",
		_scope = Scope.new(),
		_rng = Random.new(),
		_queue = setmetatable({}, { __mode = "k" }),
		_said = {},
		_drains = {},
		_cyl = {},
		_cylCount = 0,
		_pumps = {},
		_pumpIdx = 1,
		_wheelAt = {},
		_wheelBy = {},
		_jobs = {},
		_stepJobs = {},
	}, Floor)
end
function Floor:_Now()
	return workspace:GetServerTimeNow()
end
function Floor:_Live()
	return self._state == "Active" and not self._context.IsSuspended()
end
function Floor:_StageIndex()
	return table.find(STAGES, self._stage) or 1
end
function Floor:_Crew()
	local out = {}
	for _, p in self._context.GetPlayers() do
		local rec = self._participants and typeof(p) == "Instance" and self._participants[tostring(p.UserId)]
		local admitted = (self._participants == nil and true)
			or (rec ~= nil and rec.connectionState == "Connected" and rec.lifeState == "Alive")
		local hum = typeof(p) == "Instance"
			and p:IsA("Player")
			and p.Character
			and p.Character:FindFirstChildOfClass("Humanoid")
		if
			typeof(p) == "Instance"
			and p:IsA("Player")
			and admitted
			and p:GetAttribute("EHLifeState") == "Alive"
			and rootOf(p)
			and (not hum or hum.Health > 0)
		then
			table.insert(out, p)
		end
	end
	return out
end
-- can any of the crew see this point (65 degree view, clear line)? (same test as Level3Floor)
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
		local head = p.Character:FindFirstChild("Head")
		local root = rootOf(p)
		if head and root then
			local d = point - head.Position
			local flat = Vector3.new(d.X, 0, d.Z)
			local look = root.CFrame.LookVector
			local inView = flat.Magnitude < 4 or Vector3.new(look.X, 0, look.Z).Unit:Dot(flat.Unit) > VIEW_COS
			if d.Magnitude < 160 and inView then
				local hit = workspace:Raycast(head.Position, d, params)
				if not hit or (hit.Position - point).Magnitude < 1 then
					return true
				end
			end
		end
	end
	return false
end
------------------------------------------------------------------ radio (RadioLine client protocol, as Level 3)
function Floor:_Line(player, who, kind, text, guard)
	do return end -- (Dec 13, Ryan: 'remove the whole radio thing, I only want it on floor 3 and ONLY once at the beginning')
	if self._state == "Stopped" or typeof(player) ~= "Instance" or not player.Parent then
		return
	end
	local t = os.clock()
	local free = self._queue[player] or 0
	local wait = math.max(0, free - t)
	local len = 2.2 + #text * 0.055
	self._queue[player] = math.max(free, t + wait + len + 0.4)
	task.delay(wait, function()
		if self._state == "Stopped" or not player.Parent or (guard and not guard()) then
			return
		end
		player:SetAttribute("EHRadioLine", text)
		player:SetAttribute("EHRadioWho", who)
		player:SetAttribute("EHRadioFace", 0)
		player:SetAttribute("EHRadioKind", kind)
		player:SetAttribute("EHRadioSeconds", len)
		player:SetAttribute("EHRadioAt", self:_Now())
	end)
end
-- Control speaks once per key. Kind 'Old' (the plain radio box): Level 3 drops kind 'Marty' on purpose.
function Floor:_Control(key, guard)
	if self._said[key] then
		return
	end
	local e = Config.Control[key]
	if not e then
		return
	end
	self._said[key] = true
	self._last = { who = e.who, text = e.text }
	for _, p in self:_Crew() do
		self:_Line(p, e.who, "Old", e.text, guard)
	end
end
-- a line with one name in it (The Count: Control names whoever is furthest behind)
function Floor:_ControlNamed(key, name, guard)
	if self._said[key] then
		return
	end
	local e = Config.Control[key]
	if not e or type(name) ~= "string" then
		return
	end
	self._said[key] = true
	local text = string.format(e.text, name)
	self._last = { who = e.who, text = text }
	for _, p in self:_Crew() do
		self:_Line(p, e.who, "Old", text, guard)
	end
end
function Floor:_Toast(player, text)
	if typeof(player) == "Instance" then
		player:SetAttribute("EHL3Toast", text)
		player:SetAttribute("EHL3ToastSerial", (player:GetAttribute("EHL3ToastSerial") or 0) + 1)
	end
end
function Floor:_Beat(name)
	self.Model:SetAttribute("Beat_" .. name, self:_Now())
end
function Floor:_Cut(id)
	local ok, err = pcall(Cinematic.Play, self.Model, id)
	if not ok then
		warn("[ElevatorHorror] Level 2 cut " .. id .. ": " .. tostring(err))
		return
	end
	self._cutUntil = os.clock() + Cinematic.LEAD + (CUT[id] or 5)
end
function Floor:InCut()
	return os.clock() < (self._cutUntil or 0)
end
function Floor:_LureLit(name)
	local l = Ref(self.Model, name)
	return l ~= nil and l:GetAttribute("Lit") == true
end
function Floor:_ReachIn(zone)
	if not self._water then
		return nil
	end
	for _, r in self._water._reaches do
		if r.folder:GetAttribute("Zone") == zone then
			return r
		end
	end
end
------------------------------------------------------------------ stages
function Floor:_SetStage(stage)
	if self._stage == stage then
		return
	end
	self._stage = stage
	local m = self.Model
	m:SetAttribute("Stage", stage)
	m:SetAttribute("StageAt", self:_Now())
	local line = { Drain = "C2", Chlorine = "C3", Pumps = "C4", Flood = "C5", Outlet = "C6" }
	if line[stage] then
		task.delay(1, function()
			if self._state == "Active" and self._stage == stage then
				self:_Control(line[stage])
			end
		end)
	end
	if stage == "Flood" then
		self:_StartRefill()
	end
	if stage == "Outlet" then
		self._outletFrom = os.clock()
	end
	if stage == "Lift" then
		local ok, code = self._context.CompleteObjective()
		if not ok then
			warn("[ElevatorHorror] Level 2 objective: " .. tostring(code))
		else
			self._state = "Completed"
			self:_StopHazards()
		end
	end
	self:_Publish()
end
-- wading and film effects end with the floor's objective (Level 3 does the same on completion)
function Floor:_StopHazards()
	if self._hazardsStopped then
		return
	end
	self._hazardsStopped = true
	for n = 1, 2 do
		local l = Ref(self.Model, "PillarLure" .. n)
		if l then
			BlackWater.SetLure(l, false)
		end
	end
	if self._water then
		pcall(function()
			self._water:Stop()
		end)
	end
	if self._flood then
		pcall(function()
			self._flood:Stop()
		end)
	end
end
function Floor:_Next()
	local i = self:_StageIndex()
	if STAGES[i + 1] then
		self:_SetStage(STAGES[i + 1])
	end
end
------------------------------------------------------------------ the clearwell level
function Floor:_DrainProgress()
	local w = self._flood
	if not w or not self._drainAt then
		return 0
	end
	return math.clamp((self:_Now() - self._drainAt) / Config.Water.DrainSeconds, 0, 1)
end
function Floor:_StartDrain()
	if self._drainAt then
		return
	end
	self._drainAt = self:_Now()
	self.Model:SetAttribute("DrainStartAt", self._drainAt)
	if self._flood then
		self._flood:ToStage(2, Config.Water.DrainSeconds)
	end
	self:_Beat("DrainStart")
	self:_Publish()
end
function Floor:_Drained()
	if self._stage ~= "Drain" then
		return
	end
	self.Model:SetAttribute("DrainedAt", self:_Now())
	-- the floor channels of the hall are exposed: their black water wakes
	if self._water then
		for _, r in self._water._reaches do
			if r.folder:GetAttribute("Zone") == "Hall" then
				self._water:Wake(r.id)
			end
		end
	end
	self._sightFrom = os.clock() + Config.Sighting.After
	self:_Next()
end
function Floor:_StartRefill()
	local W = Config.Water
	local serial = (self._refillSerial or 0) + 1
	self._refillSerial = serial
	self:_Beat("PumpsOn")
	task.delay(W.RefillDelay, function()
		if self._state ~= "Active" or self._refillSerial ~= serial then
			return
		end
		self:_Beat("InletOpens")
		self:_Cut("Flood")
		self.Model:SetAttribute("RefillAt", self:_Now())
		local t = 0
		for _, s in W.Refill do
			task.delay(t, function()
				if self._state == "Stopped" or self._refillSerial ~= serial or not self._flood then
					return
				end
				self._flood:ToStage(s.stage, s.seconds)
				local function counting()
					return self._stage == "Flood" and not self._reckoned and self._refillSerial == serial
				end
				if counting() and s.count then
					self:_Control(s.count, counting)
				end
				if counting() and s.lamps then
					self:_Beat(s.lamps)
				end
				if counting() and s.name then
					local who = self:_Straggler()
					if who then
						self:_ControlNamed(#self:_Crew() <= 1 and "LastSolo" or "Last", who.DisplayName, counting)
					end
				end
			end)
			t += s.seconds
		end
	end)
end
-- the crew member below the gallery who is furthest from the checkpoint (nil when everyone is up)
function Floor:_Straggler()
	local zone, cp = Ref(self.Model, "GalleryZone"), Ref(self.Model, "GalleryCheckpoint")
	local best, far = nil, -1
	for _, p in self:_Crew() do
		local r = rootOf(p)
		if r and cp and not inside(zone, r.Position) then
			local d = (r.Position - cp.Position).Magnitude
			if d > far then
				best, far = p, d
			end
		end
	end
	return best
end
-- the water reached FailRise while someone was still below: fade them up to the gallery (nobody is hurt)
function Floor:_FloodFail()
	if self._stage ~= "Flood" or self._state ~= "Active" or self._reckoned or self._failPending then
		return
	end
	self._failPending = true
	local zone = Ref(self.Model, "GalleryZone")
	local below = {}
	for _, p in self:_Crew() do
		local r = rootOf(p)
		if r and not inside(zone, r.Position) then
			table.insert(below, p)
		end
	end
	self.Model:SetAttribute("FloodFailAt", self:_Now())
	if #below > 0 then
		PushBack.Run(below, Ref(self.Model, "GalleryCheckpoint"), {
			onMoved = function()
				self:_Reckoning()
			end,
		})
	else
		self:_Reckoning()
	end
end
function Floor:_FloodStep()
	if self._stage ~= "Flood" or not self.Model:GetAttribute("RefillAt") or self._failPending then
		return
	end
	local zone = Ref(self.Model, "GalleryZone")
	local crew = self:_Crew()
	local all = #crew > 0
	for _, p in crew do
		local r = rootOf(p)
		if not (r and inside(zone, r.Position)) then
			all = false
			break
		end
	end
	if all then
		self._allUpAt = self._allUpAt or os.clock()
		if os.clock() - self._allUpAt >= Config.Gallery.Grace then
			self:_Reckoning()
		end
	else
		self._allUpAt = nil
	end
end
-- everyone is on the gallery: the surface goes still and black, and in its reflection the crew has one extra
-- figure standing behind them (ReflectMarty, under the surface, mirrored). Nobody is there on the gallery.
-- put a parked mirror figure back for `seconds`
function Floor:_Flash(name, seconds)
	local e = self._reflect and self._reflect[name]
	if not e or self._state == "Stopped" then
		return
	end
	e.inst.Parent = e.parent
	e.serial = (e.serial or 0) + 1
	local serial = e.serial
	task.delay(seconds, function()
		if e.serial == serial then
			e.inst.Parent = nil
		end
	end)
end
-- THE MIRROR: the full tank is a still mirror. Once someone has stood at the rail (MirrorZone) for Mirror.Stand s, or
-- after Mirror.Fallback s, a drip pulls eyes down and the reflection holds one figure too many for ShowFor s.
function Floor:_MirrorStep(dt)
	if self._mirrored or not self._mirrorFrom or self._drainAt then
		return
	end
	local M = Config.Mirror
	local zone = Ref(self.Model, "MirrorZone")
	local dwell, best = {}, 0
	for _, p in self:_Crew() do
		local r = rootOf(p)
		if r and inside(zone, r.Position) then
			dwell[p] = ((self._railFor or {})[p] or 0) + dt
			best = math.max(best, dwell[p])
		end
	end
	self._railFor = dwell -- per player: leaving the rail resets only that player's time
	if best >= M.Stand or os.clock() - self._mirrorFrom >= M.Fallback then
		self._mirrored = true
		self:_Beat("MirrorCue")
		task.delay(M.CueLead, function()
			if self._state == "Active" and not self._drainAt then
				self.Model:SetAttribute("MirrorAt", self:_Now())
				self:_Beat("Mirror")
				self:_Flash("ReflectMarty", M.ShowFor)
			end
		end)
	end
end
function Floor:_Reckoning()
	if self._stage ~= "Flood" or self._reckoned then
		return
	end
	self._reckoned = true
	self._refillSerial = (self._refillSerial or 0) + 1
	if self._flood then
		self._flood:ToHeight(self._flood:Rise(), 0)
	end
	local R = Config.Reckoning
	self.Model:SetAttribute("ReckoningAt", self:_Now())
	self:_Beat("Reckoning")
	task.delay(Config.Reckoning.ShowAt, function()
		if self._state == "Active" and self._stage == "Flood" then
			self:_Flash("ReflectMartyClose", Config.Reckoning.ShowFor)
		end
	end)
	task.delay(R.LineAt, function()
		if self._state == "Active" and self._stage == "Flood" then
			self:_Control("Count")
		end
	end)
	task.delay(R.Hold, function()
		if self._state == "Active" and self._stage == "Flood" then
			self:_Next()
		end
	end)
	self:_Publish()
end
------------------------------------------------------------------ Marty: one sighting between the pillars
function Floor:_SightingStep()
	local npc = self._npc
	if not npc or self._sightDone or not self._sightFrom or os.clock() < self._sightFrom then
		return
	end
	local S = Config.Sighting
	if not npc.Parent then
		-- he only arrives where nobody is looking
		local pos = self._npcPivot.Position + Vector3.new(0, 3, 0)
		if self:_Seen(pos, npc) then
			return
		end
		npc.Parent = self._npcParent
		self._shownAt = os.clock()
		self.Model:SetAttribute("MartySightingAt", self:_Now())
		return
	end
	local pos = npc:GetPivot().Position + Vector3.new(0, 3, 0)
	if self:_Seen(pos, npc) then
		self._seenFor = (self._seenFor or 0) + (self._dt or 0.1)
	end
	if (self._seenFor or 0) >= S.SeenFor or os.clock() - self._shownAt > S.Max then
		-- gone the moment nobody is looking (never seen walking off)
		if not self:_Seen(pos, npc) then
			npc.Parent = nil
			self._sightDone = true
			self.Model:SetAttribute("MartyGoneAt", self:_Now())
		end
	end
end
------------------------------------------------------------------ the outlet (two-man rule)
-- is a live crew member other than `except` standing within `radius` studs of a Ref?
function Floor:_SomeoneAt(refName, except, radius)
	local t = Ref(self.Model, refName)
	if not t then
		return false
	end
	for _, p in self:_Crew() do
		local r = rootOf(p)
		if p ~= except and r and (r.Position - t.Position).Magnitude <= radius then
			return true
		end
	end
	return false
end
-- the two-man rule: with two or more live crew ON THE GALLERY, a turn holds only if the other wheel was turned
-- by someone else in the last Together seconds. After Fallback seconds in the stage the rule lifts (an idle or
-- missing player never locks the floor); one crew member on the gallery never slips.
function Floor:_TwoManActive()
	if self._stage ~= "Outlet" then
		return false
	end
	if os.clock() - (self._outletFrom or os.clock()) > Config.Step.Outlet.Fallback then
		return false
	end
	local zone, n = Ref(self.Model, "GalleryZone"), 0
	for _, p in self:_Crew() do
		local r = rootOf(p)
		if r and inside(zone, r.Position) then
			n += 1
		end
	end
	return n >= 2
end
function Floor:_OutletSlip(id, player)
	if not self:_TwoManActive() then
		return false
	end
	local other = id == "BW2OutletA" and "BW2OutletB" or "BW2OutletA"
	local T = Config.Step.Outlet.Together
	local now = self:_Now()
	if now - (self._wheelAt[other] or -1e9) > T and now - (self._wheelAt[id] or -1e9) > T then
		return false -- the first turn (or the first after both wheels went cold) starts it
	end
	if self._wheelBy[other] == player then
		return true
	end
	return now - (self._wheelAt[other] or -1e9) > T
end
function Floor:_OpenOutlet()
	if self._outletOpen then
		return
	end
	self._outletOpen = true
	local m = self.Model
	m:SetAttribute("OutletOpenAt", self:_Now())
	self:_Cut("MainPrimed")
	self:_Beat("MainPrimed")
	task.delay(Config.Payoff.After, function()
		if self._state ~= "Stopped" and (self._stage == "Outlet" or self._stage == "Lift") then
			self:_Control("C7")
		end
	end)
	task.delay(Config.Payoff.LiftAfter, function()
		while self._state == "Active" and self._context.IsSuspended() do
			task.wait(0.5)
		end
		if self._state == "Active" and self._stage == "Outlet" then
			self:_SetStage("Lift")
		end
	end)
	self:_Publish()
end
------------------------------------------------------------------ publish (objective bar + interaction enables)
function Floor:_PumpOrderText()
	return table.concat(self._pumpOrder, " - ")
end
function Floor:_Publish()
	local m = self.Model
	local st = self._stage
	local T = Config.Text
	local text, targets = "", {}
	if st == "Arrival" then
		text = T.Arrival
	elseif st == "Drain" then
		if self._drainAt then
			text = string.format(T.DrainWait, math.floor(self:_DrainProgress() * 100))
		else
			local n = 0
			for _, k in { "A", "B" } do
				if self._drains[k] then
					n += 1
				else
					table.insert(targets, "DrainValve" .. k)
				end
			end
			text = string.format(T.Drain, n)
		end
	elseif st == "Chlorine" then
		if self._cylCount < 2 then
			text = string.format(T.Chlorine, self._cylCount)
			for i = 1, 2 do
				if not self._cyl[i] then
					table.insert(targets, "CylinderValve" .. i)
				end
			end
		else
			text = T.ChlorineLever
			targets = { "ChlorLever" }
		end
	elseif st == "Pumps" then
		text = string.format(T.Pumps, self._pumpIdx - 1)
		targets = { "PumpCard" }
	elseif st == "Flood" then
		text = T.Flood
		targets = { "GalleryLadder" }
	elseif st == "Outlet" then
		local a = self._stepJobs.BW2OutletA
		local b = self._stepJobs.BW2OutletB
		local N = Config.Step.Outlet.Turns
		local pa, pb = a and a.step or 0, b and b.step or 0
		text = string.format(not self:_TwoManActive() and T.OutletSolo or T.Outlet, pa, N, pb, N)
		if not (a and a.finished) then
			table.insert(targets, "OutletWheelA")
		end
		if not (b and b.finished) then
			table.insert(targets, "OutletWheelB")
		end
	else
		text = T.Lift
		targets = { "ControlBox" }
	end
	-- the hall film: a side job for whoever is free, while the floor of the tank is walked
	if
		(st == "Chlorine" or st == "Pumps")
		and self._hallFilmNear
		and not (self:_LureLit("PillarLure1") and self:_LureLit("PillarLure2"))
	then
		text = text .. "  " .. T.HallFilm
		for i = 1, 2 do
			if not self:_LureLit("PillarLure" .. i) then
				table.insert(targets, "PillarLamp" .. i)
			end
		end
	end
	local enable = self._context.SetInteractionEnabled
	if enable then
		local live = self._state == "Active"
		for _, k in { "A", "B" } do
			enable("BW2Drain" .. k, live and st == "Drain" and not self._drains[k])
		end
		for i = 1, 2 do
			enable("BW2Cylinder" .. i, live and st == "Chlorine" and not self._cyl[i])
		end
		enable("BW2ChlorLever", live and st == "Chlorine" and self._cylCount >= 2)
		for i = 1, 3 do
			enable("BW2Pump" .. i, live and st == "Pumps" and not self._pumps[i])
		end
		for i = 1, 2 do
			enable(
				"BW2PillarLamp" .. i,
				live and (st == "Chlorine" or st == "Pumps" or st == "Flood") and not self:_LureLit("PillarLure" .. i)
			)
		end
		for _, k in { "A", "B" } do
			local j = self._stepJobs["BW2Outlet" .. k]
			enable("BW2Outlet" .. k, live and st == "Outlet" and not (j and j.finished))
		end
	end
	m:SetAttribute("TaskText", text)
	m:SetAttribute("TaskTargets", table.concat(targets, ","))
	m:SetAttribute("TaskTarget", targets[1] or "")
	m:SetAttribute("TaskCount", #STAGES)
	m:SetAttribute("TaskIndex", self:_StageIndex())
	m:SetAttribute("TaskActive", self._state == "Active" or self._state == "Completed")
	m:SetAttribute("Stage", st)
	m:SetAttribute("PumpsStarted", self._pumpIdx - 1)
	m:SetAttribute("TaskRevision", (m:GetAttribute("TaskRevision") or 0) + 1)
end
------------------------------------------------------------------ prepare
function Floor:Prepare(context)
	assert(not self._context, "Already prepared")
	self._context = context
	local m = self.Model
	local S = Config.Step
	local T = Config.Text
	m:SetAttribute("Stage", "Arrival")
	for _, a in
		{ "DrainStartAt", "DrainedAt", "RefillAt", "FloodFailAt", "OutletOpenAt", "MartySightingAt", "MartyGoneAt" }
	do
		m:SetAttribute(a, nil)
	end
	-- this run's pump order (the card shows it: SurfaceGui text on PumpCard, read by the client from PumpOrder)
	self._pumpOrder = { 1, 2, 3 }
	for i = 3, 2, -1 do
		local j = self._rng:NextInteger(1, i)
		self._pumpOrder[i], self._pumpOrder[j] = self._pumpOrder[j], self._pumpOrder[i]
	end
	m:SetAttribute("PumpOrder", table.concat(self._pumpOrder, ","))
	local card = Ref(m, "PumpCard")
	local orderLabel = card and card:FindFirstChild("Order", true)
	if orderLabel and orderLabel:IsA("TextLabel") then
		orderLabel.Text = "START ORDER  " .. self:_PumpOrderText()
	end
	-- black water in the floor channels (asleep until the tank is drained) and the pillar lamps that draw it
	self._water = BlackWater.new(m)
	self._water:Prepare(context)
	self._water.OnLureOut = function()
		self:_Publish()
	end
	for i = 1, 2 do
		local l = Ref(m, "PillarLure" .. i)
		if l then
			CS:AddTag(l, "BWLure")
			l:SetAttribute("Lit", false)
		end
	end
	-- the clearwell level
	local folder = Ref(m, "Clearwell")
	if folder then
		self._flood = RisingWater.new(folder, {
			now = function()
				return self:_Now()
			end,
			crew = function()
				return self:_Crew()
			end,
			drain = function(p, a)
				if context.DrainStamina then
					context.DrainStamina(p, a)
				end
			end,
			slow = function(p, mult)
				if context.SetSpeedModifier then
					context.SetSpeedModifier(p, "L2Flood", mult)
				end
			end,
			onFail = function()
				self:_FloodFail()
			end,
		})
	end
	-- the mirrored figures under the surface (THE MIRROR, THE RECKONING): authored visible, parked out of the world
	-- by the server and put back only for their moment, so every client (late joiners too) agrees
	self._reflect = {}
	for _, n in { "ReflectMarty", "ReflectMartyClose" } do
		local r = Ref(m, n)
		if r then
			self._reflect[n] = { inst = r, parent = r.Parent }
			r.Parent = nil
		end
	end
	-- Marty, for the sighting (parked out of the world until his moment)
	local mk = m:FindFirstChild("MartyMarkers")
	self._npc = mk and mk:FindFirstChild("Marty")
	if self._npc then
		self._npcParent = self._npc.Parent
		self._npcPivot = self._npc:GetPivot()
		self._npc.Parent = nil
	end

	for ref, deg in
		{
			DrainValveA = S.Drain.SpinDeg,
			DrainValveB = S.Drain.SpinDeg,
			OutletWheelA = S.Outlet.SpinDeg,
			OutletWheelB = S.Outlet.SpinDeg,
		}
	do
		local t = Ref(m, ref)
		if t and t:GetAttribute("SpinDeg") == nil then
			t:SetAttribute("SpinDeg", deg)
		end
	end
	local GREEN, RED = Color3.fromRGB(120, 220, 140), Color3.fromRGB(240, 90, 80)
	local function job(id, refName, label, def, can, done)
		def.interactionId = id
		def.target = Refs.Get(m, refName)
		def.label = label
		def.allowedRunPhases = { FloorActive = true }
		local sz = def.target.Size
		if math.max(sz.X, sz.Y, sz.Z) < 2.5 and def.target:GetAttribute("EHAimAssist") == nil then
			def.target:SetAttribute("EHAimAssist", 0.8)
		end
		def.canUse = function(player)
			if self._state ~= "Active" or context.IsSuspended() or self:InCut() then
				return false, "Unavailable"
			end
			return can(player)
		end
		def.complete = function(player)
			if self._state ~= "Active" or context.IsSuspended() then
				return false, "Unavailable"
			end
			local ok, why = can(player)
			if not ok then
				return false, why or "Unavailable"
			end
			return done(player)
		end
		self._jobs[id] = def
		context.RegisterInteraction(def)
	end
	local function stepJob(id, refName, def, can)
		def.id = id
		def.target = Refs.Get(m, refName)
		def.now = function()
			return self:_Now()
		end
		if def.gaugeRef then
			def.gauge = Ref(m, def.gaugeRef)
		end
		local sh = StepHold.new(def)
		self._stepJobs[id] = sh
		job(id, refName, def.firstLabel or "USE", { holdDuration = Config.Holds.Step }, function(player)
			local ok, why = can(player)
			if not ok then
				return false, why
			end
			sh._lastPlayer = player
			return sh:Can(player)
		end, function(player)
			sh._lastPlayer = player
			return sh:Land(player)
		end)
		sh:_Spin()
		sh:Refresh()
		return sh
	end
	local function at(stage)
		return self._stage == stage
	end

	-- 1 drain valves A and B: turns; each throws the needle up and it settles (a turn in the air lock kicks back)
	local DS = S.Drain
	for _, k in { "A", "B" } do
		local function needle(j, now)
			return math.clamp(1 - (now - (j.pushAt or -1e9)) / DS.Settle, 0, 1)
		end
		stepJob("BW2Drain" .. k, "DrainValve" .. k, {
			steps = DS.Turns,
			spin = true,
			gaugeRef = "GaugeDrain" .. k,
			title = "AIR",
			firstLabel = "OPEN DRAIN",
			zones = { green = { 0, DS.RedAt }, red = { DS.RedAt, 1 } },
			label = function(j, now)
				if needle(j, now) > DS.RedAt then
					return T.DrainWait2
				end
				return string.format(T.DrainTurn, math.min(j.step + 1, DS.Turns), DS.Turns)
			end,
			read = function(j, now)
				if j.finished then
					return 0, "OPEN", GREEN
				end
				local v = needle(j, now)
				if v > DS.RedAt then
					return v, "WAIT", RED
				end
				return v, string.format("TURN %d/%d", math.min(j.step + 1, DS.Turns), DS.Turns), GREEN
			end,
			check = function(j, _phase, now)
				if needle(j, now) > DS.RedAt then
					return "TooSoon"
				end
			end,
			kick = function(j, player)
				j.pushAt = self:_Now()
				self:_Toast(player, T.AirLock)
				return 1
			end,
			step = function(j)
				j.pushAt = self:_Now()
			end,
			done = function()
				self._drains[k] = true
				m:SetAttribute("Drain" .. k .. "OpenAt", self:_Now())
				if self._drains.A and self._drains.B then
					self:_StartDrain()
				else
					self:_Publish()
				end
				return true, "Open"
			end,
		}, function()
			if not at("Drain") or self._drains[k] then
				return false, "Unavailable"
			end
			return true
		end)
	end
	-- 1b pillar lamps (optional): the hall film runs to the lit lamp and leaves the walkway
	for i = 1, 2 do
		job("BW2PillarLamp" .. i, "PillarLamp" .. i, "PILLAR LAMP", { holdDuration = Config.Holds.Lamp }, function()
			if self._stage == "Arrival" or self._stage == "Drain" or self:_LureLit("PillarLure" .. i) then
				return false, "Unavailable"
			end
			return true
		end, function()
			local l = Ref(m, "PillarLure" .. i)
			if l then
				l:SetAttribute("LureSeconds", Config.Light.LampSeconds)
				BlackWater.SetLure(l, true)
			end
			-- (as Level 3's Dec 11 fix) the lamp always goes out on time, even if the film never reaches it
			self._lampSerial = self._lampSerial or {}
			self._lampSerial[i] = (self._lampSerial[i] or 0) + 1
			local serial = self._lampSerial[i]
			task.delay(Config.Light.LampSeconds + 1, function()
				if self._state == "Stopped" or self._lampSerial[i] ~= serial or not l then
					return
				end
				if BlackWater.SetLure(l, false) then
					self:_Publish()
				end
			end)
			m:SetAttribute("LureOn_PillarLure" .. i, self:_Now())
			self:_Publish()
			return true, "On"
		end)
	end
	-- 2 chlorine: two cylinder valves (holds), then the isolator lever
	for i = 1, 2 do
		job(
			"BW2Cylinder" .. i,
			"CylinderValve" .. i,
			"SHUT CYLINDER",
			{ holdDuration = Config.Holds.Cylinder },
			function()
				if not at("Chlorine") or self._cyl[i] then
					return false, "Unavailable"
				end
				return true
			end,
			function()
				self._cyl[i] = true
				self._cylCount += 1
				m:SetAttribute("Cylinder" .. i .. "ShutAt", self:_Now())
				if self._cylCount == 1 then
					self:_Control("Chlor")
				elseif self._cylCount == 2 then
					self:_Beat("ChlorDark")
					task.delay(2.8, function()
						local function inDark()
							return self._state == "Active" and self._stage == "Chlorine"
						end
						if inDark() then
							self:_Control("Dark", inDark)
						end
					end)
				end
				self:_Publish()
				return true, "Shut"
			end
		)
	end
	stepJob("BW2ChlorLever", "ChlorLever", {
		steps = S.Lever.Steps,
		spin = true,
		firstLabel = "ISOLATE",
		done = function()
			m:SetAttribute("ChlorineOffAt", self:_Now())
			self:_Beat("ChlorineOff")
			self:_Next()
			return true, "Isolated"
		end,
	}, function()
		if not at("Chlorine") or self._cylCount < 2 then
			return false, "Unavailable"
		end
		return true
	end)
	-- 3 high-lift pumps: primer strokes, then START while the sweep is in the green; in the card's order
	local PS = S.Pump
	local function sweep(j, now)
		return ((now - (j.primedAt or now)) / PS.Sweep) % 1
	end
	for i = 1, 3 do
		stepJob("BW2Pump" .. i, "HighLift" .. i, {
			steps = PS.Strokes + 1,
			spin = true,
			gaugeRef = "GaugePump" .. i,
			title = "PUMP " .. i,
			firstLabel = "PRIME PUMP",
			zones = { green = PS.Window },
			label = function(j)
				if j.step < PS.Strokes then
					return string.format(T.Prime, j.step + 1, PS.Strokes)
				end
				return T.Start
			end,
			read = function(j, now)
				if j.finished then
					return 1, "RUNNING", GREEN
				end
				if j.step < PS.Strokes then
					return 0, string.format("PRIME %d/%d", j.step, PS.Strokes), RED
				end
				return sweep(j, now), "START", GREEN
			end,
			check = function(j, phase, now)
				if self._pumpOrder[self._pumpIdx] ~= i then
					return "Trip"
				end
				if phase == "land" and j.step == PS.Strokes then
					local v = sweep(j, now)
					local lo, hi = PS.Window[1], PS.Window[2]
					local late = (v - hi) * PS.Sweep
					if not (v >= lo and v <= hi) and not (late > 0 and late <= PS.Grace) then
						return "Misfire"
					end
				end
			end,
			kick = function(_j, player, key)
				if key == "Trip" then
					self:_Toast(player, T.PumpTrip)
					self:_Beat("PumpTrip")
					for n = 1, 3 do
						self._pumps[n] = nil
						local o = self._stepJobs["BW2Pump" .. n]
						if o then
							o:Reset()
						end
					end
					self._pumpIdx = 1
					m:SetAttribute("PumpTripAt", self:_Now())
					self:_Control("Stall")
					self:_Publish()
					return 0
				end
				self:_Toast(player, T.Misfire)
				return 1
			end,
			step = function(j)
				if j.step == PS.Strokes then
					j.primedAt = self:_Now()
				end
			end,
			done = function()
				self._pumps[i] = true
				self._pumpIdx += 1
				m:SetAttribute("Pump" .. i .. "OnAt", self:_Now())
				if self._pumpIdx > 3 then
					self:_Next()
				else
					self:_Publish()
				end
				return true, "Running"
			end,
		}, function()
			if not at("Pumps") or self._pumps[i] then
				return false, "Unavailable"
			end
			return true
		end)
	end
	-- 4 the outlet penstock: two wheels; with 2+ crew each turn needs the other wheel worked recently
	local OS = S.Outlet
	for _, k in { "A", "B" } do
		local id = "BW2Outlet" .. k
		stepJob(id, "OutletWheel" .. k, {
			steps = OS.Turns,
			spin = true,
			gaugeRef = "GaugeOutlet" .. k,
			title = "PENSTOCK " .. k,
			firstLabel = "OPEN OUTLET",
			label = function(j)
				return string.format(T.WheelTurn, math.min(j.step + 1, OS.Turns), OS.Turns)
			end,
			read = function(j)
				if j.finished then
					return 1, "OPEN", GREEN
				end
				return j.step / OS.Turns, string.format("%d/%d", j.step, OS.Turns), GREEN
			end,
			check = function(j, phase)
				if phase == "land" and self:_OutletSlip(id, j._lastPlayer) then
					return "Slip"
				end
			end,
			kick = function(_j, player)
				self:_Toast(player, T.Unwound)
				return 1
			end,
			step = function(_j, player)
				self._wheelAt[id] = self:_Now()
				self._wheelBy[id] = player
				self:_Publish()
			end,
			done = function(_j, player)
				self._wheelAt[id] = self:_Now()
				self._wheelBy[id] = player
				local a, b = self._stepJobs.BW2OutletA, self._stepJobs.BW2OutletB
				if a and a.finished and b and b.finished then
					self:_OpenOutlet()
				else
					self:_Publish()
				end
				return true, "Open"
			end,
		}, function()
			if not at("Outlet") then
				return false, "Unavailable"
			end
			return true
		end)
	end
end
------------------------------------------------------------------ tick
function Floor:_Step(dt)
	self._dt = dt
	if not self:_Live() then
		return
	end
	local m = self.Model
	if self._stage == "Arrival" and os.clock() - (self._activeAt or os.clock()) > ARRIVAL_SECONDS then
		self:_SetStage("Drain")
	end
	if self._water then
		self._water:Step(dt)
	end
	if self._flood then
		self._flood:Step(dt)
		m:SetAttribute("ClearwellRise", self._flood:Rise())
	end
	if self._stage == "Drain" and self._drainAt then
		local before = self._lastDrainPct
		local pct = math.floor(self:_DrainProgress() * 20)
		if pct ~= before then
			self._lastDrainPct = pct
			self:_Publish()
		end
		if self:_DrainProgress() >= 1 then
			self:_Drained()
		end
	end
	-- is a hall film near anyone's path? (only for the objective hint)
	local near = false
	local hall = self:_ReachIn("Hall")
	if hall and not hall.folder:GetAttribute("Asleep") then
		for _, p in self:_Crew() do
			local r = rootOf(p)
			if r and self._water:Covers(hall, r.Position, 18) then
				near = true
				break
			end
		end
	end
	if near ~= (self._hallFilmNear == true) then
		self._hallFilmNear = near
		self:_Publish()
	end
	local crew = self:_Crew()
	local seen = self._known or {}
	local changed = false
	local present = {}
	for _, p in crew do
		present[p] = true
		if not seen[p] then
			changed = true
			if self._known and self._last then
				self:_Line(p, self._last.who, "Old", self._last.text)
			end
		end
	end
	for p in seen do
		if not present[p] then
			changed = true
		end
	end
	self._known = present
	if changed then
		self._allUpAt = nil
		self:_Publish()
	end
	-- the outlet's objective text follows the two-man rule (it lifts after Fallback s, or with one crew up)
	if self._stage == "Outlet" then
		local tm = self:_TwoManActive()
		if tm ~= self._lastTwoMan then
			self._lastTwoMan = tm
			self:_Publish()
		end
	end
	self:_MirrorStep(dt)
	self:_SightingStep()
	self:_FloodStep()
	-- labels and gauges of the jobs in play
	self._refreshT = (self._refreshT or 0) + dt
	if self._refreshT >= 0.08 then
		self._refreshT = 0
		for _, sh in self._stepJobs do
			if not sh.finished then
				sh:Refresh()
			end
		end
	end
end
------------------------------------------------------------------ lifecycle
function Floor:Activate()
	assert(self._context)
	self._state = "Active"
	self._activeAt = os.clock()
	self.Model:SetAttribute("ActivatedAt", self:_Now())
	if self._context.SetStatus then
		self._context.SetStatus("LEVEL 2")
	end
	self._scope:Add(RunService.Heartbeat:Connect(function(dt)
		local ok, err = pcall(self._Step, self, math.min(dt, 1 / 15))
		if not ok and not self._warned then
			self._warned = true
			warn("[ElevatorHorror] Level 2 step: " .. tostring(err))
		end
	end))
	task.delay(1.5, function()
		if self._state == "Active" then
			self:_Control("C1")
		end
	end)
	self._mirrorFrom = os.clock()
	self:_Publish()
end
function Floor:GetObjectiveSnapshot()
	return { status = self._state, progress = self:_StageIndex() - 1 }
end
function Floor:OnParticipantStateChanged(snapshot)
	self._participants = snapshot.participants
end
function Floor:Stop()
	if self._state == "Stopped" then
		return
	end
	self._refillSerial = (self._refillSerial or 0) + 1
	if self._water then
		pcall(function()
			self._water:Stop()
		end)
	end
	if self._flood then
		pcall(function()
			self._flood:Stop()
		end)
	end
	for _, e in self._reflect or {} do
		e.serial = (e.serial or 0) + 1
		e.inst.Parent = nil
	end
	if self._npc then
		self._npc.Parent = nil
	end
	-- (Marty and the mirror figures stay parked: putting them back would show them on the departing floor)
	for _, p in Players:GetPlayers() do
		p:SetAttribute("EHL3Toast", nil)
	end
	self._state = "Stopped"
	self.Model:SetAttribute("TaskActive", false)
	self._scope:Destroy()
end
function Floor:Destroy()
	self:Stop()
end
-- STUDIO ONLY (ElevatorDebug "L2:<cmd>" once ElevatorService forwards it, as for L3)
--   Stage=<name>  jump to a stage (earlier jobs count as done)   Do=<interactionId>  finish that job now
--   Outlet  open the outlet now   State  one-line dump
function Floor:Debug(cmd)
	if not RunService:IsStudio() then
		return "StudioOnly"
	end
	local k, v = string.match(cmd, "^(%w+)=(%w+)$")
	if self._state ~= "Active" and cmd ~= "State" then
		return "NotActive"
	end
	if k == "Stage" and v == self._stage then
		return "AlreadyThere"
	end
	if k == "Stage" and table.find(STAGES, v) and table.find(STAGES, v) < self:_StageIndex() then
		return "NoBackwards" -- (rebuilding earlier job state is not supported: restart the run)
	end
	if k == "Stage" and table.find(STAGES, v) then
		local idx = table.find(STAGES, v)
		local function past(name)
			return idx > (table.find(STAGES, name) or math.huge)
		end
		if past("Drain") then
			self._drains = { A = true, B = true }
			self._drainAt = self._drainAt or self:_Now() - Config.Water.DrainSeconds
			if self._flood then
				self._flood:ToStage(2, 0)
			end
		end
		if past("Chlorine") then
			self._cyl = { true, true }
			self._cylCount = 2
		end
		if past("Pumps") then
			for i = 1, 3 do
				self._pumps[i] = true
			end
			self._pumpIdx = 4
		end
		if past("Flood") then
			self._refillSerial = (self._refillSerial or 0) + 1
			self._reckoned = true
		end
		for _, sh in self._stepJobs do
			local s = sh.id
			local done = (s:find("Drain") and past("Drain"))
				or (s == "BW2ChlorLever" and past("Chlorine"))
				or (s:find("Pump") and past("Pumps"))
			if done and not sh.finished then
				sh.step = sh.steps or sh.step
				sh.finished = true
				sh:_Spin()
			end
		end
		self._stage = STAGES[idx - 1] or "Arrival"
		self:_SetStage(v)
		return "true"
	elseif k == "Do" then
		local sh = self._stepJobs[v]
		if sh then
			return tostring((sh:Finish(nil)))
		end
		local d = self._jobs[v]
		if d then
			return tostring((d.complete(Players:GetPlayers()[1] or { UserId = 0 })))
		end
		return "NoJob"
	elseif cmd == "Outlet" then
		self:_OpenOutlet()
		return "true"
	elseif cmd == "State" then
		return string.format(
			"stage=%s state=%s rise=%.1f pumps=%d cyl=%d outlet=%s",
			self._stage,
			self._state,
			self._flood and self._flood:Rise() or -1,
			self._pumpIdx - 1,
			self._cylCount,
			tostring(self._outletOpen)
		)
	end
	return "Unknown"
end
return Floor
