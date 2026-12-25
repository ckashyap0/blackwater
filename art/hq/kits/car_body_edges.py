"""Smooth paint wear round the car's headlamp and grille opening, in the maps the body already has (R65, order of the lead).
The baker left a comb of single pale pixels along the sharp edges; the headlamp glow makes it a ragged line. Mesh, UVs, glow and
the rest of the paint stay as they are. Runs inside Blender in seconds, no bake:

  blender -b --factory-startup --python art/hq/kits/car_body_edges.py -- YARD/body OUTDIR

Writes CarBody_Overlay.png and CarBody_Rough.png (and the normal map, if it has the comb too) to OUTDIR and prints how ragged the
edge line was and is: the mean step from one pixel to the next along the edge, 0 to 255.
"""
import os
import sys

import bpy
import numpy as np

src, out = sys.argv[sys.argv.index("--") + 1:][:2]
os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=os.path.join(src, "YardBody.fbx"), use_custom_normals=True, use_image_search=False)
o = bpy.data.objects["Car_Body"]
me = o.data
me.calc_loop_triangles()
M = np.array(o.matrix_world)
co = np.array([v.co for v in me.vertices]) @ M[:3, :3].T + M[:3, 3]
P = np.stack([-co[:, 0], co[:, 2], co[:, 1]], 1)                         # car frame: X right, Y up, front is -Z
uv = np.empty(len(me.loops) * 2, np.float32)
me.uv_layers[0].data.foreach_get("uv", uv)
uv = uv.reshape(-1, 2)
N = 2048
BAND, LINE = 7.0, 1.6                                                    # pixels: what is redrawn, width of the new wear line


def read(name):
    im = bpy.data.images.load(os.path.join(src, name))
    im.colorspace_settings.name = "Non-Color"
    im.alpha_mode = "CHANNEL_PACKED"
    a = np.empty(N * N * 4, np.float32)
    im.pixels.foreach_get(a)
    return a.reshape(N, N, 4)


def write(name, a):
    im = bpy.data.images.new(name, N, N, alpha=True, float_buffer=False)
    im.colorspace_settings.name = "Non-Color"
    im.alpha_mode = "CHANNEL_PACKED"
    im.pixels.foreach_set(np.clip(a, 0, 1).astype(np.float32).ravel())
    im.filepath_raw = os.path.join(out, name)
    im.file_format = "PNG"
    im.save()


# the opening: every sharp edge or UV border whose two ends lie on its rim or in its recess
box = lambda p: (abs(p[0]) < 3.0) & (1.6 < p[1] < 2.56) & (p[2] < -7.55)
near = np.array([box(p) for p in P])
sides = {}
for f in me.polygons:
    ls = list(f.loop_indices)
    for a, b in zip(ls, ls[1:] + ls[:1]):
        va, vb = me.loops[a].vertex_index, me.loops[b].vertex_index
        ka, kb = tuple(np.round(P[va], 3)), tuple(np.round(P[vb], 3))
        sides.setdefault(tuple(sorted((ka, kb))), []).append((f.index, a, b, near[va] and near[vb]))
nor = np.array([f.normal for f in me.polygons])
seg, faces = [], set()
for ss in sides.values():
    if not ss[0][3]:
        continue
    if len(ss) == 2 and nor[ss[0][0]] @ nor[ss[1][0]] > .9:
        continue
    for f, a, b, _ in ss:
        seg.append((uv[a] * N - .5, uv[b] * N - .5))
        faces.add(f)
print("EDGES", len(seg), "sides on", len(faces), "faces")

dist = np.full((N, N), 1e9, np.float32)                                  # distance to the nearest of these edges
for a, b in seg:
    lo = np.maximum(np.floor(np.minimum(a, b) - BAND - 2).astype(int), 0)
    hi = np.minimum(np.ceil(np.maximum(a, b) + BAND + 3).astype(int), N)
    gx, gy = np.meshgrid(np.arange(lo[0], hi[0]), np.arange(lo[1], hi[1]))
    d = b - a
    t = np.clip(((gx - a[0]) * d[0] + (gy - a[1]) * d[1]) / max(d @ d, 1e-6), 0, 1)
    q = np.hypot(gx - a[0] - t * d[0], gy - a[1] - t * d[1])
    w = dist[lo[1]:hi[1], lo[0]:hi[0]]
    np.minimum(w, q, out=w)

mine, other = np.zeros((N, N), bool), np.zeros((N, N), bool)             # texels of these faces, texels of the rest of the body
for t in me.loop_triangles:
    q = uv[list(t.loops)] * N - .5
    lo, hi = np.maximum(np.floor(q.min(0)).astype(int), 0), np.minimum(np.ceil(q.max(0)).astype(int) + 1, N)
    gx, gy = np.meshgrid(np.arange(lo[0], hi[0]), np.arange(lo[1], hi[1]))
    a, b, c = q
    den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(den) < 1e-9 or gx.size == 0:
        continue
    w0 = ((b[1] - c[1]) * (gx - c[0]) + (c[0] - b[0]) * (gy - c[1])) / den
    w1 = ((c[1] - a[1]) * (gx - c[0]) + (a[0] - c[0]) * (gy - c[1])) / den
    ins = (w0 >= 0) & (w1 >= 0) & (w0 + w1 <= 1)
    (mine if t.polygon_index in faces else other)[gy[ins], gx[ins]] = True

todo = (dist < BAND) & ~(other & ~mine)
good = mine & (dist >= BAND)


def blur(a, r):
    k = np.exp(-.5 * (np.arange(-3 * r, 3 * r + 1) / r) ** 2)
    k /= k.sum()
    for ax in (0, 1):
        a = np.apply_along_axis(np.convolve, ax, a, k, mode="same")
    return a


ys, xs = np.nonzero(todo)
pieces = [(slice(max(ys.min() - 40, 0), ys.max() + 41), slice(max(xs.min() - 40, 0), xs.max() + 41))]
sy, sx = pieces[0]
weight = blur(good[sy, sx].astype(np.float32), 6)


def ragged(a):
    """Mean step between neighbours on the first two pixels along the edges."""
    m = (dist < 2) & todo
    s = [np.abs(np.diff(a, axis=k))[(m[1:] & m[:-1]) if k == 0 else (m[:, 1:] & m[:, :-1])] for k in (0, 1)]
    return 255 * np.minimum(s[0].mean(), s[1].mean()) if len(s[0]) and len(s[1]) else 0


def clean(a, line):
    """The band gets the paint from beside it (from these faces only) plus one even line of wear, fading into the old picture."""
    part = a[sy, sx]
    fill = blur(np.where(good[sy, sx], part, 0), 6) / np.maximum(weight, 1e-4)
    d = dist[sy, sx]
    fill = np.where(weight > 1e-3, fill, part[good[sy, sx]].mean()) + line * np.exp(-(d / LINE) ** 2)
    keep = np.clip((d - (BAND - 3)) / 3, 0, 1)
    new = a.copy()
    new[sy, sx] = np.where(todo[sy, sx], fill * (1 - keep) + part * keep, part)
    return new


over, rough = read("CarBody_Overlay.png"), read("CarBody_Rough.png")
print("RAGGED before: paint mask %.1f, roughness %.1f" % (ragged(over[..., 3]), ragged(rough[..., 0])))
new = over.copy()
for ch in range(3):
    new[..., ch] = clean(over[..., ch], 0)
new[..., 3] = clean(over[..., 3], .28)
r2 = rough.copy()
for ch in range(3):
    r2[..., ch] = clean(rough[..., ch], .1)
print("RAGGED after:  paint mask %.1f, roughness %.1f" % (ragged(new[..., 3]), ragged(r2[..., 0])))
print("CHANGED %.2f%% of the picture" % (100 * (np.abs(new - over).max(2) > .004).mean()))
write("CarBody_Overlay.png", new)
write("CarBody_Rough.png", r2)
