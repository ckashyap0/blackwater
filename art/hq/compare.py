"""Read two run_kit deliveries in headless Blender and report raw and on-surface map errors.

blender -b --factory-startup --python-exit-code 1 --python art/hq/compare.py -- BASELINE REBUILD
The first directory is read-only. Writes comparison.json in the second directory.
"""
import json
from pathlib import Path
import sys

import bpy
import numpy as np
import OpenImageIO as oiio

CHANNELS = ('Color', 'Normal', 'Rough', 'Metal')


def delivery(folder):
    manifest = json.loads((folder / 'manifest.json').read_text(encoding='utf-8'))
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(folder / (manifest['kit'] + '.fbx')),
                             use_custom_normals=True, use_image_search=False)
    data = {}
    for entry in manifest['meshes']:
        name = entry['name']
        obj = bpy.context.scene.objects[name]
        mesh = obj.data
        xyz = np.array([tuple(obj.matrix_world @ v.co) for v in mesh.vertices])
        uv = np.array([tuple(d.uv) for d in mesh.uv_layers[0].data])
        tri = mesh.loop_triangles
        loops = np.array([t.loops[:] for t in tri])
        verts = np.array([t.vertices[:] for t in tri])
        a, b, c = xyz[verts].transpose(1, 0, 2)
        areas = np.linalg.norm(np.cross(b-a, c-a), axis=1) * .5
        x, y, z = uv[loops].transpose(1, 0, 2)
        mapped = np.abs(np.linalg.det(np.stack((y-x, z-x), axis=1))) * .5
        poly = np.array([t.polygon_index for t in tri])
        size = manifest['texture_sets'][entry['texture_set']]['output_px']
        density = size * np.sqrt(np.bincount(poly, mapped) / np.bincount(poly, areas))
        hidden = np.load(folder / '_work' / (name + '_hidden.npy'))
        visible = np.ones(len(density), bool)
        visible[hidden] = False
        # Bevel can change the polygon order between processes. Match a face by its
        # corner positions, never by a face number or a position in the atlas.
        corners = [tuple(xyz[loop.vertex_index]) for loop in mesh.loops]
        faces = [tuple(sorted(corners[i] for i in face.loop_indices)) for face in mesh.polygons]
        keys = [(faces[f.index], corners[i]) for f in mesh.polygons for i in f.loop_indices]
        data[name] = dict(entry=entry, uv=uv, faces=faces, keys=keys,
                          loops=loops, poly=poly, visible=visible, areas=areas, density=density)
        assert len(tri) == entry['tris']
    return manifest, data


def samples(old, new):
    # Follow the same triangle barycentrics to the old and new UVs, including
    # across seams. Draw uniformly by physical area on commonly visible faces.
    old_uv = dict(zip(old['keys'], old['uv']))
    old_visible = dict(zip(old['faces'], old['visible']))
    remap = np.array([old_uv[key] for key in new['keys']])
    common = new['visible'] & [old_visible[key] for key in new['faces']]
    area = new['areas'] * common[new['poly']]
    if not area.any():
        area = new['areas']
    random = np.random.default_rng(1962)
    selected = random.choice(len(area), 65536, p=area / area.sum())
    weights = random.dirichlet([1, 1, 1], size=len(selected))
    return [np.einsum('ij,ijk->ik', weights, uv[new['loops'][selected]]) for uv in (remap, new['uv'])]


def bilinear(rgb, uv):
    size = len(rgb)
    x, y = np.clip(uv.T * size - .5, 0, size - 1.000001)
    i, j = x.astype(int), y.astype(int)
    a, b = (x-i)[:, None], (y-j)[:, None]
    return ((1-b) * ((1-a) * rgb[j, i] + a * rgb[j, i+1])
            + b * ((1-a) * rgb[j+1, i] + a * rgb[j+1, i+1]))


def main(before, after):
    if before.resolve() == after.resolve():
        raise ValueError('Choose a separate rebuild directory')
    a, original = delivery(before)
    b, rebuilt = delivery(after)
    assert a['kit'] == b['kit'] and original.keys() == rebuilt.keys()
    rows = {}
    for name, old in original.items():
        new = rebuilt[name]
        entry = new['entry']
        for field in ('tris', 'size_studs', 'texture_set', 'pivot_offset_roblox_studs'):
            assert entry[field] == old['entry'][field], (name, field, old['entry'][field], entry[field])
        assert sorted(old['faces']) == sorted(new['faces']), (name, 'FBX face coordinates changed')
        coords = samples(old, new)
        raw, surface = {}, {}
        for channel in CHANNELS:
            filename = entry['texture_set'] + '_' + channel + '.png'
            maps = [oiio.ImageBuf(str(folder / filename)).get_pixels(oiio.FLOAT)[::-1, :, :3]
                    for folder in (before, after)]
            assert maps[0].shape == maps[1].shape
            raw[channel] = round(float(np.abs(maps[0] - maps[1]).mean() * 255), 5)
            x, y = [bilinear(rgb, uv) for rgb, uv in zip(maps, coords)]
            surface[channel] = round(float(np.abs(x - y).mean() * 255), 5)
        medians = [round(float(np.median(d['density'][d['visible']] if d['visible'].any()
                                        else d['density'])), 3) for d in (old, new)]
        rows[name] = dict(tris=entry['tris'], size=entry['size_studs'], visible_medians=medians,
                          atlas_mae=raw, surface_mae=surface)
        print(name, medians, list(raw.values()), list(surface.values()), flush=True)
    (after / 'comparison.json').write_text(json.dumps(rows, indent=2), encoding='utf-8')


if __name__ == '__main__':
    main(*map(Path, sys.argv[sys.argv.index('--') + 1:]))

