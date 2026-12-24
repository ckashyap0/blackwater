"""Three new shapes for the filter stand (B4), flat materials only: Chinmay picks one, then that one is painted.

Built in STUDS, front is -Y, stands on z = 0. Same fixed points as f3_pedestal.py: wheel middle (0, -1.05, 3.4), wheel 1.65 across,
pointer slides .60 from OPEN (4.96) to SHUT (4.36), footprint 1.5 x 1.95, height under 5.4.
  python art/hq/assemble.py art/hq/kits/f3_stands_abc.py <out.py>
  BW_NOMAIN= blender -b --factory-startup --python <out.py> -- <folder> --shape [--look] [--quick]
A: fluted column, round drum, arched scale.  B: trumpet foot, globe, scale between two rods.  C: square panelled casting, arched case.
Photos behind them: tasks/R63_bar/refs.md, B4. The maker's name is made up.
"""
# kit-requires: f3_work_at_hand.py
# kit-requires: f3_pedestal.py
KIT = 'F3StandsABC'
old_body, old_wheel, old_scale = body, wheel, scale
MAKER = 'HARGROVE & PELL'


def ring_bolts(p, key, n, r, z, a0=.3, size=.075):
    for i in range(n):
        a = TAU * i / n + a0; x, y = r * math.cos(a), r * math.sin(a)
        hexa(p, key, size * 1.15, .085, (x, y, z - .004), (0, 0, 1), a * 1.7)


def face_bolts(p, key, n, r, y, z, a0=.3, size=.045):
    for i in range(n):
        a = TAU * i / n + a0; p.lathe(key, [(0, -.032), (size * .6, -.03), (size, 0)], (r * math.cos(a), y, z + r * math.sin(a)), axis='Y', seg=6)


def spin(p, key, prof, seg, **k): return p.lathe(key, prof, seg=seg, **k)


def neck(p, C, s, y0):
    """Gland and steel shaft from the case to the wheel."""
    p.lathe(C, [(.13, y0 - .3), (.18, y0 - .27), (.2, y0 - .12), (.32, y0 - .04), (.33, y0 + .02)], (0, 0, Z0), axis='Y', seg=18)
    p.lathe('Brass' + s, [(.07, y0 - .37), (.125, y0 - .36), (.135, y0 - .29)], (0, 0, Z0), axis='Y', seg=14)
    p.cyl('Steel' + s, .072, .36, (0, -.88, Z0), axis='Y', seg=12, bevel=0, caps=False)


def dome(p, s, z, r=.26):
    B = 'Brass' + s; pts = [(r + .035, z), (r + .03, z + .04), (r, z + .045)]
    for i in range(1, 4): a = i / 4 * math.pi / 2; pts.append((.09 + (r - .09) * math.cos(a), z + .045 + r * .72 * math.sin(a)))
    p.lathe(B, pts + [(.092, z + .05 + r * .74), (.085, z + .1 + r * .74), (.05, z + .1 + r * .74)], seg=24)


def oval(w, h, n=20): return [(w * math.cos(TAU * i / n), h * math.sin(TAU * i / n)) for i in range(n)]
def arch(w, z0, z1, n=12): return [(-w, z0), (w, z0)] + [(w * math.cos(math.pi * i / n), z1 - w * .42 + w * .42 * math.sin(math.pi * i / n)) for i in range(n + 1)]
def grow(pts, k, c): return [(c[0] + (x - c[0]) * (1 + k / max(abs(x - c[0]), .2) if abs(x - c[0]) > .01 else 1), c[1] + (z - c[1]) * (1 + k / max(abs(z - c[1]), .2) if abs(z - c[1]) > .01 else 1)) for x, z in pts]
def at(pts, x, z): return [(a + x, b + z) for a, b in pts]


def fluted(p, key, r0, r1, z0, z1, n=12):
    rings = []
    for t, cut in ((0, 0), (.06, 1), (.94, 1), (1, 0)):
        r = r0 + (r1 - r0) * t; z = z0 + (z1 - z0) * t; ring = []
        for i in range(n):
            for u, d in ((0, 0), (.24, 0), (.46, .85), (.78, .85)):
                a = TAU * (i + u) / n; q = r - .038 * d * cut; ring.append((q * math.cos(a), q * math.sin(a), z))
        rings.append(ring)
    fs = loft(p, key, rings)
    for f in fs: f.smooth = True


def body_a(s):
    p = piece('PedestalBody', 3000, 'machine', s); C, B, G = 'Cast' + s, 'Bolt' + s, 'Brass' + s
    spin(p, C, [(.74, 0), (.745, .09), (.72, .12), (.57, .13), (.59, .24), (.56, .31), (.47, .36), (.4, .52), (.355, .7), (.405, .755), (.335, .83)], 26)
    ring_bolts(p, B, 6, .645, .12, TAU / 12)
    fluted(p, C, .335, .272, .82, 2.46)
    spin(p, C, [(.27, 2.44), (.325, 2.5), (.283, 2.56), (.35, 2.68), (.465, 2.75), (.47, 2.85), (.42, 2.88)], 24)
    p.lathe(C, [(.2, -.45), (.345, -.44), (.5, -.42), (.56, -.37), (.56, -.31), (.525, -.27), (.525, .34), (.47, .4), (0, .41)], (0, 0, 3.3), axis='Y', seg=28)
    face_bolts(p, B, 6, .455, -.42, 3.3); neck(p, C, s, -.44)
    dome(p, s, 3.8, .27)
    # the scale's arched brass frame on a curved iron arm
    out, inn = arch(.45, 4.12, 5.34, 10), arch(.395, 4.175, 5.285, 10); frame(p, G, out, inn, .095, .19)
    plate_y(p, C, arch(.42, 4.15, 5.31, 10), .185, .225)
    p.sweep(C, [(0, .3, 3.7), (0, .36, 3.95), (0, .33, 4.2), (0, .22, 4.42)], radius=.075, seg=12)
    frame(p, G, at(oval(.4, .205), 0, 2.02), at(oval(.35, .16), 0, 2.02), -.385, -.3); plate_y(p, C, at(oval(.37, .18), 0, 2.02), -.36, -.2)
    plate_y(p, C, at(oval(.31, .125, 16), 0, 1.38), -.352, -.24)
    return metres(p)


def frame(p, key, out, inn, y0, y1):
    """A ring of metal between two outlines of the same count, front at y0."""
    k = len(out); b = p.bm(); mid0 = [((a[0] * .75 + c[0] * .25), (a[1] * .75 + c[1] * .25)) for a, c in zip(out, inn)]; V = lambda pts, y: [b.verts.new((x, y, z)) for x, z in pts]
    R = [V(out, y1), V(out, y0 + .015), V(mid0, y0), V(inn, y0 + .008), V(inn, y1)]; faces = []
    for A, B in zip(R, R[1:]):
        for i in range(k): j = (i + 1) % k; faces.append(b.faces.new((A[i], A[j], B[j], B[i])))
    b.normal_update(); p._finish_faces(faces, key, None)


def body_b(s):
    p = piece('PedestalBody', 3000, 'machine', s); C, B, G = 'Cast' + s, 'Bolt' + s, 'Brass' + s
    spin(p, C, [(.745, 0), (.748, .1), (.725, .13), (.6, .14), (.57, .27), (.44, .42), (.335, .7), (.262, 1.08), (.23, 1.42), (.305, 1.5), (.23, 1.58), (.25, 2.0), (.33, 2.38), (.475, 2.65), (.485, 2.74), (.35, 2.89)], 24)
    ring_bolts(p, B, 6, .665, .13, TAU / 12, .062)
    ball = [(.565 * math.sin(a), 3.3 - .565 * math.cos(a)) for a in [math.radians(40 + 100 * i / 8) for i in range(9)]]
    spin(p, C, ball[:4] + [(.56, 3.24), (.635, 3.25), (.635, 3.35), (.56, 3.36)] + ball[5:] + [(.23, 3.815)], 26)
    for i in range(6):
        a = TAU * i / 6; hexa(p, B, .036, .04, (.6 * math.cos(a), .6 * math.sin(a), 3.35), (0, 0, 1), a)
    neck(p, C, s, -.5)
    dome(p, s, 3.8, .24)
    for x in (-.5, .5):
        spin(p, C, [(.1, 3.45), (.1, 3.72), (.06, 3.76)], 12, pos=(x, .1, 0)); spin(p, G, [(.042, 3.74), (.042, 5.16)], 12, pos=(x, .1, 0))
        spin(p, G, [(.03, 5.24), (.06, 5.315), (.045, 5.37), (0, 5.385)], 10, pos=(x, .1, 0))
    loft(p, C, [[(x, .1 + t * math.cos(k), z + h * math.sin(k)) for k in [TAU * j / 10 for j in range(10)]] for x, t, h, z in ((-.6, .02, .02, 5.2), (-.575, .075, .06, 5.2), (-.44, .08, .065, 5.2), (-.32, .05, .045, 5.2), (.32, .05, .045, 5.2), (.44, .08, .065, 5.2), (.575, .075, .06, 5.2), (.6, .02, .02, 5.2))])
    p.box(C, (.98, .05, .1), (0, .17, 5.0), bevel=.012, seg=1)
    pill = lambda w, h: [(math.copysign(w - h, math.cos(a)) + h * math.cos(a), 2.12 + h * math.sin(a)) for a in [TAU * (i + .5) / 20 for i in range(20)]]
    frame(p, G, pill(.42, .175), pill(.375, .13), -.435, -.33); plate_y(p, C, pill(.4, .155), -.4, -.18)
    return metres(p)


def body_c(s):
    p = piece('PedestalBody', 3000, 'machine', s); C, B, G = 'Cast' + s, 'Bolt' + s, 'Brass' + s
    p.box(C, (1.5, 1.44, .13), (0, 0, .065), bevel=.03, seg=1)
    for x in (-.64, .64):
        for y in (-.6, .6): hexa(p, B, .075, .085, (x, y, .128), (0, 0, 1), x + y)
    def tier(rows):
        loft(p, C, [[(h - c, -k, z), (h, -k + c, z), (h, k - c, z), (h - c, k, z), (-h + c, k, z), (-h, k - c, z), (-h, -k + c, z), (-h + c, -k, z)] for h, k, c, z in rows])
    tier([(.56, .56, .03, .12), (.56, .56, .03, .27), (.5, .5, .03, .33), (.46, .46, .03, .42), (.46, .46, .03, .47), (.43, .43, .025, .5)])      # stepped plinth
    half = lambda z: .43 - .12 * (z - .5) / 2.0
    tier([(half(.48) - .045, half(.48) - .045, .01, .48), (half(2.52) - .045, half(2.52) - .045, .01, 2.52)])
    for a in range(4):                                                                  # stiles and rails around four sunk panels
        R = Matrix.Rotation(a * TAU / 4, 3, 'Z')
        def bar(u0, u1, z0, z1, taper=True):
            rings = []
            for z in (z0, z1):
                h = half(z); w0, w1 = (u0 * h / .43 if taper else u0, u1 * h / .43 if taper else u1)
                rings.append([R @ Vector(v) for v in ((w0, -h + .06, z), (w0, -h + .018, z), (w0 + .018, -h, z), (w1 - .018, -h, z), (w1, -h + .018, z), (w1, -h + .06, z))])
            loft(p, C, rings)
        bar(-.43, -.32, .49, 2.52); bar(.32, .43, .49, 2.52)
        for z0, z1 in ((.49, .62), (1.62, 1.74), (2.4, 2.52)):
            h0, h1 = half(z0), half(z1); w = .33 * h0 / .43
            loft(p, C, [[R @ Vector(v) for v in ((x, -h0 + .06, z0), (x, -h0, z0 + .015), (x, -h1, z1 - .015), (x, -h1 + .06, z1))][::-1] for x in (-w, w)][::1])
    tier([(.31, .31, .02, 2.5), (.36, .36, .02, 2.54), (.36, .36, .02, 2.6), (.42, .42, .02, 2.67), (.49, .46, .02, 2.71), (.49, .46, .02, 2.8), (.45, .43, .02, 2.82)])   # cornice
    def case(w, z1, y0, y1): plate_y(p, C, [(-w, 2.78), (w, 2.78)] + [(w * math.cos(math.pi * i / 18), z1 - w + w * math.sin(math.pi * i / 18)) for i in range(19)], y0, y1)
    case(.52, 3.88, -.36, .36); case(.565, 3.925, -.42, -.34); case(.565, 3.925, .3, .36); case(.43, 3.79, -.45, -.4)
    for i in range(7): a = math.pi * i / 6; p.lathe(B, [(0, -.032), (.028, -.03), (.044, 0)], (.495 * math.cos(a), -.42, 3.36 + .495 * math.sin(a)), axis='Y', seg=6)
    for x in (-.495, .495): p.lathe(B, [(0, -.032), (.028, -.03), (.044, 0)], (x, -.42, 2.95), axis='Y', seg=6)
    neck(p, C, s, -.45); spin(p, C, [(.33, 3.84), (.3, 3.93), (.28, 3.94)], 24); dome(p, s, 3.93, .23)
    # the scale in a cast frame with a small gable
    g = lambda e: [(-.45 + e, 4.14 + e), (.45 - e, 4.14 + e), (.45 - e, 5.15), (.3 - e * .3, 5.19 - e * .2), (0, 5.36 - e * 1.1), (-.3 + e * .3, 5.19 - e * .2), (-.45 + e, 5.15)]
    frame(p, C, g(0), g(.055), .08, .2); plate_y(p, C, g(.02), .185, .235)
    for x in (-.32, .32): p.sweep(C, [(x, .27, 3.6), (x, .33, 3.95), (x, .27, 4.3)], radius=.055, seg=8)
    f = -half(2.07) + .02; frame(p, G, [(-.27, 1.9), (.27, 1.9), (.27, 2.22), (-.27, 2.22)], [(-.24, 1.93), (.24, 1.93), (.24, 2.19), (-.24, 2.19)], f - .02, f + .06)
    return metres(p)


def wheel_n(s, kind):
    p = piece('PedestalWheel', 1600, 'hand', s); K, R = 'Wheel' + s, 'Rim' + s
    p.torus(R, .75, .075, (0, W0, Z0), axis='Y', seg=38 if kind == 'A' else 44, side=11); m = {'A': 5, 'B': 6, 'C': 5}[kind]
    for i in range(m):
        a = TAU * i / m + TAU / 4; rings = []
        if kind == 'A':                                      # one soft S-bow, each section square to the path, so it does not kink
            path = lambda r: (lambda b: (math.cos(b) * r, math.sin(b) * r))(a + .27 * math.sin((r - .13) / .59 * math.pi))
            for r, w, t, dy in ((.13, .105, .1, .0), (.23, .064, .058, .02), (.34, .052, .046, .03), (.46, .05, .043, .03), (.59, .056, .046, .016), (.72, .088, .056, .002)):
                (x, z), (x0, z0), (x1, z1) = path(r), path(r - .02), path(r + .02); q = math.hypot(x1 - x0, z1 - z0); c, n = (x1 - x0) / q, (z1 - z0) / q
                rings.append([(x - n * w * math.cos(k), W0 + dy + t * math.sin(k), Z0 + z + c * w * math.cos(k)) for k in [TAU * j / 8 for j in range(8)]])
            loft(p, K, [k[::-1] for k in rings]); continue
        for r, w, t, dy in ((.13, .11, .1, .0), (.24, .064, .058, .02), (.42 if kind != 'B' else .45, .05, .044, .028), *(((.6, .056, .046, .014),) if kind != 'B' else ()), (.72, .088, .056, .002)):
            b = a + (.62 * math.sin((r - .13) / .59 * math.pi) * .55 if kind == 'A' else 0); c, n = math.cos(b), math.sin(b)
            rings.append([(c * r - n * w * math.cos(k), W0 + dy + t * math.sin(k), Z0 + n * r + c * w * math.cos(k)) for k in [TAU * j / 8 for j in range(8)]])
        loft(p, K, [k[::-1] for k in rings])
    p.lathe(K, [(.07, -.15), (.11, -.148), (.155, -.13), (.178, -.1), (.182, .1)], (0, W0, Z0), axis='Y', seg=24); p.lathe('Brass' + s, [(0, -.178), (.05, -.172), (.085, -.15), (.092, -.12)], (0, W0, Z0), axis='Y', seg=12)
    return metres(p)


def scale_n(s, kind):
    p = piece('PedestalScale', 400, 'hand', s); F, G = 'Scale' + s, 'Brass' + s
    if kind == 'A': plate_y(p, F, arch(.4, 4.17, 5.29, 14), .15, .19); plate_y(p, 'Plate' + s, at(oval(.355, .165), 0, 2.02), -.375, -.34)
    if kind == 'B': p.box(F, (.82, .035, .84), (0, .13, 4.65), bevel=.012, seg=1); plate_y(p, 'Plate' + s, [(math.copysign(.25, math.cos(a)) + .13 * math.cos(a), 2.12 + .13 * math.sin(a)) for a in [TAU * (i + .5) / 24 for i in range(24)]], -.42, -.38)
    if kind == 'C': e = .05; plate_y(p, F, [(-.45 + e, 4.14 + e), (.45 - e, 4.14 + e), (.45 - e, 5.14), (.29, 5.18), (0, 5.31), (-.29, 5.18), (-.45 + e, 5.14)], .145, .19); p.box('Plate' + s, (.49, .03, .27), (0, -.43 + .12 * .785 + .02, 2.06), bevel=.008, seg=1)
    p.part('_Pointer', 'slides .6 studs with the brass spindle, OPEN at the top')
    p.lathe(G, [(.046, 3.5), (.046, 4.78), (.06, 4.8), (.062, 4.83), (.045, 4.86), (0, 4.87)], seg=10)
    plate_y(p, G, [(-.15, 4.708), (0, 4.655), (.09, 4.68), (.155, 4.72), (.09, 4.76), (0, 4.785), (-.15, 4.732)], .03, .075); p.lathe(G, [(0, -.075), (.055, -.07), (.075, -.05), (.075, .02)], (0, .0, 4.72), axis='Y', seg=12)
    p.main(); return metres(p)


def flat(nb, rgb=(1, 1, 1), rough=.4, metal=0.0, var=.25):
    n = nb.noise(6, 5, .6); f = nb.noise(60, 4, .6, seed=2.0); return nb.mixc(n, [c * (1 - var) for c in rgb], rgb), nb.add(rough, nb.mul(f, .12)), metal, nb.mul(f, .12)


SPECS = {}
for _s in ('A', 'B', 'C', 'Old'):
    dark = (.093, .138, .107) if _s == 'Old' else (.016, .034, .026)
    SPECS.update({k + _s: (flat, dict(rgb=v[0], rough=v[1], metal=v[2])) for k, v in {'Cast': (dark, .4 if _s == 'Old' else .2, 0.0), 'Bolt': ((.1, .09, .08) if _s != 'Old' else dark, .45, .6), 'Brass': ((.5, .33, .11), .27, .9), 'Steel': ((.32, .3, .27), .3, .9),
                  'Rim': ((.36, .34, .31), .24, .9), 'Wheel': ((.15, .018, .012), .28, 0.0), 'Scale': ((.6, .55, .42), .2, 0.0), 'Plate': ((.6, .55, .42), .2, 0.0), 'Screw': ((.2, .19, .17), .4, .6)}.items()})
PLACE = {'Old': 0.0, 'A': 2.6, 'B': 5.2, 'C': 7.8}


def live():
    """Surfaces are wired for the bake (plain emission). For a picture straight from the nodes, wire the same sockets into a real shader."""
    for nb in MATNB.values():
        m = nb.mat_sockets; out = next(n for n in nb.N if n.type == 'OUTPUT_MATERIAL'); b = nb.N.new('ShaderNodeBsdfPrincipled'); k = nb.N.new('ShaderNodeBump'); k.inputs['Distance'].default_value = .01; k.inputs['Strength'].default_value = 1.0
        nb.Lk.new(m['height'], k.inputs['Height']); nb.Lk.new(k.outputs[0], b.inputs['Normal'])
        for key, s in (('Base Color', 'color'), ('Roughness', 'rough'), ('Metallic', 'metal')): nb.Lk.new(m[s], b.inputs[key])
        nb.Lk.new(b.outputs[0], out.inputs['Surface'])


def look_abc(objs, res):
    live()
    sc = SCN; sc.render.engine = 'CYCLES'; sc.cycles.samples = 24 if QUICK else 48; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 4; sc.view_settings.view_transform = 'AgX'
    w = sc.world = bpy.data.worlds.new('w'); w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.05, .06, .07, 1); bg.inputs[1].default_value = .5
    def plain(name, rgb, rough, tiles=False):
        nb = NB(name); n = nb.noise(2, 7, .65); f = nb.noise(40, 4, .6, seed=3); c = nb.mixc(nb.add(nb.mul(n, .7), nb.mul(f, .3)), [q * .5 for q in rgb], rgb)
        if tiles:
            x, y, z = studs(nb); jx, jz = (nb.math('ABSOLUTE', nb.sub(nb.math('FRACT', nb.mul(v, 1 / 1.0)), .5)) for v in (x, z)); c = nb.mixc(nb.smooth(most(nb, jx, jz), .47, .485), c, (.02, .02, .018))
        sh = nb.n('ShaderNodeBsdfPrincipled', Base__Color=c, Roughness=nb.add(rough, nb.mul(n, .3))); nb.n('ShaderNodeOutputMaterial', None, Surface=sh); return nb.mat
    def slab(size, at, m):
        me = bpy.data.meshes.new('s'); b = bmesh.new(); bmesh.ops.create_cube(b, size=1); bmesh.ops.scale(b, vec=Vector(size) * STUD, verts=b.verts); bmesh.ops.translate(b, vec=Vector(at) * STUD, verts=b.verts); b.to_mesh(me); b.free(); me.materials.append(m); o = bpy.data.objects.new('s', me); sc.collection.objects.link(o)
    slab((60, 60, .1), (0, 0, -.05), plain('floor', (.13, .125, .11), .5)); slab((60, .2, 14), (0, 2.4, 7), plain('wall', (.2, .25, .19), .25, True))
    def flatmat(n, rgb, rough=.6): m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (*rgb, 1); b.inputs['Roughness'].default_value = rough; return m
    ink, cast = flatmat('ink', (.02, .02, .02)), flatmat('castletters', (.05, .085, .068), .2)
    def word(t, x, y, z, size, m, depth=0.0, sx=1.0):
        cu = bpy.data.curves.new('t', 'FONT'); cu.body = t; cu.size = size * STUD; cu.extrude = depth * STUD; cu.font = bpy.data.fonts.load(FONTB, check_existing=True); cu.align_x = cu.align_y = 'CENTER'; o = bpy.data.objects.new('t', cu); cu.materials.append(m); o.location = Vector((x, y, z)) * STUD; o.rotation_euler = (math.pi / 2, 0, 0); o.scale = (sx, 1, 1); sc.collection.objects.link(o)
    for s, x0 in PLACE.items():
        n = {'Old': 1, 'A': 2, 'B': 3, 'C': 4}[s]; y, z, size = {'Old': (-.3815, 1.9, .13), 'A': (-.377, 2.02, .135), 'B': (-.422, 2.12, .135), 'C': (-.3335, 2.06, .1)}[s]; word('FILTER %d' % n, x0, y, z, size, ink)
        if s == 'Old': word('OPEN', x0 + .55, .093, 4.96, .115, ink); word('SHUT', x0 + .55, .093, 4.36, .115, ink)
        else:
            y = {'A': .148, 'B': .111, 'C': .143}[s]
            for t, z in (('OPEN', 4.96), ('SHUT', 4.36)): word(t, x0 + .275, y, z, .088, ink, 0, .92)
            for k in range(5): word('-', x0 - .27, y, 4.375 + k * .15, .22 if k in (0, 4) else .15, ink)
    word('HARGROVE', 2.6, -.354, 1.42, .088, cast, .008); word('& PELL', 2.6, -.354, 1.33, .07, cast, .008); word('HARGROVE', 7.8, -.342, 1.2, .1, cast, .012, .8); word('& PELL', 7.8, -.346, 1.05, .1, cast, .012, .8)
    for o in objs:
        s = next(k for k in ('Old', 'A', 'B', 'C') if o.name.split('_')[0].endswith(k)); o.hide_render = False; o.matrix_world = Matrix.Translation(Vector((PLACE[s], 0, .24 if '_Pointer' in o.name else 0)) * STUD)
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_start = .01
    def lamp(at, to, rgb, size, e):
        d = bpy.data.lights.new('l', 'AREA'); d.color = rgb; d.size = size; d.energy = e; o = bpy.data.objects.new('l', d); o.location = Vector(at) * STUD; o.rotation_euler = (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y').to_euler(); sc.collection.objects.link(o); return o
    warm = lamp((0, 0, 1), (0, 0, 0), (1, .78, .52), .5, 100); cool = lamp((0, 0, 1), (0, 0, 0), (.6, .78, 1), 1.5, 36)
    def light(x):
        for o, a, b in ((warm, (x - 3.6, -5, 9.5), (x, 0, 2.6)), (cool, (x + 5.5, -8, 7), (x, 0, 2.6))): o.location = Vector(a) * STUD; o.rotation_euler = (Vector(b) - Vector(a)).to_track_quat('-Z', 'Y').to_euler()
    shots = [('abc_8studs', (3.9, -9.0, 4.7), (3.9, 0, 2.7), 70, (int(res * 1.9), res), 3.9, 260)] + [('abc_3_' + s, (x + 1.35, -4.3, 4.7), (x, -.35, 2.75), 66, (int(res * .8), res), x, 100) for s, x in PLACE.items()]
    for name, a, b, ang, size, lx, e in shots:
        light(lx); warm.data.energy = e; warm.data.size = 1.4 if e > 200 else .5; cool.data.energy = e * .36; sc.render.resolution_x, sc.render.resolution_y = size; cam.data.angle = math.radians(ang); a, b = Vector(a), Vector(b); cam.location = a * STUD; cam.rotation_euler = (b - a).to_track_quat('-Z', 'Y').to_euler()
        for o in objs: o.hide_render = e < 200 and not o.name.split('_')[0].endswith(name[6:])
        for o in sc.objects:
            if o.type == 'FONT': o.hide_render = e < 200 and abs(o.location.x / STUD - lx) > 1.2
        sc.render.filepath = os.path.join(PREV, name + '.png'); bpy.ops.render.render(write_still=True); log('look', name)


def main_abc():
    """No bake: flat materials, the triangle limits, a stud FBX and a manifest for shape.py and inside_out.py, then the picture."""
    global SURFMAT, MATNB, LAYOUTS
    new = [f for s, b in (('A', body_a), ('B', body_b), ('C', body_c)) for f in (b(s), wheel_n(s, s), scale_n(s, s))]; props = new + [f('Old') for f in (old_body, old_wheel, old_scale)]
    LAYOUTS = {}; names = {s for p in props for slots in p.slots.values() for s in slots}; SURFMAT = {s: build_surface(s, SPECS[s]) for s in sorted(names)}; MATNB = {nb.mat.name: nb for nb in SURFMAT.values()}
    objs, meshes, copies = [], [], []
    for p in props:
        got = finish_prop(p, SCN.collection, legacy_glass=False); rec = [mesh_record(o, p, 'none') for o in got]; n = sum(m['tris'] for m in rec); log('TRIS', p.name, n, 'of', p.tri_limit - 1, 'OVER' if n >= p.tri_limit else 'ok'); objs += got
        if p in new: meshes += rec; copies += got
    for m in meshes:
        s = m['prop'][-1]
        if m['prop'].startswith('PedestalWheel'): m['moves'] = dict(kind='turn', pivot=[0, Z0, W0], axis=[0, 0, 1], **{'from': 0, 'to': 180}, hub=.2, against=['PedestalBody' + s, 'PedestalScale' + s])
        if m['name'].endswith('_Pointer'): m['moves'] = dict(kind='slide', pivot=[0, 0, 0], axis=[0, 1, 0], **{'from': -.36, 'to': .24}, hub=.14, against=['PedestalBody' + s, 'PedestalWheel' + s])
    json.dump(dict(kit=KIT, meshes=meshes, texture_sets={}, density={}), open(os.path.join(OUT, 'manifest.json'), 'w'), indent=2)
    clones = []
    for o in copies: nm = o.name; o.name = nm + '_metres'; c = o.copy(); c.name = nm; c.data = o.data.copy(); SCN.collection.objects.link(c); c.data.transform(Matrix.Scale(S, 4)); clones.append(c)
    set_mode(clones, 'OBJECT'); bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, KIT + '.fbx'), use_selection=True, object_types={'MESH'}, apply_unit_scale=True, axis_forward='-Z', axis_up='Y', mesh_smooth_type='OFF', use_tspace=False, bake_anim=False)
    for c in clones: bpy.data.objects.remove(c)
    if '--look' in ARGS: look_abc(objs, 620 if QUICK else 1080)


if os.environ.get('BW_STANDS'):
    main_abc()
