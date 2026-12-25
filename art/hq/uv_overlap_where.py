"""Name the faces that share atlas pixels: blender -b --factory-startup --python art/hq/uv_overlap_where.py -- <kit>.fbx <mesh>
Prints, for each overlapping pair, the shared pixels (2048 grid), both face centres (kit axes: X, up, front) and both materials."""
import bpy, sys, numpy as np
from collections import Counter
fbx, name = sys.argv[sys.argv.index('--')+1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=fbx)
N = 2048; o = bpy.data.objects[name]; m = o.data; m.calc_loop_triangles(); L = m.uv_layers[0].data
own = -np.ones((N, N), np.int32); pairs = Counter()
for t in m.loop_triangles:
    p = np.array([L[i].uv[:] for i in t.loops])*N; lo = np.floor(p.min(0)).astype(int).clip(0, N-1); hi = np.ceil(p.max(0)).astype(int).clip(0, N-1)
    d = (p[1,1]-p[2,1])*(p[0,0]-p[2,0])+(p[2,0]-p[1,0])*(p[0,1]-p[2,1])
    if abs(d) < 1e-6: continue
    X, Y = np.meshgrid(np.arange(lo[0], hi[0]+1)+.5, np.arange(lo[1], hi[1]+1)+.5)
    a = ((p[1,1]-p[2,1])*(X-p[2,0])+(p[2,0]-p[1,0])*(Y-p[2,1]))/d; b = ((p[2,1]-p[0,1])*(X-p[2,0])+(p[0,0]-p[2,0])*(Y-p[2,1]))/d
    k = (a > .02) & (b > .02) & (a+b < .98); s = (slice(lo[1], hi[1]+1), slice(lo[0], hi[0]+1)); w = own[s]
    for q, c in zip(*np.unique(w[k & (w >= 0)], return_counts=True)): pairs[(int(q), t.polygon_index)] += int(c)
    w[k] = t.polygon_index
ctr = lambda i: tuple(round(v, 2) for v in (o.matrix_world @ m.polygons[i].center))
print('PAIR used', int((own >= 0).sum()), 'shared', sum(pairs.values()))
for (a, b), c in pairs.most_common(25): print('PAIR', c, ctr(a), ctr(b), m.materials[m.polygons[a].material_index].name if m.materials else '')
