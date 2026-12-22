--!strict
-- Read-only. Capture after the pipe snapshot, never in Play.
assert(game.PlaceId == 96605018559143 and not game:GetService('RunService'):IsRunning(), 'Expected Game Edit')
local level = assert(assert(workspace:FindFirstChild('BlackwaterAuthoring')):FindFirstChild('Level3'))
local wanted = {
	'DosingLure1',
	'DosingLure2',
	'SumpLure',
	'HatchLure',
	'DosingLampSwitch',
	'SumpLampSwitch',
	'HatchLampSwitch',
	'DosePump',
	'DosingSkid',
}
local report: any = {
	place = tostring(game.PlaceId),
	version = game.PlaceVersion,
	utc = os.time(),
	refs = {},
	parts = {},
	lights = {},
	labels = {},
	attachments = {},
	grids = {},
	expected = { refs = {} },
}
local anchors: { BasePart } = {}
local roots: { [Instance]: boolean } = {}
local parts: { BasePart } = {}
local bay = Vector3.new(-88, -275.6, -30.9)
local ids: { [Instance]: number } = {}
local function round(x: number)
	return math.round(x * 1e5) / 1e5
end
local function cf(c: CFrame)
	local values = { c:GetComponents() }
	for i, v in ipairs(values) do
		values[i] = round(v)
	end
	return values
end
local function vec(v: Vector3)
	return { round(v.X), round(v.Y), round(v.Z) }
end
report.bay = vec(bay)
local all = level:GetDescendants()
for i, o in ipairs(all) do
	if o:IsA('BasePart') then
		ids[o] = i
	end
end
for _, key in ipairs(wanted) do
	local matches = {}
	for _, o in ipairs(all) do
		local ref = o:GetAttribute('Ref')
		if ref == key or (ref == nil and o.Parent == level and o.Name == key) then
			local row: any = { path = o:GetFullName(), class = o.ClassName, ref = ref, legacy = ref == nil }
			if o:IsA('PVInstance') then
				row.pivot = cf(o:GetPivot())
			end
			if o:IsA('BasePart') then
				table.insert(anchors, o)
				row.id = ids[o]
				row.size = vec(o.Size)
				row.frame = cf(o.CFrame)
			end
			if o:IsA('Model') then
				roots[o] = true
			end
			if o.Parent and o.Parent ~= level and o.Parent:IsA('Model') then
				roots[o.Parent] = true
			end
			table.insert(matches, row)
		end
	end
	report.refs[key] = matches
	report.expected.refs[key] = #matches
end
local included: { [Instance]: boolean } = {}
for _, o in ipairs(all) do
	if o:IsA('BasePart') then
		local parent = o.Parent
		local delta = o.CFrame:PointToObjectSpace(bay)
		local keep = math.abs(delta.X) <= o.Size.X * 0.5 + 3
			and math.abs(delta.Y) <= o.Size.Y * 0.5 + 3
			and math.abs(delta.Z) <= o.Size.Z * 0.5 + 3
		while parent and parent ~= level do
			if roots[parent] then
				keep = true
				break
			end
			parent = parent.Parent
		end
		if not keep then
			for _, anchor in ipairs(anchors) do
				local q = o.CFrame:PointToObjectSpace(anchor.Position)
				local s = o.Size * 0.5
				if math.abs(q.X) <= s.X + 3 and math.abs(q.Y) <= s.Y + 3 and math.abs(q.Z) <= s.Z + 3 then
					keep = true
					break
				end
			end
		end
		if keep then
			included[o] = true
			table.insert(parts, o)
		end
	end
end
for i, o in ipairs(parts) do
	local tint = o:GetAttribute('LitColor')
	local model = o:FindFirstAncestorOfClass('Model')
	local fidelity = nil
	if o:IsA('MeshPart') or o:IsA('PartOperation') then
		fidelity = o.CollisionFidelity.Name
	end
	report.parts[i] = {
		id = ids[o],
		collision = fidelity,
		path = o:GetFullName(),
		name = o.Name,
		class = o.ClassName,
		ref = o:GetAttribute('Ref'),
		model = model and model:GetFullName(),
		frame = cf(o.CFrame),
		pivot = cf(o:GetPivot()),
		size = vec(o.Size),
		lit = o:GetAttribute('Lit'),
		litColor = typeof(tint) == 'Color3' and tint:ToHex() or nil,
		material = o.Material.Name,
		color = o.Color:ToHex(),
		query = o.CanQuery,
		collide = o.CanCollide,
		transparency = o.Transparency,
	}
end
for _, o in ipairs(all) do
	if o:IsA('Light') or o:IsA('SurfaceGui') or o:IsA('Attachment') then
		local owner = o:FindFirstAncestorWhichIsA('BasePart')
		if o:IsA('SurfaceGui') and o.Adornee and o.Adornee:IsA('BasePart') then
			owner = o.Adornee
		end
		if owner and included[owner] then
			if o:IsA('PointLight') or o:IsA('SpotLight') or o:IsA('SurfaceLight') then
				table.insert(report.lights, {
					path = o:GetFullName(),
					parent = o.Parent and o.Parent:GetFullName(),
					owner = ids[owner],
					kind = o.ClassName,
					range = o.Range,
					shadows = o.Shadows,
					enabled = o.Enabled,
					brightness = o.Brightness,
				})
			elseif o:IsA('SurfaceGui') then
				table.insert(
					report.labels,
					{ path = o:GetFullName(), owner = ids[owner], face = o.Face.Name, size = vec(owner.Size) }
				)
			elseif o:IsA('Attachment') then
				table.insert(
					report.attachments,
					{ path = o:GetFullName(), owner = ids[owner], frame = cf(o.WorldCFrame) }
				)
			end
		end
	end
end
-- Independent ray pass. Row-major RLE: run length, part index, distance, normal.
-- Origin and pixel coordinates recover the exact world hit without repeating X/Y/Z.
local function scan(pump: Vector3)
	local up = Vector3.new(0, 1, 0)
	for _, out in ipairs({ Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) }) do
		local right = up:Cross(out)
		local origin = pump + out * 3
		local runs: any = {}
		local skipped: any = {}
		local counts: { [Instance]: number } = {}
		local blocked = 0
		local last: any = nil
		for j = -16, 16 do
			for i = -16, 16 do
				local start = origin + right * (i / 8) + up * (j / 8)
				local hit = workspace:Raycast(start, out * -6)
				local excluded: { Instance } = {}
				while hit and round(hit.Instance.Transparency) >= 0.95 and #excluded < 8 do
					local part = hit.Instance
					table.insert(excluded, part)
					if not counts[part] then
						table.insert(skipped, {
							id = ids[part] or -1,
							path = part:GetFullName(),
							collide = part.CanCollide,
							query = part.CanQuery,
							transparency = part.Transparency,
							rays = 0,
						})
						counts[part] = #skipped
					end
					local entry = skipped[counts[part]]
					entry.rays = entry.rays + 1
					local params = RaycastParams.new()
					params.FilterType = Enum.RaycastFilterType.Exclude
					params.FilterDescendantsInstances = excluded
					hit = workspace:Raycast(start, out * -6, params)
				end
				local id, depth, n = 0, 0, Vector3.zero
				if hit and round(hit.Instance.Transparency) >= 0.95 then
					id = -2
					blocked = blocked + 1
				elseif hit then
					id = ids[hit.Instance] or -1
					if not included[hit.Instance] then
						id = -1
					end
					depth = round(hit.Distance)
					n = hit.Normal
				end
				local x, y, z = round(n.X), round(n.Y), round(n.Z)
				if last and last[2] == id and last[3] == depth and last[4] == x and last[5] == y and last[6] == z then
					last[1] = last[1] + 1
				else
					last = { 1, id, depth, x, y, z }
					table.insert(runs, last)
				end
			end
		end
		table.insert(report.grids, {
			origin = vec(origin),
			out = vec(out),
			runs = runs,
			count = #runs,
			samples = 1089,
			skipped = skipped,
			blocked = blocked,
		})
	end
end
if #report.refs.DosePump == 1 and report.refs.DosePump[1].frame then
	local p = report.refs.DosePump[1].frame
	scan(Vector3.new(p[1], p[2], p[3]))
end
for _, key in ipairs({ 'parts', 'lights', 'labels', 'attachments', 'grids' }) do
	report.expected[key] = #report[key]
end
return game:GetService('HttpService'):JSONEncode(report)
