"""Black car glass with rain on it: colour, normal and roughness, 1024 px, tiles in both directions.
Runs inside Blender in a few seconds (no bake):  blender -b --python art/hq/kits/wet_glass.py -- OUTDIR
One tile covers 8 studs, so no pane shows it twice. V runs up the window: beads hang, runs go straight down.
"""
import os
import sys

import bpy
import numpy as np

N = 1024
out = sys.argv[sys.argv.index("--") + 1]
os.makedirs(out, exist_ok=True)
rng = np.random.default_rng(65)
h = np.zeros((N, N), np.float32)      # water height in px, row 0 = top of the window
low = np.zeros((N, N), np.float32)    # how far down inside its own bead a pixel sits (0 to 1)


def bead(cx, cy, r, tall=1.0, flat=.55):
    """One bead: a round cap with an uneven outline, a little heavier at the bottom."""
    R = int(r * 1.5 * max(tall, 1)) + 2
    ys, xs = np.mgrid[-R:R + 1, -R:R + 1].astype(np.float32)
    a = np.arctan2(ys, xs)
    k, p = rng.uniform(.04, .16), rng.uniform(0, 6.28, 2)
    edge = r * (1 + k * np.sin(2 * a + p[0]) + k * .6 * np.sin(3 * a + p[1]))
    yy = ys / tall
    yy = np.where(yy < 0, yy * 1.15, yy * .9)
    d2 = (xs * xs + yy * yy) / (edge * edge)
    cap = np.sqrt(np.clip(1 - d2, 0, 1)) * r * flat
    iy = (int(cy) + np.arange(-R, R + 1)) % N
    ix = (int(cx) + np.arange(-R, R + 1)) % N
    g = np.ix_(iy, ix)
    new = cap > h[g]
    h[g] = np.where(new, cap, h[g])
    low[g] = np.where(new, np.clip(ys / (r * tall) * .5 + .5, 0, 1), low[g])


def dry(cx, cy, w):
    """A run wipes the small beads off its own track."""
    iy = (int(cy) + np.arange(1, 4)) % N
    ix = (int(cx) + np.arange(-int(w), int(w) + 1)) % N
    h[np.ix_(iy, ix)] = 0


# (the first version had 2,600 pinpoint beads: from ten studs the windscreen looked like a night sky)
for n, a, b, f in ((420, 1.6, 2.8, .3), (620, 2.8, 5, .42), (230, 5, 9, .5), (60, 9, 15, .55)):
    for _ in range(n):
        bead(rng.uniform(0, N), rng.uniform(0, N), rng.uniform(a, b), rng.uniform(.95, 1.35), f)
for _ in range(18):                    # runs: a wandering clean track, crumbs left on it, a heavy head
    x, y, L, r = rng.uniform(0, N), rng.uniform(0, N), rng.uniform(180, 700), rng.uniform(5, 10)
    drift = 0.0
    for i in range(int(L)):
        drift = drift * .93 + rng.normal(0, .055) + (rng.normal(0, .5) if rng.random() < .008 else 0)
        x += drift
        dry(x, y + i, r * .9)
        # the track stays wet: a low, smooth swell, so a lamp draws a long thin line down it
        w = int(r * .8)
        c = np.arange(-w, w + 1)
        iy, ix = int(y + i) % N, (int(x) + c) % N
        h[iy, ix] = np.maximum(h[iy, ix], np.sqrt(np.clip(1 - (c / (w + .5)) ** 2, 0, 1)) * r * .16 * min(1, i / 40))
        if rng.random() < .045:
            bead(x + rng.normal(0, 1.5), y + i, rng.uniform(1.4, 3.4), 1.5)
    bead(x, y + L, r * 1.25, 1.7, .65)

for ax in (0, 1, 0, 1):               # water has no steps
    h = (np.roll(h, 1, ax) + 2 * h + np.roll(h, -1, ax)) / 4
gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2
gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2
s = .9
nx, ny, nz = -gx * s, gy * s, np.ones_like(h)      # OpenGL green: up the window
ln = np.sqrt(nx * nx + ny * ny + nz * nz)
wet = np.clip(h / 1.2, 0, 1)
# colour: near black; a bead holds the sky upside down, so its lower edge is a touch lighter
sky = wet * np.clip(low - .5, 0, 1) * 2
base = np.array([18, 21, 24], np.float32) / 255
# (light enough to show under any lamp, not only where a bead mirrors it to the eye: the side windows read as holes)
lift = np.array([118, 128, 134], np.float32) / 255
col = base + sky[..., None] * (lift - base)
film = (np.sin(np.arange(N) / N * 6.283 * 3)[:, None] * np.cos(np.arange(N) / N * 6.283 * 2)[None, :]) * .02
rough = np.clip(.38 + film, 0, 1) * (1 - wet) + .16 * wet   # the dry film spreads a lamp into a soft sheen


def save(name, rgb):
    im = bpy.data.images.new(name, N, N, alpha=False)
    im.colorspace_settings.name = "Non-Color"
    px = np.ones((N, N, 4), np.float32)
    px[..., :3] = np.clip(rgb, 0, 1)[::-1]
    im.pixels.foreach_set(px.ravel())
    im.filepath_raw = os.path.join(out, name + ".png")
    im.file_format = "PNG"
    im.save()


save("CarGlassWet_Color", col)
save("CarGlassWet_Normal", np.stack([nx / ln, ny / ln, nz / ln], -1) * .5 + .5)
save("CarGlassWet_Roughness", np.repeat(rough[..., None], 3, -1))
# a quick look: a lamp high on the left over black glass (not the game's light)
v = np.array([-.45, .55, .7])
v = v / np.linalg.norm(v)
hv = v + np.array([0, 0, 1])
hv = hv / np.linalg.norm(hv)
sp = np.clip((nx * hv[0] + ny * hv[1] + nz * hv[2]) / ln, 0, 1) ** 60
save("CarGlassWet_look", col * 1.4 + sp[..., None] * .8)
print("WET", round(float(wet.mean()), 3), "covered")
