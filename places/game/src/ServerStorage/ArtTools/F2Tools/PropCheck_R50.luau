--!strict
-- Studio Edit, server-side ModuleScript. print(require(module:Clone()).Run(workspace.BlackwaterAuthoring.Level2_R50))
-- Studs: gap > 0.05, penetration > 0.1, walkable floor within 10. Room counts use part centres.
-- Groups use member boxes. "obb?" means mesh contact needs inspection. No world edits or simulation.

local RunService = game:GetService('RunService')

-- structure: extra folder/model names treated like 01_Shell (Floors 5/4 use Architecture).
-- structureAttrs: parts carrying any of these attributes count as structure (R46Built, R46Collider).
-- bytes: report size cap (default 5930, the MCP return limit); raise it when storing the report.
export type Opts = {
	maxItems: number?,
	gap: number?,
	overlap: number?,
	ignore: { Instance }?,
	structure: { string }?,
	structureAttrs: { string }?,
	bytes: number?,
}
type Box = { part: BasePart, centre: Vector3, axes: { Vector3 }, half: { number }, extent: Vector3 }
type Hit = { a: BasePart, b: BasePart, depth: number, uncertain: boolean }
type Group = { owner: Instance, id: number, gap: number, sunk: { [BasePart]: Hit }, overlaps: { [Instance]: Hit } }
type Finding = { rank: number, line: string }
type Counts = { mesh: number, block: number, other: number, union: number }
type Zone = { name: string, part: BasePart }

local UP = Vector3.yAxis
-- R50 sits near Y=-800, where single-precision positions can round by several 1e-5 studs.
local EPS = 0.0001

local function box(p: BasePart): Box
	local cf, h = p.CFrame, p.Size * 0.5
	local x, y, z = cf.RightVector, cf.UpVector, cf.LookVector
	return {
		part = p,
		centre = cf.Position,
		axes = { x, y, z },
		half = { h.X, h.Y, h.Z },
		extent = x:Abs() * h.X + y:Abs() * h.Y + z:Abs() * h.Z,
	}
end

local function radius(b: Box, axis: Vector3): number
	local a, h = b.axes, b.half
	return math.abs(axis:Dot(a[1])) * h[1] + math.abs(axis:Dot(a[2])) * h[2] + math.abs(axis:Dot(a[3])) * h[3]
end

-- SAT: 6 face normals plus 9 edge cross products. Radius sum minus centre
-- distance gives translation to separate even when one interval contains the other.
local function penetration(a: Box, b: Box): number
	local delta = b.centre - a.centre
	local best = math.huge
	local function test(axis: Vector3): boolean
		best = math.min(best, radius(a, axis) + radius(b, axis) - math.abs(delta:Dot(axis)))
		return best > 0
	end
	for i = 1, 3 do
		if not test(a.axes[i]) or not test(b.axes[i]) then
			return 0
		end
	end
	for _, x in a.axes do
		for _, y in b.axes do
			local axis = x:Cross(y)
			if axis.Magnitude > 1e-6 and not test(axis.Unit) then
				return 0
			end
		end
	end
	return best
end

local function include(parts: { Instance }): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = parts
	return params
end

-- Extend centre rays outside both boxes: raycasts starting inside a solid miss it.
-- Only count facing surfaces that cross on the same line, never an intervening third part.
local function meshContact(a: Box, b: Box, limit: number): boolean
	if not (a.part.CanQuery and b.part.CanQuery) then
		return false
	end
	local delta = b.centre - a.centre
	local axis = if delta.Magnitude > EPS then delta.Unit else UP
	local cross = axis:Cross(if math.abs(axis.Y) < 0.9 then UP else Vector3.xAxis).Unit
	local offset = cross * math.min(radius(a, cross), radius(b, cross)) * 0.25
	local left, right = include({ a.part }), include({ b.part })
	local reach = math.max(radius(a, axis), radius(b, axis)) + 0.1
	local span = delta + axis * (2 * reach)
	for _, shift in { Vector3.zero, offset, -offset } do
		local first = workspace:Raycast(a.centre + shift - axis * reach, span, right)
		local last = workspace:Raycast(b.centre + shift + axis * reach, -span, left)
		if
			first
			and last
			and first.Instance == b.part
			and last.Instance == a.part
			and (last.Position - first.Position):Dot(axis) > limit
		then
			return true
		end
	end
	return false
end

local function classify(
	p: BasePart,
	root: Instance,
	ignored: { [Instance]: boolean },
	names: { [string]: boolean },
	attrs: { string }
): (Instance?, boolean, string?)
	local structure = p:GetAttribute('Structure') == true
	for _, attr in attrs do
		if p:GetAttribute(attr) ~= nil then
			structure = true
		end
	end
	local room = p:GetAttribute('Room')
	local zone = if typeof(room) == 'string' and room ~= '' then room else nil
	local owner: Instance = p
	local inProps = false
	local node: Instance? = p
	while node do
		if ignored[node] or (not zone and node:GetAttribute('NoCheck') == true) then
			return nil, false, nil
		end
		if node:IsA('Folder') or node:IsA('Model') then
			if node.Name == '01_Shell' or node.Name == '02_Gallery' or names[node.Name] then
				structure = true
			end
			if node ~= root and not inProps then
				if node:IsA('Folder') and string.find(string.lower(node.Name), 'props', 1, true) then
					inProps = true
				elseif node:IsA('Model') then
					owner = node
				end
			end
		end
		if node == root then
			break
		end
		node = node.Parent
	end
	if zone then
		return nil, false, zone
	end
	if structure then
		return p, true, nil
	end
	local s = p.Size
	if
		p.Transparency >= 1
		or p:HasTag('EHInvisibleCollider')
		or p:GetAttribute('R46Collider')
		or math.max(s.X, s.Y, s.Z) < 0.05
	then
		return nil, false, nil
	end
	return owner, false, nil
end

local function countPart(c: Counts, p: BasePart)
	if p:IsA('MeshPart') then
		c.mesh += 1
	elseif p:IsA('UnionOperation') then
		c.union += 1
	elseif p:IsA('Part') and p.Shape == Enum.PartType.Block then
		c.block += 1
	else
		c.other += 1
	end
end

local function countRooms(zones: { Zone }, rooms: { [string]: Counts }, p: BasePart): boolean
	local seen: { [string]: boolean } = {}
	for _, z in zones do
		local v = z.part.CFrame:PointToObjectSpace(p.Position):Abs()
		local h = z.part.Size * 0.5
		if not seen[z.name] and v.X <= h.X and v.Y <= h.Y and v.Z <= h.Z then
			countPart(rooms[z.name], p)
			seen[z.name] = true
		end
	end
	return next(seen) ~= nil
end

-- Non-queryable art never appears in spatial queries. Index just these exceptions
-- in XZ, then use their boxes as a fallback for contact rays (no CanQuery edits).
local function cells(b: Box, pad: number, visit: (Vector3) -> ())
	local lo, hi = b.centre - b.extent, b.centre + b.extent
	for x = math.floor((lo.X - pad) / 16), math.floor((hi.X + pad) / 16) do
		for z = math.floor((lo.Z - pad) / 16), math.floor((hi.Z + pad) / 16) do
			visit(Vector3.new(x, 0, z))
		end
	end
end

local function rayBox(b: Box, origin: Vector3, direction: Vector3, length: number): number
	local lo, hi = 0, length
	for i, axis in b.axes do
		local centre = (b.centre - origin):Dot(axis)
		local slope = direction:Dot(axis)
		if math.abs(slope) < 1e-6 then
			if math.abs(centre) > b.half[i] then
				return math.huge
			end
		else
			local t = centre / slope
			local r = b.half[i] / math.abs(slope)
			lo, hi = math.max(lo, t - r), math.min(hi, t + r)
			if lo > hi then
				return math.huge
			end
		end
	end
	return lo
end

local function support(b: Box, targets: { Instance }, extra: { Box }, gap: number, length: number): number
	local params = include(targets)
	local function cast(point: Vector3, dir: Vector3, distance: number): number
		local inset = 0.01
		local start = point - dir * inset
		local hit = workspace:Raycast(start, dir * (distance + inset), params)
		local nearest = if hit then hit.Distance else math.huge
		for _, other in extra do
			nearest = math.min(nearest, rayBox(other, start, dir, distance + inset))
		end
		return math.max(0, nearest - inset)
	end

	-- Use the most vertical local axis for top/bottom. Include the true low
	-- corner on pitched parts and the centre and inset corners on flat faces.
	local vertical = 1
	for i = 2, 3 do
		if math.abs(b.axes[i].Y) > math.abs(b.axes[vertical].Y) then
			vertical = i
		end
	end
	local up = b.axes[vertical] * b.half[vertical]
	if up.Y < 0 then
		up = -up
	end
	local i, j = vertical % 3 + 1, (vertical + 1) % 3 + 1
	local u, v = b.axes[i] * b.half[i], b.axes[j] * b.half[j]
	local corner = u * math.sign(u.Y) + v * math.sign(v.Y)
	local best = math.huge
	local limit = gap + EPS
	for _, offset in { Vector3.zero, -corner, (u + v) * 0.97, (u - v) * 0.97, (-u + v) * 0.97, (-u - v) * 0.97 } do
		best = math.min(best, cast(b.centre - up + offset, -UP, length))
		if best <= limit or cast(b.centre + up - offset, UP, limit) <= limit then
			return 0
		end
	end
	for _, side in { i, j } do
		local normal = b.axes[side]
		local horizontal = Vector3.new(normal.X, 0, normal.Z).Unit
		local tangent = if side == i then v else u
		for _, sign in { -1, 1 } do
			local face = b.centre + normal * (sign * b.half[side])
			for _, height in { -0.85, 0, 0.85 } do
				for _, width in { 0, -0.9, 0.9 } do
					if cast(face + up * height + tangent * width, horizontal * sign, limit) <= limit then
						return 0
					end
				end
			end
		end
	end
	return best
end

local function reachable(b: Box, floorParams: RaycastParams): boolean
	local origin = b.centre + UP * 6
	local hit = workspace:Raycast(origin, -UP * (16 + b.extent.Y + EPS), floorParams)
	return hit ~= nil and hit.Normal.Y > 0.5 and hit.Position.Y <= b.centre.Y + b.extent.Y + EPS
end

local function report(
	header: string,
	rooms: { [string]: Counts },
	findings: { Finding },
	maxItems: number,
	limit: number
): string
	table.sort(findings, function(a: Finding, b: Finding)
		if a.rank == b.rank then
			return a.line < b.line
		end
		return a.rank > b.rank
	end)
	local names: { string } = {}
	for name in rooms do
		table.insert(names, name)
	end
	table.sort(names)
	local lines = { header, 'Room counts (MeshPart / Block / other / UnionOperation)' }
	local bytes = #header + #lines[2] + 1
	local function append(line: string): boolean
		if bytes + #line + 1 > limit then
			return false
		end
		table.insert(lines, line)
		bytes += #line + 1
		return true
	end
	local omitted = #names
	for _, name in names do
		local c = rooms[name]
		if append(string.format('%s %d/%d/%d/%d', name, c.mesh, c.block, c.other, c.union)) then
			omitted -= 1
		end
	end
	local shown = 0
	for _, item in findings do
		if shown >= maxItems then
			break
		end
		if append(item.line) then
			shown += 1
		end
	end
	if shown < #findings or omitted > 0 then
		table.insert(lines, string.format('Omitted %d findings, %d rooms', #findings - shown, omitted))
	end
	return table.concat(lines, '\n')
end

local function run(root: Instance, opts: Opts?): string
	assert(RunService:IsStudio() and not RunService:IsRunning(), 'PropCheck requires Studio Edit mode')
	assert(root == workspace or root:IsDescendantOf(workspace), 'Expected a root in Workspace')
	local gap = if opts and opts.gap then opts.gap else 0.05
	local overlap = if opts and opts.overlap then opts.overlap else 0.1
	local maxItems = if opts and opts.maxItems then opts.maxItems else math.huge
	assert(gap >= 0 and gap < math.huge and overlap >= 0 and maxItems >= 0, 'Invalid thresholds')
	local limit = if opts and opts.bytes then opts.bytes else 5930
	local names: { [string]: boolean } = {}
	for _, name in if opts and opts.structure then opts.structure else {} do
		names[name] = true
	end
	local attrs: { string } = if opts and opts.structureAttrs then opts.structureAttrs else {}
	local ignored: { [Instance]: boolean } = {}
	if opts and opts.ignore then
		for _, item in opts.ignore do
			ignored[item] = true
		end
	end
	local function pause(n: number)
		if n % 300 == 0 then
			task.wait()
		end
	end

	local boxes: { [BasePart]: Box } = {}
	local groups: { [Instance]: Group } = {}
	local membership: { [BasePart]: Group } = {}
	local props: { Box } = {}
	local floors: { Instance } = {}
	local zones: { Zone } = {}
	local rooms: { [string]: Counts } = {}
	local grid: { [Vector3]: { Box } } = {}
	local minY = math.huge
	local groupCount, fallbackCount, visited = 0, 0, 0
	for _, p in root:GetDescendants() do
		if not p:IsA('BasePart') then
			continue
		end
		visited += 1
		pause(visited)
		local owner, structure, room = classify(p, root, ignored, names, attrs)
		if room then
			table.insert(zones, { name = room, part = p })
			rooms[room] = { mesh = 0, block = 0, other = 0, union = 0 }
			continue
		end
		if not owner then
			continue
		end
		local b = box(p)
		boxes[p] = b
		minY = math.min(minY, b.centre.Y - b.extent.Y)
		if not p.CanQuery then
			fallbackCount += 1
			cells(b, 0, function(key)
				grid[key] = grid[key] or {}
				table.insert(grid[key], b)
			end)
		end
		if structure then
			if p.CanCollide then
				table.insert(floors, p)
			end
		else
			local group = groups[owner]
			if not group then
				groupCount += 1
				group = { owner = owner, id = groupCount, gap = math.huge, sunk = {}, overlaps = {} }
				groups[owner] = group
			end
			membership[p] = group
			table.insert(props, b)
		end
	end

	local findings: { Finding } = {}
	local function add(rank: number, line: string)
		table.insert(findings, { rank = rank, line = line })
	end
	local floorParams = include(floors)
	floorParams.RespectCanCollide = true
	local query = OverlapParams.new()
	query.FilterType = Enum.RaycastFilterType.Include
	query.FilterDescendantsInstances = { root }
	local outside: Counts = { mesh = 0, block = 0, other = 0, union = 0 }
	local blocks, comparisons = 0, 0
	local pad = gap + 0.02
	for index, a in props do
		pause(index)
		local p = a.part
		local group = membership[p]
		if not countRooms(zones, rooms, p) then
			countPart(outside, p)
		end
		if p:IsA('Part') and p.Shape == Enum.PartType.Block and reachable(a, floorParams) then
			blocks += 1
			local size = p.Size
			add(0, string.format('block prop: %s %.3gx%.3gx%.3g', p:GetFullName(), size.X, size.Y, size.Z))
		end

		-- A single column supplies both SAT candidates and a small support-ray allowlist.
		local top = a.centre.Y + a.extent.Y + pad
		local height = top - minY + pad
		local cf = CFrame.new(a.centre.X, top - height * 0.5, a.centre.Z)
		local size = Vector3.new(2 * (a.extent.X + pad), height, 2 * (a.extent.Z + pad))
		local nearby = workspace:GetPartBoundsInBox(cf, size, query)
		local targets: { Instance } = {}
		local extra: { Box } = {}
		if fallbackCount > 0 then
			local seen: { [BasePart]: boolean } = {}
			cells(a, pad, function(key)
				for _, b in grid[key] or {} do
					local delta = (b.centre - a.centre):Abs()
					if
						not seen[b.part]
						and delta.X <= b.extent.X + a.extent.X + pad
						and delta.Z <= b.extent.Z + a.extent.Z + pad
						and b.centre.Y - b.extent.Y <= top
					then
						seen[b.part] = true
						table.insert(nearby, b.part)
					end
				end
			end)
		end
		for _, other in nearby do
			comparisons += 1
			pause(comparisons)
			local b = boxes[other]
			local peer = membership[other]
			if not b or peer == group then
				continue
			end
			if other.CanQuery then
				table.insert(targets, other)
			else
				table.insert(extra, b)
			end
			if peer and peer.id < group.id then
				continue
			end
			local depth = penetration(a, b)
			-- A ray starting inside a slab misses its top. Actual contact with a
			-- solid box leaves no positive gap, even for a recessed wall sleeve.
			if not peer and depth > EPS then
				if other:IsA('Part') and other.Shape == Enum.PartType.Block then
					group.gap = 0
				end
				if p:GetAttribute('Embedded') == true or group.owner:GetAttribute('Embedded') == true then
					continue
				end
			end
			if depth <= overlap + EPS then
				continue
			end
			local mesh = p:IsA('MeshPart') or other:IsA('MeshPart')
			local hit = { a = p, b = other, depth = depth, uncertain = mesh and not meshContact(a, b, overlap) }
			-- Keep the deepest confirmed member contact, falling back to the
			-- deepest suspect only when nothing in the pair was confirmed.
			local previous = if peer then group.overlaps[peer.owner] else group.sunk[other]
			if previous then
				if previous.uncertain == hit.uncertain and previous.depth >= depth then
					continue
				elseif not previous.uncertain and hit.uncertain then
					continue
				end
			end
			if peer then
				group.overlaps[peer.owner] = hit
			else
				group.sunk[other] = hit
			end
		end
		if group.gap > gap + EPS then
			group.gap = math.min(group.gap, support(a, targets, extra, gap, height))
		end
	end
	if #zones == 0 or outside.mesh + outside.block + outside.other + outside.union > 0 then
		rooms[if #zones == 0 then '(no Room zones)' else '(outside zones)'] = outside
	end
	local floating, sunk, overlaps, uncertain = 0, 0, 0, 0
	local function issue(kind: string, hit: Hit)
		if hit.uncertain then
			uncertain += 1
		end
		add(
			hit.depth,
			string.format(
				'%s %.3f%s %s <> %s',
				kind,
				hit.depth,
				if hit.uncertain then ' obb?' else '',
				hit.a:GetFullName(),
				hit.b:GetFullName()
			)
		)
	end
	for _, group in groups do
		if group.gap > gap + EPS then
			floating += 1
			local distance = if group.gap == math.huge then 'no hit' else string.format('%.3f', group.gap)
			add(group.gap, 'FLOATING gap=' .. distance .. ' ' .. group.owner:GetFullName())
		end
		for _, hit in group.sunk do
			sunk += 1
			issue('SUNK', hit)
		end
		for _, hit in group.overlaps do
			overlaps += 1
			issue('OVERLAP', hit)
		end
	end
	local header = string.format(
		'%d props (%d parts) | FLOATING %d SUNK %d OVERLAP %d (obb? %d) | block props <=10: %d | CanQuery off: %d',
		groupCount,
		#props,
		floating,
		sunk,
		overlaps,
		uncertain,
		blocks,
		fallbackCount
	)
	return report(header, rooms, findings, maxItems, limit)
end

return { Run = run }
