--!nonstrict
-- THE SET PIECES OF FLOOR 2 (R104, from Ryan's list: pillar hop, corkscrew, arch ricochet, life ring, giant shadow, under the grating, lamps bursting,
-- the wheel). Each one is a PATH: points on real surfaces with the way out of the surface, and how he gets to the next (crawl, leap, wait).
-- Utilities.MartyF2Client runs him along it with the same crawl as everywhere else, so his hands never slide; the server says when (Floors.F2Cues).
--   Scares.Build(id, param, level)   -> path (level = the water, in-game height)
--   Scares.At(path, t)               -> position, out-of-surface, heading, kind ('crawl' | 'leap' | 'wait'), how far through the leap, index, done, step
-- Heights and places are in-game ones (the lift's floor is 20). The numbers are the floor's own: art/r101 Floor2Builder.
local M = {}
local V = Vector3.new
local R = 1.57 -- a pillar, with its tide mark
local UP, DOWN, SOUTH, NORTH = V(0, 1, 0), V(0, -1, 0), V(0, 0, -1), V(0, 0, 1)

-- p: first point. Then each step: {to, normal, speed} | {to, normal, speed, leap = height, out = direction} | {wait = seconds}
local function path(first, steps)
	local out = { len = 0, seg = {} }
	local at, n = first[1], first[2]
	local look, round = nil, first.round
	for i, s in steps do
		local e
		if s.wait then
			e = { kind = "wait", a = at, b = at, na = n, nb = n, dur = s.wait, look = s.look, tag = s.tag }
			s.round = s.round == nil and round or s.round
		else
			local d = (s[1] - at).Magnitude
			e = { kind = s.leap and "leap" or "crawl", a = at, b = s[1], na = n, nb = s[2], dur = math.max(d / s[3], 0.02), leap = s.leap, out = s.out or UP, tag = s.tag }
			at, n = s[1], s[2]
		end
		-- (round = the pillar he is on; it holds until a leap takes him off it)
		round = s.round or (s.wait or not s.leap) and round or nil
		e.round = round
		e.t0, e.i = out.len, i
		out.len += e.dur
		table.insert(out.seg, e)
	end
	-- a wait looks the way he was going, unless it says otherwise
	for i, e in out.seg do
		if e.kind == "wait" and not e.look then
			local w = out.seg[i - 1] or out.seg[i + 1]
			look = w and (w.b - w.a) or NORTH
			e.look = look.Magnitude > 0.01 and look.Unit or NORTH
		end
	end
	return out
end
function M.At(P, t)
	local seg = P.seg
	local e = seg[#seg]
	for _, s in seg do
		if t < s.t0 + s.dur then
			e = s
			break
		end
	end
	local u = math.clamp((t - e.t0) / e.dur, 0, 1)
	local p, look = e.a:Lerp(e.b, u), e.look or (e.b - e.a)
	local n = e.na:Lerp(e.nb, e.kind == "leap" and u or math.clamp((u - 0.75) / 0.25, 0, 1))
	if e.kind == "leap" then -- (he goes over with his belly to where he jumps, and is square to the next surface before he is on it)
		n = e.na * (1 - u) ^ 2 + e.out * (1.5 * u * (1 - u)) + e.nb * u ^ 2
	end
	n = n.Magnitude > 0.05 and n.Unit or e.nb
	if e.kind == "leap" then
		p += e.out * (4 * e.leap * u * (1 - u))
		look += e.out * (4 * e.leap * (1 - 2 * u))
	end
	return p, n, look, e.kind, u, e.i, t >= P.len, e
end

local B = {}
-- off the ceiling, down the gallery's wall, the ring comes off its hook, and over the rail with it
function B.Ring(a, level)
	local x = a.X
	local s = x > 0 and 1 or -1
	return path({ V(x + s * 11, 37.8, -61), DOWN }, {
		{ V(x + s * 2, 37.8, -54), DOWN, 24 },
		{ V(x + s * 0.4, 35.5, -52.62), SOUTH, 20 },
		{ V(x, 27.4, -52.62), SOUTH, 26 },
		{ wait = 0.45, tag = "snatch" },
		{ V(x - s * 3, level - 1, -76), UP, 36, leap = 5.5, tag = "over" },
	})
end
-- pillar to pillar beside the gallery, ahead of you and level with your eyes. (R106, Ryan: 'his jumping looks so fake'.) He no longer slides across the
-- front of them: he gathers himself, springs head first, takes the next one on the side that faces him, both hands and then the feet, swings round
-- it on what he has left, and goes again
function B.Hop(a, level)
	local dir = a.Y
	local c = math.floor((a.X + 12) / 24 + 0.5) * 24 - 12 -- the pillar beside you
	local function pillar(x)
		return { c = V(x, 0, -76), axis = UP, r = R }
	end
	local steps, x, y = { { V(c, 25.5, -76 + R), NORTH, 13 } }, c, 25.5
	for i = 1, 4 do
		if math.abs(x + dir * 24) > 134 then
			break
		end
		local to = x + dir * 24
		table.insert(steps, { wait = i == 1 and 0.42 or 0.16, tag = "cling", look = V(dir, 0.25, 0) })
		table.insert(steps, { V(to - dir * R, y - 0.6, -76), V(-dir, 0, 0), 43, leap = 2.7, out = V(0, 0.93, 0.37), tag = "hop", round = pillar(to) })
		-- round to the front of it, up a little on the way
		local rise = i % 2 == 0 and 1.5 or 0.8
		for k = 1, 5 do
			local w = k / 5 * math.pi / 2
			local n = V(-dir * math.cos(w), 0, math.sin(w))
			table.insert(steps, { V(to, y - 0.6 + rise * k / 5, -76) + n * R, n, 11 + 2 * k })
		end
		x, y = to, y - 0.6 + rise
	end
	table.insert(steps, { wait = 0.5, tag = "cling", look = V(-dir * 0.3, 1, 0) })
	table.insert(steps, { V(x + dir * 9, level - 1, -67), UP, 34, leap = 3, tag = "over" })
	return path({ V(c, 28.5, -76 + R), NORTH, round = pillar(c) }, steps)
end
function B.Cork(a, _, me)
	local steps, first = {}, nil
	for i = 0, 40 do
		local w = i / 40 * math.pi * 2 * 1.75
		local n = V(math.cos(w), 0, math.sin(w))
		local p = V(a.X, 28.5 - 24 * (i / 40), a.Z) + n * R
		if first then
			table.insert(steps, { p, n, 25 })
		else
			first = { p, n, round = { c = V(a.X, 0, a.Z), axis = UP, r = R } }
		end
	end
	-- away between the pillars, across your view, into a pool
	local side = a.X - me.X
	local go = math.abs(a.Z - me.Z) > math.abs(side) and V(1, 0, 0) or V(0, 0, -1)
	if go.X ~= 0 and (a.X > 60 or a.X > -72 and a.X < 0) then
		go = -go
	elseif go.Z ~= 0 and a.Z < -220 then
		go = -go
	end
	local across = V(go.Z, 0, -go.X)
	if across:Dot(me - a) < 0 then
		across = -across
	end
	local floor = V(a.X, 2.35, a.Z)
	table.insert(steps, { floor + across * 5 + go * 3, UP, 26, leap = 1.4, tag = "land" })
	table.insert(steps, { floor + across * 5 + go * 34, UP, 27 })
	table.insert(steps, { V(floor.X, -4, floor.Z) + go * 52 + across * 12, UP, 34, leap = 3.5, tag = "over" })
	return path(first, steps)
end
-- between a light and the wall: what you see is his shadow, taller than the arches
function B.Shadow(a)
	local x = a.X
	return path({ V(x + 52, 2.35, -297), UP }, {
		{ V(x + 26, 2.35, -297), UP, 26 },
		{ V(x + 9, 2.35, -297), UP, 30, leap = 6 },
		{ wait = 0.5, tag = "rear" },
		{ V(x - 14, 2.35, -297), UP, 34, leap = 7 },
		{ V(x - 46, 2.35, -297), UP, 30 },
	})
end
-- pier to pier along the end wall, then over your head into the dark
function B.Arches(a, _, me)
	local dir = a.Y
	local last = math.floor(a.X / 24 + 0.5) * 24 - dir * 12
	local z = -312.35
	local hops = math.clamp(dir > 0 and math.floor((last + 12) / 24) or math.floor((132 - last) / 24), 1, 4) -- (the concrete piers only: x -12 to 132)
	local steps, x = {}, last - dir * 24 * hops
	local first = { V(x - dir * 6, 24, z), NORTH }
	table.insert(steps, { V(x, 24, z), NORTH, 24 })
	for i = 1, hops do
		table.insert(steps, { wait = 0.13, tag = "cling", look = V(dir, 0.1, 0) })
		table.insert(steps, { V(x + dir * 24 * i, 24 - i * 2, z), NORTH, 46, leap = 4, out = NORTH, tag = "hop" })
	end
	table.insert(steps, { wait = 0.4, tag = "stare", look = V(dir, -0.25, 0) })
	table.insert(steps, { V(me.X - dir * 6, -4, math.min(me.Z + 34, -270)), UP, 40, leap = 9, tag = "over" })
	return path(first, steps)
end
-- under the open grating (its underside is at 19.4), upside down, in time with you
function B.Under(a, level)
	local x, y = math.clamp(a.X - 14, -118, -96), 18.5
	return path({ V(x, y, -57), DOWN }, {
		{ V(-52, y, -57), DOWN, 16.5 },
		{ wait = 0.45, tag = "stare" },
		{ V(-22, y, -57), DOWN, 21 },
		{ V(-16, level - 2, -68), UP, 26, leap = 1, tag = "over" },
	})
end
-- along the gallery's wall at you, over the lamps
function B.Lamps(_, level)
	return path({ V(147, 34.2, -52.62), SOUTH }, {
		{ V(48, 34.2, -52.62), SOUTH, 31 },
		{ wait = 0.35, tag = "stare" },
		{ V(26, level - 1, -84), UP, 40, leap = 6, tag = "over" },
	})
end
-- over the water, straight at you, up to the rail; then gone over the roof of the tank
function B.Wheel(a, level)
	local x = a.X
	return path({ V(x + 1, level + 0.1, -178), UP }, {
		{ V(x + 1, level + 0.1, -72), UP, 35, tag = "charge" },
		{ V(x + (x > 0 and -6.5 or 6.5), math.max(level + 3, 21.6), -62.9), SOUTH, 34, leap = 1, tag = "rail" },
		{ wait = 1.15, tag = "stare", look = UP },
		{ V(x + (x > 0 and 20 or -20), 33, -86), DOWN, 38, leap = 2, tag = "over" },
	})
end
-- the lights are out: he goes over your head, along the roof
function B.Above(a, _, me)
	local z = math.clamp(me.Z + 3, -306, -60)
	if me.X < -36 then -- (the brick vaults: along the crown of the one you are under)
		local x, y = me.X < -133 and -141 or math.clamp(math.floor(me.X / 24 + 0.5) * 24, -120, -48), 37.5
		local to = me.Z > -190 and -1 or 1
		return path({ V(x, y, math.clamp(me.Z - to * 40, -308, -80)), DOWN }, {
			{ V(x, y, math.clamp(me.Z - to * 4, -308, -80)), DOWN, 15 },
			{ wait = 0.8, tag = "stare" },
			{ V(x, y, me.Z + to * 46), DOWN, 22 },
		})
	end
	return path({ V(math.clamp(me.X - 46, -146, 146), 37.95, z), DOWN }, {
		{ V(me.X - 5, 37.95, z), DOWN, 15 },
		{ wait = 0.8, tag = "stare" },
		{ V(math.clamp(me.X + 44, -146, 146), 37.95, z - 7), DOWN, 22 },
	})
end
function M.Build(id, param, level, me)
	local f = B[id]
	return f and f(param, level, me) or nil
end
M.List = B
return M
