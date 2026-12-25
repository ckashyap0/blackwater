"""What one recording of drive.py says, in numbers:  python tools/studio/r65/compare.py FOLDER [FOLDER ...]"""
import glob
import json
import os
import re
import subprocess
import sys

import numpy as np
from PIL import Image


def rows(d):
    r = [x.split(",") for x in open(os.path.join(d, "ui.txt"), encoding="utf-8").read().split("\n")]
    return [x for x in r if len(x) >= 7]


def lamps(d, T):
    """Lamp switches while the picture is up (black less than 95 %)."""
    n = {"Enabled": [0, 0.0], "Shadows": [0, 0.0]}
    for line in open(os.path.join(d, "events.txt"), encoding="utf-8"):
        m = re.match(r"([\d.]+) LIGHT \w+ (Enabled|Shadows)=\w+ (\S+)", line)
        if not m or not re.search("Flood|Street|Gate|Stall|Tower|Lamps", m[3]):
            continue
        t = float(m[1])
        cut = T["cine"]
        if any(a <= t <= b for a, b in cut):
            up = min(T["black"], key=lambda x: abs(x[0] - t))[1]
            if up > .05:
                n[m[2]][0] += 1
                n[m[2]][1] = max(n[m[2]][1], up)
    return n


def cine(d, R):
    """The stretches where a copy of the car is on screen."""
    out, a = [], None
    for line in open(os.path.join(d, "events.txt"), encoding="utf-8"):
        if " COPY made" in line:
            a = float(line.split()[0])
        elif " COPY gone" in line and a is not None:
            out.append((a, float(line.split()[0])))
            a = None
    return out


def prompt_film(d):
    """The skip button in the film: brightness of its own patch, frame by frame, from the last full frame on."""
    v = glob.glob(os.path.join(d, "skip_video", "*.mp4"))
    if not v:
        return None
    pts = [p["pts"] / 90000 for p in json.load(open(os.path.join(d, "skip_video", "pts.json")))]
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", v[0], "-fps_mode", "passthrough", "-vf", "crop=120:40:500:700,format=gray", "-f", "rawvideo", "-"], capture_output=True).stdout
    a = np.frombuffer(raw, np.uint8).reshape(-1, 40, 120).reshape(-1, 4800).max(1).astype(int)
    if len(a) != len(pts):             # Studio sometimes cuts the file short: 23 of 125 frames in "after"
        return "NO RESULT, the film is cut off: %d of %d frames" % (len(a), len(pts))
    full = a[len(a) // 3]
    last = max(i for i, x in enumerate(a) if x >= full * .97)
    out = [(round(pts[i] - pts[last], 3), int(a[i])) for i in range(last, min(len(a), last + 30))]
    end = next((i for i, x in enumerate(out) if x[1] <= 2), len(out) - 1)
    return out[:end + 1]


for d in sys.argv[1:]:
    print("=====", d)
    R = rows(d)
    T = {"black": [(float(r[0]), float(r[2])) for r in R], "cine": cine(d, R)}
    print("root: " + open(os.path.join(d, "car.txt"), encoding="utf-8").readline().strip())
    off = [(float(m[2]), m[1]) for m in re.finditer(r"^(\w+) pos ([\d.]+)", open(os.path.join(d, "car.txt"), encoding="utf-8").read(), re.M)]
    print("largest offset of any part: %.5f studs (%s)" % max(off))
    print("lamp switches in view: ", lamps(d, T))
    vis = sorted(float(r[1]) for r in R if float(r[2]) > .5 and any(a <= float(r[0]) <= b for a, b in T["cine"]))
    if vis:
        print("frames in the drives: %d, middle %.1f ms, slowest 1 in 100 %.1f ms, worst %.1f ms" % (len(vis), vis[len(vis) // 2], vis[int(len(vis) * .99)], vis[-1]))
    print("skip button on film (seconds after the last full frame, brightness): ", prompt_film(d))
