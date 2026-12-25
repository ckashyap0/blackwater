"""Paint library for the lift room: chips, rust, runs, bare steel, bakelite, prints.
Copied unchanged from floor3's f3_pedestal.py and f3_works_paint.py (branch claude/floor3-integration-e57fa4, 25 December). Change it here only for the lift room."""


PICTURES = {}


def studs(nb): return tuple(nb.mul(q, 1 / STUD) for q in nb.xyz())


def near(nb, v, c, w, soft): return nb.smooth(nb.math('ABSOLUTE', nb.sub(v, c)), w + soft, w)


def least(nb, a, b): return nb.math('MINIMUM', a, b)


def most(nb, a, b): return nb.math('MAXIMUM', a, b)


def cells(nb, scale, seed):
    """Flat random value per flake, so a chip breaks along angular pieces."""
    v = nb.n('ShaderNodeVectorMath', 'Vector', _operation='ADD', **{}) if False else nb.vmul(nb.co(), (1, 1, 1))
    nd = nb.N.new('ShaderNodeVectorMath'); nd.operation = 'ADD'; nb.Lk.new(v, nd.inputs[0]); nd.inputs[1].default_value = (seed, seed * 1.3, seed * .7)
    return nb.xyz(nb.vor(scale, 'F1', 'Color', vec=nd.outputs[0]))[0]


def field(nb, pos, marks, seed):
    """Distance field of all chips on one surface: below 1 the paint is gone. marks = [(where, half size, raggedness)] in studs."""
    big, mid = nb.noise(18, 3, .55, seed=seed + 7.7), nb.noise(70, 4, .6, seed=seed + 3.4); f1, f2 = cells(nb, 95, seed + 1.1), cells(nb, 230, seed + 2.3)
    rough = nb.add(nb.add(nb.mul(nb.sub(big, .5), 2.6), nb.mul(nb.sub(mid, .5), .6)), nb.add(nb.mul(nb.sub(f1, .5), .55), nb.mul(nb.sub(f2, .5), .3)))
    d = 9.0
    for at, size, ragged in marks:
        q = [nb.mul(nb.sub(v, c), 1 / w) for v, c, w in zip(pos, at, size)]
        e = nb.math('SQRT', nb.add(nb.add(nb.mul(q[0], q[0]), nb.mul(q[1], q[1])), nb.mul(q[2], q[2]))); d = least(nb, d, nb.add(e, nb.mul(rough, ragged)))
    return d, rough


def broken(nb, col, rr, met, h, d, seed, primer=(.17, .05, .032), deep=.55, clean=0.0, stain=0.0):
    """Paint broken away where d < 1: a step at the edge, a primer rim from nothing to wide, rusted iron with a few rubbed high spots."""
    gone = nb.smooth(d, 1.03, .985); u = nb.noise(26, 5, .62, seed=seed + 21.0); v = nb.noise(110, 4, .6, seed=seed + 5.2)
    iron = nb.mul(gone, nb.smooth(nb.add(d, nb.add(nb.mul(nb.sub(u, .52), 1.9), nb.mul(nb.sub(cells(nb, 150, seed + 9.0), .5), .22))), .93, .87))
    rust = nb.mixc(nb.smooth(u, .3, .7), (.026, .013, .009), (.115, .046, .019)); rust = nb.mixc(nb.smooth(v, .52, .7, 0, .6), rust, (.028, .015, .011))
    rub = nb.mul(nb.smooth(nb.add(nb.mul(nb.sub(1.0, d), .55), nb.mul(nb.sub(v, .5), .9)), .34, .5), nb.add(.35, clean)); rust = nb.mixc(rub, rust, (.2, .185, .165))
    edge = nb.mul(gone, nb.smooth(d, .9, 1.0))
    if stain:                                                                                # rust creeps out under the coat and bleeds into it: the paint browns long before it breaks
        halo = nb.mul(nb.smooth(nb.add(d, nb.mul(nb.sub(v, .5), .5)), 1.75, 1.0), nb.mul(stain, nb.add(.35, nb.mul(u, .8)))); col = nb.mixc(halo, col, nb.mixc(v, (.04, .027, .016), (.07, .038, .02))); rr = nb.mixf(halo, rr, .82); edge = nb.mul(edge, .25); primer = (.05, .024, .015); rust = nb.mixc(.45, rust, (.03, .016, .011))
    col = nb.mixc(gone, col, nb.mixc(v, [c * .6 for c in primer], primer)); col = nb.mixc(iron, col, rust); col = nb.mixc(nb.mul(edge, nb.add(.35, nb.mul(u, .9))), col, (.012, .008, .007))
    lip = nb.mul(nb.smooth(d, 1.2, 1.03), nb.sub(1.0, gone))                                  # the coat lifts a little, dirt sits against it
    rr = nb.mixf(gone, rr, .78); rr = nb.mixf(iron, rr, nb.mixf(rub, nb.add(.78, nb.mul(v, .16)), .42)); met = nb.mixf(gone, met, nb.mul(nb.mul(iron, rub), .75))
    h = nb.add(nb.mul(h, nb.sub(1.0, nb.mul(gone, .5))), nb.add(nb.mul(lip, .1), nb.add(nb.mul(gone, -deep), nb.mul(iron, nb.add(-.14, nb.mul(nb.sub(v, .5), .28))))))
    return col, rr, met, h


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


def bare_steel(nb, seed=0.0, bright=(), inks=(), rusty=.3, dark=1.0):
    pos = studs(nb); fine, big = nb.noise(90, 5, .6, seed=seed), nb.noise(9, 6, .66, seed=seed + 8.0); ring = nb.noise(46, 5, .6, stretch=(1, 1, .1), seed=seed + 4.0); hand = spots(nb, pos, bright, seed + 2, .6) if bright else 0.0
    col = nb.mixc(ring, [c * dark for c in (.14, .135, .125)], [c * dark for c in (.32, .31, .285)]); r = nb.mul(nb.mul(nb.smooth(nb.add(big, nb.mul(nb.sub(fine, .5), .4)), .52, .72), rusty), nb.sub(1.0, hand)); rr = nb.add(nb.mixf(hand, .4, .22), nb.mul(fine, .2)); met = nb.mixf(r, .88, .1)
    col = nb.mixc(r, col, nb.mixc(fine, (.05, .023, .012), (.17, .075, .032))); rr = nb.mixf(r, rr, .85); col = nb.mixc(nb.mul(hand, .45), col, (.46, .45, .42)); g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.025)), .22, .7), .85); h = nb.add(nb.mul(ring, .1), nb.mul(r, nb.mul(fine, .5)))
    for im, box, rgb, amt in inks: m = nb.mul(xz(nb, im, *box), nb.smooth(nb.nrm()[1], -.6, -.85)); col = nb.mixc(nb.mul(m, amt), col, rgb); rr = nb.mixf(m, rr, .55); met = nb.mixf(m, met, .05); h = nb.add(h, nb.mul(m, -.5))
    return nb.mixc(g, col, (.02, .016, .012)), nb.mixf(g, rr, .8), nb.mixf(g, met, .1), h


def bakelite(nb, seed=0.0, touch=(), seam=None, base=(.022, .021, .02)):
    pos = studs(nb); fine, big = nb.noise(110, 4, .6, seed=seed), nb.noise(8, 6, .65, seed=seed + 3); hand = spots(nb, pos, touch, seed + 2, .7) if touch else 0.0; e = nb.edge(.003, .03, .25)
    col = nb.mixc(big, base, [c * 1.9 for c in base]); rr = nb.add(nb.mixf(hand, .42, .2), nb.mul(fine, .14)); film = nb.mul(nb.smooth(big, .5, .72), nb.sub(1.0, hand)); col = nb.mixc(nb.mul(film, .5), col, (.08, .07, .052)); rr = nb.mixf(film, rr, .7); col = nb.mixc(nb.mul(e, .5), col, (.11, .1, .085)); h = nb.mul(fine, .06)
    if seam is not None: m = near(nb, pos[seam], 0.0, .004, .006); h = nb.add(h, nb.mul(m, .5)); col = nb.mixc(nb.mul(m, .35), col, (.09, .082, .07))
    g = nb.mul(nb.smooth(nb.sub(1.0, nb.ao(.02)), .25, .7), .7); return nb.mixc(g, col, (.045, .038, .027)), nb.mixf(g, rr, .85), 0.0, h


def picture(name, m):
    if name not in PICTURES: m = np.clip(np.array(m, float), 0, 1); PICTURES[name] = to_bpy(name, np.dstack([m, m, m]).astype(np.float32), 'Non-Color')      # to_bpy throws an older picture of that name away
    return PICTURES[name]
