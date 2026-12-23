"""Roblox draws a SurfaceAppearance without its colour when the Color or Normal picture carries an alpha channel
(seen 2026-12-22 on the truck, lamps and barrier; both pictures must be clean). This drops the unused alpha channel of the Color
and Normal maps in the yard kit folders and removes them from upmap.json, so kit_upload.py sends them again.
Old ids are kept in upmap_rgba.json.   python tools/studio/r55/rgb_maps.py <folder> [...]
"""
import json, os, sys
from PIL import Image
for d in sys.argv[1:]:
    p = os.path.join(d, "upmap.json"); up = json.load(open(p)); old = {}
    for f in sorted(os.listdir(d)):
        if not f.endswith(("_Color.png", "_Normal.png")): continue
        i = Image.open(os.path.join(d, f)); i.load()
        if i.mode != "RGBA": continue
        if i.getchannel("A").getextrema() != (255, 255): print("alpha in use, left alone:", f); continue
        i.convert("RGB").save(os.path.join(d, f))
        if f in up: old[f] = up.pop(f)
    if old: json.dump(old, open(os.path.join(d, "upmap_rgba.json"), "w"), indent=1); json.dump(up, open(p, "w"), indent=1)
    print(d, "to send again:", len(old))
