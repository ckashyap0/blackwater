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
    # foot: a wider cast base with a sloped shoulder
    loft(p, C, [pier_ring(y, h) for y, h in ((-.5, 1.2), (1.32, 1.2), (1.40, 1.17), (1.56, 1.02))], (False, True))
    # shaft in two lifts with a recessed day joint; the broken corner sits at bumper height
    chips = [(1.5, None), (2.05, None), (2.14, (.02, .05, .13, .05, .02)), (2.36, (.17, .12, .25, .13, .20)), (2.70, (.14, .25, .19, .29, .11)), (3.02, (.22, .13, .27, .14, .17)), (3.30, (.03, .13, .07, .15, .02)), (3.43, None)]
    lo = [pier_ring(y, chip=c) for y, c in chips]
    # corner points at uneven heights, or the break reads as a smooth dent
    lo = [[(x, y+(dict(zip(range(2, 7), j))[i] if 2 <= i <= 6 else 0), z) for i, (x, y, z) in enumerate(q)] for q, j in zip(lo, JAG)]
    broken(p, lo+[pier_ring(y, h) for y, h in ((9.0, HALF), (9.03, HALF-.035), (9.10, HALF-.035), (9.13, HALF), (17.45, HALF),)])
    p.rod(F, [(.775, 1.95, -.775), (.77, 2.6, -.77), (.775, 3.5, -.775)], .04, 6)          # the bar the broken corner shows
    # cap: overhang with a drip groove, weathered top
    loft(p, C, [pier_ring(y, h) for y, h in ((17.44, .9), (17.44, 1.08), (17.49, 1.11), (17.44, 1.14), (17.44, 1.2), (17.48, 1.22), (17.78, 1.22), (17.83, 1.19), (18.0, .5))], (False, True))
    # conduit up both road faces to the signal heads, on saddles, out of a cast box
    for s in (-1, 1):
        z, x = s*(HALF+.09), .72*s
        p.rod(F, [(x, 1.45, z), (x, 2.12, z)], .062, 8); p.rod(F, [(x, 2.6, z), (x, 8.55, z), (x-.06*s, 8.75, z), (x-.2*s, 8.82, z), (.0, 8.82, z)], .062, 8)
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


HEADY = 10.65                                          # amber lamp above the ground (112.65)
G_SHOTS = [('road', (-9, 4.5, -19), (0, 9.2, 0), 50), ('head', (-2.6, 9.6, -5.2), (0, 10.6, -1.2), 36), ('eye', (-4.5, 4.2, -8), (0, 8.6, -.5), 70), ('chip', (3.2, 3.8, -4.8), (.5, 2.6, -.8), 40), ('side', (6.5, 10.4, -1.6), (0, 10.6, -1.2), 34), ('cap', (-4.6, 14, -7), (0, 16.6, 0), 40)]


def gate_main():
    props = [pier(), signal()]
    if '--clay' in ARGS or '--assembled' in ARGS:
        T = Matrix.Translation; turn = Matrix.Rotation(math.pi, 4, 'Z')
        return stage(props, {'GatePier': [Matrix.Identity(4)], 'GateSignalHead': [T(V(0, HEADY, -HALF)), T(V(0, HEADY, HALF)) @ turn]}, G_SHOTS, '--clay' in ARGS)
    raise SystemExit('grey shapes only: no paint before the lead says so')


if not os.environ.get('BW_NOMAIN'):
    gate_main()
