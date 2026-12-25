"""python tools/studio/r65/contact.py <out.txt> <SurfaceYard child>  PropCheck on one yard building (Studio Edit, read only)"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
import studio_bridge as B
src = open(os.path.join(os.path.dirname(__file__), "..", "PropCheck.luau"), encoding="utf-8").read()
code = "local M=(function()\n" + src.replace("--!strict", "", 1) + "\nend)()\nreturn M.Run(workspace.BlackwaterAuthoring.SurfaceYard['" + sys.argv[2] + "'],{structure={'Shell','Structure','Roof','Facade','R55_Walls'},preset='SurfaceYard',maxItems=60,bytes=7000})"
b = B.Bridge(timeout=58); sid = b.studio_id("Game")
r = b.tool("execute_luau", {"studio_id": sid, "datamodel_type": "Edit", "timeout": 55, "code": code})
open(sys.argv[1], "w", encoding="utf-8").write(str(r[1])); b.close()
