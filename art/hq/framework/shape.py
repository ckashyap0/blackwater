def surface(fn, *, emissive=None, tint=(1, 1, 1), clear=None, **kwargs):
    """A regular shader with optional Roblox settings. Tint is a unit RGB triple."""
    settings = {}
    if emissive is not None:
        if not math.isfinite(emissive) or emissive <= 0 or len(tint) != 3 or not all(0 <= c <= 1 for c in tint):
            raise ValueError('Expected positive emission and three tint channels in [0, 1]')
        settings.update(EmissiveStrength=emissive, EmissiveTint=list(tint))
    if clear is not None:
        if not 0 < clear <= 1:
            raise ValueError('Expected transparency in (0, 1]')
        settings.update(Transparency=clear, CastShadow=False, DoubleSided=False)
    return fn, kwargs, settings


def build_surface(name, spec):
    nb = NB('S_' + name); fn, kw = spec[:2]
    nb.roblox = spec[2] if len(spec) == 3 else {}
    col, rr, met, h = fn(nb, **kw)
    em = nb.N.new('ShaderNodeEmission'); out = nb.N.new('ShaderNodeOutputMaterial'); out.target = 'CYCLES'
    nb.Lk.new(em.outputs[0], out.inputs['Surface'])
    def sock(v):
        if hasattr(v, 'is_output'): return v
        nd = nb.N.new('ShaderNodeValue'); nd.outputs[0].default_value = float(v); return nd.outputs[0]
    hv = nb.add(.5, nb.mul(sock(h), .1))               # height: 0.5 + mm/10
    tgt = nb.N.new('ShaderNodeTexImage'); nb.N.active = tgt; nb.tgt = tgt
    nb.mat['passes'] = 1
    nb.mat_sockets = {'color': sock(col), 'rough': sock(rr), 'metal': sock(met), 'height': hv}
    if getattr(nb, 'mask', None) is not None: nb.mat_sockets['mask'] = sock(nb.mask)      # the surface draws its own glow (R65)
    return nb

# ====================================================================== shape helpers
def chamfer(poly, c):
    """Cut every corner of a closed 2D polygon by c (a two-point chamfer)."""
    out = []; n = len(poly)
    for i in range(n):
        p = Vector(poly[i]); a = Vector(poly[i - 1]); b = Vector(poly[(i + 1) % n])
        da, db = (a - p), (b - p)
        ca = min(c, da.length * .45); cb = min(c, db.length * .45)
        out.append(tuple(p + da.normalized() * ca)); out.append(tuple(p + db.normalized() * cb))
    return out

def roundrect(w, h, r, n=5):
    pts = []
    for cx, cz, a0 in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        for k in range(n + 1):
            a = math.radians(a0 + 90 * k / n); pts.append((cx + r * math.cos(a), cz + r * math.sin(a)))
    return pts

def prof_yz_alongX(poly):
    """Section given as (y, z) points for a sweep along +X (sweep maps a -> -y, c -> -z)."""
    return [(-y, -z) for (y, z) in poly]

def prof_xz_alongY(poly):
    """Section given as (x, z) points for a sweep along +Y (sweep maps a -> x, c -> -z)."""
    return [(x, -z) for (x, z) in poly]

def plate_y(p, surf, outline_xz, y_front, y_back, front_surf=None, bevel_pts=None):
    """A flat plate whose outline lies in XZ, front face at y_front (more negative), back at y_back."""
    fs = p.sweep(surf, [(0, y_front, 0), (0, y_back, 0)], prof=prof_xz_alongY(outline_xz), caps=True,
                 ref=(0, 0, 1))
    if front_surf:
        fr = [f for f in fs if f.is_valid and f.normal.y < -.9]
        p._finish_faces(fr, front_surf, 'planar')
    return fs

def rect_frame(p, surf, w, h, prof, y0=0.0, zc=0.0):
    """Mitred rectangular frame in the XZ plane. prof: [(d_in, y)] closed section, d_in = inset from the outer edge."""
    b = p.bm(); corners = [(-w / 2, h / 2, 1, -1), (w / 2, h / 2, -1, -1), (w / 2, -h / 2, -1, 1), (-w / 2, -h / 2, 1, 1)]
    area = sum(prof[i][0] * prof[(i + 1) % len(prof)][1] - prof[(i + 1) % len(prof)][0] * prof[i][1] for i in range(len(prof)))
    if area < 0: prof = list(reversed(prof))
    rings = [[b.verts.new((cx + sx * d, y0 + y, zc + cz + sz * d)) for d, y in prof] for cx, cz, sx, sz in corners]
    faces = []; k = len(prof)
    for i in range(4):
        A, B = rings[i], rings[(i + 1) % 4]
        for j in range(k):
            faces.append(b.faces.new((A[j], A[(j + 1) % k], B[(j + 1) % k], B[j])))
    b.normal_update()
    cen = Vector((0, y0, zc))
    for f in faces:
        c = f.calc_center_median(); f.smooth = True
    p._finish_faces(faces, surf)
    return faces

def slab_hole(p, surf, w, h, t, hole, pos=(0, 0, 0), bevel=.003):
    """A slab w (X) x h (Z) x t (Y) with a rectangular hole (x0, z0, x1, z1), local origin at its centre."""
    b = p.bm(); x0, z0, x1, z1 = hole
    O = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]
    I = [(x0, z0), (x1, z0), (x1, z1), (x0, z1)]
    fo = [b.verts.new((x, -t / 2, z)) for x, z in O]; bo = [b.verts.new((x, t / 2, z)) for x, z in O]
    fi = [b.verts.new((x, -t / 2, z)) for x, z in I]; bi = [b.verts.new((x, t / 2, z)) for x, z in I]
    faces = []
    for i in range(4):
        j = (i + 1) % 4
        faces.append(b.faces.new((fo[i], fo[j], fi[j], fi[i])))          # front ring
        faces.append(b.faces.new((bo[j], bo[i], bi[i], bi[j])))          # back ring
        faces.append(b.faces.new((fo[j], fo[i], bo[i], bo[j])))          # outer side
        faces.append(b.faces.new((fi[i], fi[j], bi[j], bi[i])))          # hole reveal
    b.normal_update()
    vs = fo + bo + fi + bi
    for f in faces:
        c = f.calc_center_median()
        if abs(c.y) < t / 2 - 1e-6:   # side faces: outward from the slab body
            inner = x0 - 1e-6 <= c.x <= x1 + 1e-6 and z0 - 1e-6 <= c.z <= z1 + 1e-6
            out = Vector((c.x, 0, c.z)) - Vector(((x0 + x1) / 2, 0, (z0 + z1) / 2)) if inner else Vector((c.x, 0, c.z))
            want = -out if inner else out
        else:
            want = Vector((0, 1 if c.y > 0 else -1, 0))
        if f.normal.dot(want) < 0: f.normal_flip()
    b.normal_update()
    if bevel:
        # The four coplanar spokes of each ring are construction edges.
        # Bevelling them cuts diagonal grooves from the opening to the corners.
        es = [e for e in {e for v in vs for e in v.link_edges} if e.calc_face_angle() > .001]
        res = bmesh.ops.bevel(b, geom=es, offset=bevel, segments=2, affect='EDGES', profile=.5, clamp_overlap=True)
        vs = list({v for f in res['faces'] for v in f.verts} | {v for v in vs if v.is_valid})
        faces = list({f for v in vs for f in v.link_faces})
    b.normal_update()
    # Exact plane normals on both rings, independent of the area of adjacent bevels.
    for f in faces: f.smooth = abs(f.normal.y) < .99999
    p._xf([v for v in vs if v.is_valid], pos, (0, 0, 0))
    b.normal_update()
    p._finish_faces(faces, surf)
    return faces

def runs_under(p, surf, pts, normal_y=-1, w=.018, h=.09, off=.0006):
    """Rust runs hanging below bolt heads on a wall facing -Y (normal_y=-1) at points (x, y, z)."""
    for (x, y, z) in pts:
        rr = random.Random(int(x * 1000 + z * 777))
        hh = h * rr.uniform(.6, 1.3)
        p.decal(surf, w * rr.uniform(.8, 1.3), hh, (x + rr.uniform(-.003, .003), y, z - hh / 2 + .004), off=off)

def runs_on_x(p, surf, pts, sgn, w=.016, h=.06):
    """Runs on a face whose normal is +-X (flange faces): decal quads rotated to face sgn*X."""
    rot = (0, 0, -math.pi / 2 if sgn > 0 else math.pi / 2)
    for (x, y, z) in pts:
        rr = random.Random(int(y * 1000 + z * 777)); hh = h * rr.uniform(.6, 1.2)
        p.decal(surf, w, hh, (x, y, z - hh / 2 + .004), rot=rot)



def loft(p, surf, rings, design=None):
    """Quads between consecutive closed rings (equal point counts). Rings counter-clockwise seen from the
    direction of travel's end give outward normals."""
    b = p.bm(); vr = [[b.verts.new(Vector(v)) for v in rg] for rg in rings]
    faces = []; k = len(rings[0])
    for A, B in zip(vr, vr[1:]):
        for j in range(k):
            j2 = (j + 1) % k; faces.append(b.faces.new((A[j], A[j2], B[j2], B[j])))
    for f in faces: f.smooth = True
    b.normal_update(); p._finish_faces(faces, surf, design); return faces


def paper_sheet(p, stock, print_surf, w, h, pos, *, curl=.002, corner=.012, angle=0,
                thickness=.00018, grid=(10, 14)):
    """Printed sheet facing -Y. Top is clamped flat. Lower right corner lifts toward viewer."""
    def offset(x, z):
        u, v = x / w + .5, .5 - z / h
        dogear = max(0, (u + v - 1.72) / .28)
        return -curl * v*v * (.6 + .4*math.cos(5*u)) - corner * dogear**2
    front = p.quad(print_surf, w, h, pos, (0, angle, 0), grid=grid, bend=offset)
    b = p.bm()
    back = {v: b.verts.new(v.co + Vector((0, thickness, 0))) for v in {v for f in front for v in f.verts}}
    edges = [(l.vert, l.link_loop_next.vert) for f in front for l in f.loops if l.edge.is_boundary]
    faces = [b.faces.new([back[v] for v in reversed(list(f.verts))]) for f in front]
    faces.extend(b.faces.new((v, u, back[u], back[v])) for u, v in edges)
    b.normal_update()
    p._finish_faces(faces, stock, smooth=True)
    return front
