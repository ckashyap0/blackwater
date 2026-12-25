"""art/hq/shape.py's edge check (M2 sharp, M3 coarse) on an .fbx, every face counted, WITHOUT Blender: runs beside a playtest.
  python tools/studio/r65/shape_fbx.py <file.fbx> [prop]     one line per mesh, one per prop with its share; with a prop: where the worst edges are"""
import os, struct, sys, types, zlib
import numpy as np
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..')
for m in ('bpy', 'mathutils'): sys.modules.setdefault(m, types.ModuleType(m))
sys.path.insert(0, os.path.join(ROOT, 'art', 'hq')); import shape as H


def nodes(d, at, end, head):
    """Binary FBX: [(name, properties, children)]. head: 32 bit before version 7.5, 64 bit after."""
    out = []
    while at < end:
        stop, n, size, l = struct.unpack_from(head, d, at); w = struct.calcsize(head)
        if not stop: break
        name = d[at + w:at + w + l].decode(); q = at + w + l; props, last = [], q + size
        while q < last:
            k = chr(d[q]); q += 1
            if k in 'SR': c, = struct.unpack_from('<I', d, q); props.append(d[q + 4:q + 4 + c]); q += 4 + c
            elif k in 'fdlib':
                c, z, b = struct.unpack_from('<III', d, q); raw = d[q + 12:q + 12 + b]; props.append(np.frombuffer(zlib.decompress(raw) if z else raw, {'f': '<f4', 'd': '<f8', 'l': '<i8', 'i': '<i4', 'b': 'i1'}[k])); q += 12 + b
            else: f = {'Y': '<h', 'C': '<b', 'I': '<i', 'F': '<f', 'D': '<d', 'L': '<q'}[k]; props.append(struct.unpack_from(f, d, q)[0]); q += struct.calcsize(f)
        out.append((name, props, nodes(d, last, stop, head))); at = stop
    return out


def meshes(path):
    d = open(path, 'rb').read(); head = '<QQQB' if struct.unpack_from('<I', d, 23)[0] >= 7500 else '<IIIB'
    top = {n: c for n, p, c in nodes(d, 27, len(d), head)}; got = {}
    for n, p, c in top['Objects']:
        if n != 'Geometry': continue
        k = {a: b for a, b, _ in c}; v = k['Vertices'][0].reshape(-1, 3); idx = k['PolygonVertexIndex'][0]; t, poly = [], []
        for i in idx:
            poly.append(~i if i < 0 else i)
            if i < 0: t += [(poly[0], poly[j], poly[j + 1]) for j in range(1, len(poly) - 1)]; poly = []
        _, first, back = np.unique(np.round(v, 4), axis=0, return_index=True, return_inverse=True)
        got[p[1].split(b'\0')[0].decode()] = (v[first], back.reshape(-1)[np.array(t)], np.ones(len(t), bool))
    return got


if __name__ == '__main__':
    tot = {}; H.DEBUG = len(sys.argv) > 2
    for name, m in sorted(meshes(sys.argv[1]).items()):
        if len(sys.argv) > 2 and not name.startswith(sys.argv[2]): continue
        r = H.shape(*m); print('%-26s size %s tris %5d  sharp %.2f of %.2f  coarse %.2f of %.2f  %s' % ((name, np.round(np.ptp(m[0], axis=0), 2), len(m[1])) + tuple(r)))
        a = tot.setdefault(name.split('_')[0], np.zeros(4)); a += np.array(r[:4], float)
    for p, a in tot.items(): print('%-18s sharp %4.1f%% (limit 2)   coarse %4.1f%% (limit 6)' % (p, 100 * a[0] / max(a[1], 1e-9), 100 * a[2] / max(a[3], 1e-9)))
