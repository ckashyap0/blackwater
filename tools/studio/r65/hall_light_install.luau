-- Edit (R65): the lift hall's light, version A (25 December, morning). Old values stay on each light in R65Was*, clones in ServerStorage.BackupR65.
-- Undo: write the R65Was* values back and delete the three FillLight parts.
local Y = workspace.BlackwaterAuthoring.SurfaceYard
local A = Y["15_ShaftHall"].ShaftHallKit.LightAnchors
local L = Y["02_ShaftHeadHouse"].ShaftTower.Lamps
local SS = game.ServerStorage
local bk = SS:FindFirstChild("BackupR65") or Instance.new("Folder") bk.Name = "BackupR65" bk.Parent = SS
for name, src in { HallLightAnchors = A, HeadHouseLamps = L } do
	if not bk:FindFirstChild(name) then local c = src:Clone() c.Name = name c:SetAttribute("BackupOf", src:GetFullName()) c.Parent = bk end
end
local function set(light, props)
	for k, v in props do if light:GetAttribute("R65Was" .. k) == nil then light:SetAttribute("R65Was" .. k, light[k]) end light[k] = v end
end
local lamps, heads = 0, 0
for _, l in A:GetDescendants() do if l:IsA("SpotLight") and l.Parent.Name == "LampLight" then lamps += 1 set(l, { Brightness = 4, Range = 26, Angle = 95 }) end end
for _, l in L:GetDescendants() do if l:IsA("SpotLight") and l.Parent.Name == "Lens" then heads += 1 set(l, { Range = 20 }) end end
assert(lamps == 7 and heads == 2, "lamps " .. lamps .. " heads " .. heads)
for _, c in A:GetChildren() do if c.Name == "FillLight" then c:Destroy() end end
-- The metal posts of the lift door (x 9 and -9) mirror a light that stands to the side of the door. A fill between the posts
-- (x -8 to 8) never mirrors toward someone walking down the middle; a side fill close to the door wall (z -19) only from the doorway.
-- The middle fill's range ends before the posts of the front entrance (z -54): at range 32 it shone white in them, seen from the yard.
for _, f in { { Vector3.new(-20, 114, -19), 1.35, 33 }, { Vector3.new(3, 114, -31), 1.9, 25 }, { Vector3.new(27, 114, -19), 1.5, 35 } } do
	local p = Instance.new("Part")
	p.Name = "FillLight" p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.CastShadow = false
	p.Transparency = 1 p.Size = Vector3.one * .2 p.Position = f[1]
	local l = Instance.new("PointLight")
	l.Brightness = f[2] l.Range = f[3] l.Color = Color3.fromRGB(255, 180, 110) l.Shadows = false l.Parent = p
	p.Parent = A
end
return lamps .. " hall lamps, " .. heads .. " head house lamps, 3 fills; backup: " .. #bk.HallLightAnchors:GetChildren() .. " + " .. #bk.HeadHouseLamps:GetDescendants()
