"""First look at the black water film (R60 D4), from the delivered FBX and maps.

  blender -b --factory-startup --python art/hq/looks/black_water_look.py -- <delivery folder> <out folder> [--quick]
  python art/hq/looks/black_water_look.py <out folder> <before.jpg> <sheet.jpg>      puts the pictures together

The pieces lie as Utilities.BlackWaterFilm lays them along the real dosing reach. Units are studs, z up.
This is Blender light, not Roblox light: it shows shape, rim and shine, not the final brightness.
"""
import json
import math
import os
import sys

SHOTS = [('lamp', 'After: running to the work lamp'), ('torch', 'After: by torch light, about the same spot as "before"'),
         ('front', 'The front, close, with the torch'), ('dry', 'A stretch it has left: a dull stain (gone after 20 s)'),
         ('six', 'All pieces from above. Bottom row: the two edge pieces side by side')]


def sheet(folder, before, out):
    from PIL import Image, ImageDraw, ImageFont
    font = ImageFont.truetype(r'C:\Windows\Fonts\arial.ttf', 24)
    w, h, cap = 960, 640, 44
    im = Image.new('RGB', (w * 2 + 30, (h + cap) * 3 + 20), (24, 24, 24))
    d = ImageDraw.Draw(im)
    for i, (path, text) in enumerate([(before, 'Before: today in the game')] + [(os.path.join(folder, n + '.png'), t) for n, t in SHOTS]):
        p = Image.open(path).convert('RGB')
        k = max(w / p.width, h / p.height)
        p = p.resize((round(p.width * k), round(p.height * k)), Image.LANCZOS)
        p = p.crop(((p.width - w) // 2, (p.height - h) // 2, (p.width - w) // 2 + w, (p.height - h) // 2 + h))
        x, y = 10 + (i % 2) * (w + 10), 10 + (i // 2) * (h + cap)
        im.paste(p, (x, y))
        d.text((x + 6, y + h + 8), text, font=font, fill=(235, 235, 235))
    im.save(out, quality=90)


def render(delivery, out, quick):
    import bpy
    from mathutils import Matrix, Vector
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    delivery, out = os.path.abspath(delivery), os.path.abspath(out)
    man = json.load(open(os.path.join(delivery, 'manifest.json'), encoding='utf-8'))
    kit = man['kit']
    bpy.ops.import_scene.fbx(filepath=os.path.join(delivery, kit + '.fbx'), use_custom_normals=True, use_image_search=False)
    mesh = {}
    for m in man['meshes']:
        o = sc.objects[m['name']]
        o.data.transform(o.matrix_world)
        mesh[m['prop']] = o.data
        bpy.data.objects.remove(o, do_unlink=True)

    def material(name, build):
        mat = bpy.data.materials.new(name)
        mat.use_nodes = True
        nt = mat.node_tree
        build(nt, nt.nodes['Principled BSDF'])
        return mat

    def link_map(nt, suffix, color=False, group=''):
        t = nt.nodes.new('ShaderNodeTexImage')
        t.image = bpy.data.images.load(os.path.join(delivery, kit + group + suffix + '.png'))
        if not color:
            t.image.colorspace_settings.name = 'Non-Color'
        return t

    def film(stain, group=''):
        def build(nt, b):
            c = link_map(nt, '_Overlay', True, group)
            nt.links.new(c.outputs['Color'], b.inputs['Base Color'])
            n, nm = link_map(nt, '_Normal', group=group), nt.nodes.new('ShaderNodeNormalMap')
            nt.links.new(n.outputs['Color'], nm.inputs['Color'])
            nt.links.new(nm.outputs['Normal'], b.inputs['Normal'])
            a = nt.nodes.new('ShaderNodeMath')
            a.operation = 'MULTIPLY'
            a.inputs[1].default_value = .4 if stain else 1
            nt.links.new(c.outputs['Alpha'], a.inputs[0])
            nt.links.new(a.outputs[0], b.inputs['Alpha'])
            if stain:
                b.inputs['Roughness'].default_value = .86
            else:
                nt.links.new(link_map(nt, '_Rough', group=group).outputs['Color'], b.inputs['Roughness'])
        return material(('Stain' if stain else 'Film') + group, build)
    wet, dry = film(False), film(True)
    edge = {'FilmEdge': film(False, 'Edge'), 'FilmEdgeB': film(False, 'EdgeB')}

    def concrete(nt, b):
        def noise(scale, detail, seed):
            co, ad, n = (nt.nodes.new(t) for t in ('ShaderNodeTexCoord', 'ShaderNodeVectorMath', 'ShaderNodeTexNoise'))
            ad.inputs[1].default_value = (seed, seed * 2, 0)
            nt.links.new(co.outputs['Object'], ad.inputs[0])
            nt.links.new(ad.outputs[0], n.inputs['Vector'])
            n.inputs['Scale'].default_value, n.inputs['Detail'].default_value = scale, detail
            n.inputs['Roughness'].default_value = .65
            return n.outputs['Fac']

        def ramp(fac, a, b_, lo, hi):
            r = nt.nodes.new('ShaderNodeMapRange')
            for k, v in (('From Min', a), ('From Max', b_), ('To Min', lo), ('To Max', hi)):
                r.inputs[k].default_value = v
            nt.links.new(fac, r.inputs['Value'])
            return r.outputs['Result']
        mix = nt.nodes.new('ShaderNodeValToRGB')
        mix.color_ramp.elements[0].position, mix.color_ramp.elements[1].position = .36, .66
        mix.color_ramp.elements[0].color, mix.color_ramp.elements[1].color = (.045, .052, .042, 1), (.15, .16, .135, 1)
        nt.links.new(noise(.35, 9, 3), mix.inputs['Fac'])
        nt.links.new(mix.outputs['Color'], b.inputs['Base Color'])
        nt.links.new(ramp(noise(.12, 5, 9), .42, .6, .34, .75), b.inputs['Roughness'])
        bump = nt.nodes.new('ShaderNodeBump')
        bump.inputs['Strength'].default_value, bump.inputs['Distance'].default_value = .35, .03
        nt.links.new(noise(6, 8, 1), bump.inputs['Height'])
        nt.links.new(bump.outputs['Normal'], b.inputs['Normal'])

    def plain(color, rough):
        def build(nt, b):
            b.inputs['Base Color'].default_value = (*color, 1)
            b.inputs['Roughness'].default_value = rough
        return build

    def put(data, name='x'):
        o = bpy.data.objects.new(name, data)
        sc.collection.objects.link(o)
        return o

    def box(name, size, at, mat):
        x, y, z = (v / 2 for v in size)
        me = bpy.data.meshes.new(name)
        me.from_pydata([(a, b, c) for a in (-x, x) for b in (-y, y) for c in (-z, z)], [],
                       [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
        me.materials.append(mat)
        o = put(me, name)
        o.location = at
        return o
    conc = material('Concrete', concrete)
    box('Floor', (120, 120, 1), (0, 0, -.5), conc)
    paint, steel = material('Paint', plain((.13, .2, .15), .4)), material('Steel', plain((.2, .19, .17), .45))
    for size, at in (((84, 1, 24), (10, 24, 12)), ((84, 1, 24), (10, -34, 12)), ((1, 60, 24), (46, -5, 12)), ((1, 60, 24), (-30, -5, 12))):
        box('Wall', size, at, paint)
    for x in (-9, -2, 5):
        bpy.ops.mesh.primitive_cylinder_add(radius=2.4, depth=8, location=(x, 17.5, 4))
        bpy.context.object.data.materials.append(steel)

    def lay(prop, at, ahead, z, mat, scale=(1, 1, 1), turned=False):
        """ahead: unit vector of the path. The piece's front is -y."""
        me = mesh[prop].copy()
        me.materials.clear()
        me.materials.append(mat)
        o = put(me, prop)
        o.visible_shadow = False                                 # CastShadow is off in the game
        a = math.atan2(ahead[1], ahead[0]) + math.pi / 2 + (math.pi if turned else 0)
        o.matrix_world = Matrix.Translation((at[0], at[1], z)) @ Matrix.Rotation(a, 4, 'Z') @ Matrix.Diagonal((*scale, 1))
        return o

    # the real dosing reach: x, z, look x, look z, length (Roblox). Here x stays, y = -z, start at 0, 0
    SEGS = json.loads(os.environ['BW_SEGS'])
    x0, y0 = SEGS[0][0] - SEGS[0][2] * 2, -(SEGS[0][1] - SEGS[0][3] * 2)
    path = [((x - x0), (-z - y0), lx, -lz) for x, z, lx, lz, _ in SEGS]

    def reach(head, dried=0):
        """head: studs from the drain. dried: this many pieces behind... the front has drawn back from."""
        made = []
        for i, (x, y, dx, dy) in enumerate(path):
            wet_here = head >= (i + 1) * 4 + 3.4
            if wet_here or i < dried:
                made.append(lay('Film' + 'ABC'[i % 3], (x, y), (dx, dy), .01 if i % 2 else .0, wet if wet_here else dry,
                                (1, (SEGS[i][4] - .1) / 4.6, 1), turned=(i // 3) % 2 == 1))
        i = min(int(head // 4), len(path) - 1)
        x, y, dx, dy = path[i]
        s = head - i * 4 - 2
        tip = (x + dx * s, y + dy * s)
        size = 8.4
        length = min(max(head + 2.4, 2.4), size)
        back = length / 2 - .4
        made.append(lay('FilmHead', (tip[0] - dx * back, tip[1] - dy * back), (dx, dy), .02, wet, (1, length / size, 1)))
        made.append(lay('FilmPool', (0, 0), path[0][2:], .005, wet))
        return made, Vector((*tip, 0)), Vector((dx, dy, 0))

    cam = put(bpy.data.cameras.new('Cam'))
    sc.camera = cam
    cam.data.sensor_fit = 'VERTICAL'

    def light(kind, at, to, color, energy, **kw):
        l = bpy.data.lights.new('L', kind)
        l.color, l.energy = color, energy
        for k, v in kw.items():
            setattr(l, k, v)
        o = put(l)
        o.location = at
        o.rotation_euler = (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y').to_euler()
        return o

    def shoot(name, at, to, fov, lights, exposure=0):
        cam.location = at
        cam.rotation_euler = (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y').to_euler()
        cam.data.angle_y = math.radians(fov)
        sc.view_settings.exposure = exposure
        sc.render.filepath = os.path.join(out, name + '.png')
        bpy.ops.render.render(write_still=True)
        for o in lights:
            bpy.data.objects.remove(o, do_unlink=True)

    def clear(obs):
        for o in obs:
            bpy.data.objects.remove(o, do_unlink=True)

    sc.render.engine = 'CYCLES'
    sc.cycles.device = 'CPU'
    sc.cycles.samples = 24 if quick else 96
    sc.cycles.use_denoising = True
    sc.cycles.transparent_max_bounces = 12
    sc.render.resolution_x, sc.render.resolution_y = (480, 320) if quick else (1200, 800)
    sc.view_settings.view_transform = 'AgX'
    sc.world = bpy.data.worlds.new('Dark')
    sc.world.use_nodes = True
    sc.world.node_tree.nodes['Background'].inputs['Color'].default_value = (.010, .014, .012, 1)
    os.makedirs(out, exist_ok=True)

    warm, cold = (1, .66, .36), (.95, .97, 1)
    made, tip, ahead = reach(18)
    side = Vector((-ahead.y, ahead.x, 0))
    mid = Vector((path[2][0], path[2][1], 0))

    def torch(at, to, power=5200):
        hand = Vector(at) + Vector((.5, 0, -1.0))
        return light('SPOT', hand, to, cold, power, spot_size=math.radians(46), spot_blend=.85, shadow_soft_size=.12)
    # In the game the work lamp stands beyond the end of the reach: the water runs to it. So it does here
    post = tip + ahead * 5 - side * 2.5 + Vector((0, 0, 6))
    bulb = material('Bulb', lambda nt, b: (b.inputs['Emission Color'].__setattr__('default_value', (*warm, 1)),
                                           b.inputs['Emission Strength'].__setattr__('default_value', 30)))
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.3, location=post)
    bpy.context.object.data.materials.append(bulb)

    def work_lamp(power):
        return light('POINT', tuple(post - Vector((0, 0, .1))), (0, 0, 0), warm, power, shadow_soft_size=.32)
    eye = mid - ahead * 5 + side * 4.5 + Vector((0, 0, 4.6))
    shoot('lamp', eye, tip - ahead * 1.0, 60, [work_lamp(2600)], 1.0)
    eye = mid + side * 8.5 + Vector((0, 0, 4.6))
    aim = mid + ahead * 2.5
    shoot('torch', eye, aim, 62, [torch(eye, aim - side * 1.5), work_lamp(700)], 1.0)
    eye = tip + ahead * 4.4 + side * 2.4 + Vector((0, 0, 3.6))
    shoot('front', eye, tip - ahead * 1.6, 52, [torch(eye, tip - ahead * 2.6, 2600), light('POINT', tuple(mid - ahead * 6 + Vector((0, 0, 6))), (0, 0, 0), warm, 500, shadow_soft_size=.32)], .6)
    clear(made)
    made, tip, ahead = reach(12.5, dried=5)
    eye = mid - ahead * 3 + side * 7 + Vector((0, 0, 4.8))
    shoot('dry', eye, mid + ahead * 1.5, 60, [work_lamp(4200)], 1.2)
    clear(made)
    far = 300
    spots = [('FilmA', -7, 4.2), ('FilmB', -1.5, 4.2), ('FilmC', 4, 4.2), ('FilmHead', -6, -.4), ('FilmPool', .6, -1.8), ('FilmEdge', -6.25, -7.2), ('FilmEdgeB', 6.25, -7.2)]
    box('Floor2', (60, 60, 1), (far, 0, -.5), conc)
    made = [lay(n, (far + x, y), (0, -1), .003, edge.get(n, wet)) for n, x, y in spots]
    key = light('AREA', (far - 9, 9, 11), (far, -1, 0), warm, 2600, size=3)
    shoot('six', (far, -9, 31), (far, -1.4, 0), 36, [key])


if __name__ == '__main__':
    if '--' in sys.argv:
        a = sys.argv[sys.argv.index('--') + 1:]
        render(a[0], a[1], '--quick' in a)
    else:
        sheet(*sys.argv[1:4])
