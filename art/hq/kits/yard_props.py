# kit-requires: yard_car.py
# kit-requires: yard_truck.py
# kit-requires: yard_lamps.py
# kit-requires: yard_walls.py
# kit-requires: yard_tanks.py
"""R55 yard props. Studs, car axes, front is -Z, y 0 is the ground.

Containers are built from eight pieces, C is the colour (R rust red, B blue, O ochre, G green), for a box 20 x 8.5 x 8:
Cont_Side_C 10 x 8.5, outer face on z 0, body toward +Z (four of them, at z +-3.96); Cont_Roof_C 10 along X, 7.9 deep, top at y 0 (two, at y 8.4);
Cont_Door_C and Cont_End_C 8 x 8.5, outer face on z 0 (at x +-10).
IBC 3.9 x 3.9 x 3.4 with its steel pallet. Transformer on its pad 8.6 x 10 x 9.4. Crate 4 x 4 x 4. Pallet 4 x .55 x 3.4. Drum radius 1.1, 3 tall. Spill_Tray 5.2 x 1 x 4.6.
Skip 10 x 4 x 6. Booth_Panel 4.7 x 3.2, faces -Z, back on z 0. Cable_Drum radius 3, 2.9 wide, axis X, centred on the origin.
"""
SETP = {'_R': 'YardContA', '_B': 'YardContA', '_O': 'YardContB', '_G': 'YardContB', 'IBC': 'YardPropA', 'Transformer': 'YardPropA'}


def pnew(name): return Car(name, 'floor', texture_set=next((v for k, v in SETP.items() if name.endswith(k)), 'YardPropB'), density_class='machine')


def trap(x0, x1, pitch, deep, out, back):
    """(x, z) trapezoid sheet outline, closed at the back. out is the outer face."""
    n = round((x1-x0)/pitch); a = [(x0, out)]
    for i in range(n):
        c = x0+pitch*(i+.5); a += [(c-.30*pitch, out), (c-.18*pitch, out+deep), (c+.18*pitch, out+deep), (c+.30*pitch, out)]
    return a+[(x1, out), (x1, back), (x0, back)]


def casting(p, s, x, y, z=.0):
    p.bx(s, (x-.3, y-.24, z-.02), (x+.3, y+.24, z+.5), .03, 1); p.bx('TankDark', (x-.12, y-.08, z-.026), (x+.12, y+.08, z), .01, 1)


def c_side(c):
    p = pnew('Cont_Side_'+c); s = 'Cont'+c; p.strip(s, [(0, .4, 0), (0, 4.3, 0), (0, 8.2, 0)], [(x, -z) for x, z in trap(-5, 5, 1, .17, .05, .28)], (0, 0, 1), caps=True)
    p.bx(s, (-5, 0, 0), (5, .45, .3), .02, 1); p.bx(s, (-5, 8.12, 0), (5, 8.42, .3), .02, 1); p.bx('TankDark', (1.6, .05, -.012), (3.2, .34, .02), .01, 1); p.views = [(-25, 8)]; p.detail = (V(2, 1.4, 0), 2.6, -30, 8); return p


def c_roof(c):
    p = pnew('Cont_Roof_'+c); s = 'Cont'+c; p.strip(s, [(0, 0, 3.95), (0, 0, 0), (0, 0, -3.95)], [(x, z) for x, z in trap(-5, 5, 1, .09, 0, .16)], (0, 1, 0), caps=True); p.views = [(-25, 40)]; p.detail = (V(0, 0, -2), 3, -30, 40); return p


def c_ends(c, door):
    p = pnew(('Cont_Door_' if door else 'Cont_End_')+c); s = 'Cont'+c
    for x in (-1, 1):
        p.bx(s, (min(x*4, x*3.58), .4, 0), (max(x*4, x*3.58), 8.1, .42), .03, 1)
        for y in (.24, 8.26): casting(p, s, x*3.72, y)
    p.bx(s, (-3.5, 0, 0), (3.5, .42, .36), .02, 1); p.bx(s, (-3.5, 8.05, 0), (3.5, 8.46, .36), .02, 1)
    if not door:
        p.strip(s, [(0, .4, 0), (0, 8.08, 0)], [(x, -z) for x, z in trap(-3.6, 3.6, .9, .17, .06, .3)], (0, 0, 1), caps=True); p.views = [(-25, 8)]; p.detail = (V(2, 1.4, 0), 2.6, -30, 8); return p
    for x in (-1, 1):
        a, b = sorted((x*.03, x*3.56)); p.bx(s, (a, .46, .1), (b, 8.02, .3), .02, 1); p.bx('ContSeal', (a+.01, .43, .13), (b-.01, 8.05, .27), .01, 1)
        for y0, y1 in ((.62, 2.7), (2.95, 5.4), (5.65, 7.86)):                                 # pressed panels
            p.bx(s, (a+.16, y0, .06), (b-.16, y1, .12), .03, 2)
        for t in (.75, 2.35):                                                                  # lock rods, cams, guides, handles
            X = x*t; p.rod('ContRod', [(X, .3, -.05), (X, 8.18, -.05)], .075, 8)
            for y in (.52, 7.95): p.bx('ContRod', (X-.14, y-.14, -.14), (X+.14, y+.14, .06), .02, 1)
            for y in (1.9, 4.2, 6.6): p.bx('ContRod', (X-.17, y-.08, -.1), (X+.17, y+.08, .08), .015, 1)
            y = 3.5 if t < 1 else 3.0; p.rod('ContRod', [(X, y, -.12), (X+x*.25, y, -.17), (X+x*1.05, y-.06, -.17)], .06, 7); p.bx('ContRod', (min(X+x*.8, X+x*1.0), y-.2, -.14), (max(X+x*.8, X+x*1.0), y+.12, .08), .015, 1)
        for y in (1.1, 3.0, 5.2, 7.3): p.bx(s, (min(x*3.4, x*3.72), y-.17, -.05), (max(x*3.4, x*3.72), y+.17, .1), .02, 1)
    p.bx('ContPlate', (.62+.4, 5.9, .04), (1.95, 6.8, .065), .005, 1); p.views = [(-25, 8)]; p.detail = (V(1.4, 3.2, 0), 2.4, -30, 6); return p


def ibc():
    p = pnew('IBC'); s = 'IbcCage'
    for z in (-1.55, 0, 1.55): p.bx(s, (-1.92, .0, z-.13), (1.92, .12, z+.13), .02, 1)
    for x in (-1.75, 0, 1.75):
        for z in (-1.5, 1.5): p.bx(s, (x-.17, .1, z-.17), (x+.17, .42, z+.17), .02, 1)
    p.bx(s, (-1.94, .4, -1.69), (1.94, .52, 1.69), .02, 1); p.bx('IbcBottle', (-1.78, .5, -1.53), (1.78, 3.66, 1.53), .26, 4)
    up(p, 'IbcCap', [(.52, 3.62), (.52, 3.74), (.46, 3.74), (.46, 3.86), (.40, 3.89), (0, 3.89)], seg=20)
    for y in (.95, 1.75, 2.55, 3.35, 3.68): p.rod(s, [(-1.88, y, -1.63), (1.88, y, -1.63), (1.88, y, 1.63), (-1.88, y, 1.63)], .05, 6, closed=True)
    for i in range(8):
        x = -1.88+3.76*(i+.5)/8
        for z in (-1.66, 1.66): p.rod(s, [(x, .5, z), (x, 3.7, z)], .045, 6)
    for i in range(7):
        z = -1.63+3.26*(i+.5)/7
        for x in (-1.91, 1.91): p.rod(s, [(x, .5, z), (x, 3.7, z)], .045, 6)
    for z in (-.7, .7): p.rod(s, [(-1.88, 3.74, z), (1.88, 3.74, z)], .06, 6)
    p.bx('ContPlate', (-.75, 1.9, -1.72), (.75, 2.95, -1.69), .005, 1); disc_between(p, 'IbcCap', (0, .85, -1.5), (0, .85, -1.95), .26, 14); p.bx('ValveRed', (-.07, 1.08, -2.0), (.07, 1.16, -1.45), .02, 1); disc_between(p, 'IbcCap', (0, .85, -1.75), (0, 1.1, -1.75), .1, 10)
    p.views = [(-30, 15)]; p.detail = (V(0, 1.4, -1.6), 1.8, -30, 10); return p


def bushing(p, x, z, y, h, r, n):
    prof = [(r*.55, y)]
    for i in range(n): b = y+h*(i+.15)/n; prof += [(r*.5, b), (r, b+h*.28/n), (r*.96, b+h*.42/n), (r*.5, b+h*.62/n)]
    up(p, 'Porcelain', prof+[(r*.45, y+h), (0, y+h)], at=(x, 0, z), seg=16); up(p, 'ContRod', [(r*.62, y-.12), (r*.62, y+.06), (r*.4, y+.06)], at=(x, 0, z), seg=14); up(p, 'ContRod', [(r*.42, y+h-.03), (r*.42, y+h+.14), (.07, y+h+.16), (.07, y+h+.5), (0, y+h+.5)], at=(x, 0, z), seg=10)


def transformer():
    p = pnew('Transformer'); s = 'TransPaint'; p.bx('GroundKerbP', (-4.3, -.1, -4.7), (4.3, .7, 4.7), .05, 2)
    for z in (-1.3, 1.3): p.bx('ContRod', (-3.0, .7, z-.2), (3.0, .95, z+.2), .02, 1)
    p.bx(s, (-2.6, .95, -1.9), (2.6, 6.2, 1.9), .06, 2); p.bx(s, (-2.8, 6.15, -2.1), (2.8, 6.38, 2.1), .03, 1)
    for i in range(12):
        for z in (-2.0, 2.0): up(p, 'TankBolt', [(.07, 6.38), (.07, 6.47), (0, 6.47)], at=(-2.6+5.2*i/11, 0, z), seg=6, facet=True)
    for sz in (-1, 1):                                                                       # radiator banks, one each side
        for y in (1.75, 5.45): p.rod(s, [(-2.1, y, sz*2.35), (2.1, y, sz*2.35)], .2, 10); [p.rod(s, [(x, y, sz*1.8), (x, y, sz*2.4)], .15, 8) for x in (-1.6, 1.6)]
        for i in range(12): x = -2.05+4.1*i/11; a, b = sorted((sz*2.3, sz*3.65)); p.bx(s, (x-.055, 1.45, a), (x+.055, 5.75, b), .03, 1)
    for x in (-1.6, 0, 1.6): bushing(p, x, -.75, 6.4, 2.3, .42, 6)
    for x in (-1.5, -.5, .5, 1.5): bushing(p, x, 1.0, 6.4, .95, .27, 3)
    disc_between(p, s, (2.95, 7.6, -1.9), (2.95, 7.6, 2.1), .62, 20)                         # oil conservator
    for z in (-1.2, 1.3): p.bx(s, (2.45, 6.3, z-.1), (3.0, 7.2, z+.1), .02, 1)
    p.rod(s, [(2.95, 7.0, .1), (2.95, 6.75, .1), (2.3, 6.7, .1), (2.3, 6.3, .1)], .09, 8); disc_between(p, 'TankScale', (2.95, 7.6, -1.9), (2.95, 7.6, -1.95), .3, 16)
    p.bx(s, (-3.35, 2.0, -1.1), (-2.55, 4.7, 1.1), .04, 1); p.bx(s, (-3.4, 2.1, -1.0), (-3.33, 4.6, 1.0), .02, 1); p.bx('ContRod', (-3.5, 3.2, .7), (-3.38, 3.6, .8), .015, 1); p.bx('ContPlate', (-3.415, 3.9, -.5), (-3.395, 4.4, .3), .004, 1)
    for z in (-.6, 0, .6): p.rod('TankDark', [(-2.95, 2.05, z), (-2.95, .7, z)], .1, 8)
    p.views = [(-35, 12), (50, 14)]; p.detail = (V(0, 7, -1), 3, -35, 14); return p


def crate():
    p = pnew('Crate'); s = 'YardWood'; p.bx(s, (-1.88, .3, -1.88), (1.88, 3.88, 1.88), .01, 1)
    for f in range(4):
        q = [((-1, 0), (0, -1)), ((0, -1), (1, 0)), ((1, 0), (0, 1)), ((0, 1), (-1, 0))][f]; (ux, uz), (nx, nz) = q
        def bar(a, b, w=.2, out=1.99):                                                     # flat batten between two points on the face
            P = lambda u, y: (u*ux+nx*1.93, y, u*uz+nz*1.93); d = np.array(P(*b))-np.array(P(*a)); p.strip(s, [P(*a), P(*b)], [(-w, -.06), (w, -.06), (w, .06), (-w, .06)], (nx, 0, nz), caps=True)
        for y in (.5, 3.68): bar((-1.95, y), (1.95, y))
        for u in (-1.72, 1.72): bar((u, .7), (u, 3.48))
        bar((-1.45, .75), (1.45, 3.43), .17)
        for u in (-1.72, 1.72):
            for y in (.45, .6, 3.6, 3.75): p.bx('TankBolt', (u*ux+nx*2.0-.03, y-.03, u*uz+nz*2.0-.03), (u*ux+nx*2.0+.03, y+.03, u*uz+nz*2.0+.03), .005, 1)
    for i in range(6): p.bx(s, (-1.98+.665*i, 3.86, -1.98), (-1.98+.665*i+.63, 3.99, 1.98), .012, 1)
    for x in (-1.6, 0, 1.6): p.bx(s, (x-.2, 0, -1.9), (x+.2, .32, 1.9), .012, 1)
    p.views = [(-30, 18)]; p.detail = (V(-1, 2, -2), 2, -30, 14); return p


def pallet():
    p = pnew('Pallet'); s = 'YardWood'; rnd = np.random.default_rng(4)
    for i in range(7): x = -1.98+.57*i; d = rnd.uniform(-.02, .02); p.bx(s, (x, .43+d*.3, -1.7+d), (x+.5, .53+d*.3, 1.7+d), .01, 1)
    for z in (-1.5, 0, 1.5): p.bx(s, (-1.98, .33, z-.2), (1.98, .43, z+.2), .01, 1); p.bx(s, (-1.98, 0, z-.2), (1.98, .09, z+.2), .01, 1); [p.bx(s, (x-.27, .09, z-.2), (x+.27, .33, z+.2), .01, 1) for x in (-1.7, 0, 1.7)]
    p.views = [(-30, 25)]; p.detail = (V(-1, .4, -1.5), 1.6, -30, 20); return p


def drum():
    p = pnew('Drum'); prof = [(1.02, .04), (1.1, 0), (1.1, .1), (1.05, .13)]
    for y in (1.0, 2.0): prof += [(1.05, y-.1), (1.1, y-.03), (1.1, y+.03), (1.05, y+.1)]
    up(p, 'DrumPaint', [(0, .06)]+prof+[(1.05, 2.87), (1.1, 2.9), (1.1, 3.0), (1.02, 3.0), (1.02, 2.92), (0, 2.92)], seg=28); up(p, 'ContRod', [(.17, 2.9), (.17, 2.98), (0, 2.98)], at=(.62, 0, 0), seg=10); up(p, 'ContRod', [(.1, 2.9), (.1, 2.97), (0, 2.97)], at=(-.7, 0, .1), seg=8)
    p.bx('ContPlate', (-.4, 1.25, -1.085), (.4, 1.8, -1.0), .004, 1); p.views = [(-30, 20)]; p.detail = (V(0, 2.6, -.8), 1.5, -30, 25); return p


def tray():
    p = pnew('Spill_Tray'); s = 'TrayYellow'
    for q in ((-2.6, -2.3, 2.6, -2.12), (-2.6, 2.12, 2.6, 2.3), (-2.6, -2.12, -2.42, 2.12), (2.42, -2.12, 2.6, 2.12)): p.bx(s, (q[0], .2, q[1]), (q[2], 1.0, q[3]), .03, 2)
    p.bx(s, (-2.5, .2, -2.2), (2.5, .3, 2.2), .02, 1); p.bx('TankGrate', (-2.42, .84, -2.12), (2.42, .94, 2.12), .004, 1); [p.bx(s, (x-.35, 0, -2.1), (x+.35, .22, 2.1), .02, 1) for x in (-1.6, 1.6)]
    p.views = [(-30, 25)]; p.detail = (V(-1, .6, -2), 1.8, -30, 20); return p


def skip():
    p = pnew('Skip'); s = 'SkipPaint'
    def ring(hx, hz, y): return [(-hx, y, -hz), (hx, y, -hz), (hx, y, hz), (-hx, y, hz), (-hx, y, -hz)]
    p.quadgrid(s, [ring(4.9, 2.9, 3.85), ring(3.3, 2.7, .15)], down=True); p.quadgrid(s, [ring(4.8, 2.8, 3.85), ring(3.2, 2.6, .45)]); p.bx(s, (-3.3, .1, -2.7), (3.3, .3, 2.7), .02, 1); rnd = np.random.default_rng(9); h = rnd.uniform(1.5, 2.6, (9, 7)); h[[0, -1]] = 1.5; h[:, [0, -1]] = 1.6; p.quadgrid('SkipFill', [[(x, h[i, j], z) for i, x in enumerate(np.linspace(-3.85, 3.85, 9))] for j, z in enumerate(np.linspace(-2.76, 2.76, 7))])
    for z in (-1, 1): p.bx(s, (-5, 3.72, z*2.93-.12), (5, 4.0, z*2.93+.12), .03, 1); [p.bx(s, (x-.12, .5, min(z*2.75, z*3.02)), (x+.12, 3.75, max(z*2.75, z*3.02)), .02, 1) for x in (-2.8, -1, 1, 2.8)]
    for x in (-1, 1): p.bx(s, (x*4.9-.12, 3.72, -2.9), (x*4.9+.12, 4.0, 2.9), .03, 1)
    for z in (-1, 1):
        for x in (-1.9, 1.9): disc_between(p, 'ContRod', (x, 2.7, z*2.9), (x, 2.7, z*3.3), .17, 12); disc_between(p, 'ContRod', (x, 2.7, z*3.25), (x, 2.7, z*3.35), .27, 12)
    p.views = [(-30, 20)]; p.detail = (V(1.5, 2.6, -3), 2.4, -30, 12); return p


def cable_drum():
    p = pnew('Cable_Drum'); s = 'YardWood'
    for x in (-1, 1):
        a, b = sorted((x*1.12, x*1.28)); n = 9; w = 6/n                                      # sawn boards, cut to the circle
        for i in range(n):
            z0, z1 = -3+w*i+.012, -3+w*(i+1)-.012; h0, h1 = (math.sqrt(max(0, 9-z*z)) for z in (z0, z1)); m0, m1 = max(h0, .25), max(h1, .25); p.extrude_x(s, [(z0, -m0), (z1, -m1), (z1, m1), (z0, m0)], a, b)
        a, b = sorted((x*1.28, x*1.42))
        for y in (-1.5, 1.5): p.bx(s, (a, y-.28, -2.45), (b, y+.28, 2.45), .012, 1)
        for i in range(8): t = TAU*(i+.5)/8; disc_between(p, 'TankBolt', (x*1.27, 1.35*math.sin(t), 1.35*math.cos(t)), (x*1.36, 1.35*math.sin(t), 1.35*math.cos(t)), .09, 8)
        disc_between(p, 'TankDark', (x*1.27, 0, 0), (x*1.33, 0, 0), .3, 14)
    prof = [(0, -1.1)]
    for i in range(9): c = -1.1+2.2*(i+.5)/9; prof += [(1.95, c-.115), (2.05, c-.06), (2.05, c+.06), (1.95, c+.115)]
    p.lathe_dir('ContSeal', np.array((0., 0, 0)), np.array((1., 0, 0)), prof+[(0, 1.1)], 28); p.rod('ContSeal', [(.9, 2.0, .3), (.95, 2.12, -.4), (1.0, 1.75, -1.1), (1.02, 1.2, -1.7)], .11, 8); p.views = [(-50, 14)]; p.detail = (V(1, 1.4, -1.5), 2.6, -50, 14); return p


def booth():
    p = pnew('Booth_Panel'); s = 'BoothPaint'; p.bx(s, (-2.35, 0, -.05), (2.35, 3.2, 0), .01, 1)
    for a, b in ((-2.35, -2.2), (2.2, 2.35), (-.07, .07)): p.bx(s, (a, 0, -.14), (b, 3.2, -.02), .02, 1)
    for a, b in ((0, .16), (3.04, 3.2)): p.bx(s, (-2.35, a, -.15), (2.35, b, -.02), .02, 1)
    for x in (-1.13, 1.13): p.bx(s, (x-.86, .42, -.1), (x+.86, 2.8, -.03), .05, 2)
    for x in (-2.27, 0, 2.27):
        for y in np.linspace(.35, 2.85, 6): screw(p, x, y, -.14, .04)
    p.views = [(-25, 8)]; p.detail = (V(-1, 1.4, -.1), 1.6, -30, 8); return p


# ------------------------------------------------------------------ surfaces
def boxpaint(nb, base):
    """Sea container paint: sun-chalked, dented, rust weeping from every edge and scrape, black runs from the roof."""
    col, r, m, h = outdoor(nb, base, .55, .75, .0, 1.4, streaks=.45); n, k, f = nb.noise(2.1, 7, .68, seed=161), nb.noise(24, 7, .72, seed=162), nb.noise(130, 4, .6, seed=163)
    col = nb.mixc(nb.smooth(n, .42, .74, 0, .45), col, [min(1, c*1.35+.05) for c in base]); ru = nb.smooth(nb.add(nb.mul(n, .5), nb.mul(k, .5)), .585, .64); col = nb.mixc(ru, col, nb.mixc(f, (.105, .040, .018), (.26, .112, .042)))
    w = nb.mul(nb.smooth(nb.noise(12, 7, .7, stretch=(1, 1, .04), seed=164), .54, .72), .6); col = nb.mixc(w, col, (.14, .062, .028)); return col, nb.mixf(ru, r, .93), 0.0, nb.add(nb.add(h, nb.mul(ru, nb.add(.08, nb.mul(f, .25)))), nb.mul(n, .25))


def timber(nb):
    """Weathered softwood: grain along the longer board direction is not known, so it runs along X with knots, grey bloom, black damp ends."""
    a = nb.noise(6, 8, .68, stretch=(.08, 1, 1), seed=171); g = nb.noise(60, 6, .7, stretch=(.03, 1, 1), seed=172); k, b = nb.noise(11, 7, .7, seed=173), nb.noise(3, 6, .65, seed=174)
    col = nb.mixc(a, (.115, .078, .046), (.255, .190, .122)); col = nb.mixc(nb.mul(nb.smooth(g, .42, .62), .5), col, (.055, .038, .024)); col = nb.mixc(nb.smooth(b, .42, .68, 0, .55), col, (.165, .158, .140)); col = nb.mixc(nb.smooth(k, .60, .74, 0, .7), col, (.036, .030, .022))
    return nb.mixc(nb.smooth(nb.ao(.06), .85, .35, 0, .85), col, (.022, .018, .013)), .88, 0.0, nb.add(nb.mul(g, .3), nb.mul(a, .1))


def bottle(nb):
    """Milky plastic with old liquor standing in it."""
    Y = nb.math('DIVIDE', nb.xyz()[2], STUD); n, k = nb.noise(4, 7, .68, seed=181), nb.noise(22, 7, .7, seed=182); lv = nb.add(Y, nb.mul(nb.sub(n, .5), .12)); full = nb.smooth(lv, 2.06, 2.0); tide = nb.smooth(nb.math('ABSOLUTE', nb.sub(lv, 2.25)), .22, .0)
    col = nb.mixc(n, (.44, .43, .375), (.60, .59, .53)); col = nb.mixc(full, col, nb.mixc(k, (.050, .052, .026), (.105, .102, .052))); col = nb.mixc(nb.mul(tide, .5), col, (.17, .15, .08)); col = nb.mixc(nb.smooth(k, .54, .74, 0, .6), col, (.14, .135, .09))
    return nb.mixc(nb.smooth(nb.ao(.1), .85, .4, 0, .6), col, (.05, .048, .03)), .42, 0.0, nb.mul(n, .1)


def rubble(nb):
    a, k = nb.vor(16, 'F1', 'Distance'), nb.noise(20, 7, .7, seed=191); c = nb.n('ShaderNodeHueSaturation', 'Color', Saturation=.25, Value=.7, Color=nb.vor(16, 'F1', 'Color')); return nb.mixc(nb.smooth(a, .3, .5), nb.mixc(.5, (.10, .085, .066), c), nb.mixc(k, (.018, .015, .011), (.05, .04, .028))), .95, 0.0, nb.mul(a, -1.0)


def props_specs():
    d = tank_specs(); keep = {k: d[k] for k in ('TankGrate', 'TankDark', 'TankBolt', 'TankScale')}
    return {**keep, 'ContR': (boxpaint, dict(base=(.165, .045, .026))), 'ContB': (boxpaint, dict(base=(.030, .062, .098))), 'ContO': (boxpaint, dict(base=(.200, .118, .026))), 'ContG': (boxpaint, dict(base=(.058, .080, .038))), 'WallScrew': wall_specs()['WallScrew'],
            'ContRod': (outdoor, dict(base=(.13, .135, .13), rough=.5, rust=.8, foot_y=-9.0, foot_h=.5, zinc=True)), 'ContSeal': (rubber, dict(base=(.02, .02, .02))), 'ContPlate': (outdoor, dict(base=(.40, .39, .345), rough=.55, rust=.3, foot_y=-9.0, foot_h=.5)),
            'IbcCage': (outdoor, dict(base=(.20, .21, .21), rough=.5, rust=.8, foot_y=0, foot_h=.8, zinc=True)), 'IbcBottle': (bottle, {}), 'IbcCap': (rubber, dict(base=(.018, .018, .018))), 'ValveRed': (pipelike, dict(base=(.30, .026, .018), rust=.4)),
            'TransPaint': (shellpaint, dict(base=(.090, .112, .092), h=30.0, rust=.6, chalk=.3, joints=False)), 'Porcelain': (outdoor, dict(base=(.17, .068, .040), rough=.2, rust=0, foot_y=-9.0, foot_h=.5, streaks=.5)), 'GroundKerbP': (cement, dict(lo=(.10, .098, .086), hi=(.20, .194, .170), stain=.8)),
            'YardWood': (timber, {}), 'DrumPaint': (boxpaint, dict(base=(.028, .060, .100))), 'TrayYellow': (outdoor, dict(base=(.40, .27, .045), rough=.6, rust=0, foot_y=0, foot_h=.7, streaks=.5)), 'SkipPaint': (boxpaint, dict(base=(.24, .150, .030))), 'SkipFill': (rubble, {}), 'BoothPaint': (shellpaint, dict(base=(.105, .122, .120), h=30.0, rust=.5, chalk=.3, joints=False))}


PR_SHOTS = [('box', (-19, 7, -22), (0, 4, 0), 36), ('door', (-20, 5, 9), (-10, 4, 0), 40), ('ibc', (15, 4.5, -8), (18, 2, 0), 40), ('trans', (22, 8, -14), (32, 4.6, 0), 40), ('small', (4, 6, -26), (13, 1.4, -14), 40), ('skip', (22, 8, -33), (31, 2, -16), 42)]


def props_main():
    props = [f for c in 'RBOG' for f in (c_side(c), c_roof(c), c_ends(c, True), c_ends(c, False))]+[ibc(), transformer(), crate(), pallet(), drum(), tray(), skip(), booth(), cable_drum()]
    if '--shape' in ARGS: return run_kit('YardProps', props, props_specs())
    if '--clay' in ARGS or '--assembled' in ARGS:
        T = lambda x, y, z=0: Matrix.Translation(V(x, y, z)); R = lambda d: Matrix.Rotation(math.radians(d), 4, 'Z'); want = {}
        add = lambda n, *m: want.setdefault(n, []).extend(m)
        def box(c, x, y, z):
            B = T(x, y, z); add('Cont_Side_'+c, B @ T(-5, 0, -3.96), B @ T(5, 0, -3.96), B @ R(180) @ T(-5, 0, -3.96), B @ R(180) @ T(5, 0, -3.96)); add('Cont_Roof_'+c, B @ T(-5, 8.4), B @ T(5, 8.4)); add('Cont_Door_'+c, B @ R(90) @ T(0, 0, -10)); add('Cont_End_'+c, B @ R(-90) @ T(0, 0, -10))
        box('R', 0, 0, 0); box('B', 0, 8.5, 0); box('O', 0, 0, 12); box('G', 0, 8.5, 12); add('IBC', T(18, 0), T(22.5, 0)); add('Transformer', T(32, 0)); add('Crate', T(9, 0, -14)); add('Pallet', T(14, 0, -15), T(14, .55, -15)); add('Drum', T(18, 0, -14), T(5, 0, -14)); add('Spill_Tray', T(22, 0, -13)); add('Skip', T(34, 0, -14)); add('Cable_Drum', T(27, 3, -21)); add('Booth_Panel', T(9, 0, -8), T(13.7, 0, -8))
        return stage(props, want, PR_SHOTS, '--clay' in ARGS)
    sets = sorted({p.texture_set for p in props}); return run_kit('YardProps', props, props_specs(), resolutions={k: (1024, 512) if '--draft' in ARGS else (4096, 2048) for k in sets})


if not os.environ.get('BW_NOMAIN'):
    props_main()
