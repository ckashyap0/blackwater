--!strict
-- Read only. No movement, object creation or external requests.
assert(
	game.PlaceId == 96605018559143 and not game:GetService('RunService'):IsRunning(),
	'Expected BlackWater Game in Edit'
)
local function unique(root: Instance, key: string, recursive: boolean)
	local hit: Instance? = nil
	local items = root:GetChildren()
	if recursive then
		items = root:GetDescendants()
	end
	for _, item in ipairs(items) do
		if item.Name == key then
			assert(not hit, 'Duplicate ' .. key .. ' under ' .. root:GetFullName())
			hit = item
		end
	end
	return assert(hit, 'Missing ' .. key .. ' under ' .. root:GetFullName())
end
local rail: Instance = workspace
for _, key in ipairs({ 'BlackwaterAuthoring', 'Level3', '17_Anomalies', 'B', 'HatRail' }) do
	rail = unique(rail, key, false)
end
local function frame(c: CFrame)
	return { c:GetComponents() }
end
local function describe(obj: Instance)
	local row: any = { path = obj:GetFullName(), kind = obj.ClassName }
	if obj:IsA('Model') then
		local cf, size = obj:GetBoundingBox()
		row.frame = frame(cf)
		row.size = { size.X, size.Y, size.Z }
		row.pivot = frame(obj:GetPivot())
	elseif obj:IsA('BasePart') then
		row.frame = frame(obj.CFrame)
		row.size = { obj.Size.X, obj.Size.Y, obj.Size.Z }
		row.pivot = frame(obj:GetPivot())
		row.color = { obj.Color.R, obj.Color.G, obj.Color.B }
		row.material = obj.Material.Name
		row.variant = obj.MaterialVariant
		row.reflectance = obj.Reflectance
		row.shadow = obj.CastShadow
		row.transparency = obj.Transparency
		row.wetTransparency = obj:GetAttribute('WetTransparency')
		row.anchored = obj.Anchored
		row.query = obj.CanQuery
		row.collide = obj.CanCollide
		row.appearance = obj:FindFirstChildOfClass('SurfaceAppearance') ~= nil
		if obj:IsA('MeshPart') then
			row.mesh = obj.MeshId
		end
	else
		error('Expected part or model: ' .. row.path)
	end
	return row
end
local report: any = {
	place = tostring(game.PlaceId),
	version = game.PlaceVersion,
	utc = os.time(),
	rail = describe(rail),
	slots = {},
	parts = {},
}
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { rail }
local function cast(origin: Vector3, direction: Vector3)
	local hit = workspace:Raycast(origin, direction, params)
	if not hit then
		return { status = 'unproven' }
	end
	local n = hit.Normal
	local p = hit.Position
	return {
		status = 'hit',
		path = hit.Instance:GetFullName(),
		distance = hit.Distance,
		transparency = hit.Instance.Transparency,
		collide = hit.Instance.CanCollide,
		query = hit.Instance.CanQuery,
		normal = { n.X, n.Y, n.Z },
		position = { p.X, p.Y, p.Z },
	}
end
assert(rail:IsA('Model') or rail:IsA('BasePart'))
local look = rail:GetPivot().LookVector
for i = 1, 5 do
	local hook = unique(rail, 'Hook' .. i, false)
	local pin = unique(hook, 'Pin', true)
	assert(pin:IsA('BasePart'), 'Pin must have CFrame')
	local slot: any = {
		hook = describe(hook),
		pin = describe(pin),
		hat = describe(unique(rail, 'Hat' .. i, false)),
		wet = describe(unique(rail, 'Wet' .. i, false)),
	}
	local wet = slot.wet.frame
	local start = Vector3.new(wet[1], slot.hat.frame[2] - slot.hat.size[2] / 2 - 0.05, wet[3])
	slot.forward = cast(pin.Position, look * 3)
	slot.backward = cast(pin.Position, look * -3)
	slot.pinPositiveZ = cast(pin.Position, pin.CFrame.ZVector * 3)
	slot.pinNegativeZ = cast(pin.Position, pin.CFrame.ZVector * -3)
	slot.floor = cast(start, Vector3.new(0, -30, 0))
	if slot.floor.status == 'hit' then
		slot.floor.minusWetY = slot.floor.position[2] - wet[2]
	end
	report.slots[i] = slot
end
for _, obj in ipairs(rail:GetDescendants()) do
	if obj:IsA('BasePart') then
		table.insert(report.parts, describe(obj))
	end
end
report.count = #report.parts
return game:GetService('HttpService'):JSONEncode(report)
