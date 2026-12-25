"""Floor 3 batch 4, the filter hall's job (C2, C3). Gate 2: grey shapes at the right size. Photos: tasks/R63_bar/refs.md.

Built in STUDS, scaled to metres at the end of each builder. Front is -Y, the table stands on z = 0, the panel has its back at y = 0 and its middle at z = 0.
  python art/hq/assemble.py art/hq/kits/f3_wash.py <out.py>
  blender -b --factory-startup --python <out.py> -- <folder> --rough      shapes only: sizes.json, sheet pictures, one FBX
"""
KIT = 'F3Wash'
LIMIT = {}        # mesh name -> most triangles (tasks/R63_quality_bar.md)
AT = {}           # moving part -> (pivot in studs, axis)
WALL = 2.35       # table centre to the basin wall, with the table in line with the pedestals (x 67.65, wall at 70)


def mesh(name, limit, cls='hand', kind='floor'):
    p = Prop(name, kind, texture_set=KIT, density_class=cls)
    p.tri_limit = limit; LIMIT[name] = limit
    return p


def metres(p):
    for b in p.parts.values(): bmesh.ops.scale(b, vec=Vector((STUD,) * 3), verts=b.verts)
    return p


def arc(c, r, a0, a1, n, plane='YZ'):
    out = []
    for i in range(n + 1):
        a = math.radians(a0 + (a1 - a0) * i / n); u, v = r * math.cos(a), r * math.sin(a)
        out.append((c[0], c[1] + u, c[2] + v) if plane == 'YZ' else (c[0] + u, c[1], c[2] + v))
    return out


def shift(faces, dx, dz):
    for v in {v for f in faces for v in f.verts}: v.co.x += dx; v.co.z += dz


def frame_at(p, key, w, h, prof, x, y0, zc):
    shift(rect_frame(p, key, w, h, prof, y0=y0, zc=zc), x, 0)


def flange(p, key, at, axis, r, t=.07, bolts=4, seg=16):
    p.cyl(key, r, t, at, axis=axis, seg=seg, bevel=.015)
    for i in range(bolts):
        a = TAU * (i + .5) / bolts; u, v = r * .74 * math.cos(a), r * .74 * math.sin(a); s = t / 2
        if axis == 'Z': p.cyl('Bolt', .035, .05, (at[0] + u, at[1] + v, at[2] + s + .02), seg=6, bevel=0)
        else: p.cyl('Bolt', .035, .05, (at[0] + u, at[1] - s - .02, at[2] + v), axis='Y', seg=6, bevel=0)


# ---------------------------------------------------------------------------- C3 wash table (Ann Arbor 1938: one table per filter, pipes in the open front)
def table_body():
    p = mesh('WashTableBody', 2400, 'machine')
    p.box('Dark', (2.36, 1.16, .26), (0, 0, .13), bevel=.03, seg=1)
    for s in (-1, 1): p.box('Green', (.09, 1.0, 2.8), (s * 1.06, .03, 1.64), bevel=.02, seg=1)
    p.box('Green', (2.1, .08, 2.8), (0, .49, 1.64), bevel=.02, seg=1)
    frame_at(p, 'Green', 2.24, 2.8, [(.015, .1), (0, .085), (0, -.02), (.02, -.04), (.24, -.04), (.27, -.01), (.27, .085), (.255, .1)], 0, -.5, 1.64)      # cast front frame round the opening
    p.box('Green', (.2, .1, 2.3), (0, -.5, 1.64), bevel=.02, seg=1)
    for x in (-1.0, 1.0):
        for z in (.36, 1.64, 2.92): p.cyl('Bolt', .04, .04, (x, -.555, z), axis='Y', seg=6, bevel=0)
    # slab with a drip edge: a lip hangs below, set back from the face
    p.box('Bench', (2.6, 1.4, .13), (0, 0, 3.135), bevel=.03, seg=2)
    p.box('Bench', (2.48, 1.28, .05), (0, 0, 3.05), bevel=.015, seg=1)
    # two pipes from the levers down into the floor, one from the glass through the back into the basin wall
    for x in (-.5, .5):
        p.cyl('Pipe', .13, 2.76, (x, -.02, 1.64), seg=14, bevel=0)
        p.lathe('Pipe', [(.27, .24), (.27, .325), (.255, .34), (.12, .34)], (x, -.02, 0), seg=16)      # its bolts would sit behind the frame, nobody sees them
        p.lathe('Pipe', [(.12, 1.685), (.2, 1.685), (.212, 1.7), (.212, 1.745), (.202, 1.755), (.202, 1.765), (.212, 1.775), (.212, 1.82), (.2, 1.835), (.12, 1.835)], (x, -.02, 0), seg=16)      # two flanges face to face
        p.lathe('Brass', [(.13, 2.255), (.2, 2.34), (.2, 2.54), (.13, 2.625)], (x, -.02, 0), seg=6)
    z = 1.0
    p.cyl('Pipe', .13, WALL - .05, (0, .05 + (WALL - .05) / 2, z), axis='Y', seg=14, bevel=0)
    p.sweep('Pipe', [(0, .1, z), (-.06, .03, z), (-.16, -.01, z), (-.5, -.02, z)], .1, seg=11); p.lathe('Pipe', [(0, -.16), (.075, -.142), (.13, -.095), (.158, -.03), (.158, .06), (.12, .1)], (0, .08, z), axis='Y', seg=14); p.cyl('Pipe', .15, .1, (-.34, -.018, z), axis='X', seg=14, bevel=0)      # a cast elbow where it turns, a collar where it joins
    for y in (.6, WALL - .05): p.cyl('Pipe', .28, .08, (0, y, z), axis='Y', seg=16, bevel=.012)
    for i in range(4):
        k = TAU * (i + .5) / 4
        for y in (.66, WALL - .11): p.cyl('Bolt', .035, .05, (.21 * math.cos(k), y, z + .21 * math.sin(k)), axis='Y', seg=6, bevel=0)
    return metres(p)


LEVER = {'_Air': -.28, '_Wash': .28}
ROUND = 1.5       # more sides on glass, gauge and levers: 3,200 triangles agreed on 24 December


def sides(n): return int(round(n * ROUND / 2)) * 2


def table_top():
    p = mesh('WashTableTop', 3200); t = 3.2
    for x in LEVER.values():
        # slotted plate: two cheeks on a rounded cast base, the arm swings between them
        for s in (-1, 1): p.box('Enamel', (.2, .62, .07), (x + s * .15, -.3, t + .035), bevel=.02, seg=1)
        for y in (-.58, -.02): p.box('Enamel', (.12, .08, .07), (x, y, t + .035), bevel=.0)
        for s in (-1, 1):
            p.box('Steel', (.05, .3, .2), (x + s * .1, -.3, t + .15), bevel=0)
            for y in (-.53, -.07): p.cyl('Bolt', .028, .02, (x + s * .18, y, t + .078), seg=6, bevel=0)
        p.cyl('Steel', .045, .3, (x, -.3, t + .17), axis='X', seg=8, bevel=.01)
    # gauge: white dial in a deep case on a pipe (Thornton 1926)
    gx, gy, gz = -.82, .3, 4.02
    p.cyl('Brass', .05, .5, (gx, gy, t + .22), seg=8, bevel=0); p.cyl('Brass', .11, .08, (gx, gy, t + .04), seg=6, bevel=.01); p.cyl('Brass', .09, .09, (gx, gy, t + .36), seg=6, bevel=.01)
    p.lathe('Black', [(0, .13), (.385, .13), (.42, -.13), (.42, -.18), (.35, -.19), (.34, -.12)][::-1], (gx, gy, gz), axis='Y', seg=sides(24))
    p.cyl('Face', .345, .02, (gx, gy - .12, gz), axis='Y', seg=sides(24), bevel=0)
    # sight glass (Walton 1927): brass ends, two guard rods, pale plate behind
    x, y = .82, .24
    p.lathe('Brass', [(.3, t), (.3, t + .06), (.24, t + .08), (.24, t + .2), (.27, t + .22), (.27, t + .28), (.2, t + .28)], (x, y, 0), seg=sides(16))
    p.lathe('Brass', [(.2, t + 1.38), (.27, t + 1.38), (.27, t + 1.44), (.235, t + 1.49), (.19, t + 1.555), (.08, t + 1.6), (0, t + 1.6)], (x, y, 0), seg=sides(16))
    for s in (-1, 1): p.cyl('Brass', .022, 1.12, (x + s * .245, y - .06, t + .83), seg=6, bevel=0)
    p.box('Cream', (.74, .035, 1.2), (x, y + .3, t + .83), bevel=.012, seg=1)
    p.box('Dark', (.3, .012, .03), (x, y + .278, t + .52), bevel=0)                      # the marked line the float sinks to
    for s in (-1, 1): p.box('Brass', (.05, .3, .05), (x + s * .2, y + .16, t + 1.41), bevel=0); p.screw('Bolt', (x + s * .31, y + .28, t + .83), (0, -1, 0), r=.025)
    # filter number, tilted to the reader
    p.box('Cream', (.46, .04, .3), (0, .42, t + .19), rot=(-.35, 0, 0), bevel=.01, seg=1); p.box('Steel', (.3, .14, .05), (0, .45, t + .025), bevel=.01, seg=1)
    p.part('_Needle', 'gauge needle, turns about its own Y'); p.box('Black', (.022, .012, .3), (gx, gy - .158, gz + .09), bevel=0); p.cyl('Black', .035, .02, (gx, gy - .163, gz), axis='Y', seg=8, bevel=0)
    AT['WashTableTop_Needle'] = ((gx, gy - .14, gz), 'Y')
    for suf, x0 in LEVER.items():
        p.part(suf, 'lever: up = 0, down towards the player = 1, 75 degrees about X')
        p.cyl('Black', .09, .11, (x0, -.3, t + .17), axis='X', seg=sides(10), bevel=.01)
        rings = []
        for h, w, d in ((.06, .035, .05), (.3, .03, .042), (.42, .06, .06), (.74, .068, .068), (.8, .04, .04)):
            rings.append([(x0 + w * math.cos(k), -.3 + d * math.sin(k), t + .17 + h) for k in [TAU * j / sides(8) for j in range(sides(8))]])
        loft(p, 'Black', rings); b = p.bm()
        f = b.faces.new([b.verts.new(Vector(v)) for v in rings[-1]]); p._finish_faces([f], 'Black')
        AT['WashTableTop' + suf] = ((x0, -.3, t + .17), 'X')
    p.part('_Float', 'white float, slides along Z'); p.lathe('Face', [(0, t + 1.14), (.12, t + 1.17), (.13, t + 1.22), (.12, t + 1.27), (0, t + 1.3)], (.82, .24, 0), seg=sides(12))
    AT['WashTableTop_Float'] = ((.82, .24, t + 1.22), 'slide Z, .7 studs down to the marked line')
    p.part('_Glass', 'the tube, see-through in the game; the water in it is a part made by the script'); p.cyl('Glass', .2, 1.12, (.82, .24, t + .83), seg=sides(16), bevel=0)
    p.main(); return metres(p)


# ---------------------------------------------------------------------------- C2 lamp panel (Waltham Abbey 1967: pale sheet, thin dark lines, small round lamps)
# Read as you come down the stair: 1 to 3 on the left, 4 to 6 on the right, the nearest at the bottom.
CELL = {i + 1: (s * 1.62, -.86 + .86 * (i % 3), s) for i, s in enumerate((-1, -1, -1, 1, 1, 1))}
LAMPS = (('Service', .28), ('Wash', .74), ('Washing', 1.2))


def filter_panel():
    p = mesh('FilterPanel', 5000, kind='wall'); f = -.14
    p.box('Cream', (5.86, .12, 3.46), (0, -.08, 0), bevel=.012, seg=1)
    for x in (-2.94, 0, 2.94):
        for z in (-1.74, 1.74): p.screw('Bolt', (x, -.22, z), (0, -1, 0), r=.035)
    p.box('Dark', (1.3, .04, .34), (0, f - .02, 1.5), bevel=.012, seg=1)                 # FILTERS
    for s in (-1, 1): p.screw('Bolt', (s * .58, f - .04, 1.5), (0, -1, 0), r=.025)
    p.box('Line', (.07, .03, 2.72), (0, f - .01, -.06), bevel=.008, seg=1)                          # the main between the two rows
    for i in range(4): p.box('Line', (.5, .03, .035), (0, f - .012, -1.36 - .075 * i), bevel=.008, seg=1)   # the stair, at the near end
    for n, (x, z, s) in CELL.items():
        frame_at(p, 'Line', 2.5, .7, [(0, .01), (0, -.02), (.01, -.03), (.035, -.03), (.045, -.02), (.045, .01)], x, f, z)            # the basin
        p.box('Line', (.34, .03, .045), (s * .2, f - .012, z), bevel=.008, seg=1)
        p.box('Enamel', (.56, .05, .56), (x - .92, f - .02, z), bevel=.014, seg=1)                         # number plate
        for _, dx in LAMPS: p.lathe('Brass', [(.1, -.02), (.125, -.07), (.15, -.07), (.17, 0)], (x - .52 + dx, f, z + .05), axis='Y', seg=16)
    for s in (-1, 1):
        for _, dx in LAMPS: p.box('Enamel', (.445, .03, .16), (s * 1.62 - .52 + dx, f - .012, 1.36), bevel=.008, seg=1)    # one word over each column of lamps
    for n, (x, z, s) in CELL.items():
        for name, dx in LAMPS:
            p.part('_Lamp_%d_%s' % (n, name), 'lens, lit by the client'); p.lathe('Lens', [(0, -.112), (.045, -.106), (.08, -.075), (.1, 0)], (x - .52 + dx, f, z + .05), axis='Y', seg=14)
    b = p.bm(''); bmesh.ops.delete(b, geom=[f for f in b.faces if f.normal.y > .5 or f.calc_center_median().y > -.139 and abs(f.normal.y) < .5 and (abs(f.calc_center_median().x) > 2.9 or abs(f.calc_center_median().z) > 1.7)], context='FACES')      # FilterPanelBack covers the sheet, the rest lies on it: faces nobody can see took a third of the texture
    p.main(); return metres(p)


def filter_panel_back():
    """What you see when you come from the hall: green sheet, folded stiffeners, the cable box, two posts to the floor, 5.7 below the middle."""
    p = mesh('FilterPanelBack', 900, 'machine', kind='wall')
    p.box('Green', (5.96, .05, 3.56), (0, .0, 0), bevel=.012, seg=1)
    rect_frame(p, 'Green', 6.0, 3.6, [(.015, 0), (0, -.015), (0, -.2), (.02, -.22), (.1, -.22), (.12, -.2), (.12, -.12)], y0=0, zc=0)      # the frame round the front, here because the front needs all of its texture
    b = p.bm(''); b.normal_update(); bmesh.ops.delete(b, geom=[f for f in b.faces if len(f.verts) == 4 and .3 < f.normal.y < .99 and -.1 < f.calc_center_median().y < -.03], context='FACES')      # its inside, against the sheet
    for z in (-1.1, 1.1): p.box('Green', (5.5, .12, .2), (0, .08, z), bevel=.025, seg=1)
    p.box('Green', (.2, .11, 1.98), (0, .075, 0), bevel=.025, seg=1)
    p.box('Dark', (1.0, .3, .7), (-1.1, .17, -.1), bevel=.03, seg=1)                          # cable box, its lid held by four screws
    for x in (-1.5, -.7):
        for z in (-.36, .16): p.cyl('Bolt', .035, .03, (x, .33, z), axis='Y', seg=8, bevel=0)
    p.sweep('Steel', [(-1.1, .17, -.44), (-1.1, .17, -1.45), (-1.14, .18, -1.6), (-1.26, .2, -1.71), (-2.0, .22, -1.84), (-2.15, .22, -1.9), (-2.22, .22, -2.05), (-2.22, .22, -5.62)], .06, seg=8)
    for s in (-1, 1):
        p.box('Green', (.2, .16, 5.8), (s * 2.4, .1, -2.76), bevel=.02, seg=1); p.box('Green', (.6, .7, .08), (s * 2.4, .1, -5.66), bevel=.015, seg=1)
        for z in (-1.4, -.2, 1.0): p.cyl('Bolt', .04, .04, (s * 2.4, .2, z), axis='Y', seg=6, bevel=0)
        for u in (-.2, .2):
            for v in (-.17, .37): p.cyl('Bolt', .05, .06, (s * 2.4 + u, v, -5.6), seg=6, bevel=0)
    return metres(p)


GROUPS = {'Wash table': ['WashTableBody', 'WashTableTop'], 'Lamp panel': ['FilterPanel', 'FilterPanelBack']}


def props(): return [table_body(), table_top(), filter_panel(), filter_panel_back()]


# ---------------------------------------------------------------------------- gate 2: grey pictures and a table of sizes
GREY = {'Glass': .5, 'Water': .4, 'Pipe': .2, 'Line': .06, 'Lens': .55, 'Black': .05, 'Face': .75, 'Cream': .7, 'Paper': .8, 'Milk': .9, 'Brass': .42, 'Wheel': .22, 'Enamel': .65, 'Tube': .5, 'Steel': .5, 'Bench': .06, 'Dark': .08, 'Rubber': .05}

WORDS = {'WashTableTop': [('AIR', .1, (-.28, -.71, 3.12)), ('WASH', .1, (.28, -.71, 3.12))],
         'FilterPanel': [('FILTERS', .2, (0, -.19, 1.5))] + [(str(n), .36, (x - .92, -.19, z)) for n, (x, z, s) in CELL.items()]
         + [(w, .07, (s * 1.62 - .52 + dx, -.172, 1.36)) for s in (-1, 1) for w, dx in (('IN SERVICE', .28), ('WASH', .74), ('WASHING', 1.2))]}

def rough(ps):
    objs, sizes = {}, {}
    for p in ps:
        tot = 0; objs[p.name] = []
        for suf, b in p.parts.items():
            bmesh.ops.triangulate(b, faces=b.faces[:]); me = bpy.data.meshes.new(p.name + suf); b.to_mesh(me); tot += len(me.polygons)
            for s in p.slots[suf]:
                g = GREY.get(s, .3); m = bpy.data.materials.get('g_' + s) or bpy.data.materials.new('g_' + s)
                m.use_nodes = True; bs = m.node_tree.nodes['Principled BSDF']; bs.inputs['Base Color'].default_value = (g, g, g, 1); bs.inputs['Roughness'].default_value = .6; me.materials.append(m)
            o = bpy.data.objects.new(p.name + suf, me); SCN.collection.objects.link(o); objs[p.name].append(o)
            c = np.array([v.co for v in me.vertices]) / STUD; lo, hi = c.min(0), c.max(0)
            sizes[p.name + suf] = dict(size_studs=[round(float(x), 3) for x in hi - lo], low=[round(float(x), 3) for x in lo], high=[round(float(x), 3) for x in hi], tris=len(me.polygons),
                                       **({'pivot': AT[p.name + suf][0], 'moves': AT[p.name + suf][1]} if p.name + suf in AT else {}))
        sizes[p.name]['limit'] = LIMIT[p.name]; sizes[p.name]['all_tris'] = tot; print('%-20s %5d of %5d %s  %s' % (p.name, tot, LIMIT[p.name], 'ok' if tot <= LIMIT[p.name] else 'OVER', sizes[p.name]['size_studs']))
    json.dump(sizes, open(os.path.join(OUT, 'sizes.json'), 'w'), indent=1)
    bpy.ops.object.select_all(action='DESELECT')
    for l in objs.values():
        for o in l: o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, KIT + '_rough.fbx'), use_selection=True, object_types={'MESH'}, mesh_smooth_type='FACE', bake_anim=False)
    if NORENDER: return
    sc = SCN; sc.render.engine = 'CYCLES'; sc.cycles.samples = 14; sc.cycles.use_denoising = True; sc.render.resolution_x, sc.render.resolution_y = 560, 560
    sc.world = bpy.data.worlds.new('w'); sc.world.use_nodes = True; sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.5, .5, .5, 1); sc.world.node_tree.nodes['Background'].inputs[1].default_value = .5
    helper = bpy.data.materials.new('h'); helper.use_nodes = True; helper.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.2, .2, .2, 1)
    def slab(name, size, at):
        me = bpy.data.meshes.new(name); b = bmesh.new(); bmesh.ops.create_cube(b, size=1); bmesh.ops.scale(b, vec=Vector(size) * STUD, verts=b.verts); bmesh.ops.translate(b, vec=Vector(at) * STUD, verts=b.verts); b.to_mesh(me); b.free()
        me.materials.append(helper); o = bpy.data.objects.new(name, me); sc.collection.objects.link(o); return o
    floor = slab('floor', (30, 30, .1), (0, 0, -.05)); wall = slab('wall', (30, .1, 12), (0, .05, 6)); man = slab('man', (1.2, .6, 5.2), (0, 0, 2.6))
    texts = []
    for k, s, h, at in [(k, *w) for k, l in WORDS.items() for w in l]:
        cu = bpy.data.curves.new(s, 'FONT'); cu.body = s; cu.size = h * 1.39 * STUD; cu.align_x = 'CENTER'; cu.align_y = 'CENTER'; cu.font = bpy.data.fonts.load(FONTB, check_existing=True)
        o = bpy.data.objects.new(s, cu); o.location = Vector(at) * STUD; o.rotation_euler = (math.pi / 2, 0, 0); m = bpy.data.materials.new('t'); m.diffuse_color = (0, 0, 0, 1); m.use_nodes = True
        m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0, 0, 0, 1); cu.materials.append(m); sc.collection.objects.link(o); texts.append((k.strip(), o))
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.angle = math.radians(38)
    sun = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sun.data.energy = 2.6; sun.data.angle = .1; sun.rotation_euler = (math.radians(48), 0, math.radians(-38)); sc.collection.objects.link(sun)
    VIEW = {'Wash table': ((0, .2, 2.4), 9.5, 0), 'Lamp panel': ((0, 0, 0), 12.5, 2)}
    for g, names in GROUPS.items():
        (tx, ty, tz), dist, mode = VIEW[g]
        for n, l in objs.items():
            for o in l: o.hide_render = n not in names; o.location = (0, 0, 0)
        for n, o in texts: o.hide_render = n not in names
        floor.hide_render = mode == 2; wall.hide_render = mode in (0, 3); man.hide_render = mode in (2, 3); man.location = (2.9 * STUD, -.6 * STUD, 0)
        for i, (az, el) in enumerate(((0, 8), (38, 16), (-52, 24))):
            a, e = math.radians(az), math.radians(el); t = Vector((tx, ty, tz)); v = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
            cam.location = (t + v * dist) * STUD; cam.rotation_euler = (-v).to_track_quat('-Z', 'Y').to_euler()
            sc.render.filepath = os.path.join(PREV, '%s_%d.png' % (g.replace(' ', '_'), i)); bpy.ops.render.render(write_still=True)


def main():
    ps = props()
    if '--rough' in ARGS: rough(ps)
    else: raise SystemExit('paint comes after gate 2')


if not os.environ.get('BW_NOMAIN'):
    main()
