--!nonstrict
-- WHERE IS HE? (Dec 27, Ryan: 'a bunch of sounds were made but I personally couldn't tell where Marty even was'). Client only.
-- While he is really there (Telegraph, Drop, Hunt, Search, Climb) three things say where, and nothing else does:
--   you see him     a weak cold light rides in front of him, so his shape reads against the dark at 60 studs and his eyes catch it
--   you hear him    every sound he makes is ONE voice at his mouth: clicks while he looks for you, wet breath and a hiss while he runs
--   you feel him    the dark edges of the picture (Utilities.FearPulse) close in from the side he is on; behind you = from below
-- Presence.Step(floor, state, position, headCFrame) once a frame; Presence.Off() when he is gone.
local Noise = require(script.Parent.MartyNoise)
local Pulse = require(script.Parent.FearPulse)
local P = {}
local S = { say = 0 }
local LIGHT = { -- range, brightness, how far in front of his face
	Telegraph = { 20, 2.6, 4 }, Drop = { 18, 2.2, 4 }, Climb = { 16, 1.8, 4 }, Hunt = { 15, 1.9, 3 }, Search = { 13, 1.5, 3 },
}
-- what he says and how often (seconds). In a hunt the ear must always have something to follow
local VOICE = {
	Telegraph = { { 'Joints', 1.5 }, { 'Clicks', 1.5 }, every = 1.15 },
	Hunt = { { 'Breath', 2.6 }, { 'Hiss', 1.5 }, { 'Breath', 2.6 }, every = 1.5 },
	Search = { { 'Clicks', 1.6 }, { 'Inhale', 1.5 }, { 'Clicks', 1.7 }, every = 1.7 },
}
local function lamp()
	if S.part and S.part.Parent then return end
	local p = Instance.new('Part')
	p.Name = 'F3MartyLight' p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.Transparency = 1 p.Size = Vector3.new(.1, .1, .1)
	local l = Instance.new('PointLight')
	l.Color = Color3.fromRGB(186, 204, 212) l.Shadows = false l.Brightness = 0 l.Parent = p
	local at = Instance.new('Attachment') at.Name = 'Mouth' at.Parent = p
	p.Parent = workspace
	S.part, S.light, S.mouth = p, l, at
end
function P.Step(floor, state, pos, head, dt)
	local cfg = LIGHT[state]
	local cam = workspace.CurrentCamera
	if not cfg or not cam then return P.Off() end
	lamp()
	local h = head.Position
	local to = cam.CFrame.Position - h
	local flat = Vector3.new(to.X, to.Y * .4, to.Z)
	S.part.CFrame = CFrame.new(h + (flat.Magnitude > .1 and flat.Unit or Vector3.zAxis) * cfg[3] + Vector3.new(0, .8, 0))
	S.mouth.WorldPosition = h
	S.light.Range = cfg[1]
	S.light.Brightness += (cfg[2] - S.light.Brightness) * (1 - math.exp(-(dt or 1 / 60) * 5))
	local d = to.Magnitude
	if state ~= 'Climb' then Pulse.From(pos, .4) end
	local v = VOICE[state]
	local t = os.clock()
	if S.state ~= state then S.state = state S.n = 0 S.say = math.min(S.say, t + .25) end
	if v and t >= S.say and d < 115 then
		S.n = (S.n or 0) + 1
		local x = v[(S.n - 1) % #v + 1]
		Noise.Play(x[1], S.mouth, x[2] * (.7 + .5 * math.clamp(d / 70, 0, 1))) -- (further off he is lifted a little, so you never lose him)
		S.say = t + v.every * (.85 + math.random() * .3) * (state == 'Hunt' and math.clamp(d / 30, .6, 1.1) or 1)
	end
end
function P.Off()
	if S.part then S.part:Destroy() S.part = nil end
	S.state = nil
end
return P
