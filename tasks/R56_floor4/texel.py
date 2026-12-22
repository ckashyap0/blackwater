"""R56: runs texel.lua over every distinct Floor 4 mesh (Edit, reads only), small batches. Writes texel.csv."""
import os, sys, time
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(H, "..", "..", "tools", "studio"))
from studio_bridge import Bridge
src = open(os.path.join(H, "texel.lua")).read(); b = Bridge(timeout=110); sid = b.studio_id("Game")
rows = {}; n = 1132; i = 1
while i <= n:
    ok, t, _ = b.tool("execute_luau", {"code": src.replace("__A", str(i)).replace("__B", str(i + 23)), "datamodel_type": "Edit", "studio_id": sid})
    if ok:
        for l in t.strip().strip('"').split("\n")[1:]:
            rows[l.split("|")[0]] = l
    else: print(i, t[:200], flush=True)
    i += 24; time.sleep(.8)
    if i % 240 == 1: print(i, len(rows), flush=True)
open(os.path.join(H, "texel.csv"), "w", encoding="utf-8").write("mesh|count|tris|surface|uv|colormap|px_per_stud|finish|size|example\n" + "\n".join(rows.values()))
print("done", len(rows)); b.close()
