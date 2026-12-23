"""R56: runs prop_views2.lua in Edit (reads only) in slices. Writes views2.json (y already +150 for Play)."""
import json, os, sys, time
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(H, "..", "..", "tools", "studio"))
from studio_bridge import Bridge
src = open(os.path.join(H, "prop_views2.lua"), encoding="utf-8").read(); b = Bridge(timeout=110); sid = b.studio_id("Game")
def run(a, z):
    ok, t, _ = b.tool("execute_luau", {"code": src.replace("__A", str(a)).replace("__B", str(z)), "datamodel_type": "Edit", "studio_id": sid})
    t = t.strip()
    try:
        v = json.loads(t); return json.loads(v) if isinstance(v, str) and v[:1] in "[" else v
    except Exception: print(a, t[:300], flush=True); return []
n = int(run(0, 0)); print("kinds", n, flush=True); out = []; i = 1
while i <= n: out += run(i, i + 9); i += 10; time.sleep(.3)
json.dump(out, open(os.path.join(H, "views2.json"), "w"), indent=0)
print("views", len(out), "none", [(x["id"], x.get("vis")) for x in out if x.get("none")]); b.close()
