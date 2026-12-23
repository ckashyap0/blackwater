"""Writes art/hq/out/yard/rgb_swap.luau: repoints the yard's SurfaceAppearances from the alpha-channel pictures to the clean ones."""
import json, os
D = "C:/Users/chinm/Downloads/BlackWaterModels/YARD/"; m = {}
for k in ("cabin", "sedan", "wagon", "truck", "lamps", "pipes", "walls", "plates"):
    old = json.load(open(D + k + "/upmap_rgba.json")); new = json.load(open(D + k + "/upmap.json"))
    for f, i in old.items():
        if not f.startswith("CarBodyW"): m[i] = new[f]
rows = "\n".join(f'\t["{a}"] = "{b}",' for a, b in m.items())
open("art/hq/out/yard/rgb_swap.luau", "w", newline="\n").write("local NEW = {\n" + rows + "\n}\n" + r'''
local function id(s) return tostring(s or ""):match("%d+") or "" end
local n, skip, by = 0, {}, {}
local roots = { workspace.BlackwaterAuthoring, game.ServerStorage.R55_Kits }
local list = {}
for _, r in roots do for _, d in r:GetDescendants() do if d:IsA("SurfaceAppearance") and NEW[id(d.NormalMap)] then list[#list + 1] = d end end end
for _, d in list do
	local c = NEW[id(d.ColorMap)] or NEW[id(d:GetAttribute("OldColorMap"))]
	if not c then skip[d.Parent.Name .. " " .. d.ColorMap] = true continue end
	local s = Instance.new("SurfaceAppearance") -- a clone would keep the blank pack
	s.Name, s.AlphaMode, s.Color = d.Name, d.AlphaMode, d.Color
	s.RoughnessMap, s.MetalnessMap = d.RoughnessMap, d.MetalnessMap
	s.ColorMap, s.NormalMap = "rbxassetid://" .. c, "rbxassetid://" .. NEW[id(d.NormalMap)]
	s.EmissiveMaskContent, s.EmissiveStrength, s.EmissiveTint = d.EmissiveMaskContent, d.EmissiveStrength, d.EmissiveTint
	for k, v in d:GetAttributes() do if k ~= "OldColorMap" then s:SetAttribute(k, v) end end
	s:SetAttribute("R55OldColor", d.ColorMap) s:SetAttribute("R55OldNormal", d.NormalMap)
	for _, t in d:GetTags() do s:AddTag(t) end
	for _, k in d:GetChildren() do k.Parent = s end
	local p = d.Parent
	d:Destroy() s.Parent = p
	n += 1 by[p.Name] = (by[p.Name] or 0) + 1
	if n % 100 == 0 then task.wait() end
end
game:GetService("ChangeHistoryService"):SetWaypoint("R55 clean yard maps")
local o = { "swapped " .. n .. " of " .. #list }
for k, v in by do o[#o + 1] = k .. " " .. v end
for k in skip do o[#o + 1] = "SKIP " .. k end
return table.concat(o, "\n")
''')
print(len(m), "pictures")
