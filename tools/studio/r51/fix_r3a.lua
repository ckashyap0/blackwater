-- R51 Room 3 fixes after the game-light captures (2026-12-17): dimmer well-glass lamps, shower sign text.
local L2 = workspace.BlackwaterAuthoring.Level2_R50
local out = {}
for _, d in L2["08_Lighting"].ChlorineRoom:GetDescendants() do
	if d:IsA("PointLight") then
		d:SetAttribute("R51Was", ("B%g R%g"):format(d.Brightness, d.Range))
		d.Brightness = 1
		d.Range = 18
		table.insert(out, d:GetFullName())
	end
end
local shower
for _, d in L2["06_Props"].ChlorineRoom:GetDescendants() do
	if d.Name == "L2H_EmergencyShower" then shower = d end
end
assert(shower, "shower missing")
local old = shower.Parent:FindFirstChild("ShowerSignText")
if old then old:Destroy() end
local p = Instance.new("Part")
p.Name = "ShowerSignText"
p.Size = Vector3.new(1.06, 0.72, 0.02)
p.CFrame = shower:GetPivot() * CFrame.new(0, 5.36, -0.216)
p.Anchored = true
p.CanCollide = false
p.CanQuery = false
p.CanTouch = false
p.CastShadow = false
p.Transparency = 1
p:SetAttribute("R51Built", true)
local g = Instance.new("SurfaceGui")
g.Face = Enum.NormalId.Front
g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
g.CanvasSize = Vector2.new(424, 288)
g.LightInfluence = 1
g.Parent = p
local t = Instance.new("TextLabel")
t.Size = UDim2.fromScale(0.9, 0.8)
t.Position = UDim2.fromScale(0.05, 0.1)
t.BackgroundTransparency = 1
t.Text = "EMERGENCY\nSHOWER"
t.TextColor3 = Color3.fromRGB(236, 236, 228)
t.FontFace = Font.new("rbxasset://fonts/families/Arimo.json", Enum.FontWeight.Bold)
t.TextScaled = true
t.Parent = g
p.Parent = shower.Parent
table.insert(out, p:GetFullName())
return table.concat(out, "\n")
