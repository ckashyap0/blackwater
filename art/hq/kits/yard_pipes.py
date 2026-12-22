# kit-requires: yard_car.py
# kit-requires: yard_truck.py
# kit-requires: yard_lamps.py
"""R55 yard railings and pipework: a small set of shared parts the Studio swap repeats and scales. Studs, car axes.

Lengths run along X and are centred: Rail_Tube 6 long, .22 across. Pipe_* 10 long, 2 across. Rack_Beam 12.5 x 1 x .6.
Rail_Post stands on the ground: mid rail at 1.75, top rail at 3.5. Rail_Bay5 and Rail_Bay3 are a post plus rails 5 and 3.4 long toward +X. Pipe_Flange* and Pipe_Cap are 2 across the rim.
Pipe_Elbow_* leaves the origin along +X and ends at (1.6, 1.6) going up (+Y), for a pipe 2 across.
Pipe_Valve is for a pipe 2 across along X, handwheel toward +Y. Pipe_Saddle straps the same pipe down to y -1.
"""
RP = .115


def hexx(p, x, y, z, r, h, side, surf='PipeBolt'): p.disc_x(surf, (x, y, z), [(r, 0), (r, h), (0, h)], side, 6)


def hexy(p, x, y, z, r, h, surf='PipeBolt'): up(p, surf, [(r, y), (r, y+h), (0, y+h)], at=(x, 0, z), seg=6, facet=True)


def new(name): return Car(name, 'floor', texture_set='YardRails' if name[:4] == 'Rail' else 'YardSteel' if name[:4] == 'Rack' or name in ('Pipe_Saddle', 'Pipe_Arm', 'Pipe_Strut') else 'YardPipes', density_class='machine')


def post_at(p, x):
    s = 'RailYellow'; at = (x, 0, 0)
    p.bx(s, (x-.27, 0, -.27), (x+.27, .07, .27), .015, 1); up(p, s, [(.18, .06), (.18, .2), (RP, .23), (RP, 3.42)], at=at, seg=10)
    for y, r in ((1.75, .185), (3.5, .2)): up(p, s, [(r*math.cos(t), y+r*math.sin(t)) for t in np.radians((-56, -28, 0, 28, 56))]+[(0, y+r)], at=at, seg=12)      # ball sockets
    for a in (-1, 1):
        for b in (-1, 1): hexy(p, x+a*.2, .065, b*.2, .038, .05)


def rail_post():
    p = new('Rail_Post'); post_at(p, 0); p.views = [(-38, 14), (90, 5)]; p.detail = (V(0, .4, 0), .7, 35, 20); return p


def rail_bay(name, w):
    """Post at x 0 and both rails to the next post at x w. Long straight runs repeat it."""
    p = new(name); post_at(p, 0)
    for y, r in ((3.5, .13), (1.75, .095)): p.rod('RailWorn' if y > 3 else 'RailYellow', [(0, y, 0), (w/2, y, 0), (w, y, 0)], r, 10)
    p.views = [(-20, 14), (90, 5)]; p.detail = (V(0, 3.1, 0), .8, 20, 14); return p


def rail_tube():
    p = new('Rail_Tube'); p.rod('RailWorn', [(-3, 0, 0), (0, 0, 0), (3, 0, 0)], .11, 10); p.views = [(-20, 14)]; p.detail = (V(0, 0, 0), .8, 20, 20); return p


def pipe(tag):
    p = new('Pipe_'+tag); s = 'Pipe'+tag
    p.disc_x(s, (-5, 0, 0), [(1, 0), (1, .06), (1.035, .09), (1.035, .15), (1, .18), (1, 5), (1, 9.82), (1, 10)], 1, 24)         # one girth weld per length
    p.views = [(-20, 14)]; p.detail = (V(-4, 0, 0), 1.6, 20, 14); return p


def flange(name, n, bc, rb):
    p = new(name); s = 'PipeFlange'
    p.disc_x(s, (-.2, 0, 0), [(.5, 0), (.98, 0), (1, .02), (1, .165), (.965, .175), (.965, .225), (1, .235), (1, .38), (.98, .4), (.5, .4)], 1, 28)   # two plates, gasket gap
    for i in range(n):
        t = TAU*(i+.5)/n; y, z = bc*math.sin(t), bc*math.cos(t)
        for d in (-1, 1): hexx(p, d*.2, y, z, rb, .075, d)
    p.views = [(-50, 12), (90, 4)]; p.detail = (V(.2, .7, 0), .8, 60, 14); return p


def cap():
    p = new('Pipe_Cap'); s = 'PipeFlange'
    p.disc_x(s, (-.2, 0, 0), [(.5, 0), (.98, 0), (1, .02), (1, .165), (.965, .175), (.965, .225), (1, .235), (1, .4), (.97, .43), (.62, .44), (.58, .47), (0, .48)], 1, 28)
    for i in range(8): t = TAU*(i+.5)/8; hexx(p, .22, .83*math.sin(t), .83*math.cos(t), .07, .09, 1)
    p.strip(s, [(.26, .0, -.2), (.42, .0, -.2), (.47, 0, -.12), (.47, 0, .12), (.42, 0, .2), (.26, 0, .2)], [(-.03, -.03), (.03, -.03), (.03, .03), (-.03, .03)], (0, 1, 0), caps=True)  # lifting handle
    p.views = [(-50, 12), (-90, 4)]; p.detail = (V(.3, .3, 0), .9, -60, 14); return p


def elbow(tag):
    p = new('Pipe_Elbow_'+tag); s = 'Pipe'+tag
    p.rod(s, [(1.6*math.sin(t), 1.6*(1-math.cos(t)), 0) for t in np.linspace(0, math.pi/2, 10)], 1.0, 20)
    p.disc_x(s, (-.04, 0, 0), [(.98, 0), (1.04, .02), (1.04, .08), (.98, .1)], 1, 20); up(p, s, [(.98, 1.54), (1.04, 1.56), (1.04, 1.62), (.98, 1.64)], at=(1.6, 0, 0), seg=20)
    p.views = [(0, 10), (60, 20)]; p.detail = (V(.8, .5, 0), 1.6, 20, 14); return p


def valve():
    p = new('Pipe_Valve'); s = 'PipeValve'; half = [(.6, 0), (1.36, 0), (1.38, .03), (1.38, .27), (1.36, .3), (1.06, .33), (1.04, .6), (1.16, .95), (1.22, 1.3)]
    p.disc_x(s, (-1.3, 0, 0), half+[(r, 2.6-x) for r, x in reversed(half[:-1])], 1, 24)
    for d in (-1, 1):
        for i in range(8): t = TAU*(i+.5)/8; hexx(p, d*1.0, 1.21*math.sin(t), 1.21*math.cos(t), .08, .08, -d)
    up(p, s, [(.78, .7), (.74, 1.5), (1.02, 1.54), (1.02, 1.74), (.98, 1.76), (.98, 1.8), (1.02, 1.82), (1.02, 2.0), (.62, 2.05), (.5, 2.3), (.3, 2.4), (.3, 2.62), (.2, 2.66)], seg=18)      # bonnet
    for i in range(6): t = TAU*i/6; hexy(p, .87*math.cos(t), 2.0, .87*math.sin(t), .075, .08)
    for d in (-1, 1): p.strip(s, [(d*.42, 2.2, 0), (d*.45, 2.7, 0), (d*.36, 3.2, 0), (d*.1, 3.34, 0)], [(-.05, -.1), (.05, -.1), (.05, .1), (-.05, .1)], (0, 0, 1), caps=True)               # yoke
    up(p, s, [(.18, 3.24), (.22, 3.26), (.22, 3.46), (.16, 3.5)], seg=10); up(p, 'PipeBolt', [(.085, 2.5), (.085, 4.05), (0, 4.08)], seg=8)
    w = 'PipeWheel'; p.rod(w, [(.95*math.cos(t), 3.66, .95*math.sin(t)) for t in np.linspace(0, TAU, 24, endpoint=False)], .075, 7, closed=True)
    up(p, w, [(.2, 3.52), (.2, 3.72), (.1, 3.74)], seg=10)
    for i in range(5): t = TAU*i/5; p.rod(w, [(.12*math.cos(t), 3.62, .12*math.sin(t)), (.93*math.cos(t), 3.66, .93*math.sin(t))], .055, 6)
    p.views = [(-38, 14), (90, 8), (142, 30)]; p.detail = (V(0, 2.6, 0), 1.8, 35, 25); return p


def saddle():
    p = new('Pipe_Saddle'); s = 'PipeSteel'; a = [(0, -.98, -1.05), (0, -.4, -1.05)]+[(0, 1.05*math.sin(t), -1.05*math.cos(t)) for t in np.linspace(0, math.pi, 13)]+[(0, -.4, 1.05), (0, -.98, 1.05)]
    p.strip(s, a, [(-.03, -.16), (.03, -.16), (.03, .16), (-.03, .16)], (1, 0, 0), caps=True)
    for d in (-1, 1): p.bx(s, (-.18, -1.03, d*1.02-.02 if d > 0 else -1.45), (.18, -.95, 1.45 if d > 0 else -1.0), .012, 1); hexy(p, 0, -.95, d*1.27, .08, .09)
    p.views = [(-50, 12), (90, 4)]; p.detail = (V(0, -.7, 1.1), .8, 60, 14); return p


def channel(p, s, x0, x1, h, d, t):
    """Rolled channel along X, web at -Z, open toward +Z."""
    p.strip(s, [(x0, 0, 0), (x1, 0, 0)], [(z, y) for y, z in ((-h, -d), (h, -d), (h, d), (h-t, d), (h-t*1.3, -d+t), (-h+t*1.3, -d+t), (-h+t, d), (-h, d))], (0, 1, 0), caps=True)


def arm():
    """Wall bracket: wall plate at -X, channel out to +X. 3.6 x .35 x .5, top at +.175."""
    p = new('Pipe_Arm'); s = 'PipeSteel'; channel(p, s, -1.78, 1.8, .175, .25, .055)
    p.bx(s, (-1.8, -.34, -.34), (-1.72, .34, .34), .012, 1); p.bx(s, (1.76, -.17, -.24), (1.81, .17, .24), .008, 1)
    for y in (-.25, .25):
        for z in (-.24, .24): hexx(p, -1.72, y, z, .05, .06, 1)
    p.extrude_x(s, [(-.2, -.17), (.2, -.17), (.0, -.5)], -1.76, -1.7)
    p.views = [(-38, 14), (142, -14)]; p.detail = (V(-1.4, 0, 0), .8, 35, 14); return p


def strut():
    p = new('Pipe_Strut'); s = 'PipeSteel'; channel(p, s, -2.5, 2.5, .15, .2, .05)
    for x in np.linspace(-2.1, 2.1, 7): p.disc_z('PipeDark', (x, 0, -.2), [(.06, -.01), (.06, .004), (0, .004)], -1, 8)
    p.views = [(-20, 14)]; p.detail = (V(-1.4, 0, 0), .8, -20, 14); return p


def ibeam(p, s, x0, x1, h, w, tf, tw, axis='X'):
    prof = [(-h, -w), (-h+tf, -w), (-h+tf*1.3, -tw), (h-tf*1.3, -tw), (h-tf, -w), (h, -w), (h, w), (h-tf, w), (h-tf*1.3, tw), (-h+tf*1.3, tw), (-h+tf, w), (-h, w)]
    if axis == 'X': p.strip(s, [(x0, 0, 0), (x1, 0, 0)], [(z, y) for y, z in prof], (0, 1, 0), caps=True)      # strip profiles are (sideways, along ref)
    else: p.strip(s, [(0, x0, 0), (0, x1, 0)], prof, (0, 0, 1), caps=True)


def beam():
    p = new('Rack_Beam'); s = 'PipeSteel'; ibeam(p, s, -6.25, 6.25, .5, .3, .07, .035)
    for x in (-3.1, 0, 3.1):
        for z in (-1, 1): p.bx(s, (x-.03, -.44, min(z*.03, z*.28)), (x+.03, .44, max(z*.03, z*.28)), .006, 1)                       # stiffeners
    for z in (-1, 1):                                                                                                         # splice plate at one end
        p.bx(s, (-6.25, -.3, min(z*.03, z*.075)), (-5.55, .3, max(z*.03, z*.075)), .008, 1)
        for x in (-6.05, -5.75):
            for y in (-.18, .18): p.disc_z('PipeBolt', (x, y, z*.075), [(.05, 0), (.05, .05), (0, .05)], z, 6)
    p.views = [(-20, 14)]; p.detail = (V(-5.4, 0, 0), 1.2, -20, 14); return p


def column():
    """19 tall on the ground, .9 square, flanges facing X."""
    p = new('Rack_Column'); s = 'PipeSteel'; ibeam(p, s, .08, 18.92, .45, .45, .08, .04, axis='Y')
    p.bx(s, (-.72, .0, -.72), (.72, .1, .72), .015, 1); p.bx(s, (-.5, 18.9, -.5), (.5, 19, .5), .012, 1)
    for a in (-1, 1):
        for b in (-1, 1): hexy(p, a*.6, .1, b*.6, .06, .1)
        for y in (9.3, 17.6): p.bx(s, (min(a*.03, a*.43), y, -.38), (max(a*.03, a*.43), y+.06, .38), .008, 1)
        p.strip(s, [(a*.43, .1, 0), (a*.43, .7, 0)], [(-.3, -.02), (.3, -.02), (.3, .02), (-.3, .02)], (0, 0, 1), caps=True)
    p.views = [(-38, 5), (90, 4)]; p.detail = (V(0, .8, 0), 1.4, 35, 14); return p


# ------------------------------------------------------------------ surfaces
def pipepaint(nb, base, rust=.4, weld=True, rough=.46):
    """Shop paint gone chalky, rust breaking through in patches and bleeding out of the weld. No up or down: pipes run every way."""
    col, r, m, h = outdoor(nb, base, rough, rust, -9.0, .5, streaks=.12); X = nb.math('DIVIDE', nb.xyz()[0], -STUD)
    n, k, f = nb.noise(3.2, 7, .68, seed=21), nb.noise(26, 7, .7, seed=23), nb.noise(140, 4, .6, seed=8)
    chalk = nb.smooth(nb.noise(4, 6, .6, seed=29), .48, .75, 0, .35); col = nb.mixc(chalk, col, [min(1, c*1.7+.035) for c in base])
    near = nb.smooth(nb.math('MINIMUM', nb.math('ABSOLUTE', nb.add(X, 4.88)), nb.add(nb.math('ABSOLUTE', nb.sub(X, 5.0)), .12)), .7, .05) if weld else 0.0   # both sides of the joint: the next length starts here
    ru = nb.smooth(nb.add(nb.add(nb.mul(n, .62), nb.mul(k, .4)), nb.mul(near, .1)), .66-.08*rust, .74-.08*rust)
    edge = nb.math('MAXIMUM', nb.sub(nb.smooth(nb.add(nb.add(nb.mul(n, .62), nb.mul(k, .4)), nb.mul(near, .1)), .62-.08*rust, .66-.08*rust), ru), 0.0)
    col = nb.mixc(nb.mul(edge, .6), col, (.17, .15, .13)); col = nb.mixc(ru, col, nb.mixc(f, (.13, .046, .018), (.30, .125, .045)))
    return col, nb.mixf(ru, r, .93), 0.0, nb.add(h, nb.mul(ru, nb.add(.12, nb.mul(f, .25))))


def rustpipe(nb):
    """Bare steel main, rusted all over with darker mill scale left in islands."""
    n, m, f = nb.noise(4, 8, .7, seed=31), nb.noise(30, 7, .7, seed=33), nb.noise(170, 4, .62, seed=35)
    col = nb.mixc(n, (.055, .023, .013), (.145, .060, .026)); col = nb.mixc(nb.mul(f, .45), col, (.20, .098, .045)); scale = nb.smooth(nb.add(nb.mul(n, .5), nb.mul(m, .5)), .47, .40, 0, .8)
    col = nb.mixc(scale, col, (.042, .034, .031)); col = nb.mixc(nb.smooth(nb.ao(.05), .84, .35, 0, .8), col, (.04, .025, .016))
    return col, nb.mixf(scale, .94, .6), 0.0, nb.add(nb.mul(m, .16), nb.add(nb.mul(f, .2), nb.mul(scale, .12)))


def railpaint(nb, base, worn=False):
    """Safety yellow after years outside: dull, chipped to primer, rust spots with stains around them. worn: polished along the top by hands."""
    col, r, m, h = outdoor(nb, base, .52, .75, .0 if not worn else -9.0, .9, streaks=.45); Y = nb.math('DIVIDE', nb.xyz()[2], STUD)
    n, k, f = nb.noise(4.5, 7, .7, seed=41), nb.noise(34, 7, .72, seed=43), nb.noise(150, 4, .6, seed=45)
    col = nb.mixc(nb.smooth(n, .4, .72, 0, .45), col, (.27, .20, .055)); spot = nb.add(nb.mul(n, .5), nb.mul(k, .5))
    if worn:
        Y = nb.sub(Y, nb.mul(nb.math('GREATER_THAN', Y, 2.0), 3.5)); w = nb.smooth(nb.add(nb.mul(nb.smooth(Y, -.02, .13), .17), nb.add(nb.mul(n, .4), nb.mul(k, .46))), .60, .66)
        col = nb.mixc(w, col, nb.mixc(k, (.10, .075, .058), (.20, .18, .155))); r = nb.mixf(w, r, .5); h = nb.add(h, nb.mul(w, -.12)); m = nb.mul(w, .4)
    col = nb.mixc(nb.smooth(spot, .53, .60, 0, .6), col, (.23, .105, .03)); ru = nb.smooth(spot, .585, .615)
    col = nb.mixc(ru, col, nb.mixc(f, (.12, .045, .018), (.27, .115, .042))); return col, nb.mixf(ru, r, .92), m, nb.add(h, nb.mul(ru, .16))


SURF_W.update({'PipeSteel': .75, 'PipeDark': .5, 'PipeBolt': .8})
YEL = (.37, .245, .04)


def pipe_specs():
    return {'RailYellow': (railpaint, dict(base=YEL)), 'RailWorn': (railpaint, dict(base=YEL, worn=True)),
            'PipeGrey': (pipepaint, dict(base=(.050, .058, .062), rust=.45)), 'PipeBlue': (pipepaint, dict(base=(.036, .068, .125), rust=.5)), 'PipeTeal': (pipepaint, dict(base=(.036, .092, .080), rust=.55)), 'PipeRust': (rustpipe, {}),
            'PipeFlange': (pipepaint, dict(base=(.036, .04, .042), rust=.7, weld=False)), 'PipeValve': (pipepaint, dict(base=(.055, .066, .070), rust=.55, weld=False)), 'PipeWheel': (pipepaint, dict(base=(.30, .026, .018), rust=.5, weld=False, rough=.4)),
            'PipeSteel': (pipepaint, dict(base=(.034, .039, .042), rust=.6, weld=False, rough=.5)), 'PipeDark': (black_steel, {}), 'PipeBolt': (metal, dict(base=(.28, .26, .24), rough=.45, tarnish=.7, rust=.6, grime=.8))}


P_SHOTS = [('rails', (-9, 4.4, -13), (0, 1.8, 0), 46), ('railnear', (-3.6, 4.4, -3.4), (0, 2.7, 0), 50), ('pipes', (-10, 14, -4), (2, 7.0, 12), 42), ('valve', (3.5, 15.5, 5.5), (8.5, 11.8, 12), 48), ('elbow', (24, 12, 3), (17.5, 9, 12), 46), ('rack', (-6, 5, -2), (4, 2.5, 14), 40)]


def pipes_main():
    props = [rail_post(), rail_tube(), rail_bay('Rail_Bay5', 5.0), rail_bay('Rail_Bay3', 3.4)] + [pipe(t) for t in ('Grey', 'Rust', 'Blue', 'Teal')] + [flange('Pipe_FlangeS', 8, .855, .085), flange('Pipe_FlangeL', 16, .94, .045), cap()] \
        + [elbow(t) for t in ('Grey', 'Blue', 'Teal')] + [valve(), saddle(), arm(), strut(), beam(), column()]
    if '--only' in ARGS: props = [p for p in props if p.texture_set in ARGS[ARGS.index('--only')+1].split(',')]      # rebake whole texture sets, keep the rest
    if '--clay' in ARGS or '--assembled' in ARGS:
        T = lambda x, y, z, sx=1, sy=1, sz=1: Matrix.Translation(V(x, y, z)) @ Matrix.Diagonal((sx, sz, sy, 1))
        up90 = Matrix.Rotation(math.radians(90), 4, 'Y'); want = {}
        add = lambda n, *m: want.setdefault(n, []).extend(m)
        add('Rail_Post', T(6, 0, 0), T(-14, 0, 0)); add('Rail_Bay5', T(-4, 0, 0), T(1, 0, 0)); add('Rail_Bay3', T(-7.4, 0, 0)); add('Rail_Tube', *[T(-10.7, y, 0, 6.6/6, k, k) for y, k in ((3.5, 1.2), (1.75, .87))])
        for i, (t, d) in enumerate((('Grey', 1.6), ('Rust', 1.1), ('Blue', .7), ('Teal', .6))):
            y = (9.2, 5.6, 7.7, 11.5)[i]; add('Pipe_'+t, *[T(x, y, 12, 1, d, d) for x in (-5, 5)])
            for x in (-3, 4): add('Pipe_FlangeL' if d > 1 else 'Pipe_FlangeS', T(x, y, 12, 1, d+.23, d+.23))
            add('Pipe_Saddle', T(-7, y, 12, 1, d, d)); add('Pipe_Arm', T(-7, y-d-.175, 12, 1, 1, 1) @ Matrix.Rotation(math.radians(90), 4, 'Z'))
        add('Pipe_Cap', T(10, 9.2, 12, 1, 1.83, 1.83), T(10, 5.6, 12, 1, 1.35, 1.35)); add('Pipe_Valve', T(8.5, 11.5, 12, .6, .6, .6), T(8.5, 7.7, 12, .7, .7, .7))
        add('Pipe_Elbow_Blue', T(10, 7.7, 12, .7, .7, .7)); add('Pipe_Elbow_Teal', T(10, 11.5, 12, .6, .6, .6)); add('Pipe_Elbow_Grey', T(15, 6, 12))
        add('Pipe_Strut', T(-14, 3, 12) @ up90); add('Rack_Beam', T(2, 3.6, 16), T(2, 3.6, 19)); add('Rack_Column', T(-3, -15.9, 17.5), T(7, -15.9, 17.5))
        return stage(props, want, P_SHOTS, '--clay' in ARGS)
    return run_kit('YardPipes', props, pipe_specs(), resolutions={k: (1024, 1024) for k in ('YardRails', 'YardPipes', 'YardSteel')} if '--draft' in ARGS else {'YardRails': (2048, 2048), 'YardPipes': (4096, 2048), 'YardSteel': (2048, 2048)})


if not os.environ.get('BW_NOMAIN'):
    pipes_main()
