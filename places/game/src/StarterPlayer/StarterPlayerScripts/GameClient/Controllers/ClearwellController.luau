--!nonstrict
-- LEVEL 2: THE CLEARWELL, client side (R101). Presentation only; the server's floor attributes say what is true.
--   light    the floor's own fog and grade, eased in and out (the station's values are put back)
--   water    Utilities.ClearwellWater draws it (terrain water), Utilities.DrownView is what it is like under it; lamps under it
--            go out, foam round everybody who wades, the jet under the flood door, the front that runs down the corridor
--   lamps    pillar lamps as they are switched on, the dark after the lever, the lamps that die on the last walk
--   things   ringing intercom, the leak, valves and wheels turning, pumps running, the shower, drips
--   Marty    Utilities.MartyF2Client
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Shared = game.ReplicatedStorage.Game.Shared
local Scope = require(Shared.Utilities.CleanupScope)
local Surge = require(Shared.Utilities.FloodSurge)
local Refs = require(Shared.Utilities.FloorRefs)
local FX = require(Shared.Utilities.SetPieceFX)
local Config = require(Shared.Config.Level2)
local L3 = require(Shared.Config.Level3)
local Water = require(Shared.Utilities.ClearwellWater)
local Drown = require(Shared.Utilities.DrownView)
local Swim = require(Shared.Utilities.SwimPose)
local FXC = require(Shared.Config.FX)
local Dread = require(Shared.Utilities.F2Dread)
local Props = require(Shared.Utilities.ClearwellProps)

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
		if b.water then
			b.water:Destroy()
		end
		Drown.Clear()
		Swim.Clear()
		Surge.Clear()
		if b.hum and b.hum.Parent then
			b.hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, true)
		end
		for _, w in b.wades or {} do
			w.a:Destroy()
		end
		if b.jet then
			b.jet:Destroy()
		end
		if b.props then
			b.props:Destroy()
		end
		Dread.Clear()
		if b.stopLeak then
			b.stopLeak()
		end
		for _, j in b.jets or {} do
			if j.s then
				j.stop()
				j.s:Destroy()
			end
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
local FOAM = FXC.Textures.Foam
-- flat rings of foam that spread on the surface, and a few drops
local function ringEmitter(at, size, drops)
	local e = Instance.new("ParticleEmitter")
	e.Name = drops and "Drops" or "Ring"
	e.Texture = drops and FXC.Textures.Spray or FOAM
	e.Color = ColorSequence.new(Color3.fromRGB(150, 160, 158))
	e.LightInfluence = 1
	e.Rate = 0
	if drops then
		e.Size = NumberSequence.new(0.16, 0.05)
		e.Lifetime = NumberRange.new(0.35, 0.7)
		e.Speed = NumberRange.new(4, 8)
		e.SpreadAngle = Vector2.new(50, 50)
		e.Acceleration = Vector3.new(0, -46, 0)
		e.Transparency = NumberSequence.new(0.35, 1)
	else
		e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		e.Size = NumberSequence.new(size * 0.35, size)
		e.Lifetime = NumberRange.new(1, 1.7)
		e.Speed = NumberRange.new(0.02, 0.03)
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-14, 14)
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.72), NumberSequenceKeypoint.new(1, 1) })
	end
	e.EmissionDirection = Enum.NormalId.Top
	e.Parent = at
	return e
end
local function strip(name, wide)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(wide, 0.2, 0.2)
	p.Transparency = 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = workspace
	return p
end
function Controller:_Water(b, dt)
	b.water = b.water or Water.New(b.floor, b.folder, b.off)
	b.water:Step(dt)
	b.level = b.off.Y + b.water.now
	b.rise = b.water.now - 2
	local floor, t = b.floor, now()
	-- the engine's own swimming would float you on top of it: Utilities.SwimPose swims, and lets it close over you
	local char = self._player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and b.hum ~= hum then
		b.hum = hum
		hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
	end
	local myRoot = char and char:FindFirstChild("HumanoidRootPart")
	if hum and myRoot then
		local h = Water.At(floor, b.folder, myRoot.Position - b.off, t) + b.off.Y
		-- (R106) the flood has you: off your feet in it, however shallow it runs
		local taken = Surge.Step(dt, b, char, hum, myRoot, h)
		Swim.Step(dt, char, hum, myRoot, h + 3 * taken)
	end
	-- foam round everybody who wades
	b.wades = b.wades or {}
	local function wade(key, pos, speed)
		local w = b.wades[key]
		if not w then
			local a = Instance.new("Attachment")
			a.Name = "ClearwellWade"
			a.Parent = workspace.Terrain
			w = { a = a, ring = ringEmitter(a, 4.2), drops = ringEmitter(a, 1, true) }
			b.wades[key] = w
		end
		w.seen = os.clock()
		w.a.WorldPosition = pos + Vector3.new(0, 0.07, 0)
		w.ring.Rate = math.clamp(speed * 0.9, 1.2, 9)
		w.drops.Rate = speed > 5 and speed * 1.6 or 0
	end
	for _, p in Players:GetPlayers() do
		local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if r then
			local h = Water.At(floor, b.folder, r.Position - b.off, t) + b.off.Y
			local feet = r.Position.Y - 3
			local v = Vector3.new(r.AssemblyLinearVelocity.X, 0, r.AssemblyLinearVelocity.Z).Magnitude
			if h > feet + 0.25 and h < feet + 5.4 and v > 1.5 then
				wade(p, Vector3.new(r.Position.X, h, r.Position.Z), v)
				if p == self._player and os.clock() > (b.nextLap or 0) then
					b.nextLap = os.clock() + 0.42 + math.random() * 0.2
					local s = sound(Config.Sounds.lap, b.wades[p].a, 0.5, 1.2 + math.random() * 0.3, false, 8, 60)
					s.TimePosition = math.random() * 3
					s:Play()
					task.delay(0.5, s.Destroy, s)
				end
			end
		end
	end
	local okM, marty = pcall(require, Shared.Utilities.MartyF2Client)
	if okM and marty.Wade then
		wade("marty", marty.Wade, 2.4)
	end
	for key, w in b.wades do
		if os.clock() - w.seen > 0.15 then
			w.ring.Rate, w.drops.Rate = 0, 0
			if os.clock() - w.seen > 3 then
				w.a:Destroy()
				b.wades[key] = nil
			end
		end
	end
	-- the flood door: water forced out under it, then the front that runs down the corridor
	local near, open = floor:GetAttribute("F2Near") or 0, floor:GetAttribute("DoorAt")
	if b.level > b.off.Y + 20.2 and (near > 0 or open) then
		if not b.jet then
			b.jet = strip("ClearwellJet", 13)
			local e = Instance.new("ParticleEmitter")
			e.Texture = FXC.Textures.Mist
			e.Color = ColorSequence.new(Color3.fromRGB(70, 76, 75))
			e.LightInfluence = 1
			e.Size = NumberSequence.new(0.8, 3)
			e.Lifetime = NumberRange.new(0.5, 0.9)
			e.Transparency = NumberSequence.new(0.35, 1)
			e.EmissionDirection = Enum.NormalId.Back
			e.SpreadAngle = Vector2.new(14, 10)
			e.Acceleration = Vector3.new(0, -14, 0)
			e.Parent = b.jet
			b.spray = e
		end
		local z, w = -49.6, 13
		if open then
			z = math.min(-52 + Config.Flood.Front * (t - open), -10)
			w = z > -32 and 27 or 13
		end
		b.jet.Size = Vector3.new(w, 0.2, 0.2)
		b.jet.CFrame = CFrame.new(b.off + Vector3.new(0, 20.5, z))
		b.spray.Speed = NumberRange.new(open and 6 or 10, open and 11 or 16)
		b.spray.Rate = open and (z < -10.5 and 150 or 0) or 40 + 90 * near
	end
	-- and under it
	local cam = workspace.CurrentCamera.CFrame.Position - b.off
	Drown.Step(dt, Water.At(floor, b.folder, cam, t) - cam.Y, floor:GetAttribute("BlackAt") ~= nil)
end
------------------------------------------------------------------ lamps
local ORDER = {}
for i, name in Config.Stages do
	ORDER[name] = i
end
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
		elseif string.match(g, "^Break%d") then
			local at = floor:GetAttribute("Breaker" .. string.sub(g, 6) .. "At")
			want = at and t > at + 0.15 and 1 or stage >= ORDER.Drain and 0.35 or 0 -- (dim until its gate is down)
		elseif g == "Chlor" then
			want = inDark and 0 or 1
		elseif g == "Gallery" and stage >= ORDER.Door then
			-- a pair goes out with every turn of the wheel, from the ends in; the last pair when he sets off
			local reach = 150 - 130 * (floor:GetAttribute("F2Near") or 0)
			want = math.abs(e.x) > math.max(reach, 31) and 0 or (comeZ or (b.risen and mode == "Away" and stage == ORDER.Lift)) and 0 or 0.75
		end
		if comeZ and e.z > -52 then
			if comeZ > e.z - 7 then
				e.dead = true
			end
		end
		if marty and g == "Gallery" and marty.Burst[math.floor(e.x + 0.5)] then
			want = 0 -- (he burst it)
		end
		if marty and marty.Dark and (hall or g == "Night" or string.match(g, "^Break")) then
			want = 0
		end
		want *= Dread.Lamp(g, e.x, e.z, marty and marty.At and marty.At - b.off or nil)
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
	local leaking = (stage == "Pillars" or stage == "Cracks" or stage == "Chlorine") and not floor:GetAttribute("LeakShutAt")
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
	-- the split pillars spray until somebody clamps them
	b.jets = b.jets or {}
	for i = 1, Config.Cracks do
		local on = (ORDER[stage] or 0) >= ORDER.Pillars and (ORDER[stage] or 0) <= ORDER.Cracks and not floor:GetAttribute("Crack" .. i .. "At") and b.level < b.off.Y + 5
		local j = b.jets[i]
		if on and not j then
			local at = Refs.Find(floor, "CrackJet" .. i)
			if at then
				local stop = FX.Burst(at, "Spray", nil, { Rate = 46, Speed = NumberRange.new(9, 14), SpreadAngle = Vector2.new(9, 20), EmissionDirection = Enum.NormalId.Back, Acceleration = Vector3.new(0, -26, 0) })
				local s = sound(FX.SoundId("Spray"), at, 0.5, 1.1, true, 7, 60)
				s:Play()
				b.jets[i] = { stop = stop, s = s, e = at:FindFirstChildOfClass("ParticleEmitter"), k = 1 }
			end
		elseif on and j.s then -- it gives a little with every turn of the clamp
			local k = 1 - 0.36 * (floor:GetAttribute("Crack" .. i .. "Step") or 0)
			if k ~= j.k then
				j.k = k
				j.s.Volume = 0.5 * k
				j.s.PlaybackSpeed = 1.1 + 0.4 * (1 - k)
				if j.e then
					j.e.Rate = 46 * k
					j.e.Speed = NumberRange.new(9 * k, 14 * k)
				end
			end
		elseif j and not on and j.s then
			j.stop()
			j.s:Destroy()
			j.s = nil
		end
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
	self:_Water(b, dt)
	local okM, marty = pcall(require, Shared.Utilities.MartyF2Client)
	self:_Lamps(b, dt, okM and marty or nil)
	self:_Things(b, dt)
	b.props = b.props or Props.New(floor, b.off)
	b.props:Step(dt)
	Dread.Step(floor, b.off, b.level, floor:GetAttribute("F2Mode") ~= "Away" or now() - (floor:GetAttribute("F2ScareAt") or -99) < 10)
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
	self._scope:Add(RunService.PreSimulation:Connect(function(dt)
		local b = self._bound
		if b and b.water and b.level then
			local t = now()
			Surge.Push(math.min(dt, 0.1))
			local open = b.floor:GetAttribute("DoorAt")
			pcall(Swim.Lie, math.min(dt, 0.1), function(p)
				local h = Water.At(b.floor, b.folder, p - b.off, t) + b.off.Y
				-- (whoever the flood carries lies in it, on every screen)
				return h + (open and h > 0 and Surge.Pull(p - b.off, t - open).Magnitude > 4 and 3 or 0)
			end)
		end
	end))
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
