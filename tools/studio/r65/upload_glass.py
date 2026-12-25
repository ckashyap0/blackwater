"""Upload the three wet glass maps to the group (no change to the place). Resumable, ids go to carglass_ids.json."""
import json
import os
import sys

sys.path.insert(0, "tools/studio")
import kit_upload as k

SRC = "C:/Users/chinm/Downloads/BlackWaterModels/YARD/carglass"
OUT = "tools/studio/r65/carglass_ids.json"
c = k.Client(timeout=100)
_, t = c.tool("list_roblox_studios", {})
k.GAME = next(s["id"] for s in json.loads(t[t.find("{"):])["studios"] if s["name"].startswith("Game "))
up = json.load(open(OUT)) if os.path.exists(OUT) else {}
for n in ("Color", "Normal", "Roughness"):
    f = "CarGlassWet_%s.png" % n
    if not up.get(f):
        up[f] = k.upload(c, os.path.join(SRC, f), "Image", "R65_CarGlassWet_" + n)
    print(f, up[f], flush=True)
    json.dump({a: b for a, b in up.items() if b}, open(OUT, "w"), indent=1)
c.close()
