--!nonstrict
-- HIS BREATH (R111, Ryan: 'the audio just pops up ... it should be seamless'). Client only. One breath that never stops while he is near: each take
-- starts under the end of the last one, and how loud it is follows how near he is and what he is doing. It comes up out of nothing and goes all
-- the way back down by itself, also after he has gone.
--   Breath.Near(position, effort, pace)   every frame he is there (effort 0 .. 1.5)
--   Breath.Gone()                         he is not there any more (call it as often as you like)
-- Takes: MartyNoise's own breath clips, nothing new.
local RunService = game:GetService('RunService')
local Noise = require(script.Parent.MartyNoise)
local B = {}
local CROSS = 1.15 -- seconds one take lies over the next
local UP, DOWN = 1.7, 1.25 -- how fast it comes and goes (per second)
local S = { level = 0, want = 0, pace = 1, seen = 0, n = 0, voices = {} }
local function ramp(u) return math.sin(math.clamp(u, 0, 1) * math.pi / 2) end
local function take()
	S.n = S.n % 3 + 1
	local c = Noise.Clips['breath' .. S.n]
	local s = Instance.new('Sound')
	s.Name = 'MartyBreath' s.SoundId = 'rbxassetid://' .. c[1] s.Volume = 0 s:SetAttribute('Fear', true)
	s.RollOffMode = Enum.RollOffMode.InverseTapered s.RollOffMinDistance = 10 s.RollOffMaxDistance = 100
	s.SoundGroup = Noise.Throat()
	local q = Instance.new('EqualizerSoundEffect') q.LowGain = 4 q.MidGain = 0 q.HighGain = -2 q.Parent = s
	s.Parent = S.at
	s.TimePosition = c[3] s:Play() s.TimePosition = c[3]
	table.insert(S.voices, { s = s, q = q, t = 0, len = c[4], top = math.min(.42 / c[2], 9), rate = .84 + math.random() * .06 })
end
local function stop()
	if S.conn then S.conn:Disconnect() S.conn = nil end
	for _, v in S.voices do v.s:Destroy() end
	table.clear(S.voices)
	if S.at then S.at:Destroy() S.at = nil end
	S.level = 0
end
local function step(dt)
	dt = math.min(dt, .1)
	if os.clock() - S.seen > .25 then S.want = 0 end -- (nobody has said that he is here)
	S.level += (S.want - S.level) * (1 - math.exp(-dt * (S.want > S.level and UP or DOWN)))
	if S.want == 0 then
		S.level -= dt * .01
		if S.level <= .002 then stop() return end
	end
	if os.clock() > (S.look or 0) then S.look = os.clock() + .15 S.behind = Noise.Walled(S.at) and 1 or 0 end
	S.wall = (S.wall or S.behind) + (S.behind - (S.wall or S.behind)) * (1 - math.exp(-dt * 6)) -- (a wall comes between you: it closes, it does not click)
	local newest
	for i = #S.voices, 1, -1 do
		local v = S.voices[i]
		local rate = v.rate * S.pace
		v.s.PlaybackSpeed = rate
		v.t += dt * rate
		local left = (v.len - v.t) / rate
		if left <= 0 then v.s:Destroy() table.remove(S.voices, i) continue end
		v.s.Volume = v.top * S.level * (1 - .3 * S.wall) * ramp(v.t / rate / CROSS) * ramp(left / CROSS)
		v.q.HighGain = -2 - 12 * S.wall v.q.MidGain = -4 * S.wall
		if not newest or left > newest then newest = left end
	end
	if not newest or newest <= CROSS then take() end
end
function B.Near(p, effort, pace)
	S.seen = os.clock() S.want = effort S.pace += ((pace or 1) - S.pace) * .05
	if effort <= 0 and not S.conn then return end
	if not S.at or not S.at.Parent then
		S.at = Instance.new('Attachment') S.at.Name = 'MartyBreath' S.at.Parent = workspace.Terrain
		S.pace = pace or 1 S.wall = nil S.look = 0
	end
	S.at.WorldPosition = p
	if not S.conn then S.conn = RunService.RenderStepped:Connect(step) end
end
function B.Gone() S.want = 0 end
function B.Level() return S.level, #S.voices end
return B
