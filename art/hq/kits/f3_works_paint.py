"""Floor 3 batches 3 and 4, painted: tap board, bottles, lab unit, gauge case, breaker handle, wash table, lamp panel.

Shapes come from f3_work_at_hand.py and f3_wash.py, chips and rust from f3_pedestal.py. Every mark has a cause and a place, given in studs.
  BW_NOMAIN=1 BW_PAINT=Taps,Board blender -b --factory-startup --python <out.py> -- <folder> [--shape]      (names: see SETS)
"""
# kit-requires: f3_pedestal.py
# kit-requires: f3_work_at_hand.py
# kit-requires: f3_wash.py
KIT = 'F3Works'
WGREEN, WCREAM, WSAGE, WWHITE = (.098, .142, .112), (.52, .47, .34), (.19, .225, .18), (.55, .55, .48)
WDARK, WSLATE, WPIPE = (.05, .053, .052), (.042, .043, .042), (.072, .098, .083)


def dist(nb, pos, c, s):
    q = [nb.mul(nb.sub(v, a), 1 / w) for v, a, w in zip(pos, c, s)]
    return nb.math('SQRT', nb.add(nb.add(nb.mul(q[0], q[0]), nb.mul(q[1], q[1])), nb.mul(q[2], q[2])))


def xz(nb, im, x0, z0, w, h):
    """A drawing laid over the front, by position in studs: no part of it is used twice."""
    p = studs(nb); v = nb.n('ShaderNodeCombineXYZ', 0, X=nb.mul(nb.sub(p[0], x0), 1 / w), Y=nb.mul(nb.sub(p[2], z0), 1 / h), Z=0.0)
    return nb.xyz(nb.n('ShaderNodeTexImage', 'Color', _image=im, _extension='CLIP', _interpolation='Cubic', Vector=v))[0]


def spots(nb, pos, items, seed, ragged=.9):
    """0 to 1, soft and uneven: the reach of a stain. items = [(centre, half size, amount)]"""
    a, b = nb.noise(16, 6, .66, seed=seed + 31), nb.noise(60, 4, .6, seed=seed + 37); out = 0.0
    for c, s, amt in items:
        d = nb.add(dist(nb, pos, c, s), nb.add(nb.mul(nb.sub(a, .5), ragged * 1.7), nb.mul(nb.sub(b, .5), ragged * .6))); out = most(nb, out, nb.mul(nb.smooth(d, 1.05, .35), amt))
    return out


def runs(nb, pos, items, seed):
    """Water that ran down: (x, z top, length, half width, amount). Wavers, fades out, never two alike."""
    x, y, z = pos; w = nb.mul(nb.sub(nb.noise(9, 4, .55, stretch=(1, 1, .35), seed=seed + 41), .5), .11); f = nb.noise(48, 4, .6, stretch=(1, 1, .2), seed=seed + 43); out = 0.0
    for a, top, long, wide, amt in items:
        t = nb.mul(nb.sub(top, z), 1 / long); side = nb.math('ABSOLUTE', nb.sub(nb.add(x, w), a))
        out = most(nb, out, nb.mul(nb.mul(nb.smooth(side, nb.mixf(t, wide, wide * .45), nb.mixf(t, wide * .35, .0)), nb.mul(nb.smooth(t, -.03, .02), nb.smooth(nb.add(t, nb.mul(nb.sub(f, .5), .7)), 1.0, .25))), amt))
    return out


def coat(nb, base, seed=0.0, gloss=.36, wear=.5, marks=(), rust=(), stains=(), lime=(), grease=(), touch=(), dust=.65, streaks=.4, tide=None, primer=(.17, .05, .032), inks=(), deep=.28, stain=.6, patch=None, rough_cast=.3, rust_front=None, ring=()):
    x, y, z = pos = studs(nb); n = nb.nrm(); up = nb.smooth(n[2], .55, .9)
    big, fine = nb.noise(3.6, 6, .6, seed=seed), nb.noise(60, 5, .62, seed=seed + 1.7); sand = nb.noise(150, 3, .55, seed=seed + 2.2)
    brush = nb.noise(30, 4, .6, stretch=(1, 1, .06), seed=seed + 13.0)
    col = nb.mixc(big, [c * .72 for c in base], [min(.8, c * 1.12) for c in base]); col = nb.mixc(nb.smooth(fine, .42, .78, 0, .3), col, [c * .62 for c in base]); col = nb.mixc(nb.smooth(brush, .5, .75, 0, .22), col, [c * .7 for c in base])
    rr = nb.add(gloss, nb.add(nb.mul(fine, .2), nb.mul(big, .12))); h = nb.add(nb.add(nb.mul(sand, rough_cast), nb.mul(nb.noise(24, 4, .55, seed=seed + 6.0), rough_cast)), nb.mul(brush, .2)); met = 0.0
    if patch:                                                                               # somebody touched it up with a newer tin
        (px, pz, pw, ph), new_rgb = patch; wav = nb.mul(nb.sub(brush, .5), .3)
        new = nb.mul(nb.smooth(nb.add(nb.math('ABSOLUTE', nb.sub(x, px)), nb.mul(wav, .3)), pw, pw - .04), nb.smooth(nb.add(nb.math('ABSOLUTE', nb.sub(z, pz)), nb.mul(wav, .7)), ph, ph - .05)); new = nb.mul(new, nb.smooth(n[1], .1, -.2))
        col = nb.mixc(nb.mul(new, .75), col, nb.mixc(brush, [c * .8 for c in new_rgb], new_rgb)); rr = nb.mixf(new, rr, nb.add(gloss - .08, nb.mul(brush, .14))); h = nb.add(h, nb.mul(new, .2))
    st = nb.mul(nb.mul(nb.smooth(nb.noise(14, 7, .7, stretch=(1, 1, .07), seed=seed + 17.0), .47, .72), nb.sub(1.0, up)), streaks); col = nb.mixc(nb.mul(st, .7), col, [c * .3 + q for c, q in zip(base, (.02, .014, .006))]); rr = nb.add(rr, nb.mul(st, .16))
    for im, box, rgb, amt in inks:
        m = nb.mul(xz(nb, im, *box), nb.smooth(n[1], -.6, -.85)); worn = nb.smooth(nb.noise(16, 5, .65, seed=seed + 7.0), .3, .5); col = nb.mixc(nb.mul(m, nb.mul(amt, nb.add(.6, nb.mul(worn, .4)))), col, rgb); rr = nb.mixf(m, rr, .6); h = nb.add(h, nb.mul(m, -.3))
    if touch:                                                                               # hands: gloss first, then thin dark paint, then iron on the high grain
        t = spots(nb, pos, touch, seed + 3, .7); grain = nb.noise(95, 6, .7, seed=seed + 12.0); col = nb.mixc(nb.mul(t, .6), col, [c * .45 + .012 for c in base]); rr = nb.mixf(t, rr, .3)
        bare = nb.mul(nb.smooth(nb.add(t, nb.mul(nb.sub(grain, .5), 1.1)), .62, .95), .85); col = nb.mixc(bare, col, nb.mixc(fine, (.09, .08, .07), (.22, .2, .18))); met = nb.mixf(bare, met, .6); rr = nb.mixf(bare, rr, .38)
    if tide:
        lv = nb.add(z, nb.mul(nb.sub(nb.noise(5, 5, .6, seed=seed + 4.4), .5), .16)); wet = nb.mul(nb.smooth(nb.add(lv, nb.mul(nb.sub(fine, .5), .22)), tide, tide * .45), nb.sub(1.0, up)); line = nb.mul(near(nb, lv, tide, .012, .04), nb.smooth(big, .35, .6))
        col = nb.mixc(nb.mul(wet, nb.add(.3, nb.mul(big, .35))), col, (.085, .06, .035)); col = nb.mixc(nb.mul(line, .4), col, (.24, .22, .17)); rr = nb.mixf(wet, rr, .74)
    ao = nb.ao(.05)
    if dust: q = nb.mul(up, nb.smooth(nb.add(nb.noise(13, 7, .68, seed=seed + 3.3), nb.mul(nb.sub(1.0, ao), .5)), .42, .8)); q = nb.mul(q, dust); col = nb.mixc(q, col, (.12, .105, .075)); rr = nb.mixf(q, rr, .92)
    g = nb.mul(nb.smooth(nb.add(nb.sub(1.0, ao), nb.mul(nb.sub(fine, .5), .3)), .3, .8), .72); col = nb.mixc(g, col, [c * .12 + q for c, q in zip(base, (.022, .018, .012))]); rr = nb.mixf(g, rr, .84)
    if stains: q = spots(nb, pos, stains, seed + 5); col = nb.mixc(q, col, nb.mixc(fine, (.05, .035, .018), (.12, .078, .035))); rr = nb.mixf(q, rr, .7)
    if lime: q = spots(nb, pos, lime, seed + 9, 1.1); crust = nb.noise(70, 6, .7, seed=seed + 51); q = nb.smooth(nb.add(q, nb.mul(nb.sub(nb.add(nb.mul(crust, .55), nb.mul(nb.noise(22, 5, .65, seed=seed + 57), .45)), .5), .8)), .1, 1.1); q = nb.mul(q, .8); col = nb.mixc(q, col, nb.mixc(crust, (.34, .28, .18), (.58, .54, .43))); rr = nb.mixf(q, rr, .9); h = nb.add(h, nb.mul(q, nb.mul(crust, 1.6)))
    for cx, cy, cz, r_, amt in ring:                                                       # the line water leaves round a foot
        o = nb.add(dist(nb, pos, (cx, cy, cz), (1, 1, 6)), nb.mul(nb.sub(nb.noise(7, 4, .6, seed=seed + 61), .5), .05)); q = nb.mul(nb.mul(near(nb, o, r_, .008, .035), nb.smooth(nb.noise(5, 5, .6, seed=seed + 63), .35, .6)), amt); col = nb.mixc(q, col, (.4, .36, .27)); rr = nb.mixf(q, rr, .85)
    if rust: q = nb.mul(nb.mul(runs(nb, pos, rust, seed), 1.0 if rust_front is None else nb.smooth(y, rust_front + .05, rust_front)), nb.sub(1.0, nb.smooth(n[1], .1, .6))) if min(r[2] for r in rust) > 0 else 0.0; col = nb.mixc(q, col, nb.mixc(fine, (.07, .027, .012), (.18, .075, .03))); rr = nb.mixf(q, rr, .86)
    oil = 0.0
    if grease: oil = spots(nb, pos, grease, seed + 13, .7); col = nb.mixc(nb.mul(oil, .88), col, nb.mixc(fine, (.012, .01, .008), (.035, .026, .015))); rr = nb.mixf(oil, rr, nb.add(.2, nb.mul(fine, .22))); h = nb.add(h, nb.mul(oil, .35)); met = nb.mul(met, nb.sub(1.0, oil))
    d, rough = field(nb, pos, marks, seed); d = least(nb, d, nb.sub(nb.add(1.95, nb.mul(rough, .95)), nb.mul(nb.edge(.0042, .02, .2), wear)))
    return broken(nb, col, rr, met, h, nb.add(d, nb.mul(oil, 2.0)), seed, primer=primer, deep=deep, stain=stain)


def yellow_metal(nb, seed=0.0, bright=(), green=(), dull=.8, fade=False):
    pos = studs(nb); fine, big = nb.noise(90, 5, .6, seed=seed), nb.noise(12, 6, .65, seed=seed + 3.0); ring = nb.noise(60, 4, .6, stretch=(1, 1, .2), seed=seed + 5.0)
    hand = spots(nb, pos, bright, seed + 2, .5) if bright else 0.0; old = nb.mul(nb.mul(nb.smooth(nb.add(big, nb.mul(nb.sub(fine, .5), .35)), .28, .56), nb.add(dull, .12)), nb.sub(1.0, nb.mul(hand, .95))); g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.02)), .2, .65), .85)
    col = nb.mixc(ring, (.33, .21, .07), (.52, .36, .14)); col = nb.mixc(old, col, nb.mixc(fine, (.055, .034, .016), (.16, .1, .04))); col = nb.mixc(nb.mul(hand, .5), col, (.68, .5, .22)); rr = nb.add(nb.mixf(hand, nb.mixf(old, .36, .56), .2), nb.mul(ring, .1)); met = .88; h = nb.mul(ring, .1)
    if green: v = spots(nb, pos, green, seed + 6, 1.0); crust = nb.noise(80, 6, .7, seed=seed + 53); v = nb.mul(nb.smooth(nb.add(v, nb.mul(nb.sub(crust, .5), .9)), .02, 1.05), .85) if fade else nb.smooth(nb.add(v, nb.mul(nb.sub(crust, .5), 1.4)), .3, .7); col = nb.mixc(v, col, nb.mixc(crust, (.03, .1, .07), (.13, .27, .195))); rr = nb.mixf(v, rr, .88); met = nb.mixf(v, met, .05); h = nb.add(h, nb.mul(v, nb.mul(crust, 1.2)))
    return nb.mixc(g, col, (.026, .019, .011)), nb.mixf(g, rr, .6), nb.mixf(g, met, .1), h


def bare_steel(nb, seed=0.0, bright=(), inks=(), rusty=.3, dark=1.0):
    pos = studs(nb); fine, big = nb.noise(90, 5, .6, seed=seed), nb.noise(9, 6, .66, seed=seed + 8.0); ring = nb.noise(46, 5, .6, stretch=(1, 1, .1), seed=seed + 4.0); hand = spots(nb, pos, bright, seed + 2, .6) if bright else 0.0
    col = nb.mixc(ring, [c * dark for c in (.14, .135, .125)], [c * dark for c in (.32, .31, .285)]); r = nb.mul(nb.mul(nb.smooth(nb.add(big, nb.mul(nb.sub(fine, .5), .4)), .52, .72), rusty), nb.sub(1.0, hand)); rr = nb.add(nb.mixf(hand, .4, .22), nb.mul(fine, .2)); met = nb.mixf(r, .88, .1)
    col = nb.mixc(r, col, nb.mixc(fine, (.05, .023, .012), (.17, .075, .032))); rr = nb.mixf(r, rr, .85); col = nb.mixc(nb.mul(hand, .45), col, (.46, .45, .42)); g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.025)), .22, .7), .85); h = nb.add(nb.mul(ring, .1), nb.mul(r, nb.mul(fine, .5)))
    for im, box, rgb, amt in inks: m = nb.mul(xz(nb, im, *box), nb.smooth(nb.nrm()[1], -.6, -.85)); col = nb.mixc(nb.mul(m, amt), col, rgb); rr = nb.mixf(m, rr, .55); met = nb.mixf(m, met, .05); h = nb.add(h, nb.mul(m, -.5))
    return nb.mixc(g, col, (.02, .016, .012)), nb.mixf(g, rr, .8), nb.mixf(g, met, .1), h


def nut(nb, seed=0.0, base=WGREEN):
    fine, big = nb.noise(85, 5, .64, seed=seed), nb.noise(3.1, 3, .6, seed=seed + 2.0); e = nb.mul(nb.edge(.004, .02, .22), .7); g = nb.smooth(nb.sub(1.0, nb.ao(.02)), .25, .7); kept = nb.smooth(big, .47, .5)
    col = nb.mixc(kept, nb.mixc(fine, (.05, .024, .014), (.17, .075, .032)), nb.mixc(fine, [c * .6 for c in base], base)); col = nb.mixc(e, col, (.24, .225, .2)); rr = nb.mixf(e, nb.mixf(kept, nb.add(.62, nb.mul(fine, .3)), .45), .36)
    return nb.mixc(nb.mul(g, .8), col, (.02, .016, .012)), nb.mixf(g, rr, .85), nb.mul(e, .85), nb.mul(fine, .25)


def bakelite(nb, seed=0.0, touch=(), seam=None, base=(.022, .021, .02)):
    pos = studs(nb); fine, big = nb.noise(110, 4, .6, seed=seed), nb.noise(8, 6, .65, seed=seed + 3); hand = spots(nb, pos, touch, seed + 2, .7) if touch else 0.0; e = nb.edge(.003, .03, .25)
    col = nb.mixc(big, base, [c * 1.9 for c in base]); rr = nb.add(nb.mixf(hand, .42, .2), nb.mul(fine, .14)); film = nb.mul(nb.smooth(big, .5, .72), nb.sub(1.0, hand)); col = nb.mixc(nb.mul(film, .5), col, (.08, .07, .052)); rr = nb.mixf(film, rr, .7); col = nb.mixc(nb.mul(e, .5), col, (.11, .1, .085)); h = nb.mul(fine, .06)
    if seam is not None: m = near(nb, pos[seam], 0.0, .004, .006); h = nb.add(h, nb.mul(m, .5)); col = nb.mixc(nb.mul(m, .35), col, (.09, .082, .07))
    g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.02)), .25, .7), .7); return nb.mixc(g, col, (.045, .038, .027)), nb.mixf(g, rr, .85), 0.0, h


def print_on(nb, base, seed=0.0, inks=(), rough=.5, foxed=.5, wet=()):
    """Paper or a white dial: yellowed from the edges, printed, one or two stains."""
    pos = studs(nb); big, fine, fib = nb.noise(9, 6, .65, seed=seed), nb.noise(60, 5, .6, seed=seed + 1), nb.noise(140, 3, .6, seed=seed + 2); fr = nb.smooth(nb.nrm()[1], -.3, -.6)
    col = nb.mixc(big, [c * .78 for c in base], base); col = nb.mixc(nb.mul(nb.smooth(big, .5, .75), foxed), col, (.3, .2, .09)); col = nb.mixc(nb.smooth(fine, .62, .8, 0, .35 * foxed), col, (.2, .12, .05))
    for im, box, rgb, amt in inks: col = nb.mixc(nb.mul(nb.mul(xz(nb, im, *box), fr), amt), col, rgb)
    rr = nb.add(rough, nb.mul(fib, .2))
    if wet: q = spots(nb, pos, wet, seed + 3); col = nb.mixc(nb.mul(q, .7), col, (.16, .11, .05)); rr = nb.mixf(q, rr, .75)
    g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.02)), .25, .7), .6); return nb.mixc(g, col, (.05, .04, .025)), rr, 0.0, nb.mul(fib, .06)


def clear_glass(nb, rgb=(.42, .5, .45), seed=0.0, line=None):
    pos = studs(nb); f = nb.noise(30, 6, .65, seed=seed); col, rr = nb.mixc(f, [c * .8 for c in rgb], rgb), nb.add(.06, nb.mul(f, .12))
    if line: q = nb.mul(near(nb, nb.add(pos[2], nb.mul(nb.sub(f, .5), .02)), line, .006, .02), .7); col = nb.mixc(q, col, (.6, .57, .47)); rr = nb.mixf(q, rr, .8)
    s = nb.mul(nb.smooth(nb.noise(12, 6, .7, seed=seed + 4), .55, .75), .4); return nb.mixc(s, col, (.5, .47, .38)), nb.mixf(s, rr, .55), 0.0, nb.mul(f, .03)


def lit(nb, rgb): f = nb.noise(20, 5, .6); return nb.mixc(f, [c * .85 for c in rgb], rgb), .35, 0.0, nb.mul(f, .03)


# ---------------------------------------------------------------------------- drawings: ink = 1
PICTURES = {}
def picture(name, m):
    if name not in PICTURES: m = np.clip(np.array(m, float), 0, 1); PICTURES[name] = to_bpy(name, np.dstack([m, m, m]).astype(np.float32), 'Non-Color')      # to_bpy throws an older picture of that name away
    return PICTURES[name]


def dial_ink(name, items, box, px=1100):
    """Round scales: items = [(cx, cz, r, [figures], unit)], sweep 260 degrees with the zero at the lower left."""
    x0, z0, w, hh = box; W, H = int(w * px), int(hh * px); X, Z = lambda x: (x - x0) * px, lambda z: H - (z - z0) * px; words, lines = [], []
    for cx, cz, r, figs, unit in items:
        N = (len(figs) - 1) * 5
        for i in range(N + 1):
            a = math.radians(220 - 260 * i / N + 0); long = i % 5 == 0; c, s = math.cos(a), math.sin(a); r0 = r * (.74 if long else .82); lines.append(((X(cx + c * r0), Z(cz + s * r0)), (X(cx + c * r * .9), Z(cz + s * r * .9)), 7 if long else 3.5))
            if long: words.append((figs[i // 5], X(cx + c * r * .56), Z(cz + s * r * .56), r * .17 * px))
        for i in range(60): a, b = (math.radians(220 - 260 * (i + k) / 60) for k in (0, 1)); lines.append(((X(cx + math.cos(a) * r * .9), Z(cz + math.sin(a) * r * .9)), (X(cx + math.cos(b) * r * .9), Z(cz + math.sin(b) * r * .9)), 4))
        words.append((unit, X(cx), Z(cz - r * .5), r * .15 * px))
    m = np.array(sans_mask(W, H, words), float)
    for a, b, k in lines: draw_line(m, a, b, k)
    return picture(name, m)


STROKES = {'0': [[(.5, 1), (.12, .75), (.1, .3), (.45, 0), (.85, .3), (.82, .75), (.5, 1)]], '1': [[(.3, .8), (.55, 1), (.5, 0)]], '2': [[(.12, .75), (.45, 1), (.8, .75), (.6, .4), (.1, .02), (.9, .05)]], '3': [[(.15, .9), (.55, 1), (.8, .78), (.45, .54), (.85, .3), (.5, 0), (.1, .12)]],
           '4': [[(.6, 1), (.1, .38), (.9, .4)], [(.65, .65), (.6, 0)]], '5': [[(.85, 1), (.25, .97), (.2, .58), (.6, .62), (.85, .32), (.5, 0), (.12, .1)]], '.': [[(.35, .02), (.42, .06)]]}


def label_ink(name, head, hand, seed):
    W, H = 720, 440; rng = np.random.default_rng(seed); m = np.array(sans_mask(W, H, [(head, W / 2, 95, 62)]), float)
    for y in (185, 385): draw_line(m, (90, y), (630, y), 4, .6)
    x = 175
    for ch in hand:
        for st in STROKES[ch]:
            p = [(x + 78 * a + rng.normal(0, 2.5) + 14 * b, 345 - 125 * b + rng.normal(0, 3)) for a, b in st]; q = [p[0]]
            for i in range(1, len(p) - 1):      # round the corners the way a pen does
                for t in (.25, .5, .75): a, b = [(p[i][k] + p[i - 1][k]) / 2 for k in (0, 1)], [(p[i][k] + p[i + 1][k]) / 2 for k in (0, 1)]; q.append(tuple((1 - t) ** 2 * a[k] + 2 * t * (1 - t) * p[i][k] + t * t * b[k] for k in (0, 1)))
            q.append(p[-1])
            for a, b in zip(q, q[1:]): draw_line(m, a, b, 9 + rng.normal(0, .8), .92)
        x += 48 if ch == '.' else 104
    return picture(name, m)


def panel_ink():
    P = 300; W, H = int(6 * P), int(3.6 * P); X, Z = lambda x: (x + 3) * P, lambda z: H - (z + 1.8) * P
    it = [('FILTERS', X(0), Z(1.5), .16 * P)] + [(str(n), X(x - .92), Z(z), .34 * P) for n, (x, z, s) in CELL.items()] + [(w, X(s * 1.62 - .52 + dx), Z(1.36), .058 * P) for s in (-1, 1) for w, dx in (('IN SERVICE', .28), ('WASH', .74), ('WASHING', 1.2))]
    return picture('PanelInk', sans_mask(W, H, it)), (-3, -1.8, 6, 3.6)


def plate_ink():
    P = 600; W, H = int(1.9 * P), int(1.2 * P); return picture('PlateInk', sans_mask(W, H, [('FILTERED WATER', W / 2, .2 * P, .145 * P), ('RAW WATER', W / 2, 1.0 * P, .145 * P)])), (-.95, 5.1, 1.9, 1.2)


def handle_ink():
    P = 900; W, H = int(.72 * P), int(1.5 * P); return picture('HandleInk', sans_mask(W, H, [('ON', W / 2 - .235 * P, H / 2 - .45 * P, .08 * P), ('OFF', W / 2 - .235 * P, H / 2 + .45 * P, .08 * P)])), (-.36, -.75, .72, 1.5)


# ---------------------------------------------------------------------------- what each surface of each prop gets
def specs_for(name, s, q):
    """name without the twin letter, s = '' or 'B', q = seed."""
    B = bool(s); black, cream = (.016, .015, .014), (.55, .5, .37); tap = (-.95, 0, .95)
    iron = dict(primer=(.17, .05, .032))
    if name == 'SamplePointBoard':
        return {'Green': (coat, dict(base=WGREEN, seed=q, marks=[((-1.76, -.2, 5.72), (.12, .06, .1), .9), ((1.7, -.22, 2.86), (.07, .06, .11), .9)], rust=[(-1.72, 5.66, 1.1, .05, .8), (1.72, 5.66, .7, .035, .6), (-1.72, 2.86, .4, .05, .7), (.42, 4.5, .9, .05, .35)], stains=[((x, -.12, zz), (w, .08, hh), a) for x, zz, w, hh, a in ((-.95, 3.36, .24, .2, .5), (0, 3.4, .3, .3, .65), (.95, 3.34, .2, .16, .45))])),
                'Enamel': (coat, dict(base=WWHITE, seed=q + 2, gloss=.2, primer=(.03, .035, .05), streaks=.3, stain=.3, rough_cast=.06, dust=.2, marks=[((.7, -1.09, 3.2), (.13, .06, .05), .9), ((-1.5, -1.0, 3.22), (.07, .1, .05), .8)], lime=[((x, -.52, 2.68), (r, .25, .1), a) for x, r, a in zip(tap, (.16, .3, .22), (.45, .8, .6))] + [((0, -.17, 3.0), (1.3, .05, .1), .5)], stains=[((0, -.55, 2.66), (.55, .4, .12), .9), ((.5, -.6, 2.66), (.5, .22, .09), .6)], rust_front=-.86, rust=[(.7, 3.17, .5, .035, .8), (-1.45, 3.1, .35, .03, .6)])),
                'Pipe': (coat, dict(base=WPIPE, seed=q + 4, rust=[(1.35, 5.68, .7, .09, .6), (0, 2.45, .35, .07, .7)], marks=[((0, -.5, 1.8), (.13, .12, .1), .9)], tide=.45, stains=[((0, -.4, 1.78), (.2, .25, .12), .6)])),
                'Cream': (coat, dict(base=(.6, .56, .43), seed=q + 10, gloss=.2, primer=(.03, .035, .05), wear=.55, stain=.3, rough_cast=.04, streaks=.2, inks=[(*plate_ink(), (.006, .006, .005), 1.5)], marks=[((.93, -.16, 5.14), (.09, .05, .07), .9), ((-.94, -.16, 6.26), (.07, .05, .08), .9)], rust=[(-.88, 5.29, .16, .02, .7), (.88, 6.09, .17, .025, .8)])),
                'Wire': (bare_steel, dict(seed=q + 6, rusty=.8)), 'Bolt': (nut, dict(seed=q + 8))}
    if name == 'SamplePointTaps':
        return {'Brass': (yellow_metal, dict(seed=q, bright=[((x, -1.28, 4.975), (.16, .14, .16), 1.0) for x in tap] + [((0, -1.05, 4.95), (.09, .2, .08), .6)], fade=True, green=[((-.95, -1.1, 4.21), (.13, .13, .09), .6), ((.03, -1.12, 4.22), (.1, .1, .07), .8), ((0, -.47, 4.52), (.2, .07, .1), .85), ((-.95, -.47, 4.5), (.2, .07, .1), .8), ((.95, -.47, 4.55), (.2, .07, .16), .7)]))}
    if name.startswith('SampleBottle'):
        raw = name.endswith('Raw')
        return {'Stopper': surface(clear_glass, clear=.7, rgb=(.2, .25, .225), seed=q + 8), 'Label': (print_on, dict(base=(.68, .62, .46), seed=q, foxed=.4, inks=[(label_ink(name + 'Ink', 'RAW' if raw else 'FILTERED', '3.40' if raw else '3.52', 4 + raw), (-.156, .19, .312, .22), (.03, .032, .07), .9)], wet=[((.1, -.14, .2), (.09, .08, .05), .8)])),
                'Glass': surface(clear_glass, clear=.7, rgb=(.17, .215, .19), seed=q), 'Water': surface(clear_glass, clear=.5, rgb=(.03, .025, .016) if raw else (.38, .42, .36), seed=q + 3), 'Black': (lit, dict(rgb=(.006, .006, .006)))}
    if name == 'ComparatorCabinet':
        return {'Dark': (coat, dict(base=WDARK, seed=q, tide=.2, wear=.8, marks=[((.9, -1.55, .2), (.2, .05, .06), .9)])), 'Bench': (coat, dict(base=WSLATE, seed=q + 2, gloss=.22, wear=.35, primer=(.09, .06, .04), dust=.35, stain=0, rough_cast=.1, stains=[((.55, -1.3, 3.0), (.3, .24, .06), .5)], lime=[((1.0, -.9, 3.0), (.16, .2, .05), .5)])), 'Steel': (bare_steel, dict(seed=q + 3, bright=[((.13, -1.86, 1.72), (.08, .08, .16), 1.0)])),
                'Green': (coat, dict(base=WGREEN, seed=q + 4, touch=[((.34, -1.74, 1.75), (.2, .05, .3), .8), ((-.24, -1.74, 1.68), (.14, .05, .22), .5)], marks=[((1.38, -1.72, .45), (.07, .06, .14), .9), ((-1.36, -1.72, 2.68), (.09, .06, .05), .9), ((-.06, -1.73, .5), (.04, .06, .1), .8)], rust=[(-1.4, 2.3, .55, .04, .7), (1.4, .72, .35, .04, .7)],
                                  stains=[((.1, -1.72, .5), (1.2, .07, .14), .35)]))}
    if name == 'ComparatorUnit':
        box = (-1.35, 4.1, 1.6, .6); ink = dial_ink('UnitDials', [(-1.05, 4.4, .206, ['0', '20', '40', '60', '80', '100'], 'COLOUR'), (-.05, 4.4, .206, ['0', '2', '4', '6', '8', '10'], 'TURBIDITY')], box)
        return {'Sage': (coat, dict(base=WSAGE, seed=q, gloss=.34, wear=.42, rough_cast=.12, streaks=.3, touch=[((-.55, -1.45, 3.2), (.6, .1, .08), .7), ((1.4, -1.45, 3.25), (.08, .1, .14), .7)], marks=[((.33, -1.45, 4.72), (.06, .07, .06), .9), ((-1.44, -1.44, 3.12), (.05, .06, .07), .9)], stains=[((-.9, -.8, 4.75), (.2, .16, .04), .6)])),
                'Black': (bakelite, dict(seed=q + 2, touch=[((-.55, -1.6, 4.42), (.14, .14, .14), 1.0), ((.95, -.45, 4.12), (.4, .08, .06), .8)])), 'Rubber': (bakelite, dict(seed=q + 3)), 'Steel': (bare_steel, dict(seed=q + 4, rusty=.15)),
                'Face': (print_on, dict(base=(.66, .63, .52), seed=q, inks=[(ink, box, black, .95)], rough=.3, foxed=.25)), 'Paper': (print_on, dict(base=(.66, .62, .48), seed=q + 5, foxed=.3)), 'Milk': (lit, dict(rgb=(.8, .78, .7))), 'Tube': surface(clear_glass, clear=.45, seed=q + 6)}
    if name == 'GaugeCase':
        m = [((-.72, -.38, -.47), (.12, .07, .08), .9), ((.79, -.38, .2), (.05, .07, .13), .9)] if not B else [((.7, -.38, .5), (.14, .07, .06), .9), ((-.79, -.38, .1), (.05, .07, .1), .9), ((.5, -.38, -.52), (.08, .07, .05), .9)]
        return {'Case': (coat, dict(base=(.085, .09, .086), seed=q, gloss=.3, wear=.6, rough_cast=.3, marks=m, rust=[(-.86, .3, .3, .04, .8), (.86, -.42, .18, .04, .7)] if not B else [(.86, .3, .36, .045, .8), (0, -.5, .1, .06, .6)])), 'Face': (coat, dict(base=(.055, .055, .052), seed=q + 2, gloss=.5, wear=.1, rough_cast=.04, streaks=0, stain=0)), 'Bolt': (nut, dict(seed=q + 3)),
                'Brass': (yellow_metal, dict(seed=q + 4, fade=True, green=[((0, -.18, -.68), (.1, .12, .08), .8)] if not B else [((0, -.02, -.82), (.12, .1, .1), .9)]))}
    if name == 'BreakerHandle':
        im, box = handle_ink(); arc_ = [((-.2, -.05, .42), (.14, .04, .2), .5)] if not B else [((.18, -.05, -.4), (.12, .04, .24), .5)]
        return {'Steel': (coat, dict(base=(.13, .135, .13), seed=q, gloss=.32, wear=.62, rough_cast=.1, inks=[(im, box, (.62, .56, .42), .95)], touch=[((.06 if B else -.05, -.05, .3), (.2, .05, .3), .6)], stains=arc_, marks=[((.33, -.05, -.7), (.07, .05, .06), .9)] if not B else [((-.33, -.05, .7), (.06, .05, .08), .9), ((.34, -.05, .1), (.04, .05, .1), .9)], rust=[(-.28, .62, .11, .02, .7), (.28, -.68, .08, .03, .6)] if not B else [(.28, .62, .36, .03, .8)], grease=[((0, -.08, 0), (.27, .12, .27), .8)])),
                'Bolt': (nut, dict(seed=q + 3, base=(.13, .135, .13))), 'Black': (bakelite, dict(seed=q + 5, seam=0, touch=[((0, -.33, -.62), (.13, .13, .24), 1.0)]))}
    if name == 'WashTableBody':
        m = [((-1.1, -.52, .5), (.08, .07, .2), .9), ((.5, -.54, .3), (.22, .06, .05), .9)] if not B else [((1.1, -.52, .75), (.07, .07, .16), .9), ((-.4, -.54, 2.93), (.15, .06, .05), .9)]
        return {'Green': (coat, dict(base=WGREEN, seed=q, tide=.62 if B else .55, marks=m, rust=[(-1.0, 2.88, .8, .05, .8), (1.0, 1.6, .5, .04, .7), (1.0, .32, .2, .06, .7)] if not B else [(1.0, 2.88, 1.1, .05, .8), (-1.0, 1.6, .7, .045, .7)], stains=[((-.3, -.53, 2.95), (.4, .06, .08), .5)] if not B else [((.45, -.53, 2.95), (.3, .06, .07), .5)], patch=((-.75, 2.9, .3, .1), (.1, .165, .14)) if B else None)),
                'Dark': (coat, dict(base=WDARK, seed=q + 1, tide=.3, wear=.8)), 'Bolt': (nut, dict(seed=q + 2)), 'Brass': (yellow_metal, dict(seed=q + 3, green=[((.5, -.02, 2.4), (.23, .23, .1), .9), ((-.5, -.02, 2.4), (.23, .23, .1), .6)])),
                'Bench': (coat, dict(base=(.055, .057, .056), seed=q + 4, gloss=.2, wear=.42, primer=(.1, .075, .05), stain=0, rough_cast=.08, dust=.3, ring=[(.82, .24, 3.2, .345, .75)] if not B else [(.8, .22, 3.2, .4, .6)], stains=[((-.45, -.5, 3.2), (.24, .2, .04), .5)], touch=[((0, -.69, 3.15), (.9, .05, .08), .5)])),
                'Pipe': (coat, dict(base=WPIPE, seed=q + 5, tide=.6, rust=[(-.5, 1.7, .6, .1, .7), (.5, 2.3, .4, .09, .6)], marks=[((.5, -.15, 1.76), (.16, .1, .06), .9)], grease=[((-.5, -.02, 2.3), (.18, .18, .1), .7)]))}
    if name == 'WashTableTop':
        box = (-1.2, 3.64, .76, .76); ink = dial_ink('AirDial' + s, [(-.82, 4.02, .33, ['0', '2', '4', '6', '8', '10'], 'LB SQ IN')], box, 1300)
        grip = [((x, -.3, 4.02), (.12, .12, .22), 1.0) for x in (-.28, .28)]
        return {'Enamel': (coat, dict(base=WCREAM, seed=q, gloss=.22, primer=(.03, .035, .05), wear=.7, stain=.3, rough_cast=.08, marks=[((-.485 if B else .485, -.575, 3.27), (.05, .05, .04), .9)], grease=[((x, -.3, 3.28), (.13, .2, .1), .7) for x in (-.28, .28)])), 'Steel': (bare_steel, dict(seed=q + 1, rusty=.35)), 'Bolt': (nut, dict(seed=q + 2, base=WCREAM)),
                'Brass': (yellow_metal, dict(seed=q + 3, bright=[((.82, .0, 4.7), (.2, .2, .12), .5)], green=[((.82, .24, 3.3), (.32, .32, .1), .85), ((.82, .24, 4.6), (.28, .28, .05), .6), ((-.82, .3, 3.3), (.14, .14, .1), .7)])), 'Black': (bakelite, dict(seed=q + 4, touch=grip, base=(.03, .029, .027))),
                'Face': (print_on, dict(base=(.66, .63, .52), seed=q, inks=[(ink, box, black, .95)], rough=.3, foxed=.3)), 'Cream': (coat, dict(base=WCREAM, seed=q + 5, gloss=.2, primer=(.03, .035, .05), wear=.6, stain=.3, rough_cast=.05, rust=[(1.13, 4.0, .4, .03, .8), (.51, 4.0, .25, .025, .7)], lime=[((.82, .5, 3.5), (.34, .06, .14), .5)])), 'Dark': (lit, dict(rgb=(.03, .02, .018))), 'Glass': surface(clear_glass, clear=.75, seed=q + 6)}
    if name == 'FilterPanel':
        im, box = panel_ink(); plates = [((s_ * 1.62 - .52 + dx, -.16, 1.36), (.2, .05, .06), .3) for s_ in (-1, 1) for _, dx in LAMPS]
        return {'Cream': (coat, dict(base=WCREAM, seed=q, gloss=.34, wear=.3, rough_cast=.12, streaks=.5, primer=(.2, .16, .1), marks=[((2.86, -.14, -1.66), (.12, .05, .08), .9), ((-2.74, -.14, .7), (.05, .05, .14), .9)], rust=[(-1.62 - .52 + .28, .72, .5, .035, .6), (1.62 - .52 + 1.2, -.2, .4, .03, .6), (0, 1.32, .35, .04, .4)], stains=[((-.5, -.14, -1.55), (.8, .05, .14), .6), ((2.3, -.14, 1.5), (.5, .05, .12), .5)], touch=[((-2.54, -.14, .3), (.2, .04, .25), .25)])),
                'Green': (coat, dict(base=WGREEN, seed=q + 1, wear=.6, marks=[((-2.96, -.2, -1.72), (.16, .08, .12), .9), ((2.97, -.2, .4), (.05, .08, .2), .9)])), 'Bolt': (nut, dict(seed=q + 2)), 'Dark': (coat, dict(base=WDARK, seed=q + 3, gloss=.3, wear=.4, inks=[(im, box, cream, .95)])), 'Line': (coat, dict(base=(.03, .031, .03), seed=q + 4, gloss=.4, wear=.55, stain=0, primer=(.3, .26, .18))),
                'Enamel': (coat, dict(base=(.6, .56, .43), seed=q + 5, gloss=.2, primer=(.03, .035, .05), wear=.55, stain=.3, rough_cast=.04, streaks=.2, inks=[(im, box, (.006, .006, .005), 1.5)], marks=[((-2.3, -.18, -1.1), (.05, .04, .05), .9), ((.92, -.18, .24), (.04, .04, .06), .9)])), 'Brass': (yellow_metal, dict(seed=q + 6, dull=.9)), 'Lens': (lit, dict(rgb=(.75, .74, .7)))}
    if name == 'FilterPanelBack':
        return {'Green': (coat, dict(base=WGREEN, seed=q, tide=None, streaks=.7, marks=[((2.7, .03, -1.6), (.2, .06, .1), .9), ((-2.46, .2, -5.55), (.06, .1, .06), .9)], rust=[(-2.4, .95, .8, .05, .8), (2.4, -1.45, 1.4, .05, .8), (.0, 1.0, .7, .06, .6), (1.6, -1.2, .35, .08, .6)], stains=[((1.2, .03, -1.3), (.9, .06, .3), .6), ((-2.4, .2, -5.5), (.2, .2, .5), .8), ((2.4, .2, -5.55), (.2, .2, .32), .7)])), 'Dark': (coat, dict(base=WDARK, seed=q + 1, wear=.7)), 'Steel': (bare_steel, dict(seed=q + 2, rusty=.6)), 'Bolt': (nut, dict(seed=q + 3))}
    raise KeyError(name)


SETS = {'Board': (sample_board,), 'Taps': (sample_taps,), 'Bottles': (lambda: bottle('SampleBottleClear', False), lambda: bottle('SampleBottleRaw', True)), 'Cabinet': (comp_cabinet,), 'Unit': (comp_unit,), 'Gauge': (gauge_case,), 'Handle': (breaker_handle,),
        'Table': (table_body,), 'Top': (table_top,), 'Panel': (filter_panel,), 'PanelBack': (filter_panel_back,)}
TWINS = ('Gauge', 'Handle', 'Table', 'Top')
SIZE = {'Bottles': 1024, 'Taps': 1024, 'Gauge': 1024, 'Handle': 1024}
MOVES = {'SamplePointTaps_Lever': ('turn', (0, -.78, 4.87), 'Z', 0, 90, .12, ['SamplePointTaps']), 'BreakerHandle_Grip': ('turn', (0, 0, 0), 'Y', 0, 180, .24, ['BreakerHandle']),
         'WashTableTop_Needle': ('turn', (-.82, .16, 4.02), 'Y', -130, 130, .05, ['WashTableTop']), 'WashTableTop_Air': ('turn', (-.28, -.3, 3.37), 'X', 0, 75, .12, ['WashTableTop']), 'WashTableTop_Wash': ('turn', (.28, -.3, 3.37), 'X', 0, 75, .12, ['WashTableTop']), 'WashTableTop_Float': ('slide', (.82, .24, 4.42), 'Z', -.7, 0, 0, ['WashTableTop'])}


# ---------------------------------------------------------------------------- the grey shapes were measured in metres, so their edges and round parts passed too easily: put that right here
def enough(seg, d):
    """Sides for a round part of this width in studs (M3), six-sided nuts left alone."""
    if seg == 6 and d < .35: return seg
    return max(seg, next(n for top, n in ((.05, 5), (.1, 8), (.21, 11), (.31, 12), (1.0, 21), (3.0, 28), (99, 42)) if d <= top))


def rounder():
    cyl, lathe, sweep, box = Prop.cyl, Prop.lathe, Prop.sweep, Prop.box
    def cyl2(self, surf, r, h, pos, axis='Z', rot=(0, 0, 0), seg=24, bevel=.003, **k):
        n = enough(seg, 2 * r); c = min(bevel, r * .4, h * .4)
        if seg == 6 and not bevel and r < .06 and surf == 'Bolt' and self.name in ('SamplePointBoard', 'WashTableBody', 'GaugeCase'):       # a bolt head you can walk up to: its rim is broken, its foot is in the metal
            up = 1 if axis == 'Z' or pos[1] > .6 else -1; return lathe(self, surf, [(r, -h / 2), (r, h / 2 - .011), (r - .013, h / 2), (0, h / 2)] if up > 0 else [(0, -h / 2), (r - .013, -h / 2), (r, .011 - h / 2), (r, h / 2)], pos, axis=axis, rot=rot, seg=6)
        if c < .004 or k: return cyl(self, surf, r, h, pos, axis=axis, rot=rot, seg=n, bevel=0, **k)
        return lathe(self, surf, [(0, -h / 2), (r - c, -h / 2), (r, c - h / 2), (r, h / 2 - c), (r - c, h / 2), (0, h / 2)], pos, axis=axis, rot=rot, seg=n)      # one plain chamfer in place of a doubled one
    def lathe2(self, surf, prof, *a, seg=32, **k): return lathe(self, surf, prof, *a, seg=enough(seg, 2 * max(q[0] for q in prof)), **k)
    def sweep2(self, surf, pts, radius=.01, seg=16, *a, prof=None, **k): return sweep(self, surf, pts, radius, enough(seg, 2 * radius) if not prof and radius > .025 else seg, *a, prof=prof, **k)
    def box2(self, surf, size, pos, *a, bevel=.004, seg=2, **k): return box(self, surf, size, pos, *a, bevel=min(bevel, .041) if seg == 1 else bevel, seg=seg, **k)
    def screw(self, surf, pos, normal, r=.005): q = Vector((0, 0, 1)).rotation_difference(Vector(normal).normalized()).to_matrix().to_4x4(); lathe(self, surf, [(r, 0), (r * .8, r * .42), (0, r * .5)], Vector(pos), rot=q, seg=8)
    Prop.screw = screw; Prop.cyl, Prop.lathe, Prop.sweep, Prop.box = cyl2, lathe2, sweep2, box2


def soften(p, width=.013):
    """A small chamfer on every outer edge a player can see that has none yet."""
    from mathutils.bvhtree import BVHTree
    dirs = [Vector((math.cos(i * 2.4) * math.sqrt(1 - ((i + .5) / 24 - 1) ** 2), math.sin(i * 2.4) * math.sqrt(1 - ((i + .5) / 24 - 1) ** 2), (i + .5) / 24 - 1)) for i in range(48)]
    V, T = [], []
    for suf, b in p.parts.items():
        if suf in ('_Glass', '_Water'): continue
        b.verts.index_update(); k = len(V); V += [v.co.copy() for v in b.verts]; T += [[k + v.index for v in f.verts] for f in b.faces]
    tree = BVHTree.FromPolygons(V, T)
    def seen(f):
        for c in [f.calc_center_median()] + [v.co.lerp(f.calc_center_median(), .04) for v in f.verts]:
            for d in dirs:
                if d.dot(f.normal) > .05 and (p.kind != 'wall' or d.y < .2) and tree.ray_cast(c + f.normal * 2e-5, d)[0] is None: return True
        return False
    for suf, b in p.parts.items():
        b.normal_update(); bmesh.ops.remove_doubles(b, verts=b.verts, dist=.00005); b.normal_update(); look, es = {}, []
        def wide(f, e): return f.calc_area() / max(e.calc_length(), 1e-9)
        for e in b.edges:
            if len(e.link_faces) != 2 or not e.is_convex or e.calc_length() < .02 * STUD: continue
            f, g = e.link_faces
            if math.degrees(e.calc_face_angle(0)) < 58 or min(wide(f, e), wide(g, e)) < .029 * STUD: continue
            if len(f.verts) == 6 or len(g.verts) == 6 or (abs(math.degrees(e.calc_face_angle(0)) - 60) < 3): continue           # nuts
            for q in (f, g):
                if q not in look: look[q] = seen(q)
            if suf != '_Water' and look[f] and look[g]: es.append(e)
        whole = sum(e.calc_length() for e in b.edges if len(e.link_faces) == 2 and e.is_convex and math.degrees(e.calc_face_angle(0)) > 12); es.sort(key=lambda e: -e.calc_length()); left = sum(e.calc_length() for e in es); keep = []
        for e in es:                                                                # longest first, and stop where the bar's 2% is met: triangles go to edges you notice
            if left < whole * {'SamplePointBoard': .006, 'WashTableBody': .008, 'BreakerHandle': .008}.get(p.name, .012): break
            keep.append(e); left -= e.calc_length()
        es = keep
        if es: bmesh.ops.bevel(b, geom=es, offset=width * STUD, segments=1, affect='EDGES', profile=.5, clamp_overlap=True, material=-1)
        for f in b.faces: f.smooth = True


def cull(p):
    """Throw away faces buried in the same piece or flat on the wall. Each piece is judged alone, so nothing shows when a lever turns."""
    for suf, b in p.parts.items():
        if suf in ('_Glass', '_Water', '_Tubes'): continue
        b.normal_update(); bmesh.ops.triangulate(b, faces=[f for f in b.faces if len(f.verts) > 4]); b.faces.index_update()
        if p.name == 'BreakerHandle': bmesh.ops.dissolve_degenerate(b, dist=.006 * STUD, edges=[e for e in b.edges if all(abs(v.co.z) > .73 * STUD for v in e.verts)]); b.faces.index_update()      # slivers at the plate's corners get no room on the texture
        me = bpy.data.meshes.new('cull'); b.to_mesh(me); me.calc_loop_triangles(); o = bpy.data.objects.new('cull', me); o['kind'] = 'wall' if p.kind == 'wall' or p.name.startswith('SamplePoint') and suf != '_Crate' else 'floor'
        gone = occluded_faces([o]).get(o, set()); b.faces.ensure_lookup_table(); dead = [b.faces[i] for i in gone if not (p.name == 'GaugeCase' and p.slots[suf][b.faces[i].material_index] == 'Face')]
        if dead and '--dry' in ARGS: wrong(p, suf, b, dead)
        if dead: bmesh.ops.delete(b, geom=dead, context='FACES')
        bpy.data.objects.remove(o); bpy.data.meshes.remove(me)


def wrong(p, suf, b, dead):
    """A buried face is buried from both sides. One thrown away whose BACK looks out into the room was turned the wrong way: say so, bar.py only sees what is left."""
    from mathutils.bvhtree import BVHTree
    tree = BVHTree.FromBMesh(b); dirs = [Vector((math.cos(i * 2.4) * math.sqrt(1 - ((i + .5) / 24 - 1) ** 2), math.sin(i * 2.4) * math.sqrt(1 - ((i + .5) / 24 - 1) ** 2), (i + .5) / 24 - 1)) for i in range(48)]; area = {}
    for f in dead:
        c = f.calc_center_median(); out = sum(1 for d in dirs if d.dot(f.normal) < -.1 and d.y < .1 and tree.ray_cast(c - f.normal * 2e-5, d)[0] is None)
        if out >= 6: k = p.slots[suf][f.material_index]; area[k] = area.get(k, 0) + f.calc_area() / STUD ** 2
    for k, a in area.items():
        if a > .004: log('TURNED', p.name + suf, k, '%.3f square studs' % a)


def tally(p, when):
    if '--dry' not in ARGS: return
    b = p.bm(''); c = {}
    for f in b.faces: c[p.slots[''][f.material_index]] = c.get(p.slots[''][f.material_index], 0) + len(f.verts) - 2
    log('TALLY', p.name, when, c)


def live():
    """Surfaces are wired for the bake (plain emission). For a picture straight from the nodes, wire the same sockets into a real shader."""
    for nb in MATNB.values():
        m = nb.mat_sockets; out = next(n for n in nb.N if n.type == 'OUTPUT_MATERIAL'); b = nb.N.new('ShaderNodeBsdfPrincipled'); k = nb.N.new('ShaderNodeBump'); k.inputs['Distance'].default_value = .01; k.inputs['Strength'].default_value = 1.0
        nb.Lk.new(m['height'], k.inputs['Height']); nb.Lk.new(k.outputs[0], b.inputs['Normal'])
        for key, s in (('Base Color', 'color'), ('Roughness', 'rough'), ('Metallic', 'metal')): nb.Lk.new(m[s], b.inputs[key])
        nb.Lk.new(b.outputs[0], out.inputs['Surface'])


# group: (sets, floor height or None, [(name, camera, target, angle, moves)]), all in studs
SHOTS = {'point': (('Board', 'Taps'), 0, [('front', (.9, -5.6, 5.0), (0, -.3, 3.9), 50), ('near', (-.9, -2.7, 5.1), (-.25, -.6, 4.0), 62), ('plates', (.35, -2.6, 5.5), (0, -.15, 5.68), 46)]),
         'bottles': (('Bottles',), None, [('pair', (.1, -1.75, .85), (0, 0, .38), 38)]),
         'lab': (('Cabinet', 'Unit'), 0, [('front', (1.4, -6.4, 5.1), (0, -.8, 2.6), 50), ('near', (-.1, -3.6, 5.2), (0, -1.0, 3.9), 58)]),
         'gauge': (('Gauge',), None, [('pair', (.7, -4.1, .4), (0, 0, -.03), 58)]), 'handle': (('Handle',), None, [('pair', (.7, -2.9, .5), (0, -.05, 0), 54)]),
         'table': (('Table', 'Top'), 0, [('pair', (1.2, -6.8, 5.2), (0, 0, 2.7), 58), ('near', (-1.5, -2.7, 5.3), (-1.75, 0, 3.8), 62)]),
         'panel': (('Panel', 'PanelBack'), -5.7, [('front', (1.6, -7.0, .3), (0, 0, -.2), 56), ('near', (-1.7, -2.4, .5), (-1.6, 0, .2), 62), ('back', (1.8, 7.5, -.6), (0, 0, -1.6), 58)])}


def look_works(res):
    """Straight from the surfaces, before any bake, in the hall's light: one warm lamp from the left, a little cold light from the right."""
    live(); sc = SCN; sc.render.engine = 'CYCLES'
    try:                                                                                    # pictures on the graphics card, the bakes stay where they are
        c = bpy.context.preferences.addons['cycles'].preferences; c.compute_device_type = 'CUDA'; c.get_devices()
        for d in c.devices: d.use = d.type == 'CUDA'
        if any(d.type == 'CUDA' for d in c.devices): sc.cycles.device = 'GPU'
    except Exception as e: log('no GPU', e)
    sc.cycles.samples = 8 if QUICK else 48; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 3 if QUICK else 5; sc.view_settings.view_transform = 'AgX'
    w = sc.world = bpy.data.worlds.new('w'); w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.05, .06, .07, 1); bg.inputs[1].default_value = .6
    m = bpy.data.materials.new('room'); m.use_nodes = True; m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.1, .115, .095, 1); m.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = .6
    for nb in MATNB.values():
        k = nb.mat.name.split('_')[1]
        if k in ('Glass', 'Water', 'Tube', 'Stopper'): next(n for n in nb.N if n.type == 'BSDF_PRINCIPLED').inputs['Alpha'].default_value = (.9 if 'Raw' in nb.mat.name else .45) if k == 'Water' else .28
    def slab(size, at):
        me = bpy.data.meshes.new('s'); b = bmesh.new(); bmesh.ops.create_cube(b, size=1); bmesh.ops.scale(b, vec=Vector(size) * STUD, verts=b.verts); bmesh.ops.translate(b, vec=Vector(at) * STUD, verts=b.verts); b.to_mesh(me); b.free(); me.materials.append(m)
        o = bpy.data.objects.new('s', me); sc.collection.objects.link(o); return o
    cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_start = .01
    def lamp(rgb, size): d = bpy.data.lights.new('l', 'AREA'); d.color = rgb; d.size = size; o = bpy.data.objects.new('l', d); sc.collection.objects.link(o); return o
    warm, cool = lamp((1, .8, .56), .6), lamp((.62, .8, 1), 1.4); mine = [o for o in SCN.objects if 'prop' in o]; sc.render.resolution_x, sc.render.resolution_y = int(res * 1.25), res
    for g, (sets, floor, shots) in SHOTS.items():
        got = [o for o in mine if o['texture_set'].removeprefix('F3').removesuffix('B') in sets or o['texture_set'].removeprefix('F3') in sets]
        if not got: continue
        wide = {'stand': 1.35, 'gauge': 1.15, 'handle': .65, 'table': 1.75, 'bottles': .3}.get(g, 0)
        for o in mine:
            o.hide_render = o not in got; s = 1 if o['prop'].endswith(('B', 'Raw')) else -1; o.location.x = s * wide * STUD
        ex = [slab((40, 40, .1), (0, 0, (0 if floor is None else floor) - (.05 if g != 'gauge' and g != 'handle' else 6))), slab((40, .1, 30), (0, 3.2 if g in ('table', 'bottles', 'stand') else .05, 5))] if g != 'panel' else [slab((40, 40, .1), (0, 0, -5.75))]
        for name, a, b, ang in shots:
            for o in got: o.hide_render = o.name.split('.')[0].endswith('_PlateFiltered') and name != 'plates'
            a, b = Vector(a), Vector(b); d = (a - b).length; side = 1 if a.y < b.y else -1
            for o, off, e in ((warm, (-.75 * d, -.55 * d * side, .85 * d), 2.6), (cool, (.95 * d, -.7 * d * side, .5 * d), .9)): o.location = (b + Vector(off)) * STUD; o.rotation_euler = (-Vector(off)).to_track_quat('-Z', 'Y').to_euler(); o.data.energy = e * d * d; o.data.size = .06 * d
            cam.location = a * STUD; cam.rotation_euler = (b - a).to_track_quat('-Z', 'Y').to_euler(); cam.data.angle = math.radians(ang); sc.render.filepath = os.path.join(PREV, 'paint_%s_%s.png' % (g, name)); bpy.ops.render.render(write_still=True); log('look', g, name)
        for o in ex: bpy.data.objects.remove(o)


def dry(ps, SP, path):
    """Nothing is baked or rendered: do all surfaces build, triangles, an FBX in studs for shape.py and inside_out.py."""
    global SURFMAT, MATNB, LAYOUTS
    LAYOUTS = {}; SURFMAT = {k: build_surface(k, v) for k, v in SP.items()}; MATNB = {nb.mat.name: nb for nb in SURFMAT.values()}; meshes, clones = [], []
    for p in ps:
        got = finish_prop(p, SCN.collection, legacy_glass=False); rec = [mesh_record(o, p, 'none') for o in got]; hid = occluded_faces(got); [np.save(os.path.join(OUT, '_work', o.name + '_hidden.npy'), np.array(sorted(hid.get(o, ())), int)) for o in got]; n = sum(m['tris'] for m in rec); meshes += rec; log('TRIS', p.name, n, 'of', p.tri_limit - 1, 'OVER' if n >= p.tri_limit else 'ok')
        for o in got: c = {}; [c.__setitem__(q.material_index, c.get(q.material_index, 0) + q.loop_total - 2) for q in o.data.polygons]; '_Lamp_' in o.name or log('PART', o.name, {o.data.materials[k].name.split('_')[1]: v for k, v in c.items()})
        for o in got: nm = o.name; o.name = nm + '_metres'; c = o.copy(); c.name = nm; c.data = o.data.copy(); SCN.collection.objects.link(c); c.data.transform(Matrix.Scale(S, 4)); clones.append(c)
    json.dump(dict(kit=KIT, meshes=meshes, texture_sets={}, density={}), open(path, 'w'), indent=2); set_mode(clones, 'OBJECT')
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, KIT + '.fbx'), use_selection=True, object_types={'MESH'}, apply_unit_scale=True, axis_forward='-Z', axis_up='Y', mesh_smooth_type='OFF', use_tspace=False, bake_anim=False)
    for c in clones: bpy.data.objects.remove(c)
    if '--look' in ARGS: look_works(520 if QUICK else 900)


def main_paint():
    rounder(); want = os.environ['BW_PAINT'].split(','); ps, SP, res = [], {}, {}
    for k in want:
        for s in ('', 'B') if k in TWINS else ('',):
            tex = 'F3' + k + s; res[tex] = (2048, SIZE.get(k, 2048))
            for i, make in enumerate(SETS[k]):
                p = make(); tally(p, 'made'); cull(p); tally(p, 'cull'); soften(p); tally(p, 'soft'); cull(p); tally(p, 'cull2'); base = p.name; p.name = base + s; p.texture_set = tex; p.tri_limit = LIMIT[base] + 1; q = 3.7 * (sum(map(ord, base)) % 19) + (47.3 if s else 0); sp = specs_for(base, s, q)
                for part, keys in p.slots.items():
                    for key in keys: SP[key + '_' + p.name] = sp[key]
                    p.slots[part] = [key + '_' + p.name for key in keys]
                ps.append(p)
    path = os.path.join(OUT, 'manifest.json')
    if '--dry' in ARGS: dry(ps, SP, path)
    else: run_kit(KIT + '_' + want[0], ps, SP, resolutions=res)
    man = json.load(open(path)); R = lambda v: [-v[0], v[2], v[1]]; have = {m['name'] for m in man['meshes']}
    for m in man['meshes']:
        s = 'B' if m['prop'].endswith('B') else ''; key = m['name'].replace(m['prop'], m['prop'][:-1] if s else m['prop'], 1)
        if key in MOVES: kind, piv, ax, a, b, hub, against = MOVES[key]; m['moves'] = dict(kind=kind, pivot=R(piv), axis=R({'X': (1, 0, 0), 'Y': (0, 1, 0), 'Z': (0, 0, 1)}[ax]), **{'from': a, 'to': b}, hub=hub, against=[x + s for x in against])
    json.dump(man, open(path, 'w'), indent=2)


if os.environ.get('BW_PAINT'):
    main_paint()


def show_baked():
    """The finished delivery: real FBX, real maps, same light and places as the look. BW_SHOW=<folder>[;<folder>] ... -- <picture folder>"""
    global MATNB
    MATNB = {}
    for folder in os.environ['BW_SHOW'].split(';'):
        man = json.load(open(os.path.join(folder, 'manifest.json'))); info = {m['name']: m for m in man['meshes']}; old = set(bpy.data.objects); mats = {}
        fbx = [f for f in os.listdir(folder) if f.endswith('.fbx')][0]; bpy.ops.import_scene.fbx(filepath=os.path.join(folder, fbx), use_image_search=False)
        for o in [o for o in bpy.data.objects if o not in old]:
            if o.type != 'MESH': continue
            m = info[o.name.split('.')[0]]; T = m['texture_set']; soft = next((a for k, a in (('_Glass', .28), ('_Water', .45), ('_Tubes', .28)) if k in o.name), 1); soft = .9 if 'Raw_Water' in o.name else soft; key = (T, soft)
            if key not in mats:
                x = mats[key] = bpy.data.materials.new(T); x.use_nodes = True; nt = x.node_tree; b = nt.nodes['Principled BSDF']; b.inputs['Alpha'].default_value = soft
                def im(kind, data):
                    t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(os.path.join(folder, T + '_' + kind + '.png')); t.image.colorspace_settings.name = 'Non-Color' if data else 'sRGB'; return t.outputs[0]
                nt.links.new(im('Color', 0), b.inputs['Base Color']); nt.links.new(im('Rough', 1), b.inputs['Roughness']); nt.links.new(im('Metal', 1), b.inputs['Metallic'])
                n = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(im('Normal', 1), n.inputs['Color']); nt.links.new(n.outputs[0], b.inputs['Normal'])
            o.data.transform(Matrix.Scale(STUD, 4) @ o.matrix_world); o.parent = None; o.matrix_world = Matrix(); o.data.materials.clear(); o.data.materials.append(mats[key]); o['prop'] = m['prop']; o['texture_set'] = T
            if o.name not in SCN.collection.objects: SCN.collection.objects.link(o)
    look_works(520 if QUICK else 900)


if os.environ.get('BW_SHOW') and not os.environ.get('BW_STAND'): show_baked()
