# ====================================================================== geometry builder (metres)
def rotm(rot):
    if isinstance(rot, Matrix): return rot.to_4x4()
    return Matrix.Rotation(rot[2], 4, 'Z') @ Matrix.Rotation(rot[1], 4, 'Y') @ Matrix.Rotation(rot[0], 4, 'X')

AXM = {'Z': Matrix.Identity(4), 'X': Matrix.Rotation(math.pi / 2, 4, 'Y'), 'Y': Matrix.Rotation(-math.pi / 2, 4, 'X')}

class Prop:
    """One prop = one opaque bmesh (material slots = surface names, baked later into the atlas)
    plus optional glass bmesh plus optional extra named parts (moving / lit pieces)."""
    def __init__(self, name, kind='floor', weight=1.0, front='-Z', *,
                 texture_set=None, density_class='hand', soft=False):
        self.name = name; self.kind = kind; self.weight = weight; self.front = front
        self.texture_set = texture_set
        self.density_class = density_class
        self.soft = soft
        self.hang = None             # local Blender metres, relative to the shared prop origin
        self.detail = None           # (target, frame width in metres, azimuth, elevation)
        self.tri_limit = None        # exclusive, across all submeshes
        self.parts = {}            # suffix -> bmesh ('' = main, '_Glass', '_Lamp' ...)
        self.slots = {}            # suffix -> [surface names]
        self.notes = {}            # suffix -> text for the manifest
        self.cur = ''
        self.glass_kind = {}       # suffix -> key in GLASSMAT
        self.glass_uv = {}         # suffix -> fn(co) -> (u, v) for the glass texture
    def bm(self, suffix=None):
        s = self.cur if suffix is None else suffix
        if s not in self.parts:
            b = bmesh.new(); b.loops.layers.uv.new('Atlas'); b.loops.layers.uv.new('Design')
            self.parts[s] = b; self.slots[s] = []
        return self.parts[s]
    def part(self, suffix, note=None):
        self.cur = suffix; self.bm()
        if note: self.notes[suffix] = note
        return self
    def main(self): self.cur = ''; return self
    def _mat(self, surf):
        sl = self.slots[self.cur]
        if surf not in sl: sl.append(surf)
        return sl.index(surf)
    def _finish_faces(self, faces, surf, design=None, smooth=None):
        b = self.bm(); mi = self._mat(surf); duv = b.loops.layers.uv['Design']
        for f in faces:
            f.material_index = mi
            if smooth is not None: f.smooth = smooth
        if design == 'planar':
            for f in faces: self._planar(f, duv)
        elif callable(design):
            for f in faces:
                for l in f.loops: l[duv].uv = design(l.vert.co)
        else:
            for f in faces:
                for l in f.loops:
                    c = l.vert.co; l[duv].uv = (c.x + c.z * .37, c.y + c.z * .61)
        return faces
    def _planar(self, f, duv):
        n = f.normal; ax = max(range(3), key=lambda i: abs(n[i]))
        pts = [((l.vert.co.y, l.vert.co.z) if ax == 0 else (l.vert.co.x, l.vert.co.z) if ax == 1 else (l.vert.co.x, l.vert.co.y)) for l in f.loops]
        us = [p[0] for p in pts]; vs = [p[1] for p in pts]
        u0, u1, v0, v1 = min(us), max(us), min(vs), max(vs)
        flip = (ax == 1 and n[1] > 0) or (ax == 0 and n[0] < 0)
        for l, (u, v) in zip(f.loops, pts):
            uu = (u - u0) / max(u1 - u0, 1e-6); vv = (v - v0) / max(v1 - v0, 1e-6)
            l[duv].uv = ((1 - uu) if flip else uu, vv)
    def _xf(self, verts, pos, rot):
        bmesh.ops.transform(self.bm(), matrix=Matrix.Translation(Vector(pos)) @ rotm(rot), verts=verts)

    # ---------------------------------------------------------------- primitives
    def box(self, surf, size, pos, rot=(0, 0, 0), bevel=.004, seg=2, design=None, front_surf=None, cull=()):
        """Chamfered box. front_surf: different surface on the -Y face (with design UV 0..1)."""
        b = self.bm(); sx, sy, sz = size
        r = bmesh.ops.create_cube(b, size=1.0); vs = r['verts']
        bmesh.ops.scale(b, vec=Vector((sx, sy, sz)), verts=vs)
        cf = {f for v in vs for f in v.link_faces}
        for f in cf: f.normal_update()
        fr = [f for f in cf if f.normal.y < -.9]
        bev = []
        if bevel > 0:
            bevel = min(bevel, min(size) * .45)
            es = list({e for v in vs for e in v.link_edges})
            res = bmesh.ops.bevel(b, geom=es, offset=bevel, segments=seg, affect='EDGES', profile=.5, clamp_overlap=True)
            bev = res['faces']
        vs = list({v for f in bev for v in f.verts} | {v for v in vs if v.is_valid})
        faces = list({f for v in vs for f in v.link_faces})
        for f in faces: f.smooth = True
        b.normal_update()
        kill = [f for f in faces if any(f.normal.dot(Vector(c)) > .99 for c in cull)]
        if kill: bmesh.ops.delete(b, geom=kill, context='FACES'); faces = [f for f in faces if f.is_valid]
        # the front face after the bevel (bevel can replace the original face): flat, facing -Y, on the -Y side
        fr = [f for f in faces if f.normal.y < -.99 and f.calc_center_median().y < -sy / 2 + 1e-5]
        self._xf([v for v in vs if v.is_valid], pos, rot)
        b.normal_update()
        frf = [f for f in fr if f.is_valid]
        self._finish_faces([f for f in faces if f not in frf or not front_surf], surf, design)
        if front_surf and frf: self._finish_faces(frf, front_surf, 'planar')
        return faces

    def cyl(self, surf, r, h, pos, axis='Z', rot=(0, 0, 0), seg=24, r2=None, bevel=.003, caps=True, cap_surf=None, design=None):
        b = self.bm()
        res = bmesh.ops.create_cone(b, cap_ends=caps, cap_tris=False, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=h)
        vs = res['verts']
        if bevel > 0 and caps:
            rim = [e for e in {e for v in vs for e in v.link_edges} if len(e.link_faces) == 2 and abs(e.link_faces[0].normal.dot(e.link_faces[1].normal)) < .5]
            if rim:
                rb = bmesh.ops.bevel(b, geom=rim, offset=min(bevel, r * .4, h * .4), segments=2, affect='EDGES', profile=.5, clamp_overlap=True)
                vs = list({v for f in rb['faces'] for v in f.verts} | {v for v in vs if v.is_valid})
        vs = [v for v in vs if v.is_valid]
        faces = list({f for v in vs for f in v.link_faces})
        for f in faces: f.smooth = len(f.verts) == 4
        bmesh.ops.transform(b, matrix=Matrix.Translation(Vector(pos)) @ rotm(rot) @ AXM[axis], verts=vs)
        b.normal_update()
        capf = [f for f in faces if len(f.verts) > 4]
        side = [f for f in faces if len(f.verts) <= 4]
        self._finish_faces(side, surf, design)
        if capf: self._finish_faces(capf, cap_surf or surf, 'planar' if cap_surf else design)
        return faces

    def lathe(self, surf, prof, pos=(0, 0, 0), axis='Z', rot=(0, 0, 0), seg=32, design=None, a0=0, a1=TAU):
        """Revolve [(r, z)] (bottom to top) about local Z. r == 0 makes a pole."""
        b = self.bm(); full = abs(a1 - a0 - TAU) < 1e-6
        n = seg if full else seg + 1
        rings = []
        for (r, z) in prof:
            if r < 1e-7: rings.append([b.verts.new((0, 0, z))])
            else: rings.append([b.verts.new((r * math.cos(a0 + (a1 - a0) * i / seg), r * math.sin(a0 + (a1 - a0) * i / seg), z)) for i in range(n)])
        faces = []
        for A, B in zip(rings, rings[1:]):
            m = seg if full else seg
            for i in range(m):
                j = (i + 1) % n
                if len(A) == 1 and len(B) == 1: continue
                if len(A) == 1: fv = (A[0], B[j], B[i])
                elif len(B) == 1: fv = (A[i], A[j], B[0])
                else: fv = (A[i], A[j], B[j], B[i])
                try: faces.append(b.faces.new(fv))
                except ValueError: pass
        vs = [v for R in rings for v in R]
        for f in faces: f.smooth = True
        bmesh.ops.transform(b, matrix=Matrix.Translation(Vector(pos)) @ rotm(rot) @ AXM[axis], verts=vs)
        b.normal_update()
        self._finish_faces(faces, surf, design)
        return faces

    def sweep(self, surf, pts, radius=.01, seg=16, caps=True, closed=False, prof=None, design=None, miter=False,
              ref=None, lips=None, cap_surf=None):
        """Tube (or any closed 2D profile [(a, c)]) along a polyline, parallel-transport frames.
        surf / design may be lists (one per path segment). miter: keep the section width through corners.
        lips=(r_in, depth): open pipe ends with a wall thickness instead of caps (round profiles only)."""
        b = self.bm(); pts = [Vector(p) for p in pts]; n = len(pts)
        prof = list(prof) if prof else [(radius * math.cos(TAU * i / seg), radius * math.sin(TAU * i / seg)) for i in range(seg)]
        area = sum(prof[i][0] * prof[(i + 1) % len(prof)][1] - prof[(i + 1) % len(prof)][0] * prof[i][1] for i in range(len(prof)))
        if area < 0: prof.reverse()
        k = len(prof)
        tans = []
        for i in range(n):
            if closed: t = pts[(i + 1) % n] - pts[i - 1]
            else: t = pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]
            tans.append(t.normalized())
        r0 = Vector(ref) if ref else (Vector((0, 0, 1)) if abs(tans[0].z) < .9 else Vector((1, 0, 0)))
        u = tans[0].cross(r0).normalized(); rings = []; frames = []
        for i in range(n):
            if i:
                q = tans[i - 1].rotation_difference(tans[i]); u = (q @ u); u = (u - tans[i] * u.dot(tans[i])).normalized()
            v = tans[i].cross(u); frames.append((u.copy(), v.copy()))
            sc, bd = 1.0, None
            if miter and 0 < i < n - 1:
                ti = (pts[i] - pts[i - 1]).normalized(); to = (pts[i + 1] - pts[i]).normalized()
                cosh = max(.2, math.sqrt(max(0, (1 + ti.dot(to)) / 2)))
                if (to - ti).length > 1e-6: bd = (to - ti).normalized(); sc = 1 / cosh
            ring = []
            for a, c in prof:
                off = u * a + v * c
                if bd is not None: off = off + bd * off.dot(bd) * (sc - 1)
                ring.append(b.verts.new(pts[i] + off))
            rings.append(ring)
        faces = []
        segs = n if closed else n - 1
        for i in range(segs):
            A, B = rings[i], rings[(i + 1) % n]; fs = []
            for j in range(k):
                fs.append(b.faces.new((A[j], A[(j + 1) % k], B[(j + 1) % k], B[j])))
            for f in fs: f.smooth = True
            s_i = surf[i] if isinstance(surf, (list, tuple)) else surf
            d_i = design[i] if isinstance(design, (list, tuple)) else design
            b.normal_update(); self._finish_faces(fs, s_i, d_i); faces += fs
        s_last = surf[-1] if isinstance(surf, (list, tuple)) else surf
        if lips and not closed:
            rin, dep = lips
            for end, sgn in ((0, -1), (n - 1, 1)):
                uu, vv = frames[end]; t = tans[end]
                inner = [b.verts.new(pts[end] + (uu * a + vv * c) * (rin / radius)) for a, c in prof]
                deep = [b.verts.new(pts[end] + (uu * a + vv * c) * (rin / radius) - t * sgn * dep) for a, c in prof]
                fs = []
                for j in range(k):
                    fs.append(b.faces.new((rings[end][j], rings[end][(j + 1) % k], inner[(j + 1) % k], inner[j])))
                    fs.append(b.faces.new((inner[j], inner[(j + 1) % k], deep[(j + 1) % k], deep[j])))
                b.normal_update()
                for f in fs:
                    c0 = f.calc_center_median(); rad = (c0 - pts[end]) - t * (c0 - pts[end]).dot(t)
                    want = t * sgn if abs(f.normal.dot(t)) > .7 else -rad
                    if f.normal.dot(want) < 0: f.normal_flip()
                    f.smooth = True
                self._finish_faces(fs, s_last, None); faces += fs
        elif caps and not closed:
            cf = [b.faces.new(list(reversed(rings[0]))), b.faces.new(rings[-1])]
            b.normal_update(); self._finish_faces(cf, cap_surf or s_last, 'planar' if cap_surf else None)
            for f in cf: f.smooth = False
            faces += cf
        b.normal_update()
        return faces

    def torus(self, surf, R, r, pos, axis='Z', rot=(0, 0, 0), seg=32, side=10):
        pts = [Vector((R * math.cos(TAU * i / seg), R * math.sin(TAU * i / seg), 0)) for i in range(seg)]
        m = Matrix.Translation(Vector(pos)) @ rotm(rot) @ AXM[axis]
        return self.sweep(surf, [m @ p for p in pts], r, seg=side, closed=True)

    def quad(self, surf, w, h, pos, rot=(0, 0, 0), design='planar', grid=(1, 1), bend=None):
        """A panel facing -Y (w along X, h along Z), optional subdivisions and a bend(x, z) -> dy."""
        b = self.bm(); nx, nz = grid; vv = {}
        for i in range(nx + 1):
            for j in range(nz + 1):
                x = -w / 2 + w * i / nx; z = -h / 2 + h * j / nz
                dy = bend(x, z) if bend else 0
                vv[i, j] = b.verts.new((x, dy, z))
        faces = []
        for i in range(nx):
            for j in range(nz):
                faces.append(b.faces.new((vv[i, j], vv[i + 1, j], vv[i + 1, j + 1], vv[i, j + 1])))
        duv = b.loops.layers.uv['Design']
        self._xf(list(vv.values()), pos, rot); b.normal_update()
        mi = self._mat(surf)
        for f in faces:
            f.material_index = mi; f.smooth = True
            for l in f.loops:
                # design UV from the grid index (true 0..1 over the panel even when bent)
                key = next(k for k, v in vv.items() if v == l.vert)
                l[duv].uv = (key[0] / nx, key[1] / nz) if design == 'planar' else design(key[0] / nx, key[1] / nz)
        return faces

    def text(self, surf, s, size, pos, rot=(0, 0, 0), depth=.003, font=FONT, align='CENTER', spacing=1.0, bevel=0.0, res=3):
        """Raised letters: a text mesh lying in the XZ plane, front -Y, extruded back to the panel."""
        cu = bpy.data.curves.new('tx', 'FONT'); cu.body = s; cu.size = size; cu.extrude = depth / 2
        cu.font = bpy.data.fonts.load(font, check_existing=True); cu.align_x = align; cu.align_y = 'CENTER'
        cu.resolution_u = res; cu.space_character = spacing
        if bevel: cu.bevel_depth = bevel; cu.bevel_resolution = 0
        ob = bpy.data.objects.new('tx', cu); SCN.collection.objects.link(ob)
        dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
        b = self.bm(); nv0 = len(b.verts)
        tmp = bmesh.new(); tmp.from_mesh(me)
        bmesh.ops.remove_doubles(tmp, verts=tmp.verts, dist=size * .002)
        bmesh.ops.transform(tmp, matrix=Matrix.Translation(Vector(pos)) @ rotm(rot) @ Matrix.Translation(Vector((0, -depth / 2, 0))) @ Matrix.Rotation(math.pi / 2, 4, 'X'), verts=tmp.verts)
        tmp.to_mesh(me); tmp.free()
        # FONT conversion creates a UVMap. Do not import it alongside Atlas/Design.
        while me.uv_layers:
            me.uv_layers.remove(me.uv_layers[0])
        b.from_mesh(me)
        b.verts.ensure_lookup_table()
        new = set(b.verts[nv0:])
        faces = [f for f in b.faces if f.verts[0] in new]
        bpy.data.objects.remove(ob); bpy.data.curves.remove(cu); bpy.data.meshes.remove(me)
        for f in faces: f.smooth = False
        b.normal_update()
        self._finish_faces(faces, surf, None)
        return faces

    def dent(self, center, radius, depth, axis=None):
        """Push vertices inside a sphere inward (dents). axis: push direction, default toward the centre line."""
        b = self.bm(); c = Vector(center)
        for v in b.verts:
            d = (v.co - c).length
            if d < radius:
                k = (1 - d / radius) ** 2 * depth
                dirn = Vector(axis) if axis else -Vector((v.co.x, v.co.y, 0)).normalized()
                v.co += dirn * k
        b.normal_update()

    def bolt(self, surf, pos, normal, r=.008, h=.006, hexhead=True, washer=True):
        """A hex bolt head (with washer) standing on a surface with the given outward normal."""
        nrm = Vector(normal).normalized()
        q = Vector((0, 0, 1)).rotation_difference(nrm).to_matrix().to_4x4()
        p = Vector(pos)
        if washer: self.cyl(surf, r * 1.45, h * .25, p + nrm * h * .125, rot=q, seg=16, bevel=.0006)
        self.cyl(surf, r, h, p + nrm * (h * .25 + h / 2), rot=q, seg=6 if hexhead else 14, bevel=.0012)

    def screw(self, surf, pos, normal, r=.005):
        nrm = Vector(normal).normalized(); q = Vector((0, 0, 1)).rotation_difference(nrm).to_matrix().to_4x4()
        self.lathe(surf, [(r, 0), (r * .98, r * .25), (r * .75, r * .45), (0, r * .5)], Vector(pos), rot=q, seg=12)

    def decal(self, surf, w, h, pos, rot=(0, 0, 0), off=.0006, grid=(1, 1), bend=None):
        """A streak or stain panel just off a surface (front -Y in local space)."""
        return self.quad(surf, w, h, Vector(pos) + (rotm(rot) @ Vector((0, -off, 0))), rot, 'planar', grid, bend)

# ====================================================================== image helpers (numpy, rows top-down)
rng = np.random.default_rng(1962)

def fnoise(h, w, beta=2.0, seed=0):
    """Periodic spectral noise 0..1 (seamless)."""
    r = np.random.default_rng(seed)
    fy = np.fft.fftfreq(h)[:, None]; fx = np.fft.fftfreq(w)[None, :]
    f = np.sqrt(fx * fx + fy * fy); f[0, 0] = 1
    a = 1 / f ** beta; a[0, 0] = 0
    v = np.fft.ifft2(a * np.exp(1j * r.uniform(0, TAU, (h, w)))).real
    v -= v.min(); return v / max(v.max(), 1e-9)

def blur(x, k):
    h, w = x.shape[:2]
    g = np.exp(-2 * (np.pi * k) ** 2 * (np.fft.fftfreq(h)[:, None] ** 2 + np.fft.fftfreq(w)[None, :] ** 2))
    if x.ndim == 3: return np.stack([np.fft.ifft2(np.fft.fft2(x[..., i]) * g).real for i in range(x.shape[2])], -1)
    return np.fft.ifft2(np.fft.fft2(x) * g).real

def sm(x, a, b):
    t = np.clip((x - a) / (b - a + 1e-9), 0, 1); return t * t * (3 - 2 * t)

def to_bpy(name, arr, colorspace='sRGB', save=None):
    """numpy (top-down, HxWx3/4 or HxW) -> bpy image (optionally saved as PNG)."""
    arr = np.clip(arr, 0, 1)
    if arr.ndim == 2: arr = np.stack([arr] * 3, -1)
    h, w = arr.shape[:2]
    if arr.shape[2] == 3: arr = np.concatenate([arr, np.ones((h, w, 1))], -1)
    old = bpy.data.images.get(name)
    if old: bpy.data.images.remove(old)
    im = bpy.data.images.new(name, w, h, alpha=True)
    im.colorspace_settings.name = colorspace          # set BEFORE the pixels: changing it later drops the buffer (black)
    im.pixels.foreach_set(np.flipud(arr).astype(np.float32).ravel())
    # back the image with a file so a later buffer free (render, bake) reloads it instead of regenerating black
    save = save or os.path.join(TMP, 'img_%s.png' % name)
    im.filepath_raw = save; im.file_format = 'PNG'; im.save()
    im.source = 'FILE'; im.reload()
    return im

def image_pixels(im):
    w, h = im.size
    pixels = np.empty(w * h * 4, dtype=np.float32)
    im.pixels.foreach_get(pixels)
    return pixels.reshape(h, w, 4)

def from_file(path):
    im = bpy.data.images.load(path); w, h = im.size
    a = image_pixels(im)
    bpy.data.images.remove(im)
    return np.flipud(a)

def text_raster(W, H, items, bg=1.0):
    """Render text with Workbench (ortho, flat). items: (text, x, y, size_px, font, rot_deg, grey, align).
    x, y in pixels from the top-left. Returns HxW ink coverage 0..1 (1 = ink)."""
    sc = bpy.data.scenes.new('txt'); sc.render.engine = 'BLENDER_WORKBENCH'
    sc.render.resolution_x, sc.render.resolution_y = W, H; sc.render.resolution_percentage = 100
    sc.display.shading.light = 'FLAT'; sc.display.shading.color_type = 'OBJECT'
    sc.display.shading.background_type = 'VIEWPORT'; sc.display.shading.background_color = (1, 1, 1)
    sc.view_settings.view_transform = 'Standard'; sc.render.film_transparent = False
    sc.display.render_aa = '8'
    cam = bpy.data.objects.new('tc', bpy.data.cameras.new('tc')); sc.collection.objects.link(cam); sc.camera = cam
    cam.data.type = 'ORTHO'; cam.data.ortho_scale = max(W, H); cam.location = (W / 2, -H / 2, 10)
    objs = []
    for it in items:
        t, x, y, sz, font, rot, grey = it[:7]; al = it[7] if len(it) > 7 else 'LEFT'
        cu = bpy.data.curves.new('t', 'FONT'); cu.body = t; cu.size = sz
        # Leave the built-in vector strokes when no system sans is available.
        if font: cu.font = bpy.data.fonts.load(font, check_existing=True)
        cu.align_x = al; cu.align_y = 'CENTER'
        o = bpy.data.objects.new('t', cu); o.location = (x, -y, 0); o.rotation_euler = (0, 0, math.radians(rot))
        o.color = (0, 0, 0, 1); sc.collection.objects.link(o); objs.append(o)
    p = os.path.join(TMP, 'txt.png'); sc.render.filepath = p
    bpy.ops.render.render(write_still=True, scene=sc.name)
    a = from_file(p)
    for o in objs:
        cu = o.data; bpy.data.objects.remove(o); bpy.data.curves.remove(cu)
    bpy.data.objects.remove(cam); bpy.data.scenes.remove(sc)
    return 1 - a[..., 0]

def paper(h, w, seed, tone=(.86, .80, .62), yellow=.5):
    """Aged paper: yellowing toward edges, foxing spots, fibre noise."""
    n = fnoise(h, w, 1.2, seed); big = fnoise(h, w, 2.6, seed + 1)
    yy, xx = np.mgrid[0:h, 0:w]; edge = np.minimum(np.minimum(xx, w - 1 - xx) / w, np.minimum(yy, h - 1 - yy) / h)
    c = np.ones((h, w, 3)) * np.array(tone)
    c *= (.93 + .07 * n)[..., None] * (.9 + .1 * big)[..., None]
    burn = sm(.12 - edge, 0, .12) * yellow
    c = c * (1 - burn[..., None] * np.array([.12, .22, .45]))
    fox = sm(fnoise(h, w, .6, seed + 2), .93, .97) * sm(fnoise(h, w, 2.5, seed + 3), .5, .8)
    c = c * (1 - fox[..., None] * np.array([.2, .35, .55]))
    return np.clip(c, 0, 1)

def ink(c, cov, rgb, strength=1.0):
    return c * (1 - cov[..., None] * strength) + cov[..., None] * strength * np.array(rgb)

def draw_line(a, p0, p1, w, val=1.0):
    """Anti-aliased thick line into a coverage map a (HxW)."""
    h, wd = a.shape; (x0, y0), (x1, y1) = p0, p1
    xmin, xmax = int(max(0, min(x0, x1) - w - 2)), int(min(wd, max(x0, x1) + w + 3))
    ymin, ymax = int(max(0, min(y0, y1) - w - 2)), int(min(h, max(y0, y1) + w + 3))
    if xmin >= xmax or ymin >= ymax: return
    yy, xx = np.mgrid[ymin:ymax, xmin:xmax]
    dx, dy = x1 - x0, y1 - y0; L2 = dx * dx + dy * dy + 1e-9
    t = np.clip(((xx - x0) * dx + (yy - y0) * dy) / L2, 0, 1)
    d = np.hypot(xx - (x0 + t * dx), yy - (y0 + t * dy))
    a[ymin:ymax, xmin:xmax] = np.maximum(a[ymin:ymax, xmin:xmax], np.clip(w / 2 + .5 - d, 0, 1) * val)

def disc(a, cx, cy, r, val=1.0, soft=1.0):
    h, w = a.shape; yy, xx = np.mgrid[0:h, 0:w]
    a[:] = np.maximum(a, np.clip((r - np.hypot(xx - cx, yy - cy)) / soft + .5, 0, 1) * val)


def sans_mask(w, h, items):
    """Centred (text,x,y,cap height) in top-down pixel units. Bfont outlines are the fallback."""
    font = next((f for f in (os.path.join(os.path.dirname(FONT), 'Arimo-Bold.ttf'), FONTB,
                             FONT, '/usr/share/fonts/truetype/liberation2/LiberationSans-Bold.ttf')
                 if os.path.isfile(f)), None)
    return text_raster(w, h, [(s, x, y, height / .71, font, 0, 0, 'CENTER')
                              for s, x, y, height in items])
