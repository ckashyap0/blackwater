"""Kit-level API. Texture sets are shared by name. No name means one kit atlas."""
DENSITY_TARGET = {'hand': 256, 'furniture': 128, 'machine': 128, 'large': 64}


def roblox_studs(co):
    # Same half-turn as Retro_KitA at import. Local front is -Z.
    x, y, z = co
    return [round(v * S, 6) for v in (-x, z, y)]


def mesh_record(o, prop, set_name):
    xyz = np.array([tuple(v.co) for v in o.data.vertices])
    lo, hi = xyz.min(0), xyz.max(0)
    centre = roblox_studs((lo + hi) * .5)
    entry = dict(name=o.name, prop=prop.name, texture_set=set_name,
                 size_studs=list(map(abs, roblox_studs(hi - lo))),
                 bbox_centre_from_origin_roblox_studs=centre,
                 pivot_offset_roblox_studs=[-v for v in centre],
                 hang_point_from_origin_roblox_studs=None,
                 tris=sum(len(poly.vertices) - 2 for poly in o.data.polygons),
                 mounting=o['note'], front=prop.front)
    if prop.hang is not None:
        entry['hang_point_from_origin_roblox_studs'] = roblox_studs(prop.hang)
    return entry


def run_kit(kit, props, specs, *, resolutions=None):
    """Each resolutions[set] is (bake_px, output_px). A set may span multiple props."""
    global SURFMAT, MATNB
    resolutions = resolutions or {}
    SCN.cycles.device = 'CPU'
    names = {s for p in props for slots in p.slots.values() for s in slots}
    SURFMAT = {s: build_surface(s, specs[s]) for s in sorted(names)}
    MATNB = {nb.mat.name: nb for nb in SURFMAT.values()}
    groups, sets = {}, {}
    manifest = dict(kit=kit, metres_per_stud=STUD, import_scale=100, meshpart_scale=.01,
                    axes='Roblox local (-x, z, y) from Blender. Y up, -Z front.',
                    normal_format='OpenGL tangent +Y', texture_sets={}, meshes=[], density={})
    totals = {}
    for prop in props:
        name = prop.texture_set or kit + '_Atlas'
        if not name.replace('_', '').replace('-', '').isalnum() or prop.name in groups:
            raise ValueError('Invalid set or duplicate prop: ' + prop.name)
        meshes = finish_prop(prop, SCN.collection)
        groups[prop.name] = meshes
        sets.setdefault(name, []).extend(meshes)
        entries = [mesh_record(o, prop, name) for o in meshes]
        total = sum(m['tris'] for m in entries)
        totals[prop.name] = total
        log(prop.name, total, 'tris')
        if prop.tri_limit and total >= prop.tri_limit:
            raise ValueError('%s exceeds budget: %d >= %d' % (prop.name, total, prop.tri_limit))
        manifest['meshes'].extend(entries)

    if '--shape' in ARGS:
        # Geometry check only: clay material, review renders, no bake and no export.
        for p in props:
            for o in groups[p.name]:
                per = {}
                for poly in o.data.polygons:
                    key = o.data.materials[poly.material_index].name[2:]
                    per[key] = per.get(key, 0) + len(poly.vertices) - 2
                log(o.name, 'tris by surface', sorted(per.items(), key=lambda kv: -kv[1]))
        clay = bpy.data.materials.new('Clay')
        bsdf = clay.node_tree.nodes['Principled BSDF']
        bsdf.inputs['Base Color'].default_value = (.55, .55, .52, 1)
        bsdf.inputs['Roughness'].default_value = .55
        for meshes in groups.values():
            for o in meshes:
                o.data.materials.clear()
                o.data.materials.append(clay)
        review_kit(kit, props, groups)
        log('SHAPE ONLY', kit, totals)
        return

    density = {}
    for name, objects in sets.items():
        bake, output = resolutions.get(name, (2048, 1024))
        if QUICK:
            bake = output
        paths, values = bake_set(objects, name, bake, output)
        manifest['texture_sets'][name] = dict(bake_px=bake, output_px=output, maps=paths)
        density.update(values)

    lines = [kit + ' | output pixels per stud, per polygon. "Visible" leaves out the faces the packer '
             'deliberately starves (wall side, linings); "All min" includes them.',
             '%-20s %6s  %-10s %8s %11s %8s %8s' % ('Prop', 'Tris', 'Class', 'Vis med', 'Visible min',
                                                   'All min', 'Target')]
    for p in props:
        samples = np.concatenate([density[o.name] for o in groups[p.name]])
        seen = np.concatenate([np.delete(density[o.name], list(o.get('hidden_faces', [])))
                               for o in groups[p.name]])
        med, low = float(np.median(samples)), float(samples.min())
        vis = float(seen.min()) if seen.size else low
        vmed = float(np.median(seen)) if seen.size else med
        target = DENSITY_TARGET[p.density_class]
        lines.append('%-20s %6d  %-10s %8.2f %11.2f %8.2f %8d' %
                     (p.name, totals[p.name], p.density_class, vmed, vis, low, target))
        warn = [k for k, v in [('visible median', vmed), ('visible minimum', vis)] if v < target]
        if warn:
            lines.append('WARN %s %s below %d px/stud' % (p.name, ' and '.join(warn), target))
        manifest['density'][p.name] = dict(density_class=p.density_class, target=target,
                                           median=round(med, 3), minimum=round(low, 3),
                                           visible_median=round(vmed, 3), visible_minimum=round(vis, 3),
                                           warn=warn)
    report = '\n'.join(lines) + '\n'
    print(report, flush=True)
    with open(os.path.join(OUT, kit + '_report.txt'), 'w', encoding='utf-8') as f:
        f.write(report)
    with open(os.path.join(OUT, 'manifest.json'), 'w', encoding='utf-8') as f:
        json.dump(manifest, f, indent=2)

    # Use copies in studs so the review rig can work in metres, even if rendering fails.
    copies = []
    for p in props:
        for o in groups[p.name]:
            name = o.name
            o.name = name + '_metres'
            clone = o.copy()
            clone.name = name
            clone.data = o.data.copy()
            SCN.collection.objects.link(clone)
            clone.data.transform(Matrix.Scale(S, 4))
            clone.data.update()
            if not p.soft and not clone.data.has_custom_normals:
                raise RuntimeError('Lost custom normals before FBX export: ' + name)
            # Record the exported corner normals for verify.py, and how far the weighting
            # moved them from plain smooth normals (same sharp edges, no custom data).
            custom = np.array([tuple(n.vector) for n in clone.data.corner_normals])
            np.save(os.path.join(TMP, name + '_normals.npy'), custom)
            np.save(os.path.join(TMP, name + '_hidden.npy'), np.array(list(o.get('hidden_faces', [])), int))
            plain = clone.data.copy()
            if 'custom_normal' in plain.attributes:
                plain.attributes.remove(plain.attributes['custom_normal'])
            base = np.array([tuple(n.vector) for n in plain.corner_normals])
            bpy.data.meshes.remove(plain)
            moved = np.degrees(np.arccos(np.clip(np.einsum('ij,ij->i', custom, base), -1, 1)))
            manifest['normals'] = manifest.get('normals', {})
            manifest['normals'][name] = dict(custom=bool(clone.data.has_custom_normals),
                                             weighted_max_deg=round(float(moved.max()), 2),
                                             weighted_mean_deg=round(float(moved.mean()), 3))
            copies.append(clone)
    with open(os.path.join(OUT, 'manifest.json'), 'w', encoding='utf-8') as f:
        json.dump(manifest, f, indent=2)
    set_mode(copies, 'OBJECT')
    # FBX writes LayerElementNormal from corner_normals. OFF means "Normals Only".
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, kit + '.fbx'), use_selection=True,
                             object_types={'MESH'}, apply_unit_scale=True, axis_forward='-Z',
                             axis_up='Y', mesh_smooth_type='OFF', use_tspace=True,
                             use_mesh_modifiers=False, bake_anim=False, path_mode='RELATIVE')
    for clone in copies:
        bpy.data.objects.remove(clone, do_unlink=True)
    for meshes in groups.values():
        for o in meshes:
            o.name = o.name.removesuffix('_metres')
    if not NORENDER:
        review_kit(kit, props, groups)
    log('DONE', kit)
