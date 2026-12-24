"""Turns the inside-out faces of the service truck: the axle housing, the lip of both hub rims and their back plates.
The back plate's edge moves .06 studs out to the rim: turned but too small it left a slit you could see the street through.
The rim barrel stays as it is: it is one sheet, seen from the inside, so turning it would open a hole in the wheel.

  blender -b --factory-startup --python-exit-code 1 --python tools/studio/r55/truck_turn.py

Reads YARD/truck/YardTruck.fbx, writes YARD/truck_turn: YardTruck.fbx (all meshes) and TruckTurn.fbx (the three to upload).
Everything else stays the same; the script checks every triangle of the new file against the old one.
"""
import os

import bpy
import numpy as np
from mathutils import Vector

Y = r"C:\Users\chinm\Downloads\BlackWaterModels\YARD"
OUT = Y + r"\truck_turn"
PLATE = .815                                                                   # radius of the back plate, .74 before
THREE = ("Truck_HubFront", "Truck_HubRear", "Truck_Chassis")


def studs(o):
    return np.array([tuple(o.matrix_world @ v.co) for v in o.data.vertices])[:, [0, 2, 1]] * [-1, 1, 1]


def pieces(v, faces):
    """Loose piece of every vertex, corners in the same place counted as one."""
    _, w = np.unique(np.round(v, 4), axis=0, return_inverse=True)
    w, up = w.reshape(-1), None
    up = np.arange(w.max() + 1)

    def top(i):
        while up[i] != i:
            i = up[i]
        return i
    for f in faces:
        a = top(w[f[0]])
        for k in f[1:]:
            up[top(w[k])] = a
    return np.array([top(i) for i in w])


def wrong(o):
    v, polys = studs(o), [list(p.vertices) for p in o.data.polygons]
    if o.name == "Truck_Chassis":
        piece = pieces(v, polys)
        for k in np.unique(piece):
            lo, hi = v[piece == k].min(0), v[piece == k].max(0)
            if np.allclose(np.r_[lo, hi], [-.58, .77, 3.99, .58, 1.93, 5.37], atol=.02):
                return {i for i, p in enumerate(polys) if piece[p[0]] == k}
        raise SystemExit("axle housing not found")
    x, r = v[:, 0], np.hypot(v[:, 1], v[:, 2])
    lip, plate = (x > .355) & (r > .78), (x < -.305) & (r < .745)
    return {i for i, p in enumerate(polys) if lip[p].all() or plate[p].all()}


def corners(o):
    """Every triangle as sorted corners (place, texture place, normal), and which way it faces."""
    m, v = o.data, studs(o)
    m.calc_loop_triangles()
    uv, n, rows = m.uv_layers[0].data, m.corner_normals, []
    R = o.matrix_world.to_3x3().normalized()
    for t in m.loop_triangles:
        c = v[list(t.vertices)]
        face = np.cross(c[1] - c[0], c[2] - c[0])
        q = [np.r_[c[k], uv[l].uv, (np.array(R @ n[l].vector)[[0, 2, 1]] * [-1, 1, 1])] for k, l in enumerate(t.loops)]
        q.sort(key=lambda z: tuple(np.round(z[:5], 3)))
        rows.append((np.concatenate(q), face / max(np.linalg.norm(face), 1e-12), np.linalg.norm(face) / 2))
    rows.sort(key=lambda z: tuple(np.round(z[0].reshape(3, 8)[:, :5].ravel(), 3)))
    return np.array([z[0] for z in rows]).reshape(-1, 3, 8), np.array([z[1] for z in rows]), np.array([z[2] for z in rows])


def read(path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=path, use_custom_normals=True, use_image_search=False)
    return {o.name: o for o in bpy.context.scene.objects if o.type == "MESH"}


def write(name, obs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs:
        o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, name), use_selection=True, object_types={"MESH"}, apply_unit_scale=True, axis_forward="-Z",
                             axis_up="Y", mesh_smooth_type="OFF", use_tspace=True, use_mesh_modifiers=False, bake_anim=False, path_mode="RELATIVE")


os.makedirs(OUT, exist_ok=True)
obs = read(Y + r"\truck\YardTruck.fbx")
old, turned = {k: corners(o) for k, o in obs.items()}, {}
for k in THREE:
    m, w = obs[k].data, wrong(obs[k])
    ns = [n.vector.copy() for n in m.corner_normals]
    new = {}
    for i in w:                                                              # a turned face lists its corners backwards: carry the normals by vertex
        p = m.polygons[i]
        new[i] = {m.loops[l].vertex_index: -ns[l] for l in p.loop_indices}
        turned[k] = turned.get(k, 0) + len(p.loop_indices) - 2
    for i in w:
        m.polygons[i].flip()
    m.update()
    for i in w:
        for l in m.polygons[i].loop_indices:
            ns[l] = new[i][m.loops[l].vertex_index]
    m.normals_split_custom_set(ns)
    if "Hub" in k:                                                           # studs in Roblox axes: x along the axle, file axes scaled by the object
        v, back = studs(obs[k]), obs[k].matrix_world.inverted()
        for i in np.flatnonzero((v[:, 0] < -.305) & (abs(np.hypot(v[:, 1], v[:, 2]) - .74) < .006)):
            x, y, z = v[i] * [1, PLATE / .74, PLATE / .74]
            m.vertices[i].co = back @ Vector((-x, z, y))
        m.update()
write("YardTruck.fbx", obs.values())
write("TruckTurn.fbx", [obs[k] for k in THREE])
for f in ("YardTruck.fbx", "TruckTurn.fbx"):
    got = read(os.path.join(OUT, f))
    assert set(got) == (set(old) if f[0] == "Y" else set(THREE)), sorted(got)
    for k, o in got.items():
        (a, fa, area), (b, fb, _) = old[k], corners(o)
        assert a.shape == b.shape, k + " has another number of triangles"
        moved = abs(a[:, :, :3] - b[:, :, :3]).max((1, 2)) > 1e-4
        big = area > 1e-6
        back = (fa * fb).sum(1) < 0
        want = np.where(back[:, None, None], -1, 1) * a[:, :, 5:]
        off = np.degrees(np.arccos(np.clip((want * b[:, :, 5:]).sum(2), -1, 1)))[big]
        print(f, k, "triangles", len(a), "moved", int(moved.sum()), "turned", int((back & big).sum()), "of", turned.get(k, 0), "| place off %.5f studs, texture off %.6f, normal off %.2f deg"
              % (abs(a[:, :, :3] - b[:, :, :3]).max(), abs(a[:, :, 3:5] - b[:, :, 3:5]).max(), off.max()), [s.name for s in o.data.materials])
