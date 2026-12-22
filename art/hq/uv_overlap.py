"""Find texture islands packed on top of each other in a delivered FBX. verify.py does not catch this:
the maps look fine, but one part shows another part's paint.

  blender -b --factory-startup --python art/hq/uv_overlap.py -- <kit>.fbx [mesh names]

Prints the share of used atlas pixels that two or more faces claim, per mesh. Above 0.05% look at the prop
up close. Same-material overlaps (a pipe coil folded on itself) are harmless.
"""
import bpy, sys, numpy as np
fbx = sys.argv[sys.argv.index('--')+1]; names = sys.argv[sys.argv.index('--')+2:]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=fbx)
N = 1024
for o in sorted(bpy.data.objects, key=lambda o:o.name):
    if o.type != 'MESH' or (names and o.name not in names): continue
    m = o.data; m.calc_loop_triangles(); uv = np.array([l.uv[:] for l in m.uv_layers[0].data])
    cnt = np.zeros((N,N), np.uint16); own = -np.ones((N,N), np.int32); bad = {}
    for t in m.loop_triangles:
        p = uv[list(t.loops)]*N; lo = np.floor(p.min(0)).astype(int).clip(0,N-1); hi = np.ceil(p.max(0)).astype(int).clip(0,N-1)
        d = (p[1,1]-p[2,1])*(p[0,0]-p[2,0])+(p[2,0]-p[1,0])*(p[0,1]-p[2,1])
        if abs(d) < 1e-6: continue
        X,Y = np.meshgrid(np.arange(lo[0],hi[0]+1)+.5, np.arange(lo[1],hi[1]+1)+.5)
        a = ((p[1,1]-p[2,1])*(X-p[2,0])+(p[2,0]-p[1,0])*(Y-p[2,1]))/d; b = ((p[2,1]-p[0,1])*(X-p[2,0])+(p[0,0]-p[2,0])*(Y-p[2,1]))/d
        k = (a>.02)&(b>.02)&(a+b<.98)
        s = (slice(lo[1],hi[1]+1), slice(lo[0],hi[0]+1)); cnt[s] += k
    used = (cnt>0).sum(); print('OVL %-18s used %.1f%% overlap %.3f%% of used' % (o.name, 100*used/N/N, 100*(cnt>1).sum()/max(1,used)))
