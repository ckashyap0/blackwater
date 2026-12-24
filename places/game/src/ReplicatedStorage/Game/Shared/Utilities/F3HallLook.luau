--!strict
-- (R61) A sample of new light for ONE room, Floor 3's filter bed hall. OFF by default, and Studio only until Chinmay says yes.
-- To look: set the workspace attribute BWHallLook = true (before or during a playtest) and stand in the hall.
-- FiltrationController owns Floor 3's fog, grade, specular and hall lamps, so it calls this; nothing else does. The look
-- blends in over the hall's edge and back out as you leave, and gives way to a blackout (hall power), the fan room fumes
-- and camera cuts. Config.RuntimeLighting and the saved lamps are never changed: every value found is put back.
local Lighting = game:GetService('Lighting')
local RunService = game:GetService('RunService')
local MobilePerf = require(script.Parent.MobilePerf)

local STUDIO = RunService:IsStudio()
local SWITCH = 'BWHallLook'

-- the hall in authored coordinates, and how far outside it the look fades (studs)
local CENTRE, HALF, EDGE = Vector3.new(0, -273, -180), Vector3.new(117, 28, 102), 8
local LOOK = {
	Exposure = 0.42,
	Specular = 0.45,
	Ambient = Color3.fromRGB(30, 36, 44), -- cooler between the lamps, not darker: signs must stay readable
	Contrast = 0.17,
	Bloom = { Intensity = 0.2, Size = 32, Threshold = 1.5 },
	Motes = 2.2, -- times the authored dust rate (the device tier still scales it)
	Shafts = 1.35,
	-- the high bays hang 41 studs up and were set to reach 46, so almost no light got to the floor. Brightness is
	-- times the saved lamp; the middle one is the hall's main pool
	Main = { At = Vector3.new(0, -250.9, -167.5), Brightness = 2.4, Range = 85 },
	Bays = { Brightness = 1.8, Range = 75 },
	-- the bays over the entrance stairs and round the south tank sit lowest: both looked flooded with light
	Low = {
		{ X = 0, Z = -92, Brightness = 0.6 },
		{ X = 90, Z = -91, Brightness = 0.6 },
		{ X = -90, Z = -91, Brightness = 0.6 },
		{ X = -38, Z = -185, Brightness = 1.4 },
		{ X = -38, Z = -232, Brightness = 1.4 },
	},
	BayColor = Color3.fromRGB(232, 212, 180), -- plain warm white; the saved lamps are yellow-orange (215, 172, 91)
	WorkColor = Color3.fromRGB(255, 226, 190),
	Cone = 100, -- degrees, only on bays that cast no shadow: the pipe rack blocks the others over the entrance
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
}

local M = {}

local function smooth(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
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
	for _, light in floor:GetDescendants() do
		local parent = light.Parent
		if light:IsA('SpotLight') and parent and parent:IsA('BasePart') then
			local at = parent.Position - offset
			if outside(at) == 0 then
				local wide, gain: number? = light.Range, nil
				if parent.Name == 'HBLight' and light.Range >= 42 and light.Angle > 30 then -- not the narrow beams
					local bay = if (at - LOOK.Main.At).Magnitude < 2 then LOOK.Main else LOOK.Bays
					wide, gain = math.max(light.Range, bay.Range), bay.Brightness
					for _, low in LOOK.Low do
						if math.abs(at.X - low.X) < 2 and math.abs(at.Z - low.Z) < 2 then
							gain = low.Brightness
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
						tint = if wide > light.Range then LOOK.BayColor else LOOK.WorkColor,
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
	return { offset = offset, k = 0, shown = 0, lamps = lamps, beams = beams, motes = motes, thin = 1, saved = nil }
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
	local on = STUDIO and workspace:GetAttribute(SWITCH) == true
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
	state.k, state.shown = 0, 0
end

return table.freeze(M)
