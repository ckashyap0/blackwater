def finish_prop(p, col):
    objs = []
    for suf, bm in p.parts.items():
        if not bm.verts: bm.free(); continue
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.00005)
        ng = [f for f in bm.faces if len(f.verts) > 4]
        if ng: bmesh.ops.triangulate(bm, faces=ng, quad_method='BEAUTY', ngon_method='EAR_CLIP')
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=1e-7)
        bm.normal_update()
        for e in bm.edges:
            fs = e.link_faces
            if len(fs) == 2 and fs[0].normal.angle(fs[1].normal, 0) > math.radians(42): e.smooth = False
            elif len(fs) != 2: e.smooth = False
        glass = suf == '_Glass'
        if glass:
            at = bm.loops.layers.uv['Atlas']; gm = p.glass_uv.get(suf)
            for f in bm.faces:
                if gm:
                    for l in f.loops: l[at].uv = gm(l.vert.co)
                else: p._planar(f, at)
        name = p.name + suf
        me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
        for poly in me.polygons:
            if poly.use_smooth is False: pass
        o = bpy.data.objects.new(name, me); col.objects.link(o)
        o['tdens'] = float(p.weight); o['kind'] = p.kind; o['glass'] = glass; o['note'] = p.notes.get(suf, '')
        if glass:
            me.materials.append(GLASSMAT[p.glass_kind.get(suf, 'plain')])
        else:
            for sname in p.slots[suf]:
                me.materials.append(SURFMAT[sname].mat)
        me.uv_layers['Atlas'].active = True; me.uv_layers['Atlas'].active_render = True
        objs.append(o)
    return objs

def set_mode(objs, mode, active=None):
    if bpy.context.object and bpy.context.object.mode != 'OBJECT': bpy.ops.object.mode_set(mode='OBJECT')
    for o in bpy.context.view_layer.objects: o.select_set(False)
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = active or objs[0]
    if mode != 'OBJECT': bpy.ops.object.mode_set(mode=mode)

def uv_area(me, layer='Atlas'):
    uv = me.uv_layers[layer].data; A = 0.0
    for poly in me.polygons:
        pts = [uv[i].uv for i in poly.loop_indices]
        A += abs(sum(pts[i].x * pts[(i + 1) % len(pts)].y - pts[(i + 1) % len(pts)].x * pts[i].y for i in range(len(pts)))) / 2
    return A

def hull2(P):
    P = sorted(set(map(tuple, P)))
    if len(P) < 3: return P
    def cr(o, a, b): return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    lo, up = [], []
    for p in P:
        while len(lo) >= 2 and cr(lo[-2], lo[-1], p) <= 0: lo.pop()
        lo.append(p)
    for p in reversed(P):
        while len(up) >= 2 and cr(up[-2], up[-1], p) <= 0: up.pop()
        up.append(p)
    return lo[:-1] + up[:-1]

def min_box_angle(P):
    """Angle that turns a point set to its smallest axis-aligned box (rotating calipers over the hull)."""
    H = np.array(hull2(P))
    if len(H) < 3: return 0.0
    best = (1e18, 0.0)
    for i in range(len(H)):
        e = H[(i + 1) % len(H)] - H[i]; a = -math.atan2(e[1], e[0])
        c, s_ = math.cos(a), math.sin(a); R = H @ np.array([[c, s_], [-s_, c]])
        ar = np.ptp(R[:, 0]) * np.ptp(R[:, 1])
        if ar < best[0]: best = (ar, a)
    return best[1]

def skyline(rects, W, m):
    """rects [(w, h)] -> [(x, y, rotated)] packed bottom-left into width W with spacing m. Returns (pos, height)."""
    order = sorted(range(len(rects)), key=lambda i: (-max(rects[i]), -min(rects[i])))
    sky = [(0.0, W, 0.0)]                 # segments (x, width, y)
    pos = [None] * len(rects); top = 0.0
    for i in order:
        best = None
        for rot in (False, True):
            w, h = rects[i] if not rot else rects[i][::-1]
            w += m; h += m
            if w > W: continue
            for k in range(len(sky)):
                x = sky[k][0]
                if x + w > W + 1e-9: break
                y = 0.0; j = k
                while j < len(sky) and sky[j][0] < x + w - 1e-9:
                    y = max(y, sky[j][2]); j += 1
                sc = (y + h, x)
                if best is None or sc < best[0]: best = (sc, x, y, w, h, rot)
        if best is None: return None, 1e18
        _, x, y, w, h, rot = best
        pos[i] = (x, y, rot); top = max(top, y + h)
        new = []
        for (sx, sw, sy) in sky:
            if sx + sw <= x + 1e-12 or sx >= x + w - 1e-12: new.append((sx, sw, sy)); continue
            if sx < x: new.append((sx, x - sx, sy))
            if sx + sw > x + w: new.append((x + w, sx + sw - x - w, sy))
        new.append((x, w, y + h)); new.sort()
        merged = []
        for seg in new:
            if merged and abs(merged[-1][2] - seg[2]) < 1e-12:
                merged[-1] = (merged[-1][0], seg[0] + seg[1] - merged[-1][0], seg[2])
            else: merged.append(seg)
        sky = merged
    return pos, top

def unwrap_and_pack(objs):
    """Smart project per object, islands at true size x weight, then one shared skyline pack of all islands.
    Tiny islands (bolt faces, letter sides, lens rims) of one object and one surface share one spot (stacked):
    thousands of separate tiny islands would waste the atlas on margins. Hollow islands (frames, flange rings)
    are cut into side strips so their holes do not waste space."""
    from bpy_extras import mesh_utils
    log('unwrap', len(objs))
    units = []                       # (obj, [loop idx]); each unit moves rigidly
    tiny_n = 0; split_n = 0
    for o in objs:
        set_mode([o], 'EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.0, area_weight=0.0, correct_aspect=True, scale_to_bounds=False)
        bpy.ops.object.mode_set(mode='OBJECT')
        me = o.data; uv = me.uv_layers['Atlas'].data
        A3 = sum(pl.area for pl in me.polygons); A2 = uv_area(me)
        k = math.sqrt(A3 / max(A2, 1e-12)) * o['tdens']
        for d in uv: d.uv = d.uv * k
        w = o['tdens']; tiny = {}
        def pa(pi):
            pts = [uv[li].uv for li in me.polygons[pi].loop_indices]
            return abs(sum(pts[i].x * pts[(i + 1) % len(pts)].y - pts[(i + 1) % len(pts)].x * pts[i].y for i in range(len(pts)))) / 2
        kind = o['kind']
        for isl in mesh_utils.mesh_linked_uv_islands(me):
            a3 = sum(me.polygons[i].area for i in isl)
            loops = [li for i in isl for li in me.polygons[i].loop_indices]
            # faces nobody sees (against the wall, under a floor prop, above a ceiling prop) get few texels
            nv = sum((me.polygons[i].normal * me.polygons[i].area for i in isl), Vector()) / max(a3, 1e-12)
            cz = sum(me.polygons[i].center.z for i in isl) / len(isl); cy = sum(me.polygons[i].center.y for i in isl) / len(isl)
            f = 1.0
            sw = max(SURF_W.get(me.materials[me.polygons[i].material_index].name[2:], 1.0) for i in isl)   # a plate face shares its island with its bevel
            if kind == 'wall' and nv.y > .8 and cy > -.004: f = .15
            elif kind == 'floor' and nv.z < -.8 and cz < .004: f = .15
            elif kind == 'ceiling' and nv.z > .8: f = .2
            elif kind == 'floor' and nv.y > .8: f = .6
            f *= sw
            if f != 1:
                cu = sum((uv[li].uv for li in loops), Vector((0, 0))) / len(loops)
                for li in loops: uv[li].uv = cu + (uv[li].uv - cu) * f
            us = [uv[li].uv.x for li in loops]; vs = [uv[li].uv.y for li in loops]
            if math.sqrt(a3) * w * f < .03:
                c = Vector(((min(us) + max(us)) / 2, (min(vs) + max(vs)) / 2))
                for li in loops: uv[li].uv = uv[li].uv - c
                tiny.setdefault(me.polygons[isl[0]].material_index, []).extend(loops); tiny_n += 1
                continue
            ab = (max(us) - min(us)) * (max(vs) - min(vs)); a2 = sum(pa(i) for i in isl)
            if ab > .004 and a2 / ab < .5:
                u0, u1, v0, v1 = min(us), max(us), min(vs), max(vs); parts = {}
                for i in isl:
                    c = sum((uv[li].uv for li in me.polygons[i].loop_indices), Vector((0, 0))) / len(me.polygons[i].loop_indices)
                    d = [(c.x - u0) / (u1 - u0 + 1e-9), (u1 - c.x) / (u1 - u0 + 1e-9), (c.y - v0) / (v1 - v0 + 1e-9), (v1 - c.y) / (v1 - v0 + 1e-9)]
                    parts.setdefault(d.index(min(d)), []).append(i)
                for q in parts.values(): units.append((o, [li for i in q for li in me.polygons[i].loop_indices]))
                split_n += 1
            else:
                units.append((o, loops))
        for loops in tiny.values(): units.append((o, loops))
    log('islands: %d units, %d tiny stacked, %d hollow split' % (len(units), tiny_n, split_n))
    rects = []; rot_units = []
    for o, loops in units:
        uv = o.data.uv_layers['Atlas'].data
        P = np.array([tuple(uv[li].uv) for li in loops])
        a = min_box_angle(P)
        c, s_ = math.cos(a), math.sin(a); R = P @ np.array([[c, s_], [-s_, c]])
        R -= R.min(0)
        for ax in (0, 1):                     # thin strips (frame sides, rims) get at least ~6 px across so mips do not bleed
            ext = R[:, ax].max()
            if 1e-6 < ext < .045: R[:, ax] *= .045 / ext
        rot_units.append(R); rects.append((float(R[:, 0].max()) + 1e-6, float(R[:, 1].max()) + 1e-6))
    m = 8.0 / ATLAS
    tot = sum(w * h for w, h in rects)
    lo_s, hi_s = 0.0, 1.0 / math.sqrt(tot); best = None
    for _ in range(16):                                   # largest scale whose pack fits the unit square
        sc = (lo_s + hi_s) / 2
        pos, top = skyline([(w * sc, h * sc) for w, h in rects], 1.0 - m, m)
        if top <= 1.0 - m: lo_s = sc; best = (sc, pos)
        else: hi_s = sc
    sc, pos = best
    for (o, loops), R, (x, y, rot) in zip(units, rot_units, pos):
        uv = o.data.uv_layers['Atlas'].data
        Q = R * sc
        if rot: Q = np.stack([Q[:, 1], Q[:, 0].max() - Q[:, 0]], 1)
        Q = Q + np.array([x + m, y + m])
        for li, q in zip(loops, Q): uv[li].uv = (float(q[0]), float(q[1]))
    log('pack scale %.4f, box fill %.0f%%' % (sc, tot * sc * sc * 100))
    return sc * ATLAS

def bake_all(objs):
    SCN.render.engine = 'CYCLES'; SCN.cycles.device = 'CPU'
    SCN.cycles.samples = 4 if QUICK else 10
    SCN.render.bake.margin = 10; SCN.render.bake.use_clear = True; SCN.render.bake.target = 'IMAGE_TEXTURES'
    passes = {}
    mats = {m for o in objs for m in o.data.materials}
    for m in mats:
        nb = MATNB[m.name]
        dens = nb.n('ShaderNodeAttribute', 'Fac', _attribute_type='OBJECT', _attribute_name='tdens')
        nb.mat_sockets['dens'] = nb.mul(dens, .1 * SURF_W.get(m.name[2:], 1.0))
    for ps, float_ in (('color', False), ('rough', False), ('metal', False), ('height', True), ('dens', True)):
        im = bpy.data.images.new('bake_' + ps, ATLAS, ATLAS, alpha=False, float_buffer=float_)
        im.colorspace_settings.name = 'sRGB' if ps == 'color' else 'Non-Color'
        for m in mats:
            nb = MATNB[m.name]; em = next(n for n in nb.N if n.type == 'EMISSION')
            for l in list(em.inputs[0].links): nb.Lk.remove(l)
            nb.Lk.new(nb.mat_sockets[ps], em.inputs[0])
            nb.tgt.image = im; nb.N.active = nb.tgt
        set_mode(objs, 'OBJECT')
        t = time.time(); bpy.ops.object.bake(type='EMIT', margin=10, use_clear=True)
        log('baked', ps, '%.1fs' % (time.time() - t))
        passes[ps] = np.array(im.pixels[:], dtype=np.float32).reshape(ATLAS, ATLAS, 4)
    # fill every empty texel with the colour of the nearest island (push-pull): Roblox halves the map to 1024
    # and mip-maps it, so black gaps would bleed into the island edges as dark seams
    mask = passes['dens'][..., 0] > .001
    log('atlas coverage %.0f%%' % (mask.mean() * 100))
    for ps in passes: passes[ps] = pushpull(passes[ps], mask)
    for ps, fn, cs in (('color', 'Retro_Atlas_Color.png', 'sRGB'), ('rough', 'Retro_Atlas_Rough.png', 'Non-Color'), ('metal', 'Retro_Atlas_Metal.png', 'Non-Color')):
        to_bpy('Retro_' + ps, np.flipud(passes[ps][..., :3]), cs, save=os.path.join(OUT, fn))
    return passes

def pushpull(a, m):
    """Fill a (HxWxC) where m (HxW bool) is False from the filled texels, coarse to fine."""
    A = [a * m[..., None]]; M = [m.astype(np.float32)]
    while A[-1].shape[0] > 1:
        x, w = A[-1], M[-1]; h2 = x.shape[0] // 2
        sx = x.reshape(h2, 2, h2, 2, -1).sum((1, 3)); sw = w.reshape(h2, 2, h2, 2).sum((1, 3))
        A.append(sx); M.append(sw)
    out = A[-1] / np.maximum(M[-1], 1e-9)[..., None]
    for x, w in zip(A[-2::-1], M[-2::-1]):
        up = np.repeat(np.repeat(out, 2, 0), 2, 1)
        own = x / np.maximum(w, 1e-9)[..., None]
        out = np.where((w > 0)[..., None], own, up)
    return out.astype(np.float32)

NSTR = 7.0
def height_to_normal(Hp, Dp, ppm1):
    """Height (0.5 + mm/10) and density (tdens/10) bakes -> OpenGL tangent normal map (Blender bottom-up rows)."""
    H = (Hp[..., 0] - .5) * 10.0 / 1000.0                    # metres
    ppm = np.maximum(Dp[..., 0] * 10.0, .05) * ppm1          # pixels per metre at each texel
    gx = (np.roll(H, -1, 1) - np.roll(H, 1, 1)) / 2 * ppm
    gy = (np.roll(H, -1, 0) - np.roll(H, 1, 0)) / 2 * ppm
    gx *= NSTR; gy *= NSTR
    l = np.sqrt(gx * gx + gy * gy + 1)
    n = np.stack([-gx / l * .5 + .5, -gy / l * .5 + .5, 1 / l * .5 + .5, np.ones_like(l)], -1)
    im = bpy.data.images.new('Retro_Atlas_Normal', ATLAS, ATLAS, alpha=True); im.colorspace_settings.name = 'Non-Color'
    im.pixels.foreach_set(n.astype(np.float32).ravel())
    im.filepath_raw = os.path.join(OUT, 'Retro_Atlas_Normal.png'); im.file_format = 'PNG'; im.save()
    return im

def atlas_material():
    m = bpy.data.materials.new('Retro_Atlas'); nt = m.node_tree; b = nt.nodes['Principled BSDF']
    def tex(fn, nc):
        im = bpy.data.images.load(os.path.join(OUT, fn), check_existing=False)
        if nc: im.colorspace_settings.name = 'Non-Color'
        n = nt.nodes.new('ShaderNodeTexImage'); n.image = im
        uvn = nt.nodes.new('ShaderNodeUVMap'); uvn.uv_map = 'Atlas'; nt.links.new(uvn.outputs[0], n.inputs[0])
        return n
    nt.links.new(tex('Retro_Atlas_Color.png', False).outputs[0], b.inputs['Base Color'])
    nt.links.new(tex('Retro_Atlas_Rough.png', True).outputs[0], b.inputs['Roughness'])
    nt.links.new(tex('Retro_Atlas_Metal.png', True).outputs[0], b.inputs['Metallic'])
    nm = nt.nodes.new('ShaderNodeNormalMap'); nm.uv_map = 'Atlas'
    nt.links.new(tex('Retro_Atlas_Normal.png', True).outputs[0], nm.inputs['Color']); nt.links.new(nm.outputs[0], b.inputs['Normal'])
    return m

