"""Floor 3, D4: the black water film. Seven thin sheets, near black, rim fading out over the last .4 stud.

Photos: tasks/R63_bar/refs.md (tar seep, molasses on a road, oil stain on concrete).
Studs here: x across the flow, y along it, the front is -y (Roblox -Z). Flat side on z 0, .12 high at most.
FilmA/B/C  4.6 long body pieces that meet every 4 studs. At both ends all have the same width and the same curve
           across, so two pieces run into each other. The rim is along the sides only
FilmHead   8.4 long: three threads of different length, thicker at the tip, and the sheet they run out of
FilmPool   over the drain. It dips in the middle so the bars of a grating stand just out of it
FilmEdge, FilmEdgeB   for D3: 12.5 wide, two ragged fronts. The last .8 stud at both ends is the same on both, in
           outline and in paint, so they fit each other in any order. Each has its own maps (M10)

  python art/hq/kits/f3_black_water.py outlines.png     the outlines alone, no Blender
"""
import math
import sys

import numpy as np

KIT = 'F3BlackWater'
SURF_W = {}                          # texture weight per surface: all alike here
HIGH, FADE, STEP = .12, .4, .04      # studs: thickest point, width of the fading rim, grid of the outlines
END = 1.90                           # half width of every body piece at both ends


# ---------------------------------------------------------------- outlines (numpy only)
def waves(seed, period, first, last):
    """Smooth random curve through 0, repeating after `period`. first/last: waves per period."""
    r = np.random.default_rng(seed)
    k = np.arange(first, last + 1)
    a, p = r.normal(size=len(k)) / k ** .8, r.uniform(0, 2 * np.pi, len(k))
    norm = np.sqrt((a ** 2).sum() / 2)
    return lambda t: (np.sin(np.multiply.outer(np.asarray(t), k) * 2 * np.pi / period + p) * a).sum(-1) / norm


def speckle(seed, size):
    """Smooth random field over the plane, about 1 high, features of `size` studs."""
    r = np.random.default_rng(seed)
    ang, ph = r.uniform(0, 2 * np.pi, 26), r.uniform(0, 2 * np.pi, 26)
    f = r.uniform(.6, 1.5, 26) * 2 * np.pi / size
    return lambda x, y: sum(np.sin(f[i] * (x * np.cos(ang[i]) + y * np.sin(ang[i])) + ph[i]) for i in range(26)) / math.sqrt(13)


def grid(w, l):
    x, y = np.arange(-w / 2, w / 2 + STEP, STEP), np.arange(-l / 2, l / 2 + STEP, STEP)
    return np.meshgrid(x, y)


def contour(X, Y, F):
    """Longest closed line where F = 0 (F > 0 is wet)."""
    nxt, H, W = {}, *F.shape

    def cut(a, b):
        t = F[a] / (F[a] - F[b])
        return (X[a] + (X[b] - X[a]) * t, Y[a] + (Y[b] - Y[a]) * t)
    S = F > 0
    busy = np.argwhere((S[:-1, :-1] != S[1:, 1:]) | (S[1:, :-1] != S[:-1, 1:]) | (S[:-1, :-1] != S[:-1, 1:]))
    for i, j in busy:
        ring = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
        ups, downs = [], []
        for k in range(4):
            a, b = ring[k], ring[(k + 1) % 4]
            if S[a] != S[b]:
                (downs if S[a] else ups).append((min(a, b), max(a, b)))
        for u, d in zip(ups, downs):
            nxt[d] = u                       # wet side stays on one hand all the way round
    best = []
    while nxt:
        start = here = next(iter(nxt))
        line = []
        while here in nxt:
            line.append(cut(*here))
            here = nxt.pop(here)
            if here == start:
                break
        if len(line) > len(best):
            best = line
    return np.array(best)


def resample(p, step, closed=True):
    q = np.vstack([p, p[:1]]) if closed else p
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]
    n = max(3, int(np.ceil(s[-1] / step)))
    t = np.linspace(0, s[-1], n + 1)
    out = np.stack([np.interp(t, s, q[:, k]) for k in (0, 1)], 1)
    return out[:-1] if closed else out


def soft_min(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return b + (a - b) * h - k * h * (1 - h)


def capsule(X, Y, a, b, ra, rb):
    ax, ay = a
    dx, dy = b[0] - ax, b[1] - ay
    t = np.clip(((X - ax) * dx + (Y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
    return np.hypot(X - ax - dx * t, Y - ay - dy * t) - (ra + (rb - ra) * t)


def body(seed, wide, lean):
    """wide: half width in the middle. lean: how far the middle wanders sideways."""
    X, Y = grid(6, 5.2)
    end = np.clip((np.abs(Y) - .7) / 1.4, 0, 1)
    end = end * end * (3 - 2 * end)                              # 1 at both ends: every piece fits every other
    side = []
    for k in (0, 1):
        slow, quick = waves(seed + k, 9.2, 1, 3), waves(seed + 7 + k, 9.2, 4, 8)
        side.append((wide + .17 * slow(Y)) * (1 - end) + END * end + .06 * quick(Y) * (1 - end))
    mid = lean * np.cos(Y / 2.3 * math.pi / 2) ** 2
    cap = 2.3
    across = np.where(X > mid, side[1] - (X - mid), side[0] + (X - mid))
    F = -soft_min(-across, -(cap - np.abs(Y)), -.06)
    return X, Y, F


THREADS = (((-.15, .9, .5), (.05, -.4, .44), (.02, -1.4, .34), (.40, -2.32, .42)),
           ((-.75, 1.3, .5), (-1.12, .3, .40), (-1.34, -.6, .31), (-1.20, -1.38, .37)),
           ((.95, 1.6, .5), (1.32, .6, .36), (1.66, -.16, .34)))
TIPS = [t[-1][:2] for t in THREADS]


TAIL = 5.66                          # back end of the head: 8.4 long in all, so it covers the floor back to the last body piece


def head_shape():
    X, Y = grid(6, 11.6)
    # the sheet narrows and rounds off, and three threads run on out of it, each bent its own way
    front = np.clip(.75 - Y, 0, 6)
    F = np.maximum(np.abs(X + .1 * np.sin(Y * 1.3) * np.clip((TAIL - Y) / 1.5 - .3, 0, 1)) - (END - .75 * front ** 1.4), Y - TAIL)
    for path in THREADS:
        for n, (a, b) in enumerate(zip(path, path[1:])):
            F = soft_min(F, capsule(X, Y, a[:2], b[:2], a[2], b[2]), .12 if n else .36)
    return X, Y, -F + .04 * speckle(5, 1.5)(X, Y) * np.clip((TAIL - Y) / 1.5 - .3, 0, 1)


def pool_shape():
    X, Y = grid(6.4, 6.4)
    a = np.arctan2(Y, X)
    return X, Y, 2.76 + .13 * waves(31, 2 * np.pi, 2, 5)(a) + .03 * waves(32, 2 * np.pi, 6, 11)(a) - np.hypot(X, Y)


WIDE, DEEP = 12.5, 5.0


SAME, BLEND = .8, 1.6                # studs at each end that both outlines share, and the way from there to their own


def edge_front(x, second=False):
    """y of the front. Repeats every WIDE studs: slow lobes, a few tongues, small breaks."""
    x = np.asarray(x, float)

    def front(seed, tongues):
        y = -1.0 + .42 * waves(seed, WIDE, 1, 4)(x) + .10 * waves(seed + 1, WIDE, 9, 20)(x)
        for at, out, w in tongues:
            d = (x - at + WIDE / 2) % WIDE - WIDE / 2
            y = y - out * np.exp(-(d / w) ** 2)
        return y
    y = front(41, ((-4.6, .75, .5), (-1.1, .45, .34), (1.9, .95, .55), (4.9, .5, .36)))
    if second:
        inward = WIDE / 2 - np.abs((x + WIDE / 2) % WIDE - WIDE / 2)
        t = np.clip((inward - SAME) / BLEND, 0, 1)
        t = t * t * (3 - 2 * t)
        y = y + t * (front(57, ((-2.9, .9, .6), (.3, .5, .33), (3.3, .7, .42))) - y)
    return np.maximum(y, -DEEP / 2)


def outlines():
    out = {}
    for name, make in (('FilmA', lambda: body(3, 2.02, .10)), ('FilmB', lambda: body(11, 1.86, -.16)),
                       ('FilmC', lambda: body(24, 2.16, .05)), ('FilmHead', head_shape), ('FilmPool', pool_shape)):
        out[name] = contour(*make())
    x = np.linspace(-WIDE / 2, WIDE / 2, 900)
    for name in ('FilmEdge', 'FilmEdgeB'):
        front = np.stack([x, edge_front(x, name == 'FilmEdgeB')], 1)
        out[name] = np.vstack([front, [[WIDE / 2, DEEP / 2], [-WIDE / 2, DEEP / 2]]])
    return out


def to_line(points, line, closed=True):
    """Distance from each point to a polyline."""
    a = line
    b = np.roll(line, -1, 0) if closed else line[1:]
    a = a if closed else line[:-1]
    d = b - a
    best = np.full(len(points), 1e9)
    for i in range(0, len(points), 4000):
        p = points[i:i + 4000, None]
        t = np.clip(((p - a) * d).sum(-1) / np.maximum((d * d).sum(-1), 1e-12), 0, 1)
        best[i:i + 4000] = np.linalg.norm(p - a - d * t[..., None], axis=-1).min(1)
    return best


def inside(points, line):
    x, y = points.T
    hit = np.zeros(len(points), bool)
    for (x0, y0), (x1, y1) in zip(line, np.roll(line, -1, 0)):
        if y0 != y1:
            hit ^= ((y0 > y) != (y1 > y)) & (x < (x1 - x0) * (y - y0) / (y1 - y0) + x0)
    return hit


def plan(name, line, rim_step, ring_step, core_step):
    """Corner points of one sheet: rim, a ring .4 inside it, a loose grid in the middle. Returns points, rim edges, distance, height."""
    edge = name.startswith('FilmEdge')
    if edge:
        front = resample(line[:-2], rim_step, False)
        front[0, 1] = front[-1, 1] = edge_front(-WIDE / 2)       # both ends exactly alike
        n = int(WIDE / .9)
        back = np.stack([np.linspace(WIDE / 2, -WIDE / 2, n + 1), np.full(n + 1, DEEP / 2)], 1)
        y = np.linspace(front[0, 1], DEEP / 2, 6)[1:-1]
        y[0] = front[0, 1] + FADE
        rim = np.vstack([front, np.stack([np.full(4, WIDE / 2), y], 1), back, np.stack([np.full(4, -WIDE / 2), y[::-1]], 1)])
        wet = front
    else:
        rim = wet = resample(line, rim_step)
    fine = resample(wet, .05, not edge)
    pts = [rim]

    def add(cand, near, low):
        cand = cand[inside(cand, rim)]
        cand = cand[to_line(cand, fine, not edge) >= low]
        if edge:
            cand = cand[np.abs(cand[:, 0]) < WIDE / 2 - .3]
            cand = cand[cand[:, 1] < DEEP / 2 - .4]
        for c in cand:
            if min(np.linalg.norm(q - c, axis=1).min() for q in pts if len(q)) >= near:
                pts.append(c[None])
    if name == 'FilmHead':                                       # a spine down each thread, so it is round and not a flat strip
        for path in THREADS:
            add(resample(np.array(path)[1:, :2], .36, False), .3, .22)
    lines = resample(wet, ring_step, not edge)
    d = np.roll(lines, -1, 0) - np.roll(lines, 1, 0)
    if edge:
        d[0], d[-1] = lines[1] - lines[0], lines[-1] - lines[-2]
    nrm = np.stack([-d[:, 1], d[:, 0]], 1) / np.linalg.norm(d, axis=1)[:, None]
    if not inside(lines[len(lines) // 2:][:1] + nrm[len(lines) // 2:][:1] * .05, rim)[0]:
        nrm = -nrm
    add(lines + nrm * FADE, ring_step * .62, FADE * .93)
    lo, hi = rim.min(0), rim.max(0)
    gx, gy = np.meshgrid(np.arange(lo[0], hi[0], core_step), np.arange(lo[1], hi[1], core_step * .87))
    gx = gx + (np.arange(gx.shape[0])[:, None] % 2) * core_step / 2
    add(np.stack([gx.ravel(), gy.ravel()], 1), core_step * .72, FADE * 1.5)
    P = np.vstack(pts)
    dist = to_line(P, fine, not edge)
    dist[:len(front) if edge else len(rim)] = 0
    if edge:                                                     # the two ends must agree to the last digit, on both outlines
        ends = np.abs(P[:, 0]) > WIDE / 2 - 1e-6
        dist[ends] = P[ends, 1] - front[0, 1]
    lift = dist.copy()
    ends = np.full(len(P), 9.0)                                  # distance to an end that lies in the next piece
    if name in ('FilmA', 'FilmB', 'FilmC', 'FilmHead'):
        long = resample(line, .05)
        lo, hi = line[:, 1].min() + .12, line[:, 1].max() - .12
        flank = long[(long[:, 1] < hi) & ((long[:, 1] > lo) | (name == 'FilmHead'))]
        lift = np.linalg.norm(P[:, None] - flank, axis=2).min(1)
        ends = line[:, 1].max() - P[:, 1]
        if name != 'FilmHead':
            ends = np.minimum(ends, P[:, 1] - line[:, 1].min())
        at_end = ends < .1
        lift = np.where(at_end, np.maximum(END - np.abs(P[:, 0]), 0), lift)
        lift[:len(rim)] = np.where(at_end[:len(rim)], lift[:len(rim)], 0)
        dist = lift.copy()
    H = HIGH * (1 - (1 - np.clip(lift / 1.5, 0, 1)) ** 2)
    if name == 'FilmHead':                                       # the threads are narrow: they rise faster and swell at the tip
        thread = np.clip((.6 - P[:, 1]) / 1.2, 0, 1)
        fast = HIGH * .8 * (1 - (1 - np.clip(lift / .6, 0, 1)) ** 2)
        H = np.maximum(H, fast * thread)
        near = np.exp(-(np.linalg.norm(P[:, None] - np.array(TIPS), axis=2).min(1) / .5) ** 2)
        H = np.maximum(H, HIGH * near * np.clip(lift / .3, 0, 1))
    if name == 'FilmPool':                                       # iron bars at .05 stand out of it here
        dip = np.clip(np.linalg.norm(P / [1.35, 1.1], axis=1), 0, 1.35) / 1.35
        H = np.minimum(H, .03 + .09 * dip ** 2)
    return P, len(rim), dist, H, ends


STEPS = {'FilmA': (.24, .42, .66), 'FilmB': (.24, .42, .66), 'FilmC': (.24, .42, .66),
         'FilmHead': (.15, .40, .60), 'FilmPool': (.32, .48, .74), 'FilmEdge': (.22, .48, 1.0), 'FilmEdgeB': (.22, .48, 1.0)}


def picture(path):
    from PIL import Image, ImageDraw
    k = 90
    im = Image.new('RGB', (1500, 1280), (92, 94, 90))
    d = ImageDraw.Draw(im)
    for (name, line), at in zip(outlines().items(), ((250, 260), (740, 260), (1230, 260), (270, 780), (850, 780), (700, 1180), (700, 1240))):
        s = k if not name.startswith('FilmEdge') else 90
        P, n, _, H, _ = plan(name, line, *STEPS[name])
        rim = P[:n]
        d.polygon([(at[0] + x * s, at[1] + y * s * (1 if not name.startswith('FilmEdge') else .3)) for x, y in line], fill=(14, 13, 12))
        for q, h in zip(P, H):
            c = int(80 + 175 * h / HIGH)
            x, y = at[0] + q[0] * s, at[1] + q[1] * s * (1 if not name.startswith('FilmEdge') else .3)
            d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=(c, c // 2, 40))
        lo, hi = line.min(0), line.max(0)
        d.text((at[0] - 60, at[1] + 235 if not name.startswith('FilmEdge') else 1258), '%s %.2f x %.2f, about %d triangles' % (name, *(hi - lo), 2 * len(P) - 2 - n), fill=(255, 255, 255))
        long = np.linalg.norm(rim - np.roll(rim, -1, 0), axis=1).max()
        print('%-9s %.2f x %.2f  rim %d points, longest side %.2f, %d triangles, high %.3f' % (name, *(hi - lo), n, long, 2 * len(P) - 2 - n, H.max()))
    im.save(path)


# ---------------------------------------------------------------- Blender from here on
def sheet_prop(name, line):
    from mathutils.geometry import delaunay_2d_cdt
    p = Prop(name, 'floor', texture_set=KIT + name[4:] if name.startswith('FilmEdge') else KIT, density_class='machine')
    P, n, dist, H, ends = plan(name, line, *STEPS[name])
    edges = [(i, (i + 1) % n) for i in range(n)]
    co, _, faces, origin, _, _ = delaunay_2d_cdt([Vector(q) for q in P], edges, [], 1, 1e-6)
    if len(co) != len(P):
        raise RuntimeError(name + ': the outline crosses itself')
    b, mi, uv = p.bm(), p._mat({'FilmEdge': 'Tide', 'FilmEdgeB': 'TideB'}.get(name, 'Film')), p.bm().loops.layers.uv['Design']
    verts = [b.verts.new((P[i][0] * STUD, P[i][1] * STUD, H[i] * STUD)) for i in range(len(P))]
    at = {v: i for i, v in enumerate(verts)}
    for f in faces:
        f = [verts[origin[i][0]] for i in f]
        if (f[1].co - f[0].co).cross(f[2].co - f[0].co).z < 0:
            f.reverse()
        face = b.faces.new(f)
        face.material_index, face.smooth = mi, True
        for loop in face.loops:
            loop[uv].uv = (dist[at[loop.vert]], ends[at[loop.vert]])
    p.views = [(0, 35), (-50, 18), (90, 89.9)]
    p.detail = (Vector((0, float(P[:, 1].min() + .9) * STUD, .02)), 2.6 * STUD, -28, 24)
    return p


def black_water(nb, repeat=0, second=False):
    """Tar, not paint: a dark mirror with slow swells, red-brown and duller where the layer runs out."""
    d, end = nb.duv()[0], nb.duv()[1]
    studs = nb.vmul(nb.co(), (S, S, S))

    def noise(size, detail, seed):
        if not second:
            return paint(size, detail, seed)
        inward = nb.sub(repeat / 2, nb.math('ABSOLUTE', nb.xyz(studs)[0]))
        return nb.mixf(nb.smooth(inward, SAME, SAME + BLEND), paint(size, detail, seed), paint(size, detail, seed + 21))

    def paint(size, detail, seed):
        a = nb.noise(1 / size, detail, .55, vec=studs, seed=seed)
        if not repeat:
            return a
        shift = nb.N.new('ShaderNodeVectorMath')
        shift.operation = 'ADD'
        nb.Lk.new(studs, shift.inputs[0])
        shift.inputs[1].default_value = (-repeat, 0, 0)
        t = nb.math('DIVIDE', nb.add(nb.xyz(studs)[0], repeat / 2), repeat)
        return nb.mixf(t, a, nb.noise(1 / size, detail, .55, vec=shift.outputs[0], seed=seed))
    slow, mid, fine = noise(1.7, 2, 3.1), noise(.55, 3, 6.3), noise(.13, 4, 9.7)
    thin = nb.add(d, nb.add(nb.mul(nb.sub(mid, .5), .22), nb.mul(nb.sub(fine, .5), .05)))
    # the mesh rim itself is always clear, whatever the noise says
    wet = nb.mul(nb.smooth(thin, .07, .16), nb.smooth(d, .0, .06))
    wet = nb.mul(wet, nb.smooth(nb.add(end, nb.mul(nb.sub(mid, .5), .10)), .03, .21))     # an end melts into the next piece. Solid from .26 on: Level3Checks counts on .3
    nb.opaque = wet
    rim = nb.smooth(thin, .30, .10)
    col = nb.mixc(nb.mul(slow, .6), (.0085, .0080, .0075), (.0150, .0125, .0105))
    col = nb.mixc(nb.mul(rim, .75), col, (.034, .017, .009))
    rough = nb.add(.10, nb.mul(nb.smooth(mid, .45, .75), .06))
    rough = nb.mixf(nb.smooth(thin, .42, .12), rough, .5)
    # skins and specks that ride on it: a few dull islands
    skin = nb.mul(nb.smooth(noise(.8, 5, 14.2), .62, .70), nb.smooth(d, .5, .9))
    rough = nb.mixf(nb.mul(skin, .7), rough, .42)
    col = nb.mixc(nb.mul(skin, .5), col, (.030, .024, .019))
    if repeat:                                                   # the big front carries silt in long drifts, laid differently on its two pieces
        silt = nb.mul(nb.smooth(nb.add(nb.mul(noise(2.6, 3, 25.4), .8), nb.mul(fine, .2)), .47, .56), nb.smooth(d, .2, .6))
        col = nb.mixc(silt, col, (.048, .039, .028))
        rough = nb.mixf(nb.mul(silt, .5), rough, .34)
    height = nb.add(nb.mul(slow, 13.0), nb.add(nb.mul(mid, 2.4), nb.mul(skin, .12)))
    return col, rough, 0.0, height


def main():
    props = [sheet_prop(name, line) for name, line in outlines().items()]
    if '--only' in ARGS:
        want = ARGS[ARGS.index('--only') + 1].split(',')
        props = [p for p in props if p.name in want]
    specs = {'Film': (black_water, {}), 'Tide': (black_water, dict(repeat=WIDE)), 'TideB': (black_water, dict(repeat=WIDE, second=True))}
    run_kit(KIT, props, specs, resolutions={KIT + k: (2048 if QUICK else 4096, 2048) for k in ('', 'Edge', 'EdgeB')})
    # the dried look shares the colour and rim, and has no shine at all
    to_bpy(KIT + '_StainRough', np.full((64, 64), .86, np.float32), 'Non-Color', save=os.path.join(OUT, KIT + '_StainRough.png'))


if 'bpy' not in globals():
    picture(sys.argv[1])
elif not os.environ.get('BW_NOMAIN'):
    main()
