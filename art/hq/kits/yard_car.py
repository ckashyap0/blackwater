"""R55 crew car: a 1970s three-box saloon for the arrival drive and the car park.

Everything is written in the car frame ArrivalDrive uses, in studs: X right, Y up from the road,
Z back (front is -Z). V() maps it to Blender metres so an import lands on the old CarLocal frames.
Seats, axles, lamps and roof lining stay where the scripts expect them.
"""
AXF, AXR, AY = -5.4, 5.6, 1.2          # axles
WELL = 1.44                            # wheel arch radius
SEAT_TOP = 1.85
BELT = 2.98
WAGON = '--wagon' in ARGS               # estate body: long roof, a third side window, load floor. Wheels, seats and lamps are shared
SET = 'W' if WAGON else ''


def V(X, Y, Z): return Vector((-X * STUD, Z * STUD, Y * STUD))


class Car(Prop):
    """Prop with car-frame helpers."""
    def bx(self, surf, a, b, bevel=.03, seg=2, rot=(0, 0, 0), **kw):
        A, B = V(*a), V(*b)
        size = tuple(abs(B[i] - A[i]) for i in range(3))
        return self.box(surf, size, (A + B) / 2, rot, bevel=bevel * STUD, seg=seg, **kw)

    def rod(self, surf, pts, r, seg=10, **kw):
        return self.sweep(surf, [V(*p) for p in pts], r * STUD, seg=seg, **kw)

    def strip(self, surf, pts, prof, ref, closed=False, **kw):
        """A flat or shaped profile (studs) along a path."""
        return self.sweep(surf, [V(*p) for p in pts], prof=[(a * STUD, c * STUD) for a, c in prof],
                          ref=tuple(V(*ref)), closed=closed, **kw)

    def disc_z(self, surf, c, prof, face=-1, seg=28):
        """Lathe about the car's Z axis. prof is (radius, distance out of the face) in studs."""
        rot = (math.pi / 2, 0, 0) if face < 0 else (-math.pi / 2, 0, 0)
        return self.lathe(surf, [(r * STUD, h * STUD) for r, h in prof], V(*c), rot=rot, seg=seg)

    def disc_x(self, surf, c, prof, side=1, seg=28):
        rot = (0, -math.pi / 2, 0) if side > 0 else (0, math.pi / 2, 0)
        return self.lathe(surf, [(r * STUD, h * STUD) for r, h in prof], V(*c), rot=rot, seg=seg)

    def extrude_x(self, surf, zy, x0, x1):
        """A (z, y) outline pulled across the car, with every face turned outward."""
        b = self.bm(); n = len(zy)
        A = [b.verts.new(V(x0, y, z)) for z, y in zy]; B = [b.verts.new(V(x1, y, z)) for z, y in zy]
        fs = [b.faces.new((A[i], A[(i+1) % n], B[(i+1) % n], B[i])) for i in range(n)] + [b.faces.new(A), b.faces.new(list(reversed(B)))]
        bmesh.ops.recalc_face_normals(b, faces=fs); b.normal_update()
        self._finish_faces(fs, surf, smooth=False)

    def take(self, obj, surf):
        """Move a finished Blender object (already in metres) into this part."""
        # cut-outs leave slivers and many-sided faces, which importers drop or split differently: settle them here
        c = bmesh.new(); c.from_mesh(obj.data)
        bmesh.ops.remove_doubles(c, verts=c.verts, dist=2e-4)
        bmesh.ops.dissolve_degenerate(c, edges=c.edges, dist=2e-4)
        bmesh.ops.triangulate(c, faces=[f for f in c.faces if len(f.verts) > 4])
        bmesh.ops.dissolve_degenerate(c, edges=c.edges, dist=2e-4)
        bmesh.ops.delete(c, geom=[f for f in c.faces if f.calc_area() < 1e-8], context='FACES_ONLY')
        c.to_mesh(obj.data); c.free()
        b = self.bm(); n = len(b.faces)
        obj.data.materials.clear()
        while obj.data.uv_layers: obj.data.uv_layers.remove(obj.data.uv_layers[0])
        b.from_mesh(obj.data); b.faces.ensure_lookup_table()
        faces = b.faces[n:]
        bpy.data.objects.remove(obj, do_unlink=True)
        b.normal_update()
        self._finish_faces(faces, surf, smooth=True)
        return faces


# ------------------------------------------------------------------ body sections
def curve(table):
    """Monotone cubic through (z, value) knots."""
    xs = np.array([a for a, _ in table], float); ys = np.array([b for _, b in table], float)
    h = np.diff(xs); d = np.diff(ys) / h
    m = np.zeros(len(xs)); m[0], m[-1] = d[0], d[-1]
    for i in range(1, len(xs) - 1):
        m[i] = 0 if d[i-1] * d[i] <= 0 else 2 * d[i-1] * d[i] / (d[i-1] + d[i])
    def f(z):
        z = min(max(z, xs[0]), xs[-1]); i = min(int(np.searchsorted(xs, z, side='right')) - 1, len(h) - 1)
        t = (z - xs[i]) / h[i]
        return float((2*t**3 - 3*t*t + 1)*ys[i] + (t**3 - 2*t*t + t)*h[i]*m[i] + (3*t*t - 2*t**3)*ys[i+1] + (t**3 - t*t)*h[i]*m[i+1])
    return f


HALF = curve([(-7.92, 3.06), (-7.7, 3.24), (-6.6, 3.36), (-4, 3.43), (0, 3.45), (4, 3.43), (6.6, 3.34), (7.7, 3.22), (7.92, 3.05)])
TOP = curve([(-7.92, 2.66), (-7.6, 2.76), (-5, 2.88), (-2.6, BELT), (1, BELT), (4.4, BELT), (6.5, BELT if WAGON else 2.93), (7.92, 2.88 if WAGON else 2.78)])
SILL = curve([(-7.92, 1.12), (-7.3, .92), (-5, .84), (0, .82), (5, .84), (7.2, .98), (7.92, 1.2)])
CROWN = curve([(-7.92, .05), (-6.5, .12), (-3, .15), (3, .1), (5, .1), (7.92, .05)])
CREASE = curve([(-7.92, 2.26), (0, 2.34), (7.92, 2.28)])


def half_section(z):
    """Right half of the body at station z, from the floor centre round to the bonnet centre."""
    w, yt, y0, cr, yc = HALF(z), TOP(z), SILL(z), CROWN(z), CREASE(z)
    p = [(0, y0), (w * .45, y0), (w - .42, y0), (w - .2, y0 + .05), (w - .09, y0 + .2)]
    lo = y0 + .2
    for t in (.25, .5, .75, .93):
        y = lo + (yc - lo) * t
        p.append((w - .09 * (1 - t) ** 2 - .012 * t, y))
    p += [(w, yc), (w - .035, yc + .045)]                # swage line
    rs = .17
    for t in (.35, .7, 1):
        y = yc + .045 + (yt - rs - yc - .045) * t
        p.append((w - .035 - .085 * t, y))
    cx, cy = w - .12 - rs, yt - rs
    for k in range(1, 6):
        a = math.pi / 2 * k / 5
        p.append((cx + rs * math.cos(a), cy + rs * math.sin(a)))
    ridge = lambda x: .035 * (1 - min(max((x - .95) / .22, 0), 1) ** 2 * (3 - 2 * min(max((x - .95) / .22, 0), 1)))
    on = 1 if z < -2.6 else 0
    for x in (cx * .86, cx * .7, cx * .54, 1.17, 1.06, .95, .5, 0):
        p.append((x, yt + cr * (1 - (x / cx) ** 2) + on * ridge(x)))
    return p


def side_x(y, z):
    s = half_section(z)[4:15]
    return float(np.interp(y, [q[1] for q in s], [q[0] for q in s]))


def tub(paint):
    zs = [-7.92, -7.88, -7.8, -7.66, -7.4, -7.0, -6.4, -5.8, -5.2, -4.6, -4, -3.4, -2.8, -2.45, -1.5, -.5, .5, 1.5, 2.5,
          3.5, 4.2, 4.6, 5.2, 5.8, 6.4, 7, 7.4, 7.66, 7.8, 7.88, 7.92]
    bm = bmesh.new(); rings = []
    for i, z in enumerate(zs):
        half = half_section(z); inset = {0: .11, 1: .05, 2: .015}.get(min(i, len(zs) - 1 - i), 0)
        yc = (half[0][1] + half[-1][1]) / 2
        pts = half + [(-x, y) for x, y in reversed(half[1:-1])]
        ring = []
        for x, y in pts:
            x -= math.copysign(min(inset, abs(x)), x) if x else 0
            y += inset * max(-1, min(1, (yc - y) / .3))
            ring.append(bm.verts.new(V(x, y, z)))
        rings.append(ring)
    n = len(rings[0])
    for A, B in zip(rings, rings[1:]):
        for j in range(n): bm.faces.new((A[j], A[(j+1) % n], B[(j+1) % n], B[j]))
    bm.faces.new(rings[0]); bm.faces.new(list(reversed(rings[-1])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new('tub'); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new('tub', me); SCN.collection.objects.link(o)
    return o


def cutter(build):
    bm = bmesh.new(); build(bm)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new('cut'); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new('cut', me); SCN.collection.objects.link(o); return o


def cut_box(a, b):
    def f(bm):
        A, B = V(*a), V(*b)
        r = bmesh.ops.create_cube(bm, size=1)
        bmesh.ops.transform(bm, matrix=Matrix.Translation((A+B)/2) @ Matrix.Diagonal((*[abs(B[i]-A[i]) for i in range(3)], 1)), verts=r['verts'])
    return cutter(f)


def cut_wheel(sx, z):
    def f(bm):
        r = bmesh.ops.create_cone(bm, cap_ends=True, segments=48, radius1=WELL*STUD, radius2=WELL*STUD, depth=2.2*STUD)
        bmesh.ops.transform(bm, matrix=Matrix.Translation(V(sx*3.1, AY, z)) @ AXM['X'], verts=r['verts'])
    return cutter(f)


def subtract(o, cuts):
    for c in cuts:
        m = o.modifiers.new('cut', 'BOOLEAN'); m.operation = 'DIFFERENCE'; m.solver = 'EXACT'; m.object = c
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier=m.name)
        bpy.data.objects.remove(c, do_unlink=True)
    return o


# ------------------------------------------------------------------ greenhouse
def gx(y): return 3.19 - (y - BELT) * .195                  # tumblehome of the side glass plane
def round_poly(poly, r, n=4):
    out = []; k = len(poly)
    for i in range(k):
        p, a, b = Vector(poly[i]), Vector(poly[i-1]), Vector(poly[(i+1) % k])
        da, db = (a - p), (b - p); t = min(r, da.length * .4, db.length * .4)
        A, B = p + da.normalized() * t, p + db.normalized() * t
        for j in range(n + 1):
            s = j / n; out.append(tuple((1-s)**2 * A + 2*s*(1-s) * p + s*s * B))
    return out


GLASS_TOP = 4.96
SIDE = [(-2.86, BELT - .06), (-1.22, 5.12), (6.72, 5.12), (7.5, 2.82)] if WAGON else [(-2.86, BELT - .06), (-1.22, 5.12), (3.28, 5.12), (4.72, BELT - .06)]
WIN_F = round_poly([(-2.3, 3.12), (-1.13, GLASS_TOP), (.62, GLASS_TOP), (.62, 3.12)], .12)
WIN_R = round_poly([(.94, 3.12), (.94, GLASS_TOP), (2.62, GLASS_TOP), (3.32, 3.12)], .14)
if WAGON: WIN_R = round_poly([(.94, 3.12), (.94, GLASS_TOP), (3.12, GLASS_TOP), (3.12, 3.12)], .12)
WINS = [WIN_F, WIN_R] + ([round_poly([(3.42, 3.12), (3.42, GLASS_TOP), (6.4, GLASS_TOP), (6.95, 3.12)], .14)] if WAGON else [])


def side_panel(p, surf, sx):
    """Pillars and window frames in one pressed panel, with real openings."""
    b = p.bm(); before = set(b.faces); loops = [SIDE] + WINS; edges = []; rings = []
    for poly in loops:
        vs = [b.verts.new(V(sx * gx(y), y, z)) for z, y in poly]
        rings.append(vs)
        edges += [b.edges.new((vs[i], vs[(i+1) % len(vs)])) for i in range(len(vs))]
    face = [g for g in bmesh.ops.triangle_fill(b, use_beauty=True, use_dissolve=False, edges=edges)['geom'] if isinstance(g, bmesh.types.BMFace)]
    out = (V(sx, 0, 0) - V(0, 0, 0)).normalized()
    for f in face:
        f.normal_update()
        if f.normal.dot(out) < 0: f.normal_flip()
    inner = {v: b.verts.new(v.co - out * .15 * STUD) for r in rings for v in r}
    new = list(face)
    for f in face: new.append(b.faces.new([inner[v] for v in reversed(list(f.verts))]))
    for f in face:
        for l in f.loops:
            if l.edge.is_boundary or len([q for q in l.edge.link_faces if q in face]) == 1:
                a, c = l.vert, l.link_loop_next.vert
                try: new.append(b.faces.new((c, a, inner[a], inner[c])))
                except ValueError: pass
    b.normal_update()
    p._finish_faces(new, surf, smooth=True)


def roof(p, surf):
    b = p.bm(); nx, nz = 14, 18; z0, z1 = -1.34, (6.86 if WAGON else 3.42); grid = {}
    def pt(i, j):
        u, v = -1 + 2*i/nx, -1 + 2*j/nz
        u, v = math.sin(u*math.pi/2)*.35 + u*.65, math.sin(v*math.pi/2)*.35 + v*.65
        x = u * 2.83; z = (z0+z1)/2 + v*(z1-z0)/2
        y = 5.06 + .245 * (1 - abs(u)**5) ** .5 * (1 - abs(v)**7) ** .5
        return x, y, z
    for i in range(nx+1):
        for j in range(nz+1): grid[i, j] = b.verts.new(V(*pt(i, j)))
    fs = [b.faces.new((grid[i, j], grid[i, j+1], grid[i+1, j+1], grid[i+1, j])) for i in range(nx) for j in range(nz)]
    b.normal_update()
    if sum(f.normal.z for f in fs) < 0:
        for f in fs: f.normal_flip()
    rim = [grid[i, 0] for i in range(nx+1)] + [grid[nx, j] for j in range(1, nz+1)] + [grid[i, nz] for i in range(nx-1, -1, -1)] + [grid[0, j] for j in range(nz-1, 0, -1)]
    low = [b.verts.new(v.co - Vector((0, 0, .09*STUD))) for v in rim]
    for i in range(len(rim)):
        j = (i+1) % len(rim); fs.append(b.faces.new((rim[i], rim[j], low[j], low[i])))
    cap = b.faces.new(low); fs.append(cap)
    b.normal_update()
    mid = V(0, 5.05, 1)
    for f in fs[nx*nz:]:
        c = f.calc_center_median(); want = Vector((0, 0, -1)) if f is cap else Vector((c.x-mid.x, c.y-mid.y, 0))
        if f.normal.dot(want) < 0: f.normal_flip()
    p._finish_faces(fs, surf, smooth=True)


def screen_loop(front, k=0.0):
    """Corners of the windscreen or rear screen opening, inset by k studs."""
    if front: zb, zt, yb, yt = -2.84, -1.33, BELT + .02, 4.96
    elif WAGON: zb, zt, yb, yt = 7.44, 6.84, BELT + .02, 4.96
    else: zb, zt, yb, yt = 4.7, 3.4, BELT + .02, 4.96
    L = math.hypot(zt-zb, yt-yb); uz, uy = (zt-zb)/L, (yt-yb)/L
    a, b = k, L-k; out = []
    poly = round_poly([(-(gx(yb)-.08-k), a), ((gx(yb)-.08-k), a), ((gx(yt)-.08-k), b), (-(gx(yt)-.08-k), b)], .2, 4)
    for x, t in poly:
        bow = .1 * (1 - (x/3.1)**2) * (-1 if front else 1)         # curved glass
        out.append((x, yb + uy*t, zb + uz*t + bow))
    return out


def pane(p, surf, outer, thick, out):
    """Flat or bowed glass with both faces, so it reads from inside the car too."""
    b = p.bm(); o = Vector(V(*out)).normalized() * thick * STUD
    vs = [V(*q) for q in outer]; c = sum(vs, Vector()) / len(vs)
    if len({round(q[0], 4) for q in outer}) > 6 and abs(out[0]) < .5: c = c + V(0, 0, .04 * (-1 if out[2] < 0 else 1))
    A = [b.verts.new(v) for v in vs]; ca = b.verts.new(c); B = [b.verts.new(v - o) for v in vs]; cb = b.verts.new(c - o); fs = []
    for i in range(len(A)):
        j = (i+1) % len(A)
        fs += [b.faces.new((ca, A[i], A[j])), b.faces.new((cb, B[j], B[i]))]
    b.normal_update()
    for k, f in enumerate(fs):
        if f.normal.dot(o) * (1 if k % 2 == 0 else -1) < 0: f.normal_flip()
    p._finish_faces(fs, surf, smooth=True)


# ------------------------------------------------------------------ parts
def body():
    p = Car('Car_Body', 'floor', texture_set='CarBody' + SET, density_class='machine')
    t = subtract(tub('CarPaint'), [cut_box((-2.98, 1.12, -2.55), (2.98, 4, 4.3)),
                                   cut_box((-2.92, 1.66, -9), (2.92, 2.5, -7.62)),
                                   cut_box((-2.96, 1.68, 7.74), (2.96, 2.42, 9))]
                 + ([cut_box((-2.9, 2.7, 4.2), (2.9, 4, 7.25))] if WAGON else [])
                 + [cut_wheel(s, z) for s in (-1, 1) for z in (AXF, AXR)])
    p.take(t, 'CarPaint')
    for sx in (-1, 1):
        side_panel(p, 'CarPaint', sx)
        for z in (AXF, AXR):                                    # rolled arch lip
            pts = []
            a0 = math.asin((SILL(z) + .06 - AY) / WELL)
            for k in range(29):
                a = a0 + (math.pi - 2*a0) * k / 28
                y, zz = AY + WELL*math.sin(a), z + WELL*math.cos(a)
                pts.append((sx * (side_x(y, zz) + .005), y, zz))
            p.strip('CarPaint', pts, [(-.05, -.07), (.03, -.07), (.045, -.03), (.045, .03), (.03, .05), (-.05, .05)], (1, 0, 0), caps=True)
    roof(p, 'CarPaint')
    for front in (True, False):                                 # screen surrounds
        p.strip('CarPaint', screen_loop(front, .05), [(-.11, -.09), (.11, -.09), (.11, .07), (-.11, .07)], (0, 0, 1), closed=True)
    p.notes[''] = 'AlphaMode Overlay. Keeps the car Color.'
    p.views = [(-38, 14), (90, 6), (142, 16)]
    p.detail = (V(3.2, 1.9, -5), 1.5, 62, 8)
    return p


def chrome():
    p = Car('Car_Chrome', 'floor', texture_set='CarTrim' + SET, density_class='machine')
    c = 'CarChrome'
    for f in (-1, 1):                                           # bumpers: pressed section, wrapped ends
        z = 8.3 * f
        # (R65) one smooth bend at the wing instead of three straight pieces: a quarter ellipse, .5 wide and .62 deep, 12 steps
        bend = [(3.12 + .5*math.cos(t), z - .62*f - .07*f + .62*f*math.sin(t)) for t in np.linspace(0, math.pi/2, 13)]
        half = [(3.62, z-1.35*f)] + bend + [(1.6, z), (0, z+.02*f)]
        path = [(-x, 1.42, q) for x, q in half] + [(x, 1.42, q) for x, q in reversed(half[:-1])]
        prof = [(-.05, -.27), (.05, -.25), (.12, -.15), (.13, -.06), (.09, 0), (.13, .06), (.12, .15), (.05, .25), (-.05, .27), (-.08, .2), (-.08, -.2)]
        if f > 0: path = list(reversed(path))
        p.strip(c, path, [(a, d) for a, d in prof], (0, 1, 0), caps=True)
        for sx in (-1, 1):
            p.bx(c, (sx*1.52-.12, 1.17, z-.04), (sx*1.52+.12, 1.8, z+.2*f), .07, 3)   # (R65: no lower than the bumper, the ends hung under it like loose stubs)
    for sx in (-1, 1):
        s = lambda y, z, d=0: (sx*(side_x(y, z)+d), y, z)
        for a, b in ((-3.86, -2.62), (-2.5, .66), (.78, 3.98)):  # rubbing strip broken at each shut line
            n = 8; p.strip(c, [s(2.02, a+(b-a)*k/n, .012) for k in range(n+1)], [(-.02, -.045), (.03, -.03), (.03, .03), (-.02, .045)], (0, 1, 0), caps=True)
        p.strip(c, [(sx*(gx(BELT)+.03), BELT+.02, z) for z in np.linspace(-2.72, 7.34 if WAGON else 4.6, 14)], [(-.05, -.035), (.035, -.03), (.035, .02), (-.05, .035)], (0, 1, 0), caps=True)
        p.strip(c, [(sx*(gx(5.1)+.045), 5.075 - .03*abs(t), z) for t, z in zip(np.linspace(-1, 1, 14), np.linspace(-1.2, 6.7 if WAGON else 3.26, 14))],
                [(-.05, -.03), (.05, -.035), (.06, .02), (.03, .03), (-.05, 0)], (0, 1, 0), caps=True)      # drip rail
        for win in WINS:
            p.strip(c, [(sx*(gx(y)+.012), y, z) for z, y in win], [(-.03, -.045), (.02, -.035), (.02, .035), (-.03, .045)], (1, 0, 0), closed=True)
        for z in (.02, 3.12):                                    # pull handles with escutcheons and a lock
            x = side_x(2.6, z)
            p.bx(c, (sx*(x-.02), 2.5, z), (sx*(x+.035), 2.7, z+.74), .035, 2)
            p.rod(c, [(sx*(x+.02), 2.6, z+.08), (sx*(x+.11), 2.6, z+.14), (sx*(x+.115), 2.6, z+.52), (sx*(x+.02), 2.6, z+.6)], .036, 8)
            p.disc_x(c, (sx*(x+.02), 2.42, z+.64), [(.05, 0), (.05, .03), (.02, .04), (0, .035)], sx, 12)
        p.rod(c, [(sx*3.13, 3.1, -2.2), (sx*3.3, 3.22, -2.24), (sx*3.45, 3.32, -2.26)], .03, 8)        # mirror stalk and shell
        p.bx(c, (sx*3.38, 3.2, -2.38), (sx*3.9, 3.56, -2.2), .075, 3)
        # headlamp ring: stands on the backing, its lip .09 in front of the lens (R65: the lens used to stick out of it)
        p.disc_z('CarChromeRing', (sx*2.42, 2.13, -7.675), [(.36, .0), (.36, .2), (.352, .247), (.335, .265), (.316, .252), (.306, .2)], -1, 32)
        p.strip(c, [(sx*(2.72+a), 2.05+b, 7.93) for a, b in round_poly([(-.24, -.37), (.24, -.37), (.24, .37), (-.24, .37)], .07, 3)],
                [(-.03, -.035), (.03, -.035), (.03, .035), (-.03, .035)], (0, 0, 1), closed=True)
    p.strip(c, [(a, 2.08+b, -7.84) for a, b in round_poly([(-1.88, -.4), (1.88, -.4), (1.88, .4), (-1.88, .4)], .06, 3)],
            [(-.045, -.05), (.03, -.05), (.05, 0), (.03, .05), (-.045, .05)], (0, 0, 1), closed=True)
    for k in range(5):
        y = 1.8 + .14*k
        p.strip(c, [(-1.84, y, -7.79), (0, y, -7.82), (1.84, y, -7.79)], [(-.022, -.05), (.022, -.05), (.022, .03), (-.022, .03)], (0, 0, 1), caps=True)
    p.bx(c, (-.055, 1.74, -7.88), (.055, 2.42, -7.76), .02, 2)
    for front in (True, False):
        p.strip(c, screen_loop(front, .2), [(-.025, -.03), (.03, -.02), (.03, .02), (-.025, .03)], (0, 0, 1), closed=True)
    p.bx(c, (-1.0, 2.55, 7.93), (1.0, 2.68, 8.0), .025, 2)       # boot handle and lock
    p.disc_z(c, (0, 2.45, 7.93), [(.06, 0), (.06, .04), (.02, .05), (0, .045)], 1, 14)
    p.rod(c, [(-2.2, 1.0, 6.4), (-2.2, .92, 7.4), (-2.2, .9, 8.15)], .1, 14, lips=(.08*STUD, .4*STUD))
    p.views = [(-38, 14), (90, 6), (142, 16)]
    p.detail = (V(2.2, 1.9, -7.8), .9, 24, 8)
    return p


def trim():
    p = Car('Car_Trim', 'floor', texture_set='CarTrim' + SET, density_class='machine')
    k, r = 'CarBlack', 'CarRubber'
    p.bx(k, (-2.9, 1.68, -7.68), (2.9, 2.48, -7.62), .01, 1)     # grille backing in the recess
    for i in range(13): p.bx(k, (-1.7+i*.283-.012, 1.74, -7.76), (-1.7+i*.283+.012, 2.42, -7.68), .004, 1)
    for f in (-1, 1):                                           # bumper rubber and irons
        z = 8.42*f
        path = [(-3.0, 1.42, z-.1*f), (-1.68, 1.42, z)], [(-1.36, 1.42, z), (0, 1.42, z+.02*f), (1.36, 1.42, z)], [(1.68, 1.42, z), (3.0, 1.42, z-.1*f)]
        for seg in path:
            p.strip(r, seg, [(-.03, -.06), (.03, -.05), (.03, .05), (-.03, .06)], (0, 1, 0), caps=True)
        for sx in (-1, 1): p.bx(k, (sx*1.5-.1, 1.3, min(7.7*f, 8.29*f)), (sx*1.5+.1, 1.5, max(7.7*f, 8.29*f)), .02, 1)
        for sx in (-1, 1):                                       # (R65) stays from the wing to the bumper's wrapped ends
            x = side_x(1.42, 7.1*f)
            p.bx(k, (sx*(x-.03), 1.34, 7.1*f-.09), (sx*3.6, 1.5, 7.1*f+.09), .015, 1)
    p.bx(k, (-.7, 1.235, -8.47), (.7, 1.605, -8.33), .015, 1)    # (R65) carrier behind the front plate
    for front in (True, False):                                 # screen rubbers
        p.strip(r, screen_loop(front, .15), [(-.07, -.035), (.05, -.04), (.07, 0), (.05, .035), (-.07, .03)], (0, 0, 1), closed=True)
    for sx in (-1, 1):
        for win in WINS:
            c0 = Vector((sum(a for a, _ in win), sum(b for _, b in win))) / len(win)
            inner = [tuple(c0 + (Vector(q)-c0) * (1 - .075/max((Vector(q)-c0).length, .1))) for q in win]
            p.strip(r, [(sx*(gx(y)-.05), y, z) for z, y in inner], [(-.05, -.035), (.05, -.035), (.05, .035), (-.05, .035)], (1, 0, 0), closed=True)
        for z in (AXF, AXR):                                     # inner arch liner
            a0 = math.asin((.9-AY)/WELL)
            arc = [(sx*2.03, AY+(WELL-.03)*math.sin(a), z+(WELL-.03)*math.cos(a)) for a in np.linspace(a0, math.pi-a0, 25)]
            b = p.bm(); A = [b.verts.new(V(*q)) for q in arc]; B = [b.verts.new(V(sx*3.3, q[1], q[2])) for q in arc]
            fs = [b.faces.new((A[i], A[i+1], B[i+1], B[i])) for i in range(24)]
            b.normal_update(); ctr = V(sx*2.9, AY, z)
            for f in fs:
                if f.normal.dot(ctr - f.calc_center_median()) < 0: f.normal_flip()
            wall = b.faces.new([b.verts.new(v.co) for v in A]); wall.normal_update()
            if wall.normal.dot(V(sx, 0, 0)) < 0: wall.normal_flip()
            p._finish_faces(fs + [wall], k, smooth=True)
        p.disc_z(k, (sx*2.42, 2.13, -7.67), [(.385, .0), (.385, .06), (.34, .07)], -1, 28)
        p.disc_z(k, (sx*2.42, 2.13, -7.675), [(.311, .225), (.3, .09), (.24, .08)], -1, 32)      # (R65) dark bowl between ring and lens
        # (R65) rear lamp housing: a floor on the body's recess and four walls up to the chrome frame
        p.bx(k, (sx*2.72-.235, 1.685, 7.735), (sx*2.72+.235, 2.415, 7.8), .008, 1)
        p.strip(k, [(sx*(2.72+a), 2.05+b, 7.82) for a, b in round_poly([(-.232, -.362), (.232, -.362), (.232, .362), (-.232, .362)], .06, 3)],
                [(-.012, -.085), (.012, -.085), (.012, .085), (-.012, .085)], (0, 0, 1), closed=True)
        # wiper: spindle, arm and blade lying on the glass
        def ws(x, t): return (x, BELT+.02 + .8*t*2.6, -2.84 + .607*t*2.6 - .1*(1-(x/3.1)**2) - .05)
        x0 = -2.0 if sx < 0 else .5
        p.disc_z(k, (x0, 3.03, -2.93), [(.07, 0), (.07, .08), (.03, .1), (0, .1)], -1, 12)
        p.rod(k, [(x0, 3.03, -3.02), ws(x0+.55, .13), ws(x0+1.05, .22)], .022, 6)
        p.strip(r, [ws(x0+.1, .15), ws(x0+1.05, .22), ws(x0+1.95, .29)], [(-.02, -.03), (.02, -.03), (.02, .04), (-.02, .04)], (0, 0, 1), caps=True)
        p.bx(k, (sx*3.44, 3.24, -2.195), (sx*3.85, 3.52, -2.185), .004, 1)
        p.bx(k, (sx*3.05, .72, -3.7), (sx*3.22, .9, 3.9), .03, 1)  # sill seam
    p.bx(k, (-2.7, 3.02, -2.98), (2.7, 3.075, -2.84), .015, 1)     # cowl grille
    for i in range(26): p.bx(k, (-2.6+i*.208-.03, 3.06, -3.0), (-2.6+i*.208+.03, 3.1, -2.88), .008, 1)
    p.bx(k, (-2.5, .78, -7.2), (2.5, .95, 7.2), .04, 1)            # floor pan
    p.bx(k, (-1.1, .62, 5.0), (1.1, .9, 6.2), .1, 2)               # axle casing
    p.rod(k, [(-2.2, .8, -3.4), (-2.2, .74, 1.5)], .09, 10); p.rod(k, [(-2.2, .74, 1.5), (-2.2, .74, 3.8)], .22, 14)
    p.views = [(-38, 14), (90, 6), (142, 16)]
    p.detail = (V(-1, 3.4, -2.8), 1.2, 0, 24)
    return p


def lamp_parts():
    L = Car('Car_Lights', 'floor', texture_set='CarLamps', density_class='hand')
    for sx in (-1, 1):
        L.disc_z('CarHeadlamp', (sx*2.42, 2.13, -7.675), [(.3, .088), (.27, .122), (.2, .15), (.1, .168), (0, .174)], -1, 32)
        L.bx('CarReverse', (sx*2.72-.21, 1.735, 7.79), (sx*2.72+.21, 1.9, 7.875), .02, 2)
    A = Car('Car_Amber', 'floor', texture_set='CarLamps', density_class='hand')
    T = Car('Car_Tail', 'floor', texture_set='CarLamps', density_class='hand')
    for sx in (-1, 1):
        A.bx('CarAmberLens', (sx*2.42-.4, 1.685, -7.84), (sx*2.42+.4, 1.765, -7.68), .025, 2)
        A.bx('CarAmberLens', (sx*2.72-.21, 2.2, 7.79), (sx*2.72+.21, 2.365, 7.875), .02, 2)
        x = side_x(2.2, -7.1)
        A.bx('CarAmberLens', (sx*(x-.02), 2.1, -7.2), (sx*(x+.03), 2.22, -6.86), .015, 2)
        T.bx('CarTailLens', (sx*2.72-.21, 1.92, 7.79), (sx*2.72+.21, 2.18, 7.88), .02, 2)
    P = Car('Car_Plate', 'floor', texture_set='CarLamps', density_class='hand')
    P.box('CarPlateMetal', (1.52*STUD, .02*STUD, .46*STUD), V(0, 1.98, 7.748), bevel=.002, seg=2, rot=(0, 0, math.pi), front_surf='CarPlateFace')
    P.box('CarPlateMetal', (1.52*STUD, .02*STUD, .4*STUD), V(0, 1.42, -8.478), bevel=.002, seg=2, front_surf='CarPlateFace')
    for y, z, d in ((1.98, 7.758, 1), (1.42, -8.488, -1)):
        for sx in (-1, 1): P.screw('CarPlateMetal', V(sx*.62, y, z), tuple(V(0, 0, d)), r=.008)
    for q in (L, A, T, P): q.views = [(-20, 6), (160, 6), (90, 5)]
    L.detail = (V(2.42, 2.08, -7.9), .42, 20, 8); T.detail = (V(2.72, 2.05, 7.95), .4, 160, 8)
    P.detail = (V(0, 1.98, 7.9), .6, 180, 4); A.detail = (V(2.42, 1.74, -7.8), .5, 12, 5)
    return [L, A, T, P]


def glass():
    p = Car('Car_Glass', 'floor', texture_set='CarTrimW' if WAGON else 'CarLamps', density_class='large')
    for sx in (-1, 1):
        for win in WINS: pane(p, 'CarGlass', [(sx*(gx(y)-.05), y, z) for z, y in win], .03, (sx, 0, 0))
    pane(p, 'CarGlass', screen_loop(True, .12), .03, (0, .5, -1)); pane(p, 'CarGlass', screen_loop(False, .12), .03, (0, .5, 1))
    p.notes[''] = 'Glass material and transparency from the old part. No maps.'
    p.views = [(-38, 14), (90, 6), (142, 16)]
    return p


def interior():
    p = Car('Car_Interior', 'floor', texture_set='CarCabin' + SET, density_class='machine')
    v, d, m = 'CabinVinyl', 'CabinDash', 'CabinCarpet'
    p.bx(m, (-2.97, 1.13, -2.5), (2.97, 1.24, 4.25), .02, 1)
    p.rod(m, [(0, 1.16, -2.4), (0, 1.16, 4.2)], .36, 14)            # tunnel
    dash = round_poly([(-2.54, 2.2), (-2.1, 2.16), (-2.0, 2.3), (-2.0, 2.74), (-2.1, 2.97), (-2.62, 3.04)], .09, 3)
    p.extrude_x(d, dash, -2.96, 2.96)
    for a, b in (((-2.45, 2.86, -2.25), (-.5, 3.13, -1.86)),): p.bx(d, a, b, .08, 3)     # binnacle hood
    for x, r in ((-2.02, .19), (-1.46, .19), (-.96, .13)):
        p.disc_z('CabinChrome', (x, 2.74, -1.99), [(r+.03, 0), (r+.03, .035), (r, .04)], 1, 26)
        p.disc_z('CabinDial', (x, 2.74, -1.985), [(r, .012), (r*.5, .013), (0, .013)], 1, 26)
    p.bx('CabinChrome', (-.32, 2.54, -2.0), (.52, 2.8, -1.945), .02, 2)                 # radio
    p.bx(d, (-.2, 2.6, -1.955), (.4, 2.74, -1.935), .008, 1)
    for x in (-.25, .45): p.disc_z(d, (x, 2.67, -1.94), [(.055, 0), (.05, .07), (0, .072)], 1, 14)
    p.bx(d, (1.0, 2.36, -2.0), (2.6, 2.84, -1.955), .03, 2); p.disc_z('CabinChrome', (1.8, 2.74, -1.95), [(.05, 0), (.04, .05), (0, .05)], 1, 14)
    col = Vector((0, .5, .866))                                    # column rises toward the driver
    q = Vector((0, 0, 1)).rotation_difference(V(*col).normalized()).to_matrix().to_4x4()
    hub = V(-1.45, 3.0, -1.6)
    p.torus(d, .6*STUD, .042*STUD, hub, rot=q, seg=36, side=8)
    p.lathe(d, [(0, .02), (.13*STUD, .018), (.16*STUD, .002), (.13*STUD, -.03), (.09*STUD, -.045), (.09*STUD, -.17)][::-1], hub, rot=q, seg=20)
    m4 = Matrix.Translation(hub) @ q
    for a in (0, math.pi, -math.pi/2 if True else 0):
        e = [m4 @ Vector((r*STUD*math.cos(a), r*STUD*math.sin(a), h*STUD)) for r, h in ((.12, 0), (.35, -.03), (.58, 0))]
        p.sweep('CabinChrome', e, prof=[(-.02*STUD, -.045*STUD), (.02*STUD, -.045*STUD), (.02*STUD, .045*STUD), (-.02*STUD, .045*STUD)], ref=tuple(m4.to_3x3() @ Vector((0, 0, 1))), caps=True)
    p.rod('CabinChrome', [(-1.36, 2.78, -1.86), (-.95, 2.86, -1.78)], .025, 8)
    p.rod('CabinChrome', [(0, 1.45, -1.35), (.02, 2.0, -1.2), (.02, 2.2, -1.15)], .03, 8)
    p.lathe(d, [(0, -.025), (.022, -.018), (.026, 0), (.018, .02), (0, .024)], V(.02, 2.26, -1.13), seg=14)
    for x, w in ((-2.0, .12), (-1.45, .12), (-.95, .09)):
        p.bx(d, (x-w, 1.42, -2.3), (x+w, 1.75, -2.24), .02, 1, rot=(-.35, 0, 0)); p.rod('CabinChrome', [(x, 1.7, -2.3), (x, 2.2, -2.45)], .025, 6)
    for sx in (-1, 1):
        for z0, z1, hz in ((-2.45, .7, -.7), (.86, 3.9, 2.2)):
            p.bx(v, (sx*2.98, 1.3, z0), (sx*2.9, 2.96, z1), .03, 2)
            p.bx(v, (sx*2.92, 2.02, hz-.55), (sx*2.66, 2.16, hz+.75), .06, 3)             # armrest
            p.bx(m, (sx*2.91, 1.34, z0+.2), (sx*2.84, 1.66, z1-.2), .03, 2)               # map pocket
            p.disc_x('CabinChrome', (sx*2.88, 2.42, hz-.1), [(.09, 0), (.08, .05), (0, .055)], -sx, 16)
            p.rod('CabinChrome', [(sx*2.82, 2.42, hz-.1), (sx*2.8, 2.28, hz+.14)], .025, 8)
            p.disc_x(d, (sx*2.8, 2.28, hz+.14), [(.045, -.02), (.05, .04), (0, .1)], -sx, 12)
            p.bx('CabinChrome', (sx*2.9, 2.58, hz+.36), (sx*2.84, 2.68, hz+.72), .02, 2)
            p.bx(v, (sx*2.94, 2.92, z0+.05), (sx*2.84, 3.04, z1-.05), .03, 2)
    p.bx('CabinLining', (-2.62, 5.0, -1.2), (2.62, 5.05, 6.7 if WAGON else 3.2), .02, 1)
    for z in np.linspace(-.6, 6.3 if WAGON else 2.7, 9 if WAGON else 5): p.bx('CabinLining', (-2.6, 4.985, z-.02), (2.6, 5.0, z+.02), .006, 1)
    for sx in (-1, 1): p.bx('CabinLining', (sx*1.45-.75, 4.8, -1.3), (sx*1.45+.75, 4.86, -.85), .03, 2, rot=(.3, 0, 0))
    p.bx(d, (-.4, 4.62, -1.32), (.4, 4.82, -1.26), .04, 3); p.rod('CabinChrome', [(0, 4.98, -1.2), (0, 4.8, -1.27)], .025, 8)
    if WAGON:                                                         # load floor with rubbing strips and a rolled blanket
        p.bx(v, (-2.9, 1.24, 4.05), (2.9, 2.74, 4.22), .03, 1); p.bx(m, (-2.88, 2.69, 4.05), (2.88, 2.76, 7.2), .02, 1)
        for x in np.linspace(-2.2, 2.2, 5): p.bx('CabinChrome', (x-.04, 2.75, 4.3), (x+.04, 2.785, 7.05), .012, 1)
        p.rod(v, [(-1.9, 3.02, 5.0), (-.9, 3.03, 5.06), (.2, 3.02, 5.02)], .26, 14)
    else:
        p.bx(m, (-2.85, 2.96, 3.75), (2.85, 3.05, 4.62), .03, 2)      # rear shelf
        p.bx(v, (-2.9, 1.24, 4.05), (2.9, 2.98, 4.25), .03, 1)
    p.views = [(180, 38), (168, 62), (90, 55)]
    p.detail = (V(-1.2, 2.8, -1.95), .75, 180, 14)
    return p


def seats():
    p = Car('Car_Seats', 'floor', texture_set='CarCabin' + SET, density_class='machine')
    s, c = 'SeatVinyl', 'CabinChrome'
    def pad(o, u, n, W, H, T, pleats, side):
        """A pleated pad: o centre, u along its height, n out of the seat face."""
        b = p.bm(); nx, nh = pleats*4, 8; g = {}
        for i in range(nx+1):
            for j in range(nh+1):
                a, t = -1+2*i/nx, -1+2*j/nh
                edge = (1-abs(a)**10)**.5 * (1-abs(t)**6)**.5
                inside = min(1, max(0, (.93-abs(a))*14)) * min(1, max(0, (.78-abs(t))*6))
                pl = abs(math.cos(math.pi*pleats*a/2)) ** .5
                sag = .05 * math.exp(-((abs(a)-.5)/.24)**2) * (1-t*t)
                h = T*edge - inside*.07*(1-pl) - sag
                q = o + u*(t*H/2) + n*h
                g[i, j] = b.verts.new(V(q[0]+a*W/2, q[1], q[2]))
        fs = [b.faces.new((g[i, j], g[i+1, j], g[i+1, j+1], g[i, j+1])) for i in range(nx) for j in range(nh)]
        b.normal_update(); want = V(*n)
        if sum(f.normal.dot(want) for f in fs) < 0:
            for f in fs: f.normal_flip()
        p._finish_faces(fs, s, smooth=True)
    for zc, bz in ((-.95, -.02), (2.65, 3.62)):
        p.bx(s, (-2.8, 1.36, zc-.92), (2.8, SEAT_TOP-.16, zc+.82), .12, 3)
        pad(Vector((0, SEAT_TOP-.19, zc-.05)), Vector((0, 0, 1)), Vector((0, 1, 0)), 5.56, 1.72, .19, 14, 0)
        lean = Vector((0, .98, .2)).normalized(); n = Vector((0, lean[2], -lean[1]))
        o = Vector((0, 2.72, bz+.02)); top = 3.72 if zc < 0 else 3.6; H = (top-1.72)/lean[1]
        up, th = lean*(H/2), n*.26                       # a slab square to the lean, behind the pleats
        c0 = o - n*.26
        zy = [(c0 - up), (c0 - up + th), (c0 + up + th), (c0 + up)]
        p.extrude_x(s, round_poly([(q[2], q[1]) for q in zy], .1, 3), -2.8, 2.8)
        pad(o + n*.0, lean, n, 5.5, H*.97, .15, 14, 0)
        for sx in (-1, 1):
            p.disc_x(c, (sx*2.8, 1.75, bz-.12), [(.13, 0), (.12, .035), (0, .04)], sx, 16)
            if zc < 0: p.bx(c, (sx*2.3-.05, 1.22, zc-.8), (sx*2.3+.05, 1.37, zc+.8), .02, 1)
    p.views = [(-20, 40), (160, 35), (90, 12)]
    p.detail = (V(1.4, 2.4, -.6), .8, -10, 35)
    return p


def wheel():
    """One tyre and one wheel, centred on the axle. The outer face looks toward +X. Turn 180 degrees for the left."""
    t = Car('Car_Tyre', 'floor', texture_set='CarWheel', density_class='hand')
    R, W = 1.2, .42
    prof = [(.76, -.34), (.8, -.39), (.92, -.425), (1.03, -.41), (1.12, -.36), (1.165, -.33), (1.185, -.3)]
    for g in (-.2, -.067, .067, .2):
        prof += [(R, g-.045), (R-.035, g-.03), (R-.035, g+.03), (R, g+.045)] if abs(g) < .15 else [(R-.004, g-.045), (R-.038, g-.03), (R-.038, g+.03), (R-.004, g+.045)]
    prof += [(1.185, .3), (1.165, .33), (1.12, .36), (1.03, .41), (.985, .418), (.98, .427), (.9, .43), (.895, .422), (.8, .39), (.76, .34)]
    rot = (0, -math.pi/2, 0)
    t.lathe('Tyre', [(r*STUD, h*STUD) for r, h in prof], rot=rot, seg=44)
    t.views = [(-90, 5), (-50, 12), (0, 5)]; t.detail = (V(.4, .9, 0), .3, -70, 10)
    h = Car('Car_Hub', 'floor', texture_set='CarWheel', density_class='hand')
    st = lambda pr: [(r*STUD, d*STUD) for r, d in pr]
    h.lathe('WheelSteel', st([(.77, -.3), (.74, -.26), (.66, -.2), (.66, .12), (.58, .1), (.46, .19), (.36, .2), (.3, .14), (.16, .14)]), rot=rot, seg=32)
    h.lathe('CarChrome2', st([(.78, .31), (.82, .325), (.815, .35), (.77, .345), (.7, .29), (.655, .2), (.66, .1)]), rot=rot, seg=44)
    h.lathe('CarChrome2', st([(.31, .13), (.315, .2), (.29, .26), (.2, .3), (.19, .315), (.08, .325), (0, .325)]), rot=rot, seg=28)
    for i in range(10):
        a = TAU*i/10
        c = Vector((.115, .53*math.sin(a), .53*math.cos(a)))
        h.box('WheelDark', (.012*STUD, .2*STUD, .085*STUD), V(*c), rot=Matrix.Rotation(a, 3, 'X') @ Matrix.Rotation(-.0, 3, 'Y'), bevel=.004, seg=1)
    for i in range(5):
        a = TAU*(i+.5)/5; c = V(.2, .39*math.sin(a), .39*math.cos(a))
        h.bolt('CarChrome2', c, tuple(V(1, 0, 0)), r=.011, h=.012, washer=False)
    h.rod('Tyre', [(.12, .6, .05), (.3, .625, .05)], .02, 8)
    h.lathe('WheelDark', st([(.5, -.36), (.5, -.12), (.2, -.1), (0, -.1)]), rot=rot, seg=28)       # brake drum
    h.views = [(-90, 5), (-50, 12), (90, 5)]; h.detail = (V(.3, .4, 0), .32, -65, 10)
    return [t, h]


# ------------------------------------------------------------------ surfaces
def car_masks():
    """Shut lines drawn once on a side view (Z along, Y up) and a plan view (X across, Z along)."""
    W, H = 4096, 1024
    side = np.zeros((H, W)); sx = lambda z: (z+8.5)/17*W; sy = lambda y: H - (y-.4)/5.0*H
    def poly(a, pts, fx, fy, w):
        for (p, q), (r, s) in zip(pts, pts[1:]): draw_line(a, (fx(p), fy(q)), (fx(r), fy(s)), w)
    w = 7
    front = [(-2.56, BELT+.1), (-2.58, 2.3), (-2.6, 1.3), (-2.5, 1.06), (-2.3, 1.0), (.5, 1.0), (.72, 1.0), (.72, 5.05)]
    rear = [(.72, 1.0), (3.2, 1.0), (3.62, 1.12), (3.86, 1.6), (4.06, 2.3), (4.05, 2.6)] + ([(3.9, 2.8), (3.32, BELT+.04), (3.27, 5.05)] if WAGON else [(3.98, BELT+.1)])
    for q in (front, rear): poly(side, q, sx, sy, w)
    fl = round_poly([(5.0, 2.5), (5.5, 2.5), (5.5, 2.76), (5.0, 2.76)], .08); poly(side, fl+fl[:1], sx, sy, 5)
    top = np.zeros((2048, 1024)); tx = lambda x: (x+3.6)/7.2*1024; tz = lambda z: (z+8.5)/17*2048
    for s in (-1, 1):
        poly(top, [(s*2.82, -7.7), (s*2.95, -5), (s*2.98, -3.05)], tx, tz, 6)
        if not WAGON: poly(top, [(s*2.96, 4.95), (s*2.88, 7.7)], tx, tz, 6)
    poly(top, [(-2.98, -3.05), (2.98, -3.05)], tx, tz, 6)
    if not WAGON: poly(top, [(-2.96, 4.95), (2.96, 4.95)], tx, tz, 6)
    return to_bpy('CarSide', side, 'Non-Color'), to_bpy('CarTop', top, 'Non-Color')


def carpaint(nb, side, top, sample=(.045, .10, .22)):
    x, y, z = nb.xyz(); nx, ny, nz = nb.nrm()
    u = nb.math('DIVIDE', nb.add(nb.math('DIVIDE', y, STUD), 8.5), 17)
    v = nb.math('DIVIDE', nb.sub(nb.math('DIVIDE', z, STUD), .4), 5)
    uv = nb.n('ShaderNodeCombineXYZ', X=u, Y=v)
    a = nb.n('ShaderNodeSeparateColor', 0, Color=nb.n('ShaderNodeTexImage', 'Color', _image=side, _extension='CLIP', _interpolation='Cubic', Vector=uv))
    # Blender X is minus car X. The plan drawing is symmetric, so the sign does not matter.
    uv2 = nb.n('ShaderNodeCombineXYZ', X=nb.math('DIVIDE', nb.add(nb.math('DIVIDE', x, STUD), 3.6), 7.2), Y=nb.sub(1, u))
    b = nb.n('ShaderNodeSeparateColor', 0, Color=nb.n('ShaderNodeTexImage', 'Color', _image=top, _extension='CLIP', _interpolation='Cubic', Vector=uv2))
    up = nb.smooth(nz, .55, .75); flank = nb.smooth(nb.math('ABSOLUTE', nx), .5, .7)
    gap = nb.math('MAXIMUM', nb.mul(a, flank), nb.mul(b, up))
    Y = nb.math('DIVIDE', z, STUD)
    big, mid, fine = nb.noise(3.2, 6, .62, seed=2.1), nb.noise(17, 7, .68, seed=5.2), nb.noise(140, 4, .62, seed=8.1)
    edge = nb.edge(.007, .02, .2)
    # road film: heavy at the sills and behind each wheel, thin on the shoulders
    low = nb.smooth(nb.add(Y, nb.mul(nb.sub(mid, .5), .9)), 2.15, .85)
    dust = nb.mul(up, nb.smooth(nb.add(nb.mul(big, .6), nb.mul(mid, .4)), .36, .68, 0, .34))
    runs = nb.smooth(nb.noise(26, 6, .66, stretch=(1, 1, .07), seed=3.7), .54, .74, 0, .26)
    film = nb.math('MAXIMUM', nb.mul(low, .74), nb.math('MAXIMUM', dust, nb.mul(runs, flank)))
    crev = nb.smooth(nb.ao(.05), .82, .35, 0, .8)
    film = nb.math('MAXIMUM', film, crev)
    # stone chips and rust: arches, sills, bonnet lip
    zone = nb.math('MAXIMUM', nb.smooth(Y, 1.5, .9), nb.mul(edge, .9))
    chip = nb.smooth(nb.add(nb.mul(zone, .42), nb.mul(nb.noise(58, 6, .72, seed=11), .72)), .70, .75)
    rust = nb.mul(nb.smooth(nb.add(nb.mul(nb.smooth(Y, 1.7, .95), .3), nb.mul(nb.noise(11, 8, .7, seed=14), .85)), .69, .78), nb.smooth(Y, 2.2, 1.6))
    fade = nb.mul(up, nb.smooth(big, .3, .72, 0, .22))                                           # sun-bleached lacquer
    col = nb.mixc(fade, sample, (.42, .43, .42))
    col = nb.mixc(film, col, nb.mixc(mid, (.115, .096, .072), (.21, .18, .14)))
    col = nb.mixc(chip, col, (.17, .155, .14))
    col = nb.mixc(rust, col, nb.mixc(fine, (.16, .06, .024), (.34, .15, .06)))
    col = nb.mixc(gap, col, (.008, .008, .008))
    r = nb.add(.2, nb.mul(nb.sub(fine, .5), .05)); r = nb.mixf(fade, r, .5); r = nb.mixf(film, r, .84); r = nb.mixf(chip, r, .6); r = nb.mixf(rust, r, .92); r = nb.mixf(gap, r, .9)
    solid = nb.math('MAXIMUM', nb.math('MAXIMUM', film, fade), nb.math('MAXIMUM', nb.math('MAXIMUM', chip, rust), gap))
    nb.opaque = nb.math('MINIMUM', solid, 1.0)
    h = nb.add(nb.mul(gap, -1.1), nb.add(nb.mul(chip, -.1), nb.mul(rust, nb.mul(fine, .22))))
    # shallow press waviness keeps reflections from looking computed
    h = nb.add(h, nb.mul(nb.noise(2.6, 2, .5, seed=20), .25))
    return col, r, 0.0, h


def carchrome(nb, dull=.24):
    n, f = nb.noise(9, 7, .66, seed=1.4), nb.noise(150, 3, .6, seed=2.4); ao = nb.ao(.03)
    pit = nb.mul(nb.smooth(nb.noise(95, 4, .7, seed=6.6), .66, .74), nb.smooth(n, .46, .66))
    haze = nb.smooth(n, .4, .8, 0, dull); g = nb.smooth(ao, .8, .35, 0, .9)
    low = nb.smooth(nb.add(nb.math('DIVIDE', nb.xyz()[2], STUD), nb.mul(n, .5)), 1.7, 1.2, 0, .5)
    d = nb.math('MAXIMUM', g, low)
    col = nb.mixc(haze, (.62, .63, .63), (.36, .355, .34)); col = nb.mixc(pit, col, (.22, .105, .045)); col = nb.mixc(d, col, (.12, .10, .078))
    r = nb.mixf(haze, .13, .38); r = nb.mixf(pit, r, .85); r = nb.mixf(d, r, .78)
    m = nb.mixf(nb.math('MAXIMUM', pit, d), 1.0, .08)
    return col, r, m, nb.add(nb.mul(pit, .06), nb.mul(f, .006))


def lamp_spill(nb):
    """(R65) How much headlamp light falls on a point of the car itself: the glow on ring, grille, wing and bumper.
    Baked as an emissive mask, so it moves with the car; a real light would leave a glint on the paint with no source."""
    x, y, z = nb.xyz(); g = nb.n('ShaderNodeNewGeometry', 'Normal')
    nx, ny, nz = (nb.n('ShaderNodeSeparateXYZ', k, Vector=g) for k in 'XYZ')
    side = nb.math('SIGN', x)
    dx = nb.sub(2.42, nb.math('DIVIDE', nb.math('ABSOLUTE', x), STUD)); dz = nb.sub(2.13, nb.math('DIVIDE', z, STUD))
    dy = nb.sub(-8.08, nb.math('DIVIDE', y, STUD))
    r2 = nb.add(nb.mul(dx, dx), nb.add(nb.mul(dy, dy), nb.mul(dz, dz))); r = nb.math('SQRT', nb.math('MAXIMUM', r2, 1e-4))
    ndl = nb.math('DIVIDE', nb.add(nb.mul(nb.mul(nx, side), dx), nb.add(nb.mul(ny, dy), nb.mul(nz, dz))), r)
    e = nb.math('DIVIDE', nb.add(.25, nb.mul(.75, nb.math('MAXIMUM', ndl, 0.0))), nb.add(1.0, nb.math('DIVIDE', r2, .2)))
    return nb.mul(nb.mul(e, nb.smooth(r, 1.9, .5)), nb.smooth(nb.ao(.03), .1, .9))


def spilled(fn):
    def lit(nb, **kw):
        nb.mask = lamp_spill(nb)
        return fn(nb, **kw)
    return lit


def fluted(nb, base, ribs, rough=.12, deep=.6, lamp=None):
    """Moulded lens: prism ribs, a darker cell pattern behind and dirt in the corners.
    lamp = (x, y, half width, half height) in studs: bright in the middle, dark at the rim (R65: one flat value read as a white disc)."""
    x, y, z = nb.xyz()
    a = nb.math('PINGPONG', x, ribs); b = nb.math('PINGPONG', z, ribs*2.2)
    p = nb.math('DIVIDE', a, ribs); q = nb.math('DIVIDE', b, ribs*2.2)
    n = nb.noise(30, 5, .6); g = nb.smooth(nb.ao(.015), .85, .4, 0, .8)
    col = nb.mixc(nb.mul(p, deep), base, [c*.34 for c in base]); col = nb.mixc(nb.mul(q, .3), col, [min(1, c*1.5+.02) for c in base])
    col = nb.mixc(nb.math('MAXIMUM', g, nb.smooth(n, .55, .8, 0, .35)), col, (.10, .085, .065))
    if lamp:
        u = nb.math('DIVIDE', nb.sub(nb.math('DIVIDE', nb.math('ABSOLUTE', x), STUD), lamp[0]), lamp[2])
        v = nb.math('DIVIDE', nb.sub(nb.math('DIVIDE', z, STUD), lamp[1]), lamp[3])
        d2 = nb.add(nb.mul(u, u), nb.mul(v, v)); d = nb.math('SQRT', d2)
        core = nb.math('DIVIDE', 1.0, nb.add(1.0, nb.math('DIVIDE', d2, .13)))
        cell = nb.mul(nb.add(.45, nb.mul(p, .55)), nb.add(.7, nb.mul(q, .3)))
        nb.mask = nb.mul(nb.mul(core, cell), nb.smooth(d, 1.05, .7, .12, 1))
        col = nb.mixc(nb.smooth(d, .55, 1.0, 0, .75), col, [c*.12 for c in base])
    return col, nb.add(rough, nb.mul(n, .16)), 0.0, nb.mul(p, .35)


def black_steel(nb):
    return paint(nb, (.018, .018, .019), under=(.09, .05, .03), rough=.55, chips=.25, rust=.3, grime=.5, bare=(.12, .11, .10))


def tyre_rubber(nb):
    x, y, z = nb.xyz(); rad = nb.math('DIVIDE', nb.math('SQRT', nb.add(nb.mul(y, y), nb.mul(z, z))), STUD)
    n, f = nb.noise(24, 6, .66), nb.noise(170, 3, .6, seed=3)
    tread = nb.smooth(rad, 1.1, 1.17); wall = nb.sub(1, tread)
    col = nb.mixc(n, (.018, .018, .018), (.042, .040, .037))
    mud = nb.math('MAXIMUM', nb.smooth(nb.ao(.012), .85, .3, 0, .85), nb.mul(wall, nb.smooth(n, .44, .7, 0, .42)))
    col = nb.mixc(mud, col, (.15, .125, .095)); col = nb.mixc(nb.mul(tread, .35), col, (.08, .075, .068))
    ang = nb.math('ARCTAN2', y, z); lug = nb.math('PINGPONG', nb.math('MULTIPLY', ang, 64/TAU), .5)
    sh = nb.mul(nb.smooth(rad, 1.05, 1.09), 1); cutg = nb.mul(nb.smooth(lug, .17, .11), sh)
    col = nb.mixc(nb.mul(cutg, .75), col, (.008, .008, .008))
    ring = nb.math('PINGPONG', rad, .012)                                     # moulded concentric ribs
    band = nb.mul(nb.smooth(rad, .84, .86), nb.smooth(rad, .9, .88))
    return col, nb.mixf(mud, nb.add(.72, nb.mul(f, .12)), .93), 0.0, nb.add(nb.add(nb.mul(f, .03), nb.mul(cutg, -3.5)), nb.mul(band, nb.mul(ring, 18)))


def wheel_steel(nb, base=(.46, .46, .44)):
    return paint(nb, base, under=(.17, .09, .05), rough=.42, chips=.45, rust=.5, grime=1.0, bare=(.24, .22, .2), chip_scale=22)


PLATE = ARGS[ARGS.index('--plate') + 1] if '--plate' in ARGS else 'BWK 417'


def plate_art():
    h, w = 310, 1024
    c = np.ones((h, w, 3)) * np.array((.80, .78, .69)); n = fnoise(h, w, 1.8, 91); c *= (.86 + .14*n)[..., None]
    m = np.zeros((h, w)); t = 9
    m[14:14+t, 24:-24] = m[-14-t:-14, 24:-24] = 1; m[14:-14, 24:24+t] = m[14:-14, -24-t:-24] = 1
    c = ink(c, np.maximum(m, sans_mask(w, h, [(PLATE, w/2, h*.52, 158)])), (.03, .035, .06), .94)
    grime = sm(fnoise(h, w, 2.2, 92), .48, .85) * .6
    c = c*(1-grime[..., None]) + grime[..., None]*np.array((.17, .14, .10))
    return to_bpy('CarPlateArt', c)


def dial_art():
    s = 512; a = np.zeros((s, s))
    for i in range(31):
        t = math.radians(220 - 260*i/30); L = 40 if i % 3 == 0 else 20
        draw_line(a, (256+215*math.cos(t), 256-215*math.sin(t)), (256+(215-L)*math.cos(t), 256-(215-L)*math.sin(t)), 8 if i % 3 == 0 else 4)
    t = math.radians(205); draw_line(a, (256, 256), (256+180*math.cos(t), 256-180*math.sin(t)), 9); disc(a, 256, 256, 24)
    c = np.ones((s, s, 3)) * np.array((.012, .012, .012)); return to_bpy('CarDial', ink(c, a, (.66, .62, .48)))


def dialsurf(nb, im):
    """Dial face mapped from its own disc position: three dials share one print."""
    x, y, z = nb.xyz(); X = nb.math('DIVIDE', x, -STUD); Y = nb.math('DIVIDE', z, STUD)
    # nearest dial centre and its radius
    near1 = nb.math('LESS_THAN', X, -1.74); near3 = nb.math('GREATER_THAN', X, -1.2)
    cx = nb.add(-1.46, nb.add(nb.mul(near1, -.56), nb.mul(near3, .5))); rad = nb.sub(.19, nb.mul(near3, .06))
    u = nb.add(.5, nb.mul(nb.math('DIVIDE', nb.sub(X, cx), rad), .5)); v = nb.add(.5, nb.mul(nb.math('DIVIDE', nb.sub(Y, 2.74), rad), .5))
    col = nb.n('ShaderNodeTexImage', 'Color', _image=im, _extension='EXTEND', Vector=nb.n('ShaderNodeCombineXYZ', X=u, Y=v))
    return col, .16, 0.0, 0.0


def cabin_vinyl(nb, base, wear=.5, grain=420):
    v = nb.vor(grain, 'F1', 'Distance'); n = nb.noise(7, 7, .66); f = nb.noise(60, 5, .65, seed=3)
    ao = nb.smooth(nb.ao(.03), .9, .35, 0, .85); e = nb.edge(.01, .03, .3)
    rub = nb.smooth(nb.add(nb.mul(e, .55), nb.mul(n, .62)), .62, .88, 0, wear)
    col = nb.mixc(n, [c*.72 for c in base], base); col = nb.mixc(rub, col, [min(1, c*1.75+.03) for c in base]); col = nb.mixc(ao, col, (.022, .017, .012))
    crack = nb.mul(nb.smooth(nb.vor(75, 'DISTANCE_TO_EDGE', 'Distance'), .035, 0), nb.smooth(n, .55, .72)); col = nb.mixc(nb.mul(crack, .7), col, (.03, .022, .016))
    return col, nb.mixf(rub, nb.add(.4, nb.mul(f, .16)), .3), 0.0, nb.add(nb.mul(v, .10), nb.mul(crack, -.14))


def carpet(nb):
    f = nb.noise(420, 3, .7); n = nb.noise(6, 7, .66, seed=2); col = nb.mixc(f, (.022, .019, .016), (.085, .072, .06))
    col = nb.mixc(nb.smooth(n, .5, .76, 0, .6), col, (.13, .105, .075)); return col, .96, 0.0, nb.mul(f, .3)


def lining(nb):
    f = nb.noise(300, 3, .6); n = nb.noise(4, 6, .6); dots = nb.smooth(nb.vor(330, 'F1', 'Distance', rnd=.05), .2, .1)
    col = nb.mixc(n, (.40, .36, .27), (.52, .48, .38)); col = nb.mixc(nb.mul(dots, .5), col, (.2, .17, .12)); return col, .88, 0.0, nb.add(nb.mul(dots, -.1), nb.mul(f, .04))


SPILL = dict(emissive=1.2, tint=(1, .9, .74))
# UV share per surface: faces nobody sees get less of the atlas.
SURF_W = {'CarChromeRing': 2.5, 'CarBlack': .55, 'CabinCarpet': .6, 'CabinLining': .7, 'WheelDark': .6, 'CarGlass': .15}


def car_specs():
    side, top = car_masks(); plate, dial = plate_art(), dial_art()
    return {
        'CarPaint': (carpaint, dict(side=side, top=top)), 'CarChrome': surface(spilled(carchrome), **SPILL), 'CarChromeRing': surface(spilled(carchrome), **SPILL), 'CarChrome2': (carchrome, dict(dull=.6)),
        'CarBlack': surface(spilled(black_steel), **SPILL), 'CarRubber': surface(spilled(rubber), base=(.022, .022, .022), **SPILL),
        'CarHeadlamp': surface(fluted, base=(.80, .80, .74), ribs=.0085, deep=.35, lamp=(2.42, 2.13, .3, .3), emissive=2.4, tint=(1, .9, .74)),
        'CarReverse': surface(fluted, base=(.66, .66, .62), ribs=.005),
        'CarAmberLens': (fluted, dict(base=(.62, .22, .025), ribs=.0045)), 'CarTailLens': surface(fluted, base=(.42, .014, .01), ribs=.0065, lamp=(2.72, 2.05, .27, .17), emissive=1.8, tint=(1, .16, .1)),
        'CarPlateMetal': (metal, dict(base=(.5, .5, .48), rough=.45)), 'CarPlateFace': (imagesurf, dict(im=plate, gloss=.42, grime=.7)),
        'CarGlass': (flat, dict(c=(.10, .12, .125), rough=.08)),
        'Tyre': (tyre_rubber, {}), 'WheelSteel': (wheel_steel, {}), 'WheelDark': (black_steel, {}),
        'CabinVinyl': (cabin_vinyl, dict(base=(.15, .092, .056))), 'SeatVinyl': (cabin_vinyl, dict(base=(.21, .112, .06), wear=.75)),
        'CabinDash': (cabin_vinyl, dict(base=(.030, .027, .025), wear=.35, grain=520)), 'CabinCarpet': (carpet, {}),
        'CabinChrome': (carchrome, dict(dull=.55)), 'CabinDial': (dialsurf, dict(im=dial)), 'CabinLining': (lining, {}),
    }


CAR_RES = {'CarBody': (4096, 2048), 'CarTrim': (2048, 1024), 'CarLamps': (2048, 1024), 'CarCabin': (4096, 2048), 'CarWheel': (2048, 1024)}
CAR_RES.update({k + 'W': CAR_RES[k] for k in ('CarBody', 'CarTrim', 'CarCabin')})


def wheel_matrix(side, z):
    """The shared wheel faces +X. Left wheels are turned about the vertical axis."""
    return Matrix.Translation(V(side*2.9, AY, z)) @ (Matrix.Identity(4) if side > 0 else Matrix.Rotation(math.pi, 4, 'Z'))


SHOTS_ALL = [('front34', (-13, 5.5, -17), (0, 2.5, -.5), 50), ('rear34', (13, 5, 17.5), (0, 2.5, .5), 50), ('side', (24, 3.2, 0), (0, 2.6, 0), 50),
         ('nose', (-4.2, 3.6, -13.6), (-1.3, 2.0, -7.6), 50), ('wheel', (8.6, 2.6, -8.6), (3.2, 1.7, -5.2), 50), ('cabin', (1.2, 4.3, .2), (-1.1, 2.5, -2.4), 22), ('seats', (.9, 4.6, -1.9), (-.2, 2.2, 1.2), 20), ('dash', (-1.2, 3.9, .1), (-.6, 2.6, -2.2), 24)]


CLOSE = [('lampF', (-4.0, 2.9, -11.2), (-2.3, 2.0, -7.9), 50), ('frontlow', (-1.2, 1.1, -12.4), (-.9, 1.6, -8), 35), ('noseside', (-7.2, 2.4, -8.6), (-3.0, 1.7, -7.7), 50),
         ('lampR', (4.6, 2.9, 10.8), (2.5, 2.0, 7.9), 50), ('rearlow', (1.0, 1.1, 12.2), (.8, 1.6, 7.9), 35), ('rearside', (7.2, 2.4, 8.6), (3.0, 1.7, 7.5), 50)]
SHOTS = SHOTS_ALL[-3:] if "--only" in ARGS else SHOTS_ALL


def assembled(props, shots=SHOTS, clay=False, wheels=(AXF, AXR), sheet='assembled.png', size=(900, 560)):
    """Render every part in place. clay=True uses plain materials straight from the surface names, with no bake."""
    names = {s for p in props for q in p.slots.values() for s in q}
    if clay:
        global SURFMAT, MATNB
        look = {'Chrome': ((.6, .6, .6), .15, 1), 'Paint': ((.045, .10, .22), .25, 0), 'Head': ((.9, .9, .85), .1, 0), 'Amber': ((.7, .25, .02), .2, 0), 'Tail': ((.45, .01, .01), .2, 0),
                'Vinyl': ((.2, .11, .06), .5, 0), 'Lining': ((.5, .45, .35), .9, 0), 'Plate': ((.8, .78, .7), .5, 0), 'Steel': ((.45, .45, .44), .4, .6), 'White': ((.62, .62, .58), .4, 0), 'Alu': ((.5, .5, .5), .4, .8), 'Lens': ((.8, .75, .6), .2, 0)}
        SURFMAT = {}
        for s in names:
            m = bpy.data.materials.new('S_'+s); bs = m.node_tree.nodes['Principled BSDF']
            c, r, me = next((v for k, v in look.items() if k in s), ((.025, .025, .027), .6, 0))
            bs.inputs['Base Color'].default_value = (*c, 1); bs.inputs['Roughness'].default_value = r; bs.inputs['Metallic'].default_value = me
            SURFMAT[s] = type('M', (), {'mat': m})()
        groups = {p.name: finish_prop(p, SCN.collection, legacy_glass=False) for p in props}
    else:
        groups = {}
        with open(os.path.join(OUT, 'manifest.json'), encoding='utf-8') as f: man = json.load(f)
        bpy.ops.import_scene.fbx(filepath=os.path.join(OUT, man['kit']+'.fbx'), use_custom_normals=True, use_image_search=False)
        mats = {n: atlas_material(n) for n in man['texture_sets']}
        for m in man['meshes']:
            o = SCN.objects[m['name']]; o.data.transform(Matrix.Scale(STUD, 4) @ o.matrix_world); o.matrix_world = Matrix.Identity(4)
            o.data.uv_layers[0].name = 'Atlas'; o.data.materials.clear(); o.data.materials.append(mats[m['texture_set']])
            groups.setdefault(m['prop'], []).append(o)
    tris = {n: sum(len(f.vertices)-2 for o in g for f in o.data.polygons) for n, g in groups.items()}
    log('tris', tris, 'one of each', sum(tris.values()))
    g = bpy.data.materials.new('Glass'); bs = g.node_tree.nodes['Principled BSDF']
    bs.inputs['Base Color'].default_value = (.03, .045, .045, 1); bs.inputs['Roughness'].default_value = .04; bs.inputs['Alpha'].default_value = .38
    g.surface_render_method = 'BLENDED'
    for n, objs in groups.items():
        for o in objs:
            if n.endswith('_Glass'): o.data.materials.clear(); o.data.materials.append(g)
            else:
                for m in o.data.materials: m.use_backface_culling = True
            if n in ('Car_Tyre', 'Car_Hub'):
                for z in wheels:
                    for s in (-1, 1):
                        c = o.copy(); SCN.collection.objects.link(c); c.matrix_world = wheel_matrix(s, z)
                o.hide_render = True
    sc = SCN; sc.render.engine = 'BLENDER_EEVEE'; sc.eevee.taa_render_samples = 16
    sc.eevee.use_raytracing = not clay
    sc.view_settings.view_transform = 'AgX'; sc.render.resolution_x, sc.render.resolution_y = size
    sc.world = bpy.data.worlds.new('Dusk'); nt = sc.world.node_tree
    tc = nt.nodes.new('ShaderNodeTexCoord'); sep = nt.nodes.new('ShaderNodeSeparateXYZ'); ramp = nt.nodes.new('ShaderNodeValToRGB')
    nt.links.new(tc.outputs['Generated'], sep.inputs[0]); nt.links.new(sep.outputs[2], ramp.inputs[0]); nt.links.new(ramp.outputs[0], nt.nodes['Background'].inputs['Color'])
    e = ramp.color_ramp.elements; e[0].position, e[0].color = .0, (.05, .048, .045, 1); e[1].position, e[1].color = .05, (.62, .52, .42, 1)
    k = e.new(.6); k.color = (.16, .24, .36, 1)
    nt.nodes['Background'].inputs['Strength'].default_value = 1.6
    sun = bpy.data.objects.new('Sun', bpy.data.lights.new('Sun', 'SUN')); sun.data.energy = 2.6; sun.data.angle = .05; sun.data.color = (1, .82, .62); sun.rotation_euler = (.95, .1, 2.45); sc.collection.objects.link(sun)
    me = bpy.data.meshes.new('ground'); me.from_pydata([(-30, -30, 0), (30, -30, 0), (30, 30, 0), (-30, 30, 0)], [], [(0, 1, 2, 3)]); gr = bpy.data.objects.new('ground', me); sc.collection.objects.link(gr)
    gm = bpy.data.materials.new('road'); gm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.055, .053, .05, 1); gm.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = .8; me.materials.append(gm)
    cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); cam.data.clip_start = .02; sc.collection.objects.link(cam); sc.camera = cam
    W, H = size; rows = (len(shots)+1)//2; out = np.zeros((rows*H, 2*W, 3), np.float32)
    for i, (label, at, to, lens_) in enumerate(shots):
        cam.location = V(*at); cam.data.lens = lens_
        cam.rotation_euler = (V(*to)-V(*at)).to_track_quat('-Z', 'Y').to_euler()
        sc.render.filepath = os.path.join(PREV, 'asm_'+label+'.png'); bpy.ops.render.render(write_still=True)
        out[(i//2)*H:(i//2+1)*H, (i % 2)*W:(i % 2+1)*W] = from_file(sc.render.filepath)[:, :, :3]
    to_bpy('Assembled', out, save=os.path.join(OUT, sheet)); log('ASSEMBLED', sheet)


def gaps(props, limit=.02):
    """(R65) Every loose piece must touch a neighbour that hangs on the body. Prints each group that does not, with its distance in studs."""
    from mathutils.bvhtree import BVHTree
    global SURFMAT
    SURFMAT = {n: type('M', (), {'mat': bpy.data.materials.new(n)})() for n in {s for p in props for q in p.slots.values() for s in q}}
    isl = []
    for p in props:
        for o in finish_prop(p, SCN.collection, legacy_glass=False):
            b = bmesh.new(); b.from_mesh(o.data); b.transform(o.matrix_world); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-6); b.verts.ensure_lookup_table(); seen = set()
            for v0 in b.verts:
                if v0.index in seen: continue
                stack, vs, fs = [v0], {}, set(); seen.add(v0.index)
                while stack:
                    v = stack.pop(); vs[v] = len(vs); fs.update(v.link_faces)
                    for e in v.link_edges:
                        w = e.other_vert(v)
                        if w.index not in seen: seen.add(w.index); stack.append(w)
                if not fs: continue
                co = np.array([v.co for v in vs]) / STUD; F = [[vs[v] for v in f.verts] for f in fs]
                pts = np.concatenate([co, [np.mean(co[f], 0) for f in F], [(co[f[i-1]] + co[f[i]]) / 2 for f in F for i in range(len(f))]])
                isl.append((p.name, co.min(0), co.max(0), BVHTree.FromPolygons(co.tolist(), F), pts))
            b.free()
    root = list(range(len(isl))); near = {}
    def find(i):
        while root[i] != i: i = root[i]
        return i
    for i, A in enumerate(isl):
        for j in range(i):
            B = isl[j]
            if (np.maximum(A[1], B[1]) - np.minimum(A[2], B[2])).max() > .3: continue
            if A[3].overlap(B[3]): d = 0.0
            else:
                d = 9.0
                for P, Q in ((A, B), (B, A)):
                    q = P[4][((P[4] > Q[1] - .3) & (P[4] < Q[2] + .3)).all(1)]
                    for c in q[::max(1, len(q)//4000)]: d = min(d, Q[3].find_nearest(c.tolist(), d + 1e-6)[3] or d if Q[3].find_nearest(c.tolist(), d + 1e-6)[0] is not None else d)
            for a, b in ((i, j), (j, i)): near[a] = min(near.get(a, 9), d)
            if d <= limit: root[find(i)] = find(j)
    size = lambda k: float(np.prod(isl[k][2] - isl[k][1] + .01))
    main_ = find(max((k for k in range(len(isl)) if isl[k][0] == 'Car_Body'), key=size)); bad = {}
    for k in range(len(isl)):
        if find(k) != main_: bad.setdefault(find(k), []).append(k)
    print('GAPS', len(isl), 'pieces,', len(bad), 'groups that do not reach the body within', limit, 'stud')
    for g in bad.values():
        k = max(g, key=size); c = (isl[k][1] + isl[k][2]) / 2
        print('GAP', isl[k][0], 'pieces', len(g), 'at X %.2f Y %.2f Z %.2f' % (-c[0], c[2], c[1]), 'size', np.round(isl[k][2]-isl[k][1], 2).tolist(), 'nearest %.3f' % min(near.get(q, 9) for q in g))


def main():
    if '--plate' in ARGS:                       # one small set per number: same unwrap, only the colour map differs
        q = lamp_parts()[3]; q.texture_set = 'CarPlate'
        return run_kit('YardPlate', [q], car_specs(), resolutions={'CarPlate': (1024, 512)})
    props = [body(), chrome(), trim(), *lamp_parts(), glass(), interior(), seats(), *wheel()]
    if WAGON and '--clay' not in ARGS: props = [body(), chrome(), trim(), glass(), interior()]
    if '--only' in ARGS:
        want = ARGS[ARGS.index('--only') + 1].split(','); props = [p for p in props if p.name in want]
    if '--gaps' in ARGS: return gaps([p for p in props if p.name not in ('Car_Tyre', 'Car_Hub', 'Car_Seats', 'Car_Interior')])
    if '--front' in ARGS: return assembled(props, shots=CLOSE, clay=True, sheet='close.png', size=(760, 480))
    if '--clay' in ARGS: return assembled(props, clay=True, sheet='clay.png', size=(640, 400))
    if '--assembled' in ARGS: return assembled(props)
    if '--review-only' in ARGS: return review_export('YardCar', props)
    kit = run_kit('YardWagon' if WAGON else ('YardBody' if 'Car_Body' in ARGS else 'YardCabin') if '--only' in ARGS else 'YardCar', props, car_specs(), resolutions=CAR_RES)
    return kit


if not os.environ.get('BW_NOMAIN'):
    main()
