"""R60: rebuilds Floor 3 in Blender from the read-only dump, so rooms and props can be looked at while Studio draws no frames.
blender -b -P tasks/R60_floor3/rebuild.py -- <dir>      (writes <dir>/f3.blend)
NOT the game's lighting: lamps are at their real places with a fitted strength, no fog, no post effects.
1 unit = 1 stud. Blender (x,y,z) = Roblox (x,-z,y)."""
import bpy, json, sys, os, math
import numpy as np
from mathutils import Matrix, Vector

D = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
R = [json.loads(l) for l in open(D + "/parts.jsonl", encoding="utf-8")]
VAR = {}
for v in json.load(open(D + "/variants.json")):
    VAR.setdefault(v["n"], v)
Y2Z = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], float)


def lin(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [((x + .055) / 1.055) ** 2.4 if x > .04 else x / 12.92 for x in c] + [1]


IM = {}


def img(i, col=True):
    if not i:
        return None
    if (i, col) not in IM:
        p = D + "/maps/%s.png" % i
        if not os.path.exists(p):
            IM[(i, col)] = None
        else:
            m = bpy.data.images.load(p, check_existing=False)
            if not col:
                m.colorspace_settings.name = "Non-Color"
            m.alpha_mode = "CHANNEL_PACKED"
            IM[(i, col)] = m
    return IM[(i, col)]


MAT = {}


def mat(r):
    sa = "sac" in r
    mv = None if sa else r.get("mv")
    ov = r.get("alpha") == "Overlay"
    key = (r.get("sac"), r.get("san"), r.get("sar"), r.get("tint"), r.get("alpha"), r["col"] if (not sa or ov) else 0, mv, r["mat"], round(r["tr"], 1), 0 if sa else r.get("tx"))
    if key in MAT:
        return MAT[key]
    m = bpy.data.materials.new("m%d" % len(MAT))
    MAT[key] = m
    m.use_nodes = True
    N, L = m.node_tree.nodes, m.node_tree.links
    b = N["Principled BSDF"]
    b.inputs["Roughness"].default_value = .75
    base = n = q = None

    def tex(i, col, vec=None):
        im = img(i, col)
        if not im:
            return None
        t = N.new("ShaderNodeTexImage")
        t.image = im
        if vec:
            t.projection = "BOX"
            t.projection_blend = .1
            L.new(vec, t.inputs[0])
        return t

    def mix(blend, a, c, fac=None):
        x = N.new("ShaderNodeMix")
        x.data_type = "RGBA"
        x.blend_type = blend
        x.inputs[0].default_value = 1
        for v, k in ((a, 6), (c, 7), (fac, 0)):
            if v is None:
                continue
            if isinstance(v, list):
                x.inputs[k].default_value = v
            else:
                L.new(v, x.inputs[k])
        return x.outputs[2]

    if sa or r.get("tx"):
        t = tex(r.get("sac") or r.get("tx"), True)
        n = tex(r.get("san"), False)
        q = tex(r.get("sar"), False)
        if t:
            base = t.outputs[0]
            if r.get("tint", "ffffff").lower() != "ffffff":
                base = mix("MULTIPLY", base, lin(r["tint"]))
            if ov:
                base = mix("MIX", lin(r["col"]), base, t.outputs[1])
            elif r.get("alpha") == "Transparency":
                L.new(t.outputs[1], b.inputs["Alpha"])
    elif mv in VAR:
        v = VAR[mv]
        tc = N.new("ShaderNodeTexCoord")
        mp = N.new("ShaderNodeMapping")
        s = 1 / max(v["s"], .1)
        mp.inputs["Scale"].default_value = (s, s, s)
        L.new(tc.outputs["Object"], mp.inputs[0])
        t = tex(v.get("c"), True, mp.outputs[0])
        q = tex(v.get("r"), False, mp.outputs[0])
        if t:
            base = mix("MULTIPLY", t.outputs[0], lin(r["col"]))
    if base is not None:
        L.new(base, b.inputs["Base Color"])
    else:
        b.inputs["Base Color"].default_value = (1, 0, 1, 1) if sa else lin(r["col"])
    if q:
        L.new(q.outputs[0], b.inputs["Roughness"])
    if n:
        nm = N.new("ShaderNodeNormalMap")
        L.new(n.outputs[0], nm.inputs["Color"])
        L.new(nm.outputs[0], b.inputs["Normal"])
    if r["mat"] == "Neon":
        b.inputs["Emission Color"].default_value = lin(r["col"])
        b.inputs["Emission Strength"].default_value = 3
    if r["mat"] == "Glass" or r["tr"] > .05:
        b.inputs["Alpha"].default_value = max(.12, 1 - r["tr"])
    return m


def prim(shape, s):
    x, y, z = [v / 2 for v in s]
    if shape == "Cylinder":
        n = 24
        a = np.arange(n) * 2 * math.pi / n
        ring = np.stack([np.cos(a) * y, np.sin(a) * z], 1)
        V = [(-x, *p) for p in ring] + [(x, *p) for p in ring]
        return V, [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)] + [list(range(n))[::-1], list(range(n, 2 * n))]
    if shape == "Ball":
        V, n, k = [], 16, 10
        for i in range(k + 1):
            for j in range(n):
                t, p = math.pi * i / k, 2 * math.pi * j / n
                V.append((x * math.sin(t) * math.cos(p), y * math.cos(t), z * math.sin(t) * math.sin(p)))
        return V, [[i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j] for i in range(k) for j in range(n)]
    if shape == "Wedge":
        return [(-x, -y, -z), (x, -y, -z), (x, -y, z), (-x, -y, z), (-x, y, z), (x, y, z)], [[0, 1, 2, 3], [3, 2, 5, 4], [0, 4, 5, 1], [0, 3, 4], [1, 5, 2]]
    return [(i * x, j * y, k * z) for i in (-1, 1) for j in (-1, 1) for k in (-1, 1)], [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]


SRC, DATA = {}, {}


def smooth(me):
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    try:
        me.set_sharp_from_angle(angle=math.radians(38))
    except Exception:
        pass


def data(r, m):
    k = (r.get("m") or r.get("shape") or r["c"], tuple(r["s"]), m.name)
    if k in DATA:
        return DATA[k]
    me = bpy.data.meshes.new("d%d" % len(DATA))
    DATA[k] = me
    p = D + "/meshes/%s.npz" % r.get("m")
    if r.get("m") and os.path.exists(p):
        if r["m"] not in SRC:
            z = np.load(p)
            SRC[r["m"]] = (z["pos"], z["f"], z["uv"])
        pos, f, uv = SRC[r["m"]]
        mn, mx = pos.min(0), pos.max(0)
        q = (pos - (mn + mx) / 2) * (np.array(r["s"]) / np.maximum(mx - mn, 1e-5)) @ Y2Z.T
        n = len(f)
        me.vertices.add(len(q))
        me.vertices.foreach_set("co", q.astype("f4").ravel())
        me.loops.add(n * 3)
        me.loops.foreach_set("vertex_index", f.astype("i4").ravel())
        me.polygons.add(n)
        me.polygons.foreach_set("loop_start", np.arange(n, dtype="i4") * 3)
        u = me.uv_layers.new(name="UV")
        w = uv.reshape(-1, 2).copy()
        w[:, 1] = 1 - w[:, 1]
        u.data.foreach_set("uv", w.astype("f4").ravel())
        me.update(calc_edges=True)
        me.validate()
        smooth(me)
    else:
        V, F = prim("Wedge" if r["c"] == "WedgePart" else r.get("shape"), r["s"])
        me.from_pydata([tuple(Y2Z @ np.array(v)) for v in V], [], F)
        me.update()
        if r.get("shape") in ("Cylinder", "Ball"):
            smooth(me)
    me.materials.append(m)
    return me


def compose(rot, t):
    M = Matrix.Identity(4)
    for i in range(3):
        for j in range(3):
            M[i][j] = rot[i][j]
        M[i][3] = t[i]
    return M


cols, k = {}, 0
for r in R:
    if r["t"] != "P" or r["tr"] >= .9:
        continue
    o = bpy.data.objects.new(r["p"][-60:], data(r, mat(r)))
    o.matrix_world = compose(Y2Z @ np.array(r["cf"][3:]).reshape(3, 3) @ Y2Z.T, Y2Z @ np.array(r["cf"][:3]))
    o["path"] = r["p"]
    top = r["p"].split(".")[0]
    if top not in cols:
        cols[top] = bpy.data.collections.new(top)
        sc.collection.children.link(cols[top])
    cols[top].objects.link(o)
    k += 1

LC = bpy.data.collections.new("LIGHTS")
sc.collection.children.link(LC)
for r in R:
    if r["t"] != "L" or not r["en"]:
        continue
    pt = r["c"] == "PointLight"
    l = bpy.data.lights.new("l", "POINT" if pt else "SPOT")
    l.energy = r["b"] * r["rng"] ** 1.6 * 26
    l.color = lin(r["col"])[:3]
    l.shadow_soft_size = .4
    o = bpy.data.objects.new("L_" + r["p"][-50:], l)
    o.location = Y2Z @ np.array(r["pos"])
    if not pt:
        l.spot_size = math.radians(min(r["ang"] or 90, 170))
        l.spot_blend = .5
        if r.get("dir"):
            o.rotation_euler = Vector(Y2Z @ np.array(r["dir"])).to_track_quat("-Z", "Y").to_euler()
    LC.objects.link(o)

TC = bpy.data.collections.new("TEXT")
sc.collection.children.link(TC)
P = {}
for r in R:
    if r["t"] == "P":
        P.setdefault(tuple(round(v, 1) for v in r["cf"][:3]), r)
stack = {}
for r in R:
    if r["t"] == "T" and r["vis"] and r["x"].strip() and r.get("s"):
        stack.setdefault((tuple(round(v, 1) for v in r["pos"]), r["face"]), []).append(r)
for (pos, face), T in stack.items():
    q = P.get(pos)
    if not q or face not in ("Front", "Back"):
        continue
    W, H, Z = q["s"]
    s = -1 if face == "Front" else 1
    rot = np.array(q["cf"][3:]).reshape(3, 3)
    dark = sum(lin(q["col"])[:3]) > .9
    m = bpy.data.materials.get("TXT%s" % dark)
    if not m:
        m = bpy.data.materials.new("TXT%s" % dark)
        m.use_nodes = True
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.02, .02, .02, 1) if dark else (.8, .8, .75, 1)
    for i, r in enumerate(T):
        c = bpy.data.curves.new("t", "FONT")
        c.body = r["x"]
        c.align_x = c.align_y = "CENTER"
        c.size = min(H / len(T) * .75, W * .92 / max(len(r["x"]) * .58, 1))
        c.materials.append(m)
        o = bpy.data.objects.new("T_" + r["x"][:20], c)
        A = np.diag([s, 1, s]).astype(float)
        off = rot @ np.array([0, H * (.5 - (i + .5) / len(T)), s * (Z / 2 + .03)])
        o.matrix_world = compose(Y2Z @ rot @ A, Y2Z @ (np.array(q["cf"][:3]) + off))
        TC.objects.link(o)

w = bpy.data.worlds.new("w")
sc.world = w
w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (.5, .55, .6, 1)
w.node_tree.nodes["Background"].inputs[1].default_value = .5
sc.render.engine = "BLENDER_EEVEE"
bpy.ops.wm.save_as_mainfile(filepath=D + "/f3.blend")
print("REBUILT objects", k, "materials", len(MAT), "data", len(DATA), "missing maps", sum(1 for v in IM.values() if v is None))
