# kit-requires: yard_car.py
# kit-requires: yard_truck.py
# kit-requires: hall_lift_a.py
# kit-requires: hall_paint.py
"""R65 lift room: the workbench, painted. Shapes from hall_lift_a.py, chips, rust and prints from hall_paint.py (copied from floor3's library).

  BW_NOMAIN=1 blender -b --factory-startup --python <out.py> -- <folder> --dry      surfaces build, triangles, nothing rendered
  BW_NOMAIN=1 blender ...                                        -- <folder> --look     pictures straight from the surfaces, no bake
  BW_NOMAIN=1 blender ...                                        -- <folder>            bake, one 2048 sheet

Studs, Blender axes: x = -X of the drawing (vice at x 2), y to the wall, z up. Every mark has a cause and a place.
"""
FRAME, SAGE, SAGEDARK, RED, IRON = (.062, .088, .072), (.175, .205, .16), (.045, .06, .047), (.15, .026, .019), (.034, .046, .05)
CREAM, GREEN = (.42, .37, .25), (.07, .13, .095)


def laid(nb, im, x0, y0, w, h):
    """A drawing laid on a level face, by position in studs."""
    p = studs(nb); v = nb.n('ShaderNodeCombineXYZ', 0, X=nb.mul(nb.sub(p[0], x0), 1 / w), Y=nb.mul(nb.sub(p[1], y0), 1 / h), Z=0.0)
    return nb.xyz(nb.n('ShaderNodeTexImage', 'Color', _image=im, _extension='CLIP', _interpolation='Cubic', Vector=v))[0]


def timber(nb, seed=0.0, first=-1.1, pitch=.55, oil=(), cuts=(), holes=(), cups=(), drips=(), dust=.3, grey=.7, dark=1.0, shine=()):
    """Planks along x. Grain differs from plank to plank. oil and shine = [(centre, half size, amount)], cuts = [(x, length, lean, depth)] from the front edge,
    holes = [(x, y, r)], cups = [(x, y, r, half width, colour, amount)], drips = [(x, y, r, colour)]."""
    x, y, z = pos = studs(nb); n = nb.nrm(); top = nb.smooth(n[2], .55, .9)
    k = nb.math('FLOOR', nb.mul(nb.sub(y, first), 1 / pitch)); r1 = nb.math('FRACT', nb.mul(nb.math('SINE', nb.add(nb.mul(k, 12.99), seed + 1.0)), 43758.5))      # one number a plank
    v = nb.n('ShaderNodeCombineXYZ', 0, X=nb.add(nb.mul(x, STUD), nb.mul(k, 3.71)), Y=nb.mul(y, STUD), Z=nb.mul(z, STUD))
    band, line, pore = nb.noise(16, 5, .6, vec=v, stretch=(.12, 1, 1), dist=.6, seed=seed), nb.noise(70, 6, .68, vec=v, stretch=(.05, 1, 1), dist=.3, seed=seed + 2.0), nb.noise(210, 3, .6, vec=v, stretch=(.06, 1, 1), seed=seed + 4.0)
    big, fine = nb.noise(5, 6, .62, seed=seed + 6.0), nb.noise(90, 5, .62, seed=seed + 8.0)
    col = nb.mixc(band, [c * dark for c in (.075, .046, .026)], [c * dark for c in (.17, .112, .066)]); col = nb.mixc(nb.smooth(line, .5, .72, 0, .6), col, [c * dark for c in (.045, .028, .017)]); col = nb.mixc(nb.mul(nb.sub(r1, .5), .5), col, (.2, .15, .1))
    back = nb.mul(nb.smooth(nb.add(y, nb.mul(nb.sub(big, .5), 1.3)), .1, .95), grey); back = nb.mul(back, nb.smooth(nb.add(line, nb.mul(big, .3)), .3, .6)); col = nb.mixc(back, col, nb.mixc(line, (.21, .19, .155), (.115, .102, .085)))      # dry and grey where no hand goes
    rr = nb.add(nb.add(.56, nb.mul(back, .26)), nb.mul(fine, .14)); h = nb.add(nb.mul(line, -.45), nb.add(nb.mul(pore, -.25), nb.mul(band, .2)))
    if shine: q = spots(nb, pos, shine, seed + 3, .8); col = nb.mixc(nb.mul(q, .4), col, (.062, .04, .024)); rr = nb.mixf(q, rr, .34); h = nb.mul(h, nb.sub(1.0, nb.mul(q, .5)))
    worn = nb.mul(nb.edge(.007, .02, .22), nb.smooth(big, .3, .6)); col = nb.mixc(nb.mul(worn, .55), col, (.2, .14, .085)); rr = nb.mixf(worn, rr, .42)
    ends = nb.smooth(nb.math('ABSOLUTE', n[0]), .6, .9); col = nb.mixc(nb.mul(ends, .7), col, (.05, .033, .02)); rr = nb.mixf(ends, rr, .85)
    for cx, ln, lean, deep in cuts:                                                            # the saw went into the bench
        o = nb.sub(nb.add(x, nb.mul(nb.sub(y, first), lean)), cx); m = nb.mul(near(nb, o, 0.0, .005, .006), nb.smooth(nb.add(y, nb.mul(nb.sub(fine, .5), .12)), first + ln, first + ln - .05)); col = nb.mixc(nb.mul(m, .85), col, (.017, .011, .008)); rr = nb.mixf(m, rr, .9); h = nb.add(h, nb.mul(m, -deep))
    for cx, cy, r in holes:
        d = dist(nb, pos, (cx, cy, 3.1), (r, r, 9)); m = nb.mul(nb.smooth(d, 1.15, .85), top); col = nb.mixc(m, col, (.013, .009, .007)); h = nb.add(h, nb.mul(m, -1.1)); col = nb.mixc(nb.mul(nb.mul(near(nb, d, 1.25, .12, .2), top), .4), col, (.21, .15, .095))
    for cx, cy, r, w, rgb, amt in cups:
        o = nb.add(dist(nb, pos, (cx, cy, 3.1), (1, 1, 9)), nb.mul(nb.sub(nb.noise(9, 4, .6, seed=seed + 61 + cx), .5), .035)); m = nb.mul(nb.mul(nb.mul(near(nb, o, r, w, w * 1.6), nb.smooth(nb.noise(7, 5, .62, seed=seed + 63 + cx), .33, .58)), amt), top); col = nb.mixc(m, col, rgb); rr = nb.mixf(m, rr, .6)
    wob = nb.sub(nb.noise(34, 4, .6, seed=seed + 71), .5)
    for cx, cy, r, rgb in drips:
        m = nb.mul(nb.smooth(nb.add(dist(nb, pos, (cx, cy, 3.1), (r, r, 9)), nb.mul(wob, .9)), 1.0, .88), top); m = nb.mul(m, nb.smooth(fine, .25, .4)); col = nb.mixc(m, col, rgb); rr = nb.mixf(m, rr, .5); h = nb.add(h, nb.mul(m, .35))
    if oil: q = spots(nb, pos, oil, seed + 13, .75); col = nb.mixc(nb.mul(q, .9), col, nb.mixc(line, (.017, .0125, .009), (.034, .024, .016))); rr = nb.mixf(q, rr, nb.add(.27, nb.mul(fine, .24)))
    g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.03)), .3, .85), .85); col = nb.mixc(g, col, (.019, .014, .01)); rr = nb.mixf(g, rr, .9)
    if dust: q = nb.mul(nb.mul(nb.mul(top, nb.smooth(nb.noise(12, 7, .68, seed=seed + 33), .42, .78)), nb.smooth(y, -.3, .7)), dust); col = nb.mixc(q, col, (.15, .132, .1)); rr = nb.mixf(q, rr, .93)
    return col, rr, 0.0, h


def board_paint(nb, seed=0.0, inks=(), marks=(), hands=()):
    """Old sage paint on boards, joints every half stud, the shape of each tool painted behind it."""
    x, y, z = pos = studs(nb); n = nb.nrm(); grain, fine, big = nb.noise(60, 6, .66, stretch=(1, 1, .06), seed=seed), nb.noise(95, 5, .62, seed=seed + 2), nb.noise(5, 6, .62, seed=seed + 4)
    col = nb.mixc(big, [c * .7 for c in SAGE], [c * 1.08 for c in SAGE]); col = nb.mixc(nb.smooth(grain, .5, .74, 0, .3), col, [c * .55 for c in SAGE]); rr = nb.add(.48, nb.add(nb.mul(fine, .16), nb.mul(big, .1))); h = nb.add(nb.mul(grain, -.3), nb.mul(nb.noise(24, 4, .55, seed=seed + 6), .2))
    frame = nb.smooth(nb.add(nb.smooth(y, 1.012, 1.0), 0.0), .3, .7); col = nb.mixc(nb.mul(frame, .8), col, nb.mixc(big, [c * .8 for c in SAGEDARK], [c * 1.5 for c in SAGEDARK]))
    for im, box, rgb, amt in inks: m = nb.mul(nb.mul(xz(nb, im, *box), nb.smooth(n[1], -.6, -.85)), nb.sub(1.0, frame)); m = nb.mul(m, nb.add(.6, nb.mul(nb.smooth(grain, .3, .55), .4))); col = nb.mixc(nb.mul(m, amt), col, rgb); rr = nb.mixf(m, rr, .5)
    j = nb.math('ABSOLUTE', nb.sub(nb.math('FRACT', nb.add(nb.mul(x, 2.0), .5)), .5)); j = nb.mul(nb.mul(nb.smooth(j, .02, .008), nb.smooth(n[1], -.6, -.85)), nb.sub(1.0, frame)); col = nb.mixc(nb.mul(j, .75), col, (.02, .02, .016)); rr = nb.mixf(j, rr, .9); h = nb.add(h, nb.mul(j, -.8))
    if hands: q = spots(nb, pos, hands, seed + 5, .8); col = nb.mixc(nb.mul(q, .6), col, (.05, .05, .038)); rr = nb.mixf(q, rr, .4)
    g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.05)), .3, .85), .7); col = nb.mixc(g, col, (.03, .03, .022)); rr = nb.mixf(g, rr, .85)
    d, rough = field(nb, pos, marks, seed); d = least(nb, d, nb.sub(nb.add(1.9, nb.mul(rough, .9)), nb.mul(nb.edge(.0042, .02, .2), .8))); gone = nb.smooth(d, 1.03, .985); lip = nb.mul(nb.smooth(d, 1.16, 1.03), nb.sub(1.0, gone))       # chips show wood, not iron
    col = nb.mixc(gone, col, nb.mixc(grain, (.14, .1, .062), (.066, .045, .028))); rr = nb.mixf(gone, rr, .8); h = nb.add(h, nb.add(nb.mul(gone, -.3), nb.mul(lip, .1)))
    return col, rr, 0.0, h


def handle_wood(nb, seed=0.0, hands=()):
    x, y, z = pos = studs(nb); grain, fine, big = nb.noise(55, 6, .64, stretch=(1, 1, .07), seed=seed), nb.noise(100, 4, .6, seed=seed + 2), nb.noise(9, 5, .6, seed=seed + 4)
    col = nb.mixc(grain, (.21, .135, .07), (.098, .058, .029)); col = nb.mixc(nb.smooth(big, .45, .75, 0, .5), col, (.075, .05, .03)); rr = nb.add(.45, nb.mul(fine, .18)); h = nb.mul(grain, -.25)
    if hands: q = spots(nb, pos, hands, seed + 3, .6); col = nb.mixc(nb.mul(q, .7), col, (.035, .023, .014)); rr = nb.mixf(q, rr, .27)
    g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.02)), .3, .8), .7); return nb.mixc(g, col, (.022, .016, .01)), nb.mixf(g, rr, .85), 0.0, h


def mug(nb, seed=0.0, **k):
    """White enamel, blue rim, tea inside."""
    col, rr, met, h = coat(nb, (.56, .55, .48), seed=seed, **k); x, y, z = studs(nb); w = nb.mul(nb.sub(nb.noise(30, 3, .5, seed=seed), .5), .012); q = nb.smooth(nb.add(z, w), 3.392, 3.4); q = nb.mul(q, nb.smooth(nb.mul(nb.noise(60, 5, .65, seed=seed + 2), 1.0), .3, .38))
    return nb.mixc(q, col, (.02, .04, .12)), rr, met, h


def tins(nb, seed=0.0, cans=(), drips=()):
    """Paint tins: dull tinplate, a paper band, paint that ran over the rim. cans = [(x, r, z0, z1, band colour or None, lid colour)]"""
    col, rr, met, h = bare_steel(nb, seed=seed, rusty=.75, dark=.62); x, y, z = pos = studs(nb); n = nb.nrm(); fine, big = nb.noise(80, 5, .62, seed=seed + 2), nb.noise(11, 6, .64, seed=seed + 4)
    for cx, r, z0, z1, band, lid in cans:
        mine = nb.smooth(nb.math('ABSOLUTE', nb.sub(x, cx)), r + .05, r + .03); side = nb.smooth(nb.math('ABSOLUTE', n[2]), .4, .2)
        if band: m = nb.mul(nb.mul(nb.mul(nb.smooth(z, z0 - .004, z0 + .004), nb.smooth(z, z1 + .004, z1 - .004)), nb.mul(mine, side)), nb.smooth(nb.add(big, nb.mul(nb.sub(fine, .5), .3)), .68, .62)); col = nb.mixc(m, col, nb.mixc(big, [c * .6 for c in band], band)); rr = nb.mixf(m, rr, .72); met = nb.mixf(m, met, 0.0); h = nb.mixf(m, h, nb.add(.15, nb.mul(fine, .1)))
        m = nb.mul(nb.mul(mine, nb.smooth(n[2], .5, .85)), nb.smooth(nb.add(big, nb.mul(nb.sub(fine, .5), .35)), .4, .56)); col = nb.mixc(m, col, lid); rr = nb.mixf(m, rr, .5); met = nb.mixf(m, met, 0.0); h = nb.add(h, nb.mul(m, .3))
    for rgb, items in drips: m = nb.smooth(runs(nb, pos, items, seed + 7), .35, .5); col = nb.mixc(m, col, rgb); rr = nb.mixf(m, rr, .45); met = nb.mixf(m, met, 0.0); h = nb.add(h, nb.mul(m, .5))
    return col, rr, met, h


def sheet_flat(nb, seed=0.0, ink=None, box=None, rings=()):
    pos = studs(nb); big, fine = nb.noise(9, 6, .65, seed=seed), nb.noise(60, 5, .6, seed=seed + 1); col = nb.mixc(big, (.36, .32, .22), (.52, .47, .34)); col = nb.mixc(nb.smooth(fine, .6, .8, 0, .3), col, (.2, .13, .06))
    if ink: col = nb.mixc(nb.mul(laid(nb, ink, *box), .85), col, (.03, .032, .045))
    q = spots(nb, pos, [((.62, -.62, 3.138), (.16, .14, .1), .7), ((.12, -.1, 3.138), (.08, .1, .1), .5)], seed + 3); col = nb.mixc(q, col, (.09, .062, .032)); return col, nb.add(.68, nb.mul(fine, .16)), 0.0, nb.mul(fine, .06)


def shadow_board():
    """The outline of every tool, painted on the board. One place is empty: a pair of pliers that nobody brought back."""
    px, x0, z0, w, hh = 260, -2.8, 3.35, 5.6, 2.25; W_, H_ = int(w * px), int(hh * px); m = np.zeros((H_, W_)); P = lambda x, z: ((x - x0) * px, H_ - (z - z0) * px)
    def ln(a, b, wide): draw_line(m, P(*a), P(*b), wide * px)
    for tx, L in ((2.4, 1.2), (2.05, 1.05), (1.72, .92), (1.42, .8), (1.15, .68)):
        ln((tx, 5.2 - L), (tx, 5.2), .15); [ln((tx - .005, q), (tx + .005, q), .31) for q in (5.2 - L, 5.2)]
    for tx in (.65, .0): ln((tx, 3.72), (tx, 5.05), .16); ln((tx - .22, 5.08), (tx + .29, 5.08), .27)
    def area(pts, grow=0.0):                                                                    # filled outline, optionally a little larger
        q = np.array([P(*a) for a in pts]); yy, xx = np.mgrid[0:H_, 0:W_]; inside = np.zeros((H_, W_), bool)
        for (ax, ay), (bx, by) in zip(q, np.roll(q, -1, 0)): inside ^= ((ay > yy) != (by > yy)) & (xx < (bx - ax) * (yy - ay) / (by - ay + 1e-9) + ax)
        np.maximum(m, inside, out=m); [draw_line(m, a, b, 2 * grow * px + 1) for a, b in zip(q, np.roll(q, -1, 0))]
    low, tip, back, grip, hole = saw_shape(); area([(-x, z) for x, z in low + back[::-1]], .05); area([(-x, z) for x, z in grip], .04)
    cx, cz = 1.7, 3.68                                                                          # pliers, lying: jaws to the left, two curved grips to the right
    for s in (-1, 1):
        area([(cx + a, cz + b * s) for a, b in ((.03, .0), (.07, .05), (.05, .085), (-.0, .103), (-.05, .103), (-.12, .085), (-.24, .05), (-.29, .042), (-.29, .009), (-.13, .009))])
        bow = [(.0, -.035), (.07, .03), (.16, .085), (.27, .118), (.39, .122), (.5, .104), (.58, .092), (.64, .1)]; wide = [.09, .085, .07, .07, .08, .085, .08, .07]
        t = np.linspace(0, 7, 43); fine = [np.convolve(np.pad(np.interp(t, range(8), q), 3, 'edge'), np.ones(7) / 7, 'valid') for q in ([b[0] for b in bow], [b[1] for b in bow], wide)]
        for i in range(42): ln((cx + fine[0][i], cz + fine[1][i] * s), (cx + fine[0][i + 1], cz + fine[1][i + 1] * s), fine[2][i])
    yy, xx = np.mgrid[0:H_, 0:W_]; X, Z = xx / px + x0 - cx, (H_ - yy) / px + z0 - cz; bite = np.hypot((X + .115) / .045, Z / .032); rivet = np.abs(np.hypot(X, Z) - .05)
    m *= np.clip((bite - 1) * 9, 0, 1) * np.clip((rivet - .006) * px, 0, 1)                    # the bite for pipes and the ring of the rivet stay board green
    return picture('BenchShadow', m), (x0, z0, w, hh)


def job_sheet():
    px, w, hh = 620, .61, .72; W_, H_ = int(w * px), int(hh * px); m = np.array(sans_mask(W_, H_, [('JOB SHEET', W_ * .5, H_ * .1, 30)]), float); rnd = np.random.default_rng(65); draw_line(m, (W_ * .1, H_ * .18), (W_ * .9, H_ * .18), 5)
    for i in range(7):                                                                         # handwriting, not to be read
        y, x = H_ * (.29 + .09 * i), W_ * .1; end = W_ * rnd.uniform(.5, .9)
        while x < end: ln = rnd.uniform(16, 52); pts = [(x + ln * t, y + rnd.uniform(-9, 5)) for t in np.linspace(0, 1, int(ln / 7) + 2)]; [draw_line(m, a, b, 4) for a, b in zip(pts, pts[1:])]; x += ln + rnd.uniform(9, 16)
    return picture('BenchJob', m), (.1, -.7, w, hh)


def drawer_words():
    px, x0, z0, w, hh = 420, -2.6, 1.5, 1.5, 1.16; W_, H_ = int(w * px), int(hh * px); X, Z = lambda x: (x - x0) * px, lambda z: H_ - (z - z0) * px
    return picture('BenchDrawers', np.array(sans_mask(W_, H_, [('TAPS', X(-2.3), Z(2.52), .1 * px), ('DRILLS', X(-2.25), Z(1.95), .1 * px)]), float)), (x0, z0, w, hh)


def bench_specs():
    sh, sbox = shadow_board(); jb, jbox = job_sheet(); dr, dbox = drawer_words()
    return {
        WT: (timber, dict(seed=3.0, oil=[((2.0, -.75, 3.1), (.95, .75, .4), .95), ((1.2, -.2, 3.1), (.6, .45, .3), .45), ((-.9, -.95, 3.1), (.5, .3, .3), .4)], shine=[((.2, -1.0, 3.1), (1.8, .3, .4), .8)],
                          cuts=[(1.02, .42, .06, .8), (.93, .22, -.05, .6), (.47, .3, .02, .7), (-.42, .55, -.08, .8), (-2.32, .26, .04, .7), (-2.45, .5, .1, .8)], holes=[(1.27, -.62, .035), (1.4, -.31, .028), (.86, -.83, .03), (-.35, -.5, .035), (-2.62, -.75, .03), (.3, .42, .026)] + [(s * 2.82, -.83 + .55 * i, .045) for s in (-1, 1) for i in range(4)],
                          cups=[(1.13, .08, .155, .009, (.03, .018, .011), .75), (.98, .3, .155, .008, (.035, .021, .012), .5), (-.62, -.28, .3, .016, GREEN, .8)], drips=[(-.4, -.47, .05, GREEN), (-.86, -.13, .035, GREEN), (-.5, -.62, .02, GREEN), (-1.32, -.72, .045, CREAM), (-1.2, -.82, .022, CREAM), (-2.7, -.2, .05, CREAM)])),
        WS: (timber, dict(seed=17.0, first=-.88, pitch=.36, dust=.75, grey=.5, dark=.8, cups=[(1.5, .1, .31, .018, CREAM, .6)], drips=[(1.1, -.45, .05, CREAM), (1.86, -.4, .045, GREEN), (.2, -.5, .04, (.13, .03, .02))])),
        WB: (board_paint, dict(seed=5.0, inks=[(sh, sbox, SAGEDARK, .85)], marks=[((2.72, .95, 3.4), (.16, .3, .12), .9), ((-2.8, .97, 4.4), (.1, .2, .2), .9), ((.3, .97, 5.63), (.2, .2, .06), .9), ((-1.1, .97, 3.32), (.25, .2, .07), .9), ((-.2, 1.02, 4.2), (.07, .1, .11), .9)], hands=[((.35, 1.02, 4.3), (.6, .2, .5), .5), ((1.8, 1.02, 4.6), (.8, .2, .5), .35), ((-1.4, 1.02, 3.7), (.8, .2, .4), .45)])),
        WH: (handle_wood, dict(seed=7.0, hands=[((.65, .93, 4.05), (.2, .2, .4), .9), ((0, .93, 4.05), (.2, .2, .4), .7), ((-2.38, .95, 4.6), (.25, .2, .25), .8), ((.4, -.7, 3.12), (.3, .12, .1), .5)])),
        SF: (coat, dict(base=FRAME, seed=9.0, gloss=.4, tide=.5, deep=.2, stain=.5, grease=[((-1.85, -1.0, 2.62), (.5, .15, .06), .35)], touch=[((-1.85, -1.04, 2.42), (.42, .12, .13), .9), ((-1.85, -1.04, 1.86), (.42, .12, .13), .8)], inks=[(dr, dbox, (.4, .37, .26), .75)],
                        marks=[((2.8, -1.02, .55), (.12, .08, .3), .9), ((2.72, -.98, 1.6), (.06, .08, .12), .9), ((-2.8, -1.02, .32), (.12, .08, .22), .9), ((-1.2, -1.04, 1.6), (.12, .06, .07), .9), ((-2.55, -1.04, 2.58), (.08, .06, .07), .9), ((.4, -.98, 2.72), (.25, .06, .06), .9), ((.9, -.98, .62), (.3, .06, .07), .9), ((-.6, -.98, .6), (.2, .06, .06), .9)],
                        rust=[(2.8, .7, .5, .06, .7), (-2.78, .5, .4, .06, .7), (-1.6, 2.1, .4, .03, .4)], stains=[((2.6, -.9, 1.3), (.4, .3, .7), .35)])),
        SM: (mug, dict(seed=11.0, gloss=.16, primer=(.018, .022, .04), streaks=.2, stain=.3, rough_cast=.05, dust=.1, deep=.12, marks=[((.68, .2, 3.4), (.05, .04, .03), .8), ((.5, .35, 3.34), (.03, .04, .03), .8), ((.8, .2, 3.13), (.06, .04, .02), .8)], stains=[((.75, .35, 3.17), (.15, .15, .1), .95), ((.69, .2, 3.3), (.025, .05, .1), .5)])),
        SC: (tins, dict(seed=13.0, cans=[(2.2, .3, .92, 1.2, (.3, .27, .19), GREEN), (1.5, .3, 0, 0, None, CREAM), (.7, .36, .98, 1.36, (.2, .06, .035), (.1, .025, .018))], drips=[(GREEN, [(2.12, 1.36, .36, .05, 1), (2.27, 1.36, .2, .035, 1)]), (CREAM, [(1.44, 1.36, .46, .055, 1), (1.6, 1.36, .24, .03, 1), (1.33, 1.36, .15, .03, 1)]), ((.1, .025, .018), [(.62, 1.56, .3, .05, 1), (.86, 1.56, .5, .04, 1)])])),
        DV: (coat, dict(base=IRON, seed=15.0, gloss=.34, deep=.2, stain=.35, dust=.4, streaks=.2, grease=[((2.0, -1.3, 3.34), (.26, .3, .12), .8), ((2.0, -.98, 3.22), (.3, .3, .07), .7)], touch=[((2.0, -1.1, 3.72), (.42, .4, .1), .7), ((2.0, -.5, 3.6), (.25, .25, .1), .5)], marks=[((1.69, -1.4, 3.7), (.07, .08, .06), .8), ((2.32, -.8, 3.72), (.06, .1, .05), .8), ((2.12, -.38, 3.6), (.12, .06, .06), .9), ((1.72, -.9, 3.12), (.1, .1, .05), .9)])),
        DT: (coat, dict(base=RED, seed=19.0, gloss=.38, deep=.2, dust=.7, streaks=.3, stain=.5, touch=[((-1.2, .12, 3.54), (.3, .08, .08), .7), ((-1.2, .47, 3.58), (.42, .16, .1), .6)], marks=[((-.36, .14, 3.52), (.09, .08, .1), .9), ((-2.05, .16, 3.2), (.08, .08, .12), .9), ((-1.5, .13, 3.13), (.2, .05, .04), .9), ((-2.02, .7, 3.57), (.1, .12, .05), .9), ((-.8, .12, 3.42), (.07, .05, .05), .9)], rust=[(-.42, 3.5, .3, .035, .5)])),
        DG: (bakelite, dict(seed=21.0, base=(.085, .017, .011), touch=[((-1.4, .93, 4.14), (1.0, .12, .08), .6)])),
        DH: (bare_steel, dict(seed=23.0, rusty=.6, dark=.5, bright=[((.87, .93, 5.08), (.05, .12, .1), .9), ((.22, .93, 5.08), (.05, .12, .1), .9), ((-1.85, -1.13, 2.44), (.2, .05, .05), .8), ((-1.85, -1.13, 1.88), (.2, .05, .05), .7)])),
        BB: (bare_steel, dict(seed=25.0, rusty=.45, dark=.85, bright=[((2.05, -1.66, 3.33), (.45, .12, .2), .9), ((2.0, -1.1, 3.72), (.36, .2, .09), .8), ((1.8, .97, 4.7), (.7, .1, .4), .35), ((-1.2, .47, 3.74), (.3, .1, .06), .8)])),
        R: (sheet_flat, dict(seed=27.0, ink=jb, box=jbox)),
    }


BENCH_SHOTS = [('front', (0, -6.4, 5.7), (0, 0, 3.0), 52), ('vice', (3.5, -3.0, 4.9), (1.7, -.5, 3.25), 46), ('board', (-.2, -2.6, 4.9), (.2, 1.0, 4.4), 62), ('under', (-1.2, -4.6, 3.0), (-.3, -.3, 1.6), 50)]


def look_bench(ps):
    """Straight from the surfaces: warm hall lamp from above, a cold torch at the eye."""
    look_stage([o for p in ps for o in finish_prop(p, SCN.collection, legacy_glass=False)], BENCH_SHOTS)


def look_stage(objs, shots, res=620, prefix='look_'):
    sc = SCN; sc.render.engine = 'CYCLES'; sc.cycles.samples = 20; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 4; sc.view_settings.view_transform = 'AgX'
    w = sc.world = bpy.data.worlds.new('w'); w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.07, .055, .04, 1); bg.inputs[1].default_value = .5
    for size, at in (((40, 40, .1), (0, 0, -.05)), ((40, .1, 30), (0, 1.25, 5))):
        me = bpy.data.meshes.new('s'); b = bmesh.new(); bmesh.ops.create_cube(b, size=1); bmesh.ops.scale(b, vec=Vector(size) * STUD, verts=b.verts); bmesh.ops.translate(b, vec=Vector(at) * STUD, verts=b.verts); b.to_mesh(me); b.free(); m = bpy.data.materials.new('room'); m.use_nodes = True; m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.13, .12, .1, 1); me.materials.append(m); sc.collection.objects.link(bpy.data.objects.new('s', me))
    def lamp(kind, rgb, watt): d = bpy.data.lights.new('l', kind); d.color = rgb; d.energy = watt; o = bpy.data.objects.new('l', d); sc.collection.objects.link(o); return o
    hall, torch = lamp('AREA', (1, .72, .42), 95), lamp('SPOT', (.8, .9, 1), 60); hall.data.size = .5; hall.location = Vector((-3.5, -6, 11)) * STUD; hall.rotation_euler = Vector((3.5, 6, -8)).to_track_quat('-Z', 'Y').to_euler(); torch.data.spot_size = .75; torch.data.spot_blend = .8
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_start = .01; sc.render.resolution_x, sc.render.resolution_y = int(res * 1.45), res
    for name, a, b, ang in shots:
        a, b = Vector(a) * STUD, Vector(b) * STUD; q = (b - a).to_track_quat('-Z', 'Y').to_euler(); cam.location = a; cam.rotation_euler = q; torch.location = a + Vector((.1, 0, -.1)); torch.rotation_euler = q; cam.data.angle = math.radians(ang)
        sc.render.filepath = os.path.join(OUT, prefix + name + '.png'); bpy.ops.render.render(write_still=True); print('PICTURE', name, flush=True)


def show_bench():
    """The finished delivery: real FBX, real maps, same light and places as the look (after floor3's show_baked)."""
    man = json.load(open(os.path.join(OUT, 'manifest.json'))); T = man['meshes'][0]['texture_set']; old = set(bpy.data.objects); objs = []
    bpy.ops.import_scene.fbx(filepath=os.path.join(OUT, [f for f in os.listdir(OUT) if f.endswith('.fbx')][0]), use_image_search=False)
    x = bpy.data.materials.new(T); x.use_nodes = True; nt = x.node_tree; b = nt.nodes['Principled BSDF']
    def im(kind, data):
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(os.path.join(OUT, T + '_' + kind + '.png')); t.image.colorspace_settings.name = 'Non-Color' if data else 'sRGB'; return t.outputs[0]
    nt.links.new(im('Color', 0), b.inputs['Base Color']); nt.links.new(im('Rough', 1), b.inputs['Roughness']); nt.links.new(im('Metal', 1), b.inputs['Metallic'])
    n = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(im('Normal', 1), n.inputs['Color']); nt.links.new(n.outputs[0], b.inputs['Normal'])
    g, e, x2 = nt.nodes.new('ShaderNodeNewGeometry'), nt.nodes.new('ShaderNodeEmission'), nt.nodes.new('ShaderNodeMixShader'); e.inputs[0].default_value = (1, 0, 1, 1); e.inputs[1].default_value = 3      # Roblox leaves a hole where a face looks away: magenta here
    lp, ml = nt.nodes.new('ShaderNodeLightPath'), nt.nodes.new('ShaderNodeMath'); ml.operation = 'MULTIPLY'; nt.links.new(g.outputs['Backfacing'], ml.inputs[0]); nt.links.new(lp.outputs['Is Camera Ray'], ml.inputs[1])      # only the camera sees it, it lights nothing
    nt.links.new(ml.outputs[0], x2.inputs[0]); nt.links.new(b.outputs[0], x2.inputs[1]); nt.links.new(e.outputs[0], x2.inputs[2]); nt.links.new(x2.outputs[0], next(q for q in nt.nodes if q.type == 'OUTPUT_MATERIAL').inputs['Surface'])
    for o in [o for o in bpy.data.objects if o not in old and o.type == 'MESH']:
        o.data.transform(Matrix.Scale(STUD, 4) @ o.matrix_world); o.parent = None; o.matrix_world = Matrix(); o.data.materials.clear(); o.data.materials.append(x); objs.append(o)
        if o.name not in SCN.collection.objects: SCN.collection.objects.link(o)
    look_stage(objs, BENCH_SHOTS[:3], 620, 'baked_')


def lit():
    """The bake materials only hold an emission node. For a look they get a real surface (after floor3's f3_works_paint)."""
    for nb in SURFMAT.values():
        m = nb.mat_sockets; out = next(n for n in nb.N if n.type == 'OUTPUT_MATERIAL'); b = nb.N.new('ShaderNodeBsdfPrincipled'); k = nb.N.new('ShaderNodeBump'); k.inputs['Distance'].default_value = .01; k.inputs['Strength'].default_value = 1.0
        nb.Lk.new(m['height'], k.inputs['Height']); nb.Lk.new(k.outputs[0], b.inputs['Normal'])
        for a, i in (('color', 'Base Color'), ('rough', 'Roughness'), ('metal', 'Metallic')): nb.Lk.new(m[a], b.inputs[i])
        nb.Lk.new(b.outputs[0], out.inputs['Surface'])


def bench_main():
    global SURFMAT, MATNB, LAYOUTS
    if '--show' in ARGS: return show_bench()
    p = bench(); SP = bench_specs(); used = {k for keys in p.slots.values() for k in keys}
    assert used == set(SP), ('surfaces', used ^ set(SP))
    print('TRIS', p.name, sum(sum(len(f.verts) - 2 for f in b.faces) for b in p.parts.values()), flush=True)
    if '--dry' in ARGS or '--look' in ARGS:
        LAYOUTS = {}; SURFMAT = {k: build_surface(k, v) for k, v in SP.items()}; MATNB = {nb.mat.name: nb for nb in SURFMAT.values()}; print('SURFACES', len(SURFMAT), 'build', flush=True)
        if '--look' in ARGS: lit(); look_bench([p])
        return
    run_kit('HallBench', [p], SP, resolutions={'HallBench': (2048, 2048)})


bench_main()
