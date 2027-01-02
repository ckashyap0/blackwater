--!nonstrict
-- LEVEL 2: THE CLEARWELL (R101, Ryan 2026-12-29). One stage machine, same shape as Level3Floor.
--   Arrival   a clean corridor and a ringing intercom. Control tells you the rule
--   Drain     two drain valves on the gallery; somebody walks past in the water under you
--   Pillars   four lamp switches on the tank floor, any order, in the dark. From here he hunts you (Floors.MartyF2, F2Cues)
--   Cracks    three pillars have split: fit a clamp round each
--   Chlorine  one of five cylinders leaks (listen, look for the vapour): shut it, pull the lever. The lights go out
--   Breakers  (R106: the sluice gates) three in the arches of the end wall: wind them down. One has lost its wheel, one is thrown up again
--   Intake    (R105) a hand winch at a pool: something is stuck down there, and it pulls back
--   Samples   water from three pools, any order, then the test bench in the pump hall
--   Pumps     four pumps in the order on the card. A wrong one only coughs: nothing is lost
--   Climb     the tank fills. Water over your chest carries you back up to the gallery, nobody is hurt
--   Outlet    two big wheels, held at the same time by two players (alone: one after the other)
--   Door      (R102) the water goes black, the flood door drops between you and the lift, and the tank comes up over the
--             gallery. Turn the door's wheel. Water over your head costs breath; no breath left = you drown
--   Lift      the door is up: the flood bursts down the corridor and he comes after it. Get into the lift
-- The floor model is built by art/r101/Floor2Builder.luau. Every target is found by its Ref attribute.
local Shared = game.ReplicatedStorage.Game.Shared
local Config = require(Shared.Config.Level2)
local Scope = require(Shared.Utilities.CleanupScope)
local Refs = require(Shared.Utilities.FloorRefs)
local RisingWater = require(script.Parent.RisingWater)
local PushBack = require(script.Parent.PushBack)
local StepHold = require(script.Parent.StepHold)
local MartyF2 = require(script.Parent.MartyF2)
local Cues = require(script.Parent.F2Cues)
local Hand = require(script.Parent.HandProp)
local Water = require(Shared.Utilities.ClearwellWater)
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local STAGES = Config.Stages
local Floor = {}
Floor.__index = Floor
-- (R107) the crawl ducts work exactly as on Floors 5, 4 and 3: same covers, same climb. He cannot follow you into one (Floors.MartyF2)
local Level5Floor = require(script.Parent.Level5Floor)
Floor._PrepareVents = Level5Floor._PrepareVents
Floor._DropCover = Level5Floor._DropCover
local function Ref(root, name)
	return Refs.Find(root, name)
end
local function rootOf(p)
	return p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end

function Floor.new(model, number)
	return setmetatable({
		Model = model,
		Number = number,
		_state = "Inactive",
		_stage = "Arrival",
		_scope = Scope.new(),
		_rng = Random.new(),
		_jobs = {},
		_drains = {},
		_pillars = {},
		_pillarCount = 0,
		_pumps = 0,
		_cracks = {},
		_crackCount = 0,
		_breakers = {},
		_breakerCount = 0,
		_samples = {},
		_sampleCount = 0,
		Off = Vector3.zero,
		_outlets = {},
		_washed = setmetatable({}, { __mode = "k" }),
		_air = setmetatable({}, { __mode = "k" }),
		_safe = setmetatable({}, { __mode = "k" }),
		_life = setmetatable({}, { __mode = "k" }),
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
		if typeof(p) == "Instance" and p:IsA("Player") and p:GetAttribute("EHLifeState") == "Alive" and rootOf(p) then
			table.insert(out, p)
		end
	end
	return out
end
function Floor:_Beat(name)
	self.Model:SetAttribute("Beat_" .. name, self:_Now())
end
function Floor:_Say(key, after)
	task.delay(after or 0, function()
		if self._state == "Stopped" then
			return
		end
		for _, p in self:_Crew() do
			local text = Config.Control[key]
			p:SetAttribute("EHRadioLine", text)
			p:SetAttribute("EHRadioWho", "Control")
			p:SetAttribute("EHRadioFace", 0)
			p:SetAttribute("EHRadioKind", "Control")
			p:SetAttribute("EHRadioSeconds", 2.4 + #text * 0.055)
			p:SetAttribute("EHRadioAt", self:_Now())
		end
	end)
end
------------------------------------------------------------------ stages
function Floor:_SetStage(stage)
	if self._stage == stage or self._state == "Stopped" then
		return
	end
	self._stage = stage
	self.Model:SetAttribute("Stage", stage)
	self.Model:SetAttribute("StageAt", self:_Now())
	if self._marty then
		self._marty.allowed = stage == "Pillars" or stage == "Cracks" or stage == "Chlorine" or stage == "Breakers" or stage == "Intake" or stage == "Samples"
	end
	if stage == "Pillars" then
		self:_Beat("DrainStart")
		if self._flood then
			self._flood:ToStage(2, Config.Water.DrainSeconds)
		end
		self._gateAt = os.clock() + Config.Water.DrainSeconds - 3
	elseif stage == "Climb" then
		self._refillAt = os.clock() + Config.Water.RefillDelay
	elseif stage == "Outlet" then
		self:_Gate(true, 0.9)
	elseif stage == "Door" then
		local t = self:_Now()
		self.Model:SetAttribute("BlackAt", t)
		self.Model:SetAttribute("FloodAt", t)
		self._shutAt = os.clock() + Config.Flood.Shut
		self._riseAt = os.clock() + Config.Rise.First
	elseif stage == "Lift" then
		self.Model:SetAttribute("DoorAt", self:_Now())
		self:_Beat("DoorOpen")
		self:_DoorTo(1, 0.5)
		self._comeAt = os.clock() + Config.Rise.After
	end
	self:_Publish()
end
function Floor:_Next()
	local i = self:_StageIndex()
	if STAGES[i + 1] then
		self:_SetStage(STAGES[i + 1])
	end
end
-- the gate at the head of the stairs. Bolted while the tank is full. (R106, Ryan) Then it is yours to open: it creaks round on its pins, and it is
-- pushed shut again when the crew is back up. seconds = nil: at once
function Floor:_Gate(shut, seconds)
	local gate, block = Ref(self.Model, "StairGate"), Ref(self.Model, "StairGateBlock")
	if block then
		block.CanCollide = shut
	end
	if not gate then
		return
	end
	self._gateRest = self._gateRest or gate:GetPivot()
	self._gateSerial = (self._gateSerial or 0) + 1
	local serial, rest, from, to = self._gateSerial, self._gateRest, self._gateDeg or 0, shut and 0 or 96
	local function turn(deg)
		self._gateDeg = deg
		gate:PivotTo(rest * CFrame.Angles(0, math.rad(-deg), 0))
	end
	if not seconds or from == to then
		turn(to)
		return
	end
	local leaf = Ref(self.Model, "StairGateLeaf")
	local s = leaf and Instance.new("Sound")
	if s then
		s.Name, s.SoundId, s.Volume, s.RollOffMaxDistance = "GateCreak", Config.Sounds.creak, 0.9, 90
		s.PlaybackSpeed = shut and 1.25 or 0.86
		s.Parent = leaf
		s:Play()
		Debris:AddItem(s, 8)
	end
	task.spawn(function()
		local t = 0
		while t < seconds and gate.Parent and self._gateSerial == serial and self._state ~= "Stopped" do
			t += task.wait()
			local u = math.clamp(t / seconds, 0, 1)
			-- (it sticks, gives, and runs on: rust in the pins)
			local k = shut and u * u or u * u * (3 - 2 * u) + 0.035 * math.sin(u * 19) * (1 - u) * math.min(u * 6, 1)
			turn(from + (to - from) * k)
		end
		if self._gateSerial == serial and gate.Parent then
			turn(to)
		end
	end)
end
-- the flood door: k 0 shut .. 1 up. It is one solid slab, so nobody walks through it half open
function Floor:_DoorTo(k, seconds)
	local door = Ref(self.Model, "FloodDoor")
	if not door then
		return
	end
	self._doorUp = self._doorUp or door:GetPivot()
	self._doorK = self._doorK or 1
	self._doorSerial = (self._doorSerial or 0) + 1
	local serial, from = self._doorSerial, self._doorK
	task.spawn(function()
		local t = 0
		while t < seconds and door.Parent and self._doorSerial == serial and self._state ~= "Stopped" do
			t += task.wait()
			local u = math.clamp(t / seconds, 0, 1)
			u = k < from and u * u or u * u * (3 - 2 * u) -- (it falls, it is lifted)
			self._doorK = from + (k - from) * u
			door:PivotTo(self._doorUp - Vector3.new(0, 11.3 * (1 - self._doorK), 0))
		end
	end)
end
-- a sluice gate: k 0 up (open) .. 1 down
function Floor:_Sluice(i, k, seconds)
	local g = Ref(self.Model, "Sluice" .. i)
	if not g then
		return
	end
	self._sluice = self._sluice or {}
	local e = self._sluice[i]
	if not e then
		e = { up = g:GetPivot(), k = 0, n = 0 }
		self._sluice[i] = e
	end
	e.n += 1
	local serial, from = e.n, e.k
	task.spawn(function()
		local t = 0
		while t < seconds and g.Parent and e.n == serial and self._state ~= "Stopped" do
			t += task.wait()
			local u = math.clamp(t / seconds, 0, 1)
			e.k = from + (k - from) * u * u * (3 - 2 * u)
			g:PivotTo(e.up - Vector3.new(0, 4.7 * e.k, 0))
		end
	end)
end
function Floor:_Swing(ref, from, to, seconds)
	local m = Ref(self.Model, ref)
	if not m then
		return
	end
	local base = m:GetPivot()
	task.spawn(function()
		local t = 0
		while t < seconds and m.Parent and self._state ~= "Stopped" do
			t += task.wait()
			local u = math.clamp(t / seconds, 0, 1)
			u = u * u * (3 - 2 * u)
			m:PivotTo(base * CFrame.Angles(math.rad((to - from) * u), 0, 0))
		end
	end)
end
------------------------------------------------------------------ the objective bar, the outlines and the prompts
function Floor:_Publish()
	local m, st = self.Model, self._stage
	local targets = {}
	if st == "Arrival" then
		targets = { "Intercom" }
	elseif st == "Drain" then
		for _, k in { "A", "B" } do
			if not self._drains[k] then
				table.insert(targets, "Drain" .. k)
			end
		end
	elseif st == "Pillars" and not self._gateOpen then
		targets = { "StairGateLeaf" }
	elseif st == "Pillars" then
		for i = 1, 4 do
			if not self._pillars[i] then
				table.insert(targets, "Pillar" .. i)
			end
		end
	elseif st == "Cracks" then -- (a clamp in hand: the pillars. None: the rack. One half fitted: that pillar too)
		for i = 1, 3 do
			if not self._cracks[i] and (self._clampsHeld > 0 or self:_StepOf("BW2Crack" .. i) > 0) then
				table.insert(targets, "Crack" .. i)
			end
		end
		if self:_MayTake() then
			for i = 1, 3 do
				if not self._clampOff[i] then
					table.insert(targets, "ClampTake" .. i)
				end
			end
		end
	elseif st == "Samples" and not self._bottles then
		targets = { "BottleTake" }
	elseif st == "Breakers" or st == "Samples" and self._sampleCount < Config.Samples then
		local name, done = "Crack", self._cracks
		if st == "Breakers" then
			name, done = "Breaker", self._breakers
		elseif st == "Samples" then
			name, done = "Sample", self._samples
		end
		for i = 1, 3 do
			if not done[i] then
				table.insert(targets, st == "Breakers" and i == 2 and not self._wheel and "WheelSpare" or name .. i)
			end
		end
	elseif st == "Intake" then
		targets = { "WinchCrank" }
	elseif st == "Samples" then
		targets = { "Tester" }
	elseif st == "Chlorine" then
		if self._leakShut then
			targets = { "ChlorLever" }
		else
			for i = 1, Config.Cylinders do
				if not self._tried[i] then
					table.insert(targets, "Cylinder" .. i)
				end
			end
		end
	elseif st == "Pumps" then
		if not self._cardRead then
			targets = { "PumpCard" }
		else
			for i = 1, Config.Pumps do
				if not self:_Running(i) then
					table.insert(targets, "Pump" .. i)
				end
			end
		end
	elseif st == "Outlet" then
		for _, k in { "A", "B" } do
			if not self._outlets[k] then
				table.insert(targets, "Outlet" .. k)
			end
		end
	elseif st == "Door" then
		targets = { "FloodWheel" }
	elseif st == "Climb" then
		targets = { "StairGateBlock" }
	elseif st == "Lift" then
		targets = { "ControlBox" }
	end
	local enable, live = self._context.SetInteractionEnabled, self._state == "Active"
	if enable then
		enable("BW2Intercom", live and st == "Arrival")
		enable("BW2Gate", live and st == "Pillars" and self._gateFree == true and not self._gateOpen)
		enable("BW2FloodDoor", live and st == "Door" and self._shut == true)
		for _, k in { "A", "B" } do
			enable("BW2Drain" .. k, live and st == "Drain" and not self._drains[k])
			enable("BW2Outlet" .. k, live and st == "Outlet" and not self._outlets[k])
		end
		for i = 1, 4 do
			enable("BW2Pillar" .. i, live and st == "Pillars" and self._gateOpen == true and not self._pillars[i])
		end
		for i = 1, 3 do
			enable("BW2Crack" .. i, live and st == "Cracks" and not self._cracks[i] and (self._clampsHeld > 0 or self:_StepOf("BW2Crack" .. i) > 0))
			enable("BW2Clamp" .. i, live and st == "Cracks" and not self._clampOff[i] and self:_MayTake())
			enable("BW2Breaker" .. i, live and st == "Breakers" and not self._breakers[i] and (i ~= 2 or self._wheel == true) and not (i == 3 and self._tripUntil and os.clock() < self._tripUntil))
			enable("BW2Sample" .. i, live and st == "Samples" and self._bottles == true and not self._samples[i])
		end
		enable("BW2Bottles", live and st == "Samples" and not self._bottles)
		enable("BW2Wheel", live and st == "Breakers" and not self._wheel)
		enable("BW2Winch", live and st == "Intake" and not (self._tugUntil and os.clock() < self._tugUntil))
		enable("BW2Tester", live and st == "Samples" and self._sampleCount >= Config.Samples)
		for i = 1, Config.Cylinders do
			enable("BW2Cylinder" .. i, live and st == "Chlorine" and not self._leakShut and not self._tried[i])
		end
		for i = 1, Config.Pumps do
			enable("BW2Pump" .. i, live and st == "Pumps" and not self:_Running(i))
		end
		enable("BW2ChlorLever", live and st == "Chlorine" and self._leakShut == true)
	end
	local text = Config.Text[st]
	if st == "Outlet" and #self:_Crew() < 2 then
		text = Config.Text.OutletSolo
	end
	m:SetAttribute("TaskText", text)
	m:SetAttribute("TaskTargets", table.concat(targets, ","))
	m:SetAttribute("TaskTarget", targets[1] or "")
	m:SetAttribute("TaskCount", #STAGES)
	m:SetAttribute("TaskIndex", self:_StageIndex())
	m:SetAttribute("TaskActive", live or self._state == "Completed")
	m:SetAttribute("TaskRevision", (m:GetAttribute("TaskRevision") or 0) + 1)
end
-- a prop that is there from the start and only shows once its job is done
function Floor:_Shown(ref, on)
	local m = Ref(self.Model, ref)
	for _, d in m and m:GetDescendants() or {} do
		if d:IsA("BasePart") and d.Name ~= "Solid" then
			d.Transparency = on and (d.Name == "Glass" and 0.45 or 0) or 1
		end
	end
end
-- (R106) how far a job of several steps has come; and the clamps: one for each pair of hands, so there is a walk to the rack in it
function Floor:_StepOf(id)
	local sh = self._steps and self._steps[id]
	return sh and sh.step or 0
end
function Floor:_MayTake()
	return self._clampsHeld < math.max(1, #self:_Crew())
end
function Floor:_Running(i)
	local at = table.find(self._order, i)
	return at ~= nil and at <= self._pumps
end
------------------------------------------------------------------ prepare
function Floor:Prepare(context)
	assert(not self._context, "Already prepared")
	self._context = context
	local m, H = self.Model, Config.Hold
	m:SetAttribute("Stage", "Arrival")
	m:SetAttribute("Pillars", 0)
	local dock = Refs.Get(m, "ElevatorDock")
	self.Off = dock.Position - Vector3.new(0, 20, -8)
	for _, name in { "TesterVials", "WheelFitted", "Clamp1", "Clamp2", "Clamp3" } do
		self:_Shown(name, false)
	end
	self._clampsHeld, self._clampOff, self._bottles = 0, {}, false
	for i = 1, 3 do
		self:_Shown("SampleBottles" .. i, false)
	end
	self._leak = self._rng:NextInteger(1, Config.Cylinders)
	self._tried = {}
	m:SetAttribute("Leak", self._leak)
	self._order = {}
	for i = 1, Config.Pumps do
		self._order[i] = i
	end
	for i = Config.Pumps, 2, -1 do
		local j = self._rng:NextInteger(1, i)
		self._order[i], self._order[j] = self._order[j], self._order[i]
	end
	local card = Refs.Get(m, "PumpCard")
	card.Face.Order.Text = table.concat(self._order, "  ")
	local folder = Refs.Get(m, "Clearwell")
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
		slow = function(p, k)
			if context.SetSpeedModifier then
				context.SetSpeedModifier(p, "L2Flood", k)
			end
		end,
	})
	self:_Gate(true)
	self._marty = MartyF2.new(self, m, context, self._rng)
	-- (R108: where the timeline looks, F2Cues)
	self._outletPart = { A = Refs.Get(m, "OutletA"), B = Refs.Get(m, "OutletB") }
	self._crackSpot = {}
	for i = 1, 3 do
		self._crackSpot[i] = Refs.Get(m, "Crack" .. i).Position - self.Off
	end
	m:SetAttribute("ThirdPump", self._order[3])
	self.Lamped = {} -- pillars with something bolted to them: he does not climb those
	for _, d in m:GetDescendants() do
		if d:IsA("Model") and (d.Name:find("^Lamp_Hall") or d.Name == "LampSwitch" or d.Name == "Crack" or d.Name == "DepthGauge" or d.Name:find("^Lamp_Night") or d.Name == "CJacket" or d.Name == "SignWheel") then
			local q = d:GetPivot().Position - self.Off
			self.Lamped[(math.floor(q.X / 24) * 24 + 12) .. "," .. (math.floor((q.Z - 8) / 24) * 24 + 20)] = true
		end
	end

	local bare = ";"
	for k in self.Lamped do
		bare ..= k .. ";"
	end
	m:SetAttribute("F2Lamped", bare) -- (F2Scares 'Still' picks its pillars on each client)

	local function job(id, ref, label, def, stage, can, done)
		def.interactionId = id
		def.target = Refs.Get(m, ref)
		def.label = label
		def.allowedRunPhases = { FloorActive = true }
		def.requiresLineOfSight = false -- (the target is one piece of a bigger prop)
		if def.target:GetAttribute("EHAimAssist") == nil then
			def.target:SetAttribute("EHAimAssist", 0.9)
		end
		local function open(player)
			if self._state ~= "Active" or context.IsSuspended() or self._stage ~= stage then
				return false, "Unavailable"
			end
			if can then
				return can(player)
			end
			return true
		end
		def.canUse = open
		def.complete = function(player)
			local ok, why = open(player)
			if not ok then
				return false, why or "Unavailable"
			end
			return done(player)
		end
		self._jobs[id] = def
		context.RegisterInteraction(def)
	end

	job("BW2Intercom", "Intercom", "ANSWER", { holdDuration = H.Answer }, "Arrival", nil, function()
		m:SetAttribute("AnsweredAt", self:_Now())
		-- (R108: the ringing stops. Nothing but drops. Then the hand on the glass, and only then the voice)
		self:_Say("C1", 3.4)
		self:_Say("C2", 10.4)
		self:_Next()
		return true, "Answered"
	end)
	self._steps = {}
	for _, k in { "A", "B" } do
		local target = Refs.Get(m, "Drain" .. k)
		target:SetAttribute("SpinRef", "Drain" .. k)
		target:SetAttribute("SpinDeg", 130)
		target:SetAttribute("SpinAxis", target:GetAttribute("SpinAxis") or "Y")
		local id = "BW2Drain" .. k
		local sh = StepHold.new({
			id = id,
			target = target,
			steps = Config.DrainTurns,
			spin = true,
			now = function()
				return self:_Now()
			end,
			label = function(j)
				return j.step == 0 and "UNLOCK VALVE" or "OPEN DRAIN"
			end,
			done = function()
				self._drains[k] = true
				m:SetAttribute("Drain" .. k .. "At", self:_Now())
				if self._drains.A and self._drains.B then
					self:_Next()
				else
					self:_Publish()
				end
				return true, "Open"
			end,
		})
		self._steps[id] = sh
		job(id, "Drain" .. k, "OPEN DRAIN", { holdDuration = H.Turn }, "Drain", function(player)
			if self._drains[k] then
				return false, "Unavailable"
			end
			return sh:Can(player)
		end, function(player)
			return sh:Land(player)
		end)
		sh:_Spin()
		sh:Refresh()
	end
	-- a job of a few short holds on one thing: labels[1] first, then labels[2].. ; step(n) after each, done() after the last
	local function stepped(id, ref, labels, seconds, stage, can, step, done, spin)
		local sh = StepHold.new({
			id = id,
			target = Refs.Get(m, ref),
			steps = #labels,
			spin = spin,
			now = function()
				return self:_Now()
			end,
			label = function(j)
				return labels[math.min(j.step + 1, #labels)]
			end,
			step = function(j, player)
				if step then
					step(j.step, j, player)
				end
			end,
			done = done,
		})
		self._steps[id] = sh
		job(id, ref, labels[1], { holdDuration = seconds }, stage, function(player)
			local ok, why = can()
			if not ok then
				return false, why or "Unavailable"
			end
			return sh:Can(player)
		end, function(player)
			return sh:Land(player)
		end)
		if spin then
			sh.target:SetAttribute("SpinDeg", 150)
			sh:_Spin()
		end
		sh:Refresh()
		return sh
	end
	job("BW2Gate", "StairGateLeaf", "OPEN GATE", { holdDuration = H.Take }, "Pillars", function()
		return self._gateFree == true and not self._gateOpen, "Unavailable"
	end, function()
		self._gateOpen = true
		self:_Gate(false, 2.3)
		self:_Publish()
		return true, "Ok"
	end)
	for i = 1, 4 do
		stepped("BW2Pillar" .. i, "Pillar" .. i, { "UNLOCK SWITCH", "SWITCH ON" }, H.Switch, "Pillars", function()
			return not self._pillars[i] and self._gateOpen == true, "Unavailable"
		end, function(n)
			if n == 1 then
				self:_Swing("PillarLever" .. i, 0, -30, 0.15)
			end
		end, function()
			self._pillars[i] = true
			self._pillarCount += 1
			m:SetAttribute("Hall" .. i .. "At", self:_Now())
			m:SetAttribute("Pillars", self._pillarCount)
			self:_Swing("PillarLever" .. i, 0, -90, 0.2)
			if self._pillarCount == 4 then
				self._marty:WantHunt("Roof")
			end
			if self._pillarCount >= 4 then
				self:_Next()
			else
				self:_Publish()
			end
			return true, "On"
		end)
	end
	-- a clamp goes on, and then it is drawn tight: the water gives in a little with each turn
	for i = 1, 3 do
		local id = "BW2Crack" .. i
		local sh = StepHold.new({
			id = id,
			target = Refs.Get(m, "Crack" .. i),
			steps = Config.ClampTurns,
			now = function()
				return self:_Now()
			end,
			label = function(j)
				return j.step == 0 and "FIT CLAMP" or "TIGHTEN"
			end,
			step = function(j, player)
				if j.step == 1 then
					Hand.Use(player, "Clamp")
					self._clampsHeld -= 1
					self:_Shown("Clamp" .. i, true)
				end
				m:SetAttribute("Crack" .. i .. "Step", j.step)
				self:_Publish()
			end,
			done = function()
				self._cracks[i] = true
				self._crackCount += 1
				m:SetAttribute("Crack" .. i .. "At", self:_Now())
				if self._crackCount >= 3 then
					self:_Next()
				else
					self:_Publish()
				end
				return true, "Done"
			end,
		})
		self._steps[id] = sh
		job(id, "Crack" .. i, "FIT CLAMP", { holdDuration = H.Clamp }, "Cracks", function(player)
			if self._cracks[i] or sh.step == 0 and self._clampsHeld < 1 or self._crackNow == i and self._crackUntil and os.clock() < self._crackUntil then
				return false, "Unavailable"
			end
			return sh:Can(player)
		end, function(player)
			return sh:Land(player)
		end)
		sh:Refresh()
		job("BW2Clamp" .. i, "ClampTake" .. i, "TAKE CLAMP", { holdDuration = H.Take }, "Cracks", function()
			return not self._clampOff[i] and self:_MayTake(), "Unavailable"
		end, function(player)
			Hand.Give(player, "Clamp")
			self._clampOff[i] = true
			self._clampsHeld += 1
			self:_Shown("ClampSpare" .. i, false)
			self:_Publish()
			return true, "Taken"
		end)
	end
	-- (R106, Ryan: 'dont reuse the fuse box task') the sluice gates: 1 only wants winding, 2 has lost its wheel (there is a spare on the trolley),
	-- and something gets its hands under 3 and throws it up again, once
	job("BW2Wheel", "WheelSpare", "TAKE WHEEL", { holdDuration = H.Take }, "Breakers", function()
		return not self._wheel, "Unavailable"
	end, function(player)
		Hand.Give(player, "GateWheel")
		self._wheel = true
		self:_Shown("WheelLoose", false)
		self:_Publish()
		return true, "Taken"
	end)
	for i = 1, 3 do
		local sh
		sh = stepped("BW2Breaker" .. i, "Breaker" .. i, { i == 2 and "FIT WHEEL" or "PULL PIN", "WIND DOWN", "WIND DOWN", "WIND DOWN" }, H.Switch, "Breakers", function()
			if self._breakers[i] or i == 2 and not self._wheel or i == 3 and self._tripUntil and os.clock() < self._tripUntil then
				return false, "Unavailable"
			end
			return true
		end, function(n, j, player)
			if i == 2 and n == 1 then
				Hand.Use(player, "GateWheel")
				self:_Shown("WheelFitted", true)
			end
			if i == 3 and n == 3 and not self._tripUntil then
				j.step = 1
				self._tripUntil = os.clock() + 5.2
				m:SetAttribute("TripAt", self:_Now())
				self:_Sluice(3, 0, 0.22)
				local p = Ref(m, "Breaker3")
				self._marty:Scare("Above", p.Position - self.Off, 6, nil, true)
				task.delay(5.3, function()
					if self._state == "Active" then
						self:_Publish()
					end
				end)
				self:_Publish()
				return
			end
			self:_Sluice(i, (n - 1) / 3, 0.7)
		end, function()
			self._breakers[i] = true
			self._breakerCount += 1
			self:_Sluice(i, 1, 0.5)
			m:SetAttribute("Breaker" .. i .. "At", self:_Now())
			if self._breakerCount >= 3 then
				self:_Next()
			else
				self:_Publish()
			end
			return true, "On"
		end, true)
	end
	do -- the winch. On the third turn whatever has hold of the other end pulls
		local sh
		sh = StepHold.new({
			id = "BW2Winch",
			target = Refs.Get(m, "WinchCrank"),
			steps = Config.WinchTurns,
			now = function()
				return self:_Now()
			end,
			label = function()
				return "WIND UP"
			end,
			step = function(j)
				if j.step == 3 and not self._tugged then
					local rim = Ref(m, "WinchRim").Position - self.Off
					if self._marty:Scare("Tug", rim, 2.4, nil, true) then
						self._tugged = true
						self._tugUntil = os.clock() + 2.6
						j.step = 1
						m:SetAttribute("TugAt", self:_Now())
						task.delay(2.7, function()
							if self._state == "Active" then
								self:_Publish()
							end
						end)
						self:_Publish()
					end
				end
				m:SetAttribute("ClogStep", j.step)
			end,
			done = function()
				m:SetAttribute("ClogAt", self:_Now())
				self:_Next()
				return true, "Clear"
			end,
		})
		self._steps.BW2Winch = sh
		job("BW2Winch", "WinchCrank", "WIND UP", { holdDuration = H.Winch }, "Intake", function(player)
			if self._tugUntil and os.clock() < self._tugUntil then
				return false, "Unavailable"
			end
			return sh:Can(player)
		end, function(player)
			return sh:Land(player)
		end)
		sh:Refresh()
	end
	job("BW2Bottles", "BottleTake", "TAKE BOTTLES", { holdDuration = H.Take }, "Samples", function()
		return not self._bottles, "Unavailable"
	end, function(player)
		Hand.Give(player, "BottleSet")
		self._bottles = true
		self:_Shown("BottleSet", false)
		self:_Publish()
		return true, "Taken"
	end)
	for i = 1, 3 do
		stepped("BW2Sample" .. i, "Sample" .. i, { "FILL BOTTLE", "TAKE SAMPLE" }, H.Sample * 0.6, "Samples", function()
			return self._bottles and not self._samples[i], "Unavailable"
		end, function(n, _, player)
			-- (R108) the bottle goes under the tap: it leaves your hand. Full, it comes up again
			self:_Shown("SampleBottles" .. i, n == 1)
			if n == 1 then
				Hand.Clear(player)
			end
		end, function(_, player)
			Hand.Give(player, "SampleBottle")
			self._samples[i] = true
			self._sampleCount += 1
			m:SetAttribute("Sample" .. i .. "At", self:_Now())
			if self._sampleCount == 2 then
				self._marty:WantHunt("Flood")
			end
			self:_Publish()
			return true, "Done"
		end)
	end
	stepped("BW2Tester", "Tester", { "FILL TUBES", "ADD DROPS", "READ COLOUR" }, H.Test * 0.55, "Samples", function()
		return self._sampleCount >= Config.Samples, "Unavailable"
	end, function(n)
		if n == 1 then
			Hand.ClearAll() -- (into the bench)
			self:_Shown("TesterVials", true)
		end
	end, function()
		m:SetAttribute("TestedAt", self:_Now())
		self:_Say("C3", 3.6)
		self:_Next()
		return true, "Tested"
	end)
	for i = 1, Config.Cylinders do
		job("BW2Cylinder" .. i, "Cylinder" .. i, "SHUT VALVE", { holdDuration = H.Valve }, "Chlorine", function()
			return not self._leakShut and not self._tried[i], "Unavailable"
		end, function()
			self._tried[i] = true
			m:SetAttribute("Valve" .. i .. "At", self:_Now())
			self._leakShut = i == self._leak
			if self._leakShut then
				m:SetAttribute("LeakShutAt", self:_Now())
			end
			self:_Publish()
			return true, "Shut"
		end)
	end
	job("BW2ChlorLever", "ChlorLever", "PULL LEVER", { holdDuration = H.Lever }, "Chlorine", function()
		return self._leakShut == true, "Unavailable"
	end, function()
		self:_Swing("ChlorLeverArm", 0, 75, 0.35)
		m:SetAttribute("ChlorDarkAt", self:_Now())
		self:_Next()
		return true, "Pulled"
	end)
	for i = 1, Config.Pumps do
		job("BW2Pump" .. i, "Pump" .. i, "START PUMP", { holdDuration = H.Pump }, "Pumps", function()
			return not self:_Running(i), "Unavailable"
		end, function()
			if self._order[self._pumps + 1] ~= i then
				m:SetAttribute("PumpCoughAt", self:_Now())
				m:SetAttribute("PumpCough", i)
				self._cardRead = false -- the outline goes back to the card
				self:_Publish()
				return true, "WrongPump"
			end
			self._pumps += 1
			m:SetAttribute("Pump" .. i .. "At", self:_Now())
			self:_Beat("PumpOn")
			if self._pumps == 3 then
				m:SetAttribute("HushAt", self:_Now() + 2.6)
			end
			if self._pumps >= Config.Pumps then
				self:_Next()
			else
				self:_Publish()
			end
			return true, "Started"
		end)
	end
	for _, k in { "A", "B" } do
		job("BW2Outlet" .. k, "Outlet" .. k, "TURN", {
			holdDuration = H.Outlet,
			mode = "Sync",
			syncGroup = "BW2Outlet",
			syncNeed = function()
				return math.clamp(#self:_Crew(), 1, 2)
			end,
		}, "Outlet", function()
			return not self._outlets[k], "Unavailable"
		end, function()
			self._outlets[k] = true
			m:SetAttribute("Outlet" .. k .. "At", self:_Now())
			if self._outlets.A and self._outlets.B then
				self:_Next()
			else
				self:_Publish()
			end
			return true, "Open"
		end)
	end
	do
		local target = Refs.Get(m, "FloodWheel")
		target:SetAttribute("SpinRef", "FloodWheel")
		target:SetAttribute("SpinDeg", 150)
		target:SetAttribute("SpinAxis", target:GetAttribute("SpinAxis") or "Y")
		local sh = StepHold.new({
			id = "BW2FloodDoor",
			target = target,
			steps = Config.DoorTurns,
			spin = true,
			now = function()
				return self:_Now()
			end,
			label = function()
				return "OPEN DOOR"
			end,
			step = function(j)
				-- it lifts a hand's width with each turn, and he is a little nearer
				m:SetAttribute("F2Near", j.step / Config.DoorTurns)
				if j.step < Config.DoorTurns then
					self:_DoorTo(0.045 * j.step, 0.5)
				end
			end,
			done = function()
				self:_Next()
				return true, "Open"
			end,
		})
		self._steps.BW2FloodDoor = sh
		job("BW2FloodDoor", "FloodWheel", "OPEN DOOR", { holdDuration = H.Door }, "Door", function(player)
			if not self._shut then
				return false, "Unavailable"
			end
			return sh:Can(player)
		end, function(player)
			return sh:Land(player)
		end)
		sh:_Spin()
		sh:Refresh()
	end
	local okV, errV = pcall(self._PrepareVents, self, context)
	if not okV then
		warn("[ElevatorHorror] Level 2 vents unavailable: " .. tostring(errV))
	end
	self._scope:Add(RunService.Heartbeat:Connect(function(dt)
		local ok, err = pcall(self._Step, self, dt)
		if not ok and not self._warned then
			self._warned = true
			warn("[ElevatorHorror] Level 2: " .. tostring(err))
		end
	end))
	self:_Publish()
end
------------------------------------------------------------------ every frame
function Floor:_Step(dt)
	if self._context.IsSuspended() then
		return
	end
	if self._state == "Completed" then
		self:_Finale(os.clock())
		self:_RackStep(os.clock())
		self._marty:Step(dt)
		self:_FloodStep(dt)
		return
	end
	if self._state ~= "Active" then
		return
	end
	local st, t = self._stage, os.clock()
	local flooding = st == "Door" or st == "Lift"
	if flooding then
		if not self._floodOff then
			self._floodOff = true
			self._flood:Stop() -- (the slow wading of the tank: the flood has its own)
		end
		self:_Finale(t)
		self:_FloodStep(dt)
		-- (R102) nobody is left on the wheel's side of the shut door (they drowned, or left): the water takes the door itself
		if st == "Door" and self._shut then
			local crew, inside = self:_Crew(), 0
			for _, p in crew do
				if rootOf(p).Position.Z > -50 then
					inside += 1
				end
			end
			if #crew > 0 and inside == #crew then
				self._aloneAt = self._aloneAt or t
				if t - self._aloneAt > 3 then
					self:_Next()
				end
			else
				self._aloneAt = nil
			end
		end
	else
		self._flood:Step(dt)
	end
	self._marty:Step(dt)
	Cues.Step(self)
	self:_CrackStep()
	self:_RackStep(t)
	if self._gateAt and t >= self._gateAt then
		self._gateAt = nil
		self._gateFree = true -- (the water is off the stairs: the bolt can be drawn)
		self:_Publish()
	end
	if st == "Pumps" and not self._cardRead then
		local card = Ref(self.Model, "PumpCard")
		for _, p in self:_Crew() do
			if (rootOf(p).Position - card.Position).Magnitude < 11 then
				self._cardRead = true
				self:_Publish()
				break
			end
		end
	end
	if self._refillAt and t >= self._refillAt then
		self._refillAt = nil
		self:_Beat("InletOpens")
		self.Model:SetAttribute("RefillAt", self:_Now())
		self._flood:ToHeight(Config.Water.Chest, Config.Water.SlowSeconds)
		self._fastAt = t + Config.Water.SlowSeconds
	end
	if self._fastAt and t >= self._fastAt then
		self._fastAt = nil
		self._flood:ToHeight(Config.Water.Full, Config.Water.FastSeconds)
	end
	if st == "Climb" or st == "Outlet" then
		self:_ClimbStep(t, st == "Climb")
	end
	if st == "Lift" then
		self:_Finish(t)
	end
end
-- water over your chest: a fade, and you are lying on the gallery. The part ends when nobody is left below
function Floor:_ClimbStep(t, climbing)
	local level, up, crew = self._flood:Level(), 0, self:_Crew()
	for _, p in crew do
		local r = rootOf(p)
		local feet = r.Position.Y - 3
		if feet > 18 then
			up += 1
			self._washed[p] = nil
		elseif level - feet > Config.Washed and t > (self._washed[p] or 0) then
			self._washed[p] = t + 4
			PushBack.Run({ p }, Ref(self.Model, "GalleryCheckpoint"))
		end
	end
	if not climbing then
		return
	end
	if #crew > 0 and up == #crew and self._refillAt == nil then
		self._upFor = self._upFor or t
		if t - self._upFor > 1.2 then
			self._fastAt = nil
			if self._flood:Rise() < Config.Water.Full - 0.2 then
				self._flood:ToHeight(Config.Water.Full, 7) -- the last of it comes up fast
			end
			self:_Next()
		end
	else
		self._upFor = nil
	end
end
-- the cues of the ending: the door drops, his head comes up, and he sets off once the door is open
function Floor:_Finale(t)
	if self._shutAt and t >= self._shutAt then
		self._shutAt = nil
		-- nobody is left under it
		for _, p in self:_Crew() do
			local r = rootOf(p)
			if math.abs(r.Position.X) < 8 and math.abs(r.Position.Z + 50.5) < 2.6 then
				p.Character:PivotTo(p.Character:GetPivot() + Vector3.new(0, 0, -54.5 - r.Position.Z))
			end
		end
		self:_DoorTo(0, 0.55)
		task.delay(0.5, function()
			if self._state ~= "Stopped" then
				self:_Beat("DoorShut")
				self._shut = true
				self:_Publish()
			end
		end)
	end
	if self._riseAt and t >= self._riseAt then
		self._riseAt = nil
		self._marty:Rise()
	end
	if self._comeAt and t >= self._comeAt then
		self._comeAt = nil
		self._riseAt = nil
		self._marty:Come()
	end
end
-- wading, breath and drowning. The same water every client draws (Utilities.ClearwellWater)
-- (R108) the hand in the split pillar waits for you to come up to it: three seconds at most
function Floor:_CrackStep()
	local i, at = self._crackNow, self.Model:GetAttribute("F2ScareAt")
	if not i or self._crackDone or self.Model:GetAttribute("F2Scare") ~= "Crack" then
		return
	end
	local close = self:_Now() - at > 3.2
	for _, p in self:_Crew() do
		local d = rootOf(p).Position - self.Off - self._crackSpot[i]
		close = close or self:_Now() - at > 0.9 and Vector3.new(d.X, 0, d.Z).Magnitude < 6
	end
	if close then
		self._crackDone, self._crackUntil = true, os.clock() + 1.3
		self.Model:SetAttribute("F2CrackAt", self:_Now())
	end
end
-- (R108) the last run: the pipe rack comes off the corridor's ceiling in front of you. It takes the left half; the right half stays open
function Floor:_RackStep(t)
	if self._stage ~= "Lift" or self._rackDone then
		return
	end
	local solid = Ref(self.Model, "RackSolid")
	if not solid then
		self._rackDone = true
		return
	end
	if not self._rackAt then
		self._rackFrom = self._rackFrom or t
		local go = t - self._rackFrom > 1.6
		for _, p in self:_Crew() do
			local z = rootOf(p).Position.Z - self.Off.Z
			go = go or z > -51 and z < -30
		end
		if go then
			self._rackAt = t
			self:_Shown("FallenRack", true)
			self.Model:SetAttribute("RackAt", self:_Now())
		end
	elseif t - self._rackAt > 0.55 then
		for _, p in self:_Crew() do -- (never round somebody)
			local q = solid.CFrame:PointToObjectSpace(rootOf(p).Position)
			if math.abs(q.X) < 3.6 and math.abs(q.Z) < 4.8 then
				return
			end
		end
		solid.CanCollide = true
		self._rackDone = true
	end
end
function Floor:_FloodStep(dt)
	local folder, X, t = Ref(self.Model, "Clearwell"), Config.Flood, os.clock()
	local server = self:_Now()
	for _, p in self:_Crew() do
		local r = rootOf(p)
		local feet = r.Position.Y - 3
		local level = Water.At(self.Model, folder, r.Position, server)
		local depth = level - feet
		if self._life[p] ~= "Alive" then -- back on their feet: a full breath, and somewhere to breathe it
			self._life[p] = "Alive"
			self._air[p] = X.Air
			if depth > 3 then
				self:_Carry(p)
			end
		end
		self._context.SetSpeedModifier(p, "L2Flood", depth > 0.4 and 1 - X.Slow * math.clamp(depth / 4.5, 0, 1) or nil)
		local air = self._air[p] or X.Air
		if depth > 4.7 and t > (self._safe[p] or 0) and p:GetAttribute("EHMartyKillAt") == nil then
			air = math.max(0, air - dt)
		else
			air = math.min(X.Air, air + dt * X.Gasp)
		end
		self._air[p] = air
		local shown = air < X.Air - 0.05 and math.floor(air / X.Air * 50 + 0.5) / 50 or nil
		if p:GetAttribute("EHAir") ~= shown then
			p:SetAttribute("EHAir", shown)
		end
		if air <= 0 then
			self:_Drown(p)
		end
	end
	for _, p in Players:GetPlayers() do
		local life = p:GetAttribute("EHLifeState")
		if life ~= "Alive" then
			self._life[p] = life
			if p:GetAttribute("EHAir") ~= nil then
				p:SetAttribute("EHAir", nil)
			end
		end
	end
end
function Floor:_Carry(p)
	self._safe[p] = os.clock() + 5
	self._air[p] = Config.Flood.Air
	PushBack.Run({ p }, Ref(self.Model, "DrownCheckpoint"))
end
function Floor:_Drown(p)
	self._safe[p] = os.clock() + 5
	self._air[p] = Config.Flood.Air
	local ok, code = self._context.Damage({ targetUserId = p.UserId, sourceId = "BlackWater", damageType = "Attack", lethal = true, bypassDowned = false })
	if not ok then
		return -- (protected for a moment: the breath starts again)
	end
	-- an Extra Life, or a friend who can still pick you up: the water leaves you by the lift, not at the bottom
	if code == "ExtraLife" or code == "Downed" then
		self:_Carry(p)
	end
end
function Floor:_Finish(t)
	if t < (self._finishNext or 0) or self._marty.mode == "Kill" then
		return
	end
	self._finishNext = t + 1
	local ok, code = self._context.CompleteObjective()
	if ok then
		self._state = "Completed"
		self:_Publish()
	elseif not self._finishWarned then
		self._finishWarned = true
		warn("[ElevatorHorror] Level 2 objective: " .. tostring(code))
	end
end
------------------------------------------------------------------ lifecycle
function Floor:Activate()
	assert(self._context)
	self._state = "Active"
	self.Model:SetAttribute("ActivatedAt", self:_Now())
	if self._context.SetStatus then
		self._context.SetStatus("LEVEL 2")
	end
	self:_Publish()
end
function Floor:GetObjectiveSnapshot()
	return { status = self._state, progress = self:_StageIndex() - 1 }
end
function Floor:OnParticipantStateChanged(snapshot)
	self._participants = snapshot.participants
	if self._state == "Active" then
		self:_Publish()
	end
end
function Floor:Stop()
	if self._state == "Stopped" then
		return
	end
	self._state = "Stopped"
	if self._marty then
		self._marty:Stop()
	end
	if self._flood then
		self._flood:Stop()
	end
	for _, p in Players:GetPlayers() do
		p:SetAttribute("EHAir", nil)
		if self._context and self._context.SetSpeedModifier then
			pcall(self._context.SetSpeedModifier, p, "L2Flood", nil)
		end
	end
	Hand.ClearAll()
	self.Model:SetAttribute("TaskActive", false)
	self._scope:Destroy()
end
function Floor:Destroy()
	self:Stop()
end
-- STUDIO ONLY (ElevatorDebug "L2:<cmd>"): Stage=<name>, Do=<interactionId>, State, Kill, Order
function Floor:Debug(cmd)
	if not RunService:IsStudio() then
		return "StudioOnly"
	end
	local k, v = string.match(cmd, "^(%w+)=(%w+)$")
	if k == "Scare" then -- (played where its cue would be, whoever is watching)
		local at = { Slap = Vector3.new(7.6, 36, -26.2), Rails = Vector3.new(84, 1, 0), Rain = Vector3.new(108, 0, -196), Crack = self._crackSpot[1], Shower = Vector3.new(158.5, 0, -153.1), Glass = Vector3.new(96, 0, -184), Above = Vector3.zero, Tug = Vector3.new(-24, 2.3, -175), Shot = Vector3.new(84, 0, -196), Stair = Vector3.new(-142, 0, -73), Mirror = Vector3.new(22, 0, 0) }
		self._marty.scareUntil, self._marty.quietUntil = 0, 0
		if v == "Crack" then
			self._crackNow, self._crackDone = 1, nil
		end
		local p = Players:GetPlayers()[1]
		return tostring(self._marty:Scare(v, at[v], 9, p.UserId, true, rootOf(p).Position - self.Off))
	elseif k == "Do" and self._jobs[v] then
		local p = Players:GetPlayers()[1]
		local sh = self._steps[v]
		if sh then
			for _ = 1, 14 do
				if not sh.finished then
					sh:Land(p)
				end
			end
			return "Finished " .. v
		end
		return tostring(self._jobs[v].complete(p)) .. " " .. self._stage
	elseif k == "Stage" and table.find(STAGES, v) then
		local to = table.find(STAGES, v)
		if to > 3 then
			for i = 1, 4 do
				self._pillars[i] = true
				self.Model:SetAttribute("Hall" .. i .. "At", self:_Now())
			end
		end
		if to >= 3 and to <= 9 then
			self._flood:ToStage(2, 0.1)
			self._gateFree, self._gateOpen = true, true
			self:_Gate(false)
		end
		self:_SetStage(v)
		return "Stage " .. v
	elseif cmd == "Order" then
		return table.concat(self._order, ",")
	elseif cmd == "Kill" then
		local p = Players:GetPlayers()[1]
		self._marty:Kill(p)
		return "Kill"
	elseif cmd == "Pin" then -- (R107: he lands on you, from in front)
		local p = Players:GetPlayers()[1]
		local r = rootOf(p)
		self._marty:Pin(p, r.Position + r.CFrame.LookVector * 9)
		return "Pin"
	elseif cmd == "Hunt" or cmd == "HuntRoof" or cmd == "HuntFlood" then
		self._marty.below, self._marty.huntAfter, self._marty.quietUntil, self._marty.scareUntil = 99, 0, 0, 0
		self._marty.hunts = 0
		self._marty:StartHunt(cmd == "HuntRoof" and "Roof" or cmd == "HuntFlood" and "Flood" or nil)
		return cmd
	elseif cmd == "State" then
		return string.format("state=%s stage=%s pillars=%d pumps=%d leak=%d level=%.1f marty=%s at %s below=%.0f hunts=%d wants=%d scare=%s", self._state, self._stage, self._pillarCount, self._pumps, self._leak, self._flood:Level(), self._marty.mode, tostring(self._marty.pos), self._marty.below, self._marty.hunts, self._marty.wants, tostring(self.Model:GetAttribute("F2Scare")))
	end
	return "Unknown"
end
return Floor
