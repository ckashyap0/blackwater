--!nonstrict
-- THE WATER OF FLOOR 2 (R102, Ryan: 'PERFECT water'). One set of rules, two users:
--   Level / At     how high the water stands, anywhere on the floor, at any moment. The server uses it to wade and drown
--                  people, every client draws exactly the same thing, so what you see is what kills you.
--   New(floor)     client only: draws it with the engine's own (terrain) water: it bends what is under it, mirrors what is over
--                  it, ripples, and it has real buoyancy. A cell can be part full, so the level moves smoothly.
-- Heights are in-game ones (the lift's floor is 20). off = where this copy of the floor stands compared with that.
local Config = require(script.Parent.Parent.Config.Level2)
local M = {}
local NONE = -1e3
local function now()
	return workspace:GetServerTimeNow()
end
local function smooth(u)
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

-- the tank (and everything open to it)
function M.Level(floor, folder, t)
	t = t or now()
	local from, to, dur = folder:GetAttribute("FromRise") or 14, folder:GetAttribute("ToRise") or 14, folder:GetAttribute("Duration") or 0
	local u = dur > 0 and math.clamp((t - (folder:GetAttribute("StartAt") or 0)) / dur, 0, 1) or 1
	local y = 2 + from + (to - from) * u
	local flood = floor:GetAttribute("FloodAt")
	if flood and t > flood then
		local e, X = t - flood, Config.Flood
		-- it swells to the deck, then comes over it
		y = e < X.Swell and y + (20 - y) * (e / X.Swell) ^ 1.6 or math.min(20 + (e - X.Swell) * X.Rate, X.Top)
	end
	return y
end
-- the flood in the corridor: a front that runs at Front studs a second, deep behind it, thin by the lift
function M.Corridor(floor, level, z, t)
	local open = floor:GetAttribute("DoorAt")
	if not open or level <= 20 then
		return NONE
	end
	local X = Config.Flood
	local d, front = z + 52, X.Front * ((t or now()) - open)
	if d >= front then
		return NONE
	end
	-- a slope at first, down to the lift. Then it FILLS (R106, Ryan: 'it doesn't fill up, and when it stops it looks weird'): the same height from wall to
	-- wall, up to the sill, where it goes over the edge into the shaft
	local age = (front - d) / X.Front
	local fill = smooth((age - 0.6) / X.Fill)
	local slope = math.clamp((-9 - z) / 26, 0, 1)
	local sill = math.clamp((-8.4 - z) / 4.5, 0, 1)
	local tank = level - 20
	local stands = math.min(tank, X.Hall + math.max(tank - X.Hall, 0) * math.clamp((-32 - z) / 18, 0, 1))
	local sloped = math.min(tank * slope, stands)
	local full = stands * sill -- (chest deep and no more by the lift: nobody drowns waiting for the doors)
	local deep = smooth((front - d) / 20) * (sloped + (full - sloped) * fill)
	-- it never lies still
	local swell = 0.16 * math.sin(d * 0.33 - age * 3.1) * smooth(age / 1.5) * math.clamp(deep, 0, 1)
	return 20 + deep + 0.35 + swell
end
function M.At(floor, folder, p, t)
	local level = M.Level(floor, folder, t)
	if p.Z <= -51.5 then
		return level
	elseif p.Z < -8.6 and math.abs(p.X) < (p.Z < -32 and 7.2 or 14.2) then
		return M.Corridor(floor, level, p.Z, t)
	end
	return NONE
end

------------------------------------------------------------------ drawing it
local WATER, AIR = Enum.Material.Water, Enum.Material.Air
local HOLD = 1 / 20 -- a step this often while the level moves
-- hall, pump hall, chlorine room: x0, x1, z0, z1, all on the 4-stud grid (the walls hide the rest)
local BODIES = { { -156, 156, -320, -48 }, { -48, 48, -376, -316 }, { 152, 204, -188, -144 } } -- (a cell past every wall: water sags at its edge, and that edge is behind the wall now)
local CALM = { color = Color3.fromRGB(23, 32, 25), clear = 0.34, mirror = 0.26, size = 0.035, speed = 5 }
local MOVING = { color = Color3.fromRGB(29, 35, 26), clear = 0.2, mirror = 0.3, size = 0.22, speed = 14 }
local BLACK = { color = Color3.fromRGB(3, 4, 4), clear = 0.02, mirror = 0.55, size = 0.42, speed = 24 }
-- (R106) the end: brown with everything it tore loose, and it keeps running after it has stopped rising
local FLOOD = { color = Color3.fromRGB(33, 33, 24), clear = 0.08, mirror = 0.34, size = 0.3, speed = 22 }
-- (R108) while somebody walks or stands under it, the water lets you look down into it (MartyF2Client's passer, F2Beats' Mirror: M.ClearUntil)
local OPEN = { color = Color3.fromRGB(40, 58, 50), clear = 0.97, mirror = 0.02, size = 0.03, speed = 4 }
M.ClearUntil = 0
local W = {}
W.__index = W
function M.New(floor, folder, off)
	local T = workspace.Terrain
	local self = setmetatable({ floor = floor, folder = folder, off = Vector3.new(math.round(off.X / 4) * 4, math.round(off.Y / 4) * 4, math.round(off.Z / 4) * 4), bodies = {}, look = nil, next = 0, tide = {} }, W)
	self.was = { T.WaterColor, T.WaterTransparency, T.WaterReflectance, T.WaterWaveSize, T.WaterWaveSpeed }
	for i, b in BODIES do
		local nx, nz = (b[2] - b[1]) / 4, (b[4] - b[3]) / 4
		local mat, occ = table.create(nx), table.create(nx)
		for x = 1, nx do
			mat[x], occ[x] = { table.create(nz, WATER) }, { table.create(nz, 1) }
		end
		self.bodies[i] = { b = b, nx = nx, nz = nz, mat = mat, occ = occ }
	end
	self:Look(CALM)
	return self
end
function W:Region(b, y0, y1)
	return Region3.new(Vector3.new(b[1], y0, b[3]) + self.off, Vector3.new(b[2], y1, b[4]) + self.off)
end
function W:Layer(e, y, full)
	local m = full > 0.015 and WATER or AIR
	full = m == WATER and full or 0
	for x = 1, e.nx do
		local mx, ox = e.mat[x][1], e.occ[x][1]
		for z = 1, e.nz do
			mx[z] = m
			ox[z] = full
		end
	end
	workspace.Terrain:WriteVoxels(self:Region(e.b, y, y + 4), 4, e.mat, e.occ)
end
function W:Body(level)
	local old = self.level
	if old and math.abs(old - level) < 0.004 then
		return
	end
	self.level = level
	if not old then
		for _, e in self.bodies do
			local b = e.b
			workspace.Terrain:FillBlock(CFrame.new((b[1] + b[2]) / 2, -18, (b[3] + b[4]) / 2) + self.off, Vector3.new(b[2] - b[1], 36, b[4] - b[3]), WATER)
		end
		old = 0
	end
	for y = math.floor(math.min(old, level) / 4) * 4, math.floor(math.max(old, level) / 4) * 4, 4 do
		if y >= 0 then
			local full = math.clamp((level - y) / 4, 0, 1)
			for i, e in self.bodies do
				if i == 1 or y < 20 then -- (the side rooms have a roof)
					self:Layer(e, y, full)
				end
			end
		end
	end
end
-- the corridor and the landing: a row of cells for every 4 studs, each at its own height
function W:Tide(level, t)
	if not self.floor:GetAttribute("DoorAt") and level <= 20 then
		return
	end
	local mat, occ = {}, {}
	for x = 1, 10 do
		mat[x], occ[x] = {}, {}
		local px = -22 + 4 * x
		for y = 1, 4 do
			mat[x][y], occ[x][y] = {}, {}
			for z = 1, 11 do
				local pz = -54 + 4 * z
				local h = math.abs(px) < (pz < -32 and 12 or 20) and M.Corridor(self.floor, level, pz, t) or NONE
				local full = math.clamp((h - (12 + 4 * y)) / 4, 0, 1)
				local wet = full > 0.015
				mat[x][y][z] = wet and WATER or AIR
				occ[x][y][z] = wet and full or 0
			end
		end
	end
	workspace.Terrain:WriteVoxels(Region3.new(Vector3.new(-20, 16, -52) + self.off, Vector3.new(20, 32, -8) + self.off), 4, mat, occ)
	self.tided = true
end
function W:Look(to, k)
	local T = workspace.Terrain
	local c = self.look
	if not c then
		c = table.clone(to)
		self.look = c
	else
		k = k or 1
		c.color = c.color:Lerp(to.color, k)
		for _, n in { "clear", "mirror", "size", "speed" } do
			c[n] += (to[n] - c[n]) * k
		end
	end
	T.WaterColor, T.WaterTransparency, T.WaterReflectance, T.WaterWaveSize, T.WaterWaveSpeed = c.color, c.clear, c.mirror, c.size, c.speed
end
function W:Step(dt)
	local t = now()
	local level = M.Level(self.floor, self.folder, t)
	self.now = level
	local black = self.floor:GetAttribute("BlackAt")
	local open = os.clock() < M.ClearUntil and not black
	self:Look(open and OPEN or self.floor:GetAttribute("FloodAt") and t > self.floor:GetAttribute("FloodAt") and FLOOD or black and t > black and BLACK or (self.level and math.abs(self.level - level) > 0.004 or (self.stir or 0) > os.clock()) and MOVING or CALM, 1 - math.exp(-dt * (open and 4 or black and 1.6 or 0.9)))
	if os.clock() < self.next then
		return
	end
	self.next = os.clock() + HOLD
	if self.level and math.abs(self.level - level) > 0.004 then
		self.stir = os.clock() + 2.5
	end
	self:Body(level)
	self:Tide(level, t)
end
function W:Destroy()
	local T = workspace.Terrain
	for _, e in self.bodies do
		local b = e.b
		T:FillBlock(CFrame.new((b[1] + b[2]) / 2, -2, (b[3] + b[4]) / 2) + self.off, Vector3.new(b[2] - b[1], 68, b[4] - b[3]), AIR)
	end
	if self.tided then
		T:FillBlock(CFrame.new(0, 24, -30) + self.off, Vector3.new(40, 16, 44), AIR)
	end
	T.WaterColor, T.WaterTransparency, T.WaterReflectance, T.WaterWaveSize, T.WaterWaveSpeed = table.unpack(self.was)
end
return M
