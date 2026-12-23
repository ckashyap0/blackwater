"""R56: runs texel.lua over every distinct Floor 4 mesh (Edit, reads only), small batches. Writes texel2.csv."""
import os, sys, time
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(H, "..", "..", "tools", "studio"))
from studio_bridge import Bridge
src = open(os.path.join(H, "texel.lua")).read(); b = Bridge(timeout=110); sid = b.studio_id("Game")
rows = {}; n = 1; i = 1; STEP = 10
while i <= n:
    ok, t, _ = b.tool("execute_luau", {"code": src.replace("__A", str(i)).replace("__B", str(i + STEP - 1)), "datamodel_type": "Edit", "studio_id": sid})
    if ok:
        n = max(n, int(t.strip().strip('"').split("\n")[0].split("|")[0]))
        for l in t.strip().strip('"').split("\n")[1:]:
            rows[l.split("|")[0]] = l
    else: print(i, t[:200], flush=True)
    i += STEP; time.sleep(1.2)
    if i % 100 == 1: print(i, len(rows), flush=True)
open(os.path.join(H, "texel2.csv"), "w", encoding="utf-8").write("mesh|count|tris|surface|uv|colormap|px_per_stud|finish|size|example\n" + "\n".join(rows.values()))
print("done", len(rows)); b.close()
