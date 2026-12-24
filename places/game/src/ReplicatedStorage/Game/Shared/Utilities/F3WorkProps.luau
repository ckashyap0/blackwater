--!strict
-- (R60 batch 3) THE WORK PROPS OF FLOOR 3 ON THIS SCREEN. Client only, presentation only: the server owns every job.
-- FiltrationController calls new when a floor arrives, Step every frame and Destroy when the floor goes.
--   taps      TapLever<i> turns and TapStream<i> shows while anyone holds the tap's prompt
--   bottles   what this player carries (EHL3Samples: 1 raw, 2 filtered, 3 both), low on the right of the view
--   lab       UnitTubes, UnitBlack, UnitMilk, UnitPen, UnitChart follow SamplesInUnit, AnalyseProgress and AnalysedAt
--   filters   BedPointer<i> slides from OPEN to SHUT with the wheel's EHWorkProgress
--   breakers  the lamps on the four cabinets: dark in the blackout, then green one by one as each breaker is reset
-- Every part is optional: a template without the new models still loads.
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local Shared = script.Parent.Parent
local Refs = require(Shared.Utilities.FloorRefs)

local Props = {}
Props.__index = Props

local TAP_TURN = math.rad(90)
local POINTER_TRAVEL = 0.6 -- studs between OPEN and SHUT on the scale
local PEN_TRAVEL = 0.28 -- half the paper the pen covers
local BLACK_LEAN = math.rad(9) -- how far the black in the raw sample leans to a lit torch
local LEAN_RANGE = 24
local DARK = Color3.new(0.04, 0.035, 0.03)
local HOLD_AT = { Vector3.new(0.98, -0.98, -1.5), Vector3.new(0.72, -1, -1.46) } -- the foot of the bottle from the eye: raw, filtered
local HOLD_SCALE = 0.5 -- a third of the screen was bottle at full size
local BOTTLES = { 'Raw', 'Clear' }

-- base is the part's pivot, not its middle: a lever turns about its stem
type Mover = { part: BasePart, base: CFrame, shown: number }
type Tap = { lever: Mover?, stream: BasePart?, id: string }
type Pointer = { mover: Mover, target: Instance }
type Lamp = { part: BasePart, base: Color3, breaker: number, green: boolean }
type Fields = {
	_floor: Instance,
	_taps: { Tap },
	_pointers: { Pointer },
	_lamps: { Lamp },
	_lampKey: string,
	_tubes: Instance?,
	_milk: BasePart?,
	_black: Mover?,
	_pen: Mover?,
	_dots: { GuiObject },
	_strip: GuiObject?,
	_held: { [number]: Model },
	_heldBlack: { part: BasePart, base: CFrame }?,
	_lean: number,
}
export type View = typeof(setmetatable({} :: Fields, Props))

local function partOf(found: any): BasePart?
	if typeof(found) ~= 'Instance' then
		return nil
	elseif found:IsA('BasePart') then
		return found
	elseif found:IsA('Model') then
		return found.PrimaryPart or found:FindFirstChildWhichIsA('BasePart')
	end
	return nil
end

local function mover(floor: Instance, ref: string): Mover?
	local part = partOf(Refs.Find(floor, ref))
	return if part then { part = part, base = part:GetPivot(), shown = 0 } else nil
end

local function ease(m: Mover, want: number, dt: number, rate: number): number
	m.shown += (want - m.shown) * (1 - math.exp(-dt * rate))
	if math.abs(want - m.shown) < 1e-3 then
		m.shown = want
	end
	return m.shown
end

local function show(found: Instance?, on: boolean)
	if not found then
		return
	end
	local hidden = if on then 0 else 1
	if found:IsA('BasePart') then
		found.LocalTransparencyModifier = hidden
	end
	for _, d in found:GetDescendants() do
		if d:IsA('BasePart') then
			d.LocalTransparencyModifier = hidden
		end
	end
end

function Props.new(floor: Instance): View
	local taps: { Tap }, pointers: { Pointer }, lamps: { Lamp } = {}, {}, {}
	for i = 1, 2 do
		local stream = partOf(Refs.Find(floor, 'TapStream' .. i))
		table.insert(taps, { lever = mover(floor, 'TapLever' .. i), stream = stream, id = 'BW3Tap' .. i })
	end
	for i = 1, 6 do
		local m = mover(floor, 'BedPointer' .. i)
		local target = Refs.Find(floor, if i == 4 then 'F4Wheel' else 'BedStand' .. i)
		if m and target then
			table.insert(pointers, { mover = m, target = target })
		end
	end
	local breakers: { BasePart } = {}
	for i = 1, 4 do
		local b = partOf(Refs.Find(floor, 'Breaker' .. i))
		if b then
			breakers[i] = b
		end
	end
	-- only the four cabinets with a breaker (group NorthStrip): the other F3MCC cabinets on the floor stay as they are
	for _, d in floor:GetDescendants() do
		local cabinet = d.Parent
		if
			d:IsA('BasePart')
			and d.Material == Enum.Material.Neon
			and cabinet
			and cabinet.Name == 'F3MCC'
			and cabinet.Parent
			and cabinet.Parent.Name == 'NorthStrip'
		then
			local best, far = 0, 9
			for i, b in breakers do
				local flat = math.abs(b.Position.X - d.Position.X)
				if flat < far then
					best, far = i, flat
				end
			end
			if best > 0 then
				table.insert(lamps, { part = d, base = d.Color, breaker = best, green = d.Color.G > d.Color.R })
			end
		end
	end
	local dots: { GuiObject } = {}
	local chart = partOf(Refs.Find(floor, 'UnitChart'))
	local gui = chart and chart:FindFirstChild('Chart')
	local trace = gui and gui:FindFirstChild('Trace')
	if trace then
		for _, dot in trace:GetChildren() do
			if dot:IsA('GuiObject') and tonumber(dot.Name) then
				table.insert(dots, dot)
			end
		end
		table.sort(dots, function(a, b)
			return (tonumber(a.Name) or 0) < (tonumber(b.Name) or 0)
		end)
	end
	local strip = gui and gui:FindFirstChild('Strip')
	return setmetatable({
		_floor = floor,
		_taps = taps,
		_pointers = pointers,
		_lamps = lamps,
		_lampKey = '',
		_tubes = Refs.Find(floor, 'UnitTubes'),
		_milk = partOf(Refs.Find(floor, 'UnitMilk')),
		_black = mover(floor, 'UnitBlack'),
		_pen = mover(floor, 'UnitPen'),
		_dots = dots,
		_strip = if strip and strip:IsA('GuiObject') then strip else nil,
		_held = {},
		_heldBlack = nil,
		_lean = 0,
	}, Props)
end

-- the lamp colour of one cabinet: its red and amber mean a dead breaker, its green a live one
function Props.LampColour(lamp: { base: Color3, green: boolean }, reset: boolean, power: number): Color3
	if reset then
		return if lamp.green then lamp.base else DARK
	end
	return DARK:Lerp(lamp.base, power)
end

local function torch(): (boolean, Vector3)
	-- the nearest lit torch decides; the caller compares distances
	local best, at, eye = math.huge, Vector3.zero, workspace.CurrentCamera.CFrame.Position
	for _, p in Players:GetPlayers() do
		local root = p.Character and p.Character:FindFirstChild('HumanoidRootPart')
		if root and root:IsA('BasePart') and p:GetAttribute('EHFlashlightOn') == true then
			local d = (root.Position - eye).Magnitude
			if d < best then
				best, at = d, root.Position
			end
		end
	end
	return best < math.huge, at
end

Props.Torch = torch -- (R60 C3) F3WashView: the black in the glass leans to it

function Props._Taps(self: View, dt: number)
	for _, tap in self._taps do
		local open = false
		for _, p in Players:GetPlayers() do
			if
				p:GetAttribute('EHActiveInteraction') == tap.id
				and p:GetAttribute('EHInteractionState') == 'Holding'
			then
				open = true
			end
		end
		local lever = tap.lever
		if lever then
			local turn = ease(lever, if open then 1 else 0, dt, 9)
			lever.part:PivotTo(lever.base * CFrame.Angles(0, TAP_TURN * turn, 0))
		end
		if tap.stream then
			tap.stream.LocalTransparencyModifier = if open then 0 else 1
		end
	end
end

function Props._Hand(self: View, player: Player, camera: Camera, lit: boolean, dt: number, calm: boolean)
	local bits = player:GetAttribute('EHL3Samples')
	local carried = if type(bits) == 'number' then bits else 0
	-- the view is taken over: a camera cut, a window or a downed player
	if
		player:GetAttribute('EHCinematic')
		or player:GetAttribute('EHL3Task')
		or player:GetAttribute('EHLifeState') ~= 'Alive'
	then
		carried = 0
	end
	local template = Shared.Parent.Assets:FindFirstChild('F3SampleBottle')
	self._lean += ((if lit then 1 else 0) - self._lean) * (1 - math.exp(-dt * 2.5))
	for i, name in BOTTLES do
		local model = self._held[i]
		local want = bit32.btest(carried, i)
		if want and not model and template then
			local source = template:FindFirstChild(name)
			if source and source:IsA('Model') then
				model = source:Clone()
				model:ScaleTo(HOLD_SCALE)
				for _, d in model:GetDescendants() do
					if d:IsA('BasePart') then
						d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow =
							true, false, false, false, false
					end
				end
				model.Parent = camera
				self._held[i] = model
				if i == 1 then
					local black = model:FindFirstChild('Black')
					self._heldBlack = if black and black:IsA('BasePart')
						then { part = black, base = model:GetPivot():ToObjectSpace(black:GetPivot()) }
						else nil
				end
			end
		elseif not want and model then
			model:Destroy()
			self._held[i] = nil
			if i == 1 then
				self._heldBlack = nil
			end
			continue
		end
		if model then
			local sway = if calm then 0 else math.sin(os.clock() * 1.4 + i) * 0.012
			local at = HOLD_AT[if carried == 3 then i else 1]
			model:PivotTo(camera.CFrame * CFrame.new(at + Vector3.new(0, sway, 0)) * CFrame.Angles(0, 0, math.rad(-5)))
			local black = self._heldBlack
			if i == 1 and black then
				-- the torch sits on the left of the view, so the black climbs that side of the glass
				black.part:PivotTo(model:GetPivot() * black.base * CFrame.Angles(0, 0, BLACK_LEAN * self._lean))
			end
		end
	end
end

function Props._Lab(self: View, lit: boolean, from: Vector3, dt: number)
	local floor = self._floor
	local inUnit = floor:GetAttribute('SamplesInUnit') == true
	show(self._tubes, inUnit)
	local progress = floor:GetAttribute('AnalyseProgress')
	local p = if type(progress) == 'number' then progress / 100 else 0
	local done = floor:GetAttribute('AnalysedAt') ~= nil
	local running = p > 0 and not done
	local black = self._black
	if black then
		black.part.LocalTransparencyModifier = if inUnit then 0 else 1
		local side = black.base:PointToObjectSpace(from)
		local want = if lit and side.Magnitude < LEAN_RANGE then math.sign(side.X) else 0
		black.part:PivotTo(black.base * CFrame.Angles(0, 0, -BLACK_LEAN * ease(black, want, dt, 1.6)))
	end
	if self._milk then
		self._milk.Color = if running or (inUnit and done)
			then Color3.fromRGB(214, 205, 178)
			else Color3.fromRGB(92, 90, 82)
	end
	if self._pen then
		local want = if running then math.sin(p * 31) * 0.7 + math.sin(p * 73) * 0.3 else 0
		self._pen.part:PivotTo(self._pen.base * CFrame.new(ease(self._pen, want, dt, 10) * PEN_TRAVEL, 0, 0))
	end
	local count = #self._dots
	for i, dot in self._dots do
		dot.Visible = p * count >= i
	end
	if self._strip then
		self._strip.Visible = done
	end
end

function Props.Step(self: View, player: Player, dt: number, power: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local anyLit, from = torch()
	self:_Taps(dt)
	self:_Hand(
		player,
		camera,
		player:GetAttribute('EHFlashlightOn') == true,
		dt,
		player:GetAttribute('EHReduceMotion') == true
	)
	self:_Lab(anyLit, from, dt)
	for _, p in self._pointers do
		local work = p.target:GetAttribute('EHWorkProgress')
		local down = ease(p.mover, if type(work) == 'number' then math.clamp(work, 0, 1) else 0, dt, 8)
		p.mover.part:PivotTo(p.mover.base * CFrame.new(0, -POINTER_TRAVEL * down, 0))
	end
	local reset, key = {}, tostring(math.floor(power * 50))
	for i = 1, 4 do
		reset[i] = self._floor:GetAttribute('Breaker' .. i .. 'At') ~= nil
		key ..= if reset[i] then '1' else '0'
	end
	if key ~= self._lampKey then
		self._lampKey = key
		for _, l in self._lamps do
			l.part.Color = Props.LampColour(l, reset[l.breaker], power)
		end
	end
end

function Props.Destroy(self: View)
	for _, model in self._held do
		model:Destroy()
	end
	table.clear(self._held)
	self._heldBlack = nil
end

assert(RunService:IsClient() or RunService:IsStudio(), 'F3WorkProps draws on the client')
return table.freeze(Props)
