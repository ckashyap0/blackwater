"""Floor 3 batch 3, B4: filter stand A, picked by Chinmay on 24 December 2026, painted. Fluted column, round drum, curved red spokes with a
steel rim, arched brass scale. The shape comes from f3_stands_abc.py, rounder and with its edges broken (M2, M3); words larger than on the old stand.

Built in STUDS, front is -Y, stands on z = 0. Same fixed points as f3_pedestal.py. Two paints (M10).
  python art/hq/assemble.py art/hq/kits/f3_stand.py <out.py>
  BW_NOMAIN=1 BW_STAND=1 blender -b --factory-startup --python <out.py> -- <folder> [--dry] [--look] [--quick]
What the years did: boots on the foot, palms on the steel rim, grease from the gland, a flood line, rust under the bolts. The flutes stay clear.
"""
# kit-requires: f3_pedestal.py
# kit-requires: f3_work_at_hand.py
# kit-requires: f3_wash.py
# kit-requires: f3_works_paint.py
KIT = 'F3Stand'
SGREEN = (.032, .068, .05)          # darker than the works green, light enough to stand out from the dark hall
FACE_W, FACE_Z = .445, (4.17, 5.29)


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
    p.lathe(C, [(.13, y0 - .3), (.165, y0 - .292), (.187, y0 - .262), (.2, y0 - .12), (.3, y0 - .058), (.324, y0 - .03), (.33, y0 + .02)], (0, 0, Z0), axis='Y', seg=18)
    p.lathe('Brass' + s, [(.07, y0 - .37), (.125, y0 - .36), (.135, y0 - .29)], (0, 0, Z0), axis='Y', seg=14)
    p.cyl('Steel' + s, .072, .36, (0, -.88, Z0), axis='Y', seg=12, bevel=0, caps=False)


def dome(p, s, z, r=.26):
    p.lathe('Brass' + s, [(r + .035, z), (r + .035, z + .025), (r + .012, z + .05), (r - .02, z + .1), (r * .6, z + .175), (.1, z + .2), (.085, z + .25), (.05, z + .25)], seg=21)


def oval(w, h, n=20): return [(w * math.cos(TAU * i / n), h * math.sin(TAU * i / n)) for i in range(n)]
def arch(w, z0, z1, n=12): return [(-w, z0), (w, z0)] + [(w * math.cos(math.pi * i / n), z1 - w * .42 + w * .42 * math.sin(math.pi * i / n)) for i in range(n + 1)]
def at(pts, x, z): return [(a + x, b + z) for a, b in pts]


def fluted(p, key, r0, r1, z0, z1, n=12):
    rings = []
    for t, cut in ((0, 0), (.06, 1), (.94, 1), (1, 0)):
        r = r0 + (r1 - r0) * t; z = z0 + (z1 - z0) * t; ring = []
        for i in range(n):
            for u, d in ((0, 0), (.44, 0), (.615, .85), (.825, .85)):
                a = TAU * (i + u) / n; q = r - .034 * (r / r0) * d * cut; ring.append((q * math.cos(a), q * math.sin(a), z))
        rings.append(ring)
    fs = loft(p, key, rings)
    for f in fs: f.smooth = True


def frame(p, key, out, inn, y0, y1):
    """A ring of metal between two outlines of the same count, front at y0."""
    k = len(out); b = p.bm(); mid0 = [((a[0] * .65 + c[0] * .35), (a[1] * .65 + c[1] * .35)) for a, c in zip(out, inn)]; V = lambda pts, y: [b.verts.new((x, y, z)) for x, z in pts]
    R = [V(out, y1), V(out, y0 + .018), V(mid0, y0), V(inn, y0 + .025), V(inn, y1)]; faces = []
    for A, B in zip(R, R[1:]):
        for i in range(k): j = (i + 1) % k; faces.append(b.faces.new((A[i], A[j], B[j], B[i])))
    for f in faces: f.smooth = True
    for A in R:
        for i in range(k): b.edges.get((A[i], A[(i + 1) % k])).smooth = False
    b.normal_update(); p._finish_faces(faces, key, None)


def flat_y(p, key, pts, y, to):
    """One flat face; its edge lies inside a frame. to = -1 looks at the player, 1 looks back."""
    b = p.bm(); f = b.faces.new([b.verts.new((x, y, z)) for x, z in (pts if to < 0 else pts[::-1])]); b.normal_update()
    if f.normal.y * to < 0: f.normal_flip()
    p._finish_faces([f], key, None)


def stand_body():
    s = ''; p = piece('PedestalBody', 3000, 'machine', s); C, B, G = 'Cast', 'Bolt', 'Brass'
    spin(p, C, [(.745, 0), (.745, .085), (.715, .12), (.585, .125), (.585, .25), (.55, .31), (.47, .36), (.4, .52), (.355, .7), (.394, .735), (.4, .768), (.337, .835)], 28)
    ring_bolts(p, B, 6, .655, .12, TAU / 12)
    fluted(p, C, .335, .272, .82, 2.46)
    spin(p, C, [(.27, 2.44), (.312, 2.47), (.312, 2.53), (.288, 2.556), (.35, 2.66), (.455, 2.75), (.468, 2.826), (.446, 2.848), (.36, 2.872)], 21)
    p.lathe(C, [(.2, -.45), (.345, -.44), (.53, -.42), (.558, -.392), (.558, -.3), (.525, -.262), (.525, .36), (.485, .4), (0, .41)], (0, 0, 3.3), axis='Y', seg=28)
    face_bolts(p, B, 6, .455, -.42, 3.3); neck(p, C, s, -.44)
    dome(p, s, 3.8, .27)
    out, inn = arch(.5, 4.12, 5.34, 10), arch(FACE_W - .005, 4.175, 5.285, 10); frame(p, G, out, inn, .095, .19)
    flat_y(p, C, arch(.499, 4.121, 5.339, 10), .19, 1)
    p.sweep(C, [(0, .3, 3.7), (0, .36, 3.95), (0, .33, 4.2), (0, .22, 4.42)], radius=.075, seg=11)
    frame(p, G, at(oval(.455, .235), 0, 2.02), at(oval(.405, .19), 0, 2.02), -.4, -.285); flat_y(p, C, at(oval(.454, .234), 0, 2.02), -.285, 1)
    loft(p, C, [[(x, y, z + 1.38) for x, z in oval(a, b, 16)] for a, b, y in ((.305, .12, -.24), (.305, .12, -.335), (.285, .1, -.355))]); flat_y(p, C, at(oval(.285, .1, 16), 0, 1.38), -.355, -1)
    return metres(p)


def stand_wheel():
    p = piece('PedestalWheel', 1600, 'hand', ''); K, R = 'Wheel', 'Rim'
    p.torus(R, .75, .075, (0, W0, Z0), axis='Y', seg=36, side=10)
    prof = ((.135, .078, .075, .002), (.3, .054, .048, .028), (.42, .049, .043, .032), (.495, .05, .043, .029), (.56, .052, .044, .022), (.615, .057, .047, .014), (.66, .068, .052, .007), (.7, .082, .055, .002), (.745, .1, .055, 0))
    for i in range(5):          # one soft S-bow, rings closest where it bends most. The last ones turn to face the rim, so the spoke spreads into the steel all round and shows no end
        a = TAU * i / 5 + TAU / 4; rings = []; path = lambda r: (lambda b: (math.cos(b) * r, math.sin(b) * r))(a + .27 * math.sin((r - .13) / .59 * math.pi) if r < .72 else a - .27 * math.pi / .59 * (r - .72))
        for r, w, t, dy in prof:
            (x, z), (x0, z0), (x1, z1) = path(r), path(r - .02), path(r + .02); q = math.hypot(x1 - x0, z1 - z0); c, n = (x1 - x0) / q, (z1 - z0) / q
            m = min(1, max(0, (r - .6) / .1)); m = m * m * (3 - 2 * m); c, n = c * (1 - m) + x / r * m, n * (1 - m) + z / r * m; q = math.hypot(c, n); c, n = c / q, n / q
            rings.append([(x - n * w * math.cos(k), W0 + dy + t * math.sin(k), Z0 + z + c * w * math.cos(k)) for k in [TAU * j / 8 for j in range(8)]])
        loft(p, K, [k[::-1] for k in rings])
    p.lathe(K, [(.07, -.15), (.11, -.148), (.155, -.13), (.178, -.1), (.182, .1)], (0, W0, Z0), axis='Y', seg=19); p.lathe('Brass', [(0, -.178), (.05, -.172), (.085, -.15), (.092, -.12)], (0, W0, Z0), axis='Y', seg=11)
    return metres(p)


def stand_scale():
    p = piece('PedestalScale', 400, 'hand', ''); G = 'Brass'
    flat_y(p, 'Scale', arch(FACE_W + .005, *FACE_Z, 14), .15, -1); flat_y(p, 'Plate', at(oval(.41, .195), 0, 2.02), -.385, -1)
    p.part('_Pointer', 'slides .6 studs with the brass spindle, OPEN at the top')
    p.lathe(G, [(.046, 3.5), (.046, 4.78), (.06, 4.8), (.062, 4.83), (.045, 4.86), (0, 4.87)], seg=11)
    plate_y(p, G, [(-.2, 4.72), (-.09, 4.68), (.07, 4.665), (.07, 4.775), (-.09, 4.76)], .03, .058); p.lathe(G, [(0, -.075), (.055, -.07), (.075, -.05), (.075, .02)], (0, .0, 4.72), axis='Y', seg=12)      # points at the marks only, so it never covers a word
    p.main(); return metres(p)


def scale_ink():
    """OPEN and SHUT right of the spindle, five marks left of it. Capitals .1 high (the old stand had .082)."""
    box = (-.46, 4.15, .92, 1.16); k = 1200; W, H = int(box[2] * k), int(box[3] * k); px = lambda x: (x - box[0]) * k; row = lambda z: H - (z - box[1]) * k
    m = np.array(sans_mask(W, H, [('OPEN', px(.27), row(4.96), .1 * k), ('SHUT', px(.27), row(4.36), .1 * k)]), float); T = 9
    for i in range(5):
        z = 4.36 + i * .15; a = int(row(z)); m[a - T:a + T, int(px(-.4)):int(px(-.24 if i in (0, 4) else -.3))] = 1
    m[int(row(4.96)) - T:int(row(4.36)) + T, int(px(-.41)):int(px(-.395))] = 1
    return picture('StandInk', m), box


def enamel(nb, seed=0.0, inks=(), marks=(), weeps=(), damp=(), mid=(0, 4.73), half=(.4, .5)):
    """Cream vitreous enamel: yellowed from the edges in, wiped where people read it, blue-black where it broke."""
    pos = x, y, z = studs(nb); fr = nb.smooth(nb.nrm()[1], -.8, -.95); fine, big = nb.noise(80, 5, .6, seed=seed + 1.0), nb.noise(8, 6, .62, seed=seed)
    col = nb.mixc(big, [c * .74 for c in CREAM], CREAM); col = nb.mixc(nb.smooth(fine, .55, .8, 0, .25), col, [c * .55 for c in CREAM]); rr = nb.add(.24, nb.mul(fine, .18)); h = nb.mul(nb.noise(60, 3, .5, seed=seed + 2.0), .06)
    e = most(nb, nb.smooth(nb.math('ABSOLUTE', nb.sub(x, mid[0])), half[0] * .55, half[0] * 1.05), nb.smooth(nb.math('ABSOLUTE', nb.sub(z, mid[1])), half[1] * .6, half[1] * 1.1)); old = nb.mul(nb.smooth(nb.add(e, nb.mul(nb.sub(nb.noise(12, 6, .66, seed=seed + 18.0), .5), 1.2)), .35, 1.15), .62)
    col = nb.mixc(old, col, (.17, .115, .052)); rr = nb.mixf(old, rr, .55)
    for im, box in inks: m = nb.mul(xz(nb, im, *box), fr); col = nb.mixc(nb.mul(m, .96), col, (.014, .013, .012)); rr = nb.mixf(m, rr, .65); h = nb.add(h, nb.mul(m, -.45))
    if weeps: w = nb.mul(runs(nb, pos, weeps, seed), fr); col = nb.mixc(w, col, (.2, .085, .032)); rr = nb.mixf(w, rr, .85)
    if damp:                                                                                  # water stands on the frame: brown from below, thin at the top, never an edge
        w = nb.mul(spots(nb, pos, damp, seed + 9, .75), fr); w = nb.mul(w, nb.add(.55, nb.mul(fine, .8))); col = nb.mixc(nb.mul(w, .85), col, nb.mixc(fine, (.11, .043, .016), (.27, .125, .05))); rr = nb.mixf(w, rr, .85)
    d, rough = field(nb, pos, marks, seed); d = least(nb, d, nb.sub(nb.add(2.3, nb.mul(rough, .9)), nb.mul(nb.edge(.003, .02, .2), .7)))
    col, rr, met, h = broken(nb, col, rr, 0.0, h, d, seed, primer=(.09, .05, .03), deep=.22, stain=.75)
    g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.02)), .25, .7), .7); return nb.mixc(g, col, (.03, .025, .018)), nb.mixf(g, rr, .85), met, h


def maker_ink():
    P = 1600; W, H = int(.56 * P), int(.2 * P); return picture('StandMaker', sans_mask(W, H, [('HARGROVE', W / 2, H * .33, .062 * P), ('& PELL', W / 2, H * .72, .05 * P)])), (-.28, 1.28, .56, .2)


def stand_specs(name, s, q):
    B = bool(s)
    boots = [((-.42, -.6, .12), (.16, .07, .05), .9), ((.62, -.4, .12), (.07, .16, .05), .8)] if not B else [((.4, -.62, .12), (.18, .06, .05), .9), ((-.68, -.26, .12), (.06, .13, .05), .8)]
    knock = [((.27, -.2, 1.05), (.05, .06, .09), .9), ((-.47, -.42, 3.05), (.07, .06, .06), .9)] if not B else [((-.28, -.2, .95), (.05, .06, .07), .9), ((.45, -.42, 3.5), (.07, .06, .07), .9)]
    grip = ((-.62, .42), (.7, -.1)) if not B else ((.55, .5), (-.68, -.24))
    if name == 'PedestalBody':
        return {'Cast': (coat, dict(base=SGREEN, seed=q, gloss=.27, wear=.62, rough_cast=.35, dust=.3, streaks=.45, tide=.5 if not B else .62, marks=boots + knock, inks=[(*maker_ink(), (.5, .46, .34), .85)],
                                    grease=[((0, -.44, 3.3), (.3, .14, .3), .9), ((.03 if B else -.04, -.46, 2.95), (.11, .13, .24), .9), ((.05 if B else -.05, -.36, 2.6), (.07, .16, .22), .75)],
                                    rust=[(-.36, 2.86, .5, .03, .8), (.3, 2.74, .34, .025, .7), (0, 1.8, .4, .03, .5)] if not B else [(.38, 2.86, .62, .03, .8), (-.2, 2.74, .3, .025, .6)],
                                    stains=[((.655 * math.cos(a), .655 * math.sin(a), .13), (.15, .15, .06), v) for a, v in zip([TAU * i / 6 + TAU / 12 for i in range(6)], (.6, .9, .5, .85, .7, .5) if not B else (.9, .5, .8, .5, .6, .9))])),
                'Bolt': (nut, dict(seed=q + 3, base=SGREEN)), 'Steel': (bare_steel, dict(seed=q + 5, rusty=.15)),
                'Brass': (yellow_metal, dict(seed=q + 4, dull=.7, fade=True, green=[((-.36, .1, 4.13), (.34, .3, .12), .7), ((-.48, .1, 4.3), (.09, .3, .3), .55), ((.3, -.34, 1.84), (.26, .25, .1), .6)] if not B else [((.5, .1, 4.52), (.09, .3, .42), .65), ((-.2, -.34, 2.24), (.3, .25, .08), .55)]))}
    if name == 'PedestalWheel':
        hub = [((0, W0 - .05, Z0), (.2, .22, .2), .7)]
        return {'Wheel': (coat, dict(base=RED, seed=q, gloss=.28, wear=.5, rough_cast=.2, primer=(.2, .16, .1), stain=.2, deep=.22, dust=.35, streaks=.25, grease=hub, marks=[((.36 if B else -.3, W0 - .03, Z0 + .22), (.05, .06, .05), .9), ((.1, W0, Z0 - .5), (.05, .06, .06), .8)])),
                'Rim': (bare_steel, dict(seed=q + 2, rusty=.75, bright=[((x, W0 - .05, Z0 + z), (.24, .1, .24), 1.0) for x, z in grip])), 'Brass': (yellow_metal, dict(seed=q + 4, bright=[((0, W0 - .17, Z0), (.08, .05, .08), .8)]))}
    chip = [((-.36, .15, 5.14), (.024, .04, .03), .7)] if not B else [((.425, .15, 4.7), (.016, .04, .035), .7)]
    damp = [((-.2, .15, 4.165), (.3, .1, .045), .9), ((.38, .15, 4.17), (.12, .1, .075), .8)] if not B else [((.12, .15, 4.165), (.4, .1, .035), .8), ((-.42, .15, 4.25), (.035, .1, .16), .8)]
    return {'Scale': (enamel, dict(seed=q, inks=[scale_ink()], marks=chip, damp=damp, weeps=[(-.36, 5.13, .3, .02, .75), (.3, 5.2, .1, .02, .5)] if not B else [(.425, 4.69, .3, .016, .75), (-.2, 5.24, .14, .02, .5)])), 'Plate': (enamel, dict(seed=q + 5, mid=(0, 2.02), half=(.4, .19), marks=[((-.05, -.39, 1.838), (.022, .04, .013), .7)] if not B else [((.385, -.39, 2.05), (.013, .04, .022), .7)], damp=[((-.08, -.39, 1.84), (.2, .1, .035), .85)] if not B else [((.12, -.39, 1.85), (.16, .1, .03), .8)], weeps=[] if not B else [(.38, 2.05, .13, .014, .7)])),
            'Brass': (yellow_metal, dict(seed=q + 7, dull=.6, bright=[((-.1, .03, 4.72), (.14, .1, .07), .8)]))}


def look_words():
    """The number is a label in the game; here a text object of the same size, one on each paint."""
    for x, w in ((-1.35, 'FILTER 1'), (1.35, 'FILTER 2')):
        cu = bpy.data.curves.new('t', 'FONT'); cu.body = w; cu.size = .15 * STUD; cu.font = bpy.data.fonts.load(FONTB, check_existing=True); cu.align_x = cu.align_y = 'CENTER'; o = bpy.data.objects.new('t', cu); o.location = Vector((x, -.3915, 2.02)) * STUD; o.rotation_euler = (math.pi / 2, 0, 0)
        m = bpy.data.materials.new('ink'); m.use_nodes = True; m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.014, .013, .012, 1); cu.materials.append(m); SCN.collection.objects.link(o)


if os.environ.get('BW_STAND'):
    soften = lambda p: None          # every bevel is in the profiles already
    SETS['Stand'] = (stand_body, stand_wheel, stand_scale); TWINS += ('Stand',); LIMIT.update(PedestalBody=3000, PedestalWheel=1600, PedestalScale=400); specs_for = stand_specs
    MOVES = {'PedestalWheel': ('turn', (0, W0, Z0), 'Y', 0, 180, .2, ['PedestalBody', 'PedestalScale']), 'PedestalScale_Pointer': ('slide', (0, 0, 0), 'Z', -.36, .24, .14, ['PedestalBody', 'PedestalWheel'])}
    SHOTS = {'stand': (('Stand',), 0, [('8studs', (0, -8.3, 4.7), (0, 0, 2.8), 50), ('near', (-2.7, -3.4, 4.7), (-1.35, -.35, 3.0), 66), ('foot', (2.6, -2.7, 3.2), (1.35, 0, 1.1), 62)])}
    if '--look' in ARGS or os.environ.get('BW_SHOW'): look_words()
    if os.environ.get('BW_SHOW'): show_baked()
    else: os.environ['BW_PAINT'] = 'Stand'; main_paint()
