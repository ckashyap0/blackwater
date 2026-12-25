"""Two painted pictures of the crew car at 3 studs, old beside new, made in Blender (no Studio needed).

  blender -b --factory-startup --python-exit-code 1 --python tools/studio/r65/car_pictures.py -- OLD_KIT OLD_BODY_MAPS NEW_KIT NEW_BODY_MAPS OUTDIR

OLD_KIT and NEW_KIT are deliveries of yard_car.py, the body maps are folders with CarBody_Overlay.png and CarBody_Rough.png.
Writes old_<shot>.png and new_<shot>.png. Same torch, camera, paint colours and glow for both.
"""
import json
import math
from pathlib import Path
import sys

import bpy
from mathutils import Vector

old_kit, old_body, new_kit, new_body, out = map(Path, sys.argv[sys.argv.index('--') + 1:][:5])
BODY = Path('C:/Users/chinm/Downloads/BlackWaterModels/YARD/body')
K = 1.                                                                  # the deliveries load with one unit per stud
B = lambda x, y, z: Vector((-x * K, z * K, y * K))                      # Roblox car frame to Blender
hexc = lambda h: [((int(h[i:i + 2], 16) / 255 + .055) / 1.055) ** 2.4 for i in (0, 2, 4)]
PAINT, CHROME = hexc('1b345c'), hexc('7a7e86')                          # live part colour of the body, live tint of the chrome
SHOTS = {
    'bumper_corner': ((-4.0, 3.4, -10.3), (-2.9, 1.6, -8.0), 62),
    'headlamp': ((-1.5, 2.9, -10.7), (-2.0, 2.05, -7.8), 52),
}


def material(name, maps, tint, glow, strength, gtint):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    bsdf = n['Principled BSDF']

    def img(p, colour=False):
        x = n.new('ShaderNodeTexImage')
        x.image = bpy.data.images.load(str(p))
        x.image.alpha_mode = 'CHANNEL_PACKED'
        if not colour:
            x.image.colorspace_settings.name = 'Non-Color'
        return x

    c = img(maps['c'], True)
    socket = c.outputs['Color']
    if name.startswith('body'):                                         # AlphaMode Overlay: the part colour shows where alpha is 0
        mix = n.new('ShaderNodeMixRGB')
        mix.inputs['Color1'].default_value = (*PAINT, 1)
        l.new(c.outputs['Alpha'], mix.inputs['Fac'])
        l.new(socket, mix.inputs['Color2'])
        socket = mix.outputs['Color']
    if tint:
        mul = n.new('ShaderNodeMixRGB')
        mul.blend_type = 'MULTIPLY'
        mul.inputs['Fac'].default_value = 1
        mul.inputs['Color2'].default_value = (*tint, 1)
        l.new(socket, mul.inputs['Color1'])
        socket = mul.outputs['Color']
    l.new(socket, bsdf.inputs['Base Color'])
    l.new(img(maps['r']).outputs['Color'], bsdf.inputs['Roughness'])
    l.new(img(maps['m']).outputs['Color'], bsdf.inputs['Metallic'])
    nm = n.new('ShaderNodeNormalMap')
    l.new(img(maps['n']).outputs['Color'], nm.inputs['Color'])
    l.new(nm.outputs['Normal'], bsdf.inputs['Normal'])
    if glow:
        f = n.new('ShaderNodeMath')
        f.operation = 'MULTIPLY'
        f.inputs[1].default_value = strength
        l.new(img(glow).outputs['Color'], f.inputs[0])
        l.new(f.outputs[0], bsdf.inputs['Emission Strength'])
        bsdf.inputs['Emission Color'].default_value = (*gtint, 1)
    return m


def car(tag, kit, body):
    before = set(bpy.data.objects)
    man = json.loads((kit / 'manifest.json').read_text(encoding='utf-8'))
    for f in (kit / (man['kit'] + '.fbx'), BODY / 'YardBody.fbx'):
        bpy.ops.import_scene.fbx(filepath=str(f), use_custom_normals=True, use_image_search=False)
    objs = [o for o in bpy.data.objects if o not in before and o.type == 'MESH']
    for o in objs:
        base = o.name.split('.')[0]
        if base == 'Car_Body':
            maps = dict(c=body / 'CarBody_Overlay.png', r=body / 'CarBody_Rough.png', m=BODY / 'CarBody_Metal.png', n=BODY / 'CarBody_Normal.png')
            mat = material('body_' + tag, maps, None, new_kit / 'Car_Body_Emissive2.png', GLOW[0], GLOW[1])
        else:
            e = next(e for e in man['meshes'] if e['name'] == base)
            s, r = man['texture_sets'][e['texture_set']]['maps'], e.get('roblox') or {}
            maps = dict(c=kit / s['Color'], r=kit / s['Rough'], m=kit / s['Metal'], n=kit / s['Normal'])
            g = r.get('EmissiveMaskContent')
            mat = material(base + tag, maps, CHROME if base == 'Car_Chrome' else None, kit / g if g else None,
                           r.get('EmissiveStrength', 0), r.get('EmissiveTint', (1, 1, 1)))
        o.data.materials.clear()
        o.data.materials.append(mat)
        for p in o.data.polygons:
            p.material_index = 0
        c = [o.matrix_world @ v.co for v in o.data.vertices]
        lo, hi = [min(v[i] for v in c) / K for i in range(3)], [max(v[i] for v in c) / K for i in range(3)]
        print('PART', tag, base, 'studs', [round(b - a, 2) for a, b in zip(lo, hi)], 'centre', [round((a + b) / 2, 2) for a, b in zip(lo, hi)])
    return objs


GLOW = (.25, (1, .8, .5))                                               # 8 in the game; Blender's emission is far stronger, .25 keeps the paint edge readable
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
cars = {'old': car('old', old_kit, old_body), 'new': car('new', new_kit, new_body)}
w = bpy.data.worlds.new('w')
sc.world = w
w.use_nodes = True
bg = w.node_tree.nodes['Background'].inputs
bg[0].default_value, bg[1].default_value = (.05, .06, .08, 1), .35
bpy.ops.mesh.primitive_plane_add(size=100, location=(0, 0, 0))
road = bpy.data.materials.new('road')
road.use_nodes = True
road.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.03, .03, .03, 1)
road.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = .8
bpy.context.object.data.materials.append(road)
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam'))
torch = bpy.data.objects.new('torch', bpy.data.lights.new('torch', 'SPOT'))
for o in (cam, torch):
    sc.collection.objects.link(o)
sc.camera = cam
d = torch.data
d.energy, d.spot_size, d.spot_blend, d.shadow_soft_size, d.color = 310, math.radians(75), .6, .07, (1, .95, .86)
sc.render.engine = 'BLENDER_EEVEE'                                   # Cycles takes over five minutes a picture on this PC
sc.eevee.taa_render_samples = 64
sc.render.resolution_x, sc.render.resolution_y = 960, 720
sc.view_settings.view_transform = 'AgX'
out.mkdir(parents=True, exist_ok=True)
for shot, (at, to, fov) in SHOTS.items():
    cam.location = B(*at)
    cam.rotation_euler = (B(*to) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    cam.data.angle = math.radians(fov)
    torch.location = cam.location + Vector((.4, 0, -.33))
    torch.rotation_euler = (B(*to) - torch.location).to_track_quat('-Z', 'Y').to_euler()
    print('SHOT', shot, 'distance in studs', round((B(*to) - cam.location).length / K, 2))
    for tag in cars:
        for t2, objs in cars.items():
            for o in objs:
                o.hide_render = t2 != tag
        sc.render.filepath = str(out / f'{tag}_{shot}.png')
        bpy.ops.render.render(write_still=True)
