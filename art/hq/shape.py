"""Shape checks for a model delivery: sharp edges (M2), coarse round parts (M3), moving parts (M12). bar.py runs it.

  blender -b --factory-startup --python-exit-code 1 --python art/hq/shape.py -- <delivery folder or .fbx>

SHP <mesh> sharp <studs of visible outer corner without a bevel> of <studs> coarse <studs of round edge with too few
sides> of <studs> <worst>     (bar.py adds up the meshes of a prop and turns them into a share)
OUT <mesh> <share of its area, in percent, that is marked hidden and therefore not checked>
MOV <mesh> gap <smallest gap over the whole travel> at <position>

Moving parts: the manifest entry of the moving mesh carries, in Roblox studs from the prop origin,
  "moves": {"kind": "turn"|"slide", "pivot": [x,y,z], "axis": [x,y,z], "from": a, "to": b, "hub": r, "against": [meshes]}
a and b are degrees (or studs for a slide). hub is the radius round the axis where the part touches its own shaft.
"at" (optional, studs) places the moving prop on the prop it is mounted on.
"""
import json
from pathlib import Path
import sys

import bpy
import mathutils
import numpy as np

SHARP, WIDE, TINY, THIN = 60, .06, .06, .03  # degrees; widest one-step bevel; smallest loose part; sheet rim, no bevel needed
SIDES = ((.05, 4), (.12, 8), (.3, 12), (1, 24), (3, 32), (6, 48), (1e9, 64))  # diameter up to, sides

DEBUG = '--debug' in sys.argv
LEFT = {}  # share of the area each mesh keeps out of the checks


def sides(d):
    return next(n for top, n in SIDES if d <= top)


def load(obj, hidden, scale=1):
    """Visible triangles in Roblox studs, corners welded."""
    m = obj.data
    m.calc_loop_triangles()
    v = np.array([tuple(obj.matrix_world @ x.co) for x in m.vertices])[:, [0, 2, 1]] * [-scale, scale, scale]
    t = np.array([tuple(x.vertices) for x in m.loop_triangles])
    keep = ~np.isin([x.polygon_index for x in m.loop_triangles], hidden)
    side = v[t]
    area = np.linalg.norm(np.cross(side[:, 1] - side[:, 0], side[:, 2] - side[:, 0]), axis=1)
    LEFT[obj.name] = 100 * area[~keep].sum() / max(area.sum(), 1e-12)
    _, first, back = np.unique(np.round(v, 4), axis=0, return_index=True, return_inverse=True)
    return v[first], back.reshape(-1)[t], keep


def shells(t, n):
    up = np.arange(n)
    while True:
        low = up[t].min(1)
        new = up.copy()
        for k in range(3):
            np.minimum.at(new, t[:, k], low)
        new = new[new]
        if (new == up).all():
            return up
        up = new


def shape(v, t, keep):
    a, b, c = v[t].transpose(1, 0, 2)
    n = np.cross(b - a, c - a)
    area = np.linalg.norm(n, axis=1)
    good = area > 1e-9
    n[good] /= area[good, None]
    part = shells(t, len(v))
    lo, hi = np.full((len(v), 3), 1e9), np.full((len(v), 3), -1e9)
    np.minimum.at(lo, part, v)
    np.maximum.at(hi, part, v)
    size = (hi - lo).max(1)[part[t[:, 0]]]
    e = np.sort(np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]), axis=1)
    f = np.tile(np.arange(len(t)), 3)
    order = np.lexsort((e[:, 1], e[:, 0]))
    e, f = e[order], f[order]
    new = np.r_[True, (e[1:] != e[:-1]).any(1)]
    start = np.flatnonzero(new)
    pair = start[np.diff(np.r_[start, len(e)]) == 2]
    f1, f2, e = f[pair], f[pair + 1], e[pair]
    use = keep[f1] & keep[f2] & good[f1] & good[f2] & (size[f1] > TINY)
    f1, f2, e = f1[use], f2[use], e[use]
    long = np.linalg.norm(v[e[:, 0]] - v[e[:, 1]], axis=1)
    mid = v[t].mean(1)
    ang = np.degrees(np.arccos(np.clip((n[f1] * n[f2]).sum(1), -1, 1)))
    out = ((mid[f2] - mid[f1]) * n[f1]).sum(1) < -1e-7
    h1, h2 = area[f1] / long, area[f2] / long
    w, big = np.minimum(h1, h2), np.maximum(h1, h2)
    r = w / (2 * np.sin(np.radians(np.maximum(ang, 1)) / 2))
    edge = out & (ang > 12)
    sharp = edge & ((ang > SHARP) & (w > THIN) | (ang > 40) & (w > WIDE) & (big > 1.5 * w))
    nut = (np.abs(ang - 60) < 4) & (2 * r < .5)  # a six-sided bolt or nut is meant to be six-sided
    ring = out & (ang > 4) & (ang < 75) & (big < 1.5 * w) & (2 * r > .05) & ~nut
    need = np.array([360 / sides(2 * x) for x in r])
    coarse = ring & (ang > need * 1.15)
    worst = ''
    if coarse.any():
        i = np.flatnonzero(coarse)[np.argmax((ang / need * long)[coarse])]
        worst = '%.0f sides on %.2f studs, needs %d' % (360 / ang[i], 2 * r[i], round(360 / need[i]))
    s = long[sharp].sum()
    if DEBUG:
        for lo_, hi_ in ((.05, .12), (.12, .3), (.3, 1), (1, 3), (3, 99)):
            q = ring & (2 * r > lo_) & (2 * r <= hi_)
            if q.any():
                print('   round %.2f to %.2f: %.1f studs of edge, %.0f%% coarse, middle %.0f sides' % (lo_, hi_, long[q].sum(), 100 * long[q & coarse].sum() / long[q].sum(), 360 / np.median(ang[q])))
        k = np.flatnonzero(sharp)
        for x in sorted(set(np.round(size[f1[k]], 2)), key=lambda x: -long[k][np.round(size[f1[k]], 2) == x].sum())[:6]:
            q = k[np.round(size[f1[k]], 2) == x]
            print('   part %.2f long: %.2f studs sharp, angle %.0f, e.g. at %s w %.3f' % (x, long[q].sum(), np.median(ang[q]), np.round(v[e[q[0], 0]], 2), np.median(w[q])))
    return s, long[edge].sum(), long[coarse].sum(), long[ring].sum(), worst


def tree(v, t):
    return mathutils.bvhtree.BVHTree.FromPolygons(v.tolist(), t.tolist())


def points(v, t, step=.05):
    """Corners plus points on every triangle, so a wide face cannot slip through."""
    out = [v]
    a, b, c = v[t].transpose(1, 0, 2)
    for i, j in ((.33, .33), (.66, .17), (.17, .66), (.5, .5), (.5, 0), (0, .5)):
        out.append(a + (b - a) * i + (c - a) * j)
    return np.concatenate(out)


def sweep(moving, still, how):
    (v, t, _), pivot, axis = moving, np.array(how['pivot'], float), mathutils.Vector(how['axis']).normalized()
    v = v + np.array(how.get('at', (0, 0, 0)))
    pivot = pivot + np.array(how.get('at', (0, 0, 0)))
    sv = np.concatenate([s[0] for s in still])
    off = np.cumsum([0] + [len(s[0]) for s in still[:-1]])
    st = np.concatenate([s[1] + o for s, o in zip(still, off)])
    fixed, ax = tree(sv, st), np.array(axis)

    def outside(p):
        d = p - pivot
        return np.linalg.norm(d - np.outer(d @ ax, ax), axis=1) > how.get('hub', 0)
    p, q = points(v, t), points(sv, st)
    p, q = p[outside(p)], q[outside(q)]
    best = (9, None)
    for x in np.linspace(how['from'], how['to'], 25):
        if how['kind'] == 'turn':
            R = np.array(mathutils.Matrix.Rotation(np.radians(x), 3, axis))
            pose = lambda k: (k - pivot) @ R.T + pivot
            back = lambda k: (k - pivot) @ R + pivot
        else:
            pose = lambda k: k + ax * x
            back = lambda k: k - ax * x
        body = pose(v)
        lo, hi = body.min(0) - .1, body.max(0) + .1
        for pts, tr in ((pose(p), fixed), (back(q[((q > lo) & (q < hi)).all(1)]), tree(v, t))):
            for k in pts:
                hit = tr.find_nearest(k.tolist(), .1)
                if hit[0] is not None and hit[3] < best[0]:
                    best = (hit[3], x)
        crossed = [i for i, _ in tree(body, t).overlap(fixed) if outside(body[t[i]]).all()]
        if crossed:
            return 0, x
    return best


def main(path):
    man = {}
    if path.is_dir():
        man = json.loads((path / 'manifest.json').read_text(encoding='utf-8'))
        folder, path = path, path / (man['kit'] + '.fbx')
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(path), use_image_search=False)
    data = {}
    tall = max([max(o.dimensions) for o in bpy.context.scene.objects if o.type == 'MESH'] or [1])
    scale = 100 if not man and tall < .3 else 1  # older kits were written a hundred times too small
    for o in bpy.context.scene.objects:
        if o.type == 'MESH':
            f = folder / '_work' / (o.name + '_hidden.npy') if man else None
            data[o.name] = load(o, np.load(f) if f and f.is_file() else [], scale)
    for name in sorted(data):
        print('SHP %s sharp %.3f of %.3f coarse %.3f of %.3f %s' % ((name,) + shape(*data[name])))
    for name in sorted(data):
        print('OUT %s %.1f' % (name, LEFT[name]))
    for m in man.get('meshes', ()):
        if m.get('moves'):
            how = m['moves']
            if not how['against']: continue        # turns alone, nothing of its own model to run into
            gap, at = sweep(data[m['name']], [data[k] for k in how['against']], how)
            print('MOV %s gap %.3f at %s' % (m['name'], gap, at))


if __name__ == '__main__':
    main(Path(sys.argv[sys.argv.index('--') + 1]).resolve())
