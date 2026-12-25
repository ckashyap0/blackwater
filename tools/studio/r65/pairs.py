"""Before and after, shot by shot:  python tools/studio/r65/pairs.py BEFORE_DRIVE BEFORE_GATE AFTER OUT.jpg [GAMMA]
Frames are matched by the time since the car appears (events.txt, 'COPY made'), written on each picture."""
import glob
import json
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw


def film(d, name):
    v = glob.glob(os.path.join(d, name + "_video", "*.mp4"))[0]
    pts = [p["pts"] / 90000 for p in json.load(open(os.path.join(d, name + "_video", "pts.json")))]
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", v, "-fps_mode", "passthrough", "-vf", "scale=552:376", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True).stdout
    a = np.frombuffer(raw, np.uint8).reshape(-1, 376, 552, 3)
    if len(a) != len(pts):
        print("film cut off:", d, name, len(a), "of", len(pts))
        pts = pts[: len(a)]
    return a, pts


def black_runs(a, pts):
    """The middles of the shots: stretches between black screens."""
    m = a[:, ::8, ::8].max((1, 2, 3)) > 24
    out, s = [], None
    for i, x in enumerate(list(m) + [False]):
        if x and s is None:
            s = i
        if not x and s is not None:
            if pts[i - 1] - pts[s] > 3:    # shorter ones are lamps blinking up out of the dark, or the fade back
                out.append((s, i - 1))
            s = None
    return out


rows = []
for name, before in (("drive", sys.argv[1]), ("gate", sys.argv[2])):
    A, B = film(before, name), film(sys.argv[3], name)
    ra, rb = black_runs(*A), black_runs(*B)
    print(name, "shots before", [(round(A[1][s], 1), round(A[1][e], 1)) for s, e in ra], "after", [(round(B[1][s], 1), round(B[1][e], 1)) for s, e in rb])
    for k, (x, y) in enumerate(zip(ra, rb)):
        for f in (.35, .65, .9):
            i, j = int(x[0] + (x[1] - x[0]) * f), int(y[0] + (y[1] - y[0]) * f)
            rows.append(("%s shot %d" % (name, k + 1), A[0][i], A[1][i], B[0][j], B[1][j]))
if len(sys.argv) > 5:                      # lift the dark for judging, never for showing
    lut = [int((x / 255) ** float(sys.argv[5]) * 255) for x in range(256)] * 3
S = Image.new("RGB", (552 * 4, 376 * ((len(rows) + 1) // 2)))
for n, (label, a, ta, b, tb) in enumerate(rows):
    for c, (im, t, w) in enumerate(((a, ta, "before"), (b, tb, "after"))):
        p = Image.fromarray(im)
        if len(sys.argv) > 5:
            p = p.point(lut)
        ImageDraw.Draw(p).text((5, 4), "%s  %s  %.1f s" % (label, w, t), fill=(255, 255, 0))
        S.paste(p, ((c + 2 * (n % 2)) * 552, n // 2 * 376))
S.save(sys.argv[4], quality=88)
print(len(rows), "rows")
