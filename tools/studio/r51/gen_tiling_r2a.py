"""Room 2 tiling MaterialVariants: python gen_tiling_r2a.py > out.lua (needs upmap.json from upload.py).

Creates BW2_TankWall / BW2_TankFloor / BW2_TankSoffit in MaterialService.BW2 and swaps the Clearwell shell's
stand-in variants (parts with R51ShellTemp). Old variant kept in attribute R51VariantFrom.
"""
import json, os

BW2 = r"C:\Users\chinm\Downloads\BlackWaterModels\BW2\room2_a"
HERE = os.path.dirname(os.path.abspath(__file__))
up = {os.path.normpath(k): v for k, v in json.load(open(os.path.join(HERE, "upmap.json"))).items()}
man = json.load(open(os.path.join(BW2, "manifest.json")))


def aid(rel):
    p = os.path.join(BW2, rel.replace("/", os.sep))
    v = str(up.get(os.path.normpath(p), "MISSING"))
    if v.startswith("DUP:"):
        v = str(up[os.path.normpath(v[4:])])
    if v == "SKIP_BLACK":
        return None
    if not v.isdigit():
        raise SystemExit("no upload for " + p + ": " + v)
    return "rbxassetid://" + v


rows = []
for name, t in man["tiling"].items():
    m = t["maps"]
    rows.append('{n="BW2_%s", spt=%s, c=%s, nm=%s, r=%s, m=%s}' % (
        name, float(t["studs_per_tile"]), json.dumps(aid(m["Color"])), json.dumps(aid(m["Normal"])),
        json.dumps(aid(m["Roughness"])), json.dumps(aid(m["Metalness"])) if aid(m["Metalness"]) else "nil"))

print("""local MS = game:GetService("MaterialService")
local bw2 = MS.BW2
for _, r in {%s} do
	local v = bw2:FindFirstChild(r.n) or Instance.new("MaterialVariant")
	v.Name = r.n
	v.BaseMaterial = Enum.Material.Concrete
	v.StudsPerTile = r.spt
	v.ColorMap = r.c
	v.NormalMap = r.nm
	v.RoughnessMap = r.r
	if r.m then v.MetalnessMap = r.m end
	v:SetAttribute("R51Source", "art/hq f2_room2_clearwell_a tiling")
	v.Parent = bw2
end
local n = 0
for _, p in workspace.BlackwaterAuthoring.Level2_R50["01_Shell"].Clearwell:GetChildren() do
	if p:IsA("BasePart") and p:GetAttribute("R51ShellTemp") then
		local nm = p.Name
		local to = (nm:find("Floor") and "BW2_TankFloor") or (nm == "RoofSlab" and "BW2_TankSoffit") or "BW2_TankWall"
		p:SetAttribute("R51VariantFrom", p.MaterialVariant)
		p.Material = Enum.Material.Concrete
		p.MaterialVariant = to
		p.Color = Color3.fromRGB(163, 162, 165)
		p:SetAttribute("R51ShellTemp", nil)
		n += 1
	end
end
return "variants ok, shell parts swapped " .. n""" % ", ".join(rows))
