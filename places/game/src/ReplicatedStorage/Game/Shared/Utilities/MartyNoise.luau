--!nonstrict
-- (Dec 25, Ryan: 'some of the sounds are horrible ... make them scary, unique, different; research') WHAT MARTY SOUNDS LIKE, on every floor.
-- Research: silence before the hit makes the hit; a hunter that clicks in its throat (the ear tries to place it); joints cracking under
-- skin (film foley: celery); a human throat doing something it should not; never a drum, a rock or a synth stinger.
-- All clips are Roblox's licensed Pro Sound Effects. They differ up to 40 times in loudness, so each one has its measured peak here
-- and plays at the same level (AudioPlayer:GetWaveformAsync, Dec 25). at = Vector3, Attachment or part; nil = in your head.
--   Noise.Play(name, at, vol, speed)   Clicks, Joints, Gurgle, Breath, Inhale, Giggle, Hiss
--   Noise.Hit(at, vol, id)             the scare itself: a pained scream (its own take for each scare id) over one body blow
--   Noise.Step(holder, vol, rate)      one shoe    Noise.Palm(holder, vol, rate)   one bare hand
local Debris = game:GetService('Debris')
local SoundService = game:GetService('SoundService')
local M = {}
-- id = {measured peak, where the sound starts, how long to let it run}
local C = {
	click1 = { 9120442381, .09, .16, .35 }, click2 = { 9120442051, .2, 1.7, .4 }, click3 = { 9120441540, .15, 1.26, .4 },
	glottal1 = { 9125583648, .16, .1, 1.8 }, glottal2 = { 9125583637, .11, .38, 1.1 }, glottal3 = { 9125583667, .33, .8, .7 },
	joint1 = { 9113739011, .15, .12, 1.4 }, joint2 = { 9113739658, .17, 1.1, .8 }, joint3 = { 9113739654, .35, 1.42, 1 }, joint4 = { 9113739848, .17, 4.1, 1.6 },
	gurgle1 = { 9120005523, .33, .2, 4.4 }, gurgle2 = { 9114554180, .34, .2, 2.4 }, gurgle3 = { 9114554185, .38, .26, 2.8 },
	breath1 = { 9113984056, .06, .15, 3.6 }, breath2 = { 9113984054, .08, .2, 3.6 }, breath3 = { 9113983944, .07, .5, 3.4 },
	inhale1 = { 9116301396, .33, .88, 3 }, inhale2 = { 9116301393, .24, .74, 3 }, inhale3 = { 9116301403, .2, .36, 2.8 },
	giggle1 = { 9114572131, .28, .18, 1.6 }, giggle2 = { 9114571719, .25, .44, 2.7 }, giggle3 = { 9114571782, .19, .24, 2.8 },
	hiss1 = { 9125476001, .07, .3, 2.2 }, hiss2 = { 9125475724, .09, .02, 1.9 },
	demon1 = { 9114038246, .35, 1.4, 1.7 }, demon2 = { 9114038256, .34, 1.6, 1.6 }, demon3 = { 9114038148, .48, 2.35, 1.7 }, demon4 = { 9114038123, .41, 2.6, 1.6 },
	demon5 = { 9114038117, .42, 1.65, 1.6 }, demon6 = { 9114038427, .38, 1.5, 1.6 },
	blow = { 9113524237, .68, .03, .5 },
	step1 = { 9114523161, .03, 0, .45 }, step2 = { 9114523345, .03, 0, .45 }, step3 = { 9114523612, .02, 0, .45 }, step4 = { 9114523636, .02, 0, .45 },
	palm1 = { 9114771792, .08, 0, .5 }, palm2 = { 9113512097, .15, 0, .5 }, palm3 = { 9114771899, .05, 0, .5 },
}
M.Clips = C
local last = {}
local function pick(kind, n)
	local i = math.random(1, n)
	if i == last[kind] then i = i % n + 1 end
	last[kind] = i
	return kind .. i
end
local function holderOf(at)
	if typeof(at) == 'Vector3' then
		local a = Instance.new('Attachment')
		a.Name = 'MartyNoise' a.Parent = workspace.Terrain a.WorldPosition = at
		Debris:AddItem(a, 9)
		return a
	end
	return typeof(at) == 'Instance' and at or SoundService
end
-- one clip at a level (1 = a loud voice beside you), whatever the recording's own loudness
local function voice(clip, holder, level, speed, delay, tone)
	local function go()
		local c = C[clip]
		if holder ~= SoundService and not holder.Parent then return end
		local s = Instance.new('Sound')
		s.Name = clip s.SoundId = 'rbxassetid://' .. c[1] s:SetAttribute('Fear', true)
		speed = speed or 1
		local want = .42 * level / c[2]
		s.Volume = math.min(want, 10)
		s.PlaybackSpeed = speed * (.96 + math.random() * .08)
		s.RollOffMode = Enum.RollOffMode.InverseTapered s.RollOffMinDistance = 13 s.RollOffMaxDistance = 120
		-- what the volume cannot reach (10 is its limit) comes from the equaliser
		local lift = want > 10 and math.min(10, 20 * math.log10(want / 10)) or 0
		tone = tone or {}
		local eq = Instance.new('EqualizerSoundEffect')
		eq.LowGain = math.min(10, lift + (tone.low or 0)) eq.MidGain = math.min(10, lift + (tone.mid or 0)) eq.HighGain = math.min(10, lift + (tone.high or 0)) eq.Parent = s
		if tone.room then
			local r = Instance.new('ReverbSoundEffect')
			r.DecayTime = tone.room r.WetLevel = -9 r.DryLevel = 0 r.Density = 1 r.Diffusion = 1 r.Parent = s
		end
		s.Parent = holder
		s.TimePosition = c[3]
		s:Play()
		local len = c[4] / speed
		task.delay(math.max(.05, len - .25), function() if s.Parent then game:GetService('TweenService'):Create(s, TweenInfo.new(.25), { Volume = 0 }):Play() end end)
		Debris:AddItem(s, len + (tone.room or 0) + .4)
	end
	if delay and delay > 0 then task.delay(delay, go) else go() end
end
local R = {}
-- something above you, clicking in its throat to find you: slow, then faster, then nothing
function R.Clicks(h, v, p)
	local t, gap = 0, .4
	for i = 1, 8 do
		voice(pick('click', 3), h, v * (.55 + .06 * i), p * (.72 + .02 * i), t, { room = 1.1, low = 3 })
		t += gap gap *= .78
	end
	voice(pick('glottal', 3), h, v * .8, p * .66, t + .12, { room = 1.1, low = 5 })
end
-- joints that turn too far, under skin
function R.Joints(h, v, p)
	voice(pick('joint', 4), h, v, p * .84, 0, { low = 5 })
	voice(pick('joint', 4), h, v * .85, p * .68, .22, { low = 6, high = -3 })
end
function R.Gurgle(h, v, p) voice(pick('gurgle', 3), h, v * .9, p * .62, 0, { low = 5, high = -2, room = .9 }) end
function R.Breath(h, v, p) voice(pick('breath', 3), h, v, p * .86, 0, { low = 4, room = .8 }) end
function R.Inhale(h, v, p) voice(pick('inhale', 3), h, v, p * .74, 0, { low = 4, room = .8 }) end
function R.Giggle(h, v, p) voice(pick('giggle', 3), h, v * .8, p * .66, 0, { room = 1.6, low = 3 }) end
function R.Hiss(h, v, p) voice(pick('hiss', 2), h, v * .9, p * .72, 0, { low = 5 }) end
function M.Play(name, at, vol, speed)
	local f = R[name]
	if f then f(holderOf(at), vol or 1, speed or 1) end
end
-- every scare id keeps its own scream, so a run never repeats one back to back
local TAKE = { door = 1, peek = 2, behind = 3, neck = 4, approach = 5, chase = 6, drum = 2, lamps = 1, strobe = 5, sweep = 6, flicker = 3, kill = 4 }
local RATE = { .92, .84, .78, .88, .82, .9 }
local turn = 0
function M.Hit(at, vol, id)
	local h = holderOf(at)
	local n = TAKE[id or '']
	if not n or n == M.lastHit then turn = turn % 6 + 1 if turn == M.lastHit then turn = turn % 6 + 1 end n = turn end
	M.lastHit = n
	vol = vol or 1
	if os.clock() - (M.screamAt or 0) > .6 then voice('demon' .. n, h, 2.3 * vol, RATE[n], 0, { low = 4, room = 1 }) end -- (a scene with a scream of its own: only the body of it)
	M.hitAt = os.clock()
	voice(pick('gurgle', 3), h, 1.1 * vol, .55, .03, { low = 7, high = -6 })
	voice('blow', SoundService, 1.5 * vol, .7, 0, { low = 6, high = -8 })
end
function M.Step(holder, vol, rate) voice(pick('step', 4), holder, vol, rate, 0, { low = 3 }) end
function M.Palm(holder, vol, rate) voice(pick('palm', 3), holder, vol, rate, 0, { low = 2, high = -2 }) end
if game:GetService('RunService'):IsClient() then
	task.defer(function()
		local list = {}
		for _, c in C do local s = Instance.new('Sound') s.SoundId = 'rbxassetid://' .. c[1] table.insert(list, s) end
		pcall(function() game:GetService('ContentProvider'):PreloadAsync(list) end)
		for _, s in list do s:Destroy() end
	end)
end
return M
