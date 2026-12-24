"""Floor 3, D4: the black water film. Seven thin sheets, near black, rim fading out over the last .4 stud.

Photos: tasks/R63_bar/refs.md (tar seep, molasses on a road, oil stain on concrete).
Studs here: x across the flow, y along it, the front is -y (Roblox -Z). Flat side on z 0, .12 high at most.
FilmA/B/C  4.6 long, one every 4 studs, always in this order and never turned round. All three are cut from one line
           that wanders for 12 studs and then starts again, and so is their paint: outline and paint run on through every cut
FilmHead   the front: streams of different width and reach that part and meet, loose drops beside it, a tail that sinks into the body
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
ROUND, OVER = 12.0, .3               # studs until the body line starts again; each piece runs this far past its 4 studs at both ends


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
    """Closed lines where F = 0 (F > 0 is wet), longest first: the outline, holes in it, loose drops."""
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
    loops = []
    while nxt:
        start = here = next(iter(nxt))
        line = []
        while here in nxt:
            line.append(cut(*here))
            here = nxt.pop(here)
            if here == start:
                break
        if len(line) > 12:
            loops.append(np.array(line))
    return sorted(loops, key=len, reverse=True)


def resample(p, step, closed=True):
    q = np.vstack([p, p[:1]]) if closed else p
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]
    n = max(3, int(np.ceil(s[-1] / step)))
    t = np.linspace(0, s[-1], n + 1)
    out = np.stack([np.interp(t, s, q[:, k]) for k in (0, 1)], 1)
    return out[:-1] if closed else out


def bend_sample(p, low, high, turn):
    """Points along a closed line: close together where it bends, further apart where it runs straight."""
    q = resample(p, .03)
    d = np.roll(q, -4, 0) - q
    a = np.unwrap(np.arctan2(d[:, 1], d[:, 0]))
    k = np.abs(np.roll(a, -4) - a)
    k = np.minimum(k, np.abs(k - 2 * np.pi)) / .12
    k = np.convolve(np.r_[k[-6:], k, k[:6]], np.ones(13) / 13, 'valid')
    t = np.r_[0, np.cumsum(.03 / np.clip(turn / np.maximum(k, 1e-6), low, high))]
    n = int(np.ceil(t[-1]))
    at = np.interp(np.linspace(0, t[-1], n + 1)[:-1], t, np.arange(len(t)))
    return q[np.round(at).astype(int) % len(q)]


def soft_min(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return b + (a - b) * h - k * h * (1 - h)


def capsule(X, Y, a, b, ra, rb):
    ax, ay = a
    dx, dy = b[0] - ax, b[1] - ay
    t = np.clip(((X - ax) * dx + (Y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
    return np.hypot(X - ax - dx * t, Y - ay - dy * t) - (ra + (rb - ra) * t)


# half width of the body at s = 0, 1, 2 ... 11 studs from the drain, right and left. FilmA is broad, FilmB narrow,
# FilmC bulges late on one side. All joints (0, 4, 8) are about as wide as the line on average: never a waist
KNOTS = {1: (2.24, 2.50, 2.60, 2.34, 2.10, 2.00, 2.08, 2.16, 2.14, 2.20, 2.46, 2.62),
         -1: (2.14, 2.06, 2.32, 2.60, 2.30, 2.10, 1.98, 2.02, 2.12, 2.42, 2.62, 2.40)}


def side(which, s):
    """Half width of the body on one side (-1 or 1), s studs from the drain. Starts again after ROUND."""
    s = np.asarray(s, float) % ROUND
    k, i = np.array(KNOTS[which]), np.floor(s).astype(int)
    a, b, c, d = (k[(i + n) % 12] for n in (-1, 0, 1, 2))
    t = s - i
    slow = b + .5 * t * (c - a + t * (2 * a - 5 * b + 4 * c - d + t * (3 * (b - c) + d - a)))
    lean = np.sin(np.pi * (s % 4) / 4) ** 2 * LEAN[which][np.floor(s / 4).astype(int) % 3] if LEAN else 0
    return slow + .04 * waves(300 + which, ROUND, 3, 8)(s) + lean


LEAN = {}


def even_out():
    """Roblox puts a part down by the middle of its box, so each piece must reach equally far left and right."""
    LEAN.update({1: np.zeros(3), -1: np.zeros(3)})
    for _ in range(40):
        for k in range(3):
            q = np.linspace(4 * k - OVER, 4 * k + 4 + OVER, 260)
            off = side(1, q).max() - side(-1, q).max()
            LEAN[1][k] -= off * .5
            LEAN[-1][k] += off * .5


even_out()


def body(k, grow=0):
    """Piece k (0 to 2). The front is -y, so s = 4k + 2 - y."""
    s = np.linspace(4 * k - OVER, 4 * k + 4 + OVER, 260)
    y = 4 * k + 2 - s
    return np.vstack([np.stack([side(1, s) + grow, y], 1), np.stack([-side(-1, s) - grow, y], 1)[::-1]])


# the front is one broad sheet that ends in a slanting line with low bulges (front_line). Out of it run thin threads of very
# different length, each thinner towards its end, never two alike at the corners: those read as horns. Two arms with a notch between them read as a claw (tries 1 to 3)
def front_line(x):
    return -3.75 + .19 * (x - .75) ** 2 + .08 * np.sin(2.6 * x + .4) + .05 * np.sin(5.3 * x + 2.0)


# each point: x, y, half width
STREAMS = (((1.10, -3.4, .50), (1.22, -4.2, .28), (1.02, -4.8, .19), (1.16, -5.4, .14), (1.10, -5.85, .11), (1.20, -6.2, .08)),
           ((-1.10, -2.4, .62), (-1.20, -2.75, .46)),
           ((-1.95, -.7, .42), (-2.34, -1.55, .18), (-2.40, -2.15, .13), (-2.58, -2.62, .08)),
           ((1.90, 1.9, .85), (2.04, .7, .55)),
           ((-1.70, -.1, .9), (-2.04, .6, .58)))
# a few small flat drops. x, y, half width, half length
DROPS = ((.34, -5.02, .18, .12), (.10, -5.34, .09, .10), (1.92, -4.62, .09, .14), (-1.72, -3.70, .12, .10))
TAIL = 6.4                           # back end of the head
SINK = 2.3                           # over this length the tail narrows and sinks, so nothing of it shows on the body


def head_shape():
    X, Y = grid(7, 14.4)
    back = np.clip((Y - (TAIL - SINK)) / SINK, 0, 1)
    wide = 2.36 + .07 * np.sin(Y * 1.15 + .6) + .04 * np.sin(Y * 2.7) + np.where(X > 0, .05 * np.sin(Y * 1.9 + 2), .06 * np.sin(Y * .8))
    F = np.maximum(np.abs(X) - wide * (1 - .62 * back ** 1.6), Y - TAIL)
    F = -soft_min(-F, .87 * (Y - front_line(X)), 1.5)             # round shoulders where the front meets the sides
    for path in STREAMS:
        G = np.full_like(X, 9.0)
        for a, b in zip(path, path[1:]):
            G = soft_min(G, capsule(X, Y, a[:2], b[:2], a[2], b[2]), .14)
        F = soft_min(F, G, .34)
    F = F - .035 * speckle(5, 1.5)(X, Y) * np.clip((TAIL - Y) / 1.5 - .3, 0, 1)
    for x, y, a, b in DROPS:
        F = np.minimum(F, (np.hypot((X - x) / a, (Y - y) / b) - 1) * min(a, b))
    return X, Y, -F


def pool_shape():
    X, Y = grid(6.4, 6.4)
    a = np.arctan2(Y, X)
    return X, Y, 2.74 + .21 * waves(31, 2 * np.pi, 2, 5)(a) + .03 * waves(32, 2 * np.pi, 6, 11)(a) - np.hypot(X, Y)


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


BODY = ('FilmA', 'FilmB', 'FilmC')
SHIFT = np.zeros(2)


GROW = .06                           # the mesh reaches this far past the painted outline, so its straight sides never cut into the curve


def outlines(grow=GROW):
    """The mesh outlines. grow=0: the outlines as painted."""
    out = {}
    for k, name in enumerate(BODY):
        out[name] = body(k, grow)
    for name, make in (('FilmHead', head_shape), ('FilmPool', pool_shape)):
        X, Y, F = make()
        loops = contour(X, Y, F + grow)
        if name == 'FilmPool':
            out[name] = loops[0]
            continue
        box = np.vstack(contour(X, Y, F + GROW))
        SHIFT[:] = (box.min(0) + box.max(0)) / 2                                 # the middle of its box, see even_out()
        out[name] = [q - SHIFT for q in loops]
    x = np.linspace(-WIDE / 2, WIDE / 2, 900)
    for name in ('FilmEdge', 'FilmEdgeB'):
        front = np.stack([x, edge_front(x, name == 'FilmEdgeB') - grow], 1)
        out[name] = np.vstack([front, [[WIDE / 2, DEEP / 2], [-WIDE / 2, DEEP / 2]]])
    return out


def to_line(points, line, closed=True):
    """Distance from each point to a polyline, or to the nearest of several."""
    if isinstance(line, list):
        return np.min([to_line(points, q, closed) for q in line], 0)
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
    if isinstance(line, list):                                   # a hole counts as outside, a drop as inside
        return np.logical_xor.reduce([inside(points, q) for q in line])
    x, y = points.T
    hit = np.zeros(len(points), bool)
    for (x0, y0), (x1, y1) in zip(line, np.roll(line, -1, 0)):
        if y0 != y1:
            hit ^= ((y0 > y) != (y1 > y)) & (x < (x1 - x0) * (y - y0) / (y1 - y0) + x0)
    return hit


def plan(name, line, rim_step, ring_step, core_step):
    """Corner points of one sheet: rim, a ring .4 inside it, a loose grid in the middle. Returns points, rim edges, distance, height."""
    edge = name.startswith('FilmEdge')
    parts = None
    if edge:
        front = resample(line[:-2], rim_step, False)
        front[0, 1] = front[-1, 1] = edge_front(-WIDE / 2) - GROW       # both ends exactly alike
        n = int(WIDE / .9)
        back = np.stack([np.linspace(WIDE / 2, -WIDE / 2, n + 1), np.full(n + 1, DEEP / 2)], 1)
        y = np.linspace(front[0, 1], DEEP / 2, 6)[1:-1]
        y[0] = front[0, 1] + FADE
        rim = np.vstack([front, np.stack([np.full(4, WIDE / 2), y], 1), back, np.stack([np.full(4, -WIDE / 2), y[::-1]], 1)])
        wet = front
    else:
        parts = [bend_sample(q, *rim_step) for q in line] if name == 'FilmHead' else [resample(line, rim_step)]
        rim = wet = np.vstack(parts)
    fine = [resample(q, .05) for q in parts] if parts else resample(wet, .05, False)
    shape = parts or rim
    pts = [rim]

    def add(cand, near, low):
        cand = cand[inside(cand, shape)]
        cand = cand[to_line(cand, fine, not edge) >= low]
        if edge:
            cand = cand[np.abs(cand[:, 0]) < WIDE / 2 - .3]
            cand = cand[cand[:, 1] < DEEP / 2 - .4]
        for c in cand:
            if min(np.linalg.norm(q - c, axis=1).min() for q in pts if len(q)) >= near:
                pts.append(c[None])
    if name == 'FilmHead':                                       # a spine down every narrow place. Without one the triangles run from rim to rim and the paint takes it all for rim
        lo, hi = rim.min(0), rim.max(0)
        gx, gy = np.meshgrid(np.arange(lo[0], hi[0], .06), np.arange(lo[1], hi[1], .06))
        spine = np.stack([gx.ravel(), gy.ravel()], 1)
        far = np.where(inside(spine, shape), to_line(spine, fine), 0).reshape(gx.shape)
        dy, dx = np.gradient(far, .06)                           # the distance to the edge stops growing on the middle line
        pick = (np.hypot(dx, dy) < .75) & (far > .13) & (far < .62)
        add(spine[pick.ravel()][np.argsort(-far[pick])], .30, .13)
        add(np.array(DROPS)[:, :2] - SHIFT, .12, .1)
    for q in parts or [wet]:
        lines = resample(q, ring_step, not edge)
        if len(lines) < 5:
            continue
        d = np.roll(lines, -1, 0) - np.roll(lines, 1, 0)
        if edge:
            d[0], d[-1] = lines[1] - lines[0], lines[-1] - lines[-2]
        nrm = np.stack([-d[:, 1], d[:, 0]], 1) / np.linalg.norm(d, axis=1)[:, None]
        if inside(lines + nrm * .05, shape).mean() < .5:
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
    ends = np.full(len(P), 9.0)                                  # distance to an end that lies on or under the next piece
    if name in BODY:                                             # only the sides are a rim. They run on past both ends
        k = BODY.index(name)
        s = np.linspace(4 * k - 2, 4 * k + 6, 400)
        flank = np.vstack([np.stack([side(1, s) + GROW, 4 * k + 2 - s], 1), np.stack([-side(-1, s) - GROW, 4 * k + 2 - s], 1)])
        dist = np.linalg.norm(P[:, None] - flank, axis=2).min(1)
        dist[dist < .03] = 0
        lift = dist
        ends = 2 + OVER - np.abs(P[:, 1])
    if name == 'FilmHead':
        ends = rim[:, 1].max() - P[:, 1]
    H = HIGH * (1 - (1 - np.clip(lift / 1.5, 0, 1)) ** 2)
    if name == 'FilmHead':                                       # the streams are narrow: they rise faster
        fast = HIGH * .85 * (1 - (1 - np.clip(lift / .5, 0, 1)) ** 2)
        H = np.maximum(H, fast * np.clip((2.0 - P[:, 1]) / 1.5, 0, 1))
        H = H * np.clip(ends / SINK, .15, 1)
    if name == 'FilmPool':                                       # iron bars at .05 stand out of it here
        dip = np.clip(np.linalg.norm(P / [1.35, 1.1], axis=1), 0, 1.35) / 1.35
        H = np.minimum(H, .03 + .09 * dip ** 2)
    size = [len(q) for q in parts] if parts else [len(rim)]
    return P, size, dist, H, ends


STEPS = {'FilmA': (.24, .42, .66), 'FilmB': (.24, .42, .66), 'FilmC': (.24, .42, .66),
         'FilmHead': ((.07, .34, .34), .74, 1.3), 'FilmPool': (.13, .56, .90), 'FilmEdge': (.165, .52, 1.1), 'FilmEdgeB': (.165, .52, 1.1)}


def field(name, step=.03):
    """What the paint reads: how far inside the painted outline each spot lies, and the round shoulder of the liquid there.
    Exact, so the edge is a curve wherever the mesh has a corner. Returns half width, half length and the picture, bottom row first."""
    line = outlines(0)[name]
    P = np.vstack(outlines()[name]) if name == 'FilmHead' else outlines()[name]
    a, b = np.abs(P).max(0) + .1
    x, y = np.linspace(-a, a, int(2 * a / step)), np.linspace(-b, b, int(2 * b / step))
    X, Y = np.meshgrid(x, y)
    Q = np.stack([X.ravel(), Y.ravel()], 1)
    if name in BODY:
        k = BODY.index(name)
        s = np.linspace(4 * k - 2, 4 * k + 6, 400)
        far = np.minimum(to_line(Q, np.stack([side(1, s), 4 * k + 2 - s], 1), False), to_line(Q, np.stack([-side(-1, s), 4 * k + 2 - s], 1), False))
        s = 4 * k + 2 - Q[:, 1]
        wet = (Q[:, 0] < side(1, s)) & (Q[:, 0] > -side(-1, s))
    elif name.startswith('FilmEdge'):
        u = np.linspace(-WIDE / 2 - 2, WIDE / 2 + 2, 1100)
        far = to_line(Q, np.stack([u, edge_front(u, name == 'FilmEdgeB')], 1), False)
        wet = Q[:, 1] > edge_front(Q[:, 0], name == 'FilmEdgeB')
    else:
        far, wet = to_line(Q, line), inside(Q, line)
    d = np.where(wet, far, -far).reshape(X.shape)
    # the shoulder is steep in one place and drawn out in the next. It runs on through the cuts like the outline does
    if name.startswith('FilmEdge'):
        slow = waves(83, WIDE, 2, 7)(X)
    elif name in BODY:
        slow = waves(83, ROUND, 2, 7)(4 * BODY.index(name) + 2 - Y + .5 * np.abs(X))
    else:
        slow = speckle(83, 1.7)(X, Y)
    bead = 1 - (1 - np.clip(d / np.clip(.34 + .17 * slow, .14, .70), 0, 1)) ** 2
    soft, g = bead, np.exp(-(np.arange(-15, 16) / 6.5) ** 2)
    for axis in (0, 1):                                          # no crease where two shoulders meet on the middle of a stream
        soft = np.apply_along_axis(lambda v: np.convolve(np.pad(v, 15, 'edge'), g / g.sum(), 'valid'), axis, soft)
    t = np.clip((d - .03) / .20, 0, 1)
    bead = bead + (soft - bead) * t * t * (3 - 2 * t)
    if name == 'FilmHead':                                       # a drop is a flat skin of water, not a bead with a stripe of light on it
        for x, y, p, q in DROPS:
            near = np.hypot((X + SHIFT[0] - x) / (p + .15), (Y + SHIFT[1] - y) / (q + .15)) < 1
            bead = np.where(near, .35 * bead, bead)
    return a, b, np.stack([d, bead, d * 0, d * 0 + 1], -1)


def picture(path):
    from PIL import Image, ImageDraw
    k = 90
    im = Image.new('RGB', (1500, 1640), (92, 94, 90))
    d = ImageDraw.Draw(im)
    for (name, line), at in zip(outlines().items(), ((250, 260), (740, 260), (1230, 260), (270, 1010), (850, 780), (700, 1540), (700, 1600))):
        s = k if not name.startswith('FilmEdge') else 90
        P, size, _, H, _ = plan(name, line, *STEPS[name])
        n = sum(size)
        rim = P[:size[0]]
        for q in line if isinstance(line, list) else [line]:
            bare = isinstance(line, list) and q is not line[0] and inside(q[:1], line[0])[0]
            d.polygon([(at[0] + x * s, at[1] + y * s * (1 if not name.startswith('FilmEdge') else .3)) for x, y in q], fill=(92, 94, 90) if bare else (14, 13, 12))
        for q, h in zip(P, H):
            c = int(80 + 175 * h / HIGH)
            x, y = at[0] + q[0] * s, at[1] + q[1] * s * (1 if not name.startswith('FilmEdge') else .3)
            d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=(c, c // 2, 40))
        lo, hi = P[:n].min(0), P[:n].max(0)
        tri = 2 * len(P) - 2 - n
        if isinstance(line, list):                               # each drop is a sheet of its own, each hole costs two more
            tri = sum(2 if inside(q[:1], line[0])[0] else -2 for q in line[1:]) + 2 * len(P) - 2 - n
        d.text((at[0] - 60, at[1] + 235 if not name.startswith('FilmEdge') else 1618), '%s %.2f x %.2f, about %d triangles' % (name, *(hi - lo), tri), fill=(255, 255, 255))
        long = np.linalg.norm(rim - np.roll(rim, -1, 0), axis=1).max()
        print('%-9s %.2f x %.2f  rim %d points, longest side %.2f, %d triangles, high %.3f' % (name, *(hi - lo), n, long, tri, H.max()))
    im.save(path)


# ---------------------------------------------------------------- Blender from here on
def sheet_prop(name, line):
    from mathutils.geometry import delaunay_2d_cdt
    p = Prop(name, 'floor', texture_set=KIT + name[4:] if name.startswith('FilmEdge') else KIT, density_class='machine')
    P, size, dist, H, ends = plan(name, line, *STEPS[name])
    edges, at0 = [], 0
    for n in size:
        edges += [(at0 + i, at0 + (i + 1) % n) for i in range(n)]
        at0 += n
    co, _, faces, origin, _, _ = delaunay_2d_cdt([Vector(q) for q in P], edges, [], 0, 1e-6)
    loops = [P[sum(size[:i]):sum(size[:i + 1])] for i in range(len(size))]
    mid = np.array([np.mean([co[i] for i in f], 0) for f in faces])
    faces = [f for f, ok in zip(faces, inside(mid, loops)) if ok]
    if len(co) != len(P):
        raise RuntimeError(name + ': the outline crosses itself')
    b, mi, uv = p.bm(), p._mat(name), p.bm().loops.layers.uv['Design']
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


def black_water(nb, name, repeat=0, second=False, piece=None):
    """Tar, not paint: a dark mirror with slow swells, red-brown and duller where the layer runs out.
    piece: 0 to 2 for the body pieces. Their paint is one picture 12 studs long, so it runs on through every cut."""
    end = nb.duv()[1]
    studs = nb.vmul(nb.co(), (S, S, S))
    a, b, pic = field(name)
    img = bpy.data.images.new(name + '_field', pic.shape[1], pic.shape[0], alpha=True, float_buffer=True)
    img.colorspace_settings.name = 'Non-Color'
    img.pixels.foreach_set(pic.astype(np.float32).ravel())
    img.filepath_raw, img.file_format = os.path.join(TMP, name + '_field.exr'), 'OPEN_EXR'
    img.save()
    img.source = 'FILE'
    img.reload()
    img.colorspace_settings.name = 'Non-Color'
    look = nb.N.new('ShaderNodeTexImage')
    look.image, look.extension = img, 'EXTEND'
    at = nb.N.new('ShaderNodeVectorMath')
    at.operation = 'MULTIPLY_ADD'
    nb.Lk.new(studs, at.inputs[0])
    at.inputs[1].default_value, at.inputs[2].default_value = (.5 / a, .5 / b, 0), (.5, .5, 0)
    nb.Lk.new(at.outputs[0], look.inputs['Vector'])
    d, shoulder = nb.xyz(look.outputs['Color'])[0], nb.xyz(look.outputs['Color'])[1]

    if piece is not None:
        slide = nb.N.new('ShaderNodeVectorMath')
        slide.operation = 'ADD'
        nb.Lk.new(studs, slide.inputs[0])
        slide.inputs[1].default_value = (0, -(4 * piece + 2), 0)
        studs = slide.outputs[0]                                 # now y = -s, s studs from the drain

    def noise(size, detail, seed):
        if not second:
            return paint(size, detail, seed)
        inward = nb.sub(repeat / 2, nb.math('ABSOLUTE', nb.xyz(studs)[0]))
        return nb.mixf(nb.smooth(inward, SAME, SAME + BLEND), paint(size, detail, seed), paint(size, detail, seed + 21))

    def paint(size, detail, seed):
        a = nb.noise(1 / size, detail, .55, vec=studs, seed=seed)
        if piece is not None:                                    # the last stud and a half before the line starts again melts into its start
            back = nb.N.new('ShaderNodeVectorMath')
            back.operation = 'ADD'
            nb.Lk.new(studs, back.inputs[0])
            s = nb.mul(nb.xyz(studs)[1], -1)
            last = nb.smooth(s, ROUND - 2, ROUND - OVER)
            back.inputs[1].default_value = (0, ROUND, 0)
            return nb.mixf(last, a, nb.noise(1 / size, detail, .55, vec=back.outputs[0], seed=seed))
        if not repeat:
            return a
        shift = nb.N.new('ShaderNodeVectorMath')
        shift.operation = 'ADD'
        nb.Lk.new(studs, shift.inputs[0])
        shift.inputs[1].default_value = (-repeat, 0, 0)
        t = nb.math('DIVIDE', nb.add(nb.xyz(studs)[0], repeat / 2), repeat)
        return nb.mixf(t, a, nb.noise(1 / size, detail, .55, vec=shift.outputs[0], seed=seed))
    slow, mid, fine = noise(2.1, 1, 3.1), noise(.55, 3, 6.3), noise(.13, 4, 9.7)
    thin = nb.add(d, nb.add(nb.mul(nb.sub(mid, .5), .07), nb.mul(nb.sub(fine, .5), .02)))
    # the mesh rim itself is always clear, whatever the noise says
    wet = nb.mul(nb.smooth(thin, .015, .06), nb.smooth(d, .0, .04))
    if piece is not None:                                        # outline and paint are the same on both sides of a cut: a hair of fade hides the edge
        wet = nb.mul(wet, nb.smooth(end, .0, .10))
    elif not repeat:                                             # the head's tail thins out over the body
        wet = nb.mul(wet, nb.smooth(nb.add(end, nb.mul(nb.sub(mid, .5), .4)), .15, 1.1))
    nb.opaque = wet
    calm = nb.smooth(end, SINK, SINK + 1.5) if piece is None and not repeat else 1.0    # no edge where the tail lies on the body
    # the wet edge: a thin bright line, broken in many places, where the liquid curls down to the floor
    line = nb.mul(nb.mul(nb.smooth(thin, .035, .07), nb.smooth(thin, .15, .09)), nb.mul(nb.smooth(mid, .46, .64), calm))
    col = nb.mixc(slow, (.0085, .0080, .0076), (.0185, .0165, .0145))
    col = nb.mixc(nb.mul(line, .55), col, (.115, .098, .078))
    rough = nb.add(.11, nb.mul(slow, .12))                       # smooth, but never so sharp that a lamp is one dot in a black hole
    if repeat:                                                   # the big front carries silt in long drifts, laid differently on its two pieces
        silt = nb.mul(nb.smooth(nb.add(nb.mul(noise(2.6, 3, 25.4), .8), nb.mul(fine, .1)), .40, .62), nb.smooth(d, .2, .6))
        col = nb.mixc(silt, col, (.048, .039, .028))
        rough = nb.mixf(nb.mul(silt, .5), rough, .34)
    bead = nb.mul(shoulder, calm)
    height = nb.add(nb.add(nb.mul(slow, 46.0), nb.mul(noise(.95, 1, 17.9), 7.0)), nb.mul(bead, 22.0))
    return col, rough, 0.0, height


def main():
    props = [sheet_prop(name, line) for name, line in outlines().items()]
    if '--only' in ARGS:
        want = ARGS[ARGS.index('--only') + 1].split(',')
        props = [p for p in props if p.name in want]
    specs = {n: (black_water, dict(name=n, piece=k)) for k, n in enumerate(BODY)}
    specs.update({n: (black_water, dict(name=n)) for n in ('FilmHead', 'FilmPool')})
    specs.update(FilmEdge=(black_water, dict(name='FilmEdge', repeat=WIDE)), FilmEdgeB=(black_water, dict(name='FilmEdgeB', repeat=WIDE, second=True)))
    finish = globals()['finish_prop']

    def flat_shaded(*a, **k):
        """Every normal straight up: the swells and the shoulder come from the normal map alone, so no triangle shows in the shine."""
        meshes = finish(*a, **k)
        for o in meshes:
            o.data.normals_split_custom_set_from_vertices([(0, 0, 1)] * len(o.data.vertices))
        return meshes
    globals()['finish_prop'] = flat_shaded
    run_kit(KIT, props, specs, resolutions={KIT + k: (2048 if QUICK else 4096, 2048) for k in ('', 'Edge', 'EdgeB')})
    if '--only' not in ARGS:
        stain_map()


# the dried mark is narrower than the film everywhere: half widths at s = 0, 1 ... 11, right and left. It is narrow at the joints, so
# wherever it stops it stops in a small round end, and narrow in other places too, so the joints do not show
DRY = {1: (.62, 1.30, 1.72, 1.10, .80, 1.22, .74, 1.05, .55, 1.12, 1.62, 1.30),
       -1: (.75, 1.05, 1.28, 1.62, .58, .72, 1.12, 1.24, .82, 1.45, .92, .60)}


def dry_side(which, s):
    k, at = np.array(DRY[which]), np.asarray(s, float) % ROUND
    i = np.floor(at).astype(int)
    t = at - i
    t = t * t * (3 - 2 * t)
    return np.minimum(k[i % 12] * (1 - t) + k[(i + 1) % 12] * t + .07 * waves(500 + which, ROUND, 7, 24)(at), side(which, at) - .25)


def stain_map():
    """The dried look: dull grey-brown, no shine. Two stains overlap by .6 stud, so each fades across it: together they are one layer."""
    img = bpy.data.images.load(os.path.join(OUT, KIT + '_Overlay.png'))
    w, h = img.size
    a = np.array(img.pixels[:], np.float32).reshape(h, w, 4)
    had = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=os.path.join(OUT, KIT + '.fbx'), use_image_search=False)
    keep, deep, blot = np.ones((h, w), np.float32), np.ones((h, w), np.float32), np.zeros((h, w), np.float32)
    fine = speckle(73, .17)
    big, small = speckle(71, 1.6), speckle(72, .45)
    for o in [o for o in bpy.data.objects if o not in had and o.type == 'MESH']:
        name = next((n for n in BODY if n in o.name), None)
        if not name:
            continue
        me = o.data
        co = np.array([o.matrix_world @ v.co for v in me.vertices])
        y, k = co[:, 1], BODY.index(name)
        across = co[:, 0] / (y.max() - y.min()) * (4 + 2 * OVER)
        t = (y - y.min()) / (y.max() - y.min()) * (4 + 2 * OVER)
        uv = me.uv_layers.active.data
        me.calc_loop_triangles()
        for tri in me.loop_triangles:
            p = np.array([uv[i].uv for i in tri.loops]) * (w, h)
            v, u = np.array([t[i] for i in tri.vertices]), np.array([across[i] for i in tri.vertices])
            lo, hi = np.floor(p.min(0)).astype(int) - 3, np.ceil(p.max(0)).astype(int) + 4
            lo, hi = np.maximum(lo, 0), np.minimum(hi, (w, h))
            X, Y = np.meshgrid(np.arange(lo[0], hi[0]) + .5, np.arange(lo[1], hi[1]) + .5)
            m = np.linalg.inv(np.stack([p[1] - p[0], p[2] - p[0]], 1))
            q = np.stack([X - p[0][0], Y - p[0][1]], -1) @ m.T
            hit = (q[..., 0] > -.02) & (q[..., 1] > -.02) & (q.sum(-1) < 1.02)
            at = v[0] + q[..., 0] * (v[1] - v[0]) + q[..., 1] * (v[2] - v[0])
            out = np.minimum(at, 4 + 2 * OVER - at)
            box = np.s_[lo[1]:hi[1], lo[0]:hi[0]]
            keep[box][hit] = np.clip(out[hit] / (2 * OVER), 0, 1)
            x = (u[0] + q[..., 0] * (u[1] - u[0]) + q[..., 1] * (u[2] - u[0]))[hit]
            s = 4 * k + 4 + OVER - at[hit]
            deep[box][hit] = np.minimum(dry_side(1, s) - x, dry_side(-1, s) + x)
            m = np.clip((s - ROUND + 2) / (2 - OVER), 0, 1)      # like the paint: the end of the line melts into its start
            blot[box][hit] = sum(w_ * (big(x, q_) + .5 * small(x, q_) + .25 * fine(x, q_)) for w_, q_ in ((1 - m, s), (m, s - ROUND)))
    # it dries from the edge in: a thin dark line stays along the ragged edge, the middle is uneven
    d = deep + .10 * blot
    line = np.exp(-((d - .10) / .045) ** 2)
    middle = np.clip(.30 + .36 * blot, 0, .80) * np.clip(d / .08, 0, 1)
    cover = np.clip(np.maximum(middle, line * np.clip(.95 + .30 * blot, .45, 1)), 0, 1) * (d > .02)
    line = np.clip(line, 0, 1)[..., None]
    tone = np.array([.085, .068, .050], np.float32) * (1 - line) + np.array([.022, .017, .013], np.float32) * line
    to_bpy(KIT + '_StainOverlay', np.flipud(np.concatenate([tone, (cover * keep)[..., None]], 2)).astype(np.float32), 'sRGB',
           save=os.path.join(OUT, KIT + '_StainOverlay.png'))
    to_bpy(KIT + '_StainRough', np.full((64, 64), .86, np.float32), 'Non-Color', save=os.path.join(OUT, KIT + '_StainRough.png'))


if 'bpy' not in globals():
    picture(sys.argv[1])
elif not os.environ.get('BW_NOMAIN'):
    main()
