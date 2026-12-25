--!nonstrict
-- (Dec 25, Ryan: 'be abstract') THE MAN IN THE GAS. In the fan room, deep in the fumes, stands a dark figure. You move, it moves:
-- it is you, a second late, like a mirror in the fog. Then you stop, and it does not. It lifts one hand and holds it there, waiting for you
-- to do the same. Client only, once a run (f3a_gasman), noSkip. It is a plain black copy of your own character: no model, no upload.
-- It never comes closer than 11 studs; when the gas thickens over it, it is gone. The fumes themselves are not changed.
local F = require(script.Parent.Parent.F3Figure)
local B = { id = 'gasman', kind = 'S', noSkip = true }
local RunService = game:GetService('RunService')
local V = Vector3.new
local LATE, COPY, WAIT = 1, 9, 3.6 -- seconds behind you, seconds it copies you, seconds it holds its hand up
local ROOM = { x0 = -197, x1 = -133, z0 = -77, z1 = -33 }

local function inRoom(ctx, p, pad)
	ctx._off = ctx._off or F.Offset(ctx.floor)
	local q = p - ctx._off
	return q.X > ROOM.x0 + pad and q.X < ROOM.x1 - pad and q.Z > ROOM.z0 + pad and q.Z < ROOM.z1 - pad and math.abs(q.Y + 277) < 4
end
local function spot(ctx)
	local r = ctx.root()
	local cam = workspace.CurrentCamera
	if not (r and cam) then return nil end
	local look = V(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	if look.Magnitude < .1 then return nil end
	look = look.Unit
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { ctx.player.Character }
	op.RespectCanCollide = true
	for _, d in { 18, 15, 13 } do
		local p = r.Position + look * d
		if inRoom(ctx, p, 3) and #workspace:GetPartBoundsInBox(CFrame.new(p + V(0, .6, 0)), V(4, 4, 4), op) == 0 then return p, look end
	end
	return nil
end
function B.canRun(ctx)
	if ctx.attr('FumesActive') ~= true or not ctx.alone(14) then return false end
	local r = ctx.root()
	if not r or not inRoom(ctx, r.Position, 1) then ctx._t = nil return false end
	ctx._t = ctx._t or os.clock()
	if os.clock() - ctx._t < 3 then return false end
	return spot(ctx) ~= nil
end
function B.run(ctx)
	local char = ctx.player.Character
	local at, look = spot(ctx)
	if not (at and char) then return false end
	local was = char.Archivable
	char.Archivable = true
	local twin = char:Clone()
	char.Archivable = was
	if not twin then return false end
	if not ctx.claim() then twin:Destroy() return false end
	twin.Name = 'F3GasMan'
	local parts, joints = {}, {}
	for _, d in twin:GetDescendants() do
		if d:IsA('LuaSourceContainer') or d:IsA('Sound') or d:IsA('BillboardGui') or d:IsA('Light') or d:IsA('ParticleEmitter') or d:IsA('Tool') or d:IsA('Highlight')
			or d:IsA('Decal') or d:IsA('SurfaceAppearance') or d:IsA('Clothing') or d:IsA('ForceField') or d:IsA('Animator') then d:Destroy()
		elseif d:IsA('BasePart') then
			d.CanCollide = false d.CanQuery = false d.CanTouch = false d.CastShadow = false d.Color = Color3.fromRGB(10, 11, 11) d.Material = Enum.Material.SmoothPlastic
			d.LocalTransparencyModifier = 0
			if d:IsA('MeshPart') then d.TextureID = '' end
			if d.Name ~= 'HumanoidRootPart' then table.insert(parts, d) d.Transparency = 1 end
		elseif d:IsA('SpecialMesh') then d.TextureId = '' d.VertexColor = V(.04, .04, .04) end
	end
	local hum = twin:FindFirstChildOfClass('Humanoid')
	if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff hum.PlatformStand = true end
	local root = twin:FindFirstChild('HumanoidRootPart')
	if not root then twin:Destroy() return true end
	root.Anchored = true root.Transparency = 1
	for _, j in twin:GetDescendants() do if j:IsA('Motor6D') then
		local mine = char:FindFirstChild(j.Parent.Name) mine = mine and mine:FindFirstChild(j.Name)
		if mine and mine:IsA('Motor6D') then table.insert(joints, { j = j, m = mine }) end
	end end
	ctx.track(twin)
	local restore, over = ctx.guard(function() twin:Destroy() end)
	local r = ctx.root()
	-- the mirror stands half way between you
	local mid = (r.Position + at) / 2
	local y = r.Position.Y
	local function mirror(cf)
		local p, d = cf.Position - mid, cf.LookVector
		p -= look * 2 * p:Dot(look)
		d -= look * 2 * d:Dot(look)
		local q = mid + p
		return CFrame.lookAlong(V(q.X, y, q.Z), V(d.X, 0, d.Z).Magnitude > .05 and V(d.X, 0, d.Z).Unit or -look)
	end
	twin:PivotTo(mirror(r.CFrame))
	twin.Parent = workspace
	local log, t0, stillAt, hand, last = {}, os.clock(), nil, nil, mirror(r.CFrame)
	local right = twin:FindFirstChild('RightShoulder', true)
	ctx.sound('drone', nil, .1, .5, 10)
	while true do
		if over() or not ctx.alive() or ctx.busy() then restore() return true end
		local t = os.clock()
		r = ctx.root()
		if not r then break end
		local fade = F.Smooth((t - t0) / 2)
		if not hand then
			local pose = {}
			for i, e in joints do pose[i] = e.m.Transform end
			table.insert(log, { t = t, cf = r.CFrame, pose = pose })
			while #log > 2 and log[2].t < t - LATE do table.remove(log, 1) end
			local e = log[1]
			local to = mirror(e.cf)
			-- never through a wall and never close
			if inRoom(ctx, to.Position, 2) and (to.Position - r.Position).Magnitude > 11 then last = to end
			root.CFrame = last
			for i, p in e.pose do if joints[i].j.Parent then joints[i].j.Transform = p end end
			local v = r.AssemblyLinearVelocity
			stillAt = V(v.X, 0, v.Z).Magnitude < 1 and (stillAt or t) or nil
			if t - t0 > COPY or (t - t0 > 4 and stillAt and t - stillAt > LATE + .5) then
				hand = t
				ctx.sound('gasp', last.Position, .5, .6, 4)
			end
		else
			local u = F.Smoother((t - hand) / 1.4)
			for _, e in joints do if e.j ~= right and e.j.Parent then e.j.Transform = e.j.Transform:Lerp(CFrame.new(), .1) end end
			if right then right.Transform = CFrame.Angles(math.rad(105 * u), 0, math.rad(12 * u)) end
			root.CFrame = root.CFrame:Lerp(CFrame.lookAt(last.Position, V(r.Position.X, last.Position.Y, r.Position.Z)), .08)
			fade *= 1 - F.Smooth((t - hand - WAIT) / 1.3)
			if t - hand > WAIT + 1.3 then break end
			if (r.Position - last.Position).Magnitude < 9 then hand = math.min(hand, t - WAIT) end
		end
		for _, p in parts do if p.Parent then p.Transparency = 1 - .93 * fade end end
		RunService.RenderStepped:Wait()
	end
	restore()
	return true
end
return B
