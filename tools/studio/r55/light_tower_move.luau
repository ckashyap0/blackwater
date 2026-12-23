-- R55: the laydown light tower stood inside the wall of digester A (it did before R55 too). Moves every piece of it 26 studs south.
-- Old place kept in attribute R55From. MOVE=false only reports. Running it again after a move does nothing.
local MOVE = false
local shift = Vector3.new(0, 0, -26)
local laydown = workspace.BlackwaterAuthoring.SurfaceYard['17_Works'].Laydown
local tower = laydown.LightTower
local pieces, seen, notes = {}, {}, {}
local function add(p)
	if p:IsA('BasePart') and not seen[p] then
		seen[p] = true
		pieces[#pieces + 1] = p
	end
end
for _, p in tower:GetDescendants() do
	add(p)
end
for _, p in laydown:GetDescendants() do
	if p:IsA('BasePart') and p:FindFirstAncestor('R55_Props') then
		local flat = Vector3.new(p.Position.X - 80, 0, p.Position.Z - 113)
		if flat.Magnitude < 7 then
			add(p)
		end
	end
end
if tower:GetAttribute('R55Moved') then
	return 'already moved'
end
local low, high = Vector3.one * 1e9, Vector3.one * -1e9
for _, p in pieces do
	notes[#notes + 1] = p.Name .. ' ' .. tostring(p.Position) .. ' kids ' .. #p:GetChildren()
	low, high = low:Min(p.Position - p.Size / 2), high:Max(p.Position + p.Size / 2)
end
local middle, size = (low + high) / 2 + shift, high - low
for _, q in workspace:GetPartBoundsInBox(CFrame.new(middle + Vector3.new(0, 1, 0)), size + Vector3.new(1, -1.5, 1)) do
	if not seen[q] then
		notes[#notes + 1] = 'IN THE WAY ' .. q:GetFullName() .. ' ' .. tostring(q.Size) .. tostring(q.Position)
	end
end
if MOVE then
	for _, p in pieces do
		p:SetAttribute('R55From', p.CFrame)
		p.CFrame += shift
	end
	tower:SetAttribute('R55Moved', true)
end
return #pieces .. ' pieces, box ' .. tostring(size) .. ' to ' .. tostring(middle) .. '\n' .. table.concat(notes, '\n')
