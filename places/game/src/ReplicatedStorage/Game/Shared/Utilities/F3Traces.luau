--!nonstrict
-- HE IS IN THE BUILDING (R81, Ryan: it 'may feel staged'). Between the scares he is still somewhere. This remembers where you last saw or heard
-- him, walks him on from there where you cannot see it, and lets you hear some of it. Nothing ever comes of it: these are the false alarms.
-- Client only, sound and one sagging lamp at most; never near a real hunt, never while a scene plays.
--   T.Saw(p)              he was seen or heard at p
--   T.Where(t)            where he is thought to be, or nil once that is too long ago
--   T.Step(floor, t, o)   ten times a second. o: root, eye, look, free (false = say nothing now), feet
-- What you can hear: Walk (steps that stop the moment you look their way), Breath (one, low, from there), Knock (steel, twice), Lamp (the lamp
-- nearest him sags), Hush (the room goes quiet for four seconds, and that is all)
local U = script.Parent
local Fear = require(U.MartyFear)
local Noise = require(U.MartyNoise)
local RunSteps = require(U.MartyRunSteps)
local Gone = require(U.F3Gone)
local V = Vector3.new
local STEEL = 'rbxassetid://9126003568'
local T = {}
local S = { at = nil, seen = -999, next = nil, walk = nil, last = nil }
local rng = Random.new()
local function flat(v) return V(v.X, 0, v.Z) end
function T.Reset() S = { at = nil, seen = -999, next = nil, walk = nil, last = nil } end
function T.Saw(p) if typeof(p) == 'Vector3' then S.at = p S.seen = os.clock() S.walk = nil S.next = nil end end
function T.Where(t) return S.at and t - S.seen < 75 and S.at or nil end
-- no two waits alike: mostly half a minute, now and then only a few seconds, now and then a long time
local function wait_() local u = rng:NextNumber() return u < .2 and rng:NextNumber(5, 11) or u < .7 and rng:NextNumber(20, 38) or rng:NextNumber(48, 85) end
-- somewhere he could have walked to from `from`, out of your sight, 16 to 46 studs from you
local function spot(from, me)
	Gone.Refresh()
	for _ = 1, 10 do
		local a = rng:NextNumber() * math.pi * 2
		local g = Gone.Clear(from + V(math.cos(a), 0, math.sin(a)) * rng:NextNumber(8, 26), from.Y, true)
		if g then local d = flat(g - me).Magnitude if d > 16 and d < 46 and (Gone.Hidden(g, true) or Gone.Aside(g)) then return g end end
	end
	return nil
end
local function walk(t, o)
	local w = S.walk
	local d = flat(w.to - w.p)
	local far = flat(w.p - o.root).Magnitude
	-- you look that way: he has stopped. You look away: he waits, and goes on
	local to = flat(w.p - o.eye)
	local watched = to.Magnitude > .1 and flat(o.look).Magnitude > .1 and flat(o.look).Unit:Dot(to.Unit) > .82
	if watched then w.held = t + rng:NextNumber(.9, 2.2) w.stops += 1 end
	if t < (w.held or 0) or t < w.step then return end
	if d.Magnitude < 1.2 or w.n > 14 or far < 11 then S.at = w.p S.walk = nil return end
	local dir = d.Unit
	w.p += dir * math.min(2.5, d.Magnitude)
	w.n += 1
	w.step = t + .5 + rng:NextNumber(-.03, .05)
	RunSteps.Strike(w.p, V(-dir.Z, 0, dir.X), w.n * .5, far)
end
function T.Step(floor, t, o)
	if not S.next then S.next = t + wait_() end
	if not o.free then S.walk = nil S.next = math.max(S.next, t + 7) return end
	if S.walk then walk(t, o) return end
	if t < S.next then return end
	S.next = t + wait_()
	local at = S.at and math.abs(S.at.Y - o.feet) < 2 and flat(S.at - o.root).Magnitude < 90 and S.at or V(o.root.X, o.feet, o.root.Z) - flat(o.look) * 24
	local g = spot(at, o.root)
	if not g then S.next = t + 4 return end
	local kinds = { 'Walk', 'Walk', 'Breath', 'Knock', 'Lamp', 'Hush' }
	local k repeat k = kinds[rng:NextInteger(1, #kinds)] until k ~= S.last
	S.last = k
	local far = flat(g - o.root).Magnitude
	if k == 'Walk' then
		local to = spot(g, o.root)
		if to then S.walk = { p = g, to = to, n = 0, step = t, stops = 0 } else S.next = t + 3 end
	elseif k == 'Breath' then Noise.Play('Breath', g + V(0, 5, 0), .9)
	elseif k == 'Knock' then
		for i = 0, 1 do task.delay(i * rng:NextNumber(.5, .8), function() Fear.Cue('metal', { id = STEEL, at = g + V(0, 3, 0), vol = .4 - .12 * i, speed = .8, near = 12, life = 2, muffle = false, exact = true }) end) end
	elseif k == 'Lamp' then pcall(function() require(U.MartyGlitchFx).LampDip(g + V(0, 6, 0), .35, .3, .9) end) if far < 34 then Noise.Play('Joints', g + V(0, 5, 0), .5) end
	else Fear.Duck(4, .08) end
	if k ~= 'Walk' then S.at = g end
	T.Log = { k = k, t = t, p = g }
end
return T
