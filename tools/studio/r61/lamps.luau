-- the hall's high bays and the player's torch as they are right now (Client)
local o={}
for _,l in workspace.Runtime.DescentEnvironment.Level3:GetDescendants() do
	if l:IsA("SpotLight") and l.Parent.Name=="HBLight" and l.Angle>30 then local p=l.Parent.Position
		o[#o+1]=string.format("%4.0f,%4.0f %s B%.2f R%.0f sh%s",p.X,p.Z,l.Enabled and "ON " or "off",l.Brightness,l.Range,l.Shadows and "Y" or "-") end
end
table.sort(o)
local function torch(root) for _,l in root:GetDescendants() do if l:IsA("Light") and l.Enabled then local a=l.Parent local p=a:IsA("Attachment") and a.WorldPosition or a:IsA("BasePart") and a.Position o[#o+1]="torch? "..l:GetFullName().." B"..l.Brightness.." R"..l.Range.." at "..tostring(p) end end end
torch(workspace.CurrentCamera) torch(game.Players.LocalPlayer.Character)
for _,m in workspace:GetChildren() do if m.Name:lower():find("torch") or m.Name:lower():find("flash") or m.Name:lower():find("view") then torch(m) end end
o[#o+1]="cam "..tostring(workspace.CurrentCamera.CFrame.Position)
return table.concat(o,"\n")
