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
	-- (R78, Ryan: 'I need a yelling and screaming sound, like LOUD') a man's throat at full stretch (PSE 'Male Scream Short Yelling Bursts') and two long ones
	yell1 = { 9125652949, .23, .05, .5 }, yell2 = { 9125652666, .34, .12, .5 }, yell3 = { 9125652443, .41, .1, .42 }, long1 = { 9125474863, .45, .42, 1.45 }, long2 = { 9125474518, .22, .4, 1.5 },
	blow = { 9113524237, .68, .03, .5 },
	step1 = { 9114523161, .03, 0, .45 }, step2 = { 9114523345, .03, 0, .45 }, step3 = { 9114523612, .02, 0, .45 }, step4 = { 9114523636, .02, 0, .45 },
	palm1 = { 9114771792, .08, 0, .5 }, palm2 = { 9113512097, .15, 0, .5 }, palm3 = { 9114771899, .05, 0, .5 },
	-- (Dec 27) ON ALL FOURS. It was two recordings of people clapping and a shoe, over a clip of lapping water. Now: knees, elbows and
	-- the heels of hands coming down (body foley), work clothes dragged along the floor after them, and sheet metal giving way over your head
	-- (R84, Ryan: 'I need SCREAMS, SCRATCHES, FEARFUL RUNNING, JOGGING ... straight up screams') all Pro Sound Effects, measured the same way
	boot1 = { 9113531287, .092, .55, .3 }, boot2 = { 9113531280, .057, .46, .3 }, boot3 = { 9113531458, .04, .64, .3 },
	nail1 = { 9125480143, .145, .72, 1.7 }, nail2 = { 9125479871, .203, 1.3, 1.6 }, nail3 = { 9125481103, .152, .76, 1.8 }, nail4 = { 9125481048, .111, .66, 1.6 },
	shriek1 = { 9113988430, .661, .18, 1.2 }, shriek2 = { 9125651408, .63, .12, .9 }, shriek3 = { 9125651083, .318, .12, .9 }, beast = { 9116302511, .511, .14, .9 },
	far1 = { 9118155287, .176, .34, 3.2 }, far2 = { 9118157205, .238, .56, 2.8 }, far3 = { 9113123209, .297, .26, 3.4 }, far4 = { 9125653237, .232, .1, 1.4 },
	limb1 = { 9120899933, .08, 1.5, .3 }, limb2 = { 9113480386, .06, 1.68, .3 }, limb3 = { 9113480386, .15, 4.54, .28 }, limb4 = { 9113480386, .08, 4.72, .3 },
	limb5 = { 9113480386, .08, 2.04, .2 }, limb6 = { 9113480814, .16, .04, .35 },
	drag1 = { 9113597626, .17, .4, .7 }, drag2 = { 9113597625, .14, .26, .75 }, drag3 = { 9113597552, .15, .22, .7 },
	duct1 = { 9116888694, .31, .12, .55 }, duct2 = { 9116888694, .45, .48, .55 }, duct3 = { 9116888694, .6, 3.08, .6 }, duct4 = { 9116888694, .57, 4.94, .6 },
}
-- (R84) our own takes (Config.MartyTakes) join the library's
local OWN = {}
for name, t in require(script.Parent.Parent.Config.MartyTakes) :: any do if t[1] ~= 0 then C[name] = t OWN[string.match(name, '^%a+')] = (OWN[string.match(name, '^%a+')] or 0) + 1 end end
M.Clips = C
M.Own = OWN
-- (R111, Ryan: 'the audio just pops up ... perfect fade outs that go ALL the way') longer slopes in; the way out is in voice()
local SLOPE = { nail = .2, tap = .06, afar = .7, hum = 1, abreath = .5, groan = .7, far = .8, breath = .7, inhale = .4, gurgle = .55, hiss = .5, glottal = .22, drag = .1, duct = .03, knock = .01, chase = .2 }
local last = {}
local function pick(kind, n)
	local i = math.random(1, n)
	if i == last[kind] then i = i % n + 1 end
	last[kind] = i
	return kind .. i
end
-- one of our own if it is there, else the library's
local function either(own, lib, n) return OWN[own] and pick(own, OWN[own]) or pick(lib, n) end
M.Either = either
-- (R76) a wall between his mouth and your ear takes the top off a sound and leaves the room in it, as it does in life
local wp = RaycastParams.new()
wp.FilterType = Enum.RaycastFilterType.Exclude wp.RespectCanCollide = true
local function walled(h)
	local cam = workspace.CurrentCamera
	local me = game:GetService('Players').LocalPlayer
	local p = h:IsA('Attachment') and h.WorldPosition or h:IsA('BasePart') and h.Position or nil
	if not (cam and p) then return false end
	local d = p - cam.CFrame.Position
	if d.Magnitude < 4 then return false end
	wp.FilterDescendantsInstances = { cam, me and me.Character }
	return workspace:Raycast(cam.CFrame.Position, d * .97, wp) ~= nil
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
-- (R84, Ryan: 'have the sounds at a small range of dB to make it more realistic') everything his throat does goes through one gentle limiter: the
-- quiet things come up, the loud ones are held. His footsteps do not: those have to grow as he comes nearer
local calmBus = nil
local function throat()
	if calmBus and calmBus.Parent then return calmBus end
	calmBus = Instance.new('SoundGroup')
	calmBus.Name = 'MartyThroatBus' calmBus.Volume = 1
	local c = Instance.new('CompressorSoundEffect')
	c.Threshold = -20 c.Ratio = 3.5 c.Attack = .006 c.Release = .18 c.GainMakeup = 4 c.Parent = calmBus
	calmBus.Parent = SoundService
	return calmBus
end
-- one clip at a level (1 = a loud voice beside you), whatever the recording's own loudness
local soften = false -- (true while a voice of his is being placed in a room: M.Play)
local function voice(clip, holder, level, speed, delay, tone)
	local soften = soften
	local function go()
		local c = C[clip]
		if typeof(holder) == 'Vector3' then holder = holderOf(holder) end
		if holder ~= SoundService and (not holder.Parent or holder:GetAttribute('Leaving')) then return end -- (R111: nothing new from somebody who is going)
		if soften and holder ~= SoundService and not (tone and tone.bus) and walled(holder) then
			tone = table.clone(tone or {})
			tone.high = (tone.high or 0) - 13 tone.mid = (tone.mid or 0) - 4 tone.room = math.max(tone.room or 0, 1.4)
			level *= .75
		end
		local s = Instance.new('Sound')
		s.Name = clip s.SoundId = 'rbxassetid://' .. c[1] s:SetAttribute('Fear', true)
		speed = speed or 1
		local want = .42 * level / c[2]
		s.Volume = math.min(want, 10)
		s.PlaybackSpeed = speed * (M.Pace or 1) * (.96 + math.random() * .08)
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
		if tone.dist then local d = Instance.new('DistortionSoundEffect') d.Level = tone.dist d.Priority = 2 d.Parent = s end
		if tone.rough then local r = Instance.new('TremoloSoundEffect') r.Frequency = 20 r.Depth = tone.rough r.Duty = .5 r.Priority = 1 r.Parent = s end
		s.SoundGroup = tone.bus or soften and throat() or nil
		s.Parent = holder
		s.TimePosition = c[3]
		s:Play()
		-- breath and throat come in on a slope; a joint or a click is a click
		-- (R111) as long as it REALLY runs, his pace and the small dealt difference counted in: it used to be taken for longer than it was, and was cut off
		local len = c[4] / s.PlaybackSpeed
		local slope = tone.attack or (soften and SLOPE[string.match(clip, '^%a+')])
		if slope then slope = math.min(slope, len * .4) end
		if slope then local v = s.Volume s.Volume = 0 game:GetService('TweenService'):Create(s, TweenInfo.new(slope, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = v }):Play() end
		local out = soften and math.clamp(len * .5, .1, 1.3) or math.clamp(len * .4, .1, .6)
		task.delay(math.max(.03, len - out), function() if s.Parent and not s:GetAttribute('Leaving') then game:GetService('TweenService'):Create(s, TweenInfo.new(out, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Volume = 0 }):Play() end end)
		Debris:AddItem(s, len + (tone.room or 0) + .4)
	end
	if delay and delay > 0 then task.delay(delay, go) else go() end
end
-- (R111) any sound, down to nothing, then away with it
function M.FadeOut(s, t)
	if not s.Parent or s:GetAttribute('Leaving') then return end
	s:SetAttribute('Leaving', true)
	game:GetService('TweenService'):Create(s, TweenInfo.new(t, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Volume = 0 }):Play()
	task.delay(t + .08, function() s:Destroy() end)
end
M.Walled, M.Throat = walled, throat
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
-- (R84) nails down a wall, a scream, and one a long way off
function R.Scratch(h, v, p)
	if OWN.nailm and math.random() < .7 then voice(math.random() < .55 and pick('nailm', OWN.nailm) or pick('nailw', OWN.nailw), h, v * .9, p, 0, { room = 1.1 }) return end
	voice(pick('nail', 4), h, v, p * .84, 0, { low = 2, high = -2, room = 1.1 })
end
-- outside the door you are behind: the nails of one hand, waiting; or all of it at once
function R.Nails(h, v, p)
	if not OWN.tap then R.Scratch(h, v, p) return end
	local u = math.random()
	voice(u < .4 and pick('tap', OWN.tap) or u < .8 and pick('nailm', OWN.nailm) or pick('nailf', OWN.nailf), h, v, p, 0, { room = .5 })
end
function R.Hum(h, v, p) if OWN.hum then voice(pick('hum', OWN.hum), h, v, p, 0, { room = 2.4, high = -5 }) else R.Far(h, v, p) end end
function R.Knock(h, v, p) if OWN.knock then voice(pick('knock', OWN.knock), h, v, p, 0, { room = 1.3 }) else M.Duct(h, v, p) end end
function R.Groan(h, v, p) if OWN.groan then voice(pick('groan', OWN.groan), h, v, p, 0, { room = 1.6 }) else M.Duct(h, v, p) end end
function R.Riser(h, v, p) if OWN.riser then voice(pick('riser', OWN.riser), h, v, p, 0, {}) end end
function R.Gone(h, v, p) if OWN.gone then voice(pick('gone', OWN.gone), h, v, p, 0, { room = .7, attack = .02 }) end end
function R.Come(h, v, p) if OWN.come then voice(pick('come', OWN.come), h, v, p, 0, { room = .9, attack = .01 }) end end
function R.Alarm(h, v, p) if OWN.alarm then voice(pick('alarm', OWN.alarm), h, v, p, 0, { attack = .02 }) end end
function R.Slam(h, v, p) if OWN.slam then voice(pick('slam', OWN.slam), h, v, p, 0, { room = .9, attack = .005 }) end end
function R.Pipe(h, v, p) if OWN.pipe then voice(pick('pipe', OWN.pipe), h, v, p, 0, { room = .9, attack = .005 }) end end
function R.Shriek(h, v, p)
	voice(pick('shriek', 3), h, v, p * .8, 0, { low = 3, mid = 3, room = .8, attack = .012 })
	voice('beast', h, v * .7, p * .62, .02, { low = 5, high = -6, attack = .02 })
	if OWN.chase then voice(pick('chase', OWN.chase), h, v * .55, p * .96, .015, { mid = 2, attack = .012 }) end
end
function R.Far(h, v, p) voice(OWN.afar and math.random() < .5 and pick('afar', OWN.afar) or pick('far', 4), h, v, p * .72, 0, { low = 2, high = -11, room = 2.6 }) end
-- HIS LAUGH (Dec 27, Ryan: 'when he laughs it should be a scary laugh'). One man's real laugh (Pro Sound Effects), three times over:
-- far too deep, a torn copy on top, and a throat under it. The torn copy is chopped 20 times a second: that roughness (30 to 150 Hz,
-- Arnal 2015) is what makes a scream frightening. Returns stop(): cut it dead in the middle, it is worse than letting it end.
local LAUGH = 'rbxassetid://9116453058'
function M.Laugh(at, vol, len)
	local h = holderOf(at)
	vol = vol or 1
	local list = {}
	local function layer(id, from, rate, v, eq, torn)
		local s = Instance.new('Sound')
		s.Name = 'F3Laugh' s:SetAttribute('Fear', true) s.SoundId = id s.PlaybackSpeed = rate s.Volume = v * vol
		s.RollOffMode = Enum.RollOffMode.InverseTapered s.RollOffMinDistance = 9 s.RollOffMaxDistance = 90
		local q = Instance.new('EqualizerSoundEffect') q.LowGain, q.MidGain, q.HighGain = eq[1], eq[2], eq[3] q.Priority = 0 q.Parent = s
		if torn then
			local d = Instance.new('DistortionSoundEffect') d.Level = torn d.Priority = 2 d.Parent = s
			local t = Instance.new('TremoloSoundEffect') t.Frequency = 20 t.Depth = .5 t.Duty = .5 t.Priority = 1 t.Parent = s
		end
		s.Parent = h s.TimePosition = from s:Play() s.TimePosition = from
		table.insert(list, s)
	end
	layer(LAUGH, .3, .6, 5, { 6, 1, -8 })
	layer(LAUGH, .3, .74, 2.1, { -4, 3, 2 }, .55)
	layer('rbxassetid://' .. C.glottal1[1], C.glottal1[3], .5, 1.6, { 6, 0, -8 })
	local function stop() for _, s in list do M.FadeOut(s, .4) end table.clear(list) end -- (R111: never cut dead)
	task.delay(len or 3, stop)
	return stop
end
function M.Play(name, at, vol, speed)
	if name == 'Giggle' then M.Laugh(at, (vol or 1) * .45, 1.35) return end -- (it was a small high giggle: nobody was afraid of it)
	local f = R[name]
	if f then soften = true pcall(f, holderOf(at), vol or 1, speed or 1) soften = false end
end
-- every scare id keeps its own scream, so a run never repeats one back to back
local TAKE = { door = 1, peek = 2, behind = 3, neck = 4, approach = 5, chase = 6, drum = 2, lamps = 1, strobe = 5, sweep = 6, flicker = 3, kill = 4 }
local RATE = { .92, .84, .78, .88, .82, .9 }
local turn = 0
-- (R75, Ryan: 'when he's in your face it has to be LOUD') a peak cannot go past full scale, so louder means DENSER: everything in the hit goes
-- through one limiter that lifts what is under the peak. The peak itself stays where it was, so nobody's ears are hurt
local bus = nil
local function hitBus()
	if bus and bus.Parent then return bus end
	bus = Instance.new('SoundGroup')
	bus.Name = 'MartyHitBus' bus.Volume = 1
	local c = Instance.new('CompressorSoundEffect')
	c.Threshold = -24 c.Ratio = 9 c.Attack = .003 c.Release = .16 c.GainMakeup = 11 c.Priority = 1 c.Parent = bus
	bus.Parent = SoundService
	return bus
end
-- something of his, over there, that rises and goes: never a scream (Fear.Scare on Floor 3)
function M.Swell(at, vol)
	local h = holderOf(at)
	soften = true
	voice(pick('inhale', 3), h, .75 * (vol or 1), .62, 0, { low = 4, room = 1.2, attack = .25 })
	voice(pick('gurgle', 3), h, .5 * (vol or 1), .5, .15, { low = 6, high = -8, attack = .4 })
	soften = false
end
-- (R78) HE SCREAMS. Right at you, for a second and a half: three yells that run into each other, never on the same note, over two long torn
-- ones, all of it through its own limiter, so it is as loud as a sound can be here without a peak that hurts
local screamBus = nil
function M.Scream(at, vol)
	local h = holderOf(at)
	vol = vol or 1
	if not (screamBus and screamBus.Parent) then
		screamBus = Instance.new('SoundGroup')
		screamBus.Name = 'MartyScreamBus' screamBus.Volume = 1 -- (R78: measured on film; at 1.7 it was so far over the top that it only crackled)
		local c = Instance.new('CompressorSoundEffect')
		c.Threshold = -26 c.Ratio = 12 c.Attack = .002 c.Release = .09 c.GainMakeup = 13 c.Parent = screamBus
		screamBus.Parent = SoundService
	end
	local b = screamBus
	M.screamAt = os.clock()
	voice('yell2', h, 3 * vol, .8, 0, { low = 4, mid = 4, high = 2, bus = b, dist = .15, attack = .015 })
	voice('yell1', h, 2.6 * vol, .7, .03, { low = 5, mid = 3, bus = b, dist = .3 })
	voice('yell3', h, 3 * vol, .76, .4, { low = 4, mid = 5, high = 2, bus = b, dist = .2 })
	voice('yell2', h, 2.8 * vol, .66, .74, { low = 5, mid = 4, bus = b, dist = .3 })
	voice('long1', h, 2.2 * vol, .8, 0, { mid = 3, high = 3, bus = b, dist = .4, rough = .45 })
	voice('long2', h, 2 * vol, .66, .05, { low = 7, bus = b, dist = .25 })
	if OWN.face then voice(pick('face', OWN.face), h, 1.5 * vol, .94, .01, { mid = 3, high = 3, bus = b, attack = .008 }) end
	voice('blow', SoundService, 2.6 * vol, .42, 0, { low = 10, high = -14, bus = b })
end
function M.Hit(at, vol, id)
	local h = holderOf(at)
	local n = TAKE[id or '']
	if not n or n == M.lastHit then turn = turn % 6 + 1 if turn == M.lastHit then turn = turn % 6 + 1 end n = turn end
	M.lastHit = n
	vol = vol or 1
	local b = hitBus()
	if at == nil then
		-- in your face: two screams that do not agree, a torn one chopped at 20 Hz on top (that roughness is what the ear cannot ignore), and the floor under it
		voice('demon' .. n, h, 2.6 * vol, RATE[n], 0, { low = 5, mid = 2, bus = b, room = .7 })
		voice('demon' .. (n + 2) % 6 + 1, h, 1.7 * vol, .6, .02, { low = 8, bus = b, dist = .3 })
		voice('demon' .. (n + 4) % 6 + 1, h, 1.5 * vol, 1.12, 0, { mid = 3, high = 4, bus = b, dist = .5, rough = .6 })
		voice(pick('shriek', 3), h, 1.9 * vol, .74, .01, { mid = 4, high = 2, bus = b, dist = .22, attack = .008 })
		voice('blow', SoundService, 2.6 * vol, .42, 0, { low = 10, high = -14, bus = b })
	elseif os.clock() - (M.screamAt or 0) > .6 then voice('demon' .. n, h, 2.6 * vol, RATE[n], 0, { low = 4, room = 1, bus = b }) end -- (a scene with a scream of its own: only the body of it)
	M.hitAt = os.clock()
	-- (R84) steel and strings under it: what hangs in the room after the hit and does not resolve
	if OWN.sting then
		voice(pick('sting', OWN.sting), h, (at == nil and 2 or 1.5) * vol, 1, 0, { bus = b, attack = .004 })
	end
	voice(pick('gurgle', 3), h, 1.1 * vol, .55, .03, { low = 7, high = -6 })
	voice('blow', SoundService, 1.5 * vol, .7, 0, { low = 6, high = -8 })
end
-- far = there is a wall between you: the top is gone and the room is in it, so you can hear that he is not in here with you
local FAR = { low = 3, mid = -3, high = -14, room = 1.3 }
function M.Step(holder, vol, rate, far) voice(pick('step', 4), holder, vol, rate, 0, far and FAR or { low = 3 }) end
-- the rest of a step (R82): his weight going into the floor, the sole after the heel, and the plate if he is on one
function M.Tread(holder, vol, rate, far, steel)
	voice(pick('limb', 6), holder, vol * .5, rate * .56, .012, far and FAR or { low = 8, mid = -4, high = -16 })
	voice(pick('step', 4), holder, vol * .42, rate * 1.22, .085, far and FAR or { low = -3, high = 2 })
	if steel then voice(pick('duct', 4), holder, vol * .16, rate * 1.5, .01, far and FAR or { low = -4, mid = 2, room = .7 }) end
end
-- (R84) one footfall of our own: what he is on and how fast he goes pick the take
function M.Gait(holder, vol, rate, far, speed, steel)
	if not OWN.srun then return false end
	local kind = steel and 'smetal' or speed > 13 and 'srun' or speed > 7.5 and 'sjog' or 'swalk'
	voice(pick(kind, OWN[kind]), holder, vol * 1.5, rate, 0, far and { low = 4, mid = -4, high = -15, room = 1.2 } or { low = 3, attack = .002 })
	return true
end
-- (R84) work boots on a hard floor: hard = 0 a walk .. 1 flat out
function M.Boot(holder, vol, rate, far, hard)
	voice(pick('boot', 3), holder, vol * (.45 + .6 * hard), rate * (.92 - .14 * hard), .004, far and FAR or { low = 2 + 4 * hard, high = 1 })
end
function M.Palm(holder, vol, rate) voice(pick("palm", 3), holderOf(holder), vol, rate, 0, { low = 2, high = -2 }) end
-- one limb of him coming down on a floor (hand = light and quick, else a knee), and the clothes dragged up behind it
function M.Limb(holder, vol, hand, far)
	holder = holderOf(holder)
	if hand and OWN.hand then voice(pick('hand', OWN.hand), holder, vol * .95, 1, 0, far and FAR or { attack = .002 }) end
	voice(pick('limb', 6), holder, vol * (hand and .8 or 1.1), hand and 1.08 or .74, 0, far and FAR or { low = hand and 1 or 6, high = -4 })
	if not hand then voice(pick('drag', 3), holder, vol * .5, .72, .05, far and FAR or { low = 3, high = -10 }) end
end
-- (R85) somebody getting up off a floor: work clothes only, nothing dragged
function M.Cloth(at, vol, rate) if OWN.cloth then voice(pick('cloth', OWN.cloth), holderOf(at), vol or 1, rate or 1, 0, { low = 2, high = -1 }) end end
function M.Drag(at, vol, rate) voice(pick('drag', 3), holderOf(at), vol or 1, (rate or 1) * .72, 0, { low = 3, high = -9 }) end
-- his weight on sheet metal above you: it booms, and gives
function M.Duct(at, vol, rate) voice(pick('duct', 4), holderOf(at), (vol or 1) * .8, (rate or 1) * .62, 0, { low = 5, high = -9, room = 1.2 }) end
if game:GetService('RunService'):IsClient() then
	task.defer(function()
		local list = {}
		do local s = Instance.new('Sound') s.SoundId = LAUGH table.insert(list, s) end
		for _, c in C do local s = Instance.new('Sound') s.SoundId = 'rbxassetid://' .. c[1] table.insert(list, s) end
		pcall(function() game:GetService('ContentProvider'):PreloadAsync(list) end)
		for _, s in list do s:Destroy() end
	end)
end
return M
