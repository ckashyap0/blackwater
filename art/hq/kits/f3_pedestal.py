"""Floor 3 batch 3, B4: the painted filter pedestal (body, wheel, scale with pointer and number plate), two paints (M10).

Built in STUDS, scaled to metres at the end of each builder. Front is -Y, stands on z = 0. Sizes as in f3_work_at_hand.py (gate 2).
  python art/hq/assemble.py art/hq/kits/f3_pedestal.py <out.py>
  blender -b --factory-startup --python <out.py> -- <folder> --look [--quick]
What it is: a cast stand that shuts one filter. Who touched it last: the shift fitter, by the wheel, twice a day since 1962.
What the years did: boots took the paint off the foot, hands took it off the rim, grease ran from the gland, floods left a line.
"""
# kit-requires: f3_work_at_hand.py
KIT = 'F3Pedestal'
GREEN, CREAM, RED = (.093, .138, .107), (.55, .49, .35), (.18, .024, .016)      # works green, cream, oxide red (linear)
W0, Z0 = -1.05, 3.4         # the wheel's middle
FINE = '--old-limits' not in ARGS      # rounder parts: wheel 1,600 and body 2,400 triangles, asked from the lead 24 December


def piece(name, limit, cls, s):
    p = Prop(name + s, 'floor', texture_set='F3Ped' + (s or 'A'), density_class=cls); p.tri_limit = limit + 1
    return p


def hexa(p, key, r, h, at, to, a=0.0):
    q = Vector((0, 0, 1)).rotation_difference(Vector(to)).to_matrix().to_4x4() @ Matrix.Rotation(a, 4, 'Z')
    p.lathe(key, [(r, 0), (r, h * .74), (r * .78, h), (0, h)], Vector(at), rot=q, seg=6)


def body(s):
    p = piece('PedestalBody', 2400 if FINE else 2000, 'machine', s); C, B = 'Cast' + s, 'Bolt' + s
    p.box(C, (1.5, 1.5, .16), (0, 0, .08), bevel=.035, seg=1)
    for i, (x, y) in enumerate(((-.58, -.58), (.58, -.58), (.58, .58), (-.58, .58))):
        p.lathe(B, [(.12, .158), (.112, .181), (0, .183)], (x, y, 0), seg=18 if FINE else 12)
        hexa(p, B, .078, .085, (x, y, .18), (0, 0, 1), i * .7 + .2)
    p.lathe(C, [(.62, .15), (.59, .23), (.45, .33), (.355, .65), (.31, 2.2), (.35, 2.44), (.485, 2.6), (.492, 2.675), (.438, 2.765)], seg=36 if FINE else 28)
    flare = lambda r: next(z0 + (z1 - z0) * (r - r0) / (r1 - r0) for (r0, z0), (r1, z1) in (((0, .65), (.355, .65)), ((.355, .65), (.45, .33)), ((.45, .33), (.59, .23)), ((.59, .23), (.62, .15)), ((.62, .15), (9, .15))) if r <= r1)
    for a in (45, 135, 225, 315):                                                    # webs cast in one piece with the flare: they grow out of the column, wide fillets, the toe runs out into the plate
        q = math.radians(a); c, n = math.cos(q), math.sin(q); rings = []
        for r0, top, f in ((.33, .98, .1), (.385, .84, .15), (.45, .66, .17), (.53, .47, .165), (.61, .3, .14), (.7, .156, .07)):
            ring = []
            for t, k in ((f, 0), (f * .6, .2), (f * .3, .62), (f * .13, 1), (-f * .13, 1), (-f * .3, .62), (-f * .6, .2), (-f, 0)):
                low = flare(math.hypot(r0, t)); ring.append((c * r0 + n * t, n * r0 - c * t, low - .022 if k == 0 else low + max(top - low, .004) * k))
            rings.append(ring)
        loft(p, C, [k[::-1] for k in rings])                                         # this order faces outward: Roblox draws one side only
    p.box(C, (1.0, .92, 1.0), (0, 0, 3.24), bevel=.12, seg=2)
    p.lathe(C, [(.07, -.3), (.17, -.3), (.2, -.27), (.21, -.13), (.4, -.12), (.42, -.09), (.42, .0)], (0, -.45, Z0), axis='Y', seg=22)
    for i in range(6): a = TAU * i / 6 + .3; p.lathe(B, [(.046, 0), (.026, -.03), (0, -.032)][::-1], (.31 * math.cos(a), -.574, Z0 + .31 * math.sin(a)), axis='Y', seg=6)
    p.cyl('Steel' + s, .075, .3, (0, -.86, Z0), axis='Y', seg=12, bevel=0, caps=False)
    p.lathe(C, [(.32, 3.72), (.29, 3.87), (.17, 3.9), (.15, 3.99), (.06, 4.0)], seg=30 if FINE else 22)
    for x in (-.515, .515):
        p.box(C, (.06, .56, .56), (x, 0, 3.24), bevel=.02, seg=1); q = Vector((0, 0, 1)).rotation_difference(Vector((x, 0, 0))).to_matrix().to_4x4()
        for i, (y, z) in enumerate(((-.22, -.22), (.22, -.22), (.22, .22), (-.22, .22))): p.lathe(B, [(.038, 0), (.021, .025), (0, .027)], (math.copysign(.543, x), y, 3.24 + z), rot=q @ Matrix.Rotation(i * .9, 4, 'Z'), seg=6)
    p.box(C, (.3, .08, 1.6), (.32, .19, 4.4), bevel=.02, seg=1); p.box(C, (.76, .3, .09), (.24, .06, 5.19), bevel=.025, seg=1)
    p.box(C, (.72, .28, .34), (0, -.2, 1.9), bevel=.035, seg=1)                        # the pad cast for the number plate
    return metres(p)


def wheel(s):
    p = piece('PedestalWheel', 1600 if FINE else 1100, 'hand', s); K = 'Wheel' + s
    p.torus(K, .75, .075, (0, W0, Z0), axis='Y', seg=44 if FINE else 32, side=11)
    for i in range(5):
        a = TAU * i / 5 + TAU / 4; c, n = math.cos(a), math.sin(a); rings = []
        for r, w, t, dy in (((.13, .125, .11, .0), (.22, .072, .062, .02), (.37, .054, .047, .03), (.61, .062, .048, .014), (.725, .094, .056, .002)) if FINE else ((.13, .11, .1, .0), (.28, .056, .046, .03), (.44, .05, .042, .03), (.725, .085, .036, .004))):
            rings.append([(c * r - n * w * math.cos(k), W0 + dy + t * math.sin(k), Z0 + n * r + c * w * math.cos(k)) for k in [TAU * j / (10 if FINE else 8) for j in range(10 if FINE else 8)]])
        loft(p, K, [k[::-1] for k in rings])                                         # as above
    p.lathe(K, [(.07, -.178), (.11, -.175), (.152, -.155), (.174, -.115), (.18, .1)], (0, W0, Z0), axis='Y', seg=21)
    hexa(p, 'Steel' + s, .085, .07, (0, W0 - .165, Z0), (0, -1, 0), .4)
    return metres(p)


def sheet(co): return ((co[0] - .09) / .62, (co[2] - 4.02) / 1.06)


def scale(s):
    p = piece('PedestalScale', 400, 'hand', s); F, R = 'Scale' + s, 'Brass' + s
    def screw(x, y, z): p.lathe('Screw' + s, [(0, -.018), (.026, -.013), (.032, .004)], (x, y, z), axis='Y', seg=8)
    p.box(F, (.62, .05, 1.06), (.4, .12, 4.55), bevel=.014, seg=1, design=sheet)
    for z in (4.085, 5.043): screw(.4, .095, z)
    p.box('Plate' + s, (.62, .04, .25), (0, -.36, 1.9), bevel=.012, seg=1)
    for x in (-.268, .268): screw(x, -.38, 1.9)
    p.part('_Pointer', 'slides .6 studs with the brass spindle, OPEN at the top')
    p.lathe(R, [(.06, 3.5), (.056, 4.86), (0, 4.872)], seg=12)
    p.lathe(R, [(.06, 4.66), (.105, 4.672), (.105, 4.768), (.06, 4.78)], seg=12)
    # the arm: a flat finger with a slot, so the fitter can set it, held by one screw
    out = [(.08, .045), (.24, .045), (.335, .0), (.24, -.045), (.08, -.045), (.075, 0)]; inn = [(.115, .017), (.215, .017), (.232, 0), (.215, -.017), (.115, -.017), (.11, 0)]
    b = p.bm(); ring = lambda pts, y: [b.verts.new((x, y, 4.72 + z)) for x, z in pts]
    A, B, C, D = ring(out, .018), ring(inn, .018), ring(out, .046), ring(inn, .046); faces = []
    for i in range(6):
        j = (i + 1) % 6
        for q in ((A[i], A[j], B[j], B[i]), (C[j], C[i], D[i], D[j]), (A[j], A[i], C[i], C[j]), (B[i], B[j], D[j], D[i])): faces.append(b.faces.new(q))
    b.normal_update(); bmesh.ops.recalc_face_normals(b, faces=faces); p._finish_faces(faces, R, smooth=False)
    screw(.165, .016, 4.72)
    p.main(); return metres(p)


# ---------------------------------------------------------------------------- paint
def studs(nb): return tuple(nb.mul(q, 1 / STUD) for q in nb.xyz())
def near(nb, v, c, w, soft): return nb.smooth(nb.math('ABSOLUTE', nb.sub(v, c)), w + soft, w)
def least(nb, a, b): return nb.math('MINIMUM', a, b)
def most(nb, a, b): return nb.math('MAXIMUM', a, b)


def cells(nb, scale, seed):
    """Flat random value per flake, so a chip breaks along angular pieces."""
    v = nb.n('ShaderNodeVectorMath', 'Vector', _operation='ADD', **{}) if False else nb.vmul(nb.co(), (1, 1, 1))
    nd = nb.N.new('ShaderNodeVectorMath'); nd.operation = 'ADD'; nb.Lk.new(v, nd.inputs[0]); nd.inputs[1].default_value = (seed, seed * 1.3, seed * .7)
    return nb.xyz(nb.vor(scale, 'F1', 'Color', vec=nd.outputs[0]))[0]


def field(nb, pos, marks, seed):
    """Distance field of all chips on one surface: below 1 the paint is gone. marks = [(where, half size, raggedness)] in studs."""
    big, mid = nb.noise(18, 3, .55, seed=seed + 7.7), nb.noise(70, 4, .6, seed=seed + 3.4); f1, f2 = cells(nb, 95, seed + 1.1), cells(nb, 230, seed + 2.3)
    rough = nb.add(nb.add(nb.mul(nb.sub(big, .5), 2.6), nb.mul(nb.sub(mid, .5), .6)), nb.add(nb.mul(nb.sub(f1, .5), .55), nb.mul(nb.sub(f2, .5), .3)))
    d = 9.0
    for at, size, ragged in marks:
        q = [nb.mul(nb.sub(v, c), 1 / w) for v, c, w in zip(pos, at, size)]
        e = nb.math('SQRT', nb.add(nb.add(nb.mul(q[0], q[0]), nb.mul(q[1], q[1])), nb.mul(q[2], q[2]))); d = least(nb, d, nb.add(e, nb.mul(rough, ragged)))
    return d, rough


def broken(nb, col, rr, met, h, d, seed, primer=(.17, .05, .032), deep=.55, clean=0.0, stain=0.0):
    """Paint broken away where d < 1: a step at the edge, a primer rim from nothing to wide, rusted iron with a few rubbed high spots."""
    gone = nb.smooth(d, 1.03, .985); u = nb.noise(26, 5, .62, seed=seed + 21.0); v = nb.noise(110, 4, .6, seed=seed + 5.2)
    iron = nb.mul(gone, nb.smooth(nb.add(d, nb.add(nb.mul(nb.sub(u, .52), 1.9), nb.mul(nb.sub(cells(nb, 150, seed + 9.0), .5), .22))), .93, .87))
    rust = nb.mixc(nb.smooth(u, .3, .7), (.026, .013, .009), (.115, .046, .019)); rust = nb.mixc(nb.smooth(v, .52, .7, 0, .6), rust, (.028, .015, .011))
    rub = nb.mul(nb.smooth(nb.add(nb.mul(nb.sub(1.0, d), .55), nb.mul(nb.sub(v, .5), .9)), .34, .5), nb.add(.35, clean)); rust = nb.mixc(rub, rust, (.2, .185, .165))
    edge = nb.mul(gone, nb.smooth(d, .9, 1.0))
    if stain:                                                                                # rust creeps out under the coat and bleeds into it: the paint browns long before it breaks
        halo = nb.mul(nb.smooth(nb.add(d, nb.mul(nb.sub(v, .5), .5)), 1.75, 1.0), nb.mul(stain, nb.add(.35, nb.mul(u, .8)))); col = nb.mixc(halo, col, nb.mixc(v, (.04, .027, .016), (.07, .038, .02))); rr = nb.mixf(halo, rr, .82); edge = nb.mul(edge, .25); primer = (.05, .024, .015); rust = nb.mixc(.45, rust, (.03, .016, .011))
    col = nb.mixc(gone, col, nb.mixc(v, [c * .6 for c in primer], primer)); col = nb.mixc(iron, col, rust); col = nb.mixc(nb.mul(edge, nb.add(.35, nb.mul(u, .9))), col, (.012, .008, .007))
    lip = nb.mul(nb.smooth(d, 1.2, 1.03), nb.sub(1.0, gone))                                  # the coat lifts a little, dirt sits against it
    rr = nb.mixf(gone, rr, .78); rr = nb.mixf(iron, rr, nb.mixf(rub, nb.add(.78, nb.mul(v, .16)), .42)); met = nb.mixf(gone, met, nb.mul(nb.mul(iron, rub), .75))
    h = nb.add(nb.mul(h, nb.sub(1.0, nb.mul(gone, .5))), nb.add(nb.mul(lip, .1), nb.add(nb.mul(gone, -deep), nb.mul(iron, nb.add(-.14, nb.mul(nb.sub(v, .5), .28))))))
    return col, rr, met, h


FOOT = {'': [((-.72, -.74, .14), (.07, .04, .05), .8), ((.745, -.7, .12), (.035, .06, .07), .8)],
        'B': [((.71, -.74, .14), (.08, .04, .05), .8), ((-.745, -.68, .13), (.035, .06, .07), .8)]}


def cast(nb, s='', seed=0.0):
    x, y, z = pos = studs(nb); n = nb.nrm(); up = nb.smooth(n[2], .55, .9); fr = nb.smooth(n[1], -.2, -.75)
    big, fine, sand = nb.noise(3.2, 6, .6, seed=seed), nb.noise(60, 5, .62, seed=seed + 1.7), nb.noise(150, 3, .55, seed=seed + 2.2); wave = nb.noise(24, 4, .55, seed=seed + 6.0)
    col = nb.mixc(big, [c * .72 for c in GREEN], [c * 1.12 for c in GREEN]); col = nb.mixc(nb.smooth(fine, .42, .78, 0, .35), col, [c * .6 for c in GREEN])
    rr = nb.add(.38, nb.add(nb.mul(fine, .2), nb.mul(big, .12))); h = nb.add(nb.mul(sand, .34), nb.mul(wave, .75))                      # brushed gloss over a sand casting
    brush = nb.noise(30, 4, .6, stretch=(1, 1, .06), seed=seed + 13.0); h = nb.add(h, nb.mul(brush, .22)); col = nb.mixc(nb.smooth(brush, .5, .75, 0, .3), col, [c * .62 for c in GREEN])
    sag = nb.smooth(nb.noise(13, 5, .6, stretch=(1, 1, .16), seed=seed + 15.0), .6, .7); h = nb.add(h, nb.mul(sag, .35))                       # the coat ran a little when it was put on
    # a repair: somebody touched up one side with a newer, bluer green and stopped where the tin ran out
    px, pz, pw, ph = (.3, 1.15, .42, .42) if s else (-.34, 3.5, .36, .34); wavy = nb.mul(nb.sub(brush, .5), .5)
    new = nb.mul(nb.smooth(nb.add(nb.math('ABSOLUTE', nb.sub(x, px)), nb.mul(wavy, .3)), pw, pw - .04), nb.smooth(nb.add(nb.math('ABSOLUTE', nb.sub(z, pz)), nb.mul(wavy, .6)), ph, ph - .05)); new = nb.mul(new, nb.smooth(n[1], .2, -.1))
    col = nb.mixc(nb.mul(new, .8), col, nb.mixc(brush, (.075, .13, .118), (.105, .17, .15))); rr = nb.mixf(new, rr, nb.add(.3, nb.mul(brush, .14))); h = nb.add(h, nb.mul(new, .22))
    # damp runs down the wall of it for years: brown streaks, more under every ledge
    streak = nb.mul(nb.smooth(nb.noise(14, 7, .7, stretch=(1, 1, .07), seed=seed + 17.0), .47, .7), nb.sub(1.0, up)); col = nb.mixc(nb.mul(streak, .5), col, (.05, .042, .026)); rr = nb.add(rr, nb.mul(streak, .18))
    # the casting line down the middle of the front and back, filed flat in places
    line = nb.mul(near(nb, nb.add(x, nb.mul(nb.sub(wave, .5), .05)), .012, .003, .022), nb.mul(nb.smooth(nb.noise(11, 4, .6, seed=seed + 8.0), .5, .66), nb.mul(nb.smooth(z, .3, .4), nb.smooth(z, 3.68, 3.6)))); h = nb.add(h, nb.mul(line, .4))
    d, rough = field(nb, pos, FOOT[s], seed)
    e = nb.edge(.0042, .02, .2)                                                                 # hard edges near the floor and on the box lose paint first
    low = nb.smooth(z, .75, .1); d = least(nb, d, nb.sub(nb.add(1.95, nb.mul(rough, .95)), nb.mul(e, nb.add(.42, nb.mul(low, .2)))))
    # boots catch the top edge of the plate all the way round: a thin broken line on the edge itself, wider at the front, never a patch
    arr = nb.sub(most(nb, nb.math('ABSOLUTE', x), nb.math('ABSOLUTE', y)), .742); off = nb.math('SQRT', nb.add(nb.mul(arr, arr), nb.mul(nb.sub(z, .15), nb.sub(z, .15)))); where = nb.noise(4.5, 4, .6, seed=seed + 23.0)
    d = least(nb, d, nb.add(nb.add(nb.add(.3, nb.mul(off, 24)), nb.mul(rough, .42)), nb.add(nb.mul(nb.smooth(where, .66, .4), .9), nb.mul(nb.smooth(y, -.7, -.5), .25))))
    met = 0.0
    # old water stood on this floor: a pale line at half a stud, brown below it
    wob = nb.mul(nb.sub(nb.noise(5, 5, .6, seed=seed + 4.4), .5), .1); lv = nb.add(z, wob); wet = nb.mul(nb.smooth(nb.add(lv, nb.mul(nb.sub(fine, .5), .3)), .85, .3), nb.sub(1.0, up))
    col = nb.mixc(nb.mul(wet, nb.add(.25, nb.mul(big, .35))), col, (.085, .06, .035)); rr = nb.mixf(wet, rr, .74)
    # dust and grit on the flat tops, thick in the corners
    ao = nb.ao(.05); dust = nb.mul(up, nb.smooth(nb.add(nb.noise(13, 7, .68, seed=seed + 3.3), nb.mul(nb.sub(1.0, ao), .5)), .42, .8)); col = nb.mixc(nb.mul(dust, .72), col, (.12, .105, .075)); rr = nb.mixf(dust, rr, .92)
    grime = nb.mul(nb.smooth(nb.add(nb.sub(1.0, ao), nb.mul(nb.sub(fine, .5), .3)), .28, .75), nb.mixf(nb.mul(nb.smooth(z, .175, .2), nb.smooth(z, 1.1, 1.0)), .8, .25)); col = nb.mixc(grime, col, (.035, .03, .022)); rr = nb.mixf(grime, rr, .84)
    # grease from the gland: down the gearbox, over the lip, a thin tongue on the column
    gx = nb.add(x, nb.mul(nb.sub(nb.noise(9, 4, .55, stretch=(.4, .4, 1), seed=seed + 5.5), .5), .16)); side = .05 if s else -.04
    run = nb.mul(fr, nb.mul(nb.smooth(nb.math('ABSOLUTE', nb.sub(gx, side)), nb.mixf(nb.smooth(z, 1.95, 3.3), .03, .21), nb.mixf(nb.smooth(z, 1.95, 3.3), .008, .1)), nb.mul(nb.smooth(z, 2.02, 2.4), nb.smooth(z, 3.42, 3.3))))
    seat = nb.mul(fr, nb.smooth(nb.add(nb.math('SQRT', nb.add(nb.mul(x, x), nb.mul(nb.sub(z, Z0), nb.sub(z, Z0)))), nb.mul(nb.sub(fine, .5), .12)), .3, .2)); oil = most(nb, run, seat)
    col = nb.mixc(nb.mul(oil, .86), col, nb.mixc(fine, (.012, .01, .008), (.035, .026, .015))); rr = nb.mixf(oil, rr, nb.add(.2, nb.mul(fine, .22))); h = nb.add(h, nb.mul(oil, .35)); met = nb.mul(met, nb.sub(1.0, oil))
    # rust weeps from the foot bolts and from under the cover, downhill
    weep = 0.0
    for bx, by, wide, ox, oy, amt in (((-.58, -.58, .15, .03, -.02, .6), (.58, -.58, .1, 0, 0, .45), (.58, .58, .2, .04, .05, .9), (-.58, .58, .13, -.03, 0, .6)) if not s else ((-.58, -.58, .1, 0, -.02, .5), (.58, -.58, .19, .03, -.06, .85), (.58, .58, .12, 0, 0, .5), (-.58, .58, .17, -.05, .03, .8))):
        bx, by = bx + ox, by + oy; q = nb.math('SQRT', nb.add(nb.mul(nb.sub(x, bx), nb.sub(x, bx)), nb.mul(nb.sub(y, by), nb.sub(y, by)))); weep = most(nb, weep, nb.mul(nb.mul(nb.smooth(nb.add(q, nb.mul(rough, .13)), wide + .06, wide - .05), nb.smooth(z, .3, .2)), amt))
    sx, end = (.17, 2.86) if s else (-.25, 2.9); drip = nb.mul(fr, nb.mul(near(nb, nb.add(gx, nb.mul(nb.sub(fine, .5), .03)), sx, .012, .03), nb.mul(nb.smooth(z, end, 3.12), nb.smooth(z, 3.2, 3.14))))
    weep = nb.mul(most(nb, weep, nb.mul(drip, .8)), nb.add(.45, nb.mul(fine, .6))); col = nb.mixc(weep, col, nb.mixc(fine, (.055, .021, .01), (.16, .066, .026))); rr = nb.mixf(weep, rr, .88)
    col, rr, met, h = broken(nb, col, rr, met, h, nb.add(d, nb.add(nb.mul(oil, 2.0), nb.mul(nb.mul(nb.smooth(z, .185, .21), nb.smooth(z, 1.05, 1.0)), 2.0))), seed, deep=.3, stain=.85)      # nothing reaches the paint between the ribs
    return col, rr, met, h


GRIP = {'': ((158, .86, .8), (34, .55, 1.0)), 'B': ((112, .6, 1.0), (330, .84, .85))}          # degrees round the rim where two hands take it


def rim(nb, s='', seed=0.0):
    x, y, z = pos = studs(nb); n = nb.nrm(); dz = nb.sub(z, Z0); r = nb.math('SQRT', nb.add(nb.mul(x, x), nb.mul(dz, dz))); inv = nb.math('DIVIDE', 1.0, nb.add(r, .001))
    big, fine = nb.noise(6, 6, .6, seed=seed), nb.noise(75, 5, .62, seed=seed + 1.2); sand = nb.noise(170, 3, .5, seed=seed + 2.0)
    col = nb.mixc(big, [c * .66 for c in RED], [c * 1.1 for c in RED]); col = nb.mixc(nb.smooth(fine, .45, .8, 0, .4), col, [c * .5 for c in RED]); rr = nb.add(.34, nb.mul(fine, .22)); h = nb.add(nb.mul(sand, .1), nb.mul(nb.noise(30, 4, .5, seed=seed + 4.0), .3))
    outer = nb.smooth(r, .64, .7); hold = .0
    for a, lo, amt in GRIP[s]:
        q = math.radians(a); hold = most(nb, hold, nb.mul(nb.smooth(nb.mul(nb.add(nb.mul(x, math.cos(q)), nb.mul(dz, math.sin(q))), inv), lo - .55, 1.0), amt))
    out = nb.mul(nb.add(nb.mul(n[0], x), nb.mul(n[2], dz)), inv); crown = nb.smooth(nb.add(nb.mul(n[1], -.72), nb.mul(out, .62)), -.12, 1.0)      # palms rub the front and outside of the tube, never its back
    touch = nb.mul(outer, nb.mul(crown, nb.add(.34, nb.mul(hold, .66))))
    d, rough = field(nb, pos, [((.05, W0 - .04, Z0 - .82), (.09, .06, .04), .8), ((.36 if s else -.3, W0 - .02, Z0 + .2), (.05, .06, .04), 1.0), ((.13, W0 - .12, Z0 - .1), (.05, .07, .05), 1.0)], seed)
    d = least(nb, d, nb.add(nb.sub(2.1, nb.mul(touch, .3)), nb.mul(rough, .72)))
    col, rr, met, h = broken(nb, col, rr, 0.0, h, d, seed, primer=(.2, .16, .1), deep=.22, clean=.1)      # grey-buff undercoat below red
    # rubbed where the palms go. No edge anywhere: gloss first, then thin dark red, then the high grains of the casting show, then most of it is iron
    grain = nb.add(nb.mul(nb.sub(nb.noise(95, 6, .7, seed=seed + 12.0), .5), 1.5), nb.mul(nb.sub(nb.noise(26, 5, .65, seed=seed + 9.0), .5), .9)); slow = nb.mul(nb.sub(nb.noise(7, 4, .6, seed=seed + 19.0), .5), .5)
    soft = nb.add(nb.mul(outer, nb.mul(crown, nb.add(.16, nb.mul(hold, .84)))), slow)
    thin, bare = nb.smooth(soft, .08, .62), nb.mul(nb.mul(nb.smooth(nb.add(soft, nb.mul(grain, .62)), .5, .8), nb.smooth(soft, .3, .75)), .92)
    col = nb.mixc(nb.mul(thin, .62), col, (.07, .017, .012)); rr = nb.mixf(thin, rr, .4)
    col = nb.mixc(bare, col, nb.mixc(nb.noise(12, 5, .6, stretch=(1, .3, 1), seed=seed + 14.0), (.07, .056, .046), (.17, .15, .13))); rr = nb.mixf(bare, rr, nb.add(.46, nb.mul(fine, .16))); met = nb.mixf(bare, met, .55); h = nb.mixf(bare, h, nb.mul(h, .5))
    film = nb.mul(outer, nb.mul(nb.smooth(big, .35, .7), .5)); col = nb.mixc(film, col, (.035, .024, .015))                               # hand dirt on the paint that is left
    # grease from the shaft: thick round the nut and in the roots of the spokes, dragged out along them by gloves
    ao = nb.ao(.03); lump = nb.noise(28, 5, .62, seed=seed + 24.0); reach = nb.add(r, nb.add(nb.mul(nb.sub(nb.noise(9, 5, .65, seed=seed + 25.0), .5), .3), nb.mul(nb.sub(lump, .5), .1)))
    g = most(nb, nb.mul(nb.smooth(reach, .3, .17), .97), nb.mul(nb.smooth(nb.sub(1.0, ao), .35, .85), .6)); smear = nb.mul(nb.smooth(reach, .58, .24), .7)
    col = nb.mixc(smear, col, (.03, .014, .009)); rr = nb.mixf(smear, rr, .42)
    col = nb.mixc(g, col, nb.mixc(lump, (.009, .007, .005), (.024, .017, .01))); rr = nb.mixf(g, rr, nb.add(.34, nb.mul(lump, .34))); met = nb.mul(met, nb.sub(1.0, g)); h = nb.add(h, nb.mul(g, nb.mul(lump, 1.5)))
    hands = nb.mul(nb.sub(1.0, outer), nb.smooth(nb.noise(9, 6, .65, seed=seed + 16.0), .42, .68)); col = nb.mixc(nb.mul(hands, .6), col, (.03, .018, .012)); rr = nb.mixf(hands, rr, .5)      # greasy gloves on the spokes
    dust = nb.mul(nb.smooth(n[2], .5, .95), nb.mul(nb.sub(1.0, outer), nb.smooth(big, .35, .65))); col = nb.mixc(nb.mul(dust, .35), col, (.12, .1, .075)); rr = nb.mixf(dust, rr, .9)
    return col, rr, met, h


INK = {}
SURF_W = {}
def ink_map():
    """OPEN and SHUT with five marks between them, engraved and filled. White = ink."""
    if 'm' not in INK:
        W, H = 744, 1272; px = lambda u: u * 1200; row = lambda z: H - px(z - 4.02); items = [('OPEN', px(.462), row(4.96), px(.082)), ('SHUT', px(.462), row(4.36), px(.09))]
        m = sans_mask(W, H, items)[...] ; m = np.array(m, float)
        for k in range(5):
            z = 4.36 + k * .15; a = int(row(z)); long = k in (0, 4); m[a - 6:a + 6, int(px(.262)):int(px(.262 + (.05 if not long else .062)))] = 1
        for z0, z1 in ((4.36, 4.96),): m[int(row(z1)) - 6:int(row(z0)) + 6, int(px(.252)):int(px(.262))] = 1
        INK['m'] = to_bpy('ScaleInk', np.dstack([m, m, m]).astype(np.float32), 'Non-Color')
    return INK['m']


def enamel_plate(nb, s='', seed=0.0, scale=True):
    x, y, z = pos = studs(nb); n = nb.nrm(); fr = nb.smooth(n[1], -.8, -.95); fine = nb.noise(80, 5, .6, seed=seed + 1.0); big = nb.noise(8, 6, .62, seed=seed)
    col = nb.mixc(big, [c * .7 for c in CREAM], CREAM); col = nb.mixc(nb.smooth(fine, .5, .8, 0, .3), col, [c * .55 for c in CREAM]); rr = nb.add(.26, nb.mul(fine, .18)); h = nb.mul(nb.noise(60, 3, .5, seed=seed + 2.0), .06)
    if scale: marks = [((.4, .1, 4.085), (.05, .05, .046), .5)] if s else [((.4, .1, 5.043), (.048, .05, .045), .5)]      # the enamel cracked under one screw
    else: marks = [((-.31 if s else .3, -.38, 1.79), (.05, .05, .04), .9)]
    if scale:
        m = nb.mul(nb.xyz(nb.img(ink_map()))[0], fr); worn = nb.smooth(nb.noise(14, 5, .65, seed=seed + 7.0), .34, .5); col = nb.mixc(nb.mul(m, nb.add(.55, nb.mul(worn, .4))), col, (.016, .015, .014)); rr = nb.mixf(m, rr, .7); h = nb.add(h, nb.mul(m, -.45))
    d, rough = field(nb, pos, marks, seed); d = least(nb, d, nb.sub(nb.add(2.3, nb.mul(rough, .9)), nb.mul(nb.edge(.003, .02, .2), .7)))
    col, rr, met, h = broken(nb, col, rr, 0.0, h, d, seed, primer=(.03, .035, .05), deep=.3)                      # vitreous enamel: blue-black ground coat under the cream
    screws = ((.4, 4.085), (.4, 5.043)) if scale else ((-.268, 1.9), (.268, 1.9)); weep = 0.0
    for sx, sz in screws:
        wx = nb.add(nb.sub(x, sx), nb.mul(nb.sub(nb.noise(20, 4, .5, seed=seed + sz), .5), .05)); below = nb.sub(sz, z)
        weep = most(nb, weep, nb.mul(nb.smooth(nb.math('ABSOLUTE', wx), .034, .008), nb.mul(nb.smooth(below, -.01, .02), nb.smooth(nb.add(below, nb.mul(nb.sub(fine, .5), .1)), .2, .03))))
    weep = nb.mul(nb.mul(weep, fr), .75); col = nb.mixc(weep, col, (.23, .095, .035)); rr = nb.mixf(weep, rr, .85)
    film = nb.mul(nb.smooth(nb.noise(5, 7, .68, stretch=(1, 1, .16), seed=seed + 4.0), .4, .66), .7); col = nb.mixc(film, col, (.15, .115, .065)); rr = nb.add(rr, nb.mul(film, .3))
    if scale:      # yellowed from the edges in, wiped only where people read it
        rimd = most(nb, nb.smooth(nb.math('ABSOLUTE', nb.sub(x, .4)), .17, .31), nb.smooth(nb.math('ABSOLUTE', nb.sub(z, 4.55)), .4, .53)); old = nb.mul(nb.smooth(nb.add(rimd, nb.mul(nb.sub(nb.noise(16, 6, .66, seed=seed + 18.0), .5), 1.3)), .35, 1.1), .75)
        col = nb.mixc(old, col, (.12, .078, .034)); rr = nb.mixf(old, rr, .62)
    g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.02)), .25, .7), .7); col = nb.mixc(g, col, (.03, .025, .018)); return col, nb.mixf(g, rr, .85), met, h


def brass(nb, s='', seed=0.0):
    x, y, z = studs(nb); fine, big = nb.noise(90, 5, .6, seed=seed), nb.noise(12, 6, .65, seed=seed + 3.0); ring = nb.noise(60, 4, .6, stretch=(.05, .05, 1), seed=seed + 5.0); old = nb.smooth(big, .38, .66)
    col = nb.mixc(ring, (.42, .27, .085), (.6, .42, .16)); col = nb.mixc(nb.mul(old, .8), col, nb.mixc(fine, (.1, .06, .024), (.2, .125, .045))); g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.02)), .2, .65), .85)
    rad = nb.math('SQRT', nb.add(nb.mul(x, x), nb.mul(y, y))); turn = nb.math('ARCTAN2', y, x); th = nb.mul(nb.math('SINE', nb.add(nb.mul(z, TAU / .042), turn)), nb.smooth(rad, .066, .062)); root = nb.mul(nb.smooth(th, -.1, -.9), .75)      # a rising stem is threaded
    # grease: packed in the thread, thickest where the stem leaves the cap, wiped thin in places by a glove
    lump = nb.noise(34, 5, .65, seed=seed + 8.0); patch = nb.smooth(nb.noise(6, 5, .65, seed=seed + 9.0), .36, .62); stem = nb.mul(nb.smooth(rad, .072, .066), nb.smooth(z, 4.86, 4.8))
    fill = nb.mul(stem, nb.smooth(nb.add(nb.mul(th, -.5), nb.add(nb.mul(patch, 1.1), nb.mul(nb.sub(lump, .5), 1.1))), .12, .6)); low = nb.smooth(nb.add(z, nb.mul(nb.sub(big, .5), .5)), 4.5, 4.05); pack = most(nb, fill, nb.mul(stem, low))
    g = most(nb, most(nb, g, nb.mul(pack, .93)), root); col = nb.mixc(g, col, nb.mixc(lump, (.014, .011, .007), (.032, .022, .011)))
    rr = nb.mixf(g, nb.add(nb.mixf(old, .36, .55), nb.mul(ring, .1)), nb.add(.3, nb.mul(lump, .3))); th = nb.mul(th, nb.sub(1.0, nb.mul(pack, .6)))
    return col, rr, nb.mixf(g, .85, .05), nb.add(nb.add(nb.mul(ring, .06), nb.mul(th, .5)), nb.mul(pack, nb.mul(lump, .55)))


def bolts(nb, s='', seed=0.0, slot=None):
    fine, big = nb.noise(85, 5, .64, seed=seed), nb.noise(22, 5, .6, seed=seed + 2.0); e = nb.mul(nb.edge(.004, .02, .22), nb.smooth(big, .4, .6)); g = nb.smooth(nb.sub(1.0, nb.ao(.02)), .25, .7)
    col = nb.mixc(fine, (.035, .016, .01), (.15, .06, .024)); col = nb.mixc(nb.smooth(big, .5, .68, 0, .7), col, [c * .7 for c in GREEN]); col = nb.mixc(e, col, (.24, .225, .2)); rr = nb.mixf(e, nb.add(.6, nb.mul(fine, .3)), .36); met = nb.mul(e, .85); h = nb.mul(fine, .25)
    if not slot:
        x, y, z = studs(nb); qx, qy = nb.smooth(x, -.02, .02), nb.smooth(y, -.02, .02); foot = nb.smooth(z, .5, .4); a1 = nb.mul(foot, nb.mul(qx, nb.sub(1.0, qy)) if not s else nb.mul(nb.sub(1.0, qx), nb.sub(1.0, qy))); a2 = nb.mul(foot, nb.mul(nb.sub(1.0, qx), qy) if not s else nb.mul(qx, nb.sub(1.0, qy)))
        kept = nb.mul(a1, nb.smooth(nb.add(big, nb.mul(nb.edge(.004, .02, .22), -.35)), .3, .36)); col = nb.mixc(kept, col, nb.mixc(fine, [c * .6 for c in GREEN], GREEN)); rr = nb.mixf(kept, rr, .45)      # one still has its paint
        zinc = nb.mul(a2, .9); col = nb.mixc(zinc, col, nb.mixc(big, (.09, .088, .08), (.2, .198, .185))); rr = nb.mixf(zinc, rr, .5); met = nb.mixf(zinc, met, .7)      # one was replaced
    if slot:
        x, y, z = studs(nb); cut = 0.0
        for cx, cz, a in slot: cut = most(nb, cut, nb.mul(near(nb, nb.add(nb.mul(nb.sub(x, cx), -math.sin(a)), nb.mul(nb.sub(z, cz), math.cos(a))), 0, .0055, .003), nb.mul(near(nb, x, cx, .04, .01), near(nb, z, cz, .04, .01))))
        col = nb.mixc(cut, col, (.012, .008, .006)); met = nb.mul(met, nb.sub(1.0, cut)); h = nb.add(h, nb.mul(cut, -1.2))
    return nb.mixc(nb.mul(g, .8), col, (.02, .016, .012)), nb.mixf(g, rr, .85), met, h


def steel(nb, s='', seed=0.0):
    fine, ring = nb.noise(90, 5, .6, seed=seed), nb.noise(40, 5, .6, stretch=(1, .1, 1), seed=seed + 4.0); g = nb.smooth(nb.add(nb.sub(1.0, nb.ao(.03)), nb.mul(nb.sub(ring, .5), .5)), .2, .7)
    return nb.mixc(g, nb.mixc(ring, (.13, .12, .11), (.33, .31, .28)), (.016, .013, .01)), nb.mixf(g, nb.add(.26, nb.mul(fine, .2)), .4), nb.mixf(g, .9, .3), nb.mul(fine, .1)


SLOTS = {'': [(.4, 4.085, .4), (.4, 5.043, 1.9), (-.268, 1.9, 1.2), (.268, 1.9, -.3), (.165, 4.72, .9)], 'B': [(.4, 4.085, 2.4), (.4, 5.043, .1), (-.268, 1.9, -.7), (.268, 1.9, .8), (.165, 4.72, 1.7)]}
SPECS = {}
for _s, _q in (('', 0.0), ('B', 31.7)):
    SPECS.update({'Cast' + _s: (cast, dict(s=_s, seed=_q)), 'Wheel' + _s: (rim, dict(s=_s, seed=_q)), 'Scale' + _s: (enamel_plate, dict(s=_s, seed=_q)), 'Plate' + _s: (enamel_plate, dict(s=_s, seed=_q + 5, scale=False)),
                  'Brass' + _s: (brass, dict(s=_s, seed=_q)), 'Bolt' + _s: (bolts, dict(s=_s, seed=_q)), 'Screw' + _s: (bolts, dict(s=_s, seed=_q + 3, slot=SLOTS[_s])), 'Steel' + _s: (steel, dict(s=_s, seed=_q))})


# ---------------------------------------------------------------------------- pictures
def look(objs, views, res):
    """The baked pedestal on a stand-in of the filter gallery: dark tiles, wet concrete, one warm lamp, or a torch. The camera is a player's (70 degrees)."""
    sc = SCN; sc.render.engine = 'CYCLES'; sc.cycles.samples = 32; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 4; sc.render.resolution_x = sc.render.resolution_y = res; sc.view_settings.view_transform = 'AgX'
    w = sc.world = bpy.data.worlds.new('w'); w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.05, .06, .07, 1)
    def plain(name, rgb, rough, tiles=False):
        nb = NB(name); n = nb.noise(2, 7, .65); f = nb.noise(40, 4, .6, seed=3); c = nb.mixc(nb.add(nb.mul(n, .7), nb.mul(f, .3)), [q * .5 for q in rgb], rgb)
        if tiles:
            x, y, z = studs(nb); jx, jz = (nb.math('ABSOLUTE', nb.sub(nb.math('FRACT', nb.mul(v, 1 / .54)), .5)) for v in (x, z)); c = nb.mixc(nb.smooth(most(nb, jx, jz), .47, .485), c, (.02, .02, .018))
        sh = nb.n('ShaderNodeBsdfPrincipled', Base__Color=c, Roughness=nb.add(rough, nb.mul(n, .3))); nb.n('ShaderNodeOutputMaterial', None, Surface=sh); return nb.mat
    def slab(size, at, m):
        me = bpy.data.meshes.new('s'); b = bmesh.new(); bmesh.ops.create_cube(b, size=1); bmesh.ops.scale(b, vec=Vector(size) * STUD, verts=b.verts); bmesh.ops.translate(b, vec=Vector(at) * STUD, verts=b.verts); b.to_mesh(me); b.free(); me.materials.append(m); o = bpy.data.objects.new('s', me); sc.collection.objects.link(o)
    slab((60, 60, .1), (0, 0, -.05), plain('floor', (.13, .125, .11), .5)); slab((60, .2, 14), (0, 2.4, 7), plain('wall', (.11, .15, .13), .25, True))
    ink = bpy.data.materials.new('ink'); b = ink.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (.02, .02, .02, 1); b.inputs['Roughness'].default_value = .7
    for off, word in ((0, 'FILTER 1'), (6, 'FILTER 2')):                                        # in the game this is a label in Arimo, one per filter
        cu = bpy.data.curves.new('t', 'FONT'); cu.body = word; cu.size = .13 * STUD; cu.font = bpy.data.fonts.load(FONTB, check_existing=True); cu.align_x = cu.align_y = 'CENTER'; o = bpy.data.objects.new('t', cu); o.data.materials.append(ink); o.location = Vector((off, -.3815, 1.9)) * STUD; o.rotation_euler = (math.pi / 2, 0, 0); sc.collection.objects.link(o)
    for o in objs: o.hide_render = False; o.matrix_world = Matrix.Translation(Vector((6 if o.name.split('_')[0].endswith('B') else 0, 0, (0 if '_Pointer' not in o.name else -.36 if 'B_' in o.name else .24))) * STUD)
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_start = .01
    def lamp(kind, at, to, rgb, size=.3):
        d = bpy.data.lights.new('l', kind); d.color = rgb; o = bpy.data.objects.new('l', d); o.location = Vector(at) * STUD; o.rotation_euler = (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y').to_euler(); sc.collection.objects.link(o)
        if kind == 'AREA': d.size = size
        return o
    warm = lamp('AREA', (-4.5, -4.5, 9.5), (0, 0, 2.5), (1, .78, .52), .5); cool = lamp('AREA', (9, -8, 8), (2, 0, 2.5), (.6, .78, 1), 1.5); torch = lamp('SPOT', (0, 0, 0), (0, 0, 1), (.95, .97, 1)); torch.data.spot_size = math.radians(52); torch.data.spot_blend = .8; torch.data.shadow_soft_size = .01
    pick = ARGS[ARGS.index('--views') + 1].split(',') if '--views' in ARGS else None
    for name, at, to, lens, light in views:
        if pick and name not in pick: continue
        at, to = Vector(at), Vector(to); cam.data.angle = math.radians(lens); cam.location = at * STUD; cam.rotation_euler = (to - at).to_track_quat('-Z', 'Y').to_euler(); on = light == 'torch'
        warm.data.energy = 5 if on else 95; cool.data.energy = 2 if on else 32; bg.inputs[1].default_value = .12 if on else .5; hand = at + Vector((.5, 0, -.4)); torch.location = hand * STUD; torch.rotation_euler = (to - hand).to_track_quat('-Z', 'Y').to_euler(); torch.data.energy = 60 * ((to - at).length * STUD) ** 2 if on else 0
        sc.render.filepath = os.path.join(PREV, name + '.png'); bpy.ops.render.render(write_still=True); log('look', name)


VIEWS = [('ped_3studs', (1.5, -4.2, 4.6), (0, -.4, 2.9), 70, 'lamp'), ('ped_foot_1stud', (-.7, -2.2, 1.9), (-.1, -.5, .45), 60, 'lamp'), ('ped_wheel_1stud', (.7, -2.4, 4.3), (.05, -.8, 3.4), 60, 'lamp'), ('ped_scale_1stud', (.75, -1.35, 4.9), (.3, 0, 4.6), 60, 'lamp'),
         ('ped_torch', (-1.7, -3.6, 4.6), (0, -.3, 2.7), 65, 'torch'), ('ped_side', (3.3, -1.7, 4.2), (0, -.2, 2.6), 65, 'lamp'), ('ped_8studs', (3.0, -8.4, 4.6), (2.8, 0, 2.6), 70, 'lamp'), ('ped_two', (4.6, -4.4, 4.6), (5.8, -.3, 2.6), 70, 'lamp')]


def main():
    ps = [f(s) for s in ('', 'B') for f in (body, wheel, scale)]
    run_kit(KIT, ps, SPECS, resolutions={'F3PedA': (2048, 2048), 'F3PedB': (2048, 2048)})
    if '--shape' in ARGS: return
    path = os.path.join(OUT, 'manifest.json'); man = json.load(open(path))
    for m in man['meshes']:
        s = 'B' if m['prop'].endswith('B') else ''
        if m['prop'].startswith('PedestalWheel'): m['moves'] = dict(kind='turn', pivot=[0, Z0, W0], axis=[0, 0, 1], **{'from': 0, 'to': 180}, hub=.2, against=['PedestalBody' + s, 'PedestalScale' + s])
        if m['name'].endswith('_Pointer'): m['moves'] = dict(kind='slide', pivot=[0, 0, 0], axis=[0, 1, 0], **{'from': -.36, 'to': .24}, hub=.14, against=['PedestalBody' + s, 'PedestalWheel' + s])
    json.dump(man, open(path, 'w'), indent=2)
    if '--look' in ARGS: look([o for o in SCN.objects if o.name.startswith('Pedestal')], VIEWS, 700 if QUICK else 1000)


if not os.environ.get('BW_NOMAIN'):
    main()
