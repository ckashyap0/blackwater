"""Soft light for the headlamp beams on the road: a white picture whose alpha fades to nothing on all four sides.
Runs inside Blender (no bake):  blender -b --python art/hq/kits/light_pool.py -- OUTDIR
The same curve runs both ways, so it does not matter which way a Beam lays the picture.
"""
import os
import sys

import bpy
import numpy as np

N = 256
out = sys.argv[sys.argv.index("--") + 1]
os.makedirs(out, exist_ok=True)
t = np.abs((np.arange(N) + .5) / N * 2 - 1)
g = np.clip((np.exp(-(t / .46) ** 2) - np.exp(-(1 / .46) ** 2)) / (1 - np.exp(-(1 / .46) ** 2)), 0, 1)
a = g[:, None] * g[None, :]
rng = np.random.default_rng(65)
a = np.clip(a + (rng.random((N, N)) - .5) / 255 * (a > .004), 0, 1)     # hides the steps of 8 bits in the dark
im = bpy.data.images.new("LightPool", N, N, alpha=True)
im.alpha_mode = "STRAIGHT"
px = np.ones((N, N, 4), np.float32)
px[..., 3] = a
im.pixels.foreach_set(px.ravel())
im.filepath_raw = os.path.join(out, "BW_LightPool.png")
im.file_format = "PNG"
im.save()
print("POOL edge alpha", float(a[0].max()), "middle", float(a.max()))
