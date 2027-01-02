--!strict
-- DREAD (R85, Dec 28, Ryan: 'when I say scarier I mean improve the animations and make the vibe much more scary, not just increasing the
-- frequency'). Client only. What Floor 3 feels like BETWEEN the scares. No event and no figure in here: the place itself gets worse, so slowly
-- that you cannot say when it began, for as long as nothing happens. When something does, it lets go and starts again.
--   the air    a hum of the empty hall, and wind far down a tunnel that comes up as the hum sinks
--   the light  a little of the colour goes, a little of the dark comes nearer (never enough to lose a sign or a way)
--   the hush   once, near the top of it, every sound of the room stops for a breath and a half. Then something very big settles, far off
-- Dread.Step(dt, calm)   calm = nothing is happening to this player. Dread.Off() = off this floor
local Lighting = game:GetService('Lighting')
local SoundService = game:GetService('SoundService')
local U = script.Parent
local Fear = require(U.MartyFear) :: any
local Noise = require(U.MartyNoise) :: any
local M = {}
local BED, WIND = 'rbxassetid://117330740936395', 'rbxassetid://76235914840621'
M.Rise = 80 -- seconds from nothing to all of it
local T, hushAt, hushed = 0, .7, false
local bed: Sound? = nil
local wind: Sound? = nil
local cc: ColorCorrectionEffect? = nil
local function loop(id: string, name: string): Sound
	local s = Instance.new('Sound')
	s.Name = name s.SoundId = id s.Looped = true s.Volume = 0 s.Parent = SoundService
	s:Play()
	return s
end
function M.Level(): number return T end
function M.Step(dt: number, calm: boolean)
	dt = math.min(dt, .1)
	if calm then T = math.min(1, T + dt / M.Rise)
	else T = math.max(0, T - dt / 3.5) end
	if T <= .05 then hushed = false hushAt = .62 + math.random() * .3 end
	local b = bed or loop(BED, 'F3Bed')
	local w = wind or loop(WIND, 'F3Wind')
	bed, wind = b, w
	local g = cc
	if not g or not g.Parent then
		g = Instance.new('ColorCorrectionEffect') g.Name = 'F3Dread' g.Parent = Lighting
		cc = g
	end
	local k = T * T * (3 - 2 * T)
	local ease = 1 - math.exp(-dt * 1.5)
	b.Volume += (.34 - .2 * k - b.Volume) * ease
	b.PlaybackSpeed = 1 - .1 * k
	w.Volume += (.04 + .42 * k - w.Volume) * ease
	w.PlaybackSpeed = .92 - .1 * k
	local c = g :: ColorCorrectionEffect
	c.Saturation = -.24 * k c.Contrast = .06 * k c.Brightness = -.022 * k
	if calm and not hushed and T > hushAt then
		hushed = true
		Fear.Duck(2.6, .5)
		local cam = workspace.CurrentCamera
		if cam then
			local p = (cam.CFrame * CFrame.new(math.random() < .5 and -45 or 45, 14, 40)).Position
			task.delay(2.3, function() if bed then Noise.Play('Groan', p, 1.7, .86) end end)
		end
	end
end
function M.Off()
	T, hushed = 0, false
	-- (R111) the air goes out of the room, it is not switched off
	if bed then Noise.FadeOut(bed, 1.6) bed = nil end
	if wind then Noise.FadeOut(wind, 1.6) wind = nil end
	if cc then cc:Destroy() cc = nil end
end
return M
