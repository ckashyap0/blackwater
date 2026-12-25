--!nonstrict
-- (Dec 25, Ryan: 'I like how Marty swims, keep that') THE SWIMMER. You look down on the filter beds from above and walk. Two pale hands press up against the
-- black water from below, flat, as if it were glass, and then two more: he is crawling along the UNDERSIDE of the surface, upside
-- down, beside you, step for step. You stop, he stops. Then he sinks, and comes up at the edge nearest to you, only to the eyes.
-- Client only, once a run (f3a_swimmer). Nothing blocks you; he never leaves the water. Art: none (rings are native, ctx.part).
local F = require(script.Parent.Parent.F3Figure)
local B = { id = 'swimmer', kind = 'S', noSkip = true }
local V = Vector3.new
local STAGES = { Samples = true, Beds = true, Filter4 = true, Bypass = true }
local FOLLOW, KEEP = 9, 4.2 -- seconds he keeps up with you, studs he stays in from the edge

local function beds(ctx)
	if ctx._beds then return ctx._beds end
	local t = {}
	local root = ctx.find('Beds')
	for _, b in root and root:GetChildren() or {} do local w = b:FindFirstChild('Water') if w and w:IsA('BasePart') then table.insert(t, w) end end
	ctx._beds = t
	return t
end
-- (the beds stand higher than the hall floor: only from the upper walkway or the stairs can you see the water)
-- the nearest water: the part, the closest point at least KEEP in from its edge, and how far you are from its rim
local function nearest(ctx)
	local r = ctx.root()
	if not r then return nil end
	local best
	for _, w in beds(ctx) do
		local l = w.CFrame:PointToObjectSpace(r.Position)
		local hx, hz = w.Size.X / 2, w.Size.Z / 2
		local rim = V(math.max(0, math.abs(l.X) - hx), 0, math.max(0, math.abs(l.Z) - hz)).Magnitude
		if rim < 42 and l.Y > 4.5 and l.Y < 16 and (not best or rim < best.rim) then
			best = { w = w, rim = rim, top = w.Position.Y + w.Size.Y / 2, l = l,
				p = w.CFrame:PointToWorldSpace(V(math.clamp(l.X, -hx + KEEP, hx - KEEP), 0, math.clamp(l.Z, -hz + KEEP, hz - KEEP))),
				edge = w.CFrame:PointToWorldSpace(V(math.clamp(l.X, -hx + 1.6, hx - 1.6), 0, math.clamp(l.Z, -hz + 1.6, hz - 1.6))) }
		end
	end
	return best, r
end
function B.canRun(ctx)
	if not STAGES[ctx.stage()] or not ctx.alone(18) then return false end
	local n, r = nearest(ctx)
	if not n then ctx._t = nil return false end
	local v = r.AssemblyLinearVelocity
	if V(v.X, 0, v.Z).Magnitude < 3 then return false end
	ctx._t = ctx._t or os.clock()
	return os.clock() - ctx._t > 1.5
end
function B.run(ctx)
	local n, r = nearest(ctx)
	if not n then return false end
	local him = F.New('C1')
	if not him then return false end
	if not ctx.claim() then him:Destroy() return false end
	ctx.track(him.model)
	local v0 = r.AssemblyLinearVelocity
	local dir = V(v0.X, 0, v0.Z)
	dir = dir.Magnitude > .5 and dir.Unit or V(1, 0, 0)
	-- he starts behind you, deep, and catches up
	local w, top = n.w, n.top
	local pos = V(n.p.X, top, n.p.Z) - dir * 9
	local restore, over = ctx.guard(function() him:Destroy() end)
	local function bad() return over() or not ctx.alive() or ctx.busy() end
	local rings = {}
	local function ring(p)
		local c = ctx.part({ Name = 'SwimRing', Shape = Enum.PartType.Cylinder, Material = Enum.Material.Glass, Color = Color3.fromRGB(120, 132, 138), Transparency = .55,
			Size = V(.03, .8, .8), CFrame = CFrame.new(p.X, top + .02, p.Z) * CFrame.Angles(0, 0, math.pi / 2) })
		table.insert(rings, { c = c, t = os.clock() })
	end
	local function stepRings()
		for i = #rings, 1, -1 do local e = rings[i] local k = (os.clock() - e.t) / 1.5
			if k >= 1 then e.c:Destroy() table.remove(rings, i) else e.c.Size = V(.03, .8 + 4.2 * k, .8 + 4.2 * k) e.c.Transparency = .55 + .45 * k end end
	end
	local yaw = math.atan2(-dir.X, -dir.Z)
	local phase, depth, last, t0, plant = 0, 3, os.clock(), os.clock(), -1
	him:Show()
	ctx.sound('lap', pos, .5, .6, 4)
	while os.clock() - t0 < FOLLOW do
		if bad() then restore() return true end
		local t = os.clock() local dt = math.min(t - last, 1 / 20) last = t
		local q = nearest(ctx)
		if not q or q.w ~= w then break end
		local goal = V(q.p.X, top, q.p.Z)
		local before = pos
		pos = pos:Lerp(goal, 1 - math.exp(-dt * 2.6))
		local move = pos - before
		local speed = move.Magnitude / math.max(dt, 1e-3)
		if speed > 1 then local want = math.atan2(-move.X, -move.Z) yaw += math.atan2(math.sin(want - yaw), math.cos(want - yaw)) * (1 - math.exp(-dt * 6)) end
		phase += speed * dt / (F.Stride or 2.65)
		depth += (((t - t0) < FOLLOW - 1.2 and 0 or 3.4) - depth) * (1 - math.exp(-dt * 1.8))
		-- the surface is his floor, seen from the other side: his palms and knees come through it, the rest is a shape in the dark
		him:Cycle('C', phase):Turn('Head', 'X', -20)
		him:Place(CFrame.new(pos + V(0, .3 - depth, 0)) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0, 0, math.pi))
		local k = math.floor(phase * 4)
		if k ~= plant and speed > .8 and depth < 1 then
			plant = k
			local side = CFrame.Angles(0, yaw, 0)
			ring(pos + side:VectorToWorldSpace(V((k % 2 == 0 and 1 or -1) * 1.2, 0, -1.6)))
			if k % 2 == 0 then ctx.sound('lap', pos, .16, 1.25, 2) end
		end
		stepRings()
		task.wait()
	end
	him:Show(false)
	-- nothing, long enough to think it is over
	local q0 = os.clock()
	while os.clock() - q0 < 2.4 do if bad() then restore() return true end stepRings() task.wait() end
	local q = nearest(ctx)
	if q and q.w == w then
		local e = V(q.edge.X, top, q.edge.Z)
		local me = ctx.root()
		local flat = me and V(me.Position.X - e.X, 0, me.Position.Z - e.Z) or -dir
		local cf = CFrame.lookAlong(e - V(0, 9, 0), flat.Magnitude > .1 and flat.Unit or -dir)
		him:Pose('W1'):Place(cf):Show()
		ctx.sound('drip', e, .5, .7, 3)
		local up, s0 = 0, os.clock()
		while os.clock() - s0 < 6 do
			if bad() then restore() return true end
			local x = os.clock() - s0
			up = 3.2 * F.Smoother(x / 1.9)
			him:Pose('W1'):Turn('Head', 'Z', 16 * F.Smoother((x - 2.4) / 1.2)):Place(cf + V(0, up, 0))
			stepRings()
			if x > 2.2 and ctx.lookingAt(e + V(0, 1, 0), .9) then break end
			task.wait()
		end
		task.wait(.9)
		local at, d0 = him.at, os.clock()
		while os.clock() - d0 < .55 and not bad() do local k = (os.clock() - d0) / .55 him:Place(at - V(0, 6 * k * k, 0)) task.wait() end
		ring(e) ctx.sound('lap', e, .7, .55, 3)
		him:Show(false)
		local z0 = os.clock() while os.clock() - z0 < 1.6 and not over() do stepRings() task.wait() end
	end
	restore()
	return true
end
return B
