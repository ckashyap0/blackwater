"""BlackWater | Floor 2 Room 1, HQ batch 3: landing and corridor fittings.

Filing cabinet, bench, intercom post, extinguisher and bracket, notice board, plaque, three framed
photographs and the ceiling fluorescent fitting. Geometry in metres, front -Y, up Z. Outer sizes,
origins and mounts follow the R50 builders (vault Art Pipeline/scripts/bw2_arrival.py and
bw2_arrival_b.py) so each prop drops into the old spot. All printed text is Arial; handwriting
uses a system script face (Segoe Print or Ink Free), as batch 1 did.
"""

HANDF = next((f for f in (r'C:\Windows\Fonts\segoepr.ttf', r'C:\Windows\Fonts\Inkfree.ttf')
              if os.path.isfile(f)), FONT)
INK_TYPE = (.075, .072, .07)
INK_BIRO = (.10, .15, .42)


def raster(w, h, items):
    """text_raster with (text, x, y, size_px, font, rot, align) items. Returns ink coverage."""
    return text_raster(w, h, [(s, x, y, size, font, rot, 0, al) for s, x, y, size, font, rot, al in items])


def shape_specs(names):
    """--shape builds clay renders only: every surface is a flat grey."""
    return {n: (flat, dict(c=(.5, .5, .5))) for n in names}


def rect_mask(nb, x, z, cx, cz, hw, hh):
    """Signed box distance in the XZ plane (metres, 0 on the rectangle edge, negative inside)."""
    dx = nb.sub(nb.math('ABSOLUTE', nb.sub(x, cx)), hw)
    dz = nb.sub(nb.math('ABSOLUTE', nb.sub(z, cz)), hh)
    return nb.math('MAXIMUM', dx, dz)


def front_facing(nb, lim=-.6):
    return nb.smooth(nb.nrm()[1], lim + .2, lim - .2)


# ---------------------------------------------------------------------- pressed panels (kit helpers)
def rr_ring(cx, cz, w, h, r, n, y):
    """Rounded rectangle in XZ at depth y: (points, outward unit directions). n arc steps per corner."""
    pts, outs = [], []
    r = max(min(r, w / 2 - 1e-5, h / 2 - 1e-5), 1e-5)
    for ox, oz, a0 in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180),
                       (w / 2 - r, -h / 2 + r, 270)):
        for k in range(n + 1):
            a = math.radians(a0 + 90 * k / n)
            c, s = math.cos(a), math.sin(a)
            pts.append(Vector((cx + ox + r * c, y, cz + oz + r * s)))
            outs.append(Vector((c, 0, s)))
    return pts, outs


def rect_profile(p, surf, cx, cz, w, h, rc, prof, y0=0.0, inner=False, n=3, design=None):
    """Sweep a (d, y) section around a rounded rectangle w x h centred at (cx, cz): d insets from the outer
    edge, y runs back from y0. inner=False: a rim seen from outside (rolled drawer edge); inner=True: a hole
    wall seen from the front (pocket lip). Returns (faces, rings)."""
    b = p.bm()
    rings, outs = [], None
    for d, y in prof:
        pts, o = rr_ring(cx, cz, w - 2 * d, h - 2 * d, rc - d, n, y0 + y)
        rings.append([b.verts.new(q) for q in pts])
        outs = o
    k = len(rings[0])
    faces = []
    for j, (A, B) in enumerate(zip(rings, rings[1:])):
        dd, dy = prof[j + 1][0] - prof[j][0], prof[j + 1][1] - prof[j][1]
        n2 = (dy, -dd) if inner else (-dy, dd)
        for i in range(k):
            i2 = (i + 1) % k
            f = b.faces.new((A[i], A[i2], B[i2], B[i]))
            f.normal_update()
            o = (outs[i] + outs[i2]).normalized()
            want = -o * n2[0] + Vector((0, n2[1], 0))
            if f.normal.dot(want) < 0:
                f.normal_flip()
            faces.append(f)
    b.normal_update()
    p._finish_faces(faces, surf, design)
    return faces, rings


def bridge_rings(p, surf, outer, inner_ring, design=None):
    """Flat quads between two rings of equal count (a face with a hole)."""
    b = p.bm()
    faces = []
    k = len(outer)
    for i in range(k):
        i2 = (i + 1) % k
        f = b.faces.new((outer[i], outer[i2], inner_ring[i2], inner_ring[i]))
        f.normal_update()
        if f.normal.y > 0:
            f.normal_flip()
        faces.append(f)
    b.normal_update()
    p._finish_faces(faces, surf, design)
    return faces


def cap_ring(p, surf, ring, facing=(0, -1, 0), design='planar'):
    b = p.bm()
    f = b.faces.new(ring)
    f.normal_update()
    if f.normal.dot(Vector(facing)) < 0:
        f.normal_flip()
    p._finish_faces([f], surf, design)
    return f


def pressed_front(p, surf, cx, cz, w, h, y0, t, hole=None, rc=.008, roll=.0055, pocket_surf=None,
                  pocket_depth=None, hole_rc=.006, lip=.004):
    """Pressed steel tray front facing -Y with its face at y0: a rolled perimeter returning back t, and an
    optional recessed handle pocket hole=(hx, hz, hw, hh) (centre and half sizes)."""
    n = 3
    sec = [(roll * (1 - math.sin(a)), roll * (1 - math.cos(a))) for a in np.linspace(0, math.pi / 2, n + 1)]
    sec = [(roll, 0.0)] + sec[1:] + [(0.0, t)]
    rim, rings = rect_profile(p, surf, cx, cz, w, h, rc, sec, y0=y0)
    if hole is None:
        cap_ring(p, surf, rings[0])
        return rim
    hx, hz, hw, hh = hole
    dep = pocket_depth or t
    lsec = [(lip * (1 - math.cos(a)), lip * math.sin(a)) for a in np.linspace(0, math.pi / 2, n + 1)]
    lsec = lsec + [(lip, dep)]
    pk, prings = rect_profile(p, surf, hx, hz, 2 * (hw + lip), 2 * (hh + lip), hole_rc + lip, lsec, y0=y0,
                              inner=True)
    # The face needs matching ring counts: rebuild the outer ring sampled like the hole ring.
    bridge_rings(p, surf, rings[0], prings[0])
    cap_ring(p, pocket_surf or surf, prings[-1])
    return rim + pk


# ====================================================================== 1. filing cabinet
CAB_W, CAB_H, CAB_D = .48, 1.38, .69
CAB_TOP, CAB_RAIL, CAB_GAP, CAB_Z0 = .014, .035, .004, .062
CAB_DH = (CAB_H - CAB_TOP - CAB_RAIL - CAB_Z0 - 3 * CAB_GAP) / 4
CAB_OPEN = .12
CAB_FRONT = -.355                    # closed drawer face
CAB_POCKET = (.07, .021)             # half width, half height of the recessed handle


def cab_drawers():
    out = []
    for k in range(4):
        z0 = CAB_Z0 + k * (CAB_DH + CAB_GAP)
        out.append((z0, z0 + CAB_DH))
    return out


def cab_pocket_z(k):
    return cab_drawers()[k][1] - .125


def cab_label_z(k):
    return cab_drawers()[k][1] - .062


def cab_paint(nb, base=(.118, .145, .122), front=False, top=False, plinth=False):
    """Stoved green-grey enamel on pressed steel. Hands polish and grease the drawer fronts around
    each recessed handle and wear the top lip to bare steel; boots scuff the lowest drawer."""
    if plinth:
        base = (.032, .033, .031)
    col, rr, met, h = paint(nb, base, under=(.34, .21, .13), rough=.40, chips=.56 if front else .44, grime=.62,
                            rust=.18, fine=.3, dirt_z=0.0, gloss_wear=.25, chip_scale=13)
    x, y, z = nb.xyz()
    n1 = nb.noise(9, 5, .6, seed=11.3)
    if front:
        for k in range(4):
            zc = cab_pocket_z(k)
            y_off = -CAB_OPEN if k == 3 else 0.0
            d = rect_mask(nb, x, z, 0.0, zc, CAB_POCKET[0], CAB_POCKET[1])
            reach = .085 if k == 3 else .06
            halo = nb.mul(nb.smooth(d, reach, .004), nb.smooth(n1, .25, .7, .35, 1.0))
            col = nb.mixc(nb.mul(halo, .7), col, (.05, .052, .045))
            rr = nb.mixf(nb.mul(halo, .8), rr, .24)
            # The top lip of the pocket, where four fingers pull: rubbed through to steel.
            lip = nb.mul(nb.smooth(nb.math('ABSOLUTE', nb.sub(z, zc + CAB_POCKET[1])), .007, .002),
                         nb.smooth(nb.sub(nb.math('ABSOLUTE', x), CAB_POCKET[0]), .004, -.012))
            lip = nb.mul(lip, nb.smooth(nb.noise(45, 4, .6, seed=k + 1.7), .3, .55))
            col = nb.mixc(lip, col, (.30, .29, .27))
            rr = nb.mixf(lip, rr, .33)
            met = nb.mixf(lip, met, .85)
            _ = y_off
        # Boot scuffs on the lowest drawer and the kick plate.
        kick = nb.mul(nb.smooth(z, .26, .07), front_facing(nb))
        streak = nb.smooth(nb.noise(30, 5, .6, stretch=(.12, 1, 1), seed=4.1), .52, .7)
        scuff = nb.mul(kick, streak)
        col = nb.mixc(nb.mul(scuff, .7), col, (.035, .033, .03))
        rr = nb.mixf(scuff, rr, .55)
    if top:
        # Dust on the lid, cleared where a mug stood, and the brown ring it left.
        up = nb.smooth(nb.nrm()[2], .5, .9)
        dx, dy = nb.sub(x, .095), nb.sub(y, .12)
        r = nb.math('SQRT', nb.add(nb.mul(dx, dx), nb.mul(dy, dy)))
        clear = nb.mul(nb.smooth(r, .045, .037), .7)
        dust = nb.mul(up, nb.mul(nb.smooth(nb.noise(14, 6, .62, seed=2.4), .25, .7, .45, .9), nb.sub(1.0, clear)))
        col = nb.mixc(nb.mul(dust, .55), col, (.36, .35, .31))
        rr = nb.mixf(dust, rr, .82)
        ring = nb.mul(nb.mul(up, nb.smooth(nb.math('ABSOLUTE', nb.sub(r, .039)), .0035, .0008)),
                      nb.smooth(nb.noise(60, 3, .6, seed=8.8), .25, .6))
        col = nb.mixc(nb.mul(ring, .75), col, (.17, .09, .04))
        rr = nb.mixf(ring, rr, .3)
    if not plinth:
        # Rear seam and spot welds on both sides (normal map only): a 4 mm groove 22 mm in from the back.
        side = nb.smooth(nb.math('ABSOLUTE', nb.nrm()[0]), .7, .9)
        groove = nb.mul(side, nb.smooth(nb.math('ABSOLUTE', nb.sub(y, CAB_D / 2 - .022)), .0026, .001))
        weld_z = nb.math('PINGPONG', nb.sub(z, .03), .055)
        weld = nb.mul(nb.mul(side, nb.smooth(nb.math('ABSOLUTE', nb.sub(y, CAB_D / 2 - .010)), .0032, .0012)),
                      nb.smooth(weld_z, .0035, .0012))
        h = nb.add(h, nb.add(nb.mul(groove, -.35), nb.mul(weld, -.18)))
        col = nb.mixc(nb.mul(groove, .25), col, (.04, .045, .04))
        # A low pressed swage panel on each side.
        sy = nb.sub(nb.math('ABSOLUTE', y), CAB_D / 2 - .06)
        sz = nb.math('MAXIMUM', nb.sub(.10, z), nb.sub(z, CAB_H - .10))
        sw = nb.math('MAXIMUM', sy, sz)
        h = nb.add(h, nb.mul(side, nb.smooth(sw, .006, -.006, 0, -.25)))
    return col, rr, met, h


def file_card(nb, base=(.70, .58, .36)):
    n = nb.noise(18, 6, .62, seed=3.3)
    col = nb.mixc(n, [c * .86 for c in base], base)
    edge = nb.smooth(nb.xyz()[2], CAB_H - .22, CAB_H - .30)
    col = nb.mixc(nb.mul(nb.sub(1.0, nb.ao(.02)), .7), col, (.09, .07, .045))
    col = nb.mixc(nb.mul(edge, .4), col, [c * .5 for c in base])
    return col, nb.add(.82, nb.mul(n, .1)), 0.0, nb.mul(n, .04)


def cab_cards_image():
    w, h = 1440, 200
    cards = []
    for k in range(4):
        c = paper(h, 360, 900 + k, (.90, .87, .77), .45)
        cards.append(c)
    img = np.concatenate(cards, 1)
    text = [('PLANT RECORDS', 'N - Z'), ('PLANT RECORDS', 'A - M'), ('PERMITS', 'TO WORK'),
            ('LOG BOOKS', '1962 - 1974')]
    items = []
    rnd = random.Random(44)
    for k, (a, b) in enumerate(text):
        cx = 360 * k + 180 + rnd.uniform(-6, 6)
        items.append((a, cx, 66 + rnd.uniform(-3, 3), 54, FONTB, rnd.uniform(-.8, .8), 'CENTER'))
        items.append((b, cx, 140 + rnd.uniform(-3, 3), 58, FONT, rnd.uniform(-.8, .8), 'CENTER'))
    cov = raster(w, h, items) * (.82 + .18 * fnoise(h, w, 1.0, 17))
    img = ink(img, cov, INK_TYPE, .9)
    # The top card was typed over an older one: a faint ghost of the old line shows through.
    ghost = raster(w, h, [('RIVER INTAKE', 360 * 3 + 186, 104, 46, FONT, 1.2, 'CENTER')])
    img = ink(img, ghost, (.4, .36, .28), .18)
    return to_bpy('cab_cards', img)


def cabinet_surfaces():
    return {'CabSide': (cab_paint, {}), 'CabFront': (cab_paint, dict(front=True)),
            'CabTop': (cab_paint, dict(top=True)), 'CabPlinth': (cab_paint, dict(plinth=True)),
            'CabVoid': (flat, dict(c=(.012, .013, .012), rough=.95)),
            'CabInner': (paint, dict(base=(.06, .07, .062), chips=.2, rust=.1, grime=.9, rough=.6)),
            'CabPocket': (paint, dict(base=(.035, .04, .036), chips=.3, rust=.1, grime=1.0, rough=.5)),
            'CabBack': (paint, dict(base=(.10, .12, .10), chips=.2, rust=.25, grime=.8, rough=.6)),
            'CabChrome': (metal, dict(base=(.78, .78, .76), rough=.16, tarnish=.55, pit=.3, grime=.7)),
            'CabSteel': (metal, dict(base=(.46, .47, .46), rough=.42, tarnish=.7, rust=.12, grime=.8)),
            'Cards': (imagesurf, dict(im=cab_cards_image(), rough=.55, grime=.35)),
            'Manila': (file_card, {}), 'FileGreen': (file_card, dict(base=(.17, .27, .19))),
            'TabClear': (flat, dict(c=(.60, .62, .56), rough=.25)),
            'TabRed': (flat, dict(c=(.48, .09, .06), rough=.4)), 'TabBlue': (flat, dict(c=(.12, .2, .42), rough=.4))}


def filing_cabinet():
    """Pressed-steel four-drawer cabinet. Sides run to the floor over a recessed black kick plate.
    The top drawer stands 12 cm open with suspension files; a dent low at the back of the right side."""
    p = Prop('FilingCabinet', 'floor', texture_set='FilingCabinet', density_class='furniture')
    p.tri_limit = 6000
    W, H, D = CAB_W, CAB_H, CAB_D
    yF = -D / 2
    st = .016                                         # side return (stile) width
    dr = cab_drawers()
    # Carcass: side skins, front stiles, back, lid, base rail, kick plate.
    def dent(x, z):
        d = math.hypot(x - .17, z + .33) / .09
        return .006 * max(0.0, 1 - d * d) ** 1.6
    p.quad('CabSide', D - .01, H - CAB_TOP, (W / 2, .005, (H - CAB_TOP) / 2), rot=(0, 0, math.pi / 2),
           grid=(12, 20), bend=dent)
    p.quad('CabSide', D - .01, H - CAB_TOP, (-W / 2, .005, (H - CAB_TOP) / 2), rot=(0, 0, -math.pi / 2))
    for s in (-1, 1):
        p.box('CabSide', (st, .012, H - CAB_TOP), (s * (W / 2 - st / 2), yF + .006, (H - CAB_TOP) / 2),
              bevel=.0045, seg=2)
    p.box('CabBack', (W - .004, .012, H - CAB_TOP - .01), (0, D / 2 - .006, (H - CAB_TOP) / 2), bevel=.003)
    p.box('CabTop', (W + .004, D + .004, CAB_TOP), (0, 0, H - CAB_TOP / 2), bevel=.005, seg=3)
    p.box('CabSide', (W - 2 * st, .012, CAB_RAIL), (0, yF + .006, H - CAB_TOP - CAB_RAIL / 2), bevel=.003)
    p.box('CabSide', (W - 2 * st, .012, CAB_Z0 - .05), (0, yF + .006, .05 + (CAB_Z0 - .05) / 2), bevel=.002)
    p.box('CabPlinth', (W - 2 * st, .01, .05), (0, yF + .026, .025), bevel=.002)
    # Lock barrel in the top rail.
    lx, lz = W / 2 - .062, H - CAB_TOP - CAB_RAIL / 2
    p.lathe('CabChrome', [(.0125, 0), (.0125, .0015), (.0112, .0045), (.0095, .0058), (0, .0062)],
            (lx, yF, lz), rot=(math.pi / 2, 0, 0), seg=20)
    p.box('CabVoid', (.0016, .001, .0105), (lx, yF - .0062, lz), bevel=0)
    # Dark backdrop behind the closed drawers (seen through the 4 mm gaps).
    p.quad('CabVoid', W - 2 * st, dr[3][0] - CAB_Z0 + .004, (0, yF + .018, (CAB_Z0 + dr[3][0]) / 2))

    for k, (z0, z1) in enumerate(dr):
        op = CAB_OPEN if k == 3 else 0.0
        zc = (z0 + z1) / 2
        t = .016
        yfront = CAB_FRONT - op
        ym = yfront + t / 2
        pz = cab_pocket_z(k)
        hw, hh = CAB_POCKET
        _ = ym
        pressed_front(p, 'CabFront', 0, zc, W - .022, CAB_DH - .002, yfront, t, hole=(0, pz, hw, hh),
                      pocket_surf='CabPocket', pocket_depth=.0145)
        if op:
            # The open drawer shows its inner skin.
            p.quad('CabInner', W - .03, CAB_DH - .012, (0, yfront + t, zc), rot=(0, 0, math.pi))
        # Chrome label holder and typed card above the handle.
        zl = cab_label_z(k)
        rect_frame(p, 'CabChrome', .086, .052, [(0, 0), (0, -.0024), (.0065, -.0024), (.0065, 0)],
                   y0=yfront, zc=zl)
        p.quad('Cards', .073, .039, (0, yfront - .0005, zl),
               design=lambda u, v, k=k: ((k + .02 + u * .96) / 4, .04 + v * .92))
        for sx in (-1, 1):
            p.lathe('CabChrome', [(.0024, 0), (.0022, .0008), (0, .0012)], (sx * .0365, yfront - .0024, zl),
                    rot=(math.pi / 2, 0, 0), seg=8)
        if not op:
            continue
        # The open drawer: sides with rolled tops, file rails, bottom, suspension files.
        zb, hb = z0 + .022, .245
        yb0, yb1 = yfront + t, yF + .19
        for s in (-1, 1):
            p.box('CabInner', (.006, yb1 - yb0, hb), (s * (W / 2 - .028), (yb0 + yb1) / 2, zb + hb / 2), bevel=.0015,
                  seg=1)
            p.box('CabSteel', (.012, yb1 - yb0, .004), (s * (W / 2 - .031), (yb0 + yb1) / 2, zb + hb + .002),
                  bevel=.0012, seg=1)
        p.box('CabInner', (W - .062, yb1 - yb0, .004), (0, (yb0 + yb1) / 2, zb), bevel=0)
        rnd = random.Random(1962)
        cols = ['Manila', 'FileGreen', 'Manila', 'FileGreen', 'Manila', 'Manila', 'FileGreen', 'Manila',
                'FileGreen', 'Manila']
        tabs = {1: 'TabRed', 3: 'TabBlue', 4: 'TabRed', 7: 'TabBlue', 8: 'TabRed'}
        for i in range(10):
            yy = yb0 + .013 + i * .0205 + rnd.uniform(-.003, .003)
            a = rnd.uniform(-.09, .09)
            fh = .11 + rnd.uniform(-.008, .004)
            ztop = zb + hb + .002
            p.box(cols[i], (W - .088, .0022, fh), (0, yy + math.sin(a) * fh / 2, ztop - fh / 2 - .004),
                  rot=(a, 0, 0), bevel=0)
            p.box('CabSteel', (W - .058, .0045, .0035), (0, yy, ztop + .0016), bevel=0)
            if i in tabs:
                tx = rnd.uniform(-.13, .13)
                p.box('TabClear', (.052, .0024, .021), (tx, yy - .0012, ztop + .013), rot=(a * .3, 0, 0), bevel=0)
                p.box(tabs[i], (.046, .0026, .0035), (tx, yy - .0012, ztop + .0215), rot=(a * .3, 0, 0), bevel=0)
            if i == 2:
                # A loose sheet pushed down between two folders, standing proud.
                p.box('Manila', (.20, .0012, .29), (.05, yy + .009, ztop - .11), rot=(.05, .06, 0), bevel=0)
        # Inside of the carcass over the open drawer: liners, ceiling, back.
        zt = H - CAB_TOP - CAB_RAIL
        depth = .2
        for s in (-1, 1):
            p.quad('CabInner', depth, zt - z0, (s * (W / 2 - st), yF + depth / 2, (z0 + zt) / 2),
                   rot=(0, 0, -s * math.pi / 2))
        p.quad('CabInner', W - 2 * st, depth, (0, yF + depth / 2, zt), rot=(-math.pi / 2, 0, 0))
        p.quad('CabVoid', W - 2 * st, zt - z0, (0, yF + depth, (z0 + zt) / 2))

    p.notes[''] = ('Floor at Z=0. 4-drawer cabinet 1.6 x 4.6 x 2.3 studs closed; the top drawer stands 0.4 stud open '
                   'with suspension files, as R50. Back against the wall; dent low on the +X (Roblox -X) side.')
    p.views = [(-24, 12), (-62, 26), (48, 8)]
    p.detail = ((0, -.40, cab_pocket_z(3) + .04), .30, -18, 34)
    return p


# ====================================================================== 2. bench
def img_at(nb, im, u, v, ext='CLIP', alpha=False):
    """Sample an image at a computed (u, v): prints placed by object coordinates."""
    vec = nb.n('ShaderNodeCombineXYZ', 0, X=u, Y=v, Z=0.0)
    nd = nb.n('ShaderNodeTexImage', None, _image=im, _extension=ext, _interpolation='Cubic', Vector=vec)
    return nd.outputs['Alpha'] if alpha else nd.outputs['Color']


def red(nb, col):
    return nb.n('ShaderNodeSeparateColor', 0, Color=col)


BENCH_L, BENCH_H, SLAT_W, SLAT_T, SLAT_GAP = 1.5, .45, .1, .032, .025
BENCH_SLATS = [-.1875, -.0625, .0625, .1875]
BENCH_BOLTS = [(x, y) for x in (-.6, 0.0, .6) for y in BENCH_SLATS]


def tally_image():
    h, w = 160, 400
    a = np.zeros((h, w))
    rnd = random.Random(7)
    x = 20
    for g in range(3):
        n = 5 if g < 2 else 3
        for i in range(min(n, 4)):
            xx = x + i * 16 + rnd.uniform(-2, 2)
            draw_line(a, (xx, 40 + rnd.uniform(-4, 4)), (xx + rnd.uniform(-5, 5), 122 + rnd.uniform(-4, 4)),
                      rnd.uniform(3.2, 4.4))
        if n == 5:
            draw_line(a, (x - 10, 110), (x + 66, 52), 4)
        x += 120
    return to_bpy('bench_tally', blur(a, .7), 'Non-Color')


def hardwood(nb, a=(.085, .052, .03), b=(.165, .105, .06), end=False, worn=True, tally=None):
    """Varnished iroko slats gone dull: long grain, open pores, varnish worn through where people sit,
    the front edge polished by calves and hands, iron stains round the carriage bolts."""
    x, y, z = nb.xyz()
    grain = nb.noise(34, 5, .6, stretch=(.03, 1, 1), dist=.3, seed=2.2)
    figure = nb.noise(9, 4, .6, stretch=(.08, 1, 1), seed=5.1)
    pores = nb.smooth(nb.noise(420, 2, .5, stretch=(.06, 1, 1), seed=7.7), .62, .74)
    if end:
        u, v, _ = nb.duv()
        du, dv = nb.mul(nb.sub(u, .32), SLAT_W), nb.mul(nb.add(v, 2.4), SLAT_T)
        r = nb.math('SQRT', nb.add(nb.mul(du, du), nb.mul(dv, dv)))
        rr_ = nb.add(r, nb.mul(nb.sub(nb.noise(40, 3, .5, seed=1.3), .5), .002))
        rings = nb.smooth(nb.math('SINE', nb.mul(rr_, TAU / .0035)), .2, .9)
        col = nb.mixc(rings, (.105, .055, .025), (.17, .095, .045))
        col = nb.mixc(nb.mul(nb.sub(1.0, nb.ao(.012)), .6), col, (.04, .025, .012))
        return col, nb.add(.78, nb.mul(rings, .1)), 0.0, nb.add(nb.mul(rings, .05), nb.mul(pores, -.04))
    late = nb.smooth(nb.math('ABSOLUTE', nb.math('SINE', nb.mul(grain, 26))), .55, .97)
    col = nb.mixc(grain, a, b)
    col = nb.mixc(nb.smooth(figure, .35, .75, 0, .45), col, [c * .72 for c in a])
    col = nb.mixc(nb.mul(late, .55), col, (.045, .03, .018))
    col = nb.mixc(nb.mul(pores, .6), col, (.035, .022, .012))
    # Old varnish gone grey and patchy: dull bloom across the top, crazed where the sun never reached.
    bloom = nb.smooth(nb.noise(7, 6, .62, seed=8.4), .45, .75)
    col = nb.mixc(nb.mul(bloom, .35), col, (.20, .17, .13))
    rough = nb.add(.5, nb.mul(nb.sub(grain, .5), .12))
    rough = nb.mixf(nb.mul(bloom, .6), rough, .72)
    height = nb.add(nb.mul(late, -.03), nb.mul(pores, -.04))
    # Dings and dents from boots and tool boxes.
    ding = nb.smooth(nb.vor(26, 'F1', 'Distance'), .045, .012)
    ding = nb.mul(ding, nb.smooth(nb.noise(9, 3, .5, seed=2.6), .58, .66))
    col = nb.mixc(nb.mul(ding, .5), col, (.05, .032, .018))
    height = nb.add(height, nb.mul(ding, -.12))
    up = nb.smooth(nb.nrm()[2], .5, .9)
    if worn:
        seat = 0.0
        for sx, sy, k in ((-.38, -.03, 1.0), (.33, -.05, .85), (-.02, -.02, .45)):
            ex, ey = nb.mul(nb.sub(x, sx), 1 / .21), nb.mul(nb.sub(y, sy), 1 / .17)
            d = nb.math('SQRT', nb.add(nb.mul(ex, ex), nb.mul(ey, ey)))
            seat = nb.add(seat, nb.mul(nb.smooth(d, 1.0, .25), k))
        seat = nb.mul(nb.mul(seat, up), nb.smooth(nb.noise(16, 5, .6, seed=3.9), .2, .62, .55, 1.0))
        col = nb.mixc(nb.mul(seat, .55), col, (.215, .175, .125))
        rough = nb.mixf(nb.mul(seat, .8), rough, .66)
        height = nb.add(height, nb.mul(seat, -.03))
        # Front edge of the front slat: polished dark by calves and hands.
        front = nb.mul(nb.smooth(y, -.215, -.236), nb.smooth(z, BENCH_H - .03, BENCH_H - .004))
        col = nb.mixc(nb.mul(front, .6), col, (.055, .032, .016))
        rough = nb.mixf(front, rough, .3)
    # Blue-black iron stains spreading into the grain round each carriage bolt.
    stain = 0.0
    for bx, by in BENCH_BOLTS:
        dx, dy = nb.sub(x, bx), nb.sub(y, by)
        r = nb.math('SQRT', nb.add(nb.mul(dx, dx), nb.mul(dy, dy)))
        stain = nb.add(stain, nb.smooth(r, .022, .008))
    stain = nb.mul(nb.math('MINIMUM', stain, 1.0), nb.smooth(nb.add(grain, nb.noise(50, 4, .6, seed=9.2)), .6, 1.15))
    col = nb.mixc(nb.mul(nb.mul(stain, up), .75), col, (.05, .045, .04))
    if tally is not None:
        u = nb.mul(nb.sub(x, .44), 1 / .10)
        v = nb.mul(nb.sub(y, .165), 1 / .04)
        cut = nb.mul(red(nb, img_at(nb, tally, u, v)), up)
        col = nb.mixc(nb.mul(cut, .7), col, (.26, .19, .12))
        rough = nb.mixf(cut, rough, .8)
        height = nb.add(height, nb.mul(cut, -.25))
    # Dirt packs into the slat gaps and under the edges.
    grime = nb.mul(nb.sub(1.0, nb.ao(.02)), .75)
    col = nb.mixc(grime, col, (.035, .025, .015))
    rough = nb.mixf(grime, rough, .8)
    return col, rough, 0.0, height


def bench_frame(nb):
    """Hammer-finish frame paint with fillet welds at every leg joint, rust at the foot pads."""
    col, rr, met, h = paint(nb, (.042, .052, .047), under=(.30, .16, .09), bare=(.34, .33, .31), hammer=.55,
                            chips=.55, rust=.42, rough=.42, dirt_z=0.0, chip_scale=12)
    x, y, z = nb.xyz()
    near = nb.mul(nb.smooth(nb.sub(nb.math('ABSOLUTE', x), .6), .026, .016),
                  nb.smooth(nb.sub(nb.math('ABSOLUTE', y), .19), .026, .016))
    joint = 0.0
    for zj, w in ((BENCH_H - SLAT_T - .006, .0045), (.1125, .004), (.0875, .004), (.007, .004)):
        joint = nb.math('MAXIMUM', joint, nb.smooth(nb.math('ABSOLUTE', nb.sub(z, zj)), w, w * .3))
    weld = nb.mul(joint, near)
    ripple = nb.noise(900, 2, .5, seed=6.1)
    h = nb.add(h, nb.mul(weld, nb.add(.25, nb.mul(ripple, .25))))
    col = nb.mixc(nb.mul(weld, .5), col, (.07, .06, .05))
    foot = nb.mul(nb.smooth(z, .02, .004), nb.smooth(nb.noise(30, 5, .6, seed=3.2), .35, .6))
    col = nb.mixc(foot, col, (.17, .085, .045))
    rr = nb.mixf(foot, rr, .85)
    return col, rr, met, h


def bench_surfaces():
    return {'BenchWood': (hardwood, dict(tally=tally_image())), 'BenchEnd': (hardwood, dict(end=True)),
            'BenchUnder': (hardwood, dict(worn=False)),
            'BenchFrame': (bench_frame, {}),
            'BenchBolt': (metal, dict(base=(.40, .37, .33), rough=.45, tarnish=.85, rust=.45, pit=.3, grime=.8))}


def bench():
    """Corridor bench: four 100 x 32 mm iroko slats bolted to a welded steel frame of square-tube legs,
    angle-iron bearers, rails and low stretchers. Seat 450 mm, 1.5 m long, as R50."""
    p = Prop('Bench', 'floor', texture_set='Bench', density_class='furniture')
    p.tri_limit = 6000
    L, Hs, T = BENCH_L, BENCH_H, SLAT_T
    zs = Hs - T
    # Slats: eased rectangles with a slight crown, end grain on the caps.
    r = .0065
    sec = []
    for (cx, cz, a0) in ((SLAT_W / 2 - r, T - r, 0), (-SLAT_W / 2 + r, T - r, 90), (-SLAT_W / 2 + r, r, 180),
                         (SLAT_W / 2 - r, r, 270)):
        for k in range(4):
            a = math.radians(a0 + 30 * k)
            sec.append((cx + r * math.cos(a), cz + r * math.sin(a)))
    sec.insert(4, (0.0, T + .0012))                     # crown on the top face
    for i, yc in enumerate(BENCH_SLATS):
        prof = [(yc + sy, zs + sz) for sy, sz in sec]
        ln = L - (.004 if i % 2 else 0)
        p.sweep('BenchWood', [(-ln / 2, 0, 0), (ln / 2, 0, 0)], prof=prof_yz_alongX(prof), caps=True,
                cap_surf='BenchEnd', ref=(0, 0, 1))
    # Carriage bolt domes.
    for bx, by in BENCH_BOLTS:
        p.lathe('BenchBolt', [(.0085, 0), (.0082, .0009), (.0068, .0022), (.0042, .0031), (0, .0035)],
                (bx, by, Hs + .0004), seg=10)
    # Frame.
    leg = .035
    for x in (-.6, .6):
        for y in (-.19, .19):
            p.box('BenchFrame', (leg, leg, zs - .005 - .006), (x, y, .006 + (zs - .011) / 2), bevel=.003)
            p.box('BenchFrame', (.055, .055, .006), (x, y, .003), bevel=.0015)
        # End bearer: angle iron across the seat, flange down on the outside.
        sx = 1 if x > 0 else -1
        p.box('BenchFrame', (.045, .44, .005), (x, 0, zs - .0025), bevel=.0012, seg=1)
        p.box('BenchFrame', (.005, .44, .04), (x + sx * .0225, 0, zs - .02), bevel=.0012, seg=1)
        p.box('BenchFrame', (.025, .345, .025), (x, 0, .10), bevel=.0025)
    for y in (-.19, .19):
        sy = 1 if y > 0 else -1
        p.box('BenchFrame', (1.2 - leg, .004, .035), (0, y + sy * (leg / 2 - .002), zs - .0175 - .005), bevel=.0012,
              seg=1)
        p.box('BenchFrame', (1.2 - leg, .025, .025), (0, y, .10), bevel=.0025)
    p.box('BenchFrame', (.04, .40, .005), (0, 0, zs - .0025), bevel=.0012, seg=1)
    p.box('BenchFrame', (.005, .40, .03), (0, 0, zs - .0175), bevel=.0012, seg=1)
    p.notes[''] = 'Floor at Z=0, seat top 0.45 m (1.5 studs). Long axis X, front -Y, as R50 L2B_Bench.'
    p.views = [(-28, 18), (-70, 30), (40, 12)]
    p.detail = ((.5, -.08, Hs), .36, -26, 46)
    return p


# ====================================================================== 3. intercom post
IC_ZC, IC_W, IC_H = 1.5, .48, .66
IC_FACE = -.303
IC_GRILLE = (0.0, 1.535)
IC_LAMP = (.172, 1.765)
IC_BUTTON = (0.0, 1.302)
IC_SCREWS = [(sx * (IC_W / 2 - .03), IC_ZC + sz * (IC_H / 2 - .03)) for sx in (-1, 1) for sz in (-1, 1)]
IC_POST = .075


def ic_prints():
    # Engraved Traffolyte plates: black laminate, white core where the cutter went through.
    w, h = 1100, 250
    plate = raster(w, h, [('CONTROL', w / 2, h / 2 + 6, 150, FONTB, 0, 'CENTER')])
    small = raster(880, 220, [('PRESS TO SPEAK', 440, 116, 118, FONTB, 0, 'CENTER')])
    # Sprayed stencil down the post, reading upward; bridges cut through the letters.
    sw, sh = 300, 1600
    st = raster(sw, sh, [('INTERCOM', sw / 2, sh / 2, 190, FONTB, 90, 'CENTER')])
    bridge = np.ones((sh, sw))
    bridge[:, 146:156] = .0
    st = st * bridge
    st = blur(st, 1.2) * (.7 + .3 * fnoise(sh, sw, 1.0, 31))
    over = blur(st, 6) * .35
    st = np.clip(np.maximum(st, over), 0, 1)
    # Punched grille: staggered 4 mm holes on 7 mm centres across a 228 mm plate.
    n = 1024
    pitch = n / 32.0
    yy, xx = np.mgrid[0:n, 0:n].astype(float)
    row = np.round(yy / (pitch * .866))
    cy = row * pitch * .866
    cx = np.round((xx - (row % 2) * pitch / 2) / pitch) * pitch + (row % 2) * pitch / 2
    d = np.hypot(xx - cx, yy - cy)
    g = np.clip(pitch * .29 - d + .5, 0, 1) * (np.hypot(cx - n / 2, cy - n / 2) < n * .46)
    return (to_bpy('ic_label', plate, 'Non-Color'), to_bpy('ic_small', small, 'Non-Color'),
            to_bpy('ic_stencil', st, 'Non-Color'), to_bpy('ic_grille', g, 'Non-Color'))


def ic_paint(nb, base=(.26, .31, .29), post=False, stencil=None):
    """Hammer-finish housing and post. Fingers grease a halo round the push button; rust runs from the
    lid screws and from under the housing down the post; mop and boot wear at the foot."""
    col, rr, met, h = paint(nb, base, under=(.36, .24, .16), bare=(.36, .35, .33), hammer=.0 if post else .9,
                            chips=.62 if post else .5, rust=.45 if post else .3, rough=.45, grime=.7,
                            dirt_z=0.0, chip_scale=11, fine=.2)
    x, y, z = nb.xyz()
    if not post:
        bx, bz = IC_BUTTON
        dx, dz = nb.sub(x, bx), nb.sub(z, bz)
        r = nb.math('SQRT', nb.add(nb.mul(dx, dx), nb.mul(dz, dz)))
        halo = nb.mul(nb.mul(nb.smooth(r, .075, .03), front_facing(nb)), nb.smooth(nb.noise(14, 4, .6, seed=1.4), .25, .7))
        col = nb.mixc(nb.mul(halo, .6), col, (.07, .075, .065))
        rr = nb.mixf(halo, rr, .28)
        runs = 0.0
        for sx, sz in IC_SCREWS:
            wob = nb.mul(nb.sub(nb.noise(30, 3, .5, seed=sx * 7 + sz), .5), .006)
            u = nb.math('ABSOLUTE', nb.add(nb.sub(x, sx), wob))
            v = nb.sub(sz - .008, z)
            run = nb.mul(nb.smooth(u, .0045, .001), nb.mul(nb.smooth(v, 0.0, .006), nb.smooth(v, .085, .01)))
            runs = nb.add(runs, run)
        runs = nb.mul(nb.mul(runs, front_facing(nb)), nb.smooth(nb.noise(60, 4, .6, stretch=(1, 1, .15), seed=2.8), .3, .6))
        col = nb.mixc(nb.mul(runs, .8), col, (.30, .13, .055))
        rr = nb.mixf(runs, rr, .8)
        # Grime: weathered streaks from under the grille ring and a darker lower half of the lid.
        gx, gz = IC_GRILLE
        su = nb.math('ABSOLUTE', nb.sub(x, gx))
        sv = nb.sub(gz - .1, z)
        st = nb.mul(nb.mul(nb.smooth(su, .1, .02), nb.mul(nb.smooth(sv, -.01, .02), nb.smooth(sv, .2, .05))),
                    nb.smooth(nb.noise(45, 4, .6, stretch=(1, 1, .08), seed=7.1), .4, .7))
        low = nb.mul(nb.smooth(z, IC_ZC + .05, IC_ZC - .3), .45)
        g2 = nb.math('MINIMUM', nb.add(nb.mul(st, .6), low), 1.0)
        col = nb.mixc(nb.mul(g2, .55), col, (.11, .11, .09))
        rr = nb.mixf(g2, rr, .7)
    else:
        # Rust weeping from the housing's underside down the post front, scuffs low down.
        u = nb.math('ABSOLUTE', nb.add(nb.sub(x, -.03), nb.mul(nb.sub(nb.noise(12, 3, .5, seed=4.4), .5), .02)))
        v = nb.sub(IC_ZC - IC_H / 2, z)
        run = nb.mul(nb.mul(nb.smooth(u, .012, .002), nb.smooth(v, .35, .02)), front_facing(nb))
        run = nb.mul(run, nb.smooth(nb.noise(70, 4, .6, stretch=(1, 1, .1), seed=5.3), .3, .62))
        col = nb.mixc(nb.mul(run, .7), col, (.27, .12, .05))
        kick = nb.mul(nb.smooth(z, .3, .06), nb.smooth(nb.noise(25, 5, .6, stretch=(.2, .2, 1), seed=6.6), .5, .7))
        col = nb.mixc(nb.mul(kick, .6), col, (.05, .045, .04))
        if stencil is not None:
            m = red(nb, img_at(nb, stencil, nb.mul(nb.add(x, IC_POST), 1 / (2 * IC_POST)), nb.mul(nb.sub(z, .14), 1 / .80)))
            m = nb.mul(m, front_facing(nb))
            m = nb.mul(m, nb.smooth(nb.noise(40, 5, .65, seed=9.9), .2, .45, .55, 1.0))
            col = nb.mixc(nb.mul(m, .85), col, (.56, .55, .5))
            rr = nb.mixf(m, rr, .55)
            h = nb.add(h, nb.mul(m, .02))
    return col, rr, met, h


def traffolyte(nb, im):
    m = red(nb, nb.img(im))
    n = nb.noise(30, 4, .6, seed=2.1)
    col = nb.mixc(m, (.018, .018, .02), (.80, .79, .74))
    col = nb.mixc(nb.mul(nb.sub(1.0, nb.ao(.01)), .6), col, (.01, .01, .01))
    col = nb.mixc(nb.smooth(nb.noise(5, 4, .6, seed=3), .55, .8, 0, .3), col, (.25, .23, .2))
    return col, nb.mixf(m, nb.add(.32, nb.mul(n, .1)), .7), 0.0, nb.mul(m, -.25)


def ic_grille(nb, im):
    holes = red(nb, nb.img(im))
    col, rr, met, h = metal(nb, (.58, .58, .56), .3, .75, 0, .85, pit=.35)
    col = nb.mixc(holes, col, (.008, .008, .008))
    return col, nb.mixf(holes, rr, 1.0), nb.mixf(holes, met, 0.0), nb.add(h, nb.mul(holes, -.5))


def ic_bakelite(nb, polish=False):
    n = nb.noise(40, 5, .6, seed=4.7)
    col = nb.mixc(n, (.018, .014, .012), (.04, .03, .024))
    rr = nb.add(.3, nb.mul(n, .15))
    if polish:
        top = nb.smooth(nb.nrm()[1], -.6, -.95)
        col = nb.mixc(nb.mul(top, .5), col, (.07, .055, .045))
        rr = nb.mixf(top, rr, .14)
    col = nb.mixc(nb.mul(nb.sub(1.0, nb.ao(.01)), .7), col, (.005, .004, .004))
    return col, rr, 0.0, nb.mul(n, .01)


def galv(nb, base=(.50, .52, .52)):
    n1 = nb.noise(6, 5, .6, seed=1.1)
    spang = nb.vor(55, 'F1', 'Color')
    col = nb.mixc(nb.smooth(red(nb, spang), .2, .8, 0, .25), base, [c * .8 for c in base])
    col = nb.mixc(n1, col, [c * .9 for c in base])
    wr = nb.smooth(nb.noise(18, 6, .65, seed=2.2), .58, .72)
    col = nb.mixc(wr, col, (.62, .62, .58))
    met = nb.mixf(wr, .85, .1)
    rr = nb.mixf(wr, nb.add(.42, nb.mul(n1, .15)), .85)
    ao = nb.ao(.03)
    col = nb.mixc(nb.mul(nb.sub(1.0, ao), .8), col, (.06, .055, .05))
    return col, rr, met, nb.mul(wr, .04)


def ic_surfaces():
    label, small, stencil, grille = ic_prints()
    return {'IcHousing': (ic_paint, {}), 'IcPost': (ic_paint, dict(base=(.30, .32, .32), post=True, stencil=stencil)),
            'IcBase': (ic_paint, dict(base=(.30, .32, .32), post=True)),
            'IcGasket': (rubber, dict(base=(.03, .03, .03))),
            'IcChrome': (metal, dict(base=(.74, .74, .72), rough=.2, tarnish=.6, pit=.35, grime=.75)),
            'IcSteel': (metal, dict(base=(.44, .44, .43), rough=.45, tarnish=.75, rust=.4, pit=.3, grime=.85)),
            'IcGrille': (ic_grille, dict(im=grille)), 'IcLabel': (traffolyte, dict(im=label)),
            'IcSmall': (traffolyte, dict(im=small)), 'IcLens': (lens, dict(base=(.40, .03, .02))),
            'IcButton': (ic_bakelite, dict(polish=True)), 'IcGalv': (galv, {})}


def intercom_post():
    """1960s works intercom on a square steel post: two-part hammer-finish housing (rear tray, gasket,
    hinged lid on captive screws), raised grille with a punched plate, red call lamp, press-to-speak
    button, engraved plates, conduit in compression glands, base plate with gussets and anchor nuts."""
    p = Prop('IntercomPost', 'floor', texture_set='IntercomPost', density_class='machine')
    p.tri_limit = 6000
    P = IC_POST
    zc, W, H = IC_ZC, IC_W, IC_H
    # Base plate, gussets, anchors, fillet weld round the foot of the post.
    p.box('IcBase', (.30, .30, .012), (0, 0, .006), bevel=.006, seg=2)
    for (ax, ay) in ((-.11, -.11), (.11, -.11), (-.11, .11), (.11, .11)):
        p.cyl('IcSteel', .0165, .0028, (ax, ay, .0134), seg=12, bevel=0)
        p.cyl('IcSteel', .0115, .0095, (ax, ay, .0148 + .00475), seg=6, bevel=.001)
        p.cyl('IcSteel', .0062, .009, (ax, ay, .0243 + .0045), seg=8, bevel=0)
    for rot in (0, math.pi, -math.pi / 2):
        tri = [(0, 0), (.05, 0), (0, .07)]
        m = Matrix.Rotation(rot, 4, 'Z')
        p.sweep('IcBase', [m @ Vector((-.004, -P, .012)), m @ Vector((.004, -P, .012))],
                prof=prof_yz_alongX([(-y, z) for y, z in tri]), ref=(0, 0, 1))
    ring = []
    for i in range(20):
        a = TAU * i / 20
        c, s = math.cos(a), math.sin(a)
        k = 1 / max(abs(c), abs(s))
        r = min(k, 1.06) * (P + .003)
        ring.append((c * r, s * r, .0145))
    p.sweep('IcBase', ring, radius=.0038, seg=6, closed=True)
    # Post and cap.
    p.box('IcPost', (2 * P, 2 * P, 1.66 - .012), (0, 0, .012 + (1.66 - .012) / 2), bevel=.006, seg=2)
    p.box('IcBase', (.165, .158, .01), (0, .004, 1.665), bevel=.003)
    # Housing: rear tray with a flanged lip, gasket, lid with a rolled front.
    y_tray = -.257
    tray, tr = rect_profile(p, 'IcHousing', 0, zc, W, H, .02,
                            [(-.004, 0), (-.004, .004), (0, .0065), (0, -P - y_tray)], y0=y_tray)
    cap_ring(p, 'IcHousing', tr[-1], facing=(0, 1, 0))
    rect_profile(p, 'IcGasket', 0, zc, W - .006, H - .006, .018, [(-.0012, 0), (-.0012, .0032)], y0=y_tray - .0032)
    roll = .009
    sec = [(roll * (1 - math.sin(a)), roll * (1 - math.cos(a))) for a in np.linspace(0, math.pi / 2, 5)]
    lid_d = y_tray - .0032 - IC_FACE
    sec = sec + [(0, lid_d - .002), (.0015, lid_d)]
    lid, lr = rect_profile(p, 'IcHousing', 0, zc, W - .004, H - .004, .022, sec, y0=IC_FACE, n=4)
    cap_ring(p, 'IcHousing', lr[0])
    # Hinge knuckles on the left, captive screws at the corners.
    for hz in (zc - .2, zc + .2):
        for k, dz in enumerate((-.03, 0.0, .03)):
            yk = y_tray + (.006 if k != 1 else -.012)
            p.cyl('IcSteel', .0065, .028, (-W / 2 - .004, yk, hz + dz), seg=8, bevel=0)
    for sx, sz in IC_SCREWS:
        p.lathe('IcChrome', [(.011, 0), (.0108, .0012), (.0092, .0034), (.0055, .0048), (0, .0052)],
                (sx, IC_FACE, sz), rot=(math.pi / 2, 0, 0), seg=12)
        p.box('IcSteel', (.0135, .0018, .0018), (sx, IC_FACE - .0049, sz), rot=(0, math.radians(30 + sx * 40), 0),
              bevel=0)
    # Raised grille ring and recessed punched plate.
    gx, gz = IC_GRILLE
    R = .118
    gprof = [(R + .02, 0), (R + .0175, .0035), (R + .012, .0085), (R + .006, .0105), (R + .001, .0098),
             (R - .002, .006), (R - .003, .0042)]
    p.lathe('IcHousing', gprof, (gx, IC_FACE, gz), rot=(math.pi / 2, 0, 0), seg=40)
    p.lathe('IcGrille', [(R - .003, .0042), (0, .0042)], (gx, IC_FACE, gz), rot=(math.pi / 2, 0, 0), seg=40,
            design=lambda co: (.5 + (co.x - gx) / (2 * (R - .003)), .5 + (co.z - gz) / (2 * (R - .003))))
    # Engraved plates and screws.
    lx = -.035
    p.box('IcLabel', (.23, .0035, .056), (lx, IC_FACE - .00175, IC_LAMP[1]), bevel=.0012, front_surf='IcLabel')
    for sx in (-1, 1):
        p.screw('IcChrome', (lx + sx * .102, IC_FACE - .0035, IC_LAMP[1]), (0, -1, 0), r=.0042)
    p.box('IcSmall', (.10, .003, .025), (IC_BUTTON[0], IC_FACE - .0015, IC_BUTTON[1] - .068), bevel=.001,
          front_surf='IcSmall')
    # Call lamp: chrome bezel with a dark gasket; the lens is a separate part.
    cx, cz = IC_LAMP
    p.lathe('IcChrome', [(.036, 0), (.0355, .006), (.033, .0125), (.029, .0145), (.0265, .0135)],
            (cx, IC_FACE, cz), rot=(math.pi / 2, 0, 0), seg=24)
    p.lathe('IcGasket', [(.0265, .0135), (.0245, .0128), (.0238, .011)], (cx, IC_FACE, cz), rot=(math.pi / 2, 0, 0),
            seg=24)
    # Press-to-speak button bezel; the button is a separate part.
    bx, bz = IC_BUTTON
    p.lathe('IcChrome', [(.034, 0), (.0335, .005), (.031, .011), (.0265, .0125), (.024, .0105), (.0232, .006)],
            (bx, IC_FACE, bz), rot=(math.pi / 2, 0, 0), seg=24)
    p.lathe('IcGasket', [(.0232, .006), (0, .006)], (bx, IC_FACE, bz), rot=(math.pi / 2, 0, 0), seg=24)
    # Underside gland and conduit down the post's +X face into a gland on the base plate.
    gl = (.105, -.17, zc - H / 2)
    p.lathe('IcSteel', [(.0145, -.034), (.0165, -.03), (.0165, -.012), (.019, -.01), (.022, -.008), (.022, 0)],
            Vector(gl), seg=16)
    p.cyl('IcSteel', .0185, .009, (gl[0], gl[1], gl[2] - .016), seg=6, bevel=.0012)
    rc = .0125
    cxp = P + rc + .001
    path = [(gl[0], gl[1], gl[2] - .03), (gl[0], gl[1], gl[2] - .07)]
    for i in range(1, 8):
        t = i / 8
        e = .5 - .5 * math.cos(math.pi * t)
        path.append((gl[0] + (cxp - gl[0]) * e, gl[1] + (-.02 - gl[1]) * e, gl[2] - .07 - .16 * t))
    path += [(cxp, -.02, .34), (cxp, -.02, .042)]
    p.sweep('IcGalv', path, rc, seg=12, caps=False)
    p.lathe('IcSteel', [(.0165, 0), (.0165, .028), (.0145, .032), (.0125, .036)], (cxp, -.02, .012), seg=16)
    p.cyl('IcSteel', .02, .01, (cxp, -.02, .012 + .016), seg=6, bevel=.0012)
    R = rc + .0016
    for zs in (.3, .62, .94):
        arc = [(cxp + R * math.cos(t), -.02 + R * math.sin(t), zs) for t in np.linspace(-math.pi / 2, math.pi / 2, 9)]
        xw = P + .0012
        strap = [(xw, -.02 - R - .013, zs), (xw, -.02 - R, zs)] + arc + [(xw, -.02 + R, zs), (xw, -.02 + R + .013, zs)]
        p.sweep('IcSteel', strap, prof=[(-.0011, -.007), (.0011, -.007), (.0011, .007), (-.0011, .007)], caps=True,
                ref=(0, 0, 1), miter=True)
        for sy in (-1, 1):
            p.screw('IcSteel', (P + .0023, -.02 + sy * (R + .0072), zs), (1, 0, 0), r=.0035)
    # Separate parts: the red lens (make it glow) and the button (moves +Y when held).
    p.part('_Lamp', 'Red call lamp lens. Glow it (Neon or emissive) when Control calls.')
    p.lathe('IcLens', [(.0245, 0), (.0242, .004), (.022, .009), (.017, .0135), (.0095, .0162), (0, .017)],
            (cx, IC_FACE - .011, cz), rot=(math.pi / 2, 0, 0), seg=24)
    p.part('_Button', 'Press-to-speak button. Slides +Z in Roblox (into the housing) 0.03 studs when held.')
    p.lathe('IcButton', [(.0205, 0), (.0215, .006), (.0205, .0115), (.016, .0148), (.008, .0162), (0, .0165)],
            (bx, IC_FACE - .005, bz), rot=(math.pi / 2, 0, 0), seg=24)
    p.main()
    p.notes[''] = ('Floor at Z=0, post centred on the origin, housing faces -Y (Roblox -Z), as R50 L2_IntercomPost. '
                   'Conduit runs down the +X face (Roblox -X).')
    p.views = [(-20, 8), (-64, 14), (58, 10)]
    p.detail = ((0, IC_FACE, 1.55), .5, -16, 6)
    return p


# ====================================================================== 4. extinguisher and bracket
EXT_YC, EXT_R = -.087, .075
EXT_LABEL = (-.29, -.075, math.radians(-158), math.radians(-22))      # z0, z1, a0, a1 (front arc)


def ext_label_image():
    """Printed label of a 1960s British 2-gallon water extinguisher, cream stock, red and black print,
    faded, scuffed through at the bottom where it knocks the bracket."""
    w, h = 760, 820
    c = paper(h, w, 41, tone=(.86, .83, .73), yellow=.25)
    red_ = (.50, .06, .045)
    band = np.zeros((h, w)); band[22:170, 22:w - 22] = 1
    blk = np.zeros((h, w)); blk[372:470, 22:w - 22] = 1
    c = ink(c, band, red_)
    c = ink(c, blk, (.05, .045, .04))
    frame = np.zeros((h, w))
    for (a_, b_) in (((12, 12), (w - 12, 12)), ((w - 12, 12), (w - 12, h - 12)), ((w - 12, h - 12), (12, h - 12)),
                     ((12, h - 12), (12, 12))):
        draw_line(frame, a_, b_, 4)
    c = ink(c, frame, red_)
    white = raster(w, h, [('WATER', w / 2, 98, 118, FONTB, 0, 'CENTER'),
                          ('NOT FOR USE ON ELECTRICAL', w / 2, 400, 38, FONTB, 0, 'CENTER'),
                          ('OR BURNING LIQUID FIRES', w / 2, 444, 38, FONTB, 0, 'CENTER')])
    c = ink(c, white, (.88, .85, .76))
    black = raster(w, h, [('FIRE EXTINGUISHER', w / 2, 214, 56, FONTB, 0, 'CENTER'),
                          ('2 GALLONS  -  GAS CARTRIDGE TYPE', w / 2, 270, 32, FONT, 0, 'CENTER'),
                          ('FOR FIRES IN WOOD, PAPER AND TEXTILES', w / 2, 330, 30, FONT, 0, 'CENTER'),
                          ('1.  PULL OUT SAFETY PIN', 70, 578, 38, FONT, 0, 'LEFT'),
                          ('2.  SQUEEZE LEVER HARD', 70, 630, 38, FONT, 0, 'LEFT'),
                          ('3.  DIRECT JET AT BASE OF FIRE', 70, 682, 38, FONT, 0, 'LEFT'),
                          ('KEEP UPRIGHT.  RECHARGE AFTER USE.', w / 2, 742, 26, FONT, 0, 'CENTER'),
                          ('HOLLIS FIRE APPLIANCES LTD   LEEDS', w / 2, 782, 22, FONT, 0, 'CENTER')])
    c = ink(c, black, (.06, .055, .05))
    redt = raster(w, h, [('TO OPERATE', w / 2, 520, 46, FONTB, 0, 'CENTER')])
    c = ink(c, redt, red_)
    # Fade, scuffs through the print, a rubbed patch low down, a drip run of grime.
    n = fnoise(h, w, 1.6, 43)
    scuff = sm(fnoise(h, w, .9, 44), .62, .7) * sm(np.linspace(0, 1, h)[:, None] * np.ones((1, w)), .55, 1.0)
    c = c * (1 - .12 * n[..., None]) + .06 * n[..., None]
    c = c * (1 - scuff[..., None] * .5) + scuff[..., None] * .5 * np.array([.62, .58, .5])
    run = np.zeros((h, w)); draw_line(run, (520, 0), (536, h), 18)
    run = blur(run, 9) * sm(fnoise(h, w, 2.0, 45), .3, .8)
    c = c * (1 - run[..., None] * .35)
    return to_bpy('ext_label', c, 'sRGB')


def ext_tag_image():
    w, h = 300, 420
    c = paper(h, w, 51, tone=(.80, .76, .64), yellow=.6)
    c = ink(c, raster(w, h, [('SERVICED', w / 2, 70, 40, FONTB, 0, 'CENTER'),
                             ('DATE', 40, 160, 28, FONT, 0, 'LEFT'), ('BY', 40, 250, 28, FONT, 0, 'LEFT')]),
            (.10, .09, .08))
    rule = np.zeros((h, w))
    for y in (182, 272):
        draw_line(rule, (110, y), (w - 30, y), 2)
    c = ink(c, rule, (.2, .18, .16))
    c = ink(c, raster(w, h, [('6/96', 175, 150, 52, HANDF, 4, 'CENTER'), ('G.W.', 170, 242, 48, HANDF, -3, 'CENTER')]),
            INK_BIRO)
    hole = np.zeros((h, w)); disc(hole, w / 2, 26, 11)
    c = ink(c, hole, (.03, .03, .03))
    return to_bpy('ext_tag', c, 'sRGB')


def ext_red(nb, base=(.24, .022, .016)):
    """Old red enamel on a drawn steel body: gloss gone patchy, hand wear on the shoulder, chips to grey
    primer and rust on the foot ring, dust on the shoulder top, a few runs and a bracket rub line."""
    col, rr, met, h = paint(nb, base, under=(.30, .30, .28), bare=(.38, .37, .35), rough=.3, chips=.4, rust=.18,
                            grime=.55, chip_scale=14, gloss_wear=.0, fine=.35)
    x, y, z = nb.xyz()
    up = nb.smooth(nb.nrm()[2], .35, .8)
    dust = nb.mul(up, nb.smooth(nb.noise(40, 5, .6, seed=2.3), .3, .65, .35, .8))
    col = nb.mixc(nb.mul(dust, .8), col, (.24, .2, .17))
    rr = nb.mixf(dust, rr, .85)
    fade = nb.smooth(nb.noise(3, 4, .6, seed=1.7), .35, .75)
    col = nb.mixc(nb.mul(fade, .3), col, (.25, .05, .04))
    rr = nb.mixf(nb.mul(fade, .6), rr, .5)
    # Rub line where the strap and cradle have worn the paint at the back.
    back = nb.smooth(y, EXT_YC + .04, EXT_YC + .07)
    rub = nb.mul(back, nb.math('MAXIMUM', nb.smooth(nb.math('ABSOLUTE', nb.sub(z, .04)), .014, .007),
                               nb.smooth(nb.math('ABSOLUTE', nb.sub(z, -.09)), .026, .014)))
    col = nb.mixc(nb.mul(rub, .7), col, (.20, .14, .11))
    foot = nb.mul(nb.smooth(z, -.385, -.405), nb.smooth(nb.noise(30, 5, .6, seed=5.1), .35, .62))
    col = nb.mixc(nb.mul(foot, .75), col, (.17, .08, .045))
    rr = nb.mixf(foot, rr, .85)
    return col, rr, met, h


def ext_label(nb, im, edge=True):
    col = nb.img(im)
    u, v, _ = nb.duv()
    n = nb.noise(30, 4, .6, seed=3.3)
    rr = nb.add(.42, nb.mul(n, .14))
    hgt = nb.mul(n, .01)
    if edge:
        du = nb.math('MINIMUM', u, nb.sub(1.0, u))
        dv = nb.math('MINIMUM', v, nb.sub(1.0, v))
        e = nb.math('MINIMUM', nb.mul(du, .185), nb.mul(dv, .2))
        peel = nb.mul(nb.smooth(e, .006, .0), nb.smooth(nb.noise(22, 4, .6, seed=7.4), .45, .62))
        col = nb.mixc(peel, col, (.11, .07, .05))
        rr = nb.mixf(peel, rr, .7)
        hgt = nb.add(hgt, nb.mul(peel, .15))
    return col, rr, 0.0, hgt


def ext_surfaces():
    return {'ExtRed': (ext_red, {}), 'ExtLabel': (ext_label, dict(im=ext_label_image())),
            'ExtTag': (ext_label, dict(im=ext_tag_image(), edge=False)),
            'ExtBrass': (metal, dict(base=(.55, .40, .20), rough=.32, tarnish=.95, grime=.85, pit=.25)),
            'ExtChrome': (metal, dict(base=(.66, .66, .64), rough=.24, tarnish=.75, grime=.8, pit=.4)),
            'ExtSteel': (metal, dict(base=(.42, .42, .41), rough=.42, tarnish=.8, rust=.3, grime=.8)),
            'ExtHose': (rubber, dict(base=(.035, .033, .03))),
            'ExtGreen': (flat, dict(c=(.06, .22, .09), rough=.45)),
            'BrkBlack': (paint, dict(base=(.03, .03, .03), under=(.16, .15, .14), bare=(.30, .29, .28), rough=.4,
                                     chips=.32, rust=.22, grime=.8, chip_scale=7))}


def extinguisher():
    """1960s 2-gallon gas-cartridge water extinguisher: drawn steel body with welded dished ends, foot
    ring, threaded brass cap and cast head, squeeze lever over a carry handle, safety pin with a tamper
    tie, hose to a brass nozzle in a spring clip, wrap label and a service tag on the handle."""
    p = Prop('Extinguisher', 'wall', texture_set='Extinguisher', density_class='hand')
    p.tri_limit = 6000
    yc, R = EXT_YC, EXT_R
    body = [(0, -.392), (.04, -.3905), (.062, -.386), (.0725, -.378), (.075, -.366), (.075, -.36), (.0756, -.357),
            (.075, -.354), (.075, .045), (.0735, .07), (.0675, .092), (.056, .109), (.040, .121), (.026, .127)]
    p.lathe('ExtRed', body, (0, yc, 0), seg=40)
    p.lathe('ExtRed', [(.0705, -.42), (.0718, -.418), (.0722, -.39), (.0715, -.385), (.066, -.383)], (0, yc, 0), seg=40)
    p.dent((-.06, yc + .035, -.335), .065, .009, axis=(.85, -.5, 0))
    p.dent((-.072, yc - .016, -.34), .04, .005, axis=(1, .2, 0))
    z0, z1, a0, a1 = EXT_LABEL
    p.lathe('ExtLabel', [(R + .0005, z0), (R + .0005, z1)], (0, yc, 0), seg=22, a0=a0, a1=a1,
            design=lambda c: ((math.atan2(c.y - yc, c.x) - a0) / (a1 - a0), (c.z - z0) / (z1 - z0)))
    # Neck ring, threaded cap (thread shown in the normal map), cast head.
    p.lathe('ExtBrass', [(.026, .125), (.0275, .127), (.0275, .133), (.0255, .135), (.0295, .136), (.0305, .139),
                         (.0305, .159), (.029, .162), (.022, .163)], (0, yc, 0), seg=24)
    p.lathe('ExtBrass', [(.022, .162), (.0205, .168), (.0205, .176)], (0, yc, 0), seg=16)
    p.box('ExtBrass', (.05, .042, .042), (0, yc, .195), bevel=.008, seg=2)
    p.cyl('ExtBrass', .0115, .024, (.034, yc, .19), axis='X', seg=12, bevel=.0015)
    p.cyl('ExtBrass', .0085, .014, (.052, yc, .19), axis='X', seg=12, bevel=.0015)
    # Carry handle (fixed) and squeeze lever, pressed steel, pivot pin through both cheeks.
    hp = [(-.02, 0, .19), (-.06, 0, .186), (-.10, 0, .178), (-.125, 0, .168), (-.135, 0, .158)]
    lp = [(.012, 0, .226), (-.03, 0, .232), (-.075, 0, .24), (-.115, 0, .246), (-.135, 0, .244)]
    sec = [(-.011, -.0035), (-.0095, -.005), (.0095, -.005), (.011, -.0035), (.011, .0035), (.0095, .005),
           (-.0095, .005), (-.011, .0035)]
    sec = [(c_, a_) for a_, c_ in sec]
    for path in (hp, lp):
        p.sweep('ExtChrome', [(x_, yc, z_) for x_, _, z_ in path], prof=sec, caps=True, ref=(0, 1, 0))
    for sy in (-1, 1):
        p.box('ExtBrass', (.026, .004, .03), (0, yc + sy * .022, .222), bevel=.0015, seg=1)
    p.cyl('ExtSteel', .004, .052, (.004, yc, .222), axis='Y', seg=10, bevel=.0008)
    # Safety pin across the head under the lever, ring on the front, green tamper tie to the handle.
    p.cyl('ExtSteel', .0022, .056, (-.012, yc, .208), axis='Y', seg=8, bevel=0)
    p.torus('ExtSteel', .011, .0017, (-.012, yc - .028 - .011, .208), axis='X', seg=16, side=6)
    p.sweep('ExtGreen', [(-.012, yc - .045, .199), (-.02, yc - .046, .186), (-.034, yc - .03, .183),
                         (-.045, yc - .014, .186)], .0011, seg=5, caps=True)
    p.box('ExtGreen', (.009, .002, .012), (-.02, yc - .049, .177), rot=(0, .3, 0), bevel=.0006, seg=1)
    # Hose from the outlet down the right side to the nozzle, crimped ferrules at both ends.
    ox, oz = .059, .19
    hose = [(ox + .008, yc, oz), (.082, yc - .004, .178), (.094, yc - .01, .14), (.093, yc - .014, .06),
            (.088, yc - .015, -.03), (.0837, yc - .0148, -.11)]
    p.sweep('ExtHose', hose, .0085, seg=10, caps=False)
    p.cyl('ExtSteel', .0098, .016, (ox + .006, yc, oz), axis='X', seg=10, bevel=.001)
    nb_ = Vector(hose[-1])
    t = (Vector(hose[-1]) - Vector(hose[-2])).normalized()
    q = Vector((0, 0, 1)).rotation_difference(t).to_matrix().to_4x4()
    p.lathe('ExtBrass', [(.0098, -.012), (.0098, .002), (.0085, .004), (.0078, .02), (.0062, .052), (.0052, .056),
                         (.0034, .058), (.0026, .054)], nb_, rot=q, seg=14)
    # Spring clip on the body round the nozzle.
    tip = nb_ + t * .03
    ang = math.atan2(tip.y - yc, tip.x)
    rd, td = Vector((math.cos(ang), math.sin(ang), 0)), Vector((-math.sin(ang), math.cos(ang), 0))
    rn = math.hypot(tip.x, tip.y - yc)
    o = Vector((0, yc, tip.z))
    clip = [o + rd * (R + .0012) - td * .017, o + rd * (R + .0012) - td * .0105]
    clip += [o + rd * (rn + .0105 * math.sin(th)) + td * (.0105 * math.cos(th)) for th in np.linspace(math.pi, 0, 9)]
    clip += [o + rd * (R + .0012) + td * .0105, o + rd * (R + .0012) + td * .017]
    p.sweep('ExtSteel', clip, prof=[(-.0006, -.005), (.0006, -.005), (.0006, .005), (-.0006, .005)], caps=True,
            ref=(0, 0, 1), miter=True)
    # Service tag on a string from the carry handle.
    p.sweep('ExtSteel', [(-.115, yc, .168), (-.117, yc - .006, .15), (-.119, yc - .009, .132)], .0006, seg=4,
            caps=True)
    p.quad('ExtTag', .03, .042, (-.12, yc - .0105, .11), rot=(0, math.radians(4), math.radians(12)))
    p.quad('ExtTag', .03, .042, (-.12, yc - .0095, .11), rot=(0, math.radians(4), math.radians(12) + math.pi),
           design=lambda u, v: (1 - u, v))
    p.notes[''] = ('Wall prop, origin at the wall: hangs in ExtBracket at the same origin, as R50 L2_Extinguisher. '
                   'Body axis at Y -0.087 m (Roblox Z +0.29 studs).')
    p.views = [(-18, 8), (-58, 18), (40, 12)]
    p.detail = ((-.03, yc, .19), .2, -24, 18)
    return p


def ext_bracket():
    """Wall bracket: pressed backplate on two screws, a saddle the body rests in, a band with an
    over-centre toggle catch."""
    p = Prop('ExtBracket', 'wall', texture_set='ExtBracket', density_class='hand')
    p.tri_limit = 1500
    yc = EXT_YC
    plate = [(x_ * .035, z_ * .13) for x_, z_ in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    plate_y(p, 'BrkBlack', chamfer(plate, .008), -.0045, 0.0)
    for z_ in (.105, -.105):
        p.screw('ExtSteel', (0, -.0045, z_), (0, -1, 0), r=.0055)
    # Saddle: a curved shelf behind the body at -0.09 with a web to the plate.
    sad = [(math.cos(a) * .0777, yc + math.sin(a) * .0777, -.091) for a in np.linspace(math.radians(58), math.radians(122), 8)]
    p.sweep('BrkBlack', sad, prof=[(-.0015, -.019), (.0015, -.019), (.0015, .019), (-.0015, .019)], caps=True,
            ref=(0, 0, 1))
    p.box('BrkBlack', (.05, .0055, .03), (0, -.0072, -.091), bevel=.001, seg=1)
    # Band round the body at 0.04 with rolled ends on the plate and a toggle catch at the front.
    r = .0772
    arc = [(math.cos(a) * r, yc + math.sin(a) * r, .04) for a in np.linspace(math.radians(102), math.radians(438), 26)]
    band = [(-.028, -.0055, .04)] + arc + [(.028, -.0055, .04)]
    p.sweep('BrkBlack', band, prof=[(-.0012, -.009), (.0012, -.009), (.0012, .009), (-.0012, .009)], caps=True,
            ref=(0, 0, 1))
    for sx in (-1, 1):
        p.cyl('BrkBlack', .0032, .02, (sx * .029, -.0055, .04), seg=8, bevel=0)
    fy = yc - r - .0012
    p.box('ExtSteel', (.026, .007, .022), (0, fy - .0035, .04), bevel=.0015, seg=1)
    p.box('ExtSteel', (.012, .006, .03), (.004, fy - .009, .046), rot=(0, math.radians(8), 0), bevel=.0015, seg=1)
    p.cyl('ExtSteel', .0022, .03, (0, fy - .006, .032), axis='X', seg=8, bevel=0)
    p.notes[''] = 'Wall prop, origin at the wall, shares its origin with Extinguisher, as R50 L2_ExtBracket.'
    p.views = [(-20, 10), (-62, 18), (50, 12)]
    p.detail = ((0, -.05, .04), .16, -30, 18)
    return p


# ====================================================================== 5. notice board
NB_W, NB_H, NB_CORK_Y = .9, .6, -.012
NB_INI = ['DP', 'RD', 'AK', 'TO', 'EP', 'GW', 'HV', 'NC']
# name: (w, h, centre x, centre z, angle deg, y offset from the cork, curl, corner lift)
NB_SHEETS = {
    'NbRota': (.21, .297, -.245, -.005, 1.6, .0004, .004, 0),
    'NbMemo': (.148, .21, -.085, .035, -1.4, .0011, .004, 0),
    'NbSafety': (.15, .205, .11, .075, 1.2, .0004, .003, 0),
    'NbPhones': (.16, .117, .305, -.15, 3.0, .0004, .002, 0),
}
NB_PINS = [  # x, z, kind (0 brass tack, 1 red map pin, 2 white map pin)
    (-.335, .135, 0), (-.168, .138, 0), (-.34, -.14, 0),
    (-.145, .128, 1), (-.025, .13, 1),
    (.045, .168, 0), (.177, .172, 0),
    (.235, -.1, 2), (.375, -.095, 2),
    (.33, .205, 0), (.365, .19, 0),
]


def nb_rota_image():
    h, w = 1200, 848
    c = paper(h, w, 221, (.88, .84, .66), .8)
    items = [('BLACKWATER WATER WORKS', w / 2, 62, 40, FONTB, 0, 'CENTER'), ('SHIFT ROTA', w / 2, 122, 54, FONTB, 0, 'CENTER'),
             ('CLEARWELL  -  MARCH 1996', w / 2, 178, 30, FONTB, 0, 'CENTER')]
    x0, y0, cw, rh = 40, 215, (w - 80) / 8, 135
    for i, t in enumerate(['WK', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN']):
        items.append((t, x0 + cw * i + cw / 2, y0 + 27, 26, FONTB, 0, 'CENTER'))
    rnd = np.random.default_rng(23)
    hand, strikes = [], []
    for r in range(6):
        yc = y0 + 55 + rh * (r + .5)
        items.append(('%d' % (r + 10), x0 + cw / 2, yc, 34, FONT, 0, 'CENTER'))
        for k in range(1, 8):
            if rnd.random() < .92:
                xc = x0 + cw * k + cw / 2 + rnd.normal(0, 4)
                if (r, k) in ((2, 3), (4, 6), (5, 2)):
                    # Overwritten: the first initials struck through, a new name squeezed in above.
                    hand.append((NB_INI[(r * 3 + k) % 8], xc, yc + 18, 44, HANDF, rnd.normal(0, 4), 'CENTER'))
                    strikes.append(((xc - 34, yc + 22), (xc + 34, yc + 12)))
                    hand.append((NB_INI[(r * 5 + k + 3) % 8], xc + 6, yc - 34, 34, HANDF, rnd.normal(0, 6), 'CENTER'))
                else:
                    hand.append((NB_INI[(r * 3 + k) % 8], xc, yc + rnd.normal(0, 4), 50 + rnd.normal(0, 3), HANDF,
                                 rnd.normal(0, 5), 'CENTER'))
    hand.append(('no one on C/W alone', w / 2 + 40, 1135, 46, HANDF, -3, 'CENTER'))
    cov = raster(w, h, items)
    hv = raster(w, h, hand)
    grid = np.zeros((h, w))
    for i in range(9):
        draw_line(grid, (x0 + cw * i, y0), (x0 + cw * i, y0 + 55 + rh * 6), 2.2)
    for yv in [y0, y0 + 55] + [y0 + 55 + rh * r for r in range(1, 7)]:
        draw_line(grid, (x0, yv), (x0 + cw * 8, yv), 2.2)
    st = np.zeros((h, w))
    for p0, p1 in strikes:
        draw_line(st, p0, p1, 4)
    c = ink(c, grid, (.2, .2, .26), .8)
    c = ink(c, cov, INK_TYPE, .9)
    c = ink(c, np.maximum(hv, st), INK_BIRO, .85)
    # A mug ring and sun fade along the top where the strip light sits.
    yy, xx = np.mgrid[0:h, 0:w]
    d = np.hypot(xx - 640, yy - 860)
    ring = sm(1 - np.abs(d - 120) / 9, 0, 1) * (.5 + .5 * fnoise(h, w, 1.5, 5))
    c = c * (1 - ring[..., None] * np.array([.12, .26, .45]))
    return to_bpy('nb_rota', c, 'sRGB')


def nb_safety_image():
    h, w = 1040, 760
    c = paper(h, w, 251, (.9, .9, .86), .4)
    band = np.zeros((h, w))
    band[50:310, 36:w - 36] = 1
    c = ink(c, band, (.17, .40, .26), .92)
    c = ink(c, raster(w, h, [('SAFETY', w / 2, 128, 100, FONTB, 0, 'CENTER'), ('FIRST', w / 2, 238, 100, FONTB, 0, 'CENTER')]),
            (.93, .95, .92), .95)
    c = ink(c, raster(w, h, [('KEEP GALLERY', w / 2, 440, 66, FONTB, 0, 'CENTER'),
                             ('GATES CLOSED', w / 2, 528, 66, FONTB, 0, 'CENTER'),
                             ('WEAR YOUR', w / 2, 690, 56, FONT, 0, 'CENTER'),
                             ('LIFE JACKET OVER', w / 2, 770, 56, FONT, 0, 'CENTER'),
                             ('OPEN WATER', w / 2, 850, 56, FONT, 0, 'CENTER'),
                             ('ISSUED BY THE WORKS SAFETY OFFICER', w / 2, 975, 24, FONT, 0, 'CENTER')]), (.1, .1, .1), .88)
    # The top half faded under the strip light, the green gone pale.
    yy = np.mgrid[0:h, 0:w][0]
    fade = sm(1 - yy / h, .3, 1.0) * .25
    c = c * (1 - fade[..., None]) + fade[..., None] * np.array([.86, .86, .8])
    return to_bpy('nb_safety', c, 'sRGB')


def nb_memo_image():
    h, w = 1400, 1000
    c = paper(h, w, 231, (.9, .88, .80), .5)
    lines = [('MEMO', 70, 120, 74, FONTB), ('12 MARCH 1996', w - 70, 120, 40, FONT),
             ('TO:      ALL SHIFT STAFF', 70, 250, 44, FONT), ('FROM:  WORKS ENGINEER', 70, 320, 44, FONT),
             ('CLEARWELL ENTRY BY', 70, 500, 62, FONTB), ('PERMIT ONLY.', 70, 584, 62, FONTB),
             ('TWO PERSONS MINIMUM.', 70, 668, 62, FONTB), ('SIGN THE BOOK.', 70, 752, 62, FONTB),
             ('REPORT ANY VOICE ON', 70, 930, 62, FONTB), ('THE INTERCOM THAT IS', 70, 1014, 62, FONTB),
             ('NOT A NAMED OPERATOR.', 70, 1098, 62, FONTB)]
    items = [(t, x, y, sz, f, 0, 'RIGHT' if t.startswith('12 ') else 'LEFT') for t, x, y, sz, f in lines]
    c = ink(c, raster(w, h, items), INK_TYPE, .9)
    rule = np.zeros((h, w))
    draw_line(rule, (70, 380), (w - 70, 380), 3)
    c = ink(c, rule, INK_TYPE, .8)
    # Somebody underlined the last line in biro, twice.
    ul = np.zeros((h, w))
    draw_line(ul, (64, 1136), (760, 1128), 4)
    draw_line(ul, (80, 1150), (700, 1146), 3)
    c = ink(c, ul, INK_BIRO, .8)
    c = ink(c, raster(w, h, [('R.D.', w - 190, 1290, 64, HANDF, -4, 'CENTER')]), INK_BIRO, .8)
    return to_bpy('nb_memo', c, 'sRGB')


def nb_phones_image():
    h, w = 760, 1040
    c = paper(h, w, 241, (.82, .86, .9), .5)
    rows = np.zeros((h, w))
    for i in range(6):
        draw_line(rows, (30, 150 + i * 118), (w - 30, 150 + i * 118), 2)
    c = ink(c, rows, (.45, .55, .75), .5)
    lines = ['PHONE LIST', 'Control  24', 'High lift  214', 'Chlorine  223', 'Duty eng  5541', 'Ambulance  999']
    items = [(t, 70, 110 + i * 118, 74 if i == 0 else 64, HANDF, -1.5, 'LEFT') for i, t in enumerate(lines)]
    c = ink(c, raster(w, h, items), (.05, .05, .08), .9)
    ul = np.zeros((h, w))
    draw_line(ul, (70, 158), (470, 150), 4)
    return to_bpy('nb_phones', ink(c, ul, (.05, .05, .08), .8), 'sRGB')


def nb_cork(nb):
    """Pressed cork: granules, sun-bleached where no paper has been, old pin holes, a ghost square where
    a sheet hung for years."""
    col, rr, met, h = cork(nb)
    x, y, z = nb.xyz()
    holes = nb.smooth(nb.vor(140, 'F1', 'Distance'), .045, .02)
    holes = nb.mul(holes, nb.smooth(nb.noise(6, 3, .5, seed=8.8), .5, .6))
    col = nb.mixc(nb.mul(holes, .9), col, (.05, .03, .015))
    h = nb.add(h, nb.mul(holes, -.4))
    ghost = nb.smooth(rect_mask(nb, x, z, .30, .14, .07, .05), .003, -.003)
    col = nb.mixc(nb.mul(ghost, .35), col, (.62, .45, .28))
    col = nb.mixc(.5, col, (.22, .155, .09))
    return col, rr, met, h


def nb_sheet(nb, im):
    col, rr, met, h = imagesurf(nb, im, rough=.85, grime=.35, h_amt=.006)
    u, v, _ = nb.duv()
    # Hand grime at the lower corners and edges where people lift the sheets to read beneath.
    e = nb.math('MINIMUM', nb.math('MINIMUM', u, nb.sub(1.0, u)), nb.math('MINIMUM', v, nb.sub(1.0, v)))
    dirt = nb.mul(nb.smooth(e, .05, 0.0), .35)
    lc = nb.mul(nb.smooth(v, .25, 0.0), nb.smooth(nb.noise(8, 4, .6, seed=4.2), .4, .65))
    g = nb.math('MINIMUM', nb.add(dirt, nb.mul(lc, .25)), 1.0)
    col = nb.mixc(g, col, (.42, .36, .26))
    return col, rr, met, h


def nb_surfaces():
    return {'NbFrame': (hardwood, dict(a=(.10, .06, .033), b=(.17, .105, .055), worn=False)),
            'NbCork': (nb_cork, {}), 'NbBack': (flat, dict(c=(.18, .13, .08))),
            'NbStock': (flat, dict(c=(.75, .71, .60), rough=.9)),
            'NbRota': (nb_sheet, dict(im=nb_rota_image())), 'NbMemo': (nb_sheet, dict(im=nb_memo_image())),
            'NbSafety': (nb_sheet, dict(im=nb_safety_image())), 'NbPhones': (nb_sheet, dict(im=nb_phones_image())),
            'NbBrass': (metal, dict(base=(.55, .42, .22), rough=.3, tarnish=.9, grime=.7)),
            'NbPinRed': (flat, dict(c=(.42, .04, .03), rough=.3)), 'NbPinWhite': (flat, dict(c=(.72, .7, .64), rough=.35)),
            'NbScrap': (flat, dict(c=(.72, .68, .55), rough=.9))}


def notice_board():
    """Cork notice board in a moulded hardwood frame on brass mirror plates. Shift rota with overwritten
    names, a newer memo pinned over its edge, the safety notice, the phone list card, torn corners left
    under two pins and old pin holes."""
    p = Prop('NoticeBoard', 'wall', texture_set='NoticeBoard', density_class='furniture')
    p.tri_limit = 6000
    W, H = NB_W, NB_H
    prof = [(0, 0), (0, -.016), (.0035, -.0215), (.009, -.0228), (.019, -.0228), (.0245, -.0205), (.028, -.0155),
            (.028, NB_CORK_Y), (.024, NB_CORK_Y), (.024, 0)]
    rect_frame(p, 'NbFrame', W, H, prof)
    p.box('NbCork', (W - .046, .009, H - .046), (0, NB_CORK_Y + .0045, 0), bevel=.001, seg=1)
    p.box('NbBack', (W - .004, .003, H - .004), (0, -.0015, 0), bevel=0, cull=((0, 1, 0),))
    for sx in (-1, 1):
        p.box('NbBrass', (.022, .0015, .05), (sx * (W / 2 - .07), -.0008, H / 2 + .008), bevel=.0006, seg=1)
        p.screw('NbBrass', (sx * (W / 2 - .07), -.0015, H / 2 + .022), (0, -1, 0), r=.0045)
    for name, (w, h, cx, cz, ang, dy, curl, corner) in NB_SHEETS.items():
        paper_sheet(p, 'NbStock', name, w, h, (cx, NB_CORK_Y - dy, cz), curl=curl, corner=corner,
                    angle=math.radians(ang), grid=(8, 11) if h > .15 else (8, 6))
    # Torn corners of a notice taken down years ago, still under their pins.
    for (cx, cz, s) in ((.33, .205, 1), (.365, .19, -1)):
        pts = [(cx - .012 * s, cz + .012), (cx + .016 * s, cz + .011), (cx + .006 * s, cz - .014)]
        plate_y(p, 'NbScrap', pts, NB_CORK_Y - .0003, NB_CORK_Y + .0001)
    for (x, z, kind) in NB_PINS:
        y0 = NB_CORK_Y - .0016
        if kind == 0:
            p.lathe('NbBrass', [(.0056, 0), (.0054, .0007), (.0035, .0011), (0, .0012)], (x, y0, z),
                    rot=(math.pi / 2, 0, 0), seg=12)
        else:
            surf = 'NbPinRed' if kind == 1 else 'NbPinWhite'
            p.lathe(surf, [(.0042, 0), (.0042, .0035), (.0035, .005), (0, .0055)], (x, y0, z), rot=(math.pi / 2, 0, 0),
                    seg=10)
    p.notes[''] = 'Wall prop, origin at the wall behind the board centre, as R50 L2_NoticeBoard.'
    p.views = [(-14, 6), (-52, 10), (46, 8)]
    p.detail = ((-.11, NB_CORK_Y, .05), .32, -10, 4)
    return p


# ====================================================================== 6. plaque
PL_W, PL_H, PL_FACE = 1.5, 1.05, -.02
PL_TITLE = ('BLACKWATER WATER WORKS', .072, .36)          # raised cast letters (geometry)
PL_LINES = [('CLEARWELL AND HIGH LIFT PUMPING STATION', .040, .262, True), ('ERECTED 1962', .048, .178, True),
            ('MAYOR   HAROLD J. VOSS', .034, .04, False),
            ('COUNCIL   E. PARRY   R. DUNMORE   A. KESSLER   T. OKAFOR', .029, -.04, False),
            ('CONSULTING ENGINEERS   GRAYLING & WEST', .029, -.135, False),
            ('CONTRACTOR   NORTHFIELD CONSTRUCTION CO.', .029, -.215, False)]
PL_RULES = [(.5, .115), (.12, -.3)]                       # raised bars: width, z


def plaque_image():
    """Letters and rules for the cast field (R), a verdigris halo round them (G). Full plate, 2400 px wide."""
    iw = 2400
    ih = int(iw * PL_H / PL_W)
    k = iw / PL_W
    items = [(s, iw / 2, (PL_H / 2 - z) * k, size * k, FONTB if bold else FONT, 0, 'CENTER')
             for s, size, z, bold in PL_LINES]
    m = raster(iw, ih, items)
    for w, z in PL_RULES:
        draw_line(m, (iw / 2 - w / 2 * k, (PL_H / 2 - z) * k), (iw / 2 + w / 2 * k, (PL_H / 2 - z) * k), .006 * k)
    # The title is geometry; its footprint still collects verdigris.
    t = raster(iw, ih, [(PL_TITLE[0], iw / 2, (PL_H / 2 - PL_TITLE[2]) * k, PL_TITLE[1] * k, FONTB, 0, 'CENTER')])
    m = blur(m, .6)
    halo = np.clip(blur(np.maximum(m, t), 7) * 2.2 - np.maximum(m, t) * 2, 0, 1)
    img = np.stack([m, halo, np.zeros_like(m)], -1)
    return to_bpy('plaque_field', img, 'Non-Color')


def plq_field(nb, im):
    """Cast bronze field: dark pebbled patina, raised letters rubbed bright on their faces, verdigris packed
    round their feet and weeping down from the lower rim."""
    c = nb.img(im)
    sep = nb.n('ShaderNodeSeparateColor', None, Color=c)
    m, halo = sep.outputs[0], sep.outputs[1]
    x, y, z = nb.xyz()
    n1 = nb.noise(18, 8, .65, seed=1.2)
    peb = nb.vor(520, 'F1', 'Distance')
    col = nb.mixc(n1, (.055, .045, .03), (.10, .08, .05))
    ver = nb.mixc(nb.noise(50, 6, .7, seed=6.1), (.12, .19, .15), (.22, .30, .24))
    vm = nb.mul(halo, nb.smooth(nb.noise(30, 5, .6, seed=2.9), .3, .6))
    run = nb.mul(nb.smooth(z, -.36, -.46), nb.smooth(nb.noise(14, 6, .62, stretch=(1, 1, .3), seed=5.5), .56, .7))
    vm = nb.math('MINIMUM', nb.add(vm, nb.mul(run, .5)), 1.0)
    col = nb.mixc(vm, col, ver)
    pol = nb.mixc(nb.noise(60, 4, .6, seed=3.1), (.46, .32, .15), (.58, .42, .2))
    rub = nb.mul(m, nb.smooth(nb.noise(7, 4, .6, seed=8.2), .15, .4, .45, 1.0))
    col = nb.mixc(rub, col, pol)
    rr = nb.mixf(vm, .62, .9)
    rr = nb.mixf(rub, rr, .32)
    met = nb.mixf(rub, nb.mixf(vm, .5, 0.0), 1.0)
    h = nb.add(nb.mul(m, .9), nb.mul(peb, .06))
    return col, rr, met, h


def plaque_surfaces():
    return {'PlqField': (plq_field, dict(im=plaque_image())), 'PlqRim': (bronze, dict(polish_y=PL_FACE - .0055)),
            'PlqLetters': (bronze, dict(polish_y=PL_FACE - .0033)), 'PlqEdge': (bronze, {}),
            'PlqRose': (bronze, dict(polish_y=PL_FACE - .0085)), 'PlqBack': (flat, dict(c=(.06, .05, .035)))}


def plaque():
    """Cast bronze opening plaque: raised border and bead, pebbled field, raised title in geometry, the
    smaller lines cast into the field (normal map), lobed rosettes over the four fixing bolts."""
    p = Prop('Plaque', 'wall', texture_set='Plaque', density_class='furniture')
    p.tri_limit = 6000
    W, H = PL_W, PL_H
    p.box('PlqEdge', (W, -PL_FACE, H), (0, PL_FACE / 2, 0), bevel=.005, seg=2, front_surf='PlqField',
          cull=((0, 1, 0),))
    rim = chamfer([(0, PL_FACE + .0005), (0, PL_FACE - .004), (.006, PL_FACE - .0062), (.044, PL_FACE - .0062),
                   (.05, PL_FACE - .0035), (.05, PL_FACE + .0005)], .0015)
    fr = rect_frame(p, 'PlqRim', W - .006, H - .006, rim)
    bead = [(0, PL_FACE + .0003), (0, PL_FACE - .0015), (.0025, PL_FACE - .0034), (.0055, PL_FACE - .0015),
            (.0055, PL_FACE + .0003)]
    fr += rect_frame(p, 'PlqRim', W - .17, H - .17, bead)
    # The frame backs lie buried in the field. Left in, each hollow ring took a field-sized box in the atlas.
    bmesh.ops.delete(p.bm(), geom=[f for f in fr if f.is_valid and f.normal.y > .9], context='FACES')
    s, size, z = PL_TITLE
    fs = p.text('PlqLetters', s, size, (0, PL_FACE, z), depth=.0035, font=FONTB, res=2)
    b = p.bm()
    # The text mesh brings its own UV map into the bmesh; the export wants Atlas only.
    for lay in [lay for lay in b.loops.layers.uv if lay.name not in ('Atlas', 'Design')]:
        b.loops.layers.uv.remove(lay)
    bmesh.ops.delete(b, geom=[f for f in fs if f.is_valid and f.normal.y > .9], context='FACES')
    p._finish_faces([f for f in fs if f.is_valid and abs(f.normal.y) < .9], 'PlqEdge', None)
    for sx in (-1, 1):
        for sz in (-1, 1):
            cx, cz = sx * (W / 2 - .028), sz * (H / 2 - .028)
            lobes = [(cx + (.024 + .0045 * math.cos(8 * a)) * math.cos(a), cz + (.024 + .0045 * math.cos(8 * a)) * math.sin(a))
                     for a in np.linspace(0, TAU, 40, endpoint=False)]
            plate_y(p, 'PlqRose', lobes, PL_FACE - .0085, PL_FACE - .005)
            p.lathe('PlqRose', [(.0125, 0), (.012, .0025), (.009, .005), (.0045, .0063), (0, .0067)],
                    (cx, PL_FACE - .0085, cz), rot=(math.pi / 2, 0, 0), seg=16)
    p.notes[''] = 'Wall prop, origin at the wall behind the plaque centre, as R50 L2_Plaque.'
    p.views = [(-12, 6), (-50, 10), (44, 8)]
    p.detail = ((-.45, PL_FACE, .3), .5, -22, 10)
    return p


# ====================================================================== 7. photo frames
PH_W, PH_H, PH_TILT = .78, .60, math.radians(1.5)
PH_CAPTION = {'A': 'Clearwell No. 2, flooded, Oct 1962', 'B': 'High lift pump hall, 1963', 'C': 'Outlet penstocks, 1962'}


def scene_mat(name, rgb, rough=.6, metal=0.0, emit=0.0, var=.0):
    m = bpy.data.materials.new(name)
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    if var:
        tex = nt.nodes.new('ShaderNodeTexNoise')
        tex.inputs['Scale'].default_value = 1.6
        tex.inputs['Detail'].default_value = 9
        mix = nt.nodes.new('ShaderNodeMix')
        mix.data_type = 'RGBA'
        mix.inputs['A'].default_value = (*[c * (1 - var) for c in rgb], 1)
        mix.inputs['B'].default_value = (*[min(1, c * (1 + var * .5)) for c in rgb], 1)
        nt.links.new(tex.outputs['Fac'], mix.inputs['Factor'])
        nt.links.new(mix.outputs['Result'], b.inputs['Base Color'])
    else:
        b.inputs['Base Color'].default_value = (*rgb, 1)
    if emit:
        b.inputs['Emission Color'].default_value = (*rgb, 1)
        b.inputs['Emission Strength'].default_value = emit
    return m


def scene_obj(sc, name, prop, mat):
    me = bpy.data.meshes.new(name)
    b = prop.bm('')
    b.to_mesh(me)
    b.free()
    prop.parts.clear()
    me.materials.append(mat)
    o = bpy.data.objects.new(name, me)
    sc.collection.objects.link(o)
    for pl in me.polygons:
        pl.use_smooth = True
    return o


def photo_scene(which):
    """Small Cycles scenes for the three works photographs (after the R50 kit), with stained materials.
    Cached in the work folder."""
    path = os.path.join(TMP, 'photo_raw_%s.png' % which)
    if os.path.isfile(path):
        return from_file(path)[..., :3]
    sc = bpy.data.scenes.new('photo' + which)
    sc.render.engine = 'CYCLES'
    sc.cycles.samples = 16 if QUICK else 32
    sc.cycles.use_denoising = True
    sc.render.resolution_x, sc.render.resolution_y = 960, 720
    sc.render.resolution_percentage = 100
    sc.view_settings.view_transform = 'Standard'
    wo = bpy.data.worlds.new('pw')
    wo.use_nodes = True
    next(n for n in wo.node_tree.nodes if n.type == 'BACKGROUND').inputs['Color'].default_value = (.02, .02, .02, 1)
    sc.world = wo
    conc = scene_mat('pc', (.55, .55, .52), .8, var=.35)
    wall = scene_mat('pwall', (.7, .7, .66), .7, var=.25)
    steel = scene_mat('ps', (.25, .27, .28), .35, .6)
    water = scene_mat('pwater', (.02, .03, .03), .03)
    lamp = scene_mat('pl', (1, .9, .7), .5, 0, 30)
    paint_ = scene_mat('pp', (.35, .38, .36), .35, var=.15)

    def light(loc, e, size=.3):
        lt = bpy.data.lights.new('l', 'POINT')
        lt.energy = e
        lt.shadow_soft_size = size
        o = bpy.data.objects.new('l', lt)
        o.location = loc
        sc.collection.objects.link(o)
    cam = bpy.data.objects.new('pc', bpy.data.cameras.new('pc'))
    sc.collection.objects.link(cam)
    sc.camera = cam
    if which == 'A':     # the clearwell, full and lit: mushroom columns doubled in still water
        q = Prop('x')
        for i in range(-3, 4):
            for j in range(0, 9):
                x, y = i * 5.4, j * 5.4
                q.box('c', (.75, .75, 6.0), (x, y, 3.0), bevel=.02)
                q.lathe('c', [(0, 5.9), (.53, 5.9), (.53, 6.0), (1.1, 6.9), (1.3, 7.0), (0, 7.0)], (x, y, 0), seg=4,
                        rot=(0, 0, math.pi / 4))
        q.box('c', (40, 52, .4), (0, 20, 7.2))
        q.box('c', (40, 52, .2), (0, 20, -.1))
        q.box('c', (.4, 52, 8), (-19, 20, 3.6))
        q.box('c', (40, .4, 8), (0, 46, 3.6))
        scene_obj(sc, 'cw', q, conc)
        q = Prop('w')
        q.box('w', (40, 52, .02), (0, 20, 4.6), bevel=0)
        scene_obj(sc, 'water', q, water)
        q = Prop('g')
        q.box('g', (40, 1.4, .15), (0, -1.2, 5.3), bevel=.01)
        for k in range(-18, 19, 2):
            q.box('g', (.06, .06, 1.0), (k, -.6, 5.8), bevel=0)
        q.box('g', (40, .06, .06), (0, -.6, 6.3), bevel=0)
        scene_obj(sc, 'gal', q, paint_)
        for k, (x, y) in enumerate(((-8, 3), (0, 9), (8, 3), (-4, 20), (6, 26), (0, 36))):
            q = Prop('lamp')
            q.cyl('l', .18, .3, (x, y, 6.3), seg=12)
            scene_obj(sc, 'lamp%d' % k, q, lamp)
            light((x, y, 6.0), 900 if y < 20 else 1400, .4)
        cam.location = (-2.5, -2.0, 6.0)
        cam.data.lens = 24
        d = Vector((1.5, 22, 4.2)) - cam.location
    elif which == 'B':   # the high lift pump hall, new paint: three split-case pumps
        q = Prop('x')
        q.box('c', (30, 22, .2), (0, 6, -.1), bevel=0)
        q.box('c', (30, .4, 12), (0, 17, 6))
        q.box('c', (.4, 22, 12), (-15, 6, 6))
        q.box('c', (30, 22, .3), (0, 6, 12.1))
        scene_obj(sc, 'hall', q, wall)
        win = Prop('win')
        for k in range(-3, 4):
            win.box('w', (2.2, .1, 4.2), (k * 4.2, 16.75, 7.0), bevel=0)
            for m_ in range(1, 4):
                win.box('w', (2.2, .12, .05), (k * 4.2, 16.7, 4.9 + m_ * 1.05), bevel=0)
        scene_obj(sc, 'win', win, scene_mat('pwin', (1, 1, 1), .5, 0, 6))
        for k in range(3):
            y = 2.5 + k * 4.2
            m = Prop('pump')
            m.box('s', (5.6, 1.6, .35), (0, y, .175), bevel=.03)
            m.cyl('s', .75, 1.8, (-1.2, y, 1.15), axis='X', seg=28, bevel=.05)
            m.box('s', (1.9, 1.75, .14), (-1.2, y, 1.15), bevel=.03)
            m.cyl('s', .45, 1.4, (-1.2, y, 2.2), seg=20)
            m.cyl('s', .6, .1, (-1.2, y, 2.9), seg=20)
            m.cyl('s', .62, 2.2, (1.5, y, 1.05), axis='X', seg=28, bevel=.06)
            for f in range(10):
                m.box('s', (2.0, .08, 1.45), (1.5, y, 1.05), rot=(f * math.pi / 10, 0, 0), bevel=0)
            m.box('s', (.7, .9, .9), (.1, y, 1.05), bevel=.05)
            m.cyl('s', .45, 5, (-1.2, y, 5.4), seg=20)
            scene_obj(sc, 'pump%d' % k, m, paint_)
        crane = Prop('cr')
        crane.box('s', (30, .5, .7), (0, 6, 10.6), bevel=.02)
        scene_obj(sc, 'crane', crane, steel)
        light((-4, 4, 10), 2500, 1.5)
        light((6, 9, 10), 2000, 1.5)
        light((0, 14, 7), 800, 3)
        cam.location = (11, -6.5, 5.0)
        cam.data.lens = 26
        d = Vector((-3.5, 8, 1.0)) - cam.location
    else:                # two outlet penstock handwheels on the gallery, the water below
        q = Prop('x')
        q.box('c', (12, 3, .25), (0, 0, -.125), bevel=.02)
        q.box('c', (12, .4, 8), (0, 1.7, 3))
        scene_obj(sc, 'deck', q, conc)
        q = Prop('w')
        q.box('w', (14, 10, .02), (0, -6, -2.0), bevel=0)
        scene_obj(sc, 'water', q, water)
        rail = Prop('r')
        for x in range(-6, 7, 2):
            rail.cyl('s', .03, 1.1, (x, -1.4, .55), seg=10)
        rail.cyl('s', .028, 12, (0, -1.4, 1.1), axis='X', seg=10)
        rail.cyl('s', .028, 12, (0, -1.4, .6), axis='X', seg=10)
        scene_obj(sc, 'rail', rail, paint_)
        for k, x in enumerate((-1.6, 1.6)):
            hw = Prop('hw')
            hw.box('s', (.5, .5, .1), (x, 0, .05), bevel=.02)
            hw.lathe('s', [(.22, .1), (.14, .3), (.11, .9), (.16, .95), (.16, 1.0), (0, 1.0)], (x, 0, 0), seg=20)
            hw.cyl('s', .04, .5, (x, 0, 1.25), seg=10)
            hw.torus('s', .55, .045, (x, 0, 1.45), seg=40, side=10)
            for a in range(5):
                an = a / 5 * TAU
                hw.sweep('s', [(x, 0, 1.45), (x + math.cos(an) * .53, math.sin(an) * .53, 1.45)], .025, seg=8)
            hw.cyl('s', .09, .12, (x, 0, 1.45), seg=14)
            scene_obj(sc, 'hw%d' % k, hw, paint_)
        lp = Prop('lp')
        lp.cyl('l', .15, .2, (0, 1.3, 3.0), seg=12)
        scene_obj(sc, 'lamp', lp, lamp)
        light((0, 1.0, 3.0), 700, .3)
        light((-4, -3, 4), 250, 2)
        cam.location = (2.3, -4.2, 2.3)
        cam.data.lens = 32
        d = Vector((-.6, .6, 1.0)) - cam.location
    cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True, scene=sc.name)
    bpy.data.scenes.remove(sc)
    return from_file(path)[..., :3]


def photo_image(which):
    """Silver gelatin print: toned grey scale, film grain, soft focus at the corners, a slight lens
    vignette, scratches and a white border; B has mould blooming in from the top right."""
    raw = photo_scene(which)
    h, w = raw.shape[:2]
    seed = {'A': 11, 'B': 12, 'C': 13}[which]
    g = raw @ np.array([.3, .59, .11])
    lo_, hi_ = np.percentile(g, 1.0), np.percentile(g, 99.6)
    g = np.clip((g - lo_) / max(hi_ - lo_, 1e-6), 0, 1) ** 1.1
    yy, xx = np.mgrid[0:h, 0:w]
    rad = ((xx - w / 2) / (w / 2)) ** 2 + ((yy - h / 2) / (h / 2)) ** 2
    soft = np.clip(rad - .45, 0, 1)
    g = g * (1 - soft) + blur(g, 2.2) * soft
    g = np.clip(g + .6 * (g - blur(g, 1.4)), 0, 1)
    g = .06 + .84 * g
    rng = np.random.default_rng(seed)
    g += (rng.random((h, w)) - .5) * .05 * (1 - g * .5)
    g += (fnoise(h, w, .15, seed) - .5) * .03
    g *= .95 + .05 * fnoise(h, w, 2.8, seed + 1)
    g *= 1 - .24 * rad ** 1.5
    c = np.stack([g * .93 + .045, g * .95 + .035, g * .9 + .02], -1)
    sc_ = np.zeros((h, w))
    for _ in range(7):
        x0, y0, ln, a = rng.uniform(0, w), rng.uniform(0, h), rng.uniform(20, 140), rng.uniform(0, TAU)
        draw_line(sc_, (x0, y0), (x0 + math.cos(a) * ln, y0 + math.sin(a) * ln), rng.uniform(.6, 1.1), rng.uniform(.2, .5))
    c = c * (1 - sc_[..., None] * .4) + sc_[..., None] * .4 * np.array([.92, .93, .9])
    if which == 'B':
        cx, cy = w * .82, h * .2
        d = np.hypot(xx - cx, (yy - cy) * 1.2) / (w * .09) + (fnoise(h, w, 1.6, seed + 5) - .5) * .8
        core = sm(1 - d, 0, .4)
        halo = sm(1.5 - d, 0, .7) - core
        c = c * (1 - core[..., None] * np.array([.3, .45, .6])) * (1 - halo[..., None] * np.array([.04, .1, .18]))
    b = int(w * .04)
    border = np.zeros((h, w), bool)
    border[:b] = border[-b:] = True
    border[:, :b] = border[:, -b:] = True
    pap = paper(h, w, seed + 9, (.9, .89, .84), .3)
    c[border] = pap[border]
    return to_bpy('photo_%s' % which, np.clip(c, 0, 1), 'sRGB')


def mount_image(which):
    """Backing card behind the window: pencilled caption under the print."""
    w, h = 1400, 1080
    c = paper(h, w, 70 + ord(which), (.82, .79, .68), .5)
    cov = raster(w, h, [(PH_CAPTION[which], w * .5, h * .905, 40, HANDF, -.6, 'CENTER')])
    return to_bpy('mount_%s' % which, ink(c, cov * .7, (.28, .28, .29), .8), 'sRGB')


def under_glass(nb, col, rr, met, h):
    """Picture glass faked on the opaque surfaces behind it: a low roughness sheen broken by
    smudges and dust settled along the bottom."""
    x, y, z = nb.xyz()
    sm_ = nb.smooth(nb.noise(5, 4, .6, seed=6.6), .45, .72)
    dust = nb.mul(nb.smooth(z, -.12, -.25), .6)
    g = nb.math('MINIMUM', nb.add(nb.mul(sm_, .6), dust), 1.0)
    rr = nb.mixf(g, .1, .42)
    col = nb.mixc(nb.mul(dust, .25), col, (.5, .48, .44))
    return col, rr, met, h


def ph_print(nb, im):
    col, rr, met, h = imagesurf(nb, im, rough=.4, grime=.1, h_amt=.004)
    return under_glass(nb, col, rr, met, h)


def ph_mat(nb, im=None):
    if im is not None:
        col, rr, met, h = imagesurf(nb, im, rough=.8, grime=.2, h_amt=.004)
    else:
        n = nb.noise(30, 4, .6, seed=2.4)
        col = nb.mixc(n, (.58, .55, .47), (.64, .61, .52))
        col = nb.mixc(nb.mul(nb.sub(1.0, nb.ao(.01)), .5), col, (.35, .32, .26))
        rr, met, h = .8, 0.0, nb.mul(n, .01)
    return under_glass(nb, col, rr, met, h)


def photo_surfaces(which):
    def fn():
        return {'PhPhoto' + which: (ph_print, dict(im=photo_image(which))),
                'PhMount' + which: (ph_mat, dict(im=mount_image(which))),
                'PhMat': (ph_mat, {}), 'PhMatCore': (flat, dict(c=(.82, .8, .74), rough=.6)),
                'PhFrame': (woodblack, {}), 'PhBack': (flat, dict(c=(.2, .15, .1))),
                'PhBrass': (metal, dict(base=(.55, .42, .22), rough=.3, tarnish=.9, grime=.7)),
                'PhWire': (metal, dict(base=(.45, .43, .4), rough=.4, tarnish=.6))}
    fn.__name__ = 'photo_surfaces_' + which
    return fn


def photo_frame(which):
    """Framed works photograph: stepped black moulding over oak with mitred corners, bevel-cut mount, the
    print float-mounted on its backing card with a pencilled caption, glass sheen faked in the maps.
    Hangs on a wire from a brass picture hook, leaning out 1.5 degrees at the top."""
    p = Prop('PhotoFrame_' + which, 'wall', texture_set='PhotoFrame_' + which, density_class='furniture')
    p.tri_limit = 6000
    W, H = PH_W, PH_H
    prof = [(0, 0), (0, -.022), (.004, -.028), (.014, -.031), (.026, -.029), (.036, -.024), (.045, -.021),
            (.045, -.018), (.035, -.018), (.035, -.002), (.03, 0)]
    rect_frame(p, 'PhFrame', W, H, prof)
    mw, mh = W - .072, H - .072
    p.box('PhMount' + which, (mw, .003, mh), (0, -.0045, 0), bevel=.0005, seg=1, front_surf='PhMount' + which,
          cull=((0, 1, 0),))
    p.box('PhBack', (W - .004, .003, H - .004), (0, -.0015, 0), bevel=0, cull=((0, -1, 0),))
    # Mount with a 45 degree bevel-cut window; the white core shows on the bevel.
    ww, wh, t = .53, .41, .002
    yf = -.0165
    outer, _ = rr_ring(0, 0, mw, mh, .002, 3, yf)
    _, wr = rect_profile(p, 'PhMatCore', 0, 0, ww, wh, .0035, [(0, 0), (t, t)], y0=yf, inner=True)
    b = p.bm()
    oring = [b.verts.new(q) for q in outer]
    bridge_rings(p, 'PhMat', oring, wr[0])
    # The print, float-mounted, cockled a little.
    pw, ph_ = .47, .3525
    lift = .0035 if which != 'B' else .0055

    def bend(x, z):
        d = math.hypot(x - pw / 2, z - ph_ / 2)
        return -lift * max(0.0, 1 - d / .14) ** 1.6 - .0004
    p.quad('PhPhoto' + which, pw, ph_, (0, -.0062, .012), grid=(12, 9), bend=bend)
    # Lean the whole frame out at the top, pivoting on its bottom back edge.
    bmesh.ops.rotate(b, verts=list(b.verts), cent=(0, 0, -H / 2), matrix=Matrix.Rotation(PH_TILT, 3, 'X'))
    # Brass hook on the wall, wire to two screw eyes on the frame back.
    hz = H / 2 + .065
    p.box('PhBrass', (.014, .0015, .026), (0, -.00075, hz + .008), bevel=.0005, seg=1)
    p.cyl('PhBrass', .0022, .004, (0, -.0035, hz + .014), axis='Y', seg=8, bevel=.0006)
    p.sweep('PhBrass', [(0, -.0015, hz - .004), (0, -.006, hz - .006), (0, -.0085, hz - .001), (0, -.0075, hz + .004)],
            .0011, seg=6, caps=True)
    def back_y(z):
        return -(z + H / 2) * math.sin(PH_TILT) + .0035
    for sx in (-1, 1):
        ez = .16
        p.torus('PhBrass', .0035, .0008, (sx * .3, back_y(ez), ez), axis='Z', seg=10, side=4)
    p.sweep('PhWire', [(-.3, back_y(.16), .16), (-.12, back_y(.16) + .0008, .26), (0, -.0068, hz - .004),
                       (.12, back_y(.16) + .0008, .26), (.3, back_y(.16), .16)], .0007, seg=5, caps=True)
    p.notes[''] = ('Wall prop, origin at the wall behind the frame centre, as R50 L2_PhotoFrame_%s. The frame leans '
                   '1.5 degrees out at the top on its wire, so it is deeper than R50 (about 0.16 studs). '
                   'No glass part: the picture glass is faked as a low roughness sheen in the maps.' % which)
    p.views = [(-14, 6), (-52, 12), (46, 8)]
    p.detail = ((-.12, -.01, .06), .3, -16, 6)
    return p


def photo_frame_a():
    return photo_frame('A')


def photo_frame_b():
    return photo_frame('B')


def photo_frame_c():
    return photo_frame('C')


# ====================================================================== 8. fluorescent fitting
FL_L = 1.32


def fl_enamel(nb):
    """Cream stove enamel: dust on every upward face, fly specks, nicotine yellowing, chips at the ends."""
    col, rr, met, h = paint(nb, (.62, .58, .47), under=(.34, .33, .3), bare=(.36, .35, .33), rough=.38, chips=.3,
                            rust=.15, grime=.55, chip_scale=12)
    up = nb.smooth(nb.nrm()[2], .2, .7)
    dust = nb.mul(up, nb.smooth(nb.noise(30, 5, .6, seed=4.4), .25, .6, .5, 1.0))
    col = nb.mixc(dust, col, (.40, .37, .31))
    rr = nb.mixf(dust, rr, .9)
    specks = nb.mul(nb.smooth(nb.vor(220, 'F1', 'Distance'), .05, .02), nb.smooth(nb.noise(5, 3, .5, seed=9.1), .55, .7))
    col = nb.mixc(specks, col, (.08, .06, .03))
    return col, rr, met, h


def fl_diffuser(nb):
    """Prismatic wraparound acrylic gone yellow: fine lengthwise prisms in the normal map, dust lying on
    the shoulders, dead flies in the bottom trough."""
    col, rr, met, h = diffuser(nb)
    x, y, z = nb.xyz()
    pr = nb.math('ABSOLUTE', nb.math('SINE', nb.mul(y, TAU / .004)))
    h = nb.add(nb.mul(pr, .08), nb.mul(h, .3))
    up = nb.smooth(nb.nrm()[2], .2, .7)
    shoulder = nb.mul(up, nb.smooth(z, -.07, -.05))
    dust = nb.mul(shoulder, nb.smooth(nb.noise(25, 5, .6, seed=2.6), .2, .55, .4, 1.0))
    col = nb.mixc(dust, col, (.45, .41, .33))
    rr = nb.mixf(dust, rr, .9)
    return col, rr, met, h


def fl_surfaces():
    return {'FlBody': (fl_enamel, {}), 'FlEnd': (fl_enamel, {}),
            'FlSteel': (metal, dict(base=(.5, .5, .49), rough=.4, tarnish=.7, rust=.2, grime=.8)),
            'FlHolder': (ic_bakelite, {}), 'FlDiffuser': (fl_diffuser, {}),
            'FlTube': (tube, dict(half_len=.6)), 'FlTubeClean': (tube, dict(half_len=.6, black_end=False)),
            'FlCap': (metal, dict(base=(.62, .62, .6), rough=.3, tarnish=.6))}


def fluoro():
    """1960s twin 5 ft batten: pressed steel gear tray in cream stove enamel, end plates with screwed
    diffuser clips, push-in lampholders, a yellowed prismatic wraparound diffuser and two T12 tubes."""
    p = Prop('FluoroFitting', 'ceiling', texture_set='FluoroFitting', density_class='machine')
    p.tri_limit = 6000
    L = FL_L
    sec = chamfer([(-.135, 0), (.135, 0), (.135, -.036), (.131, -.04), (.06, -.04), (.055, -.046), (-.055, -.046),
                   (-.06, -.04), (-.131, -.04), (-.135, -.036)], .002)
    p.sweep('FlBody', [(-L / 2, 0, 0), (L / 2, 0, 0)], prof=prof_yz_alongX(sec), caps=True)
    end = [(-.135, -.034), (-.135, -.105), (-.108, -.137), (.108, -.137), (.135, -.105), (.135, -.034)]
    for sx in (-1, 1):
        p.sweep('FlEnd', [(sx * (L / 2 - .002), 0, 0), (sx * (L / 2 + .004), 0, 0)],
                prof=prof_yz_alongX(chamfer(end, .006)), caps=True)
        inset = [(y_ * .86, -.034 + (z_ + .034) * .88) for y_, z_ in end]
        p.sweep('FlEnd', [(sx * (L / 2 + .0035), 0, 0), (sx * (L / 2 + .0055), 0, 0)],
                prof=prof_yz_alongX(chamfer(inset, .008)), caps=True)
        for sy in (-.085, .085):
            p.screw('FlSteel', (sx * (L / 2 + .0055), sy, -.05), (sx, 0, 0), r=.0045)
        p.box('FlSteel', (.005, .03, .022), (sx * (L / 2 + .0035), 0, -.124), bevel=.001, seg=1)
        p.screw('FlSteel', (sx * (L / 2 + .006), 0, -.12), (sx, 0, 0), r=.004)
        for sy in (-.04, .04):
            p.box('FlHolder', (.036, .032, .04), (sx * (L / 2 - .022), sy, -.075), bevel=.004, seg=1)
    for x in (-.45, .45):
        p.lathe('FlSteel', [(.009, 0), (.0088, -.0015), (.007, -.0028), (0, -.0032)], (x, 0, -.046), seg=12)
    p.part('_Diffuser', 'Yellowed prismatic wraparound diffuser. Transparency about 0.3, or Neon/emissive when lit.')
    shell = [(-.133, -.036), (-.133, -.104), (-.107, -.135), (.107, -.135), (.133, -.104), (.133, -.036),
             (.130, -.036), (.130, -.103), (.106, -.132), (-.106, -.132), (-.130, -.103), (-.130, -.036)]
    p.sweep('FlDiffuser', [(-L / 2 + .003, 0, 0), (L / 2 - .003, 0, 0)], prof=prof_yz_alongX(shell), caps=True)
    p.part('_Tube', 'Two T12 tubes; the +X end of one is blackened. Neon or emissive when lit.')
    for k, sy in enumerate((-.04, .04)):
        p.cyl('FlTube' if k == 0 else 'FlTubeClean', .019, 1.2, (0, sy, -.075), axis='X', seg=16, bevel=.004)
        for sx in (-1, 1):
            p.cyl('FlCap', .0195, .02, (sx * .61, sy, -.075), axis='X', seg=16, bevel=.002)
    p.main()
    p.notes[''] = ('Ceiling prop, origin at the top centre, light from below (Roblox -Y), as R50 Fluoro. Put the '
                   'SurfaceLight (Face Bottom) or a SpotLight pointing down on a part at the diffuser bottom: '
                   'Blender Z -0.135 m = Roblox Y -0.45 studs, 4.3 x 0.7 studs.')
    p.views = [(-25, -12), (-62, -24), (35, -6)]
    p.detail = ((.6, 0, -.08), .3, -30, -10)
    return p


# ====================================================================== kit
SURF_W = {'PlqField': 1.35, 'PlqLetters': 1.2, 'PlqBack': .1, 'PlqRim': 1.06, 'PlqEdge': 1.06, 'PlqRose': 1.06,
          'PhPhotoA': 2.6, 'PhPhotoB': 2.6, 'PhPhotoC': 2.6, 'PhMountA': 1.4, 'PhMountB': 1.4, 'PhMountC': 1.4,
          'PhMatCore': 1.2, 'PhBack': .1, 'PhWire': 1.0, 'FlTube': .8, 'FlTubeClean': .8, 'FlHolder': .8,
          'NbRota': 3.0, 'NbMemo': 3.6, 'NbSafety': 2.6, 'NbPhones': 2.8, 'NbStock': .3, 'NbScrap': .6,
          'NbBack': .1, 'NbBrass': 1.2,
          'BenchUnder': .4, 'BenchEnd': 1.2,
          'CabVoid': .06, 'CabInner': .22, 'CabBack': .12, 'CabPlinth': .6, 'Cards': 3.4, 'Manila': .7,
          'FileGreen': .7, 'CabFront': 1.12, 'CabPocket': .7,
          'TabClear': 1.0, 'TabRed': 1.0, 'TabBlue': 1.0}

BUILDERS = [(filing_cabinet, cabinet_surfaces), (bench, bench_surfaces), (intercom_post, ic_surfaces),
            (extinguisher, ext_surfaces), (ext_bracket, ext_surfaces), (notice_board, nb_surfaces),
            (plaque, plaque_surfaces), (photo_frame_a, photo_surfaces('A')), (photo_frame_b, photo_surfaces('B')),
            (photo_frame_c, photo_surfaces('C')), (fluoro, fl_surfaces)]


def main():
    builders = BUILDERS
    if '--only' in ARGS:
        wanted = ARGS[ARGS.index('--only') + 1].split(',')
        builders = [b for b in builders if b[0].__name__ in wanted or
                    ''.join(w.title() for w in b[0].__name__.split('_')) in wanted]
    props = []
    for build, _ in builders:
        r = build()
        props.extend(r if isinstance(r, list) else [r])
    if '--tris' in ARGS:
        # Report triangles per prop and surface, then stop (no budget check, no render).
        for pr in props:
            for suf, bm_ in pr.parts.items():
                cnt = {}
                for f in bm_.faces:
                    k = pr.slots[suf][f.material_index]
                    cnt[k] = cnt.get(k, 0) + len(f.verts) - 2
                log(pr.name + suf, sum(cnt.values()), sorted(cnt.items(), key=lambda kv: -kv[1]))
        return None
    if '--review-only' in ARGS:
        return review_export('F2_Room1_HQ_C', props)
    names = {s for p in props for slots in p.slots.values() for s in slots}
    if '--shape' in ARGS:
        specs = shape_specs(names)
    else:
        specs, done = {}, set()
        for _, surf in builders:
            if surf not in done:
                done.add(surf)
                specs.update(surf())
    run_kit('F2_Room1_HQ_C', props, specs)


if not os.environ.get('BW_NOMAIN'):
    main()
