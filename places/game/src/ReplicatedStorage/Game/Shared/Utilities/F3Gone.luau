--!nonstrict
-- HOW HE LEAVES (Dec 27 R75, Ryan: 'make the poof more realistic when he disappears'). Client only. No smoke burst any more.
-- A man who is gone went somewhere. So: he turns and sprints out of your sight, behind the nearest thing that hides him, and you hear
-- him go on. Only where there is nothing to run behind does the light fail for one breath, and he is not there when it is back.
--   Gone.Path(at, floor, far)   the nearest place on a straight line from `at` that your eyes cannot reach (nil = none)
--   Gone.Clear(p, y)            the floor under p if it is level with y and a man fits there
--   Gone.Hidden(p)              true when nothing of a man standing at p can be seen from your camera
--   Gone.Go(him, floor, speed, alive)   he leaves: behind something, or on into the dark until you lose him, or (boxed in) the light fails
--   Gone.Run(him, to, speed, alive)   a F3Figure sprints there. Yields. alive() false = stop at once
--   Gone.Out(him, o)            (R77) he leaves by himself and is only removed once you cannot see him. Never yields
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
-- (wide: how much room, 2.2 for a man on his feet, 4.4 on all fours)
function M.Clear(p, y, keep, wide)
	if not keep then refresh() end
	local h = workspace:Raycast(V(p.X, y + 5, p.Z), V(0, -7, 0), rp)
	if not h or math.abs(h.Position.Y - y) > .7 then return nil end
	for _, x in workspace:GetPartBoundsInBox(CFrame.new(p.X, h.Position.Y + 3.3, p.Z), V(wide or 2.2, 5, wide or 2.2), op) do if x ~= h.Instance then return nil end end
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
function M.Ends(at, far, n, view, wide)
	refresh()
	local list = {}
	local spin = math.random() * 360
	for k = 0, n - 1 do
		local dir = CFrame.Angles(0, math.rad(spin + k * 360 / n), 0).LookVector
		for d = 2.5, far, 2.5 do
			local g = M.Clear(at + dir * d, at.Y, true, wide)
			if not g then break end
			if d >= 5 and (M.Hidden(g, true) or view and M.Aside(g)) then table.insert(list, { p = g, dir = dir, d = d }) break end
		end
	end
	return list
end
function M.Path(at, _, far, wide)
	local toYou = flat(workspace.CurrentCamera.CFrame.Position - at)
	toYou = toYou.Magnitude > .1 and toYou.Unit or V(0, 0, 1)
	local best = nil
	for _, e in M.Ends(at, far or 27, 20, nil, wide) do if e.dir:Dot(toYou) < .6 and (not best or e.d < best.d) then best = e end end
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
	local from, kept = him.at, him:Keep() -- (R79: out of whatever pose he was in; his head no longer snaps to the front)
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
		him:Run(phase):From(kept, F.Smooth((t - t0) / .25)):Place(rot * CFrame.Angles(math.rad(-7), 0, 0) + at)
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
-- (R77, Ryan: 'one time I saw him walking and like disappear, shouldn't happen') NOBODY IS EVER TAKEN AWAY WHILE YOU CAN SEE HIM.
-- Unseen(him) = nothing of him is on your screen. Out(him) owns a figure from then on: he goes on, by himself, round as many corners as it
-- takes, and only when he is out of your sight is he removed. Never yields. o: gait 'run' | 'walk' | 'crawl', speed, bones (a pose to start from)
function M.Unseen(him)
	if not him.at then return true end
	refresh()
	local cam = workspace.CurrentCamera
	local eye = cam.CFrame.Position
	local size = cam.ViewportSize
	local up = him.at.UpVector
	local toEye = eye - him.at.Position
	local across = toEye:Cross(up)
	across = across.Magnitude > .1 and across.Unit * 1.5 or V(1.5, 0, 0)
	-- (his middle and both sides: a post in front of him does not hide him)
	for _, q in { V(6, 0), V(3.6, 0), V(1, 0), V(4, 1), V(4, -1) } do
		local p = him.at.Position + up * q.X + across * q.Y
		local v = cam:WorldToViewportPoint(p)
		local m = size.X * .12
		if v.Z > 0 and v.X > -m and v.X < size.X + m and v.Y > -m and v.Y < size.Y + m and (p - eye).Magnitude < 130 and not blocked(eye, p) then return false end
	end
	return true
end
-- (R78) his whole body goes, part by part of the way: k 0..1. His light goes with it
function M.Fade(him, k)
	if not him.fadeParts then him.fadeParts = {} for _, d in him.model:GetDescendants() do if d:IsA('BasePart') or d:IsA('Decal') then table.insert(him.fadeParts, d) end end end
	for _, d in him.fadeParts do d.LocalTransparencyModifier = k end
	if him.lamp then him.lampFull = him.lampFull or him.lamp.Brightness him.lamp.Brightness = him.lampFull * (1 - k) end
end
local PF = game:GetService('PathfindingService')
-- the points of a way out: straight behind something if there is one, or by a path round a corner
local function wayOut(at, wide)
	local straight = M.Path(at, nil, 30, wide)
	if straight then return { straight } end
	refresh()
	local list = {}
	local spin = math.random() * 360
	for _, d in { 16, 26, 38, 54 } do
		for k = 0, 11 do
			local g = M.Clear(at + CFrame.Angles(0, math.rad(spin + k * 30), 0).LookVector * d, at.Y, true, wide)
			if g and M.Hidden(g, true) then table.insert(list, g) end
		end
		if #list >= 3 then break end
	end
	-- boxed in with you between him and the door: then he comes past you, and is behind you
	local n = math.min(3, #list)
	local cf = workspace.CurrentCamera.CFrame
	local back = flat(cf.LookVector)
	back = back.Magnitude > .1 and back.Unit or V(0, 0, -1)
	for _, s in { 3, -3, 0 } do
		local g = M.Clear(V(cf.Position.X, at.Y, cf.Position.Z) - back * 11 + V(-back.Z, 0, back.X) * s, at.Y, true)
		if g then n += 1 table.insert(list, n, g) end
	end
	for i = 1, n do
		local path = PF:CreatePath({ AgentRadius = wide and 2.4 or 1.6, AgentHeight = 6, AgentCanJump = false })
		local ok = pcall(path.ComputeAsync, path, at, list[i])
		if ok and path.Status == Enum.PathStatus.Success then
			local pts = {}
			for n, w in path:GetWaypoints() do if n > 1 then table.insert(pts, w.Position) end end
			if #pts > 0 then return pts end
		end
	end
	local far = away(at)
	return far and { far } or nil
end
local GAIT = { run = 34, walk = 9.5, crawl = 21 } -- (walk is a jog at this speed: F3Figure.GaitPose)
function M.Out(him, o)
	o = o or {}
	task.spawn(function()
		local F, Steps = require(U.F3Figure), require(U.MartyRunSteps)
		local gait = o.gait or 'run'
		local top = o.speed or GAIT[gait]
		local t0 = os.clock()
		local ok, err = pcall(function()
			local kept, k0 = him:Keep(), os.clock()
			local at, phase, v, last, face = him.at.Position, math.random(), 0, os.clock(), nil
			local rot0 = him.at.Rotation
			-- off a wall, a pipe or the air: down first
			refresh()
			local h = workspace:Raycast(at + V(0, 1.5, 0), V(0, -60, 0), rp)
			local floorY = h and h.Position.Y or at.Y
			local fall = 0
			-- (R79, Ryan: 'it glitches', 'there's two of him and he's flickering') a way's points lie a little over the floor. That counted as being in the
			-- air, so every other frame he was falling, facing the way he had come. He comes down once
			local landed = at.Y <= floorY + .05
			local pts, i, stuck = nil, 1, 0
			local thinking, lost = false, 0
			while os.clock() - t0 < 16 do
				RunService.RenderStepped:Wait()
				local t = os.clock()
				local dt = math.min(t - last, 1 / 20) last = t
				lost = M.Unseen(him) and lost + dt or 0
				-- (R79, Ryan: 'there's two of him and he's flickering') a see-through body draws its own inside, so it looked like two. Nothing of him is ever see-through
				if lost > .16 then return end -- (behind something, and still behind it a moment later)
				local mix = F.Smooth((t - k0) / .18)
				if not landed then
					fall += 95 * dt
					at = V(at.X, math.max(floorY, at.Y - fall * dt), at.Z)
					him:Pose('Land'):From(kept, mix)
					local flatLook = flat(rot0.LookVector)
					him:Place(rot0:Lerp(CFrame.lookAlong(Vector3.zero, flatLook.Magnitude > .1 and flatLook.Unit or V(0, 0, -1)), mix) + at)
					landed = at.Y <= floorY + .05
					if landed then kept, k0, rot0 = him:Keep(), t, him.at.Rotation Steps.Strike(at, V(1, 0, 0), 0, (workspace.CurrentCamera.CFrame.Position - at).Magnitude) end
				else
					if not pts and not thinking then
						thinking = true
						task.spawn(function() pts = wayOut(at, gait == 'crawl' and 4.4 or nil) or wayOut(at) or {} i = 1 thinking = false end)
					end
					local goal = pts and pts[i]
					if pts and not goal then
						pts = nil stuck += 1
						if stuck > 3 then return M.Blink(him:Head().Position) end
					end
					local dir = goal and flat(goal - at) or nil
					if dir and dir.Magnitude < 1 then i += 1 dir = nil end
					local want = dir and dir.Unit or face or flat(rot0.LookVector)
					if want.Magnitude < .1 then want = V(0, 0, -1) end
					face = face and face:Lerp(want, 1 - math.exp(-dt * 12)) or want
					face = face.Magnitude > .1 and face.Unit or want
					v += ((dir and top or v * .6) - v) * (1 - math.exp(-dt * 9))
					if dir then at += dir.Unit * math.min(v * dt, dir.Magnitude) local g = workspace:Raycast(at + V(0, 2.5, 0), V(0, -7, 0), rp) local y = g and g.Position.Y or goal.Y at = V(at.X, at.Y + (y - at.Y) * math.min(1, dt * 14), at.Z) end
					local b = phase
					if gait == 'crawl' then
						phase += v * dt / (F.Stride or 2.65) / 1.6
						him:Cycle('C', phase)
					else
						if gait == 'walk' then phase += v * dt / F.GaitStride(v) him:Gait(phase, v) else phase += v * dt / F.RunStride him:Run(phase) end
					end
					him:From(kept, mix):Place(rot0:Lerp(CFrame.lookAlong(Vector3.zero, face) * CFrame.Angles(gait == 'run' and math.rad(-7) or 0, 0, 0), mix) + at)
					local eye = workspace.CurrentCamera.CFrame.Position
					if him.light then
						local n = him:Head().Position
						him.light.CFrame = CFrame.new(n + (eye - n).Unit * 3 + V(0, 1, 0))
						him.lamp.Brightness = math.min(him.lamp.Brightness, 2 * math.clamp(1 - ((eye - at).Magnitude - 16) / 30, 0, 1))
					end
					if gait == 'crawl' then if Steps.Contact(b, phase, 4) then Steps.Crawl(at, him.at.RightVector, phase, (eye - at).Magnitude) end
					elseif Steps.Contact(b, phase, 2) then Steps.Strike(at, him.at.RightVector, phase, (eye - at).Magnitude) end
				end
			end
			M.Blink(him:Head().Position)
			task.wait(.1)
		end)
		if not ok then warn('[ElevatorHorror] F3 leave: ' .. tostring(err)) end
		if him.lamp then him.lamp.gone = true end
		him:Destroy()
	end)
	return true
end
-- (R85) THE DARK HAS HIM. He does not go anywhere. He stands as he was and holds your eye while the black comes up him like water, and when it has
-- closed over his face there is only the smoke, coming apart. No sound but one long breath in. Owns the figure from then on; never yields
function M.Shroud(him)
	local at = {}
	for _, n in { 'Head', 'UpperTorso', 'LowerTorso', 'LeftUpperArm', 'RightUpperArm', 'LeftLowerArm', 'RightLowerArm', 'LeftHand', 'RightHand', 'LeftUpperLeg', 'RightUpperLeg', 'LeftLowerLeg', 'RightLowerLeg', 'LeftFoot', 'RightFoot' } do
		if him.bones[n] then at[n] = him:World(n) end
	end
	pcall(function() require(U.MartyGlitchFx).Shroud(at) end)
end
function M.Sink(him)
	task.spawn(function()
		local S = require(U.F3Figure).Smooth
		local ok, err = pcall(function()
			local h = Instance.new('Highlight')
			h.FillColor = Color3.fromRGB(3, 3, 4) h.OutlineColor = h.FillColor h.FillTransparency = 1 h.OutlineTransparency = 1
			h.DepthMode = Enum.HighlightDepthMode.Occluded h.Adornee = him.model h.Parent = him.model
			require(U.MartyNoise).Play('Inhale', him:Head().Position, 1.1, .95)
			local kept = him:Keep()
			local full = him.lamp and him.lamp.Brightness or 0
			local t0, smoked = os.clock(), false
			-- (R86, Ryan: 'he should run back quickly when he disappears, make an animation for that') a quick step back, away from you, and the dark
			-- shuts over him as he goes. Only as far as there is floor and nothing behind him
			local F3 = require(U.F3Figure)
			local at0 = him.at
			local away = flat(at0.Position - workspace.CurrentCamera.CFrame.Position)
			local dash = 0
			if at0.UpVector.Y > .8 and away.Magnitude > 2 then
				away = away.Unit refresh()
				for d = 1.5, 7.5, 1.5 do local g = M.Clear(at0.Position + away * d, at0.Position.Y, true) if g and math.abs(g.Y - at0.Position.Y) < .4 then dash = d else break end end
			end
			local legs = math.random()
			while os.clock() - t0 < .46 do
				local a = os.clock() - t0
				if a > .16 and not smoked then smoked = true M.Shroud(him) end
				if dash >= 3 then
					local u = math.clamp(a / .46, 0, 1)
					him:Run(legs - a * 2.4):From(kept, S(a / .12)):Place(at0 + away * dash * u * u * (1.6 - .6 * u))
				else for n, t in kept do local b = him.bones[n] if b then b.Transform = t end end end
				him:Look(workspace.CurrentCamera.CFrame.Position, S(a / .2), 60)
				local k = S((a - .12) / .24)
				h.FillTransparency = 1 - k h.OutlineTransparency = 1 - k
				if him.lamp then him.lamp.Brightness = full * (1 - S(a / .32)) end
				RunService.RenderStepped:Wait()
			end
		end)
		if not ok then warn('[ElevatorHorror] F3 sink: ' .. tostring(err)) end
		if him.lamp then him.lamp.gone = true end
		him:Destroy()
	end)
	return true
end
-- somebody's breath in cold air
function M.Mist(at, dir)
	local p = Instance.new('Attachment')
	p.CFrame = CFrame.lookAlong(at, dir) * CFrame.Angles(-math.pi / 2, 0, 0) p.Parent = workspace.Terrain
	Debris:AddItem(p, 3)
	local e = Instance.new('ParticleEmitter')
	e.Texture = require(U.Parent.Config.FX).Textures.Mist
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, .12), NumberSequenceKeypoint.new(1, .95) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.18, .8), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(Color3.fromRGB(170, 178, 182)) e.LightInfluence = 1
	e.Lifetime = NumberRange.new(.9, 1.5) e.Speed = NumberRange.new(.5, 1) e.SpreadAngle = Vector2.new(14, 14) e.Drag = 1.2
	e.Rotation = NumberRange.new(0, 360) e.RotSpeed = NumberRange.new(-20, 20) e.Rate = 9 e.Parent = p
	task.delay(.8, function() e.Enabled = false end)
end
-- a copy of him standing at cf leaves by himself (for whoever has already taken his own body away). bones = the pose he had. Never yields
function M.Leave(cf, floor, bones, gait)
	local him = require(U.F3Figure).New('S2')
	if not him then return false end
	if bones then for n, b in bones do local x = him.bones[n] if x then x.Transform = b.Transform end end end
	him:Place(cf):Show()
	return M.Out(him, { gait = gait or 'run' })
end
return M
