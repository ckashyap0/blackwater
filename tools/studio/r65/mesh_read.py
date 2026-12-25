"""python tools/studio/r65/mesh_read.py <out.txt> <root> [match] ...pairs separated by ::  (Studio Edit, read only)"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import studio_bridge as B
src = open(os.path.join(os.path.dirname(__file__), "mesh_read.luau"), encoding="utf-8").read()
out = open(sys.argv[1], "w", encoding="utf-8")
b = B.Bridge(timeout=58); sid = b.studio_id("Game")
for job in sys.argv[2:]:
    root, match = (job.split("::") + [""])[:2]
    r = b.tool("execute_luau", {"studio_id": sid, "datamodel_type": "Edit", "timeout": 55,
        "code": src.replace("__ROOT__", root).replace("__MATCH__", match)})
    print("##", root, match, "\n" + str(r[1]), file=out, flush=True)
b.close()
