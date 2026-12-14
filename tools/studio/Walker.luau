--!strict
-- Paste into a server-only ModuleScript. In Studio Play, call Walker.Run({routes={{name="A", points={a,b}}}})
-- with runtime world points near the floor. Poll workspace:GetAttribute("WalkerDone") and "WalkerReport".
-- Legs allow 20 s, waypoints 3 s. STUCK = <0.5 studs progress in 2 s, snag = <2 studs/s for >0.6 s.
-- FELL = >8 studs below both endpoints or >1.5 s freefall. * marks a restart after a failed leg.
-- A snag fails the route even when the rig arrives. Start rays span +3 to -8 studs around the point.
-- Edit: Walker.SnagScan(root, {min=lo,max=hi}, 1) checks 0.3-2.2 stud edges and unguarded holes.
-- Scan one deck at a time, with max.Y below any overhead slabs.

local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local PathfindingService = game:GetService('PathfindingService')
local Walker = {}

export type Spec = {
	character: Model?,
	routes: { { name: string, points: { Vector3 } } },
	agent: { radius: number?, height: number?, canJump: boolean? }?,
	timeoutPerLeg: number?,
}
type Rig = { character: Model, root: BasePart, human: Humanoid }

local function xyz(p: Vector3): string
	return string.format('(%.1f,%.1f,%.1f)', p.X, p.Y, p.Z)
end

local function dead(rig: Rig): boolean
	return rig.human.Health <= 0
		or rig.human:GetState() == Enum.HumanoidStateType.Dead
		or not rig.root:IsDescendantOf(workspace)
		or not rig.human:IsDescendantOf(workspace)
end

local function place(rig: Rig, start: Vector3): boolean
	local root, human = rig.root, rig.human
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Exclude
	ray.FilterDescendantsInstances = { rig.character }
	ray.RespectCanCollide = true
	ray.IgnoreWater = true
	ray.CollisionGroup = root.CollisionGroup
	-- Never drop to the tank floor through a missing gallery tile.
	local hit = workspace:Raycast(start + Vector3.yAxis * 3, -Vector3.yAxis * 11, ray)
	if not hit or hit.Normal.Y < 0.65 or hit.Position.Y <= workspace.FallenPartsDestroyHeight then
		return false
	end
	local clearance = root.Size.Y / 2 + human.HipHeight + 0.1
	if human.RigType == Enum.HumanoidRigType.R6 then
		local leg = rig.character:FindFirstChild('Left Leg')
		clearance += if leg and leg:IsA('BasePart') then leg.Size.Y else 2
	end
	local target = CFrame.new(hit.Position + Vector3.yAxis * clearance) * root.CFrame.Rotation
	human:Move(Vector3.zero)
	rig.character:PivotTo(target * root.CFrame:ToObjectSpace(rig.character:GetPivot()))
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	RunService.Heartbeat:Wait()
	return true
end

local function walkLeg(rig: Rig, spec: Spec, a: Vector3, b: Vector3): (boolean, boolean, string)
	local root, human = rig.root, rig.human
	local started = os.clock()
	local deadline = started + (spec.timeoutPerLeg or 20)
	local minY = math.min(a.Y, b.Y) - 8
	local freefall: number? = nil
	local slow: number? = nil
	local worst = 0
	local worstPosition = root.Position
	local status = 'Computing'

	local function check(now: number): string?
		if dead(rig) then
			return 'DIED'
		end
		if human:GetState() == Enum.HumanoidStateType.Freefall then
			freefall = freefall or now
		else
			freefall = nil
		end
		if root.Position.Y < minY or (freefall and now - freefall > 1.5) then
			return 'FELL'
		end
		if now >= deadline then
			return 'TIMEOUT'
		end
		return nil
	end

	local function result(reason: string): (boolean, boolean, string)
		local snag = if worst > 0.6 then string.format(' SNAG %.1fs@%s', worst, xyz(worstPosition)) else ''
		local where = if reason == 'OK' then '' else '@' .. xyz(root.Position)
		return reason == 'OK',
			worst > 0.6,
			string.format('%s/%s%s %.1fs%s', status, reason, where, os.clock() - started, snag)
	end

	-- ComputeAsync can outlast a leg. Its worker owns the path and never moves the rig.
	local agent = spec.agent
	local path = PathfindingService:CreatePath({
		AgentRadius = if agent then agent.radius or 2 else 2,
		AgentHeight = if agent then agent.height or 5.5 else 5.5,
		AgentCanJump = not agent or agent.canJump ~= false,
		WaypointSpacing = 4,
	})
	local points: { PathWaypoint } = {}
	local ready = false
	task.spawn(function()
		local ok = pcall(function()
			path:ComputeAsync(root.Position, b)
			status = path.Status.Name
			if path.Status == Enum.PathStatus.Success then
				points = path:GetWaypoints()
			end
		end)
		if not ok then
			status = 'PathError'
		end
		path:Destroy()
		ready = true
	end)
	repeat
		if not ready then
			RunService.Heartbeat:Wait()
		end
		local failure = check(os.clock())
		if failure then
			return result(failure)
		end
	until ready
	if #points == 0 then
		return result('FAIL')
	end

	for i, point in points do
		local goal = point.Position
		local jump = point.Action == Enum.PathWaypointAction.Jump
		-- The first waypoint is normally the projected start on the navigation mesh.
		if i == 1 and #points > 1 and not jump and ((goal - root.Position) * Vector3.new(1, 0, 1)).Magnitude < 1 then
			continue
		end
		local finished: boolean? = nil
		local began = os.clock()
		local progressed = began
		local distance = (goal - root.Position).Magnitude
		if jump then
			human.Jump = true
		end
		local signal = human.MoveToFinished:Connect(function(reached)
			-- A delayed success for an earlier MoveTo cannot clear a distant waypoint.
			local delta = goal - root.Position
			if not reached or Vector3.new(delta.X, 0, delta.Z).Magnitude <= 2 then
				finished = reached
			end
		end)
		human:MoveTo(goal)
		local failure: string? = nil
		repeat
			RunService.Heartbeat:Wait()
			local now = os.clock()
			failure = check(now)
			local velocity = root.AssemblyLinearVelocity
			if Vector3.new(velocity.X, 0, velocity.Z).Magnitude < 2 then
				local since = slow or now
				slow = since
				if now - since > worst then
					worst, worstPosition = now - since, root.Position
				end
			else
				slow = nil
			end
			local remaining = (goal - root.Position).Magnitude
			if distance - remaining >= 0.5 then
				progressed, distance = now, remaining
			end
			if not failure and finished == nil then
				if now - progressed >= 2 then
					failure = 'STUCK'
				elseif now - began >= 3 then
					failure = 'TIMEOUT(waypoint)'
				end
			end
		until failure or finished ~= nil
		signal:Disconnect()
		if failure or not finished then
			human:Move(Vector3.zero)
			return result(failure or 'MoveFailed')
		end
	end
	return result('OK')
end

local function routes(rig: Rig, spec: Spec, report: { string })
	assert(#spec.routes > 0, 'No routes')
	for _, route in spec.routes do
		local points = route.points
		local legs: { string } = {}
		local passed = #points >= 2
		local restart = true
		if not passed then
			table.insert(legs, 'need two points')
		end
		for i = 1, #points - 1 do
			local prefix = string.format('%s leg %d/%d', route.name, i, #points - 1)
			workspace:SetAttribute(
				'WalkerReport',
				table.concat(report, '\n') .. '\n' .. prefix .. ' ' .. table.concat(legs, ' | ')
			)
			local arrived, snag, detail = false, false, ''
			if dead(rig) then
				detail = 'Skipped/DIED 0s'
			elseif restart and not place(rig, points[i]) then
				detail = 'Skipped/NO GROUND@' .. xyz(points[i]) .. ' 0s'
			else
				arrived, snag, detail = walkLeg(rig, spec, points[i], points[i + 1])
			end
			table.insert(legs, string.format('%d%s %s', i, if restart and i > 1 then '*' else '', detail))
			restart = not arrived
			if not arrived or snag then
				passed = false
			end
		end
		table.insert(report, route.name .. (if passed then ' OK ' else ' FAIL ') .. table.concat(legs, ' | '))
	end
end

local running = false
function Walker.Run(spec: Spec)
	assert(RunService:IsStudio() and RunService:IsRunning() and RunService:IsServer(), 'Studio Play server only')
	assert(not running, 'Walker already running')
	running = true
	workspace:SetAttribute('WalkerDone', false)
	workspace:SetAttribute('WalkerReport', 'Starting')
	task.spawn(function()
		local report: { string } = {}
		local cleanup: (() -> ())? = nil
		local ok, err = pcall(function()
			local player = Players:GetPlayers()[1]
			local character = spec.character or (player and player.Character)
			assert(character, 'No character')
			local human = character:FindFirstChildOfClass('Humanoid')
			local root = character:FindFirstChild('HumanoidRootPart')
			assert(human and root and root:IsA('BasePart'), 'Missing Humanoid or HumanoidRootPart')
			local speed = human.WalkSpeed
			local canOwn = root:CanSetNetworkOwnership()
			local auto = canOwn and root:GetNetworkOwnershipAuto()
			local owner = if canOwn then root:GetNetworkOwner() else nil
			cleanup = function()
				human.WalkSpeed = speed
				human:Move(Vector3.zero)
				if canOwn and root:CanSetNetworkOwnership() then
					if auto or (owner and not owner.Parent) then
						root:SetNetworkOwnershipAuto()
					else
						root:SetNetworkOwner(owner)
					end
				end
			end
			if canOwn then
				root:SetNetworkOwner(nil)
			end
			if speed <= 0 then
				human.WalkSpeed = 16
			end
			routes({ character = character, human = human, root = root }, spec, report)
		end)
		if not ok then
			table.insert(report, 'FAIL ' .. tostring(err))
		end
		if cleanup then
			local restored, why = pcall(cleanup)
			if not restored then
				table.insert(report, 'FAIL cleanup ' .. tostring(why))
			end
		end
		workspace:SetAttribute('WalkerReport', table.concat(report, '\n'))
		workspace:SetAttribute('WalkerDone', true)
		running = false
	end)
end

local function structure(part: BasePart, root: Instance, names: { [string]: boolean }): boolean
	if part:GetAttribute('Structure') == true then
		return true
	end
	local node = part.Parent
	while node do
		if
			(node.Name == '01_Shell' or node.Name == '02_Gallery' or names[node.Name])
			and (node:IsA('Folder') or node:IsA('Model'))
		then
			return true
		end
		if node == root then
			break
		end
		node = node.Parent
	end
	return false
end

local function ramp(part: BasePart): boolean
	return part:GetAttribute('Stair') == true
		or part:GetAttribute('Ramp') == true
		or part:IsA('WedgePart')
		or part:IsA('CornerWedgePart')
		or (part:IsA('Part') and (part.Shape == Enum.PartType.Wedge or part.Shape == Enum.PartType.CornerWedge))
end

local function guarded(edge: Vector3, params: OverlapParams): boolean
	local probe = edge + Vector3.yAxis * 1.25
	for _, part in workspace:GetPartBoundsInBox(CFrame.new(probe), Vector3.new(2, 2, 2), params) do
		local cf, size = part.CFrame, part.Size
		local height = math.abs(cf.XVector.Y) * size.X
			+ math.abs(cf.YVector.Y) * size.Y
			+ math.abs(cf.ZVector.Y) * size.Z
		if part.CanCollide and height >= 2.5 then
			local p = cf:PointToObjectSpace(probe)
			local half = size / 2
			local nearest = p:Max(-half):Min(half)
			if (nearest - p).Magnitude <= 1 then
				return true
			end
		end
	end
	return false
end

type Marks = { [number]: Vector3 }
type Cluster = { kind: string, count: number, center: Vector3 }

-- Lattice coordinates are doubled so that a shared edge has its own midpoint key.
local function cluster(marks: Marks, kind: string, stride: number, output: { Cluster })
	local offsets = { -2, 2, -2 * stride, 2 * stride, -stride - 1, -stride + 1, stride - 1, stride + 1 }
	local work = 0
	for seed in table.clone(marks) do
		local first = marks[seed]
		if not first then
			continue
		end
		local queue = { seed }
		local sum = first
		marks[seed] = nil
		local cursor = 1
		while cursor <= #queue do
			local key = queue[cursor]
			for _, delta in offsets do
				local other = key + delta
				local position = marks[other]
				if position then
					marks[other] = nil
					sum += position
					table.insert(queue, other)
				end
			end
			cursor += 1
			work += 1
			if work % 300 == 0 then
				task.wait()
			end
		end
		table.insert(output, { kind = kind, count = #queue, center = sum / #queue })
	end
end

-- structureNames: extra folder names that hold walkable structure (Floors 5/4: Architecture).
function Walker.SnagScan(
	root: Instance,
	area: { min: Vector3, max: Vector3 },
	step: number?,
	structureNames: { string }?
): string
	assert(RunService:IsStudio() and not RunService:IsRunning(), 'Studio Edit only')
	local names: { [string]: boolean } = {}
	for _, name in structureNames or {} do
		names[name] = true
	end
	local spacing = step or 1
	local span = area.max - area.min
	assert(spacing > 0 and span.Y > 0 and span.X >= 0 and span.Z >= 0, 'Invalid grid')
	local floors: { Instance } = {}
	for i, part in root:GetDescendants() do
		if part:IsA('BasePart') and (part.Transparency < 1 or part.CanCollide) and structure(part, root, names) then
			table.insert(floors, part)
		end
		if i % 300 == 0 then
			task.wait()
		end
	end
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = floors
	local rails = OverlapParams.new()
	rails.FilterType = Enum.RaycastFilterType.Include
	rails.FilterDescendantsInstances = { root }
	rails.RespectCanCollide = true
	local nx, nz = math.floor(span.X / spacing), math.floor(span.Z / spacing)
	local stride = 2 * nx + 5
	local edges: Marks = {}
	local holes: Marks = {}
	local hits, samples = 0, 0

	local function compare(a: RaycastResult?, b: RaycastResult?, key: number, delta: number, offset: Vector3)
		if a and b then
			local high = if a.Position.Y > b.Position.Y then a else b
			local difference = math.abs(a.Position.Y - b.Position.Y)
			-- Allow for float precision at the authoring height near Y=-800.
			-- A tilted deck can be a ramp without being a wedge. Its slope must
			-- explain the height change, so a lip at the end still gets checked.
			local onSlope = high.Normal.Y > 0.1
				and high.Normal.Y < 0.9999
				and math.abs((a.Position - b.Position):Dot(high.Normal)) < 0.01
			if
				difference >= 0.3 - 0.0001
				and difference <= 2.2 + 0.0001
				and not onSlope
				and not ramp(high.Instance)
			then
				edges[key - delta] = (a.Position + b.Position) / 2
			end
		else
			local floor = a or b
			if not floor then
				return
			end
			local missing = if a then key - 2 * delta else key
			local direction = if a then -offset else offset
			if not holes[missing] and not guarded(floor.Position + direction / 2, rails) then
				holes[missing] = floor.Position + direction
			end
		end
	end

	local row: { [number]: RaycastResult? } = {}
	local down = -Vector3.yAxis * span.Y
	for z = 0, nz do
		local left: RaycastResult? = nil
		for x = 0, nx do
			local origin = Vector3.new(area.min.X + x * spacing, area.max.Y, area.min.Z + z * spacing)
			local hit = workspace:Raycast(origin, down, ray)
			if hit then
				hits += 1
			end
			local key = 2 * (z * stride + x)
			if x > 0 then
				compare(hit, left, key, 1, Vector3.xAxis * spacing)
			end
			if z > 0 then
				compare(hit, row[x], key, stride, Vector3.zAxis * spacing)
			end
			left, row[x] = hit, hit
			samples += 1
			if samples % 300 == 0 then
				task.wait()
			end
		end
	end
	if hits == 0 then
		return string.format('NO FLOOR in %d samples (%d structure parts)', samples, #floors)
	end
	local groups: { Cluster } = {}
	cluster(edges, 'EDGE', stride, groups)
	cluster(holes, 'HOLE', stride, groups)
	table.sort(groups, function(a: Cluster, b: Cluster)
		return a.count > b.count
	end)
	local lines =
		{ string.format('%d/%d floor samples, %d clusters, showing %d', hits, samples, #groups, math.min(59, #groups)) }
	for i = 1, math.min(59, #groups) do
		local group = groups[i]
		table.insert(lines, string.format('%s x%d center %s', group.kind, group.count, xyz(group.center)))
	end
	return table.concat(lines, '\n')
end

return Walker
