"""Floor 4 batch 4, hands on the machines (C1 dials, C2 radio, C3 wire box).

Built in STUDS, scaled to metres at the end of each builder. Front is -Y.
  desk pieces   x 0 = middle of the desk, y 0 = face of the gauges, z 0 = desk top (Roblox y -126.95)
  radio knob    its own axis, y 0 = front of the set
  wire box      wall at y 0, floor at z 0, middle of the box at x 0, z 5
  python art/hq/assemble.py art/hq/kits/f4_hands_on.py <out.py>
  blender -b --factory-startup --python <out.py> -- <folder> --rough     grey shapes, sizes, clearances (gate 2)
  blender -b --factory-startup --python <out.py> -- <folder>             the painted pump knob (gate 3), upright: see upright()
Photos: tasks/R63_bar/refs_floor4.md
"""
KIT = 'F4HandsOn'
LIMIT = {}        # prop -> most triangles (tasks/R63_quality_bar.md)
AT = {}           # moving mesh -> how it moves, in studs (Blender axes)
SLOPE = 20        # degrees the knob blocks lean towards the player
KNOB = Matrix.Translation((0, 0, .355)) @ Matrix.Rotation(math.radians(SLOPE), 4, 'X')      # the shaft of a pump knob, on its block
SCREWS = [(-.4, -.32), (.4, -.32)]
SX, SY = .4, -.341          # the same two, seen along the shaft: what the paint works with
SURF_W = {}


def mesh(name, limit, cls='hand', kind='floor'):
    p = Prop(name, kind, texture_set=KIT, density_class=cls)
    p.tri_limit = limit; LIMIT[name] = limit
    return p


def metres(p):
    for b in p.parts.values(): bmesh.ops.scale(b, vec=Vector((STUD,) * 3), verts=b.verts)
    return p


class moved:
    """Everything built inside the block is turned / shifted by one matrix."""
    def __init__(self, p, m): self.p, self.m = p, m
    def __enter__(self): self.old = set(self.p.bm().verts)
    def __exit__(self, *a):
        b = self.p.bm(); bmesh.ops.transform(b, matrix=self.m, verts=[v for v in b.verts if v not in self.old])


def cap(p, key, ring, flip=False):
    b = p.bm(); f = b.faces.new([b.verts.new(Vector(v)) for v in (ring[::-1] if flip else ring)]); p._finish_faces([f], key)


def stud(p, key, r, h, at, to, seg=8, c=0, back=False):
    """Round part standing on a face: base centre `at`, grows h along `to`. c = one-step edge. No face against the wall unless back."""
    d = Vector(to).normalized(); u = d.orthogonal().normalized(); v = d.cross(u); at = Vector(at)
    ring = lambda q, t: [at + d * t + (u * math.cos(TAU * k / seg) + v * math.sin(TAU * k / seg)) * q for k in range(seg)]
    rs = ([ring(r - c, 0), ring(r, c)] if back and c else [ring(r, 0)]) + ([ring(r, h - c), ring(r - c, h)] if c else [ring(r, h)])
    loft(p, key, rs); cap(p, key, rs[-1])
    if back: cap(p, key, rs[0], True)


def band(p, key, at, to, prof, seg=8, ends=False):
    """Rings round an axis: prof = [(radius, distance along)]. For ties and hinge barrels."""
    d = Vector(to).normalized(); u = d.orthogonal().normalized(); v = d.cross(u); at = Vector(at)
    rs = [[at + d * t + (u * math.cos(TAU * k / seg) + v * math.sin(TAU * k / seg)) * q for k in range(seg)] for q, t in prof]
    loft(p, key, rs)
    if ends: cap(p, key, rs[-1]); cap(p, key, rs[0], True)


TIE = [(.056, -.035), (.075, 0), (.056, .035)]


def rope(p, key, pts, rads, seg=8):
    """A bundle that gets thinner: one ring per point, each with its own radius. Open at both ends."""
    pts = [Vector(q) for q in pts]; u = Vector((0, 1, 0)); rs = []
    for i, (c, r) in enumerate(zip(pts, rads)):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); u = (u - t * u.dot(t)).normalized(); v = t.cross(u)
        rs.append([c + (u * math.cos(TAU * k / seg) + v * math.sin(TAU * k / seg)) * r for k in range(seg)])
    loft(p, key, rs)


def shell(p, key, w, h, zc, r, prof, n=2):
    """Rounded rectangular shell: prof = [(inset, y)], from the back to the front and back in again."""
    loft(p, key, [[(x, y, z + zc) for x, z in roundrect(w - 2 * d, h - 2 * d, max(r - d, .02), n)] for d, y in prof])


# ---------------------------------------------------------------------------- C1 pump dials
def outline(corners):
    """Rounded polygon: corners = [(x, y, radius, steps)], counter-clockwise. Gives (point, outward direction) pairs, so a ring can be drawn in evenly."""
    out, n = [], len(corners)
    for i, (x, y, q, steps) in enumerate(corners):
        c, a, b = Vector((x, y)), Vector(corners[i - 1][:2]), Vector(corners[(i + 1) % n][:2]); u, v = (c - a).normalized(), (b - c).normalized(); n1, n2 = Vector((u.y, -u.x)), Vector((v.y, -v.x))
        half = n1.angle(n2) / 2; mid = c - (n1 + n2).normalized() * (q / math.cos(half))
        for k in range(steps + 1): d = (n1 * math.sin(2 * half * (1 - k / steps)) + n2 * math.sin(2 * half * k / steps)) / math.sin(2 * half); out.append((mid + d * q, d))
    return out


def dial_knob():
    """Cottam 1968: black pointer knob with a white line, on a pale block that lifts it off the desk."""
    p = mesh('DialKnob', 900)
    w, d, lo, hi = 1.1, .9, .19, .52
    lean = lambda y: lo + (y + d / 2) / d * (hi - lo)
    up = (0, -math.sin(math.radians(SLOPE)), math.cos(math.radians(SLOPE)))
    for x, y in SCREWS: stud(p, 'Bolt', .05, .032, (x, y, lean(y) - .002), up, 20, .013)
    def ring(i, f): return [(q[0], q[1], f(q[1])) for q in roundrect(w - 2 * i, d - 2 * i, max(.085 - i, .043), 5)]
    rs = [ring(0, lambda y: 0), ring(0, lambda y: lean(y) - .042), ring(.042, lean)]
    loft(p, 'Cream', rs); cap(p, 'Cream', rs[-1])
    p.part('_Knob', 'DialKnob1..3: turns about its own axis, one notch = one step of the needle')
    with moved(p, KNOB):
        p.lathe('Black', [(.365, .025), (.375, .035), (.375, .07), (.36, .09), (.24, .14)], seg=44)
        cap(p, 'Black', [(.24 * math.cos(TAU * k / 44), .24 * math.sin(TAU * k / 44), .14) for k in range(44)])
        grip = outline([(-.098, -.182, .045, 3), (.098, -.182, .045, 3), (.098, .08, .14, 2), (.047, .285, .038, 2), (-.047, .285, .038, 2), (-.098, .08, .14, 2)])
        # the tip is wider than twice the rounded edge (.035), or the top would cross itself there
        rings = [[(q.x - d.x * i, q.y - d.y * i, z) for q, d in grip] for i, z in ((-.052, .09), (-.018, .158), (0, .367), (.01, .392), (.035, .402))]
        loft(p, 'Black', rings); cap(p, 'Black', rings[-1])                            # the white line is in the paint: phenolic()
    ax = KNOB.to_3x3() @ Vector((0, 0, 1)); AT['DialKnob_Knob'] = dict(kind='turn', pivot=list(KNOB.translation), axis=list(ax), **{'from': 0, 'to': 360}, hub=.2, against=['DialKnob'])
    p.main(); return metres(p)


def dial_set():
    """Glover blade switches: ball on a collar, short straight arm, fork at the bottom. Cottam: slot in a screwed plate."""
    p = mesh('DialSet', 900)
    rim = lambda w, h, r, z: [(x, y, z) for x, y in roundrect(w, h, r, 1)]
    loft(p, 'Cream', [rim(.5, .84, .03, 0), rim(.5, .84, .03, .04), rim(.46, .8, .02, .06), rim(.14, .57, .01, .06)])
    slot = [rim(.15, .58, .012, 0), rim(.15, .58, .012, .07), rim(.108, .538, .008, .07), rim(.108, .538, .008, .006)]; loft(p, 'Black', slot); cap(p, 'Black', slot[-1])      # a real opening, down to the desk
    for x in (-.19, .19):
        for y in (-.35, .35): stud(p, 'Bolt', .036, .015, (x, y, .06), (0, 0, 1), 10)
    for x in (-.178, .178): p.box('Steel', (.075, .19, .022), (x, 0, .071), bevel=0, cull=((0, 0, -1),))      # the fork stands on two riveted feet
    for x in (-.115, .115):          # the fork
        fork = lambda q, k: [(q, y * k, .055 + (z - .055) * k) for y, z in ((-.13, .055), (.13, .055), (.1, .2), (.05, .27), (-.05, .27), (-.1, .2))]
        rs = [fork(x - .03, .93), fork(x - .018, 1), fork(x + .018, 1), fork(x + .03, .93)]; loft(p, 'Steel', rs); cap(p, 'Steel', rs[-1]); cap(p, 'Steel', rs[0], True)
        stud(p, 'Bolt', .05, .035, (x * 1.26, 0, .19), (x, 0, 0), 8, .012)
    p.part('_Arm', 'DialSetArm: swings 60 degrees towards the player')
    p.cyl('Steel', .075, .138, (0, 0, .19), axis='X', seg=12, bevel=0)
    blade = lambda x, r=.16: [(x, r * math.cos(a), .19 + r * math.sin(a)) for a in np.linspace(math.radians(-155), math.radians(-25), 7)] + [(x, 0, .2)]; rs = [blade(-.026, .148), blade(-.014), blade(.014), blade(.026, .148)]; loft(p, 'Steel', rs); cap(p, 'Steel', rs[-1]); cap(p, 'Steel', rs[0], True)      # its tongue runs in the slot
    p.lathe('Steel', [(.05, .24), (.05, .62), (.042, .7), (.075, .705), (.085, .72), (.075, .74), (.05, .745)], seg=10)
    p.lathe('Red', [(.05, .73)] + [(.147 * math.sin(a), .87 - .147 * math.cos(a)) for a in np.linspace(.36, math.pi, 8)[:-1]] + [(0, 1.017)], seg=16)
    AT['DialSet_Arm'] = dict(kind='turn', pivot=[0, 0, .19], axis=[1, 0, 0], **{'from': -30, 'to': 30}, hub=.09, against=['DialSet'])
    p.main(); return metres(p)


def dial_mark():
    """A painted tin segment. Its sides are radii of the dial, so a tick is either covered or free, never cut. The point looks at the middle."""
    p = mesh('DialMark', 60); wide = math.radians(7); cz = .705                    # cz = middle of the segment on the dial, r .62 to .79
    half = [(.623, .018), (.675, wide), (.772, wide), (.79, wide - .024), (.79, wide / 3)]      # point and corners a little blunt
    arc = [(r * math.sin(t), r * math.cos(t) - cz) for r, t in half + [(r, -t) for r, t in half[::-1]]]
    pts = [Vector(q) for q in arc]; way = [(pts[(i + 1) % 10] - pts[i]).normalized() for i in range(10)]; out = [Vector((t.y, -t.x)) for t in way]      # an even sloped edge, .009 wide all round
    inner = [pts[i] - (out[i - 1] + out[i]) * (.009 / (1 + out[i - 1].dot(out[i]))) for i in range(10)]
    rs = [[(q.x, y, q.y) for q in ring] for ring, y in ((pts, 0), (pts, -.021), (inner, -.03))]; loft(p, 'Green', rs); cap(p, 'Green', rs[-1])
    return metres(p)


# ---------------------------------------------------------------------------- C2 radio
def radio_knob():
    """Racal RA17L and Murphy B40: round, finger notches, skirt, metal screw in the middle.
    A hollow cap: the old knob baked into BW5_RadioSetBody (radius .28, .27 deep) stays inside it, unseen."""
    p = mesh('RadioKnob', 600, kind='wall')
    with moved(p, Matrix.Rotation(math.pi / 2, 4, 'X')):
        p.lathe('Black', [(.369, .029), (.375, .055), (.31, .09)], seg=36)
        n, wave = 80, lambda i: .0165 * math.cos(TAU * i / 10)         # eight soft finger notches, ten sides each
        rings = [[((q + wave(i)) * math.cos(TAU * i / n), (q + wave(i)) * math.sin(TAU * i / n), z) for i in range(n)] for z, q in ((.085, .335), (.305, .326), (.335, .298))]
        loft(p, 'Black', rings); cap(p, 'Black', rings[-1])
        stud(p, 'Bolt', .06, .014, (0, 0, .335), (0, 0, 1), 18)      # the white line is a painted groove
    AT['RadioKnob'] = dict(kind='turn', pivot=[0, 0, 0], axis=[0, 1, 0], **{'from': 0, 'to': 360}, hub=.4, against=[])
    return metres(p)


# ---------------------------------------------------------------------------- C3 wire box
W, H, D, ZC = 6.0, 5.6, 1.4, 5.0
ROWS = [1.65, .55, -.55, -1.65]; BX = 2.2; PLATE = -.2


def wire_body():
    """Crayford 1966: steel box, folded lip, terminal strip across the top, wires laced into one bundle along the walls."""
    p = mesh('WireBoxBody', 3430, 'machine', 'wall')
    shell(p, 'Green', W, H, ZC, .14, [(0, 0), (0, -D + .05), (.015, -D + .015), (.05, -D), (.18, -D), (.2, -D + .02), (.2, -D + .04), (.18, -D + .06), (.08, -D + .06), (.08, -.05)], 3)
    sheet = lambda w, h, y: [(sx * w / 2, y, ZC + sz * h / 2) for sx, sz in ((1, 1), (-1, 1), (-1, -1), (1, -1))]; rs = [sheet(W - .3, H - .3, PLATE + .06), sheet(W - .3, H - .3, PLATE + .025), sheet(W - .35, H - .35, PLATE)]; loft(p, 'Cream', rs); cap(p, 'Cream', rs[-1])      # sloped front edge, no back
    out = (0, -1, 0)
    for sx in (-1, 1):
        for sz in (-1, 1):
            stud(p, 'Bolt', .055, .045, (sx * 2.72, PLATE, ZC + sz * 2.52), out, 6)
            p.box('Green', (.34, .08, .5), (sx * 2.5, -.04, ZC + sz * (H / 2 + .14)), bevel=.02, seg=1); stud(p, 'Bolt', .07, .06, (sx * 2.5, -.08, ZC + sz * (H / 2 + .24)), out, 6)
    # terminal strip across the top, 14 ways
    zs, n, pitch = 7.36, 14, .24; w = n * pitch
    p.box('Black', (w + .1, .16, .3), (0, PLATE - .08, zs), bevel=.02, seg=1)      # a paper strip with the numbers is painted between the screws
    for i in range(n + 1): p.box('Black', (.025, .1, .3), (-w / 2 + i * pitch, PLATE - .2, zs), bevel=0, cull=((0, 1, 0),))
    for i in range(n):
        for dz in (-.075, .075): stud(p, 'Brass', .045, .027, (-w / 2 + (i + .5) * pitch, PLATE - .16, zs + dz), out, 6)
    # the laced bundle: along the top, down both walls, thinner after every block. The last wire is the end of the bundle
    y, xb, zt = PLATE - .14, 2.7, 7.6
    for sx in (-1, 1):
        tail = lambda q: [(sx * (xb - .02), y - .01, ZC + q + .24), (sx * (xb - .07), y - .035, ZC + q + .1), (sx * (xb - .14), y - .045, ZC + q + .02), (sx * 2.44, y - .045, ZC + q)]
        pts = [(0, y, zt), (sx * 1.35, y, zt - .015), (sx * (xb - .16), y, zt), (sx * (xb - .05), y, zt - .05), (sx * xb, y, zt - .16)]; rads = [.057, .058, .057, .057, .056]
        for i, q in enumerate(ROWS):
            top = .056 - .0075 * i; pts.append((sx * xb, y, ZC + q + .46)); rads.append(top); band(p, 'Tie', pts[-1], (0, 0, 1), [(r * top / .058, d) for r, d in TIE])
            if i < 3:
                p.sweep('Loom', [(sx * xb, y, ZC + q + .4)] + tail(q), .029, seg=6, caps=False)
                pts.append((sx * (xb + .022 * (1, -1, 1)[i]), y - .012, ZC + q - .1)); rads.append(top - .006)
        rope(p, 'Loom', pts + tail(ROWS[-1]), rads + [.029] * 4)
        for x in (.75, 1.8): band(p, 'Tie', (sx * x, y, zt - .008), (1, 0, 0), [(r * 1.03, d) for r, d in TIE])
    for i in range(n): p.sweep('Loom', [(-w / 2 + (i + .5) * pitch, y - .02, zt - .03), (-w / 2 + (i + .5) * pitch, y - .04, zs + .1)], .021, seg=4, caps=False)
    # conduits up to the ceiling, with a strap half way
    for x in (0, .9, 1.8):          # not further left: the emergency light hangs there
        p.cyl('Pipe', .12, 8.1, (x, -.7, 7.95 + 4.05), seg=12, bevel=0, caps=False); stud(p, 'Pipe', .15, .1, (x, -.7, ZC + H / 2), (0, 0, 1), 12, .02); stud(p, 'Pipe', .17, .14, (x, -.7, ZC + H / 2 + .1), (0, 0, 1), 6, .015)
        p.box('Pipe', (.5, .028, .16), (x, -.014, 10.4), bevel=0, cull=((0, 1, 0),)); p.box('Pipe', (.028, .55, .12), (x, -.3, 10.4), bevel=0, cull=((0, 1, 0), (0, -1, 0)));      # flat steel, the arm on edge
        band(p, 'Pipe', (x, -.7, 10.4), (0, 0, 1), [(.128, -.075), (.148, -.055), (.148, .055), (.128, .075)], 8)
    # one black cable: out of a flanged gland under the box, a loop, a clip, up into a round junction box on the wall
    pts = [(1.5, -.7, 2.2), (1.5, -.7, 1.75)] + [(2.45 - .95 * math.cos(a), -.7 + .25 * a / math.pi, 1.75 - .85 * math.sin(a)) for a in np.linspace(.35, math.pi, 7)] + [(3.4, -.3, 2.35), (3.4, -.2, 2.9), (3.4, -.18, 3.4)]
    p.sweep('Cable', pts, .058, seg=8, caps=False); stud(p, 'Pipe', .2, .05, (1.5, -.7, ZC - H / 2), (0, 0, -1), 12); stud(p, 'Pipe', .14, .15, (1.5, -.7, ZC - H / 2 - .05), (0, 0, -1), 6, .015)
    stud(p, 'Pipe', .32, .3, (3.4, 0, 3.66), out, 12, .025); stud(p, 'Pipe', .12, .13, (3.4, -.18, 3.36), (0, 0, -1), 6, .015); p.box('Pipe', (.25, .42, .028), (3.4, -.21, 2.35), bevel=0, cull=((0, 1, 0),))
    for dx in (-.19, .19): stud(p, 'Bolt', .04, .02, (3.4 + dx, -.3, 3.66), out, 6)
    return metres(p)


def wire_door():
    """Glover and Crayford: heavy plain door, two hinges on the left, catch in the middle of the free edge."""
    p = mesh('WireBoxDoor', 1040, 'machine', 'wall')
    w, h = 5.94, 5.54; x0 = -W / 2
    with moved(p, Matrix.Translation((x0, -D - .02, 0)) @ Matrix.Rotation(math.radians(-110), 4, 'Z')):
        def ring(d, y): return [(x + w / 2 + .03, y, z + ZC) for x, z in roundrect(w - 2 * d, h - 2 * d, max(.12 - d, .02), 3)]
        prof = [(.18, 0), (.05, 0), (.012, -.015), (0, -.05), (0, -.13), (.015, -.165), (.05, -.18)]                      # inside rim, round the edge, outside
        rs = [ring(d, y) for d, y in prof]; loft(p, 'Green', rs); cap(p, 'Green', rs[-1])
        inner = [ring(.18, 0), ring(.198, -.018), ring(.2, -.06)]; loft(p, 'Green', inner[::-1]); cap(p, 'Green', inner[-1], True)
        for z in (ZC - 1.3, ZC + 1.3): p.box('Green', (w - .8, .04, .22), (w / 2 + .03, -.04, z), bevel=.012, seg=1)
        for z in (ZC - 1.3, ZC + 1.3):
            for i in range(5): at = Vector((.9 + 1.05 * i, -.02, z)); ring8 = lambda r, y: [at + Vector((math.cos(TAU * k / 6) * r, y, -math.sin(TAU * k / 6) * r)) for k in range(6)]; rs = [ring8(.056, 0), ring8(.036, .024)]; loft(p, 'Green', rs); cap(p, 'Green', rs[-1])
        p.box('Steel', (.16, .1, .5), (w - .1, .03, ZC), bevel=.02, seg=1); stud(p, 'Steel', .11, .1, (w - .34, -.18, ZC), (0, -1, 0), 12, .02); p.box('Steel', (.1, .1, .42), (w - .34, -.31, ZC - .1), bevel=.03, seg=1)
    for z in (ZC - 1.9, ZC + 1.9):
        band(p, 'Steel', (x0 - .035, -D - .02, z), (0, 0, 1), [(.043, -.32), (.058, -.305), (.058, -.125), (.043, -.11), (.058, -.095), (.058, .095), (.043, .11), (.058, .125), (.058, .305), (.043, .32)], 8, True)
        p.box('Steel', (.05, .3, .42), (x0 - .02, -D + .16, z), bevel=0)
    return metres(p)


def terminals():
    """Niglon porcelain connector blocks, five to six times real size so a letter reads from 6 studs."""
    p = mesh('WireBoxTerminals', 1530, 'hand', 'wall')
    for sx in (-1, 1):
        for r in ROWS:
            x, z = sx * BX, ZC + r
            back = [f for f in p.box('Porcelain', (.6, .38, .5), (x, PLATE - .15, z), bevel=.04, seg=1) if all(v.co.y > PLATE - 1e-5 for v in f.verts)]; bmesh.ops.delete(p.bm(), geom=back, context='FACES')      # flush with the plate, nothing behind it
            for dz in (-.12, .12): stud(p, 'Brass', .058, .012, (x + sx * .1, PLATE - .34, z + dz), (0, -1, 0), 12)
            at, u = Vector((x - sx * .3, PLATE - .19, z)), Vector((-sx, 0, 0)); ring8 = lambda r, d: [at + u * d + Vector((0, math.cos(TAU * k / 12) * r, -sx * math.sin(TAU * k / 12) * r)) for k in range(12)]
            rs = [ring8(.07, 0), ring8(.066, .04), ring8(.043, .04), ring8(.038, .004)]; loft(p, 'Brass', rs); cap(p, 'Brass', rs[-1])      # the bottom of the hole stands just in front of the porcelain, or white would show in it
            p.box('BrassTag', (.5, .029, .36), (x, PLATE - .0145, z + .46), bevel=0, cull=((0, 1, 0),))
    return metres(p)


def props(): return [dial_knob(), dial_set(), dial_mark(), radio_knob(), wire_body(), wire_door(), terminals()]


# ---------------------------------------------------------------------------- gate 2: sizes, grey pictures
GREY = {'Cream': .62, 'White': .95, 'Black': .035, 'Steel': .4, 'Bolt': .45, 'Green': .2, 'Red': .3, 'Brass': .45, 'BrassTag': .5, 'Porcelain': .85, 'Loom': .55, 'Tie': .12, 'Pipe': .33, 'Cable': .04}


def grey(name, g, rgb=None):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name); m.use_nodes = True; bs = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    bs.inputs['Base Color'].default_value = (*(rgb or (g, g, g)), 1); bs.inputs['Roughness'].default_value = .55; return m


def rough(ps):
    objs, sizes, man = {}, {}, {}
    for p in ps:
        tot = 0; objs[p.name] = []
        for suf, b in p.parts.items():
            bmesh.ops.triangulate(b, faces=b.faces[:]); me = bpy.data.meshes.new(p.name + suf); b.to_mesh(me); tot += len(me.polygons)
            for s in p.slots[suf]: me.materials.append(grey('g_' + s, GREY[s]))
            o = bpy.data.objects.new(p.name + suf, me); SCN.collection.objects.link(o); objs[p.name].append(o); o.modifiers.new('Face area normals', 'WEIGHTED_NORMAL').keep_sharp = True
            c = np.array([v.co for v in me.vertices]) / STUD; lo, hi = c.min(0), c.max(0)
            sizes[p.name + suf] = dict(size_studs=[round(float(x), 3) for x in hi - lo], low=[round(float(x), 3) for x in lo], high=[round(float(x), 3) for x in hi], tris=len(me.polygons), **({'moves': AT[p.name + suf]} if p.name + suf in AT else {}))
        sizes[p.name]['limit'] = LIMIT[p.name]; sizes[p.name]['all_tris'] = tot
        print('SIZE %-18s %5d of %5d %-4s %s' % (p.name, tot, LIMIT[p.name], 'ok' if tot <= LIMIT[p.name] else 'OVER', sizes[p.name]['size_studs']))
    # clearance of the moving parts over their whole travel, in studs
    from mathutils.bvhtree import BVHTree
    for name, mv in AT.items():
        prop = name.split('_')[0]; me = next(o.data for o in objs[prop] if o.name == name)
        for other in mv['against']:
            fixed = next(o.data for o in objs[prop] if o.name == other); t = BVHTree.FromPolygons([v.co for v in fixed.vertices], [f.vertices for f in fixed.polygons]); best = (9, 0)
            piv, ax = Vector(mv['pivot']) * STUD, Vector(mv['axis']).normalized()
            for k in range(25):
                a = mv['from'] + (mv['to'] - mv['from']) * k / 24; R = Matrix.Rotation(math.radians(a), 3, ax); pts = [piv + R @ (v.co - piv) for v in me.vertices]
                hit = t.overlap(BVHTree.FromPolygons(pts, [f.vertices for f in me.polygons]))
                far = [t.find_nearest(q)[3] / STUD for q, v in zip(pts, me.vertices) if ((q - piv) - ax * (q - piv).dot(ax)).length / STUD > mv['hub']]
                g = min(far) if far else 9; best = min(best, (-1 if hit else g, a))
            sizes[name]['clearance'] = round(best[0], 3); print('MOVE %-18s least gap %.3f at %.0f degrees' % (name, *best))
    json.dump(sizes, open(os.path.join(OUT, 'sizes.json'), 'w'), indent=1)
    # the few lines of a manifest that art/hq/shape.py reads: moving parts in Roblox axes
    ro = lambda v: [round(-float(v[0]), 4), round(float(v[2]), 4), round(float(v[1]), 4)]
    json.dump(dict(kit=KIT, rough=True, meshes=[dict(name=n, moves=dict(m, pivot=ro(m['pivot']), axis=ro(m['axis']))) for n, m in AT.items() if m['against']]), open(os.path.join(OUT, 'manifest.json'), 'w'), indent=1)
    bpy.ops.object.select_all(action='DESELECT')
    for l in objs.values():
        for o in l: o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, KIT + '.fbx'), use_selection=True, global_scale=1 / STUD, object_types={'MESH'}, mesh_smooth_type='FACE', bake_anim=False)
    if not NORENDER: pictures(objs)


def pictures(objs):
    sc = SCN; sc.render.engine = 'CYCLES'; sc.cycles.samples = 20; sc.cycles.use_denoising = True; sc.render.resolution_x, sc.render.resolution_y = 720, 720
    sc.world = bpy.data.worlds.new('w'); sc.world.use_nodes = True; bg = next(n for n in sc.world.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.5, .5, .5, 1); bg.inputs[1].default_value = .5
    sets = {'dials': [], 'radio': [], 'wires': []}
    def add(g, o): sets[g].append(o); return o
    def slab(g, size, at, v=.2, rot=(0, 0, 0)):
        me = bpy.data.meshes.new('s'); b = bmesh.new(); bmesh.ops.create_cube(b, size=1); bmesh.ops.scale(b, vec=Vector(size) * STUD, verts=b.verts); b.to_mesh(me); b.free()
        me.materials.append(grey('s_%s' % v, v)); o = bpy.data.objects.new('s', me); o.location = Vector(at) * STUD; o.rotation_euler = rot; sc.collection.objects.link(o); return add(g, o)
    def disc(g, r, h, at, v): 
        bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=r * STUD, depth=h * STUD, location=Vector(at) * STUD, rotation=(math.pi / 2, 0, 0)); o = bpy.context.object; o.data.materials.append(grey('s_%s' % v, v)); return add(g, o)
    def word(g, s, h, at, v=0.0, rot=(math.pi / 2, 0, 0)):
        cu = bpy.data.curves.new(s, 'FONT'); cu.body = s; cu.size = h * 1.39 * STUD; cu.align_x = 'CENTER'; cu.align_y = 'CENTER'; cu.font = bpy.data.fonts.load(FONTB, check_existing=True)
        o = bpy.data.objects.new(s, cu); o.location = Vector(at) * STUD; o.rotation_euler = rot; cu.materials.append(grey('t_%s' % v, v)); sc.collection.objects.link(o); return add(g, o)
    def copy(g, o, at, turn=None):
        c = o.copy(); M = Matrix.Translation(Vector(at) * STUD)
        if turn: piv, ax, a = turn; P = Matrix.Translation(Vector(piv) * STUD); M = M @ P @ Matrix.Rotation(math.radians(a), 4, Vector(ax)) @ P.inverted()
        c.matrix_world = M; sc.collection.objects.link(c); return add(g, c)
    for l in objs.values():
        for o in l: o.hide_render = True
    # C1 on a stand-in of the desk (sizes read from the live desk). y 0 = gauge face
    slab('dials', (30, 30, .1), (0, 0, -3.1)); slab('dials', (12.5, 2.9, 3.05), (0, -1.0, -1.525), .13); slab('dials', (12.4, .8, 2.9), (0, .48, 1.4), .13); slab('dials', (2.2, .81, .19), (0, -1.51, .1), .5)
    for i, x in enumerate((3.6, 0, -3.6)):
        disc('dials', .9, .1, (x, .02, .95), .06); disc('dials', .84, .08, (x, -.02, .95), .75)
        a = (42, 10, 26)[i]; t = (58, 26, 90)[i]
        for k in range(11): g = math.radians(-120 + k * 24); slab('dials', (.025, .02, .12), (x + .7 * math.sin(g), -.07, .95 + .7 * math.cos(g)), .02, (0, g, 0))
        g = math.radians(-120 + a * 2.4); slab('dials', (.05, .03, .72), (x + .28 * math.sin(g), -.09, .95 + .28 * math.cos(g)), .02, (0, g, 0))
        g = math.radians(-120 + t * 2.4); o = copy('dials', objs['DialMark'][0], (x + .8 * math.sin(g), -.08, .95 + .8 * math.cos(g))); o.rotation_euler = (0, g, 0)
        mv = AT['DialKnob_Knob']
        for o in objs['DialKnob']: copy('dials', o, (x, -.58, 0), (mv['pivot'], mv['axis'], -(-120 + a * 2.4)) if 'Knob_' in o.name else None)
    mv = AT['DialSet_Arm']
    for o in objs['DialSet']: copy('dials', o, (5.5, -.88, 0), (mv['pivot'], mv['axis'], -22) if '_Arm' in o.name else None)
    # C2 on a stand-in of the set. x 0, z 0 = middle of its front
    slab('radio', (3.4, 1.4, 1.6), (0, .72, 0), .2); slab('radio', (9, 2.6, .2), (0, .5, -.9), .13); slab('radio', (30, 30, .1), (0, 0, -4.25))
    slab('radio', (2.16, .08, .66), (.3, 0, .35), .04); slab('radio', (2.0, .05, .5), (.3, -.04, .35), .025); slab('radio', (1.4, .05, .7), (.6, 0, -.35), .08)
    for i, s in enumerate(('88', '92', '96', '100', '104', '108')): word('radio', s, .13, (.3 - .82 + i * .328, -.07, .45), .8); slab('radio', (.02, .02, .09), (.3 - .82 + i * .328, -.07, .3), .8)
    slab('radio', (.03, .03, .24), (.3 - .82 + 3 * .328, -.085, .25), .021).data.materials[0] = grey('needle', 0, (.6, .03, .02))
    copy('radio', objs['RadioKnob'][0], (-1.2, 0, .10), ((0, 0, 0), (0, 1, 0), 40)); disc('radio', .18, .2, (-1.2, -.1, -.45), .04)
    # C3 with the four wires the script draws
    slab('wires', (30, 30, .1), (0, 0, -.05)); slab('wires', (30, .1, 17), (0, .05, 8.5)); slab('wires', (1.2, .6, 5.2), (6.6, -1.2, 2.6), .1)
    for n in ('WireBoxBody', 'WireBoxDoor', 'WireBoxTerminals'): copy('wires', objs[n][0], (0, 0, 0))
    order = 'CADB'; rgb = [(.3, .012, .01), (.016, .05, .19), (.67, .26, .02), (.75, .73, .62)]
    for i, r in enumerate(ROWS):
        word('wires', 'ABCD'[i], .26, (-BX, PLATE - .045, ZC + r + .46)); word('wires', order[i], .26, (BX, PLATE - .045, ZC + r + .46))
    for i in (0, 1, 3):
        a = Vector((-1.85, PLATE - .19, ZC + ROWS[i])); b = Vector((1.85, PLATE - .19, ZC + ROWS[order.index('ABCD'[i])])) if i != 3 else Vector((-.2, -.6, 3.0))
        s = .5 + .1 * i; c = [a, a + Vector((1.1, -.1 * i, -s)), b + Vector((-1.1, -.1 * i, -s)), b] if i != 3 else [a, a + Vector((.9, 0, .1)), b + Vector((-.6, 0, .4)), b]
        cu = bpy.data.curves.new('w', 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = .07 * STUD; sp = cu.splines.new('BEZIER'); sp.bezier_points.add(1)
        for q, co, hl, hr in ((sp.bezier_points[0], c[0], c[0], c[1]), (sp.bezier_points[1], c[3], c[2], c[3])): q.co, q.handle_left, q.handle_right = co * STUD, hl * STUD, hr * STUD
        cu.materials.append(grey('wire%d' % i, 0, rgb[i])); o = bpy.data.objects.new('w', cu); sc.collection.objects.link(o); add('wires', o)
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam
    sun = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sun.data.energy = 2.6; sun.data.angle = .1; sc.collection.objects.link(sun)
    # name, set, camera, looks at, angle, sun
    V = [('dials_player', 'dials', (.9, -6.4, 1.9), (.9, 0, .3), 88, -38), ('dials_knob', 'dials', (2.6, -3.0, 1.6), (3.62, -.35, .62), 46, -38), ('dials_set', 'dials', (4.4, -2.6, 1.3), (5.45, -.6, .5), 36, -38),
         ('radio_player', 'radio', (0, -4.2, .9), (0, 0, 0), 56, -38), ('radio_knob', 'radio', (-2.1, -1.9, .6), (-1.0, 0, .12), 40, -38), ('radio_side', 'radio', (1.9, -2.9, .7), (-.2, 0, 0), 50, 30),
         ('wires_player', 'wires', (.2, -8.4, 4.8), (.2, 0, 4.4), 62, -30), ('wires_near', 'wires', (.6, -4.0, 5.0), (-.9, 0, 5.5), 62, -30), ('wires_side', 'wires', (7.0, -9.5, 6.0), (.9, -.8, 4.4), 62, -30)]
    for n, g, c, t, ang, s in V:
        for k, l in sets.items():
            for o in l: o.hide_render = k != g
        c, t = Vector(c), Vector(t); cam.data.angle = math.radians(ang); cam.location = c * STUD; cam.rotation_euler = (t - c).to_track_quat('-Z', 'Y').to_euler(); sun.rotation_euler = (math.radians(48), 0, math.radians(s))
        sc.render.filepath = os.path.join(PREV, n + '.png'); bpy.ops.render.render(write_still=True)


# ---------------------------------------------------------------------------- gate 3: the painted pump knob
CREAM = (.552, .491, .352)       # (196,186,160), the works' own cream. The primer under it is its oxide red (118,38,30), dulled


def upright(p):
    """The knob's shaft becomes the model's own up axis and its middle the origin. Roblox turns a part about its own axes, so a
    knob baked at a slant would wobble. In Studio the whole set is tilted back by SLOPE and set down at the shaft."""
    m = Matrix.Translation(KNOB.translation * STUD) @ KNOB.to_3x3().to_4x4(); m.invert()
    for b in p.parts.values(): bmesh.ops.transform(b, matrix=m, verts=b.verts)
    return p


def studs(nb):
    """Object position in studs, plus the distance from the shaft."""
    x, y, z = (nb.mul(q, 1 / STUD) for q in nb.xyz()); return x, y, z, nb.math('SQRT', nb.add(nb.mul(x, x), nb.mul(y, y)))


def near(nb, v, c, w, soft):
    """1 where |v - c| < w."""
    return nb.smooth(nb.math('ABSOLUTE', nb.sub(v, c)), w + soft, w)


def spot(nb, x, y, at, rad, rough=0.0, seed=1.0, scale=60):
    dx, dy = nb.sub(x, at[0]), nb.sub(y, at[1]); q = nb.math('SQRT', nb.add(nb.mul(dx, dx), nb.mul(dy, dy)))
    if rough: q = nb.add(q, nb.mul(nb.sub(nb.noise(scale, 5, .65, seed=seed), .5), rough))
    return nb.smooth(q, rad, rad * .8)


LINE_FROM = -9                       # knobs 2 and 3: the white line ends where the grip does
NICK = NICK_A = (-.305, -.235)       # where the skirt was knocked. The other two knobs put theirs elsewhere (f4_hands_paint.py)


def phenolic(nb, seed=0.0):
    """Black moulded knob. White filled line, fingers have polished the grip, dust sits where the grip meets the skirt."""
    x, y, z, rad = studs(nb); up = nb.nrm()[2]; n = nb.noise(45, 5, .6, seed=seed + 4.7); big = nb.noise(9, 4, .6, seed=seed + 1.3)
    col = nb.mixc(n, (.011, .0105, .0102), (.024, .022, .02)); rr = nb.add(.4, nb.mul(n, .16)); h = nb.mul(n, .012)
    grip = nb.smooth(z, .15, .2)
    hold = nb.mul(grip, nb.smooth(big, .38, .62)); rr = nb.mixf(hold, rr, .17); col = nb.mixc(nb.mul(hold, .6), col, (.036, .032, .028))                                   # finger grease on the sides
    film = nb.mul(nb.mul(grip, nb.smooth(z, .33, .16)), nb.smooth(nb.noise(18, 6, .65, seed=seed + 9.1), .35, .7)); col = nb.mixc(nb.mul(film, .55), col, (.075, .062, .045)); rr = nb.mixf(film, rr, .75)      # what the fingers push down
    rub = nb.mul(nb.mul(nb.edge(.011, .008, .16), nb.smooth(z, .14, .38)), nb.smooth(nb.noise(13, 5, .6, seed=seed + 8.1), .3, .55))
    col = nb.mixc(nb.mul(rub, .8), col, (.082, .072, .062)); rr = nb.mixf(rub, rr, .46)                          # the top edge is rubbed dull and grey
    arcs = nb.n('ShaderNodeCombineXYZ', 0, X=nb.mul(rad, 1.0), Y=0.0, Z=0.0); ring = nb.noise(150, 2, .5, vec=arcs, seed=seed + 2.9); part = nb.smooth(nb.noise(5, 3, .5, seed=seed + 5.3), .48, .66)
    scr = nb.mul(nb.mul(nb.smooth(ring, .56, .66), part), nb.mul(nb.smooth(up, .7, .9), nb.smooth(z, .16, .13))); col = nb.mixc(nb.mul(scr, .3), col, (.06, .054, .047)); rr = nb.add(rr, nb.mul(scr, .08))      # faint rubs that follow the turn
    line = nb.mul(near(nb, x, 0, .0165, .004), nb.mul(nb.smooth(y, -.06, -.05), nb.smooth(up, -.4, -.2)))
    if LINE_FROM > -1: line = nb.mul(line, nb.smooth(z, LINE_FROM, LINE_FROM + .02))
    gone = nb.mul(nb.smooth(nb.noise(34, 6, .68, seed=seed + 6.2), .5, .68), nb.smooth(y, .04, .22))              # the filling has come out where the thumb pushes
    white = nb.mixc(nb.smooth(nb.noise(24, 5, .65, seed=seed + 3.3), .4, .75), (.6, .56, .44), (.27, .22, .14))
    keep = nb.mul(line, nb.sub(1.0, nb.mul(gone, .6))); col = nb.mixc(keep, col, white); rr = nb.mixf(keep, rr, .62); h = nb.add(h, nb.mul(line, nb.mixf(gone, -.05, -.1)))
    chip = spot(nb, x, y, NICK, .045, .05, seed + 5.5)
    col = nb.mixc(chip, col, (.02, .0185, .017)); rr = nb.mixf(chip, rr, .85); h = nb.add(h, nb.mul(chip, -.4))  # knocked with a spanner: moulded black all through
    gx = nb.math('MAXIMUM', nb.sub(nb.math('ABSOLUTE', x), nb.sub(.116, nb.mul(nb.math('MAXIMUM', nb.sub(y, .08), 0), .33))), 0); gy = nb.math('MAXIMUM', nb.sub(nb.math('ABSOLUTE', nb.sub(y, .052)), .25), 0)
    off = nb.math('SQRT', nb.add(nb.mul(gx, gx), nb.mul(gy, gy)))                                                 # distance from the grip, measured: baked shade would come out as speckle
    dust = nb.mul(nb.mul(nb.smooth(nb.add(off, nb.mul(nb.sub(nb.noise(14, 5, .6, seed=seed + 7.7), .5), .13)), .06, -.012), nb.smooth(z, .2, .16)), nb.smooth(up, .35, .8))
    col = nb.mixc(nb.mul(dust, .75), col, (.15, .128, .096)); rr = nb.mixf(dust, rr, .92)
    return col, rr, 0.0, h


# ---- chips and scratches drawn as small masks (numpy only), then laid over the edge like a decal and baked with the rest.
# Noise in the shader could not do it: a chip needs flakes with corners, a step of an even width and shelves that come and go.
PX = 1000          # mask pixels per stud, the bake has about 800


def grain(shape, size, rng, soft=1.6):
    """Cloudy noise from 0 to 1. size = the largest lumps, in studs."""
    fy, fx = np.meshgrid(np.fft.fftfreq(shape[0]), np.fft.fftfreq(shape[1]), indexing='ij'); f = np.hypot(fx, fy) * PX; f[0, 0] = 1
    amp = 1 / np.maximum(f, 1 / size) ** soft; amp[0, 0] = 0; g = np.fft.ifft2(np.fft.fft2(rng.standard_normal(shape)) * amp).real
    return np.clip(.5 + g / (5 * g.std()), 0, 1)


def blur(a, px):
    fy, fx = np.meshgrid(np.fft.fftfreq(a.shape[0]), np.fft.fftfreq(a.shape[1]), indexing='ij')
    return np.fft.ifft2(np.fft.fft2(a) * np.exp(-2 * (math.pi * px) ** 2 * (fx * fx + fy * fy))).real


def step(a, lo, hi): t = np.clip((a - lo) / (hi - lo), 0, 1); return t * t * (3 - 2 * t)


def flakes(u, v, size, rng):
    """Cells with straight, cornered sides, the way old enamel breaks. Gives the middle of each point's cell, a random number for it and the distance to the crack."""
    gu, gv = u / size, v / size; iu, iv = np.floor(gu).astype(int), np.floor(gv).astype(int); iu0, iv0 = iu.min() - 2, iv.min() - 2
    j = rng.random((iu.max() - iu0 + 3, iv.max() - iv0 + 3, 3)); d1 = np.full(u.shape, 9.); d2 = d1.copy(); cu, cv, cr = np.zeros(u.shape), np.zeros(u.shape), np.zeros(u.shape)
    for a in (-1, 0, 1):
        for b in (-1, 0, 1):
            q = j[iu + a - iu0, iv + b - iv0]; pu, pv = iu + a + q[..., 0], iv + b + q[..., 1]; d = np.hypot(pu - gu, pv - gv); m = d < d1
            d2 = np.where(m, d1, np.minimum(d2, d)); d1 = np.where(m, d, d1); cu, cv, cr = np.where(m, pu, cu), np.where(m, pv, cv), np.where(m, q[..., 2], cr)
    return cu * size, cv * size, cr, (d2 - d1) * size


def chip_masks(box, blobs, seed):
    """One damaged place, seen flat: u along the edge, v up over it. blobs = [(u, v, half width, half height, turn)] say roughly where the paint is gone."""
    u0, u1, v0, v1 = box; rng = np.random.default_rng(seed); v, u = np.meshgrid(np.arange(v0, v1, 1 / PX), np.arange(u0, u1, 1 / PX), indexing='ij'); sh = u.shape
    def far(a, b):
        out = np.full(a.shape, 9.)
        for x, y, w, h, t in blobs:
            c, s = math.cos(t), math.sin(t); p, q = (a - x) * c + (b - y) * s, (b - y) * c - (a - x) * s; out = np.minimum(out, np.hypot(p / w, q / h))
        return out
    lump, fine = grain(sh, .09, rng), grain(sh, .012, rng); uu, vv = u + (grain(sh, .04, rng, 2.6) - .5) * .03, v + (grain(sh, .04, rng, 2.6) - .5) * .03
    big, small = flakes(uu, vv, .042, rng), flakes(uu, vv, .017, rng); rough = (lump - .5) * 1.1
    gone = (far(big[0], big[1]) + rough + (big[2] - .5) * .3 < .86) | (far(small[0], small[1]) + rough + (small[2] - .5) * .45 < .93); gone = (gone & (blur(gone * 1., 9) > .33)) | (blur(gone * 1., 6) > .62)      # no crumbs, no pinholes
    keep = gone & (blur(gone * 1., 16) > .9)
    for _ in range(120): keep = gone & (blur(keep * 1., 1.5) > .12)                                                  # only what hangs together: loose round dots look drawn
    gone = keep
    soft = blur(gone * 1., 3.4); enamel = step(soft + (fine - .5) * .25, .2, .8)                                 # the step: the paint is as thick as four old coats
    shelf = grain(sh, .06, rng); deep = far(small[0], small[1]) + rough * .7 + (small[2] - .5) * .5 + (fine - .5) * .5 < .42 + 1.1 * step(shelf, .36, .62)      # the primer stays as a wide shelf in one place and not at all in the next
    steel = step(blur((deep & (soft > .86)) * 1., 2.2) + (fine - .5) * .5, .3, .7) * step(soft, .7, .9)
    lip = step(soft, .06, .3) * step(soft, .72, .42) * (.55 + .45 * step(lump, .35, .6)); foot = step(soft, .5, .8) * step(soft, .995, .88) * step(fine + (shelf - .5) * .8, .25, .6)
    near_it = far(u, v) + rough; crack = step(big[3], .0042, .0016) * step(near_it, 1.55, 1.05) * (1 - step(soft, .02, .2)) * step(grain(sh, .05, rng), .5, .62)
    drop = np.zeros(sh); run = grain((sh[0] // 8 + 1, sh[1]), .02, rng); run = np.repeat(run, 8, 0)[:sh[0]]; run = blur(run, 4)
    for k in range(1, 9): drop = np.maximum(drop, np.roll(blur(gone * 1., 5), -k * 9, 0) * (1 - k / 9) * step(run, .4, .66))      # rust water has crept out from under the edge, downhill
    stain = np.clip(blur(np.maximum(drop, .55 * blur(gone * 1., 13)), 3), 0, 1) * (1 - enamel)
    lift = step(near_it, 1.4, 1.0) * (1 - enamel) * step(big[2], .35, .4)
    for m in (enamel, steel, lip, foot, stain, crack, lift): m *= step(np.minimum(np.minimum(u - u0, u1 - u), np.minimum(v - v0, v1 - v)), 0, .015)
    return np.dstack([enamel, steel, lip]), np.dstack([foot, stain, crack]), lift


def scratch_masks(box, strokes, seed):
    """Strokes of a slipping screwdriver: [(start, bend, end, width, how hard)]. The hand shakes, the blade skips."""
    u0, u1, v0, v1 = box; rng = np.random.default_rng(seed); v, u = np.meshgrid(np.arange(v0, v1, 1 / PX), np.arange(u0, u1, 1 / PX), indexing='ij'); core, burr = np.zeros(u.shape), np.zeros(u.shape); fine = grain(u.shape, .008, rng)
    for a, b, c, w, hard in strokes:
        t = np.linspace(0, 1, 90)[:, None]; p = (1 - t) ** 2 * np.array(a) + 2 * t * (1 - t) * np.array(b) + t * t * np.array(c); shake = np.cumsum(rng.standard_normal((90, 2)), 0) * .00016; p = p + shake - t * shake[-1]
        q = np.interp(np.arange(90), np.arange(0, 100, 10), rng.random(10)); push = hard * step(q, .1, .3) * (.55 + .45 * q) * (1 - t[:, 0] ** 3) * step(t[:, 0], 0, .06)
        for (x, y), f in zip(p, push):
            if f > .03: d = np.hypot(u - x, v - y); core = np.maximum(core, f * step(d, w * (.45 + .6 * f), w * .3)); d = np.hypot(u - x - .0015, v - y - .003); burr = np.maximum(burr, f * step(d, w * (.7 + f), w * .3))
    core = core * step(fine, .05, .3); return np.dstack([core, burr * (1 - core), core * step(fine, .45, .7)])


CHIPS = {      # where the paint is off and why. The tile's u, v are made from the position in block_paint()
    'front': ((-.24, .44, -.72, -.33), [(.05, -.462, .125, .040, .06), (.215, -.492, .105, .078, -.12)]),        # the heel of the hand, on the front lip
    'corner': ((-.13, .24, -.92, -.56), [(.055, -.722, .07, .072, .3)]),                                        # the corner by the aisle, bumped
    'left': ((-.27, .03, -.68, -.44), [(-.125, -.553, .078, .043, -.1)])}                                        # a tool put down against the left edge
SLIP = ((.17, .40, -.43, -.23), [((.358, -.316), (.300, -.283), (.246, -.297), .0044, 1.0), ((.346, -.345), (.318, -.349), (.286, -.371), .0034, .75)])      # the screwdriver jumped out of the slot, twice


def lay(nb, masks, box, u, v):
    """Put a tile of masks on the surface at u, v. Outside the tile everything is 0."""
    h, w = masks.shape[:2]; im = bpy.data.images.new('mask', w, h, alpha=False, float_buffer=True); im.colorspace_settings.name = 'Non-Color'
    im.pixels.foreach_set(np.dstack([masks, np.ones((h, w))]).astype(np.float32).ravel()); im.update(); im.pack()
    at = nb.n('ShaderNodeCombineXYZ', 0, X=nb.mul(nb.sub(u, box[0]), 1 / (box[1] - box[0])), Y=nb.mul(nb.sub(v, box[2]), 1 / (box[3] - box[2])), Z=0.0)
    return nb.xyz(nb.n('ShaderNodeTexImage', 'Color', _image=im, _extension='CLIP', _interpolation='Linear', Vector=at))


def block_paint(nb, seed=0.0):
    """Cream enamel over red primer. Six engraved ticks, one for every notch of the knob."""
    x, y, z, rad = studs(nb); up = nb.smooth(nb.nrm()[2], .85, .95)
    fine = nb.noise(70, 5, .65, seed=seed + 1.7); n = nb.noise(7, 6, .6, seed=seed + .4)
    col = nb.mixc(n, [c * .74 for c in CREAM], CREAM); col = nb.mixc(nb.smooth(fine, .45, .8, 0, .3), col, [c * .6 for c in CREAM])
    rr = nb.add(.36, nb.mul(fine, .16)); met = 0.0; h = nb.mul(nb.noise(120, 3, .5, seed=seed + 2.2), .02)
    # chips: enamel gone, then primer, then steel. Each tile runs over its edge: v falls on the top towards the edge and goes on falling down the side
    warp = (nb.noise(22, 3, .5, seed=seed + 7.7), nb.noise(75, 5, .62, seed=seed + 3.4)); patch = nb.noise(40, 4, .6, seed=seed + 11.3); q = math.sqrt(.5)
    flat = {'front': (x, nb.add(y, z)), 'corner': (nb.mul(nb.add(x, y), q), nb.add(nb.mul(nb.sub(y, x), q), z)), 'left': (y, nb.add(x, z))}; got = [0.0] * 7
    for i, (k, (box, blobs)) in enumerate(CHIPS.items()):
        a, b, lift = chip_masks(box, blobs, 50 + i + int(seed * 100)); tiles = [*lay(nb, a, box, *flat[k]), *lay(nb, b, box, *flat[k]), lay(nb, np.dstack([lift] * 3), box, *flat[k])[0]]
        got = [nb.math('MAXIMUM', g, m) for g, m in zip(got, tiles)]
    enamel, steel, lip, grime, stain, crack, lift = got; prim = nb.smooth(enamel, .45, .75)
    col = nb.mixc(nb.mul(stain, .5), col, (.22, .11, .05)); col = nb.mixc(nb.mul(crack, .7), col, (.05, .03, .02)); col = nb.mixc(nb.mul(lip, .75), col, [min(1, c * 1.18) for c in CREAM])      # the broken edge is clean and pale
    col = nb.mixc(prim, col, nb.mixc(patch, (.075, .02, .014), (.14, .04, .027))); rr = nb.mixf(prim, rr, .78)
    old = nb.smooth(nb.noise(55, 6, .66, seed=seed + 12.4), .42, .6); top = nb.nrm()[2]; crest = nb.mul(nb.mul(nb.smooth(top, .4, .62), nb.smooth(top, .985, .93)), nb.smooth(nb.noise(48, 5, .6, seed=seed + 6.1), .46, .6))
    steelc = nb.mixc(nb.mul(crest, .55), nb.mixc(old, (.05, .028, .018), (.15, .075, .038)), (.24, .215, .185))       # brown all over, rubbed back to dull steel on the very edge
    col = nb.mixc(steel, col, steelc); rr = nb.mixf(steel, rr, nb.mixf(crest, .9, .48)); met = nb.mul(nb.mul(steel, crest), .45)
    col = nb.mixc(nb.mul(grime, .75), col, (.02, .013, .01)); rr = nb.mixf(grime, rr, .92)                             # dirt in the corner under the step
    h = nb.add(h, nb.add(nb.add(nb.mul(enamel, -1.05), nb.mul(steel, -.45)), nb.add(nb.mul(lift, .09), nb.mul(crack, -.3))))       # millimetres
    # ticks: engraved and filled with black
    ticks = None
    for k in range(6):
        a = k * TAU / 6; along = nb.add(nb.mul(x, math.sin(a)), nb.mul(y, math.cos(a))); across = nb.add(nb.mul(x, math.cos(a)), nb.mul(y, -math.sin(a)))
        t = nb.mul(near(nb, across, 0, .0085, .003), nb.mul(nb.smooth(along, .383, .387), nb.smooth(along, .437 if k % 3 == 0 else .472, .433 if k % 3 == 0 else .468)))
        ticks = t if ticks is None else nb.math('MAXIMUM', ticks, t)
    ticks = nb.mul(nb.mul(ticks, up), nb.sub(1.0, prim)); col = nb.mixc(nb.mul(ticks, .93), col, (.012, .011, .01)); rr = nb.mixf(ticks, rr, .7); met = nb.mul(met, nb.sub(1.0, ticks)); h = nb.add(h, nb.mul(ticks, -.2))
    # a greasy ring where the cloth never gets under the skirt, broken up
    rim = nb.mul(up, nb.smooth(nb.add(rad, nb.mul(nb.sub(nb.noise(22, 6, .7, seed=seed + 3.9), .5), .09)), .425, .37))
    col = nb.mixc(nb.mul(rim, .72), col, (.075, .058, .036)); rr = nb.mixf(rim, rr, .55)
    # the old steel screw weeps rust, downhill and over the edge, in two thin runs of different length
    sx, sy = -SX, SY; wob = nb.mul(nb.sub(nb.noise(16, 5, .6, stretch=(.6, .45, .45), seed=seed + 5.1), .5), .1); fray = nb.mul(nb.sub(warp[1], .5), .045); below = nb.smooth(y, sy, sy - .02); runs = 0.0
    down = nb.sub(sy, nb.add(y, nb.mul(z, .8)))                                                                 # how far the water has run
    for off, wide, end, amt in ((.012, .026, .62, .8), (-.026, .011, .3, .5)):
        fade = nb.smooth(nb.add(down, nb.mul(nb.sub(nb.noise(24, 5, .6, seed=seed + 3.3), .5), .3)), end, .02); thin = nb.mul(wide, nb.mixf(fade, .35, 1.0))
        runs = nb.math('MAXIMUM', runs, nb.mul(nb.mul(nb.smooth(nb.add(nb.math('ABSOLUTE', nb.sub(nb.add(x, wob), sx + off)), fray), nb.mul(thin, 1.5), nb.mul(thin, .1)), below), nb.mul(fade, amt)))
    halo = spot(nb, x, y, (sx, sy), .074, .06, seed + 9.4, 90); rust = nb.mul(nb.math('MAXIMUM', halo, runs), nb.mixf(nb.smooth(warp[1], .35, .65), .55, 1.0))
    col = nb.mixc(rust, col, nb.mixc(nb.noise(34, 5, .65, seed=seed + 1.9), (.16, .055, .02), (.31, .14, .052))); rr = nb.mixf(rust, rr, .86); met = nb.mul(met, nb.sub(1.0, rust))
    # the screwdriver slipped when the other one was replaced: old scratches, so dirt sits in them
    core, burr, deep = lay(nb, scratch_masks(*SLIP, 57 + int(seed * 100)), SLIP[0], x, y); core, burr, deep = (nb.mul(m, up) for m in (core, burr, deep))
    col = nb.mixc(nb.mul(burr, .8), col, [min(1, c * 1.15) for c in CREAM]); col = nb.mixc(nb.mul(core, .85), col, nb.mixc(deep, (.15, .118, .078), (.05, .038, .028))); rr = nb.mixf(core, rr, .8); h = nb.add(h, nb.add(nb.mul(core, -.5), nb.mul(burr, .12)))
    # brown film where hands have been, and dirt along the foot
    film = nb.mul(nb.smooth(nb.noise(10, 6, .65, seed=seed + 8.8), .42, .72), nb.smooth(y, .1, -.35)); col = nb.mixc(nb.mul(film, .42), col, (.16, .115, .062)); rr = nb.add(rr, nb.mul(film, -.06))
    over = nb.add(nb.add(nb.mul(z, math.cos(math.radians(SLOPE))), nb.mul(y, math.sin(math.radians(SLOPE)))), KNOB.translation.z)      # height above the desk
    foot = nb.mul(nb.smooth(nb.add(over, nb.mul(nb.sub(nb.noise(16, 9, .74, seed=seed + 6.6), .5), .2)), .11, -.05), nb.sub(1.0, up))
    peel = nb.noise(210, 2, .5, seed=seed + 13.2); h = nb.add(h, nb.mul(peel, .05)); rr = nb.add(rr, nb.mul(nb.sub(peel, .5), .12))      # sprayed enamel: orange peel
    drip = nb.mul(nb.smooth(nb.noise(11, 7, .7, stretch=(1, 1, .16), seed=seed + 14.8), .52, .72), nb.sub(1.0, up)); col = nb.mixc(nb.mul(drip, .34), col, (.2, .15, .09)); rr = nb.add(rr, nb.mul(drip, .1))      # wiped down with a wet rag
    col = nb.mixc(nb.mul(foot, .8), col, (.06, .05, .036)); rr = nb.mixf(foot, rr, .88)
    return col, rr, met, h


def two_screws(nb, seed=0.0):
    """Left: the old steel screw. Right: a brass one somebody put in later. Slots point different ways."""
    x, y, z, rad = studs(nb); left = nb.smooth(x, .01, -.01); n = nb.noise(60, 5, .65, seed=seed + 2.1)
    col = nb.mixc(left, nb.mixc(n, (.30, .21, .085), (.19, .125, .05)), nb.mixc(nb.smooth(n, .38, .56), (.20, .19, .18), (.17, .062, .022)))
    rr = nb.mixf(left, nb.add(.24, nb.mul(n, .2)), nb.add(.55, nb.mul(n, .3))); met = nb.mixf(left, .95, .45); slot = None
    for sx, a in ((-SX, .5), (SX, -1.1)):
        dx, dy = nb.sub(x, sx), nb.sub(y, SY); t = nb.mul(near(nb, nb.add(nb.mul(dx, -math.sin(a)), nb.mul(dy, math.cos(a))), 0, .0075, .0025), near(nb, x, sx, .07, .01))
        slot = t if slot is None else nb.math('MAXIMUM', slot, t)
    slot = nb.mul(slot, nb.smooth(nb.nrm()[2], .25, .45))      # through the rounded edge too
    return nb.mixc(slot, col, nb.mixc(left, (.02, .016, .011), (.034, .016, .009))), nb.mixf(slot, rr, .9), nb.mul(met, nb.sub(1.0, slot)), nb.add(nb.mul(n, .02), nb.mul(slot, -.5))


def look(objs, views, res=900):
    """The baked model on a stand-in of the desk and gauge, dim, with one warm lamp and a torch. Perspective like the game (70 degrees)."""
    sc = SCN; sc.render.engine = 'CYCLES'; sc.cycles.samples = 24; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 4; sc.render.resolution_x = sc.render.resolution_y = res; sc.view_settings.view_transform = 'AgX'
    w = sc.world = bpy.data.worlds.new('w'); w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.05, .06, .07, 1); bg.inputs[1].default_value = .5
    def plain(name, rgb, rough, metal=0.0):
        nb = NB(name); n = nb.noise(6, 7, .65); f = nb.noise(70, 4, .6, seed=3); c = nb.mixc(n, [q * .7 for q in rgb], rgb)
        sh = nb.n('ShaderNodeBsdfPrincipled', Base__Color=nb.mixc(nb.smooth(f, .5, .8, 0, .3), c, [q * .5 for q in rgb]), Roughness=nb.add(rough, nb.mul(f, .2)), Metallic=metal); nb.n('ShaderNodeOutputMaterial', None, Surface=sh); return nb.mat
    desk, face, dark = plain('desk', (.07, .085, .078), .42), plain('face', (.62, .59, .48), .5), plain('dark', (.02, .02, .02), .4)
    def slab(size, at, m, rot=(0, 0, 0), bevel=0.0):
        me = bpy.data.meshes.new('s'); b = bmesh.new(); bmesh.ops.create_cube(b, size=1); bmesh.ops.scale(b, vec=Vector(size) * STUD, verts=b.verts)
        if bevel: bmesh.ops.bevel(b, geom=b.edges[:], offset=bevel * STUD, segments=2, affect='EDGES')
        b.to_mesh(me); b.free(); me.materials.append(m); o = bpy.data.objects.new('s', me); o.location = Vector(at) * STUD; o.rotation_euler = rot; sc.collection.objects.link(o); return o
    def disc(q, t, at, m):
        bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=q * STUD, depth=t * STUD, location=Vector(at) * STUD, rotation=(math.pi / 2, 0, 0)); o = bpy.context.object; o.data.materials.append(m); return o
    slab((14, 3.4, .3), (0, -.9, -.15), desk, bevel=.04); slab((14, .5, 3.2), (0, .33, 1.4), desk); slab((14, .1, 4), (0, -2.4, -2.3), desk); slab((40, 40, .1), (0, 0, -4.3), plain('floor', (.09, .095, .09), .7)); slab((40, .2, 20), (0, 3, 4), plain('wall', (.15, .165, .15), .8))
    disc(.92, .12, (0, .03, .98), dark); disc(.84, .1, (0, -.02, .98), face)
    for k in range(11):
        g = math.radians(-120 + k * 24); slab((.03, .02, .14), (.7 * math.sin(g), -.075, .98 + .7 * math.cos(g)), dark, (0, g, 0))
    g = math.radians(-120 + 58 * 2.4); slab((.045, .02, .66), (.33 * math.sin(g), -.1, .98 + .33 * math.cos(g)), dark, (0, g, 0)); disc(.07, .1, (0, -.1, .98), dark)
    base = Matrix.Translation(Vector((0, -.58, 0)) * STUD) @ Matrix.Translation(KNOB.translation * STUD) @ KNOB.to_3x3().to_4x4()
    knobs = []
    for o in objs:
        o.matrix_world = base; o.hide_render = False
        if o.name.endswith('_Knob'): knobs.append(o)
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_start = .01
    def lamp(name, kind, at, to, rgb, size=.3):
        d = bpy.data.lights.new(name, kind); d.color = rgb; o = bpy.data.objects.new(name, d); o.location = Vector(at) * STUD; o.rotation_euler = (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y').to_euler(); sc.collection.objects.link(o)
        if kind == 'AREA': d.size = size
        return o
    warm = lamp('warm', 'AREA', (-3.2, -2.6, 5.6), (0, -.6, .3), (1, .78, .52), .5); cool = lamp('cool', 'AREA', (5, -5, 5), (0, -.6, .3), (.6, .78, 1), 1.2); torch = lamp('torch', 'SPOT', (0, 0, 0), (0, 0, 0), (.95, .97, 1)); torch.data.spot_size = math.radians(48); torch.data.spot_blend = .7; torch.data.shadow_soft_size = .02
    mid = Vector((0, -.6, .4))
    for name, at, to, lens, notch, light in views:
        at, to = Vector(at), Vector(to); cam.data.angle = math.radians(lens); cam.location = at * STUD; cam.rotation_euler = (to - at).to_track_quat('-Z', 'Y').to_euler()
        for o in knobs: o.matrix_world = base @ Matrix.Rotation(math.radians(-60 * notch), 4, 'Z')
        on = light == 'torch'; warm.data.energy = 1.2 if on else 17; cool.data.energy = .8 if on else 5; bg.inputs[1].default_value = .12 if on else .5
        hand = at + Vector((.5, 0, -.35)); torch.location = hand * STUD; torch.rotation_euler = (to - hand).to_track_quat('-Z', 'Y').to_euler(); torch.data.energy = (3.2 * ((mid - at).length ** 2) * STUD ** 2 * 6) if on else 0
        sc.render.filepath = os.path.join(PREV, name + '.png'); bpy.ops.render.render(write_still=True); log('look', name)


VIEWS = [('knob_1stud', (.55, -1.5, 1.2), (0, -.6, .38), 60, 1, 'lamp'), ('knob_3studs', (.9, -3.0, 2.0), (0, -.45, .5), 45, 1, 'lamp'), ('knob_8studs', (1.6, -7.6, 3.2), (0, -.4, .5), 45, 1, 'lamp'),
         ('knob_stand', (0, -2.7, 2.7), (0, -.4, .45), 70, 0, 'lamp'), ('knob_torch', (.3, -2.3, 1.9), (0, -.55, .42), 50, 2, 'torch'), ('knob_side', (-1.45, -1.55, .75), (0, -.6, .34), 50, 5, 'lamp')]


def painted():
    kit, p = 'F4DialKnob', upright(dial_knob()); p.texture_set = kit
    run_kit(kit, [p], {'Black': (phenolic, {}), 'Cream': (block_paint, {}), 'Bolt': (two_screws, {})}, resolutions={kit: (2048, 1024)})
    path = os.path.join(OUT, 'manifest.json'); man = json.load(open(path))
    for m in man['meshes']:
        if m['name'] == 'DialKnob_Knob': m['moves'] = dict(kind='turn', pivot=[0, 0, 0], axis=[0, 1, 0], **{'from': 0, 'to': 360}, hub=.2, against=['DialKnob'])
    man['tilt_back_degrees'] = SLOPE; man['shaft_above_desk_studs'] = round(KNOB.translation.z, 4); json.dump(man, open(path, 'w'), indent=2)
    if '--look' in ARGS: look([o for o in SCN.objects if o.name in ('DialKnob', 'DialKnob_Knob')], VIEWS, 512 if QUICK else 860)


def main():
    if '--rough' in ARGS: rough(props())
    else: painted()


if not os.environ.get('BW_NOMAIN'):
    main()
