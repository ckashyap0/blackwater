# kit-requires: f4_hands_on.py
"""Floor 4 batch 4, the paint of everything after the first pump knob (24 December 2026). Shapes: f4_hands_on.py, unchanged.

  python art/hq/assemble.py art/hq/kits/f4_hands_paint.py <out.py>
  blender -b --factory-startup --python <out.py> -- <folder>/<set> --set <set> --norender      bake one set
  blender -b --factory-startup --python <out.py> -- <folder>/look --look <views> --from <folder>   pictures of finished sets
Sets: lever (DialSet, DialMark), knob2, knob3 (DialKnob with other paint), radio (RadioKnob), box (WireBoxBody), door (WireBoxDoor, WireBoxTerminals).
Everything the painter works with is in studs. Heights are millimetres.
"""
D_ = lambda *c: tuple((q / 255 / 12.92 if q / 255 <= .04045 else ((q / 255 + .055) / 1.055) ** 2.4) for q in c)       # a screen colour, 0 to 255, for the painter
GREEN, OXIDE, DARK, MARK = D_(86, 104, 92), D_(118, 38, 30), D_(56, 57, 56), D_(88, 160, 104)     # the works' own colours. MARK is the works' green, lighter and cleaner: the player looks for it by torch
STREAK = ((.13, .055, .022), (.25, .115, .05))                                                    # rust water, thick and thin
SCALE = ((.075, .034, .018), (.17, .078, .036))                                                   # rust that sits on steel, darker


# ---- the same idea for everything painted after the knob. The critic: no even bright outline, no crumbs, rust below the chip, scratches short and straight.
def fall(src, reach, power=1.3):
    """What runs down out of src. reach = how far, in pixels, for every column (rows go up, so down is towards row 0)."""
    out = np.zeros(src.shape); far = int(reach.max())
    for d in range(1, far, 2):
        k = np.clip(1 - d / np.maximum(reach, 1), 0, 1) ** power; out[:-d] = np.maximum(out[:-d], src[d:] * k)
    return out


def worn_masks(box, blobs, seed, k=1.0, run=.13):
    """One damaged place. k = 1 for a thing in the hand, 3 for a cabinet: bites and pixels grow with it. run = longest rust stain (x k studs).
    Enamel breaks like glass: round, shell-shaped bites that meet in points. Its thickness shows as a sloping lip, wide on one side and hardly there on the other, so nothing draws a line round the chip."""
    u0, u1, v0, v1 = (q / k for q in box); rng = np.random.default_rng(seed); v, u = np.meshgrid(np.arange(v0, v1, 1 / PX), np.arange(u0, u1, 1 / PX), indexing='ij'); sh = u.shape
    big = min(max(w, h) for _, _, w, h, _ in blobs) / k; uu, vv = u + (grain(sh, .16, rng, 2.6) - .5) * big * .34, v + (grain(sh, .16, rng, 2.6) - .5) * big * .34; discs = []
    for x, y, w, h, t in blobs:
        w, h, c, sn = w / k, h / k, math.cos(t), math.sin(t); long, short = max(w, h), min(w, h); bites = [(0, 0, short * rng.uniform(.95, 1.2))]
        for side in (-1, 1):
            at, r = 0, bites[0][2]
            while at < long - short * .5 and len(bites) < 14:
                r2 = short * rng.uniform(.38, .95) * (1 - .35 * at / long); at += (r + r2) * rng.uniform(.5, .78); r = r2; bites.append((side * at, rng.uniform(-.4, .4) * short, r2))
        for at, q, r in list(bites):
            if rng.random() < .5: ang = rng.uniform(0, TAU); bites.append((at + math.cos(ang) * r * .9, q + math.sin(ang) * r * .9, r * rng.uniform(.3, .55)))
        for a, q, r in bites: a, q = (a, q) if w >= h else (q, a); discs.append((x / k + a * c - q * sn, y / k + a * sn + q * c, r))
        a, r = rng.uniform(0, TAU), short * rng.uniform(.1, .18); q = (w + short * .4, h + short * .4); discs.append((x / k + math.cos(a) * q[0] * c - math.sin(a) * q[1] * sn, y / k + math.cos(a) * q[0] * sn + math.sin(a) * q[1] * c, r))      # one splinter beside it
    lean = rng.uniform(0, TAU); d, core = np.full(sh, 9.), np.full(sh, 9.)
    for x, y, r in discs: d = np.minimum(d, np.hypot(uu - x, vv - y) - r); core = np.minimum(core, np.hypot(uu - x - r * .16 * math.cos(lean), vv - y - r * .16 * math.sin(lean)) - r * .8)
    lump, fine = grain(sh, .09, rng), grain(sh, .012, rng); lip = .0015 + .0085 * step(lump, .35, .75); inside = -d
    deep = np.clip(inside / (lip + .002), 0, 1); enamel = step(inside + (fine - .5) * .0016, lip - .0012, lip + .0012); steel = step(-core + (fine - .5) * .0016 + (lump - .5) * short * .4, -.0012, .0014) * enamel
    foot = step(-core + (grain(sh, .03, rng) - .5) * .02, .12 * short, .62 * short) * steel; pale = step(inside, 0, .001) * (1 - enamel)
    gone = step(inside, -.001, .001); cols = grain((8, sh[1]), .04, rng)[0]; wide = grain((8, sh[1]), .1, rng)[0]; reach = run * PX * step(cols * .6 + wide * .4, .4, .75)
    drop = fall(step(blur(gone, 4), .3, .9), reach); halo = step(-d + (grain(sh, .05, rng) - .5) * .05, -.034, .0) * (.35 + .65 * step(lump, .3, .6)); stain = np.clip(blur(drop, 5) * (.45 + .55 * grain(sh, .05, rng)) + .4 * halo, 0, 1) * (1 - gone)
    rim = step(np.minimum(np.minimum(u - u0, u1 - u), np.minimum(v - v0, v1 - v)), 0, .015)
    return np.dstack([enamel, steel, deep]) * rim[..., None], np.dstack([stain, foot, pale]) * rim[..., None]


def places(nb, tiles, flat, seed):
    """All damaged places of one paint: tiles = {name: (which flat map, box, blobs, k)}. Gives enamel, steel, deep, stain, foot, pale."""
    got = [0.0] * 6
    for i, (key, box, blobs, k) in enumerate(tiles):
        a, b = worn_masks(box, blobs, seed + i, k); got = [nb.math('MAXIMUM', g, m) for g, m in zip(got, [*lay(nb, a, box, *flat[key]), *lay(nb, b, box, *flat[key])])]
    return got


def strip(nb, got, s, base, seed, deep=.42, only=None):
    """Lay the damaged places over a finished paint. s = (colour, roughness, metal, height)."""
    col, rr, met, h = s; enamel, steel, low, stain, foot, pale = [nb.mul(g, only) for g in got] if only is not None else got
    n = nb.noise(34, 6, .66, seed=seed + .7); m = nb.noise(110, 4, .6, seed=seed + 2.9); top = nb.nrm()[2]
    col = nb.mixc(nb.mul(stain, .72), col, nb.mixc(n, *STREAK)); rr = nb.mixf(stain, rr, .82)
    col = nb.mixc(nb.mul(pale, .6), col, (base[0] * .56, base[1] * .5, base[2] * .42)); rr = nb.mixf(pale, rr, .8)                                             # the broken face of the enamel: old dirt sits in it, so it is darker than the paint, never a pale line
    col = nb.mixc(enamel, col, nb.mixc(n, (.062, .024, .017), (.115, .043, .03))); rr = nb.mixf(enamel, rr, .8)                                             # old primer, dull
    iron = nb.mixc(nb.smooth(n, .4, .62), (.082, .046, .028), (.155, .078, .038)); iron = nb.mixc(nb.smooth(m, .56, .72), iron, (.21, .115, .055))
    rub = nb.mul(nb.edge(.006, .02, .2), nb.smooth(m, .35, .6)); iron = nb.mixc(nb.mul(rub, .7), iron, (.25, .23, .205))                                     # rubbed back to steel, on the very edge only
    col = nb.mixc(steel, col, iron); rr = nb.mixf(steel, rr, nb.mixf(rub, .88, .45)); met = nb.mixf(enamel, met, nb.mul(nb.mul(steel, rub), .5)) if hasattr(met, 'is_output') or met else nb.mul(nb.mul(steel, rub), .5)
    col = nb.mixc(nb.mul(foot, .72), col, nb.mixc(m, (.022, .015, .011), (.05, .028, .018)))                                                            # rust is oldest, darkest, in the middle
    h = nb.add(h, nb.add(nb.mul(low, -deep), nb.mul(steel, nb.mul(nb.sub(m, .6), .16))))
    return col, rr, met, h


def pos(nb): return [nb.mul(q, 1 / STUD) for q in nb.xyz()]


def dist(nb, *d):
    """Length of a vector given by its parts."""
    q = nb.mul(d[0], d[0])
    for e in d[1:]: q = nb.add(q, nb.mul(e, e))
    return nb.math('SQRT', q)


def absd(nb, v, c=0.0): return nb.math('ABSOLUTE', nb.sub(v, c))


def most(nb, *m):
    q = m[0]
    for e in m[1:]: q = nb.math('MAXIMUM', q, e)
    return q


def bloom(nb, x, y, at, rad, seed=1.0, scale=40):
    """Rust that has crept out from under a screw: strong at the head, ragged, and gone without an edge."""
    d = dist(nb, nb.sub(x, at[0]), nb.sub(y, at[1])); rag = nb.mul(nb.sub(nb.noise(scale, 7, .72, seed=seed), .5), rad * 1.9); fade = nb.smooth(nb.add(d, rag), rad * 1.25, rad * .3)
    return nb.mul(fade, nb.mixf(nb.smooth(nb.noise(scale * 2.2, 5, .68, seed=seed + 5), .36, .6), .35, 1.0))


def drip(nb, u, v, at, wide, long, seed, amt=1.0):
    """Dirty water that ran down from one point: u across, v up."""
    line = nb.n('ShaderNodeCombineXYZ', 0, X=nb.mul(v, STUD), Y=seed, Z=0.0); wob = nb.mul(nb.sub(nb.noise(7, 4, .6, vec=line, seed=seed), .5), wide * 1.6); ragged = nb.mul(nb.sub(nb.noise(40, 4, .6, seed=seed + 1), .5), wide)
    down = nb.sub(at[1], v); fade = nb.smooth(nb.add(down, nb.mul(nb.sub(nb.noise(9, 4, .6, seed=seed + 4), .5), long * .35)), long, .01); w = nb.mul(nb.mixf(fade, .4, 1.0), wide)
    return nb.mul(nb.smooth(nb.add(absd(nb, nb.add(u, wob), at[0]), ragged), w, nb.mul(w, .1)), nb.mul(nb.mul(fade, nb.smooth(down, -.01, .012)), amt))


def enamel_base(nb, base, seed, gloss=.4, size=7):
    """Sprayed enamel that has gone patchy: (colour, roughness, height) without any damage."""
    n, fine, peel = nb.noise(size, 6, .6, seed=seed + .4), nb.noise(70, 5, .65, seed=seed + 1.7), nb.noise(210, 2, .5, seed=seed + 13.2)
    col = nb.mixc(n, [c * .76 for c in base], base); col = nb.mixc(nb.smooth(fine, .45, .8, 0, .28), col, [c * .62 for c in base])
    return col, nb.add(gloss, nb.add(nb.mul(fine, .16), nb.mul(nb.sub(peel, .5), .1))), nb.add(nb.mul(fine, .02), nb.mul(peel, .045))


def slotted(nb, d, across, r, n, dark=.9):
    """A slot over a screw head: d = distance from its middle, across = distance from the slot's own line."""
    return nb.mul(nb.mul(near(nb, across, 0, r * .13, r * .05), nb.smooth(d, r * 1.02, r * .96)), dark)


def gather(nb, e, seed, wide=.5, size=2.4):
    """Dirt along an edge, e = distance to it. A thin line nearly everywhere, a broad smear only here and there."""
    big, n = nb.noise(size, 4, .6, seed=seed), nb.noise(size * 5, 8, .72, seed=seed + 3); reach = nb.mixf(nb.smooth(big, .44, .64), .07, wide)
    return nb.mul(nb.smooth(nb.math('DIVIDE', nb.add(e, nb.mul(nb.sub(n, .5), .22)), reach), 1.0, 0.0), nb.mixf(nb.smooth(n, .36, .62), .5, 1.0))


def film(nb, s, m, rgb, rough):
    """Dirt: m = where and how much."""
    return nb.mixc(m, s[0], rgb), nb.mixf(m, s[1], rough), (nb.mul(s[2], nb.sub(1.0, m)) if hasattr(s[2], 'is_output') or s[2] else s[2]), s[3]


# ---------------------------------------------------------------------------- pump knobs 2 and 3
KNOBS = {      # the block of the middle knob and of the left one. Other places, other cause, same works
    2: dict(seed=.37, rusty=(1,), brass=(), tiles=[('fleft', (-.30, .20, -.98, -.52), [(-.05, -.70, .085, .06, -.25)], 1), ('front', (-.10, .30, -.74, -.34), [(.10, -.505, .085, .026, .03)], 1), ('right', (-.36, .06, -.74, -.38), [(-.17, -.50, .06, .032, .1)], 1)],
            slip=((.19, .42, -.40, -.22), [((.352, -.315), (.325, -.298), (.298, -.281), .0055, 1.0), ((.350, -.332), (.334, -.323), (.318, -.314), .0035, .7)]), nick=(9, 9)),
    3: dict(seed=.71, rusty=(), brass=(-1,), tiles=[('front', (-.44, .06, -.80, -.34), [(-.23, -.485, .10, .045, .05), (-.10, -.505, .05, .02, 0)], 1), ('right', (-.25, .27, -.80, -.38), [(.03, -.505, .055, .026, -.08)], 1)],
            slip=((-.42, -.19, -.42, -.24), [((-.352, -.322), (-.322, -.309), (-.290, -.295), .0055, 1.0)]), nick=(-.12, .34))}


def block_paint2(nb, no):
    """As block_paint(), with the damage of worn_masks(): cream enamel over primer, six engraved ticks."""
    k = KNOBS[no]; seed = k['seed']; x, y, z, rad = studs(nb); up = nb.smooth(nb.nrm()[2], .85, .95); q = math.sqrt(.5)
    col, rr, h = enamel_base(nb, CREAM, seed, .22); s = (col, rr, 0.0, h); warp = nb.noise(75, 5, .62, seed=seed + 3.4)
    hands = nb.mul(nb.smooth(nb.noise(10, 6, .65, seed=seed + 8.8), .42, .72), nb.smooth(y, .1, -.35)); s = film(nb, s, nb.mul(hands, .4), (.16, .115, .062), .38)
    drips = nb.mul(nb.smooth(nb.noise(11, 7, .7, stretch=(1, 1, .16), seed=seed + 14.8), .52, .72), nb.sub(1.0, up)); s = film(nb, s, nb.mul(drips, .34), (.2, .15, .09), .55)
    rim = nb.mul(up, nb.smooth(nb.add(rad, nb.mul(nb.sub(nb.noise(22, 6, .7, seed=seed + 3.9), .5), .09)), .425, .37)); s = film(nb, s, nb.mul(rim, .72), (.075, .058, .036), .55)
    flat = {'front': (x, nb.add(y, z)), 'fleft': (nb.mul(nb.sub(x, y), q), nb.add(nb.mul(nb.add(x, y), q), z)), 'right': (y, nb.sub(z, x))}
    got = places(nb, k['tiles'], flat, 300 + no * 20); s = strip(nb, got, s, CREAM, seed)
    ticks = 0.0
    for i in range(6):
        a = i * TAU / 6; along = nb.add(nb.mul(x, math.sin(a)), nb.mul(y, math.cos(a))); across = nb.add(nb.mul(x, math.cos(a)), nb.mul(y, -math.sin(a))); end = .435 if i % 3 == 0 else .47
        ticks = most(nb, ticks, nb.mul(near(nb, across, 0, .0085, .003), nb.mul(nb.smooth(along, .383, .387), nb.smooth(along, end + .002, end - .002))))
    ticks = nb.mul(nb.mul(ticks, up), nb.mul(nb.sub(1.0, got[0]), nb.smooth(nb.noise(60, 5, .65, seed=seed + 5.7), .3, .42))); col, rr, met, h = s
    col = nb.mixc(nb.mul(ticks, .92), col, (.012, .011, .01)); rr = nb.mixf(ticks, rr, .7); h = nb.add(h, nb.mul(ticks, -.5)); s = (col, rr, met, h)
    for sd in k['rusty']:                                # a steel screw that weeps, downhill and over the edge
        halo = bloom(nb, x, y, (sd * SX, SY), .095, seed + 9.4, 60); below = nb.add(y, nb.mul(z, .8)); run = most(nb, drip(nb, x, below, (sd * SX - .008, SY), .03, .5, seed + 5, .8), drip(nb, x, below, (sd * SX + .026, SY), .013, .26, seed + 7, .55))
        rust = nb.mul(most(nb, halo, run), nb.mixf(nb.smooth(warp, .35, .65), .55, 1.0)); s = film(nb, s, rust, nb.mixc(nb.noise(34, 5, .65, seed=seed + 1.9), *STREAK), .86)
    core, burr, deep = [nb.mul(m, up) for m in lay(nb, scratch_masks(*k['slip'], 80 + no), k['slip'][0], x, y)]; col, rr, met, h = s
    col = nb.mixc(nb.mul(core, .8), col, nb.mixc(deep, (.13, .1, .07), (.05, .038, .028))); rr = nb.mixf(core, rr, .8); h = nb.add(h, nb.mul(core, -.4)); s = (col, rr, met, h)
    over = nb.add(nb.add(nb.mul(z, math.cos(math.radians(SLOPE))), nb.mul(y, math.sin(math.radians(SLOPE)))), KNOB.translation.z)
    foot = nb.mul(nb.smooth(nb.add(over, nb.mul(nb.sub(nb.noise(16, 9, .74, seed=seed + 6.6), .5), .2)), .11, -.05), nb.sub(1.0, up)); return film(nb, s, nb.mul(foot, .8), (.06, .05, .036), .88)


def knob_screws(nb, no):
    k = KNOBS[no]; x, y, z, rad = studs(nb); n = nb.noise(60, 5, .65, seed=k['seed'] + 2.1); right = nb.smooth(x, -.01, .01); col, rr, met = [], [], []
    for sd in (-1, 1):
        if sd in k['brass']: col.append(nb.mixc(n, (.30, .21, .085), (.19, .125, .05))); rr.append(.32); met.append(.9)
        elif sd in k['rusty']: col.append(nb.mixc(nb.smooth(n, .38, .56), (.17, .155, .14), (.105, .045, .022))); rr.append(.8); met.append(.4)
        else: col.append(nb.mixc(nb.smooth(n, .5, .68), (.24, .23, .215), (.12, .075, .045))); rr.append(.5); met.append(.6)
    col, rr, met = nb.mixc(right, *col), nb.add(nb.mixf(right, *rr), nb.mul(n, .12)), nb.mixf(right, *met); slot = 0.0
    for sd, a in ((-1, 1.2 + no), (1, .3 - no)):
        dx, dy = nb.sub(x, sd * SX), nb.sub(y, SY); slot = most(nb, slot, slotted(nb, dist(nb, dx, dy), nb.add(nb.mul(dx, -math.sin(a)), nb.mul(dy, math.cos(a))), .055, n))
    slot = nb.mul(slot, nb.smooth(nb.nrm()[2], .25, .45)); return nb.mixc(slot, col, (.02, .013, .009)), nb.mixf(slot, rr, .9), nb.mul(met, nb.sub(1.0, slot)), nb.add(nb.mul(n, .02), nb.mul(slot, -.45))


def knob_black(nb, no):
    """phenolic() with its fixed nick moved, so that no two knobs show the same one."""
    global NICK, LINE_FROM
    NICK, LINE_FROM = KNOBS[no]['nick'], .17
    try: return phenolic(nb, KNOBS[no]['seed'])
    finally: NICK, LINE_FROM = NICK_A, -9


# ---------------------------------------------------------------------------- the SET lever and the green mark
def plate_paint(nb):
    """Cream plate. The heel of the hand has knocked its front edge, oil from the hinge has crept out, a new brass screw front right."""
    x, y, z = pos(nb); up = nb.smooth(nb.nrm()[2], .8, .95); s = enamel_base(nb, CREAM, 2.3, .24); s = (s[0], s[1], 0.0, s[2]); wob = nb.mul(nb.sub(nb.noise(20, 6, .7, seed=4.1), .5), .16)
    hand = nb.mul(nb.smooth(nb.noise(11, 6, .65, seed=6.3), .4, .7), nb.smooth(y, .1, -.3)); s = film(nb, s, nb.mul(hand, .42), (.16, .115, .062), .4)
    oil = nb.smooth(nb.add(dist(nb, nb.mul(x, .8), nb.mul(y, .62)), wob), .2, .07); s = film(nb, s, nb.mul(oil, .72), (.055, .042, .026), .3)
    foot = nb.mul(nb.smooth(nb.add(z, nb.mul(wob, .3)), .05, -.01), nb.sub(1.0, up)); s = film(nb, s, nb.mul(foot, .75), (.06, .05, .036), .88)
    dust = nb.mul(up, nb.smooth(nb.add(y, wob), .2, .42)); s = film(nb, s, nb.mul(dust, .5), (.17, .145, .108), .9)
    word = text_raster(256, 128, [('SET', 128, 66, 118, FONTB, 0, 0, 'CENTER')]); got = [0.0] * 6
    flat = {'front': (x, nb.add(y, z)), 'right': (y, nb.sub(z, x)), 'left': (y, nb.add(z, x))}
    got = places(nb, [('front', (-.26, .22, -.60, -.20), [(-.055, -.362, .085, .030, .04)], 1), ('right', (-.02, .36, -.42, -.06), [(.17, -.192, .05, .024, .08)], 1), ('left', (-.38, -.02, -.42, -.04), [(-.20, -.194, .038, .02, 0)], 1)], flat, 400)
    s = strip(nb, got, s, CREAM, 2.3); col, rr, met, h = s
    m = lay(nb, np.dstack([np.flipud(word)] * 3), (.068, .232, -.252, -.170), x, y)[0]; m = nb.mul(nb.mul(m, up), nb.mul(nb.sub(1.0, got[0]), nb.smooth(nb.noise(75, 5, .65, seed=7.7), .3, .44)))        # engraved, black filling
    col = nb.mixc(nb.mul(m, .92), col, (.013, .012, .011)); rr = nb.mixf(m, rr, .7); h = nb.add(h, nb.mul(m, -.15))
    slip = ((.03, .19, -.40, -.27), [((.151, -.342), (.122, -.333), (.092, -.324), .0055, 1.0)]); core, burr, deep = [nb.mul(q, up) for q in lay(nb, scratch_masks(*slip, 61), slip[0], x, y)]
    col = nb.mixc(nb.mul(core, .8), col, nb.mixc(deep, (.13, .1, .07), (.05, .038, .028))); h = nb.add(h, nb.mul(core, -.4)); s = (col, rr, met, h)
    for i, (sx, sy) in enumerate(((-.19, .35), (-.19, -.35), (.19, .35))): s = film(nb, s, nb.mul(bloom(nb, x, y, (sx, sy), (.085, .07, .06)[i], 3.1 + i, 60), (.9, .6, .45)[i]), nb.mixc(nb.noise(34, 5, .65, seed=1.9), *STREAK), .86)
    return s


def slot_paint(nb):
    """The slot the lever runs in: worn steel rim, black inside, fluff at both ends."""
    x, y, z = pos(nb); n = nb.noise(50, 5, .65, seed=2.2); inside = nb.mul(nb.mul(nb.smooth(absd(nb, x), .0555, .0538), nb.smooth(absd(nb, y), .2705, .2688)), nb.smooth(z, .067, .055))
    col = nb.mixc(n, (.17, .16, .145), (.09, .075, .06)); fluff = nb.mul(nb.smooth(nb.add(absd(nb, y), nb.mul(nb.sub(n, .5), .16)), .17, .27), .5)
    deep = nb.mixc(fluff, (.0055, .005, .0048), (.075, .062, .047)); return nb.mixc(inside, col, deep), nb.mixf(inside, nb.add(.38, nb.mul(n, .2)), .92), nb.mul(nb.sub(1.0, inside), .55), nb.add(nb.mul(inside, -.8), nb.mul(n, .03))


def steel_paint(nb):
    """Fork and arm: turned and filed steel, brown with age, oil and dust round the pin, rust freckles low down."""
    x, y, z = pos(nb); arm = nb.smooth(z, .285, .3); n, fine = nb.noise(16, 7, .68, seed=1.4), nb.noise(80, 5, .65, seed=3.3)
    ring = nb.noise(420, 2, .5, vec=nb.n('ShaderNodeCombineXYZ', 0, X=nb.mul(z, STUD), Y=0.0, Z=0.0), seed=2.6)
    col = nb.mixc(nb.smooth(n, .36, .66), (.31, .3, .28), (.165, .135, .1)); col = nb.mixc(nb.mul(nb.smooth(ring, .5, .7), nb.mul(arm, .3)), col, (.12, .1, .08)); rr = nb.add(.3, nb.add(nb.mul(n, .24), nb.mul(fine, .1))); met = .75
    held = nb.mul(nb.smooth(z, .5, .66), nb.smooth(nb.noise(12, 5, .6, seed=8.2), .35, .6)); col = nb.mixc(nb.mul(held, .5), col, (.36, .345, .32)); rr = nb.mixf(held, rr, .26)                 # fingers under the ball
    bright = nb.mul(nb.edge(.004, .02, .2), nb.smooth(fine, .35, .6)); col = nb.mixc(nb.mul(bright, .7), col, (.42, .405, .38)); rr = nb.mixf(bright, rr, .3)
    s = (col, rr, met, nb.add(nb.mul(fine, .03), nb.mul(nb.mul(ring, arm), .03)))
    rv = dist(nb, absd(nb, nb.math('ABSOLUTE', x), .182), absd(nb, nb.math('ABSOLUTE', y), .066)); foot = nb.mul(nb.smooth(nb.nrm()[2], .8, .95), nb.smooth(z, .1, .09)); lip = nb.mul(foot, near(nb, rv, .0235, .0025, .003)); s = film(nb, s, nb.mul(lip, .85), (.03, .02, .014), .9); s = (*s[:3], nb.add(s[3], nb.mul(foot, nb.mul(nb.smooth(rv, .022, .006), .6))))      # two rivets in each foot
    rust = nb.mul(nb.smooth(nb.noise(46, 7, .7, seed=5.5), .53, .66), nb.smooth(nb.add(z, nb.mul(nb.sub(n, .5), .5)), .56, .2)); collar = nb.mul(nb.smooth(z, .655, .69), nb.smooth(z, .715, .7)); s = film(nb, s, most(nb, nb.mul(rust, .85), nb.mul(collar, nb.smooth(fine, .35, .6))), nb.mixc(fine, *SCALE), .88)
    q = dist(nb, y, nb.sub(z, .19)); oil = nb.mul(nb.smooth(nb.add(q, nb.mul(nb.sub(n, .5), .1)), .14, .08), .8); s = film(nb, s, oil, (.032, .025, .016), .32)
    low = nb.smooth(nb.add(z, nb.mul(nb.sub(n, .5), .08)), .11, .05); return film(nb, s, nb.mul(low, .8), (.045, .034, .023), .7)


HEADS = [(-.19, -.35, .5), (.19, -.35, -.8), (-.19, .35, 1.9), (.19, .35, 1.1)]


def lever_screws(nb):
    """Four slotted screws in the plate, one of them brass, and the two riveted ends of the pin."""
    x, y, z = pos(nb); n = nb.noise(60, 5, .65, seed=2.1); nx = nb.math('ABSOLUTE', nb.nrm()[0]); pin = nb.smooth(absd(nb, y), .2, .18); brass = nb.mul(nb.smooth(x, 0, .01), nb.smooth(y, -.2, -.21))
    col = nb.mixc(nb.smooth(n, .42, .62), (.21, .2, .185), (.105, .052, .028)); col = nb.mixc(brass, col, nb.mixc(n, (.31, .215, .085), (.19, .125, .05))); rr = nb.mixf(brass, nb.add(.5, nb.mul(n, .3)), .32); met = nb.mixf(brass, .5, .9); slot = 0.0
    for sx, sy, a in HEADS: dx, dy = nb.sub(x, sx), nb.sub(y, sy); slot = most(nb, slot, slotted(nb, dist(nb, dx, dy), nb.add(nb.mul(dx, -math.sin(a)), nb.mul(dy, math.cos(a))), .035, n))
    slot = nb.mul(slot, nb.smooth(nb.nrm()[2], .6, .8)); q = dist(nb, y, nb.sub(z, .19)); end = nb.mul(nb.mul(pin, nb.smooth(nx, .7, .9)), near(nb, q, .024, .003, .003))      # the ring a riveting hammer leaves
    col = nb.mixc(pin, col, nb.mixc(nb.smooth(n, .4, .62), (.33, .315, .29), (.13, .1, .07))); dark = most(nb, slot, nb.mul(end, .8)); col = nb.mixc(dark, col, (.018, .012, .009)); rr = nb.mixf(dark, rr, .9); met = nb.mul(met, nb.sub(1.0, dark))
    return col, rr, met, nb.add(nb.mul(n, .03), nb.mul(dark, -.35))


def ball_paint(nb):
    """Red moulded ball. The palm has polished the crown and left its grease, dust sits round the neck, two knocks from being swung into the stop."""
    x, y, z = pos(nb); n, fine = nb.noise(9, 5, .6, seed=1.1), nb.noise(65, 5, .65, seed=2.7); up = nb.smooth(nb.add(z, nb.mul(nb.sub(n, .5), .14)), .87, .97)
    col = nb.mixc(n, [c * .72 for c in OXIDE], [c * 1.12 for c in OXIDE]); col = nb.mixc(nb.smooth(fine, .5, .78, 0, .35), col, [c * .5 for c in OXIDE]); rr = nb.add(.42, nb.mul(fine, .14)); h = nb.mul(fine, .015)
    col = nb.mixc(nb.mul(up, .45), col, (.1, .014, .01)); rr = nb.mixf(up, rr, nb.add(.14, nb.mul(fine, .1)))
    seam = nb.mul(near(nb, z, .868, .0022, .002), nb.smooth(nb.noise(14, 4, .6, seed=6.1), .35, .55)); col = nb.mixc(nb.mul(seam, .55), col, (.06, .016, .012)); h = nb.add(h, nb.mul(seam, .06))      # where the two halves of the mould met
    s = (col, rr, 0.0, h)
    grease = nb.mul(nb.smooth(nb.noise(13, 6, .66, seed=9.4), .48, .7), nb.mul(nb.smooth(z, .78, .86), nb.smooth(y, .1, -.08))); s = film(nb, s, nb.mul(grease, .5), (.05, .022, .014), .28)
    neck = nb.smooth(nb.add(z, nb.mul(nb.sub(nb.noise(60, 6, .7, seed=3.9), .5), .035)), .766, .75); s = film(nb, s, nb.mul(neck, .75), (.045, .022, .016), .8); col, rr, met, h = s
    for i, (at, r, squash) in enumerate((((.072, -.118, .905), .017, (1, 1, 2.1)), ((-.128, -.062, .84), .011, (1.7, 1, 1)))):          # two knocks: broken moulding, no ring round them
        q = nb.add(dist(nb, *[nb.mul(nb.sub(p, c), e) for p, c, e in zip((x, y, z), at, squash)]), nb.mul(nb.sub(nb.noise(75, 3, .5, seed=5.5 + i), .5), r * 2.2)); m = nb.smooth(q, r, r * .86)
        col = nb.mixc(m, col, nb.mixc(fine, (.105, .03, .022), (.17, .052, .038))); rr = nb.mixf(m, rr, .85); h = nb.add(h, nb.mul(nb.smooth(q, r, r * .3), -.45))
    return col, rr, met, h


def mark_paint(nb):
    """The green pointer on the gauge rim: a thin painted steel finger."""
    x, y, z = pos(nb); col, rr, h = enamel_base(nb, MARK, 5.1, .42, 14); fine = nb.noise(95, 5, .65, seed=2.4); rub = nb.mul(nb.edge(.003, .02, .2), nb.smooth(fine, .5, .62)); tip = nb.mul(nb.smooth(nb.add(z, nb.mul(nb.sub(fine, .5), .04)), -.062, -.078), nb.smooth(fine, .42, .55)); bare = most(nb, nb.mul(rub, .8), tip)
    col = nb.mixc(bare, col, nb.mixc(fine, (.2, .19, .175), (.12, .07, .04))); return film(nb, (col, nb.mixf(bare, rr, .55), nb.mul(bare, .4), nb.add(h, nb.mul(bare, -.12))), nb.mul(nb.smooth(nb.noise(24, 6, .68, seed=8.1), .42, .72), .5), (.075, .085, .052), .8)


# ---------------------------------------------------------------------------- the radio knob
def radio_black(nb):
    """Black moulded tuning knob. Fingers have polished the eight ridges, the notches between them are packed with dirt, dust lies on what faces up."""
    x, y, z = pos(nb); f = nb.mul(y, -1.0); rad = dist(nb, x, z); a = nb.math('ARCTAN2', z, x); nx, ny, nz = nb.nrm(); face = nb.smooth(nb.mul(ny, -1.0), .75, .93)
    n, fine, big = nb.noise(45, 5, .6, seed=4.7), nb.noise(80, 5, .65, seed=6.6), nb.noise(9, 4, .6, seed=1.3); ridge = nb.math('COSINE', nb.mul(a, 8.0)); grip = nb.mul(nb.smooth(f, .1, .13), nb.sub(1.0, face))
    col = nb.mixc(n, (.0115, .011, .0105), (.024, .022, .02)); rr = nb.add(.4, nb.mul(n, .16)); h = nb.mul(n, .012)
    hold = nb.mul(nb.mul(grip, nb.smooth(nb.add(ridge, nb.mul(nb.sub(big, .5), 1.3)), -.1, .7)), nb.smooth(f, .11, .2)); col = nb.mixc(nb.mul(hold, .6), col, (.038, .034, .029)); rr = nb.mixf(hold, rr, .17)
    s = (col, rr, 0.0, h); pack = nb.mul(nb.mul(grip, nb.smooth(nb.add(ridge, nb.mul(nb.sub(fine, .5), .9)), -.25, -.85)), nb.smooth(f, .33, .16)); s = film(nb, s, nb.mul(nb.mul(pack, nb.smooth(nb.noise(110, 5, .7, seed=3.7), .42, .58)), .55), (.07, .058, .042), .92)
    rub = nb.mul(nb.mul(nb.edge(.009, .008, .16), nb.smooth(f, .24, .31)), nb.smooth(nb.noise(13, 5, .6, seed=8.1), .3, .55)); s = film(nb, s, nb.mul(rub, .75), (.082, .072, .062), .46); col, rr, met, h = s
    ring = nb.mul(face, near(nb, rad, .118, .003, .003)); col = nb.mixc(nb.mul(ring, .7), col, (.06, .05, .038)); h = nb.add(h, nb.mul(ring, -.2)); rr = nb.mixf(ring, rr, .85); s = (col, rr, met, h)       # the seat of the screw, turned in, full of dirt
    dust = nb.mul(nb.smooth(nb.add(nz, nb.mul(nb.sub(nb.noise(12, 6, .66, seed=7.7), .5), .9)), .35, .95), nb.sub(1.0, nb.mul(hold, .8))); foot = nb.mul(nb.smooth(nb.add(f, nb.mul(nb.sub(fine, .5), .05)), .13, .085), nb.smooth(rad, .385, .33)); s = film(nb, s, most(nb, nb.mul(dust, .4), nb.mul(foot, .5)), (.095, .081, .061), .92)
    thumb = nb.mul(face, nb.mul(nb.smooth(nb.add(dist(nb, nb.sub(x, -.13), nb.sub(z, -.14)), nb.mul(nb.sub(big, .5), .12)), .12, .03), .8)); col, rr, met, h = s; rr = nb.mixf(thumb, rr, .2); col = nb.mixc(nb.mul(thumb, .4), col, (.04, .035, .029))
    for i, (at, r) in enumerate((((.225, -.327, -.213), .02),)):                      # one on a ridge: the set was once put down on its face
        q = nb.add(dist(nb, *[nb.sub(p, c) for p, c in zip((x, y, z), at)]), nb.mul(nb.sub(nb.noise(100, 4, .6, seed=5.5 + i), .5), r)); m = nb.smooth(q, r, r * .75); col = nb.mixc(m, col, (.022, .02, .018)); rr = nb.mixf(m, rr, .88); h = nb.add(h, nb.mul(m, -.4))
    way = nb.mul(near(nb, x, 0, .0155, .002), nb.mul(nb.smooth(z, .184, .187), nb.smooth(z, .306, .303))); way = nb.mul(way, face); wide = nb.mul(near(nb, x, 0, .021, .006), nb.mul(nb.smooth(z, .174, .184), nb.smooth(z, .315, .306)))      # a cut groove with old white in it
    white, full = radio_white(nb); col = nb.mixc(nb.mul(nb.mul(wide, face), .7), col, (.008, .007, .006)); lie = nb.mul(way, full); col = nb.mixc(lie, col, white); rr = nb.mixf(lie, rr, .66); h = nb.add(h, nb.add(nb.mul(way, -.5), nb.mul(lie, .25)))
    return col, rr, met, h


def radio_white(nb):
    """What is left of the white in the groove: (colour, how much). It has come out at the outer end, where thumbs push."""
    x, y, z = pos(nb); n = nb.noise(48, 6, .68, seed=3.3); old = nb.mixc(nb.smooth(nb.noise(24, 5, .65, seed=6.2), .4, .75), (.6, .56, .44), (.3, .25, .165)); gone = nb.smooth(nb.add(nb.add(n, nb.mul(nb.smooth(z, .255, .31), .2)), nb.mul(nb.smooth(absd(nb, x), .008, .0155), .1)), .6, .68)
    return old, nb.sub(1.0, nb.mul(gone, .9))


def radio_screw(nb):
    x, y, z = pos(nb); n = nb.noise(60, 5, .65, seed=2.1); d = dist(nb, x, z); a = .7; slot = nb.mul(slotted(nb, d, nb.add(nb.mul(x, -math.sin(a)), nb.mul(z, math.cos(a))), .06, n), nb.smooth(nb.mul(nb.nrm()[1], -1.0), .5, .8))
    edge = nb.mul(nb.smooth(nb.add(d, nb.mul(nb.sub(n, .5), .03)), .045, .062), .8); col = nb.mixc(nb.smooth(n, .45, .7), (.33, .32, .3), (.17, .135, .1)); s = film(nb, (col, nb.add(.3, nb.mul(n, .25)), .75, nb.mul(n, .03)), edge, (.12, .055, .025), .85); col, rr, met, h = s
    return nb.mixc(slot, col, (.018, .013, .01)), nb.mixf(slot, rr, .9), nb.mul(met, nb.sub(1.0, slot)), nb.add(h, nb.mul(slot, -.45))


# ---------------------------------------------------------------------------- the wire box
def cabinet_green(nb):
    """Works green outside, chipped along the edges people pass, rusting from the bottom edge up. Inside it is darker, with dust on the floor of the box."""
    x, y, z = pos(nb); nz = nb.nrm()[2]; c = nb.sub(z, ZC); inn = nb.mul(nb.mul(nb.smooth(absd(nb, x), W / 2 - .05, W / 2 - .06), nb.smooth(absd(nb, c), H / 2 - .05, H / 2 - .06)), nb.smooth(y, -D + .042, -D + .05)); out = nb.sub(1.0, inn)
    col, rr, h = enamel_base(nb, GREEN, 3.7, .42, 2.6); sun = nb.noise(1.1, 5, .6, seed=9.2); col = nb.mixc(nb.mul(nb.smooth(sun, .4, .7), nb.mul(out, .4)), col, [min(1, q * 1.32) for q in GREEN]); s = (col, rr, 0.0, h)
    wet = nb.smooth(nb.noise(4.5, 7, .7, stretch=(1, 1, .1), seed=4.8), .5, .74); s = film(nb, s, nb.mul(wet, .3), (.05, .055, .042), .6)
    s = film(nb, s, nb.mul(inn, .38), (.034, .042, .034), .55); wob = nb.mul(nb.sub(nb.noise(5, 7, .68, seed=7.1), .5), .5)
    corner = nb.mul(inn, most(nb, gather(nb, nb.sub(PLATE, y), 5.1, .7), gather(nb, nb.add(c, H / 2 - .05), 6.3, .6))); s = film(nb, s, nb.mul(corner, .7), (.05, .044, .032), .9)
    dust = nb.mul(nb.smooth(nz, .5, .9), nb.smooth(nb.noise(6, 7, .68, seed=2.8), .25, .5)); s = film(nb, s, nb.mul(dust, nb.mixf(inn, .75, .42)), nb.mixc(inn, (.17, .15, .115), (.105, .105, .08)), .94)
    grime = nb.mul(nb.mul(near(nb, y, -D, .02, .03), nb.smooth(nb.noise(3.2, 6, .66, seed=6.4), .46, .66)), nb.smooth(x, -2.6, -2.9)); s = film(nb, s, nb.mul(grime, .5), (.05, .045, .03), .4)
    flat = {'low': (x, nb.sub(nb.sub(z, ZC - H / 2), nb.add(y, D))), 'right': (nb.add(nb.sub(x, W / 2), nb.add(y, D)), z), 'left': (nb.sub(nb.add(x, W / 2), nb.add(y, D)), z), 'top': (x, nb.add(nb.sub(z, ZC + H / 2), nb.add(y, D)))}
    tiles = [('low', (-2.95, -.75, -.75, .5), [(-2.35, .02, .42, .10, .05), (-1.62, -.03, .34, .07, -.06)], 2.6), ('low', (.95, 2.98, -.75, .5), [(2.35, .03, .5, .12, -.08), (1.55, -.04, .2, .05, 0)], 2.6),
             ('right', (-.55, .55, 3.3, 5.3), [(0, 4.75, .08, .34, .06)], 2.4), ('right', (-.5, .5, 5.9, 7.3), [(.03, 6.9, .06, .16, -.1)], 2.0), ('left', (-.5, .5, 2.4, 3.7), [(.03, 3.25, .07, .2, .1)], 2.2)]
    s = strip(nb, places(nb, tiles, flat, 500), s, GREEN, 3.7, .6, out)
    rot = nb.mul(nb.mul(out, nb.smooth(nb.add(nb.add(c, H / 2), nb.mul(nb.sub(nb.noise(8, 8, .72, seed=11.4), .5), .5)), .1, -.06)), nb.smooth(absd(nb, c), 2.95, 2.9)); s = film(nb, s, nb.mul(rot, .8), nb.mixc(nb.noise(24, 5, .65, seed=1.9), (.07, .034, .02), (.19, .085, .04)), .92)       # water stands on the lower edge
    for i, (sx, sz) in enumerate(((-1, 1), (1, 1), (-1, -1), (1, -1))):          # the four fixing bolts
        at = (sx * 2.5, ZC + sz * (H / 2 + .24)); halo = bloom(nb, x, z, at, .19, 6.5 + i, 22); run = drip(nb, x, z, (at[0] + .02 * sx, at[1]), .05, (.5, .32, .4, .22)[i], 31 + i, .75); s = film(nb, s, nb.mul(nb.mul(most(nb, halo, run), nb.smooth(absd(nb, c), 2.78, 2.8)), .85), nb.mixc(nb.noise(24, 5, .65, seed=1.9), *STREAK), .88)
    return s


GHOST = (.15, .95, 1.5, .8)      # x, height from the middle, width, height: something was screwed here once and taken away
ARC = (1.86, -.55)               # the socket of the right block in the third row: it has sparked before


def back_plate(nb):
    """Cream plate at the back. Dust in the corners, the clean print of a part that was taken out with its four holes, soot where a terminal once arced."""
    x, y, z = pos(nb); c = nb.sub(z, ZC); s = enamel_base(nb, CREAM, 6.9, .44, 2.8); s = (s[0], s[1], 0.0, s[2]); wob = nb.mul(nb.sub(nb.noise(4.2, 8, .7, seed=3.6), .5), .9); fine = nb.noise(26, 6, .66, seed=5.2)
    gx, gz, gw, gh = GHOST; inside = nb.math('MAXIMUM', nb.sub(absd(nb, x, gx), gw / 2), nb.sub(absd(nb, c, gz), gh / 2)); inside = nb.add(inside, nb.mul(nb.sub(fine, .5), .035)); clean = nb.smooth(inside, .012, -.012)
    age = nb.mul(nb.smooth(nb.noise(2.2, 7, .66, seed=8.3), .25, .7), nb.sub(1.0, nb.mul(clean, .9))); s = film(nb, s, nb.mul(age, .5), (.27, .205, .12), .6)       # yellowed, except where the part sat
    edge = nb.math('MINIMUM', nb.sub(2.85, absd(nb, x)), nb.sub(2.65, absd(nb, c))); dirt = gather(nb, edge, 3.6, .8); s = film(nb, s, nb.mul(dirt, .7), (.085, .066, .042), .88)
    line = nb.mul(near(nb, inside, .012, .006, .022), nb.smooth(nb.noise(6, 6, .7, seed=2.7), .44, .62)); s = film(nb, s, nb.mul(line, .6), (.075, .058, .038), .9); fell = nb.mul(nb.smooth(nb.add(c, nb.mul(wob, .8)), -2.0, -2.7), .7); s = film(nb, s, fell, (.13, .112, .083), .94)
    for i, (sx, sz, long) in enumerate(((-1, 1, .0), (1, 1, .0), (-1, -1, .75), (1, -1, .3))):
        at = (gx + sx * (gw / 2 - .12), gz + sz * (gh / 2 - .12)); m = bloom(nb, x, c, at, .12, 4.4 + i, 30)
        if long: m = most(nb, m, drip(nb, x, c, at, .04, long, 41 + i, .8))
        s = film(nb, s, nb.mul(m, .8), nb.mixc(fine, *STREAK), .88); hole = nb.smooth(dist(nb, nb.sub(x, at[0]), nb.sub(c, at[1])), .036, .03); s = film(nb, s, hole, (.004, .0035, .003), .95); s = (*s[:3], nb.add(s[3], nb.mul(hole, -.9)))
    for i, (dx, long, amt) in enumerate(((-1.45, 1.3, .7), (-1.22, .55, .5), (.98, .7, .55))): s = film(nb, s, drip(nb, x, c, (dx, 2.2), .055, long, 51 + i, amt), nb.mixc(fine, *STREAK), .85)
    dx, dz = nb.sub(x, ARC[0]), nb.sub(c, ARC[1]); lift = nb.mixf(nb.smooth(dz, -.05, .1), 1.7, .62); soot = nb.smooth(nb.add(dist(nb, dx, nb.mul(dz, lift)), nb.mul(nb.sub(nb.noise(9, 7, .7, seed=9.9), .5), .42)), .62, .06); s = film(nb, s, nb.mul(soot, .88), (.012, .01, .009), .95)       # it went up, like smoke
    flat = {'face': (x, c)}; tiles = [('face', (-1.7, -.2, -2.75, -2.1), [(-.95, -2.6, .3, .07, .02)], 2.2), ('face', (2.15, 2.85, -2.7, -1.95), [(2.6, -2.38, .1, .12, .3)], 1.8), ('face', (-2.85, -2.2, 1.9, 2.65), [(-2.68, 2.33, .08, .09, .2)], 1.6)]
    s = strip(nb, places(nb, tiles, flat, 540), s, CREAM, 6.9, .5); slip = ((2.2, 2.75, -2.5, -2.2), [((2.655, -2.47), (2.56, -2.42), (2.46, -2.37), .0095, 1.0), ((2.64, -2.44), (2.59, -2.41), (2.54, -2.385), .006, .7)]); core, burr, deep = lay(nb, scratch_masks(*slip, 71), slip[0], x, c); col, rr, met, h = s
    col = nb.mixc(nb.mul(core, .8), col, nb.mixc(deep, (.13, .1, .07), (.05, .038, .028))); return col, rr, met, nb.add(h, nb.mul(core, -.4))


def strip_black(nb):
    """The terminal strip: brown-black moulding, dust on every ledge, a paper strip with the numbers of the ways between the two rows of screws."""
    x, y, z = pos(nb); n, fine = nb.noise(18, 5, .6, seed=4.7), nb.noise(70, 5, .65, seed=1.6); s = (nb.mixc(n, (.026, .019, .014), (.05, .037, .027)), nb.add(.36, nb.mul(fine, .18)), 0.0, nb.mul(fine, .03)); ledge = nb.smooth(nb.nrm()[2], .4, .9); back = nb.smooth(nb.add(y, nb.mul(nb.sub(n, .5), .1)), -.37, -.33)
    s = film(nb, film(nb, s, nb.mul(back, .35), (.085, .072, .052), .9), nb.mul(ledge, .75), (.16, .14, .106), .94); front = nb.smooth(nb.mul(nb.nrm()[1], -1.0), .8, .95)
    dz = nb.sub(z, 7.36); q = nb.mul(nb.add(x, 14 * .24 / 2), 1 / .24); cell = nb.math('FLOOR', q); dx = nb.mul(nb.sub(nb.sub(q, cell), .5), .24); tape = nb.mul(nb.mul(front, near(nb, dz, 0, .026, .003)), nb.smooth(absd(nb, dx), .105, .1)); old = nb.noise(9, 6, .66, seed=8.8)
    s = film(nb, s, nb.mul(tape, .92), nb.mixc(nb.smooth(old, .4, .7), (.42, .36, .25), (.24, .185, .11)), .9); any_ = nb.n('ShaderNodeTexWhiteNoise', 'Value', Vector=nb.n('ShaderNodeCombineXYZ', 0, X=cell, Y=2.0, Z=5.0))
    ink = nb.mul(tape, nb.mul(nb.mul(near(nb, dz, 0, .015, .003), nb.smooth(nb.math('ABSOLUTE', dx), nb.add(.015, nb.mul(any_, .012)), nb.add(.012, nb.mul(any_, .012)))), nb.smooth(nb.noise(130, 3, .6, seed=5.5), .4, .52))); return film(nb, s, nb.mul(ink, .85), (.03, .027, .024), .85)


def strip_screws(nb):
    """28 brass heads, each with its slot at another angle. Green where damp got to them."""
    x, y, z = pos(nb); pitch, zs = .24, 7.36; q = nb.mul(nb.add(x, 14 * pitch / 2), 1 / pitch); cell = nb.math('FLOOR', q); dx = nb.mul(nb.sub(nb.sub(q, cell), .5), pitch); row = nb.math('SIGN', nb.sub(z, zs)); dz = nb.sub(nb.sub(z, zs), nb.mul(row, .075))
    any_ = nb.n('ShaderNodeTexWhiteNoise', 'Value', Vector=nb.n('ShaderNodeCombineXYZ', 0, X=cell, Y=row, Z=3.0)); a = nb.mul(any_, math.pi); n = nb.noise(60, 5, .65, seed=2.1); d = dist(nb, dx, dz); across = nb.sub(nb.mul(dz, nb.math('COSINE', a)), nb.mul(dx, nb.math('SINE', a)))
    slot = nb.mul(slotted(nb, d, across, .045, n), nb.smooth(nb.mul(nb.nrm()[1], -1.0), .5, .8)); col = nb.mixc(nb.smooth(nb.add(n, nb.mul(nb.sub(any_, .5), .5)), .4, .65), (.33, .235, .095), (.15, .098, .045)); green = nb.mul(nb.smooth(any_, .72, .8), nb.smooth(n, .42, .56)); s = film(nb, (col, nb.add(.3, nb.mul(n, .25)), .85, nb.mul(n, .03)), nb.mul(green, .75), (.09, .2, .15), .9); col, rr, met, h = s
    return nb.mixc(slot, col, (.016, .012, .008)), nb.mixf(slot, rr, .9), nb.mul(met, nb.sub(1.0, slot)), nb.add(h, nb.mul(slot, -.4))


LOOM = [(.35, .33, .28), (.22, .21, .19), (.3, .22, .135), (.12, .115, .11), (.4, .37, .3)]      # old cotton and rubber: no strong colour, or they would argue with the four puzzle wires


def loom_paint(nb):
    """The laced bundle: single wires side by side, twisting slowly, greyed by dust."""
    x, y, z = pos(nb); yb, xb, zt = PLATE - .14, 2.7, 7.6; flat_ = nb.mul(nb.smooth(z, zt - .13, zt - .1), nb.smooth(absd(nb, x), xb - .08, xb - .11)); across = nb.mixf(flat_, nb.sub(nb.math('ABSOLUTE', x), xb), nb.sub(z, zt)); along = nb.mixf(flat_, z, x); dy = nb.sub(y, yb); r = dist(nb, across, dy); a = nb.math('ARCTAN2', dy, across)
    q = nb.add(nb.mul(nb.add(a, math.pi), 9 / TAU), nb.add(nb.mul(along, .55), nb.mul(nb.sub(nb.noise(3, 3, .5, seed=5.1), .5), 1.2))); cell = nb.math('FLOOR', q); f = nb.sub(nb.sub(q, cell), .5); any_ = nb.n('ShaderNodeTexWhiteNoise', 'Value', Vector=nb.n('ShaderNodeCombineXYZ', 0, X=nb.math('FLOORED_MODULO', cell, 9.0), Y=nb.math('SIGN', x), Z=1.0))
    col = LOOM[0]
    for i, c in enumerate(LOOM[1:]): col = nb.mixc(nb.math('GREATER_THAN', any_, (i + 1) / 5), col, c)
    one = nb.smooth(nb.math('ABSOLUTE', x), xb - .085, xb - .105); one = nb.mul(one, nb.sub(1.0, flat_)); single = nb.mixc(nb.math('GREATER_THAN', nb.noise(3.1, 1, .5, seed=7.7), .5), LOOM[0], LOOM[2]); gap = nb.mul(nb.smooth(nb.math('ABSOLUTE', f), .34, .5), nb.sub(1.0, one)); col = nb.mixc(one, col, single); fine = nb.noise(90, 5, .65, seed=3.8); col = nb.mixc(nb.smooth(fine, .4, .75, 0, .35), col, (.1, .088, .07))
    s = (nb.mixc(nb.mul(gap, .85), col, (.022, .018, .014)), nb.add(.62, nb.mul(fine, .2)), 0.0, nb.add(nb.mul(gap, -.9), nb.mul(fine, .04))); dust = most(nb, nb.mul(nb.smooth(nb.nrm()[2], .3, .8), .6), nb.mul(nb.smooth(nb.noise(8, 6, .66, seed=2.4), .5, .75), .4)); return film(nb, s, dust, (.16, .138, .102), .95)


def tie_paint(nb):
    """Waxed lacing cord, wound close."""
    x, y, z = pos(nb); flat_ = nb.smooth(z, 7.5, 7.52); along = nb.mixf(flat_, z, x); wind = nb.math('PINGPONG', nb.add(along, nb.mul(nb.sub(nb.noise(30, 3, .5, seed=1.2), .5), .01)), .0095); m = nb.mul(wind, 1 / .0095); n = nb.noise(60, 5, .65, seed=4.4)
    return nb.mixc(m, (.018, .014, .01), nb.mixc(n, (.075, .056, .036), (.12, .092, .06))), nb.add(.55, nb.mul(n, .25)), 0.0, nb.mul(m, .5)


def pipe_paint(nb):
    """Galvanised conduit: dull zinc with its flowers, rust at the threads and under the straps, dust on the ledges."""
    x, y, z = pos(nb); spangle = nb.n('ShaderNodeTexVoronoi', 'Color', _feature='F1', Vector=nb.co(), Scale=55, Randomness=1.0); sp = nb.n('ShaderNodeSeparateColor', 0, Color=spangle); n, fine = nb.noise(6, 7, .68, seed=2.2), nb.noise(60, 5, .65, seed=5.9)
    col = nb.mixc(sp, (.21, .215, .21), (.275, .28, .272)); col = nb.mixc(nb.smooth(n, .42, .7), col, (.155, .15, .135)); s = (col, nb.add(.42, nb.add(nb.mul(sp, .08), nb.mul(n, .2))), .45, nb.mul(fine, .03)); wob = nb.mul(nb.sub(nb.noise(12, 7, .7, stretch=(1, 1, .5), seed=7.3), .5), .5)
    under = nb.mul(nb.smooth(nb.add(z, wob), 9.6, 10.33), nb.smooth(z, 10.5, 10.45)); joint = nb.mul(nb.smooth(nb.add(z, nb.mul(wob, .6)), 8.32, 8.0), nb.smooth(z, 7.7, 7.75)); low = nb.smooth(nb.add(z, nb.mul(wob, .4)), 2.35, 2.1); hook = nb.mul(nb.smooth(x, 3.05, 3.1), .7); rust = nb.mul(most(nb, under, joint, low, hook), nb.smooth(nb.noise(20, 7, .7, seed=8.8), .42, .62)); s = film(nb, s, nb.mul(rust, .85), nb.mixc(fine, *STREAK), .9)
    return film(nb, s, nb.mul(nb.smooth(nb.nrm()[2], .4, .9), .75), (.16, .14, .106), .95)


def cable_paint(nb):
    """Black rubber, gone grey, rubbed where the clip holds it, wall dust on its upper side."""
    x, y, z = pos(nb); n, fine = nb.noise(7, 7, .68, seed=1.7), nb.noise(75, 5, .65, seed=3.1); s = (nb.mixc(n, (.014, .0135, .013), (.036, .034, .031)), nb.add(.62, nb.mul(fine, .2)), 0.0, nb.mul(fine, .06)); clip = nb.mul(near(nb, z, 2.35, .07, .08), nb.smooth(x, 3.1, 3.2)); s = film(nb, s, nb.mul(clip, .6), (.09, .085, .075), .5)
    return film(nb, s, nb.mul(nb.smooth(nb.add(nb.nrm()[2], nb.mul(nb.sub(n, .5), .8)), .3, .9), .7), (.15, .13, .098), .95)


def hex_paint(nb):
    """Steel bolt heads, brown in the corners."""
    n, fine = nb.noise(16, 6, .68, seed=1.8), nb.noise(70, 5, .65, seed=4.2); rub = nb.mul(nb.edge(.004, .02, .2), nb.smooth(fine, .4, .6)); col = nb.mixc(nb.smooth(n, .36, .6), (.19, .18, .165), (.11, .05, .026)); return nb.mixc(nb.mul(rub, .7), col, (.33, .315, .29)), nb.mixf(rub, nb.add(.6, nb.mul(n, .3)), .4), nb.mixf(rub, .35, .7), nb.mul(fine, .05)


TURN = math.radians(-110); HX, HY = -W / 2, -D - .02


def door_local(nb):
    """Position on the door as if it hung shut: from the hinge, thickness (0 = its inner rim, -.18 = outside), height."""
    x, y, z = pos(nb); dx, dy = nb.sub(x, HX), nb.sub(y, HY); c, s = math.cos(TURN), math.sin(TURN); return nb.add(nb.mul(dx, c), nb.mul(dy, s)), nb.sub(nb.mul(dy, c), nb.mul(dx, s)), z


TOUCH = (3.4, 5.35, 1.7, .75)      # middle of a brushed repair on the inside: along, height, width, height


def door_green(nb):
    """The door stands open, so the player sees its inside: spot welds along the ribs with a little rust under some, a brushed repair in a green that does not quite match, dust on the ribs."""
    u, t, z = door_local(nb); nz = nb.nrm()[2]; inn = nb.smooth(t, -.1, -.09); out = nb.sub(1.0, inn); col, rr, h = enamel_base(nb, GREEN, 8.8, .42, 2.6); sun = nb.noise(1.0, 5, .6, seed=1.9); col = nb.mixc(nb.mul(nb.smooth(sun, .4, .7), .32), col, [min(1, q * 1.3) for q in GREEN]); s = (col, rr, 0.0, h); fine = nb.noise(26, 6, .66, seed=5.2)
    wet = nb.smooth(nb.noise(4.2, 7, .7, stretch=(1, 1, .1), seed=2.8), .48, .74); s = film(nb, s, nb.mul(wet, .34), (.046, .05, .038), .6)
    e = nb.math('MINIMUM', nb.math('MINIMUM', nb.sub(u, .23), nb.sub(5.77, u)), nb.math('MINIMUM', nb.sub(z, 2.43), nb.sub(7.57, z))); rim = nb.mul(nb.mul(inn, nb.smooth(t, -.03, -.04)), gather(nb, e, 3.6, .6)); s = film(nb, s, nb.mul(rim, .7), (.048, .042, .03), .9)
    tx, tz, tw, th = TOUCH; du, dz = nb.sub(u, tx), nb.add(nb.sub(z, tz), nb.mul(nb.sub(u, tx), .09)); lay_ = nb.n('ShaderNodeCombineXYZ', 0, X=nb.mul(du, .035), Y=0.0, Z=nb.mul(dz, 1.0)); stroke = nb.noise(9, 5, .62, vec=lay_, seed=6.6); lane = nb.noise(2.3, 2, .5, vec=lay_, seed=1.6)
    far = nb.math('MAXIMUM', nb.sub(nb.add(nb.math('ABSOLUTE', nb.add(du, nb.mul(nb.sub(lane, .5), 1.7))), nb.mul(nb.sub(stroke, .5), 1.5)), tw / 2), nb.sub(nb.add(nb.math('ABSOLUTE', dz), nb.mul(nb.sub(nb.noise(1.8, 4, .6, seed=9.1), .5), .7)), th / 2)); new = nb.mul(inn, nb.smooth(far, .03, -.03)); col, rr, met, h = s
    col = nb.mixc(nb.mul(new, nb.mixf(nb.smooth(stroke, .4, .6), .55, .85)), col, nb.mixc(stroke, [q * k for q, k in zip(GREEN, (.78, .92, .84))], [q * k for q, k in zip(GREEN, (.95, 1.1, 1.0))])); rr = nb.mixf(new, rr, nb.add(.3, nb.mul(stroke, .2))); h = nb.add(h, nb.mul(new, nb.mul(stroke, .1))); s = (col, rr, met, h)
    flat = {'free': (nb.add(nb.sub(u, 5.97), nb.add(t, .18)), z), 'low': (u, nb.sub(nb.sub(z, 2.23), nb.add(t, .18))), 'ifree': (nb.sub(nb.sub(u, 5.97), t), z), 'ilow': (u, nb.add(nb.sub(z, 2.23), t)), 'face': (u, z)}
    a = places(nb, [('free', (-.75, .35, 4.0, 6.0), [(-.03, 5.15, .09, .42, .04)], 2.4), ('low', (.6, 2.8, -.5, .7), [(1.6, .03, .55, .09, .04)], 2.6), ('low', (4.2, 5.9, -.5, .7), [(5.35, .05, .3, .14, -.2)], 2.6)], flat, 560); s = strip(nb, a, s, GREEN, 8.8, .6, nb.smooth(t, -.01, -.03))
    b = places(nb, [('ifree', (-.5, .3, 5.7, 7.1), [(.0, 6.6, .07, .3, .05)], 2.4), ('ifree', (-.5, .3, 2.9, 4.2), [(.01, 3.75, .06, .2, -.1)], 2.2), ('ilow', (2.6, 4.6, -.4, .7), [(3.7, .06, .45, .08, -.03)], 2.6)], flat, 580); s = strip(nb, b, s, GREEN, 9.8, .6, inn)
    for i, zc in enumerate((ZC - 1.3, ZC + 1.3)):               # five spot welds on each rib
        q = nb.mul(nb.sub(u, .9), 1 / 1.05); cell = nb.math('ROUND', q); du = nb.mul(nb.sub(q, cell), 1.05); d = dist(nb, du, nb.sub(z, zc)); some = nb.n('ShaderNodeTexWhiteNoise', 'Value', Vector=nb.n('ShaderNodeCombineXYZ', 0, X=cell, Y=i + 2.0, Z=0.0)); ring = nb.mul(inn, nb.mul(near(nb, d, .062, .007, .012), nb.mixf(nb.smooth(nb.sub(zc, z), -.02, .04), .35, 1.0)))
        s = film(nb, s, nb.mul(ring, .7), nb.mixc(nb.smooth(some, .6, .72), (.04, .034, .025), (.12, .052, .024)), .85); down = nb.sub(zc, z); long = nb.mul(nb.mul(some, some), 1.1); sway = nb.mul(nb.sub(nb.noise(7, 4, .6, vec=nb.n('ShaderNodeCombineXYZ', 0, X=nb.mul(down, STUD), Y=cell, Z=i + 1.0), seed=2.2), .5), .13); run = nb.mul(nb.mul(nb.smooth(nb.add(nb.math('ABSOLUTE', nb.add(du, sway)), nb.mul(nb.sub(fine, .5), .05)), nb.add(.02, nb.mul(some, .035)), .004), nb.smooth(nb.add(down, nb.mul(nb.sub(fine, .5), .3)), long, .0)), nb.mul(nb.mul(nb.smooth(down, .045, .062), nb.mixf(nb.smooth(down, .1, .118), 1.0, nb.mixf(nb.smooth(down, .15, .2), .0, .62))), nb.smooth(some, .6, .72))); s = film(nb, s, nb.mul(nb.mul(run, inn), .7), nb.mixc(fine, *STREAK), .86)
    dust = nb.mul(nb.smooth(nz, .5, .9), .8); s = film(nb, s, dust, (.17, .15, .115), .94); hand = nb.mul(nb.mul(nb.smooth(dist(nb, nb.sub(u, 5.75), nb.mul(nb.sub(z, 5.0), .55)), .75, .1), nb.smooth(fine, .38, .6)), .5); return film(nb, s, hand, (.04, .037, .026), .36)


def door_steel(nb):
    """Hinges and catch: dark steel, oil and rust at the joints, bright where the catch strikes."""
    u, t, z = door_local(nb); n, fine = nb.noise(14, 6, .68, seed=2.6), nb.noise(70, 5, .65, seed=4.9); grip = nb.smooth(u, 3, 3.1); rub = nb.mul(nb.edge(.004, .02, .2), nb.smooth(fine, .38, .58)); col = nb.mixc(nb.smooth(n, .38, .66), (.17, .165, .155), (.085, .07, .055)); col = nb.mixc(nb.mul(rub, .8), col, (.38, .365, .34)); s = (col, nb.mixf(rub, nb.add(.42, nb.mul(n, .25)), .3), nb.mixf(rub, .55, .8), nb.mul(fine, .04))
    knuckle = nb.math('PINGPONG', nb.add(nb.sub(nb.math('ABSOLUTE', nb.sub(z, ZC)), 1.9), .11), .11); seam = nb.mul(nb.smooth(knuckle, .03, .0), nb.sub(1.0, grip)); s = film(nb, s, nb.mul(seam, .7), (.03, .022, .014), .4); return film(nb, s, nb.mul(nb.smooth(nb.noise(22, 7, .7, seed=6.1), .54, .68), nb.mixf(grip, .85, .5)), nb.mixc(fine, *SCALE), .88)


def porcelain_paint(nb):
    """White glazed blocks: fine brown cracks in the glaze, dirt where they meet the plate, two corners knocked off, one black from its arc."""
    x, y, z = pos(nb); c = nb.sub(z, ZC); n, fine = nb.noise(5, 5, .6, seed=3.4), nb.noise(60, 5, .65, seed=1.5); col = nb.mixc(n, (.6, .58, .5), (.74, .72, .64)); rr = nb.add(.13, nb.mul(fine, .1))
    v = nb.n('ShaderNodeTexVoronoi', 'Distance', _feature='DISTANCE_TO_EDGE', Vector=nb.co(), Scale=165, Randomness=1.0); craze = nb.mul(nb.smooth(v, .06, .02), nb.smooth(nb.noise(7, 4, .6, seed=8.4), .48, .66)); s = film(nb, (col, rr, 0.0, nb.mul(fine, .015)), nb.mul(craze, .24), (.26, .19, .11), .45)
    back = nb.smooth(nb.add(y, nb.mul(nb.sub(nb.noise(18, 7, .7, seed=6.7), .5), .16)), -.31, -.2); s = film(nb, s, nb.mul(back, .7), (.1, .08, .052), .85); s = film(nb, s, nb.mul(nb.smooth(nb.nrm()[2], .6, .9), .55), (.2, .175, .13), .92)
    for sx in (-1, 1):
        for dz in (-.12, .12):          # green and brown under the brass
            q = dist(nb, nb.sub(x, sx * (BX + .1)), nb.sub(nb.math('PINGPONG', nb.add(nb.sub(c, .55 + dz), 11.0), .55), 0)); s = film(nb, s, nb.mul(nb.mul(nb.smooth(nb.add(q, nb.mul(nb.sub(fine, .5), .09)), .115, .05), nb.smooth(nb.nrm()[1], -.8, -.95)), .6), (.12, .1, .06), .7); seat = nb.mul(near(nb, q, .067, .007, .004), nb.smooth(nb.nrm()[1], -.8, -.95)); s = film(nb, s, nb.mul(seat, .85), (.035, .027, .018), .9); s = (*s[:3], nb.add(s[3], nb.mul(seat, -.6)))      # the head sits in a hole
    mid = nb.sub(nb.math('PINGPONG', nb.add(nb.sub(c, .55), 11.0), .55), 0); way = nb.mul(nb.smooth(nb.math('ABSOLUTE', x), 2.494, 2.498), nb.smooth(dist(nb, mid, nb.sub(y, PLATE - .185)), .052, .046)); s = film(nb, s, way, (.012, .01, .008), .95); s = (*s[:3], nb.add(s[3], nb.mul(way, -.8)))      # where the wire of the bundle goes in
    flat = {'fl': (x, nb.sub(c, nb.add(y, .54)))}; tiles = [('fl', (-2.62, -2.2, .1, .62), [(-2.45, .33, .07, .04, .3)], 1), ('fl', (2.0, 2.5, -2.2, -1.65), [(2.38, -1.89, .05, .035, -.5)], 1), ('fl', (-2.3, -1.85, -1.1, -.55), [(-1.98, -.79, .06, .03, -.4)], 1)]
    chip = places(nb, tiles, flat, 600); col, rr, met, h = s; bis = nb.mixc(fine, (.56, .54, .48), (.74, .72, .66)); bis = nb.mixc(nb.mul(chip[4], .5), bis, (.3, .27, .21)); col = nb.mixc(chip[0], col, bis); rr = nb.mixf(chip[0], rr, .9); h = nb.add(h, nb.mul(chip[2], -.6)); s = (col, rr, met, h)       # no rust: under the glaze is only clay
    dx, dz = nb.sub(x, ARC[0] + .04), nb.sub(c, ARC[1] + .02); soot = nb.smooth(nb.add(dist(nb, dx, dz), nb.mul(nb.sub(nb.noise(12, 7, .7, seed=9.9), .5), .26)), .36, .0); return film(nb, s, nb.mul(soot, .92), (.012, .01, .009), .95)


def block_brass(nb):
    """The big brass screws of the blocks: each slot at its own angle, brown in the corners, bright where a driver has turned them."""
    x, y, z = pos(nb); c = nb.sub(z, ZC); ny = nb.nrm()[1]; side = nb.math('SIGN', x); row = nb.math('ROUND', nb.mul(nb.sub(c, .55), 1 / 1.1)); mid = nb.add(nb.mul(row, 1.1), .55); dz = nb.sub(c, mid); half = nb.math('SIGN', dz); dz = nb.sub(dz, nb.mul(half, .12)); dx = nb.sub(nb.math('ABSOLUTE', x), BX + .1); any_ = nb.n('ShaderNodeTexWhiteNoise', 'Value', Vector=nb.n('ShaderNodeCombineXYZ', 0, X=nb.add(row, nb.mul(side, 9)), Y=half, Z=5.0)); a = nb.mul(any_, math.pi)
    face = nb.smooth(nb.mul(ny, -1.0), .5, .8); n = nb.noise(60, 5, .65, seed=2.1); d = dist(nb, dx, dz); slot = nb.mul(slotted(nb, d, nb.sub(nb.mul(dz, nb.math('COSINE', a)), nb.mul(dx, nb.math('SINE', a))), .058, n), face); col = nb.mixc(nb.smooth(nb.add(n, nb.mul(nb.sub(any_, .5), .4)), .4, .66), (.36, .255, .105), (.17, .112, .05)); s = (col, nb.add(.26, nb.mul(n, .25)), .88, nb.mul(n, .03))
    s = film(nb, s, nb.mul(nb.mul(nb.smooth(nb.add(d, nb.mul(nb.sub(n, .5), .04)), .038, .06), face), .6), (.075, .055, .028), .75); hole = nb.mul(nb.sub(1.0, face), nb.smooth(dist(nb, nb.sub(y, PLATE - .19), nb.sub(c, mid)), .0445, .0425)); burnt = nb.smooth(nb.add(dist(nb, nb.sub(x, ARC[0] + .04), nb.sub(c, ARC[1])), nb.mul(nb.sub(n, .5), .08)), .24, .08); s = film(nb, s, nb.mul(burnt, .9), (.014, .011, .009), .9); dark = most(nb, slot, hole); col, rr, met, h = s        # the wire goes in here
    return nb.mixc(dark, col, (.014, .01, .007)), nb.mixf(dark, rr, .92), nb.mul(met, nb.sub(1.0, dark)), nb.add(h, nb.mul(dark, -.5))


def tag_paint(nb):
    """Brass tags. The script writes the letters, so the middle stays plain. A cut line round the edge, brown at the rim, wiped in the middle."""
    x, y, z = pos(nb); c = nb.sub(z, ZC); dx = nb.sub(nb.math('ABSOLUTE', x), BX); row = nb.math('ROUND', nb.mul(nb.sub(c, .46 + .55), 1 / 1.1)); dz = nb.sub(c, nb.add(nb.mul(row, 1.1), .46 + .55)); e = nb.math('MINIMUM', nb.sub(.25, nb.math('ABSOLUTE', dx)), nb.sub(.18, nb.math('ABSOLUTE', dz))); n, fine = nb.noise(12, 7, .68, seed=4.1), nb.noise(80, 5, .65, seed=7.3)
    grain_ = nb.noise(60, 4, .6, stretch=(.04, 1, 1), seed=2.2); col = nb.mixc(n, (.56, .415, .195), (.43, .31, .14)); col = nb.mixc(nb.smooth(grain_, .45, .7, 0, .35), col, (.26, .18, .08)); s = (col, nb.add(.34, nb.mul(n, .2)), .55, nb.mul(grain_, .03)); s = film(nb, s, nb.mul(nb.smooth(nb.add(e, nb.mul(nb.sub(n, .5), .14)), .075, -.01), .75), (.09, .064, .032), .75); cut = near(nb, e, .026, .0032, .003); s = film(nb, s, nb.mul(cut, .75), (.03, .022, .013), .85)
    s = (*s[:3], nb.add(s[3], nb.mul(cut, -.25))); q = dist(nb, nb.sub(nb.math('ABSOLUTE', dx), .2), dz); s = film(nb, s, nb.mul(nb.smooth(nb.add(q, nb.mul(nb.sub(fine, .5), .07)), .07, .03), .55), (.1, .085, .045), .8)
    front = nb.smooth(nb.mul(nb.nrm()[1], -1.0), .8, .95); head = nb.mul(front, nb.smooth(q, .0285, .0265)); seat = nb.mul(front, near(nb, q, .031, .0035, .003)); any_ = nb.n('ShaderNodeTexWhiteNoise', 'Value', Vector=nb.n('ShaderNodeCombineXYZ', 0, X=nb.add(row, nb.mul(nb.math('SIGN', x), 9)), Y=nb.math('SIGN', dx), Z=2.0)); a = nb.mul(any_, math.pi); ex = nb.sub(dx, nb.mul(nb.math('SIGN', dx), .2))
    slot = nb.mul(head, slotted(nb, q, nb.sub(nb.mul(dz, nb.math('COSINE', a)), nb.mul(ex, nb.math('SINE', a))), .03, n)); col, rr, met, h = s; col = nb.mixc(head, col, nb.mixc(fine, (.42, .3, .13), (.25, .17, .075))); rr = nb.mixf(head, rr, .34); met = nb.mixf(head, met, .85)      # two small round brass screws, painted: they are 5 mm across
    dark = most(nb, nb.mul(seat, .8), slot); return nb.mixc(dark, col, (.022, .016, .01)), nb.mixf(dark, rr, .9), nb.mul(met, nb.sub(1.0, dark)), nb.add(h, nb.add(nb.mul(nb.smooth(q, .028, .012), .5), nb.mul(dark, -.5)))




# ---------------------------------------------------------------------------- the sets
def named(p, kit): p.texture_set = kit; return p


def pick(prop, fn): return {k: (f, kw) for k, (f, kw) in fn.items() if any(k in v for v in prop.slots.values())}


def build(which):
    """Kit name, props, paints, (bake, delivered) pixels, moving parts in Roblox axes."""
    turn = lambda name, piv, ax, a, b, hub, against: {name: dict(kind='turn', pivot=piv, axis=ax, **{'from': a, 'to': b}, hub=hub, against=against)}
    if which in ('knob2', 'knob3'):
        no = int(which[-1]); kit = 'F4DialKnob%d' % no
        return kit, [named(upright(dial_knob()), kit)], {'Black': (knob_black, dict(no=no)), 'Cream': (block_paint2, dict(no=no)), 'Bolt': (knob_screws, dict(no=no))}, {kit: (2048, 1024)}, turn('DialKnob_Knob', [0, 0, 0], [0, 1, 0], 0, 360, .2, ['DialKnob'])
    if which == 'lever':
        kit = 'F4DialSet'; return kit, [named(dial_set(), kit), named(dial_mark(), kit)], {'Cream': (plate_paint, {}), 'Black': (slot_paint, {}), 'Steel': (steel_paint, {}), 'Bolt': (lever_screws, {}), 'Red': (ball_paint, {}), 'Green': (mark_paint, {})}, {kit: (2048, 1024)}, turn('DialSet_Arm', [0, .19, 0], [-1, 0, 0], -30, 30, .09, ['DialSet'])
    if which == 'radio':
        kit = 'F4RadioKnob'; return kit, [named(radio_knob(), kit)], {'Black': (radio_black, {}), 'Bolt': (radio_screw, {})}, {kit: (2048, 1024)}, turn('RadioKnob', [0, 0, 0], [0, 0, 1], 0, 360, .4, [])
    if which == 'box':
        SURF_W.update(Pipe=1.04, Black=1.04)      # share of the map: tried without baking, weakest spot 131 pixels per stud (needs 128), 129 without this
        kit = 'F4WireBox'; return kit, [named(wire_body(), kit)], {'Green': (cabinet_green, {}), 'Cream': (back_plate, {}), 'Bolt': (hex_paint, {}), 'Black': (strip_black, {}), 'Brass': (strip_screws, {}), 'Loom': (loom_paint, {}), 'Tie': (tie_paint, {}), 'Pipe': (pipe_paint, {}), 'Cable': (cable_paint, {})}, {kit: (4096, 2048)}, {}
    if which == 'door':
        kit = 'F4WireDoor'; t = named(terminals(), kit); t.weight = 2.05
        return kit, [named(wire_door(), kit), t], {'Green': (door_green, {}), 'Steel': (door_steel, {}), 'Porcelain': (porcelain_paint, {}), 'Brass': (block_brass, {}), 'BrassTag': (tag_paint, {})}, {kit: (4096, 2048)}, {}
    raise SystemExit('no such set: ' + which)


def bake(which):
    kit, ps, paints, size, moves = build(which); run_kit(kit, ps, paints, resolutions=size)
    path = os.path.join(OUT, 'manifest.json'); man = json.load(open(path))
    for m in man['meshes']:
        if m['name'] in moves: m['moves'] = moves[m['name']]
    if which.startswith('knob'): man['tilt_back_degrees'] = SLOPE; man['shaft_above_desk_studs'] = round(KNOB.translation.z, 4)
    json.dump(man, open(path, 'w'), indent=2)


# ---------------------------------------------------------------------------- pictures of finished sets, in a dim room like the game's
def fetch(folder):
    """A finished delivery, as it goes to Roblox: {mesh name: (object, its own matrix)}."""
    man = json.load(open(os.path.join(folder, 'manifest.json'))); before = set(SCN.objects); bpy.ops.import_scene.fbx(filepath=os.path.join(folder, man['kit'] + '.fbx'), use_custom_normals=True, use_image_search=False); mats, out = {}, {}
    for name, info in man['texture_sets'].items():
        m = mats[name] = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
        def tex(key):
            t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(os.path.join(folder, info['maps'][key]))
            if key != 'Color': t.image.colorspace_settings.name = 'Non-Color'
            return t.outputs[0]
        nt.links.new(tex('Color'), b.inputs['Base Color']); nt.links.new(tex('Rough'), b.inputs['Roughness']); nt.links.new(tex('Metal'), b.inputs['Metallic']); nm = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(tex('Normal'), nm.inputs['Color']); nt.links.new(nm.outputs[0], b.inputs['Normal'])
    sets = {m['name']: m['texture_set'] for m in man['meshes']}
    for o in set(SCN.objects) - before:
        if o.type != 'MESH': continue
        o.data.materials.clear(); o.data.materials.append(mats[sets[o.name.split('.')[0]]]); out[o.name.split('.')[0]] = (o, Matrix.Scale(STUD, 4) @ o.matrix_world.copy()); o.hide_render = True
    return out


class Stage:
    def __init__(self, res):
        sc = SCN; sc.render.engine = 'CYCLES'; sc.cycles.samples = int(ARGS[ARGS.index('--samples') + 1]) if '--samples' in ARGS else 28; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 4; sc.render.resolution_x = sc.render.resolution_y = res; sc.view_settings.view_transform = 'AgX'; w = sc.world = bpy.data.worlds.new('w'); w.use_nodes = True
        self.bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); self.bg.inputs[0].default_value = (.05, .06, .07, 1); self.cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(self.cam); sc.camera = self.cam; self.cam.data.clip_start = .01; self.m, self.lights = {}, {}
        for name, kind, rgb, size in (('warm', 'AREA', (1, .78, .52), .5), ('cool', 'AREA', (.6, .78, 1), 1.2), ('torch', 'SPOT', (.95, .97, 1), 0)):
            d = bpy.data.lights.new(name, kind); d.color = rgb; o = bpy.data.objects.new(name, d); sc.collection.objects.link(o); self.lights[name] = o
            if size: d.size = size
            else: d.spot_size = math.radians(48); d.spot_blend = .7; d.shadow_soft_size = .02
    def mat(self, name, rgb, rough=.5, metal=0.0, clean=False):
        if name not in self.m:
            nb = NB('st_' + name); n, f = nb.noise(6, 7, .65), nb.noise(70, 4, .6, seed=3); c = nb.mixc(n, [q * (1 if clean else .7) for q in rgb], rgb); c = c if clean else nb.mixc(nb.smooth(f, .5, .8, 0, .3), c, [q * .5 for q in rgb])
            sh = nb.n('ShaderNodeBsdfPrincipled', Base__Color=c, Roughness=nb.add(rough, nb.mul(f, .15)), Metallic=metal); nb.n('ShaderNodeOutputMaterial', None, Surface=sh); self.m[name] = nb.mat
        return self.m[name]
    def slab(self, size, at, m, rot=(0, 0, 0), bevel=0.0):
        me = bpy.data.meshes.new('s'); b = bmesh.new(); bmesh.ops.create_cube(b, size=1); bmesh.ops.scale(b, vec=Vector(size) * STUD, verts=b.verts)
        if bevel: bmesh.ops.bevel(b, geom=b.edges[:], offset=bevel * STUD, segments=2, affect='EDGES')
        b.to_mesh(me); b.free(); me.materials.append(m); o = bpy.data.objects.new('s', me); o.location = Vector(at) * STUD; o.rotation_euler = rot; SCN.collection.objects.link(o); return o
    def disc(self, q, t, at, m): bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=q * STUD, depth=t * STUD, location=Vector(at) * STUD, rotation=(math.pi / 2, 0, 0)); o = bpy.context.object; o.data.materials.append(m); return o
    def word(self, s, h, at, m):
        cu = bpy.data.curves.new(s, 'FONT'); cu.body = s; cu.size = h * 1.39 * STUD; cu.align_x = cu.align_y = 'CENTER'; cu.font = bpy.data.fonts.load(FONTB, check_existing=True); o = bpy.data.objects.new(s, cu); o.location = Vector(at) * STUD; o.rotation_euler = (math.pi / 2, 0, 0); cu.materials.append(m); SCN.collection.objects.link(o)
    def put(self, got, name, M):
        o, own = got[name]; c = o.copy(); c.matrix_world = M @ own; c.hide_render = False; SCN.collection.objects.link(c); return c
    def shoot(self, name, at, to, lens, light, lamps):
        at, to = Vector(at), Vector(to); self.cam.data.angle = math.radians(lens); self.cam.location = at * STUD; self.cam.rotation_euler = (to - at).to_track_quat('-Z', 'Y').to_euler(); on = light == 'torch'; self.bg.inputs[1].default_value = .12 if on else .5
        for k, (p, aim, watt) in lamps.items(): o = self.lights[k]; o.location = Vector(p) * STUD; o.rotation_euler = (Vector(aim) - Vector(p)).to_track_quat('-Z', 'Y').to_euler(); o.data.energy = watt * (.08 if on else 1)
        hand = at + Vector((.5, 0, -.35)); t = self.lights['torch']; t.location = hand * STUD; t.rotation_euler = (to - hand).to_track_quat('-Z', 'Y').to_euler(); t.data.energy = 19 * ((to - at).length ** 2) * STUD ** 2 if on else 0
        SCN.render.filepath = os.path.join(PREV, name + '.png'); bpy.ops.render.render(write_still=True); log('look', name)


T3 = lambda *v: Matrix.Translation(Vector(v) * STUD)
LX, LY = 5.5, -.88
SPOTS = {      # view: (scene, camera, looks at, angle, light)
    'lever_1stud': ('desk', (LX + .5, LY - 1.55, 1.35), (LX, LY + .02, .47), 50, 'lamp'), 'lever_3studs': ('desk', (LX - .9, LY - 3.0, 2.0), (LX, LY + .05, .5), 42, 'lamp'), 'lever_8studs': ('desk', (LX - 1.6, LY - 7.6, 3.2), (LX - .3, LY, .5), 45, 'lamp'), 'lever_stand': ('desk', (LX - .1, LY - 2.6, 2.9), (LX - .2, LY, .3), 70, 'lamp'),
    'lever_torch': ('desk', (LX - .5, LY - 2.2, 1.7), (LX, LY, .45), 46, 'torch'), 'lever_side': ('desk', (LX - 1.6, LY - .9, .6), (LX, LY, .42), 46, 'lamp'), 'lever_plate': ('desk', (LX + .05, LY - .95, 1.15), (LX, LY - .1, .08), 46, 'lamp'), 'mark_6studs': ('desk', (3.0, -6.0, 2.7), (3.3, 0, 1.0), 60, 'torch'), 'mark_near': ('desk', (3.1, -1.7, 1.5), (3.75, 0, 1.25), 46, 'lamp'),
    'knob2_1stud': ('desk', (.55, -1.5, 1.2), (0, -.6, .38), 60, 'lamp'), 'knob2_3studs': ('desk', (.9, -3.0, 2.0), (0, -.45, .5), 45, 'lamp'), 'knob2_8studs': ('desk', (1.6, -7.6, 3.2), (0, -.4, .5), 45, 'lamp'), 'knob2_stand': ('desk', (0, -2.7, 2.7), (0, -.4, .45), 70, 'lamp'), 'knob2_torch': ('desk', (.3, -2.3, 1.9), (0, -.55, .42), 50, 'torch'), 'knob2_side': ('desk', (-1.45, -1.55, .75), (0, -.6, .34), 50, 'lamp'),
    'knob3_1stud': ('desk', (-3.05, -1.5, 1.2), (-3.6, -.6, .38), 60, 'lamp'), 'knob3_3studs': ('desk', (-2.7, -3.0, 2.0), (-3.6, -.45, .5), 45, 'lamp'), 'knob3_8studs': ('desk', (-2.0, -7.6, 3.2), (-3.6, -.4, .5), 45, 'lamp'), 'knob3_stand': ('desk', (-3.6, -2.7, 2.7), (-3.6, -.4, .45), 70, 'lamp'), 'knob3_torch': ('desk', (-3.3, -2.3, 1.9), (-3.6, -.55, .42), 50, 'torch'), 'knob3_side': ('desk', (-5.05, -1.55, .75), (-3.6, -.6, .34), 50, 'lamp'),
    'mark_1stud': ('desk', (4.0, -1.35, 1.75), (3.78, -.08, 1.5), 50, 'lamp'), 'mark_3studs': ('desk', (4.3, -3.1, 2.1), (3.7, -.08, 1.25), 42, 'lamp'), 'mark_8studs': ('desk', (3.2, -8.0, 3.0), (3.0, -.1, 1.1), 40, 'lamp'),
    'desk_all': ('desk', (.9, -6.0, 2.9), (.9, -.4, .55), 78, 'lamp'), 'desk_knobs': ('desk', (0, -4.4, 2.4), (0, -.4, .5), 84, 'lamp'),
    'radio_1stud': ('radio', (-1.95, -1.45, .5), (-1.2, -.1, .1), 44, 'lamp'), 'radio_3studs': ('radio', (-1.9, -3.0, .9), (-1.0, 0, .1), 40, 'lamp'), 'radio_8studs': ('radio', (-.6, -7.8, 1.7), (-.3, 0, 0), 40, 'lamp'), 'radio_stand': ('radio', (-.4, -3.6, 1.5), (-.2, 0, 0), 62, 'lamp'), 'radio_torch': ('radio', (-.9, -2.4, .8), (-1.1, 0, .1), 48, 'torch'), 'radio_side': ('radio', (-.1, -1.5, .75), (-1.15, -.15, .1), 44, 'lamp'),
    'wires_stand': ('wires', (.4, -7.4, 5.1), (0, 0, 4.9), 70, 'lamp'), 'wires_8studs': ('wires', (3.2, -8.6, 5.4), (.2, -.4, 5.1), 62, 'lamp'), 'wires_3studs': ('wires', (-1.0, -3.6, 5.6), (-1.75, -.2, 5.2), 58, 'lamp'), 'wires_right': ('wires', (.6, -3.6, 4.9), (1.75, -.2, 4.7), 58, 'lamp'), 'wires_1stud': ('wires', (1.55, -1.75, 4.75), (2.15, -.25, 4.55), 50, 'lamp'), 'wires_left1': ('wires', (-1.5, -1.75, 6.2), (-2.2, -.25, 6.1), 50, 'lamp'),
    'wires_door': ('wires', (.6, -6.0, 5.4), (-4.0, -4.0, 4.9), 66, 'lamp'), 'wires_outside': ('wires', (6.6, -5.4, 4.6), (2.4, -.7, 3.9), 58, 'lamp'), 'wires_low': ('wires', (1.6, -4.2, 3.6), (1.4, -.6, 2.4), 56, 'lamp'), 'wires_torch': ('wires', (.2, -5.2, 5.2), (0, -.2, 5.0), 66, 'torch'), 'wires_shut': ('wires', (-7.6, -5.2, 5.2), (-4.0, -4.2, 5.0), 74, 'lamp')}
LAMPS = {'desk': lambda x: {'warm': ((x - 3.2, -2.6, 5.6), (x, -.6, .3), 17), 'cool': ((x + 5, -5, 5), (x, -.6, .3), 5)}, 'radio': lambda x: {'warm': ((-3.6, -3.4, 4.6), (-.8, 0, 0), 15), 'cool': ((4, -5, 4), (0, 0, 0), 5)}, 'wires': lambda x: {'warm': ((1.6, -5.4, 11.0), (-.4, -1.0, 4.8), 52), 'cool': ((7, -8, 8), (0, 0, 5), 14)}}


def dress(st, scene, root):
    """The machine in its place. Everything that is not ours is a plain stand-in."""
    d = lambda name: fetch(os.path.join(root, name)); have = lambda name: os.path.isfile(os.path.join(root, name, 'manifest.json')); mat = st.mat; dark, face = mat('dark', (.02, .02, .02), .4), mat('face', (.62, .59, .48), .5)
    if scene == 'desk':
        desk = mat('desk', (.07, .085, .078), .42); st.slab((17, 3.4, .3), (0, -.9, -.15), desk, bevel=.04); st.slab((17, .5, 3.2), (0, .33, 1.4), desk); st.slab((17, .1, 4), (0, -2.4, -2.3), desk); st.slab((50, 40, .1), (0, 0, -4.3), mat('floor', (.09, .095, .09), .7)); st.slab((50, .2, 20), (0, 3, 4), mat('wall', (.15, .165, .15), .8)); lever = d('lever') if have('lever') else {}
        for no, x, now, goal in ((1, 3.6, 42, 58), (2, 0, 26, 74), (3, -3.6, 10, 42)):
            st.disc(.92, .12, (x, .03, .98), dark); st.disc(.84, .1, (x, -.02, .98), face); st.disc(.07, .1, (x, -.1, .98), dark)
            for k in range(41): g = math.radians(-130 + k * 6.5); lg = .1 if k % 5 == 0 else .05; st.slab((.016 if lg > .06 else .01, .008, lg), (x + (.79 - lg / 2) * math.sin(g), -.0725, .98 + (.79 - lg / 2) * math.cos(g)), dark, (0, g, 0))      # the scale of BW5_DialFaceV2, read from a picture of the game
            g = math.radians(-120 + now * 2.4); st.slab((.045, .02, .75), (x + .375 * math.sin(g), -.115, .98 + .375 * math.cos(g)), mat('red', (.42, .03, .02), .5), (0, g, 0))
            if lever: g = math.radians(-120 + goal * 2.4); st.put(lever, 'DialMark', T3(x + .705 * math.sin(g), -.07, .98 + .705 * math.cos(g)) @ Matrix.Rotation(g, 4, 'Y'))
            if have('knob%d' % no):
                k = d('knob%d' % no); M = T3(x, -.58, 0) @ Matrix.Translation(KNOB.translation * STUD) @ KNOB.to_3x3().to_4x4(); st.put(k, 'DialKnob', M); st.put(k, 'DialKnob_Knob', M @ Matrix.Rotation(math.radians(-60 * ((now - 10) // 16)), 4, 'Z'))
        if lever: st.put(lever, 'DialSet', T3(LX, LY, 0)); st.put(lever, 'DialSet_Arm', T3(LX, LY, .19) @ Matrix.Rotation(math.radians(-22), 4, 'X') @ T3(0, 0, -.19))
    if scene == 'radio':
        body, pale, red = mat('set', (.085, .1, .085), .45), mat('pale', (.6, .57, .45), .6), mat('needle', (.5, .03, .02), .5); st.slab((3.4, 1.4, 1.6), (0, .72, 0), body, bevel=.05); st.slab((11, 3.2, .2), (0, .3, -.9), mat('desk', (.07, .085, .078), .42)); st.slab((50, 40, .1), (0, 0, -4.25), mat('floor', (.09, .095, .09), .7)); st.slab((50, .2, 20), (0, 3, 4), mat('wall', (.15, .165, .15), .8))
        st.slab((2.16, .08, .66), (.3, 0, .35), dark, bevel=.02); st.slab((2.0, .05, .5), (.3, -.04, .35), mat('glass', (.012, .012, .011), .15)); st.slab((1.4, .05, .7), (.6, 0, -.35), mat('cloth', (.05, .042, .03), .9)); st.disc(.18, .2, (-1.2, -.1, -.45), dark)
        for i, s in enumerate(('88', '92', '96', '100', '104', '108')): st.word(s, .13, (.3 - .82 + i * .328, -.07, .45), pale); st.slab((.02, .02, .09), (.3 - .82 + i * .328, -.07, .3), pale)
        st.slab((.03, .03, .24), (.3 - .82 + 3 * .328, -.085, .25), red); st.put(d('radio'), 'RadioKnob', T3(-1.2, 0, .10) @ Matrix.Rotation(math.radians(40), 4, 'Y'))
    if scene == 'wires':
        st.slab((50, 40, .1), (0, 0, -.05), mat('floor', (.09, .095, .09), .7)); st.slab((50, .1, 17), (0, .05, 8.5), mat('brick', (.16, .125, .095), .85)); ink = mat('ink', (.012, .011, .01), .6, clean=True); box, door = d('box'), d('door')
        for g, n in ((box, 'WireBoxBody'), (door, 'WireBoxDoor'), (door, 'WireBoxTerminals')): st.put(g, n, Matrix.Identity(4))
        order = 'CADB'; rgb = [D_(150, 30, 24), D_(34, 62, 120), D_(214, 150, 40), D_(224, 220, 206)]
        for i, r in enumerate(ROWS): st.word('ABCD'[i], .24, (-BX, PLATE - .033, ZC + r + .46), ink); st.word(order[i], .24, (BX, PLATE - .033, ZC + r + .46), ink)
        for i in range(4):
            a = Vector((-1.88, PLATE - .19, ZC + ROWS[i])); loose = i == 3; b = Vector((.4, -.62, 2.75)) if loose else Vector((1.88, PLATE - .19, ZC + ROWS[order.index('ABCD'[i])])); s = .5 + .1 * i; c = [a, a + Vector((.9, 0, .1)), b + Vector((-.6, 0, .4)), b] if loose else [a, a + Vector((1.1, -.1 * i, -s)), b + Vector((-1.1, -.1 * i, -s)), b]
            cu = bpy.data.curves.new('w', 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = .07 * STUD; cu.bevel_resolution = 6; cu.resolution_u = 24; sp = cu.splines.new('BEZIER'); sp.bezier_points.add(1)
            for q, co, hl, hr in ((sp.bezier_points[0], c[0], c[0], c[1]), (sp.bezier_points[1], c[3], c[2], c[3])): q.co, q.handle_left, q.handle_right = co * STUD, hl * STUD, hr * STUD
            cu.materials.append(mat('wire%d' % i, rgb[i], .5, clean=True)); SCN.collection.objects.link(bpy.data.objects.new('w', cu))


def pictures_of(views, root):
    st, now = None, None; res = int(ARGS[ARGS.index('--res') + 1]) if '--res' in ARGS else 860
    SPOTS.update({q: SPOTS[q[:-2]][:4] + ('torch',) for q in views if q.endswith('_t')})      # <view>_t: the same view by torch
    for v in sorted((k for k in SPOTS if any(k == q or k.startswith(q + '_') for q in views)), key=lambda k: SPOTS[k][0]):
        scene, at, to, lens, light = SPOTS[v]
        if scene != now:
            for o in list(SCN.objects): bpy.data.objects.remove(o)
            st, now = Stage(res), scene; dress(st, scene, root)
        st.shoot(v, at, to, lens, light, LAMPS[scene](to[0]))


def main():
    if '--set' in ARGS: bake(ARGS[ARGS.index('--set') + 1])
    if '--look' in ARGS: pictures_of(ARGS[ARGS.index('--look') + 1].split(','), os.path.abspath(ARGS[ARGS.index('--from') + 1]))


if not os.environ.get('BW_NOMAIN'):
    main()
