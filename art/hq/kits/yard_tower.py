# kit-requires: yard_car.py
# kit-requires: yard_truck.py
# kit-requires: yard_lamps.py
# kit-requires: yard_walls.py
# kit-requires: yard_tanks.py
"""R55 light tower trailer. Studs, car axes: X right, Y up from the ground, front (tow bar) is -Z.

The origin sits on the ground under the middle of the old Trailer box (its centre is 1.9 up). The mast stands at z -2,
where the old Mast was. Lamp cases stand where the old Head parts were, open to the front: the old Neon Lens parts stay
inside their rims and still make the light.
Real thing: GPO Broomwade single-tool trailer, 1951, 8 ft 6 in x 4 ft 1 in (9.3 x 4.4 studs). See tasks/R63_bar/refs.md.
Body and frame make the trailer, mast and head the tower. There are three towers, so three copies of each.
"""
AX, WR = .65, 1.1                                      # axle z, wheel radius (also the axle height)
MZ = -2.0                                              # mast
LAMPS = (-1.5, -.5, .5, 1.5)
Y, D, G, B, R = 'TowerYellow', 'TowerDark', 'TowerZinc', 'TowerBolt', 'TowerTyre'


def loft(p, s, rings, cap=(True, True)):
    b = p.bm(); Q = [[b.verts.new(V(*q)) for q in r] for r in rings]; n = len(Q[0]); fs = []
    for a, c in zip(Q, Q[1:]): fs += [b.faces.new((a[i], a[(i+1) % n], c[(i+1) % n], c[i])) for i in range(n)]
    if cap[0]: fs.append(b.faces.new(Q[0]))
    if cap[1]: fs.append(b.faces.new(Q[-1]))
    bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update(); p._finish_faces(fs, s, smooth=True)


def shell(inset=0.0):
    """Canopy outline (x, y): straight sides, rolled shoulders, slightly crowned roof."""
    w, y0, y1, r = 1.6-inset, 1.42+inset, 3.42, .42-inset; half = [(w, y0), (w, 2.0), (w, y1)]
    half += [(w-r+r*math.cos(a), y1+r*math.sin(a)) for a in np.linspace(0, 1.42, 8)[1:]]; x, y = half[-1]
    half += [(x*(1-t), y+.07*(1-(1-t)**2)) for t in (.4, .75)]; return half+[(0, y+.07)]+[(-a, c) for a, c in reversed(half)]


def nut(p, c, n, r=.05): flat(p.lathe_dir(B, np.array(c, float), np.array(n, float), [(r, -.01), (r, r*.6), (r*.82, r*.8), (0, r*.8)], 6) or [])


def wheel_at(p, s):
    q = [(.64, .0), (.82, -.01), (.98, .01)]+[(WR-.1+.1*math.sin(t), .13-.1*math.cos(t)) for t in np.linspace(.35, math.pi/2, 5)]
    back = [q[0]]+q[2:]                                                # the inner wall is hardly seen: fewer rings
    prof = q+[e for g in (.18, .3) for e in ((WR, g-.014), (WR-.028, g-.012), (WR-.028, g+.012), (WR, g+.014))]+[(c, .48-h) for c, h in reversed(back)]
    p.disc_x(R, (s*1.62, WR, AX), prof, s, 32)
    p.disc_x(Y, (s*1.62, WR, AX), [(.69, .45), (.665, .468), (.64, .46), (.6, .41), (.56, .3), (.55, .14), (.57, .09), (.62, .03)], s, 32)
    p.disc_x(Y, (s*1.62, WR, AX), [(.56, .2), (.46, .27), (.34, .29), (.3, .265), (.23, .265), (.2, .285), (.195, .34), (.175, .38), (.13, .4), (0, .41)], s, 32)
    for i in range(5): a = TAU*i/5; nut(p, (s*1.905, WR+.38*math.sin(a), AX+.38*math.cos(a)), (s, 0, 0), .055)
    # mudguard: a rolled sheet on three stays
    arc = [(s*1.86, WR+1.3*math.sin(a), AX+1.3*math.cos(a)) for a in np.linspace(.12, math.pi-.12, 19)]
    p.strip(Y, arc, [(.013, .27), (.013, -.25), (-.028, -.305), (-.045, -.285), (-.013, -.24), (-.013, .27)], (s, 0, 0), caps=True)
    for a in (.35, 1.57, 2.8): p.bx(D, (min(s*1.5, s*1.8), WR+1.24*math.sin(a)-.03, AX+1.24*math.cos(a)-.05), (max(s*1.5, s*1.8), WR+1.24*math.sin(a)+.03, AX+1.24*math.cos(a)+.05), .012, 1)


def jack(p, x, z):
    """Screw jack: sleeve on the frame, threaded leg, swivel pad, crank."""
    s = 1 if x > 0 else -1; p.bx(D, (min(s*1.0, x), 1.12, z-.09), (max(s*1.0, x), 1.3, z+.09), .02, 1)
    up(p, Y, [(.0, .86), (.12, .86), (.13, .88), (.13, 1.9), (.12, 1.92), (.05, 1.95), (0, 1.95)], at=(x, 0, z), seg=12)
    prof = [(0, .08)]+[q for i in range(5) for q in ((.05, .1+.154*i), (.07, .177+.154*i))]+[(.05, .87)]; up(p, G, prof, at=(x, 0, z), seg=12)
    p.bx(G, (x-.24, 0, z-.24), (x+.24, .05, z+.24), .015, 1); up(p, G, [(.13, .04), (.13, .09), (.08, .14), (0, .14)], at=(x, 0, z), seg=12)
    p.rod(G, [(x, 1.93, z), (x, 2.04, z), (x+s*.04, 2.08, z), (x+s*.3, 2.08, z), (x+s*.34, 2.12, z), (x+s*.34, 2.34, z)], .035, 8); up(p, D, [(0, 2.16), (.05, 2.16), (.06, 2.2), (.06, 2.38), (.04, 2.42), (0, 2.42)], at=(x+s*.34, 0, z), seg=10)


def dial(p, x, y, z, turn):
    p.disc_z(D, (x, y, z), [(.15, 0), (.15, .05), (.135, .065), (.12, .05), (.12, .02), (0, .02)], -1, 24); p.disc_z('TowerDial', (x, y, z), [(.118, .024), (0, .024)], -1, 20)
    a = math.radians(turn); p.rod(D, [(x, y-.03, z-.035), (x+.09*math.sin(a), y-.03+.09*math.cos(a), z-.035)], .009, 4)


def frame():
    p = Car('LightTowerFrame', 'floor', texture_set='TowerFrame', density_class='machine')
    for s in (-1, 1):                                                                     # frame
        p.bx(D, (min(s*.92, s*1.08), 1.12, -2.35), (max(s*.92, s*1.08), 1.42, 3.0), .02, 1); wheel_at(p, s)
        p.strip(D, [(s*1.0, 1.27, -2.3), (s*.14, 1.27, -4.55)], [(-.07, -.13), (.07, -.13), (.07, .13), (-.07, .13)], (0, 1, 0), caps=True)
        for i, L in enumerate((.95, .7, .45)): p.strip(D, [(s*1.28, .86-.05*i+.14*(t*L/.95)**2, AX+t*L) for t in np.linspace(-1, 1, 5)], [(-.09, -.022), (.09, -.022), (.09, .022), (-.09, .022)], (0, 1, 0), caps=True)
        for z in (-.93, .93): p.bx(D, (s*1.28-.1, .96, AX+z-.06), (s*1.28+.1, 1.2, AX+z+.06), .02, 1); p.bx(D, (min(s*1.0, s*1.36), 1.14, AX+z-.06), (max(s*1.0, s*1.36), 1.26, AX+z+.06), .02, 1)
        for z in (-2.2, 2.85): jack(p, s*1.42, z)
    p.rod(D, [(-1.75, WR, AX), (1.75, WR, AX)], .1, 12)
    for z in (-2.3, -1.45, .6, 2.9): p.bx(D, (-.95, 1.14, z-.07), (.95, 1.4, z+.07), .02, 1)
    p.bx(D, (-1.05, 1.4, -2.38), (1.05, 1.46, -1.44), .012, 1)                            # tread plate under the mast
    # tow bar: sleeve, over-run damper, ring, handbrake, prop stand, safety chain
    p.bx(D, (-.2, 1.1, -4.85), (.2, 1.44, -4.35), .03, 2); disc_between(p, G, (0, 1.27, -4.8), (0, 1.27, -5.2), .085, 14)
    p.rod(D, [(.24*math.sin(a), 1.27, -5.38+.2*math.cos(a)) for a in np.linspace(0, TAU, 25)[:-1]], .058, 8, closed=True)
    disc_between(p, D, (0, 1.27, -5.08), (0, 1.27, -5.24), .125, 14)
    p.rod(D, [(.27, 1.3, -4.5), (.27, 1.75, -4.32), (.27, 2.05, -4.2)], .035, 8); disc_between(p, R, (.27, 1.95, -4.24), (.27, 2.2, -4.14), .05, 10); disc_between(p, B, (.18, 1.3, -4.5), (.31, 1.3, -4.5), .06, 10)
    up(p, Y, [(0, .62), (.1, .62), (.11, .64), (.11, 1.98), (.1, 2.0), (0, 2.0)], at=(-.36, 0, -4.0), seg=12); up(p, G, [(0, .05), (.075, .05), (.075, .64)], at=(-.36, 0, -4.0), seg=12); up(p, D, [(0, 0), (.24, 0), (.25, .015), (.25, .04), (.1, .07), (.07, .12), (0, .12)], at=(-.36, 0, -4.0), seg=24)
    p.bx(D, (-.42, 1.16, -4.1), (-.1, 1.38, -3.9), .02, 1); p.rod(G, [(-.48, 1.66, -4.0), (-.22, 1.66, -4.0)], .03, 8)
    p.rod(B, [(.12, 1.12, -4.7), (.2, .74, -4.86), (.16, .62, -5.0), (.08, .82, -5.16), (.06, 1.12, -5.22)], .028, 6)
    p.views = [(-38, 14), (90, 8), (142, 16)]; p.detail = (V(1.4, 1.2, AX), 1.6, 60, 8); return p


def body():
    p = Car('LightTowerBody', 'floor', texture_set='TowerBody', density_class='machine')
    # canopy: one shell, its ends eased, a door each side
    z0, z1 = -1.4, 3.02; loft(p, Y, [[(x, y, z) for x, y in shell(i)] for i, z in ((.045, z0), (.013, z0+.013), (0, z0+.045), (0, z1-.045), (.013, z1-.013), (.045, z1))])
    for s in (-1, 1):
        a, b = sorted((s*1.58, s*1.64)); p.bx(Y, (a, 1.98, -1.22), (b, 3.36, 2.84), .02, 2)
        a, b = sorted((s*1.62, s*1.675)); p.bx(Y, (a, 2.12, -1.08), (b, 3.22, .78), .025, 2)                       # pressed field
        for z in (1.0, 1.92):                                                            # two banks of louvres
            for i in range(7): y = 2.17+.155*i; p.bx(Y, (s*1.665-.05, y, z), (s*1.665+.05, y+.035, z+.76), .012, 1, rot=(0, s*.62, 0))
        for z in (-.9, .8, 2.5):                                                         # hinges along the top
            disc_between(p, D, (s*1.655, 3.41, z-.16), (s*1.655, 3.41, z+.16), .042, 10); a, b = sorted((s*1.63, s*1.662)); p.bx(D, (a, 3.2, z-.13), (b, 3.4, z+.13), .01, 1); [nut(p, (s*1.66, 3.27, z+q), (s, 0, 0), .028) for q in (-.08, .08)]
        for z in (-.7, 2.3):                                                             # over-centre catches
            a, b = sorted((s*1.6, s*1.7)); p.bx(D, (a, 1.68, z-.09), (b, 1.86, z+.09), .02, 1); p.rod(G, [(s*1.72, 1.8, z-.06), (s*1.72, 2.1, z-.06), (s*1.72, 2.1, z+.06), (s*1.72, 1.8, z+.06)], .018, 6, closed=True); a, b = sorted((s*1.63, s*1.74)); p.bx(D, (a, 2.05, z-.08), (b, 2.12, z+.08), .015, 1)
        p.rod(G, [(s*1.66, 2.02, .62), (s*1.76, 2.02, .66), (s*1.76, 2.02, 1.0), (s*1.66, 2.02, 1.04)], .025, 8)        # door pull
        for z in (-1.1, .1, 1.3, 2.7): nut(p, (s*1.6, 1.56, z), (s, 0, 0), .035)
    # rear end: radiator behind a slatted guard, reflectors, filler
    p.bx('TowerCore', (-1.12, 1.78, 2.98), (1.12, 3.4, 3.04), .01, 1)
    for x in (-1, 1): p.bx(Y, (min(x*1.1, x*1.24), 1.66, 3.0), (max(x*1.1, x*1.24), 3.52, 3.12), .025, 2); disc_between(p, D, (x*1.4, 1.7, 3.0), (x*1.4, 1.7, 3.07), .13, 20); p.disc_z('TowerRed', (x*1.4, 1.7, 3.05), [(.108, .03), (.09, .05), (0, .055)], 1, 20)
    for y in (1.66, 3.4): p.bx(Y, (-1.24, y, 3.0), (1.24, y+.12, 3.12), .025, 2)
    for i in range(17): x = -1.04+2.08*i/16; p.bx(Y, (x-.022, 1.76, 3.05), (x+.022, 3.42, 3.1), .008, 1)
    # front end: switch panel under a drip hood, sockets, maker's plate
    p.bx(D, (.42, 2.2, -1.47), (1.4, 3.14, -1.38), .02, 2); p.bx(Y, (.36, 3.14, -1.62), (1.46, 3.2, -1.38), .015, 1)
    dial(p, .66, 2.9, -1.47, -35); dial(p, 1.06, 2.9, -1.47, 10)
    for i in range(4): x = .57+.22*i; p.disc_z(B, (x, 2.58, -1.47), [(.055, 0), (.055, .03), (.03, .04), (0, .04)], -1, 10); p.rod(D, [(x, 2.58, -1.49), (x, 2.58+(.05 if i != 2 else -.05), -1.58)], .02, 6)
    for x in (.68, 1.14): p.disc_z(D, (x, 2.35, -1.47), [(.1, 0), (.1, .1), (.085, .12), (0, .12)], -1, 18)
    p.bx('TowerDial', (-1.2, 2.86, -1.425), (-.78, 3.12, -1.395), .006, 1); [nut(p, (x, y, -1.425), (0, 0, -1), .016) for x in (-1.17, -.81) for y in (2.89, 3.09)]
    for k in range(2): r = .36-.012*k; p.rod(R, [(-.98+r*math.cos(t), 2.24+(r+.04)*math.sin(t), -1.53-.068*k) for t in np.linspace(0, TAU, 25)[:-1]], .036, 8, closed=True)      # spare cable on its hook
    p.rod(D, [(-.98, 2.6, -1.38), (-.98, 2.56, -1.78), (-.98, 2.68, -1.82)], .03, 8)
    # roof: exhaust with a rain flap, filler, lifting eye
    up(p, D, [(.17, 3.84), (.17, 3.9), (.11, 3.92), (.11, 4.02)], at=(.9, 0, 2.2), seg=24); up(p, 'TowerRust', [(.085, 3.9), (.085, 4.56), (.07, 4.56), (.07, 4.4), (0, 4.4)], at=(.9, 0, 2.2), seg=14); p.bx('TowerRust', (.8, 4.58, 2.1), (1.02, 4.605, 2.32), .008, 1, rot=(-.35, 0, 0))
    up(p, D, [(.2, 3.85), (.2, 3.94), (.17, 3.96), (.17, 4.02), (.15, 4.05), (0, 4.06)], at=(-.8, 0, 2.3), seg=24); p.bx(D, (-.92, 4.05, 2.27), (-.68, 4.1, 2.33), .012, 1)
    p.bx(D, (-.2, 3.86, .6), (.2, 3.95, 1.0), .02, 1); p.rod(D, [(.15*math.cos(t), 4.08+.15*math.sin(t), .8) for t in np.linspace(0, TAU, 25)[:-1]], .035, 8, closed=True)
    p.views = [(-38, 14), (90, 8), (142, 16)]; p.detail = (V(.5, 2.4, -1.6), 1.7, -20, 8); return p


def lattice(p, w, y0, y1, r):
    n = max(2, round((y1-y0)/(w*1.75))); h = (y1-y0)/n; c = [(-w/2, -w/2), (w/2, -w/2), (w/2, w/2), (-w/2, w/2)]
    for x, z in c: p.rod(G, [(x, y0, MZ+z), (x, y1, MZ+z)], r, 8)
    for k in range(4):
        a, b = c[k], c[(k+1) % 4]; [p.rod(G, [((a, b)[j % 2][0], y0+h*j, MZ+(a, b)[j % 2][1]) for j in (i, i+1)], .020, 4) for i in range(n)]
    for y in (y0+.02, y1-.02):                                                            # collar: one hollow rounded ring
        o, i = w+2*r+.02, w-2*r-.02; loft(p, G, [[(a, y+e, MZ+b) for a, b in roundrect(q, q, .03, 2)] for q, e in ((i, -.05), (o-.024, -.05), (o, -.038), (o, .038), (o-.024, .05), (i, .05), (i, -.05))], (False, False))


def case(p, x):
    """Square floodlight case, tipped 20 degrees down like the old Head. The old Lens sits just inside its rim."""
    t = math.radians(20); c, s = math.cos(t), math.sin(t); P = lambda X, Yy, Z: (x+X, 18.0+Yy*c+Z*s, MZ-Yy*s+Z*c) # local -Z looks forward and down
    ring = lambda w, z: [P(a, b, z) for a, b in roundrect(w, w, .07, 3)]
    loft(p, 'TowerCase', [ring(.82, -.2), ring(.84, -.31), ring(.86, -.33), ring(.96, -.33), ring(.98, -.31), ring(.98, -.24), ring(.96, -.22), ring(.92, -.2), ring(.88, .06), ring(.6, .22), ring(.56, .23)])
    for i in range(5):
        X = -.24+.12*i; loft(p, 'TowerCase', [[P(X+a, b, z) for a, b in ((-w, -h), (w, -h), (w, h), (-w, h))] for z, w, h in ((.1, .016, .3), (.26, .016, .24), (.27, .008, .23))])
    for e in (-1, 1):
        a = P(e*.47, 0, 0); disc_between(p, B, a, (a[0]+e*.09, a[1], a[2]), .06, 12)
        p.strip(G, [(x+e*.53, 18.03, MZ), (x+e*.53, 17.56, MZ), (x+e*.47, 17.5, MZ), (x+e*.1, 17.5, MZ)], [(-.016, -.05), (.016, -.05), (.016, .05), (-.016, .05)], (0, 0, 1), caps=True)
    nut(p, (x, 17.52, MZ), (0, 1, 0), .05); a, b = P(0, -.2, .2), P(0, -.3, .34); p.rod(R, [a, b, (x, 17.5, MZ+.3), (x, 17.36, MZ+.12)], .03, 8)


def mast():
    p = Car('LightTowerMast', 'floor', texture_set='TowerMast', density_class='machine')
    p.bx(D, (-.5, 1.46, MZ-.42), (.5, 1.54, MZ+.42), .015, 1); [nut(p, (x, 1.54, MZ+z), (0, 1, 0), .05) for x in (-.41, .41) for z in (-.33, .33)]
    for s in (-1, 1): p.bx(D, (min(s*.39, s*.46), 1.5, MZ-.22), (max(s*.39, s*.46), 2.7, MZ+.22), .02, 1); disc_between(p, B, (s*.36, 2.45, MZ), (s*.52, 2.45, MZ), .09, 12)       # tilt cheeks and pivot
    lattice(p, .62, 1.56, 7.3, .045)
    for w, y in ((.62, 7.3),):                                                  # head sheaves
        z = MZ-w/2-.1; disc_between(p, B, (-.13, y+.02, z), (.13, y+.02, z), .03, 8); p.disc_x(D, (-.035, y+.02, z), [(0, 0), (.13, 0), (.13, .015), (.1, .025), (.1, .045), (.13, .055), (.13, .07), (0, .07)], 1, 20)
        for e in (-1, 1): p.bx(D, (e*.1-.015, y-.08, z-.05), (e*.1+.015, y+.09, MZ-w/2), .008, 1)
    # hand winch
    z = MZ-.52
    for e in (-1, 1): p.bx(D, (e*.26-.025, 2.55, z-.2), (e*.26+.025, 3.0, MZ-.3), .015, 1)
    disc_between(p, D, (-.24, 2.78, z), (.24, 2.78, z), .1, 14); p.disc_x(B, (-.2, 2.78, z), [(.1, 0)]+[q for i in range(5) for q in ((.13, .0+.08*i), (.142, .04+.08*i))]+[(.1, .4)], 1, 24)
    disc_between(p, D, (.24, 2.78, z), (.4, 2.78, z), .05, 10); p.strip(D, [(.4, 2.74, z), (.4, 3.2, z-.1)], [(-.02, -.05), (.02, -.05), (.02, .05), (-.02, .05)], (0, 0, 1), caps=True); disc_between(p, R, (.4, 3.17, z-.09), (.68, 3.17, z-.09), .055, 12)
    p.rod(B, [(.0, 2.92, z), (0, 7.3, MZ-.54)], .018, 4)
    p.rod(R, [(.3, 1.6, MZ+.42), (.22, 2.2, MZ+.4), (.1, 2.6, MZ+.4), (.12, 3.45, MZ+.49), (.1, 4.35, MZ+.4), (-.08, 5.2, MZ+.47), (.08, 6.1, MZ+.4), (.12, 7.0, MZ+.46), (.1, 7.5, MZ+.36)], .038, 8)
    p.views = [(-38, 6), (90, 6), (142, 10)]; p.detail = (V(0, 2.8, MZ-.4), 1.6, -25, 6); return p


def head():
    """Everything above 7 studs: nobody comes nearer than eight, so it takes the large class."""
    p = Car('LightTowerHead', 'floor', texture_set='TowerMast', density_class='large'); lattice(p, .46, 6.7, 12.3, .04); lattice(p, .32, 11.8, 17.3, .035); p.rod(B, [(0, 7.3, MZ-.28), (0, 12.3, MZ-.26)], .018, 4)
    pts = [(.1, 7.5, MZ+.36)]
    for i in range(5): y = 8.35+1.75*i; q = .34-.03*i; pts += [(.02+.1*(-1)**i, y, MZ+q+.09), (.1, y+.9, MZ+q)]
    p.rod(R, pts+[(0, 17.3, MZ+.16)], .038, 8)
    # crosshead
    p.bx(G, (-2.15, 17.32, MZ-.1), (2.15, 17.48, MZ+.1), .025, 2); p.bx(D, (-.24, 17.22, MZ-.2), (.24, 17.34, MZ+.2), .02, 1)
    for e in (-1, 1): p.strip(G, [(e*.14, 16.5, MZ), (e*1.25, 17.33, MZ)], [(-.035, -.035), (.035, -.035), (.035, .035), (-.035, .035)], (0, 0, 1), caps=True)
    for x in LAMPS: case(p, x)
    p.views = [(-38, 6), (90, 6), (142, 10)]; p.detail = (V(.5, 17.8, MZ), 2.6, -25, -6); return p


def tyre_at(nb):
    """Chequered road tyre, grey mud on the walls. Same method as tyre_rubber, centred on this axle."""
    x, y, z = nb.xyz(); y, z = nb.sub(y, AX*STUD), nb.sub(z, WR*STUD); rad = nb.math('DIVIDE', nb.math('SQRT', nb.add(nb.mul(y, y), nb.mul(z, z))), STUD)
    n, f = nb.noise(20, 7, .7), nb.noise(170, 3, .6, seed=3); tread = nb.smooth(rad, 1.0, 1.06); lug = nb.math('PINGPONG', nb.math('MULTIPLY', nb.math('ARCTAN2', y, z), 56/TAU), .5); cut = nb.mul(nb.smooth(lug, .17, .11), nb.mul(tread, nb.smooth(rad, 1.13, 1.12)))
    col = nb.mixc(n, (.030, .029, .028), (.070, .066, .060)); mud = nb.math('MAXIMUM', nb.smooth(nb.ao(.012), .85, .3, 0, .85), nb.smooth(n, .42, .66, 0, .6)); col = nb.mixc(mud, col, (.17, .145, .11)); col = nb.mixc(nb.mul(cut, .75), col, (.012, .012, .012))
    return col, nb.mixf(mud, nb.add(.62, nb.mul(f, .14)), .94), 0.0, nb.add(nb.mul(f, .03), nb.mul(cut, -3.0))


def core(nb):
    """Radiator matrix: fine fins, one oily patch."""
    x, y, z = nb.xyz(); a = nb.math('PINGPONG', x, .006); n = nb.noise(5, 7, .7, seed=71); col = nb.mixc(nb.smooth(a, .0015, .004), (.035, .034, .032), (.17, .165, .15)); col = nb.mixc(nb.smooth(n, .5, .68, 0, .7), col, (.075, .055, .035)); return col, .7, .2, nb.mul(a, 60)


def tower_specs():
    d = lamp_specs(); t = dict(rough=.42, rust=.6)
    return {Y: (shellpaint, dict(base=(.42, .275, .04), h=3.0, rust=.7, chalk=.45, joints=False)), D: (outdoor, dict(base=(.095, .10, .098), rough=.5, rust=.6, foot_y=.3, foot_h=1.4)), G: (outdoor, dict(base=(.23, .24, .235), rough=.42, rust=.5, foot_y=.0, foot_h=2.6, zinc=True)),
            B: d['LampBolt'], R: (tyre_at, {}), 'TowerCore': (core, {}), 'TowerCase': (outdoor, dict(base=(.20, .21, .20), rust=.4, foot_y=-9.0, foot_h=.5, **{'rough': .5})), 'TowerRust': (outdoor, dict(base=(.17, .085, .045), rough=.8, rust=.95, foot_y=3.6, foot_h=1.2)),
            'TowerDial': (outdoor, dict(base=(.46, .44, .37), rough=.35, rust=.15, foot_y=-9.0, foot_h=.5, streaks=.3)), 'TowerRed': (fluted, dict(base=(.40, .022, .014), ribs=.003))}


TW_SHOTS = [('front', (-8, 4.6, -11), (0, 2.6, -.6), 42), ('rear', (8, 5, 10), (0, 2.2, .4), 40), ('panel', (1.6, 3.2, -5.2), (.3, 2.5, -1.4), 44), ('whole', (-15, 6.5, -24), (-4.5, 9.2, -1), 27), ('pair', (-9.5, 5, -15), (-4.6, 2.2, -.8), 29), ('head', (-4.5, 15.6, -8.0), (0, 17.6, -2), 40)]


def old():
    """For the comparison picture only: the plain blocks these replace, at their measured sizes, 9 studs to the side.
    Both towers get the same glowing Lens blocks, because those stay in the game."""
    def block(c, size, col, rot=0, glow=0):
        x, y, z = (q/2 for q in size); t = math.radians(rot); cs, sn = math.cos(t), math.sin(t); v = []
        for i in (-x, x):
            for j in (-y, y):
                for k in (-z, z): v.append(V(c[0]+i, c[1]+j*cs+k*sn, c[2]-j*sn+k*cs))
        me = bpy.data.meshes.new('PlainOld'); me.from_pydata(v, [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
        o = bpy.data.objects.new('PlainOld', me); SCN.collection.objects.link(o)
        m = bpy.data.materials.new('PlainOld'); n = m.node_tree.nodes['Principled BSDF']; n.inputs['Base Color'].default_value = (*col, 1); n.inputs['Roughness'].default_value = .6
        if glow: n.inputs['Emission Color'].default_value = (1, .86, .62, 1); n.inputs['Emission Strength'].default_value = glow
        me.materials.append(m)
    X, yel, grey, black = -9, (.41, .28, .031), (.13, .14, .145), (.02, .02, .02)
    block((X, 1.9, 0), (3.2, 2.4, 6), yel); block((X, 10.1, MZ), (.4, 14, .4), grey); block((X, 17.4, MZ), (4.4, .3, .3), grey)
    for e in (-1, 1): p = [(X+e*1.7+q*.3, .8+.8*math.sin(t), .65+.8*math.cos(t)) for q in (-1, 1) for t in np.linspace(0, TAU, 25)[:-1]]; me = bpy.data.meshes.new('PlainOld'); me.from_pydata([V(*q) for q in p], [], [tuple(range(24)), tuple(range(24, 48))]+[(i, (i+1) % 24, 24+(i+1) % 24, 24+i) for i in range(24)]); o = bpy.data.objects.new('PlainOld', me); SCN.collection.objects.link(o); m = bpy.data.materials.new('PlainOld'); m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (*black, 1); me.materials.append(m)
    for x in LAMPS:
        block((X+x, 18, MZ), (.9, .9, .4), grey, 20)
        for q in (X, 0): block((q+x, 17.93, MZ-.2), (.8, .8, .1), (1, .86, .62), 20, 6)


def tower_main():
    props = [body(), frame(), mast(), head()]
    if '--assembled' in ARGS: old()
    if '--shape' in ARGS: return run_kit('YardTower', props, tower_specs())
    if '--clay' in ARGS or '--assembled' in ARGS: return stage(props, {q.name: [Matrix.Identity(4)] for q in props}, TW_SHOTS, '--clay' in ARGS)
    return run_kit('YardTower', props, tower_specs(), resolutions={k: (1024, 512) if '--draft' in ARGS else (4096, 2048) for k in ('TowerBody', 'TowerFrame', 'TowerMast')})


if not os.environ.get('BW_NOMAIN'):
    tower_main()
