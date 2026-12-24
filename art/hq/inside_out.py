"""Finds surfaces that face the wrong way (M14). Roblox draws one side of a surface, Blender draws both and hides the
mistake. bar.py runs it.

  blender -b --factory-startup --python-exit-code 1 --python art/hq/inside_out.py -- <delivery folder or .fbx> ...

INS <mesh> bad <faces a player can see from the wrong side> of <faces> pieces <bad> of <loose pieces> at <x,y,z of the worst>

Every loose piece is judged alone. A ray leaves each face along its normal and one goes the other way, both against the
piece itself: an odd number of hits in front and an even number behind means the face points into the solid. That also
works for open tubes, rings and dents. A piece is wrong when most of its faces do, or when a patch of it is turned over.
It only counts where the wrong side can be seen: a pipe's lining behind its own wall does not.
A flat sheet has no inside, so this cannot judge it: look at it in the game or in review.py's pictures.
"""
from pathlib import Path
import sys

import bpy
import mathutils
import mathutils.bvhtree
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from shape import load, shells  # noqa: E402
import json  # noqa: E402

RAYS, OPEN, FEW, SPECK = 14, 3, .5, 1e-6  # rays per face to see whether it shows, how many must get away; share of a piece that must point inward; smallest face
_i = np.arange(RAYS) + .5
SKY = np.c_[np.cos(np.pi * (1 + 5**.5) * _i) * np.sqrt(1 - (_i / RAYS) ** 2), np.sin(np.pi * (1 + 5**.5) * _i) * np.sqrt(1 - (_i / RAYS) ** 2), _i / RAYS]


def tree(v, t):
    return mathutils.bvhtree.BVHTree.FromPolygons(v.tolist(), t.tolist())


def patches(t):
    """Triangles that agree with their neighbours. A turned-over patch meets the rest the wrong way round."""
    up = list(range(len(t)))

    def top(i):
        while up[i] != i:
            up[i] = up[up[i]]
            i = up[i]
        return i

    way = {}
    for i, (a, b, c) in enumerate(t.tolist()):
        for e in ((a, b), (b, c), (c, a)):
            way.setdefault(e, []).append(i)
    for (a, b), us in way.items():
        for i in us:
            for j in way.get((b, a), ()):
                up[top(i)] = top(j)
    return np.array([top(i) for i in range(len(t))])


def hits(bvh, p, d, eps, limit=64):
    n = 0
    p = mathutils.Vector(p) + d * eps
    while n < limit:
        q, _, _, _ = bvh.ray_cast(p, d)
        if q is None:
            break
        n += 1
        p = q + d * eps
    return n


def check(v, t, keep):
    a, b, c = v[t].transpose(1, 0, 2)
    n = np.cross(b - a, c - a)
    area = np.linalg.norm(n, axis=1) / 2
    n = n / np.maximum(2 * area, 1e-12)[:, None]
    mid = (a + b + c) / 3
    piece = shells(t, len(v))[t[:, 0]]
    patch = patches(t)
    whole = tree(v, t[keep]) if keep.any() else None
    bad, pieces, worst = 0, 0, (0, None)
    ids = np.unique(piece)
    for k in ids:
        f = np.flatnonzero((piece == k) & (area > SPECK))
        if len(f) < 4 or whole is None:
            continue
        size = np.ptp(v[t[f]].reshape(-1, 3), axis=0).max()
        eps = max(1e-5, size * 1e-4)
        own = tree(v, t[f])
        side = np.zeros(len(f))
        for i, x in enumerate(f):
            tilt = np.cross(n[x], [.37, .81, .46]) * .013                     # so that a ray never runs along an edge
            d = mathutils.Vector(n[x] + tilt).normalized()
            front, back = hits(own, mid[x], d, eps) % 2, hits(own, mid[x], -d, eps) % 2
            side[i] = back - front                                            # 1 faces out, -1 faces in, 0 cannot tell
        wrong = []
        for g in np.unique(patch[f]):
            m = patch[f] == g
            inn, out = area[f][m & (side < 0)].sum(), area[f][m & (side > 0)].sum()
            if inn > FEW * (inn + out) and inn >= .2 * area[f][m].sum() and inn >= .01 * area[f].sum():
                wrong += f[m & (side < 0)].tolist()
        shown, w = 0, None
        for x in wrong:
            if not keep[x]:
                continue
            q = mathutils.Vector(-n[x]).to_track_quat('Z', 'Y')
            p = mathutils.Vector(mid[x]) - mathutils.Vector(n[x]) * eps
            if sum(whole.ray_cast(p, (q @ mathutils.Vector(s)).normalized())[0] is None for s in SKY) >= OPEN:
                shown += 1
                w = x if w is None or area[x] > area[w] else w
        if shown:
            bad, pieces = bad + shown, pieces + 1
            if shown > worst[0]:
                worst = shown, np.round(mid[w], 2)
    return bad, int(keep.sum()), pieces, len(ids), worst[1]


def main(path):
    folder, man = path if path.is_dir() else path.parent, {}
    if path.is_dir():
        man = json.loads((path / 'manifest.json').read_text(encoding='utf-8'))
        path = path / (man['kit'] + '.fbx')
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(path), use_image_search=False)
    obs = [o for o in bpy.context.scene.objects if o.type == 'MESH' and len(o.data.polygons)]
    scale = 100 if not man and max([max(o.dimensions) for o in obs] or [1]) < .3 else 1
    print('FILE', path)
    for o in sorted(obs, key=lambda o: o.name):
        f = folder / '_work' / (o.name + '_hidden.npy') if man else None
        v, t, keep = load(o, np.load(f) if f and f.is_file() else [], scale)
        if o.matrix_world.determinant() < 0:
            t = t[:, ::-1]
        bad, n, pieces, of, at = check(v, t, keep)
        print('INS %s bad %d of %d pieces %d of %d at %s' % (o.name.replace(' ', '_'), bad, n, pieces, of, '-' if at is None else ','.join('%g' % x for x in at)))


if __name__ == '__main__':
    for p in sys.argv[sys.argv.index('--') + 1:]:
        main(Path(p).resolve())
