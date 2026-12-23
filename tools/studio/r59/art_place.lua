-- R59: pump tag and three lamp switches (Edit mode, Studio turn held). Run after insert_asset has put both FBX models in the place.
-- Kit parts are cloned out of the inserted package. Safe to run twice.
local IDS = {
	tag = { Color = "100721618097760", Normal = "78581195175533", Rough = "90652684899843", Metal = "121736396123545" },
	lure = { Color = "91604779605107", Normal = "129793432821781", Rough = "100155214738283", Metal = "125529373231645" },
}
local m = workspace.BlackwaterAuthoring.Level3
local SS = game:GetService("ServerStorage")
local out = {}
local kit = SS:FindFirstChild("R59_Kits") or Instance.new("Folder")
kit.Name = "R59_Kits" kit.Parent = SS
local bk = SS:FindFirstChild("BackupR59") or Instance.new("Folder")
bk.Name = "BackupR59" bk.Parent = SS
local SIZE = { F3PumpTag = Vector3.new(1.28, 1.2, .044936), F3LureSwitch = Vector3.new(.743333, 1.39, .493333), F3LureSwitch_Lever = Vector3.new(.393333, .16, .411667) }
local function template(name, set)
	local t = kit:FindFirstChild(name)
	if t then return t end
	local src
	for _, r in { workspace, SS } do for _, d in r:GetDescendants() do if d:IsA("MeshPart") and d.Name == name and not d:IsDescendantOf(kit) then src = d break end end if src then break end end
	assert(src, "not inserted: " .. name)
	t = src:Clone()
	for _, c in t:GetChildren() do c:Destroy() end
	local want = SIZE[name]
	local ratio = (src.Size / src.Size.X) - (want / want.X)
	table.insert(out, name .. " import size " .. tostring(src.Size) .. " ratio error " .. string.format("%.4f", ratio.Magnitude))
	assert(ratio.Magnitude < .02, "axes differ: " .. name)
	t.Size = want t.Anchored = true t.CanCollide = false t.CanTouch = false t.CanQuery = false t.CFrame = CFrame.new()
	t.Color = Color3.new(1, 1, 1) t.Material = Enum.Material.SmoothPlastic
	local s = Instance.new("SurfaceAppearance")
	s.ColorMap = "rbxassetid://" .. IDS[set].Color s.NormalMap = "rbxassetid://" .. IDS[set].Normal
	s.RoughnessMap = "rbxassetid://" .. IDS[set].Rough s.MetalnessMap = "rbxassetid://" .. IDS[set].Metal
	s.Parent = t t.Parent = kit
	return t
end
-- wall frame: origin on the wall face, local -Z out of the wall (LookVector). off = mesh centre from that origin.
local function put(name, set, wall, off, parent)
	local p = template(name, set):Clone()
	p.CFrame = wall * CFrame.new(off) p:SetAttribute("R59Built", true) p.Parent = parent
	return p
end
-- 1. the tag, on the grey box beside the dosing pump (its +Z face), under the skid model
local skid = m["06_Props"].Dosing.F3DosingSkid
if not skid:FindFirstChild("F3PumpTag") then
	local face = CFrame.lookAt(Vector3.new(-92.6, -277.55, -64.89), Vector3.new(-92.6, -277.55, -64.89) + Vector3.zAxis)
	put("F3PumpTag", "tag", face, Vector3.new(0, 0, -.0226 - .004), skid)
	table.insert(out, "tag placed")
end
-- 2. switches: the old box stays as the prompt target, hidden; the outline follows the new model
for _, n in { "DosingLampSwitch", "SumpLampSwitch", "HatchLampSwitch" } do
	local s = m["15_R45"][n]
	if not s:FindFirstChild("F3LureSwitchModel") then
		local b = s:Clone() b:SetAttribute("BackupOf", s:GetFullName()) b.Name = "Replaced_" .. n b.Parent = bk
		local wall = s.CFrame * CFrame.new(0, 0, s.Size.Z / 2)
		local mo = Instance.new("Model") mo.Name = "F3LureSwitchModel"
		local body = put("F3LureSwitch", "lure", wall, Vector3.new(0, .131667, -.246667), mo)
		put("F3LureSwitch_Lever", "lure", wall, Vector3.new(0, -.143333, -.6225), mo)
		mo.PrimaryPart = body mo.Parent = s
		s.Transparency = 1 s.CastShadow = false
		s.Toggle.Transparency = 1 s.Toggle.CastShadow = false
		if s:FindFirstChild("SurfaceGui") then s.SurfaceGui.Enabled = false end
		local ov = Instance.new("ObjectValue") ov.Name = "OutlineTarget" ov.Value = mo ov:SetAttribute("R59", true) ov.Parent = s
		table.insert(out, n .. " done, wall at " .. tostring(wall.Position) .. " facing " .. tostring(wall.LookVector))
	end
end
-- 3. the dosing pump's hit box is invisible: outline the white pump on the skid
local function find(name)
	for _, d in m:GetDescendants() do if d:IsA("BasePart") and d:GetAttribute("Ref") == name then return d end end
end
local dp = find("DosePump")
if dp and not dp:FindFirstChild("OutlineTarget") then
	local ov = Instance.new("ObjectValue") ov.Name = "OutlineTarget" ov.Value = skid.F3DosingSkid__WhiteDirty ov:SetAttribute("R59", true) ov.Parent = dp
	table.insert(out, "DosePump outline link added")
end
return table.concat(out, "\n")
