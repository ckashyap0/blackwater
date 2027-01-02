def mesh_settings(o):
    """Only surfaces used by surviving polygons count. Roblox applies settings per MeshPart."""
    mesh = o.data
    settings = [MATNB[mesh.materials[i].name].roblox for i in sorted({f.material_index for f in mesh.polygons})]
    if len({s.get('Transparency') for s in settings}) > 1:
        raise ValueError(o.name + ': put clear surfaces with different opacity on separate parts')
    result = {}
    for spec in settings:
        for key, value in spec.items():
            if key in result and result[key] != value:
                raise ValueError(o.name + ': conflicting ' + key + ' on one mesh')
            result[key] = value
    if 'EmissiveStrength' in result:
        result['EmissiveMaskContent'] = o.name + '_Emissive.png'
    return result


def layout_tree(xyz):
    from mathutils.kdtree import KDTree
    tree = KDTree(len(xyz))
    for i, co in enumerate(xyz):
        tree.insert(co, i)
    tree.balance()
    return tree


def matching_caps(bm, tree, faces):
    """Check Blender's default split on a copy. Keep native face order whenever possible."""
    test = bm.copy()
    try:
        ngons = [f for f in test.faces if len(f.verts) > 4]
        split = bmesh.ops.triangulate(test, faces=ngons, quad_method='BEAUTY', ngon_method='EAR_CLIP')
        return all(tuple(sorted(tree.find(v.co * S)[1] for v in f.verts)) in faces for f in split['faces'])
    finally:
        test.free()


def triangulate_caps(bm, name, ngons):
    """Welding can rotate a cap's first loop, so EAR_CLIP can choose different diagonals.
    Preserve prior planar splits only on the very same boundary, using the kit's vertices,
    materials and Design coordinates. No FBX positions are copied into the build.
    """
    if name in LAYOUTS:
        _, xyz, faces = LAYOUTS[name]
        tree = layout_tree(xyz)
    if name in LAYOUTS and not matching_caps(bm, tree, faces):
        triangles = {}
        for key, (corners, _) in faces.items():
            if len(key) == 3:
                triangles.setdefault(key[0], []).append(tuple(corners))
        bm.normal_update()
        for face in ngons:
            origin = face.verts[0].co
            if any(abs((v.co - origin).dot(face.normal)) > 1e-6 for v in face.verts):
                continue
            loops = {}
            for loop in face.loops:
                _, index, distance = tree.find(loop.vert.co * S)
                if distance <= 1e-5:
                    loops[index] = loop
            if len(loops) != len(face.verts):
                continue
            splits = [t for i in loops for t in triangles.get(i, ()) if all(v in loops for v in t)]
            if len(splits) != len(loops) - 2:
                continue
            # Cancel internal, oppositely directed edges. Only reproduce
            # diagonals if the remaining directed perimeter matches exactly.
            boundary = set()
            for tri in splits:
                for a, b in zip(tri, tri[1:] + tri[:1]):
                    if (b, a) in boundary:
                        boundary.remove((b, a))
                    else:
                        boundary.add((a, b))
            ring = list(loops)
            if boundary != set(zip(ring, ring[1:] + ring[:1])):
                continue
            for tri in splits:
                f = bm.faces.new([loops[i].vert for i in tri])
                f.material_index, f.smooth = face.material_index, face.smooth
                for loop, i in zip(f.loops, tri):
                    loop.copy_from(loops[i])
            bm.faces.remove(face)
        ngons = [f for f in ngons if f.is_valid]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons, quad_method='BEAUTY', ngon_method='EAR_CLIP')


def finish_prop(p, col, *, legacy_glass=True):
    objs = []
    for suf, bm in p.parts.items():
        if not bm.verts: bm.free(); continue
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.00005)
        ng = [f for f in bm.faces if len(f.verts) > 4]
        if ng: triangulate_caps(bm, p.name + suf, ng)
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=1e-7)
        bm.normal_update()
        for e in bm.edges:
            fs = e.link_faces
            if len(fs) == 2 and fs[0].normal.angle(fs[1].normal, 0) > math.radians(72 if p.soft else (58 if p.texture_set else 42)): e.smooth = False
            elif len(fs) != 2: e.smooth = False
        glass = legacy_glass and suf == '_Glass'   # Retro's separate, unbaked glass
        if glass:
            at = bm.loops.layers.uv['Atlas']; gm = p.glass_uv.get(suf)
            for f in bm.faces:
                if gm:
                    for l in f.loops: l[at].uv = gm(l.vert.co)
                else: p._planar(f, at)
        name = p.name + suf
        me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
        o = bpy.data.objects.new(name, me); col.objects.link(o)
        o['unfold'] = bool(getattr(p, 'unfold', False)); o['allround'] = bool(getattr(p, 'allround', False))      # allround: people see its back too
        o['tdens'] = float(p.weight); o['kind'] = p.kind; o['glass'] = glass; o['note'] = p.notes.get(suf, '')
        if glass:
            me.materials.append(GLASSMAT[p.glass_kind.get(suf, 'plain')])
        else:
            for sname in p.slots[suf]:
                me.materials.append(SURFMAT[sname].mat)
        me.uv_layers['Atlas'].active = True; me.uv_layers['Atlas'].active_render = True
        o['texture_set'] = p.texture_set or ''
        o['prop'] = p.name
        if getattr(p, 'patterns', None):
            o['patterns'] = p.patterns
        if not p.soft and not glass:
            set_mode([o], 'OBJECT')
            mod = o.modifiers.new('Face area normals', 'WEIGHTED_NORMAL')
            mod.mode = 'FACE_AREA'
            mod.keep_sharp = True
            mod.weight = 45
            bpy.ops.object.modifier_apply(modifier=mod.name)
            if not o.data.has_custom_normals:
                raise RuntimeError('No custom normals on ' + name)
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

LAYOUTS = {}


def read_layout(folder, kit):
    """Read only corner UVs and visibility from a previous delivery, before creating kit objects."""
    with open(os.path.join(folder, 'manifest.json'), encoding='utf-8') as f:
        manifest = json.load(f)
    if manifest['kit'] != kit:
        raise ValueError('Layout belongs to another kit')
    objects, materials = set(SCN.objects), set(bpy.data.materials)
    bpy.ops.import_scene.fbx(filepath=os.path.join(folder, kit + '.fbx'), use_image_search=False)
    layouts = {}
    for entry in manifest['meshes']:
        name = entry['name']
        o = SCN.objects[name]
        mesh = o.data
        hidden = set(np.load(os.path.join(folder, '_work', name + '_hidden.npy')))
        uv = mesh.uv_layers[0].data
        corners = {tuple(sorted(f.vertices)): (dict(zip(f.vertices, [uv[i].uv[:] for i in f.loop_indices])),
                                              f.index in hidden) for f in mesh.polygons}
        layouts[name] = (entry['texture_set'], [o.matrix_world @ v.co for v in mesh.vertices], corners)
    for obj in set(SCN.objects) - objects:
        bpy.data.objects.remove(obj, do_unlink=True)
    for mat in set(bpy.data.materials) - materials:
        bpy.data.materials.remove(mat)
    return layouts


def apply_layout(objects, layouts):
    """Ignore Blender's face ordering. Require the complete original set and matching geometry."""
    name = layouts[objects[0].name][0]
    if {o.name for o in objects} != {key for key, data in layouts.items() if data[0] == name}:
        raise ValueError('Changed layout membership: ' + name)
    for o in objects:
        mesh = o.data
        _, xyz, faces = layouts[o.name]
        tree = layout_tree(xyz)
        matches = [tree.find(v.co * S) for v in mesh.vertices]
        indices = [i for _, i, _ in matches]
        if (len(set(indices)) != len(xyz) or len(indices) != len(xyz) or len(faces) != len(mesh.polygons)
                or max(d for _, _, d in matches) > 1e-5):
            raise ValueError('Changed layout geometry: ' + o.name)
        hidden = []
        uv = mesh.uv_layers['Atlas'].data
        for f in mesh.polygons:
            verts = [indices[v] for v in f.vertices]
            coords, low = faces[tuple(sorted(verts))]
            if low:
                hidden.append(f.index)
            for li, v in zip(f.loop_indices, verts):
                uv[li].uv = coords[v]
        o['hidden_faces'] = hidden
    log('Preserved layout', name)


def wall_caps(mesh, start):
    """Close open backs at the Y=0 mounting plane in the ray mesh only.

    A rim can be buried just inside a plaque whose entire back was culled.
    An unbounded wall would also hide exposed edges and loose hanging items,
    so use only boundary loops where the side walls end at the datum.
    """
    bm = bmesh.new()
    try:
        bm.from_mesh(mesh)
        bm.verts.index_update()
        rim = [e for e in bm.edges if e.is_boundary and abs(e.link_faces[0].normal.y) < .999
               and all(abs(v.co.y) < 1e-6 for v in e.verts)]
        if len(rim) < 3:
            return []
        caps = bmesh.ops.holes_fill(bm, edges=rim, sides=0)['faces']
        triangles = bmesh.ops.triangulate(bm, faces=caps)['faces']
        return [tuple(start + v.index for v in f.verts) for f in triangles]
    finally:
        bm.free()


def occluded_faces(objects):
    """Probe each triangle from just outside its front. One escape keeps the whole polygon.
    Only opaque geometry of this prop may block a ray. Local coordinates share the prop datum.
    """
    from mathutils.bvhtree import BVHTree
    vertices, triangles = [], []
    for o in objects:
        if o.get('clear'):
            continue
        start = len(vertices)
        vertices.extend(v.co.copy() for v in o.data.vertices)
        triangles.extend(tuple(start + v for v in tri.vertices) for tri in o.data.loop_triangles)
        if o['kind'] == 'wall':
            triangles.extend(wall_caps(o.data, start))
    if not triangles:
        return {}
    tree = BVHTree.FromPolygons(vertices, triangles, all_triangles=True)
    directions = [Vector(axis) for axis in ((1,0,0), (-1,0,0), (0,1,0), (0,-1,0), (0,0,1), (0,0,-1))]
    for i in range(64):
        z = (i + .5) / 32 - 1
        r, a = math.sqrt(1 - z*z), i * math.pi * (3 - math.sqrt(5))
        directions.append(Vector((r * math.cos(a), r * math.sin(a), z)))

    def escapes(tri, mesh):
        n = tri.normal
        points = [mesh.vertices[i].co for i in tri.vertices]
        centre = sum(points, Vector()) / 3
        # Near-corner probes protect narrow exposed lips. Also test the opposite
        # normal at a contact: offsetting the origin alone can step through a sheet.
        for point in [centre] + [v.lerp(centre, .01) for v in points]:
            if any(hit.dot(n) < -.99 for _, hit, _, _ in tree.find_nearest_range(point, 2e-6)):
                continue
            origin = point + n * 2e-6
            if tree.ray_cast(origin, n)[2] is None:
                return True
            for d in directions:
                if n.dot(d) > .01 and tree.ray_cast(origin, d)[2] is None:
                    return True
        return False

    result = {}
    for o in objects:
        visible = set()
        for tri in o.data.loop_triangles:
            if tri.polygon_index not in visible and escapes(tri, o.data):
                visible.add(tri.polygon_index)
        result[o] = set(range(len(o.data.polygons))) - visible
    return result


def unfold_island(me, uv, island):
    """Split an island whose faces land on each other (a jagged break folds over itself). Faces are laid down one by one, largest first;
    a face that would cover another one starts or joins the next layer. Connected faces of a layer stay together. For props with .unfold."""
    tris = {}
    for i in island:
        q = [uv[li].uv.copy() for li in me.polygons[i].loop_indices]
        tris[i] = [(q[0], q[k], q[k + 1]) for k in range(1, len(q) - 1)]
    def apart(a, b):
        for s, t in ((a, b), (b, a)):
            for k in range(3):
                e = s[(k + 1) % 3] - s[k]; n = Vector((-e.y, e.x))
                if n.length < 1e-9: continue
                n.normalize(); u = [n.dot(v) for v in s]; w = [n.dot(v) for v in t]
                if max(u) <= min(w) + 1e-5 or max(w) <= min(u) + 1e-5: return True
        return False
    layers = []
    for i in sorted(island, key=lambda i: -me.polygons[i].area):
        for layer in layers:
            if all(apart(a, b) for j in layer for a in tris[i] for b in tris[j]):
                layer.append(i); break
        else: layers.append([i])
    if len(layers) == 1: return [island]
    out = []
    for layer in layers:                          # faces of one layer that share no edge are pieces of their own
        left = set(layer); edges = {i: set(me.polygons[i].edge_keys) for i in layer}
        while left:
            part = [left.pop()]
            for i in part:
                near = [j for j in left if edges[i] & edges[j]]
                part += near; left -= set(near)
            out.append(part)
    log('unfold: one island of %d faces in %d layers, %d pieces' % (len(island), len(layers), len(out)))
    return out


def unwrap_and_pack(objs, output_size=None, bake_size=None):
    """Smart project per object, islands at true size x weight, then one shared skyline pack of all islands.
    Tiny islands (bolt faces, letter sides, lens rims) of one object and one surface share one spot (stacked):
    thousands of separate tiny islands would waste the atlas on margins. Hollow islands (frames, flange rings)
    are cut into side strips so their holes do not waste space.
    Named sets keep every tiny island distinct, and size padding for the final mip chain."""
    hq = output_size is not None
    from bpy_extras import mesh_utils
    log('unwrap', len(objs))
    units = []                       # (obj, [loop idx]); each unit moves rigidly
    tiny_n = 0; split_n = 0
    for o in objs:
        set_mode([o], 'EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(52 if hq else 60), island_margin=0.0, area_weight=0.0, correct_aspect=True, scale_to_bounds=False)
        bpy.ops.object.mode_set(mode='OBJECT')
        me = o.data; uv = me.uv_layers['Atlas'].data
        A3 = sum(pl.area for pl in me.polygons); A2 = uv_area(me)
        k = math.sqrt(A3 / max(A2, 1e-12)) * o['tdens']
        for d in uv: d.uv = d.uv * k
        w = o['tdens']; tiny = {}; hidden = set()
        def pa(pi):
            pts = [uv[li].uv for li in me.polygons[pi].loop_indices]
            return abs(sum(pts[i].x * pts[(i + 1) % len(pts)].y - pts[(i + 1) % len(pts)].x * pts[i].y for i in range(len(pts)))) / 2
        kind = o['kind']
        islands = mesh_utils.mesh_linked_uv_islands(me)
        if o.get('unfold'):
            islands = [part for island in islands for part in unfold_island(me, uv, island)]
        if hq and 'patterns' in o:
            # Keep developed garment panels rectangular. Smart Project cuts across
            # draped folds and can give the hidden lining as much space as the front.
            patterns = o['patterns']
            design = me.uv_layers['Design'].data
            pieces = {}
            for face in me.polygons:
                key = me.materials[face.material_index].name[2:]
                if key in patterns:
                    pieces.setdefault(key, []).append(face.index)
            custom = {idx for indices in pieces.values() for idx in indices}
            islands = [[i for i in island if i not in custom] for island in islands]
            for key, indices in pieces.items():
                for i in indices:
                    for li in me.polygons[i].loop_indices:
                        x, y = design[li].uv
                        uv[li].uv = (x * patterns[key], y)
                islands.append(indices)
        for isl in islands:
            if not isl:
                continue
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
            elif kind == 'floor' and nv.y > .8 and not o.get('allround'): f = .6
            low = f < 1                # before the next step: it scales nearly every flat island to just under 1
            if hq:
                # Restore the area lost to projection. Weight after this step, including hidden faces.
                projected = sum(pa(i) for i in isl)
                if projected > 1e-15:
                    f *= w * math.sqrt(a3 / projected)
            if low or sw < .5:
                hidden.update(isl)     # deliberately low-texel faces (against the wall, linings)
            f *= sw
            if f != 1:
                cu = sum((uv[li].uv for li in loops), Vector((0, 0))) / len(loops)
                for li in loops: uv[li].uv = cu + (uv[li].uv - cu) * f
            us = [uv[li].uv.x for li in loops]; vs = [uv[li].uv.y for li in loops]
            if not hq and math.sqrt(a3) * w * f < .03:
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
        o['hidden_faces'] = sorted(hidden)
    log('islands: %d units, %d tiny stacked, %d hollow split' % (len(units), tiny_n, split_n))
    original = fit_islands([(o, loops, 1.0) for o, loops in units], output_size)
    improved = False
    if hq:
        # Compare actual skyline fits. Splitting off a few buried bevels can
        # cost more in gutters than it saves. Keep the original layout then.
        groups = {}
        for o in objs:
            groups.setdefault(o['prop'], []).append(o)
        covered = {o: faces for group in groups.values() for o, faces in occluded_faces(group).items()}
        reduced, buried = [], {}
        for o, indices in covered.items():
            buried[o] = {li for i in indices for li in o.data.polygons[i].loop_indices}
            log(o.name, len(indices), 'occluded polygons')
        for o, loops in units:
            back = buried.get(o, set())
            for part, factor in (([i for i in loops if i not in back], 1.0),
                                 ([i for i in loops if i in back], .15)):
                if part:
                    reduced.append((o, part, factor))
        if any(buried.values()):
            candidate = fit_islands(reduced, output_size)
            # On a fresh layout take even a tie: the longest visible strip
            # can already span the atlas. Avoid churn on an existing delivery.
            minimum_gain = 1.01 if LAYOUTS else .99995  # 16-step skyline search precision
            if candidate and (not original or candidate[0] >= original[0] * minimum_gain):
                for o, indices in covered.items():
                    o['hidden_faces'] = sorted(set(o['hidden_faces']) | indices)
                original = candidate
                improved = True
                log('Using denser occlusion pack')
    if not original:
        raise ValueError('Too many UV islands for the requested map. Split the texture set.')
    sc, pos, units, rot_units, tot, m = original
    for (o, loops, _), R, (x, y, rot) in zip(units, rot_units, pos):
        uv = o.data.uv_layers['Atlas'].data
        Q = R * sc
        if rot: Q = np.stack([Q[:, 1], Q[:, 0].max() - Q[:, 0]], 1)
        Q = Q + np.array([x + m, y + m])
        for li, q in zip(loops, Q): uv[li].uv = (float(q[0]), float(q[1]))
    log('pack scale %.4f, box fill %.0f%%' % (sc, tot * sc * sc * 100))
    return improved if hq else sc * (bake_size or ATLAS)


def fit_islands(units, output_size):
    hq = output_size is not None
    rects = []; rot_units = []
    for o, loops, factor in units:
        uv = o.data.uv_layers['Atlas'].data
        P = np.array([tuple(uv[li].uv) for li in loops])
        a = min_box_angle(P)
        c, s_ = math.cos(a), math.sin(a); R = P @ np.array([[c, s_], [-s_, c]])
        R -= R.min(0)
        R *= factor
        for ax in (0, 1):                     # thin strips (frame sides, rims) get at least ~6 px across so mips do not bleed
            ext = R[:, ax].max()
            minimum = .0025 if hq else .045
            if 1e-6 < ext < minimum: R[:, ax] *= minimum / ext
        rot_units.append(R); rects.append((float(R[:, 0].max()) + 1e-6, float(R[:, 1].max()) + 1e-6))
    m = 4.0 / output_size if hq else 8.0 / ATLAS
    tot = sum(w * h for w, h in rects)
    lo_s, hi_s = 0.0, 1.0 / math.sqrt(tot); best = None
    for _ in range(16):                                   # largest scale whose pack fits the unit square
        sc = (lo_s + hi_s) / 2
        pos, top = skyline([(w * sc, h * sc) for w, h in rects], 1.0 - m, m)
        if top <= 1.0 - m: lo_s = sc; best = (sc, pos)
        else: hi_s = sc
    return (*best, units, rot_units, tot, m) if best else None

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
        passes[ps] = image_pixels(im)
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
def normal_pixels(Hp, Dp, ppm1, strength=NSTR):
    """Height (0.5 + mm/10) and density (tdens/10) bakes -> OpenGL tangent normal map (Blender bottom-up rows)."""
    H = (Hp[..., 0] - .5) * 10.0 / 1000.0                    # metres
    ppm = np.maximum(Dp[..., 0] * 10.0, .05) * ppm1          # pixels per metre at each texel
    gx = (np.roll(H, -1, 1) - np.roll(H, 1, 1)) / 2 * ppm
    gy = (np.roll(H, -1, 0) - np.roll(H, 1, 0)) / 2 * ppm
    gx *= strength; gy *= strength
    l = np.sqrt(gx * gx + gy * gy + 1)
    n = np.stack([-gx / l * .5 + .5, -gy / l * .5 + .5, 1 / l * .5 + .5, np.ones_like(l)], -1)
    return n

def height_to_normal(Hp, Dp, ppm1):
    n = normal_pixels(Hp, Dp, ppm1)
    im = bpy.data.images.new('Retro_Atlas_Normal', ATLAS, ATLAS, alpha=True); im.colorspace_settings.name = 'Non-Color'
    im.pixels.foreach_set(n.astype(np.float32).ravel())
    im.filepath_raw = os.path.join(OUT, 'Retro_Atlas_Normal.png'); im.file_format = 'PNG'; im.save()
    return im

def atlas_material(name='Retro_Atlas'):
    m = bpy.data.materials.new(name); nt = m.node_tree; b = nt.nodes['Principled BSDF']
    def tex(fn, nc):
        im = bpy.data.images.load(os.path.join(OUT, fn), check_existing=False)
        if nc: im.colorspace_settings.name = 'Non-Color'
        n = nt.nodes.new('ShaderNodeTexImage'); n.image = im
        uvn = nt.nodes.new('ShaderNodeUVMap'); uvn.uv_map = 'Atlas'; nt.links.new(uvn.outputs[0], n.inputs[0])
        return n
    nt.links.new(tex(name + '_Color.png', False).outputs[0], b.inputs['Base Color'])
    nt.links.new(tex(name + '_Rough.png', True).outputs[0], b.inputs['Roughness'])
    nt.links.new(tex(name + '_Metal.png', True).outputs[0], b.inputs['Metallic'])
    nm = nt.nodes.new('ShaderNodeNormalMap'); nm.uv_map = 'Atlas'
    nt.links.new(tex(name + '_Normal.png', True).outputs[0], nm.inputs['Color']); nt.links.new(nm.outputs[0], b.inputs['Normal'])
    return m


# ---------------------------------------------------------------------- independent texture sets
def reduce_map(a, size, normal=False, color=False):
    """Integer area filter in linear light, mild 3x3 unsharp. Tangent normals are unit vectors."""
    h, w, channels = a.shape
    if h != w or h % size or h < size:
        raise ValueError('Expected a square map and an integer reduction factor')
    ratio = h // size
    if ratio > 1:
        a = a.reshape(size, ratio, size, ratio, channels).mean((1, 3))
        # Separable [1,2,1] kernel with clamped boundaries. No wrap between atlas edges.
        b = np.pad(a, ((1, 1), (1, 1), (0, 0)), mode='edge')
        b = (b[:-2] + 2 * b[1:-1] + b[2:]) * .25
        b = (b[:, :-2] + 2 * b[:, 1:-1] + b[:, 2:]) * .25
        a = a + .17 * (a - b)
    if normal:
        v = a * 2 - 1
        a = .5 + .5 * v / np.maximum(np.linalg.norm(v, axis=2, keepdims=True), 1e-8)
    elif color:
        a = np.where(a <= .0031308, a * 12.92, 1.055 * np.maximum(a, 0)**(1/2.4) - .055)
    return np.clip(a, 0, 1)


def face_density(mesh, resolution):
    """One sample per polygon, in pixels/stud. Sum actual triangle areas, including on warped quads."""
    mesh.calc_loop_triangles()
    uv = mesh.uv_layers['Atlas'].data
    world = np.zeros(len(mesh.polygons))
    mapped = np.zeros_like(world)
    for tri in mesh.loop_triangles:
        a, b, c = [uv[i].uv for i in tri.loops]
        idx = tri.polygon_index
        mapped[idx] += abs((b - a).cross(c - a)) * .5
        world[idx] += tri.area
    return resolution * STUD * np.sqrt(mapped / np.maximum(world, 1e-20))


def write_emissive(o, pixels, filename, size):
    """One linear, single-channel PNG. Leave unused atlas space black."""
    import OpenImageIO as oiio
    mask = reduce_map(pixels[:, :, :1], size)
    if mask.max() <= 0:
        raise ValueError(o.name + ': emissive surface has no baked coverage')
    path = os.path.join(OUT, filename)
    out = oiio.ImageOutput.create(path)
    if not out.open(path, oiio.ImageSpec(size, size, 1, oiio.UINT8)):
        raise RuntimeError(out.geterror())
    try:
        if not out.write_image(np.ascontiguousarray(np.flipud(mask))):
            raise RuntimeError(out.geterror())
    finally:
        out.close()
    log('wrote', filename)


def bake_set(objects, name, bake_size=2048, output_size=1024, *, adjust_uv=None):
    """Pack once per named group. Colour and packed scalar passes stay float until delivery."""
    if output_size not in (512, 1024, 2048) or bake_size < output_size or bake_size & (bake_size - 1):
        raise ValueError('Use a power-of-two bake >= output (512, 1024 or 2048)')
    log('texture set', name, bake_size, '->', output_size)
    improved = unwrap_and_pack(objects, output_size, bake_size)
    if LAYOUTS and not improved:
        apply_layout(objects, LAYOUTS)
    elif adjust_uv:
        adjust_uv(objects, output_size)
    densities = {}
    for o in objects:
        density = face_density(o.data, output_size)
        if not np.isfinite(density).all() or density.min() <= 0:
            raise ValueError('Degenerate UVs: ' + o.name)
        log(o.name, 'median / minimum %.1f / %.1f px per stud' % (np.median(density), density.min()))
        densities[o.name] = density
        # Bake the final UV scale as pixels/metre. Includes reduced backs and boosted print.
        attr = o.data.attributes.new('BakePPM', 'FLOAT', 'FACE')
        attr.data.foreach_set('value', (density * (bake_size / output_size / STUD)).astype(np.float32))
    SCN.render.engine = 'CYCLES'
    SCN.render.bake.target = 'IMAGE_TEXTURES'
    mats = [MATNB[m.name] for m in {m for o in objects for m in o.data.materials}]
    for nb in mats:
        # Four subpixels at 2x, each with its own multi-ray AO and bevel evaluation.
        for node in nb.N:
            if node.type == 'AMBIENT_OCCLUSION':
                node.samples = 6
            elif node.type == 'BEVEL':
                node.samples = 4
        sockets = nb.mat_sockets
        if 'packed' not in sockets:
            sockets['packed'] = nb.n('ShaderNodeCombineXYZ', X=sockets['rough'], Y=sockets['metal'], Z=sockets['height'])
            sockets['ppm'] = nb.n('ShaderNodeAttribute', 'Fac', _attribute_name='BakePPM')
    set_mode(objects, 'OBJECT')

    def emit(key):
        im = bpy.data.images.new(name + '_bake', bake_size, bake_size, float_buffer=True, alpha=False)
        im.colorspace_settings.name = 'Non-Color'
        for nb in mats:
            em = next(n for n in nb.N if n.type == 'EMISSION')
            nb.Lk.new(nb.mat_sockets[key], em.inputs[0])
            nb.tgt.image = im
            nb.N.active = nb.tgt
        SCN.cycles.samples = 1 if key == 'ppm' or bake_size > output_size else 2
        bpy.ops.object.bake(type='EMIT', margin=2 * bake_size // output_size,
                            margin_type='EXTEND', use_clear=True)
        pixels = image_pixels(im)
        bpy.data.images.remove(im)
        if not np.isfinite(pixels).all():
            raise RuntimeError(name + ' non-finite bake: ' + key)
        log(name, 'baked', key)
        return pixels

    ppm = emit('ppm')[:, :, :1].copy()
    mask = ppm[:, :, 0] > .01
    if not mask.any():
        raise RuntimeError(name + ' has no baked UV coverage')
    log(name, 'coverage including padding %.1f%%' % (100 * mask.mean()))
    paths = {}
    def write(channel, data):
        rgb = reduce_map(data, output_size, normal=channel == 'Normal', color=channel == 'Color')
        paths[channel] = name + '_' + channel + '.png'
        to_bpy(name + '_' + channel, np.flipud(rgb).squeeze(),
               'sRGB' if channel == 'Color' else 'Non-Color', save=os.path.join(OUT, paths[channel]))

    colour = pushpull(emit('color')[:, :, :3], mask)
    write('Color', colour)
    if any(getattr(nb, 'opaque', None) is not None for nb in mats):
        # Roblox AlphaMode Overlay: alpha 0 shows the MeshPart Color, alpha 1 shows the map.
        # A shader sets nb.opaque. Surfaces without it stay fully opaque.
        for nb in mats:
            if 'opaque' not in nb.mat_sockets:
                value = getattr(nb, 'opaque', None)
                if value is None:
                    value = nb.N.new('ShaderNodeValue').outputs[0]
                    value.default_value = 1
                nb.mat_sockets['opaque'] = value
        alpha = reduce_map(pushpull(emit('opaque')[:, :, :1], mask), output_size)
        rgb = reduce_map(colour, output_size, color=True)
        paths['Overlay'] = name + '_Overlay.png'
        to_bpy(name + '_Overlay', np.flipud(np.concatenate([rgb[:, :, :3], alpha[:, :, :1]], 2)),
               'sRGB', save=os.path.join(OUT, paths['Overlay']))
    packed = pushpull(emit('packed')[:, :, :3], mask)
    write('Rough', packed[:, :, :1])
    write('Metal', packed[:, :, 1:2])
    normals = normal_pixels(packed[:, :, 2:3], ppm, .1, strength=2.1)
    write('Normal', normals[:, :, :3])
    # Bake one mesh at a time, even for shared materials/atlases. Baking a
    # group mask would put sibling bulbs in each other's masks.
    for o in objects:
        if not o.get('emissive_mask'):
            continue
        for nb in mats:
            if 'mask' not in nb.mat_sockets:
                value = nb.N.new('ShaderNodeValue').outputs[0]
                value.default_value = float('EmissiveStrength' in nb.roblox)
                nb.mat_sockets['mask'] = value
        set_mode([o], 'OBJECT')
        write_emissive(o, emit('mask'), o['emissive_mask'], output_size)
    material = atlas_material(name)
    for o in objects:
        me = o.data
        me.attributes.remove(me.attributes['BakePPM'])
        me.materials.clear()
        me.materials.append(material)
        me.uv_layers.remove(me.uv_layers['Design'])
    return paths, densities
