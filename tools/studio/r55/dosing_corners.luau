-- R55: four concrete corner piers on the dosing house. The old north and south walls end there with bare brick of the wrong size.
-- Run in Edit after props_swap.luau. Safe to run again.
local house
for _, d in workspace.BlackwaterAuthoring.SurfaceYard:GetDescendants() do
	if d.Name == 'DosingHouse' then
		house = d
	end
end
local folder = assert(house:FindFirstChild('R55_Props', true), 'props kit is not placed')
for _, d in folder:GetChildren() do
	if d.Name == 'Corner_Pier' then
		d:Destroy()
	end
end
local bottom, top = 101.6, 118.02
for _, c in { { 95, -95, 1, -1 }, { 165, -95, -1, -1 }, { 95, -130, 1, 1 }, { 150, -130, -1, 1 } } do
	local p = Instance.new('Part')
	p.Name = 'Corner_Pier'
	p.Size = Vector3.new(1.4, top - bottom, 1.4)
	p.CFrame = CFrame.new(c[1] + c[3] * 0.48, (top + bottom) / 2, c[2] + c[4] * 0.48)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Material = Enum.Material.Concrete
	p.MaterialVariant = 'BlackwaterConcrete2'
	p.Color = Color3.fromRGB(196, 196, 190)
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p:SetAttribute('R55', true)
	p.Parent = folder
end
return '4 corner piers'
