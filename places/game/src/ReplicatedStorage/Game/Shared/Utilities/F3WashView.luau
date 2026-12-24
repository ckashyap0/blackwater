--!strict
-- F3WashView (R60 C2, C3): what the players see of the filter wash. Everything is drawn from the floor's attributes
-- (Floors.FilterWash writes them), so somebody who joins late sees the same. Every part is optional.
--   FilterPanel     Model with parts Lamp_<n>_<Service|Wash|Washing>
--   WashTable<n>    Model with Air, Wash, Needle, Float, Water, Black (parts), Spray (ParticleEmitter, anywhere in it)
local Shared = game:GetService('ReplicatedStorage').Game.Shared
local Refs = require(Shared.Utilities.FloorRefs)
local FX = require(Shared.Config.FX)
local WorkProps = require(Shared.Utilities.F3WorkProps)

local View = {}
View.__index = View

local LAMPS = {
	Service = Color3.fromRGB(96, 214, 120),
	Wash = Color3.fromRGB(226, 62, 48),
	Washing = Color3.fromRGB(240, 170, 60),
}
local UNLIT = 0.16 -- share of the colour an unlit lens keeps
local BROWN, CLEAR = Color3.fromRGB(84, 62, 36), Color3.fromRGB(158, 176, 174)
local AIR_SECONDS, RISE_SECONDS = 3, 2.5
local LEVER, FLOAT_TRAVEL, NEEDLE = math.rad(75), 0.7, math.rad(260) -- the needle's whole sweep

type Moving = { part: BasePart, base: CFrame }
type Table = {
	filter: number,
	air: Moving?,
	wash: Moving?,
	needle: Moving?,
	float: Moving?,
	water: BasePart?,
	black: { part: BasePart, base: CFrame, size: Vector3 }?,
	spray: ParticleEmitter?,
	sound: Sound?,
	pull: number,
	clearAt: number,
	seen: number,
}
export type Lamps = { Service: boolean, Wash: boolean, Washing: boolean }

-- which lamps of one filter burn. Filter 4 is out of order: amber and red together, and they blink once it overflows
function View.Lamps(state: any, filter: number, stage: string, power: boolean, now: number, calm: boolean): Lamps
	local out = { Service = false, Wash = false, Washing = false }
	if not power or state == 'Black' then
		return out
	end
	if filter == 4 then
		local on = stage ~= 'Filter4' or calm or now % 1 < 0.5
		out.Wash, out.Washing = on, on
	elseif state == 'Due' then
		out.Wash = true
	elseif state == 'Washing' then
		out.Washing = true
	else
		out.Service = true
	end
	return out
end

-- 0 = brown, 1 = clear. seen: when this client first saw the wash running, so the glass never starts half clear
function View.Clearness(step: any, clearAt: any, seen: number, now: number): number
	if step == 3 then
		return 0
	elseif step == 4 and type(clearAt) == 'number' then
		return math.clamp((now - seen) / math.max(clearAt - seen, 0.1), 0, 1)
	end
	return 1
end

local function moving(root: Instance, name: string): Moving?
	local p = root:FindFirstChild(name, true)
	return if p and p:IsA('BasePart') then { part = p, base = p:GetPivot() } else nil
end

function View.new(floor: Instance)
	local lamps: { { part: BasePart, filter: number, kind: string } } = {}
	local panel = Refs.Find(floor, 'FilterPanel')
	if typeof(panel) == 'Instance' then
		for _, d in panel:GetDescendants() do
			local n, kind = string.match(d.Name, '^Lamp_(%d)_(%a+)$')
			if n and kind and d:IsA('BasePart') and (LAMPS :: any)[kind] then
				table.insert(lamps, { part = d, filter = tonumber(n) :: number, kind = kind })
			end
		end
	end
	local tables: { Table } = {}
	for n = 1, 6 do
		local root = Refs.Find(floor, 'WashTable' .. n)
		if typeof(root) == 'Instance' then
			local water, black = moving(root, 'Water'), moving(root, 'Black')
			local spray = root:FindFirstChildWhichIsA('ParticleEmitter', true)
			table.insert(tables, {
				filter = n,
				air = moving(root, 'Air'),
				wash = moving(root, 'Wash'),
				needle = moving(root, 'Needle'),
				float = moving(root, 'Float'),
				water = water and water.part,
				black = black and { part = black.part, base = black.base, size = black.part.Size },
				spray = spray,
				pull = 0,
				clearAt = 0,
				seen = 0,
			})
		end
	end
	return setmetatable({ _floor = floor, _lamps = lamps, _tables = tables }, View)
end
export type View = typeof(View.new((nil :: any) :: Instance))

local function play(t: Table, id: string, volume: number, seconds: number)
	local at = t.water or (t.wash and t.wash.part)
	if not at then
		return
	end
	local s = Instance.new('Sound')
	s.SoundId, s.Volume, s.RollOffMaxDistance, s.Parent = id, volume, 90, at
	s:Play()
	t.sound = s
	task.delay(seconds, function()
		s:Destroy()
	end)
end

function View._Table(self: View, t: Table, now: number, dt: number, calm: boolean)
	local floor, n = self._floor, t.filter
	local step = floor:GetAttribute('WashStep' .. n)
	local airAt = floor:GetAttribute('WashAirAt' .. n)
	local clearAt = floor:GetAttribute('WashClearAt' .. n)
	local turned = floor:GetAttribute('WashTurned' .. n)
	local blowing = type(airAt) == 'number' and now - airAt >= 0 and now - airAt < AIR_SECONDS
	if type(clearAt) == 'number' and clearAt ~= t.clearAt then
		t.clearAt, t.seen = clearAt, now
		if clearAt > now then
			play(t, FX.Sounds.Roar, 0.5, clearAt - now + 1)
		end
	end
	if t.spray and t.spray.Enabled ~= blowing then
		t.spray.Enabled = blowing
		if blowing then
			play(t, FX.Sounds.Spray, 0.7, AIR_SECONDS)
		end
	end
	local want = if step == 4 then 1 else 0
	t.pull += (want - t.pull) * (1 - math.exp(-dt * 9))
	if t.wash then
		t.wash.part:PivotTo(t.wash.base * CFrame.Angles(-LEVER * t.pull, 0, 0))
	end
	if t.air then
		local a = if blowing and type(airAt) == 'number' then math.clamp((AIR_SECONDS - (now - airAt)) * 2, 0, 1) else 0
		t.air.part:PivotTo(t.air.base * CFrame.Angles(-LEVER * a, 0, 0))
	end
	local clear = View.Clearness(step, clearAt, t.seen, now)
	local rise = if type(turned) == 'number' then math.clamp((now - turned) / RISE_SECONDS, 0, 1) else 0
	if t.needle then
		local shake = if blowing and not calm then math.sin(now * 31) * 0.04 else 0
		local load = if blowing then 0.8 elseif step == 4 then 0.55 else 0.12
		t.needle.part:PivotTo(t.needle.base * CFrame.Angles(0, 0, NEEDLE * (load - 0.5) + shake))
	end
	if t.float then
		t.float.part:PivotTo(t.float.base * CFrame.new(0, -FLOAT_TRAVEL * (if step == 4 then clear else 0), 0))
	end
	if t.water then
		t.water.Color = BROWN:Lerp(CLEAR, clear)
	end
	local b = t.black
	if b then
		b.part.LocalTransparencyModifier = if rise > 0 then 0 else 1
		if rise > 0 then
			-- a cylinder's length runs along X: grow it from the foot of the glass, its head bends to the nearest torch
			local length = math.max(b.size.X * rise, 0.02)
			b.part.Size = Vector3.new(length, b.size.Y, b.size.Z)
			local foot = b.base.Position - Vector3.new(0, b.size.X / 2, 0)
			local lit, from = WorkProps.Torch()
			local flat = (from - foot) * Vector3.new(1, 0, 1)
			local lean = if lit and flat.Magnitude > 0.1 then flat.Unit * 0.05 else Vector3.zero
			local up = (Vector3.yAxis + lean).Unit
			b.part.CFrame = CFrame.lookAlong(foot + up * length / 2, up) * CFrame.Angles(0, math.pi / 2, 0)
		end
	end
end

function View.Step(self: View, dt: number, power: number, calm: boolean)
	local floor, now = self._floor, workspace:GetServerTimeNow()
	local stage = tostring(floor:GetAttribute('Stage'))
	for _, l in self._lamps do
		local on = View.Lamps(floor:GetAttribute('Wash' .. l.filter), l.filter, stage, power > 0.5, now, calm) :: any
		local color = (LAMPS :: any)[l.kind] :: Color3
		local want = if on[l.kind] then color else Color3.new(color.R * UNLIT, color.G * UNLIT, color.B * UNLIT)
		if l.part.Color ~= want then
			l.part.Color = want
			l.part.Material = if on[l.kind] then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
	for _, t in self._tables do
		self:_Table(t, now, dt, calm)
	end
end

function View.Destroy(self: View)
	for _, t in self._tables do
		if t.sound then
			t.sound:Destroy()
		end
	end
	table.clear(self._tables)
	table.clear(self._lamps)
end

return View
