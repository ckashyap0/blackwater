"""Find closed pieces whose faces point inward (Roblox hides them). Blender: -b --factory-startup --python inside_out.py -- a.fbx|a.blend [...]"""
import bpy, bmesh, sys
for f in sys.argv[sys.argv.index("--") + 1:]:
    if f.endswith(".blend"): bpy.ops.wm.open_mainfile(filepath=f)
    else: bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=f)
    bad = 0; seen = 0; shut = 0; sheets = 0
    for o in bpy.data.objects:
        if o.type != "MESH": continue
        bm = bmesh.new(); bm.from_mesh(o.data); bm.transform(o.matrix_world); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5 * max(o.dimensions)); left = set(bm.faces); n = 0; big = 0; seen += 1; where = []
        while left:
            st = [left.pop()]; isl = []
            while st:
                a = st.pop(); isl.append(a)
                for e in a.edges:
                    for b in e.link_faces:
                        if b in left: left.discard(b); st.append(b)
            if any(len(e.link_faces) != 2 for a in isl for e in a.edges): sheets += 1; continue      # open sheet: cannot tell
            shut += 1; c = isl[0].verts[0].co; vol = sum((l[0].vert.co - c).dot((l[i].vert.co - c).cross(l[i + 1].vert.co - c)) for a in isl for l in [a.loops[:]] for i in range(1, len(l) - 1))
            if vol < 0: n += 1; where.append(tuple(round(x, 2) for x in isl[0].calc_center_median()))
        if n: bad += n; print("INSIDE OUT", f.split("/")[-1].split("\\")[-1], o.name, n, "pieces, e.g.", where[:3])
        bm.free()
    print("CHECKED", f.split("/")[-1], seen, "meshes,", shut, "closed pieces,", bad, "inside out,", sheets, "open pieces not testable")
