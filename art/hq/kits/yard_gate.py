# kit-requires: yard_car.py
# kit-requires: yard_truck.py
# kit-requires: yard_lamps.py
# kit-requires: yard_walls.py
# kit-requires: yard_tanks.py
# kit-requires: yard_tower.py
"""R65 works gate, batch 1. Studs, car axes: X right, Y up, front (the road side) is -Z.

GatePier: origin on the ground at the middle of the old block (2 x 2, ground 102, top 120). Concrete, like the wall beside it.
GateSignalHead: origin on the pier face, at the height of the amber lamp. Three 200 mm lenses (.71 stud) .95 apart, the size of a
real road signal. The glowing Lamp parts stay parts of their own in Studio (attribute GateStatus), just in front of the lenses.
"""
C2 = 'PinSteel'
C, F, N, H, L = 'PierConcreteWhite', 'PierSteel', 'SignalSteel', 'SignalHood', 'SignalLens'
PITCH, BZ = .95, -.60                                  # lamp spacing, front of the cast cases
JOINT = 9.065                                           # the pier is two models that meet inside the day joint
HALF, CH = 1.0, .11                                    # half width of the pier, corner chamfer


def pier_ring(y, h=HALF, chip=None):
    """Chamfered square; the corner at (+x, -z) has five points, so a bumper can have knocked a piece off it."""
    k = h-CH; m = k+CH*.7071; r = [(k, h), (m, m), (h, k)]                                                       # (+x, +z)
    a, b = np.array((h, -k)), np.array((k, -h)); d = chip or (0, 0, 0, 0, 0)
    for i, t in enumerate(np.linspace(0, 1, 5)):
        q = a+(b-a)*t; w = np.array((.0, 1.0))*(1-t)+np.array((-1.0, 0))*t if i in (0, 4) else np.array((-.7, .7)); q = q+w*d[i]; r.append(tuple(q))
    r += [(-k, -h), (-m, -m), (-h, -k), (-h, k), (-m, m), (-k, h)]; return [(x, y, z) for x, z in r]


JAG = [(0,)*5, (0,)*5, (.05, -.03, .06, -.05, .02), (-.06, .08, -.07, .09, -.04), (.07, -.09, .08, -.06, .08), (-.08, .06, -.05, .10, -.07), (.04, -.06, .05, -.02, .05), (0,)*5]


def broken(p, rings):
    """Pier shaft: smooth concrete, but the faces of the broken corner stay flat and hard."""
    b = p.bm(); Q = [[b.verts.new(V(*q)) for q in g] for g in rings]; n = len(Q[0]); fs, hard = [], []
    for k, (a, c) in enumerate(zip(Q, Q[1:])):
        for i in range(n):
            q = (a[i], a[(i+1) % n], c[(i+1) % n], c[i])
            if 1 <= k <= 6 and 3 <= i <= 6: hard += [b.faces.new(q[:3]), b.faces.new((q[0], q[2], q[3]))]
            else: fs.append(b.faces.new(q))
    bmesh.ops.recalc_face_normals(b, faces=fs+hard); b.normal_update(); p._finish_faces(fs, C, smooth=True); p._finish_faces(hard, C, smooth=False)


def pier():
    p = Car('GatePier', 'floor', texture_set='GateConcrete', density_class='machine')
    # foot: a wider cast base with a sloped shoulder. Low, the lowest hinge (world 102.6 and up) turns over it
    loft(p, C, [pier_ring(y, h) for y, h in ((-.5, 1.2), (.22, 1.2), (.28, 1.185), (.32, 1.15), (.42, 1.04), (.44, 1.01))], (False, True))
    # shaft in two lifts with a recessed day joint; the broken corner sits at bumper height
    chips = [(.40, None), (2.05, None), (2.14, (.02, .05, .13, .05, .02)), (2.36, (.17, .12, .25, .13, .20)), (2.70, (.14, .25, .19, .29, .11)), (3.02, (.22, .13, .27, .14, .17)), (3.30, (.03, .13, .07, .15, .02)), (3.43, None)]
    lo = [pier_ring(y, chip=c) for y, c in chips]
    # corner points at uneven heights, or the break reads as a smooth dent
    lo = [[(x, y+(dict(zip(range(3, 8), j))[i] if 3 <= i <= 7 else 0), z) for i, (x, y, z) in enumerate(q)] for q, j in zip(lo, JAG)]
    broken(p, lo+[pier_ring(y, h) for y, h in ((9.0, HALF), (9.03, HALF-.035), (JOINT, HALF-.035))])
    p.rod(F, [(.775, 1.95, -.775), (.77, 2.6, -.77), (.775, 3.5, -.775)], .04, 8)          # the bar the broken corner shows
    # conduit up both road faces to the signal heads, on saddles, out of a cast box
    for s in (-1, 1):
        z, x = s*(HALF+.09), -.72 if s < 0 else 0                                          # inside it runs up the middle: the hinge plates need the edge
        p.rod(F, [(x, .30, z), (x, 2.12, z)], .058, 8); p.rod(F, [(x, 2.6, z), (x, 8.55, z), (x+.06, 8.75, z), (x+.2, 8.82, z), (.0, 8.82, z)] if x else [(0, 2.6, z), (0, 8.82, z)], .058, 8)
        up(p, F, [(.108, .24), (.108, .50), (.10, .52), (.058, .54)], at=(x, 0, z), seg=12)            # collar where the pipe goes into the foot
        for y in (4.1, 7.2 if x else 8.1):                                                    # clear of the middle hinge plate
            p.strip(F, [(x-.17, y, s*(HALF+.012)), (x-.085, y, s*(HALF+.012)), (x-.06, y, s*(HALF+.163)), (x+.06, y, s*(HALF+.163)), (x+.085, y, s*(HALF+.012)), (x+.17, y, s*(HALF+.012))], [(-.012, -.05), (.012, -.05), (.012, .05), (-.012, .05)], (0, 1, 0), caps=True)
            for e in (-.13, .13): nut(p, (x+e, y, s*(HALF+.024)), (0, 0, s), .024)
        a, b = sorted((s*HALF, s*(HALF+.2))); p.bx(F, (x-.2, 2.1, a), (x+.2, 2.62, b), .035, 1)
        a, b = sorted((s*(HALF+.18), s*(HALF+.23))); p.bx(F, (x-.225, 2.08, a), (x+.225, 2.64, b), .018, 1)
        for e, y in ((-.17, 2.59), (.17, 2.13)): nut(p, (x+e, y, s*(HALF+.23)), (0, 0, s), .028)
    p.views = [(-35, 6), (35, 4), (150, 6)]; p.detail = (V(.8, 2.7, -1), 1.8, 35, 8); return p


def pier_top():
    """The lift above the day joint. More than 8 studs up: large class. Same origin as GatePier."""
    p = Car('GatePierTop', 'wall', texture_set='GateConcrete', density_class='large'); p.weight = .5
    loft(p, C, [pier_ring(y, h) for y, h in ((JOINT, HALF-.035), (9.10, HALF-.035), (9.13, HALF), (13.3, HALF), (17.45, HALF))], (False, False))
    # cap: overhang with a drip groove, weathered top
    loft(p, C, [pier_ring(y, h) for y, h in ((17.44, .9), (17.44, 1.08), (17.465, 1.10), (17.465, 1.12), (17.44, 1.14), (17.44, 1.185), (17.452, 1.21), (17.48, 1.22), (17.77, 1.22), (17.80, 1.21), (17.825, 1.185), (18.0, .5))], (False, True))
    p.views = [(-35, 0), (145, 10)]; p.detail = (V(0, 17.4, -1), 2.4, -35, -10); return p


def visor(p, cy):
    """Cut-away hood: long over the lens, short at the sides, open below. Sheet .024 thick."""
    n, r0, r1 = 19, .405, .429; b = p.bm(); Q = []
    for a in np.linspace(-.62, math.pi+.62, n):
        s = math.sin(a); f = BZ-.04-(.14+.42*max(0, .5+.5*s)**1.3); c = math.cos(a)
        Q.append([b.verts.new(V(r*c, cy+r*s, z)) for r, z in ((r0, BZ-.03), (r1, BZ-.03), (r1, f), (r0, f))])
    fs = [b.faces.new((q[i], q[(i+1) % 4], w[(i+1) % 4], w[i])) for q, w in zip(Q, Q[1:]) for i in range(4)]+[b.faces.new(Q[0]), b.faces.new(Q[-1])]
    bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update(); p._finish_faces(fs, H, smooth=True)


def signal(name='GateSignalHead'):
    p = Car(name, 'wall', texture_set='GateSteel', density_class='machine')
    # sheet backing board with a folded edge
    rr = lambda w, h, z, r=.09, n=2: [(x, y, z) for x, y in roundrect(w, h, r, n)]
    loft(p, H, [rr(1.34, 3.26, -.235), rr(1.37, 3.29, -.25), rr(1.37, 3.29, -.30), rr(1.33, 3.25, -.31)])
    for i in (-1, 0, 1):
        cy = i*PITCH; q = lambda w, h, z: [(x, y+cy, z) for x, y in roundrect(w, h, .13, 2)]
        loft(p, N, [q(.96, .92, -.31), q(.96, .92, BZ+.05), q(.92, .88, BZ+.012), q(.86, .82, BZ)], (False, True))
        p.disc_z(N, (0, cy, BZ), [(.455, -.01), (.452, .02), (.437, .042), (.415, .05), (.355, .025)], -1, 24)      # lens ring
        p.disc_z(L, (0, cy, BZ), [(.357, .022), (.2, .062), (0, .077)], -1, 24)
        visor(p, cy)
        disc_between(p, N, (-.485, cy-.3, BZ+.07), (-.485, cy+.3, BZ+.07), .045, 8)           # door: hinge one side, clip the other
        p.bx(N, (.455, cy-.09, BZ-.015), (.53, cy+.09, BZ+.10), .012, 1)
    # stand-offs to the pier: two channel arms on bolted plates
    for y in (-1.15, 1.15):
        p.bx(N, (-.3, y-.17, -.045), (.3, y+.17, .0), .014, 1); p.bx(N, (-.11, y-.09, -.25), (.11, y+.09, -.03), .02, 1)
        nut(p, (math.copysign(.22, y), y, -.045), (0, 0, -1), .042)
    # cable: gland under the lowest case, a loop back to the pier
    up(p, N, [(.10, -1.41), (.10, -1.55), (.085, -1.585), (.05, -1.60), (0, -1.60)], at=(0, 0, -.45), seg=12)
    p.rod(H, [(0, -1.58, -.45), (0, -1.78, -.44), (0, -1.90, -.34), (0, -1.90, -.17), (0, -1.85, -.09)], .042, 8)
    up(p, N, [(.13, 1.40), (.13, 1.455), (.115, 1.48), (0, 1.51)], at=(0, 0, -.45), seg=12)
    p.views = [(-35, 4), (90, 4), (30, -18)]; p.detail = (V(0, .5, -.7), 1.5, -30, 6); return p


PIN = (8.10, -249.10); HINGES = (1.20, 6.90, 13.10)         # pin axis in the world, hinge centres above the ground (read from LeafE_Steel)


def hinge(s, name):
    """Fixed half of one hinge: a plate bolted to the inside face of the pier, two lugs, a short pin. The leaf brings its own knuckle
    (y -.45 to .45, radius .28). Origin on the pin axis at the hinge centre; s = +1: pier towards +X. Face of the pier at z = -.30."""
    p = Car(name, 'wall', texture_set='GateSteel', density_class='machine'); m = lambda x: x*s
    a, b = sorted((m(.42), m(1.12))); p.bx(F, (a, -.76, -.30), (b, .76, -.215), .016, 1)
    a, b = sorted((m(.725), m(.815))); p.bx(F, (a, -.49, -.225), (b, .49, -.06), .012, 1)          # web between the lugs
    eye = [(.25*math.cos(t), .25*math.sin(t)) for t in np.linspace(1.15, 4.25, 13)]
    out = [(.94, -.26), (.90, -.12)]+eye+[(.44, -.26)]
    for y in (-.545, .545):
        k = lambda q, g: [(m(x*g+(1-g)*.3), q, z*g+(1-g)*-.05) for x, z in out]
        loft(p, F, [k(y-.065, .95), k(y-.045, 1), k(y+.045, 1), k(y+.065, .95)])
    up(p, C2, [(0, -.80), (.10, -.80), (.115, -.785), (.115, .63)], seg=12)                                                # pin
    up(p, C2, [(.11, .612), (.175, .614), (.19, .63), (.19, .70), (.175, .725), (0, .735)], seg=24)                        # its head
    up(p, C2, [(.036, .73), (.040, .765), (.025, .795), (0, .80)], seg=8)                                                  # grease nipple
    up(p, C2, [(.11, -.655), (.145, -.655), (.145, -.627), (.11, -.627)], seg=12)                                          # washer over the split pin
    p.rod(C2, [(-.19, -.705, .02), (.0, -.705, .0), (.17, -.705, .01), (.21, -.74, .02)], .018, 5)
    for x in (.52, 1.02):                                                                     # two rows, one on each side of the web
        for y in (-.68, -.27, .27, .68): nut(p, (m(x), y, -.215), (0, 0, 1), .05)
    p.views = [(150, 12), (210, -8), (180, 4)]; p.detail = (V(0, .1, 0), 1.6, 150, 10); return p


def threshold():
    """The strip under the two leaves (name in the place: GateTrack). Swing leaves need no rail: a cast sill with steel edges and, in the middle, the
    stop both leaves close against, with the socket of the drop bolt. Origin on the ground, middle of the gate. Leaves hang .30 above the ground."""
    p = Car('GateTrack', 'floor', texture_set='GateConcrete', density_class='machine'); X = 8.18
    xs = [-X, -7.1, -5.9, -4.8, -3.6, -2.0, 0, 2.1, 3.7, 4.9, 6.0, 7.0, X]
    rut = lambda x: .028*sum(math.exp(-((x-c)/.75)**2) for c in (-4.9, -3.9, 4.1, 5.0))            # two wheel tracks worn into the sill
    prof = [(-1.0, -.25), (-.98, -.02), (-.52, .10), (-.46, .11), (.46, .11), (.52, .10), (.98, -.02), (1.0, -.25)]      # long slopes: cars roll over it
    for half, cap in (([*xs[:6], -.015], (True, True)), ([.015, *xs[7:]], (True, True))):       # two castings with an open joint: one 17 stud strip would cap the sheet's sharpness
        loft(p, C, [[(x, y-(rut(x) if y > .05 else 0), z) for z, y in prof] for x in half], cap)
    for z in (-.40, .40):                                                                     # steel edges, one of them a little proud at a joint
        for a, b in ((-X, -2.72), (-2.68, 2.9), (2.94, X)):
            q = [a]+[x for x in xs if a+.3 < x < b-.3]+[b]
            p.strip(F, [(x, .11-rut(x)+(.012 if z < 0 and x == 2.94 else 0), z) for x in q], [(-.03, -.05), (.012, -.05), (.012, .05), (-.03, .05)], (0, 0, 1), caps=True)
    p.bx(F, (-.42, .06, -.33), (.42, .135, .33), .015, 1)
    loft(p, F, [[(x, y, .165+z) for x, z in roundrect(2*w, 2*d, .05, 3)] for y, w, d in ((.12, .26, .105), (.235, .245, .09), (.262, .235, .08), (.275, .21, .058))], (False, True))        # the stop
    up(p, F, [(.135, .12), (.135, .165), (.085, .165), (.085, .07), (0, .07)], at=(0, 0, -.13), seg=12)
    for x in (-.34, .34):
        for z in (-.25, .25): nut(p, (x, .135, z), (0, 1, 0), .028)
    p.views = [(-25, 25), (25, 18), (0, 60)]; p.detail = (V(0, .1, 0), 2.2, -25, 25); return p


def notice():
    """Pressed plate on two rails, one corner bent out. Origin at the back of the rails, middle of the plate. Print comes with the paint."""
    p = Car('GateSignBoard', 'wall', texture_set='GateSteel', density_class='hand'); p.weight = 1.95; W, Hh = 1.45, .55
    zf = -.12; q0, q1 = (W-.56, -Hh), (W, -Hh+.46)                                                # the fold line
    k = np.array(q1)-np.array(q0); n = np.array((k[1], -k[0]))/np.hypot(*k); far = float(np.dot(np.array((W, -Hh))-q0, n)); foldA = .62
    tip = np.array((W, -Hh))-n*far*(1-math.cos(foldA)); tz = -far*math.sin(foldA); b = p.bm(); fs = []
    def slab(poly):
        A = [b.verts.new(V(x, y, z-.028)) for x, y, z in poly]; B = [b.verts.new(V(x, y, z)) for x, y, z in poly]; m = len(poly)
        fs.extend([b.faces.new(A), b.faces.new(B)]+[b.faces.new((A[i], A[(i+1) % m], B[(i+1) % m], B[i])) for i in range(m)])
    c = .04                                                                                       # clipped corners
    slab([(-W+c, -Hh, zf), (*q0, zf), (*q1, zf), (W, Hh-c, zf), (W-c, Hh, zf), (-W+c, Hh, zf), (-W, Hh-c, zf), (-W, -Hh+c, zf)])
    slab([(*q0, zf), (*tip, zf+tz), (*q1, zf)])
    bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update(); p._finish_faces(fs, 'SignPlate', smooth=False)
    for y in (-.34, .34):
        p.bx(F, (-1.36, y-.06, -.121), (1.36, y+.06, 0), .012, 1)
        for x in (-1.24, 1.24):
            if (x, y) != (1.24, -.34): nut(p, (x, y, zf-.03), (0, 0, -1), .028)                  # the fourth bolt is gone, that is why the corner bends
    p.views = [(-30, 5), (30, -5), (0, 0)]; p.detail = (V(1.1, -.3, 0), 1.2, 35, 0); return p


def reader():
    """Card reader with keypad on the road face of the west pier. Origin on the pier face, middle of the body. The small display and the
    lamp stay live parts in Studio (Reader_Screen, ReaderLED), in the recess and above the keys."""
    p = Car('GateReader', 'wall', texture_set='GateSteel', density_class='hand'); p.weight = 1.85; K = 'ReaderCase'
    rr = lambda w, h, z, r=.05, n=3, o=0: [(x, y+o, z) for x, y in roundrect(w, h, r, n)]
    p.bx(F, (-.30, -.50, -.03), (.30, .50, 0), .008, 1)
    loft(p, K, [rr(.56, .94, -.03), rr(.56, .94, -.21), rr(.53, .91, -.245), rr(.49, .87, -.25), rr(.47, .85, -.238)], (False, True))
    b = [(-.29, .47), (-.29, .50), (-.27, .52), (.27, .52), (.29, .50), (.29, .47)]                                     # rain hood
    loft(p, K, [[(x, y+g, z) for x, y in b] for z, g in ((-.0, .02), (-.30, .0), (-.37, -.03))])
    for (x0, x1, y0, y1) in ((-.19, .12, .14, .17), (-.19, .12, .37, .40), (-.22, -.19, .14, .40), (.12, .15, .14, .40)): p.bx(K, (x0, y0, -.275), (x1, y1, -.23), .007, 1)      # frame of the display
    for i in range(3):
        for j in range(4):
            x, y = -.15+.115*i, .045-.105*j; q = lambda w, z: [(x+a*w, y+c*w*.82, z) for a, c in ((-.5, -.5), (.5, -.5), (.5, .5), (-.5, .5))]
            loft(p, 'ReaderKey', [q(.092, -.232), q(.088, -.262), q(.070, -.270)], (False, True))
    p.bx(K, (.19, -.36, -.30), (.215, .36, -.23), .008, 1); p.bx(K, (.245, -.36, -.30), (.27, .36, -.23), .008, 1)              # swipe slot between two rails
    for y in (-.415, .425): p.disc_z(F, (-.0, y, -.238), [(.026, 0), (.026, .008), (.0, .012)], -1, 8)
    up(p, F, [(.075, -.47), (.075, -.56), (.055, -.58), (.0, -.58)], at=(-.12, 0, -.12), seg=12)
    p.rod(F, [(-.12, -.56, -.12), (-.12, -.95, -.115), (-.12, -1.25, -.07), (-.12, -4.3, -.07)], .045, 8)            # steel conduit down into the foot
    up(p, F, [(.09, -4.40), (.09, -4.14), (.045, -4.10)], at=(-.12, 0, -.07), seg=12)
    for y in (-1.9, -3.4): p.bx(F, (-.24, y-.035, -.125), (.0, y+.035, 0), .01, 1)
    p.views = [(-30, 5), (30, 8), (0, 0)]; p.detail = (V(0, 0, -.2), 1.2, -25, 8); return p


def leaves():
    """Stand-in for the pictures only, from the old collision blocks: the real leaves (LeafW_*, LeafE_*) stay as they are."""
    p = Car('LeafStandIn', 'wall', texture_set='GateSteel', density_class='large')
    for s in (-1, 1):
        def b(x, y, z, w, h, d): p.bx(F, (s*x-w/2, y-102-h/2, z+250.4-d/2), (s*x+w/2, y-102+h/2, z+250.4+d/2), .02, 1)
        for i in range(10): b(.8*(i+1), 105.9, -250.4, .18, 6, .2); b(.8*(i+1), 112.45, -250.4, .18, 6.1, .2)
        b(4.1, 102.6, -250.4, 7.9, .6, .4); b(4.1, 109.15, -250.4, 7.9, .5, .4); b(4.1, 115.8, -250.4, 7.9, .6, .4); b(.18, 109.2, -250.4, .3, 13.8, .4)
        for y in HINGES:
            b(7.8, y+102, -249.75, .3, .31, 1.33)
            for k in (-.31, .31): disc_between(p, N, (s*PIN[0], y+k-.14, PIN[1]+250.4), (s*PIN[0], y+k+.14, PIN[1]+250.4), .28, 12)
    return p


HEADY = 10.65                                          # amber lamp above the ground (112.65)
G_SHOTS = [('far', (1.5, 5, -40), (0, 8, 0), 60), ('near', (1.5, 5, -15), (0, 8.2, 0), 24), ('inside', (4.2, 5, 9), (8.9, 7.2, 0), 60), ('hinge', (6.4, 7.6, 3.6), (8.7, 6.9, 1.2), 36),
           ('hinge_low', (6.3, 3.2, 4.4), (8.7, 1.2, 1.1), 36), ('stop', (1.0, 1.7, 1.9), (0, .15, .05), 40), ('sill', (-6.6, 2.4, -4.2), (-4.2, .1, 0), 46),
           ('reader', (-10.6, 5.2, -4.2), (-9.5, 4.5, -1.1), 28), ('foot', (-12.4, 2.4, -3.4), (-9.7, .7, -1), 40), ('notice', (-14.6, 5, -9), (-15.8, 10.4, 0), 70)]


def gate_main():
    props = [pier(), pier_top(), signal(), signal('GateSignalHeadB'), hinge(1, 'GateHingeE'), hinge(-1, 'GateHingeW'), threshold(), notice(), reader()]+([leaves()] if '--clay' in ARGS else [])
    if '--clay' in ARGS or '--assembled' in ARGS:
        T = Matrix.Translation; turn = Matrix.Rotation(math.pi, 4, 'Z')
        px, pz = PIN[0], PIN[1]+250.4; P = [T(V(s*9.4, 0, 0)) for s in (-1, 1)]
        return stage(props, {'GatePier': P, 'GatePierTop': P, 'GateSignalHead': [P[0] @ T(V(0, HEADY, -HALF)), P[1] @ T(V(0, HEADY, HALF)) @ turn],          # side by side never the same look
                             'GateSignalHeadB': [P[1] @ T(V(0, HEADY, -HALF)), P[0] @ T(V(0, HEADY, HALF)) @ turn],
                             'GateHingeE': [T(V(px, y, pz)) for y in HINGES], 'GateHingeW': [T(V(-px, y, pz)) for y in HINGES], 'GateTrack': [Matrix.Identity(4)], 'LeafStandIn': [Matrix.Identity(4)],
                             'GateSignBoard': [T(V(-15.8, 10.5, -.2))], 'GateReader': [T(V(-9.5, 4.62, -HALF))]}, G_SHOTS, '--clay' in ARGS)
    if '--greykit' not in ARGS: raise SystemExit('grey shapes only: no paint before the lead says so')
    names = {s for p in props for slots in p.slots.values() for s in slots}                       # flat greys, for bar.py and the grey test in Play
    return run_kit('YardGateGrey', props, {s: surface(lambda nb, c=(.05 if s in (H, 'ReaderCase', 'ReaderKey') else .32): (nb.mixc(nb.noise(20, 4, .6), [c*.85]*3, [c]*3), .6, 0.0, 0.0)) for s in names}, resolutions={k: (512, 512) if '--shapeonly' in ARGS else (2048, 2048) for k in ('GateConcrete', 'GateSteel')})


if not os.environ.get('BW_NOMAIN'):
    gate_main()
