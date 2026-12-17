"""Room 3 tiling MaterialVariants: python gen_tiling_r3.py > out.lua (needs upmap.json from upload.py).

Creates BW2_ChlorTile / BW2_ChlorDado / BW2_QuarryFloor / BW2_CreamPaint in MaterialService.BW2 and prints
DADO_ID (the dado colour map, used as a Texture on 1-stud liners so the band always lines up). place_r3.lua
puts the liners and floor finishes on.
"""
import json, os

BW2 = r"C:\Users\chinm\Downloads\BlackWaterModels\BW2\room3"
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
	v:SetAttribute("R51Source", "art/hq f2_room3_chlorine tiling")
	v.Parent = bw2
end
return "variants ok; DADO_ID %s""" % (", ".join(rows), aid(man["tiling"]["ChlorDado"]["maps"]["Color"])))
