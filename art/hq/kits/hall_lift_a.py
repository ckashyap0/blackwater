# kit-requires: yard_car.py
# kit-requires: yard_truck.py
"""R65 lift room, batch 1: crane, high-bay lamp, workbench, notice board, drum rack. GREY STAGE, no paint yet.

Studs, car axes: X right, Y up, the side a player looks at is -Z. 28 cm a stud.
Floor props: origin on the floor. Notice board: origin in the middle of its back. Lamp: origin in the middle of its rim.
Crane: origin in the middle of the bridge, girders along X, 61.5 long like the old SH_CraneBridge.
"""
HST, W, D, B, R = 'HallSteel', 'HallWood', 'HallDark', 'HallBolt', 'HallPaper'
# the bench has a surface of its own for every material, its names begin with the grey ones
WT, WS, WB, WH, SF, SM, SC, DV, DT, DG, DH, BB = [a+b for a, b in ((W, 'Top'), (W, 'Shelf'), (W, 'Board'), (W, 'Handle'), (HST, 'Frame'), (HST, 'Mug'), (HST, 'Tins'), (D, 'Vice'), (D, 'Box'), (D, 'Grip'), (D, 'Iron'), (B, 'Bright'))]
DRUM_R, DRUM_H = 1.045, 1.56                          # 584 x 876 mm


# p.strip(surf, path, profile, ref): the profile's FIRST number runs across path and ref, the SECOND along ref
def up(p, s, prof, at=(0, 0, 0), seg=24): return p.lathe(s, [(r*STUD, y*STUD) for r, y in prof], V(*at), seg=seg)
def hexnut(p, c, r=.06, s=B): p.disc_z(s, c, [(r, -.01), (r, r*.7), (r*.8, r*.9), (0, r*.9)], -1, 6)


def saw_shape():
    """Outline of the hand saw on the tool board in studs (X, Y): teeth and back of the blade, handle, hole of the handle."""
    def at(u, v): return .52+u*.9817+v*.1906, 4.97-u*.1906+v*.9817                                             # u along the blade from the toe, v up
    n, pitch = 20, .086; low = [at(i*pitch, -.2) for i in range(n+1)]; tip = [at((i+.3)*pitch, -.25) for i in range(n)]
    grip = [at(*q) for q in ((1.56, -.1), (1.7, -.2), (1.78, -.35), (1.97, -.4), (2.1, -.31), (2.05, -.13), (2.05, .07), (2.13, .24), (2.0, .34), (1.82, .29), (1.7, .18), (1.55, .1))]
    hole = [at(1.88+.085*math.cos(a)-.03*math.sin(a), -.03+.19*math.sin(a)) for a in [math.tau*i/10 for i in range(10)]]
    return low, tip, [at(0, .03), at(n*pitch, .19)], grip, hole


def saw(p):
    """Blade: one thin sheet, its back lies on the board. Handle: bow with a hole for the hand, edges broken."""
    low, tip, back, grip, hole = saw_shape(); b = p.bm(); put = lambda o, z: [b.verts.new(V(x, y, z)) for x, y in o]
    def add(surf, faces):
        for f in faces: f.normal_update()
        for f in faces:
            if f.normal.y > .1: f.normal_flip()                                                                # everything looks into the room
        p._finish_faces(faces, surf, smooth=False)
    L, T, K = put(low, .958), put(tip, .958), put(back, .958); f = [b.faces.new((L[i], T[i], L[i+1])) for i in range(len(T))]
    m = len(L)*2//5; f += [b.faces.new((L[i], L[i+1], K[0] if i < m else K[1])) for i in range(len(T))]+[b.faces.new((L[m], K[1], K[0]))]; add(BB, f)
    def inward(o, d): c = [sum(q[k] for q in o)/len(o) for k in (0, 1)]; return [(x+(c[0]-x)*d/math.hypot(c[0]-x, c[1]-y), y+(c[1]-y)*d/math.hypot(c[0]-x, c[1]-y)) for x, y in o]
    G = [put(inward(grip, .022), .905), put(grip, .927), put(grip, 1.0)]; H = [put(inward(hole, -.02), .905), put(hole, .925), put(hole, 1.0)]; sides = []
    for R, hub in ((G, grip), (H, hole)):
        n = len(hub)
        for A, C in zip(R, R[1:]): sides += [b.faces.new((A[i], A[(i+1) % n], C[(i+1) % n], C[i])) for i in range(n)]
    for f in sides: f.normal_update()
    for part, hub, sign in ((sides[:24], grip, 1), (sides[24:], hole, -1)):
        c = V(sum(q[0] for q in hub)/len(hub), sum(q[1] for q in hub)/len(hub), .95)
        for f in part:
            if f.normal.dot(f.calc_center_median()-c)*sign < 0: f.normal_flip()
    p._finish_faces(sides, WH, smooth=False)
    edge = [b.edges.get((R[i], R[(i+1) % len(R)])) for R in (G[0], H[0]) for i in range(len(R))]; add(WH, [g for g in bmesh.ops.triangle_fill(b, use_beauty=True, edges=edge)['geom'] if isinstance(g, bmesh.types.BMFace)])
    (x, y), (u, v) = hole[2], ((low[4][0]+low[5][0])/2, low[4][1]-.035)                                         # hangs on one hook, the toe lies on another
    for hx, hy in ((x, y-.02), (u, v)): p.rod(DH, [(hx, hy, 1.03), (hx, hy, .9), (hx, hy+.05, .88)], .016, 4)


def unseen(p):
    """Takes away what no player can see: backs to the wall, undersides below knee height, bottoms of what stands somewhere."""
    b = p.bm(); b.normal_update(); gone = []
    for f in b.faces:
        c, n = f.calc_center_median()/STUD, f.normal; low = n.z < -.95
        if n.y > .95 and c.y > .95 or n.y > .95 and abs(c.y-.8) < .003 and 1.5 < c.z < 2.7: gone.append(f)      # against the wall, back of the drawers
        elif low and any(abs(c.z-h) < .003 for h in (.0, .55, .71, .79, 1.5, 3.09, 3.1)): gone.append(f)         # floor, lower rails, shelf, tins, drawers, vice foot, mug and box
        elif n.z > .95 and abs(c.z-3.28) < .003 and math.hypot(c.x-2, c.y+.66) < .21: gone.append(f)             # top of the vice foot, inside the body
    bmesh.ops.delete(b, geom=gone, context='FACES'); return len(gone)


def bench():
    p = Car('HallBench', 'floor', texture_set='HallBench', density_class='machine')
    for i in range(4): p.bx(WT, (-3, 2.9, -1.1+.55*i), (3, 3.1, -.565+.55*i), .025, 1)                          # four planks
    for x in (-2.8, 2.8):
        for z in (-.92, .92): p.bx(SF, (x-.1, 0, z-.1), (x+.1, 2.9, z+.1), .025, 1); p.bx(SF, (x-.2, 0, z-.2), (x+.2, .06, z+.2), .015 if z < 0 else 0, 1)
        p.bx(SF, (x-.08, .55, -.9), (x+.08, .72, .9), .02, 1); p.bx(SF, (x-.08, 2.68, -.9), (x+.08, 2.88, .9), .02, 1)
    for z in (-.92, .92): p.bx(SF, (-2.75, 2.66, z-.07), (2.75, 2.89, z+.07), .02, 1); p.bx(SF, (-2.75, .55, z-.06), (2.75, .7, z+.06), .02, 1)
    for i in range(5): p.bx(WS, (-2.7, .71, -.88+.36*i), (2.7, .79, -.57+.36*i), .015, 1)                       # lower shelf
    p.bx(SF, (1.05, 1.5, -.98), (2.65, 2.66, .8), .03, 1)                                                         # drawers
    for y in (1.56, 2.12):
        p.bx(SF, (1.12, y, -1.04), (2.58, y+.5, -.96), .025, 1); p.rod(DH, [(1.6, y+.32, -1.03), (1.6, y+.32, -1.13), (2.1, y+.32, -1.13), (2.1, y+.32, -1.03)], .025, 6)
    # vice, bolted to the front left corner. Shape after the Samsonia No 37 of 1929 (Science Museum co46002)
    x = -2.0; up(p, DV, [(0, 3.09), (.36, 3.09), (.36, 3.13), (.34, 3.155), (.25, 3.2), (.21, 3.28), (0, 3.28)], at=(x, 0, -.66), seg=21)      # turning foot
    p.bx(DV, (x-.23, 3.2, -.96), (x+.23, 3.62, -.36), .11, 3); p.bx(DV, (x-.33, 3.5, -.98), (x+.33, 3.74, -.78), .05)                # round fixed body, back jaw
    p.bx(BB, (x-.12, 3.36, -1.4), (x+.12, 3.52, -.02), .015, 1)                                                                # slide, comes out at the back
    p.bx(DV, (x-.22, 3.14, -1.46), (x+.22, 3.6, -1.2), .09, 3); p.bx(DV, (x-.33, 3.5, -1.42), (x+.33, 3.74, -1.24), .05)             # front jaw
    for z0, z1 in ((-1.02, -.96), (-1.26, -1.2)): p.bx(BB, (x-.34, 3.62, z0), (x+.34, 3.79, z1), .008, 1)                       # jaw plates
    p.disc_z(BB, (x, 3.32, -1.44), [(0, -.02), (.09, -.02), (.09, .05), (.06, .1), (.1, .17), (.1, .27), (.05, .32), (0, .32)], -1, 12)
    p.rod(BB, [(x-.46, 3.18, -1.66), (x+.36, 3.49, -1.66)], .026, 6)                                                           # bar through the boss
    for a, y in ((-.47, 3.176), (.37, 3.494)): up(p, BB, [(0, -.06), (.05, -.025), (.05, .025), (0, .06)], at=(x+a, y, -1.66), seg=8)
    # tool board
    p.bx(WB, (-2.77, 3.35, 1.02), (2.77, 5.6, 1.08), .012, 1)
    for a, b in (((-2.85, 3.27, .97), (2.85, 3.37, 1.12)), ((-2.85, 5.55, .97), (2.85, 5.65, 1.12)), ((-2.85, 3.35, .97), (-2.75, 5.57, 1.12)), ((2.75, 3.35, .97), (2.85, 5.57, 1.12))): p.bx(WB, a, b, .015, 1)
    for i, (tx, L) in enumerate(((-2.4, 1.2), (-2.05, 1.05), (-1.72, .92), (-1.42, .8), (-1.15, .68))):            # spanners
        p.bx(BB, (tx-.05, 5.2-L, .95), (tx+.05, 5.2, .99), .012, 1)
        for y in (5.2-L, 5.2): p.disc_z(BB, (tx, y, .99), [(.055, .01), (.12, .01), (.12, .038), (.055, .038), (.055, .01)], -1, 12)
        p.rod(DH, [(tx, 5.2, 1.03), (tx, 5.2, .9), (tx, 5.25, .88)], .016, 4)
    for tx in (-.65, .0):                                                                                  # hammers
        p.rod(WH, [(tx, 3.75, .93), (tx, 4.3, .93), (tx, 5.02, .93)], .05, 8); p.bx(DH, (tx-.27, 4.98, .85), (tx+.2, 5.18, 1.01), .03, 1)
        for e in (-.09, .09): p.rod(DH, [(tx+e, 4.94, 1.03), (tx+e, 4.94, .82), (tx+e, 4.99, .8)], .016, 4)
    saw(p)
    for i in range(6): tx = .75+.28*i; p.rod(BB, [(tx, 3.62, .93), (tx, 4.02, .93)], .02, 5); up(p, DG, [(0, 4.0), (.05, 4.0), (.05, 4.27), (.028, 4.3), (0, 4.3)], at=(tx, 0, .93), seg=8)
    p.bx(WH, (.6, 3.98, .86), (2.35, 4.04, 1.02), .012, 1)
    # on the bench and under it
    p.bx(DT, (.35, 3.1, .15), (2.05, 3.5, .8), .03, 1); p.bx(DT, (.32, 3.5, .12), (2.08, 3.58, .83), .025, 1); p.rod(BB, [(.9, 3.57, .47), (.9, 3.74, .47), (1.5, 3.74, .47), (1.5, 3.57, .47)], .03, 8)
    up(p, SM, [(0, 3.1), (.15, 3.1), (.16, 3.12), (.16, 3.42), (.135, 3.42), (.135, 3.14), (0, 3.14)], at=(-.75, 0, .35), seg=21); p.rod(SM, [(-.59, 3.36, .35), (-.5, 3.34, .35), (-.5, 3.2, .35), (-.6, 3.17, .35)], .02, 5)
    p.bx(WH, (-.75, 3.1, -.75), (-.05, 3.128, .15), 0); p.bx(R, (-.71, 3.128, -.7), (-.1, 3.138, .02), 0)
    for tx, r, h in ((-2.2, .3, .55), (-1.5, .3, .55), (-.7, .36, .75)): up(p, SC, [(0, .79), (r+.012, .79), (r, .82), (r, .76+h), (r+.012, .785+h), (r-.012, .795+h), (r-.024, .76+h), (0, .75+h)], at=(tx, 0, .1), seg=21)
    for e in (-1, 1):
        for y in (3.5, 5.4): hexnut(p, (e*2.64, y, 1.02), .045, BB)
    print('UNSEEN', unseen(p), 'faces', flush=True)
    return p


def board():
    """Framed board after the Rolls-Royce factory board of 1942 and the one in Yardley Wood bus garage. No two sheets hang alike:
    a wide roster, a card, curls from below and from the side, one askew from a corner pin, a torn-off corner and a pin without a sheet."""
    p = Car('HallNoticeBoard', 'wall', texture_set='HallBoards', density_class='machine')
    p.bx(W, (-1.74, -1.04, -.05), (1.74, 1.04, -.022), 0)
    for a, b in (((-1.8, -1.1, -.14), (1.8, -.98, 0)), ((-1.8, .98, -.14), (1.8, 1.1, 0)), ((-1.8, -1.0, -.14), (-1.68, 1.0, 0)), ((1.68, -1.0, -.14), (1.8, 1.0, 0))): p.bx(W, a, b, .02, 1)
    pin = lambda x, y, z: p.disc_z(B, (x, y, z), [(.034, -.004), (.03, .05), (0, .062)], -1, 6)
    # x, y of the pin, width, height, turn in degrees, pin off the middle, layer, how far the loose edge stands off, which edge
    for x, y, w, h, t, o, k, c, edge in ((-.98, .84, 1.06, .7, -1.5, 0, 0, .07, 'low'), (-.1, .87, .5, .72, 4.5, 0, 0, .2, 'low'), (.66, .66, .56, .84, -5, 0, 1, .3, 'low'),
                                         (1.24, .88, .6, .46, 1.2, .08, 0, 0, ''), (1.42, .2, .3, .21, -9, 0, 0, 0, ''), (-1.34, .0, .5, .74, 6, .04, 0, .16, 'right'),
                                         (-.7, .06, .6, .88, -3, -.05, 1, .24, 'low'), (.1, -.16, .46, .6, 18, -.17, 0, .08, 'low'), (.98, -.2, .78, .54, 2.5, .1, 0, .2, 'left'),
                                         (-.14, -.8, .15, .11, 32, 0, 0, 0, '')):
        a = math.radians(t); z = -.054-.014*k; r = (math.cos(a), -math.sin(a)); d = (-math.sin(a), -math.cos(a))
        cx, cy = x-o*r[0], y-o*r[1]                                                                         # middle of the sheet's top line
        pt = lambda u, v, q: (cx+r[0]*u+d[0]*v, cy+r[1]*u+d[1]*v, z-q)
        top, low = -min(.06, h*.3), h-min(.06, h*.3)
        if edge in ('left', 'right'):                                                                       # one side lifts off
            e = 1 if edge == 'right' else -1; m = (top+low)/2
            path = [pt(-e*w/2, m, 0)]+[pt(e*w*(.02+.45*q), m, c*q*q) for q in (0, .2, .4, .6, .8, 1)]; half = h/2
        else: path = [pt(0, top, 0)]+[pt(0, low*(.4+.57*q), c*q*q) for q in ((0, .2, .4, .6, .8, 1) if c > .1 else (0, .5, 1))] if c else [pt(0, top, 0), pt(0, low, 0)]; half = w/2
        p.strip(R, path, [(-half, -.003), (half, -.003), (half, .003), (-half, .003)], (0, 0, 1), caps=True)
        pin(x, y, z)
    pin(.5, -.82, -.05); pin(-1.42, .87, -.056)                                                              # one without a sheet, second pin of the roster
    for x in (-1.6, 1.6): p.disc_z(B, (x, 1.04, -.135), [(0, -.01), (.04, -.01), (.035, .015), (0, .02)], -1, 8)
    return p


def drum(p, x, y, tap):
    H, r = DRUM_H, DRUM_R; k = r-.028
    half = [(k, .45), (r, .5), (r, .53), (k, .58), (k, 1.45), (r, 1.5), (r, H-.0145), (r-.0145, H), (r-.0355, H), (r-.05, H-.0145), (r-.055, H-.09), (0, H-.09)]
    p.disc_z(HST, (x, y, 0), [(0, .02-H)]+[(a, -h) for a, h in reversed(half[:-2])]+half, -1, 28)     # flat back head: it faces the wall
    p.disc_z(B, (x, y-.68, -H+.09), [(.13, -.01), (.13, .042), (.105, .065), (0, .065)], -1, 12); p.disc_z(B, (x+.1, y+.72, -H+.09), [(.07, -.01), (.07, .018), (0, .03)], -1, 12)
    if tap:                                                                                                 # brass tap in the large hole
        q, z = y-.68, -H+.03; p.disc_z(B, (x, q, z), [(.06, 0), (.06, .18), (.1, .205), (.1, .34), (.05, .38), (.05, .505), (.035, .52), (0, .52)], -1, 12)
        p.rod(B, [(x, q, z-.46), (x, q-.05, z-.53), (x, q-.2, z-.54)], .05, 8); p.rod(B, [(x, q+.06, z-.28), (x, q+.2, z-.28)], .028, 6); p.rod(B, [(x-.13, q+.2, z-.28), (x+.13, q+.2, z-.28)], .028, 6)


def saddle(p, x, y, z):
    """Timber block, .24 thick, cut to the drum's round, every edge broken. The two end faces are .02 smaller all round."""
    side = [(.93, 0), (.95, .02), (.95, .6), (.93, .615), (.9, .585), (.65, .25), (.35, .095)]; ring = side+[(0, .033)]+[(-a, b) for a, b in reversed(side)]
    face = [(a-math.copysign(.02, a) if a else 0, max(.02, b-.02) if b < .03 else b-.02 if b > .2 else b-.016) for a, b in ring]
    b = p.bm(); rows = [[b.verts.new(V(x+a, y+h, z+dz)) for a, h in o] for dz, o in ((-.12, face), (-.1, ring), (.1, ring), (.12, face))]; n = len(ring)
    f = [b.faces.new([rows[i][k], rows[i][(k+1) % n], rows[i+1][(k+1) % n], rows[i+1][k]]) for i in range(3) for k in range(n)]+[b.faces.new(rows[0]), b.faces.new(rows[3])]
    bmesh.ops.recalc_face_normals(b, faces=f); p._finish_faces(f, W, smooth=False)


def rack():
    p = Car('HallDrumRack', 'floor', texture_set='HallDrums', density_class='machine')
    lo, hi = 1.55, 3.9
    for x in (-2.42, 2.42):
        for z in (-1.0, 1.0): p.bx(D, (x-.09, 0, z-.09), (x+.09, 4.96, z+.09), .022, 1); p.bx(D, (x-.22, 0, z-.22), (x+.22, .06, z+.22), .015, 1)
        for y in (.2, 2.6, 4.72): p.bx(D, (x-.07, y, -.95), (x+.07, y+.16, .95), .02, 1)
        p.strip(D, [(x, .4, -.9), (x, 2.6, .9)], [(-.07, -.014), (.07, -.014), (.07, .014), (-.07, .014)], (1, 0, 0), caps=True)
    for c, xs in ((lo, (-1.2, 1.2)), (hi, (0,))):
        t = c-DRUM_R
        for z in (-.85, .85):
            p.bx(D, (-2.38, t-.18, z-.09), (2.38, t, z+.09), .02, 1)
            for x in xs:                                                                                    # timber saddle, cut to the drum's body
                saddle(p, x, t-.005, z)
        for x in xs: drum(p, x, c, c == lo)
    p.bx(HST, (-1.99, .0, -2.54), (1.99, .05, -1.51), 0)                                                      # drip tray
    for a, b in (((-2.0, 0, -2.55), (2.0, .2, -2.5)), ((-2.0, 0, -1.55), (2.0, .2, -1.5)), ((-2.0, 0, -2.52), (-1.95, .2, -1.53)), ((1.95, 0, -2.52), (2.0, .2, -1.53))): p.bx(HST, a, b, .012, 1)
    return p


def lamp():
    """Enamel bell shade with a tapering neck and a ribbed cast cap, after a Thorlux works lamp of the 1940s (40 cm wide, ours is 45).
    Rim at y 117.5, 15 studs over the floor, seven in the room: stays small. Nothing below the rim, the light sits .05 under it."""
    p = Car('HallHighBay', 'ceiling', texture_set='HallHigh', density_class='large')
    up(p, HST, [(0, .95), (.3, .8), (.65, .4), (.79, .015), (.805, 0), (.82, .015), (.785, .18), (.7, .38), (.55, .6), (.37, .8), (.265, .97), (.215, 1.345)], seg=28)
    up(p, B, [(0, 1.335), (.25, 1.335), (.25, 1.362), (.21, 1.39), (.24, 1.42), (.235, 1.48), (.205, 1.53), (.12, 1.57), (0, 1.58)], seg=21)             # ribbed cap
    p.rod(D, [(0, 1.54, 0), (0, 2.38, 0)], .045, 7); up(p, D, [(0, 2.345), (.14, 2.355), (.18, 2.393), (.18, 2.42), (0, 2.42)], seg=21)
    up(p, R, [(0, .04), (.1, .055), (.19, .16), (.2, .27), (.12, .5), (.085, .7), (.085, .93)], seg=21)                            # bulb, its tip .09 over the light
    return p


def crane():
    p = Car('HallCrane', 'ceiling', texture_set='HallHigh', density_class='large'); L = 30.2
    for z in (-1.1, 1.1):                                                                                  # two plate girders
        p.bx(HST, (-L, -.8, z-.05), (L, .78, z+.05), .012, 1); p.bx(HST, (-L, -.9, z-.27), (L, -.79, z+.27), .03, 1); p.bx(HST, (-L, .77, z-.27), (L, .88, z+.27), .03, 1); p.bx(D, (-L+.4, .87, z-.06), (L-.4, 1.0, z+.06), .02, 1)
        for i in range(15): x = -28+4*i; [p.bx(HST, (x-.014, -.6, min(z+e*.05, z+e*.22)), (x+.014, .78, max(z+e*.05, z+e*.22)), 0) for e in (-1, 1)]   # stop short of the lower flange, as on real cranes
        for x in (-10, 10):                                                                                # bolted joints: a plate under the flange, one on the outer web
            o = 1 if z > 0 else -1; p.bx(HST, (x-.8, -.95, z-.25), (x+.8, -.89, z+.25), .012, 1); p.bx(HST, (x-.55, -.7, min(z+o*.045, z+o*.1)), (x+.55, .68, max(z+o*.045, z+o*.1)), .012, 1)
            for i in range(4):
                for q in (-.15, .15): up(p, B, [(0, -.028), (.05, -.028), (.055, 0)], at=(x-.6+.4*i, -.945, z+q), seg=6)
            for bx in (-.38, .38):
                for by in (-.52, -.18, .16, .5): p.disc_z(B, (x+bx, by, z+o*.098), [(.055, 0), (.05, .028), (0, .028)], o, 6)
    for s in (-1, 1):                                                                                      # end carriages
        x = s*30.3; p.bx(HST, (x-.38, -.85, -1.95), (x+.38, .15, 1.95), .05)
        for z in (-1.45, 1.45):
            p.disc_x(D, (x-.16, -.72, z), [(0, 0), (.46, 0), (.5, .021), (.5, .049), (.42, .075), (.42, .255), (.5, .281), (.5, .309), (.46, .33), (0, .33)], 1, 21)
            for e in (-1, 1): p.disc_x(B, (x+e*.37, -.6, z), [(.17, 0), (.17, .06), (.13, .09), (0, .09)], e, 21)
        for z in (-1.95, 1.95): p.bx(W, (x-.14, -.45, min(z, z*1.13)), (x+.14, -.15, max(z, z*1.13)), .04, 1)                    # buffers
    X = 6.0                                                                                                # crab
    for z in (-1.1, 1.1):
        p.bx(D, (X-1.5, 1.2, z-.12), (X+1.5, 1.45, z+.12), .025, 1)
        for e in (-1, 1): p.disc_z(D, (X+e*1.1, 1.24, z+.1), [(0, 0), (.25, 0), (.3, .016), (.3, .044), (.24, .065), (.24, .165), (.225, .18), (0, .18)], -1, 21)
    for x in (X-1.4, X+1.4): p.bx(D, (x-.1, 1.2, -1.1), (x+.1, 1.44, 1.1), .025, 1)
    g = [(0, -.92), (.4, -.92), (.42, -.9), (.42, -.875)]+[e for i in range(6) for e in ((.34, -.8+.28*i), (.3, -.66+.28*i))]+[(.42, .875), (.42, .9), (.4, .92), (0, .92)]
    p.disc_z(HST, (X-.3, 1.75, 0), g, -1, 21); p.bx(D, (X-.62, 1.4, -1.2), (X+.05, 2.0, -.96), .04, 1); p.bx(D, (X-.62, 1.4, .96), (X+.05, 2.0, 1.2), .04, 1)
    p.disc_z(D, (X+.85, 1.8, -.1), [(0, -.6), (.32, -.6), (.36, -.56), (.36, .52), (.32, .56), (.12, .58), (.12, .78), (.1, .8), (0, .8)], -1, 21); p.bx(D, (X+.6, 1.4, -.5), (X+1.1, 1.55, .5), .025, 1)
    p.bx(HST, (X-.05, 1.42, -1.3), (X+1.15, 2.2, -.9), .055)                                                      # gear case
    for x, z in ((X-.6, -.25), (X-.6, .25), (X, -.25), (X, .25)): p.rod(D, [(x, 1.6, z), (x, -1.62, z)], .028, 6)
    p.bx(HST, (X-.72, -2.2, -.32), (X+.12, -1.55, .32), .055)                                                     # hook block
    for z in (-.25, .25): p.disc_z(D, (X-.3, -1.62, z+.05), [(0, 0), (.36, 0), (.36, .027), (.3, .05), (.36, .073), (.36, .1), (0, .1)], -1, 21)
    p.rod(D, [(X-.3, -2.15, 0), (X-.3, -2.5, 0), (X-.08, -2.68, 0), (X-.03, -2.92, 0), (X-.18, -3.14, 0), (X-.42, -3.14, 0), (X-.57, -2.95, 0), (X-.56, -2.8, 0)], .085, 11)
    # the load is painted in white on the girder web between the stiffeners at x 4 and 8, like at Claymills: no plate
    return p


PLACE = {'HallBench': [(0, 0, 0)], 'HallDrumRack': [(7.6, 0, -.4)], 'HallNoticeBoard': [(-6.4, 4.6, 1.1)], 'HallHighBay': [(-13, 5.4, 0)], 'HallCrane': [(0, 40, 0)]}
SHOTS = [('bench', (-4.4, 6.0, -9.2), (.1, 2.75, 0), 46), ('rack', (3.0, 5.4, -11.2), (7.6, 2.3, -.9), 40), ('saddle', (3.6, 2.2, -5.6), (7.6, 3.1, -.6), 38),
         ('board', (-7.6, 5.0, -3.2), (-6.4, 4.6, 1.1), 46), ('lamp', (-14.6, 2.6, -2.6), (-13, 6.1, 0), 30), ('crab', (10, 44, -10.5), (6, 40, 0), 44),
         ('joint', (-15.5, 34.6, -6.5), (-9.4, 39.6, -.6), 34), ('crane', (-9, 21, -27), (7, 40, 0), 50)]
TONE = {HST: (.42, .43, .42), W: (.34, .27, .19), D: (.13, .135, .14), B: (.3, .3, .29), R: (.62, .6, .53)}                         # grey pictures only


def grey_export():
    """One plain mesh per prop and surface, in studs, for the grey test in Studio (tools/studio/r65/grey_hall.py).
    Middle and size are written in car axes, so the placing script needs nothing from the import but its scale."""
    import json
    import numpy as np
    info, new = {}, []
    for name in PLACE:
        src = bpy.data.objects[name]; me = src.data
        co = np.array([tuple(src.matrix_world @ v.co) for v in me.vertices]) / STUD
        for i, m in enumerate(me.materials):
            faces = [p for p in me.polygons if p.material_index == i]
            if not faces: continue
            used = sorted({v for p in faces for v in p.vertices}); at = {v: k for k, v in enumerate(used)}
            out = bpy.data.meshes.new(f'{name}__{i}'); out.from_pydata([tuple(co[v]) for v in used], [], [[at[v] for v in p.vertices] for p in faces])
            out.polygons.foreach_set('use_smooth', [p.use_smooth for p in faces]); out.set_sharp_from_angle(angle=math.radians(35)); out.update()
            o = bpy.data.objects.new(f'{name}__{i}', out); SCN.collection.objects.link(o); new.append(o)
            lo, hi = co[used].min(0), co[used].max(0); mid, size = (lo+hi)/2, hi-lo
            info[o.name] = dict(prop=name, surf=next((k for k in TONE if k in m.name), m.name), mid=[-mid[0], mid[2], mid[1]], size=[size[0], size[2], size[1]], tris=sum(len(p.vertices)-2 for p in faces))
    bpy.ops.object.select_all(action='DESELECT')
    for o in new: o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, 'hall_grey.fbx'), use_selection=True, object_types={'MESH'}, apply_unit_scale=True, axis_forward='-Z', axis_up='Y', mesh_smooth_type='OFF', bake_anim=False)
    json.dump(info, open(os.path.join(OUT, 'hall_grey.json'), 'w'), indent=1)
    print('GREY EXPORT', len(info), 'meshes', sum(v['tris'] for v in info.values()), 'triangles', flush=True)


def hall_main():
    global finish_prop
    plain = finish_prop
    def tinted(*a, **k):
        for n in SURFMAT:
            c = next(q for k, q in TONE.items() if n.startswith(k)); SURFMAT[n].mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (*c, 1)
        return plain(*a, **k)
    finish_prop = tinted
    props = [bench(), board(), rack(), lamp(), crane()]
    for q in props: print('TRIS', q.name, sum(sum(len(f.verts)-2 for f in b.faces) for b in q.parts.values()), flush=True)
    stage(props, {k: [Matrix.Translation(V(*c)) for c in v] for k, v in PLACE.items()}, SHOTS[2:3] if os.environ.get('BW_SHAPES') else SHOTS, True)   # BW_SHAPES: one picture only, the shapes are checked by numbers
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'grey.blend'))                                                          # for inside_out.py
    grey_export()


if not os.environ.get('BW_NOMAIN'):
    hall_main()
