"""BlackWater | Clearwell arrival landing. Geometry and contact points in metres."""

# The shell is pressed as one sheet: inside crown, underside, rolled lip, brim top, outer crown.
def shell_plastic(nb, brim=False, inside=False):
    x, y, z = nb.xyz()
    grain = nb.noise(98, 5, .62)
    clouds = nb.noise(16, 6, .69, seed=3.6)
    dirt = nb.mul(nb.sub(1, nb.ao(.022)), .62)
    # Impact scuffs: short directional scrapes plus a few deeper gouges.
    scrape = nb.noise(155, 2, .52, stretch=(.1, 1, 1.8), seed=4.2)
    scuff = nb.mul(nb.smooth(scrape, .62, .72), nb.smooth(clouds, .40, .58))
    gouge = nb.mul(nb.smooth(nb.vor(38, 'F1', 'Distance', rnd=1.0), .05, .015),
                   nb.smooth(nb.noise(7, 3, .5, seed=8.1), .58, .66))
    colour = nb.mixc(clouds, (.80, .785, .715), (.70, .665, .56))
    # The crown yellows. Hung crown-out, the crown faces -Y.
    colour = nb.mixc(nb.smooth(y, -.06, -.14, 0, .55), colour, (.74, .69, .53))
    if brim or inside:
        dirt = nb.add(dirt, nb.mul(nb.smooth(nb.add(clouds, nb.mul(grain, .46)), .66, .92),
                                   .62 if brim else .3))
    rubbed = nb.add(nb.mul(nb.edge(.0025), .3), nb.mul(scuff, .7))
    colour = nb.mixc(rubbed, colour, (.33, .31, .26))
    colour = nb.mixc(nb.mul(gouge, .8), colour, (.18, .16, .12))
    colour = nb.mixc(dirt, colour, (.105, .074, .041))
    rough = nb.mixf(dirt, nb.add(.30, nb.mul(grain, .16)), .84)
    rough = nb.mixf(scuff, rough, .66)
    height = nb.add(nb.mul(grain, .018), nb.add(nb.mul(scuff, -.06), nb.mul(gouge, -.12)))
    if not brim and not inside:
        # Two low side ribs in the normal map, fading out toward the brim (height above its plane).
        # The comb is geometry.
        ny, nz, d0 = HAT_PLANE
        above = nb.add(nb.add(nb.mul(y, ny), nb.mul(z, nz)), -d0)
        fade = nb.smooth(above, .012, .05)
        ax = nb.math('ABSOLUTE', x)
        rib = nb.mul(nb.smooth(nb.math('ABSOLUTE', nb.sub(ax, .054)), .009, .003), fade)
        height = nb.add(height, nb.mul(rib, .8))
        colour = nb.mixc(nb.mul(rib, nb.smooth(scrape, .5, .62, 0, .5)), colour, (.42, .39, .32))
    return colour, rough, 0, height


def hat_surfaces():
    return {'Shell': (shell_plastic, {}), 'Brim': (shell_plastic, dict(brim=True)),
            'ShellInside': (shell_plastic, dict(inside=True)),
            'Webbing': (canvas, dict(base=(.29, .235, .15))),
            'Sweatband': (vinyl, dict(base=(.075, .037, .02)))}


def hard_hat():
    """1960s full-brim thermoplastic helmet: comb ridge, side ribs (normal map), drooped brim with a
    rolled lip, crossed cradle tapes and headband. Built upright, then hung crown-out from the rear lip."""
    p = Prop('HardHat', 'wall', texture_set='HardHat')
    b = p.bm()
    global HAT_PLANE
    N, P = 32, 2.6
    RX, RY, ZJ, HC = .104, .124, .020, .112
    angles = [t + .1 * math.sin(2 * t) for t in (TAU * j / N for j in range(N))]   # a little denser fore and aft

    def smooth(e0, e1, v):
        t = min(1, max(0, (v - e0) / (e1 - e0)))
        return t * t * (3 - 2 * t)

    def dome(a, phi, k=1.0, dz=0.0, ridge=False):
        s = math.sin(phi) ** (2 / P)
        c = max(0, math.cos(phi)) ** (2 / P)
        return (k * RX * s * math.cos(a), k * RY * s * math.sin(a), ZJ + dz + k * HC * c)

    def brim(a, off, dz):
        n = Vector((math.cos(a) / RX, math.sin(a) / RY, 0)).normalized()
        width = .032 + .020 * max(0, -math.sin(a)) ** 2 + .012 * max(0, math.sin(a)) ** 2
        droop = .004 + .009 * math.cos(a) ** 2
        o = off(width)
        q = Vector((RX * math.cos(a), RY * math.sin(a), 0)) + n * o
        return (q.x, q.y, ZJ + dz - droop * min(1, o / width))

    inner = [[dome(a, phi, .955, -.006, False) for a in angles] for phi in (.07, .8)]
    inner.append([(.955 * RX * math.cos(a), .955 * RY * math.sin(a), ZJ - .012) for a in angles])
    under = [(lambda w: w - .006, -.0145), (lambda w: w + .0012, -.0112),
             (lambda w: w + .0004, -.0068), (lambda w: w - .0045, -.0082), (lambda w: .003, -.0015)]
    lip = [[brim(a, off, dz) for a in angles] for off, dz in under]
    outer = [[dome(a, phi, dz=.002) for a in angles] for phi in
             (math.pi / 2, 1.40, 1.20, .98, .74, .50, .30, .15, .035)]
    rings = inner + lip + outer
    fs = loft(p, 'Shell', rings)
    p._finish_faces(fs[:(len(inner) - 1) * N], 'ShellInside')
    p._finish_faces(fs[(len(inner) - 1) * N:(len(inner) - 1 + len(lip) + 1) * N], 'Brim')
    for ring, surf in ((rings[0][::-1], 'ShellInside'), (rings[-1], 'Shell')):
        p._finish_faces([b.faces.new([b.verts.new(co) for co in ring])], surf, smooth=True)

    # Moulded comb, front to back over the crown. Each section is laid on the shell, so the flanks
    # meet it all the way across; the ends sink into the shell.
    centre = Vector((0, 0, ZJ + .002))
    def on_shell(q):
        d = q - centre
        rho = math.hypot(d.x / RX, d.y / RY)
        h = max(d.z, 1e-6) / HC
        return centre + d * (rho ** P + h ** P) ** (-1 / P)
    section = [(-.027, -.004), (-.0225, 0), (-.0135, .0048), (-.005, .0070),
               (.005, .0070), (.0135, .0048), (.0225, 0), (.027, -.004)]
    phis = [1.5, 1.24, .97, .72, .47, .22]
    spine = ([(dome(-math.pi / 2, f, dz=.002), f) for f in phis] + [(dome(0, 0, dz=.002), 0)] +
             [(dome(math.pi / 2, f, dz=.002), f) for f in reversed(phis)])
    comb = []
    for i, (q, f) in enumerate(spine):
        q = Vector(q)
        t = (Vector(spine[min(i + 1, len(spine) - 1)][0]) - Vector(spine[max(i - 1, 0)][0])).normalized()
        n = Vector((q.x / RX**2, q.y / RY**2, (q.z - centre.z) / HC**2)).normalized()
        side = t.cross(n).normalized()
        tall = smooth(1.5, 1.16, f)
        wide = .5 + .5 * smooth(1.5, 1.16, f)
        comb.append([on_shell(q + side * u * wide) + n * (v * tall if v > 0 else v)
                     for u, v in section])
    loft(p, 'Shell', comb)

    # Headband sits below the shell edge. Two crossed cradle tapes clear the crown by about 27 mm
    # and key into four moulded lugs just inside the brim.
    band = [(.087 * math.cos(t), .103 * math.sin(t), ZJ - .004) for t in (TAU * j / 16 for j in range(16))]
    p.sweep('Sweatband', band, prof=[(-.0012, -.012), (.0012, -.012), (.0012, .012), (-.0012, .012)],
            closed=True, ref=(0, 0, 1))
    for k, a in enumerate((math.radians(40), math.radians(140))):
        path = []
        for j in range(9):
            t = -1 + 2 * j / 8
            path.append((.093 * t * math.cos(a), .110 * t * math.sin(a),
                         ZJ + .002 + (.078 + .0025 * k) * (1 - abs(t) ** 2.2)))
        # A single-sided tape facing the wearer's head (the only side anyone sees).
        side = Vector((-math.sin(a), math.cos(a), 0)) * .009
        edge = [(b.verts.new(Vector(q) - side), b.verts.new(Vector(q) + side)) for q in path]
        tape = [b.faces.new((l0, r0, r1, l1)) for (l0, r0), (l1, r1) in zip(edge, edge[1:])]
        b.normal_update()
        if tape[4].normal.z > 0:
            for f in tape:
                f.normal_flip()
        p._finish_faces(tape, 'Webbing', smooth=True)
    for a in (40, 140, 220, 320):
        a = math.radians(a)
        c, s = math.cos(a), math.sin(a)
        p.box('ShellInside', (.016, .006, .02), (.094 * c, .112 * s, ZJ + .004), rot=(0, 0, a + math.pi / 2),
              bevel=0)

    # Hang crown-out from the rear lip. The bottom of the brim rests on the wall; about 9 degrees lean.
    pose = Matrix.Rotation(math.radians(99), 4, 'X')
    pose.translation.y = -max((pose @ v.co).y for v in b.verts)
    bmesh.ops.transform(b, matrix=pose, verts=b.verts)
    up = pose.to_3x3() @ Vector((0, 0, 1))
    HAT_PLANE = (up.y, up.z, up.dot(pose @ Vector((0, 0, ZJ))))
    p.hang = tuple(pose @ Vector((0, .955 * RY, ZJ - .012)))   # inner rear edge of the shell
    p.notes[''] = ('Wall Y=0 in Blender. The upturned tip of a coat hook goes inside the rear shell edge at the '
                   'hang point (about 49 mm off the wall); the lower brim rests on the wall.')
    p.views = [(0, 6), (-55, 18), (40, -32)]
    p.detail = ((0.0, -.06, -.11), .15, -30, 14)
    return p



# Heavy cotton drill. Design UVs follow the cut of the panels through simulation.
def drill(nb, trim=False, faded=False):
    uv = nb.n('ShaderNodeUVMap', 'UV', _uv_map='Design')
    u, v, _ = nb.xyz(uv)
    fibre = nb.noise(260, 2, .58, stretch=(1, 2, .6))
    grain = nb.noise(16, 6, .65, seed=3.4)
    fabric = nb.mixc(grain, (.019, .024, .036), (.050, .061, .085))
    seam = nb.rgb((.125, .147, .148))
    height = nb.mul(fibre, .11)
    if trim:
        def edge(t):
            return nb.math('MINIMUM', t, nb.sub(1, t))
        def stitch(a, b):
            thread = nb.smooth(nb.math('ABSOLUTE', nb.sub(edge(a), .048)), .012, .003)
            return nb.mul(thread, nb.smooth(nb.math('SINE', nb.mul(b, TAU * 20)), -.6, -.1))
        thread = nb.math('MAXIMUM', stitch(u, v), stitch(v, u))
        fabric = nb.mixc(thread, fabric, seam)
        height = nb.add(height, nb.mul(thread, .25))
    fade = nb.smooth(nb.add(nb.mul(nb.edge(.004), .8), grain), .66, 1.2)
    if faded:
        fade = nb.add(fade, nb.mul(nb.smooth(fibre, .5, .7), .55))
    fabric = nb.mixc(fade, fabric, (.115, .125, .135))
    grime = nb.mul(nb.smooth(nb.xyz()[2], -.43, -.76),
                   nb.smooth(nb.noise(22, 5, .7, stretch=(1, 1, .3)), .48, .72, 0, .45))
    fabric = nb.mixc(grime, fabric, (.055, .04, .023))
    return (nb.mixc(nb.ao(.028), (.004, .006, .009), fabric),
            nb.mixf(fibre, .72, .94), 0, height)


def jacket_surfaces():
    return {'Drill': (drill, {}), 'LeftSleeve': (drill, {}), 'RightSleeve': (drill, {}), 'Lining': (drill, {}), 'Back': (drill, {}), 'Topstitch': (drill, dict(trim=True)),
            'Fray': (drill, dict(faded=True)),
            'Horn': (metal, dict(base=(.095, .070, .045), rough=.35, tarnish=.7, grime=.75)),
            'Stud': (metal, dict(base=(.38, .25, .09), rough=.38, tarnish=.9))}


def work_jacket():
    from math import sin, cos, pi
    p = Prop('WorkJacket', 'wall', texture_set='WorkJacket', density_class='hand', soft=True)
    p.tri_limit = 10000
    p.patterns = {'Drill': .56, 'Back': .56, 'LeftSleeve': .54, 'RightSleeve': .54}
    p.hang = (0, -.038, 0)
    p.notes[''] = 'Wall at depth zero. Seat the hook under the webbing loop, 38 mm out.'
    cols, rows, arm, SR = 16, 20, 6, 16
    verts, faces, pins, patterns, cuffs = [], [], {}, [], []
    panel = {}

    def vertex(co, weight=0):
        index = len(verts)
        verts.append(co)
        if weight:
            pins[index] = weight
        return index

    def cell(a, b, c, d, i, j, nx, ny, reverse=False):
        corners = [a, b, c, d]
        pattern = [(x / nx, 1 - z / ny) for x, z in
                   ((i, j), (i+1, j), (i+1, j+1), (i, j+1))]
        faces.append(corners[::-1] if reverse else corners)
        patterns.append(pattern[::-1] if reverse else pattern)

    # Shared shoulder seams and side seams. Leave the neck and both armholes open.
    for side in (-1, 1):
        for j in range(rows + 1):
            t = j / rows
            for i in range(cols + 1):
                u = 2*i/cols - 1
                if side == 1 and ((j == 0 and abs(u) >= .35) or
                                  (i in (0, cols) and j >= arm)):
                    panel[side, i, j] = panel[-1, i, j]
                    continue
                neck = max(0, 1 - abs(u)/.36)
                shoulder = .05 + .108 * abs(u)**1.45
                if neck and j < arm:
                    shoulder += neck * (.103 if side < 0 else -.016)
                x = u*(.185 - .038*sin(pi*t) + .014*t) + .012*sin(5*t)*t
                hem = .745 + .009*sin(11*u) + .01*u
                z = -(shoulder + (.322 - shoulder)*j/arm if j < arm else
                      .322 + (hem-.322)*(j-arm)/(rows-arm))
                fullness = (1 - u**6)**.55
                if j < arm:
                    fullness = max(fullness, sin(pi*j/arm))
                fullness *= min(1, .42*j + 2*neck)
                fold = ((.015*sin(9*u + 1.5*t + .5*side) + .005*sin(21*u - 2*t)) * (.25 + .9*t) +
                        .007*sin(6*u + 9*t) * (1 - t)) * (1 if side < 0 else .4)
                y = -.052 + .030*t + side*((.024 - .006*t)*fullness + fold)
                if j == 0 and side > 0 and neck:
                    y = -.038
                hold = 1 if j == 0 and abs(u) < .37 else .80 * max(0, 1 - j/5)
                panel[side, i, j] = vertex((x, y, z), hold)
        for j in range(rows):
            for i in range(cols):
                cell(panel[side,i,j], panel[side,i+1,j], panel[side,i+1,j+1],
                     panel[side,i,j+1], i, j, cols, rows, side < 0)

    # Sew the sleeve caps into the open edges, turning from outwards to down.
    for s, i in ((-1, 0), (1, cols)):
        last = [panel[-1,i,j] for j in range(arm)] + [panel[1,i,j] for j in range(arm, 0, -1)]
        for j in range(1, SR + 1):
            ring = []
            t = max(0, (j-3)/(SR-3))
            for k in range(2*arm):
                a = TAU*k/(2*arm)
                r = (.063 - .023*t + .004*sin(27*t+2*a) + .005*sin(41*t+a))
                if j >= SR - 2:
                    r = (.037, .042, .039)[j-(SR-2)]
                x = .224 + .016*sin(pi*t) - (.036+.012*s)*t*t + cos(a)*r
                z = -.307 - (.465+.017*s)*t + .011*sin(a)*t
                y = -.058 + (.012 - .006*s)*t - sin(a)*(.032 - .010*t + .005*cos(16*t+3*a))
                start = Vector(verts[last[k]])
                target = Vector((s*x,y,z))
                if j < 3:
                    target = start.lerp(target, 1/(4-j))
                    target.x += s*.019*cos(a)
                    target.z += .014*cos(a)
                ring.append(vertex(tuple(target), .6 * max(0,1-j/5)))
            for k in range(2*arm):
                m = (k+1)%(2*arm)
                if j >= SR - 1:
                    cuffs.append(len(faces))
                cell(last[k], last[m], ring[m], ring[k], k, j-1, 2*arm, SR, s < 0)
            last = ring

    mesh = bpy.data.meshes.new('Drill pattern')
    mesh.from_pydata(verts, [], faces)
    mesh.uv_layers.new(name='Atlas')
    design = mesh.uv_layers.new(name='Design')
    for face, pattern in zip(mesh.polygons, patterns):
        for loop, coords in zip(face.loop_indices, pattern):
            design.data[loop].uv = coords
    coat = bpy.data.objects.new('Drill', mesh)
    SCN.collection.objects.link(coat)
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, .05, -.38))
    wall = bpy.context.object
    wall.dimensions = (1.2, .1, 1.4)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bpy.ops.mesh.primitive_cylinder_add(radius=.008, depth=.07, location=(0, -.035, -.008),
                                       rotation=(pi/2,0,0))
    hook = bpy.context.object
    try:
        drape_cloth(coat, pins, [wall, hook], frames=20, thickness=.0023, time_scale=.4)
        # Soften angular spring creases in the heavy drill.
        relax = coat.modifiers.new('Relax drill', 'SMOOTH')
        relax.factor, relax.iterations = .52, 2
        bpy.ops.object.modifier_apply(modifier=relax.name)
        mesh = coat.data
        b = p.bm()
        b.from_mesh(mesh)
        p._mat('Drill')
        b.faces.ensure_lookup_table()
        # Solidify appends the reversed inner skin. Reserve the most area for the visible outer drill.
        for idx in range(len(faces), 2 * len(faces)):
            b.faces[idx].material_index = p._mat('Lining')
        for idx in range(rows * cols, 2 * rows * cols):
            b.faces[idx].material_index = p._mat('Back')
        for idx in range(rows * cols * 2, len(faces)):
            name = 'LeftSleeve' if idx < rows * cols * 2 + SR * arm * 2 else 'RightSleeve'
            b.faces[idx].material_index = p._mat(name)
        # Solidify rims have collapsed pattern UVs. Let smart projection develop them.
        for idx in range(2 * len(faces), len(b.faces)):
            b.faces[idx].material_index = p._mat('Fray')
        for idx in cuffs:
            b.faces[idx].material_index = p._mat('Fray')
        xyz = [v.co.copy() for v in mesh.vertices[:len(verts)]]
        if not all(math.isfinite(q.length) and q.length < 1.1 and q.y < .001 for q in xyz):
            raise ValueError('Cloth escaped the wall or the hanger')
    finally:
        for obj in (coat, wall, hook):
            data = obj.data
            bpy.data.objects.remove(obj, do_unlink=True)
            bpy.data.meshes.remove(data)

    def point(i, j, side=-1):
        return xyz[panel[side,i,j]]

    # Patches follow the simulated front vertices, including skew from the
    # weight of each sleeve. Turn the top edge outward to leave an open lip.
    def patch(x0, y0, w, h, lift, flap=False):
        grid = {}
        for j in range(h+1):
            for i in range(w+1):
                co = point(x0+i, y0+j).copy()
                co.y -= .0014 + lift * (sin(pi*i/w)**.65) * (j/h if flap else 1-j/h)**.55
                if flap and j == h:
                    co.z -= .011*sin(pi*i/w)
                if not flap and j == h and i in (0,w):
                    co = co.lerp(point(x0+i, y0+j-1), .31)
                grid[i,j] = b.verts.new(co)
        for j in range(h):
            for i in range(w):
                # Keep the torso's quad diagonal under the turned fabric.
                indices = [(i,j+1), (i+1,j+1), (i+1,j), (i,j)]
                face = b.faces.new([grid[ij] for ij in indices])
                face.material_index = p._mat('Topstitch')
                face.smooth = True
                for loop, (u,v) in zip(face.loops, indices):
                    loop[b.loops.layers.uv['Design']].uv = (u/w, 1-v/h)
        return grid

    def button(co):
        p.lathe('Horn', [(.0075,0), (.008,.0022), (.0055,.0038), (0,.0032)], co,
                rot=(pi/2,0,0), seg=10)

    # Turned cuffs. Sample the two outer rings after simulation so each welt
    # and its press fastener follows the twist of its own sleeve.
    for side in range(2):
        start = len(xyz) - (2-side)*SR*2*arm
        band = xyz[start+(SR-2)*2*arm:start+(SR-1)*2*arm]
        p.sweep('Fray', band, radius=.0018, seg=4, closed=True)
        fastener = min(band, key=lambda co: co.y)
        button(fastener)
    for x in (2, 9):
        patch(x, 13, 5, 5, .008)
    patch(10, 6, 4, 4, .005)
    flap = patch(10, 4, 4, 3, .012, True)
    button(flap[2,2].co.copy())
    strip = patch(7, 1, 2, 19, .003)
    for j in (2, 5, 8, 11, 14, 17):
        button(strip[1,j].co.copy())

    # Collar leaves roll away from the neck over the front yoke.
    for s in (-1,1):
        grid = {}
        for j in range(5):
            for i in range(6):
                t, v = i/5, j/4
                origin = point(8+s*i, 0)
                dest = point(8+s*(i+1), 2)
                co = origin.lerp(dest, v)
                co.z += .012*(1-v) - .031*v*sin(pi*t)
                co.y -= .012*sin(pi*v) + .007*v
                grid[i,j] = b.verts.new(co)
        for i in range(5):
            for j in range(4):
                ij = [(i,j), (i,j+1), (i+1,j+1), (i+1,j)]
                if s < 0:
                    ij.reverse()
                face = b.faces.new([grid[k] for k in ij])
                face.material_index = p._mat('Topstitch')
                face.smooth = True
                for loop, (u,v) in zip(face.loops, ij):
                    loop[b.loops.layers.uv['Design']].uv = (u/5, 1-v/4)
    # Webbing is a flat strap, seated on top of the 16 mm hook fixture.
    loop = [point(7,0,1)] + [(.013*cos(pi*k/12), -.038, -.012 + .013*sin(pi*k/12))
                               for k in range(12,-1,-2)] + [point(9,0,1)]
    p.sweep('Fray', loop, prof=roundrect(.002,.014,.00075,1), ref=(0,1,0))
    p.detail = (tuple(point(10,5)), .29, 14, 7)
    return p



def log_sheet():
    w, h = 1000, 1400
    sheet = paper(h, w, 416, (.91, .87, .756), .32)
    ink_blue = (.089, .171, .185)
    lines = np.zeros((h, w))
    for x in (62, 211, 416, 623, 798, 938):
        draw_line(lines, (x, 391), (x, 1210), 4 if x in (62, 938) else 2.6)
    for y in (280, 294, 391, 462, *range(530, 1211, 68), 1321):
        draw_line(lines, (62, y), (938, y), 4 if y in (280, 391, 462, 1210) else 2.6)
    titles = [('WATERWORKS', 500, 172, 58), ('CLEARWELL    /    SHIFT RETURN', 500, 245, 28),
              ('DATE', 123, 342, 23), ('NIGHT DUTY', 800, 342, 23),
              ('TIME', 137, 426, 20), ('LEVEL  FT', 313, 426, 20), ('FLOW  G.P.H.', 520, 426, 20),
              ('PUMP No.', 710, 426, 20), ('INIT.', 867, 426, 20),
              ('REPORT ANY CHANGE OF COLOUR AT ONCE', 500, 1265, 25),
              ('W.W. 17   /   REV. 1962', 226, 1352, 17), ('DUTY FOREMAN', 788, 1352, 17)]
    sheet = ink(sheet, np.maximum(lines, sans_mask(w, h, titles)), ink_blue, .93)
    # Handwritten pencil figures (a system handwriting face, else the sans), ticks in the
    # initials column, a circled falling level, a struck-out figure and a note at the foot.
    hand = next((f for f in (r'C:\Windows\Fonts\segoepr.ttf', r'C:\Windows\Fonts\Inkfree.ttf')
                 if os.path.isfile(f)), None)
    def written(items):
        if not hand:
            return sans_mask(w, h, [(s, x, y, size * .62) for s, x, y, size, _ in items])
        return text_raster(w, h, [(s, x, y, size, hand, rot, 0, 'CENTER') for s, x, y, size, rot in items])
    pencil = [('17 / 10 / 96', 362, 336, 40, 1.5)]
    rnd = random.Random(1962)
    marks = np.zeros((h, w))
    for i, row in enumerate((('22.00','12.5','3,614','2','JH'), ('23.00','12.1','3,590','2','JH'),
                             ('00.00','11.7','3,640','2','JH'), ('01.00','10.2','3,605','2','JH'),
                             ('02.00','8.3','3,590','2','JH'), ('03.00','6.1','3,598','2',''),
                             ('03.12','',' ','',''))):
        for j, val in enumerate(row):
            if val.strip():
                pencil.append((val, (135,311,520,710,858)[j] + rnd.uniform(-7, 7),
                               494 + 68*i + rnd.uniform(-5, 5), rnd.uniform(36, 41), rnd.uniform(-4, 3)))
    # Tick beside each JH, a struck 3,590 corrected to 3,605, a ring round the low 6.1.
    for i in range(5):
        y0 = 500 + 68*i
        draw_line(marks, (895, y0), (902, y0 + 9), 3)
        draw_line(marks, (902, y0 + 9), (921, y0 - 14), 3)
    draw_line(marks, (470, 836), (572, 828), 3)
    pencil.append(('3,605', 604, 806, 27, -6))
    yy, xx = np.ogrid[:h, :w]
    ring = np.abs(np.hypot((xx - 311) / 1.45, yy - 836) - 30)
    marks = np.maximum(marks, sm(ring, 2.6, .8) * (xx > 268))
    pencil += [('level falling - told Eng.', 400, 1172, 34, -1.5), ('pump 2 noisy', 690, 975, 30, -3)]
    sheet = ink(sheet, np.maximum(written(pencil), marks) * (.85 + .15 * fnoise(h, w, 1.2, 77)),
                (.12, .12, .13), .88)
    red = sans_mask(w, h, [('CHECKED', 751, 1103, 39)])
    box = [(604,1060), (898,1060), (898,1146), (604,1146)]
    for i, a in enumerate(box):
        draw_line(red, a, box[i-1], 6)
    sheet = ink(sheet, red * sm(fnoise(h, w, .65, 99), .3, .62), (.49,.095,.056), .79)
    yy, xx = np.ogrid[:h, :w]
    ring = np.abs(np.hypot(xx - 89, yy - 1117) - 168 + 4*fnoise(h,w,1.4,417))
    stain = sm(ring, 12, 1) * sm(fnoise(h,w,1.8,418), .24,.74)
    return to_bpy('Shift_return', ink(sheet, stain, (.43,.244,.09), .39))


def hardboard(nb):
    pulp = nb.noise(240, 4, .6, stretch=(1, .5, .58))
    old = nb.noise(22, 7, .69)
    edge = nb.edge(.002)
    colour = nb.mixc(pulp, (.116,.047,.016), (.296,.129,.044))
    worn = nb.smooth(nb.add(nb.mul(edge,.71), old), .65, 1.04)
    colour = nb.mixc(worn, colour, (.39,.225,.107))
    colour = nb.mixc(nb.sub(1, nb.ao(.015)), colour, (.046,.022,.011))
    return colour, nb.mixf(pulp,.54,.81), 0, nb.add(nb.mul(pulp,.084), nb.mul(worn,-.052))


def board_surfaces():
    return {'Hardboard': (hardboard, {}), 'Print': (imagesurf, dict(im=log_sheet(), grime=.22)),
            'Buff': (flat, dict(c=(.59,.508,.339))), 'Stock': (flat, dict(c=(.69,.634,.468))),
            'Spring': (metal, dict(base=(.72,.72,.69), rough=.30, pit=.15, tarnish=.25, rust=.04, grime=.4)),
            'Nail': (metal, dict(base=(.175,.136,.099), rough=.56, rust=.74, pit=.87))}


def clipboard():
    p = Prop('Clipboard', 'wall', texture_set='Clipboard')
    p.notes[''] = 'Flat back on wall. Nail axis passes through the punched steel tab above the board.'
    p.detail = ((0, -.012, .120), .203, -20, 16)
    p.views = [(0, 1), (-43, 10), (54, -25)]
    # Fibreboard with radiused corners and rolled edges, broad face on the wall.
    def plate(surf, w, h, r, z, section, n=3):
        rings = [[(x, y, zz + z) for x, zz in roundrect(w - 2*t, h - 2*t, r - t, n)]
                 for t, y in section]
        loft(p, surf, rings)
        for ring in (rings[0][::-1], rings[-1]):
            b = p.bm()
            p._finish_faces([b.faces.new([b.verts.new(c) for c in ring])], surf)
    plate('Hardboard', .237, .350, .013, 0, [(.0012,0),(0,-.0011),(0,-.0039),(.0012,-.005)])
    # Stamped hanging eye. Metal wraps from the back, around the hole, onto the front.
    eye = .187
    p.hang = (0, -.006, eye + .0035)
    def tab(radius, y, outside=False):
        ring = []
        for i in range(16):
            a = i*TAU/16
            c, s = math.cos(a), math.sin(a)
            r = radius if not outside or s >= 0 else min(radius/max(1e-6,abs(c)), .038/max(.001,-s))
            ring.append((c*r, y, eye + r*s))
        return ring
    loft(p, 'Spring', [tab(.016,-.005,True), tab(.017,-.0058,True), tab(.016,-.0066,True),
                       tab(.0062,-.0066), tab(.0062,-.005), tab(.016,-.005,True)])
    p.lathe('Nail', [(.0025,0),(.0025,.008),(.006,.009),(.006,.010),(.004,.0106),(0,.011)],
            (0,0,eye+.0035), rot=(math.pi/2,0,0),seg=12)
    # The stock below the loose leaves has a browned cut edge.
    plate('Buff', .211, .300, .002, -.009, [(.0002,-.00502),(0,-.0053),(0,-.0068),(.0002,-.007)], 1)
    paper_sheet(p,'Stock','Stock',.209,.297,(-.001,-.00725,-.009),curl=0,corner=0,
                angle=-.013,grid=(1,1))
    paper_sheet(p,'Stock','Stock',.209,.297,(.001,-.00757,-.009),curl=0,corner=0,
                angle=.008,grid=(1,1))
    paper_sheet(p,'Stock','Print',.209,.297,(0,-.00794,-.009),curl=.002,corner=.009,
                angle=-.003,grid=(5,7))
    # Pressed hinge cheeks, hinge pin, two coils with tangent legs, sprung jaw and thumb lip.
    y, z = -.015, .145
    p.box('Spring',(.103,.0018,.021),(0,-.0075,.155),bevel=.0007,seg=1)
    p.cyl('Spring',.0024,.104,(0,y,z),axis='X',seg=12,bevel=.00045)
    for s in (-1,1):
        p.box('Spring',(.002,.012,.015),(s*.047,-.012,.149),bevel=.0008,seg=1)
        p.lathe('Spring', [(.0034, 0), (.0033, .0009), (.0025, .0015), (0, .0017)],
                Vector((s*.036,-.0084,.159)), rot=(math.pi/2, 0, 0), seg=8)
        pts = []
        for j in range(21):
            a = TAU*j/8
            pts.append((s*(.039 - .000705*j), y+.0039*math.cos(a), z+.0039*math.sin(a)))
        pts.insert(0,(s*.039,-.009,.158))
        pts.append((s*.0242,-.015,.127))
        p.sweep('Spring',pts,.00071,seg=4)
    # Pressed jaw: the lower lip touches the paper, the face bulges and rolls back over the
    # top, so its upper half faces up into the light like a real plated clip.
    cross = [(-.0165,.1555),(-.0175,.149),(-.0172,.1415),(-.0128,.1295),(-.0088,.1175),
             (-.008,.1148),(-.0095,.1138),(-.0115,.1155),(-.0155,.128),(-.020,.140),
             (-.0228,.149),(-.0228,.156),(-.0205,.1615),(-.0175,.1635),(-.015,.1615)]
    p.sweep('Spring',[(-.051,0,0),(.051,0,0)],prof=prof_yz_alongX(chamfer(cross,.0006)),ref=(0,0,1))
    return p



# Three-pint spun kettle. All distances, including the procedural print masks, are in metres.
def kettle_chrome(nb, spout=False):
    x, y, z = nb.xyz()
    grain = nb.noise(175, 3, .56, stretch=(1, 1, 2), seed=3.7)
    bloom = nb.noise(29, 5, .58, seed=8)
    pocket = nb.sub(1, nb.ao(.012))
    # Chalk around the rolled lip and where dribbles evaporate down the left cheek.
    if spout:
        lip = nb.smooth(x, -.131, -.148)
        chalk = nb.add(lip, nb.mul(.66, pocket))
    else:
        low = nb.mul(nb.smooth(z, .03, .021), nb.smooth(z, .014, .018))
        track = nb.smooth(nb.noise(95, 4, .52, stretch=(1, 1, .09)), .54, .68)
        dribble = nb.mul(track, nb.mul(nb.smooth(x, -.079, -.105), nb.smooth(z, .033, .077)))
        chalk = nb.add(nb.add(nb.mul(low, .55), dribble), nb.mul(.58, pocket))
    chalk = nb.mul(chalk, nb.smooth(nb.add(bloom, grain), .95, 1.27))
    # Broken, tilted whorls in greasy thumbprints. Preserve the chrome below the oil.
    grease = 0.
    tint = 0.
    if not spout:
        for cx, cz, slope in ((.046, .076, .42), (.029, .066, .30), (-.061, .055, -.32)):
            v = nb.mul(nb.sub(z, cz), 69)
            u = nb.add(nb.mul(nb.sub(x, cx), 114), nb.mul(v, slope))
            r = nb.math('SQRT', nb.add(nb.mul(u, u), nb.mul(v, v)))
            rings = nb.math('SINE', nb.add(nb.mul(r, 57), nb.add(nb.mul(u, 4), nb.mul(bloom, 8))))
            pad = nb.mul(nb.smooth(r, 1.21, .55), nb.add(.7, nb.mul(rings, .3)))
            grease = nb.add(grease, pad)
        grease = nb.mul(grease, nb.mul(nb.smooth(grain, .27, .64), nb.smooth(y, -.04, -.07)))
    dull = nb.add(nb.mul(.75, pocket), nb.mul(grease, .66))
    col = nb.mixc(dull, (.68, .70, .72), (.31, .29, .24))
    if not spout:
        wobble = nb.mul(nb.sub(nb.noise(11, 4, .6, seed=5.2), .5), .012)
        zz = nb.add(z, wobble)
        straw = nb.mul(nb.mul(nb.smooth(zz, .064, .036), nb.smooth(zz, .022, .03)),
                       nb.smooth(bloom, .25, .6, .6, 1))
        blue = nb.mul(nb.smooth(nb.math('ABSOLUTE', nb.sub(zz, .07)), .009, .002), .6)
        col = nb.mixc(nb.mul(straw, .9), col, (.70, .49, .23))
        tint = straw
        col = nb.mixc(blue, col, (.33, .38, .58))
    rr = nb.add(.105, nb.add(nb.mul(.17, grain), nb.mul(.08, bloom)))
    rr = nb.mixf(dull, rr, .62)
    # The heat-tinted band is slightly oxidised: less mirror, so its colour shows in dim light.
    rr = nb.mixf(nb.mul(tint, .5), rr, .38)
    met = nb.mixf(nb.mul(tint, .55), nb.mixf(pocket, .99, .65), .5)
    return (nb.mixc(chalk, col, (.77, .68, .50)), nb.mixf(chalk, rr, .90),
            nb.mixf(chalk, met, .03), nb.add(nb.mul(chalk, .16), nb.mul(grain, .012)))


def kettle_resin(nb):
    n = nb.noise(47, 5, .64)
    rub = nb.mul(nb.edge(.002, .002, .10), nb.smooth(n, .31, .62))
    wax = nb.mixc(n, (.008, .006, .005), (.028, .019, .014))
    return nb.mixc(rub, wax, (.065, .042, .026)), nb.mixf(rub, nb.add(.21, nb.mul(n, .21)), .19), 0., nb.mul(n, .027)


def kettle_braid(nb):
    u, v, _ = nb.duv()  # developed cable length in metres, fraction around
    twill = nb.math('PINGPONG', nb.mul(v, 4), 1)
    warp = nb.add(nb.mul(u, 112), nb.mul(twill, .58))
    fleck = nb.smooth(nb.math('SINE', nb.mul(warp, TAU)), .18, .58)
    yarn = nb.mixc(fleck, (.095, .049, .029), (.55, .44, .27))
    return nb.mixc(nb.ao(.01), (.06, .028, .011), yarn), .84, 0., nb.mul(twill, .13)


def kettle_surfaces():
    return {
        'KChrome': (kettle_chrome, {}),
        'KPour': (kettle_chrome, {'spout': True}),
        'KResin': (kettle_resin, {}),
        'KFlex': (kettle_braid, {}),
        'KThroat': (metal, dict(base=(.042, .035, .029), rough=.57, tarnish=.9)),
        'KBrass': (metal, dict(base=(.53, .33, .13), rough=.35, tarnish=.62)),
    }


def kettle():
    p = Prop('Kettle', 'floor', texture_set='Kettle')
    p.notes[''] = 'Origin at centre of insulating foot. Leave room on the worktop for the unplugged flex behind the kettle.'
    p.views = [(0,10), (-43,23), (145,38)]
    p.detail = ((-.067, -.02, .12), .207, -42, 29)
    # Bakelite foot, rolled seam above the element, domed body, rolled lid and mushroom knob.
    p.lathe('KResin', [(0, 0), (.086, 0), (.09, .002), (.092, .005),
                       (.092, .013), (.09, .015)], seg=32)
    body = [(.089, .014), (.097, .014), (.1025, .0175), (.101, .021),
            (.104, .027), (.105, .045), (.101, .070), (.092, .095), (.078, .116),
            (.061, .131), (.053, .1365), (.050, .140)]
    p.lathe('KChrome', body, seg=40)
    p.lathe('KChrome', [(.049, .138), (.055, .1405), (.056, .142), (.055, .144),
                        (.046, .146), (.030, .150), (.009, .151)], seg=32)
    p.lathe('KResin', [(.011, .150), (.009, .156), (.017, .161), (.0185, .165),
                       (.018, .170), (.015, .173), (0, .174)], seg=16)

    # Draw the lower edge of the spout onto the spin profile. A solder fillet runs around
    # the joint, and the pouring lip rolls inward into a dark, recessed throat.
    n = 16
    angles = [TAU * j / n for j in range(n)]
    def flange(d, w, h):
        ring = []
        for a in angles:
            y, z = w * math.cos(a), .082 - h * math.sin(a)
            r = np.interp(z, [q[1] for q in body], [q[0] for q in body])
            ring.append((-math.sqrt(r * r - y * y) - d, y, z))
        return ring
    def lip(x, z, w, h, slope):
        # Pinch the forward edge to a pouring point.
        return [(x - h * math.sin(a), w * math.cos(a) * (1 - .24 * math.sin(a)),
                 z + slope * h * math.sin(a)) for a in angles]
    outer = [flange(-.001, .029, .036), flange(.001, .029, .036), flange(.002, .026, .033),
             lip(-.107, .099, .023, .020, -.80), lip(-.123, .121, .017, .014, -.48),
             lip(-.142, .145, .013, .015, .19), lip(-.145, .148, .014, .016, .21),
             lip(-.145, .149, .0125, .0145, .21), lip(-.141, .144, .0115, .013, .19)]
    loft(p, 'KPour', outer)
    throat = lip(-.125, .123, .015, .012, -.48)
    loft(p, 'KThroat', [outer[-1], throat])
    p._finish_faces([p.bm().faces.new([p.bm().verts.new(c) for c in throat])], 'KThroat')

    # Bridge handle with separate bright straps and flush rivet heads. The steel straps
    # narrow at the bend, leaving clearance above the filler knob.
    for sign in (-1, 1):
        strap = [(sign*x, 0, z) for x, z in ((.057, .129), (.066, .145), (.079, .156),
                                             (.087, .166), (.087, .183))]
        p.sweep('KChrome', strap, prof=roundrect(.004, .020, .0015, 1), ref=(0, 1, 0))
    handle = []
    for i in range(15):
        a = i * math.pi / 14
        shoulder = math.sin(a)
        cx, cz = -.087 * math.cos(a), .174 + .065 * shoulder
        width = .011 + .004 * shoulder
        height = .008 + .0045 * shoulder
        if i in (0, 14):
            width -= .0015
            height -= .0015
        handle.append([(cx - height * math.cos(a) * math.cos(t), -width * math.sin(t),
                        cz + height * shoulder * math.cos(t)) for t in (TAU * j / 10 for j in range(10))])
    loft(p, 'KResin', handle)
    for sign, ring in ((-1, handle[0]), (1, handle[-1])):
        b = p.bm()
        p._finish_faces([b.faces.new([b.verts.new(c) for c in ring[::sign]])], 'KResin')
        p.screw('KChrome', (sign * .085, -.0116, .186), (0, -1, 0), r=.0047)

    # A stepped appliance plug seated in its shroud, with a tapered cable gland.
    def endbox(surf, profile):
        sections = [[(x, y, .043 + z) for y, z in roundrect(w, h, .006, 2)] for x, w, h in profile]
        loft(p, surf, sections)
        b = p.bm()
        p._finish_faces([b.faces.new([b.verts.new(c) for c in sections[-1]])], surf)
    endbox('KResin', [(.096, .059, .043), (.116, .059, .043), (.119, .055, .039)])
    endbox('KResin', [(.118, .049, .035), (.138, .046, .032), (.144, .037, .026)])
    p.lathe('KResin', [(.010, .143), (.010, .148), (.0075, .149), (.006, .165), (.004, .166)],
            (0, 0, .043), axis='X', seg=12)

    # The flex lies behind the vessel. Transport a developed UV along the curve so
    # the contrasting cloth braid turns continuously, including at the strain relief.
    path = [(.163, 0, .043), (.18, .001, .042), (.198, .007, .033),
            (.211, .020, .017), (.219, .035, .007), (.221, .048, .004)]
    path += [(.147 + .074*math.cos(a), .048 + .102*math.sin(a), .004)
             for a in np.linspace(0, math.pi / 2, 12)[1:]]
    path += [(.124, .149, .004), (.100, .144, .004), (.080, .140, .004),
             (.058, .139, .004), (.033, .141, .004), (.010, .146, .004),
             (-.017, .150, .006), (-.035, .151, .010), (-.053, .151, .012)]
    fs = p.sweep('KFlex', path, radius=.004, seg=6, caps=False)
    uv = p.bm().loops.layers.uv['Design']
    length = 0.
    for i, (a, b) in enumerate(zip(path, path[1:])):
        end = length + (Vector(b) - Vector(a)).length
        for j in range(6):
            for loop, u, v in zip(fs[6*i+j].loops, (length, length, end, end), (j, j+1, j+1, j)):
                loop[uv].uv = (u, v / 6)
        length = end

    # Period fused three-pin plug, laid flat on its rounded back.
    outline = chamfer([(-.026, -.015), (-.011, -.025), (.022, -.025),
                       (.022, .025), (-.011, .025), (-.026, .015)], .004)
    plug = [[(-.071 + x*s, .151 + y*s, z) for x, y in outline]
            for s, z in ((.82, 0), (.97, .003), (1, .018), (.95, .022))]
    loft(p, 'KResin', plug)
    for side, ring in ((-1, plug[0]), (1, plug[-1])):
        b = p.bm()
        p._finish_faces([b.faces.new([b.verts.new(c) for c in ring[::side]])], 'KResin')
    for dy in (-.0111, .0111):
        p.box('KBrass', (.004, .0064, .0178), (-.064, .151 + dy, .0309), bevel=.0006, seg=1)
    p.box('KBrass', (.0079, .004, .0227), (-.086, .151, .03335), bevel=.0006, seg=1)
    return p




# The case stands proud of a black backplate. The finger plate can be seen
# side-on over the printed annulus, with a separate brass stop at zero.
PHONE_ANGLES = [math.radians(30 + 30 * i) for i in range(10)]


def phone_prints():
    n = 768
    y, x = np.mgrid[:n, :n]
    r = np.hypot(x - n / 2, y - n / 2) / (n / 2)
    dial = paper(n, n, 222, (.94, .92, .81), .1)
    marks = np.zeros_like(r)
    digits = []
    for a, digit in zip(PHONE_ANGLES, '1234567890'):
        def polar(mm):
            d = n / 2 * mm / 61
            return n / 2 + d * math.cos(a), n / 2 - d * math.sin(a)
        digits.append((digit, *polar(39), 59))
        draw_line(marks, polar(52), polar(55), 5)
    marks = np.maximum(marks, sm(np.abs(r - .935), .006, .002))
    dial = ink(dial, marks, (.48, .12, .07))
    dial = ink(dial, sans_mask(n, n, digits), (.074, .062, .048))
    dial *= 1 - .26 * sm(r, .92, 1)[..., None]

    card = paper(n, n, 227, (.89, .83, .67), .6)
    trim = sm(np.abs(r - .86), .019, .008) + sm(np.abs(r - .81), .008, .002)
    for line in (260, 507):
        draw_line(trim, (137, line), (631, line), 6)
    card = ink(card, trim, (.34, .135, .085), .9)
    card = ink(card, sans_mask(n, n, [('WORKS', 384, 193, 61), ('EXT 24', 384, 383, 118),
                                       ('CONTROL', 384, 570, 55)]), (.09, .085, .07))

    grille = np.zeros((256, 256))
    for count, radius in ((1, 0), (8, 38), (15, 73)):
        for i in range(count):
            a = TAU * i / count
            disc(grille, 128 + radius * math.cos(a), 128 + radius * math.sin(a), 8)
    return to_bpy('number_ring', dial), to_bpy('extension', card), to_bpy('receiver', grille, 'Non-Color')


def phone_resin(nb, base=(.68, .57, .40), receiver=False):
    # Fine brown crazing and oxidised patches on the moulding, hand-polished grip.
    patina = nb.noise(13, 5, seed=16)
    pores = nb.noise(210, 3, seed=18)
    occlusion = nb.sub(1, nb.ao(.013))
    grain = nb.vor(110, 'DISTANCE_TO_EDGE')
    craze = nb.mul(nb.smooth(grain, .055, .003), nb.smooth(patina, .58, .74))
    soil = nb.add(nb.mul(occlusion, .68), nb.mul(craze, .4))
    col = nb.mixc(patina, base, [x * k for x, k in zip(base, (.91, .83, .67))])
    col = nb.mixc(soil, col, (.105, .064, .027))
    rr = nb.add(.26, nb.mul(pores, .21))
    if receiver:
        grip = nb.smooth(nb.math('ABSOLUTE', nb.xyz()[0]), .067, .03)
        rr = nb.mixf(grip, rr, nb.add(.14, nb.mul(patina, .17)))
    return col, nb.mixf(soil, rr, .71), 0, nb.sub(nb.mul(pores, .012), nb.mul(craze, .026))


def phone_grille(nb, im):
    col, rr, _, h = phone_resin(nb)
    hole = nb.n('ShaderNodeSeparateColor', 0, Color=nb.img(im))
    return nb.mixc(hole, col, (.014, .012, .009)), nb.mixf(hole, rr, 1), 0, nb.sub(h, nb.mul(hole, .28))


def phone_surfaces():
    dial, card, grille = phone_prints()
    return {
        'PhoneCase': (phone_resin, {}),
        'PhoneGrip': (phone_resin, dict(receiver=True)),
        'PhoneWire': (rubber, dict(base=(.071, .056, .036))),
        'PhoneChrome': (metal, dict(base=(.68, .65, .56), rough=.22, tarnish=.74, pit=.36)),
        'PhoneStop': (metal, dict(base=(.59, .39, .16), rough=.31, tarnish=.76)),
        'PhoneNumbers': (imagesurf, dict(im=dial, rough=.37, grime=.22)),
        'PhoneTicket': (imagesurf, dict(im=card, rough=.56, grime=.25)),
        'PhoneHoles': (phone_grille, dict(im=grille)),
    }


def phone_dial(p):
    # Dimensions in millimetres. All pieces tilt together to meet the sloping fascia.
    origin = Vector((0, -.0645, -.035))
    frame = Matrix.Rotation(math.pi / 2 - math.atan(.10), 3, 'X')

    def polar(r, a, depth):
        return origin + frame @ Vector((r * .001 * math.cos(a), r * .001 * math.sin(a), depth * .001))

    def printed_disc(surf, radius, depth, sides):
        b = p.bm()
        poly = b.faces.new([b.verts.new(polar(radius, TAU * k / sides, depth)) for k in range(sides)])
        p._finish_faces([poly], surf, lambda pt: tuple(.5 + q / (.002 * radius)
                                                      for q in (frame.transposed() @ (pt - origin))[:2]), False)

    def turned(surf, profile, seg):
        p.lathe(surf, [(r * .001, d * .001) for r, d in profile], origin, rot=frame, seg=seg)

    turned('PhoneWire', [(63, -1), (63, 3), (61, 4)], 32)
    turned('PhoneChrome', [(61, 3.5), (62, 6), (61, 7.4), (60, 7.4)], 32)
    printed_disc('PhoneNumbers', 61, 7, 32)
    # Twelve sectors with ten true apertures. Match the radial edges exactly
    # across adjoining sectors, so finish_prop can weld the finger plate.
    step = math.pi / 12
    for index in range(12):
        a = PHONE_ANGLES[0] + index * step * 2
        # CCW sector perimeter starts on the outer rim, traverses 4 arcs
        # and 4 radial segments per side, then returns on the inner rim.
        arc = [a + step * (j * 2 / 3 - 1) for j in range(4)]
        rim = ([polar(49, t, 12) for t in arc[:-1]] +
               [polar(r, arc[-1], 12) for r in (49, 41, 33)] +
               [polar(26, t, 12) for t in arc[:0:-1]] +
               [polar(r, arc[0], 12) for r in (26, 33, 41)])
        if index >= 10:
            b = p.bm()
            face = b.faces.new([b.verts.new(v) for v in rim])
            p._finish_faces([face], 'PhoneChrome', smooth=False)
            continue
        def aperture(r, depth):
            c = polar(39, a, depth)
            return [c + frame @ Vector((r * .001 * math.cos(t), r * .001 * math.sin(t), 0))
                    for t in [a + TAU * (j - 1.5) / 12 for j in range(12)]]
        loft(p, 'PhoneChrome', [rim, aperture(8.6, 12), aperture(8, 8.4)])
    # Outside lip and raised brass bezel protecting the directory ticket.
    turned('PhoneChrome', [(50, 8), (50, 11), (49, 12)], 32)
    turned('PhoneStop', [(26.4, 11), (26.4, 13), (25, 14), (22, 14), (21, 13)], 24)
    printed_disc('PhoneTicket', 21.5, 13.2, 24)
    a = math.radians(-39)
    p.sweep('PhoneStop', [polar(r, a, d) for r, d in
                           ((58, 7), (58, 13), (56, 16), (52, 17), (34, 17))],
            prof=chamfer([(-.005, -.001), (.005, -.001), (.005, .001), (-.005, .001)], .0005),
            ref=frame @ Vector((math.cos(a), math.sin(a), 0)))


def phone_flex(p):
    # Stretch increases towards the receiver. Ease out of the helix into
    # an uncoiled return to the underside gland without a sharp elbow.
    pts = [(.103, -.088, .063), (.108, -.088, .051), (.110, -.088, .041)]
    for k in range(9 * 8 + 1):
        t = k / (9 * 8)
        a = TAU * k / 8
        radius = .006 * min(1, k / 5, (72 - k) / 5)
        pts.append((.110 + .007 * math.sin(math.pi * t) + radius * math.cos(a),
                    -.088 + .046 * t + radius * math.sin(a), .031 - .211 * (1.29 * t - .29 * t * t)))
    for i in range(1, 7):
        a = math.pi * i / 6
        pts.append((.078 + .032 * math.cos(a), -.042, -.180 - .032 * math.sin(a)))
    pts.extend([(.046, -.042, -.156), (.046, -.042, -.118)])
    p.sweep('PhoneWire', pts, radius=.0024, seg=4, caps=False)
    p.lathe('PhoneWire', [(.004, 0), (.007, .013), (.007, .018)], (.046, -.042, -.125), seg=10)


def wall_phone():
    p = Prop('WallPhone', 'wall', texture_set='WallPhone')

    def outline(w, h, bevel, depth, slope=0):
        return [(x, -depth + slope * z, z) for x, z in roundrect(w, h, bevel)]

    seal = [outline(.158, .211, .019, 0), outline(.162, .215, .020, .003),
            outline(.162, .215, .020, .009)]
    moulding = [seal[-1], outline(.168, .222, .024, .011),
                outline(.166, .220, .025, .044, .08), outline(.161, .215, .026, .055, .10),
                outline(.154, .208, .027, .059, .10), outline(.142, .196, .028, .061, .10)]
    loft(p, 'PhoneWire', seal)
    loft(p, 'PhoneCase', moulding)
    b = p.bm()
    for surf, path in [('PhoneWire', seal[0][::-1]), ('PhoneCase', moulding[-1])]:
        p._finish_faces([b.faces.new([b.verts.new(v) for v in path])], surf, smooth=False)
    phone_dial(p)

    # A pair of fork castings support the underside of the bowed receiver.
    for side in (-1, 1):
        profile = [(-.046, .071), (-.087, .073), (-.107, .082), (-.111, .096),
                   (-.110, .108), (-.107, .111), (-.103, .109), (-.101, .096),
                   (-.097, .092), (-.068, .092), (-.063, .097), (-.061, .109),
                   (-.058, .111), (-.054, .108), (-.054, .097), (-.046, .094)]
        fork = p.sweep('PhoneCase', [(side * .044 + dx, 0, 0) for dx in (-.007, .007)],
                       prof=prof_yz_alongX(profile), ref=(0, 0, 1))
        # Break the thin moulding edges where the phone rests.
        rim = [e for f in fork[-2:] for e in f.edges]
        bevel = bmesh.ops.bevel(b, geom=rim, offset=.0013, segments=1, affect='EDGES', clamp_overlap=True)
        p._finish_faces(bevel['faces'], 'PhoneCase', smooth=True)
        # Two-piece flared Bakelite cups, seam, and perforated underside.
        pos = (side * .087, -.088, 0)
        p.lathe('PhoneGrip', [(.025, .048), (.029, .049), (.0305, .053), (.029, .060),
                              (.027, .068), (.021, .083), (.012, .092), (0, .095)],
                pos, seg=18)
        cup = [(pos[0] + .025 * math.cos(a), pos[1] - .025 * math.sin(a), .048)
               for a in [TAU * j / 18 for j in range(18)]]
        p._finish_faces([b.faces.new([b.verts.new(v) for v in cup])], 'PhoneHoles', 'planar', False)
    sections = []
    for x in (-.091, -.079, -.070, -.059, -.047, -.030, 0, .030, .047, .059, .070, .079, .091):
        t = abs(x) / .091
        z = .111 - .031 * t ** 2.5
        w = .034 + .010 * t * t
        section = roundrect(w, .028, .010, 2)
        sections.append([(x, -.083 - .005 * t * t + dy, z + dz) for dy, dz in section])
    loft(p, 'PhoneGrip', sections)
    phone_flex(p)
    p.detail = ((0, -.077, -.034), .157, -11, 15)
    p.notes[''] = 'Centre of black backplate on wall. Leave 0.71 studs below centre for flex.'
    return p



SURF_W = {'PhoneNumbers': 1.8, 'PhoneTicket': 2.2, 'PhoneHoles': 1.15,
          'Print': 1.95, 'Stock': .28, 'Buff': .40, 'Lining': .10, 'Back': .15,
          'Topstitch': 1.18, 'ShellInside': 1., 'HatRivet': 1.}


def main():
    builders = [hard_hat, work_jacket, clipboard, kettle, wall_phone]
    if '--only' in ARGS:
        # --only HardHat,Kettle builds a subset (iteration; the manifest then lists only those).
        wanted = ARGS[ARGS.index('--only') + 1].split(',')
        builders = [f for f in builders if f.__name__ in wanted or
                    ''.join(w.title() for w in f.__name__.split('_')) in wanted]
    props = [f() for f in builders]
    if '--review-only' in ARGS:
        return review_export('F2_Room1_HQ', props)
    for prop in props:
        prop.tri_limit = prop.tri_limit or 5000
    specs = {**hat_surfaces(), **jacket_surfaces(), **board_surfaces(),
             **kettle_surfaces(), **phone_surfaces()}
    run_kit('F2_Room1_HQ', props, specs)


if not os.environ.get('BW_NOMAIN'):
    main()
