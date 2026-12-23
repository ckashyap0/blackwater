# kit-requires: yard_car.py
# kit-requires: yard_truck.py
# kit-requires: yard_lamps.py
# kit-requires: yard_walls.py
# kit-requires: yard_tanks.py
"""R55 yard ground: tileable surfaces, road furniture and stair parts. Studs, car axes.

Tile_Asphalt / Tile_Slab / Tile_Gravel: flat 16 x 16 sheets that only exist to bake a surface. ground_tiles.py makes them repeat, they become MaterialVariants.
Kerb: 6 long along X, .6 wide, top at y .4. Manhole radius 1.35 and Gully 2 x 1.5 lie on y 0. Patch_A 7 x 4 and Patch_B 4 x 9 are repairs .03 high.
Line_Dash: 5 long along Z, .32 wide. Line_Long: 8 long along Z. Both .02 high.
Stair_Tread 3 x 1.05, top at y 0, nosing toward -Z. Stair_Stringer 8 long along Z, .9 high, centred, flanges toward +X.
Deck_Grate: 4 x 4 floor panel, top at y 0. Valve_Post: pedestal with handwheel, 2.75 tall.
"""


def gnew(name): return Car(name, 'floor', texture_set='Yard'+name.replace('_', '') if name.startswith('Tile') else 'YardGround', density_class='machine')


def tile(name, surf):
    p = gnew(name); p.quadgrid(surf, [[(x, 0, z) for x in np.linspace(8, -8, 3)] for z in np.linspace(-8, 8, 3)]); p.views = [(-30, 60)]; p.detail = (V(0, 0, 0), 5, -30, 50); return p


def kerb():
    p = gnew('Kerb')
    for i in range(2): p.extrude_x('GroundKerb', [(-.3, -.1), (-.3, .3), (-.2, .4), (.3, .4), (.3, -.1)], -3+3*i+.015, 3*i-.015)
    p.views = [(-30, 25)]; p.detail = (V(0, .3, 0), 1.6, -30, 25); return p


def manhole():
    p = gnew('Manhole'); s = 'GroundIron'; up(p, 'GroundKerb', [(1.75, -.05), (1.75, .015), (1.36, .02), (1.36, -.05)], seg=28); up(p, s, [(1.35, -.05), (1.35, .04), (1.22, .04), (1.2, .0), (1.17, .0), (1.15, .035), (0, .035)], seg=28)
    for r in (.25, .5, .75, 1.0):                                                           # raised studs in rings
        n = int(r*22)
        for i in range(n): t = TAU*(i+.5*(int(r*4) % 2))/n; p.bx(s, (r*math.cos(t)-.045, .03, r*math.sin(t)-.045), (r*math.cos(t)+.045, .062, r*math.sin(t)+.045), .008, 1)
    for a in (-1, 1): p.bx('TankDark', (a*.9-.1, .03, -.05), (a*.9+.1, .038, .05), .002, 1)
    p.views = [(-30, 40)]; p.detail = (V(0, 0, 0), 1.8, -30, 40); return p


def gully():
    p = gnew('Gully'); s = 'GroundIron'
    for q in ((-1, -.75, 1, -.62), (-1, .62, 1, .75), (-1, -.75, -.87, .75), (.87, -.75, 1, .75), (-.05, -.7, .05, .7)): p.bx(s, (q[0], -.05, q[1]), (q[2], .04, q[3]), .01, 1)
    for x in np.linspace(-.8, .8, 13): p.bx(s, (x-.03, -.05, -.66), (x+.03, .03, .66), .006, 1)
    p.bx('TankDark', (-.9, -.06, -.66), (.9, -.045, .66), .002, 1); p.views = [(-30, 40)]; p.detail = (V(0, 0, 0), 1.4, -30, 40); return p


def patch(name, w, l, seed):
    """An uneven square-cut repair with a sealed edge."""
    p = gnew(name); rnd = np.random.default_rng(seed); pts = []
    for a, b in (((-w/2, -l/2), (w/2, -l/2)), ((w/2, -l/2), (w/2, l/2)), ((w/2, l/2), (-w/2, l/2)), ((-w/2, l/2), (-w/2, -l/2))):
        for i in range(5): t = i/5; pts.append((a[0]+(b[0]-a[0])*t+rnd.uniform(-.12, .12), a[1]+(b[1]-a[1])*t+rnd.uniform(-.12, .12)))
    ring = lambda k, y: [(x*k, y, z*k) for x, z in pts+pts[:1]]
    p.quadgrid('GroundPatch', [ring(1.0, -.01), ring(.985, .03), ring(.62, .034), ring(.3, .034), ring(.02, .034)]); p.views = [(-30, 45)]; p.detail = (V(0, 0, -l/2+.6), 2.4, -30, 40); return p


def line(name, l):
    p = gnew(name); p.bx('GroundLine', (-.16, -.01, -l/2), (.16, .02, l/2), .004, 1); p.views = [(-60, 40)]; p.detail = (V(0, 0, 0), 1.2, -60, 40); return p


def tread():
    p = gnew('Stair_Tread'); s = 'TankFrame'; p.bx('TankGrate', (-1.42, -.14, -.42), (1.42, -.01, .5), .004, 1); p.bx('RailNose', (-1.46, -.16, -.525), (1.46, 0, -.42), .012, 1); p.bx(s, (-1.46, -.16, .5), (1.46, -.0, .55), .006, 1)
    for x in (-1, 1): p.bx(s, (min(x*1.42, x*1.5), -.42, -.42), (max(x*1.42, x*1.5), -.0, .5), .008, 1)
    p.views = [(-30, 30)]; p.detail = (V(1, 0, -.4), 1.2, -30, 30); return p


def stringer():
    p = gnew('Stair_Stringer'); s = 'TankFrame'; p.strip(s, [(0, 0, 4), (0, 0, -4)], [(a, -b) for a, b in ((-.05, -.45), (.25, -.45), (.25, -.39), (.01, -.37), (.01, .37), (.25, .39), (.25, .45), (-.05, .45))], (0, 1, 0), caps=True)
    p.views = [(-60, 10), (60, 10)]; p.detail = (V(0, 0, 0), 1.6, -60, 14); return p


def deck():
    p = gnew('Deck_Grate'); s = 'TankFrame'; p.bx('TankGrate', (-1.93, -.13, -1.93), (1.93, -.01, 1.93), .004, 1)
    for q in ((-2, -2, 2, -1.93), (-2, 1.93, 2, 2), (-2, -1.93, -1.93, 1.93), (1.93, -1.93, 2, 1.93)): p.bx(s, (q[0]+.004, -.22, q[1]+.004), (q[2]-.004, 0, q[3]-.004), .008, 1)
    p.bx(s, (-1.93, -.34, -.05), (1.93, -.13, .05), .008, 1); p.views = [(-30, 30)]; p.detail = (V(1, 0, -1), 1.4, -30, 30); return p


def valve_post():
    p = gnew('Valve_Post'); s = 'GroundIron'; up(p, s, [(.5, 0), (.5, .12), (.26, .2), (.2, .5), (.17, 1.7), (.27, 1.8), (.3, 2.0), (.27, 2.25), (.14, 2.32), (.14, 2.6), (0, 2.75)], seg=16)
    for i in range(4): t = TAU*(i+.5)/4; up(p, 'TankBolt', [(.055, .12), (.055, .2), (0, .2)], at=(.4*math.cos(t), 0, .4*math.sin(t)), seg=6, facet=True)
    p.rod('ValveRed', [(.78*math.cos(t), 2.5, .78*math.sin(t)) for t in np.linspace(0, TAU, 22, endpoint=False)], .06, 7, closed=True)
    for i in range(5): t = TAU*i/5; p.rod('ValveRed', [(.1*math.cos(t), 2.45, .1*math.sin(t)), (.76*math.cos(t), 2.5, .76*math.sin(t))], .045, 6)
    p.bx('TankScale', (-.13, 1.86, -.33), (.13, 2.16, -.28), .006, 1); p.views = [(-30, 12)]; p.detail = (V(0, 2.2, 0), 1.2, -30, 16); return p


# ------------------------------------------------------------------ surfaces
def asphalt(nb, tone=1.0, patch=False):
    """Worn tarmac: stones showing through dark binder, a few hairline cracks, old oil and tyre polish."""
    n, k, f = nb.noise(1.1, 7, .68, seed=121), nb.noise(9, 7, .7, seed=122), nb.noise(90, 4, .6, seed=123); st = nb.vor(78, 'F1', 'Distance'); sc = nb.n('ShaderNodeHueSaturation', 'Color', Saturation=.12, Value=.16, Color=nb.vor(78, 'F1', 'Color'))
    stone = nb.smooth(nb.add(st, nb.mul(nb.sub(k, .5), .25)), .42, .22); col = nb.mixc(k, [c*tone for c in (.022, .022, .021)], [c*tone for c in (.045, .044, .041)]); col = nb.mixc(nb.mul(stone, .5), col, nb.mixc(.5, (.062, .060, .055), sc))
    col = nb.mixc(nb.smooth(n, .48, .74, 0, .45), col, (.075, .070, .060)); oil = nb.smooth(nb.noise(1.9, 6, .62, seed=126), .64, .74, 0, .75); col = nb.mixc(oil, col, (.012, .012, .012)); h = nb.add(nb.mul(stone, .35), nb.add(nb.mul(f, .12), nb.mul(n, .1)))
    if not patch:
        ck = nb.mul(nb.smooth(nb.vor(.75, 'DISTANCE_TO_EDGE', 'Distance'), .008, .0025), nb.smooth(nb.noise(1.3, 4, .6, seed=127), .52, .60)); col = nb.mixc(nb.mul(ck, .85), col, (.009, .009, .008)); h = nb.add(h, nb.mul(ck, -.9))
    return col, nb.mixf(oil, .9, .42), 0.0, h


def slabs(nb):
    """Cast yard concrete in 8 stud bays: open joints with dirt and moss, tyre marks, stains, broken corners."""
    x, y, z = nb.xyz(); X, Y = nb.add(nb.math('DIVIDE', x, STUD), 24.0), nb.add(nb.math('DIVIDE', y, STUD), 24.0); n, k, f = nb.noise(1.6, 7, .68, seed=131), nb.noise(14, 7, .7, seed=132), nb.noise(150, 4, .6, seed=133)
    a, b = nb.math('FLOOR', nb.math('DIVIDE', X, 8.0)), nb.math('FLOOR', nb.math('DIVIDE', Y, 8.0)); tone = nb.n('ShaderNodeTexWhiteNoise', 'Value', Vector=nb.n('ShaderNodeCombineXYZ', X=nb.math('MODULO', a, 2.0), Y=nb.math('MODULO', b, 2.0), Z=4.0))
    col = nb.mixc(nb.add(nb.mul(n, .6), nb.mul(k, .4)), (.085, .083, .074), (.175, .170, .150)); col = nb.mixc(nb.mul(tone, .35), col, (.075, .072, .062)); pit = nb.smooth(nb.vor(46, 'F1', 'Distance'), .13, .07); col = nb.mixc(nb.mul(pit, .5), col, (.045, .042, .036))
    d = nb.math('MINIMUM', nb.mul(nb.math('PINGPONG', nb.math('DIVIDE', X, 8.0), .5), 8.0), nb.mul(nb.math('PINGPONG', nb.math('DIVIDE', Y, 8.0), .5), 8.0)); dd = nb.add(d, nb.mul(nb.sub(k, .5), .10)); j = nb.smooth(dd, .075, .045); dirt = nb.smooth(nb.add(d, nb.mul(nb.sub(k, .5), 1.1)), .5, .0)
    col = nb.mixc(nb.mul(dirt, .6), col, (.050, .050, .034)); col = nb.mixc(j, col, nb.mixc(k, (.020, .022, .014), (.050, .056, .026))); st = nb.smooth(nb.noise(2.3, 7, .7, seed=136), .56, .74, 0, .7); col = nb.mixc(st, col, (.050, .043, .034))
    return col, nb.mixf(st, .92, .7), 0.0, nb.add(nb.add(nb.mul(k, .12), nb.mul(f, .14)), nb.add(nb.mul(pit, -.25), nb.mul(j, -1.1)))


def gravel(nb):
    """Trodden hardcore: crushed stone pressed into mud, bare muddy lanes, scraps of moss."""
    n, k, f = nb.noise(3.1, 7, .7, seed=141), nb.noise(9, 7, .7, seed=142), nb.noise(100, 5, .62, seed=143)
    def stones(d, sat, val, base, lo, hi):                                                     # angular chips: cells with dark gaps, each its own grey and height
        e = nb.add(nb.vor(d, 'DISTANCE_TO_EDGE', 'Distance'), nb.mul(nb.sub(nb.noise(d*3.1, 4, .6, seed=int(d)), .5), .10)); c = nb.vor(d, 'F1', 'Color'); up = nb.n('ShaderNodeRGBToBW', 'Val', Color=c)
        return nb.smooth(e, lo, hi), nb.mixc(.5, base, nb.n('ShaderNodeHueSaturation', 'Color', Saturation=sat, Value=val, Color=c)), up
    A, ca, ua = stones(21, .10, .26, (.120, .112, .098), .03, .13); B, cb, ub = stones(47, .10, .20, (.090, .083, .071), .04, .16)
    big = nb.smooth(ua, .44, .52); lane = nb.smooth(nb.add(n, nb.mul(nb.sub(k, .5), .5)), .54, .68, 0, .8)          # only some of the large cells are stones, chippings fill between
    s1 = nb.mul(nb.mul(A, big), nb.sub(1.0, lane)); s2 = nb.mul(B, nb.sub(1.0, lane)); mud = nb.mixc(k, (.028, .024, .018), (.058, .049, .037))
    col = nb.mixc(nb.mul(s2, .85), mud, cb); col = nb.mixc(s1, col, ca); col = nb.mixc(nb.smooth(nb.noise(5.5, 7, .72, seed=147), .64, .76, 0, .45), col, (.036, .042, .021))
    return nb.mixc(nb.mul(f, .22), col, (.03, .026, .02)), nb.mixf(nb.mul(lane, nb.smooth(k, .5, .35)), .93, .6), 0.0, nb.add(nb.add(nb.mul(s1, nb.add(.5, nb.mul(ua, .6))), nb.mul(s2, nb.add(.2, nb.mul(ub, .3)))), nb.mul(f, .12))


def roadline(nb):
    """Thermoplastic line worn through to the tarmac."""
    col, r, m, h = asphalt(nb, 1.0, True); n, k = nb.noise(5, 7, .72, seed=151), nb.noise(38, 7, .74, seed=152); on = nb.smooth(nb.add(nb.mul(n, .5), nb.mul(k, .5)), .53, .49); paint = nb.mixc(k, (.26, .25, .215), (.43, .42, .37))
    return nb.mixc(nb.mul(on, .93), col, paint), nb.mixf(on, r, .7), 0.0, nb.add(h, nb.mul(on, .12))


def ground_specs():
    d = tank_specs(); keep = {k: d[k] for k in ('TankFrame', 'TankGrate', 'TankDark', 'TankBolt', 'TankScale')}
    return {**keep, 'GroundAsphalt': (asphalt, {}), 'GroundPatch': (asphalt, dict(tone=.62, patch=True)), 'GroundSlab': (slabs, {}), 'GroundGravel': (gravel, {}), 'GroundLine': (roadline, {}),
            'GroundKerb': (cement, dict(lo=(.10, .098, .086), hi=(.20, .194, .170), stain=.7)), 'ValveRed': (pipelike, dict(base=(.30, .026, .018), rust=.5)), 'GroundIron': (metal, dict(base=(.060, .050, .042), rough=.6, tarnish=.8, rust=.7, grime=.7)), 'RailNose': (outdoor, dict(base=(.37, .245, .04), rough=.6, rust=.7, foot_y=-9.0, foot_h=.5, streaks=.2))}


G_SHOTS = [('tiles', (-20, 16, -26), (0, 0, 4), 36), ('asphalt', (-13, 3.4, -11), (-16, 0, -2), 46), ('slab', (3, 3.4, -11), (0, 0, -2), 46), ('gravel', (19, 3.4, -11), (16, 0, -2), 46), ('road', (-22, 2.6, -9), (-19, 0, -3), 46), ('stair', (-5, 8, 5), (3, 4, 15), 40)]


def ground_main():
    props = [tile('Tile_Asphalt', 'GroundAsphalt'), tile('Tile_Slab', 'GroundSlab'), tile('Tile_Gravel', 'GroundGravel'), kerb(), manhole(), gully(), patch('Patch_A', 7, 4, 3), patch('Patch_B', 4, 9, 5), line('Line_Dash', 5), line('Line_Long', 8), tread(), stringer(), deck(), valve_post()]
    if '--shape' in ARGS: return run_kit('YardGround', props, ground_specs())
    if '--clay' in ARGS or '--assembled' in ARGS:
        T = lambda x, y, z=0: Matrix.Translation(V(x, y, z)); want = {}
        add = lambda n, *m: want.setdefault(n, []).extend(m)
        add('Tile_Asphalt', T(-16, .02, 0)); add('Tile_Slab', T(0, .02, 0)); add('Tile_Gravel', T(16, .02, 0)); add('Kerb', T(-21, 0, -8), T(-15, 0, -8)); add('Manhole', T(-19, .03, -3)); add('Gully', T(-14, .03, -7)); add('Patch_A', T(-14, .03, 3)); add('Patch_B', T(-21, .03, 3)); add('Line_Dash', T(-17, .03, 0)); add('Line_Long', T(-11, .03, 0))
        add('Stair_Tread', *[T(0, .5+.75*i, 11+.95*i) for i in range(7)]); tilt = Matrix.Rotation(math.radians(38.3), 4, 'X'); add('Stair_Stringer', *[T(x, 2.7, 14) @ tilt for x in (-1.55, 1.55)])
        add('Deck_Grate', T(5, 5.3, 16), T(9, 5.3, 16)); add('Valve_Post', T(8, 5.3, 16))
        return stage(props, want, G_SHOTS, '--clay' in ARGS)
    sets = sorted({p.texture_set for p in props}); return run_kit('YardGround', props, ground_specs(), resolutions={k: (1024, 512) if '--draft' in ARGS else (4096, 2048) for k in sets})


if not os.environ.get('BW_NOMAIN'):
    ground_main()
