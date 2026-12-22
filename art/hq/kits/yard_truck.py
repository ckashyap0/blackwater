# kit-requires: yard_car.py
"""R55 service truck: a 1970s forward-control box truck in the water authority's livery.

Car frame of yard_car.py, in studs: X right, Y up from the road, Z back (front is -Z). The origin sits on the
road under the middle of the old ServiceTruck, so the three collision boxes there still fit.
Cab, box, running gear and wheels are four texture sets. Tyres and hubs are shared meshes.
"""
TF, TR, TY, TWELL = -5.71, 4.79, 1.35, 1.66          # axles, axle height, front arch radius
WY0, WY1 = 5.12, 6.96                                  # window band
BX, BZ0, BZ1, BY0, BY1 = 3.2, -3.5, 8.92, 2.85, 9.5    # box body
FLEET = 'BW 27'
PLATE = 'HTR 602'                                       # plate_art reads this. The crew car is BWK 417

THALF = curve([(1.7, 2.98), (2.3, 3.06), (3.4, 3.11), (4.75, 3.13), (5.0, 3.1), (7.15, 2.9)])
TFRONT = curve([(1.7, -8.6), (2.3, -8.72), (3.4, -8.76), (4.75, -8.74), (5.0, -8.7), (7.15, -8.3)])
BACK = -3.98


def front_z(x, y):
    """Front face of the cab: slightly bowed across its width."""
    return TFRONT(y) + .13 * (x / THALF(y)) ** 2


def cab_ring(y, inset=0.0, rise=0.0):
    w, f, b = THALF(min(y, 7.15)) - inset, inset, BACK - inset
    rf, rb = max(.58 - inset * .6, .12), max(.2 - inset * .4, .05); half = []
    n = 6
    for k in range(n):                                  # front, centre to the start of the corner
        x = (w - rf) * k / (n - 1); half.append((x, front_z(x, min(y, 7.15)) + f))
    z0 = half[-1][1] + rf
    for k in range(1, 9):
        a = math.pi / 2 * k / 8; half.append((w - rf + rf * math.sin(a), z0 - rf * math.cos(a)))
    for z in (-6.9, -5.7, -4.7): half.append((w, z))
    for k in range(0, 5):
        a = math.pi / 2 * k / 4; half.append((w - rb + rb * math.cos(a), b - rb + rb * math.sin(a)))
    half.append((0, b))
    pts = half + [(-x, z) for x, z in reversed(half[1:-1])]
    return [(x, y + rise, z) for x, z in pts]


def cab_solid(inset=0.0, floor=1.7):
    """Cab shell as one closed solid. inset > 0 gives the space inside it."""
    ys = [floor, 1.82, 2.3, 2.9, 3.4, 4.0, 4.62, 4.7, 4.78, 5.0, 5.4, 6.0, 6.6, 7.15] if not inset else [floor, 4.0, 5.0, 6.0, 7.05]
    rings = [cab_ring(y, inset + (.05 if y == ys[0] and not inset else 0)) for y in ys]
    if not inset:                                       # pressed swage at the waist, then the roof turning over
        for k in range(1, 7):
            a = math.pi / 2 * k / 6; rings.append(cab_ring(7.15, .46 * (1 - math.cos(a)), .34 * math.sin(a)))
        for d, r in ((.9, .4), (1.6, .45), (2.2, .47)): rings.append(cab_ring(7.15, d, r))
    bm = bmesh.new(); V_ = [[bm.verts.new(V(*q)) for q in r] for r in rings]; n = len(V_[0])
    for A, B in zip(V_, V_[1:]):
        for j in range(n): bm.faces.new((A[j], A[(j+1) % n], B[(j+1) % n], B[j]))
    bm.faces.new(V_[0]); bm.faces.new(list(reversed(V_[-1])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new('cab'); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new('cab', me); SCN.collection.objects.link(o); return o


def prism(poly, axis, a, b):
    """A cutter: an outline pulled along Z (points are x, y) or X (points are z, y)."""
    def f(bm):
        at = (lambda p, t: V(p[0], p[1], t)) if axis == 'Z' else (lambda p, t: V(t, p[1], p[0]))
        A = [bm.verts.new(at(p, a)) for p in poly]; B = [bm.verts.new(at(p, b)) for p in poly]; n = len(poly)
        bm.faces.new(A); bm.faces.new(list(reversed(B)))
        for i in range(n): bm.faces.new((A[i], B[i], B[(i+1) % n], A[(i+1) % n]))
    return cutter(f)


SCREEN = round_poly([(-2.36, WY0), (2.36, WY0), (2.2, WY1), (-2.2, WY1)], .2, 4)
QUARTER = round_poly([(-7.9, WY0), (-7.56, WY1), (-7.2, WY1), (-7.2, WY0)], .1, 3)
DOORWIN = round_poly([(-7.08, WY0), (-7.08, WY1), (-5.02, WY1), (-5.02, WY0)], .16, 4)
REARWIN = [round_poly([(s*.5, 5.3), (s*2.1, 5.3), (s*2.1, 6.8), (s*.5, 6.8)], .16, 4) for s in (-1, 1)]
GRILLE = round_poly([(-1.62, 2.62), (1.62, 2.62), (1.62, 3.52), (-1.62, 3.52)], .1, 3)


def dense(poly, step=.4):
    """Points along the long edges too, so a trim follows the bowed front instead of cutting through it."""
    out = []
    for a, b in zip(poly, poly[1:] + poly[:1]):
        n = max(1, int(math.dist(a, b) / step)); out += [tuple(Vector(a).lerp(Vector(b), k/n)) for k in range(n)]
    return out


def wheel_cut(sx, z, r, x0, x1):
    def f(bm):
        q = bmesh.ops.create_cone(bm, cap_ends=True, segments=40, radius1=r*STUD, radius2=r*STUD, depth=(x1-x0)*STUD)
        bmesh.ops.transform(bm, matrix=Matrix.Translation(V(sx*(x0+x1)/2, TY, z)) @ AXM['X'], verts=q['verts'])
    return cutter(f)


def t_cab():
    p = Car('Truck_Cab', 'floor', texture_set='TruckCab', density_class='machine'); c = 'TruckPaint'
    o = subtract(cab_solid(), [cab_solid(.13, 3.2)] + [prism(SCREEN, 'Z', -9.5, -7.2), prism(GRILLE, 'Z', -9.5, -8.52)]
                 + [prism(q, 'X', s*2.4, s*3.6) for s in (-1, 1) for q in (QUARTER, DOORWIN)]
                 + [prism(q, 'Z', -4.6, -3.5) for q in REARWIN] + [wheel_cut(s, TF, TWELL, 1.95, 3.6) for s in (-1, 1)])
    p.take(o, c)
    for s in (-1, 1):
        a0 = math.asin((1.76-TY)/TWELL); arc = []                    # rolled arch lip
        for k in range(23):
            a = a0 + (math.pi-2*a0)*k/22; y, z = TY+TWELL*math.sin(a), TF+TWELL*math.cos(a)
            arc.append((s*(THALF(y)+.01), y, z))
        p.strip(c, arc, [(-.05, -.08), (.05, -.08), (.07, -.02), (.07, .04), (-.05, .05)], (1, 0, 0), caps=True)
        p.strip(c, [(s*(THALF(7.12)+.05), 7.12, z) for z in np.linspace(-7.75, -4.15, 9)], [(-.07, -.03), (.06, -.05), (.08, .04), (.04, .05), (-.07, .02)], (0, 1, 0), caps=True)  # drip rail
        p.bx(c, (s*2.2, 1.62, -8.5), (s*3.02, 1.76, -7.45), .03, 2)   # step well under the door
        for k in range(3):                                           # pressed vents behind the door
            p.bx(c, (s*3.08, 3.55+.17*k, -4.55), (s*3.17, 3.64+.17*k, -4.14), .035, 2)
    for k in range(4): p.bx(c, (-1.55, 7.53, -7.5+k*.95), (1.55, 7.64, -7.36+k*.95), .05, 2)   # roof swages
    p.bx(c, (-2.0, 4.86, -8.83), (2.0, 4.95, -8.66), .03, 2)           # cowl lip below the screen
    p.views = [(-38, 14), (90, 6), (142, 16)]; p.detail = (V(3, 4, -6.5), 1.6, 62, 8)
    return p


def t_box():
    p = Car('Truck_Box', 'floor', texture_set='TruckBox', density_class='machine'); a, d = 'TruckAlu', 'TruckAluTrim'
    for s in (-1, 1):
        for k in range(8):                                            # one sheet per bay: a sheet centred behind a post counts as hidden and bakes blurred
            z0, z1 = (BZ0+.22 + (BZ1-BZ0-.44)*q/8 for q in (k, k+1))
            for y0, y1 in ((BY0+.2, 5.08), (7.86, BY1-.18)): p.bx('TruckPanel', (s*(BX-.1), y0, z0), (s*BX, y1, z1), 0, 1)
        for k in range(9):                                            # top-hat posts, with the end ones at the castings
            z = BZ0+.22 + (BZ1-BZ0-.44)*k/8
            p.strip(d, [(s*(BX-.01), BY0+.24, z), (s*(BX-.01), BY1-.22, z)], [(-.02, -.14), (.02, -.14), (.02, -.075), (.075, -.05), (.075, .05), (.02, .075), (.02, .14), (-.02, .14)], (0, 0, 1), caps=True)
        p.strip(d, [(s*BX, BY1-.13, BZ0+.05), (s*BX, BY1-.13, BZ1-.05)], [(-.16, -.15), (.05, -.15), (.09, -.1), (.09, .06), (.03, .15), (-.16, .17)], (0, 1, 0), caps=True)
        p.strip(d, [(s*BX, BY0+.12, BZ0+.05), (s*BX, BY0+.12, BZ1-.05)], [(-.16, -.14), (.07, -.14), (.09, -.08), (.09, .1), (.05, .14), (-.16, .14)], (0, 1, 0), caps=True)
        p.bx('TruckPanel', (s*(BX-.02), 5.02, BZ0+.3), (s*(BX+.095), 7.93, BZ1-.32), .012, 1)       # raised signboard over the posts
        for z in (BZ0+.1, BZ1-.1):
            p.rod(d, [(s*(BX-.05), BY0+.1, z), (s*(BX-.05), BY1-.1, z)], .15, 12)
            for y in (BY0+.12, BY1-.12): p.bx(d, (s*(BX-.26), y-.17, z-.2), (s*(BX+.13), y+.17, z+.2), .07, 3)     # corner castings
    p.bx('TruckPanel', (-BX+.1, BY0+.1, BZ0), (BX-.1, BY1-.1, BZ0+.1), .004, 1)                                 # front bulkhead
    for x in (-1.9, -.63, .63, 1.9): p.bx(d, (x-.07, BY0+.2, BZ0-.05), (x+.07, BY1-.2, BZ0+.02), .025, 2)
    p.bx(d, (-BX, BY1-.26, BZ0-.03), (BX, BY1+.02, BZ0+.14), .05, 2)
    prof = [(BY1-.2, -BX+.05), (BY1-.02, -BX+.05)] + [(BY1-.02+.13*(1-(x/(BX-.05))**2), x) for x in np.linspace(-BX+.05, BX-.05, 11)[1:-1]] + [(BY1-.02, BX-.05), (BY1-.2, BX-.05)]
    b = p.bm(); A = [b.verts.new(V(x, y, BZ0+.08)) for y, x in prof]; B = [b.verts.new(V(x, y, BZ1-.08)) for y, x in prof]; n = len(A)
    fs = [b.faces.new((A[i], A[(i+1) % n], B[(i+1) % n], B[i])) for i in range(n)] + [b.faces.new(A), b.faces.new(list(reversed(B)))]
    bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update(); p._finish_faces(fs, a, smooth=False)
    for k in range(6):                                                # roof bows
        z = BZ0+1 + k*2.05; p.strip(d, [(x, BY1+.0+.13*(1-(x/BX)**2), z) for x in np.linspace(-BX+.12, BX-.12, 9)], [(-.05, -.02), (.05, -.02), (.05, .03), (-.05, .03)], (0, 0, 1), caps=True)
    # rear: frame, roller door in its guides, threshold
    p.bx(d, (-BX+.05, 8.62, BZ1-.16), (BX-.05, BY1-.08, BZ1+.05), .05, 2)
    for s in (-1, 1): p.bx(d, (s*2.78, BY0+.1, BZ1-.16), (s*(BX-.06), 8.7, BZ1+.04), .03, 2)
    p.bx(d, (-BX+.05, BY0-.05, BZ1-.2), (BX-.05, BY0+.2, BZ1+.06), .04, 2)
    y = BY0+.2; H = (8.62-y)/17; zy = [(BZ1-.3, y)]
    for i in range(17):
        q = y+H*i; zy += [(BZ1-.115, q+.02), (BZ1-.06, q+.07), (BZ1-.05, q+H*.5), (BZ1-.06, q+H-.05), (BZ1-.115, q+H-.005)]
    zy.append((BZ1-.3, 8.62)); p.extrude_x('TruckRoller', zy, -2.8, 2.8)
    # folded tail lift: chequer platform upright against the door
    p.bx('TruckPlatform', (-2.35, 2.98, BZ1+.08), (2.35, 4.95, BZ1+.2), .03, 2)
    for s in (-1, 1): p.bx(d, (s*2.2, 2.95, BZ1+.06), (s*2.38, 5.0, BZ1+.24), .03, 2)
    p.bx(d, (-2.38, 4.9, BZ1+.06), (2.38, 5.03, BZ1+.24), .04, 2)
    p.views = [(-38, 14), (90, 6), (142, 16)]; p.detail = (V(0, 5, 9), 2.2, 160, 8)
    return p


def t_chassis():
    p = Car('Truck_Chassis', 'floor', texture_set='TruckGear', density_class='large'); k, r = 'TruckBlack', 'TruckRubber'
    full = p.bx; p.bx = lambda *a, **kw: full(*a[:4], 1, **kw)            # one bevel step is enough under the body
    for s in (-1, 1):
        p.strip(k, [(s*1.12, 2.36, -8.4), (s*1.12, 2.36, 8.75)], [(-.12, -.3), (.1, -.3), (.1, -.24), (-.06, -.24), (-.06, .24), (.1, .24), (.1, .3), (-.12, .3)], (0, 1, 0), caps=True)
        for z in (TF, TR):                                             # leaf springs, hangers and shackles
            for i, L in enumerate((1.65, 1.25, .85)):
                p.strip(k, [(s*1.45, 1.78-.09*i+.16*(t*L/1.65)**2, z+t*L) for t in np.linspace(-1, 1, 5)], [(-.13, -.035), (.13, -.035), (.13, .035), (-.13, .035)], (0, 1, 0), caps=True)
            for q in (-1.62, 1.62): p.bx(k, (s*1.3, 1.86, z+q-.12), (s*1.58, 2.3, z+q+.12), .04, 2)
            p.bx(k, (s*1.27, 1.3, z-.2), (s*1.63, 1.7, z+.2), .04, 2)
        # front wheel housing and rear mudguard
        for x0, x1, z, R, a0, a1, th in ((1.95, 3.0, TF, TWELL-.05, math.asin((2.0-TY)/TWELL), None, 0), (1.35, 3.24, TR, 1.6, .12, None, .05)):
            a1 = math.pi - a0; b = p.bm(); arc = np.linspace(a0, a1, 15)
            ring = lambda x, q: [b.verts.new(V(s*x, TY+q*math.sin(t), z+q*math.cos(t))) for t in arc]
            A, B = ring(x0, R), ring(x1, R); inn = [b.faces.new((A[i], A[i+1], B[i+1], B[i])) for i in range(14)]; b.normal_update()
            ctr = V(s*(x0+x1)/2, TY, z)
            for f in inn:
                if f.normal.dot(ctr-f.calc_center_median()) < 0: f.normal_flip()
            extra = []
            if th:
                C, D = ring(x0, R+th), ring(x1, R+th); out = [b.faces.new((C[i], C[i+1], D[i+1], D[i])) for i in range(14)]
                extra = [b.faces.new((B[i], B[i+1], D[i+1], D[i])) for i in range(14)] + [b.faces.new((A[i], A[i+1], C[i+1], C[i])) for i in range(14)]
                b.normal_update()
                for f in out:
                    if f.normal.dot(ctr-f.calc_center_median()) > 0: f.normal_flip()
                for i, f in enumerate(extra):
                    if f.normal.dot(V(s*(1 if i < 14 else -1), 0, 0)) < 0: f.normal_flip()
                extra += out
            else:
                w = b.faces.new([b.verts.new(v.co) for v in A]); w.normal_update()
                if w.normal.dot(V(s, 0, 0)) < 0: w.normal_flip()
                extra = [w]
            p._finish_faces(inn+extra, k, smooth=True)
        p.bx(r, (s*1.45, .62, TR+1.62), (s*3.15, 2.1, TR+1.69), .015, 1)  # mud flap
        p.disc_x(k, (s*1.5, TY, TR), [(.76, -.02), (.76, .06), (.3, .1), (0, .1)], s, 20)
        # inner tyre of the rear pair: only its edges show
        p.disc_x(r, (s*1.5, TY, TR), [(.78, 0), (1.12, 0), (1.29, .07), (1.34, .14), (1.34, .66), (1.29, .73), (1.12, .8), (.78, .8)], s, 24)
        for y in (1.42, 1.98):                                         # side guard rails
            p.bx(k, (s*3.0, y-.09, -1.0 if s < 0 else 1.75), (s*3.08, y+.09, 2.85), .03, 2)
        for z in ((-.8, 2.6) if s < 0 else (1.95, 2.6)): p.bx(k, (s*2.9, 1.3, z-.06), (s*3.01, 2.9, z+.06), .02, 1)
    for z in (-3.7, -1.2, 1.4, 3.0, 6.6, 8.5): p.bx(k, (-1.1, 2.16, z-.09), (1.1, 2.56, z+.09), .02, 1)
    for z in (-3.2, -1.2, .8, 2.8, 4.8, 6.8, 8.6): p.bx(k, (-3.05, 2.66, z-.1), (3.05, 2.9, z+.1), .02, 1)    # box bearers
    p.rod(k, [(-2.7, TY, TF), (-1.7, TY-.02, TF), (-1.3, 1.16, TF), (1.3, 1.16, TF), (1.7, TY-.02, TF), (2.7, TY, TF)], .15, 10)
    p.rod(k, [(-2.6, TY, TR), (2.6, TY, TR)], .22, 12); p.disc_z(k, (.0, TY, TR-.5), [(.2, .3), (.42, .2), (.56, -.1), (.58, -.5), (.5, -.85), (.25, -1.05), (0, -1.08)], -1, 20)
    p.rod(k, [(0, 1.95, -3.6), (0, 1.5, TR-.8)], .09, 10)
    p.bx(k, (-.75, 1.5, -7.9), (.75, 2.9, -4.4), .15, 2)                 # engine and sump
    p.rod(k, [(-.8, 1.7, -4.6), (-1.7, 1.55, -3.4), (-1.7, 1.5, 6.7), (-2.2, 1.5, 7.2), (-2.75, 1.5, 7.3)], .1, 10); p.rod(k, [(-1.7, 1.5, .2), (-1.7, 1.5, 2.6)], .27, 14)
    # right: fuel tank on straps. left: battery box and a locker
    p.disc_z('TruckTank', (2.45, 1.95, -3.2), [(0, -4.55), (.4, -4.53), (.57, -4.48), (.62, -4.4), (.62, -.12), (.57, -.04), (.4, .02), (0, .05)], -1, 22)
    for z in (-2.4, .5):
        p.strip(k, [(2.45+.645*math.cos(t), 1.95+.645*math.sin(t), z) for t in np.linspace(-math.pi*.95, math.pi*.75, 20)], [(-.02, -.09), (.02, -.09), (.02, .09), (-.02, .09)], (0, 0, 1), caps=True)
        p.bx(k, (1.1, 2.3, z-.1), (2.3, 2.66, z+.1), .02, 1)
    p.disc_x('TruckTank', (2.9, 2.36, -2.8), [(.17, 0), (.17, .16), (.14, .2), (0, .2)], 1, 16)
    p.bx(k, (-3.0, 1.45, -3.2), (-1.5, 2.6, -1.35), .06, 2)
    for z in (-2.95, -1.6): p.bx('TruckTank', (-3.05, 1.95, z-.05), (-2.98, 2.45, z+.05), .015, 1)
    # rear beam that carries the lamps, lift arms below
    p.bx(k, (-3.05, 2.2, 8.72), (3.05, 2.72, 8.98), .05, 2)
    for s in (-1, 1): p.strip(k, [(s*1.7, 2.3, 7.4), (s*1.7, 1.95, 8.6), (s*1.7, 2.6, 9.03), (s*1.7, 3.3, 9.06)], [(-.1, -.09), (.1, -.09), (.1, .09), (-.1, .09)], (1, 0, 0), caps=True)
    p.rod(k, [(-1.7, 2.0, 8.3), (1.7, 2.0, 8.3)], .1, 10)
    # front: black grille recess and grab bars behind the cab
    p.bx(k, (-1.68, 2.56, -8.56), (1.68, 3.58, -8.5), .01, 1)
    p.rod(k, [(1.6, 2.9, -3.75), (1.6, 7.0, -3.75), (1.6, 7.35, -3.85)], .16, 12); p.bx(k, (1.25, 6.9, -3.9), (1.95, 7.9, -3.6), .08, 2)
    p.views = [(-38, 14), (90, 6), (142, 16)]; p.detail = (V(2.5, 1.8, -1), 2.2, 62, 6)
    return p


def t_trim():
    p = Car('Truck_Trim', 'floor', texture_set='TruckGear', density_class='machine'); k, r, c = 'TruckBlack', 'TruckRubber', 'TruckBright'
    fz = front_z
    # bumper: painted channel with wrapped ends
    path = [(-3.12, 1.72, -7.75), (-3.12, 1.72, -8.35), (-2.98, 1.72, -8.68), (-2.6, 1.72, -8.88), (0, 1.72, -9.02), (2.6, 1.72, -8.88), (2.98, 1.72, -8.68), (3.12, 1.72, -8.35), (3.12, 1.72, -7.75)]
    p.strip('TruckBumper', path, [(-.09, -.3), (.05, -.3), (.1, -.24), (.1, .24), (.05, .3), (-.09, .3)], (0, 1, 0), caps=True)
    for s in (-1, 1):
        p.disc_z(k, (s*1.15, 1.72, -8.95), [(.15, 0), (.15, .1), (.08, .13), (0, .12)], -1, 12)                    # tow pins
        z = fz(2.3, 3.05)
        p.bx(k, (s*2.3-.4, 2.66, z-.06), (s*2.3+.4, 3.46, z+.12), .07, 2)
        p.disc_z(c, (s*2.3, 3.06, z-.05), [(.36, 0), (.36, .08), (.34, .13), (.31, .14), (.295, .09)], -1, 28)
    for i in range(6):                                                 # grille bars, bright edges on black slats
        y = 2.72+.15*i; p.strip(k if i % 2 else c, [(-1.58, y, fz(1.58, y)+.02), (0, y, fz(0, y)-.01), (1.58, y, fz(1.58, y)+.02)], [(-.03, -.05), (.03, -.05), (.03, .04), (-.03, .04)], (0, 0, 1), caps=True)
    p.strip(c, [(x, y, fz(x, y)-.015) for x, y in dense(GRILLE)], [(-.045, -.03), (.045, -.03), (.03, .03), (-.03, .03)], (0, 0, 1), closed=True)
    p.strip(r, [(x, y, fz(x, y)) for x, y in dense(SCREEN)], [(-.09, -.05), (.07, -.05), (.09, 0), (.06, .05), (-.09, .05)], (0, 0, 1), closed=True)
    for q in REARWIN: p.strip(r, [(x, y, BACK) for x, y in q], [(-.08, -.05), (.08, -.05), (.06, .05), (-.08, .05)], (0, 0, 1), closed=True)
    for s in (-1, 1):
        for q in (QUARTER, DOORWIN): p.strip(r, [(s*(THALF(y)), y, z) for z, y in q], [(-.06, -.05), (.05, -.05), (.06, .02), (.03, .045), (-.06, .05)], (1, 0, 0), closed=True)
        x = THALF(4.3)                                                 # door handle, hinges, grab rail
        p.bx(k, (s*(x-.02), 4.2, -5.42), (s*(x+.04), 4.44, -4.86), .03, 2)
        p.rod(c, [(s*(x+.02), 4.32, -5.36), (s*(x+.12), 4.32, -5.3), (s*(x+.12), 4.32, -5.0), (s*(x+.02), 4.32, -4.94)], .035, 8)
        for y in (2.5, 4.4): p.rod(k, [(s*(THALF(y)+.02), y-.13, -8.0), (s*(THALF(y)+.02), y+.13, -8.0)], .05, 8)
        p.rod(c, [(s*3.08, 4.0, -4.35), (s*3.22, 4.05, -4.35), (s*3.2, 5.6, -4.35), (s*3.0, 5.65, -4.35)], .04, 8)
        # mirror: a bracing hoop from the pillar with a tall head
        p.rod(k, [(s*3.02, 6.75, -7.9), (s*3.5, 6.8, -8.35), (s*3.58, 6.7, -8.4), (s*3.58, 5.05, -8.4), (s*3.5, 4.95, -8.35), (s*3.1, 4.9, -7.98)], .032, 8)
        p.bx(k, (s*3.32, 5.3, -8.42), (s*3.84, 6.5, -8.28), .05, 3); p.bx('TruckMirror', (s*3.36, 5.35, -8.285), (s*3.8, 6.45, -8.27), .005, 1)
        # wipers parked across the screen
        x0 = -1.95 if s < 0 else .2
        w = lambda x, y: (x, y, fz(x, y)-.05)
        p.disc_z(k, w(x0, 4.98), [(.07, -.05), (.07, .05), (.03, .08), (0, .08)], -1, 10)
        p.rod(k, [w(x0, 5.0), w(x0+.55, 5.2), w(x0+1.0, 5.27)], .024, 6); p.strip(r, [w(x0+.15, 5.2), w(x0+1.0, 5.27), w(x0+1.75, 5.33)], [(-.02, -.03), (.02, -.03), (.02, .04), (-.02, .04)], (0, 0, 1), caps=True)
        p.bx(k, (s*2.25, 1.76, -8.45), (s*2.98, 1.8, -7.5), .01, 1)       # step tread
        # roller door furniture and platform latches
        p.rod(k, [(s*2.28, 5.05, BZ1+.15), (s*2.28, 5.35, BZ1+.02)], .04, 8)
    p.bx(c, (-.32, 5.45, BZ1-.05), (.32, 5.62, BZ1+.02), .03, 2); p.rod(k, [(-.2, 5.53, BZ1+.02), (-.2, 5.53, BZ1+.1), (.2, 5.53, BZ1+.1), (.2, 5.53, BZ1+.02)], .03, 8)
    p.lathe(k, [(r_*STUD, h*STUD) for r_, h in ((.34, 0), (.34, .08), (.27, .12), (.0, .12))], V(0, 7.56, -5.6), seg=20)   # beacon base
    p.box('TruckPlateMetal', (1.52*STUD, .02*STUD, .4*STUD), V(0, 2.34, -8.86), bevel=.002, seg=2, front_surf='TruckPlateFace')
    p.box('TruckPlateMetal', (1.52*STUD, .02*STUD, .4*STUD), V(0, 2.46, 9.0), bevel=.002, seg=2, rot=(0, 0, math.pi), front_surf='TruckPlateFace')
    p.views = [(-38, 14), (90, 6), (142, 16)]; p.detail = (V(0, 3.2, -8.8), 2, 14, 6)
    return p


def t_lamps():
    L = Car('Truck_Lights', 'floor', texture_set='TruckGear', density_class='hand'); A = Car('Truck_Amber', 'floor', texture_set='TruckGear', density_class='hand'); T = Car('Truck_Tail', 'floor', texture_set='TruckGear', density_class='hand')
    for s in (-1, 1):
        L.disc_z('CarReverse', (s*2.3, 3.06, front_z(2.3, 3.06)-.05), [(.295, .08), (.26, .12), (.18, .15), (.09, .165), (0, .17)], -1, 28)
        A.bx('CarAmberLens', (s*2.3-.3, 3.56, front_z(2.3, 3.6)-.09), (s*2.3+.3, 3.76, front_z(2.3, 3.6)+.05), .04, 2)
        for z in (BZ0+.9, 2.7, BZ1-.9): A.bx('CarAmberLens', (s*(BX+.06), BY0+.05, z-.13), (s*(BX+.13), BY0+.17, z+.13), .02, 1)
        A.bx('CarAmberLens', (s*2.0-.17, 2.3, 8.95), (s*2.0+.17, 2.62, 9.04), .03, 2)
        T.bx('CarTailLens', (s*2.62-.42, 2.3, 8.95), (s*2.62+.38, 2.62, 9.05), .03, 2)
        T.bx('CarTailLens', (s*2.85-.13, 9.1, BZ1+.03), (s*2.85+.13, 9.22, BZ1+.1), .02, 2)
        L.bx('CarReverse', (s*2.7-.13, BY1-.2, BZ0-.1), (s*2.7+.13, BY1-.08, BZ0-.02), .02, 2)
    A.lathe('CarAmberLens', [(r_*STUD, h*STUD) for r_, h in ((.25, .1), (.25, .36), (.22, .44), (.12, .5), (0, .52))], V(0, 7.56, -5.6), seg=20)
    for q in (L, A, T): q.views = [(-20, 6), (160, 6), (90, 5)]
    L.detail = (V(2.3, 3.06, -8.8), .5, 20, 6); A.detail = (V(0, 7.8, -5.6), .6, 20, 8); T.detail = (V(2.6, 2.46, 9), .6, 160, 6)
    return [L, A, T]


def t_glass():
    p = Car('Truck_Glass', 'floor', texture_set='TruckGear', density_class='large')
    b = p.bm(); xs = np.linspace(-2.38, 2.38, 9); fs = []
    for off, flip in ((.03, 0), (.06, 1)):
        g = [[b.verts.new(V(x * (1 if y < 6 else .935), y, front_z(x, y)+off)) for x in xs] for y in (WY0-.02, WY1+.02)]
        for i in range(8): fs.append(b.faces.new((g[0][i], g[0][i+1], g[1][i+1], g[1][i])))
    b.normal_update()
    for i, f in enumerate(fs):
        if f.normal.dot(V(0, 0, -1)) * (1 if i < 8 else -1) < 0: f.normal_flip()
    p._finish_faces(fs, 'CarGlass', smooth=True)
    for s in (-1, 1):
        for q in (QUARTER, DOORWIN): pane(p, 'CarGlass', [(s*(THALF(y)-.05), y, z) for z, y in q], .03, (s, 0, 0))
    for q in REARWIN: pane(p, 'CarGlass', [(x, y, BACK-.05) for x, y in q], .03, (0, 0, 1))
    p.notes[''] = 'Dark glass, no maps.'; p.views = [(-38, 14), (90, 6), (142, 16)]
    return p


def t_inside():
    p = Car('Truck_Interior', 'floor', texture_set='TruckGear', density_class='large')
    v, d = 'SeatVinyl', 'CabinDash'
    p.bx(d, (-2.9, 3.18, -8.4), (2.9, 3.28, -4.15), .02, 1)
    p.bx(d, (-.75, 3.25, -7.9), (.75, 4.35, -4.3), .16, 3)                    # engine cover between the seats
    p.extrude_x(d, [(-8.45, 4.3), (-8.4, 4.95), (-8.2, 5.05), (-7.75, 4.98), (-7.6, 4.7), (-7.7, 4.3)], -2.8, 2.8)
    p.bx(d, (-2.1, 4.95, -8.1), (-1.0, 5.2, -7.68), .08, 3)
    for s in (-1, 1):
        x = s*1.72
        p.bx(v, (x-.8, 3.75, -6.4), (x+.8, 4.2, -4.75), .14, 3)
        p.bx(v, (x-.78, 4.15, -4.95), (x+.78, 6.05, -4.55), .14, 3, rot=(math.radians(8), 0, 0))
        p.bx(d, (x-.6, 3.25, -6.1), (x+.6, 3.8, -4.9), .04, 1)
    m = Matrix.Translation(V(-1.6, 5.05, -7.0)) @ Matrix.Rotation(math.radians(-28), 4, 'X')
    p.sweep(d, [m @ Vector((.66*STUD*math.cos(t), .66*STUD*math.sin(t), 0)) for t in np.linspace(0, TAU, 28, endpoint=False)], .045*STUD, seg=8, closed=True)
    for t in (.3, math.pi-.3, -math.pi/2): p.sweep(d, [m @ Vector((0, 0, -.03)), m @ Vector((.64*STUD*math.cos(t), .64*STUD*math.sin(t), 0))], .03*STUD, seg=6)
    p.rod(d, [(-1.6, 5.03, -7.0), (-1.6, 4.0, -7.75)], .07, 8); p.rod('TruckBright', [(.2, 4.3, -6.6), (.1, 5.0, -6.4)], .035, 8); p.disc_z(d, (.1, 5.02, -6.4), [(0, -.08), (.09, 0), (0, .08)], -1, 10)
    p.views = [(-38, 14), (90, 6), (142, 16)]; p.detail = (V(-1.2, 4.6, -6.6), 1.4, 150, 24)
    return p


def t_wheel():
    rot = (0, -math.pi/2, 0); st = lambda pr: [(r*STUD, h*STUD) for r, h in pr]
    t = Car('Truck_Tyre', 'floor', texture_set='TruckWheel', density_class='hand'); R = 1.35
    prof = [(.8, -.32), (.86, -.39), (1.0, -.42), (1.15, -.41), (1.27, -.36), (1.33, -.3)]
    for g in (-.17, 0, .17): prof += [(R, g-.05), (R-.05, g-.035), (R-.05, g+.035), (R, g+.05)]
    prof += [(1.33, .3), (1.27, .36), (1.15, .41), (1.0, .42), (.86, .39), (.8, .32)]
    t.lathe('TruckTyre', st(prof), rot=rot, seg=28); t.views = [(-90, 5), (-50, 12), (0, 5)]; t.detail = (V(.4, 1, 0), .4, -70, 10)
    out = [t]
    for name, dish in (('Truck_HubFront', .2), ('Truck_HubRear', -.22)):     # steel disc: front stands out, rear is sunk between the pair
        h = Car(name, 'floor', texture_set='TruckWheel', density_class='hand')
        h.lathe('TruckWheel', st([(.81, -.32), (.77, -.27), (.72, -.2), (.72, .16), (.77, .29), (.86, .36), (.84, .39), (.79, .37)][::-1]), rot=rot, seg=28)
        h.lathe('TruckWheel', st([(.73, -.12 if dish > 0 else .08), (.64, dish*.4), (.5, dish), (.24, dish)]), rot=rot, seg=28)
        cap = [(.27, dish-.02), (.27, dish+.14), (.22, dish+.22), (.1, dish+.25), (0, dish+.25)] if dish > 0 else [(.3, dish-.02), (.3, dish+.3), (.26, dish+.36), (.12, dish+.38), (0, dish+.38)]
        h.lathe('TruckBlack', st(cap), rot=rot, seg=16)
        h.lathe('TruckBlack', st([(.74, -.31), (.4, -.33), (0, -.33)]), rot=rot, seg=16)
        for i in range(8):
            a = TAU*i/8; h.bolt('TruckBright', V(dish+.01, .385*math.sin(a), .385*math.cos(a)), tuple(V(1, 0, 0)), r=.013, h=.022, washer=False)
        for i in range(8):                                               # hand holes, painted dark on the slope of the disc
            a = TAU*(i+.5)/8; x = dish*.72+.012
            h.disc_x('TruckBlack', (x, .57*math.sin(a), .57*math.cos(a)), [(.075, -.03), (.075, .012), (0, .012)], 1, 10)
        h.views = [(-90, 5), (-50, 12), (90, 5)]; h.detail = (V(.3, .4, 0), .5, -65, 10); out.append(h)
    return out


# ------------------------------------------------------------------ livery
def truck_art():
    """Side view for each side, front and rear: R shut lines, G blue paint, B lettering."""
    W, H = 4096, 2048; px = W/19.0; sx = lambda z: (z+9.5)*px; sy = lambda y: H-(y-.5)*px
    out = []
    for flip in (False, True):
        gap, blue = np.zeros((H, W)), np.zeros((H, W)); X = (lambda z: W-sx(z)) if flip else sx
        def line(a, pts, w):
            for (p, q), (r, s) in zip(pts, pts[1:]): draw_line(a, (X(p), sy(q)), (X(r), sy(s)), w)
        arch = [(TF+(TWELL+.12)*math.cos(t), TY+(TWELL+.12)*math.sin(t)) for t in np.linspace(math.radians(150), math.radians(52), 14)]
        line(gap, [(-7.98, 7.05), (-8.1, 5.0), (-8.1, 2.2), (-7.35, 2.2)]+arch+[(-4.7, 3.0), (-4.7, 7.05), (-7.98, 7.05)], 8)
        line(gap, [(-3.98, 2.0), (-3.98, 2.01)], 1)
        a, b = sorted((sy(4.62), sy(4.0))); blue[int(a):int(b), :] = 1; a, b = sorted((sy(3.9), sy(3.8))); blue[int(a):int(b), :] = 1
        words = [('BLACKWATER', X(2.72), sy(7.05), 1.02*px), ('WATER  AUTHORITY', X(2.72), sy(5.72), .5*px), (FLEET, X(-6.05), sy(4.31)-0*px, .3*px)]
        txt = sans_mask(W, H, words)
        if flip: pass
        out.append(to_bpy('TruckSide%d' % flip, np.dstack([gap, blue, txt]), 'Non-Color'))
    return out


def side_uv(nb):
    x, y, z = nb.xyz(); px = 19.0
    u = nb.math('DIVIDE', nb.add(nb.math('DIVIDE', y, STUD), 9.5), px); v = nb.math('DIVIDE', nb.sub(nb.math('DIVIDE', z, STUD), .5), px/2)
    return u, v, nb.math('DIVIDE', z, STUD)


def art(nb, imgs):
    """Channels for whichever side this point is on. Lettering reads correctly on both."""
    x, y, z = nb.xyz(); u, v, Y = side_uv(nb); nx = nb.nrm()[0]
    right = nb.math('LESS_THAN', x, 0.0)                                    # Blender X is minus car X
    def tex(im, uu): return nb.n('ShaderNodeTexImage', 'Color', _image=im, _extension='CLIP', _interpolation='Cubic', Vector=nb.n('ShaderNodeCombineXYZ', X=uu, Y=v))
    m = nb.mixc(right, tex(imgs[0], u), tex(imgs[1], nb.sub(1, u)))
    s = nb.n('ShaderNodeSeparateColor', 0, Color=m).node.outputs
    side = nb.smooth(nb.math('ABSOLUTE', nx), .55, .75)
    return nb.mul(s[0], side), s[1], nb.mul(s[2], side), side, Y


BLUE, CREAM = (.035, .095, .19), (.50, .485, .41)


def weather(nb, col, rough, Y, foot, streaks=.4, top_dust=.35, rustiness=1.0):
    """Shared road film, rain runs, chips and rust for the truck's big panels."""
    nz = nb.nrm()[2]; up = nb.smooth(nz, .55, .8); wall = nb.sub(1, up)
    big, mid, fine = nb.noise(2.4, 6, .62, seed=2.1), nb.noise(15, 7, .68, seed=5.2), nb.noise(140, 4, .62, seed=8.1); edge = nb.edge(.008, .02, .2)
    col = nb.mixc(nb.smooth(big, .3, .75, 0, .22), col, nb.scalec(col, .78))
    low = nb.smooth(nb.add(Y, nb.mul(nb.sub(mid, .5), 1.3)), foot+1.5, foot)
    runs = nb.smooth(nb.noise(20, 6, .66, stretch=(1, 1, .045), seed=3.7), .52, .74, 0, streaks)
    film = nb.math('MAXIMUM', nb.mul(low, .72), nb.math('MAXIMUM', nb.mul(nb.mul(up, nb.smooth(mid, .35, .7)), top_dust), nb.mul(runs, wall)))
    film = nb.math('MAXIMUM', film, nb.smooth(nb.ao(.07), .84, .35, 0, .8))
    chip = nb.smooth(nb.add(nb.mul(nb.math('MAXIMUM', nb.smooth(Y, foot+.9, foot), nb.mul(edge, .95)), .42), nb.mul(nb.noise(46, 6, .72, seed=11), .72)), .70, .75)
    drip = nb.mul(nb.smooth(nb.noise(9, 7, .7, stretch=(1, 1, .12), seed=14), .64, .76), nb.mul(edge, .0) if not rustiness else nb.mul(nb.smooth(Y, foot+2.2, foot+.4), rustiness))
    col = nb.mixc(film, col, nb.mixc(mid, (.105, .088, .066), (.20, .172, .13)))
    col = nb.mixc(chip, col, (.15, .10, .075)); col = nb.mixc(drip, col, nb.mixc(fine, (.15, .056, .022), (.32, .14, .055)))
    r = nb.mixf(film, rough, .86); r = nb.mixf(chip, r, .65); r = nb.mixf(drip, r, .92)
    return col, r, nb.add(nb.mul(chip, -.1), nb.mul(drip, nb.mul(fine, .2))), nb.math('MAXIMUM', nb.math('MAXIMUM', film, chip), drip)


def truckpaint(nb, imgs):
    gap, blue, txt, side, Y = art(nb, imgs)
    col = nb.mixc(blue, CREAM, BLUE); col = nb.mixc(nb.mul(txt, nb.smooth(nb.noise(30, 6, .7, seed=6), .72, .5, .35, .95)), col, CREAM)
    col, r, h, _ = weather(nb, col, .3, Y, 1.75); col = nb.mixc(gap, col, (.008, .008, .008))
    return col, nb.mixf(gap, r, .9), 0.0, nb.add(nb.add(h, nb.mul(gap, -1.2)), nb.mul(nb.noise(2.2, 2, .5, seed=20), .25))


def truckpanel(nb, imgs):
    """Fluted sheet between the posts: painted cream, blue band and faded lettering, rivet rows."""
    gap, blue, txt, side, Y = art(nb, imgs); x, y, z = nb.xyz()
    fl = nb.math('PINGPONG', nb.math('DIVIDE', y, STUD), .085); fl = nb.mul(nb.smooth(fl, .02, .065), side)
    plain = nb.mul(nb.smooth(Y, 5.0, 5.04), nb.smooth(Y, 7.95, 7.91))        # smooth sign panel in the middle
    band = nb.mul(nb.smooth(Y, 3.7, 3.72), nb.smooth(Y, 4.72, 4.7)); flat_ = nb.math('MAXIMUM', plain, band)
    fl = nb.mixf(flat_, fl, 1.0)
    wear = nb.smooth(nb.add(nb.mul(nb.noise(24, 7, .72, seed=6), .7), nb.mul(nb.noise(3, 5, .6, seed=9), .4)), .66, .48, .12, .92)
    col = nb.mixc(blue, (.46, .455, .41), BLUE); col = nb.mixc(nb.mul(nb.mul(txt, plain), wear), col, BLUE)
    col = nb.mixc(nb.mul(nb.sub(1, fl), .4), col, (.17, .16, .135))
    seam = nb.math('MAXIMUM', nb.smooth(nb.math('ABSOLUTE', nb.sub(Y, 5.02)), .025, .012), nb.smooth(nb.math('ABSOLUTE', nb.sub(Y, 7.93)), .025, .012)); seam = nb.mul(seam, side)
    zz = nb.math('PINGPONG', nb.math('DIVIDE', y, STUD), .11); dy = nb.math('MINIMUM', nb.math('ABSOLUTE', nb.sub(Y, 5.1)), nb.math('ABSOLUTE', nb.sub(Y, 7.85)))
    riv = nb.mul(nb.smooth(nb.math('SQRT', nb.add(nb.mul(zz, zz), nb.mul(dy, dy))), .034, .024), side)
    col, r, h, _ = weather(nb, col, .42, Y, 2.9, streaks=.5, rustiness=.55); col = nb.mixc(seam, col, (.02, .018, .016)); col = nb.mixc(nb.mul(riv, .35), col, (.24, .23, .21))
    return col, r, 0.0, nb.add(nb.add(h, nb.mul(fl, .5)), nb.add(nb.mul(seam, -.6), nb.mul(riv, .45)))


def alu(nb, base=(.36, .365, .37), foot=2.1):
    x, y, z = nb.xyz(); Y = nb.math('DIVIDE', z, STUD); n = nb.noise(12, 7, .68, seed=4)
    col = nb.mixc(n, [c*.72 for c in base], [c*1.15 for c in base]); col = nb.mixc(nb.smooth(nb.noise(70, 5, .7, seed=3), .6, .75, 0, .18), col, (.50, .50, .48))
    col, r, h, dirt = weather(nb, col, .44, Y, foot, streaks=.4, rustiness=.25)
    return col, r, nb.mixf(dirt, .45, .0), nb.add(h, nb.mul(n, .05))


def chequer(nb):
    """Five-bar tread plate worn bright on the raised bars."""
    x, y, z = nb.xyz(); a, b = nb.math('DIVIDE', x, STUD), nb.math('DIVIDE', z, STUD); s = .17
    p, q = nb.mul(nb.add(a, b), .7071), nb.mul(nb.sub(a, b), .7071)
    def bars(u, v): return nb.mul(nb.smooth(nb.math('PINGPONG', u, s*.5), .034, .018), nb.smooth(nb.math('PINGPONG', nb.add(v, s*.5), s), .05, .065))
    cell = nb.math('PINGPONG', nb.math('FLOOR', nb.math('DIVIDE', q, s)), 1.0); m = nb.math('MAXIMUM', nb.mul(bars(p, q), cell), nb.mul(bars(q, p), nb.sub(1, cell)))
    n = nb.noise(9, 7, .7, seed=2); g = nb.smooth(nb.ao(.05), .85, .4, 0, .8); col = nb.mixc(n, (.12, .115, .105), (.23, .22, .2)); col = nb.mixc(nb.mul(m, .7), col, (.42, .42, .41))
    ru = nb.mul(nb.smooth(nb.noise(13, 8, .7, seed=8), .56, .68), nb.sub(1, nb.mul(m, .7))); col = nb.mixc(ru, col, (.22, .095, .038)); col = nb.mixc(g, col, (.06, .05, .04))
    return col, nb.mixf(ru, nb.mixf(m, .6, .36), .92), nb.mul(nb.sub(1, ru), nb.mixf(m, .3, .75)), nb.mul(m, .9)


def roller(nb):
    x, y, z = nb.xyz(); col, r, h, _ = weather(nb, (.44, .435, .39), .42, nb.math('DIVIDE', z, STUD), 2.9, streaks=.55, rustiness=.7)
    return col, r, 0.0, h


def bumper(nb):
    col, r, h, _ = weather(nb, (.30, .285, .235), .45, nb.math('DIVIDE', nb.xyz()[2], STUD), 1.15, streaks=.6, rustiness=1.0)
    return col, r, 0.0, h


def mirrorface(nb):
    n = nb.noise(20, 6, .7); f = nb.smooth(n, .45, .75, 0, .6); return nb.mixc(f, (.5, .53, .55), (.17, .15, .12)), nb.mixf(f, .06, .7), nb.sub(1, f), 0.0


def tyre_truck(nb):
    x, y, z = nb.xyz(); rad = nb.math('DIVIDE', nb.math('SQRT', nb.add(nb.mul(y, y), nb.mul(z, z))), STUD); n, f = nb.noise(18, 6, .66), nb.noise(170, 3, .6, seed=3)
    tread = nb.smooth(rad, 1.27, 1.33); mud = nb.math('MAXIMUM', nb.smooth(nb.ao(.016), .85, .3, 0, .85), nb.mul(nb.sub(1, tread), nb.smooth(n, .42, .7, 0, .5)))
    lug = nb.math('PINGPONG', nb.mul(nb.math('ARCTAN2', y, z), 44/TAU), .5); cutg = nb.mul(nb.smooth(lug, .2, .13), nb.smooth(rad, 1.17, 1.21))
    col = nb.mixc(n, (.018, .018, .018), (.044, .042, .039)); col = nb.mixc(mud, col, (.15, .125, .095)); col = nb.mixc(nb.mul(cutg, .75), col, (.008, .008, .008))
    band = nb.mul(nb.smooth(rad, .96, .98), nb.smooth(rad, 1.06, 1.04))
    return col, nb.mixf(mud, nb.add(.72, nb.mul(f, .12)), .93), 0.0, nb.add(nb.add(nb.mul(f, .03), nb.mul(cutg, -4)), nb.mul(band, nb.mul(nb.math('PINGPONG', rad, .012), 18)))


SURF_W.update({'TruckBlack': .6, 'CabinDash': .5, 'SeatVinyl': .6, 'TruckTank': .8})


def truck_specs():
    imgs = truck_art(); q = car_specs()
    s = {k: q[k] for k in ('CarReverse', 'CarAmberLens', 'CarGlass', 'SeatVinyl', 'CabinDash')}; s['CarTailLens'] = (fluted, dict(base=(.42, .014, .01), ribs=.0045)); s['CarReverse'] = (fluted, dict(base=(.66, .66, .62), ribs=.006, deep=.35))
    s.update({'TruckPaint': (truckpaint, dict(imgs=imgs)), 'TruckPanel': (truckpanel, dict(imgs=imgs)), 'TruckAlu': (alu, {}), 'TruckAluTrim': (alu, dict(base=(.33, .335, .34))),
              'TruckRoller': (roller, {}), 'TruckPlatform': (chequer, {}), 'TruckBlack': (black_steel, {}), 'TruckRubber': (rubber, dict(base=(.022, .022, .022))), 'TruckBright': (carchrome, dict(dull=.7)),
              'TruckBumper': (bumper, {}), 'TruckMirror': (mirrorface, {}),
              'TruckTank': (alu, dict(base=(.27, .27, .265), foot=.7)), 'TruckPlateMetal': q['CarPlateMetal'], 'TruckPlateFace': q['CarPlateFace'],
              'TruckTyre': (tyre_truck, {}), 'TruckWheel': (wheel_steel, dict(base=(.42, .405, .34)))})
    return s


T_RES = {'TruckCab': (4096, 2048), 'TruckBox': (4096, 2048), 'TruckGear': (4096, 2048), 'TruckWheel': (2048, 1024)}
T_WHEELS = [('Truck_Tyre', 1, TF, 2.68), ('Truck_Tyre', -1, TF, 2.68), ('Truck_Tyre', 1, TR, 2.8), ('Truck_Tyre', -1, TR, 2.8),
            ('Truck_HubFront', 1, TF, 2.68), ('Truck_HubFront', -1, TF, 2.68), ('Truck_HubRear', 1, TR, 2.8), ('Truck_HubRear', -1, TR, 2.8)]
T_SHOTS = [('front34', (-14, 6.5, -19), (0, 4.2, -1), 46), ('rear34', (14, 6.5, 20), (0, 4.4, 1), 46), ('side', (31, 4.8, 0), (0, 4.6, 0), 50), ('side_l', (-31, 4.8, 0), (0, 4.6, 0), 50),
           ('nose', (-4.5, 4.6, -16.5), (0, 3.9, -8), 46), ('door', (11, 4.8, -9), (2.8, 3.7, -5.6), 46), ('tail', (5, 4.4, 17), (0, 3.6, 8.5), 46), ('gear', (10.5, 2.2, 1.5), (2, 1.8, .6), 36)]


def stage(props, want, shots, clay):
    """Render in the car stage with shared meshes placed first. want: {mesh name: [matrices]}."""
    g = assembled.__globals__; plain, done = log, []
    def place():
        done.append(1)
        for o in [o for o in SCN.objects if o.type == 'MESH' and o.name.split('.')[0] in want]:
            for m in want[o.name.split('.')[0]]:
                c = o.copy(); SCN.collection.objects.link(c); c.matrix_world = m
            o.hide_render = True
    def hook(*a):
        if a and a[0] == 'tris' and not done: place()
        plain(*a)
    g['log'] = hook
    assembled(props, shots, clay=clay, sheet='clay.png' if clay else 'assembled.png', size=(720, 450) if clay else (1000, 620))


def truck_assembled(props, clay):
    want = {}
    for name, s, z, x in T_WHEELS: want.setdefault(name, []).append(Matrix.Translation(V(s*x, TY, z)) @ (Matrix.Identity(4) if s > 0 else Matrix.Rotation(math.pi, 4, 'Z')))
    stage(props, want, T_SHOTS, clay)


def truck_main():
    props = [t_cab(), t_box(), t_chassis(), t_trim(), *t_lamps(), t_glass(), t_inside(), *t_wheel()]
    if '--only' in ARGS:
        want = ARGS[ARGS.index('--only')+1].split(','); props = [p for p in props if p.texture_set in want]
    if '--clay' in ARGS or '--assembled' in ARGS: return truck_assembled(props, '--clay' in ARGS)
    return run_kit('YardTruck', props, truck_specs(), resolutions={k: (1024, 1024) for k in T_RES} if '--draft' in ARGS else T_RES)


if not os.environ.get('BW_NOMAIN'):
    truck_main()
