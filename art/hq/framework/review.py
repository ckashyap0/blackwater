"""Review only the exported atlas materials. Rig objects never enter the FBX."""


def review_kit(kit, props, groups):
    sc = SCN
    sc.render.engine = 'CYCLES' if '--cycles-review' in ARGS else 'BLENDER_EEVEE'
    sc.eevee.taa_render_samples = 12 if QUICK else 24
    sc.cycles.device = 'CPU'
    sc.cycles.samples = 3 if QUICK else 6
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 3
    sc.render.resolution_x = sc.render.resolution_y = 1024
    sc.render.resolution_percentage = 100
    sc.render.image_settings.file_format = 'PNG'
    sc.view_settings.view_transform = 'AgX'
    sc.world = bpy.data.worlds.new('Night shift')
    sc.world.node_tree.nodes['Background'].inputs['Color'].default_value = (.018, .023, .033, 1)

    def link(data):
        ob = bpy.data.objects.new(data.name, data)
        sc.collection.objects.link(ob)
        return ob

    camera = link(bpy.data.cameras.new('Review'))
    sc.camera = camera
    camera.data.type = 'ORTHO'
    camera.data.clip_start = .005
    key = link(bpy.data.lights.new('Practical', 'AREA'))
    key.data.color = (1, .71, .45)
    key.data.shape = 'RECTANGLE'
    fill = link(bpy.data.lights.new('Cool bounce', 'AREA'))
    fill.data.color = (.49, .69, 1)
    support = link(bpy.data.meshes.new('Backing'))
    support.data.from_pydata([(-5,-5,0), (5,-5,0), (5,5,0), (-5,5,0)], [], [(0,1,2,3)])
    plaster = NB('Damp plaster')
    noise = plaster.noise(9, detail=7, rough=.68)
    base = plaster.mixc(noise, (.033,.044,.039), (.136,.142,.119))
    bump = plaster.n('ShaderNodeBump', Height=plaster.noise(160), Distance=.001, Strength=.42)
    shader = plaster.n('ShaderNodeBsdfPrincipled', Base__Color=base, Normal=bump, Roughness=.78)
    plaster.n('ShaderNodeOutputMaterial', None, Surface=shader)
    support.data.materials.append(plaster.mat)
    # Stack extra views after the ordinary rows without a long empty fifth column.
    ceilings = [p for p in props if p.kind == 'ceiling']
    rows = len(props) + (len(ceilings) + 3) // 4
    sheet = np.full((rows*524+12, 4*524+12, 3), .062, np.float32)
    # Roblox draws MeshParts single-sided (DoubleSided off): cull back faces so holes show here too.
    for meshes in groups.values():
        for o in meshes:
            for m in o.data.materials:
                m.use_backface_culling = True
    for row, p in enumerate(props):
        for name, meshes in groups.items():
            for o in meshes:
                o.hide_render = name != p.name
        coords = np.array([tuple(v.co) for o in groups[p.name] for v in o.data.vertices])
        centre = Vector((coords.min(0) + coords.max(0)) * .5)
        span = float(np.ptp(coords, axis=0).max())
        angles = getattr(p, 'views', [(0, 5), (-44, 17), (55, -8)])
        detail = p.detail or (centre, span * .45, 18, 10)
        views = list(zip(('front', 'left', 'right', 'detail'), [*angles, detail[2:]]))
        if p.kind == 'ceiling':
            views.append(('below', (0, -76)))
        for col, (label, (az, el)) in enumerate(views):
            az, el = math.radians(az), math.radians(el)
            direction = Vector((math.sin(az)*math.cos(el), -math.cos(az)*math.cos(el), math.sin(el)))
            q = (-direction).to_track_quat('-Z', 'Y')
            camera.rotation_euler = q.to_euler()
            if col == 3:
                target, width = Vector(detail[0]), detail[1]
            else:
                proj = coords @ np.array(q.to_matrix())
                width = float(np.ptp(proj[:, :2], axis=0).max()) * 1.16
                target = q @ Vector((proj.min(0) + proj.max(0)) * .5)
            camera.location = target + direction * (span * 3)
            camera.data.ortho_scale = width
            wall = p.kind == 'wall'
            support.rotation_euler.x = math.pi / 2 if wall else 0
            # A kit may use a shaft or hub as datum rather than its wall or floor.
            support.location = ((0, float(coords[:,1].max()) + .0001, 0) if wall
                                else (0, 0, float(coords[:,2].min()) - .0001))
            behind = wall and direction.y > 0
            support.hide_render = behind or (not wall and direction.z < 0)
            side = 1 if behind else -1
            up = -1 if label == 'below' else 1
            for lamp, offset, watts, size in ((key, (-.78, side*.92, up*1.17), 52, .79),
                                               (fill, (1.12, side*.55, up*.42), 17, 1.18)):
                lamp.location = centre + Vector(offset)*span
                lamp.rotation_euler = (centre - lamp.location).to_track_quat('-Z', 'Y').to_euler()
                lamp.data.energy = watts * span**2
                lamp.data.size = span * size
            key.data.size_y = span * .28
            path = os.path.join(PREV, p.name + '_' + label + '.png')
            sc.render.filepath = path
            bpy.ops.render.render(write_still=True)
            y, x = 12 + row*524, 12 + col*524
            if label == 'below':
                r, c = divmod(ceilings.index(p), 4)
                y, x = 12 + (len(props)+r)*524, 12 + c*524
            sheet[y:y+512, x:x+512] = reduce_map(from_file(path)[:, :, :3], 512)
            log('review', p.name, label)
    to_bpy('Contact', sheet, save=os.path.join(OUT, kit + '_previews.png'))
    for o in (key, fill, support, camera):
        bpy.data.objects.remove(o, do_unlink=True)
    for meshes in groups.values():
        for o in meshes:
            o.hide_render = False


def review_settings_for_mesh(o, entry):
    # Preview transparency only after export, without affecting opaque atlas users.
    settings = entry.get('roblox', {})
    if 'Transparency' in settings:
        mat = o.data.materials[0].copy()
        mat.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value = 1 - settings['Transparency']
        o.data.materials[0] = mat


def review_export(kit, props):
    """Re-render the delivered FBX and PNGs in isolation without baking them again."""
    with open(os.path.join(OUT, 'manifest.json'), encoding='utf-8') as f:
        manifest = json.load(f)
    if manifest['kit'] != kit:
        raise ValueError('Wrong output directory for ' + kit)
    bpy.ops.import_scene.fbx(filepath=os.path.join(OUT, kit + '.fbx'), use_custom_normals=True,
                             use_image_search=False)
    groups = {p.name: [] for p in props}
    materials = {name: atlas_material(name) for name in manifest['texture_sets']}
    for m in manifest['meshes']:
        o = SCN.objects[m['name']]
        if m['prop'] not in groups:
            o.hide_render = True
            continue
        o.data.transform(Matrix.Scale(STUD, 4) @ o.matrix_world)
        o.matrix_world = Matrix.Identity(4)
        o.data.update()
        o.data.uv_layers[0].name = 'Atlas'
        o.data.materials.clear()
        o.data.materials.append(materials[m['texture_set']])
        review_settings_for_mesh(o, m)
        groups[m['prop']].append(o)
    review_kit(kit, props, groups)
