# kit-requires: yard_car.py
# kit-requires: yard_truck.py
"""R65 lift room, batch 1: crane, high-bay lamp, workbench, notice board, drum rack. GREY STAGE, no paint yet.

Studs, car axes: X right, Y up, the side a player looks at is -Z. 28 cm a stud.
Floor props: origin on the floor. Notice board: origin in the middle of its back. Lamp: origin in the middle of its rim.
Crane: origin in the middle of the bridge, girders along X, 61.5 long like the old SH_CraneBridge.
"""
S, W, D, B, R = 'HallSteel', 'HallWood', 'HallDark', 'HallBolt', 'HallPaper'
DRUM_R, DRUM_H = 1.045, 1.56                          # 584 x 876 mm


def up(p, s, prof, at=(0, 0, 0), seg=24): return p.lathe(s, [(r*STUD, y*STUD) for r, y in prof], V(*at), seg=seg)
def hexnut(p, c, r=.06): p.disc_z(B, c, [(r, -.01), (r, r*.7), (r*.8, r*.9), (0, r*.9)], -1, 6)


def tilt(p, s, c, size, deg, bevel=.0, seg=1):
    """Flat thing on a wall, turned by deg in its own plane."""
    p.box(s, tuple(q*STUD for q in (size[0], size[2], size[1])), V(*c), (0, math.radians(deg), 0), bevel=bevel*STUD, seg=seg)


def bench():
    p = Car('HallBench', 'floor', texture_set='HallBench', density_class='machine')
    for i in range(4): p.bx(W, (-3, 2.9, -1.1+.55*i), (3, 3.1, -.565+.55*i), .025)                          # four planks
    for x in (-2.8, 2.8):
        for z in (-.92, .92): p.bx(S, (x-.1, 0, z-.1), (x+.1, 2.9, z+.1), .025); p.bx(S, (x-.2, 0, z-.2), (x+.2, .06, z+.2), .015, 1)
        p.bx(S, (x-.08, .55, -.9), (x+.08, .72, .9), .02, 1); p.bx(S, (x-.08, 2.68, -.9), (x+.08, 2.88, .9), .02, 1)
    for z in (-.92, .92): p.bx(S, (-2.75, 2.66, z-.07), (2.75, 2.89, z+.07), .02, 1); p.bx(S, (-2.75, .55, z-.06), (2.75, .7, z+.06), .02, 1)
    for i in range(5): p.bx(W, (-2.7, .71, -.88+.36*i), (2.7, .79, -.57+.36*i), .015, 1)                       # lower shelf
    p.bx(S, (1.05, 1.5, -.98), (2.65, 2.66, .8), .03, 1)                                                         # drawers
    for y in (1.56, 2.12):
        p.bx(S, (1.12, y, -1.04), (2.58, y+.5, -.96), .025); p.rod(D, [(1.6, y+.32, -1.03), (1.6, y+.32, -1.13), (2.1, y+.32, -1.13), (2.1, y+.32, -1.03)], .025, 6)
    # vice, bolted to the front left corner. Shape after the Samsonia No 37 of 1929 (Science Museum co46002)
    x = -2.0; up(p, D, [(0, 3.09), (.36, 3.09), (.36, 3.16), (.25, 3.2), (.21, 3.28), (0, 3.28)], at=(x, 0, -.66), seg=16)      # turning foot
    p.bx(D, (x-.23, 3.2, -.96), (x+.23, 3.62, -.36), .11); p.bx(D, (x-.33, 3.5, -.98), (x+.33, 3.74, -.78), .05)                # round fixed body, back jaw
    p.bx(B, (x-.12, 3.36, -1.4), (x+.12, 3.52, -.02), .015, 1)                                                                # slide, comes out at the back
    p.bx(D, (x-.22, 3.14, -1.46), (x+.22, 3.6, -1.2), .09); p.bx(D, (x-.33, 3.5, -1.42), (x+.33, 3.74, -1.24), .05)             # front jaw
    for z0, z1 in ((-1.02, -.96), (-1.26, -1.2)): p.bx(B, (x-.34, 3.62, z0), (x+.34, 3.79, z1), .008, 1)                       # jaw plates
    p.disc_z(B, (x, 3.32, -1.44), [(0, -.02), (.09, -.02), (.09, .05), (.06, .1), (.1, .17), (.1, .27), (.05, .32), (0, .32)], -1, 10)
    p.rod(B, [(x-.46, 3.18, -1.66), (x+.36, 3.49, -1.66)], .026, 6)                                                           # bar through the boss
    for a, y in ((-.47, 3.176), (.37, 3.494)): up(p, B, [(0, -.055), (.05, -.03), (.05, .03), (0, .055)], at=(x+a, y, -1.66), seg=8)
    # tool board
    p.bx(W, (-2.85, 3.35, 1.02), (2.85, 5.6, 1.08), .012, 1)
    for a, b in (((-2.93, 3.27, .97), (2.93, 3.37, 1.12)), ((-2.93, 5.55, .97), (2.93, 5.65, 1.12)), ((-2.93, 3.35, .97), (-2.83, 5.57, 1.12)), ((2.83, 3.35, .97), (2.93, 5.57, 1.12))): p.bx(W, a, b, .015, 1)
    for i, (tx, L) in enumerate(((-2.4, 1.2), (-2.05, 1.05), (-1.72, .92), (-1.42, .8), (-1.15, .68))):            # spanners
        p.bx(B, (tx-.05, 5.2-L, .95), (tx+.05, 5.2, .99), .012, 1)
        for y in (5.2-L, 5.2): p.disc_z(B, (tx, y, .99), [(.055, 0), (.12, 0), (.12, .05), (.055, .06), (.055, 0)], -1, 10)
        p.rod(D, [(tx, 5.2, 1.03), (tx, 5.2, .9), (tx, 5.25, .88)], .016, 4)
    for tx in (-.65, .0):                                                                                  # hammers
        p.rod(W, [(tx, 3.75, .93), (tx, 4.3, .93), (tx, 5.02, .93)], .05, 8); p.bx(D, (tx-.27, 4.98, .85), (tx+.2, 5.18, 1.01), .03, 1)
        for e in (-.09, .09): p.rod(D, [(tx+e, 4.94, 1.03), (tx+e, 4.94, .82), (tx+e, 4.99, .8)], .016, 4)
    p.strip(B, [(.6, 4.95, .97), (2.3, 4.62, .97)], [(-.012, -.24), (.012, -.24), (.012, .14), (-.012, .14)], (0, 0, 1), caps=True)   # saw
    p.bx(W, (2.2, 4.3, .91), (2.55, 4.9, 1.02), .04, 1)
    for i in range(6): tx = .75+.28*i; p.rod(B, [(tx, 3.62, .93), (tx, 4.02, .93)], .02, 5); p.rod(D, [(tx, 4.0, .93), (tx, 4.3, .93)], .05, 7)
    p.bx(W, (.6, 3.98, .86), (2.35, 4.04, 1.02), .012, 1)
    # on the bench and under it
    p.bx(D, (.35, 3.1, .15), (2.05, 3.5, .8), .03, 1); p.bx(D, (.32, 3.5, .12), (2.08, 3.58, .83), .025, 1); p.rod(B, [(.9, 3.57, .47), (.9, 3.74, .47), (1.5, 3.74, .47), (1.5, 3.57, .47)], .03, 8)
    up(p, S, [(0, 3.1), (.15, 3.1), (.16, 3.12), (.16, 3.42), (.135, 3.42), (.135, 3.14), (0, 3.14)], at=(-.75, 0, .35), seg=14); p.rod(S, [(-.59, 3.36, .35), (-.5, 3.34, .35), (-.5, 3.2, .35), (-.6, 3.17, .35)], .02, 5)
    p.bx(W, (-.75, 3.1, -.75), (-.05, 3.13, .15), .01, 1); p.bx(R, (-.71, 3.13, -.7), (-.1, 3.14, .02), 0)
    for tx, r, h in ((-2.2, .3, .55), (-1.5, .3, .55), (-.7, .36, .75)): up(p, S, [(0, .79), (r+.015, .79), (r, .83), (r, .75+h), (r+.02, .79+h), (r-.03, .8+h), (r-.05, .75+h), (0, .75+h)], at=(tx, 0, .1), seg=18)
    for e in (-1, 1):
        for y in (3.5, 5.4): hexnut(p, (e*2.7, y, 1.02), .045)
    return p


def board():
    """Framed board after the Rolls-Royce factory board of 1942 and the one in Yardley Wood bus garage: sheets overlap, curl off at the
    bottom, and one hangs askew from a corner pin."""
    p = Car('HallNoticeBoard', 'wall', texture_set='HallBoards', density_class='machine')
    p.bx(W, (-1.74, -1.04, -.05), (1.74, 1.04, 0), 0)
    for a, b in (((-1.8, -1.1, -.14), (1.8, -.98, 0)), ((-1.8, .98, -.14), (1.8, 1.1, 0)), ((-1.8, -1.0, -.14), (-1.68, 1.0, 0)), ((1.68, -1.0, -.14), (1.8, 1.0, 0))): p.bx(W, a, b, .02)
    # x, y of the pin, width, height, turn in degrees, pin off the middle, layer, how far the bottom edge stands off
    for x, y, w, h, t, o, k, c in ((-1.2, .84, .72, .98, 1.5, 0, 0, .1), (-.42, .8, .68, .74, -2, 0, 0, 0), (-.62, .2, .62, .9, 3, 0, 1, .16), (.38, .83, .74, 1.04, -1, 0, 0, .05),
                                   (1.2, .84, .62, .8, 2, 0, 0, 0), (.98, .12, .7, .74, -2.5, 0, 1, .12), (-1.28, -.3, .5, .36, -3, 0, 0, 0), (.16, -.34, .46, .5, 11, -.17, 2, 0)):
        a = math.radians(t); dx, dy = -math.sin(a), -math.cos(a); z = -.054-.014*k
        cx, cy = x-o*math.cos(a), y+o*math.sin(a)                                                           # middle of the sheet's top line
        pt = lambda d, q: (cx+dx*d, cy+dy*d, z-q)
        path = [pt(-.06, 0), pt(h*.55, 0), pt(h*.8, c*.35), pt(h-.06, c)] if c else [pt(-.06, 0), pt(h-.06, 0)]
        p.strip(R, path, [(-.003, -w/2), (.003, -w/2), (.003, w/2), (-.003, w/2)], (0, 0, 1), caps=True)
        p.disc_z(B, (x, y, z), [(.034, -.004), (.03, .05), (0, .062)], -1, 6)
    for x in (-1.6, 1.6): p.disc_z(B, (x, 1.04, -.135), [(0, -.01), (.04, -.01), (.035, .015), (0, .02)], -1, 8)
    return p


def drum(p, x, y, tap):
    H, r = DRUM_H, DRUM_R; k = r-.028
    half = [(k, .0), (k, .46), (r, .515), (k, .57), (k, 1.46), (r, 1.5), (r, H), (r-.05, H), (r-.055, H-.09), (0, H-.09)]
    p.disc_z(S, (x, y, 0), [(a, -h) for a, h in reversed(half)]+half[1:], -1, 32)
    p.disc_z(B, (x, y-.68, -H+.09), [(.13, -.01), (.13, .05), (.1, .065), (0, .065)], -1, 10); p.disc_z(B, (x+.1, y+.72, -H+.09), [(.07, -.01), (.07, .04), (0, .05)], -1, 8)
    if tap:                                                                                                 # brass tap in the large hole
        q, z = y-.68, -H+.03; p.disc_z(B, (x, q, z), [(.06, 0), (.06, .2), (.1, .2), (.1, .36), (.05, .4), (.05, .52), (0, .52)], -1, 10)
        p.rod(B, [(x, q, z-.46), (x, q-.05, z-.53), (x, q-.2, z-.54)], .05, 8); p.rod(B, [(x, q+.06, z-.28), (x, q+.2, z-.28)], .03, 6); p.rod(B, [(x-.13, q+.2, z-.28), (x+.13, q+.2, z-.28)], .028, 6)


def rack():
    p = Car('HallDrumRack', 'floor', texture_set='HallDrums', density_class='machine')
    lo, hi = 1.55, 3.9
    for x in (-2.42, 2.42):
        for z in (-1.0, 1.0): p.bx(D, (x-.09, 0, z-.09), (x+.09, 5.2, z+.09), .022); p.bx(D, (x-.22, 0, z-.22), (x+.22, .06, z+.22), .015, 1)
        for y in (.2, 2.6, 4.9): p.bx(D, (x-.07, y, -.95), (x+.07, y+.16, .95), .02, 1)
        p.strip(D, [(x, .4, -.9), (x, 2.6, .9)], [(-.02, -.07), (.02, -.07), (.02, .07), (-.02, .07)], (1, 0, 0), caps=True)
    for c, xs in ((lo, (-1.2, 1.2)), (hi, (0,))):
        t = c-DRUM_R
        for z in (-.85, .85):
            p.bx(D, (-2.38, t-.18, z-.09), (2.38, t, z+.09), .02)
            for x in xs:
                for e in (-1, 1): p.bx(D, (min(x+e*.8, x+e*.98), t-.01, z-.07), (max(x+e*.8, x+e*.98), t+.34, z+.07), .02, 1)
        for x in xs: drum(p, x, c, c == lo)
    p.bx(S, (-2.0, .0, -2.55), (2.0, .05, -1.5), .012, 1)                                                      # drip tray
    for a, b in (((-2.0, 0, -2.55), (2.0, .2, -2.5)), ((-2.0, 0, -1.55), (2.0, .2, -1.5)), ((-2.0, 0, -2.52), (-1.95, .2, -1.53)), ((1.95, 0, -2.52), (2.0, .2, -1.53))): p.bx(S, a, b, .012, 1)
    return p


def lamp():
    """Enamel bell shade with a tapering neck and a ribbed cast cap, after a Thorlux works lamp of the 1940s (40 cm wide, ours is 45).
    Rim at y 117.5, 15 studs over the floor, seven in the room: stays small. Nothing below the rim, the light sits .05 under it."""
    p = Car('HallHighBay', 'ceiling', texture_set='HallHigh', density_class='large')
    up(p, S, [(0, 1.0), (.2, 1.0), (.34, .75), (.65, .4), (.785, .02), (.8, .0), (.82, .02), (.8, .07), (.775, .2), (.69, .42), (.53, .63), (.36, .8), (.27, .97), (.215, 1.36), (0, 1.36)], seg=20)
    up(p, B, [(0, 1.32), (.25, 1.32), (.25, 1.4), (.2, 1.42), (.24, 1.46), (.23, 1.52), (.12, 1.58), (0, 1.58)], seg=12)             # ribbed cap
    p.rod(D, [(0, 1.54, 0), (0, 2.38, 0)], .045, 7); up(p, D, [(0, 2.34), (.16, 2.35), (.18, 2.42), (0, 2.42)], seg=10)
    up(p, R, [(0, .2), (.13, .23), (.2, .4), (.15, .58), (.08, .72), (.08, 1.02), (0, 1.02)], seg=10)                              # bulb
    return p


def crane():
    p = Car('HallCrane', 'ceiling', texture_set='HallHigh', density_class='large'); L = 30.2
    for z in (-1.1, 1.1):                                                                                  # two plate girders
        p.bx(S, (-L, -.8, z-.05), (L, .78, z+.05), .012, 1); p.bx(S, (-L, -.9, z-.27), (L, -.79, z+.27), .03, 1); p.bx(S, (-L, .77, z-.27), (L, .88, z+.27), .03, 1); p.bx(D, (-L+.4, .87, z-.06), (L-.4, 1.0, z+.06), .02, 1)
        for i in range(15): x = -28+4*i; [p.bx(S, (x-.03, -.8, min(z+e*.05, z+e*.24)), (x+.03, .78, max(z+e*.05, z+e*.24)), 0) for e in (-1, 1)]
    for s in (-1, 1):                                                                                      # end carriages
        x = s*30.3; p.bx(S, (x-.38, -.85, -1.95), (x+.38, .15, 1.95), .05)
        for z in (-1.45, 1.45):
            p.disc_x(D, (x-.16, -.72, z), [(0, 0), (.44, 0), (.5, .02), (.5, .07), (.42, .09), (.42, .24), (.5, .26), (.5, .31), (.44, .33), (0, .33)], 1, 20)
            for e in (-1, 1): p.disc_x(B, (x+e*.37, -.6, z), [(.17, 0), (.17, .06), (.13, .09), (0, .09)], e, 16)
        for z in (-1.95, 1.95): p.bx(W, (x-.14, -.45, min(z, z*1.13)), (x+.14, -.15, max(z, z*1.13)), .04)                    # buffers
    X = 6.0                                                                                                # crab
    for z in (-1.1, 1.1):
        p.bx(D, (X-1.5, 1.2, z-.12), (X+1.5, 1.45, z+.12), .025)
        for e in (-1, 1): p.disc_z(D, (X+e*1.1, 1.24, z+.1), [(0, 0), (.24, 0), (.3, .02), (.3, .05), (.24, .07), (.24, .18), (0, .18)], -1, 16)
    for x in (X-1.4, X+1.4): p.bx(D, (x-.1, 1.2, -1.1), (x+.1, 1.44, 1.1), .025)
    g = [(0, -.92), (.42, -.92), (.42, -.86)]+[e for i in range(6) for e in ((.34, -.8+.28*i), (.3, -.66+.28*i))]+[(.42, .86), (.42, .92), (0, .92)]
    p.disc_z(S, (X-.3, 1.75, 0), g, -1, 18); p.bx(D, (X-.62, 1.4, -1.2), (X+.05, 2.0, -.96), .04); p.bx(D, (X-.62, 1.4, .96), (X+.05, 2.0, 1.2), .04)
    p.disc_z(D, (X+.85, 1.8, -.1), [(0, -.6), (.3, -.6), (.36, -.55), (.36, .5), (.3, .56), (.12, .58), (.12, .8), (0, .8)], -1, 16); p.bx(D, (X+.6, 1.4, -.5), (X+1.1, 1.55, .5), .025)
    p.bx(S, (X-.05, 1.42, -1.3), (X+1.15, 2.2, -.9), .06)                                                      # gear case
    for x, z in ((X-.6, -.25), (X-.6, .25), (X, -.25), (X, .25)): p.rod(D, [(x, 1.6, z), (x, -1.62, z)], .028, 6)
    p.bx(S, (X-.72, -2.2, -.32), (X+.12, -1.55, .32), .08)                                                     # hook block
    for z in (-.25, .25): p.disc_z(D, (X-.3, -1.62, z+.05), [(0, 0), (.36, 0), (.36, .03), (.3, .05), (.36, .07), (.36, .1), (0, .1)], -1, 18)
    p.rod(D, [(X-.3, -2.15, 0), (X-.3, -2.5, 0), (X-.08, -2.68, 0), (X-.03, -2.92, 0), (X-.18, -3.14, 0), (X-.42, -3.14, 0), (X-.57, -2.95, 0), (X-.56, -2.8, 0)], .085, 9)
    # the load is painted in white on the girder web between the stiffeners at x 4 and 8, like at Claymills: no plate
    return p


PLACE = {'HallBench': [(0, 0, 0)], 'HallDrumRack': [(7.6, 0, -.4)], 'HallNoticeBoard': [(-6.4, 4.6, 1.1)], 'HallHighBay': [(-13, 5.4, 0)], 'HallCrane': [(0, 40, 0)]}
SHOTS = [('bench', (-4.4, 6.0, -9.2), (.1, 2.75, 0), 46), ('rack', (3.0, 5.4, -11.2), (7.6, 2.3, -.9), 40), ('board', (-7.4, 5.0, -4.4), (-6.4, 4.6, 1.1), 40),
         ('lamp', (-15.2, 4.4, -5.6), (-13, 6.5, 0), 34), ('crab', (10, 44, -10.5), (6, 40, 0), 44), ('crane', (20, 27, -22), (22, 39.5, 0), 58)]
TONE = {S: (.42, .43, .42), W: (.34, .27, .19), D: (.13, .135, .14), B: (.3, .3, .29), R: (.62, .6, .53)}                         # grey pictures only


def hall_main():
    global finish_prop
    plain = finish_prop
    def tinted(*a, **k):
        for n, c in TONE.items():
            if n in SURFMAT: SURFMAT[n].mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (*c, 1)
        return plain(*a, **k)
    finish_prop = tinted
    props = [bench(), board(), rack(), lamp(), crane()]
    for q in props: print('TRIS', q.name, sum(sum(len(f.verts)-2 for f in b.faces) for b in q.parts.values()), flush=True)
    stage(props, {k: [Matrix.Translation(V(*c)) for c in v] for k, v in PLACE.items()}, SHOTS, True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'grey.blend'))                                                          # for inside_out.py


if not os.environ.get('BW_NOMAIN'):
    hall_main()
