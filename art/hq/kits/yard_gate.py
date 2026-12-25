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
HALF, CH = 1.0, .11                                    # half width of the pier, corner chamfer


def pier_ring(y, h=HALF, chip=None):
    """Chamfered square; the corner at (+x, -z) has five points, so a bumper can have knocked a piece off it."""
    k = h-CH; r = [(k, h), (h, k)]                                                       # (+x, +z)
    a, b = np.array((h, -k)), np.array((k, -h)); d = chip or (0, 0, 0, 0, 0)
    for i, t in enumerate(np.linspace(0, 1, 5)):
        q = a+(b-a)*t; w = np.array((.0, 1.0))*(1-t)+np.array((-1.0, 0))*t if i in (0, 4) else np.array((-.7, .7)); q = q+w*d[i]; r.append(tuple(q))
    r += [(-k, -h), (-h, -k), (-h, k), (-k, h)]; return [(x, y, z) for x, z in r]


JAG = [(0,)*5, (0,)*5, (.05, -.03, .06, -.05, .02), (-.06, .08, -.07, .09, -.04), (.07, -.09, .08, -.06, .08), (-.08, .06, -.05, .10, -.07), (.04, -.06, .05, -.02, .05), (0,)*5]


def broken(p, rings):
    """Pier shaft: smooth concrete, but the faces of the broken corner stay flat and hard."""
    b = p.bm(); Q = [[b.verts.new(V(*q)) for q in g] for g in rings]; n = len(Q[0]); fs, hard = [], []
    for k, (a, c) in enumerate(zip(Q, Q[1:])):
        for i in range(n):
            q = (a[i], a[(i+1) % n], c[(i+1) % n], c[i])
            if 1 <= k <= 6 and 2 <= i <= 5: hard += [b.faces.new(q[:3]), b.faces.new((q[0], q[2], q[3]))]
            else: fs.append(b.faces.new(q))
    bmesh.ops.recalc_face_normals(b, faces=fs+hard); b.normal_update(); p._finish_faces(fs, C, smooth=True); p._finish_faces(hard, C, smooth=False)


def pier():
    p = Car('GatePier', 'floor', texture_set='Gate', density_class='machine')
    # foot: a wider cast base with a sloped shoulder. Low, the lowest hinge (world 102.6 and up) turns over it
    loft(p, C, [pier_ring(y, h) for y, h in ((-.5, 1.2), (.24, 1.2), (.31, 1.17), (.44, 1.02))], (False, True))
    # shaft in two lifts with a recessed day joint; the broken corner sits at bumper height
    chips = [(.40, None), (2.05, None), (2.14, (.02, .05, .13, .05, .02)), (2.36, (.17, .12, .25, .13, .20)), (2.70, (.14, .25, .19, .29, .11)), (3.02, (.22, .13, .27, .14, .17)), (3.30, (.03, .13, .07, .15, .02)), (3.43, None)]
    lo = [pier_ring(y, chip=c) for y, c in chips]
    # corner points at uneven heights, or the break reads as a smooth dent
    lo = [[(x, y+(dict(zip(range(2, 7), j))[i] if 2 <= i <= 6 else 0), z) for i, (x, y, z) in enumerate(q)] for q, j in zip(lo, JAG)]
    broken(p, lo+[pier_ring(y, h) for y, h in ((9.0, HALF), (9.03, HALF-.035), (9.10, HALF-.035), (9.13, HALF), (17.45, HALF),)])
    p.rod(F, [(.775, 1.95, -.775), (.77, 2.6, -.77), (.775, 3.5, -.775)], .04, 6)          # the bar the broken corner shows
    # cap: overhang with a drip groove, weathered top
    loft(p, C, [pier_ring(y, h) for y, h in ((17.44, .9), (17.44, 1.08), (17.49, 1.11), (17.44, 1.14), (17.44, 1.2), (17.48, 1.22), (17.78, 1.22), (17.83, 1.19), (18.0, .5))], (False, True))
    # conduit up both road faces to the signal heads, on saddles, out of a cast box
    for s in (-1, 1):
        z, x = s*(HALF+.09), -.72 if s < 0 else 0                                          # inside it runs up the middle: the hinge plates need the edge
        p.rod(F, [(x, .30, z), (x, 2.12, z)], .062, 8); p.rod(F, [(x, 2.6, z), (x, 8.55, z), (x+.06, 8.75, z), (x+.2, 8.82, z), (.0, 8.82, z)] if x else [(0, 2.6, z), (0, 8.82, z)], .062, 8)
        for y in (4.1, 7.2):
            p.strip(F, [(x-.17, y, s*(HALF+.012)), (x-.085, y, s*(HALF+.012)), (x-.06, y, s*(HALF+.163)), (x+.06, y, s*(HALF+.163)), (x+.085, y, s*(HALF+.012)), (x+.17, y, s*(HALF+.012))], [(-.012, -.05), (.012, -.05), (.012, .05), (-.012, .05)], (0, 1, 0), caps=True)
            for e in (-.13, .13): nut(p, (x+e, y, s*(HALF+.024)), (0, 0, s), .024)
        a, b = sorted((s*HALF, s*(HALF+.2))); p.bx(F, (x-.2, 2.1, a), (x+.2, 2.62, b), .035, 1)
        a, b = sorted((s*(HALF+.18), s*(HALF+.23))); p.bx(F, (x-.225, 2.08, a), (x+.225, 2.64, b), .018, 1)
        for e, y in ((-.17, 2.59), (.17, 2.13)): nut(p, (x+e, y, s*(HALF+.23)), (0, 0, s), .028)
    p.views = [(-35, 6), (35, 4), (150, 6)]; p.detail = (V(.8, 2.7, -1), 1.8, 35, 8); return p


def visor(p, cy):
    """Cut-away hood: long over the lens, short at the sides, open below. Sheet .024 thick."""
    n, r0, r1 = 15, .405, .429; b = p.bm(); Q = []
    for a in np.linspace(-.62, math.pi+.62, n):
        s = math.sin(a); f = BZ-.04-(.14+.42*max(0, .5+.5*s)**1.3); c = math.cos(a)
        Q.append([b.verts.new(V(r*c, cy+r*s, z)) for r, z in ((r0, BZ-.03), (r1, BZ-.03), (r1, f), (r0, f))])
    fs = [b.faces.new((q[i], q[(i+1) % 4], w[(i+1) % 4], w[i])) for q, w in zip(Q, Q[1:]) for i in range(4)]+[b.faces.new(Q[0]), b.faces.new(Q[-1])]
    bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update(); p._finish_faces(fs, H, smooth=True)


def signal():
    p = Car('GateSignalHead', 'wall', texture_set='Gate', density_class='machine')
    # sheet backing board with a folded edge
    rr = lambda w, h, z, r=.09, n=2: [(x, y, z) for x, y in roundrect(w, h, r, n)]
    loft(p, H, [rr(1.34, 3.26, -.235), rr(1.37, 3.29, -.25), rr(1.37, 3.29, -.30), rr(1.33, 3.25, -.31)])
    for i in (-1, 0, 1):
        cy = i*PITCH; q = lambda w, h, z: [(x, y+cy, z) for x, y in roundrect(w, h, .13, 2)]
        loft(p, N, [q(.96, .92, -.31), q(.96, .92, BZ+.05), q(.92, .88, BZ+.012), q(.86, .82, BZ)], (False, True))
        p.disc_z(N, (0, cy, BZ), [(.455, -.01), (.43, .05), (.355, .02)], -1, 24)      # lens ring
        p.disc_z(L, (0, cy, BZ), [(.357, .022), (.2, .062), (0, .077)], -1, 24)
        visor(p, cy)
        disc_between(p, N, (-.485, cy-.3, BZ+.07), (-.485, cy+.3, BZ+.07), .045, 8)           # door: hinge one side, clip the other
        p.bx(N, (.455, cy-.09, BZ-.015), (.53, cy+.09, BZ+.10), .012, 1)
    # stand-offs to the pier: two channel arms on bolted plates
    for y in (-1.15, 1.15):
        p.bx(N, (-.3, y-.17, -.045), (.3, y+.17, .0), .014, 1); p.bx(N, (-.11, y-.09, -.25), (.11, y+.09, -.03), .02, 1)
        nut(p, (math.copysign(.22, y), y, -.045), (0, 0, -1), .042)
    # cable: gland under the lowest case, a loop back to the pier
    up(p, N, [(.10, -1.41), (.10, -1.55), (.07, -1.60), (0, -1.60)], at=(0, 0, -.45), seg=12)
    p.rod(H, [(0, -1.58, -.45), (0, -1.78, -.44), (0, -1.90, -.34), (0, -1.90, -.17), (0, -1.85, -.09)], .042, 8)
    up(p, N, [(.13, 1.40), (.13, 1.47), (0, 1.52)], at=(0, 0, -.45), seg=12)
    p.views = [(-35, 4), (90, 4), (30, -18)]; p.detail = (V(0, .5, -.7), 1.5, -30, 6); return p


PIN = (8.10, -249.10); HINGES = (1.20, 6.90, 13.10)         # pin axis in the world, hinge centres above the ground (read from LeafE_Steel)


def hinge(s, name):
    """Fixed half of one hinge: a plate bolted to the inside face of the pier, two lugs, a short pin. The leaf brings its own knuckle
    (y -.45 to .45, radius .28). Origin on the pin axis at the hinge centre; s = +1: pier towards +X. Face of the pier at z = -.30."""
    p = Car(name, 'wall', texture_set='Gate', density_class='machine'); m = lambda x: x*s
    a, b = sorted((m(.43), m(1.02))); p.bx(F, (a, -.74, -.30), (b, .74, -.215), .016, 1)
    a, b = sorted((m(.60), m(.69))); p.bx(F, (a, -.49, -.225), (b, .49, -.06), .012, 1)          # web between the lugs
    eye = [(.25*math.cos(t), .25*math.sin(t)) for t in np.linspace(1.15, 4.25, 9)]
    out = [(.86, -.225), (.82, -.10)]+eye+[(.40, -.225)]
    for y in (-.545, .545):
        k = lambda q, g: [(m(x*g+(1-g)*.3), q, z*g+(1-g)*-.05) for x, z in out]
        loft(p, F, [k(y-.065, .95), k(y-.045, 1), k(y+.045, 1), k(y+.065, .95)])
    up(p, C2, [(0, -.80), (.10, -.80), (.115, -.785), (.115, .62), (.19, .63), (.19, .70), (.15, .735), (0, .74)], seg=12)      # pin with its head
    up(p, C2, [(.0, .73), (.035, .735), (.042, .77), (.025, .795), (0, .80)], seg=8)                                       # grease nipple
    up(p, C2, [(.115, -.655), (.18, -.655), (.18, -.625), (.115, -.625)], seg=12)                                         # washer over the split pin
    p.rod(C2, [(-.19, -.705, .02), (.0, -.705, .0), (.17, -.705, .01), (.21, -.74, .02)], .018, 5)
    for y in (-.64, -.33, .33, .64): nut(p, (m(.88), y, -.215), (0, 0, 1), .052)
    p.views = [(150, 12), (210, -8), (180, 4)]; p.detail = (V(0, .1, 0), 1.6, 150, 10); return p


def threshold():
    """The strip under the two leaves (name in the place: GateTrack). Swing leaves need no rail: a cast sill with steel edges and, in the middle, the
    stop both leaves close against, with the socket of the drop bolt. Origin on the ground, middle of the gate. Leaves hang .30 above the ground."""
    p = Car('GateTrack', 'floor', texture_set='Gate', density_class='machine'); X = 8.18
    xs = [-X, -7.1, -5.9, -4.8, -3.6, -2.0, 0, 2.1, 3.7, 4.9, 6.0, 7.0, X]
    rut = lambda x: .045*sum(math.exp(-((x-c)/.75)**2) for c in (-4.9, -3.9, 4.1, 5.0))            # two wheel tracks worn into the sill
    prof = [(-.62, -.25), (-.60, .02), (-.47, .115), (-.36, .125), (.36, .125), (.47, .115), (.60, .02), (.62, -.25)]
    loft(p, C, [[(x, y-(rut(x) if y > .05 else 0), z) for z, y in prof] for x in xs])
    for z in (-.40, .40):                                                                     # steel edges, one of them bent up at a joint
        for a, b in ((-X, -2.72), (-2.68, 2.9), (2.94, X)):
            q = [a]+[x for x in xs if a+.3 < x < b-.3]+[b]
            p.strip(F, [(x, .135-rut(x)+(.03 if z < 0 and x == 2.94 else 0), z) for x in q], [(-.03, -.05), (.012, -.05), (.012, .05), (-.03, .05)], (0, 0, 1), caps=True)
    p.bx(F, (-.42, .09, -.33), (.42, .165, .33), .018, 1)
    loft(p, F, [[(x, y, z) for x, z in ((-w, c), (w, c), (w, d), (-w, d))] for y, w, c, d in ((.15, .26, .06, .27), (.25, .24, .09, .26), (.275, .21, .12, .23))], (False, True))        # the stop
    up(p, F, [(.135, .15), (.135, .20), (.085, .20), (.085, .10), (0, .10)], at=(0, 0, -.13), seg=12)
    for x in (-.34, .34):
        for z in (-.25, .25): nut(p, (x, .165, z), (0, 1, 0), .038)
    p.views = [(-25, 25), (25, 18), (0, 60)]; p.detail = (V(0, .1, 0), 2.2, -25, 25); return p


def notice():
    """Pressed plate on two rails, one corner bent out. Origin at the back of the rails, middle of the plate. Print comes with the paint."""
    p = Car('GateSignBoard', 'wall', texture_set='Gate', density_class='hand'); W, Hh = 1.45, .55
    nx, ny = 6, 4; b = p.bm(); zf = -.135
    def pt(i, j, back):
        x, y = -W+2*W*i/nx, -Hh+2*Hh*j/ny; d = max(0, (x-.35)/.9+(-y+.10)/.5-.95); e = i in (0, nx) or j in (0, ny)
        return V(x, y, zf-.34*d**1.3+(.05 if back else (.012 if e else 0)))
    A = [[[b.verts.new(pt(i, j, k)) for j in range(ny+1)] for i in range(nx+1)] for k in (0, 1)]
    fs = [b.faces.new((A[k][i][j], A[k][i+1][j], A[k][i+1][j+1], A[k][i][j+1])) for k in (0, 1) for i in range(nx) for j in range(ny)]
    for i in range(nx): fs += [b.faces.new((A[0][i][j], A[0][i+1][j], A[1][i+1][j], A[1][i][j])) for j in (0, ny)]
    for j in range(ny): fs += [b.faces.new((A[0][i][j], A[0][i][j+1], A[1][i][j+1], A[1][i][j])) for i in (0, nx)]
    bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update(); p._finish_faces(fs, 'SignPlate', smooth=True)
    for y in (-.34, .34):
        p.bx(F, (-1.2, y-.06, -.085), (1.2, y+.06, 0), .012, 1)
        for x in (-1.1, 1.1):
            if (x, y) != (1.1, -.34): nut(p, (x, y, zf+.006), (0, 0, -1), .034)                  # the fourth bolt is gone, that is why the corner bends
    p.views = [(-30, 5), (30, -5), (0, 0)]; p.detail = (V(1.1, -.3, 0), 1.2, 35, 0); return p


def reader():
    """Card reader with keypad on the road face of the west pier. Origin on the pier face, middle of the body. The small display and the
    lamp stay live parts in Studio (Reader_Screen, ReaderLED), in the recess and above the keys."""
    p = Car('GateReader', 'wall', texture_set='Gate', density_class='hand'); K = 'ReaderCase'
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
    up(p, F, [(.075, -.47), (.075, -.56), (.055, -.58), (.0, -.58)], at=(-.12, 0, -.12), seg=10)
    p.rod(F, [(-.12, -.56, -.12), (-.12, -.95, -.115), (-.12, -1.25, -.07), (-.12, -4.3, -.07)], .045, 8)            # steel conduit down into the foot
    for y in (-1.9, -3.4): p.bx(F, (-.24, y-.035, -.125), (.0, y+.035, 0), .01, 1)
    p.views = [(-30, 5), (30, 8), (0, 0)]; p.detail = (V(0, 0, -.2), 1.2, -25, 8); return p


HEADY = 10.65                                          # amber lamp above the ground (112.65)
G_SHOTS = [('road', (-11, 5, -25), (0, 8.2, 0), 56), ('eye', (-4.5, 4.6, -10), (-8, 7.4, 0), 66), ('inside', (4.2, 5, 9), (8.9, 7.2, 0), 60), ('hinge', (6.4, 7.6, 3.6), (8.5, 6.9, 1.2), 34),
           ('hinge_low', (6.3, 3.2, 4.4), (8.7, 1.2, 1.1), 36), ('sill', (1.2, 1.9, -2.2), (2.6, .1, 0), 46), ('reader', (-10.6, 5.2, -4.2), (-9.5, 4.5, -1.1), 28), ('notice', (-12.6, 9.0, -4.0), (-15.8, 10.4, 0), 34)]


def gate_main():
    props = [pier(), signal(), hinge(1, 'GateHingeE'), hinge(-1, 'GateHingeW'), threshold(), notice(), reader()]
    if '--clay' in ARGS or '--assembled' in ARGS:
        T = Matrix.Translation; turn = Matrix.Rotation(math.pi, 4, 'Z')
        px, pz = PIN[0], PIN[1]+250.4; P = [T(V(s*9.4, 0, 0)) for s in (-1, 1)]
        return stage(props, {'GatePier': P, 'GateSignalHead': [m @ T(V(0, HEADY, -HALF)) for m in P]+[m @ T(V(0, HEADY, HALF)) @ turn for m in P],
                             'GateHingeE': [T(V(px, y, pz)) for y in HINGES], 'GateHingeW': [T(V(-px, y, pz)) for y in HINGES], 'GateTrack': [Matrix.Identity(4)],
                             'GateSignBoard': [T(V(-15.8, 10.5, -.2))], 'GateReader': [T(V(-9.5, 4.62, -HALF))]}, G_SHOTS, '--clay' in ARGS)
    raise SystemExit('grey shapes only: no paint before the lead says so')


if not os.environ.get('BW_NOMAIN'):
    gate_main()
