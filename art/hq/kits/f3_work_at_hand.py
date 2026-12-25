"""Floor 3 batch 3, work at hand (B1, B3, B4, B5, C1). Gate 2: grey shapes at the right size.

Built in STUDS, scaled to metres at the end of each builder. Front is -Y, floor props stand on z = 0, wall props have the wall at y = 0.
  python art/hq/assemble.py art/hq/kits/f3_work_at_hand.py <out.py>
  blender -b --factory-startup --python <out.py> -- <folder> --rough      shapes only: sizes.json, sheet pictures, one FBX
"""
KIT = 'F3WorkAtHand'
LIMIT = {}        # mesh name -> most triangles (tasks/R63_quality_bar.md)
AT = {}           # moving part -> (pivot in studs, axis)


def mesh(name, limit, cls='hand', kind='floor'):
    p = Prop(name, kind, texture_set=KIT, density_class=cls)
    p.tri_limit = limit; LIMIT[name] = limit
    return p


def metres(p):
    for b in p.parts.values(): bmesh.ops.scale(b, vec=Vector((STUD,) * 3), verts=b.verts)
    return p


def arc(c, r, a0, a1, n, plane='YZ'):
    out = []
    for i in range(n + 1):
        a = math.radians(a0 + (a1 - a0) * i / n); u, v = r * math.cos(a), r * math.sin(a)
        out.append((c[0], c[1] + u, c[2] + v) if plane == 'YZ' else (c[0] + u, c[1], c[2] + v))
    return out


def shift(faces, dx, dz):
    for v in {v for f in faces for v in f.verts}: v.co.x += dx; v.co.z += dz


def frame_at(p, key, w, h, prof, x, y0, zc):
    shift(rect_frame(p, key, w, h, prof, y0=y0, zc=zc), x, 0)


def flange(p, key, at, axis, r, t=.07, bolts=4, seg=16):
    p.cyl(key, r, t, at, axis=axis, seg=seg, bevel=.015)
    for i in range(bolts):
        a = TAU * (i + .5) / bolts; u, v = r * .74 * math.cos(a), r * .74 * math.sin(a); s = t / 2
        if axis == 'Z': p.cyl('Bolt', .035, .05, (at[0] + u, at[1] + v, at[2] + s + .02), seg=6, bevel=0)
        else: p.cyl('Bolt', .035, .05, (at[0] + u, at[1] - s - .02, at[2] + v), axis='Y', seg=6, bevel=0)


# ---------------------------------------------------------------------------- B3 sample point
def sample_board():
    p = mesh('SamplePointBoard', 2400, 'machine')
    p.box('Green', (3.6, .12, 3.0), (0, -.06, 4.3), bevel=.03, seg=1)
    rect_frame(p, 'Green', 3.6, 3.0, [(0, 0), (0, -.09), (.05, -.11), (.14, -.11), (.14, 0)], y0=-.12, zc=4.3)
    for x in (-1.72, 1.72):
        for z in (2.9, 5.7): p.cyl('Bolt', .045, .05, (x, -.25, z), axis='Y', seg=6, bevel=0)
    # trough: rolled edge, sloping inside, top at 3.2
    w, d, z1, y0 = 3.1, .95, 3.2, -.13
    def ring(iw, y_f, y_b, z): return [(-iw / 2, y_f, z), (iw / 2, y_f, z), (iw / 2, y_b, z), (-iw / 2, y_b, z)]
    yf = y0 - d
    loft(p, 'Enamel', [ring(w - .5, yf + .22, y0, z1 - .62), ring(w - .1, yf + .05, y0, z1 - .1), ring(w, yf, y0, z1 - .07), ring(w, yf, y0, z1),
                       ring(w - .1, yf + .05, y0 - .125, z1 - .002), ring(w - .46, yf + .22, y0 - .16, z1 - .44), ring(.3, y0 - .55, y0 - .35, z1 - .5)])
    b = p.bm()
    for r in (ring(w - .5, yf + .22, y0, z1 - .62), ring(.3, y0 - .55, y0 - .35, z1 - .5)[::-1]):
        f = b.faces.new([b.verts.new(Vector(v)) for v in r][::-1]); p._finish_faces([f], 'Enamel')
    p.sweep('Enamel', [(-w / 2, y0, z1), (-w / 2, yf, z1), (w / 2, yf, z1), (w / 2, y0, z1)], .055, seg=8, miter=True)
    for x in (-1.2, 1.2):       # cast brackets under the trough
        p.sweep('Green', [(x - .04, 0, 0), (x + .04, 0, 0)], prof=prof_yz_alongX([(-.12, 2.1), (-.2, 2.1), (y0 - .6, 2.62), (-.12, 2.62)]), ref=(0, 0, 1))
    # waste pipe with its trap, down into the floor
    yd = y0 - .45; r = .1
    pts = [(0, yd, 2.62), (0, yd, 2.05)] + [(0, yd + .2 - .2 * math.cos(a), 2.05 - .2 * math.sin(a)) for a in (.8, 1.57, 2.35)] + \
          [(0, yd + .4, 2.05), (0, yd + .4, .05)]
    p.sweep('Pipe', pts, r, seg=10); p.cyl('Pipe', .15, .12, (0, yd, 2.5), seg=8, bevel=.02); p.cyl('Pipe', .14, .1, (0, yd + .2, 1.82), axis='X', seg=8, bevel=.02)
    flange(p, 'Pipe', (0, yd + .4, .04), 'Z', .24)
    # feed pipe, .35 thick, out of the wall high up and down behind the plate into the board
    fy = -.36
    p.sweep('Pipe', [(1.35, 0, 7.6), (1.35, fy + .12, 7.6), (1.35, fy, 7.48), (1.35, fy, 5.05)], .175, seg=26, miter=True)
    flange(p, 'Pipe', (1.35, -.04, 7.6), 'Y', .33); p.cyl('Pipe', .23, .16, (1.35, fy, 5.75), seg=12, bevel=.02)
    p.sweep('Pipe', [(1.35, fy, 5.05), (1.35, fy, 4.78), (1.336, fy, 4.71), (1.296, fy, 4.65), (1.237, fy, 4.612), (1.17, fy, 4.6), (-1.15, fy, 4.6)], .11, seg=8); p.cyl('Pipe', .135, .12, (-1.16, fy, 4.6), axis='X', seg=12, bevel=.02)      # its end is capped
    # the two word plates, one per sample point: RAW WATER hangs in its place (z 5.3), FILTERED WATER is drawn .8 higher and hung .8 lower in the game
    for suf, z in (('_PlateRaw', 5.3), ('_PlateFiltered', 6.1)):
        p.part(suf, 'enamel word plate'); p.box('Cream', (1.9, .045, .36), (0, -.1415, z), bevel=.013, seg=1)
        for x in (-.88, .88): p.lathe('Bolt', [(.03, 0), (.024, .0126), (0, .015)], Vector((x, -.163, z)), rot=Vector((0, 0, 1)).rotation_difference(Vector((0, -1, 0))).to_matrix().to_4x4(), seg=6)
    # crate of bent wire for six bottles, on the floor under the trough
    p.part('_Crate', 'bottle crate, its own piece so the white outline of the board does not draw every wire')
    cx, cy, cw, cd, ch = -.95, -.72, 1.42, .98, .62
    for z in (.04, .33, ch):
        p.sweep('Wire', [(cx - cw / 2, cy - cd / 2, z), (cx + cw / 2, cy - cd / 2, z), (cx + cw / 2, cy + cd / 2, z), (cx - cw / 2, cy + cd / 2, z)], .02, seg=4, closed=True)
    for i in range(1, 6):
        x = cx - cw / 2 + cw * i / 6; p.sweep('Wire', [(x, cy - cd / 2, ch), (x, cy - cd / 2, .04), (x, cy + cd / 2, .04), (x, cy + cd / 2, ch)], .014, seg=4, miter=True)
    for y in (cy - .16, cy + .16): p.sweep('Wire', [(cx - cw / 2, y, ch), (cx - cw / 2, y, .04), (cx + cw / 2, y, .04), (cx + cw / 2, y, ch)], .014, seg=4, miter=True)
    for y in (cy,): p.sweep('Wire', [(cx - cw / 2, y, .5), (cx + cw / 2, y, .5)], .014, seg=4)
    for sx in (-1, 1): p.sweep('Wire', [(cx + sx * cw / 2, cy - .2, ch), (cx + sx * cw / 2, cy - .16, ch + .2), (cx + sx * cw / 2, cy + .16, ch + .2), (cx + sx * cw / 2, cy + .2, ch)], .022, seg=5)
    p.main()
    return metres(p)


def lever(p, x, y, z, key='Brass'):
    p.lathe(key, [(.085, -.05), (.085, .035), (.07, .05), (0, .05)], (x, y, z), seg=11)
    p.sweep(key, [(x, y, z + .03), (x, y - .2, z + .07), (x, y - .44, z + .1)], prof=[(-.06, -.02), (.06, -.02), (.06, .02), (-.06, .02)])
    p.lathe(key, [(0, -.09), (.05, -.075), (.07, -.035), (.07, .035), (.04, .08)], (x, y - .5, z + .105), axis='Y', seg=16)


def sample_taps():
    p = mesh('SamplePointTaps', 1600); fy = -.36
    for i, x in enumerate((-.95, 0, .95)):
        p.cyl('Brass', .15, .1, (x, fy - .12, 4.6), axis='Y', seg=6, bevel=.012)
        p.lathe('Brass', [(.09, -.08), (.09, .08)], (x, fy - .24, 4.6), axis='Y', seg=11)
        p.lathe('Brass', [(0, -.2), (.095, -.17), (.13, -.1), (.13, .1), (.1, .17), (.1, .205), (.08, .222)], (x, fy - .42, 4.6), seg=12)
        p.sweep('Brass', [(x, fy - .5, 4.56), (x, fy - .65, 4.55), (x, fy - .725, 4.475), (x, fy - .74, 4.22)], .066, seg=8, lips=(.045, .05))
        if i != 1: lever(p, x, fy - .42, 4.87)
    p.part('_Lever', 'TapLever1 / TapLever2: turns 90 degrees about its own upright stem')
    lever(p, 0, fy - .42, 4.87); AT['SamplePointTaps_Lever'] = ((0, fy - .42, 4.87), 'Z')
    p.main(); return metres(p)


def plate(name, w, h, limit=60, y=-.19, z=5.3):
    p = mesh(name, limit); p.box('Cream', (w, .05, h), (0, y, z), bevel=.015, seg=1)
    return metres(p)


def bottle(name, raw):
    """Four pieces: stopper and label, clear glass, water, and the black that settles in the raw one (it leans to the torch)."""
    p = mesh(name, 900)
    stop = lambda: p.lathe('Stopper', [(.055, .68), (.066, .735), (.05, .75), (.1, .765), (.1, .8), (.085, .81), (0, .81)], seg=14)
    p.sweep('Label', [(.1725 * math.sin(a), -.1725 * math.cos(a), .3) for a in np.linspace(-.9, .9, 10)], prof=[(-.001, -.11), (.001, -.11), (.001, .11), (-.001, .11)], ref=(0, 0, 1))
    p.part('_Glass', 'clear'); stop(); p.lathe('Glass', [(.13, .0), (.17, .06), (.17, .5), (.162, .545), (.136, .585), (.097, .615), (.075, .65), (.075, .7), (.1, .715), (.09, .735)], seg=18)
    p.part('_Water', 'clear'); p.lathe('Water', [(.128, .034), (.164, .064), (.164, .452), (.158, .46), (0, .46)], seg=18)
    if raw: p.part('_Black', 'turns about the foot of the bottle, about Y'); p.lathe('Black', [(.149, .06), (.149, .2), (.118, .23), (0, .216)], seg=14)
    p.main(); return metres(p)


# ---------------------------------------------------------------------------- B4 filter pedestal: wheel axis 3.4 up, wheel 1.05 in front
def ped_body():
    p = mesh('PedestalBody', 2000, 'machine')
    p.box('Cast', (1.5, 1.5, .16), (0, 0, .08), bevel=.04, seg=1)
    for x in (-.58, .58):
        for y in (-.58, .58): p.cyl('Bolt', .12, .03, (x, y, .17), seg=10, bevel=0); p.cyl('Bolt', .075, .1, (x, y, .22), seg=6, bevel=.012)
    p.lathe('Cast', [(.62, .14), (.6, .22), (.46, .32), (.37, .5), (.33, 1.2), (.31, 2.2), (.35, 2.45), (.5, 2.6), (.52, 2.72), (.3, 2.76)], seg=16)
    for a in (45, 135, 225, 315):       # ribs on the foot
        q = math.radians(a); c, s = math.cos(q), math.sin(q)
        p.box('Cast', (.34, .09, .42), (c * .5, s * .5, .34), rot=(0, 0, q), bevel=.02, seg=1)
    p.box('Cast', (1.0, .92, 1.0), (0, 0, 3.24), bevel=.12, seg=2)                      # gearbox
    p.lathe('Cast', [(.42, 0), (.4, -.12), (.2, -.14), (.18, -.3), (0, -.3)][::-1], (0, -.45, 3.4), axis='Y', seg=18)
    for i in range(6): a = TAU * i / 6; p.cyl('Bolt', .035, .05, (.32 * math.cos(a), -.59, 3.4 + .32 * math.sin(a)), axis='Y', seg=6, bevel=0)
    p.cyl('Steel', .075, .5, (0, -.95, 3.4), axis='Y', seg=10, bevel=0)                 # wheel shaft
    p.lathe('Cast', [(.32, 3.72), (.3, 3.86), (.17, 3.9), (.15, 4.0), (.06, 4.0)], seg=16)
    for x in (-.52, .52): p.box('Cast', (.05, .5, .5), (x, 0, 3.24), bevel=.02, seg=1)    # side covers
    # the scale's bracket: a bent flat bar up the back of the spindle
    p.sweep('Cast', [(.4, .2, 3.6), (.4, .2, 5.15)], prof=[(-.045, -.2), (.045, -.2), (.045, .2), (-.045, .2)])
    p.box('Cast', (.76, .3, .09), (.24, .06, 5.19), bevel=.02, seg=1)
    return metres(p)


def ped_wheel():
    p = mesh('PedestalWheel', 1100); y = -1.05; z = 3.4
    p.torus('Wheel', .75, .075, (0, y, z), axis='Y', seg=30, side=8)
    for i in range(5):
        a = TAU * i / 5 + TAU / 4; c, s = math.cos(a), math.sin(a); rings = []
        for r, w, t, dy in ((.12, .085, .06, .0), (.32, .055, .045, .05), (.52, .05, .04, .04), (.69, .1, .05, 0)):
            rings.append([(c * r - s * w * math.cos(k), y + dy + t * math.sin(k), z + s * r + c * w * math.cos(k)) for k in [TAU * j / 6 for j in range(6)]])
        loft(p, 'Wheel', [k[::-1] for k in rings])                              # this order faces outward (M14)
    p.lathe('Wheel', [(0, -.17), (.1, -.17), (.17, -.12), (.18, .1), (0, .1)], (0, y, z), axis='Y', rot=(0, 0, 0), seg=16)
    p.cyl('Steel', .08, .08, (0, y - .19, z), axis='Y', seg=6, bevel=.01)
    AT['PedestalWheel'] = ((0, y, z), 'Y'); return metres(p)


def ped_scale():
    p = mesh('PedestalScale', 400)
    p.box('Cream', (.62, .05, 1.06), (.4, .12, 4.55), bevel=.015, seg=1)
    for z in (4.1, 5.0): p.screw('Bolt', (.66, .09, z), (0, -1, 0), r=.03)
    p.part('_Pointer', 'BedPointer<i>: slides up and down .6 studs with the brass spindle, OPEN at the top')
    p.cyl('Brass', .06, 1.1, (0, 0, 4.35), seg=10, bevel=.01); p.cyl('Brass', .1, .1, (0, 0, 4.72), seg=8, bevel=.015)
    loft(p, 'Brass', [[(x, y, 4.72 + z) for y, z in ((.02 - k, -k), (.02 + k, -k), (.02 + k, k), (.02 - k, k))] for x, k in ((.05, .05), (.2, .045), (.33, .008))])
    AT['PedestalScale_Pointer'] = ((0, 0, 4.72), 'slide Z, 4.36 (shut) to 4.96 (open)')
    p.main(); return metres(p)


# ---------------------------------------------------------------------------- B5 gauge case, breaker handle
def gauge_case():
    p = mesh('GaugeCase', 900, kind='wall')
    plate_y(p, 'Case', roundrect(1.6, 1.1, .2, 6), -.34, -.03)
    outer = roundrect(1.6, 1.1, .2, 6); steps = [(1.0, -.34), (.985, -.4), (.9, -.41), (.85, -.33)]
    loft(p, 'Case', [[(x * k + (0 if k == 1 else math.copysign(0, x)), y, z * (1 - (1 - k) * 1.35)) for x, z in outer] for k, y in steps])      # front rim: turned the other way round it was thrown out as never seen
    q = p.bm(); f = q.faces.new([q.verts.new((x, -.335, z)) for x, z in roundrect(1.37, .89, .13, 6)]); q.normal_update()
    if f.normal.y > 0: f.normal_flip()
    p._finish_faces([f], 'Face', None)
    for x in (-.89, .89):       # one cast tab per bolt, running in under the case
        for z in (-.36, .36): p.box('Case', (.26, .06, .2), (x * .955, -.03, z), bevel=0); p.cyl('Bolt', .04, .05, (x, -.08, z), axis='Y', seg=6, bevel=0)
    p.sweep('Brass', [(0, -.18, -.52), (0, -.18, -.74), (0, -.1, -.82), (0, 0, -.82)], .06, seg=8); p.cyl('Brass', .1, .1, (0, -.18, -.6), seg=6, bevel=.01)
    return metres(p)


def breaker_handle():
    p = mesh('BreakerHandle', 700, kind='wall')
    o, i_ = roundrect(.72, 1.5, .08, 2), roundrect(.694, 1.474, .067, 2); loft(p, 'Steel', [[(x, y, z) for x, z in r] for r, y in ((o, 0), (o, -.037), (i_, -.05))])      # the bevel runs round the corners too
    q = p.bm(); f = q.faces.new([q.verts.new((x, -.05, z)) for x, z in i_]); q.normal_update()
    if f.normal.y > 0: f.normal_flip()
    p._finish_faces([f], 'Steel', None)
    for x in (-.28, .28):
        for z in (-.66, .66): p.cyl('Bolt', .04, .03, (x, -.06, z), axis='Y', seg=6, bevel=0)
    p.lathe('Steel', [(.12, -.05), (.2, -.05), (.22, -.03), (.22, .05)], (0, -.1, 0), axis='Y', seg=22)
    slab_hole(p, 'Steel', .2, .26, .05, (-.03, -.05, .05, .05), pos=(.31, -.085, 0), bevel=0)          # lug with a hole for a padlock
    p.part('_Grip', 'BreakerHandle<i>: turns 180 degrees, down = off, up = on')
    p.lathe('Black', [(0, -.08), (.125, -.08), (.145, -.06), (.145, .08), (0, .08)], (0, -.2, 0), axis='Y', seg=18)
    rings = []
    for t, w, d in ((-.05, .085, .034), (.25, .075, .06), (.55, .09, .075), (.8, .1, .08), (.88, .06, .05)):
        rings.append([(w * math.cos(k), -.24 - .1 * min(1, max(0, t) / .4) + d * math.sin(k), -t) for k in [TAU * j / 13 for j in range(13)]])
    loft(p, 'Black', [k[::-1] for k in rings]); b = p.bm()
    f = b.faces.new([b.verts.new(Vector(v)) for v in rings[-1][::-1]]); p._finish_faces([f], 'Black')
    AT['BreakerHandle_Grip'] = ((0, 0, 0), 'Y'); p.main(); return metres(p)


# ---------------------------------------------------------------------------- C1 comparator: bench top at 3.0, unit on it
def comp_cabinet():
    p = mesh('ComparatorCabinet', 1500, 'machine')
    p.box('Dark', (2.7, 1.5, .28), (0, -.8, .14), bevel=.02, seg=1)
    p.box('Green', (2.9, 1.65, 2.58), (0, -.85, 1.57), bevel=.05)
    p.box('Bench', (3.1, 1.85, .14), (0, -.93, 2.93), bevel=.03)
    for s in (-1, 1):
        x = s * .72; p.box('Green', (1.36, .07, 2.3), (x, -1.7, 1.56), bevel=.03)
        frame_at(p, 'Green', 1.1, 2.0, [(0, 0), (.026, -.026), (.056, -.026), (.082, 0)], x, -1.735, 1.56)
        for z in (.75, 2.37): p.cyl('Steel', .045, .3, (s * 1.42, -1.71, z), seg=8, bevel=.01)
    p.sweep('Steel', [(.13, -1.735, 1.5), (.13, -1.86, 1.5), (.13, -1.86, 1.95), (.13, -1.735, 1.95)], .03, seg=9, miter=True)
    p.sweep('Steel', [(-.13, -1.735, 1.5), (-.13, -1.86, 1.5), (-.13, -1.86, 1.95), (-.13, -1.735, 1.95)], .03, seg=9, miter=True)
    return metres(p)


def dial(p, x, y, z, r, a=.7):
    p.lathe('Black', [(r, .0), (r, -.09), (r * .93, -.11), (r * .86, -.09), (r * .86, -.03)][::-1], (x, y, z), axis='Y', seg=36)
    p.cyl('Face', r * .87, .02, (x, y - .03, z), axis='Y', seg=36, bevel=0)
    c, s = math.cos(a), math.sin(a); shift(plate_y(p, 'Black', [(u * c + v * s, v * c - u * s) for u, v in ((-.0075, -.05), (.0075, -.05), (.0025, r * .72), (-.0025, r * .72))], y - .052, y - .046), x, z); p.lathe('Black', [(0, -.016), (.014, -.014), (.02, 0), (.02, .012)], (x, y - .05, z), axis='Y', seg=10)      # a thin needle on its hub


def comp_unit():
    p = mesh('ComparatorUnit', 4500); z0 = 3.0
    # main case, black front, a lit well with two tubes
    x0, w, d, h, yb = -.55, 1.8, 1.25, 1.75, -.22
    yf = yb - d
    p.box('Sage', (w, d - .1, .2), (x0, yb - d / 2, z0 + .14), bevel=.03); p.box('Sage', (w, d - .1, .75), (x0, yb - d / 2, z0 + h - .375), bevel=.04)
    for s in (-1, 1): p.box('Sage', ((w - .86) / 2, d - .1, .86), (x0 + s * (w / 2 - (w - .86) / 4), yb - d / 2, z0 + .64), bevel=.01, seg=1)
    p.box('Sage', (.9, .3, .84), (x0, yb - .2, z0 + .64), bevel=0)
    for x in (-.8, .8):
        for y in (-.25, -1.2): p.cyl('Rubber', .07, .06, (x0 + x, yb + .1 + y * .95, z0 + .03), seg=8, bevel=0)
    shift(plate_y(p, 'Black', roundrect(w - .1, .62, .05, 2), yf + .02, yf + .08), x0, z0 + 1.38)
    frame_at(p, 'Black', .98, .92, [(0, 0), (0, -.05), (.07, -.05), (.07, .3)], x0, yf + .06, z0 + .64)
    for s in (-1, 1): dial(p, x0 + s * .5, yf + .02, z0 + 1.4, .24, .75 if s > 0 else -.95)
    p.lathe('Black', [(0, -.2), (.09, -.19), (.11, -.05), (.14, 0), (0, 0)], (x0, yf + .02, z0 + 1.42), axis='Y', seg=28); p.box('Face', (.016, .012, .07), (x0, yf - .177, z0 + 1.462), bevel=0)      # its white mark
    p.box('Steel', (.86, .22, .05), (x0, yf + .3, z0 + .27), bevel=.01, seg=1); p.box('Steel', (.86, .2, .03), (x0, yf + .3, z0 + .82), bevel=.008, seg=1)
    # recorder, its bed leaning to the reader
    rx, rw = .95, 1.02
    p.sweep('Sage', [(rx - rw / 2, 0, 0), (rx + rw / 2, 0, 0)], prof=prof_yz_alongX(chamfer([(-.3, z0 + .03), (-1.5, z0 + .03), (-1.5, z0 + .3), (-.55, z0 + 1.05), (-.3, z0 + 1.05)], .03)), ref=(0, 0, 1))
    ang = math.atan2(.75, .95); nrm = Vector((0, -math.sin(ang), math.cos(ang))); mid = Vector((rx, -1.025, z0 + .675))
    tilt = (ang - math.pi / 2, 0, 0)
    p.box('Black', (.94, .05, 1.08), mid + nrm * .02, rot=tilt, bevel=.01, seg=1)
    p.cyl('Paper', .09, .72, (rx, -1.44, z0 + .4), axis='X', seg=14, bevel=0)
    p.box('Steel', (.86, .06, .07), mid + nrm * .1 + Vector((0, math.cos(ang), math.sin(ang))) * .22, rot=tilt, bevel=.01, seg=1)
    for i in range(3): p.cyl('Black', .06, .1, (rx - .28 + .28 * i, -.45, z0 + 1.09), seg=10, bevel=.01)
    p.part('_Milk', 'milk glass, lit while the unit runs'); p.box('Milk', (.8, .03, .8), (x0, yf + .66, z0 + .64), bevel=0)
    p.part('_Tubes', 'SamplesInUnit: hidden until the bottles are in')
    for s in (-1, 1): p.lathe('Tube', [(0, -.335), (.035, -.327), (.067, -.3), (.085, -.255), (.085, .3), (.1, .31), (.1, .33), (.07, .33)], (x0 + s * .2, yf + .3, z0 + .63), seg=16)
    p.part('_Pen', 'pen carriage, moves across the paper')
    p.box('Steel', (.1, .1, .12), mid + nrm * .15 + Vector((0, math.cos(ang), math.sin(ang))) * .22, rot=tilt, bevel=.015, seg=1)
    p.part('_Chart', 'chart paper: its own flat face for the drawn line and the printed strip'); p.quad('Paper', .72, .92, mid + nrm * .055, rot=tilt)
    p.main(); return metres(p)


GROUPS = {'Sample point': ['SamplePointBoard', 'SamplePointTaps', 'PlateRaw'], 'Filter pedestal': ['PedestalBody', 'PedestalWheel', 'PedestalScale', 'PlateFilter'],
          'Comparator': ['ComparatorCabinet', 'ComparatorUnit'], 'Gauge case': ['GaugeCase'], 'Breaker handle': ['BreakerHandle'], 'Sample bottles': ['SampleBottleClear', 'SampleBottleRaw']}


def props():
    return [sample_board(), sample_taps(), plate('PlateRaw', 1.9, .36), bottle('SampleBottleClear', False), bottle('SampleBottleRaw', True), ped_body(), ped_wheel(), ped_scale(),
            plate('PlateFilter', .66, .3, y=-.345, z=1.9), gauge_case(), breaker_handle(), comp_cabinet(), comp_unit()]


# ---------------------------------------------------------------------------- gate 2: grey pictures and a table of sizes
GREY = {'Glass': .5, 'Water': .4, 'Black': .05, 'Face': .75, 'Cream': .7, 'Paper': .8, 'Milk': .9, 'Brass': .42, 'Wheel': .22, 'Enamel': .65, 'Tube': .5, 'Steel': .5, 'Bench': .06, 'Dark': .08, 'Rubber': .05}
WORDS = {'PlateRaw': ('RAW WATER', .22, (0, -.22, 5.3)), 'PlateFilter': ('FILTER 1', .13, (0, -.375, 1.9)),
         'PedestalScale': ('OPEN', .13, (.42, .09, 4.96)), 'PedestalScale ': ('SHUT', .13, (.42, .09, 4.36))}


def rough(ps):
    objs, sizes = {}, {}
    for p in ps:
        tot = 0; objs[p.name] = []
        for suf, b in p.parts.items():
            bmesh.ops.triangulate(b, faces=b.faces[:]); me = bpy.data.meshes.new(p.name + suf); b.to_mesh(me); tot += len(me.polygons)
            for s in p.slots[suf]:
                g = GREY.get(s, .3); m = bpy.data.materials.get('g_' + s) or bpy.data.materials.new('g_' + s)
                m.use_nodes = True; bs = m.node_tree.nodes['Principled BSDF']; bs.inputs['Base Color'].default_value = (g, g, g, 1); bs.inputs['Roughness'].default_value = .6; me.materials.append(m)
            o = bpy.data.objects.new(p.name + suf, me); SCN.collection.objects.link(o); objs[p.name].append(o)
            c = np.array([v.co for v in me.vertices]) / STUD; lo, hi = c.min(0), c.max(0)
            sizes[p.name + suf] = dict(size_studs=[round(float(x), 3) for x in hi - lo], low=[round(float(x), 3) for x in lo], high=[round(float(x), 3) for x in hi], tris=len(me.polygons),
                                       **({'pivot': AT[p.name + suf][0], 'moves': AT[p.name + suf][1]} if p.name + suf in AT else {}))
        sizes[p.name]['limit'] = LIMIT[p.name]; sizes[p.name]['all_tris'] = tot; print('%-20s %5d of %5d %s  %s' % (p.name, tot, LIMIT[p.name], 'ok' if tot <= LIMIT[p.name] else 'OVER', sizes[p.name]['size_studs']))
    json.dump(sizes, open(os.path.join(OUT, 'sizes.json'), 'w'), indent=1)
    bpy.ops.object.select_all(action='DESELECT')
    for l in objs.values():
        for o in l: o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, KIT + '_rough.fbx'), use_selection=True, object_types={'MESH'}, mesh_smooth_type='FACE', bake_anim=False)
    if NORENDER: return
    sc = SCN; sc.render.engine = 'CYCLES'; sc.cycles.samples = 14; sc.cycles.use_denoising = True; sc.render.resolution_x, sc.render.resolution_y = 560, 560
    sc.world = bpy.data.worlds.new('w'); sc.world.use_nodes = True; sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.5, .5, .5, 1); sc.world.node_tree.nodes['Background'].inputs[1].default_value = .5
    helper = bpy.data.materials.new('h'); helper.use_nodes = True; helper.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.2, .2, .2, 1)
    def slab(name, size, at):
        me = bpy.data.meshes.new(name); b = bmesh.new(); bmesh.ops.create_cube(b, size=1); bmesh.ops.scale(b, vec=Vector(size) * STUD, verts=b.verts); bmesh.ops.translate(b, vec=Vector(at) * STUD, verts=b.verts); b.to_mesh(me); b.free()
        me.materials.append(helper); o = bpy.data.objects.new(name, me); sc.collection.objects.link(o); return o
    floor = slab('floor', (30, 30, .1), (0, 0, -.05)); wall = slab('wall', (30, .1, 12), (0, .05, 6)); man = slab('man', (1.2, .6, 5.2), (0, 0, 2.6))
    texts = []
    for k, (s, h, at) in WORDS.items():
        cu = bpy.data.curves.new(s, 'FONT'); cu.body = s; cu.size = h * 1.39 * STUD; cu.align_x = 'CENTER'; cu.align_y = 'CENTER'; cu.font = bpy.data.fonts.load(FONTB, check_existing=True)
        o = bpy.data.objects.new(s, cu); o.location = Vector(at) * STUD; o.rotation_euler = (math.pi / 2, 0, 0); m = bpy.data.materials.new('t'); m.diffuse_color = (0, 0, 0, 1); m.use_nodes = True
        m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0, 0, 0, 1); cu.materials.append(m); sc.collection.objects.link(o); texts.append((k.strip(), o))
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.angle = math.radians(38)
    sun = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sun.data.energy = 2.6; sun.data.angle = .1; sun.rotation_euler = (math.radians(48), 0, math.radians(-38)); sc.collection.objects.link(sun)
    VIEW = {'Sample point': ((0, -.4, 3.3), 12, 1), 'Filter pedestal': ((0, -.2, 2.7), 8.6, 0), 'Comparator': ((0, -.9, 2.6), 8.6, 1), 'Gauge case': ((0, 0, 0), 3.6, 2), 'Breaker handle': ((0, 0, 0), 3.4, 2), 'Sample bottles': ((0, 0, .4), 2.2, 3)}
    for g, names in GROUPS.items():
        (tx, ty, tz), dist, mode = VIEW[g]
        for n, l in objs.items():
            for o in l: o.hide_render = n not in names; o.location = (0, 0, 0)
        for n, o in texts: o.hide_render = n not in names
        if mode == 3: objs['SampleBottleClear'][0].location.x = -.25 * STUD; objs['SampleBottleRaw'][0].location.x = .25 * STUD
        floor.hide_render = mode == 2; wall.hide_render = mode in (0, 3); man.hide_render = mode in (2, 3); man.location = (3.1 * STUD, -.6 * STUD, 0)
        for i, (az, el) in enumerate(((0, 8), (38, 16), (-52, 24))):
            a, e = math.radians(az), math.radians(el); t = Vector((tx, ty, tz)); v = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
            cam.location = (t + v * dist) * STUD; cam.rotation_euler = (-v).to_track_quat('-Z', 'Y').to_euler()
            sc.render.filepath = os.path.join(PREV, '%s_%d.png' % (g.replace(' ', '_'), i)); bpy.ops.render.render(write_still=True)


def main():
    ps = props()
    if '--rough' in ARGS: rough(ps)
    else: raise SystemExit('paint comes after gate 2')


if not os.environ.get('BW_NOMAIN'):
    main()
