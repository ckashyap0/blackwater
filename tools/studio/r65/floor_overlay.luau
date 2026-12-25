-- Edit. Hides the overlays of an old floor that lies just under new slabs (R65, the black edge in the lift hall). Copy in ServerStorage.BackupR65.
local Y = workspace.BlackwaterAuthoring.SurfaceYard
local bk = game.ServerStorage:FindFirstChild("BackupR65")
if not bk then bk = Instance.new("Folder") bk.Name = "BackupR65" bk.Parent = game.ServerStorage end
local out = {}
for _, p in { Y["01_Ground"].ShaftHallFloor } do
	if not bk:FindFirstChild(p.Name) then
		local c = p:Clone() c:SetAttribute("BackupOf", p:GetFullName()) c.Parent = bk
	end
	local n = 0
	for _, t in p:GetChildren() do
		if t:IsA("Decal") and t:GetAttribute("R65Was") == nil then -- (a Texture is a Decal too)
			t:SetAttribute("R65Was", t.Transparency) t.Transparency = 1 n += 1
		end
	end
	table.insert(out, p.Name .. " (" .. p.ClassName .. ", see-through " .. p.Transparency .. "): " .. n .. " overlays hidden")
end
local w = game.ServerStorage:FindFirstChild("ArtTools") and game.ServerStorage.ArtTools:FindFirstChild("WarmHolders")
table.insert(out, w and (#w.Source .. " chars: " .. w.Source:sub(1, 900)) or "no WarmHolders")
return table.concat(out, "\n")
