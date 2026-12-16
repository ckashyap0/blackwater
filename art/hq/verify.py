"""Round-trip check for run_kit deliveries, in a fresh headless Blender process.

blender -b --factory-startup --python-exit-code 1 --python art/hq/verify.py -- art/hq/out/room1_hq
Add --norender after the path when checking a bake-only run.
"""
import json
from pathlib import Path
import sys

import bpy
import numpy as np


def pixels(path, size):
    image = bpy.data.images.load(str(path), check_existing=False)
    try:
        assert tuple(image.size) == (size, size), (path, tuple(image.size))
        rgba = np.empty(size * size * 4, np.float32)
        image.pixels.foreach_get(rgba)
        assert np.isfinite(rgba).all(), path
        return rgba.reshape(-1, 4)[:, :3]
    finally:
        bpy.data.images.remove(image)


def check_geometry(obj, entry, resolution):
    mesh = obj.data
    assert mesh.has_custom_normals, obj.name + ' lost FBX normals'
    assert len(mesh.uv_layers) == 1, obj.name
    assert len(mesh.materials) == 1 and mesh.materials[0].name == entry['texture_set'], obj.name
    normals = np.array([tuple(n.vector) for n in mesh.corner_normals])
    assert np.allclose(np.linalg.norm(normals, axis=1), 1, atol=.001), obj.name
    xyz = np.array([tuple(obj.matrix_world @ vertex.co) for vertex in mesh.vertices])
    size = np.ptp(xyz, axis=0)[[0, 2, 1]]
    centre = ((xyz.min(0) + xyz.max(0)) * .5)[[0, 2, 1]] * [-1, 1, 1]
    assert np.allclose(size, entry['size_studs'], atol=.00001), (obj.name, size)
    assert np.allclose(centre, entry['bbox_centre_from_origin_roblox_studs'], atol=.00001), obj.name
    assert np.allclose(-centre, entry['pivot_offset_roblox_studs'], atol=.00001), obj.name
    anchor = entry['hang_point_from_origin_roblox_studs']
    if anchor:
        assert (np.abs(np.array(anchor) - centre) <= .5 * size + .00001).all(), obj.name
    mesh.calc_loop_triangles()
    assert len(mesh.loop_triangles) == entry['tris'], obj.name
    uv = np.array([tuple(d.uv) for d in mesh.uv_layers[0].data])
    assert uv.min() >= 0 and uv.max() <= 1, obj.name
    tri = mesh.loop_triangles
    indices = [t.polygon_index for t in tri]
    a, b, c = xyz[[tuple(t.vertices) for t in tri]].transpose(1, 0, 2)
    areas = np.linalg.norm(np.cross(b-a, c-a), axis=1) * .5
    x, y, z = uv[[tuple(t.loops) for t in tri]].transpose(1, 0, 2)
    mapped = np.abs(np.linalg.det(np.stack([y-x, z-x], axis=1))) * .5
    assert areas.min() > 0 and mapped.min() > 0, (obj.name, areas.min(), mapped.min())
    return resolution * np.sqrt(np.bincount(indices, mapped) / np.bincount(indices, areas))


def main(folder, previews):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    man = json.loads((folder / 'manifest.json').read_text(encoding='utf-8'))
    kit = man['kit']
    textures = man['texture_sets']
    below = set()
    masks = set()
    for entry in man['meshes']:
        name = entry['name']
        if entry.get('below_view'):
            below.add(entry['prop'])
        settings = entry.get('roblox', {})
        if 'Transparency' in settings:
            assert 0 < settings['Transparency'] <= 1 and settings['CastShadow'] is False, name
        if any(key.startswith('Emissive') for key in settings):
            filename = settings['EmissiveMaskContent']
            assert filename == name + '_Emissive.png', filename
            masks.add(filename)
            strength, tint = settings['EmissiveStrength'], settings['EmissiveTint']
            assert np.isfinite(strength) and strength > 0, name
            assert len(tint) == 3 and all(0 <= x <= 1 for x in tint), name
            rgb = pixels(folder / filename, textures[entry['texture_set']]['output_px'])
            assert np.array_equal(rgb[:, 0], rgb[:, 1]) and np.array_equal(rgb[:, 0], rgb[:, 2]), filename
            assert rgb.max() > .95 and rgb.min() == 0, filename
    assert masks == {f.name for f in folder.glob('*_Emissive.png')}, 'Missing or stale emission masks'
    for name, info in textures.items():
        for key in ('Color', 'Normal', 'Rough', 'Metal'):
            filename = info['maps'][key]
            assert filename == name + '_' + key + '.png', filename
            rgb = pixels(folder / filename, info['output_px'])
            if key == 'Normal':
                assert np.allclose(np.linalg.norm(rgb*2 - 1, axis=1), 1, atol=.012), filename
            elif key == 'Color':
                assert np.ptp(rgb) > .01, filename
    bpy.ops.import_scene.fbx(filepath=str(folder / (kit + '.fbx')), use_custom_normals=True,
                             use_image_search=False)
    objects = {o.name: o for o in bpy.context.scene.objects if o.type == 'MESH'}
    assert set(objects) == {m['name'] for m in man['meshes']}, list(objects)
    samples, rows, visible = {}, {}, {}
    for m in man['meshes']:
        size = textures[m['texture_set']]['output_px']
        obj = objects[m['name']]
        density = check_geometry(obj, m, size)
        samples.setdefault(m['prop'], []).append(density)
        hidden = np.load(folder / '_work' / (m['name'] + '_hidden.npy'))
        visible.setdefault(m['prop'], []).append(np.delete(density, hidden))
        row = rows.setdefault(m['prop'], dict(tris=0, px=size, lo=None, hi=None, custom=True, weighted=0))
        xyz = np.array([tuple(obj.matrix_world @ v.co) for v in obj.data.vertices])
        row['lo'] = xyz.min(0) if row['lo'] is None else np.minimum(row['lo'], xyz.min(0))
        row['hi'] = xyz.max(0) if row['hi'] is None else np.maximum(row['hi'], xyz.max(0))
        row['tris'] += len(obj.data.loop_triangles)
        row['custom'] &= obj.data.has_custom_normals
        # The FBX must carry the exported (weighted) corner normals unchanged.
        rot = np.array(obj.matrix_world.to_3x3().normalized())
        corner = np.array([tuple(n.vector) for n in obj.data.corner_normals]) @ rot.T
        corner /= np.linalg.norm(corner, axis=1, keepdims=True)
        saved = np.load(folder / '_work' / (m['name'] + '_normals.npy'))
        assert saved.shape == corner.shape, (m['name'], saved.shape, corner.shape)
        drift = np.degrees(np.arccos(np.clip(np.einsum('ij,ij->i', corner, saved), -1, 1)))
        row['drift'] = max(row.get('drift', 0), float(drift.max()))
        assert drift.max() < 1.0, (m['name'], 'FBX normals differ from export', drift.max())
        info = man.get('normals', {}).get(m['name'], {})
        row['weighted'] = max(row['weighted'], info.get('weighted_max_deg', 0))
    print('%-11s %6s %6s %9s %9s %9s %-20s %s' % ('Prop', 'Tris', 'Map', 'Vis med', 'Vis min',
                                                  'All min', 'Size studs (X,Y,Z)', 'Normals'))
    for prop, values in samples.items():
        d = np.concatenate(values)
        ref = man['density'][prop]
        stats = [np.median(d), d.min()]
        r = rows[prop]
        span = (r['hi'] - r['lo'])[[0, 2, 1]]
        vis = np.concatenate(visible[prop])
        print('%-11s %6d %6d %9.1f %9.1f %9.1f %-20s %s' % (
            prop, r['tris'], r['px'], np.median(vis) if vis.size else stats[0],
            vis.min() if vis.size else stats[1], stats[1],
            '%.2f x %.2f x %.2f' % tuple(span),
            ('FBX match %.2f deg; weighting moved up to %.0f deg' % (r['drift'], r['weighted'])
             if r['weighted'] > .5 else 'FBX match %.2f deg; plain smooth (soft goods)' % r['drift'])
            if r['custom'] else 'NONE'), flush=True)
        assert np.allclose(stats, [ref['median'], ref['minimum']], atol=.1, rtol=.001), prop
        if previews:
            views = ['front', 'left', 'right', 'detail']
            if prop in below:
                views.append('below')
            for view in views:
                rgb = pixels(folder / 'previews' / (prop + '_' + view + '.png'), 1024)
                assert np.ptp(rgb) > .05, (prop, view)
    if previews:
        assert (folder / (kit + '_previews.png')).is_file()
    print('Verified', kit, len(objects), 'meshes,', len(textures), 'texture sets')


if __name__ == '__main__':
    args = sys.argv[sys.argv.index('--') + 1:]
    main(Path(args[0]).resolve(), '--norender' not in args)
