--!nonstrict
-- (Dec 25, Ryan: 'I need that level of creativity ... be abstract') THE HUSH. Alone in the hall, time stops. Every sound sinks
-- away, the dust stands still, drops of water hang in the air where they were falling. Only one thing still moves: Marty lets
-- go of the roof and SWIMS down to you through the stopped air, slowly, and stops with his face in front of yours. Then time
-- comes back all at once: every drop falls, and he is torn back up into the roof. Client only, once a run (f3a_hush), noSkip.
-- He never touches you and nothing blocks you: walk away and he follows your face. A hunt, a cut or going down restores all.
-- Art: none (native glass drops, ctx.part). Safety: one slow fade in, one snap back; no flashes.
local SoundService = game:GetService('SoundService')
local Lighting = game:GetService('Lighting')
local F = require(script.Parent.Parent.F3Figure)
local B = { id = 'hush', kind = 'S', noSkip = true }
local V = Vector3.new
local STAGES = { Samples = true, Beds = true, Filter4 = true }
local HALL = { x = 140, z0 = -270, z1 = -110, y = -292.5 }
local DROPS, SWIM, FACE = 70, 7.5, 4.6 -- how many drops, seconds he swims, studs he stops from your eyes

local function inHall(ctx)
	local r = ctx.root()
	if not r then return false end
	ctx._off = ctx._off or F.Offset(ctx.floor)
	local p = r.Position - ctx._off
	return math.abs(p.X) < HALL.x and p.Z > HALL.z0 and p.Z < HALL.z1 and math.abs(p.Y - (HALL.y + 3)) < 2.5, r
end
-- open air between a point over you and your eyes: nothing for him to swim through
local function clearAir(ctx, a, b)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { ctx.player.Character }
	-- never through the pipe rack down the middle of the hall, and with room for his whole body
	local xa, xb = a.X - ctx._off.X, b.X - ctx._off.X
	if math.abs(xa) < 18 or math.abs(xb) < 18 or xa * xb < 0 then return false end
	return workspace:Spherecast(a + V(0, 1, 0), 2.2, b - a, rp) == nil
end
local function start(ctx)
	ctx._off = ctx._off or F.Offset(ctx.floor) -- (run gets a fresh ctx: found by Chinmay's agent in a playtest)
	local cam = workspace.CurrentCamera
	if not cam then return nil end
	local eye = cam.CFrame.Position
	local look = cam.CFrame.LookVector
	look = V(look.X, 0, look.Z)
	if look.Magnitude < .1 then return nil end
	look = look.Unit
	for _, a in { 0, 20, -20, 40, -40 } do
		local d = CFrame.Angles(0, math.rad(a), 0):VectorToWorldSpace(look)
		for _, up in { 26, 20, 15 } do
			local p = eye + d * 26 + V(0, up, 0)
			if clearAir(ctx, eye + V(0, .5, 0), p) then return p end
		end
	end
	return nil
end
function B.canRun(ctx)
	if not STAGES[ctx.stage()] or ctx.attr('HallPower') == 0 then return false end
	if not inHall(ctx) then ctx._t = nil return false end
	ctx._t = ctx._t or os.clock()
	if os.clock() - ctx._t < 12 or not ctx.alone(22) or not ctx.free() then return false end
	local p = ctx.player
	if p:GetAttribute('EHActiveInteraction') ~= nil or p:GetAttribute('EHHiding') ~= nil then return false end
	return start(ctx) ~= nil
end
function B.run(ctx)
	local from = start(ctx)
	local cam = workspace.CurrentCamera
	if not from or not cam then return false end
	local him = F.New('KI1')
	if not him then return false end
	if not ctx.claim() then him:Destroy() return false end
	ctx.track(him.model)
	local player = ctx.player
	-- the world's sound and dust
	local snd, dust, seen = {}, {}, {}
	local function grab(root)
		for _, s in root:GetDescendants() do
			if s:IsA('Sound') and not seen[s] and s.Playing and s.Volume > 0 and not (player.Character and s:IsDescendantOf(player.Character)) then
				seen[s] = true
				table.insert(snd, { s = s, v = s.Volume, w = s.Volume })
			end
		end
	end
	grab(ctx.floor) grab(SoundService)
	for _, e in ctx.floor:GetDescendants() do if e:IsA('ParticleEmitter') then table.insert(dust, { e = e, t = e.TimeScale > 0 and e.TimeScale or 1 }) end end
	local cc = ctx.track(Instance.new('ColorCorrectionEffect'))
	cc.Name = 'F3Hush' cc.Parent = Lighting
	local ring = ctx.sound('drone', nil, 0, .45, 30)
	if ring then ring.Looped = true end
	local drops = {}
	local function world(k) -- 0 = time runs, 1 = it stands
		for _, e in snd do
			if not e.skip and e.s.Parent then
				if math.abs(e.s.Volume - e.w) > 1e-3 then e.skip = true else e.w = e.v * (1 - k) e.s.Volume = e.w end
			end
		end
		for _, e in dust do if e.e.Parent then e.e.TimeScale = e.t * (1 - k) end end
		cc.Saturation = -.62 * k cc.Contrast = .12 * k cc.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(196, 212, 226), k)
		if ring then ring.Volume = .12 * k end
		for _, d in drops do if d.p.Parent then d.p.Transparency = 1 - .72 * k end end
	end
	local restore, over = ctx.guard(function()
		world(0)
		for _, e in dust do if e.e.Parent then e.e.TimeScale = e.t end end
		for _, e in snd do if e.s.Parent and not e.skip then e.s.Volume = e.v end end
		if ring then ring:Destroy() end
		cc:Destroy() him:Destroy()
	end)
	local function bad() return over() or not ctx.alive() or ctx.busy() end
	-- the drops: where they were in the air, each one a little stretched by its fall
	local rng = ctx.rng
	local r0 = ctx.root()
	local base = r0 and r0.Position - V(0, 3, 0) or cam.CFrame.Position - V(0, 5, 0)
	for i = 1, DROPS do
		local a, d = rng:NextNumber(0, math.pi * 2), 2.5 + 20 * math.sqrt(rng:NextNumber())
		local s = rng:NextNumber(.05, .13)
		local p = ctx.part({ Name = 'HushDrop', Shape = Enum.PartType.Ball, Material = Enum.Material.Glass, Color = Color3.fromRGB(214, 226, 232), Reflectance = .2,
			Size = V(s, s, s), Transparency = 1, Position = base + V(math.cos(a) * d, rng:NextNumber(.4, 13), math.sin(a) * d) })
		drops[i] = { p = p, y = base.Y }
	end
	local function ramp(f, a, b, sec) local t0 = os.clock() while os.clock() - t0 < sec do if bad() then return false end f(a + (b - a) * F.Smooth((os.clock() - t0) / sec)) task.wait() end f(b) return true end
	local function hold(sec) local t0 = os.clock() while os.clock() - t0 < sec do if bad() then return false end task.wait() end return true end

	if not (ramp(world, 0, 1, 1.1) and hold(2.2)) then restore() return true end
	-- he lets go of the roof. He does not fall.
	ctx.sound('creak', from, .55, .4, 4)
	local flat0 = cam.CFrame.Position - from
	local head, vel, phase = from, V(0, 0, 0), 0
	local t0, last = os.clock(), os.clock()
	local arrived, rot = false, CFrame.lookAlong(V(0, 0, 0), flat0.Unit)
	him:Cycle('C', 0):PlaceHead(from, rot):Show()
	while true do
		if bad() then restore() return true end
		local t = os.clock()
		local dt = math.min(t - last, 1 / 20) last = t
		local eye = cam.CFrame.Position
		local look = V(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
		look = look.Magnitude > .05 and look.Unit or V(0, 0, -1)
		-- a stroke pulls him forward, then he glides: that is what makes it swimming
		local stroke = .35 + 1.3 * math.max(0, math.sin(phase * 2 * math.pi)) ^ 1.5
		phase += dt * (.42 + .1 * (t - t0) / SWIM)
		-- his FACE stops in front of your eyes
		local want = eye + look * FACE + V(0, -.1, 0)
		local d = want - head
		local speed = math.max(d.Magnitude / math.max(SWIM - (t - t0), .8), 1.2) * stroke
		vel = vel:Lerp(d.Magnitude > .01 and d.Unit * math.min(speed, d.Magnitude * 2.4) or V(0, 0, 0), 1 - math.exp(-dt * 5))
		head += vel * dt
		-- the last few studs he rolls right over, so he meets you hanging upside down in nothing
		local near = F.Smoother(1 - (d.Magnitude - 2) / 13)
		local to = eye - head
		local swim = CFrame.lookAlong(V(0, 0, 0), to.Magnitude > .1 and to.Unit or -look) * CFrame.Angles(0, 0, math.rad(9 * math.sin(phase * 2 * math.pi)))
		local flat = V(to.X, 0, to.Z)
		local hang = CFrame.lookAlong(V(0, 0, 0), flat.Magnitude > .1 and flat.Unit or -look) * CFrame.Angles(0, 0, math.pi)
		rot = swim:Lerp(hang, near)
		him:Cycle('C', phase):Turn('Head', 'X', 14 * (1 - near)):Blend('D1', near):PlaceHead(head, rot)
		-- the drops tremble as he passes through them
		for _, e in drops do
			local q = e.p.Position - head
			if q.Magnitude < 4 and q.Magnitude > .05 then e.p.Position += q.Unit * dt * (4 - q.Magnitude) * .5 end
		end
		if d.Magnitude < .5 or t - t0 > SWIM + 3 then arrived = true break end
		task.wait()
	end
	-- face to face, dead still, then his head goes over slowly
	local hold0 = os.clock()
	ctx.sound('gasp', nil, .22, .5, 3)
	while arrived and os.clock() - hold0 < 2.1 do
		if bad() then restore() return true end
		him:Mix('D1', 'D2', F.Smoother((os.clock() - hold0 - .5) / 1.3)):PlaceHead(head, rot)
		task.wait()
	end
	local at = him.at
	-- time comes back
	ctx.sound('clunk', nil, 1.1, .32, 4)
	ctx.sound('crawl', him:Head().Position, .9, .6, 4)
	task.spawn(function()
		local s0 = os.clock()
		while os.clock() - s0 < .3 and him.model.Parent do
			local k = (os.clock() - s0) / .3
			him:Mix('D2', 'H1', k):Place(at + V(0, 52 * k * k, 0))
			task.wait()
		end
		him:Destroy()
	end)
	world(0)
	for _, e in drops do e.p.Transparency = .28 e.v = 0 end
	local s0 = os.clock()
	last = s0
	while os.clock() - s0 < .9 do
		local t = os.clock() local dt = math.min(t - last, 1 / 20) last = t
		for _, e in drops do if e.p.Parent and e.p.Position.Y > e.y then e.v += 90 * dt e.p.Position -= V(0, e.v * dt, 0) else e.p.Transparency = 1 end end
		task.wait()
	end
	ctx.sound('drip', base, .9, .8, 3)
	for i = 0, 3 do task.delay(.35 + i * .3, function() if ctx.alive() then ctx.sound('clunk', from + V(i * 9, 14, 0), .7 - i * .13, .5, 3) end end) end
	task.wait(.5)
	restore()
	return true
end
return B
