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
HALF, CH = 1.0, .058                                   # half width of the pier, corner chamfer


def pier_ring(y, h=HALF, chip=None):
    """Chamfered square; the corner at (+x, -z) has five points, so a bumper can have knocked a piece off it."""
    k = h-CH; m = k+CH*.7071; r = [(k, h), (m, m), (h, k)]                                                       # (+x, +z)
    # the break is a rough cut across the corner: d[0] and d[4] are how far it runs back along each face, d[1:4] how far the middle dips in
    d = chip or (0, 0, 0, 0, 0); a, b = np.array((h, -k+d[0])), np.array((k-d[4], -h))
    for i, t in enumerate(np.linspace(0, 1, 5)): r.append(tuple(a+(b-a)*t+np.array((-.707, .707))*(d[i] if 0 < i < 4 else 0)))
    r += [(-k, -h), (-m, -m), (-h, -k), (-h, k), (-m, m), (-k, h)]; return [(x, y, z) for x, z in r]


JAG = [(0, 0, 0, 0, 0), (0, 0, 0, 0, 0), (-0.077, -0.046, -0.012, -0.073, 0.072), (0.051, -0.035, -0.037, 0.014, 0.014), (-0.072, 0.037, 0.061, -0.048, -0.057), (-0.049, 0.075, 0.046, -0.06, -0.046), (-0.001, -0.022, -0.06, -0.001, 0.08), (-0.024, 0.041, 0.002, -0.038, -0.004), (0, 0, 0, 0, 0)]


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
    p = Car('GatePier', 'floor', texture_set='GateConcrete', density_class='machine'); p.unfold = True       # the broken corner folds over itself
    # foot: a wider cast base with a sloped shoulder. Low, the lowest hinge (world 102.6 and up) turns over it
    loft(p, C, [pier_ring(y, h) for y, h in ((-.5, 1.2), (.22, 1.2), (.28, 1.185), (.32, 1.15), (.42, 1.04), (.44, 1.01))], (False, True))
    # shaft in two lifts with a recessed day joint; the broken corner sits at bumper height
    chips = [(0.4, None), (1.8, None), (2.0, (0.165, -0.005, -0.074, -0.049, 0.158)), (2.25, (0.264, -0.058, -0.15, -0.044, 0.334)), (2.5, (0.336, -0.054, -0.14, -0.109, 0.281)), (2.76, (0.365, -0.107, -0.195, -0.074, 0.443)), (3.02, (0.22, -0.051, -0.064, -0.056, 0.194)), (3.26, (0.13, -0.06, -0.08, 0.0, 0.149)), (3.46, None)]      # chosen by number: as rough as shape.py allows
    lo = [pier_ring(y, chip=c) for y, c in chips]
    # corner points at uneven heights, or the break reads as a smooth dent
    lo = [[(x, y+(dict(zip(range(3, 8), j))[i] if 3 <= i <= 7 else 0), z) for i, (x, y, z) in enumerate(q)] for q, j in zip(lo, JAG)]
    broken(p, lo+[pier_ring(y, h) for y, h in ((9.0, HALF), (9.03, HALF-.035), (JOINT, HALF-.035))])
    p.rod('BarRust', [(.775, 1.95, -.775), (.77, 2.6, -.77), (.775, 3.5, -.775)], .04, 8)          # the bar the broken corner shows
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
    loft(p, 'TopConcrete', [pier_ring(y, h) for y, h in ((JOINT, HALF-.035), (9.10, HALF-.035), (9.13, HALF), (13.3, HALF), (17.45, HALF))], (False, False))
    # cap: overhang with a drip groove, weathered top
    loft(p, 'TopConcrete', [pier_ring(y, h) for y, h in ((17.44, .9), (17.44, 1.08), (17.465, 1.10), (17.465, 1.12), (17.44, 1.14), (17.44, 1.185), (17.452, 1.21), (17.48, 1.22), (17.77, 1.22), (17.80, 1.21), (17.825, 1.185), (18.0, .5))], (False, True))
    p.views = [(-35, 0), (145, 10)]; p.detail = (V(0, 17.4, -1), 2.4, -35, -10); return p


def visor(p, cy, s):
    """Cut-away hood: long over the lens, short at the sides, open below. Sheet .024 thick."""
    n, r0, r1 = 19, .405, .429; b = p.bm(); Q = []
    for a in np.linspace(-.62, math.pi+.62, n):
        s = math.sin(a); f = BZ-.04-(.14+.42*max(0, .5+.5*s)**1.3); c = math.cos(a)
        Q.append([b.verts.new(V(r*c, cy+r*s, z)) for r, z in ((r0, BZ-.03), (r1, BZ-.03), (r1, f), (r0, f))])
    fs = [b.faces.new((q[i], q[(i+1) % 4], w[(i+1) % 4], w[i])) for q, w in zip(Q, Q[1:]) for i in range(4)]+[b.faces.new(Q[0]), b.faces.new(Q[-1])]
    bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update(); p._finish_faces(fs, s, smooth=True)


def signal(name='GateSignalHead'):
    p = Car(name, 'wall', texture_set='GateSteel', density_class='machine'); N, H, L = [q+name[14:] for q in ('SignalSteel', 'SignalHood', 'SignalLens')]
    # sheet backing board with a folded edge
    rr = lambda w, h, z, r=.09, n=2: [(x, y, z) for x, y in roundrect(w, h, r, n)]
    loft(p, H, [rr(1.34, 3.26, -.235), rr(1.37, 3.29, -.25), rr(1.37, 3.29, -.30), rr(1.33, 3.25, -.31)])
    for i in (-1, 0, 1):
        cy = i*PITCH; q = lambda w, h, z: [(x, y+cy, z) for x, y in roundrect(w, h, .13, 2)]
        loft(p, N, [q(.96, .92, -.31), q(.96, .92, BZ+.05), q(.92, .88, BZ+.012), q(.86, .82, BZ)], (False, True))
        p.disc_z(N, (0, cy, BZ), [(.455, -.01), (.452, .02), (.437, .042), (.415, .05), (.355, .025)], -1, 24)      # lens ring
        p.disc_z(L, (0, cy, BZ), [(.357, .022), (.2, .062), (0, .077)], -1, 24)
        visor(p, cy, H)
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
    prof = [(-1.04, -.036), (-.52, .10), (-.46, .11), (.46, .11), (.52, .10), (1.04, -.036)]      # long slopes: cars roll over it
    for half, cap in (([*xs[:6], -.015], (True, True)), ([.015, *xs[7:]], (True, True))):       # two castings with an open joint: one 17 stud strip would cap the sheet's sharpness
        loft(p, 'SillConcrete', [[(x, y-(rut(x)+low if y > .05 else 0), z) for z, y in prof] for x, low in [(half[0], .03), (half[0]+.03, 0)]+[(x, 0) for x in half[1:-1]]+[(half[-1]-.03, 0), (half[-1], .03)]], cap)
    for z in (-.40, .40):                                                                     # steel edges, one of them a little proud at a joint
        for a, b in ((-X, -2.72), (-2.68, 2.9), (2.94, X)):
            q = [a]+[x for x in xs if a+.3 < x < b-.3]+[b]
            p.strip(F, [(x, .11-rut(x)+(.012 if z < 0 and x == 2.94 else 0), z) for x in q], [(-.03, -.05), (.004, -.05), (.012, -.042), (.012, .042), (.004, .05), (-.03, .05)], (0, 0, 1), caps=True)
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


# ------------------------------------------------------------------ surfaces
def shift(nb, by):
    """Other weather for a second copy: the noises move sideways, heights stay."""
    if by:
        nd = nb.N.new('ShaderNodeVectorMath'); nd.operation = 'ADD'; nb.Lk.new(nb.co(), nd.inputs[0]); nd.inputs[1].default_value = (by, by*.6, 0); nb._co = nd.outputs[0]


def studs(nb):
    x, y, z = nb.xyz(nb.n('ShaderNodeTexCoord', 'Object')); return nb.math('DIVIDE', x, -STUD), nb.math('DIVIDE', z, STUD), nb.math('DIVIDE', y, STUD)


def most(nb, *a):
    q = a[0]
    for b in a[1:]: q = nb.math('MAXIMUM', q, b)
    return q


def pier_paint(nb, top=False):
    """Cast in 1962 between boards, whitewashed up to bumper height more than once. Causes: rain from the cap, splash and moss at the foot,
    rust from the bared bar, cars on the broken corner."""
    X, Y, Z = studs(nb); col, r, m, h = cement(nb, lo=(.150, .146, .130), hi=(.262, .254, .228), stain=.5)
    n, g, f = nb.noise(3.2, 7, .68, seed=81), nb.noise(30, 7, .72, seed=82), nb.noise(150, 4, .65, seed=83)
    bd = nb.smooth(nb.mul(nb.math('PINGPONG', nb.math('DIVIDE', nb.add(Y, 20.0), .72), .5), .72), .016, .004); col = nb.mixc(nb.mul(bd, .45), col, (.075, .070, .060)); h = nb.add(h, nb.mul(bd, .30))      # fins the shutter boards left
    plank = nb.n('ShaderNodeTexWhiteNoise', 'Value', Vector=nb.n('ShaderNodeCombineXYZ', X=nb.math('FLOOR', nb.math('DIVIDE', nb.add(Y, 20.0), .72)), Y=2.0, Z=5.0)); col = nb.mixc(nb.mul(plank, .22), col, (.105, .102, .092))
    if top:
        run = nb.mul(nb.smooth(nb.noise(20, 7, .7, stretch=(1, 1, .045), seed=84), .44, .66), nb.smooth(nb.add(Y, nb.mul(n, 5.0)), 11.0, 17.5)); col = nb.mixc(nb.mul(run, .8), col, (.052, .054, .042))
        cap = nb.smooth(nb.add(Y, nb.mul(nb.sub(g, .5), .5)), 17.45, 17.85); moss = nb.mul(cap, nb.smooth(n, .36, .6)); col = nb.mixc(nb.mul(moss, .85), col, nb.mixc(f, (.040, .052, .020), (.105, .115, .050)))
        return col, nb.mixf(run, r, .97), 0.0, nb.add(h, nb.mul(moss, nb.mul(f, .5)))
    # whitewash: two coats, flaked from the edges and where the splash keeps it wet
    e = nb.edge(.012, .02, .25); wet = nb.smooth(nb.add(Y, nb.mul(nb.sub(n, .5), 1.2)), 1.5, .3)
    wash = nb.smooth(nb.add(Y, nb.mul(nb.sub(g, .5), .10)), 3.72, 3.66); flake = nb.smooth(nb.add(nb.add(nb.mul(n, .52), nb.mul(g, .50)), nb.add(nb.mul(e, .16), nb.mul(wet, .13))), .545, .575); wash = nb.mul(wash, nb.sub(1, flake))
    old = nb.smooth(nb.noise(13, 7, .7, seed=85), .50, .53); white = nb.mixc(old, (.47, .455, .395), (.37, .355, .30)); white = nb.mixc(nb.smooth(nb.noise(24, 6, .7, stretch=(1, 1, .06), seed=86), .5, .75, 0, .55), white, (.17, .150, .110))
    col = nb.mixc(wash, col, white); r = nb.mixf(wash, r, .74); h = nb.add(h, nb.add(nb.mul(wash, .22), nb.mul(nb.mul(wash, old), .10)))
    # the break: aggregate in grey paste, never painted
    gone = nb.math('MINIMUM', nb.sub(1.0, X), nb.add(1.0, Z)); brk = nb.mul(nb.mul(nb.smooth(gone, .006, .022), nb.mul(nb.smooth(X, .35, .45), nb.smooth(Z, -.35, -.45))), nb.mul(nb.smooth(Y, 1.75, 1.85), nb.smooth(Y, 3.52, 3.42)))
    st, sc = nb.vor(52, 'F1', 'Distance'), nb.n('ShaderNodeSeparateColor', 0, Color=nb.vor(52, 'F1', 'Color')); stone = nb.smooth(st, .46, .36)
    ag = nb.mixc(stone, nb.mixc(f, (.115, .108, .094), (.215, .205, .180)), nb.mixc(sc, (.085, .078, .070), (.30, .265, .215))); ag = nb.mixc(nb.smooth(n, .45, .7, 0, .55), ag, (.080, .076, .058))
    col = nb.mixc(brk, col, ag); r = nb.mixf(brk, r, nb.mixf(stone, .96, .68)); h = nb.mixf(brk, h, nb.add(nb.mul(stone, .85), nb.mul(f, .22)))
    # rust below the bar, wider and paler as it runs
    dx = nb.math('ABSOLUTE', nb.add(nb.sub(nb.add(X, Z), 0.0), nb.mul(nb.sub(nb.noise(9, 5, .6, stretch=(1, 1, .3), seed=87), .5), .5))); rr = nb.mul(nb.mul(nb.smooth(dx, .34, .05), nb.mul(nb.smooth(X, .45, .7), nb.smooth(Z, -.45, -.7))), nb.mul(nb.smooth(Y, .5, 2.0), nb.smooth(Y, 3.2, 2.3)))
    rr = nb.mul(rr, nb.smooth(nb.noise(26, 7, .7, stretch=(1, 1, .08), seed=88), .32, .62)); col = nb.mixc(nb.mul(rr, .8), col, nb.mixc(f, (.17, .068, .026), (.30, .135, .055)))
    # foot: splash mud, then moss where the shoulder holds water
    mud = nb.smooth(nb.add(Y, nb.mul(nb.sub(g, .5), .9)), 1.15, .25, 0, .75); col = nb.mixc(mud, col, (.105, .092, .068)); ms = nb.mul(nb.smooth(nb.add(Y, nb.mul(nb.sub(g, .5), .35)), .62, .34), nb.smooth(n, .40, .56)); col = nb.mixc(nb.mul(ms, .9), col, nb.mixc(f, (.036, .048, .018), (.095, .108, .044)))
    return col, nb.mixf(most(nb, mud, ms), r, .97), 0.0, nb.add(h, nb.mul(ms, nb.mul(f, .6)))


LENS = ((PITCH, (.115, .010, .008)), (0.0, (.130, .058, .006)), (-PITCH, (.008, .070, .040)))                # unlit glass, dark: the light itself is a part of its own


def lens_paint(nb, seed=0.0):
    """200 mm pressed glass: rings of small square prisms, bleached by the sun, dust lying in the lower third where the hood lets rain in."""
    X, Y, Z = studs(nb); shift(nb, seed); col = None
    for cy, c in LENS:
        d = nb.sub(Y, cy); on = nb.smooth(nb.math('ABSOLUTE', d), .47, .46); col = nb.mixc(on, col if col is not None else (0, 0, 0), c)
    cy = nb.sub(nb.math('PINGPONG', nb.add(Y, PITCH*20.5), PITCH), PITCH/2)                                              # height from the middle of the lens, up to its sign
    dy = nb.math('ABSOLUTE', cy); rad = nb.math('SQRT', nb.add(nb.mul(X, X), nb.mul(dy, dy)))
    a, b = nb.math('PINGPONG', X, .026), nb.math('PINGPONG', Y, .026); prism = nb.mul(nb.math('MINIMUM', a, b), 38.0); ring = nb.mul(nb.math('PINGPONG', rad, .018), 55.0)
    n, f = nb.noise(20, 7, .7, seed=91), nb.noise(120, 4, .6, seed=92); col = nb.mixc(nb.mul(nb.smooth(prism, .1, .9), .45), col, nb.mixc(.5, col, (.30, .27, .22)))
    low = None
    for cc, _ in LENS:
        q = nb.mul(nb.smooth(nb.add(nb.sub(Y, cc), nb.mul(nb.sub(n, .5), .35)), .0, -.33), nb.smooth(nb.sub(Y, cc), -.47, -.46)); low = q if low is None else most(nb, low, q)
    dust = most(nb, nb.mul(low, .8), nb.smooth(rad, .30, .36, 0, .8), nb.smooth(n, .58, .80, 0, .45)); col = nb.mixc(dust, col, nb.mixc(f, (.085, .075, .056), (.17, .152, .115)))
    return col, nb.mixf(dust, .13, .80), 0.0, nb.add(nb.mul(prism, .55), nb.mul(ring, .25))


def case_paint(nb, seed=0.0, base=(.105, .118, .104), hood=False):
    """Cast light alloy under works green gone chalky; hoods are black sheet steel, bleached on top and rusting along the raw front edge."""
    X, Y, Z = studs(nb); shift(nb, seed); col, r, m, h = outdoor(nb, base, .42, .30 if not hood else .75, -9.0, .5, streaks=.45)
    n, g = nb.noise(6, 7, .68, seed=93), nb.noise(46, 7, .72, seed=94); up_ = nb.smooth(nb.nrm()[2], .15, .85)
    chalk = nb.mul(nb.smooth(nb.add(nb.mul(up_, .55), nb.mul(n, .6)), .42, .85), .6); col = nb.mixc(chalk, col, [c*1.9+.035 for c in base]); r = nb.mixf(chalk, r, .82)
    lie = nb.mul(up_, nb.smooth(g, .40, .62)); col = nb.mixc(nb.mul(lie, .65), col, (.115, .104, .080)); r = nb.mixf(lie, r, .93)               # dust and droppings on what faces up
    if hood:
        front = nb.mul(nb.smooth(nb.add(Z, nb.mul(nb.sub(g, .5), .16)), -.98, -1.12), nb.smooth(n, .34, .52)); col = nb.mixc(front, col, nb.mixc(g, (.11, .042, .018), (.27, .12, .048))); r = nb.mixf(front, r, .92)
    else:                                                                                              # hand grease round the door clips
        clip = nb.mul(nb.smooth(nb.math('ABSOLUTE', nb.sub(X, .46)), .16, .05), nb.smooth(n, .38, .55)); col = nb.mixc(nb.mul(clip, .6), col, (.030, .028, .024)); r = nb.mixf(clip, r, .30)
    return col, r, m, nb.add(h, nb.mul(g, .05))


SURF_W.update({'BarRust': .8})


def gate_specs():
    steel = dict(base=(.165, .178, .172), rough=.45, rust=.7, foot_y=.2, foot_h=1.6, zinc=True)
    d = {C: (pier_paint, {}), 'TopConcrete': (pier_paint, dict(top=True)), F: (outdoor, steel), 'BarRust': (outdoor, dict(base=(.16, .075, .038), rough=.85, rust=.95, foot_y=2.4, foot_h=1.4))}
    for t, q in (('', 0.0), ('B', 7.3)): d.update({N+t: (case_paint, dict(seed=q)), H+t: (case_paint, dict(seed=q+2.1, base=(.030, .032, .031), hood=True)), L+t: (lens_paint, dict(seed=q))})
    return d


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
    if '--greykit' not in ARGS:                                                                    # paint, first look: pier and signal heads. The rest follows after the lead has seen these
        first = [p for p in props if p.name in ('GatePier', 'GatePierTop', 'GateSignalHead', 'GateSignalHeadB')]; q = 512 if '--draft' in ARGS else 2048
        return run_kit('YardGate', first, gate_specs(), resolutions={k: (q, q) for k in ('GateConcrete', 'GateSteel')})
    names = {s for p in props for slots in p.slots.values() for s in slots}                       # flat greys, for bar.py and the grey test in Play
    return run_kit('YardGateGrey', props, {s: surface(lambda nb, c=(.05 if s.startswith((H, 'ReaderCase', 'ReaderKey')) else .32): (nb.mixc(nb.noise(20, 4, .6), [c*.85]*3, [c]*3), .6, 0.0, 0.0)) for s in names}, resolutions={k: (512, 512) if '--shapeonly' in ARGS else (2048, 2048) for k in ('GateConcrete', 'GateSteel')})


if not os.environ.get('BW_NOMAIN'):
    gate_main()
