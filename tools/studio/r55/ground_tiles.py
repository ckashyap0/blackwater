"""Cut the flat Tile_* sheets of the YardGround kit out of their baked pictures and make them repeat without a seam.

  blender -b --factory-startup --python tools/studio/r55/ground_tiles.py -- <kit folder>     writes tiles.json (where each sheet lies)
  python tools/studio/r55/ground_tiles.py <kit folder>                                        writes BW_Yard*_{Color,Normal,Rough}.png, 1024 px, RGB
Sheets are 16 x 16 studs. The slab sheet has its joints every 8 studs, so the half-sheet shift used for the blend keeps them in line.
"""
import json, os, sys
import numpy as np
NAMES = {"Tile_Asphalt": "BW_YardAsphalt", "Tile_Slab": "BW_YardSlab", "Tile_Gravel": "BW_YardGravel"}
if "--" in sys.argv:
    import bpy
    d = sys.argv[sys.argv.index("--")+1]; bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=os.path.join(d, "YardGround.fbx")); out = {}
    for o in bpy.data.objects:
        if o.name not in NAMES: continue
        m = o.data; co = np.array([o.matrix_world @ v.co for v in m.vertices]); li = np.array([l.vertex_index for l in m.loops]); uv = np.array([l.uv[:] for l in m.uv_layers[0].data]); co = co[li]
        ax = [i for i in range(3) if np.ptp(co[:, i]) > 1e-4*np.ptp(co)]; p = co[:, ax]; p = (p-p.min(0))/np.ptp(p, 0); A = np.c_[p, np.ones(len(p))]
        fit, *_ = np.linalg.lstsq(A, uv, rcond=None); print(o.name, "axes", ax, "worst fit", float(np.abs(A@fit-uv).max())); out[o.name] = fit.tolist()
    json.dump(out, open(os.path.join(d, "tiles.json"), "w"), indent=1); sys.exit()
from PIL import Image
d = sys.argv[1]; N = 1024; fits = json.load(open(os.path.join(d, "tiles.json")))


def smooth(t): t = np.clip(t, 0, 1); return t*t*(3-2*t)


for name, fit in fits.items():
    fit = np.array(fit); g = (np.arange(N)+.5)/N; a, b = np.meshgrid(g, 1-g); uv = np.stack([a, b, np.ones_like(a)], -1)@fit; J = fit[:2]     # d(uv)/d(sheet axes): turns the normals with the cut
    ux, uy = J[0]/np.linalg.norm(J[0]), J[1]/np.linalg.norm(J[1]); rng = np.random.default_rng(7); rough = np.zeros((N, N))
    for c in (8, 16, 32):                                                                                    # wavy blend edge, itself seamless
        n = rng.random((c, c)); im = Image.fromarray((np.tile(n, (3, 3))*255).astype(np.uint8)).resize((3*N, 3*N), Image.BICUBIC); rough += (np.asarray(im)[N:2*N, N:2*N]/255.-.5)/(c/8)**.5
    e = np.minimum(np.minimum(a, 1-a), np.minimum(b, 1-b)); w = smooth((e+.05*rough-.05)/.05); w = np.where(e < .004, 0, w)[..., None]                                                  # 1 = sheet, 0 = the same sheet moved half a turn
    for ch in ("Color", "Normal", "Rough"):
        im = np.asarray(Image.open(os.path.join(d, "Yard%s_%s.png" % (name.replace("_", ""), ch))).convert("RGB")).astype(np.float32); h, wd = im.shape[:2]
        x, y = uv[..., 0]*wd-.5, (1-uv[..., 1])*h-.5; x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int); fx, fy = (x-x0)[..., None], (y-y0)[..., None]; q = lambda i, j: im[np.clip(j, 0, h-1), np.clip(i, 0, wd-1)]
        t = (q(x0, y0)*(1-fx)+q(x0+1, y0)*fx)*(1-fy)+(q(x0, y0+1)*(1-fx)+q(x0+1, y0+1)*fx)*fy
        if ch == "Normal": v = t/127.5-1; t = np.stack([v[..., 0]*ux[0]+v[..., 1]*ux[1], v[..., 0]*uy[0]+v[..., 1]*uy[1], v[..., 2]], -1)
        r = t*w+np.roll(t, (N//2, N//2), (0, 1))*(1-w)
        if ch == "Normal": r = (r/np.linalg.norm(r, axis=-1, keepdims=True)+1)*127.5
        r = np.clip(r+.5, 0, 255).astype(np.uint8); Image.fromarray(r).save(os.path.join(d, NAMES[name]+"_"+ch+".png"))
        s = r.astype(float); print(NAMES[name], ch, "edge step %.1f, inside step %.1f" % (np.abs(s[:, 0]-s[:, -1]).mean(), np.abs(s[:, 1:]-s[:, :-1]).mean()))
