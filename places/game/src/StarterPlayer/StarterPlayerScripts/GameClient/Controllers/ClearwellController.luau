--!nonstrict
-- LEVEL 2: THE CLEARWELL, client side (R101). Presentation only; the server's floor attributes say what is true.
--   light    the floor's own fog and grade, eased in and out (the station's values are put back)
--   water    the tank's surface at the level RisingWater publishes; lamps under it go out
--   lamps    pillar lamps as they are switched on, the dark after the lever, the lamps that die on the last walk
--   things   ringing intercom, the leak, valves and wheels turning, pumps running, the shower, drips
--   Marty    Utilities.MartyF2Client
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Shared = game.ReplicatedStorage.Game.Shared
local Scope = require(Shared.Utilities.CleanupScope)
local Refs = require(Shared.Utilities.FloorRefs)
local FX = require(Shared.Utilities.SetPieceFX)
local Config = require(Shared.Config.Level2)
local L3 = require(Shared.Config.Level3)

local Controller = {}
Controller.__index = Controller

function Controller.new(player)
	return setmetatable({ Name = "ClearwellController", Dependencies = {}, _player = player, _k = 0 }, Controller)
end
function Controller:Init()
	self._scope = Scope.new()
end

local function findFloor()
	local rt = workspace:FindFirstChild("Runtime")
	local env = rt and rt:FindFirstChild("DescentEnvironment")
	for _, m in env and env:GetChildren() or {} do
		if m:IsA("Model") and m:GetAttribute("EncounterId") == "Level2" then
			return m
		end
	end
	return nil
end
local function now()
	return workspace:GetServerTimeNow()
end
------------------------------------------------------------------ fog and grade
function Controller:_Capture()
	local g = Lighting:FindFirstChild("BlackwaterGrade")
	local grade = g and g:IsA("ColorCorrectionEffect") and g or nil
	self._base = {
		FogStart = Lighting.FogStart,
		FogEnd = Lighting.FogEnd,
		FogColor = Lighting.FogColor,
		Spec = Lighting.EnvironmentSpecularScale,
		Ambient = Lighting.Ambient,
		Grade = grade,
		Contrast = grade and grade.Contrast or 0,
		Saturation = grade and grade.Saturation or 0,
		Tint = grade and grade.TintColor or Color3.new(1, 1, 1),
	}
end
function Controller:_Apply(k)
	local b, L = self._base, Config.Lighting
	Lighting.FogStart = b.FogStart + (L.FogStart - b.FogStart) * k
	Lighting.FogEnd = b.FogEnd + (L.FogEnd - b.FogEnd) * k
	Lighting.FogColor = b.FogColor:Lerp(L.FogColor, k)
	Lighting.EnvironmentSpecularScale = b.Spec + (L.EnvironmentSpecularScale - b.Spec) * k
	Lighting.Ambient = b.Ambient:Lerp(L.Ambient, k)
	local g = b.Grade
	if g and g.Parent then
		g.Contrast = b.Contrast + (L.Grade.Contrast - b.Contrast) * k
		g.Saturation = b.Saturation + (L.Grade.Saturation - b.Saturation) * k
		g.TintColor = b.Tint:Lerp(L.Grade.TintColor, k)
	end
end
------------------------------------------------------------------ the pieces of one floor
local function sound(id, parent, volume, speed, loop, near, far)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.PlaybackSpeed = speed or 1
	s.Looped = loop == true
	s.RollOffMinDistance = near or 6
	s.RollOffMaxDistance = far or 60
	s.Parent = parent
	return s
end
function Controller:_Bind(floor)
	local dock = Refs.Find(floor, "ElevatorDock")
	local surface = Refs.Find(floor, "ClearwellSurface")
	local folder = Refs.Find(floor, "Clearwell")
	if not (dock and surface and folder and floor:FindFirstChild("Lamps")) then
		return nil
	end
	local b = { floor = floor, off = dock.Position - Vector3.new(0, 20, -8), surface = surface, folder = folder, lamps = {}, turn = {}, pumps = {}, waterK = 0 }
	for _, m in floor.Lamps:GetChildren() do
		local glow = m:FindFirstChild("Glow")
		local light = glow and glow:FindFirstChild("F2Light")
		if light then
			local mirror = m:GetAttribute("Mirror") == true
			local y = glow.Position.Y
			if mirror then -- (it goes out with the lamp it mirrors)
				y = 2 * (b.off.Y + 2) - y
			end
			local e = { group = m:GetAttribute("Group"), lights = {}, glow = glow, mirror = mirror, color = glow.Color, y = y, z = glow.Position.Z - b.off.Z, x = glow.Position.X - b.off.X, k = 0 }
			for _, l in glow:GetChildren() do
				if l:IsA("Light") then
					table.insert(e.lights, { l = l, full = l.Brightness })
					l.Brightness = 0
					l.Enabled = false
				end
			end
			table.insert(b.lamps, e)
		end
	end
	for i = 1, Config.Cylinders do
		local t = Refs.Find(floor, "Cylinder" .. i)
		b.turn["Valve" .. i] = t and { model = t.Parent, base = t.Parent:GetPivot(), axis = "Z", at = "Valve" .. i .. "At", deg = 540, seconds = 1 }
	end
	for i = 1, Config.Pumps do
		local p = Refs.Find(floor, "Pump" .. i)
		b.pumps[i] = { button = p, off = p and p.Color, body = Refs.Find(floor, "PumpBody" .. i) }
	end
	for _, k in { "A", "B" } do
		local t = Refs.Find(floor, "Outlet" .. k)
		b.turn["Outlet" .. k] = t and { model = t.Parent, base = t.Parent:GetPivot(), axis = "Y", at = "Outlet" .. k .. "At", target = t, deg = 200, seconds = 1.4, held = 0 }
	end
	local com = Refs.Find(floor, "IntercomBox")
	b.call = com and com:FindFirstChild("Lamp")
	b.nextRing, b.nextDrip = os.clock() + 1.5, os.clock() + 4
	b.sounds = {}
	return b
end
function Controller:_Unbind()
	local b = self._bound
	if b then
		for _, s in b.sounds do
			s:Destroy()
		end
		if b.stopLeak then
			b.stopLeak()
		end
		if b.stopShower then
			b.stopShower()
		end
	end
	self._bound = nil
	pcall(function()
		require(Shared.Utilities.MartyF2Client).Reset()
	end)
end
------------------------------------------------------------------ water
function Controller:_Water(b)
	local f = b.folder
	local from, to, dur = f:GetAttribute("FromRise") or 14, f:GetAttribute("ToRise") or 14, f:GetAttribute("Duration") or 0
	local u = dur > 0 and math.clamp((now() - (f:GetAttribute("StartAt") or 0)) / dur, 0, 1) or 1
	local rise = from + (to - from) * u
	b.rise = rise
	b.level = b.off.Y + 2 + rise
	local s = b.surface
	if rise ~= b.drawn then
		b.drawn = rise
		s.Position = Vector3.new(s.Position.X, b.level - s.Size.Y / 2, s.Position.Z)
	end
	-- (drained, the pans have water of their own: the big sheet would lie over the floor)
	local black = b.floor:GetAttribute("BlackAt")
	local kb = black and math.clamp((now() - black) / 2.6, 0, 1) or 0
	s.Transparency = rise < 0.35 and 1 or 0.34 - 0.24 * kb
	s.Color = Color3.fromRGB(18, 38, 40):Lerp(Color3.fromRGB(4, 5, 5), kb)
end
------------------------------------------------------------------ lamps
local ORDER = { Arrival = 1, Drain = 2, Pillars = 3, Chlorine = 4, Pumps = 5, Climb = 6, Outlet = 7, Lift = 8 }
function Controller:_Lamps(b, dt, marty)
	local floor, t = b.floor, now()
	local stage = ORDER[floor:GetAttribute("Stage")] or 1
	local dark = floor:GetAttribute("ChlorDarkAt")
	local inDark = dark and t - dark > 0.15 and t - dark < Config.ChlorDark
	local comeZ = marty and marty.ComeZ(floor, b.off)
	local mode = floor:GetAttribute("F2Mode")
	if mode == "Rise" or mode == "Come" then
		b.risen = true
	end
	for _, e in b.lamps do
		local want = 1
		local g = e.group
		local hall = string.match(g, "^Hall(%d)")
		if hall then
			local at = floor:GetAttribute("Hall" .. hall .. "At")
			want = at and t > at + 0.1 + (math.abs(e.x) % 24) * 0.02 and 1 or 0
		elseif g == "Chlor" then
			want = inDark and 0 or 1
		elseif g == "Gallery" and stage == 8 then
			-- the far pair first, the near pair when he is over the rail
			local out = math.abs(e.x) > 30
			want = out and 0 or (comeZ or (b.risen and mode == "Away")) and 0 or 0.65
		end
		if comeZ and e.z > -52 then
			if comeZ > e.z - 7 then
				e.dead = true
			end
		end
		if e.dead then
			want = 0
		end
		if e.y < b.level + 0.4 then
			want = 0
		end
		if e.k ~= want then
			local step = dt / (want > e.k and 0.35 or 0.16)
			e.k = want > e.k and math.min(want, e.k + step) or math.max(want, e.k - step)
			for _, l in e.lights do
				l.l.Brightness = l.full * e.k
				l.l.Enabled = e.k > 0.01
			end
			e.glow.Color = Color3.fromRGB(52, 50, 46):Lerp(e.color, e.k)
			e.glow.Material = e.k > 0.05 and Enum.Material.Neon or Enum.Material.SmoothPlastic
			if (e.k == 0 or e.k == 1) and stage > 1 and not e.mirror then
				local s = sound(Config.Sounds.click, e.glow, 0.35, 0.8 + math.random() * 0.2, false, 8, 70)
				s:Play()
				task.delay(2, s.Destroy, s)
			end
		end
	end
end
------------------------------------------------------------------ things that move, hiss and run
function Controller:_Things(b, dt)
	local floor, t, c = b.floor, now(), os.clock()
	local stage = floor:GetAttribute("Stage")
	-- the intercom calls until somebody answers
	if b.call then
		if stage == "Arrival" then
			local on = c % 1.3 < 0.65
			b.call.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
			b.call.Color = on and Color3.fromRGB(214, 62, 44) or Color3.fromRGB(70, 26, 22)
			if c > b.nextRing then
				b.nextRing = c + 2.6
				local s = sound(L3.Sounds.squelch, b.call, 0.5, 0.9, false, 10, 90)
				s:Play()
				task.delay(3, s.Destroy, s)
			end
		elseif not b.answered then
			b.answered = true
			b.call.Material = Enum.Material.SmoothPlastic
			b.call.Color = Color3.fromRGB(70, 26, 22)
		end
	end
	for _, e in b.turn do
		local deg = 0
		local at = floor:GetAttribute(e.at)
		if e.target and not at then
			if e.target:GetAttribute("EHInUseBy") ~= nil then
				e.held = math.min(e.held + dt * 26, 90)
			end
		end
		if at then
			local u = math.clamp((t - at) / e.seconds, 0, 1)
			deg = e.deg * (1 - (1 - u) * (1 - u))
		end
		deg += e.held or 0
		if deg ~= e.shown then
			e.shown = deg
			local r = math.rad(deg)
			e.model:PivotTo(e.base * (e.axis == "Z" and CFrame.Angles(0, 0, -r) or CFrame.Angles(0, -r, 0)))
		end
	end
	-- the leak: a thread of vapour and a hiss at one valve only
	local leaking = (stage == "Pillars" or stage == "Chlorine") and not floor:GetAttribute("LeakShutAt")
	if leaking and not b.leak then
		b.leak = true
		local at = Refs.Find(floor, "Leak" .. tostring(floor:GetAttribute("Leak")))
		if at then
			local stop = FX.Burst(at, "Steam", nil, { Rate = 7, Speed = NumberRange.new(1.4, 2.4), Color = ColorSequence.new(Color3.fromRGB(196, 206, 150)) })
			local s = sound(FX.SoundId("Hiss"), at, 0.55, 1.25, true, 5, 38)
			s:Play()
			b.sounds.leak = s
			b.stopLeak = function()
				stop()
				s:Stop()
			end
		end
	elseif not leaking and b.stopLeak then
		b.stopLeak()
		b.stopLeak = nil
	end
	-- the shower that nobody turned on
	local dark = floor:GetAttribute("ChlorDarkAt")
	if dark and not b.shower and t - dark > 1.1 and t - dark < 20 then
		b.shower = true
		local sh = Refs.Find(floor, "Shower")
		local head = Instance.new("Attachment")
		head.WorldPosition = (sh:GetPivot() * CFrame.new(0, 10, 2.2)).Position
		head.Parent = workspace.Terrain
		local stop = FX.Burst(head, "Drip", nil, { Rate = 90 }) or function() end
		local s = sound(FX.SoundId("Spray"), head, 0.4, 0.8, true, 6, 45)
		s:Play()
		b.stopShower = function()
			stop()
			s:Destroy()
			task.delay(3, head.Destroy, head)
			b.stopShower = nil
		end
		task.delay(24, function()
			if b.stopShower then
				b.stopShower()
			end
		end)
	end
	for i, p in b.pumps do
		if p.button and floor:GetAttribute("Pump" .. i .. "At") and not p.on then
			p.on = true
			p.button.Color = Color3.fromRGB(92, 190, 104)
			p.button.Material = Enum.Material.Neon
			local part = p.body and p.body:FindFirstChild("Grey")
			if part then
				local s = sound(FX.SoundId("Rumble"), part, 0, 1.5, true, 9, 85)
				s:Play()
				game:GetService("TweenService"):Create(s, TweenInfo.new(2.5), { Volume = 0.45 }):Play()
				b.sounds["pump" .. i] = s
			end
		end
	end
	local cough = floor:GetAttribute("PumpCoughAt")
	if cough and cough ~= b.cough then
		b.cough = cough
		local p = b.pumps[floor:GetAttribute("PumpCough") or 1]
		if p and p.button and t - cough < 2 then
			local s = sound(Config.Sounds.clunk, p.button, 0.9, 0.7, false, 8, 60)
			s:Play()
			task.delay(3, s.Destroy, s)
		end
	end
	-- one drop, somewhere in the tank
	if c > b.nextDrip then
		b.nextDrip = c + 2.5 + math.random() * 6
		local a = Instance.new("Attachment")
		a.WorldPosition = b.off + Vector3.new(math.random(-144, 144), 4 + b.rise, math.random(-308, -66))
		a.Parent = workspace.Terrain
		local s = sound(Config.Sounds.drip, a, 0.3, 0.85 + math.random() * 0.3, false, 14, 110)
		s:Play()
		task.delay(4, a.Destroy, a)
	end
end
------------------------------------------------------------------ every frame
function Controller:_Step(dt)
	local floor = self._floor
	if not (floor and floor.Parent and floor:GetAttribute("EncounterId") == "Level2") then
		floor = findFloor()
		self._floor = floor
	end
	if floor and not self._base then
		self:_Capture()
	end
	if self._base then
		local step = math.min(dt, 1 / 20) / math.max(Config.Lighting.Fade, 0.05)
		self._k = math.clamp(self._k + (floor and step or -step), 0, 1)
		self:_Apply(self._k * self._k * (3 - 2 * self._k))
		if not floor and self._k <= 0 then
			self._base = nil -- back to the station's own values, captured fresh next time
		end
	end
	if self._bound and self._bound.floor ~= floor then
		self:_Unbind()
	end
	if not floor then
		return
	end
	local b = self._bound
	if not b then
		b = self:_Bind(floor)
		self._bound = b
		if not b then
			return
		end
	end
	dt = math.min(dt, 1 / 20)
	self:_Water(b)
	local okM, marty = pcall(require, Shared.Utilities.MartyF2Client)
	self:_Lamps(b, dt, okM and marty or nil)
	self:_Things(b, dt)
	if okM then
		marty.Step(floor, b.off, b.level, dt)
	elseif not self._martyWarned then
		self._martyWarned = true
		warn("[ElevatorHorror] Marty F2 client missing: " .. tostring(marty))
	end
end
function Controller:Start()
	if Shared.Parent:GetAttribute("PlaceRole") == "Lobby" then
		return
	end
	self._scope:Add(RunService.RenderStepped:Connect(function(dt)
		local ok, err = pcall(self._Step, self, dt)
		if not ok and not self._warned then
			self._warned = true
			warn("[ElevatorHorror] Level 2 client: " .. tostring(err))
		end
	end))
end
function Controller:Destroy()
	self:_Unbind()
	if self._base then
		self:_Apply(0)
		self._base = nil
	end
	if self._scope then
		self._scope:Destroy()
	end
end
return Controller
