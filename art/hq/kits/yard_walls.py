# kit-requires: yard_car.py
# kit-requires: yard_truck.py
# kit-requires: yard_lamps.py
"""R55 yard building parts, shared by the head house, pump house, filtration hall, booth and sheds. Studs, car axes.

Walls face -Z with their back on z 0. X runs along the wall, y 0 is the bottom. Sizes (width x height):
Clad_Sheet 4 x 11 (rib every stud, laps the sheet below by .3); Clad_Plain is the far version. Brick_Panel and Render_Panel 7.2 x 6. Plinth_Block 8 x 4, .3 deep.
Coping 8 long, for a wall .8 thick, centred on z 0. Flash_Corner 11 tall, corner edge at the origin, legs toward +X and +Z. Flash_Eaves and Gutter 8 long.
Win_Steel 3.6 x 3.4 with sill and lintel drip, glass is not included. Louvre 4 x 3. Shutter 12 x 4.8. Shutter_Box 12.8 x 1.5.
Down_Pipe 4 tall, axis at the origin. Down_Shoe turns out toward -Z at the ground. Ladder_Cage 4.8 tall, stands off toward -Z.
"""


def wnew(name): return Car(name, 'floor', texture_set='YardWalls' if name in ('Clad_Sheet', 'Clad_Plain', 'Brick_Panel', 'Render_Panel', 'Plinth_Block', 'Shutter') else 'YardTrim', density_class='machine')


def screw(p, x, y, z, r=.045): p.disc_z('WallScrew', (x, y, z), [(r*1.5, 0), (r*1.5, .012), (r, .016), (r, .05), (0, .05)], -1, 6)


# Car.strip profiles are (sideways, MINUS along ref): on a path going up with ref +Z that is (x, -z), on a path along X with ref +Y it is (z, -y).
def rib_profile(out=0.0, back=0.0):
    """(z, x) outline of the sheet: four trapezoid ribs, pans between them, flat back."""
    a = [(-.05-out, -2.0)]
    for c in (-1.5, -.5, .5, 1.5): a += [(-.05-out, c-.2-out*.4), (-.21-out, c-.11-out*.4), (-.21-out, c+.11+out*.4), (-.05-out, c+.2+out*.4)]
    return a+[(-.05-out, 2.0), (-back, 2.0), (-back, -2.0)]


def clad():
    p = wnew('Clad_Sheet'); s = 'WallClad'
    p.strip(s, [(0, 0, 0), (0, 5.5, 0), (0, 11, 0)], [(x, -z) for z, x in rib_profile()], (0, 0, 1), caps=True)
    p.strip(s, [(0, -.3, 0), (0, .02, 0)], [(x, -z) for z, x in rib_profile(.022)], (0, 0, 1), caps=True)                      # the lap over the sheet below
    for y, o in ((-.14, .022), (3.6, 0), (7.3, 0), (10.8, 0)):
        for x in (-1.0, 0.0, 1.0): screw(p, x, y, -.05-o)
    p.views = [(-30, 8), (0, 5)]; p.detail = (V(0, .2, -.1), 1.6, -30, 14); return p


def clad_plain():
    """The same sheet with no fixings and no lap, for walls nobody gets near."""
    p = wnew('Clad_Plain'); p.strip('WallClad', [(0, 0, 0), (0, 11, 0)], [(x, -z) for z, x in rib_profile()], (0, 0, 1), caps=True)
    p.views = [(-30, 8)]; p.detail = (V(0, .2, -.1), 1.6, -30, 14); return p


def slab(name, surf, w, h, d, bevel=.02):
    p = wnew(name); p.bx(surf, (-w/2, 0, -d), (w/2, h, 0), bevel, 1); p.views = [(-25, 8)]; p.detail = (V(0, 1, -d), 2, -25, 10); return p


def plinth():
    p = wnew('Plinth_Block'); s = 'WallPlinth'
    p.extrude_x(s, [(0, 0), (-.3, 0), (-.3, 3.78), (-.16, 4.0), (0, 4.0)], -3.985, 3.985)
    for x in (-2.6, 0, 2.6):
        for y in (1.0, 2.9): p.disc_z('WallHole', (x, y, -.3), [(.06, -.004), (.06, .004), (.045, .004), (.03, .001), (0, .001)], -1, 10)      # plugged tie holes
    p.views = [(-30, 8)]; p.detail = (V(0, 3, -.3), 2, -25, 10); return p


def coping():
    p = wnew('Coping'); s = 'WallCoping'
    p.extrude_x(s, [(-.62, 0), (-.62, .2), (0, .34), (.62, .2), (.62, 0), (.52, 0), (.52, .05), (.46, .05), (.46, 0), (-.46, 0), (-.46, .05), (-.52, .05), (-.52, 0)], -3.985, 3.985)
    p.views = [(-30, 16)]; p.detail = (V(3.5, .2, -.5), 1.4, -30, 14); return p


def corner():
    p = wnew('Flash_Corner'); s = 'WallFlash'; t = .03
    p.strip(s, [(0, 0, 0), (0, 11, 0)], [(x, -z) for x, z in ((-.26, -.26), (-.26, .72), (-.20, .76), (-.26+t, .72), (-.26+t, -.26+t), (.72, -.26+t), (.76, -.2), (.72, -.26))], (0, 0, 1), caps=True)
    for y in (.6, 3.8, 7.0, 10.2): screw(p, .5, y, -.26); p.disc_x('WallScrew', (-.26, y, .5), [(.06, 0), (.06, .02), (.04, .05), (0, .05)], -1, 6)
    p.views = [(-40, 8), (0, 5)]; p.detail = (V(0, .6, -.2), 1.2, -40, 14); return p


def eaves():
    p = wnew('Flash_Eaves'); s = 'WallFlash'
    p.extrude_x(s, [(0, 1.0), (-.30, 1.0), (-.36, .94), (-.36, .1), (-.44, .0), (-.41, -.02), (-.31, .08), (-.31, .93), (0, .95)], -4, 4)
    for x in (-3.2, -1.6, 0, 1.6, 3.2): screw(p, x, .7, -.36)
    p.bx(s, (-4.0, .06, -.385), (-3.7, .96, -.355), .006, 1); p.views = [(-30, 8)]; p.detail = (V(-3.4, .5, -.4), 1.2, -30, 14); return p


def window():
    p = wnew('Win_Steel'); s = 'WallWindow'; W, H = 1.8, 3.4
    for x in (-1, 1): p.bx(s, (min(x*W, x*(W-.16)), .12, -.22), (max(x*W, x*(W-.16)), H, .02), .015, 1)
    p.bx(s, (-W, H-.16, -.22), (W, H, .02), .015, 1); p.bx(s, (-W, .12, -.22), (W, .28, .02), .015, 1)
    p.bx(s, (-.05, .28, -.17), (.05, H-.16, -.02), .01, 1)
    for y in (1.27, 2.26): p.bx(s, (-W+.16, y-.04, -.15), (W-.16, y+.04, -.02), .01, 1)
    for a, b in (((-W+.16, 2.30), (-.05, H-.16)), ((.05, 2.30), (W-.16, H-.16))):                                     # opening top lights sit proud
        x0, y0, x1, y1 = a[0], a[1], b[0], b[1]
        for q in ((x0, y0, x1, y0+.09), (x0, y1-.09, x1, y1), (x0, y0, x0+.09, y1), (x1-.09, y0, x1, y1)): p.bx(s, (q[0], q[1], -.235), (q[2], q[3], -.13), .01, 1)
        p.bx(s, ((x0+x1)/2-.05, y0+.02, -.33), ((x0+x1)/2+.05, y0+.09, -.22), .01, 1)
    p.extrude_x('WallCoping', [(.02, 0), (-.42, 0), (-.42, .08), (.02, .16)], -W-.2, W+.2); p.extrude_x('WallFlash', [(.02, H), (-.34, H-.04), (-.34, H-.0), (.02, H+.09)], -W-.12, W+.12)
    p.views = [(-30, 8), (0, 5)]; p.detail = (V(0, 2.3, -.2), 1.6, -30, 10); return p


def gutter():
    p = wnew('Gutter'); s = 'WallIron'; r = .3; arc = np.linspace(0, math.pi, 11)
    o = [(-r*math.sin(t), r*math.cos(t)) for t in arc]; i = [(-(r-.035)*math.sin(t), (r-.035)*math.cos(t)) for t in reversed(arc)]
    p.strip(s, [(-4, 0, 0), (0, 0, 0), (4, 0, 0)], [(z, -y) for y, z in o+i], (0, 1, 0), caps=True); p.rod(s, [(-4, .0, -r), (4, .0, -r)], .035, 6)
    c = [(-(r+.03)*math.sin(t), (r+.03)*math.cos(t)) for t in arc]; p.strip(s, [(3.72, 0, 0), (4.0, 0, 0)], [(z, -y) for y, z in c+i], (0, 1, 0), caps=True)
    for x in (-3, -1, 1, 3): p.strip('WallScrew', [(x, 0, -r-.03)]+[(x, -(r+.03)*math.sin(t), -(r+.03)*math.cos(t)) for t in arc[1:]]+[(x, .16, r+.03)], [(-.012, -.05), (.012, -.05), (.012, .05), (-.012, .05)], (1, 0, 0), caps=True)
    p.views = [(-30, 20)]; p.detail = (V(3.4, 0, 0), 1.2, -30, 20); return p


def downpipe():
    p = wnew('Down_Pipe'); s = 'WallIron'; up(p, s, [(.17, 0), (.17, 3.7), (.215, 3.72), (.215, 3.98), (.17, 4.0)], seg=12)
    p.bx('WallScrew', (-.34, 3.4, .1), (.34, 3.52, .2), .01, 1); up(p, 'WallScrew', [(.17, 3.4), (.195, 3.4), (.195, 3.52), (.17, 3.52)], seg=12)
    for x in (-.28, .28): screw(p, x, 3.46, .1, .035)
    p.views = [(-30, 8)]; p.detail = (V(0, 3.6, 0), .9, -30, 14); return p


def shoe():
    p = wnew('Down_Shoe'); s = 'WallIron'; p.rod(s, [(0, 1.2, 0), (0, .62, 0), (0, .45, -.05), (0, .33, -.17), (0, .24, -.5)], .17, 12); up(p, s, [(.17, 1.0), (.215, 1.02), (.215, 1.24), (.17, 1.26)], seg=12)
    p.views = [(-50, 10)]; p.detail = (V(0, .5, -.2), .9, -50, 14); return p


def louvre():
    p = wnew('Louvre'); s = 'WallWindow'
    for x in (-1, 1): p.bx(s, (min(x*2, x*1.84), 0, -.26), (max(x*2, x*1.84), 3, .0), .012, 1)
    p.bx(s, (-2, 0, -.26), (2, .16, 0), .012, 1); p.bx(s, (-2, 2.84, -.26), (2, 3, 0), .012, 1); p.bx('WallHole', (-1.86, .1, -.03), (1.86, 2.9, 0), .004, 1)
    for i in range(9): y = .2+i*.295; p.extrude_x(s, [(-.24, y), (-.215, y), (-.05, y+.27), (-.075, y+.27)], -1.85, 1.85)
    p.views = [(-30, 8)]; p.detail = (V(-1.4, 1, -.1), 1.2, -30, 6); return p


def shutter():
    p = wnew('Shutter'); s = 'WallShutter'; a = []; n = 18; h = 4.5/n
    for i in range(n): y = .3+i*h; a += [(-.07, y+.01), (-.13, y+.05), (-.15, y+h*.45), (-.13, y+h-.05), (-.07, y+h-.01)]
    p.extrude_x(s, a+[(-.02, 4.8), (-.02, .3)], -6, 6); p.bx('WallIron', (-6, 0, -.2), (6, .32, 0), .02, 1); p.bx('WallHole', (-6, -.06, -.14), (6, .01, -.05), .006, 1)
    for x in (-2, 2): p.strip('WallScrew', [(x-.3, .16, -.2), (x-.3, .16, -.34), (x+.3, .16, -.34), (x+.3, .16, -.2)], [(-.03, -.03), (.03, -.03), (.03, .03), (-.03, .03)], (0, 1, 0), caps=True)
    p.views = [(-30, 8), (0, 5)]; p.detail = (V(-2, .6, -.2), 1.6, -30, 10); return p


def shutter_box():
    p = wnew('Shutter_Box'); s = 'WallFlash'; p.extrude_x(s, [(0, 0), (-1.2, 0), (-1.4, .2), (-1.4, 1.25), (-1.15, 1.5), (0, 1.5)], -6.3, 6.3)
    for x in (-1, 1): p.extrude_x('WallIron', [(0, -.08), (-1.24, -.08), (-1.48, .17), (-1.48, 1.28), (-1.18, 1.58), (0, 1.58)], min(x*6.3, x*6.42), max(x*6.3, x*6.42))
    for x in (-4.2, 0, 4.2): p.bx(s, (x-.06, .02, -1.425), (x+.06, 1.24, -1.39), .006, 1)
    for x in np.linspace(-5.8, 5.8, 8): screw(p, x, .32, -1.4); screw(p, x, 1.13, -1.4)
    p.views = [(-30, 8)]; p.detail = (V(-5.6, .7, -1.2), 1.6, -30, 10); return p


def ladder():
    p = wnew('Ladder_Cage'); s = 'WallIron'; z = -.75
    for x in (-.8, .8):
        p.bx(s, (x-.04, 0, z-.13), (x+.04, 4.8, z+.13), .012, 1); p.bx(s, (x-.035, 2.34, z+.1), (x+.035, 2.46, 0), .008, 1); p.bx(s, (x-.16, 2.2, -.05), (x+.16, 2.6, 0), .01, 1)
    for i in range(4): p.rod('WallScrew', [(-.8, .6+1.2*i, z), (.8, .6+1.2*i, z)], .06, 8)
    hoop = [(-.8*1.0, 2.4, z)]+[(-1.15*math.cos(t), 2.4, z-.35-1.75*math.sin(t)) for t in np.linspace(0, math.pi, 13)]+[(.8, 2.4, z)]
    p.strip(s, hoop, [(-.018, -.1), (.018, -.1), (.018, .1), (-.018, .1)], (0, 1, 0), caps=True)
    for t in (.12*math.pi, .31*math.pi, .5*math.pi, .69*math.pi, .88*math.pi): x, zz = -1.13*math.cos(t), z-.35-1.72*math.sin(t); p.bx(s, (x-.06, 0, zz-.015), (x+.06, 4.8, zz+.015), .006, 1)
    p.views = [(-38, 8), (60, 12)]; p.detail = (V(0, 2.4, -1), 2.2, -38, 14); return p


# ------------------------------------------------------------------ surfaces
def clad_paint(nb, base=(.088, .104, .110)):
    """Plastic-coated sheet: chalky, rust creeping up from the lap and out of the screw holes, long rain streaks."""
    col, r, m, h = outdoor(nb, base, .55, .75, -.3, 1.5, streaks=.5); Y = nb.math('DIVIDE', nb.xyz()[2], STUD)
    n, k = nb.noise(2.6, 7, .66, seed=51), nb.noise(40, 6, .7, seed=52); col = nb.mixc(nb.smooth(n, .45, .75, 0, .35), col, [c*1.6+.02 for c in base])
    run = nb.mul(nb.smooth(nb.noise(16, 6, .7, stretch=(1, 1, .035), seed=54), .56, .72), nb.smooth(nb.add(Y, nb.mul(k, 2)), 11.5, 4.0)); col = nb.mixc(nb.mul(run, .5), col, (.17, .085, .042))
    return col, nb.mixf(run, r, .85), m, h


def brickwork(nb):
    """Stretcher bond at true size, soot and salts, a few replaced bricks. 24 courses, ten bricks across, so panels butt together."""
    x, y, z = nb.xyz(); X, Y = nb.add(nb.math('DIVIDE', x, -STUD), 36.0), nb.add(nb.math('DIVIDE', z, STUD), 10.0); L, C = .72, .25
    row = nb.math('FLOOR', nb.math('DIVIDE', Y, C)); u = nb.math('DIVIDE', nb.add(X, nb.mul(nb.math('MODULO', row, 2.0), L/2)), L); c = nb.math('FLOOR', u)
    f = nb.noise(120, 5, .65, seed=61); n = nb.noise(3, 7, .66, seed=62); g = nb.noise(26, 7, .7, seed=63); wob = nb.mul(nb.sub(g, .5), .03)
    dx = nb.mul(nb.math('PINGPONG', u, .5), L); dy = nb.mul(nb.math('PINGPONG', nb.math('DIVIDE', Y, C), .5), C); d = nb.add(nb.math('MINIMUM', dx, dy), wob); face = nb.smooth(d, .012, .030)
    rnd = nb.n('ShaderNodeTexWhiteNoise', 'Value', Vector=nb.n('ShaderNodeCombineXYZ', X=c, Y=row, Z=3.0))
    b = nb.mixc(rnd, (.070, .034, .025), (.150, .068, .045)); b = nb.mixc(nb.smooth(rnd, .9, .93, 0, .6), b, (.07, .05, .045)); b = nb.mixc(nb.mul(f, .4), b, (.25, .13, .085))
    col = nb.mixc(face, nb.mixc(g, (.13, .122, .105), (.23, .215, .185)), b); col = nb.mixc(nb.smooth(n, .42, .75, 0, .6), col, (.045, .038, .032)); col = nb.mixc(nb.smooth(nb.noise(5, 7, .72, seed=66), .60, .74, 0, .4), col, (.33, .31, .28))
    return col, .93, 0.0, nb.add(nb.mul(face, .55), nb.mul(f, .12))


def cement(nb, lo=(.125, .122, .110), hi=(.225, .218, .198), board=0.0, stain=.55):
    """Weathered render or cast concrete. board: height of the shutter boards, 0 for none."""
    n, m, f = nb.noise(2.6, 7, .68, seed=71), nb.noise(24, 7, .7, seed=72), nb.noise(170, 4, .6, seed=73); Y = nb.add(nb.math('DIVIDE', nb.xyz()[2], STUD), 20.0)
    col = nb.mixc(nb.add(nb.mul(n, .65), nb.mul(m, .35)), lo, hi); h = nb.add(nb.mul(m, .14), nb.mul(f, .12)); pit = nb.smooth(nb.vor(34, 'F1', 'Distance'), .13, .07); col = nb.mixc(nb.mul(pit, .5), col, (.055, .05, .045)); h = nb.add(h, nb.mul(pit, -.25))
    st = nb.smooth(nb.noise(14, 7, .7, stretch=(1, 1, .06), seed=74), .5, .74, 0, stain); col = nb.mixc(st, col, (.055, .056, .045))
    if board: j = nb.smooth(nb.mul(nb.math('PINGPONG', nb.math('DIVIDE', Y, board), .5), board), .022, .008); col = nb.mixc(nb.mul(j, .6), col, (.06, .056, .048)); h = nb.add(h, nb.mul(j, -.45))
    return nb.mixc(nb.smooth(nb.ao(.08), .85, .4, 0, .7), col, (.05, .05, .038)), .92, 0.0, h


SURF_W.update({'WallHole': .4, 'WallScrew': .7})


def wall_specs():
    return {'WallClad': (clad_paint, {}), 'WallBrick': (brickwork, {}), 'WallRender': (cement, {}), 'WallPlinth': (cement, dict(lo=(.085, .085, .076), hi=(.165, .162, .146), board=1.0, stain=.7)), 'WallCoping': (cement, dict(lo=(.12, .118, .105), hi=(.24, .232, .208), stain=.7)),
            'WallFlash': (outdoor, dict(base=(.066, .076, .080), rough=.5, rust=.6, foot_y=-.1, foot_h=.8)), 'WallWindow': (outdoor, dict(base=(.030, .034, .036), rough=.48, rust=.85, foot_y=.1, foot_h=.7)), 'WallIron': (outdoor, dict(base=(.040, .045, .047), rough=.55, rust=.7, foot_y=-9.0, foot_h=.5)),
            'WallShutter': (outdoor, dict(base=(.115, .128, .130), rough=.5, rust=.7, foot_y=.2, foot_h=1.2, streaks=.5)), 'WallHole': (black_steel, {}), 'WallScrew': (metal, dict(base=(.12, .115, .105), rough=.6, tarnish=.8, rust=.9, grime=.9))}


W_SHOTS = [('front', (-16, 7, -26), (2, 6, 0), 44), ('near', (-5, 5, -8), (-2, 4.5, 0), 46), ('window', (3.5, 8, -6), (6.4, 7.6, 0), 48), ('shutter', (16, 5, -13), (20, 4.4, 0), 44), ('eaves', (-7, 13, -5), (-3, 15.6, 0), 46), ('ladder', (-19, 5, -9), (-13, 6, 0), 44)]


def walls_main():
    props = [clad(), clad_plain(), slab('Brick_Panel', 'WallBrick', 7.2, 6, .12, .003), slab('Render_Panel', 'WallRender', 7.2, 6, .1, .003), plinth(), coping(), corner(), eaves(), window(), gutter(), downpipe(), shoe(), louvre(), shutter(), shutter_box(), ladder()]
    if '--shape' in ARGS: return run_kit('YardWalls', props, wall_specs())
    if '--clay' in ARGS or '--assembled' in ARGS:
        T = lambda x, y, z=0: Matrix.Translation(V(x, y, z)); want = {}
        add = lambda n, *m: want.setdefault(n, []).extend(m)
        add('Plinth_Block', T(-12, 0), T(-4, 0)); add('Clad_Sheet', *[T(-14+4*i, 4.3) for i in range(4)]); add('Flash_Corner', T(-16, 4.1)); add('Flash_Eaves', T(-12, 15.0), T(-4, 15.0)); add('Gutter', T(-12, 15.3, -.8), T(-4, 15.3, -.8))
        add('Down_Pipe', *[T(-1.4, 1.2+3.98*i, -.5) for i in range(4)]); add('Down_Shoe', T(-1.4, 0, -.5)); add('Louvre', T(-6, 9, -.22)); add('Ladder_Cage', T(-12, 1, -.2), T(-12, 5.8, -.2), T(-12, 10.6, -.2))
        add('Brick_Panel', *[T(3.6+7.2*i, 0) for i in range(3)]); add('Render_Panel', *[T(3.6+7.2*i, 6) for i in range(3)]); add('Coping', *[T(4+8*i, 12, .3) for i in range(3)]); add('Win_Steel', T(6.4, 6.4, -.1), T(1.8+.6, 6.4, -.1))
        add('Shutter', T(17.5, 3, -.3)); add('Shutter_Box', T(17.5, 7.8, -.1))
        return stage(props, want, W_SHOTS, '--clay' in ARGS)
    return run_kit('YardWalls', props, wall_specs(), resolutions={'YardWalls': (1024, 1024), 'YardTrim': (1024, 1024)} if '--draft' in ARGS else {'YardWalls': (4096, 2048), 'YardTrim': (2048, 2048)})


if not os.environ.get('BW_NOMAIN'):
    walls_main()
