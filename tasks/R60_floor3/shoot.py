"""R60: pictures from the rebuilt floor (rebuild.py).
blender -b <dir>/f3.blend -P tasks/R60_floor3/shoot.py -- <dir> rooms <views.json> <outdir>
blender -b <dir>/f3.blend -P tasks/R60_floor3/shoot.py -- <dir> props <props.json> <outdir>
views: [{"id","cam":[x,y,z],"at":[x,y,z],"fov"?}] in Roblox coordinates. props: [{"id","paths":[prefix of the first copy]}]"""
import bpy, json, sys, os, math
from mathutils import Vector
D, mode, spec, out = sys.argv[sys.argv.index("--") + 1:][:4]
os.makedirs(out, exist_ok=True)
sc = bpy.context.scene
B = lambda p: Vector((p[0], -p[2], p[1]))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.clip_start, cam.data.clip_end = .05, 900
sc.render.image_settings.file_format = "JPEG"
sc.render.image_settings.quality = 82
try:
    sc.eevee.taa_render_samples = 16
except Exception:
    pass


def aim(p, t, fov):
    cam.location = p
    cam.rotation_euler = (t - p).to_track_quat("-Z", "Y").to_euler()
    cam.data.sensor_fit = "VERTICAL"
    cam.data.angle = math.radians(fov)


def shot(i):
    sc.render.filepath = os.path.join(out, i + ".jpg")
    bpy.ops.render.render(write_still=True)


if mode == "rooms":
    sc.render.resolution_x, sc.render.resolution_y = 1100, 700
    for v in json.load(open(spec)):
        aim(B(v["cam"]), B(v["at"]), v.get("fov", 70))
        shot(v["id"])
else:
    sc.render.resolution_x = sc.render.resolution_y = 420
    bpy.data.worlds["w"].node_tree.nodes["Background"].inputs[1].default_value = .7
    bpy.data.collections["LIGHTS"].hide_render = True
    allo = [o for o in bpy.data.objects if o.get("path")]
    txt = list(bpy.data.collections["TEXT"].objects)
    for o in allo + txt:
        o.hide_render = True
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy = 3.2
    sc.collection.objects.link(sun)
    for v in json.load(open(spec)):
        S = [o for o in allo if any(o["path"] == p or o["path"].startswith(p + ".") for p in v["paths"])]
        if v.get("near"):
            c0 = B(v["near"]); S = [o for o in S if (o.matrix_world.translation - c0).length < v.get("r", 12)]
        if not S:
            print("EMPTY", v["id"])
            continue
        pts = [o.matrix_world @ Vector(c) for o in S for c in o.bound_box]
        lo = Vector([min(p[i] for p in pts) for i in range(3)])
        hi = Vector([max(p[i] for p in pts) for i in range(3)])
        c, rad = (lo + hi) / 2, max((hi - lo).length / 2, .2)
        f = v.get("front")
        d = Vector((f[0], -f[2], 0)).normalized() if f else Vector((0, -1, 0))
        d = (Vector((d.x * .8 - d.y * .55, d.y * .8 + d.x * .55, .38))).normalized()
        aim(c + d * rad / math.sin(math.radians(20)) * 1.02, c, 40)
        sun.rotation_euler = (-(d + Vector((.35, .1, .8)))).to_track_quat("-Z", "Y").to_euler()
        for o in S:
            o.hide_render = False
        shot(v["id"])
        for o in S:
            o.hide_render = True
