import bpy, sys
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=r"C:\Users\chinm\Downloads\BlackWaterModels\BW2\room1_console\F2_Room1_Console_HQ.fbx")
dg = bpy.context.evaluated_depsgraph_get()
objs = {o.name: o for o in bpy.context.scene.objects if o.type == 'MESH'}
print("objs", sorted(objs))
body = objs["ConsoleBody"]
# world bbox of body in Blender units after import
import numpy as np
ws = [body.matrix_world @ Vector(c) for c in body.bound_box]
mn = Vector((min(v.x for v in ws), min(v.y for v in ws), min(v.z for v in ws)))
mx = Vector((max(v.x for v in ws), max(v.y for v in ws), max(v.z for v in ws)))
print("body bbox", mn, mx)
# studs -> blender: find scale from body height 3.85 studs
h = mx.z - mn.z
k = h / 3.85
print("units per stud", k)
# console local (Roblox) -> Blender: Rx=-Bx, Ry=Bz, Rz=By ; origin = Blender object origin of the assembly datum (floor datum)
# floor datum: body origin is at datum? use the body pivot: bbox centre in Roblox local = (0,1.925,-0.4)
cx = (mn.x + mx.x) / 2; cy = (mn.y + mx.y) / 2
datum = Vector((cx - 0.0 * k, cy - (-0.4) * k, mn.z))   # Rz=-0.4 -> By=-0.4 -> datum y = cy + 0.4k
def to_b(xl, zl, yl):
    return Vector((datum.x - xl * k, datum.y + zl * k, datum.z + yl * k))
ev = body.evaluated_get(dg)
inv = ev.matrix_world.inverted()
def top(xl, zl):
    o = to_b(xl, zl, 6.0)
    d = Vector((0, 0, -1))
    ok, loc, n, i = ev.ray_cast(inv @ o, (inv.to_3x3() @ d).normalized())
    if not ok: return None
    w = ev.matrix_world @ loc
    return (w.z - datum.z) / k
import math
hw = objs["ConsoleHardware"].evaluated_get(dg); hinv = hw.matrix_world.inverted()
def toph(xl, zl):
    o = to_b(xl, zl, 6.0); d = Vector((0,0,-1))
    ok, loc, n, i = hw.ray_cast(hinv @ o, (hinv.to_3x3() @ d).normalized())
    return None if not ok else ((hw.matrix_world @ loc).z - datum.z)/k
pts = {"lamp": (-2.7, -1.88), "grommet": (-3.364, -1.089)}
for r in (0.3,):
    ring=[]
    for a in range(0,360,30):
        xl=-2.7+r*math.cos(math.radians(a)); zl=-1.88+r*math.sin(math.radians(a))
        b=top(xl,zl); h=toph(xl,zl)
        ring.append("%d:%s/%s"%(a, "%.3f"%b if b is not None else "miss", "%.3f"%h if h is not None else "-"))
    print("lamp base ring body/hardware:", " ".join(ring))
for zl in [-1.15,-1.10,-1.05,-1.00,-0.95]:
    print("grommet line zl=%.2f"%zl, top(-3.364, zl), toph(-3.364, zl))

for name, (xl, zl) in pts.items():
    s = [top(xl + dx, zl + dz) for dx, dz in [(0,0),(.15,0),(-.15,0),(0,.15),(0,-.15)]]
    print(name, ["%.4f" % v if v is not None else "miss" for v in s])
row = []
for i in range(0, 25):
    zl = -2.6 + i * 0.15
    v = top(-2.7, zl)
    row.append("%.2f:%s" % (zl, "%.3f" % v if v is not None else "miss"))
print("profile x=2.7:", " ".join(row))
