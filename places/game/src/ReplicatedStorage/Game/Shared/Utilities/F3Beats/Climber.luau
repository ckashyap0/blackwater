--!nonstrict
-- (Dec 25, Ryan: 'maybe he can climb on the roof for some things') THE CLIMBER. Far across the hall something the size of a man goes
-- up the bare wall, on its hands and feet, in short rushes. It reaches the roof and does not stop: it comes across the roof,
-- upside down, straight over your head, and the lamps you hear it pass creak one after another. Then the roof is quiet.
-- Client only, once a run (f3a_climber). Never near you, never lower than the roof on your side. Art: none.
local F = require(script.Parent.Parent.F3Figure)
local B = { id = 'climber', kind = 'S', noSkip = true }
local V = Vector3.new
local STAGES = { Samples = true, Beds = true, Filter4 = true, Bypass = true }
-- the two long walls (authored space), and the strips between the roof trusses, so he never crawls through steel
local WALL_X, BAYS = 149.45, { -105, -130, -155, -180, -205, -230, -255 }
local Y0, ROOF = -288.5, -238.5
local UP, OVER = 13, 21 -- studs a second

local function hall(ctx)
	local r = ctx.root()
	if not r then return nil end
	ctx._off = ctx._off or F.Offset(ctx.floor)
	local p = r.Position - ctx._off
	if math.abs(p.X) < 148 and p.Z > -278 and p.Z < -84 and p.Y < -270 then return p, r end
	return nil
end
local function ray(ctx, from, dir)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { ctx.floor }
	return workspace:Raycast(from, dir, rp)
end
-- how far what is on the wall stands out here (a pipe: he goes over it), nil = no wall (a doorway) or too much
local function bump(ctx, a, out, y)
	local h = ray(ctx, V(a.X, y, a.Z) + out * 7, -out * 8.5)
	if not h then return nil end
	local d = (h.Position - a):Dot(out)
	return d < 4.5 and math.max(d, 0) or nil
end
-- a strip of wall you are looking at, 45 to 150 studs off, in the bay nearest to you
local function pick(ctx)
	local p = hall(ctx)
	local cam = workspace.CurrentCamera
	if not (p and cam) then return nil end
	local eye, look = cam.CFrame.Position, cam.CFrame.LookVector
	local best, bd
	for side = -1, 1, 2 do
		for _, z in BAYS do
			local a = V(side * WALL_X, 0, z) + ctx._off
			local y0 = z == -180 and -279 or Y0 -- (over the doorway)
			local d = a + V(0, y0 + 12, 0) - eye
			local off = math.abs(z - p.Z)
			if d.Magnitude > 45 and d.Magnitude < 150 and look:Dot(d.Unit) > .9 and off < 40 and (not bd or off < bd) then
				local out = V(-side, 0, 0)
				local ok = true
				for y = y0, ROOF - 3, 4 do if not bump(ctx, a, out, y + ctx._off.Y) then ok = false break end end
				local from = a + V(0, y0 + 14, 0) + out * 5
				local seen = ray(ctx, eye, from - eye)
				if ok and not seen then best, bd = { a = a, out = out, y0 = y0 + ctx._off.Y }, off end
			end
		end
	end
	return best
end
function B.canRun(ctx)
	if not STAGES[ctx.stage()] or ctx.attr('HallPower') == 0 or not ctx.alone(20) then return false end
	if not hall(ctx) then return false end
	if os.clock() - (ctx._last or 0) < 1 then return false end
	ctx._last = os.clock()
	ctx._pick = pick(ctx)
	return ctx._pick ~= nil
end
function B.run(ctx)
	local w = ctx._pick or pick(ctx)
	if not w then return false end
	local him = F.New('C1')
	if not him then return false end
	if not ctx.claim() then him:Destroy() return false end
	ctx.track(him.model)
	local restore, over = ctx.guard(function() him:Destroy() end)
	local function bad() return over() or not ctx.alive() or ctx.busy() end
	local roof = ROOF + ctx._off.Y
	local y, phase, last, beat, lift = w.y0, 0, os.clock(), -1, 0
	local up = V(0, 1, 0)
	local function tick(p, vol) local k = math.floor(phase * 2) if k ~= beat then beat = k ctx.sound(k % 2 == 0 and 'clunk' or 'creak', p, vol, k % 2 == 0 and .55 or .9, 2) end end
	ctx.sound('clunk', w.a + V(0, y, 0), 1, .5, 3)
	him:Show()
	-- up the wall in rushes: he goes, stops dead with his head turned over his shoulder, goes again
	local rush, rest, t0 = 1.1, .55, os.clock()
	while y < roof - 4 do
		if bad() then restore() return true end
		local t = os.clock() local dt = math.min(t - last, 1 / 20) last = t
		local c = (t - t0) % (rush + rest)
		local k = c < rush and math.min(c / .12, 1, (rush - c) / .16) or 0
		y += UP * k * dt
		phase += UP * k * dt / (F.Stride or 2.65)
		-- his body rides over whatever is bolted to the wall
		local want = 0
		for dy = -2, 4, 2 do want = math.max(want, bump(ctx, w.a, w.out, y + dy) or 0) end
		lift += (want - lift) * (1 - math.exp(-dt * 9))
		local p = V(w.a.X, y, w.a.Z) + w.out * lift
		him:Cycle('C', phase)
		if k == 0 then him:Turn('Head', 'Y', 70 * F.Smooth((c - rush) / .12)) end
		-- hands on the wall: out of the wall is his up, the roof is his front
		him:Place(CFrame.fromMatrix(p, up:Cross(w.out), w.out))
		if k > 0 then tick(p, .7) end
		task.wait()
	end
	-- over the corner and out across the roof, over your head and on
	local r = ctx.root()
	if not r then restore() return true end
	-- straight along the bay between two trusses: the bay nearest to you
	local a = V(w.a.X, roof, w.a.Z) + w.out * 3
	local dir = w.out
	local len = math.abs(r.Position.X - a.X) + 55
	local gone, turn0 = 0, os.clock()
	local wallF = CFrame.fromMatrix(V(w.a.X, y, w.a.Z) + w.out * lift, up:Cross(w.out), w.out)
	local down = V(0, -1, 0)
	local roofF = function(p) return CFrame.fromMatrix(p, dir:Cross(down), down) end
	while gone < len do
		if bad() then restore() return true end
		local t = os.clock() local dt = math.min(t - last, 1 / 20) last = t
		local u = F.Smoother((t - turn0) / .45)
		local v = OVER * (u < 1 and .4 or 1)
		gone += v * dt
		phase += v * dt / (F.Stride or 2.65)
		local p = a + dir * gone
		if gone > 20 and math.abs(p.X - ctx._off.X) > 145 then break end
		him:Cycle('K', phase):Place(wallF:Lerp(roofF(p), u))
		local near = (V(p.X - r.Position.X, 0, p.Z - r.Position.Z)).Magnitude
		tick(p, .35 + .75 * math.clamp(1 - near / 50, 0, 1))
		task.wait()
	end
	him:Show(false)
	task.wait(1.1)
	if ctx.alive() then ctx.sound('creak', a + dir * gone, .5, .4, 4) end
	restore()
	return true
end
return B
