"""Headlamp glow on the crew car's wings, as an emissive mask in the UVs the body already has (mesh and paint stay as they are).
Runs inside Blender in seconds, no bake:  blender -b --python art/hq/kits/car_body_glow.py -- YardBody.fbx OUT.png
Same formula as lamp_spill() in yard_car.py, which does the ring, grille and bumper.
"""
import sys

import bpy
import numpy as np

src, out = sys.argv[sys.argv.index("--") + 1:][:2]
N = 1024
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=src, use_custom_normals=True, use_image_search=False)
o = bpy.data.objects["Car_Body"]
me = o.data
me.calc_loop_triangles()
M = np.array(o.matrix_world)
co = np.array([v.co for v in me.vertices]) @ M[:3, :3].T + M[:3, 3]      # studs
P = np.stack([-co[:, 0], co[:, 2], co[:, 1]], 1)                         # car frame: X right, Y up, front is -Z
print("BODY size", np.ptp(P, 0).round(2), "front", P[:, 2].min().round(2))
uv = np.empty(len(me.loops) * 2, np.float32)
me.uv_layers[0].data.foreach_get("uv", uv)
uv = uv.reshape(-1, 2)
cn = np.array([n.vector for n in me.corner_normals]) @ np.linalg.inv(M[:3, :3])
cn = np.stack([-cn[:, 0], cn[:, 2], cn[:, 1]], 1)
cn /= np.maximum(np.linalg.norm(cn, axis=1, keepdims=True), 1e-9)
mask = np.zeros((N, N), np.float32)
hit = np.zeros((N, N), bool)
other = np.zeros((N, N), bool)              # texels of the rest of the body: the glow must not spread into them (roof edge, 25 December)
smooth = lambda t: np.clip(t, 0, 1) ** 2 * (3 - 2 * np.clip(t, 0, 1))
for t in me.loop_triangles:
    v, l = list(t.vertices), list(t.loops)
    front = P[v, 2].min() <= -5.6
    q = uv[l] * N - .5
    lo, hi = np.floor(q.min(0)).astype(int) - 1, np.ceil(q.max(0)).astype(int) + 2
    lo, hi = np.maximum(lo, 0), np.minimum(hi, N)
    gx, gy = np.meshgrid(np.arange(lo[0], hi[0]), np.arange(lo[1], hi[1]))
    a, b, c = q
    den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(den) < 1e-9 or gx.size == 0:
        continue
    w0 = ((b[1] - c[1]) * (gx - c[0]) + (c[0] - b[0]) * (gy - c[1])) / den
    w1 = ((c[1] - a[1]) * (gx - c[0]) + (a[0] - c[0]) * (gy - c[1])) / den
    W = np.stack([w0, w1, 1 - w0 - w1], -1)
    inside = (W > -.35 / max(np.ptp(q, 0).max(), 1)).all(-1)
    if not inside.any():
        continue
    if not front:
        other[gy[inside], gx[inside]] = True
        continue
    W = W[inside]
    p, n = W @ P[v], W @ cn[l]
    side = np.sign(p[:, :1])
    d = np.concatenate([2.42 - np.abs(p[:, :1]), 2.13 - p[:, 1:2], -8.08 - p[:, 2:3]], 1)
    r2 = (d * d).sum(1)
    r = np.sqrt(np.maximum(r2, 1e-4))
    ndl = np.maximum((np.concatenate([n[:, :1] * side, n[:, 1:]], 1) * d).sum(1) / r, 0)
    e = (.25 + .75 * ndl) / (1 + r2 / .2) * smooth((1.9 - r) / 1.4)
    mask[gy[inside], gx[inside]] = np.maximum(mask[gy[inside], gx[inside]], e)
    hit[gy[inside], gx[inside]] = True
print("GLOW texels used twice", int((hit & other & (mask > .01)).sum()))
mask[other] = 0
hit &= ~other
for _ in range(6):                            # carry the edge of every island outwards
    g = np.where(hit, mask, 0)
    s, k = np.zeros_like(g), np.zeros_like(g)
    for ax, st in ((0, 1), (0, -1), (1, 1), (1, -1)):
        s += np.roll(g, st, ax)
        k += np.roll(hit, st, ax)
    new = ~hit & ~other & (k > 0)
    mask[new] = s[new] / k[new]
    hit |= new
im = bpy.data.images.new("glow", N, N, alpha=False)
im.colorspace_settings.name = "Non-Color"
px = np.ones((N, N, 4), np.float32)
px[..., :3] = np.clip(mask, 0, 1)[..., None]
im.pixels.foreach_set(px.ravel())
im.filepath_raw = out
im.file_format = "PNG"
im.save()
print("GLOW brightest", float(mask.max()), "lit part of the sheet", float((mask > .02).mean()))
