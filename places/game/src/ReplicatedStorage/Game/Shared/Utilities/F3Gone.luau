--!nonstrict
-- HOW HE LEAVES (Dec 27 R75, Ryan: 'make the poof more realistic when he disappears'). Client only. No smoke burst any more.
-- A man who is gone went somewhere. So: he turns and sprints out of your sight, behind the nearest thing that hides him, and you hear
-- him go on. Only where there is nothing to run behind does the light fail for one breath, and he is not there when it is back.
--   Gone.Path(at, floor, far)   the nearest place on a straight line from `at` that your eyes cannot reach (nil = none)
--   Gone.Clear(p, y)            the floor under p if it is level with y and a man fits there
--   Gone.Hidden(p)              true when nothing of a man standing at p can be seen from your camera
--   Gone.Go(him, floor, speed, alive)   he leaves: behind something, or on into the dark until you lose him, or (boxed in) the light fails
--   Gone.Run(him, to, speed, alive)   a F3Figure sprints there. Yields. alive() false = stop at once
--   Gone.Blink(at)              one breath of dark (never two within a second), the air closing where he stood, dust coming down
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local Lighting = game:GetService('Lighting')
local Debris = game:GetService('Debris')
local U = script.Parent
local V = Vector3.new
local M = {}
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude rp.RespectCanCollide = true
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude op.RespectCanCollide = true
local function people()
	local ex = { workspace.CurrentCamera }
	for _, p in Players:GetPlayers() do if p.Character then table.insert(ex, p.Character) end end
	return ex
end
local function refresh() local ex = people() rp.FilterDescendantsInstances = ex op.FilterDescendantsInstances = ex end
M.Refresh = refresh -- (call it once before a batch of Clear / Hidden with keep = true)
local function flat(v) return V(v.X, 0, v.Z) end
-- something you cannot see through between two points
local function blocked(a, b)
	for _ = 1, 6 do
		local d = b - a
		if d.Magnitude < .5 then return false end
		local h = workspace:Raycast(a, d, rp)
		if not h then return false end
		if h.Instance.Transparency < .5 then return true end
		a = h.Position + d.Unit * .2
	end
	return true
end
function M.Clear(p, y, keep)
	if not keep then refresh() end
	local h = workspace:Raycast(V(p.X, y + 5, p.Z), V(0, -7, 0), rp)
	if not h or math.abs(h.Position.Y - y) > .7 then return nil end
	for _, x in workspace:GetPartBoundsInBox(CFrame.new(p.X, h.Position.Y + 3.3, p.Z), V(2.2, 5, 2.2), op) do if x ~= h.Instance then return nil end end
	return h.Position
end
function M.Hidden(p, keep)
	if not keep then refresh() end
	local c = workspace.CurrentCamera.CFrame.Position
	return blocked(c, p + V(0, 5.2, 0)) and blocked(c, p + V(0, 2.4, 0))
end
-- outside your picture altogether
function M.Aside(p)
	local cf = workspace.CurrentCamera.CFrame
	local look, to = flat(cf.LookVector), flat(p - cf.Position)
	return look.Magnitude > .1 and to.Magnitude > .1 and look.Unit:Dot(to.Unit) < .5
end
-- every place round `at` that he can run to in a straight line and be out of sight: { p, dir, d }. n directions
function M.Ends(at, far, n, view)
	refresh()
	local list = {}
	local spin = math.random() * 360
	for k = 0, n - 1 do
		local dir = CFrame.Angles(0, math.rad(spin + k * 360 / n), 0).LookVector
		for d = 2.5, far, 2.5 do
			local g = M.Clear(at + dir * d, at.Y, true)
			if not g then break end
			if d >= 5 and (M.Hidden(g, true) or view and M.Aside(g)) then table.insert(list, { p = g, dir = dir, d = d }) break end
		end
	end
	return list
end
function M.Path(at, _, far)
	local toYou = flat(workspace.CurrentCamera.CFrame.Position - at)
	toYou = toYou.Magnitude > .1 and toYou.Unit or V(0, 0, 1)
	local best = nil
	for _, e in M.Ends(at, far or 27, 20) do if e.dir:Dot(toYou) < .6 and (not best or e.d < best.d) then best = e end end
	return best and best.p
end
-- the longest clear run away from you
local function away(at)
	refresh()
	local toYou = flat(workspace.CurrentCamera.CFrame.Position - at)
	toYou = toYou.Magnitude > .1 and toYou.Unit or V(0, 0, 1)
	local best, bd = nil, 9
	for k = 0, 15 do
		local dir = CFrame.Angles(0, math.rad(k * 22.5), 0).LookVector
		if dir:Dot(toYou) < .1 then
			local last = nil
			for d = 3, 42, 3 do local g = M.Clear(at + dir * d, at.Y, true) if not g then break end last = g end
			local d = last and (last - at).Magnitude or 0
			if d > bd then best, bd = last, d end
		end
	end
	return best
end
function M.Go(him, floor, speed, alive)
	local at = him.at.Position
	local to = him.at.UpVector.Y > .7 and (M.Path(at, floor, 27) or away(at)) or nil
	if to then return M.Run(him, to, speed or 38, alive) end
	M.Blink(him:Head().Position)
	local t = os.clock()
	while os.clock() - t < .08 do RunService.RenderStepped:Wait() end
	return true
end
function M.Run(him, to, speed, alive)
	local F, Steps = require(U.F3Figure), require(U.MartyRunSteps)
	local at = him.at.Position
	local d = flat(to - at)
	if d.Magnitude < .5 then return true end
	local dir, left = d.Unit, d.Magnitude
	local phase, v, last = math.random(), 0, os.clock()
	local from = him.at
	local t0 = os.clock()
	while left > 0 do
		RunService.RenderStepped:Wait()
		if alive and not alive() then return false end
		local t = os.clock()
		local dt = math.min(t - last, 1 / 20) last = t
		v += (speed - v) * (1 - math.exp(-dt * 11))
		local go = math.min(v * dt, left)
		left -= go at += dir * go
		local b = phase
		phase += go / F.RunStride
		-- he turns as he starts, he does not spin on the spot
		local rot = from.Rotation:Lerp(CFrame.lookAlong(Vector3.zero, dir), F.Smooth((t - t0) / .2))
		him:Run(phase):Place(rot * CFrame.Angles(math.rad(-7), 0, 0) + at)
		-- the light that let you see him stays with you: the further he is, the less of him there is
		local far = (workspace.CurrentCamera.CFrame.Position - at).Magnitude
		if him.light then him.light.CFrame = CFrame.new(him:Head().Position - dir * 2.5 + V(0, 1, 0)) him.lamp.Brightness = math.min(him.lamp.Brightness, 2.2 * math.clamp(1 - (far - 13) / 17, 0, 1)) end
		if far > 46 then break end
		if Steps.Contact(b, phase, 2) then Steps.Strike(at, V(-dir.Z, 0, dir.X), phase, math.min((workspace.CurrentCamera.CFrame.Position - at).Magnitude, 24)) end
	end
	-- out of sight, and still running
	for i = 1, 4 do task.delay(i * .17, function() Steps.Strike(at + dir * 5 * i, V(-dir.Z, 0, dir.X), i / 2, 24 + 8 * i) end) end
	return true
end
local blinkAt = -9
function M.Blink(at)
	local p = Instance.new('Attachment')
	p.WorldPosition = at p.Parent = workspace.Terrain
	Debris:AddItem(p, 4)
	pcall(function() require(U.MartyFear).Cue('whoosh', { at = at, vol = 1.5, speed = .82, near = 12, far = 90, life = 1.4, muffle = false }) end)
	-- what his going shook loose: a little dust, falling, lit only by what is there
	pcall(function()
		local e = Instance.new('ParticleEmitter')
		e.Texture = require(U.Parent.Config.FX).Textures.Mist
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 3.4) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.15, .84), NumberSequenceKeypoint.new(1, 1) })
		e.Color = ColorSequence.new(Color3.fromRGB(120, 124, 120)) e.LightInfluence = 1
		e.Lifetime = NumberRange.new(1.6, 2.6) e.Speed = NumberRange.new(.4, 1.6) e.SpreadAngle = Vector2.new(180, 180) e.Acceleration = V(0, -.7, 0) e.Drag = 1.5
		e.Rotation = NumberRange.new(0, 360) e.RotSpeed = NumberRange.new(-14, 14) e.Rate = 0 e.Parent = p
		e:Emit(5)
	end)
	if os.clock() - blinkAt < 1 then return end
	blinkAt = os.clock()
	local cc = Instance.new('ColorCorrectionEffect')
	cc.Name = 'F3Gone' cc.Brightness = 0 cc.Parent = Lighting
	task.spawn(function()
		local t0 = os.clock()
		while true do
			local a = os.clock() - t0
			if a > .62 then break end
			local S = require(U.F3Figure).Smooth
			cc.Brightness = a < .2 and -S(a / .07) or -(1 - S((a - .2) / .42)) -- (down on a slope too: a cut to black is a flash)
			RunService.RenderStepped:Wait()
		end
		cc:Destroy()
	end)
end
-- a copy of him standing at cf leaves by himself (for whoever has already taken his own body away). Never yields
function M.Leave(cf, floor)
	task.spawn(function()
		local him = require(U.F3Figure).New('S2')
		if not him then return end
		him:Place(cf):Show()
		local t0 = os.clock()
		pcall(M.Go, him, floor, 36, function() return os.clock() - t0 < 2.4 end)
		him:Destroy()
	end)
	return true
end
return M
