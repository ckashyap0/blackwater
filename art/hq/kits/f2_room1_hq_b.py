"""BlackWater | Floor 2 Room 1, HQ batch 2: operator's desk, tea shelf and the lighter work jacket.
Geometry and contact points in metres. Front is -Y, up is Z. Floor props have their origin at the
centre of the contact footprint (z = 0 on the desk, shelf or floor)."""
# kit-requires: f2_room1_hq.py
# The WorkJacket mesh and the kettle braid and Bakelite builders come from batch 1.


# ====================================================================== helpers
def ease(e0, e1, v):
    t = min(1.0, max(0.0, (v - e0) / (e1 - e0)))
    return t * t * (3 - 2 * t)


def catmull(pts, per=8):
    P = [Vector(q) for q in pts]
    P = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]]
    out = []
    for i in range(1, len(P) - 2):
        p0, p1, p2, p3 = P[i - 1], P[i], P[i + 1], P[i + 2]
        for k in range(per):
            t = k / per
            out.append(.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t +
                             (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    out.append(P[-2])
    return [tuple(q) for q in out]


_IMAGES = {}


def cached(fn):
    """Build a print once per run: to_bpy replaces images by name, which would strip earlier users."""
    def wrap():
        if fn.__name__ not in _IMAGES:
            _IMAGES[fn.__name__] = fn()
        return _IMAGES[fn.__name__]
    wrap.__name__ = fn.__name__
    return wrap


def squircle(a, b, k, e=4.0):
    """k points on |x/a|^e + |y/b|^e = 1, even in the angle parameter (denser at the corners),
    counter-clockwise from the front (-Y)."""
    out = []
    for i in range(k):
        t = -math.pi / 2 + TAU * i / k
        c, s = math.cos(t), math.sin(t)
        out.append((a * math.copysign(abs(c) ** (2 / e), c), b * math.copysign(abs(s) ** (2 / e), s)))
    return out


def rsquare(w, r, c=5, s=3):
    """Rounded square w wide, corner radius r: c points per corner (ends included), s inside each side,
    CCW from the middle of the back-left corner, so the corner middles fall at u = 0, .25, .5, .75."""
    r = max(r, .0012)
    corners = []
    for cx, cy, a0 in ((-w / 2 + r, w / 2 - r, 90), (-w / 2 + r, -w / 2 + r, 180),
                       (w / 2 - r, -w / 2 + r, 270), (w / 2 - r, w / 2 - r, 0)):
        corners.append([(cx + r * math.cos(math.radians(a0 + 90 * i / (c - 1))),
                         cy + r * math.sin(math.radians(a0 + 90 * i / (c - 1)))) for i in range(c)])
    pts = []
    for q in range(4):
        a, b = corners[q], corners[(q + 1) % 4]
        start = c // 2 if q == 0 else 0
        pts += a[start:]
        pts += [(a[-1][0] + (b[0][0] - a[-1][0]) * (i + 1) / (s + 1), a[-1][1] + (b[0][1] - a[-1][1]) * (i + 1) / (s + 1))
                for i in range(s)]
    return pts + corners[0][:c // 2]


def fan(p, surf, ring, centre, design=None):
    """Close a ring with triangles to a centre point. Normal follows the ring winding."""
    b = p.bm()
    vs = [b.verts.new(Vector(q)) for q in ring]
    c = b.verts.new(Vector(centre))
    fs = [b.faces.new((vs[i], vs[(i + 1) % len(vs)], c)) for i in range(len(vs))]
    for f in fs:
        f.smooth = True
    b.normal_update()
    p._finish_faces(fs, surf, design)
    return fs


def zip_close(p, surf, ring, flip=False):
    """Close a ring that is mirror-symmetric about its local x axis (point 0 at the bottom, k/2 at the
    top, k divisible by 4) with vertical strips, so a curved surface stays curved across the closure."""
    b = p.bm()
    k = len(ring)
    h = k // 2
    V = [b.verts.new(Vector(q)) for q in ring]
    idx = []
    for side in (0, h):
        for j in range(h // 2 - 1):
            idx.append((side + j, side + j + 1, (side + h - j - 1) % k, (side + h - j) % k))
        idx.append((side + h // 2 - 1, side + h // 2, (side + h // 2 + 1) % k))
    fs = []
    for q in idx:
        vs = [V[i] for i in q]
        fs.append(b.faces.new(vs[::-1] if flip else vs))
    for f in fs:
        f.smooth = True
    b.normal_update()
    p._finish_faces(fs, surf)
    return fs


def band(p, rings, surfs, us=None, vs=None, period=1.0):
    """Quads between consecutive closed rings (equal length). Rings CCW seen from the end of travel give
    outward normals. surfs: one surface per band or a single name. us/vs: Design UV per point index and
    per ring; the closing column takes u = us[0] + period so wrap prints do not smear."""
    b = p.bm()
    V = [[b.verts.new(Vector(q)) for q in R] for R in rings]
    k = len(rings[0])
    duv = b.loops.layers.uv['Design']
    out = []
    for i in range(len(rings) - 1):
        fs = []
        for j in range(k):
            j2 = (j + 1) % k
            quad = [(V[i][j], j), (V[i][j2], j2), (V[i + 1][j2], j2), (V[i + 1][j], j)]
            f = b.faces.new([q[0] for q in quad])
            f.smooth = True
            fs.append((f, [(q[1], ii) for q, ii in zip(quad, (i, i, i + 1, i + 1))], j == k - 1))
        b.normal_update()
        surf = surfs[i] if isinstance(surfs, (list, tuple)) else surfs
        p._finish_faces([f for f, _, _ in fs], surf, None)
        if us is not None:
            for f, quad, wrap in fs:
                for loop, (jj, ii) in zip(f.loops, quad):
                    u = us[0] + period if (wrap and jj == 0) else us[jj]
                    loop[duv].uv = (u, vs[ii])
        out += [f for f, _, _ in fs]
    return out


def rail(p, surf, pts, sections, ref=None, caps=(False, False)):
    """Loft a varying closed section along a polyline (parallel transport frames).
    sections(i) -> [(a, c)] CCW in the frame's (u, v) plane; every section the same length."""
    P = [Vector(q) for q in pts]
    n = len(P)
    tans = [(P[min(i + 1, n - 1)] - P[max(i - 1, 0)]).normalized() for i in range(n)]
    r0 = Vector(ref) if ref else (Vector((0, 0, 1)) if abs(tans[0].z) < .9 else Vector((1, 0, 0)))
    u = tans[0].cross(r0).normalized()
    rings = []
    for i in range(n):
        if i:
            q = tans[i - 1].rotation_difference(tans[i])
            u = q @ u
            u = (u - tans[i] * u.dot(tans[i])).normalized()
        v = tans[i].cross(u)
        rings.append([P[i] + u * a + v * c for a, c in sections(i)])
    fs = loft(p, surf, rings)
    b = p.bm()
    for end, on in ((0, caps[0]), (n - 1, caps[1])):
        if on:
            ring = rings[end] if end else rings[end][::-1]
            fs += p._finish_faces([b.faces.new([b.verts.new(c) for c in ring])], surf)
    b.normal_update()
    return fs


def solid(p, surf, polys, T, M):
    """Plate of thickness T from planar polygons in local (x, z); local y is the thickness. Shared corners
    weld; every boundary (outline or hole) gets a wall. M places the plate."""
    b = p.bm()
    front, back, keys = {}, {}, []
    for poly in polys:
        ks = []
        for x, z in poly:
            k = (round(x, 7), round(z, 7))
            if k not in front:
                front[k] = b.verts.new(M @ Vector((x, -T / 2, z)))
                back[k] = b.verts.new(M @ Vector((x, T / 2, z)))
            ks.append(k)
        keys.append(ks)
    count = {}
    for ks in keys:
        for i in range(len(ks)):
            e = frozenset((ks[i], ks[(i + 1) % len(ks)]))
            count[e] = count.get(e, 0) + 1
    faces = [b.faces.new([front[k] for k in ks]) for ks in keys]
    faces += [b.faces.new([back[k] for k in reversed(ks)]) for ks in keys]
    for ks in keys:
        for i in range(len(ks)):
            a_, c_ = ks[i], ks[(i + 1) % len(ks)]
            if count[frozenset((a_, c_))] == 1:
                faces.append(b.faces.new((front[c_], front[a_], back[a_], back[c_])))
    bmesh.ops.recalc_face_normals(b, faces=faces)
    for f in faces:
        f.smooth = True
    b.normal_update()
    p._finish_faces(faces, surf)
    return faces


def holed_strip(W, L, holes, R, seg=8):
    """Polygons for a flat bar W wide (x) from z = 0 to L with round holes of radius R at the given
    z centres. Each hole cell is a ring of quads."""
    pitch = min([b - a for a, b in zip(holes, holes[1:])] or [W])
    polys, z0 = [], 0.0
    for zc in holes:
        lo, hi = zc - pitch / 2, zc + pitch / 2
        if lo > z0 + 1e-6:
            polys += [[(-W / 2, z0), (0, z0), (0, lo), (-W / 2, lo)], [(0, z0), (W / 2, z0), (W / 2, lo), (0, lo)]]
        ring = [(W / 2, zc), (W / 2, hi), (0, hi), (-W / 2, hi), (-W / 2, zc), (-W / 2, lo), (0, lo), (W / 2, lo)]
        hole = [(R * math.cos(TAU * i / seg), zc + R * math.sin(TAU * i / seg)) for i in range(seg)]
        for i in range(seg):
            polys.append([ring[i], ring[(i + 1) % seg], hole[(i + 1) % seg], hole[i]])
        z0 = hi
    if L > z0 + 1e-6:
        polys += [[(-W / 2, z0), (0, z0), (0, L), (-W / 2, L)], [(0, z0), (W / 2, z0), (W / 2, L), (0, L)]]
    return polys


def pscrew(p, surf, pos, normal, r=.004, seg=8):
    """Low dome screw head, 8 sides."""
    nrm = Vector(normal).normalized()
    q = Vector((0, 0, 1)).rotation_difference(nrm).to_matrix().to_4x4()
    p.lathe(surf, [(r, 0), (r * .97, r * .3), (r * .62, r * .48), (0, r * .52)], Vector(pos), rot=q, seg=seg)


def set_uvs(p, faces, fn):
    """Overwrite Design UVs per loop: fn(face, vert) -> (u, v)."""
    duv = p.bm().loops.layers.uv['Design']
    for f in faces:
        for loop in f.loops:
            loop[duv].uv = fn(f, loop.vert)


def pin(p, surf, a, b, r=.002, seg=6):
    a, b = Vector(a), Vector(b)
    q = Vector((0, 0, 1)).rotation_difference((b - a).normalized()).to_matrix().to_4x4()
    p.cyl(surf, r, (b - a).length, (a + b) / 2, rot=q, seg=seg, bevel=0)


def fix_wrap(p, faces, comp=0, period=1.0):
    duv = p.bm().loops.layers.uv['Design']
    for f in faces:
        vals = [l[duv].uv[comp] for l in f.loops]
        if max(vals) - min(vals) > period / 2:
            mid = (max(vals) + min(vals)) / 2
            for l in f.loops:
                uv = l[duv].uv
                if uv[comp] < mid:
                    uv[comp] += period
                    l[duv].uv = uv


def wrapu(co):
    """u around the vertical axis: the back (+Y) at 0, the front (-Y) at 0.5, +X at 0.75."""
    return (math.atan2(co.x, -co.y) / TAU + .5) % 1.0


def dist_to(nb, point):
    nd = nb.N.new('ShaderNodeVectorMath')
    nd.operation = 'DISTANCE'
    nb.Lk.new(nb.co(), nd.inputs[0])
    nd.inputs[1].default_value = point
    return nd.outputs['Value']


def box_mask(nb, lo, hi, soft=.002):
    """1 inside the object-space box lo..hi (metres), soft edges."""
    m = 1.0
    for axis, a, b in zip(nb.xyz(), lo, hi):
        m = nb.mul(m, nb.mul(nb.smooth(axis, a - soft, a + soft), nb.smooth(axis, b + soft, b - soft)))
    return m


def dust(nb, col, rr, amount=.6, tone=(.36, .34, .30)):
    """Dust settles on up-facing faces, broken by noise. Returns colour, roughness, mask."""
    up = nb.smooth(nb.nrm()[2], .55, .95)
    d = nb.mul(nb.mul(up, nb.smooth(nb.noise(14, 6, .65, seed=7.7), .3, .75)), amount)
    return nb.mixc(d, col, tone), nb.mixf(d, rr, .9), d


def gill(bold=True):
    f = r'C:\Windows\Fonts\GILB____.TTF' if bold else r'C:\Windows\Fonts\GIL_____.TTF'
    return f if os.path.isfile(f) else (FONTB if bold else FONT)


# ====================================================================== 1. operator chair
VINYL = (.205, .228, .182)


def vinyl_up(nb, base=VINYL, piping=False, under=False):
    """Expanded PVC upholstery: pebble grain, creases, seat-worn sheen, abraded front roll, a taped split."""
    x, y, z = nb.xyz()
    pebble = nb.smooth(nb.vor(640, 'F1', 'Distance'), .15, .85)
    big = nb.noise(4, 5, .6, seed=1.3)
    mid = nb.noise(19, 5, .62, seed=2.1)
    crease = nb.math('MAXIMUM',
                     nb.smooth(nb.noise(26, 3, .5, stretch=(1, .14, .5), seed=4.4), .62, .70),
                     nb.smooth(nb.noise(31, 3, .5, stretch=(.14, 1, .6), seed=5.1), .63, .71))
    col = nb.mixc(big, [c * .88 for c in base], [min(1, c * 1.1) for c in base])
    col = nb.mixc(nb.smooth(mid, .35, .8, 0, .25), col, [c * .78 for c in base])
    occl = nb.sub(1, nb.ao(.02))
    rr = nb.add(.50, nb.mul(nb.sub(mid, .5), .14))
    h = nb.add(nb.mul(pebble, .028), nb.mul(crease, -.09))
    if piping:
        crest = nb.smooth(nb.edge(.004, .02, .25), .2, .7)
        col = nb.mixc(nb.mul(crest, .55), [c * .72 for c in base], (.36, .36, .31))
        rr = nb.mixf(crest, .42, .62)
    elif under:
        col = nb.mixc(.5, col, (.07, .07, .06))
        rr = .62
    else:
        # Decades of sitting darken and polish the middle; the front roll is abraded pale.
        sat = nb.mul(nb.math('EXPONENT', nb.mul(nb.add(nb.mul(x, x), nb.mul(nb.sub(y, .02), nb.sub(y, .02))), -65.0)),
                     nb.smooth(z, .45, .47))
        col = nb.mixc(nb.mul(sat, .45), col, [c * .74 for c in base])
        rr = nb.mixf(nb.mul(sat, .8), rr, .30)
        front = nb.mul(nb.smooth(y, -.16, -.215), nb.smooth(z, .44, .47))
        rub = nb.mul(front, nb.smooth(nb.add(nb.mul(nb.noise(40, 6, .7, seed=8.2), .8),
                                             nb.mul(nb.edge(.01, .02, .25), .6)), .45, .8))
        col = nb.mixc(nb.mul(rub, .7), col, (.43, .42, .36))
        rr = nb.mixf(rub, rr, .7)
        h = nb.add(h, nb.mul(rub, -.03))
        # Fine crazing where the plasticiser has gone, on the front roll and the top of the back.
        craze = nb.mul(nb.smooth(nb.vor(260, 'DISTANCE_TO_EDGE', 'Distance'), .03, .0),
                       nb.math('MAXIMUM', front, nb.smooth(z, .80, .84)))
        col = nb.mixc(nb.mul(craze, .6), col, (.08, .08, .07))
        h = nb.add(h, nb.mul(craze, -.05))
        # A split on the front left corner, closed with black cloth tape years ago.
        tape = box_mask(nb, (-.165, -.235, .44), (-.105, -.175, .50), .0015)
        col = nb.mixc(tape, col, nb.mixc(nb.noise(120, 3, .6), (.018, .018, .02), (.04, .04, .042)))
        rr = nb.mixf(tape, rr, .6)
        h = nb.add(h, nb.mul(tape, .12))
        tear = nb.mul(nb.smooth(nb.math('ABSOLUTE', nb.sub(x, nb.add(-.098, nb.mul(nb.sub(z, .46), .25)))), .0012, .0004),
                      box_mask(nb, (-.11, -.24, .445), (-.085, -.17, .475), .001))
        col = nb.mixc(tear, col, (.55, .44, .22))
        h = nb.add(h, nb.mul(tear, -.15))
    col = nb.mixc(nb.mul(nb.add(nb.mul(crease, .5), occl), .55), col, (.05, .05, .045))
    rr = nb.mixf(crease, rr, .66)
    return col, rr, 0.0, h


def cast_alu(nb):
    """Sand-cast aluminium: grainy skin, grey oxide, shoe scuffs on the legs, dust on top."""
    col, rr, met, h = metal(nb, (.47, .47, .45), rough=.48, tarnish=.75, grime=.8, pit=.25)
    sand = nb.noise(380, 3, .6, seed=5.5)
    h = nb.add(h, nb.mul(sand, .035))
    rr = nb.add(rr, nb.mul(nb.sub(sand, .5), .12))
    scuff = nb.mul(nb.smooth(nb.noise(70, 2, .5, stretch=(1, 1, .2), seed=6.1), .7, .76), nb.smooth(nb.xyz()[2], .11, .085))
    col = nb.mixc(scuff, col, (.70, .70, .67))
    rr = nb.mixf(scuff, rr, .3)
    col, rr, d = dust(nb, col, rr, .55)
    return col, rr, nb.mixf(d, met, 0.0), h


def tyre(nb):
    col, rr, met, h = rubber(nb, (.035, .033, .031))
    grit = nb.mul(nb.smooth(nb.noise(90, 4, .6, seed=3.1), .55, .7), nb.smooth(nb.xyz()[2], .012, .0))
    col = nb.mixc(grit, col, (.20, .19, .16))
    return col, nb.mixf(grit, rr, .9), met, h


def thread_steel(nb):
    """Chrome height spindle with a square thread (normal map), greasy."""
    x, y, z = nb.xyz()
    th = nb.math('SINE', nb.add(nb.mul(z, TAU / .004), nb.math('ARCTAN2', y, x)))
    col, rr, met, h = metal(nb, (.62, .61, .58), rough=.22, tarnish=.7, grime=.8)
    groove = nb.smooth(th, .2, -.6)
    col = nb.mixc(nb.mul(groove, .7), col, (.09, .08, .06))
    rr = nb.mixf(groove, rr, .5)
    return col, rr, met, nb.add(h, nb.mul(groove, -.35))


def chair_surfaces():
    return {
        'ChairVinyl': (vinyl_up, {}),
        'ChairPiping': (vinyl_up, dict(piping=True)),
        'ChairUnder': (vinyl_up, dict(under=True)),
        'ChairShell': (paint, dict(base=(.052, .052, .048), rough=.42, chips=.35, rust=.05, grime=.55, chip_scale=14)),
        'ChairFrame': (paint, dict(base=(.135, .145, .145), under=(.30, .30, .28), hammer=.8, chips=.55, rust=.25, rough=.36)),
        'ChairChrome': (metal, dict(base=(.74, .74, .72), rough=.10, tarnish=.55, pit=.35, rust=.06, grime=.55)),
        'ChairThread': (thread_steel, {}),
        'ChairCast': (cast_alu, {}),
        'ChairRubber': (tyre, {}),
        'ChairZinc': (metal, dict(base=(.55, .56, .55), rough=.40, tarnish=.8, rust=.22, grime=.75)),
        'ChairPan': (paint, dict(base=(.022, .021, .02), rough=.72, chips=.25, rust=0.0, grime=.4)),
        'ChairKnob': (kettle_resin, {}),
    }


def chair_castor(p, tip, swivel):
    """Single-wheel castor under a leg socket: swivel cup, pressed fork, axle and rubber tyre."""
    R, W = .0255, .0172
    Rz = Matrix.Rotation(swivel, 4, 'Z')
    at = lambda v: Vector((tip.x, tip.y, 0)) + Rz @ Vector(v)
    centre = at((0, .022, R))
    p.lathe('ChairZinc', [(0, .0598), (.0124, .0598), (.0128, .0642), (.0096, .0668), (.006, .068),
                          (.006, .072)], (tip.x, tip.y, 0), seg=8)
    tyre_prof = [(.0176, -.0084), (.0229, -.0082), (.0255, -.0034), (.0255, .0034), (.0229, .0082), (.0176, .0084)]
    p.lathe('ChairRubber', tyre_prof, centre, axis='X', rot=Rz, seg=10)
    p.lathe('ChairZinc', [(0, -.0083), (.0062, -.0083), (.0178, -.0074), (.0178, .0074), (.0062, .0083), (0, .0083)],
            centre, axis='X', rot=Rz, seg=8)
    p.cyl('ChairZinc', .0034, .0262, centre, axis='X', rot=Rz, seg=6, bevel=0)
    # Fork cheeks: pressed plates from the swivel plate down round the axle.
    cheek = [(-.034, .058), (.012, .058), (.012, .044), (.006, .028), (0, .0215), (-.006, .028), (-.016, .044),
             (-.034, .052)]
    for s in (-1, 1):
        M = Matrix.Translation(at((s * (W / 2 + .0021), .022, 0))) @ Rz @ Matrix.Rotation(math.pi / 2, 4, 'Z')
        solid(p, 'ChairZinc', [cheek], .0018, M)
    p.box('ChairZinc', (W + .0078, .046, .0024), at((0, .011, .0592)), rot=(0, 0, swivel), bevel=0)


def chair_leg(p, a):
    """One cast arm of the five-star base: tapering section, crowned top, socket boss at the tip."""
    c, s = math.cos(a), math.sin(a)
    rad = Vector((c, s, 0))
    side = Vector((-s, c, 0))
    rings = []
    for t in (.028, .075, .135, .19, .235, .27):
        f = (t - .028) / .242
        Wd = .044 - .014 * f
        H = .043 - .019 * f ** .8
        top = .126 - .036 * f ** 1.15
        sec = [(-.30, 0), (.30, 0), (.47, .30), (.50, .72), (.30, 1.0), (-.30, 1.0), (-.50, .72), (-.47, .30)]
        rings.append([rad * t + side * (l * Wd) + Vector((0, 0, top - H + v * H)) for l, v in sec])
    loft(p, 'ChairCast', rings)
    b = p.bm()
    p._finish_faces([b.faces.new([b.verts.new(q) for q in rings[-1]])], 'ChairCast')
    tip = rad * .282
    p.lathe('ChairCast', [(.0152, .066), (.0163, .071), (.0163, .088), (.0128, .0955), (0, .0975)], (tip.x, tip.y, 0), seg=8)
    return tip


def seat_M(x, y, w):
    ZS = .41
    fr = ease(-.04, -.20, y)
    z = ZS + w * (1 - .14 * fr * ease(.02, .06, w))
    z -= .0065 * math.exp(-(x / .12) ** 2 - ((y - .015) / .11) ** 2) * ease(.05, .07, w)
    yy = y - .007 * fr * ease(.0, .045, w) * ease(.07, .0, w)
    # Vinyl gathers in small pleats where the cover is pulled round the front corners.
    if w < .03 and abs(x) > .13 and y < -.12:
        th = math.atan2(y, x)
        k = .0012 * math.sin(th * 46) * ease(.13, .2, abs(x)) * ease(.03, .0, w)
        x, yy = x + k * math.cos(th), yy + k * math.sin(th)
    return (x, yy, z)


BACK_RB, BACK_Z, BACK_EDGE_Y = .50, .735, .262
BACK_TILT = Matrix.Translation((0, .262, .42)) @ Matrix.Rotation(math.radians(-6), 4, 'X') @ Matrix.Translation((0, -.262, -.42))


def back_M(x, y, w):
    th = x / BACK_RB
    lumb = .010 * math.exp(-((y + .02) / .075) ** 2) * ease(0, .02, w)
    r = BACK_RB - w - lumb
    cy = BACK_EDGE_Y - BACK_RB
    return tuple(BACK_TILT @ Vector((r * math.sin(th), cy + r * math.cos(th), BACK_Z + y)))


def pad(p, rings, surfs, a, b, M, k, e, close0, close1, zipped=False):
    """Closed upholstered form from inset rings [(d, w)]. close0/close1 = (surface, w of the centre)."""
    R = [[M(x, y, w) for x, y in squircle(a - d, b - d, k, e)] for d, w in rings]
    band(p, R, surfs)
    if zipped:
        zip_close(p, close0[0], R[0], flip=True)
        zip_close(p, close1[0], R[-1])
    else:
        fan(p, close0[0], R[0][::-1], M(0, 0, close0[1]))
        fan(p, close1[0], R[-1], M(0, 0, close1[1]))
    return R


def operator_chair():
    p = Prop('OperatorChair', 'floor', texture_set='OperatorChair', density_class='furniture')
    p.tri_limit = 6300
    p.notes[''] = ('Origin on the floor under the column. Five castor tyres touch z = 0. Seat top 0.48 m, back top '
                   '0.86 m; turn it a little off the desk as if someone stood up quickly.')
    tips = [chair_leg(p, math.radians(126) + TAU * k / 5) for k in range(5)]
    for tip, sw in zip(tips, (.4, 2.3, -1.2, 3.0, .9)):
        chair_castor(p, tip, sw)
    p.lathe('ChairCast', [(0, .071), (.036, .071), (.049, .079), (.0515, .095), (.0455, .117),
                          (.036, .1295), (.0292, .136), (.0272, .1385)], seg=16)
    # Fixed column, locking collar and lever, threaded spindle, bearing housing.
    p.lathe('ChairFrame', [(.0255, .135), (.0255, .279), (.0262, .2815)], seg=16)
    p.lathe('ChairChrome', [(.0262, .2785), (.0328, .2795), (.0342, .2835), (.0342, .2975), (.0328, .3015),
                            (.0205, .3025)], seg=16)
    p.lathe('ChairThread', [(.0188, .300), (.0188, .357)], seg=16)
    p.lathe('ChairFrame', [(.0188, .355), (.0285, .3575), (.0395, .368), (.0435, .382), (.0435, .3915), (0, .3915)], seg=12)
    lever = [(.033, .0, .290), (.058, -.004, .288), (.086, -.012, .279), (.104, -.019, .268), (.113, -.022, .262)]
    p.sweep('ChairChrome', lever, radius=.0042, seg=8, caps=False)
    p.lathe('ChairKnob', [(0, -.0108), (.0068, -.0095), (.0104, -.0045), (.0112, .0012), (.0094, .0068), (.0052, .0102),
                          (0, .0112)], Vector(lever[-1]) + Vector((.0075, -.0015, -.004)), seg=10)
    # Pressed steel spider plate under the seat.
    p.box('ChairFrame', (.25, .23, .0045), (0, .0, .3937), bevel=.0012, seg=1)
    # Seat cushion: vinyl pulled round the board and stapled under a black dust cover, bulging boxing,
    # piping, crowned top with a sitting hollow and a compressed front edge.
    seat = [(.036, -.0138), (.022, -.0128), (.010, -.0098), (.003, -.0045), (0, .006), (.0012, .032), (.0042, .0465),
            (.0092, .0528), (.019, .0592), (.037, .0645), (.068, .069), (.108, .0718), (.150, .0732)]
    surfs = ['ChairUnder', 'ChairUnder'] + ['ChairVinyl'] * 10
    pad(p, seat, surfs, .22, .215, seat_M, 32, 3.6, ('ChairPan', -.0142), ('ChairVinyl', .0736))
    pipe = [seat_M(x, y, .0522) for x, y in squircle(.22 - .0056, .215 - .0056, 32, 3.6)]
    p.sweep('ChairPiping', pipe, radius=.0034, seg=4, closed=True)
    # Back: curved plan, lumbar crown, piping at the seam, black pressed backing shell.
    back = [(.014, -.0102), (.0062, -.0098), (.0016, -.0078), (0, -.0042), (0, .0008), (.0022, .0098),
            (.0072, .0195), (.0165, .0285), (.033, .0365), (.058, .0432), (.084, .0464), (.102, .0474)]
    surfs = ['ChairShell'] * 3 + ['ChairPiping'] + ['ChairVinyl'] * 7
    pad(p, back, surfs, .20, .12, back_M, 28, 3.2, ('ChairShell', 0), ('ChairVinyl', 0), zipped=True)
    pipe = [back_M(x, y, -.0016) for x, y in squircle(.20 + .0006, .12 + .0006, 28, 3.2)]
    p.sweep('ChairPiping', pipe, radius=.0031, seg=4, closed=True)
    # Four dome screws hold the backing shell; the bracket clamps through a row of holes.
    for sx, sy in ((-.15, .075), (.15, .075), (-.15, -.075), (.15, -.075)):
        q = Vector(back_M(sx, sy, -.0102))
        pscrew(p, 'ChairChrome', q, Vector(back_M(sx, sy, -.0202)) - q, r=.0042)
    up = BACK_TILT.to_3x3() @ Vector((0, 0, 1))
    ny = BACK_TILT.to_3x3() @ Vector((0, 1, 0))
    B = BACK_TILT @ Vector((0, .2895, .468))
    bend = catmull([(0, .03, .3893), (0, .15, .3893), (0, .215, .3905), (0, .252, .405), (0, .2775, .433),
                    tuple(B - up * .012), tuple(B)], 3)
    p.sweep('ChairFrame', bend, prof=roundrect(.0062, .05, .0016, 1), ref=(1, 0, 0))
    holes = [.075 + .025 * i for i in range(6)]
    Mup = Matrix.Translation(B) @ BACK_TILT.to_3x3().to_4x4()
    solid(p, 'ChairFrame', holed_strip(.05, .27, holes, .0042), .0062, Mup)
    p.box('ChairFrame', (.062, .015, .085), BACK_TILT @ Vector((0, .2789, .665)), rot=(math.radians(-6), 0, 0),
          bevel=.0022, seg=1)
    knob_at = Mup @ Vector((0, .0031, holes[4]))
    p.cyl('ChairChrome', .0042, .016, knob_at - ny * .002, axis='Y', rot=(math.radians(-6), 0, 0), seg=8, bevel=0)
    star = [((.0145 + .0042 * math.cos(5 * t)) * math.cos(t), (.0145 + .0042 * math.cos(5 * t)) * math.sin(t))
            for t in (TAU * i / 20 for i in range(20))]
    p.sweep('ChairKnob', [tuple(knob_at + ny * .0035), tuple(knob_at + ny * .0145)], prof=star, ref=(1, 0, 0))
    for bx in (-.016, .016):
        for by in (.06, .14):
            p.cyl('ChairZinc', .0062, .0045, (bx, by, .3848), seg=6, bevel=0)
    p.views = [(-28, 14), (-118, 22), (150, 10)]
    p.detail = ((-.06, -.06, .36), .36, -40, 18)
    return p


# ====================================================================== 2. desk lamp
LAMP_J1, LAMP_J2, LAMP_J3 = Vector((0, 0, .082)), Vector((0, .100, .382)), Vector((0, -.165, .500))
LAMP_AXIS = Matrix.Rotation(math.radians(-25), 3, 'X') @ Vector((0, 0, 1))
LAMP_RIM = LAMP_J3 - LAMP_AXIS * .142
LAMP_SOCKET = tuple(LAMP_RIM + LAMP_AXIS * .072)
LAMP_SWITCH = (0, -.058, 0)


def lamp_paint(nb, base=(.205, .285, .245)):
    col, rr, met, h = paint(nb, base, under=(.36, .36, .33), rough=.30, chips=.45, grime=.55, rust=.12,
                            bare=(.42, .41, .39), chip_scale=16, gloss_wear=.4)
    # Hands: aiming the shade by its rim and working the switch leave dark, glossy prints.
    hand = nb.math('MAXIMUM', nb.smooth(dist_to(nb, (0, -.30, .34)), .05, .02),
                   nb.smooth(dist_to(nb, (0, -.058, .04)), .028, .01))
    prints = nb.mul(hand, nb.smooth(nb.noise(60, 3, .6, seed=4.1), .45, .62))
    col = nb.mixc(nb.mul(prints, .5), col, [c * .62 for c in base])
    rr = nb.mixf(prints, rr, .16)
    col, rr, d = dust(nb, col, rr, .7)
    return col, rr, nb.mixf(d, met, 0.0), h


def lamp_enamel(nb):
    """Shade lining: white vitreous enamel, browned by heat round the bulb holder."""
    col, rr, met, h = enamel(nb, (.80, .78, .70), chips=.35)
    heat = nb.smooth(dist_to(nb, LAMP_SOCKET), .075, .02)
    col = nb.mixc(nb.mul(heat, .75), col, (.36, .25, .12))
    col = nb.mixc(nb.mul(nb.smooth(dist_to(nb, LAMP_SOCKET), .035, .015), .6), col, (.08, .05, .03))
    return col, nb.mixf(heat, rr, .4), met, h


def lamp_bulb(nb):
    n = nb.noise(30, 3, .6)
    col = nb.mixc(n, (.86, .84, .78), (.92, .90, .85))
    tip = nb.smooth(dist_to(nb, LAMP_SOCKET), .05, .09)
    col = nb.mixc(nb.mul(tip, .25), col, (.70, .62, .50))
    return col, .28, 0.0, nb.mul(n, .005)


def lamp_surfaces():
    return {
        'LampPaint': (lamp_paint, {}),
        'LampEnamel': (lamp_enamel, {}),
        'LampSteel': (metal, dict(base=(.62, .61, .58), rough=.26, tarnish=.6, rust=.08, grime=.6)),
        'LampNickel': (metal, dict(base=(.70, .69, .66), rough=.18, tarnish=.6, pit=.2, grime=.5)),
        'LampBrass': (metal, dict(base=(.55, .38, .16), rough=.32, tarnish=.75, grime=.7)),
        'LampResin': (kettle_resin, {}),
        'LampRubber': (rubber, dict(base=(.045, .042, .04))),
        'LampFlex': (kettle_braid, {}),
        'LampBulb': surface(lamp_bulb, emissive=1.0, tint=(1, .87, .70)),
        'LampSpring': (spring_steel, {}),
    }


def spring_steel(nb):
    """Close-wound spring: one helical turn per wire width along the Design u (metres), v around."""
    u, v, _ = nb.duv()
    f = nb.math('FRACT', nb.add(nb.mul(u, 1 / .0021), v))
    crest = nb.mul(nb.mul(f, nb.sub(1, f)), 4.0)
    col, rr, met, h = metal(nb, (.50, .49, .46), rough=.30, tarnish=.75, rust=.15, grime=.7)
    col = nb.mixc(nb.smooth(crest, .55, .05), col, (.05, .045, .04))
    return col, nb.mixf(nb.smooth(crest, .4, .0), rr, .7), met, nb.add(h, nb.mul(crest, .32))


def spring(p, a, b, coil=.0056, wire=.00105, rh=.0031):
    """Close-wound tension spring between two pins along X: a ribbed coil body (helix in the maps) and a
    real wire hook round each pin."""
    a, b = Vector(a), Vector(b)
    t = (b - a).normalized()
    u = t.cross(Vector((1, 0, 0))).normalized()
    body0, body1 = a + t * .0128, b - t * .0128
    fs = p.sweep('LampSpring', [tuple(body0), tuple(body1)], radius=coil + wire, seg=8)
    L = (body1 - body0).length
    duv = p.bm().loops.layers.uv['Design']
    for j, f in enumerate(fs[:8]):
        for loop, u_, v_ in zip(f.loops, (0, 0, L, L), (j, j + 1, j + 1, j)):
            loop[duv].uv = (u_, v_ / 8)
    for end, sgn, start in ((a, 1, body0), (b, -1, body1)):
        hook = [end + (t * sgn * math.cos(th) + u * math.sin(th)) * rh for th in np.linspace(-1.7 * math.pi, 0, 8)]
        hook += [start + t * sgn * .002 + u * coil * .5]
        p.sweep('LampSteel', [tuple(q) for q in hook], radius=wire, seg=4, caps=False)


def desk_lamp():
    p = Prop('DeskLamp', 'floor', texture_set='DeskLamp')
    p.tri_limit = 6000
    p.notes[''] = ('Origin under the centre of the base on the desk top. The flex leaves the back of the base and '
                   'drops into a cable grommet 0.31 m behind it: put that grommet on the desk near the console back. '
                   'Bulb is its own mesh (DeskLamp_Bulb) so it can glow.')
    # Stepped cast-iron base on a rubber foot.
    p.lathe('LampRubber', [(0, 0), (.0855, 0), (.0874, .0016), (.0874, .0048), (.084, .0062), (0, .0062)], seg=32)
    p.lathe('LampPaint', [(.0858, .006), (.0893, .0085), (.0904, .0135), (.0893, .0188), (.0862, .0212),
                          (.0702, .0232), (.0684, .0262), (.0676, .0315), (.0652, .0335), (.0498, .0352),
                          (.0472, .0375), (.0462, .0442), (.0428, .0472), (.031, .0482), (0, .0485)], seg=32)
    # Toggle switch in a Bakelite boss on the middle step.
    p.lathe('LampResin', [(.0082, .0335), (.0082, .037), (.0074, .0395), (.0052, .0405), (0, .0407)], LAMP_SWITCH, seg=12)
    tog0 = Vector((0, -.058, .0405))
    tog1 = tog0 + Vector((0, -.0042, .0098))
    p.sweep('LampNickel', [tuple(tog0 - Vector((0, 0, .002))), tuple(tog1)], radius=.0016, seg=6)
    p.lathe('LampNickel', [(0, -.0024), (.0018, -.0018), (.0025, 0), (.0018, .0018), (0, .0024)], tog1, seg=8)
    # Rotating turret, yoke cheeks and a spring anchor bracket at the back.
    p.lathe('LampPaint', [(.0215, .0475), (.0215, .055), (.019, .0585), (.0172, .062), (0, .0625)], seg=20)
    cheek = [(-.017, .0595), (.03, .0595), (.031, .075), (.028, .086), (.02, .092), (.006, .095), (-.008, .092),
             (-.016, .084), (-.019, .07)]
    for s in (-1, 1):
        solid(p, 'LampPaint', [cheek], .0035, Matrix.Translation((s * .0205, 0, 0)) @ Matrix.Rotation(math.pi / 2, 4, 'Z'))
    p.box('LampPaint', (.066, .03, .006), (0, .03, .0625), bevel=.0015, seg=1)
    for s in (-1, 1):
        p.box('LampPaint', (.004, .012, .013), (s * .031, .036, .066), bevel=.001, seg=1)
    # Lower arm: two pressed bars and a parallel control rod.
    d1 = (LAMP_J2 - LAMP_J1).normalized()
    nrm1 = d1.cross(Vector((1, 0, 0))).normalized()
    if nrm1.z < 0:
        nrm1 = -nrm1
    for s in (-1, 1):
        a_, b_ = LAMP_J1 + Vector((s * .0145, 0, 0)) - d1 * .008, LAMP_J2 + Vector((s * .0145, 0, 0)) + d1 * .008
        p.sweep('LampPaint', [tuple(a_), tuple(b_)], prof=roundrect(.0034, .0128, .0014, 2), ref=nrm1)
    rod0, rod1 = LAMP_J1 - nrm1 * .022 + d1 * .006, LAMP_J2 - nrm1 * .022
    p.sweep('LampSteel', [tuple(rod0), tuple(rod1)], radius=.0027, seg=8)
    # Elbow plates carry the lower arm, the control rod and the upper arm.
    d2 = (LAMP_J3 - LAMP_J2).normalized()
    nrm2 = d2.cross(Vector((1, 0, 0))).normalized()
    p3 = LAMP_J2 + d2 * .018 + nrm2 * .002
    hull = []
    for q in (LAMP_J2, rod1, p3):
        for i in range(12):
            aa = TAU * i / 12
            hull.append((q.y + .0085 * math.cos(aa), q.z + .0085 * math.sin(aa)))
    outline = hull2(hull)
    for s in (-1, 1):
        solid(p, 'LampPaint', [outline], .0022, Matrix.Translation((s * .0195, 0, 0)) @ Matrix.Rotation(math.pi / 2, 4, 'Z'))
        for q in (LAMP_J2, rod1, p3):
            pscrew(p, 'LampNickel', (s * .0206, q.y, q.z), (s, 0, 0), r=.0034)
        for q in (LAMP_J1, rod0):
            pscrew(p, 'LampNickel', (s * .02225, q.y, q.z), (s, 0, 0), r=.0034)
    for q, half in ((LAMP_J1, .021), (rod0, .021), (LAMP_J2, .0195), (rod1, .0195), (p3, .0195)):
        pin(p, 'LampSteel', q - Vector((half, 0, 0)), q + Vector((half, 0, 0)), r=.0021)
    # Springs from the turret bracket to a pin through the lower bars.
    pin_lo = Vector((0, .036, .0695))
    pin_up = LAMP_J1 + d1 * .135
    for s in (-1, 1):
        spring(p, pin_lo + Vector((s * .027, 0, 0)), pin_up + Vector((s * .027, 0, 0)))
    for q in (pin_lo, pin_up):
        pin(p, 'LampSteel', q - Vector((.033, 0, 0)), q + Vector((.033, 0, 0)), r=.0019, seg=8)
    # Upper arm: a pair of round rods from the elbow to the shade knuckle.
    for s in (-1, 1):
        p.sweep('LampPaint', [tuple(p3 + Vector((s * .0141, 0, 0))), tuple(LAMP_J3 + Vector((s * .0141, 0, 0)) + d2 * .004)],
                radius=.0043, seg=8)
        p.cyl('LampPaint', .0072, .0028, LAMP_J3 + Vector((s * .0141, 0, 0)), axis='X', seg=12, bevel=.0006)
    # Knuckle: tongue on the shade neck between the rods, pivot pin and a Bakelite wing nut.
    p.sweep('LampPaint', [tuple(LAMP_RIM + LAMP_AXIS * .112), tuple(LAMP_J3 - LAMP_AXIS * .004)],
            prof=roundrect(.0175, .022, .003, 2), ref=(1, 0, 0))
    pin(p, 'LampNickel', LAMP_J3 - Vector((.019, 0, 0)), LAMP_J3 + Vector((.019, 0, 0)), r=.0021, seg=8)
    wing = [(0, .0042), (.0045, .0045), (.0135, .0105), (.0155, .0075), (.0105, .0005), (.0155, -.0068),
            (.0135, -.0098), (.0045, -.0045), (0, -.0042), (-.0045, -.0045), (-.0135, -.0098), (-.0155, -.0068),
            (-.0105, .0005), (-.0155, .0075), (-.0135, .0105), (-.0045, .0045)]
    p.sweep('LampResin', [tuple(LAMP_J3 + Vector((.0155, 0, 0))), tuple(LAMP_J3 + Vector((.0225, 0, 0)))],
            prof=wing, ref=(0, 0, 1))
    # Spun shade: rolled lip, enamel lining, vented chimney with a cap, bulb holder.
    Rs = Matrix.Rotation(math.radians(-25), 4, 'X')
    inner = [(.0285, .0885), (.034, .0835), (.0505, .0615), (.0662, .0355), (.0762, .0155), (.0806, .0045), (.0818, .0008)]
    p.lathe('LampEnamel', inner, LAMP_RIM, rot=Rs, seg=32)
    outer = [(.0818, .0008), (.0836, -.0006), (.0857, .0004), (.0865, .0024), (.0852, .0043), (.0826, .0055),
             (.0786, .0158), (.0686, .0372), (.0528, .0628), (.0368, .0855), (.0312, .0915), (.0302, .1015)]
    p.lathe('LampPaint', outer, LAMP_RIM, rot=Rs, seg=32)
    p.lathe('LampPaint', [(0, .1078), (.0286, .108), (.0346, .1098), (.0347, .1132), (.0272, .1178), (.0130, .1205), (0, .1212)],
            LAMP_RIM, rot=Rs, seg=32)
    p.lathe('LampResin', [(.0214, .068), (.0214, .1085)], LAMP_RIM, rot=Rs, seg=16)
    p.lathe('LampBrass', [(.0108, .062), (.0110, .0685), (.0214, .0688)], LAMP_RIM, rot=Rs, seg=16)
    p.part('_Bulb', 'Pearl lamp bulb. Shares DeskLamp PBR maps, with its own emission mask.')
    bulb = [(0, -.004), (.0118, -.0022), (.0205, .0065), (.0248, .0195), (.0244, .0315), (.0202, .0432),
            (.0118, .0525), (.0098, .0585), (.0098, .0635)]
    p.lathe('LampBulb', bulb, LAMP_RIM, rot=Rs, seg=16)
    p.main()
    # Braided flex out of a gland at the back of the base, across the desk into a grommet.
    p.lathe('LampRubber', [(.0068, 0), (.0062, .007), (.0046, .0088), (.0040, .0098)], (0, .0885, .0105),
            rot=(math.radians(-90), 0, 0), seg=10)
    path = [(0, .0975, .0105), (0, .107, .0098), (.002, .118, .0072), (.006, .132, .0040), (.013, .155, .0036),
            (.022, .185, .0036), (.024, .212, .0036), (.016, .240, .0036), (.002, .262, .0036), (-.012, .283, .0036),
            (-.019, .298, .0036), (-.022, .308, .0012), (-.0225, .310, -.006)]
    fs = p.sweep('LampFlex', path, radius=.0036, seg=6, caps=False)
    uv = p.bm().loops.layers.uv['Design']
    length = 0.
    for i, (a_, b_) in enumerate(zip(path, path[1:])):
        end = length + (Vector(b_) - Vector(a_)).length
        for j in range(6):
            for loop, u_, v_ in zip(fs[6 * i + j].loops, (length, length, end, end), (j, j + 1, j + 1, j)):
                loop[uv].uv = (u_, v_ / 6)
        length = end
    p.lathe('LampRubber', [(.0148, 0), (.0148, .0018), (.0138, .0036), (.0098, .0041), (.0060, .0032), (.0060, -.004)],
            (-.0225, .310, 0), seg=16)
    fan(p, 'LampRubber', [(-.0225 + .006 * math.cos(TAU * i / 16), .310 + .006 * math.sin(TAU * i / 16), .0004)
                          for i in range(16)], (-.0225, .310, .0004))
    p.views = [(0, 6), (-62, 20), (118, 16)]
    p.detail = ((0, .02, .10), .20, -38, 20)
    return p


# ====================================================================== 3. operator mug
@cached
def mug_print():
    """Wrap print. u = 0 at the back, 0.5 at the front (-Y); row 0 is the rim."""
    W, H = 2048, 512
    a = np.zeros((H, W))
    yy, xx = np.mgrid[:H, :W]
    a = np.maximum(a, sm(4.5 - np.abs(yy - 46), 0, 1.4))
    a = np.maximum(a, sm(1.6 - np.abs(yy - 60), 0, 1.0))
    cx, cy = 1024, 230
    K = (2 * math.pi * .0405 / W) ** -1 / (H / .096)       # px per metre across / down
    r = np.hypot((xx - cx) / K, yy - cy)
    a = np.maximum(a, sm(3.0 - np.abs(r - 92), 0, 1.2))
    a = np.maximum(a, sm(1.6 - np.abs(r - 80), 0, 1.0))
    txt = text_raster(W, H, [('W.W.D.', cx, cy - 7, 38, gill(), 0, 0, 'CENTER'),
                             ('CANTEEN', cx, cy + 34, 17, gill(), 0, 0, 'CENTER')])
    cols = cx + (np.arange(W) - cx) / K                    # stretch across so the letters keep their shape
    txt = np.stack([np.interp(cols, np.arange(W), row) for row in txt])
    a = np.maximum(a, txt)
    # Transfer worn by the dishcloth.
    a *= sm(fnoise(H, W, 1.1, 46), .18, .42) * .25 + .75
    a *= 1 - sm(fnoise(H, W, .8, 47), .62, .7) * .7
    return to_bpy('MugPrint', a, 'Non-Color')


MUG_CHIP = (math.cos(math.radians(213.75)) * .040, math.sin(math.radians(213.75)) * .040, .0952)


def mug_glaze(nb, im=None, inside=False, handle=False):
    """Vitrified hotelware: warm white glaze with crazing, transfer band and crest, tea stains."""
    x, y, z = nb.xyz()
    n = nb.noise(9, 4, .6)
    peel = nb.noise(240, 3, .5, seed=2.2)
    craze = nb.smooth(nb.vor(70 if inside else 150, 'DISTANCE_TO_EDGE', 'Distance'), .012 if inside else .007, .0)
    col = nb.mixc(n, (.74, .72, .66), (.80, .78, .72))
    rr = nb.add(.13, nb.mul(peel, .06))
    tea = (.34, .19, .07)
    if inside:
        rings = 0.0
        for zc, s in ((.071, .8), (.058, .55), (.046, .45), (.034, .9)):
            wob = nb.add(zc, nb.mul(nb.sub(nb.noise(30, 3, .6, seed=zc * 100), .5), .004))
            rings = nb.math('MAXIMUM', rings, nb.mul(nb.smooth(nb.math('ABSOLUTE', nb.sub(z, wob)), .0016, .0003), s))
        film = nb.mul(nb.smooth(z, .045, .012), nb.smooth(nb.noise(12, 5, .6, seed=3.3), .2, .7, .5, 1.0))
        stain = nb.math('MINIMUM', nb.add(nb.add(rings, film), nb.mul(craze, nb.smooth(z, .08, .03))), 1.0)
        col = nb.mixc(nb.mul(stain, .85), col, tea)
        rr = nb.mixf(stain, rr, .3)
    else:
        if im is not None:
            ink_ = nb.n('ShaderNodeSeparateColor', 0, Color=nb.img(im, ext='REPEAT'))
            col = nb.mixc(nb.mul(ink_, .92), col, (.055, .20, .12))
        # Dribbles under the rim on the drinking side, a brown crazing halo near the handle.
        drip = nb.mul(nb.smooth(nb.noise(55, 4, .6, stretch=(1, 1, .07), seed=4.7), .62, .74),
                      nb.mul(nb.smooth(z, .02, .07), nb.smooth(x, .0, -.03)))
        col = nb.mixc(nb.mul(drip, .45), col, tea)
        if handle:
            grip = nb.smooth(nb.noise(25, 4, .6, seed=1.9), .4, .7)
            col = nb.mixc(nb.mul(grip, .35), col, (.42, .36, .28))
        col = nb.mixc(nb.mul(craze, nb.mul(nb.smooth(x, .02, .05), .5)), col, tea)
        foot = nb.smooth(z, .0018, .0006)
        col = nb.mixc(foot, col, nb.mixc(nb.noise(80, 3, .6), (.40, .37, .31), (.55, .51, .44)))
        rr = nb.mixf(foot, rr, .8)
    chip = nb.smooth(dist_to(nb, MUG_CHIP), .0085, .0055)
    col = nb.mixc(chip, col, nb.mixc(nb.noise(200, 3, .6), (.62, .55, .45), (.76, .71, .63)))
    rr = nb.mixf(chip, rr, .82)
    col = nb.mixc(nb.mul(nb.sub(1, nb.ao(.012)), .35), col, (.20, .15, .10))
    return col, rr, 0.0, nb.add(nb.mul(peel, .006), nb.add(nb.mul(craze, -.010 if inside else -.0025), nb.mul(chip, -.06)))


def tea_liquid(nb):
    x, y, z = nb.xyz()
    r = nb.math('SQRT', nb.add(nb.mul(x, x), nb.mul(y, y)))
    scum = nb.mul(nb.smooth(r, .030, .0355), nb.smooth(nb.noise(160, 4, .6, seed=8.1), .4, .6))
    col = nb.mixc(nb.noise(20, 3, .6), (.055, .025, .008), (.085, .042, .014))
    col = nb.mixc(nb.mul(scum, .7), col, (.30, .20, .10))
    return col, nb.mixf(scum, .05, .5), 0.0, nb.mul(scum, .01)


def mug_surfaces():
    return {'MugGlaze': (mug_glaze, dict(im=mug_print())), 'MugInside': (mug_glaze, dict(inside=True)),
            'MugHandle': (mug_glaze, dict(handle=True)), 'MugTea': (tea_liquid, {})}


def operator_mug():
    p = Prop('OperatorMug', 'floor', texture_set='OperatorMug')
    p.tri_limit = 1501
    p.notes[''] = 'Origin at the centre of the foot ring on the desk. Handle on +X (Roblox -X). Cold tea inside.'
    outer = [(0, .0032), (.028, .0032), (.0322, .0004), (.0355, 0), (.0379, .0030), (.0397, .0105), (.0408, .030),
             (.0412, .060), (.0412, .0835), (.0406, .0928), (.0392, .0955)]
    innerp = [(.0392, .0955), (.0374, .0951), (.0366, .0905), (.0365, .060), (.0358, .025), (.0336, .0112), (.027, .0083),
              (0, .0081)]
    fs = p.lathe('MugGlaze', outer, seg=32, design=lambda co: (wrapu(co), co.z / .096))
    fix_wrap(p, fs)
    p.lathe('MugInside', innerp, seg=32)
    # One chip flaked off the outer edge of the rim: the outer lip vertices nearest it drop and pull in;
    # the inner lip stays, the maps carry the bare bisque.
    b = p.bm()
    cx, cy, _ = MUG_CHIP
    for v in b.verts:
        if v.co.z > .0915 and math.hypot(v.co.x, v.co.y) > .0385:
            d = math.hypot(v.co.x - cx, v.co.y - cy)
            if d < .010:
                k = ease(.010, .0, d)
                v.co.z -= .0014 * k
                v.co.x *= 1 - .028 * k
                v.co.y *= 1 - .028 * k
    b.normal_update()
    p.lathe('MugTea', [(.0359, .0247), (.030, .0238), (0, .0236)], seg=32)
    path = catmull([(.0383, 0, .0805), (.0470, 0, .0838), (.0570, 0, .0840), (.0655, 0, .0792), (.0705, 0, .0690),
                    (.0718, 0, .0550), (.0700, 0, .0410), (.0645, 0, .0300), (.0555, 0, .0228), (.0466, 0, .0205),
                    (.0383, 0, .0215)], 2)

    def sec(i):
        t = i / (len(path) - 1)
        k = 1 + .45 * (math.exp(-(t / .12) ** 2) + math.exp(-((1 - t) / .12) ** 2))
        return [(.0039 * k * math.cos(a), .0060 * k * math.sin(a)) for a in (TAU * j / 8 for j in range(8))]
    rail(p, 'MugHandle', path, sec, ref=(0, 1, 0))
    p.views = [(0, 8), (-50, 30), (130, 24)]
    p.detail = ((MUG_CHIP[0], MUG_CHIP[1], .082), .06, -150, 32)
    return p


# ====================================================================== 4. shift logbook and pencil
@cached
def logbook_spread():
    W, H = 2048, 1280
    sheet = paper(H, W, 1996, (.90, .865, .76), .22)
    half = W // 2
    blue = np.zeros((H, W))
    red = np.zeros((H, W))
    prn = []
    cols = [0, 118, 214, 314, 434, 524, 852, 924]          # DATE TIME LEVEL FLOW Cl2 REMARKS INIT, page-relative
    top, row, rows = 205, 40, 25
    for pg in range(2):
        x0 = pg * half + (54 if pg == 0 else 66)
        xs = [x0 + c for c in cols]
        for i in range(rows + 1):
            draw_line(blue, (xs[0], top + i * row), (xs[-1], top + i * row), 1.6 if i else 2.6)
        for k, x in enumerate(xs):
            draw_line(red if k in (1, len(xs) - 2) else blue, (x, top - 52), (x, top + rows * row),
                      2.2 if k in (0, len(xs) - 1) else 1.5)
        draw_line(blue, (xs[0], top - 52), (xs[-1], top - 52), 2.6)
        heads = ['DATE', 'TIME', 'LEVEL ft.', 'FLOW g.p.h.', 'Cl2 p.p.m.', 'REMARKS', 'INIT.']
        for k, hd in enumerate(heads):
            prn.append((hd, (xs[k] + xs[k + 1]) / 2, top - 26, 17, gill(False), 0, 0, 'CENTER'))
        prn.append(('CLEARWELL CONTROL ROOM' if pg == 0 else 'SHIFT LOG', x0 + 462, 104, 34, gill(), 0, 0, 'CENTER'))
        prn.append(('W.W. 22' if pg == 0 else 'Page 48', x0 + (30 if pg == 0 else 880), 1262, 17, gill(False), 0, 0, 'LEFT'))
    sheet = ink(sheet, blue, (.36, .46, .66), .55)
    sheet = ink(sheet, red, (.70, .27, .21), .55)
    sheet = ink(sheet, text_raster(W, H, prn), (.16, .2, .32), .8)
    hand = next((f for f in (r'C:\Windows\Fonts\segoepr.ttf', r'C:\Windows\Fonts\Inkfree.ttf') if os.path.isfile(f)), FONT)
    left = [('16/10/96', '06.00', '12.6', '3,610', '0.4', 'shift change, all normal', 'RB'),
            ('', '08.00', '12.6', '3,605', '0.4', '', 'RB'), ('', '10.00', '12.5', '3,612', '0.4', 'No.2 pump greased', 'RB'),
            ('', '12.00', '12.6', '3,600', '0.4', '', 'RB'), ('', '14.00', '12.6', '3,608', '0.5', '', 'RB'),
            ('', '16.00', '12.5', '3,611', '0.4', 'Cl2 drum changed', 'RB'),
            ('', '18.00', '12.6', '3,606', '0.4', 'handed over to JH', 'RB'),
            ('', '20.00', '12.6', '3,604', '0.4', '', 'JH'), ('', '22.00', '12.5', '3,609', '0.4', '', 'JH'),
            ('', '00.00', '12.6', '3,600', '0.4', '', 'JH'), ('', '02.00', '12.6', '3,603', '0.4', 'intercom crackling again', 'JH'),
            ('', '04.00', '12.5', '3,610', '0.4', '', 'JH'), ('', '06.00', '12.6', '3,607', '0.4', 'handed over to RB', 'JH')]
    right = [('17/10/96', '06.00', '12.6', '3,608', '0.4', '', 'RB'), ('', '10.00', '12.6', '3,601', '0.4', '', 'RB'),
             ('', '14.00', '12.5', '3,610', '0.4', 'lift checked, ok', 'RB'),
             ('', '18.00', '12.6', '3,600', '0.4', 'handed over to JH', 'RB'),
             ('', '22.00', '12.5', '3,614', '0.4', '', 'JH'), ('', '23.00', '12.1', '3,590', '0.4', 'gauge?', 'JH'),
             ('', '00.00', '11.7', '3,640', '0.5', '', 'JH'), ('', '01.00', '10.2', '3,605', '0.5', 'phoned Eng. no answer', 'JH'),
             ('', '02.00', '8.3', '3,590', '0.5', 'drains shut. Filter 4 dry', 'JH'),
             ('', '03.00', '6.1', '3,598', '', 'still falling', 'JH'),
             ('', '03.12', '', '', '', 'going down to look', ''), ('', '03.', '', '', '', '', '')]
    rnd = random.Random(1996)
    items = []
    for pg, rows_ in ((0, left), (1, right)):
        x0 = pg * half + (54 if pg == 0 else 66)
        xs = [x0 + c for c in cols]
        drift = rnd.uniform(-.6, .6)
        for i, entry in enumerate(rows_):
            y = top + row * i + row * .58
            for k, val in enumerate(entry):
                if not val:
                    continue
                cx = (xs[k] + xs[k + 1]) / 2 if k != 5 else xs[5] + 12
                size = rnd.uniform(28, 32) if k != 5 else rnd.uniform(26, 29)
                items.append((val, cx + rnd.uniform(-5, 5), y + rnd.uniform(-3, 3), size, hand,
                              drift + rnd.uniform(-2.5, 2.5), 0, 'LEFT' if k == 5 else 'CENTER'))
    # A ring round the 6.1, and the pencil line sliding off the page after the last time.
    xs = [half + 66 + c for c in cols]
    yy_, xx_ = np.ogrid[:H, :W]
    marks = np.zeros((H, W))
    ringc = ((xs[2] + xs[3]) / 2, top + row * 9.58)
    marks = np.maximum(marks, sm(np.abs(np.hypot((xx_ - ringc[0]) / 1.5, yy_ - ringc[1]) - 21), 2.4, .7))
    y_end = top + row * 11.58
    pts = [(xs[1] + 52, y_end + 4), (xs[1] + 88, y_end + 12), (xs[1] + 120, y_end + 34), (xs[1] + 136, y_end + 76),
           (xs[1] + 141, y_end + 130)]
    for a_, b_ in zip(pts, pts[1:]):
        draw_line(marks, a_, b_, 2.2, .8)
    pencil_ = np.maximum(text_raster(W, H, items), marks)
    pencil_ *= .78 + .22 * fnoise(H, W, 1.3, 77)
    sheet = ink(sheet, pencil_, (.17, .17, .19), .86)
    # Thumbed fore-edge corners, a tea ring from a mug on the left page, gutter shadow.
    corner = sm(.1 - np.hypot(np.minimum(xx_, W - 1 - xx_) / W, (H - 1 - yy_) / H * .62), 0, .1)
    sheet = ink(sheet, corner * sm(fnoise(H, W, 1.6, 81), .2, .7), (.42, .36, .27), .45)
    ring = np.abs(np.hypot(xx_ - 700, yy_ - 930) - 150 + 5 * fnoise(H, W, 1.4, 82))
    sheet = ink(sheet, sm(ring, 9, 1.5) * sm(fnoise(H, W, 1.8, 83), .25, .7), (.47, .27, .10), .38)
    gut = np.exp(-((xx_ - half) / 22.0) ** 2) + 0 * yy_
    sheet = ink(sheet, gut * .6, (.55, .50, .40), .35)
    return to_bpy('LogSpread', sheet)


def page_edges(nb, sprinkle=True):
    """Stacked paper seen edge-on: page lines along the Design v, red-sprinkled ledger edges."""
    uvn = nb.n('ShaderNodeUVMap', 'UV', _uv_map='Design')
    u, v, _ = nb.xyz(uvn)
    lines = nb.math('SINE', nb.add(nb.mul(v, TAU * 46), nb.mul(nb.noise(30, 3, .6, vec=uvn, seed=1.4), 3.0)))
    fine = nb.noise(900, 2, .5, vec=uvn, stretch=(.05, 1, 1), seed=2.2)
    col = nb.mixc(nb.smooth(lines, .3, -.6, 0, .35), (.80, .75, .63), (.52, .46, .36))
    if sprinkle:
        sp = nb.mul(nb.smooth(nb.vor(2600, 'F1', 'Distance', vec=uvn), .22, .1), nb.smooth(nb.noise(8, 4, .6, vec=uvn), .3, .7))
        col = nb.mixc(nb.mul(sp, .8), col, (.52, .14, .08))
    col = nb.mixc(nb.mul(nb.sub(1, nb.ao(.006)), .5), col, (.22, .17, .11))
    col = nb.mixc(nb.smooth(nb.noise(6, 4, .6, seed=3.9), .5, .8, 0, .3), col, (.45, .38, .27))
    return col, .86, 0.0, nb.add(nb.mul(lines, .02), nb.mul(fine, .03))


def buckram(nb, base=(.045, .095, .068)):
    """Book cloth over board: weave, rubbed edges, leather quarter spine and corners."""
    x, y, z = nb.xyz()
    weave = nb.mul(nb.add(nb.math('SINE', nb.mul(x, TAU / .0008)), nb.math('SINE', nb.mul(y, TAU / .0008))), .25)
    n = nb.noise(8, 5, .6)
    col = nb.mixc(n, [c * .82 for c in base], [c * 1.12 for c in base])
    rub = nb.smooth(nb.add(nb.mul(nb.edge(.003, .02, .25), .9), nb.mul(nb.noise(30, 5, .65, seed=2.6), .5)), .6, .95)
    col = nb.mixc(rub, col, (.20, .21, .17))
    rr = nb.mixf(rub, .82, .9)
    h = nb.mul(weave, .03)
    ax, ay = nb.math('ABSOLUTE', x), nb.math('ABSOLUTE', y)
    spine = nb.smooth(ax, .046, .043)
    corner = nb.smooth(nb.add(nb.sub(ax, .205), nb.sub(ay, .115)), -.003, .0)
    leather = nb.math('MAXIMUM', spine, corner)
    lcol = nb.mixc(nb.noise(40, 6, .7, seed=5.2), (.13, .065, .035), (.21, .11, .055))
    lcol = nb.mixc(nb.mul(rub, 1.2), lcol, (.34, .24, .16))
    col = nb.mixc(leather, col, lcol)
    rr = nb.mixf(leather, rr, nb.mixf(rub, .42, .7))
    h = nb.mixf(leather, h, nb.mul(nb.noise(300, 3, .6, seed=6.6), .03))
    col = nb.mixc(nb.mul(nb.sub(1, nb.ao(.008)), .5), col, (.03, .025, .02))
    return col, rr, 0.0, h


def headband(nb):
    x, y, z = nb.xyz()
    st = nb.smooth(nb.math('SINE', nb.mul(nb.add(x, z), TAU / .0016)), -.2, .2)
    col = nb.mixc(st, (.55, .10, .07), (.82, .78, .66))
    return nb.mixc(nb.mul(nb.sub(1, nb.ao(.004)), .6), col, (.05, .03, .02)), .7, 0.0, nb.mul(st, .02)


def log_surfaces():
    return {'LogPages': (imagesurf, dict(im=logbook_spread(), rough=.84, grime=.18)),
            'LogEdges': (page_edges, {}), 'LogGutter': (page_edges, dict(sprinkle=False)),
            'LogCloth': (buckram, {}), 'LogBand': (headband, {})}


LOG_X1, LOG_Y = .2385, .1515


def log_top(t, y, side):
    """Height of the open page surface at |x| = t from the gutter. Corners curl up with use."""
    zs = [(.0058, .0076), (.0085, .0108), (.012, .0136), (.017, .0158), (.026, .0173), (.045, .0182), (.08, .0181),
          (.14, .0172), (.20, .0162), (.233, .0155), (.2385, .0148)]
    z = float(np.interp(t, [a for a, _ in zs], [b for _, b in zs]))
    z -= .0011 * (abs(y) / LOG_Y) ** 4 * ease(.01, .05, t)
    c = (t / LOG_X1 + (-y) / LOG_Y - 1.72) / .28
    if c > 0:
        z += (.0042 if side > 0 else .0024) * min(1, c) ** 2
    c2 = (t / LOG_X1 + y / LOG_Y - 1.8) / .2
    if c2 > 0 and side < 0:
        z += .0018 * min(1, c2) ** 2
    return z


def shift_logbook():
    p = Prop('ShiftLogbook', 'floor', texture_set='ShiftLogbook')
    p.tri_limit = 1501
    p.notes[''] = 'Origin at the centre of the open book on the desk. Spine runs along Y. Readable from -Y.'
    b = p.bm()
    ZB = .0031
    xs = [.0058, .0085, .012, .017, .026, .045, .08, .125, .17, .205, .2265, .2367, .2385]
    ys = [-LOG_Y, -LOG_Y + .0018] + list(np.linspace(-LOG_Y, LOG_Y, 9))[1:-1] + [LOG_Y - .0018, LOG_Y]

    def fore(t, y):
        rr = .0065
        dy = abs(y) - (LOG_Y - rr)
        if dy > 0 and t > LOG_X1 - rr:
            return min(t, LOG_X1 - rr + math.sqrt(max(rr * rr - dy * dy, 0)))
        return t
    I, J = len(xs) - 1, len(ys) - 1
    for side in (-1, 1):
        T, Bt, top_of = {}, {}, {}
        for i, t in enumerate(xs):
            for j, y in enumerate(ys):
                tt = fore(t, y) if i == I else t
                soft = .0009 if (i == I or j in (0, J)) else 0.0
                T[i, j] = b.verts.new((side * tt, y, log_top(tt, y, side) - soft))
                Bt[i, j] = b.verts.new((side * tt, y, ZB if i else .0046))
                top_of[T[i, j]] = 1.0
                top_of[Bt[i, j]] = 0.0
        groups = {'top': [], 'wx': [], 'wy': [], 'gut': [], 'bot': []}
        for i in range(I):
            for j in range(J):
                groups['top'].append(b.faces.new((T[i, j], T[i + 1, j], T[i + 1, j + 1], T[i, j + 1])))
        for i in range(I):
            groups['wx'].append(b.faces.new((Bt[i + 1, 0], Bt[i, 0], T[i, 0], T[i + 1, 0])))
            groups['wx'].append(b.faces.new((Bt[i, J], Bt[i + 1, J], T[i + 1, J], T[i, J])))
        for j in range(J):
            groups['wy'].append(b.faces.new((Bt[I, j], Bt[I, j + 1], T[I, j + 1], T[I, j])))
            groups['gut'].append(b.faces.new((Bt[0, j + 1], Bt[0, j], T[0, j], T[0, j + 1])))
        ring = [Bt[i, 0] for i in range(I + 1)] + [Bt[I, j] for j in range(1, J + 1)] + \
               [Bt[i, J] for i in range(I - 1, -1, -1)] + [Bt[0, j] for j in range(J - 1, 0, -1)]
        groups['bot'].append(b.faces.new(ring))
        allf = [f for fs in groups.values() for f in fs]
        bmesh.ops.recalc_face_normals(b, faces=allf)
        b.normal_update()
        if sum(f.normal.z for f in groups['top']) < 0:
            bmesh.ops.reverse_faces(b, faces=allf)
        for f in allf:
            f.smooth = True
        b.normal_update()
        p._finish_faces(groups['top'], 'LogPages')
        p._finish_faces(groups['wx'] + groups['wy'], 'LogEdges')
        p._finish_faces(groups['gut'], 'LogGutter')
        p._finish_faces(groups['bot'], 'LogCloth')
        set_uvs(p, groups['top'], lambda f, v: ((v.co.x + .24) / .48, (v.co.y + .15) / .30))
        set_uvs(p, groups['wx'], lambda f, v: (abs(v.co.x), top_of[v]))
        set_uvs(p, groups['wy'] + groups['gut'], lambda f, v: (v.co.y, top_of[v]))
    # The fold between the two blocks.
    p.quad('LogGutter', .0118, .303, (0, 0, .0058), rot=(-math.pi / 2, 0, 0), grid=(2, 4),
           bend=lambda x, z: .0012 * (1 - (x / .0059) ** 2))
    # Cloth boards with leather quarter spine and corners; the spine strip under the fold.
    for s in (-1, 1):
        p.box('LogCloth', (.2345, .312, .0029), (s * .1255, 0, .00145), bevel=.0011, seg=2)
    p.box('LogCloth', (.020, .312, .0036), (0, 0, .0018), bevel=.0014, seg=2)
    for yy in (-.1525, .1525):
        p.cyl('LogBand', .0021, .0125, (0, yy, .0058), axis='X', seg=8, bevel=0)
    p.views = [(0, 52), (-35, 24), (60, 14)]
    p.detail = ((.18, -.11, .015), .14, -25, 30)
    return p


@cached
def pencil_stamp():
    W, H = 2048, 384
    a = text_raster(W, H, [('EXCHEQUER  No. 2  HB', 1180, 111, 30, gill(), 0, 0, 'CENTER'),
                           ('MADE IN ENGLAND', 560, 111, 22, FONT, 0, 0, 'CENTER')])
    a *= sm(fnoise(H, W, 1.2, 91), .25, .5)
    return to_bpy('PencilStamp', a, 'Non-Color')


def pencil_paint(nb, im):
    """Gloss oxblood lacquer over cedar, gold stamp, corners worn through, a grip polish near the point."""
    x, y, z = nb.xyz()
    base = (.25, .032, .026)
    n = nb.noise(30, 4, .6)
    col = nb.mixc(n, [c * .85 for c in base], base)
    gold = nb.n('ShaderNodeSeparateColor', 0, Color=nb.img(im))
    col = nb.mixc(gold, col, (.56, .40, .14))
    met = nb.mul(gold, .9)
    wear = nb.smooth(nb.add(nb.mul(nb.edge(.0007, .02, .3), 1.0), nb.mul(nb.noise(120, 6, .7, seed=3.3), .6)), .72, .9)
    grip = nb.smooth(x, .010, .036)
    wear = nb.math('MINIMUM', nb.add(wear, nb.mul(grip, nb.smooth(nb.noise(90, 5, .65, seed=4.4), .45, .7))), 1.0)
    col = nb.mixc(wear, col, (.58, .38, .22))
    rr = nb.mixf(wear, nb.add(.22, nb.mul(n, .08)), .6)
    met = nb.mixf(wear, met, 0.0)
    teeth = nb.mul(nb.smooth(x, -.060, -.068), nb.smooth(nb.noise(200, 3, .6, seed=5.5), .5, .62))
    col = nb.mixc(teeth, col, (.50, .32, .19))
    h = nb.add(nb.mul(wear, -.03), nb.mul(teeth, -.08))
    return col, rr, met, h


def cedar(nb, end=False):
    x, y, z = nb.xyz()
    if end:
        r = nb.math('SQRT', nb.add(nb.mul(y, y), nb.mul(nb.sub(z, .00345), nb.sub(z, .00345))))
        rings = nb.math('SINE', nb.mul(r, TAU / .0009))
        col = nb.mixc(nb.smooth(rings, -.5, .5), (.50, .30, .16), (.62, .40, .22))
        lead = nb.smooth(r, .00115, .00095)
        col = nb.mixc(lead, col, (.06, .06, .065))
        return col, nb.mixf(lead, .8, .45), 0.0, nb.mul(rings, .01)
    grain = nb.n('ShaderNodeTexWave', 'Fac', Vector=nb.co(), Scale=900, Distortion=3, Detail=3,
                 _wave_type='BANDS', _bands_direction='X')
    cut = nb.smooth(nb.noise(220, 2, .5, stretch=(.2, 1, 1), seed=2.8), .3, .7)
    col = nb.mixc(nb.mul(grain, .5), (.66, .45, .27), (.55, .35, .19))
    col = nb.mixc(nb.mul(cut, .25), col, (.74, .56, .38))
    smudge = nb.smooth(x, .055, .068)
    col = nb.mixc(nb.mul(smudge, .7), col, (.16, .15, .15))
    return col, nb.mixf(smudge, .78, .45), 0.0, nb.add(nb.mul(grain, .02), nb.mul(cut, .02))


def pencil_surfaces():
    return {'PencilPaint': (pencil_paint, dict(im=pencil_stamp())), 'PencilWood': (cedar, {}),
            'PencilEnd': (cedar, dict(end=True)),
            'PencilLead': (metal, dict(base=(.10, .10, .11), rough=.38, tarnish=.2, grime=.2))}


def pencil():
    p = Prop('Pencil', 'floor', texture_set='Pencil')
    p.tri_limit = 1501
    p.notes[''] = 'Lies on a flat of its hex; origin under the middle of the pencil on the desk. Point toward +X.'
    R = .00398
    prof = chamfer([(R * math.cos(TAU * i / 6), R * math.sin(TAU * i / 6)) for i in range(6)], .00055)
    rho = [math.hypot(a, c) for a, c in prof]
    ang = [math.atan2(c, a) for a, c in prof]
    zc = R * math.cos(math.pi / 6)
    X0, XS, XT = -.071, .041, .069          # back end, start of the knife cut, point
    cone_r = lambda x: max(0.0, (XT - x) / (XT - XS) * R * 1.02)
    facet = lambda x, a: 1 - .07 * abs(math.sin(3.5 * a + 1.3 + 40 * x))
    xs_ = [X0, X0 + .0012, XS - .002] + list(np.linspace(XS, XS + .013, 6)) + [.058, .0625, .0655, .0675, .0686, XT]
    rings, kinds = [], []
    for x in xs_:
        ring, kk = [], []
        for r0, an in zip(rho, ang):
            if x < XS:
                rr, kind = r0, 'p'
            else:
                rc = cone_r(x) * facet(x, an)
                rr = min(r0, rc)
                kind = 'p' if rc >= r0 - 1e-7 else ('w' if rc > .00105 else 'l')
            if x >= .0655:
                rr = min(rr, .00105 * (XT - x) / (XT - .0655) + .00012)
                kind = 'l'
            if x == X0:
                rr = r0 * .985
            ring.append((x, rr * math.cos(an), zc + rr * math.sin(an)))
            kk.append(kind)
        rings.append(ring)
        kinds.append(kk)
    b = p.bm()
    V = [[b.verts.new(q) for q in R_] for R_ in rings]
    n = len(prof)
    groups = {'PencilPaint': [], 'PencilWood': [], 'PencilLead': []}
    corner = {}
    for i in range(len(rings) - 1):
        for j in range(n):
            j2 = (j + 1) % n
            f = b.faces.new((V[i][j], V[i][j2], V[i + 1][j2], V[i + 1][j]))
            ks = {kinds[i][j], kinds[i][j2], kinds[i + 1][j], kinds[i + 1][j2]}
            s = 'PencilLead' if ks == {'l'} or (ks <= {'l', 'w'} and i >= len(rings) - 4) else (
                'PencilPaint' if ks == {'p'} else 'PencilWood')
            groups[s].append(f)
            corner[f] = {V[i][j]: j, V[i][j2]: (n if j2 == 0 else j2), V[i + 1][j2]: (n if j2 == 0 else j2), V[i + 1][j]: j}
    tip = b.verts.new((XT + .0003, 0, zc))
    groups['PencilLead'] += [b.faces.new((V[-1][j], V[-1][(j + 1) % n], tip)) for j in range(n)]
    end = b.faces.new(V[0][::-1])
    allf = [f for fs in groups.values() for f in fs] + [end]
    bmesh.ops.recalc_face_normals(b, faces=allf)
    for f in allf:
        f.smooth = True
    b.normal_update()
    for s, fs in groups.items():
        p._finish_faces(fs, s)
    p._finish_faces([end], 'PencilEnd')
    # Paint: u along the length, v around (reversed so the stamp reads from outside).
    set_uvs(p, groups['PencilPaint'], lambda f, v: ((v.co.x - X0) / (XT - X0), 1 - corner[f][v] / n))
    p.views = [(0, 40), (-60, 25), (110, 30)]
    p.detail = ((.055, 0, .004), .03, -30, 25)
    return p


# ====================================================================== 5. tea shelf
def lattice(a, x0, x1, y0, y1, step, w):
    for x in np.arange(x0, x1, step):
        for y in np.arange(y0, y1, step):
            q = [(x, y - step / 2), (x + step / 2, y), (x, y + step / 2), (x - step / 2, y)]
            for i in range(4):
                draw_line(a, q[i], q[(i + 1) % 4], w)


@cached
def teatin_print():
    """HIGHGATE TEA: dark green lacquer, gold lattice and lettering. Wrap u: left, front, right, back."""
    W, H = 2048, 640
    green, gold = np.array([.035, .11, .065]), (.70, .52, .19)
    c = np.ones((H, W, 3)) * green
    c *= (.88 + .12 * fnoise(H, W, 1.8, 991))[..., None]
    g = np.zeros((H, W))
    for y in (22, 38, H - 38, H - 22):
        draw_line(g, (0, y), (W, y), 5 if y in (22, H - 22) else 2.5)
    for k in (0, 2, 3):
        lattice(g, k * 512 + 40, k * 512 + 480, 90, H - 70, 52, 2.4)
    frame = np.zeros((H, W))
    frame[70:H - 70, 536:1000] = 1
    c = ink(c, frame, (.025, .075, .045), 1)
    x0, x1 = 536, 1000
    for d in (0, 12):
        for a_, b_ in (((x0 + d, 70 + d), (x1 - d, 70 + d)), ((x1 - d, 70 + d), (x1 - d, H - 70 - d)),
                       ((x1 - d, H - 70 - d), (x0 + d, H - 70 - d)), ((x0 + d, H - 70 - d), (x0 + d, 70 + d))):
            draw_line(g, a_, b_, 3 if d == 0 else 1.6)
    txt = [('HIGHGATE', 768, 150, 46, gill(), 0, 0, 'CENTER'), ('TEA', 768, 290, 150, gill(), 0, 0, 'CENTER'),
           ('FINE CEYLON BLEND', 768, 420, 30, gill(False), 0, 0, 'CENTER'), ('1/4 LB. NET', 768, 495, 34, gill(), 0, 0, 'CENTER'),
           ('HIGHGATE', 256, 320, 40, gill(), 90, 0, 'CENTER'), ('HIGHGATE', 1280, 320, 40, gill(), 90, 0, 'CENTER'),
           ('HIGHGATE TEA CO. LTD.', 1792, 250, 28, gill(), 0, 0, 'CENTER'), ('LONDON  E.C.3', 1792, 300, 24, gill(False), 0, 0, 'CENTER'),
           ('KEEP DRY', 1792, 390, 22, gill(False), 0, 0, 'CENTER')]
    c = ink(c, np.maximum(g, text_raster(W, H, txt)), gold, .92)
    c[:, :6] = .55           # the lap seam: a sliver of bare tinplate, then a dark lap edge
    c[:, W - 4:] = .12
    return to_bpy('TeaTinWrap', c)


@cached
def teatin_lid():
    n = 1024
    c = np.ones((n, n, 3)) * np.array([.035, .11, .065])
    c *= (.88 + .12 * fnoise(n, n, 1.8, 992))[..., None]
    g = np.zeros((n, n))
    for d in (40, 58, 140):
        box = [(d, d), (n - d, d), (n - d, n - d), (d, n - d)]
        for i in range(4):
            draw_line(g, box[i], box[i - 1], 6 if d == 40 else 3)
    lattice(g, 170, n - 160, 170, n - 160, 60, 2.2)
    plate = np.zeros((n, n))
    plate[380:644, 230:794] = 1
    c = ink(c, plate, (.03, .085, .05), 1)
    g[380:644, 230:794] = 0
    g = np.maximum(g, text_raster(n, n, [('HIGHGATE', n / 2, 470, 70, gill(), 0, 0, 'CENTER'),
                                         ('TEA', n / 2, 570, 66, gill(), 0, 0, 'CENTER')]))
    return to_bpy('TeaTinLid', ink(c, g, (.70, .52, .19), .92))


@cached
def caddy_print():
    """MAYFIELD tea caddy: post-office red, cream band, gold rules. u = 0 at the back."""
    W, H = 2048, 800
    red, cream, gold = np.array([.36, .055, .04]), (.82, .74, .55), (.70, .52, .2)
    c = np.ones((H, W, 3)) * red
    c *= (.88 + .12 * fnoise(H, W, 1.8, 993))[..., None]
    bandm = np.zeros((H, W))
    bandm[250:540] = 1
    c = ink(c, bandm, cream, .96)
    g = np.zeros((H, W))
    for y in (30, 48, 236, 554, H - 48, H - 30):
        draw_line(g, (0, y), (W, y), 4 if y in (30, H - 30, 236, 554) else 2)
    c = ink(c, g, gold, .9)
    txt = text_raster(W, H, [('MAYFIELD', 1024, 360, 120, gill(), 0, 0, 'CENTER'),
                             ('FINEST TEA', 1024, 470, 46, gill(False), 0, 0, 'CENTER'),
                             ('BY APPOINTMENT', 512, 400, 26, gill(False), 0, 0, 'CENTER'),
                             ('BLENDED IN ENGLAND', 1536, 400, 26, gill(False), 0, 0, 'CENTER')])
    c = ink(c, txt, red * 1.1, .95)
    low = text_raster(W, H, [('PURE INDIAN & CEYLON', 1024, 640, 34, gill(), 0, 0, 'CENTER'),
                             ('1/2 LB. NET', 1024, 700, 30, gill(False), 0, 0, 'CENTER'),
                             ('MAYFIELD & CO.  BRISTOL', 1024, 140, 30, gill(False), 0, 0, 'CENTER')])
    c = ink(c, low, cream, .9)
    c[:, :5] = .55
    c[:, W - 4:] = .12
    return to_bpy('CaddyWrap', c)


@cached
def caddy_lid():
    n = 1024
    c = np.ones((n, n, 3)) * np.array([.36, .055, .04])
    yy, xx = np.mgrid[:n, :n]
    r = np.hypot(xx - n / 2, yy - n / 2) / (n / 2)
    g = sm(1 - np.abs(r - .62) / .012, 0, 1) + sm(1 - np.abs(r - .58) / .006, 0, 1)
    c = ink(c, np.clip(g, 0, 1), (.70, .52, .2), .9)
    c = ink(c, sm(.555 - r, 0, .01), (.82, .74, .55), .95)
    c = ink(c, text_raster(n, n, [('MAYFIELD', n / 2, n / 2 - 20, 92, gill(), 0, 0, 'CENTER'),
                                  ('TEA', n / 2, n / 2 + 80, 62, gill(), 0, 0, 'CENTER')]), (.36, .055, .04), .95)
    return to_bpy('CaddyLid', c)


def tartan_img(h, w, seed, base=(.42, .045, .04)):
    yy, xx = np.mgrid[0:h, 0:w]
    c = np.ones((h, w, 3)) * np.array(base)
    for per, wd, col, k in ((128, 34, (.03, .085, .05), .75), (128, 7, (.80, .66, .26), .65), (64, 5, (.03, .03, .05), .55),
                            (128, 3, (.85, .82, .72), .4)):
        mx = (((xx + 17) % per) < wd).astype(float)
        my = (((yy + 17) % per) < wd).astype(float)
        c = ink(c, np.clip(mx * .5 + my * .5, 0, 1), col, k)
    twill = ((xx + yy) % 4 < 2).astype(float) * .06
    return c * (.92 + .08 * fnoise(h, w, 1.5, seed))[..., None] * (1 - twill)[..., None]


@cached
def biscuit_side():
    W, H = 2048, 512
    c = tartan_img(H, W, 994)
    g = np.zeros((H, W))
    for y in (16, 30, H - 30, H - 16):
        draw_line(g, (0, y), (W, y), 4 if y in (16, H - 16) else 2)
    c = ink(c, g, (.72, .55, .2), .9)
    c[:, :5] = .55
    return to_bpy('BiscSide', c)


@cached
def biscuit_lid():
    n = 1024
    c = tartan_img(n, n, 995)
    yy, xx = np.mgrid[0:n, 0:n]
    d = np.hypot((xx - n / 2) / (n * .33), (yy - n / 2) / (n * .23))
    c = ink(c, sm(1 - d, 0, .015), (.84, .78, .60), 1)
    c = ink(c, sm(1 - np.abs(d - 1.0) / .02, 0, 1), (.72, .55, .2), 1)
    c = ink(c, sm(1 - np.abs(d - .93) / .008, 0, 1), (.42, .045, .04), 1)
    r = np.hypot(xx - n / 2, yy - n / 2) / (n / 2)
    c = ink(c, sm(1 - np.abs(r - .93) / .012, 0, 1), (.72, .55, .2), .9)
    bod = r'C:\Windows\Fonts\BOD_B.TTF' if os.path.isfile(r'C:\Windows\Fonts\BOD_B.TTF') else FONTB
    c = ink(c, text_raster(n, n, [('McKAY & SONS', n / 2, n / 2 - 92, 44, bod, 0, 0, 'CENTER'),
                                  ('ASSORTED', n / 2, n / 2 - 10, 78, bod, 0, 0, 'CENTER'),
                                  ('BISCUITS', n / 2, n / 2 + 70, 78, bod, 0, 0, 'CENTER'),
                                  ('EDINBURGH', n / 2, n / 2 + 140, 30, gill(False), 0, 0, 'CENTER')]), (.36, .04, .035), .92)
    return to_bpy('BiscLid', c)


def tinplate(nb, im, fade=.35, ext='REPEAT', lid=False):
    """Lithographed tinplate: lacquer gloss, sun-faded print, rubbed edges through to tin, rust, dust."""
    x, y, z = nb.xyz()
    col = nb.img(im, ext=ext)
    big = nb.noise(6, 5, .6, seed=2.4)
    fine = nb.noise(160, 3, .6, seed=1.7)
    nz = nb.nrm()
    expo = nb.add(nb.mul(nb.smooth(nz[1], .1, -.9), .55), nb.mul(nb.smooth(nz[2], .3, .95), .9))
    f = nb.math('MINIMUM', nb.mul(nb.mul(expo, fade), nb.smooth(big, .15, .85, .6, 1.3)), .8)
    col = nb.mixc(f, col, nb.mixc(.6, col, (.60, .56, .48)))
    tin = (.62, .61, .58)
    scr = nb.math('MAXIMUM', nb.smooth(nb.noise(95, 2, .5, stretch=(1, 1, 10), seed=3.3), .77, .80),
                  nb.smooth(nb.noise(95, 2, .5, stretch=(10, 10, 1), seed=3.9), .78, .81))
    rub = nb.smooth(nb.add(nb.mul(nb.edge(.0025, .02, .22), .85), nb.mul(nb.noise(30, 6, .7, seed=5.1), .55)), .62, .85)
    bare = nb.math('MAXIMUM', scr, rub)
    col = nb.mixc(bare, col, tin)
    met = bare
    rr = nb.mixf(bare, nb.add(.26, nb.mul(fine, .1)), .28)
    rust = nb.mul(nb.smooth(nb.noise(22, 8, .72, seed=6.2), .64, .72), nb.add(rub, nb.mul(nb.smooth(z, .012, .0), .8)))
    rust = nb.math('MINIMUM', rust, 1.0)
    col = nb.mixc(rust, col, nb.mixc(nb.noise(60, 4, .6), (.25, .11, .045), (.40, .20, .08)))
    rr = nb.mixf(rust, rr, .9)
    met = nb.mixf(rust, met, 0.0)
    col, rr, d = dust(nb, col, rr, .35 if lid else .2, (.42, .39, .34))
    met = nb.mixf(d, met, 0.0)
    col = nb.mixc(nb.mul(nb.sub(1, nb.ao(.01)), .55), col, (.05, .04, .03))
    return col, rr, met, nb.add(nb.mul(scr, -.02), nb.add(nb.mul(rust, .035), nb.mul(fine, .006)))


TIN_METAL = {'TinBare': (metal, dict(base=(.58, .57, .54), rough=.36, tarnish=.7, rust=.3, grime=.7)),
             'TinGold': (metal, dict(base=(.62, .46, .20), rough=.30, tarnish=.6, rust=.1, grime=.6))}


def teatin_surfaces():
    return {'TeaWrap': (tinplate, dict(im=teatin_print())), 'TeaLidTop': (tinplate, dict(im=teatin_lid(), ext='EXTEND', lid=True, fade=.22)),
            'TeaLidSide': (tinplate, dict(im=teatin_print(), fade=.45)), **TIN_METAL}


def caddy_surfaces():
    return {'CaddyWrap': (tinplate, dict(im=caddy_print(), fade=.45)),
            'CaddyLidTop': (tinplate, dict(im=caddy_lid(), ext='EXTEND', lid=True, fade=.28)), **TIN_METAL}


def biscuit_surfaces():
    return {'BiscWrap': (tinplate, dict(im=biscuit_side(), fade=.3)),
            'BiscLidTop': (tinplate, dict(im=biscuit_lid(), ext='EXTEND', lid=True, fade=.28)), **TIN_METAL}


def ring_pts(shape, d, k):
    """Closed outline offset outward by d, CCW: ('round', r) starts at the back (+Y); ('square', w,
    corner) starts at the middle of the back-left corner (k must be 4 * (5 + side points))."""
    if shape[0] == 'round':
        r = shape[1] + d
        return [(r * math.cos(TAU * i / k + math.pi / 2), r * math.sin(TAU * i / k + math.pi / 2)) for i in range(k)]
    return rsquare(shape[1] + 2 * d, shape[2] + d, 5, k // 4 - 5)


def tin(p, shape, k, H, lid_h, wrap, lid_top, lid_side, rows, dents=()):
    """Body with a rolled base seam, slip lid with rolled edges and a raised top panel. rows: heights of
    the plain body rings (dents need vertices)."""
    Rb = lambda d, z: [(x, y, z) for x, y in ring_pts(shape, d, k)]
    base = ring_pts(shape, 0, k)
    L = [0.0]
    for a, b in zip(base, base[1:]):
        L.append(L[-1] + math.dist(a, b))
    per = L[-1] + math.dist(base[-1], base[0])
    us = [x / per for x in L]
    body = [(.0004, 0), (.0012, .0012), (.0013, .0032), (0, .0047)] + [(0, z) for z in rows] + [(0, H - lid_h + .002)]
    vz0, vz1 = .0047, H - lid_h
    band(p, [Rb(d, z) for d, z in body], ['TinBare'] * 3 + [wrap] * len(body), us,
         [min(1, max(0, (z - vz0) / (vz1 - vz0))) for _, z in body])
    fan(p, 'TinBare', Rb(.0004, 0)[::-1], (0, 0, .0006))
    zl = H - lid_h
    lid = [(-.0001, zl - .0003), (.0009, zl - .0010), (.0018, zl - .0002), (.0019, zl + .0012), (.0012, zl + .0022),
           (.0012, (zl + H) / 2), (.0012, H - .0022), (.0006, H - .0006), (-.0012, H), (-.0040, H - .0002)]
    band(p, [Rb(d, z) for d, z in lid], ['TinGold'] * 4 + [lid_side] * 2 + ['TinGold'] * 3, us,
         [.86 + .14 * (z - zl) / lid_h for _, z in lid])
    span = 2 * shape[1] if shape[0] == 'round' else shape[1]
    top = [(-.0040, H - .0002), (-.0075, H - .0004), (-.0092, H + .0006), (-.0105, H + .0010)]
    trings = [Rb(d, z) for d, z in top]
    tf = band(p, trings, lid_top) + fan(p, lid_top, trings[-1], (0, 0, H + .0011))
    set_uvs(p, tf, lambda f, v: (v.co.x / span + .5, v.co.y / span + .5))
    for c, r, d_, ax in dents:
        p.dent(c, r, d_, ax)


def tea_tin():
    p = Prop('TeaTin', 'floor', texture_set='TeaTin')
    p.tri_limit = 1501
    p.notes[''] = 'Origin at the centre of the base on the shelf. Lettered face toward -Y.'
    tin(p, ('square', .085, .0095), 32, .13, .026, 'TeaWrap', 'TeaLidTop', 'TeaLidSide', (.016, .035, .055, .075, .092),
        dents=[((.0425, -.012, .046), .022, .0042, (-1, 0, 0)), ((-.018, -.0425, .021), .016, .0026, (0, 1, 0)),
               ((.03, .0435, .118), .014, .002, (0, -1, 0))])
    p.views = [(-18, 10), (-62, 22), (140, 18)]
    p.detail = ((0, -.03, .10), .07, -35, 22)
    return p


def tea_caddy():
    p = Prop('TeaCaddy', 'floor', texture_set='TeaCaddy')
    p.tri_limit = 1501
    p.notes[''] = 'MAYFIELD tea caddy. Origin at the centre of the base on the shelf. Name toward -Y.'
    tin(p, ('round', .045), 32, .11, .022, 'CaddyWrap', 'CaddyLidTop', 'CaddyWrap', (.016, .035, .055, .072),
        dents=[((.030, -.034, .062), .02, .0035, None), ((-.035, .028, .025), .016, .0025, None)])
    p.views = [(0, 10), (-55, 25), (140, 18)]
    p.detail = ((0, -.03, .085), .07, -30, 24)
    return p


def biscuit_tin():
    p = Prop('BiscuitTin', 'floor', texture_set='BiscuitTin')
    p.tri_limit = 1501
    p.notes[''] = 'Origin at the centre of the base on the shelf.'
    tin(p, ('round', .11), 36, .075, .02, 'BiscWrap', 'BiscLidTop', 'BiscWrap', (.016, .032, .046),
        dents=[((.07, -.075, .075), .03, .0035, (0, 0, -1)), ((-.09, -.062, .03), .025, .0035, None)])
    p.views = [(0, 18), (-50, 35), (150, 20)]
    p.detail = ((.06, -.07, .06), .09, -25, 30)
    return p


def enamel_mug(nb, inside=False):
    """White enamel on pressed steel, navy rim, chipped to black iron with rust halos; tea-stained inside."""
    x, y, z = nb.xyz()
    rim = nb.smooth(z, .0895, .0915)
    col, rr, met, h = enamel(nb, (.82, .81, .76), chips=.55)
    ncol, nrr, _, nh = enamel(nb, (.035, .06, .16), chips=.9)
    col = nb.mixc(rim, col, ncol)
    if inside:
        tide = 0.0
        for zc in (.055, .040, .026):
            wob = nb.add(zc, nb.mul(nb.sub(nb.noise(25, 3, .6, seed=zc * 90), .5), .005))
            tide = nb.math('MAXIMUM', tide, nb.smooth(nb.math('ABSOLUTE', nb.sub(z, wob)), .002, .0004))
        film = nb.mul(nb.smooth(z, .03, .004), nb.smooth(nb.noise(10, 5, .6, seed=8.4), .2, .7, .6, 1.0))
        st = nb.math('MINIMUM', nb.add(tide, film), 1.0)
        col = nb.mixc(nb.mul(st, .85), col, (.30, .16, .06))
        rr = nb.mixf(st, rr, .45)
    return col, rr, met, h


def shelf_surfaces():
    return {'EnamelMug': (enamel_mug, {}), 'EnamelInside': (enamel_mug, dict(inside=True)),
            'SpoonEPNS': (metal, dict(base=(.66, .65, .62), rough=.24, tarnish=.85, grime=.7)),
            'MugRivet': (metal, dict(base=(.10, .10, .10), rough=.5, rust=.4, grime=.6))}


def shelf_mug():
    p = Prop('ShelfMug', 'floor', texture_set='ShelfMug')
    p.tri_limit = 1501
    p.notes[''] = ('Enamel tin mug with a teaspoon left in it. Origin at the centre of the base on the shelf. '
                   'Handle on +X.')
    outer = [(0, .0024), (.0335, .0024), (.0372, .0011), (.0392, .0), (.0403, .0018), (.0405, .0065), (.0410, .045),
             (.0415, .0885), (.0428, .0918), (.0437, .0942), (.0431, .0961), (.0416, .0966), (.0405, .0956)]
    inner = [(.0405, .0956), (.0402, .0915), (.0397, .045), (.0391, .0075), (.0372, .0036), (0, .0034)]
    p.lathe('EnamelMug', outer, seg=28)
    p.lathe('EnamelInside', inner, seg=28)
    path = [(.0408, 0, .0815), (.0505, 0, .0832), (.0590, 0, .0790), (.0640, 0, .0690), (.0652, 0, .0540),
            (.0630, 0, .0405), (.0565, 0, .0318), (.0475, 0, .0290), (.0410, 0, .0298)]
    ell = [(math.cos(TAU * j / 8), math.sin(TAU * j / 8)) for j in range(8)]
    rail(p, 'EnamelMug', catmull(path, 2), lambda i: [(.0017 * a, .0062 * c) for a, c in ell], ref=(0, 1, 0))
    for q in (path[0], path[-1]):
        p.lathe('MugRivet', [(.0026, 0), (.0022, .0012), (0, .0016)], (.0399, 0, q[2]), rot=(0, -math.pi / 2, 0), seg=8)
    # Teaspoon: bowl at the bottom, stem leaning on the back-left rim, handle out over the edge.
    B0 = Vector((.012, -.012, .022))
    C = Vector((.041 * math.cos(math.radians(139)), .041 * math.sin(math.radians(139)), .0974))
    d = (C - B0).normalized()
    side = d.cross(Vector((0, 0, 1))).normalized()
    up = side.cross(d).normalized()
    L = (C - B0).length
    ts = [.018, .03, .055, L - .012, L, L + .010, L + .02, L + .029, L + .035, L + .038]
    widths = [.0026, .0022, .0026, .0033, .0036, .0046, .0058, .0060, .0050, .0026]
    rail(p, 'SpoonEPNS', [tuple(B0 + d * t) for t in ts],
         lambda i: [(.0008 * a, widths[i] * c) for a, c in ell], ref=tuple(side), caps=(False, True))
    bowl = p.lathe('SpoonEPNS', [(0, -.0026), (.007, -.0021), (.0115, -.0006), (.0125, .0004), (.0105, .0001),
                                 (.006, -.0011), (0, -.0016)], seg=12)
    Mb = Matrix.Translation(B0) @ Matrix((side, d, up)).transposed().to_4x4() @ Matrix.Diagonal((1.0, 1.65, 1.0, 1.0))
    bmesh.ops.transform(p.bm(), matrix=Mb, verts=list({v for f in bowl for v in f.verts}))
    p.bm().normal_update()
    p.views = [(0, 14), (-50, 34), (130, 26)]
    p.detail = ((-.02, .0, .085), .07, -40, 40)
    return p


# ====================================================================== 6. work jacket colour
def drill_b(nb, trim=False, faded=False, lift=1.0):
    """Batch 1 drill lifted to a worn navy blue-grey (about 1.4x the old map in sRGB). AO at half
    strength so the folds still read under game lighting."""
    uv = nb.n('ShaderNodeUVMap', 'UV', _uv_map='Design')
    u, v, _ = nb.xyz(uv)
    fibre = nb.noise(260, 2, .58, stretch=(1, 2, .6))
    grain = nb.noise(16, 6, .65, seed=3.4)
    L = lift
    fabric = nb.mixc(grain, (.046 * L, .055 * L, .078 * L), (.090 * L, .104 * L, .136 * L))
    seam = nb.rgb((.17, .19, .19))
    height = nb.mul(fibre, .11)
    if trim:
        def edge(t):
            return nb.math('MINIMUM', t, nb.sub(1, t))

        def stitch(a, b):
            thread = nb.smooth(nb.math('ABSOLUTE', nb.sub(edge(a), .048)), .012, .003)
            return nb.mul(thread, nb.smooth(nb.math('SINE', nb.mul(b, TAU * 20)), -.6, -.1))
        thread = nb.math('MAXIMUM', stitch(u, v), stitch(v, u))
        fabric = nb.mixc(thread, fabric, seam)
        height = nb.add(height, nb.mul(thread, .25))
    fade = nb.smooth(nb.add(nb.mul(nb.edge(.004), .8), grain), .66, 1.2)
    if faded:
        fade = nb.add(fade, nb.mul(nb.smooth(fibre, .5, .7), .55))
    fabric = nb.mixc(fade, fabric, (.17 * L, .18 * L, .19 * L))
    grime = nb.mul(nb.smooth(nb.xyz()[2], -.43, -.76),
                   nb.smooth(nb.noise(22, 5, .7, stretch=(1, 1, .3)), .48, .72, 0, .45))
    fabric = nb.mixc(grime, fabric, (.075, .058, .036))
    ao = nb.add(.5, nb.mul(nb.ao(.028), .5))
    return (nb.mixc(ao, (.012, .015, .02), fabric), nb.mixf(fibre, .74, .94), 0, height)


JACKET_LIFT = 1.0


def jacket_surfaces_b():
    old = jacket_surfaces()
    return {k: ((drill_b, dict(v[1], lift=JACKET_LIFT)) if v[0] is drill else v) for k, v in old.items()}


# ====================================================================== kit
SURF_W = {'Lining': .10, 'Back': .15, 'Topstitch': 1.18,                     # batch 1 jacket, unchanged
          'LogPages': 2.1, 'LogCloth': .9, 'LogGutter': 1.1, 'LogEdges': 1.0,
          'ChairUnder': .2, 'ChairPan': .35, 'ChairShell': .8,
          'MugInside': .8, 'MugTea': .6, 'EnamelInside': .7,
          'TeaWrap': 1.25, 'CaddyWrap': 1.25, 'BiscWrap': 1.1, 'TeaLidTop': 1.1, 'CaddyLidTop': 1.1, 'BiscLidTop': 1.2,
          'TinBare': .5, 'PencilPaint': 1.2, 'LampEnamel': .8, 'LampBulb': 1.0, 'LampSpring': 3.0}

BUILDERS = [(operator_chair, chair_surfaces), (desk_lamp, lamp_surfaces), (operator_mug, mug_surfaces),
            (shift_logbook, log_surfaces), (pencil, pencil_surfaces), (shelf_mug, shelf_surfaces),
            (biscuit_tin, biscuit_surfaces), (tea_caddy, caddy_surfaces), (tea_tin, teatin_surfaces),
            (work_jacket, jacket_surfaces_b)]


def main_b():
    builders = BUILDERS
    if '--only' in ARGS:
        wanted = ARGS[ARGS.index('--only') + 1].split(',')
        builders = [(f, s) for f, s in builders if f.__name__ in wanted or
                    ''.join(w.title() for w in f.__name__.split('_')) in wanted]
    props = [f() for f, _ in builders]
    if '--review-only' in ARGS:
        return review_export('F2_Room1_HQ_B', props)
    for prop in props:
        prop.tri_limit = prop.tri_limit or 5000
    specs = {}
    if '--shape' not in ARGS:
        for _, s in builders:
            specs.update(s())
    else:
        specs = {n: (flat, dict(c=(.5, .5, .5))) for p in props for slots in p.slots.values() for n in slots}
    run_kit('F2_Room1_HQ_B', props, specs)


if not os.environ.get('BW_NOMAIN'):
    main_b()
