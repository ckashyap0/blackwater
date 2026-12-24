-- Swaps Truck_HubFront, Truck_HubRear and Truck_Chassis for the turned meshes (truck_turn.py), on the yard truck and in the kit.
-- Needs the uploaded package in Workspace as R55_truckturn. DRY = true only reports.
local DRY = true
local SS = game:GetService('ServerStorage')
local NAMES = { Truck_HubFront = true, Truck_HubRear = true, Truck_Chassis = true }
local raw = workspace:FindFirstChild('R55_truckturn')
local out, todo = {}, {}
for _, root in { workspace, SS, game:GetService('ReplicatedStorage') } do
	for _, d in root:GetDescendants() do
		if NAMES[d.Name] and d:IsA('MeshPart') and not (raw and d:IsDescendantOf(raw)) then
			local path = d:GetFullName()
			local skip = path:find('Backup', 1, true) ~= nil
			out[#out + 1] = (skip and 'SKIP ' or 'SWAP ') .. path .. ' ' .. d.MeshId .. ' ' .. tostring(d.Position)
			if not skip then
				todo[#todo + 1] = d
			end
		end
	end
end
if DRY then
	return table.concat(out, '\n')
end
assert(raw, 'package missing')
-- a second run (a better version of the same meshes) keeps the first backup, which holds the originals
local backup = SS.BackupR55:FindFirstChild('TruckTurn') or Instance.new('Folder')
backup.Name = 'TruckTurn'
for _, old in todo do
	local new = assert(raw:FindFirstChild(old.Name, true), 'mesh missing ' .. old.Name):Clone() -- never edit the package itself
	local k = new.Size.X / old.Size.X
	assert(
		math.abs(new.Size.Y / old.Size.Y / k - 1) < 0.002 and math.abs(new.Size.Z / old.Size.Z / k - 1) < 0.002,
		old.Name .. ' has another shape'
	)
	for _, c in new:GetChildren() do
		c:Destroy()
	end
	for _, c in old:GetChildren() do
		c:Clone().Parent = new
	end
	for _, p in
		{
			'Size',
			'CFrame',
			'PivotOffset',
			'Anchored',
			'CanCollide',
			'CanTouch',
			'CanQuery',
			'CastShadow',
			'CollisionFidelity',
			'CollisionGroup',
			'RenderFidelity',
			'Material',
			'MaterialVariant',
			'Color',
			'Transparency',
			'Reflectance',
			'TextureID',
			'DoubleSided',
			'Locked',
			'Massless',
		}
	do
		if new[p] ~= old[p] then
			new[p] = old[p]
		end
	end
	for a, v in old:GetAttributes() do
		new:SetAttribute(a, v)
	end
	for _, t in old:GetTags() do
		new:AddTag(t)
	end
	new:SetAttribute('R55Turned', old:GetAttribute('R55Turned') or old.MeshId)
	local parent = old.Parent
	old:SetAttribute('BackupOf', old:GetFullName())
	old.Parent = if old:GetAttribute('R55Turned') then nil else backup
	new.Parent = parent
	out[#out + 1] = 'DONE '
		.. new:GetFullName()
		.. ' '
		.. new.MeshId
		.. ' size off '
		.. (new.Size - old.Size).Magnitude
		.. ' place off '
		.. (new.Position - old.Position).Magnitude
end
-- the client's preload copies of the old meshes (ReplicatedStorage.BW_WarmHolders, made by ArtTools.WarmHolders)
local newOf = {}
for _, old in todo do
	newOf[old.MeshId] = raw:FindFirstChild(old.Name, true)
end
local warm = game:GetService('ReplicatedStorage'):FindFirstChild('BW_WarmHolders', true)
for _, h in warm and warm:GetDescendants() or {} do
	local src = h:IsA('MeshPart') and newOf[h.MeshId]
	if src then
		local new = src:Clone()
		for _, c in new:GetChildren() do
			c:Destroy()
		end
		for _, c in h:GetChildren() do
			c:Clone().Parent = new
		end
		for _, p in
			{
				'Name',
				'Size',
				'CFrame',
				'Anchored',
				'Transparency',
				'CanCollide',
				'CanTouch',
				'CanQuery',
				'CastShadow',
				'Massless',
				'Material',
				'MaterialVariant',
				'Color',
				'TextureID',
			}
		do
			new[p] = h[p]
		end
		for a, v in h:GetAttributes() do
			new:SetAttribute(a, v)
		end
		new.Parent = h.Parent
		out[#out + 1] = 'WARM ' .. h:GetFullName() .. ' ' .. h.MeshId .. ' to ' .. new.MeshId
		h:Destroy()
	end
end
backup.Parent = SS.BackupR55
raw:Destroy()
game:GetService('ChangeHistoryService'):SetWaypoint('R55 truck faces turned')
return table.concat(out, '\n')
