--!nonstrict
-- THE RUNS OF FLOOR 2 (R108: Shower, Above and Shot; the older ones are in ServerStorage.BW_ScriptBackups.BackupR108). Each one is a PATH: points on real surfaces with the way out of the surface, and how he gets to the next (crawl, leap, wait).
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
-- the chlorine room is dark and the shower is running: along the back wall, sideways over the top of the stall, and down the drain head first
function B.Shower()
	return path({ V(167.4, 13.8, -150.1), SOUTH }, {
		{ V(162.6, 12.6, -150.1), SOUTH, 9, tag = "rip" },
		{ V(161.2, 10.15, -152), UP, 7 },
		{ V(161.2, 10.15, -153.5), UP, 5 },
		{ wait = 0.12, tag = "over it", look = V(-1, -0.4, 0) },
		{ V(158.5, 1.4, -153.1), SOUTH, 23, leap = 0.9, tag = "drain" },
		{ V(158.5, -8, -153.1), SOUTH, 26, leap = 0.05, tag = "gone" },
	})
end
-- the last gate is thrown up and the lights are out: he runs over your head along the roof and does not stop
function B.Above(_, _, me)
	local z = math.clamp(me.Z + 3, -306, -60)
	if me.X < -36 then -- (the brick vaults: along the crown of the one you are under)
		local x, y = me.X < -133 and -141 or math.clamp(math.floor(me.X / 24 + 0.5) * 24, -120, -48), 37.5
		local to = me.Z > -190 and -1 or 1
		return path({ V(x, y, math.clamp(me.Z - to * 44, -308, -80)), DOWN }, {
			{ wait = 0.9, look = V(0, 0, to) },
			{ V(x, y, math.clamp(me.Z + to * 46, -308, -80)), DOWN, 31, tag = "run" },
		})
	end
	return path({ V(math.clamp(me.X - 46, -146, 146), 37.95, z), DOWN }, {
		{ wait = 0.9, look = V(1, 0, 0) },
		{ V(math.clamp(me.X + 48, -146, 146), 37.95, z - 5), DOWN, 31, tag = "run" },
	})
end
-- off one pillar, off the next, and past your shoulder at full speed. a = the second pillar, me = where that player stands, bare = pillars with something on them
local NoPool = require(script.Parent.Parent.Config.Level2).NoPool
local function clear(p, q, but, too) -- (no pillar in the way from p to q)
	local d = V(q.X - p.X, 0, q.Z - p.Z)
	for x = -12, 132, 24 do
		for z = -100, -292, -24 do
			local c = V(x - p.X, 0, z - p.Z)
			local u = math.clamp(c:Dot(d) / d:Dot(d), 0, 1)
			if (c - d * u).Magnitude < 2.35 and not (but and math.abs(but.X - x) < 1 and math.abs(but.Z - z) < 1) and not (too and math.abs(too.X - x) < 1 and math.abs(too.Z - z) < 1) then
				return false
			end
		end
	end
	return true
end
local function same(p, q) -- (on one side of the baffle wall)
	return (p.X > 36) == (q.X > 36) and q.X > -34
end
function B.Shot(a, _, me, bare)
	bare = bare or ""
	local b = V(a.X, 0, a.Z)
	local q = V(me.X, 0, me.Z)
	if not same(q, b) then
		return nil
	end
	local d = (q - b).Unit
	local right = V(-d.Z, 0, d.X)
	for _, side in { 1, -1 } do -- (his way out is behind you, into a pool)
		-- the first pillar: farther off, on the other side
		local first, wide = nil, 3
		for x = -12, 132, 24 do
			for z = -100, -292, -24 do
				local c = V(x, 0, z)
				local w = -(c - b):Dot(right) * side
				if x ~= 36 and (c - b).Magnitude > 20 and (c - b).Magnitude < 40 and (c - q).Magnitude > (b - q).Magnitude + 3 and w > wide and not string.find(bare, ";" .. x .. "," .. z .. ";", 1, true) and clear(c, b, c, b) then -- (he may come over the baffle wall: he is higher than it)
					first, wide = c, w
				end
			end
		end
		local s = q + right * side * 1.95
		if first and clear(b, s, b) then
			local pool, far = nil, 24
			for x = -120, 120, 24 do
				for z = -88, -280, -24 do
					local c = V(x, 0, z)
					local e = c - s
					if NoPool[x .. "," .. z] == nil and x ~= 48 and same(q, c) and e:Dot(d) > 5 and e.Magnitude > 9 and (s + d * 20 - c).Magnitude < far and clear(s, c) then
						pool, far = c, (s + d * 20 - c).Magnitude
					end
				end
			end
			if pool then
				local n1, n2 = (b - first).Unit, ((first - b).Unit + d).Unit
				local p1, p2 = first + n1 * R, b + n2 * R
				return path({ p1 + UP * 24.5, n1, round = { c = first, axis = UP, r = R } }, {
					{ p1 + UP * 18.5, n1, 15 },
					{ p2 + UP * 10.5, n2, 56, leap = 1.6, tag = "hop", round = { c = b, axis = UP, r = R } },
					{ wait = 0.06, tag = "cling", look = (d + V(0, -0.3, 0)).Unit },
					{ s + UP * 5.6, UP, 62, leap = 0.7, tag = "past" },
					{ pool - UP * 4, UP, 50, leap = 1.2, tag = "over" },
				})
			end
		end
	end
	return nil
end
function M.Build(id, param, level, me, bare)
	local f = B[id]
	return f and f(param, level, me, bare) or nil
end
M.List = B
return M
