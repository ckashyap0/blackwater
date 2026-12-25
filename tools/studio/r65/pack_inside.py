"""Texture packs of one building: yard's pack_built.py with a path instead of a top name. Reads only, Studio in Edit mode.

  python tools/studio/r65/pack_inside.py SurfaceYard/15_ShaftHall [more paths under BlackwaterAuthoring]
"""
import pathlib, sys

tool = pathlib.Path(__file__).resolve().parents[1] / "r55" / "pack_built.py"
src = tool.read_text(encoding="utf-8")
old = "workspace.BlackwaterAuthoring[root]:GetDescendants()"
assert src.count(old) == 1, "pack_built.py changed, look at it again"
src = src.replace(old, "(function() local r: any = workspace.BlackwaterAuthoring for n in root:gmatch('[^/]+') do r = r[n] end return r end)():GetDescendants()")
exec(compile(src, str(tool), "exec"), {"__name__": "__main__", "__file__": str(tool)})
