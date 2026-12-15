
# ====================================================================== KIT A: images (numpy, rows top-down, sRGB values)
IM = {}
TANKG = (.15, .21, .16)          # tank paint, linear: mid grey-green, reads in dim light (sRGB about 108,126,111)

def lin2srgb(c):
    c = np.asarray(c, dtype=float)
    return np.where(c <= .0031308, c * 12.92, 1.055 * np.power(np.maximum(c, 0), 1 / 2.4) - .055)

def fill_poly(a, pts, val=1.0):
    """Even-odd polygon fill, 2x2 supersampled, into coverage map a (HxW). pts in pixels."""
    h, w = a.shape; acc = np.zeros((h, w))
    for ox, oy in ((.25, .25), (.75, .25), (.25, .75), (.75, .75)):
        yy, xx = np.mgrid[0:h, 0:w].astype(np.float64); yy += oy; xx += ox
        ins = np.zeros((h, w), bool); n = len(pts)
        for i in range(n):
            x0, y0 = pts[i]; x1, y1 = pts[(i + 1) % n]
            if y0 == y1: continue
            c = (y0 > yy) != (y1 > yy)
            xi = (x1 - x0) * (yy - y0) / (y1 - y0) + x0
            ins ^= c & (xx < xi)
        acc += ins
    a[:] = np.maximum(a, acc / 4 * val)

def ring(a, cx, cy, r, w, val=1.0):
    h, wd = a.shape; yy, xx = np.mgrid[0:h, 0:wd]
    d = np.abs(np.hypot(xx - cx, yy - cy) - r)
    a[:] = np.maximum(a, np.clip(w / 2 + .5 - d, 0, 1) * val)

def brushed(h, w, seed, kx=60.0, ky=.6):
    r = np.random.default_rng(seed).normal(size=(h, w))
    fy = np.fft.fftfreq(h)[:, None]; fx = np.fft.fftfreq(w)[None, :]
    g = np.exp(-2 * np.pi ** 2 * ((kx * fx) ** 2 + (ky * fy) ** 2))
    v = np.fft.ifft2(np.fft.fft2(r) * g).real
    v -= v.min(); return v / max(v.max(), 1e-9)

def img_rating_plate():
    """Etched aluminium maker plate, black-filled letters, serial and year punched by hand, tank paint
    oversprayed over its edges at a later repaint. Returns colour and mask (R ink, G overspray, B punched)."""
    W, H = 1200, 800; r = np.random.default_rng(503)
    c = np.ones((H, W, 3)) * np.array([.66, .67, .66])
    c *= (.88 + .14 * brushed(H, W, 501))[..., None]
    c *= (.95 + .05 * fnoise(H, W, 1.5, 502))[..., None]
    ik = np.zeros((H, W))
    for ins, wd in ((22, 5), (36, 2)):
        P = [(ins, ins), (W - ins, ins), (W - ins, H - ins), (ins, H - ins)]
        for k in range(4): draw_line(ik, P[k], P[(k + 1) % 4], wd)
    items = [('BLACKWATER WATER WORKS', W / 2, 96, 66, FONTB, 0, 0, 'CENTER'),
             ('OIL IMMERSED TRANSFORMER   -   B.S. 171', W / 2, 158, 30, FONT, 0, 0, 'CENTER')]
    rows = [('kVA', '500', 'PHASES', '3'), ('H.V. VOLTS', '11000', 'L.V. VOLTS', '415'),
            ('H.V. AMPS', '26.2', 'L.V. AMPS', '696'), ('FREQUENCY', '50 c/s', 'IMPEDANCE', '4.75 %'),
            ('VECTOR GROUP', 'Dy 11', 'COOLING', 'O.N.'), ('OIL', '260 GALLS', 'TOTAL WT', '3 T 4 CWT')]
    y = 240
    for a_, b_, c_, d_ in rows:
        items += [(a_, 80, y, 34, FONTN, 0, 0), (b_, 360, y, 36, FONTB, 0, 0), (c_, 640, y, 34, FONTN, 0, 0), (d_, 930, y, 36, FONTB, 0, 0)]
        y += 58
    items += [('SERIAL No.', 80, y, 34, FONTN, 0, 0), ('YEAR', 640, y, 34, FONTN, 0, 0)]
    items += [('TAPS  +5%  +2.5%  0  -2.5%  -5%     OFF CIRCUIT ONLY', W / 2, y + 86, 28, FONT, 0, 0, 'CENTER'),
              ('MADE IN ENGLAND', W / 2, y + 140, 30, FONTB, 0, 0, 'CENTER')]
    ik = np.maximum(ik, text_raster(W, H, items))
    for yy_ in (196, y + 44): draw_line(ik, (60, yy_), (W - 60, yy_), 2.2)
    st = []
    for txt, x0 in (('62/4471', 360), ('1962', 930)):
        x = x0
        for ch in txt:
            st.append((ch, x + r.normal(0, 1.4), y + r.normal(0, 2.2), 38, FONTB, r.normal(0, 3.0), 0)); x += 17 if ch in '/1' else 25
    stamp = text_raster(W, H, st)
    yy, xx = np.mgrid[0:H, 0:W]
    edge = np.minimum(np.minimum(xx, W - 1 - xx), np.minimum(yy, H - 1 - yy)).astype(float)
    spray = sm(10 + 22 * fnoise(H, W, 1.3, 504) - edge, 0, 5)
    spray = np.clip(spray + sm(fnoise(H, W, .3, 505), .975, .99) * sm(70 - edge, 0, 40), 0, 1)
    c = c * (1 - ik[..., None] * .93) + ik[..., None] * .93 * np.array([.04, .04, .04])
    c = c * (1 - stamp[..., None] * .7) + stamp[..., None] * .7 * np.array([.13, .12, .1])
    sc = np.zeros((H, W))
    for k in range(45):
        x0, y0 = r.uniform(0, W), r.uniform(0, H); an = r.uniform(0, TAU); L = r.uniform(20, 170)
        draw_line(sc, (x0, y0), (x0 + math.cos(an) * L, y0 + math.sin(an) * L), r.uniform(.6, 1.4), r.uniform(.3, .8))
    c = c * (1 - sc[..., None] * .35) + sc[..., None] * .35 * np.array([.86, .87, .86])
    g = sm(fnoise(H, W, 2.0, 506), .45, .85) * .35 + sm(yy / H, .65, 1.0) * .3
    c = c * (1 - g[..., None] * np.array([.35, .42, .55]))
    pc = lin2srgb(TANKG) * (.9 + .1 * fnoise(H, W, 2, 507))[..., None]
    c = c * (1 - spray[..., None]) + spray[..., None] * pc
    return np.clip(c, 0, 1), np.stack([ik, spray, stamp], -1)

def img_clock_face(n=1024):
    """Cream enamelled dial, 12 numerals, 60-minute track, maker. Yellowed to the rim, damp foxing at the edge,
    a tide line low on the dial where water once stood in the case."""
    cx = cy = n / 2; R = n / 2
    yy, xx = np.mgrid[0:n, 0:n]; d = np.hypot(xx - cx, yy - cy) / R
    c = np.ones((n, n, 3)) * np.array([.90, .87, .76])
    c *= (.95 + .05 * fnoise(n, n, 1.4, 601))[..., None]
    a = np.zeros((n, n)); r_out, r_in = .935 * R, .865 * R
    ring(a, cx, cy, r_out, 2.6); ring(a, cx, cy, r_in, 1.8)
    for k in range(60):
        an = k / 60 * TAU; big = k % 5 == 0
        r0 = .80 * R if big else r_in
        draw_line(a, (cx + math.sin(an) * r0, cy - math.cos(an) * r0), (cx + math.sin(an) * r_out, cy - math.cos(an) * r_out), 10 if big else 3.4)
    items = [(str(k), cx + math.sin(k / 12 * TAU) * .655 * R, cy - math.cos(k / 12 * TAU) * .655 * R + 2, 96, FONTB, 0, 0, 'CENTER') for k in range(1, 13)]
    items += [('ELECTRIC', cx, cy - .30 * R, 26, FONT, 0, 0, 'CENTER'),
              ('CROSSLEY & PARR', cx, cy + .29 * R, 32, FONTB, 0, 0, 'CENTER'),
              ('LEEDS  -  ENGLAND', cx, cy + .365 * R, 21, FONT, 0, 0, 'CENTER')]
    a = np.maximum(a, text_raster(n, n, items))
    c = ink(c, a, (.05, .05, .05), .95)
    yel = sm(d, .4, 1.0); c = c * (1 - yel[..., None] * np.array([.08, .15, .32]))
    fox = sm(fnoise(n, n, .7, 602), .86, .93) * sm(d, .62, .9) + sm(fnoise(n, n, .5, 603), .93, .965) * .6
    c = c * (1 - np.clip(fox, 0, 1)[..., None] * np.array([.28, .45, .62]))
    t = (yy - cy) / R - (.70 + .07 * (fnoise(1, n, 1.8, 604) - .5))
    tide = sm(.014 - np.abs(t), 0, .012) * (d < .985); wash = sm(t, 0, .03) * .14 * (d < .985)
    c = c * (1 - (tide * .35 + wash)[..., None] * np.array([.3, .45, .7]))
    return np.clip(c, 0, 1)

def img_clock_glass(n=1024):
    """RGBA for the domed glass: near clear, dust and grime toward the rim, a smudge, one hairline crack
    from the rim at about 4 o'clock. Alpha = opacity."""
    cx = cy = n / 2; R = n / 2
    yy, xx = np.mgrid[0:n, 0:n]; d = np.hypot(xx - cx, yy - cy) / R
    c = np.ones((n, n, 3)) * np.array([.86, .88, .86]); alpha = np.ones((n, n)) * .05
    dirt = sm(fnoise(n, n, 1.5, 611), .35, .9); rim = sm(d, .76, .99)
    alpha += rim * (.16 + .26 * dirt) + dirt * .05
    k = (rim * .55 + dirt * .2)[..., None]; c = c * (1 - k) + k * np.array([.42, .38, .30])
    smg = sm(1 - np.hypot(xx - n * .36, (yy - n * .64) * 1.4) / (n * .12), 0, 1) * sm(fnoise(n, n, .9, 612), .4, .7)
    alpha += smg * .12
    a = np.zeros((n, n)); glint = np.zeros((n, n)); r2 = np.random.default_rng(613)
    an = math.radians(120); x, y = cx + math.sin(an) * R * .985, cy - math.cos(an) * R * .985
    head = math.atan2(cy - y, cx - x) + .25; pts = [(x, y)]
    for s in range(16):
        head += r2.normal(0, .14); L = r2.uniform(12, 22)
        x, y = x + math.cos(head) * L, y + math.sin(head) * L; pts.append((x, y))
    for p0, p1 in zip(pts, pts[1:]): draw_line(a, p0, p1, 1.3); draw_line(glint, p0, p1, 4.0, .35)
    bx, by = pts[7]; head2 = head - 1.1
    for s in range(5):
        head2 += r2.normal(0, .2); nx, ny = bx + math.cos(head2) * 14, by + math.sin(head2) * 14
        draw_line(a, (bx, by), (nx, ny), 1.0); bx, by = nx, ny
    cr = np.maximum(a, glint * .5)
    c = c * (1 - cr[..., None]) + cr[..., None] * .97; alpha = np.maximum(alpha, a * .6 + glint * .18)
    return np.concatenate([np.clip(c, 0, 1), np.clip(alpha, 0, 1)[..., None]], -1)

def img_dial(kind):
    n = 384; cx = cy = n / 2; R = n / 2
    c = np.ones((n, n, 3)) * np.array([.9, .88, .8]); c *= (.94 + .06 * fnoise(n, n, 1.4, 621 if kind == 'oil' else 622))[..., None]
    a = np.zeros((n, n)); ring(a, cx, cy, R * .93, 4)
    if kind == 'oil':
        a0, a1, ticks = -100, 100, 9; labels = [('LOW', -100), ('15°C', 0), ('HIGH', 100)]; title = 'OIL LEVEL'; needle = -22; redmax = None
    else:
        a0, a1, ticks = -135, 135, 13; labels = [(str(v), -135 + v * 2.25) for v in range(0, 121, 20)]; title = 'OIL TEMP °C'; needle = -135 + 38 * 2.25; redmax = -135 + 86 * 2.25
    for k in range(ticks):
        an = math.radians(a0 + (a1 - a0) * k / (ticks - 1)); big = k % 2 == 0; r0 = R * (.72 if big else .78)
        draw_line(a, (cx + math.sin(an) * r0, cy - math.cos(an) * r0), (cx + math.sin(an) * R * .86, cy - math.cos(an) * R * .86), 5 if big else 2.5)
    items = [(t, cx + math.sin(math.radians(an)) * R * .55, cy - math.cos(math.radians(an)) * R * .55, 30 if kind == 'oil' else 25, FONTB, 0, 0, 'CENTER') for t, an in labels]
    items.append((title, cx, cy + R * .5, 26, FONTB, 0, 0, 'CENTER'))
    a = np.maximum(a, text_raster(n, n, items)); c = ink(c, a, (.05, .05, .05), .95)
    if redmax is not None:
        red = np.zeros((n, n)); m = math.radians(redmax)
        draw_line(red, (cx, cy), (cx + math.sin(m) * R * .8, cy - math.cos(m) * R * .8), 6); c = ink(c, red, (.6, .06, .04), 1)
    nd = np.zeros((n, n)); m = math.radians(needle)
    draw_line(nd, (cx - math.sin(m) * R * .15, cy + math.cos(m) * R * .15), (cx + math.sin(m) * R * .82, cy - math.cos(m) * R * .82), 8)
    disc(nd, cx, cy, R * .07); c = ink(c, nd, (.04, .04, .04), 1)
    yy, xx = np.mgrid[0:n, 0:n]; d = np.hypot(xx - cx, yy - cy) / R
    c = c * (1 - sm(d, .45, 1.0)[..., None] * np.array([.1, .18, .34]))
    fog = sm(fnoise(n, n, 1.2, 623), .55, .9) * .25; c = c * (1 - fog[..., None]) + fog[..., None] * np.array([.55, .52, .45])
    return np.clip(c, 0, 1)

def img_danger():
    W, H = 600, 420
    c = np.ones((H, W, 3)) * np.array([.92, .91, .86]); c *= (.96 + .04 * fnoise(H, W, 1.5, 631))[..., None]
    red = text_raster(W, H, [('DANGER', W / 2, 74, 108, FONTB, 0, 0, 'CENTER')])
    blk = text_raster(W, H, [('11,000 VOLTS', W / 2, 362, 66, FONTB, 0, 0, 'CENTER')])
    fill_poly(blk, [(318, 122), (374, 122), (336, 206), (376, 206), (262, 334), (300, 228), (258, 228)])
    c = ink(c, red, (.62, .05, .04), 1); c = ink(c, blk, (.05, .05, .05), 1)
    rs = np.zeros((H, W))
    for (x, y) in ((22, 22), (W - 22, 22), (22, H - 22), (W - 22, H - 22)): disc(rs, x, y, 9)
    yy, xx = np.mgrid[0:H, 0:W]
    halo = np.zeros((H, W)); wob = fnoise(H, W, 1.2, 633)
    for (x, y) in ((22, 22), (W - 22, 22), (22, H - 22), (W - 22, H - 22)):
        d = np.hypot(xx - x + (wob - .5) * 10, np.where(yy < y, yy - y, 0.0))
        halo = np.maximum(halo, sm(11 - d, 0, 6) * sm(y + 120 - yy, 0, 100))
    halo *= sm(fnoise(H, W, .8, 632), .25, .6)
    c = ink(c, halo, (.42, .22, .1), .7); c = ink(c, rs, (.08, .07, .06), 1)
    return np.clip(c, 0, 1)

def img_tapplate():
    n = 256; cx = cy = n / 2
    c = np.ones((n, n, 3)) * np.array([.56, .46, .26]); c *= (.9 + .1 * fnoise(n, n, 1.4, 641))[..., None]
    a = np.zeros((n, n)); ring(a, cx, cy, n * .46, 3)
    items = [(str(k + 1), cx + math.sin(math.radians(-60 + 30 * k)) * n * .36, cy - math.cos(math.radians(-60 + 30 * k)) * n * .36, 26, FONTB, 0, 0, 'CENTER') for k in range(5)]
    items += [('TAP', cx, cy + n * .22, 24, FONTB, 0, 0, 'CENTER'), ('OFF CIRCUIT', cx, cy + n * .33, 14, FONT, 0, 0, 'CENTER')]
    a = np.maximum(a, text_raster(n, n, items)); c = ink(c, a, (.06, .05, .03), .9)
    g = sm(fnoise(n, n, 1.6, 642), .4, .9) * .5; c = c * (1 - g[..., None] * np.array([.5, .55, .6]))
    return np.clip(c, 0, 1)

def img_stencil():
    W, H = 730, 550
    a = text_raster(W, H, [('L.V. CABLE BOX', W / 2, 170, 62, FONTB, 0, 0, 'CENTER'), ('415 VOLTS', W / 2, 282, 88, FONTB, 0, 0, 'CENTER'),
                           ('ISOLATE BEFORE REMOVING COVER', W / 2, 382, 28, FONTB, 0, 0, 'CENTER')])
    for x in range(40, W, 31): a[:, x:x + 2] *= .0 if (x // 31) % 3 == 0 else 1.0      # stencil bridges
    a = a * sm(fnoise(H, W, .55, 651), .12, .42)
    return np.clip(a, 0, 1)

def img_clock_back():
    n = 512; cx = cy = n / 2
    c = np.ones((n, n, 3)) * lin2srgb((.05, .055, .055)); c *= (.9 + .1 * fnoise(n, n, 1.4, 661))[..., None]
    lab = np.zeros((n, n)); lw, lh = 230, 120
    lab[int(cy + 40):int(cy + 40 + lh), int(cx - lw / 2):int(cx + lw / 2)] = 1
    pap = paper(n, n, 662, (.82, .78, .62), .6)
    c = c * (1 - lab[..., None]) + lab[..., None] * pap
    t = text_raster(n, n, [('SLAVE DIAL  No. 214', cx, cy + 66, 17, FONTB, 0, 0, 'CENTER'), ('24 V D.C.   1/2 MIN IMPULSE', cx, cy + 92, 14, FONT, 0, 0, 'CENTER'),
                           ('CROSSLEY & PARR LTD  LEEDS', cx, cy + 118, 13, FONT, 0, 0, 'CENTER'), ('214', cx + 80, cy + 140, 18, FONTN, -6, 0)])
    c = ink(c, t * lab, (.1, .08, .05), .9)
    k = np.zeros((n, n))
    for sx in (-1, 1):
        disc(k, cx + sx * 120, cy - 150, 10); k[int(cy - 150):int(cy - 124), int(cx + sx * 120 - 5):int(cx + sx * 120 + 5)] = 1
    c = ink(c, k, (.01, .01, .01), 1)
    return np.clip(c, 0, 1)

PW, PD, PH = 3.0, 4.2, .12            # plinth, metres (10 x 14 x 0.4 studs)

def img_plinth(W=600, H=840):
    """Stain map over the plinth top. R oil, G rust, B cracks. u: x -1.5..1.5 m, rows: y +2.1 (back) .. -2.1."""
    ppm = W / PW; yy, xx = np.mgrid[0:H, 0:W]
    X = (xx + .5) / ppm - PW / 2; Y = PD / 2 - (yy + .5) / ppm
    oil = np.zeros((H, W)); rust = np.zeros((H, W)); crack = np.zeros((H, W))
    n1 = fnoise(H, W, 1.6, 671); n2 = fnoise(H, W, 2.4, 672)
    dx = np.maximum(np.abs(X) - .98, 0); dy = np.maximum(np.abs(Y) - .93, 0); dd = np.hypot(dx, dy)
    inside = (np.abs(X) < .98) & (np.abs(Y) < .93)
    oil += sm(.20 + .22 * (n1 - .5) - dd, 0, .16) * (~inside) * .5 + inside * .35
    pd = np.hypot(X - .42, (Y + 1.15) / 1.6) + (n2 - .5) * .25
    oil += sm(.34 - pd, 0, .12) * .95
    rad = sm(.06 - np.maximum(np.abs(np.abs(X) - 1.19) - .2, 0), 0, .05) * sm(.06 - np.maximum(np.abs(Y) - .74, 0), 0, .05)
    oil += rad * sm(fnoise(H, W, .8, 673), .4, .65) * .85
    for gx in (-.40, -.20, .0): oil += sm(.08 - np.hypot(X - gx, (Y + 1.04) * .8), 0, .06) * .6
    oil += sm(Y, -1.86, -2.0) * sm(.5 - np.abs(X - .3), 0, .4) * sm(n1, .3, .6) * .7
    for (bx, by) in [(sx * .645, sy * .92) for sx in (-1, 1) for sy in (-1, 1)] + [(-.82, -1.27)]:
        rust += sm(.10 - (np.hypot(X - bx, Y - by) + (n2 - .5) * .06), 0, .08)
    r = np.random.default_rng(674)
    for (x0, y0, an) in ((-1.45, .6, .1), (1.45, -1.4, math.pi + .3), (.3, 2.05, -math.pi / 2 - .2), (-1.2, -2.05, math.pi / 2 - .4), (1.42, 1.3, math.pi - .2)):
        x, y = x0, y0
        for s in range(16):
            an += r.normal(0, .35); L = r.uniform(.04, .1); nx, ny = x + math.cos(an) * L, y + math.sin(an) * L
            draw_line(crack, ((x + PW / 2) * ppm, (PD / 2 - y) * ppm), ((nx + PW / 2) * ppm, (PD / 2 - ny) * ppm), 1.5)
            x, y = nx, ny
            if abs(x) < 1.0 and abs(y) < .95: break
    out = np.stack([np.clip(oil, 0, 1), np.clip(rust, 0, 1), crack], -1)
    out[:4] = 0; out[-4:] = 0; out[:, :4] = 0; out[:, -4:] = 0
    return out

# ====================================================================== KIT A: surfaces
def dust(nb, col, rr, met, h, amt=.6, up=.45, tone=(.30, .28, .25)):
    """Dust on faces that look up (shading normal z)."""
    nz = nb.nrm()[2]
    m = nb.mul(nb.smooth(nz, up, .95), nb.smooth(nb.noise(14, 6, .6, seed=8.1), .2, .62, .25, 1.0))
    m = nb.mul(m, amt)
    col = nb.mixc(m, col, tone); rr = nb.mixf(m, rr, .96); met = nb.mixf(m, met, 0.0)
    return col, rr, met, nb.add(h, nb.mul(m, .02))

def tankpaint(nb, base=TANKG, dust_amt=.7, weep=None, **kw):
    """Stove-enamelled tank steel: paint() chips/rust/grime, dust on top faces, oil weeps below a gasket line."""
    col, rr, met, h = paint(nb, base, **kw)
    if weep:
        ztop, zbot, amt = weep; z = nb.xyz()[2]
        sn = nb.noise(7, 5, .6, stretch=(1, 1, .06), seed=3.9)
        place = nb.smooth(nb.noise(1.6, 3, .5, seed=1.7), .48, .6)
        band = nb.mul(nb.smooth(z, zbot, ztop - .03), nb.smooth(z, ztop + .004, ztop - .004))
        m = nb.mul(nb.mul(nb.smooth(sn, .55, .78), place), nb.mul(band, amt))
        col = nb.mixc(m, col, (.03, .022, .012)); rr = nb.mixf(m, rr, .22); met = nb.mixf(m, met, 0.0)
    return dust(nb, col, rr, met, h, dust_amt)

def oilrun(nb, sub_fn, sub_kw, strength=1.0, tone=(.025, .018, .01)):
    """An oil weep decal: same substrate as the face below, a glossy dark run from the top (Design v = 1)."""
    col, rr, met, h = sub_fn(nb, **sub_kw)
    u, v, _ = nb.duv(); dv = nb.n('ShaderNodeUVMap', 'UV', _uv_map='Design')
    nw = nb.noise(14, 4, .6, vec=dv, seed=1.0)
    cu = nb.math('ABSOLUTE', nb.sub(nb.add(u, nb.mul(nb.sub(nw, .5), .3)), .5))
    width = nb.add(.10, nb.mul(v, .32))
    m = nb.mul(nb.smooth(cu, width, nb.mul(width, .3)), nb.mul(nb.smooth(v, 0.0, .8), nb.smooth(v, 1.0, .95)))
    m = nb.mul(m, nb.add(.6, nb.mul(nb.noise(30, 5, .7, vec=dv, stretch=(1, .1, 1), seed=2.0), .6)))
    m = nb.math('MINIMUM', nb.mul(m, strength), 1.0)
    edge = nb.mul(nb.mul(nb.smooth(cu, nb.mul(width, 1.3), width), nb.smooth(v, .05, .5)), nb.sub(1.0, m))
    col = nb.mixc(nb.mul(edge, .4), col, (.16, .13, .09))
    col = nb.mixc(m, col, tone); rr = nb.mixf(m, rr, .2); met = nb.mixf(m, met, 0.0)
    return col, rr, met, nb.add(h, nb.mul(m, .01))

def oilpool(nb, sub_fn, sub_kw, strength=1.0):
    """A round oil stain decal on a horizontal face (Design UV 0..1 across the decal)."""
    col, rr, met, h = sub_fn(nb, **sub_kw)
    u, v, _ = nb.duv(); du = nb.sub(u, .5); dv_ = nb.sub(v, .5)
    d = nb.mul(nb.math('SQRT', nb.add(nb.mul(du, du), nb.mul(dv_, dv_))), 2.0)
    d = nb.add(d, nb.mul(nb.sub(nb.noise(6, 4, .6, vec=nb.n('ShaderNodeUVMap', 'UV', _uv_map='Design'), seed=4.0), .5), .5))
    m = nb.mul(nb.smooth(d, .95, .55), strength)
    tide = nb.mul(nb.smooth(nb.math('ABSOLUTE', nb.sub(d, .9)), .08, 0.0), .5)
    col = nb.mixc(m, col, (.03, .022, .013)); col = nb.mixc(tide, col, (.12, .09, .05))
    return col, nb.mixf(m, rr, .18), nb.mixf(m, met, 0.0), h

def porcelain(nb):
    """Brown glazed porcelain: glossy chocolate glaze, paler on the shed rims, chips to white body, dust on sheds."""
    n1 = nb.noise(8, 6, .6); n2 = nb.noise(50, 4, .6, seed=2)
    col = nb.mixc(n1, (.07, .021, .008), (.115, .038, .014))
    e = nb.edge(.004, .02, .2)
    col = nb.mixc(nb.mul(e, .3), col, (.17, .07, .03))
    chip = nb.smooth(nb.add(nb.mul(e, .55), nb.mul(nb.sub(nb.noise(30, 8, .7, seed=5.2), .5), 1.4)), .93, .97)
    col = nb.mixc(chip, col, (.68, .64, .56))
    rr = nb.mixf(chip, nb.add(.1, nb.mul(n2, .08)), .8)
    ao = nb.ao(.03); g = nb.mul(nb.sub(1.0, ao), .8)
    col = nb.mixc(g, col, (.025, .018, .012)); rr = nb.mixf(g, rr, .6)
    return dust(nb, col, rr, 0.0, nb.mul(chip, -.15), .3, .6)

def concrete(nb, stain=None, base=(.075, .072, .066), wear=.8):
    n1 = nb.noise(2.2, 6, .65); n2 = nb.noise(16, 6, .62, seed=1.3); n3 = nb.noise(70, 3, .5, seed=2.9)
    col = nb.mixc(n1, [c * .78 for c in base], [c * 1.2 for c in base])
    col = nb.mixc(nb.smooth(n2, .35, .8, 0, .45), col, [c * .72 for c in base])
    col = nb.mixc(nb.smooth(n3, .3, .7, 0, .25), col, [c * 1.25 for c in base])
    agg = nb.n('ShaderNodeSeparateColor', 0, Color=nb.vor(60, 'F1', 'Color'))
    aggc = nb.mixc(agg, (.15, .14, .12), (.30, .28, .25))
    e = nb.edge(.02, .02, .25)
    exp_ = nb.smooth(nb.add(nb.mul(e, wear), nb.mul(nb.sub(nb.noise(9, 8, .7, seed=4.2, dist=.4), .5), .9)), .55, .7)
    col = nb.mixc(nb.mul(exp_, .85), col, aggc)
    pits = nb.mul(nb.smooth(nb.vor(260, 'F1', 'Distance'), .09, .03), nb.smooth(nb.noise(6, 4, .6, seed=6.1), .45, .7))
    col = nb.mixc(nb.mul(pits, .8), col, (.03, .03, .028))
    rr = nb.add(.88, nb.mul(nb.sub(n2, .5), .1))
    h = nb.add(nb.mul(pits, -.25), nb.add(nb.mul(exp_, -.35), nb.mul(n3, .06)))
    if stain is not None:
        s = nb.n('ShaderNodeSeparateColor', None, Color=nb.img(stain))
        oil, rust, crack = s.outputs[0], s.outputs[1], s.outputs[2]
        col = nb.mixc(nb.mul(oil, .92), col, (.02, .018, .015)); rr = nb.mixf(oil, rr, .32)
        halo = nb.mul(nb.smooth(oil, .02, .25), nb.smooth(oil, .5, .25))
        col = nb.mixc(nb.mul(halo, .35), col, (.05, .045, .035))
        col = nb.mixc(nb.mul(rust, .8), col, (.22, .1, .04))
        col = nb.mixc(crack, col, (.015, .015, .015)); h = nb.add(h, nb.mul(crack, -.4))
    ao = nb.ao(.08); g = nb.mul(nb.sub(1.0, ao), .9)
    col = nb.mixc(g, col, (.04, .037, .03)); rr = nb.mixf(g, rr, .95)
    return dust(nb, col, rr, 0.0, h, .12, .7, (.2, .19, .17))

def silica(nb):
    """Breather jar: glass over silica gel, spent (pink) from the bottom where the air comes in, blue above."""
    z = nb.xyz()[2]
    gran = nb.smooth(nb.vor(700, 'F1', 'Distance'), .45, .1)
    spent = nb.smooth(z, nb.add(.99, nb.mul(nb.noise(30, 3, .5, seed=2.2), .04)), .955)
    col = nb.mixc(spent, (.03, .07, .32), (.5, .22, .27))
    col = nb.mixc(nb.mul(nb.sub(1.0, gran), .5), col, (.01, .01, .02))
    ao = nb.ao(.02); col = nb.mixc(nb.mul(nb.sub(1.0, ao), .7), col, (.05, .04, .03))
    col = nb.mixc(nb.smooth(nb.noise(5, 4, .6, seed=7), .5, .8, 0, .4), col, (.3, .28, .22))
    return col, .1, 0.0, nb.mul(gran, .08)

def platesurf(nb, im, mask):
    col = nb.img(im); s = nb.n('ShaderNodeSeparateColor', None, Color=nb.img(mask))
    ik, spr, st = s.outputs[0], s.outputs[1], s.outputs[2]
    n = nb.noise(40, 4, .6, seed=3.3)
    met = nb.mul(nb.mul(nb.sub(1.0, ik), nb.sub(1.0, spr)), .85)
    rr = nb.add(.36, nb.mul(n, .1)); rr = nb.mixf(ik, rr, .55); rr = nb.mixf(spr, rr, .5); rr = nb.mixf(st, rr, .7)
    ao = nb.ao(.02); col = nb.mixc(nb.mul(nb.sub(1.0, ao), .6), col, (.05, .045, .035))
    h = nb.add(nb.add(nb.mul(ik, -.03), nb.mul(st, -.06)), nb.mul(spr, .015))
    return col, rr, met, h

def enamelsign(nb, im, chips=.7):
    base = nb.img(im); n = nb.noise(5, 6, .6); e = nb.edge(.004, .02, .2)
    w = nb.add(nb.mul(e, chips * 1.3), nb.mul(nb.sub(nb.noise(16, 10, .75, seed=3.2, dist=.4), .5), 1.2))
    chip = nb.smooth(w, .62, .66); ringm = nb.sub(nb.smooth(w, .5, .62), chip)
    col = nb.mixc(nb.math('MAXIMUM', ringm, 0.0), base, (.45, .25, .12)); col = nb.mixc(chip, col, (.06, .06, .06))
    craze = nb.mul(nb.smooth(nb.vor(90, 'DISTANCE_TO_EDGE', 'Distance'), .012, .0), .25)
    col = nb.mixc(craze, col, (.25, .2, .14))
    ao = nb.ao(.04); col = nb.mixc(nb.mul(nb.sub(1.0, ao), .7), col, (.1, .09, .07))
    return col, nb.mixf(chip, nb.add(.15, nb.mul(n, .1)), .75), 0.0, nb.add(nb.mul(chip, -.15), nb.mul(craze, -.05))

def stencilpaint(nb, im, kw):
    col, rr, met, h = tankpaint(nb, **kw)
    a = nb.n('ShaderNodeSeparateColor', 0, Color=nb.img(im))
    col = nb.mixc(nb.mul(a, .9), col, (.72, .70, .62)); rr = nb.mixf(a, rr, .65)
    return col, rr, met, nb.add(h, nb.mul(a, .01))

def casepaint(nb, base=(.05, .055, .055)):
    """Stove-enamelled spun-steel clock case: spinning rings under the paint, chips to steel, dust on top."""
    col, rr, met, h = paint(nb, base, under=(.3, .28, .25), bare=(.45, .45, .44), rough=.32, chips=.45, rust=.35, fine=.15, gloss_wear=.3)
    w = nb.n('ShaderNodeTexWave', 'Fac', Vector=nb.co(), Scale=600, Distortion=.5, Detail=2, _wave_type='RINGS', _rings_direction='Y')
    return dust(nb, col, rr, met, nb.add(h, nb.mul(w, .012)), .55, .5)

def copper(nb):
    col, rr, met, h = metal(nb, (.55, .30, .17), rough=.45, tarnish=.9, grime=.6)
    v = nb.smooth(nb.noise(22, 8, .7, seed=7.3), .6, .72)
    return nb.mixc(v, col, (.2, .33, .26)), nb.mixf(v, rr, .85), nb.mixf(v, met, 0.0), nb.add(h, nb.mul(v, .02))

def cable(nb): return dust(nb, *rubber(nb, (.035, .033, .03)), .6, .4)
def metald(nb, **kw): return dust(nb, *metal(nb, **kw), .5, .45)

SURF_W = {'RatingPlate': 8.0, 'DangerSign': 2.2, 'OilGauge': 5.0, 'TempGauge': 5.0, 'TapPlate': 3.0, 'CBStencil': 1.3,
          'RadPaint': .7, 'Skid': .6, 'ClockFace': 1.6, 'Void': .3, 'Grating': .7}

def SURF():
    tk = dict(base=TANKG, chips=.45, rust=.3, hand=(.72, 1.12, .5), dirt_z=.13, streak=.22, dust_amt=.45, weep=(1.535, .95, .55))
    rk = dict(base=TANKG, chips=.5, rust=.45, dirt_z=.24, streak=.3, dust_amt=.55)
    return {
        'TankPaint':   (tankpaint, tk),
        'RadPaint':    (tankpaint, rk),
        'Skid':        (tankpaint, dict(base=(.07, .08, .07), under=(.3, .14, .06), chips=.85, rust=.95, dirt_z=0.0, dust_amt=.5)),
        'BoltPaint':   (tankpaint, dict(base=TANKG, chips=1.0, rust=.9, dust_amt=.4)),
        'ValveRed':    (tankpaint, dict(base=(.30, .035, .025), under=(.25, .22, .2), chips=.75, rust=.45, dust_amt=.5)),
        'FrameSteel':  (tankpaint, dict(base=(.09, .095, .09), chips=.8, rust=.8, dirt_z=0.0, dust_amt=.6)),
        'Gasket':      (rubber, dict(base=(.05, .035, .022))),
        'Bakelite':    (rubber, dict(base=(.04, .03, .025))),
        'Porcelain':   (porcelain, {}),
        'BushCap':     (metald, dict(base=(.52, .40, .2), rough=.4, tarnish=.95, grime=.8)),
        'Copper':      (copper, {}),
        'Steel':       (metal, dict(base=(.50, .51, .52), rough=.4, tarnish=.6, rust=.35)),
        'Rust':        (paint, dict(base=(.33, .16, .07), under=(.2, .1, .05), chips=.2, rust=1.0)),
        'Grating':     (paint, dict(base=(.2, .1, .05), under=(.15, .08, .04), chips=.3, rust=1.0, dirt_z=0.0)),
        'SilicaJar':   (silica, {}),
        'GlassDark':   (flat, dict(c=(.02, .025, .024), rough=.08)),
        'Void':        (flat, dict(c=(.006, .006, .006), rough=1.0)),
        'OilGauge':    (imagesurf, dict(im=IM['oilgauge'], rough=.35, grime=.4)),
        'TempGauge':   (imagesurf, dict(im=IM['tempgauge'], rough=.35, grime=.4)),
        'TapPlate':    (imagesurf, dict(im=IM['tapplate'], rough=.4, grime=.6)),
        'RatingPlate': (platesurf, dict(im=IM['plate'], mask=IM['platemask'])),
        'PlateEdge':   (metal, dict(base=(.6, .61, .6), rough=.45, tarnish=.6, grime=.7)),
        'DangerSign':  (enamelsign, dict(im=IM['danger'])),
        'CableBlack':  (cable, {}),
        'CBStencil':   (stencilpaint, dict(im=IM['stencil'], kw=tk)),
        'OilRunTank':  (oilrun, dict(sub_fn=tankpaint, sub_kw=tk)),
        'OilRunRad':   (oilrun, dict(sub_fn=tankpaint, sub_kw=rk)),
        'OilPool':     (oilpool, dict(sub_fn=tankpaint, sub_kw=tk)),
        'RustRunTank': (rundecal, dict(sub_fn=tankpaint, sub_kw=tk, strength=.8)),
        'Concrete':    (concrete, dict(stain=IM['plinth'])),
        'Kerb':        (concrete, dict(base=(.09, .087, .08), wear=1.0)),
        'CaseEnamel':  (casepaint, {}),
        'CaseBack':    (imagesurf, dict(im=IM['clockback'], rough=.5, grime=.3)),
        'BezelChrome': (metal, dict(base=(.78, .78, .80), rough=.16, tarnish=.75, pit=.55, rust=.12, grime=.7)),
        'ClockFace':   (imagesurf, dict(im=IM['face'], rough=.55, grime=.45)),
        'HandBlack':   (paint, dict(base=(.018, .018, .018), chips=.1, rust=.25, rough=.42, fine=.1)),
        'HandRed':     (paint, dict(base=(.42, .035, .02), chips=.1, rust=.1, rough=.4, fine=.1)),
        'ConduitGalv': (metald, dict(base=(.46, .48, .49), rough=.55, tarnish=.85, rust=.25, grime=.7)),
    }

# ====================================================================== KIT A: shape helpers
def fillet(pts, r, n=4):
    """Round every interior corner of a polyline (quadratic Bezier through the corner)."""
    P = [Vector(p) for p in pts]; out = [P[0]]
    for i in range(1, len(P) - 1):
        a, b, c = P[i - 1], P[i], P[i + 1]
        d1 = a - b; d2 = c - b; L1, L2 = d1.length, d2.length
        d1.normalize(); d2.normalize()
        ang = d1.angle(d2)
        if ang > math.pi - 1e-3: out.append(b); continue
        t = min(r / math.tan(ang / 2), L1 * .45, L2 * .45)
        p1 = b + d1 * t; p2 = b + d2 * t
        for k in range(n + 1):
            s = k / n; out.append(p1 * (1 - s) ** 2 + b * 2 * s * (1 - s) + p2 * s * s)
    out.append(P[-1]); return out

def loft(p, surf, rings, design=None):
    """Quads between consecutive closed rings (equal point counts). Rings counter-clockwise seen from the
    direction of travel's end give outward normals."""
    b = p.bm(); vr = [[b.verts.new(Vector(v)) for v in rg] for rg in rings]
    faces = []; k = len(rings[0])
    for A, B in zip(vr, vr[1:]):
        for j in range(k):
            j2 = (j + 1) % k; faces.append(b.faces.new((A[j], A[j2], B[j2], B[j])))
    for f in faces: f.smooth = True
    b.normal_update(); p._finish_faces(faces, surf, design); return faces

def gdisc(p, surf, r, c, nrm, up=(0, 0, 1), seg=32):
    """One flat n-gon facing nrm; Design UV 0..1 across it, image top = 'up', image right = viewer's right."""
    b = p.bm(); n = Vector(nrm).normalized(); d = -n
    right = d.cross(Vector(up)).normalized(); upv = right.cross(d).normalized(); c = Vector(c)
    vs = [b.verts.new(c + (right * math.cos(TAU * k / seg) + upv * math.sin(TAU * k / seg)) * r) for k in range(seg)]
    f = b.faces.new(vs); f.smooth = False; b.normal_update()
    p._finish_faces([f], surf, lambda co: (.5 + (co - c).dot(right) / (2 * r), .5 + (co - c).dot(upv) / (2 * r)))
    return [f]

def lug(p, surf, center, R, hb, rh, t, n=20):
    """Lifting lug: plate in the XZ plane (thickness along Y) with a rounded top round a hole of radius rh,
    straight sides down hb below the hole centre."""
    b = p.bm(); po = []; pi_ = []
    for k in range(n):
        th = k / n * TAU; c, s = math.cos(th), math.sin(th)
        ro = R if s >= 0 else min(R / max(abs(c), 1e-6), hb / max(abs(s), 1e-6))
        po.append((c * ro, s * ro)); pi_.append((c * rh, s * rh))
    cx, cy, cz = center
    F = [b.verts.new((cx + x, cy - t / 2, cz + z)) for x, z in po]; Bk = [b.verts.new((cx + x, cy + t / 2, cz + z)) for x, z in po]
    Fi = [b.verts.new((cx + x, cy - t / 2, cz + z)) for x, z in pi_]; Bi = [b.verts.new((cx + x, cy + t / 2, cz + z)) for x, z in pi_]
    faces = []; walls = []
    for k in range(n):
        j = (k + 1) % n
        faces.append(b.faces.new((F[k], F[j], Fi[j], Fi[k]))); faces.append(b.faces.new((Bk[j], Bk[k], Bi[k], Bi[j])))
        w1 = b.faces.new((F[j], F[k], Bk[k], Bk[j])); w2 = b.faces.new((Fi[k], Fi[j], Bi[j], Bi[k])); walls += [w1, w2]
    for f in faces: f.smooth = False
    for f in walls: f.smooth = True
    b.normal_update(); p._finish_faces(faces + walls, surf); return faces + walls

FACE_ROT = {'-Y': (0, 0, 0), '+Y': (0, 0, math.pi), '+X': (0, 0, math.pi / 2), '-X': (0, 0, -math.pi / 2)}
def runs(p, surf, pts, face='-Y', w=.02, h=.12, off=.001, seed=0):
    """Run decals hanging below points on a vertical face (face = which way the face looks)."""
    for i, (x, y, z) in enumerate(pts):
        rr = random.Random(seed * 97 + i * 31 + int(abs(x) * 1000 + abs(y) * 333))
        hh = h * rr.uniform(.65, 1.3); ww = w * rr.uniform(.8, 1.3)
        p.decal(surf, ww, hh, (x, y, z - hh / 2 + .004), rot=FACE_ROT[face], off=off)

def pool(p, surf, x, y, z, w, d=None, off=.0008):
    p.decal(surf, w, d or w, (x, y, z), rot=(-math.pi / 2, 0, 0), off=off)

def hexbolt(p, surf, pos, normal, r=.012, h=.01, stud=0.0):
    """Cheap bolt head (6 sides, no bevel) standing on a face, optional stud end."""
    nrm = Vector(normal).normalized(); q = Vector((0, 0, 1)).rotation_difference(nrm).to_matrix().to_4x4(); P = Vector(pos)
    p.cyl(surf, r, h, P + nrm * h / 2, rot=q, seg=6, bevel=0)
    if stud: p.cyl(surf, r * .55, stud, P + nrm * (h + stud / 2), rot=q, seg=5, bevel=0)

# ---- lighter primitives for this kit (tri budget 20k per prop): one-step box chamfers by default, 8-sided screws
_box0 = Prop.box
def _box1(self, surf, size, pos, rot=(0, 0, 0), bevel=.004, seg=1, **k): return _box0(self, surf, size, pos, rot, bevel, seg, **k)
Prop.box = _box1
def _screw8(self, surf, pos, normal, r=.005):
    nrm = Vector(normal).normalized(); q = Vector((0, 0, 1)).rotation_difference(nrm).to_matrix().to_4x4()
    self.lathe(surf, [(r, 0), (r * .98, r * .25), (r * .75, r * .45), (0, r * .5)], Vector(pos), rot=q, seg=8)
Prop.screw = _screw8

# ====================================================================== KIT A: PROP 1, transformer tank (metres; origin bottom centre on the plinth top; front -Y)
TX, TY = .95, .90                  # body half width (X), half depth (Y)
TZ0, TZ1 = .13, 1.535              # body bottom, flange bottom
ZC = 1.587                         # top of the cover
HV_X, HV_Y = (-.6, 0.0, .6), -.36  # HV bushings: old cable drops at Roblox x -2/0/2, z -1.2 studs
CY_, CZ_, CR_, CL_ = .50, 2.21, .19, .62   # conservator centre y, z, radius, half shell length

def transformer_tank():
    p = Prop('TransformerTank', 'floor', 1.0)
    # ---- base: two channel skids along Y (C opening outward), base plate, holding-down nuts
    for sx in (-1, 1):
        C = [(-.025, 0), (.025, 0), (.025, .009), (-.016, .009), (-.016, .091), (.025, .091), (.025, .10), (-.025, .10)]
        C = [(sx * x, z) for x, z in C]
        p.sweep('Skid', [(sx * .62, -.97, 0), (sx * .62, .97, 0)], prof=prof_xz_alongY(chamfer(C, .002)), caps=True, ref=(0, 0, 1))
        for sy in (-1, 1):
            hexbolt(p, 'Rust', (sx * .628, sy * .92, .009), (0, 0, 1), r=.012, h=.011)
            p.cyl('Rust', .0075, .03, (sx * .628, sy * .92, .03), seg=8, bevel=0)
    path = [(-.3, -TY, .10), (TX, -TY, .10), (TX, TY, .10), (-TX, TY, .10), (-TX, -TY, .10), (-.6, -TY, .10)]
    p.sweep('TankPaint', path, prof=chamfer([(-.03, 0), (.03, 0), (.03, -.03), (-.03, -.03)], .004), closed=True, miter=True, ref=(0, 0, 1))
    # ---- body, flange ring, gasket, cover
    p.box('TankPaint', (2 * TX, 2 * TY, TZ1 - TZ0), (0, 0, (TZ0 + TZ1) / 2), bevel=.02, seg=2, cull=((0, 0, 1), (0, 0, -1)))
    path = [(-.3, -TY, TZ1), (TX, -TY, TZ1), (TX, TY, TZ1), (-TX, TY, TZ1), (-TX, -TY, TZ1), (-.6, -TY, TZ1)]
    p.sweep('TankPaint', path, prof=chamfer([(-.006, 0), (.035, 0), (.035, -.025), (-.006, -.025)], .003), closed=True, miter=True, ref=(0, 0, 1))
    p.box('Gasket', (2 * TX + .064, 2 * TY + .064, .005), (0, 0, TZ1 + .0275), bevel=.0015)
    p.box('TankPaint', (2 * TX + .07, 2 * TY + .07, .022), (0, 0, ZC - .011), bevel=.006, seg=2, cull=((0, 0, -1),))
    bolts = [(x, sy * (TY + .018)) for x in np.linspace(-TX + .06, TX - .06, 10) for sy in (-1, 1)]
    bolts += [(sx * (TX + .018), y) for y in np.linspace(-TY + .12, TY - .12, 8) for sx in (-1, 1)]
    for (x, y) in bolts: hexbolt(p, 'BoltPaint', (x, y, ZC), (0, 0, 1), r=.013, h=.011)
    # ---- welded stiffeners front and back, weld beads, back rib
    for sy in (-1, 1):
        for x in (-.62, .62):
            p.box('TankPaint', (.06, .045, TZ1 - TZ0 - .05), (x, sy * (TY + .0225), (TZ0 + TZ1) / 2 - .01), bevel=.005)
            for dx in (-.031, .031):
                p.sweep('TankPaint', [(x + dx, sy * (TY + .003), TZ0 + .03), (x + dx, sy * (TY + .003), TZ1 - .04)], .0045, seg=5)
    p.box('TankPaint', (1.18, .04, .05), (0, TY + .02, .85), bevel=.005)
    # ---- lifting lugs on the side walls, by the corners
    for sx in (-1, 1):
        for sy in (-1, 1):
            lug(p, 'TankPaint', (sx * (TX + .05), sy * .835, 1.47), .05, .09, .021, .025, n=14)
    # ---- radiator banks: top and bottom headers, 12 pressed-steel elements per side, flanged valves at y = 0
    yk = [s * (.12 + .12 * k) for s in (-1, 1) for k in range(6)]
    xa, xb = 1.005, 1.385
    for sx in (-1, 1):
        xh = sx * 1.065
        for zh in (.27, 1.40):
            p.cyl('RadPaint', .042, 1.50, (xh, 0, zh), axis='Y', seg=12, bevel=0)
            for sy in (-1, 1):
                p.lathe('RadPaint', [(.042, 0), (.034, .016), (.016, .026), (0, .028)], (xh, sy * .75, zh), rot=(-sy * math.pi / 2, 0, 0), seg=12)
            p.cyl('RadPaint', .034, .115, (sx * (TX + .057), 0, zh), axis='X', seg=12, bevel=0)
            for xo in (.022, .044):
                p.cyl('RadPaint', .06, .014, (sx * (TX + xo), 0, zh), axis='X', seg=16, bevel=0)
            p.cyl('Gasket', .056, .008, (sx * (TX + .033), 0, zh), axis='X', seg=12, bevel=0)
            for k in range(4):
                a = (k + .5) / 4 * TAU
                hexbolt(p, 'BoltPaint', (sx * (TX + .051), math.sin(a) * .047, zh + math.cos(a) * .047), (sx, 0, 0), r=.009, h=.008)
            p.cyl('Steel', .007, .05, (sx * (TX + .033), 0, zh + .082), seg=8, bevel=0)                    # valve spindle
            p.box('ValveRed', (.012, .085, .007), (sx * (TX + .033), .03, zh + .11), bevel=.002)            # lever, open
        for y0 in yk:
            rings = []
            def section(xlo, xhi, th, z):
                pts = []
                for i in range(5):
                    x = xlo + (xhi - xlo) * i / 4
                    fl = .5 * (1 - math.cos(TAU * 2 * i / 4)) if 0 < i < 4 else 0
                    pts.append((x, y0 + th - th * .3 * fl, z))
                pts += [(xhi + .002, y0 + th * .18, z), (xhi + .009, y0 + th * .18, z), (xhi + .009, y0 - th * .18, z), (xhi + .002, y0 - th * .18, z)]
                for i in range(4, -1, -1):
                    x = xlo + (xhi - xlo) * i / 4
                    fl = .5 * (1 - math.cos(TAU * 2 * i / 4)) if 0 < i < 4 else 0
                    pts.append((x, y0 - th + th * .3 * fl, z))
                pts.append((xlo - th * .8, y0, z))
                pts = [(sx * x, y, z_) for x, y, z_ in pts]
                ar = sum(pts[i][0] * pts[(i + 1) % len(pts)][1] - pts[(i + 1) % len(pts)][0] * pts[i][1] for i in range(len(pts)))
                return pts[::-1] if ar < 0 else pts
            for (xlo, xhi, th, z) in ((1.04, 1.09, .009, .27), (xa, xb, .015, .335), (xa, xb, .015, 1.335), (1.04, 1.09, .009, 1.40)):
                rings.append(section(xlo, xhi, th, z))
            loft(p, 'RadPaint', rings)
    # ---- HV bushings: turret, bolted flange, bronze clamp ring, brown porcelain with 6 tapering sheds, terminal
    for x in HV_X:
        y = HV_Y
        p.cyl('TankPaint', .085, .10, (x, y, ZC + .05), seg=16, bevel=0)
        p.cyl('TankPaint', .112, .018, (x, y, ZC + .109), seg=16, bevel=0)
        for k in range(6):
            a = k / 6 * TAU + .5; hexbolt(p, 'BoltPaint', (x + math.cos(a) * .097, y + math.sin(a) * .097, ZC + .118), (0, 0, 1), r=.009, h=.008)
        p.cyl('BushCap', .066, .026, (x, y, ZC + .131), seg=16, bevel=0)
        z0 = ZC + .144; prof = [(.05, z0 - .01), (.048, z0 + .004)]
        for i in range(6):
            f = i / 5; ro = .092 - .026 * f; rc = .040 - .010 * f; zb = z0 + .008 + i * .047
            prof += [(rc, zb), (ro, zb + .010), (ro - .004, zb + .018), (rc + .004, zb + .040)]
        zt = z0 + .008 + 6 * .047; prof += [(.03, zt), (.03, zt + .004)]
        p.lathe('Porcelain', prof, (x, y, 0), seg=12)
        p.cyl('BushCap', .036, .024, (x, y, zt + .012), seg=12, bevel=0)
        p.cyl('BushCap', .013, .04, (x, y, zt + .044), seg=10, bevel=0)
        p.cyl('BushCap', .019, .03, (x, y, 2.115 - .015), seg=12, bevel=0)
        p.cyl('Steel', .006, .05, (x, y, 2.115 - .015), axis='X', seg=6, bevel=0)
        pool(p, 'OilPool', x + .02, y - .03, ZC, .30)
    # ---- LV bushings (3 phases + neutral) along the front of the cover, copper palm terminals
    for i, x in enumerate((-.45, -.15, .15, .45)):
        y = -.72
        p.cyl('TankPaint', .05, .014, (x, y, ZC + .007), seg=12, bevel=0)
        z0 = ZC + .014; prof = [(.03, z0), (.026, z0 + .006)]
        for k in range(3):
            zb = z0 + .006 + k * .03; ro = .05 - .004 * k
            prof += [(.022, zb), (ro, zb + .009), (.024, zb + .027)]
        zt = z0 + .096; prof += [(.02, zt), (.012, zt + .004)]
        p.lathe('Porcelain', prof, (x, y, 0), seg=10)
        p.cyl('BushCap', .009, .07, (x, y, zt + .035), seg=8, bevel=0)
        for zz in (zt + .012, zt + .05): p.cyl('BushCap', .016, .01, (x, y, zz), seg=6, bevel=0)
        p.box('Copper', (.05, .008, .055), (x, y, zt + .085), bevel=.002)
        if i in (1, 3): pool(p, 'OilPool', x, y + .01, ZC, .15)
    # ---- conservator on two saddle brackets, oil gauge, filler, weld seams
    prof = [(0, -CL_ - .07), (.07, -CL_ - .066), (.125, -CL_ - .052), (.165, -CL_ - .03), (CR_, -CL_), (CR_, 0), (CR_, CL_),
            (.165, CL_ + .03), (.125, CL_ + .052), (.07, CL_ + .066), (0, CL_ + .07)]
    p.lathe('TankPaint', prof, (0, CY_, CZ_), axis='X', seg=20)
    for xs in (-CL_, CL_): p.torus('TankPaint', CR_ + .001, .004, (xs, CY_, CZ_), axis='X', seg=20, side=3)
    for xb_ in (-.40, .40):
        p.lathe('TankPaint', [(CR_ - .002, xb_ - .03), (CR_ + .012, xb_ - .03), (CR_ + .012, xb_ + .03), (CR_ - .002, xb_ + .03)], (0, CY_, CZ_), axis='X', seg=12, a0=-1.3, a1=1.3)
        for sy in (-1, 1):
            yl = CY_ + sy * .146; ztop = CZ_ - .122
            p.box('TankPaint', (.045, .045, ztop - ZC), (xb_, yl, (ZC + ztop) / 2), bevel=.004)
            p.box('TankPaint', (.09, .09, .01), (xb_, yl, ZC + .005), bevel=.002)
            hexbolt(p, 'BoltPaint', (xb_ + .03, yl, ZC + .01), (0, 0, 1), r=.008, h=.007)
        p.box('TankPaint', (.03, .29, .012), (xb_, CY_, 1.80), bevel=.002)
    p.cyl('TankPaint', .07, .045, (-CL_ - .095, CY_, CZ_), axis='X', seg=20, bevel=.004)
    p.torus('Steel', .066, .006, (-CL_ - .118, CY_, CZ_), axis='X', seg=20, side=4)
    gdisc(p, 'OilGauge', .062, (-CL_ - .1195, CY_, CZ_), (-1, 0, 0), seg=32)
    p.cyl('TankPaint', .035, .04, (-.35, CY_, CZ_ + CR_ + .012), seg=12, bevel=0)
    p.cyl('BoltPaint', .02, .02, (-.35, CY_, CZ_ + CR_ + .042), seg=6, bevel=0)
    # ---- Buchholz relay in the inclined pipe to the conservator, isolating valve
    BXp = .25
    pts = fillet([(BXp, .10, ZC - .005), (BXp, .10, 1.78), (BXp, .20, 1.81), (BXp, .44, 1.84), (BXp, .50, 1.90), (BXp, .50, CZ_ - CR_ + .02)], .05, 3)
    p.sweep('TankPaint', pts, .026, seg=10, caps=False)
    p.cyl('TankPaint', .05, .012, (BXp, .10, ZC + .006), seg=12, bevel=0)
    tilt = math.atan2(.03, .24); ax = Vector((0, math.cos(tilt), math.sin(tilt))); cB = Vector((BXp, .32, 1.825))
    p.box('TankPaint', (.13, .16, .13), cB, rot=(tilt, 0, 0), bevel=.012)
    for s in (-1, 1): p.cyl('TankPaint', .058, .015, cB + ax * s * .087, axis='Y', rot=(tilt, 0, 0), seg=14, bevel=0)
    for s in (-1, 1):
        p.cyl('GlassDark', .03, .006, (BXp + s * .066, .32, 1.83), axis='X', seg=16, bevel=0)
        p.torus('Steel', .033, .004, (BXp + s * .067, .32, 1.83), axis='X', seg=12, side=3)
    p.box('TankPaint', (.07, .06, .045), cB + Vector((0, -.01, .085)), rot=(tilt, 0, 0), bevel=.005)
    p.cyl('BushCap', .009, .025, (BXp + .045, .31, 1.91), axis='X', seg=8, bevel=0)
    p.cyl('BushCap', .006, .03, (BXp, .36, 1.905), seg=8, bevel=0)
    p.cyl('TankPaint', .038, .05, (BXp, .50, 1.95), seg=12, bevel=0)
    p.cyl('Steel', .006, .07, (BXp + .055, .50, 1.95), axis='X', seg=6, bevel=0)
    p.torus('ValveRed', .036, .0045, (BXp + .09, .50, 1.95), axis='X', seg=16, side=5)
    for k in range(3): p.box('ValveRed', (.006, .07, .005), (BXp + .09, .50, 1.95), rot=(k * math.pi / 3, 0, 0), bevel=0)
    # ---- silica-gel breather: pipe from the conservator end, down the front right, jar with tie rods
    bp = fillet([(.655, .44, 2.11), (.80, .44, 2.11), (.80, .44, 1.66), (.80, -.96, 1.66), (.80, -.96, 1.145)], .045, 3)
    p.sweep('TankPaint', bp, .0125, seg=7, caps=False)
    JX, JY = .80, -.96
    p.cyl('Steel', .022, .03, (JX, JY, 1.13), seg=6, bevel=0)
    p.cyl('TankPaint', .052, .028, (JX, JY, 1.101), seg=16, bevel=0)
    p.cyl('SilicaJar', .046, .17, (JX, JY, 1.002), seg=16, bevel=.003)
    p.lathe('BushCap', [(0, .855), (.035, .857), (.043, .87), (.05, .905), (.05, .917)], (JX, JY, 0), seg=16)
    for k in range(3):
        a = k / 3 * TAU + .6; p.cyl('Steel', .004, .21, (JX + math.cos(a) * .051, JY + math.sin(a) * .051, 1.005), seg=5, bevel=0)
    for z in (1.32, 1.55):
        p.box('TankPaint', (.03, .06, .012), (JX, -TY - .03, z), bevel=.002)
        p.torus('TankPaint', .0145, .0035, (JX, JY, z), seg=10, side=3)
    for (xx, yy) in ((.80, -.30), (.80, .25)):
        p.box('TankPaint', (.03, .03, .07), (xx, yy, ZC + .035), bevel=.003)
    # ---- off-circuit tap changer on the cover
    p.cyl('TankPaint', .06, .05, (-.62, .30, ZC + .025), seg=16, bevel=.006)
    gdisc(p, 'TapPlate', .052, (-.62, .30, ZC + .052), (0, 0, 1), up=(0, 1, 0), seg=24)
    p.cyl('Steel', .012, .035, (-.62, .30, ZC + .068), seg=8, bevel=0)
    p.box('ValveRed', (.10, .022, .012), (-.58, .30, ZC + .09), bevel=.003)
    p.cyl('Bakelite', .012, .05, (-.535, .30, ZC + .12), seg=10, bevel=.003)
    pool(p, 'OilPool', -.6, .28, ZC, .18)
    # ---- L.V. cable box on the front: bolted cover with stencil, gland plate, three glands, cables to the duct
    X0, X1, Z0, Z1, D = -.55, .15, .33, .85, .24
    cxb, cw, ch = (X0 + X1) / 2, X1 - X0, Z1 - Z0
    p.box('TankPaint', (cw, D, ch), (cxb, -TY - D / 2, (Z0 + Z1) / 2), bevel=.012, cull=((0, 1, 0),))
    p.box('TankPaint', (cw + .03, .016, ch + .03), (cxb, -TY - D - .008, (Z0 + Z1) / 2), bevel=.005, front_surf='CBStencil')
    yb = -TY - D - .016
    bl = [(x, z) for x in np.linspace(X0 + .01, X1 - .01, 5) for z in (Z0 - .002, Z1 + .002)] + [(x, z) for x in (X0 - .002, X1 + .002) for z in np.linspace(Z0 + .12, Z1 - .12, 3)]
    for (x, z) in bl: hexbolt(p, 'BoltPaint', (x, yb, z), (0, -1, 0), r=.011, h=.009)
    runs(p, 'RustRunTank', [(x, yb, Z0 - .002) for x in (X0 + .01, cxb, X1 - .01)], '-Y', w=.018, h=.08, off=.0008, seed=3)
    p.box('TankPaint', (cw - .06, D - .05, .014), (cxb, -TY - D / 2 - .005, Z0 - .007), bevel=.003)
    for gx in (-.40, -.20, .0):
        gy = -TY - D / 2 - .005
        p.cyl('BushCap', .026, .012, (gx, gy, Z0 - .02), seg=6, bevel=0)
        p.lathe('BushCap', [(.021, Z0 - .095), (.021, Z0 - .085), (.025, Z0 - .075), (.025, Z0 - .05), (.03, Z0 - .045), (.03, Z0 - .026)], (gx, gy, 0), seg=12)
        p.sweep('CableBlack', fillet([(gx, gy, Z0 - .09), (gx, gy, .17), (gx, gy - .02, .06), (gx, gy - .02, 0.0)], .06, 3), .021, seg=8, caps=False)
    # ---- rating plate, oil temperature dial with capillary, danger plate on the back
    p.box('PlateEdge', (.36, .003, .24), (-.20, -TY - .002, 1.24), bevel=.0008, front_surf='RatingPlate')
    for sx_ in (-1, 1):
        for sz in (-1, 1): p.screw('Rust', (-.20 + sx_ * .162, -TY - .0035, 1.24 + sz * .102), (0, -1, 0), r=.0065)
    OX, OZ = .38, 1.26
    p.box('TankPaint', (.05, .02, .12), (OX, -TY - .01, OZ), bevel=.003)
    p.cyl('TankPaint', .068, .045, (OX, -TY - .0425, OZ), axis='Y', seg=20, bevel=.005)
    p.torus('Steel', .064, .006, (OX, -TY - .065, OZ), axis='Y', seg=20, side=4)
    gdisc(p, 'TempGauge', .06, (OX, -TY - .067, OZ), (0, -1, 0), seg=32)
    p.sweep('Steel', fillet([(OX, -TY - .03, OZ + .07), (OX, -.945, 1.50), (OX, -.95, 1.60), (OX, -.86, 1.605), (OX, -.80, 1.60)], .03, 3), .0025, seg=5, caps=True)
    p.torus('Steel', .03, .0025, (OX + .11, -TY - .012, OZ + .06), axis='Y', seg=14, side=4)
    p.cyl('TankPaint', .02, .03, (OX, -.80, ZC + .015), seg=10, bevel=0)
    p.box('DangerSign', (.30, .002, .21), (0, TY + .002, 1.22), rot=(0, 0, math.pi), bevel=.0008, front_surf='DangerSign')
    for sx_ in (-1, 1):
        for sz in (-1, 1): p.screw('Rust', (sx_ * .132, TY + .003, 1.22 + sz * .087), (0, 1, 0), r=.006)
    # ---- drain valve, front lower right
    DX, DZ = .42, .25
    p.cyl('TankPaint', .028, .075, (DX, -TY - .0375, DZ), axis='Y', seg=12, bevel=0)
    p.cyl('TankPaint', .05, .014, (DX, -TY - .072, DZ), axis='Y', seg=12, bevel=0)
    p.box('TankPaint', (.085, .07, .085), (DX, -1.016, DZ), bevel=.012)
    p.cyl('TankPaint', .026, .06, (DX, -1.016, DZ + .07), seg=12, bevel=0)
    p.cyl('Steel', .006, .05, (DX, -1.016, DZ + .12), seg=6, bevel=0)
    p.torus('ValveRed', .045, .0055, (DX, -1.016, DZ + .145), seg=18, side=5)
    for k in range(3): p.box('ValveRed', (.088, .006, .005), (DX, -1.016, DZ + .145), rot=(0, 0, k * math.pi / 3), bevel=0)
    p.cyl('TankPaint', .028, .04, (DX, -1.07, DZ), axis='Y', seg=12, bevel=0)
    p.cyl('TankPaint', .04, .012, (DX, -1.094, DZ), axis='Y', seg=12, bevel=0)
    # ---- earth: boss on the tank, flat copper strap down over the base to a clamp on the plinth
    EX = -.82
    p.cyl('TankPaint', .028, .02, (EX, -TY - .01, .30), axis='Y', seg=10, bevel=0)
    hexbolt(p, 'Steel', (EX, -TY - .02 - .003, .30), (0, -1, 0), r=.012, h=.01)
    p.sweep('Copper', fillet([(EX, -.925, .32), (EX, -.925, .16), (EX, -.995, .125), (EX, -.995, .03), (EX, -1.04, .004), (EX, -1.24, .004)], .025, 3),
            prof=[(-.002, -.016), (.002, -.016), (.002, .016), (-.002, .016)], caps=True)
    p.box('Copper', (.11, .05, .012), (EX, -1.265, .006), bevel=.002)
    for dx in (-.03, .03): hexbolt(p, 'Steel', (EX + dx, -1.265, .012), (0, 0, 1), r=.009, h=.008)
    # ---- oil weeps and rust runs
    runs(p, 'OilRunTank', [(x, -TY, TZ1) for x in (-.86, -.47, .12, .55)], '-Y', w=.035, h=.32, seed=1)
    runs(p, 'RustRunTank', [(x, -TY, TZ1) for x in (-.74, -.30, .27, .88)], '-Y', w=.018, h=.14, seed=2)
    runs(p, 'OilRunTank', [(x, TY, TZ1) for x in (-.75, -.22, .4, .8)], '+Y', w=.035, h=.3, seed=4)
    runs(p, 'RustRunTank', [(x, TY, TZ1) for x in (-.5, .15, .66)], '+Y', w=.018, h=.14, seed=5)
    for sx in (-1, 1):
        f = '+X' if sx > 0 else '-X'
        runs(p, 'OilRunTank', [(sx * TX, .0, 1.36), (sx * TX, .0, .225)], f, w=.04, h=.22, seed=6 + sx)
        runs(p, 'OilRunTank', [(sx * TX, y, TZ1) for y in (-.86, .86)], f, w=.03, h=.25, seed=8 + sx)
    runs(p, 'OilRunTank', [(DX, -TY, DZ - .025)], '-Y', w=.03, h=.09, seed=9)
    p.notes[''] = 'stands on TransformerPlinth: tank origin = plinth origin + 0.4 studs up (plinth top)'
    return p

# ====================================================================== KIT A: PROP 2, plinth (origin bottom centre; front -Y = cable box side)
def transformer_plinth():
    p = Prop('TransformerPlinth', 'floor', .5)
    p.box('Concrete', (PW, PD, PH), (0, 0, PH / 2), bevel=.015, seg=2, design=lambda co: ((co.x + PW / 2) / PW, (co.y + PD / 2) / PD))
    path = [(-.5, -PD / 2, PH), (PW / 2, -PD / 2, PH), (PW / 2, PD / 2, PH), (-PW / 2, PD / 2, PH), (-PW / 2, -PD / 2, PH), (-1.0, -PD / 2, PH)]
    p.sweep('Kerb', path, prof=chamfer([(0, .004), (0, -.045), (-.09, -.045), (-.09, .004)], .008), closed=True, miter=True, ref=(0, 0, 1))
    # cable duct mouth under the cable box glands, angle-iron frame, its chequer cover left lying beside it
    p.quad('Void', .60, .15, (-.20, -1.035, PH + .0004), rot=(-math.pi / 2, 0, 0))
    for sy in (-1, 1): p.box('FrameSteel', (.65, .025, .012), (-.20, -1.035 + sy * .0875, PH + .006), bevel=.002)
    for sx in (-1, 1): p.box('FrameSteel', (.025, .15, .012), (-.20 + sx * .3125, -1.035, PH + .006), bevel=.002)
    p.box('FrameSteel', (.34, .19, .006), (.50, -1.48, PH + .003), rot=(0, 0, .14), bevel=.0015)
    # sump with grating, back right inside the kerb
    p.quad('Void', .20, .20, (1.25, 1.85, PH + .0004), rot=(-math.pi / 2, 0, 0))
    for sy in (-1, 1): p.box('FrameSteel', (.24, .02, .01), (1.25, 1.85 + sy * .11, PH + .005), bevel=.0015)
    for sx in (-1, 1): p.box('FrameSteel', (.02, .20, .01), (1.25 + sx * .11, 1.85, PH + .005), bevel=.0015)
    for k in range(7): p.box('Grating', (.20, .008, .018), (1.25, 1.85 - .09 + k * .03, PH + .009), bevel=.001)
    return p

# ====================================================================== KIT A: PROP 3, slave clock (origin back centre on the wall; front -Y)
CLK_R = .30          # glass rim radius (m)
def slave_clock():
    p = Prop('SlaveClock', 'wall', 2.6)
    rot = (math.pi / 2, 0, 0)                     # lathe local z -> -Y (out of the wall)
    p.lathe('CaseEnamel', [(.29, 0), (.312, .003), (.324, .011), (.330, .024), (.332, .045), (.332, .100), (.330, .114), (.325, .121)], rot=rot, seg=64)
    gdisc(p, 'CaseBack', .2905, (0, 0, 0), (0, 1, 0), up=(0, 0, 1), seg=64)
    p.lathe('BezelChrome', [(.316, .116), (.333, .121), (.338, .130), (.337, .140), (.330, .148), (.318, .152), (.305, .153), (.298, .150), (.297, .141)], rot=rot, seg=64)
    p.lathe('CaseEnamel', [(.300, .146), (.300, .108)], rot=rot, seg=64)
    gdisc(p, 'ClockFace', .3015, (0, -.109, 0), (0, -1, 0), up=(0, 0, 1), seg=72)
    p.cyl('HandBlack', .0035, .026, (0, -.122, 0), axis='Y', seg=10, bevel=0)
    p.lathe('BezelChrome', [(.0075, .1305), (.0075, .1335), (.006, .1355), (.003, .1368), (0, .137)], rot=rot, seg=16)
    for k in range(4):
        a = math.radians(45 + 90 * k); s_, c_ = math.sin(a), math.cos(a)
        p.screw('Rust', (s_ * .3225, -.1505, c_ * .3225), (s_ * .35, -1, c_ * .35), r=.0065)
    # conduit entry at the top: locknut, brass bush, 20 mm conduit, coupler, spacer-bar saddle on the wall
    GY = -.045
    p.cyl('ConduitGalv', .019, .012, (0, GY, .336), seg=6, bevel=0)
    p.lathe('BushCap', [(.016, .342), (.016, .35), (.013, .354), (.0105, .356)], (0, GY, 0), seg=12)
    p.cyl('ConduitGalv', .0105, .09, (0, GY, .355 + .045), seg=12, bevel=0, caps=False)
    p.cyl('ConduitGalv', .0138, .03, (0, GY, .445 + .015), seg=12, bevel=.0015)
    p.box('ConduitGalv', (.055, .034, .01), (0, -.017, .41), bevel=.0015)
    p.lathe('ConduitGalv', [(.0112, .404), (.0135, .404), (.0135, .416), (.0112, .416)], (0, GY, 0), seg=10, a0=math.pi, a1=TAU)
    for dx in (-.02, .02): p.screw('Rust', (dx, -.034, .41), (0, -1, 0), r=.004)
    # hands: separate meshes, pointing at 12 (+Z), each turns about the clock axis (x = 0, z = 0)
    p.pivots = {}
    def hand(suffix, surf, L, tail, w0, w1, d0, t, collet, cw=None):
        p.part(suffix, 'turns about the clock axis; rest pose points at 12')
        poly = [(-w0 / 2, -tail), (w0 / 2, -tail), (w0 / 2, 0), (w1 / 2, L * .88), (0, L), (-w1 / 2, L * .88), (-w0 / 2, 0)]
        plate_y(p, surf, poly, -d0 - t, -d0)
        p.cyl(surf, collet, t * 1.6, (0, -d0 - t / 2, 0), axis='Y', seg=20, bevel=.0004)
        if cw: p.cyl(surf, cw, t, (0, -d0 - t / 2, -tail), axis='Y', seg=20, bevel=0)
        p.pivots[suffix] = d0 + t / 2
        p.main()
    hand('_HandHour', 'HandBlack', .165, .040, .022, .015, .1150, .0025, .013)
    hand('_HandMinute', 'HandBlack', .262, .052, .017, .010, .1190, .0022, .011)
    hand('_HandSecond', 'HandRed', .272, .085, .0045, .0035, .1235, .0015, .0075, cw=.012)
    # domed glass, own mesh
    p.part('_Glass', 'domed glass: set Transparency about 0.8, or SurfaceAppearance ColorMap Retro_ClockGlass_Color.png with AlphaMode Transparency (crack and rim grime are in its alpha)')
    p.glass_kind['_Glass'] = 'clock'
    p.glass_uv['_Glass'] = lambda co: (.5 + co.x / (2 * CLK_R), .5 + co.z / (2 * CLK_R))
    p.lathe('Glass', [(CLK_R, .150), (.27, .1555), (.22, .1610), (.16, .1648), (.10, .1670), (.05, .1678), (0, .168)], rot=rot, seg=64)
    p.main()
    p.notes[''] = 'origin = centre of the back, on the wall. The old Clock_* pivot sat 0.36 studs out from the wall on the dial'
    return p

PROPS = [transformer_tank, transformer_plinth, slave_clock]

# ====================================================================== build
def make_images():
    log('images')
    IM['plinth'] = to_bpy('im_plinth', img_plinth(), 'Non-Color')
    c, m = img_rating_plate(); IM['plate'] = to_bpy('im_plate', c); IM['platemask'] = to_bpy('im_platemask', m, 'Non-Color')
    IM['face'] = to_bpy('im_face', img_clock_face())
    IM['oilgauge'] = to_bpy('im_oilg', img_dial('oil')); IM['tempgauge'] = to_bpy('im_tempg', img_dial('temp'))
    IM['tapplate'] = to_bpy('im_tap', img_tapplate()); IM['danger'] = to_bpy('im_danger', img_danger())
    IM['stencil'] = to_bpy('im_stencil', img_stencil(), 'Non-Color'); IM['clockback'] = to_bpy('im_cback', img_clock_back())

def glass_materials():
    im = to_bpy('Retro_ClockGlass_Color', img_clock_glass(512 if QUICK else 1024), save=os.path.join(OUT, 'Retro_ClockGlass_Color.png'))
    out = {}
    for k, im_ in (('clock', im), ('plain', None)):
        m = bpy.data.materials.new('Retro_Glass_' + k); nt = m.node_tree; b = nt.nodes['Principled BSDF']
        b.inputs['Roughness'].default_value = .05; b.inputs['Base Color'].default_value = (.8, .82, .8, 1)
        if im_:
            t = nt.nodes.new('ShaderNodeTexImage'); t.image = im_
            uvn = nt.nodes.new('ShaderNodeUVMap'); uvn.uv_map = 'Atlas'; nt.links.new(uvn.outputs[0], t.inputs[0])
            nt.links.new(t.outputs['Color'], b.inputs['Base Color']); nt.links.new(t.outputs['Alpha'], b.inputs['Alpha'])
        else: b.inputs['Alpha'].default_value = .15
        try: m.surface_render_method = 'BLENDED'
        except Exception: pass
        out[k] = m
    return out

def uv_px(objs, sname):
    """Pixel size (atlas) of the faces that use surface sname, measured before the atlas swap."""
    best = 0
    for o in objs:
        me = o.data; idx = [i for i, m in enumerate(me.materials) if m and m.name == 'S_' + sname]
        if not idx: continue
        uv = me.uv_layers['Atlas'].data
        us = [uv[li].uv for pl in me.polygons if pl.material_index in idx for li in pl.loop_indices]
        if us: best = max(best, (max(u.x for u in us) - min(u.x for u in us)) * ATLAS, (max(u.y for u in us) - min(u.y for u in us)) * ATLAS)
    return round(best)

# ---------------------------------------------------------------------- previews
def pmat(name, base, rough=.85, var=.25, scale=3.0):
    m = bpy.data.materials.new(name); nt = m.node_tree; b = nt.nodes['Principled BSDF']
    tc = nt.nodes.new('ShaderNodeTexCoord'); ns = nt.nodes.new('ShaderNodeTexNoise'); ns.inputs['Scale'].default_value = scale; ns.inputs['Detail'].default_value = 8
    nt.links.new(tc.outputs['Object'], ns.inputs['Vector'])
    cr = nt.nodes.new('ShaderNodeValToRGB'); nt.links.new(ns.outputs['Fac'], cr.inputs['Fac'])
    cr.color_ramp.elements[0].color = (*[c * (1 - var) for c in base], 1); cr.color_ramp.elements[1].color = (*[c * (1 + var) for c in base], 1)
    nt.links.new(cr.outputs['Color'], b.inputs['Base Color']); b.inputs['Roughness'].default_value = rough
    return m

def plane(col, name, mat, size, loc, rot):
    me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=.5)
    bmesh.ops.scale(bm, vec=(size[0], size[1], 1), verts=bm.verts); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); o.location = loc; o.rotation_euler = rot; me.materials.append(mat); col.objects.link(o); return o

def light(col, name, kind, energy, color, loc, rot=(0, 0, 0), size=.5):
    L = bpy.data.lights.new(name, kind); L.energy = energy; L.color = color
    if kind == 'AREA': L.shape = 'SQUARE'; L.size = size
    else: L.shadow_soft_size = size
    o = bpy.data.objects.new(name, L); o.location = loc; o.rotation_euler = rot; col.objects.link(o); return o

def aim(cam, target, az, el, dist, lens=40):
    t = Vector(target); azr, elr = math.radians(az), math.radians(el)
    cam.location = t + Vector((math.sin(azr) * math.cos(elr), -math.cos(azr) * math.cos(elr), math.sin(elr))) * dist
    cam.data.lens = lens; cam.data.clip_start = .01
    cam.rotation_euler = (t - cam.location).to_track_quat('-Z', 'Y').to_euler()

def render_previews(groups, col):
    SCN.render.engine = 'BLENDER_EEVEE'
    try: SCN.eevee.taa_render_samples = 48
    except Exception: pass
    for k_, v_ in (('use_shadows', True), ('use_raytracing', True), ('use_gtao', True)):
        try: setattr(SCN.eevee, k_, v_)
        except Exception: pass
    SCN.view_settings.view_transform = 'AgX'; SCN.view_settings.look = 'None'
    SCN.render.resolution_x, SCN.render.resolution_y = 1000, 750
    w = bpy.data.worlds.new('pvW'); w.node_tree.nodes['Background'].inputs['Color'].default_value = (.012, .012, .013, 1); SCN.world = w
    bg = w.node_tree.nodes['Background']
    tank, plinth, clock = groups['TransformerTank'], groups['TransformerPlinth'], groups['SlaveClock']
    every = tank + plinth + clock
    floor = plane(col, 'pv_floor', pmat('pv_floorM', (.06, .058, .054), .9, .3, 1.5), (30, 30), (0, 0, -.0005), (0, 0, 0))
    wallF5 = plane(col, 'pv_wallF5', pmat('pv_wallM', (.10, .105, .10), .85, .2, 2.0), (30, 8), (0, 3.2, 4), (math.pi / 2, 0, 0))
    wallF3 = plane(col, 'pv_wallF3', pmat('pv_wallF3M', (.20, .19, .16), .8, .15, 4.0), (8, 6), (0, .0005, 0), (math.pi / 2, 0, 0))
    work = [light(col, 'pv_key', 'AREA', 650, (1, .93, .84), (-2.5, -3.5, 4.2), (math.radians(50), 0, math.radians(-35)), 3.0),
            light(col, 'pv_fill', 'AREA', 220, (.8, .88, 1.0), (3.5, -2.0, 2.0), (math.radians(70), 0, math.radians(60)), 3.0),
            light(col, 'pv_rim', 'AREA', 300, (1, .95, .9), (2.0, 4.0, 3.5), (math.radians(-50), 0, math.radians(150)), 2.0)]
    dim = [light(col, 'pv_lamp', 'POINT', 110, (1, .72, .42), (-1.4, -2.3, 2.7), size=.15)]
    cam = bpy.data.objects.new('pv_cam', bpy.data.cameras.new('pv_cam')); col.objects.link(cam); SCN.camera = cam
    shots = []
    def shot(name, show, walls, lights, target, az, el, dist, lens=40, world=.012):
        for o in every: o.hide_render = o not in show
        for o in (wallF5, wallF3): o.hide_render = o not in walls
        floor.hide_render = wallF3 in walls and not any(o in show for o in tank + plinth)
        for o in work + dim: o.hide_render = o not in lights
        bg.inputs['Color'].default_value = (world, world, world * 1.08, 1)
        aim(cam, target, az, el, dist, lens)
        fn = os.path.join(PREV, name + '.png'); SCN.render.filepath = fn
        bpy.ops.render.render(write_still=True); shots.append(fn); log('preview', name)
    # transformer: plinth at the origin, tank on its top
    for o in tank: o.location = (0, 0, PH)
    shot('Transformer_front34', tank + plinth, [wallF5], work, (0, -.2, 1.05), -38, 18, 6.6)
    shot('Transformer_back34', tank + plinth, [], work, (0, .1, 1.05), 142, 20, 6.6)
    dim[0].location = (-1.6, -2.6, 2.9)
    shot('Transformer_dimwarm', tank + plinth, [wallF5], dim, (0, -.2, 1.0), 28, 12, 6.0, world=.0015)
    shot('Transformer_detail_front', tank + plinth, [wallF5], work, (-.05, -.95, 1.0), -12, 8, 2.3, 50)
    shot('Transformer_detail_top', tank + plinth, [wallF5], work, (0, .0, 1.95), -30, 38, 2.6, 45)
    for o in tank: o.location = (0, 0, 0)
    shot('TransformerTank_front34', tank, [wallF5], work, (0, -.2, .95), -38, 18, 6.2)
    shot('TransformerTank_back34', tank, [], work, (0, .1, .95), 142, 20, 6.2)
    shot('TransformerPlinth_front34', plinth, [], work, (0, -.3, 0), -38, 34, 5.8)
    shot('TransformerPlinth_back34', plinth, [], work, (0, .3, 0), 142, 34, 5.8)
    # clock on a cream wall 2.2 m up
    for o in clock: o.location = (0, 0, 2.2)
    HANDS = {'_HandHour': 305.0, '_HandMinute': 60.0, '_HandSecond': 180.0}      # 10:10:30; +Y rotation = clockwise from the front
    for o in clock:
        for k_, a_ in HANDS.items():
            if o.name.endswith(k_): o.rotation_euler = (0, math.radians(a_), 0)
    wallF3.location = (0, .0005, 2.2)
    shot('SlaveClock_front34', clock, [wallF3], work, (0, -.08, 2.22), -35, 6, 1.75)
    shot('SlaveClock_back34', clock, [], work, (0, -.05, 2.22), 145, 8, 1.75)
    dim[0].location = (-.9, -1.4, 1.6)
    shot('SlaveClock_dimwarm', clock, [wallF3], dim, (0, -.08, 2.2), 22, -6, 1.8, world=.0015)
    shot('SlaveClock_detail_face', clock, [wallF3], work, (0, -.12, 2.2), -6, 2, 1.05, 50)
    for o in clock: o.location = (0, 0, 0); o.rotation_euler = (0, 0, 0)
    for o in every: o.hide_render = False
    for o in [floor, wallF5, wallF3, cam] + work + dim: bpy.data.objects.remove(o)
    return shots

def contact_sheet(shots, fn):
    ims = [from_file(f)[..., :3] for f in shots]
    h, w = ims[0].shape[:2]; cols = 4; rows = (len(ims) + cols - 1) // cols
    sheet = np.zeros((rows * h, cols * w, 3))
    for i, im in enumerate(ims): sheet[(i // cols) * h:(i // cols + 1) * h, (i % cols) * w:(i % cols + 1) * w] = im
    lab = text_raster(cols * w, rows * h, [(os.path.basename(f)[:-4], (i % cols) * w + 12, (i // cols) * h + 26, 26, FONTB, 0, 0) for i, f in enumerate(shots)])
    sheet = ink(sheet, lab, (1, .9, .3), 1)
    small = sheet[::2, ::2]
    to_bpy('sheet', small, save=fn)

# ---------------------------------------------------------------------- main
def rbx(v):
    """Blender (x, y, z) studs -> Roblox local (x, y, z): Y up, Blender -Y front lands on Roblox -Z, so x flips."""
    return [round(-v[0], 3), round(v[2], 3), round(v[1], 3)]

def main():
    log('start', OUT, 'QUICK' if QUICK else '')
    make_images()
    global SURFMAT, MATNB, GLASSMAT
    specs = SURF(); SURFMAT = {}; MATNB = {}
    GLASSMAT = glass_materials()
    props = [fn() for fn in PROPS]
    used = sorted({s for p in props for sl in p.slots.values() for s in sl if s != 'Glass'})
    for s in used:
        nb = build_surface(s, specs[s]); SURFMAT[s] = nb; MATNB[nb.mat.name] = nb
    log('surfaces', len(used))
    col = SCN.collection
    groups = {p.name: finish_prop(p, col) for p in props}
    pivots = props[2].pivots
    allobjs = [o for g in groups.values() for o in g]
    opaque = [o for o in allobjs if not o['glass']]
    for i, o in enumerate(opaque): o.location = ((i % 4) * 6.0, (i // 4) * 6.0, 0)
    ppm1 = unwrap_and_pack(opaque); log('ppm at weight 1: %.0f px/m (%.1f px/stud)' % (ppm1, ppm1 * STUD))
    texpx = {s: uv_px(opaque, s) for s in ('RatingPlate', 'ClockFace', 'DangerSign', 'TempGauge', 'OilGauge')}
    log('text surfaces, atlas px across:', texpx)
    passes = bake_all(opaque)
    height_to_normal(passes['height'], passes['dens'], ppm1)
    for o in opaque: o.location = (0, 0, 0)
    AM = atlas_material()
    for o in opaque:
        o.data.materials.clear(); o.data.materials.append(AM)
    for o in allobjs:
        if 'Design' in o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers['Design'])
    if not NORENDER:
        log('previews')
        shots = render_previews(groups, col)
        contact_sheet(shots, os.path.join(OUT, 'Retro_KitA_previews.png'))
    # ------------------------------------------------------------ export (studs) + manifest
    expect = {'TransformerTank': 'old tank about 9.4 wide (radiators) x 7.1 high x 6.8 deep; HV terminal tops 7.45 above the plinth origin',
              'TransformerPlinth': '10 x 0.4 x 14', 'SlaveClock': 'old clock 2.2 diameter x 0.3 deep (new case is a quarter of its diameter deep, as asked)'}
    man = {'kit': 'BW_Retro kit A (R50 retro audit): TransformerTank, TransformerPlinth, SlaveClock',
           'scale': '1 stud = 0.3 m; FBX in studs, arrives in Roblox at 100x like the BW2/BW3 kits (scale MeshParts by 0.01)',
           'axes': ('Roblox local Y up, front = Roblox local -Z (Blender -Y; same FBX settings as bw2_arrival.py: axis_forward -Z, '
                    'axis_up Y, apply_unit_scale). Because the importer turns the FBX 180 degrees about Y, Roblox x = -Blender x, '
                    'Roblox y = Blender z, Roblox z = Blender y.'),
           'pivot_note': ('pivot_offset_roblox_studs puts each MeshPart pivot on the prop origin: PivotOffset = CFrame.new(pivot_offset). '
                          'It flips x against the BW2 asset_ids.json rule CFrame.new(-bx, -bz, -by); that rule only matched because the BW2 '
                          'props are near symmetric in x [UNCLEAR until checked on one placed tank: the breather jar must end up on the '
                          'right of the front when you face the cable box].'),
           'atlas': {k: 'Retro_Atlas_%s.png' % k for k in ('Color', 'Normal', 'Rough', 'Metal')},
           'atlas_size': ATLAS, 'normal_format': 'OpenGL (+Y), tangent space',
           'pixels_per_stud_at_weight_1': round(ppm1 * STUD, 1), 'text_surfaces_atlas_px_across': texpx,
           'glass_texture': 'Retro_ClockGlass_Color.png (RGBA, alpha = opacity)', 'meshes': []}
    for o in allobjs:
        o.data.transform(Matrix.Scale(S, 4)); o.data.update()
        vs = [v.co for v in o.data.vertices]
        lo = Vector([min(v[i] for v in vs) for i in range(3)]); hi = Vector([max(v[i] for v in vs) for i in range(3)])
        c = (lo + hi) / 2; sz = hi - lo
        tris = sum(len(pl.vertices) - 2 for pl in o.data.polygons)
        base = o.name.split('_')[0]
        ent = {'name': o.name, 'size_studs': [round(sz.x, 3), round(sz.z, 3), round(sz.y, 3)],
               'origin': {'TransformerTank': 'bottom centre (skid bottom = plinth top)', 'TransformerPlinth': 'bottom centre',
                          'SlaveClock': 'back centre (wall contact, clock axis)'}[base],
               'front': 'Roblox local -Z (Blender -Y)', 'tris': tris,
               'bbox_centre_from_origin_roblox_studs': rbx(c), 'pivot_offset_roblox_studs': [-x for x in rbx(c)],
               'bbox_centre_from_origin_blender_xyz_studs': [round(c.x, 3), round(c.y, 3), round(c.z, 3)],
               'textures': ('Retro_ClockGlass_Color.png (own material, transparent)' if o['glass'] else 'Retro_Atlas Color/Normal/Rough/Metal'),
               'texel_weight': o['tdens']}
        if o['note']: ent['note'] = o['note']
        if o.name != base: ent['shares_origin_with'] = base
        suf = o.name[len(base):]
        if suf in pivots:
            ax = Vector((0, -pivots[suf] * S, 0))
            ent['rotation_axis'] = ('Roblox local Z through the clock centre (x 0, y 0 of the clock origin). Seen from the front a positive '
                                    'angle about local Z turns the hand clockwise: hand:PivotTo(clockOrigin * CFrame.Angles(0, 0, angle)) with '
                                    'PivotOffset = CFrame.new(pivot_offset_roblox_studs) (every hand shares the clock origin)')
            ent['clock_centre_from_bbox_centre_roblox_studs'] = [round(a - b, 4) for a, b in zip(rbx(ax), rbx(c))]
        if o.name in expect: ent['expected'] = expect[o.name]
        man['meshes'].append(ent)
    tank = next(m for m in man['meshes'] if m['name'] == 'TransformerTank')
    tank['hv_terminal_tops_roblox_studs_from_tank_origin'] = [rbx((x * S, HV_Y * S, 2.115 * S)) for x in HV_X]
    man['mounting'] = {
        'TransformerTank': 'origin on the plinth top: TankCFrame = PlinthCFrame * CFrame.new(0, 0.4, 0). Same footprint as the old model. '
                           'HV terminal tops sit 7.45 studs above the plinth origin at Roblox x -2/0/2, z -1.2 (the old cable drops).',
        'TransformerPlinth': 'origin = old Transformer pivot (bottom of the old plinth); top 0.4 studs, kerb to 0.55',
        'SlaveClock': ('origin on the wall. The old Clock_* pivot sits on the dial 0.36 studs out from the wall, so '
                       'NewCFrame = OldPivot * CFrame.new(0, 0, 0.36) (old local +Z points into the wall). Hands and glass share the '
                       'clock origin: give each its pivot_offset, PivotTo the clock origin, then turn a hand with '
                       'hand:PivotTo(clockOrigin * CFrame.Angles(0, 0, angle)), positive = clockwise from the front.')}
    json.dump(man, open(os.path.join(OUT, 'manifest.json'), 'w'), indent=1)
    rep = '\n'.join('%-26s %6d tris  %7.2f x %6.2f x %6.2f studs (X, Y up, Z)' % (m['name'], m['tris'], *m['size_studs']) for m in man['meshes'])
    open(os.path.join(OUT, 'Retro_KitA_report.txt'), 'w').write(rep + '\n'); print(rep)
    for o in list(SCN.objects):
        if o.type != 'MESH': bpy.data.objects.remove(o)
    fbx = os.path.join(OUT, 'Retro_KitA.fbx')
    bpy.ops.export_scene.fbx(filepath=fbx, use_selection=False, apply_unit_scale=True,
                             axis_forward='-Z', axis_up='Y', mesh_smooth_type='FACE', path_mode='COPY', embed_textures=False)
    log('fbx %.1f MB' % (os.path.getsize(fbx) / 1e6))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'Retro_KitA.blend'))
    log('DONE')

if not os.environ.get('BW_NOMAIN'): main()
