--!strict
-- F4Hands (R64, tasks/R56_floor4_action_plan.md items A7, A8, A13 and C1 to C3, C6): what the server's machine rules
-- (Floors.F4Machines, Level4Floor) look and sound like on this screen. Presentation only: it reads attributes and moves
-- local copies of things. ControlRoomController makes one and calls Step every frame while Floor 4 is up.
--   * the work light over the restart button, once the blackout has settled (A7)
--   * the marks on the breaker plates (A8)
--   * Marty's whisper, the first time you put a hand on a machine (A13; a job with a window whispers from there)
--   * dial knobs and gauge marks, the radio's strip, stops and answer, the wire in somebody's hand (C1 to C3)
--   * a slip: the lights of that room drop out for a moment (C6)
local Debris = game:GetService('Debris')
local Players = game:GetService('Players')
local Config = require(script.Parent.Parent.Config.Level4) :: any
local Index = require(script.Parent.F4Index)
local Rooms = require(script.Parent.F4Rooms)
local Marks = require(script.Parent.F4Marks)
local WireCables = require(script.Parent.WireCables) :: any

local M = {}
M.SLIP_SECONDS = 1.2
M.HAND_REACH = 1.5 -- studs ahead of the camera that a wire in your hand hangs
M.STOP_SECONDS = 1.5
M.HEAR = 30
local STATIC = 'rbxassetid://9117060042'
local VOICE = 'rbxassetid://9120457641'
local BUZZER = 'rbxassetid://9119592127'
local ARC = 'rbxassetid://9116275998'
-- what each stop of the radio plays over the static: {sound, how often}
local STOPS: { { any } } = {
	{ 'rbxassetid://9112889082', 1 }, -- a hum
	{ 'rbxassetid://9114212934', 4 }, -- clicks
	{ ARC, 1 },
	{ 'rbxassetid://9116765714', 2 }, -- knocks
	{ 'rbxassetid://9113586909', 1 }, -- a breath
}

type Turn = { part: BasePart, home: CFrame, shown: number, drawn: number? }
type Dim = { light: Light, base: number, last: number }
local Hands = {}
Hands.__index = Hands

function M.new(player: Player): any
	return setmetatable({ _player = player, _whispered = {} }, Hands)
end
-- a new floor, or none: forget everything about the last one
function Hands:_Reset(floor: Instance?)
	self:_LightsBack()
	for _, strand in self._wires or {} do
		strand.Destroy()
	end
	if self._folder then
		self._folder:Destroy()
	end
	self._floor = floor
	self._index = nil
	self._folder = nil
	self._wires = {}
	self._turns = {}
	self._ends = {}
	self._strip = nil
	self._plates = {}
	if floor then
		self._index = Index.Of(floor)
		-- what already happened before this screen saw the floor is not played again
		self._slipAt = floor:GetAttribute('SlipAt')
		self._stop = floor:GetAttribute('RadioStop')
		self._foundAt = floor:GetAttribute('RadioFoundAt')
	else
		Index.Drop()
	end
end
function Hands:_Play(id: string, part: BasePart?, volume: number, speed: number?, seconds: number?): Sound?
	if not part then
		return nil
	end
	local sound = Instance.new('Sound')
	sound.Name = 'F4Hands'
	sound.SoundId = id
	sound.Volume = volume
	sound.PlaybackSpeed = speed or 1
	sound.RollOffMinDistance = 5
	sound.RollOffMaxDistance = M.HEAR
	sound.Parent = part
	sound:Play()
	Debris:AddItem(sound, seconds or 6)
	return sound
end

------------------------------------------------------------------ small things on every screen
function Hands:_RestartLamp(floor: Instance, now: number)
	local source = self._index:Find('RebootLampSource')
	local light = source and source:FindFirstChildWhichIsA('Light')
	if not light then
		return
	end
	local dark = floor:GetAttribute('BlackoutAt')
	local want = type(dark) == 'number'
		and now >= dark + Config.RebootLampDelay
		and floor:GetAttribute('RebootStartedAt') == nil
		and floor:GetAttribute('PowerBackAt') == nil
	if light.Enabled ~= want then
		light.Enabled = want
	end
end
function Hands:_Plates()
	for i = 1, 5 do
		local plate = self._index:Find('BreakerPlate' .. i)
		if plate and self._plates[i] ~= plate then
			local gui = plate:FindFirstChildWhichIsA('SurfaceGui')
			if gui then
				self._plates[i] = plate
				Marks.Plate(gui, i)
			end
		end
	end
end
-- his whisper at a machine, once per job. Jobs that still have a window whisper when it opens (ControlRoomController), so
-- no job asks twice. Never at the breakers (Ryan, Nov 29)
function Hands:_Whisper(floor: Instance)
	local id = self._player:GetAttribute('EHL4Working')
	if type(id) ~= 'string' or floor:GetAttribute('Machine' .. id) ~= true or self._whispered[id] == floor then
		return
	end
	self._whispered[id] = floor
	task.spawn(function()
		(require(script.Parent.MartyWhisper) :: any).Task('L4:' .. id, function()
			return self._floor == floor and self._player:GetAttribute('EHL4Working') == id
		end)
	end)
end

------------------------------------------------------------------ C1 and C2: knobs
-- a knob turns about its own axis (attribute SpinAxis, Y unless it says otherwise) to <degrees>
function Hands:_Turn(name: string, degrees: number, dt: number)
	local turn: Turn? = self._turns[name]
	if not turn or not turn.part.Parent then
		local part = self._index:Find(name)
		if not part or not part:IsA('BasePart') then
			return
		end
		turn = { part = part, home = part.CFrame, shown = degrees } -- (first seen: straight to where it stands)
		self._turns[name] = turn
	end
	local t = turn :: Turn
	if t.drawn == degrees then
		return
	end
	-- always the short way round, so the wrap from the last notch to the first keeps turning
	local gap = (degrees - t.shown + 180) % 360 - 180
	t.shown = if math.abs(gap) < 0.05 then degrees else t.shown + gap * (1 - math.exp(-dt * 14))
	t.drawn = t.shown
	local a = -math.rad(t.shown)
	local axis = t.part:GetAttribute('SpinAxis')
	t.part.CFrame = t.home
		* (
			if axis == 'X'
				then CFrame.Angles(a, 0, 0)
				elseif axis == 'Z' then CFrame.Angles(0, 0, a)
				else CFrame.Angles(0, a, 0)
		)
end
local function numbers(list: any): { number }
	local out = {}
	for n in string.gmatch(if type(list) == 'string' then list else '', '%d+') do
		table.insert(out, tonumber(n) :: number)
	end
	return out
end
M.Numbers = numbers
-- what a needle turns to for a value. The desk's needles look out of the gauge at the player, so their own left is the
-- player's right: the angle is flipped for them, and a rising value always turns clockwise for whoever reads it
function Hands:NeedleAngle(pivot: CFrame, value: number): number
	local desk = self._index and self._index:Find('DialDesk')
	local front = if desk then -desk.CFrame.LookVector else -pivot.LookVector -- (the gauges are read from the desk's +Z side)
	return (-120 + value * 2.4) * (if pivot.LookVector:Dot(front) > 0 then -1 else 1)
end
function Hands:_Dials(floor: Instance, dt: number)
	local values = numbers(floor:GetAttribute('DialNow'))
	local targets = numbers(floor:GetAttribute('DialTargets'))
	for k = 1, 3 do
		if values[k] then
			self:_Turn(
				'DialKnob' .. k,
				((table.find(Config.DialNotches, values[k]) or 1) - 1) * 360 / #Config.DialNotches,
				dt
			)
		end
		-- the green pointer on the white face, where this needle has to end: its wide end just past the needle's tip
		local mark, needle = self._index:Find('DialMark' .. k), self._index:Find('DialNeedle' .. k)
		local pivot = needle and needle:GetAttribute('PivotFrame')
		if mark and targets[k] and typeof(pivot) == 'CFrame' and mark:GetAttribute('Placed') ~= targets[k] then
			mark.CFrame = pivot
				* CFrame.Angles(0, 0, -math.rad(self:NeedleAngle(pivot, targets[k])))
				* CFrame.new(0, needle.Size.Y + 0.04 - mark.Size.Y / 2, 0)
			mark:SetAttribute('Placed', targets[k])
		end
	end
end

------------------------------------------------------------------ C2: the radio
local FROM, TO = 88, 108
local function along(frequency: number): number
	return 0.08 + 0.84 * (frequency - FROM) / (TO - FROM)
end
function Hands:_Strip(): Frame?
	local dial = self._index:Find('RadioDial')
	local gui = dial and dial:FindFirstChildWhichIsA('SurfaceGui')
	if not gui then
		return nil
	end
	local band = gui:FindFirstChild('Band', true)
	if band and band:IsA('TextLabel') then
		band.Visible = false
	end
	local strip = Instance.new('Frame')
	strip.Name = 'Strip'
	strip.BackgroundTransparency = 1
	strip.Size = UDim2.fromScale(1, 1)
	strip.ZIndex = 2
	for n = FROM, TO, 4 do
		local label = Instance.new('TextLabel')
		label.BackgroundTransparency = 1
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(along(n), 0.5)
		label.Size = UDim2.fromScale(0.155, 0.6)
		label.Font = Enum.Font.ArimoBold
		label.TextScaled = true
		label.TextColor3 = if band and band:IsA('TextLabel') then band.TextColor3 else Color3.fromRGB(40, 34, 24)
		label.Text = tostring(n)
		label.ZIndex = 2
		label.Parent = strip
	end
	local needle = Instance.new('Frame')
	needle.Name = 'Needle'
	needle.AnchorPoint = Vector2.new(0.5, 0.5)
	needle.Size = UDim2.new(0, 3, 0.92, 0)
	needle.BackgroundColor3 = Color3.fromRGB(196, 32, 24)
	needle.BorderSizePixel = 0
	needle.ZIndex = 3
	needle.Parent = strip
	strip.Parent = gui
	return needle
end
function Hands:_Hush(set: BasePart)
	-- after his line everything in the set stops dead for a moment
	for _, sound in set.Parent and set.Parent:GetDescendants() or {} do
		if sound:IsA('Sound') and sound.Playing and sound.Volume > 0 then
			if sound.Name == 'F4Hands' then
				sound:Destroy()
			else
				local volume = sound.Volume
				sound.Volume = 0
				task.delay(1.5, function()
					if sound.Parent then
						sound.Volume = volume
					end
				end)
			end
		end
	end
end
function Hands:_Radio(floor: Instance, dt: number, now: number)
	local stop = floor:GetAttribute('RadioStop')
	local frequency = type(stop) == 'number' and Config.RadioFrequencies[stop]
	if not frequency then
		return
	end
	local set = self._index:Find('RadioSet')
	self:_Turn('RadioKnob', (stop - 1) * 360 / #Config.RadioFrequencies, dt)
	local needle: Frame? = self._strip
	if not needle or not needle.Parent then
		needle = self:_Strip()
		self._strip = needle
		self._at = along(frequency)
	end
	if needle then
		self._at += (along(frequency) - self._at) * (1 - math.exp(-dt * 12))
		needle.Position = UDim2.fromScale(self._at, 0.5)
	end
	if stop ~= self._stop then
		self._stop = stop
		self:_Play(STATIC, set, 0.35, 1, M.STOP_SECONDS)
		local extra = STOPS[stop]
		for n = 1, extra and extra[2] or 0 do
			task.delay((n - 1) * M.STOP_SECONDS / extra[2], function()
				if self._stop == stop and self._floor == floor then
					self:_Play(extra[1], set, 0.35, 1, M.STOP_SECONDS / extra[2])
				end
			end)
		end
	end
	local found = floor:GetAttribute('RadioFoundAt')
	if found ~= self._foundAt then
		self._foundAt = found
		if type(found) == 'number' and now - found < 2 then
			local seconds = (require(script.Parent.MartyTalk) :: any).Duration('R4')
			self:_Play(STATIC, set, 0.2, 1, seconds)
			self:_Play(VOICE, set, 0.32, 0.78, seconds)
			task.delay(seconds, function()
				if self._floor == floor and set then
					self:_Hush(set)
				end
			end)
		end
	end
end

------------------------------------------------------------------ C3: the wire in a hand
function Hands:_Wires(floor: Instance, dt: number)
	local terminals = nil
	for _, player in Players:GetPlayers() do
		local lead = player:GetAttribute('EHL4Wire')
		local strand = self._wires[player]
		if type(lead) ~= 'number' or not WireCables.COLOURS[lead] then
			if strand then
				strand.Destroy()
				self._wires[player], self._ends[player] = nil, nil
			end
			continue
		end
		terminals = terminals or WireCables.Terminals(floor)
		if not terminals then
			return
		end
		if strand and strand.lead ~= lead then
			strand.Destroy()
			strand, self._ends[player] = nil, nil
		end
		if not self._folder then
			local folder = Instance.new('Folder')
			folder.Name = 'F4HeldWires'
			folder.Parent = floor
			self._folder = folder
		end
		local from = terminals.leads[lead].Position + terminals.right * WireCables.INSET
		-- where the hand is: ahead of your own eyes, or ahead of a crew mate's chest
		local camera, character = workspace.CurrentCamera, player.Character
		local root = character and character:FindFirstChild('HumanoidRootPart')
		local hand = if player == self._player and camera
			then camera.CFrame.Position + camera.CFrame.LookVector * M.HAND_REACH
			elseif root and root:IsA('BasePart') then root.Position
				+ root.CFrame.LookVector * M.HAND_REACH
				+ Vector3.new(0, 0.6, 0)
			else from
		-- never past the sides of the box, never behind its back plate
		local to = hand - from
		local width = (terminals.posts[lead].Position - from):Dot(terminals.right)
		local x = math.clamp(to:Dot(terminals.right), 0, width)
		local y = math.clamp(to.Y, -3, 3)
		local z = math.clamp(to:Dot(terminals.out), 0.1, 6)
		local goal = from + terminals.right * x + Vector3.new(0, y, 0) + terminals.out * z
		local at = self._ends[player] or goal
		at = at:Lerp(goal, 1 - math.exp(-dt * 16))
		self._ends[player] = at
		if not strand then
			strand = WireCables.Strand(self._folder, WireCables.COLOURS[lead])
			strand.lead = lead
			strand.Show()
			self._wires[player] = strand
		end
		local sag = Vector3.new(0, -math.min(0.8, 0.25 + (at - from).Magnitude * 0.12), 0)
		strand.Set(from, from + terminals.right * 0.5 + sag * 0.5, at + sag, at)
	end
	for player, strand in table.clone(self._wires) do
		if player.Parent ~= Players then
			strand.Destroy()
			self._wires[player], self._ends[player] = nil, nil
		end
	end
end

------------------------------------------------------------------ C6: a slip
-- (a scare may dim the same light: whoever wrote last owns it, as in MartyF4Scares)
local function dimTo(dim: Dim, level: number)
	if dim.light.Parent and math.abs(dim.light.Brightness - dim.last) < 1e-3 then
		dim.light.Brightness = dim.base * level
		dim.last = dim.light.Brightness
	end
end
function Hands:_LightsBack()
	for _, dim: Dim in self._dims or {} do
		dimTo(dim, 1)
	end
	self._dims = nil
end
function Hands:_Slip(floor: Instance, now: number)
	local at = floor:GetAttribute('SlipAt')
	if at ~= self._slipAt then
		self._slipAt = at
		if type(at) == 'number' and now - at < 2 then
			local ref = floor:GetAttribute('SlipRef')
			local part = type(ref) == 'string' and self._index:Find(ref) or nil
			if ref == 'DialDesk' then
				self:_Play(BUZZER, part, 0.6, 0.8)
			elseif type(ref) == 'string' and string.sub(ref, 1, 8) == 'WirePost' then
				self:_Play(ARC, part, 0.5)
				self:_Spark(part)
			end -- (a breaker has its own bang and sparks: ControlRoomController)
			self:_LightsBack()
			if floor:GetAttribute('BlackoutAt') == nil then
				local dims: { Dim } = {}
				local room = floor:GetAttribute('SlipRoom')
				for light in self._index.Lights do
					local holder = light.Parent
					local place = if holder and holder:IsA('Attachment')
						then holder.WorldPosition
						elseif holder and holder:IsA('BasePart') then holder.Position
						else nil
					if light.Enabled and place and room and Rooms.RoomAt(floor, place) == room then
						table.insert(dims, { light = light, base = light.Brightness, last = light.Brightness })
					end
				end
				self._dims, self._dimAt = dims, os.clock()
			end
		end
	end
	if not self._dims then
		return
	end
	local t = os.clock() - self._dimAt
	-- (the blackout owns every light from its first moment)
	if t >= M.SLIP_SECONDS or floor:GetAttribute('BlackoutAt') ~= nil then
		self:_LightsBack()
		return
	end
	-- one dip: down in .1 s, dark, back up over the last .35 s. Never a flicker
	local up = math.clamp((t - (M.SLIP_SECONDS - 0.35)) / 0.35, 0, 1)
	local level = math.max(1 - math.clamp(t / 0.1, 0, 1), up * up * (3 - 2 * up))
	for _, dim: Dim in self._dims do
		dimTo(dim, level)
	end
end
function Hands:_Spark(part: BasePart?)
	if not part then
		return
	end
	local at = Instance.new('Attachment')
	local sparks = Instance.new('ParticleEmitter')
	sparks.Texture = 'rbxasset://textures/particles/sparkles_main.dds'
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 220, 140))
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new(0.2, 0)
	sparks.Speed = NumberRange.new(4, 9)
	sparks.SpreadAngle = Vector2.new(60, 60)
	sparks.Lifetime = NumberRange.new(0.2, 0.45)
	sparks.Acceleration = Vector3.new(0, -30, 0)
	sparks.Rate = 0
	sparks.Parent = at
	at.Parent = part
	sparks:Emit(24)
	Debris:AddItem(at, 2)
end

------------------------------------------------------------------ every frame
function Hands:Step(floor: Instance?, dt: number)
	if floor ~= self._floor then
		self:_Reset(floor)
	end
	if not floor then
		return
	end
	local now = workspace:GetServerTimeNow()
	self:_RestartLamp(floor, now)
	self:_Plates()
	self:_Whisper(floor)
	self:_Slip(floor, now)
	if floor:GetAttribute('MachineDials') == true then
		self:_Dials(floor, dt)
	end
	if floor:GetAttribute('MachineRadio') == true then
		self:_Radio(floor, dt, now)
	end
	if floor:GetAttribute('MachineWires') == true then
		self:_Wires(floor, dt)
	end
end
function Hands:Destroy()
	self:_Reset(nil)
end

return M
