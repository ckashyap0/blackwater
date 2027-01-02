--!nonstrict
-- WATER THAT LOOKS LIKE WATER (R108, Ryan: 'research on vfx and make the water leaking much more realistic'). Client only.
-- What a leak is made of, and what makes each piece here:
--   the stream    beams bent into the true path of falling water (a cubic with the right ends IS a parabola), two on top of each other that run at different
--                 speeds, thin and whole at the hole, wide and broken where it lands
--   the breakup   drops on the same path, long in the way they fly; a few that go wide
--   the mist      at the hole and where it lands
--   the landing   drops thrown up, rings that spread, a dark wet patch, and its own sound down there
--   the wall      a film that runs down from the hole
-- It never holds still: the pressure wanders, so the landing point does too.
--   local l = Leak.New(cframe, {speed, width, pull, floor, wall})   cframe looks the way the water comes out
--   l:Set(k)    0..1 how much is left       l:Step()    every frame       l:Destroy()
--   local s = Leak.Shower(cframe, floorY, radius)      the same calls
-- Far away it is switched off. Phones get fewer drops (MobilePerf).
local FXC = require(game.ReplicatedStorage.Game.Shared.Config.FX)
local MobilePerf = require(script.Parent.MobilePerf)
local FX = require(script.Parent.SetPieceFX)
local V = Vector3.new
local M = {}
M.__index = M
local G = 46
local T = FXC.Textures
local WATER, FOAM = Color3.fromRGB(132, 146, 143), Color3.fromRGB(178, 190, 186)
local function keys(...)
	local t, a = {}, { ... }
	for i = 1, #a, 2 do
		table.insert(t, NumberSequenceKeypoint.new(a[i], a[i + 1]))
	end
	return NumberSequence.new(t)
end
local function attach(name, cf)
	local a = Instance.new("Attachment")
	a.Name = name
	a.Parent = workspace.Terrain
	a.WorldCFrame = cf
	return a
end
local function emitter(at, props)
	local e = Instance.new("ParticleEmitter")
	e.LightInfluence, e.LightEmission = 1, 0
	for k, v in props do
		e[k] = v
	end
	MobilePerf.Track(e)
	e.Parent = at
	return e
end
local function beam(a, b, width, wide, len, speed, alpha, tex, color)
	local w = Instance.new("Beam")
	w.Attachment0, w.Attachment1 = a, b
	w.Texture, w.TextureMode, w.TextureLength, w.TextureSpeed = tex, Enum.TextureMode.Wrap, len, speed
	w.Width0, w.Width1 = width, wide
	w.FaceCamera, w.Segments = true, 14
	w.LightInfluence, w.LightEmission = 1, 0
	w.Color = ColorSequence.new(color or WATER)
	w.Transparency = alpha
	w.Parent = a
	return w
end
local function drops(size, life, o)
	local p = {
		Texture = T.Spray,
		Color = ColorSequence.new(FOAM),
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Rotation = NumberRange.new(90), -- (the sprite is a drop that falls down the picture: turned, it lies along its flight)
		Size = size,
		Squash = keys(0, 1.1, 1, 0.5),
		Transparency = keys(0, 0.25, 0.75, 0.4, 1, 1),
		Lifetime = life,
		Acceleration = V(0, -G, 0),
	}
	for k, v in o do
		p[k] = v
	end
	return p
end
-- where a stream that leaves p with velocity v meets the ground, and when
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.RespectCanCollide = true
local function land(p, v, floor)
	local t = (v.Y + math.sqrt(math.max(v.Y * v.Y + 2 * G * (p.Y - floor), 0))) / G
	return p + V(v.X * t, v.Y * t - G * t * t / 2, v.Z * t), t
end
local function groundAt(p, v, guess)
	local q = land(p, v, guess)
	local ex = {}
	for _, pl in game:GetService("Players"):GetPlayers() do
		table.insert(ex, pl.Character)
	end
	rp.FilterDescendantsInstances = ex
	local hit = workspace:Raycast(V(q.X, p.Y, q.Z), V(0, guess - p.Y - 1.5, 0), rp)
	local dry = hit ~= nil and hit.Material ~= Enum.Material.Water and hit.Position.Y > guess - 0.12
	return dry and hit.Position.Y or guess - 0.2, dry
end
local function thud(self, at, id, vol, speed, far)
	local q = Instance.new("Sound")
	q.SoundId, q.Volume, q.PlaybackSpeed, q.Looped = id, 0, speed, true
	q.RollOffMode = Enum.RollOffMode.InverseTapered
	q.RollOffMinDistance, q.RollOffMaxDistance = 6, far
	q.Parent = at
	require(script.Parent.F2Sound).Tone(q)
	q:Play()
	q.TimePosition = math.random() * 3
	table.insert(self.sounds, { q = q, v = vol })
end

function M.New(cf, o)
	o = o or {}
	local self = setmetatable({ k = 1, seen = 0, sounds = {}, list = {}, emit = {}, born = os.clock(), seed = math.random() * 90 }, M)
	self.cf, self.speed, self.width, self.pull = cf, o.speed or 12, o.width or 0.2, o.lift or 0.05
	local dir = (cf.LookVector + V(0, self.pull, 0)).Unit
	self.dir = dir
	self.floor, self.dry = groundAt(cf.Position, dir * self.speed, o.floor or cf.Position.Y - 4)
	local hole, foot = attach("LeakHole", cf), attach("LeakFoot", CFrame.new((land(cf.Position, dir * self.speed, self.floor))))
	self.hole, self.foot = hole, foot
	local wd = self.width
	-- the stream: a clear body, and a brighter broken skin that runs faster
	self.beams = {
		{ b = beam(hole, foot, wd * 0.42, wd * 0.3, 1, 0, keys(0, 0.72, 0.4, 0.8, 0.8, 0.95, 1, 1), "") }, -- (whole water, near the hole)
		{ b = beam(hole, foot, wd * 0.55, wd * 1.1, 1.9, -4.1, keys(0, 0.62, 0.6, 0.6, 1, 0.78), T.Spray, FOAM) },
		{ b = beam(hole, foot, wd * 0.8, wd * 1.9, 0.71, -9.3, keys(0, 0.8, 0.35, 0.6, 1, 0.66), T.Spray, FOAM) },
		{ b = beam(hole, foot, wd * 0.5, wd * 2.7, 1.13, -6.7, keys(0, 0.92, 0.5, 0.72, 1, 0.74), T.Spray, FOAM) },
	}
	-- a second, thinner one out of the same split, a little to the side
	if o.side ~= false then
		self.side = attach("LeakSide", cf * CFrame.new(o.side or V(0.16, 0.55, 0)))
		self.sideFoot = attach("LeakSideFoot", foot.WorldCFrame)
		self.sideDir = (dir + cf.RightVector * 0.24 + V(0, 0.16, 0)).Unit
		table.insert(self.beams, { b = beam(self.side, self.sideFoot, wd * 0.4, wd * 1.5, 1, -8.5, keys(0, 0.6, 0.6, 0.66, 1, 0.85), T.Spray, FOAM), two = true })
		table.insert(self.beams, { b = beam(self.side, self.sideFoot, wd * 0.24, wd * 0.12, 1, 0, keys(0, 0.78, 0.5, 0.9, 1, 1), ""), two = true })
	end
	local axis = CFrame.lookAlong(Vector3.zero, dir)
	hole.WorldCFrame = axis + cf.Position
	local function add(at, rate, p)
		local e = emitter(at, p)
		table.insert(self.emit, { e = e, r = rate })
		return e
	end
	local fall = select(2, land(cf.Position, dir * self.speed, self.floor))
	add(hole, 90, drops(keys(0, 0.13, 1, 0.2), NumberRange.new(fall * 0.8, fall), { EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(self.speed * 0.93, self.speed * 1.05), SpreadAngle = Vector2.new(3.5, 3.5) }))
	add(hole, 34, drops(keys(0, 0.09, 1, 0.13), NumberRange.new(fall * 0.5, fall), { EmissionDirection = Enum.NormalId.Front, Speed = NumberRange.new(self.speed * 0.4, self.speed * 0.95), SpreadAngle = Vector2.new(24, 24) }))
	local mist = { Texture = T.Mist, Color = ColorSequence.new(FOAM), Transparency = keys(0, 1, 0.25, 0.86, 1, 1), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20), Drag = 2 }
	local m1, m2 = table.clone(mist), table.clone(mist)
	m1.Size, m1.Lifetime, m1.Speed, m1.EmissionDirection, m1.SpreadAngle, m1.Acceleration = keys(0, 0.3, 1, 1.5), NumberRange.new(0.5, 0.9), NumberRange.new(3, 6), Enum.NormalId.Front, Vector2.new(16, 16), V(0, -3, 0)
	m2.Size, m2.Lifetime, m2.Speed, m2.EmissionDirection, m2.SpreadAngle, m2.Acceleration = keys(0, 0.8, 1, 2.6), NumberRange.new(0.8, 1.5), NumberRange.new(1, 2.4), Enum.NormalId.Top, Vector2.new(70, 70), V(0, 0.6, 0)
	add(hole, 7, m1)
	m2.ZOffset, m2.Transparency = 0.9, keys(0, 1, 0.3, 0.9, 1, 1)
	add(foot, 8, m2)
	-- the landing
	add(foot, 90, drops(keys(0, 0.13, 1, 0.08), NumberRange.new(0.18, 0.42), { EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(4, 10), SpreadAngle = Vector2.new(52, 52) }))
	add(foot, 11, {
		Texture = T.Foam, Color = ColorSequence.new(FOAM), Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.02, 0.04),
		Size = keys(0, 0.35, 0.4, 1.3, 1, 2), Transparency = keys(0, 0.45, 0.4, 0.7, 1, 1), Lifetime = NumberRange.new(0.35, 0.7), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30),
	})
	-- wet concrete: it has been running for a while. (Not on water)
	if self.dry then
		-- (soft at the edge, and it wanders a little with the stream)
		add(foot, 2.4, { Texture = T.Mist, Color = ColorSequence.new(Color3.fromRGB(6, 8, 8)), Orientation = Enum.ParticleOrientation.VelocityPerpendicular, Speed = NumberRange.new(0.01, 0.012), SpreadAngle = Vector2.zero,
			Size = keys(0, 3.6, 1, 4.8), Transparency = keys(0, 1, 0.25, 0.42, 0.75, 0.42, 1, 1), Lifetime = NumberRange.new(3, 4), Rotation = NumberRange.new(0, 360), ZOffset = -0.4 })
	end
	-- the film down the wall under the hole
	if o.wall then
		local top, base = attach("LeakFilmTop", cf * CFrame.new(0, -0.3, 0.02)), attach("LeakFilmBase", CFrame.new(cf.Position.X, self.floor + (o.wall == true and 1 or o.wall), cf.Position.Z) * cf.Rotation)
		self.film = { top, base }
		for i, e in { { 0.85, 3.2, -0.55, 0.62, T.Foam }, { 0.5, 1.7, -1.5, 0.5, T.Spray } } do
			local b = beam(top, base, e[1] * 0.45, e[1], e[2], e[3], keys(0, e[4], 0.7, e[4] + 0.12, 1, 1), e[5], i == 2 and FOAM or nil)
			b.FaceCamera, b.Segments, b.ZOffset = false, 1, 0.05
			-- (flat against the wall)
			table.insert(self.beams, { b = b, flat = true })
		end
		local back = cf.LookVector
		top.WorldCFrame = CFrame.fromMatrix(top.WorldPosition + back * 0.05, V(0, -1, 0), back)
		base.WorldCFrame = CFrame.fromMatrix(base.WorldPosition + back * 0.05, V(0, -1, 0), back)
	end
	thud(self, hole, FX.SoundId("Spray"), 0.42, 1.15, 55)
	thud(self, foot, FX.SoundId("Spray"), 0.3, 0.72, 48)
	for _, e in self.emit do
		e.e.Rate = 0
	end
	self:Step(true)
	return self
end
function M:Set(k)
	self.k = math.clamp(k, 0, 1)
end
-- one stream: from a, with velocity v, to the floor. The ends of the curve carry the speed of the water, so it is the real path
local function bend(e, a, b, v, floor)
	local p = a.WorldPosition
	local q, t = land(p, v, floor)
	local down = v - V(0, G * t, 0)
	b.WorldCFrame = CFrame.fromMatrix(q, down.Unit, down.Unit:Cross(V(0.37, 0, 0.93)).Unit)
	a.WorldCFrame = CFrame.fromMatrix(p, v.Unit, v.Unit:Cross(V(0.31, 0.9, 0.2)).Unit)
	for _, x in e do
		x.CurveSize0, x.CurveSize1 = v.Magnitude * t / 3, down.Magnitude * t / 3
	end
	return q
end
function M:Step(force)
	local c = os.clock()
	if not force and c - self.seen < 1 / 30 then
		return
	end
	self.seen = c
	local cam = workspace.CurrentCamera.CFrame.Position
	local near = (cam - self.foot.WorldPosition).Magnitude < 95
	self.p = (self.p or self.k) + (self.k - (self.p or self.k)) * 0.12
	local k = self.p
	local on = near and k > 0.02
	if on ~= self.on then
		self.on = on
		for _, e in self.beams do
			e.b.Enabled = on
		end
	end
	for _, e in self.emit do
		local want = on and e.r * (0.25 + 0.75 * k) or 0
		if math.abs((e.was or -1) - want) > 0.5 then
			e.was, e.e.Rate = want, want
		end
	end
	for _, e in self.sounds do
		local want = on and e.v * k or 0 -- (R109) a slope up, a slope down
		e.now = (e.now or 0) + (want - (e.now or 0)) * (1 - math.exp(-math.clamp(c - (e.at or c), 0, 0.2) * 3))
		e.at = c
		e.q.Volume = e.now
	end
	if not on or self.shower then
		return
	end
	-- the pressure wanders, and coughs now and then
	local n = math.noise(c * 1.7, self.seed) * 0.16 + math.noise(c * 9, self.seed + 5) * 0.05
	local v = self.speed * (0.42 + 0.58 * k) * (1 + n)
	local main, side = {}, {}
	for _, e in self.beams do
		if not e.flat then
			table.insert(e.two and side or main, e.b)
		end
	end
	local hole = self.hole
	local wob = self.cf.RightVector * (0.05 * math.noise(c * 2.3, self.seed + 9))
	bend(main, hole, self.foot, (self.dir + wob).Unit * v, self.floor + 0.05)
	-- (the emitters of these two look along the stream, and straight up)
	local at, to = hole.WorldPosition, self.foot.WorldPosition
	for _, e in self.emit do
		if e.e.Parent == hole then
			e.e.EmissionDirection = Enum.NormalId.Right
		elseif e.e.EmissionDirection ~= Enum.NormalId.Left then
			e.e.EmissionDirection = Enum.NormalId.Left -- (against the way it falls)
		end
	end
	if self.side then
		bend(side, self.side, self.sideFoot, self.sideDir * v * (0.72 + 0.1 * n), self.floor + 0.05)
	end
end
function M:Destroy()
	for _, a in { self.hole, self.foot, self.side, self.sideFoot, self.wet, self.film and self.film[1], self.film and self.film[2] } do
		if a then
			a:Destroy()
		end
	end
	if self.part then
		self.part:Destroy()
	end
end
-- a shower head: a cone of long drops, splash and steamy mist on the floor
function M.Shower(cf, floor, radius)
	local self = setmetatable({ k = 1, seen = 0, sounds = {}, beams = {}, emit = {}, shower = true }, M)
	local fall = math.sqrt(2 * (cf.Position.Y - floor) / G)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency = "ShowerFloor", V(radius * 2, 0.1, radius * 2), 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.CFrame = CFrame.new(cf.Position.X, floor + 0.08, cf.Position.Z)
	p.Parent = workspace
	self.part = p
	self.hole, self.foot = attach("ShowerHead", CFrame.new(cf.Position)), attach("ShowerFoot", p.CFrame)
	local ang = math.deg(math.atan(radius / math.max(cf.Position.Y - floor, 1)))
	local function add(at, rate, q)
		table.insert(self.emit, { e = emitter(at, q), r = rate })
	end
	add(self.hole, 240, drops(keys(0, 0.1, 1, 0.16), NumberRange.new(fall * 0.72, fall * 0.8), { EmissionDirection = Enum.NormalId.Bottom, Speed = NumberRange.new(6, 9), SpreadAngle = Vector2.new(ang, ang), Squash = keys(0, 1.6, 1, 2.6), Transparency = keys(0, 0.35, 0.9, 0.5, 1, 1) }))
	add(p, 120, drops(keys(0, 0.06, 1, 0.04), NumberRange.new(0.12, 0.3), { EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(2.5, 6), SpreadAngle = Vector2.new(50, 50) }))
	add(p, 22, { Texture = T.Foam, Color = ColorSequence.new(FOAM), Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top, Speed = NumberRange.new(0.02, 0.04), Size = keys(0, 0.1, 1, 0.8), Transparency = keys(0, 0.5, 1, 1), Lifetime = NumberRange.new(0.25, 0.5), Rotation = NumberRange.new(0, 360) })
	add(p, 7, { Texture = T.Mist, Color = ColorSequence.new(FOAM), Size = keys(0, 1.4, 1, 3.6), Transparency = keys(0, 1, 0.3, 0.84, 1, 1), Lifetime = NumberRange.new(1.4, 2.4), Speed = NumberRange.new(0.6, 1.6), SpreadAngle = Vector2.new(40, 40), Acceleration = V(0, 0.7, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-14, 14) })
	thud(self, self.hole, FX.SoundId("Spray"), 0.55, 0.85, 60)
	self:Step(true)
	return self
end
return M
