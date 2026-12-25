--!strict
-- (R61) The light of ONE room, Floor 3's filter bed hall. ON for everybody (Chinmay, 24 December 2026).
-- To turn it off: set the workspace attribute BWHallLook = false (in the place, or during a playtest).
-- FiltrationController owns Floor 3's fog, grade, specular and hall lamps, so it calls this; nothing else does. The look
-- blends in over the hall's edge and back out as you leave, and gives way to a blackout (hall power), the fan room fumes
-- and camera cuts. (Dec 25, Ryan: 'very realistic, the light should not overdo it, even scarier') old lamps of different
-- ages, softer pools, a little bounce off the floor under each good lamp, and a grey haze so far things sink into murk
-- instead of plain black. Config.RuntimeLighting and the saved lamps are never changed: every value found is put back.
local Lighting = game:GetService('Lighting')
local MobilePerf = require(script.Parent.MobilePerf)

local SWITCH = 'BWHallLook'

-- the hall in authored coordinates, and how far outside it the look fades (studs)
local CENTRE, HALF, EDGE = Vector3.new(0, -273, -180), Vector3.new(117, 28, 102), 8
local LOOK = {
	Exposure = 0.3,
	Specular = 0.36,
	Ambient = Color3.fromRGB(52, 58, 68), -- cooler between the lamps, not darker: signs must stay readable
	Contrast = 0.1,
	Bloom = { Intensity = 0.2, Size = 32, Threshold = 1.5 },
	Fog = { Color = Color3.fromRGB(30, 36, 39), Start = 10, End = 230 }, -- depth: shapes stand out against the haze
	-- every lamp has its own age (from where it hangs, so it is the same on every screen): Weak of them glow at WeakGain
	Age = { Weak = 0.3, WeakGain = 0.45, Base = 1.15, Spread = 0.6, Warm = Color3.fromRGB(238, 208, 164), Cool = Color3.fromRGB(206, 218, 210) },
	Bounce = { Below = 31, Brightness = 0.32, Range = 34 }, -- light coming back off the floor (not on phones or the low tier)
	Motes = 2.2, -- times the authored dust rate (the device tier still scales it)
	Shafts = 1.35,
	-- the high bays hang 41 studs up and were set to reach 46, so almost no light got to the floor. Brightness is
	-- times the saved lamp; the middle one is the hall's main pool
	Main = { At = Vector3.new(0, -250.9, -167.5), Brightness = 1.7, Range = 66 },
	Bays = { Brightness = 1, Range = 62 },
	-- the bays over the entrance stairs and round the south tank sit lowest: both looked flooded with light
	Low = {
		{ X = 0, Z = -92, Brightness = 0.6 },
		{ X = 90, Z = -91, Brightness = 0.6 },
		{ X = -90, Z = -91, Brightness = 0.6 },
		{ X = -38, Z = -185, Brightness = 1.1 },
		{ X = -38, Z = -232, Brightness = 1.1 },
	},
	WorkColor = Color3.fromRGB(255, 226, 190),
	Cone = 84, -- degrees, only on bays that cast no shadow: the pipe rack blocks the others over the entrance
	Work = 0.9, -- the warm lamps on stands
}

type LampEntry = { l: Light, base: number, look: number? }
type EmitterEntry = { e: ParticleEmitter, rate: number, hall: boolean }
type BeamEntry = { b: Beam, base: number, look: number? }
type Lamp = {
	light: SpotLight,
	base: number,
	range: number,
	wide: number,
	cone: number,
	bay: boolean,
	color: Color3,
	tint: Color3,
	gain: number,
	entry: LampEntry?,
}
type Saved = {
	exposure: number,
	ambient: Color3,
	specular: number,
	contrast: number,
	bloom: { Intensity: number, Size: number, Threshold: number },
}
export type State = {
	offset: Vector3, -- the floor plays higher than it is authored
	k: number,
	shown: number,
	lamps: { Lamp },
	beams: { BeamEntry },
	motes: { EmitterEntry },
	thin: number,
	saved: Saved?,
	bounce: { { light: PointLight, base: number } },
	holder: Folder?,
}

local M = {}

local function smooth(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

-- 0..1, the age of the lamp hanging here
local function ageOf(at: Vector3): number
	return (math.sin(math.floor(at.X + 0.5) * 12.9898 + math.floor(at.Z + 0.5) * 78.233) * 43758.5453) % 1
end

local function outside(eye: Vector3): number
	local p = eye - CENTRE
	return Vector3.new(
		math.max(0, math.abs(p.X) - HALF.X),
		math.max(0, math.abs(p.Y) - HALF.Y),
		math.max(0, math.abs(p.Z) - HALF.Z)
	).Magnitude
end

-- offset: where the floor stands compared with its authored place
function M.new(
	floor: Instance,
	offset: Vector3,
	entries: { [Light]: LampEntry }, -- the lamps the controller drives, flickering ones too
	beams: { BeamEntry },
	emitters: { EmitterEntry }
): State
	local lamps: { Lamp } = {}
	local bounce: { { light: PointLight, base: number } } = {}
	local holder: Folder? = nil
	for _, light in floor:GetDescendants() do
		local parent = light.Parent
		if light:IsA('SpotLight') and parent and parent:IsA('BasePart') then
			local at = parent.Position - offset
			if outside(at) == 0 then
				local wide, gain: number? = light.Range, nil
				local tint: Color3? = nil
				if parent.Name == 'HBLight' and light.Range >= 42 and light.Angle > 30 then -- not the narrow beams
					local bay = if (at - LOOK.Main.At).Magnitude < 2 then LOOK.Main else LOOK.Bays
					local age = ageOf(at)
					local good = age >= LOOK.Age.Weak
					wide = math.max(light.Range, bay.Range)
					gain = bay.Brightness * (if good or bay == LOOK.Main then LOOK.Age.Base + age * LOOK.Age.Spread else LOOK.Age.WeakGain)
					local colour = LOOK.Age.Warm:Lerp(LOOK.Age.Cool, (age * 7) % 1)
					tint = colour
					if good then
						local folder = holder or Instance.new('Folder')
						folder.Name = 'HallBounce'
						holder = folder
						local spot = Instance.new('Part')
						spot.Name = 'Bounce'
						spot.Anchored, spot.CanCollide, spot.CanQuery, spot.CanTouch = true, false, false, false
						spot.Transparency, spot.Size = 1, Vector3.one
						spot.Position = parent.Position - Vector3.new(0, LOOK.Bounce.Below, 0)
						local fill = Instance.new('PointLight')
						fill.Range, fill.Brightness, fill.Color, fill.Shadows = LOOK.Bounce.Range, 0, colour, false
						fill.Parent = spot
						spot.Parent = folder
						table.insert(bounce, { light = fill, base = LOOK.Bounce.Brightness })
					end
					for _, low in LOOK.Low do
						if math.abs(at.X - low.X) < 2 and math.abs(at.Z - low.Z) < 2 then
							gain = math.min(gain or 1, low.Brightness)
						end
					end
				elseif parent.Name == 'LampLight' then
					gain = LOOK.Work
				end
				if gain then
					table.insert(lamps, {
						light = light,
						base = light.Brightness,
						range = light.Range,
						wide = wide,
						cone = light.Angle,
						bay = wide > light.Range,
						color = light.Color,
						tint = tint or LOOK.WorkColor,
						gain = gain,
						entry = entries[light],
					})
				end
			end
		end
	end
	local motes: { EmitterEntry } = {}
	for _, entry in emitters do
		if entry.hall then
			table.insert(motes, entry)
		end
	end
	if holder then
		holder.Parent = floor
	end
	return {
		offset = offset,
		k = 0,
		shown = 0,
		lamps = lamps,
		beams = beams,
		motes = motes,
		thin = 1,
		saved = nil,
		bounce = bounce,
		holder = holder,
	}
end

local function bloomEffect(): BloomEffect?
	local effect = Lighting:FindFirstChild('FixtureBloom')
	return if effect and effect:IsA('BloomEffect') then effect else nil
end

local function gradeEffect(): ColorCorrectionEffect?
	local effect = Lighting:FindFirstChild('BlackwaterGrade')
	return if effect and effect:IsA('ColorCorrectionEffect') then effect else nil
end

local function save(): Saved
	local bloom, grade = bloomEffect(), gradeEffect()
	return {
		exposure = Lighting.ExposureCompensation,
		ambient = Lighting.Ambient,
		specular = Lighting.EnvironmentSpecularScale,
		contrast = if grade then grade.Contrast else 0,
		bloom = {
			Intensity = if bloom then bloom.Intensity else 0,
			Size = if bloom then bloom.Size else 0,
			Threshold = if bloom then bloom.Threshold else 0,
		},
	}
end

-- screen settings at blend u (0 puts back exactly what was found)
local function screen(saved: Saved, u: number)
	Lighting.ExposureCompensation = math.lerp(saved.exposure, LOOK.Exposure, u)
	Lighting.Ambient = saved.ambient:Lerp(LOOK.Ambient, u)
	Lighting.EnvironmentSpecularScale = math.lerp(saved.specular, LOOK.Specular, u)
	local grade = gradeEffect()
	if grade then
		grade.Contrast = math.lerp(saved.contrast, LOOK.Contrast, u)
	end
	local bloom = bloomEffect()
	if bloom then -- Enabled stays with LightingTiersController
		bloom.Intensity = math.lerp(saved.bloom.Intensity, LOOK.Bloom.Intensity, u)
		bloom.Size = math.lerp(saved.bloom.Size, LOOK.Bloom.Size, u)
		bloom.Threshold = math.lerp(saved.bloom.Threshold, LOOK.Bloom.Threshold, u)
	end
end

-- lamps, dust and shafts in the room. Hall lamps keep their owner: only a multiplier is left for it.
local function room(state: State, u: number, moteScale: number)
	local weak = MobilePerf.ParticleScale() < 1 -- phones and the low tier: no wider lamps
	for _, lamp in state.lamps do
		local gain = math.lerp(1, lamp.gain, u)
		if lamp.entry then
			lamp.entry.look = gain
		else
			lamp.light.Brightness = lamp.base * gain
		end
		lamp.light.Range = if weak then lamp.range else math.lerp(lamp.range, lamp.wide, u)
		lamp.light.Color = lamp.color:Lerp(lamp.tint, u)
		if lamp.bay then
			local open = not weak and not lamp.light.Shadows
			lamp.light.Angle = if open then math.lerp(lamp.cone, math.max(lamp.cone, LOOK.Cone), u) else lamp.cone
		end
	end
	for _, fill in state.bounce do
		fill.light.Brightness = if weak then 0 else fill.base * u
		fill.light.Enabled = not weak and u > 0.01
	end
	for _, beam in state.beams do
		beam.look = math.lerp(1, LOOK.Shafts, u)
	end
	for _, mote in state.motes do
		MobilePerf.SetRate(mote.e, mote.rate * moteScale * math.lerp(1, LOOK.Motes, u))
	end
end

-- Every frame, after the floor's own fog. power: hall power 0..1; fumes: fan room haze 0..1; thin: 1 until the fan has
-- run; hallThin: what the owner leaves of the hall dust afterwards.
function M.Step(
	state: State,
	player: Player,
	eye: Vector3,
	dt: number,
	power: number,
	fumes: number,
	thin: number,
	hallThin: number
)
	local on = workspace:GetAttribute(SWITCH) ~= false
	if not on and state.k == 0 then
		return
	end
	if player:GetAttribute('EHCinematic') then
		return -- a cut may borrow Lighting and put it back: leave it alone until the cut ends
	end
	local want = if on then smooth(1 - outside(eye - state.offset) / EDGE) else 0
	state.k += (want - state.k) * (1 - math.exp(-dt * 2.2))
	if math.abs(want - state.k) < 0.002 then
		state.k = want
	end
	local u = state.k * math.clamp(power, 0, 1) * (1 - math.clamp(fumes, 0, 1))
	if u < 0.001 then
		u = 0
	end
	-- the owner writes the fog every frame before this
	Lighting.FogColor = Lighting.FogColor:Lerp(LOOK.Fog.Color, u)
	Lighting.FogStart = math.lerp(Lighting.FogStart, LOOK.Fog.Start, u)
	Lighting.FogEnd = math.lerp(Lighting.FogEnd, LOOK.Fog.End, u)
	local moteScale = hallThin + (1 - hallThin) * thin
	if u == state.shown and thin == state.thin then
		return
	end
	local saved = state.saved
	if not saved then
		saved = save()
		state.saved = saved
	end
	screen(saved, u)
	room(state, u, moteScale)
	state.shown, state.thin = u, thin
	if u == 0 and state.k == 0 then
		state.saved = nil
	end
end

function M.Restore(state: State)
	if state.saved then
		screen(state.saved, 0)
		state.saved = nil
	end
	room(state, 0, 1)
	if state.holder then
		state.holder:Destroy()
		state.holder = nil
		table.clear(state.bounce)
	end
	state.k, state.shown = 0, 0
end

return table.freeze(M)
