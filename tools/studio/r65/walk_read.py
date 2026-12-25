"""Reads the films and the log of walk_lamps.py (R65): which lamps jump in the picture, and did a script do it?

  python tools/studio/r65/walk_read.py DIR [NAME ...]     NAME = road, gate, yard, hall, spot, stand (default: all there are)

Every film frame carries its frame number as squares, so the camera of that moment is known and each lamp's place in the
picture can be worked out. For every lamp in view it takes the brightness at the lamp and on the ground below it, looks for
jumps (four frames before against four after), leaves out moments when the whole picture changes (lightning), and puts the
script events of that lamp beside each jump. Writes DIR/jumps.txt, DIR/jumps.json and one picture strip per jump."""
import glob
import json
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

D = sys.argv[1]
CELL, BITS, LEFT = 10, 14, 300
W, H = 1104, 752


def lines(name):
    p = os.path.join(D, name + ".txt")
    return open(p, encoding="utf-8").read().splitlines() if os.path.exists(p) else []


lamps = {}
for s in lines("lamps"):
    q = s.split("|")
    lamps[int(q[0])] = dict(cls=q[1], path=q[2], at=np.array([float(v) for v in q[3].split(",")]), ground=None if q[4] == "-" else float(q[4]), br=float(q[5]), rng=float(q[6]), on=q[7] == "true", shown=q[8] == "true", mark=q[9])
rows = {}
for s in lines("rows"):
    q = s.split(" ")
    if len(q) >= 13:
        rows[int(q[0])] = (float(q[1]), np.array([float(v) for v in q[2:5]]), np.array([float(v) for v in q[5:8]]), np.array([float(v) for v in q[8:11]]), float(q[11]), q[12])
seen = {}
for s in lines("seen"):
    q = s.split(" ")
    seen[int(q[0])] = {int(v.rstrip("LG")): v.lstrip("0123456789") for v in q[1:] if v}
seen_at = np.array(sorted(seen))
events = [(int(s.split(" ")[0]), int(s.split(" ")[1]), s.split(" ")[2]) for s in lines("events") if s]


def short(p):
    q = p.split(".")
    return "/".join(q[-4:-1])


def frames(name):
    v = glob.glob(os.path.join(D, name + "_video", "*.mp4"))[0]
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-i", v, "-fps_mode", "passthrough", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    while True:
        raw = p.stdout.read(W * H * 3)
        if len(raw) < W * H * 3:
            break
        yield np.frombuffer(raw, np.uint8).reshape(H, W, 3)


def code(im):
    g = im[2:8, :, :].mean((0, 2))
    v = [g[LEFT + CELL * i + 3:LEFT + CELL * i + 7].mean() > 128 for i in range(1, BITS + 2)]
    if not g[LEFT + 2:LEFT + 7].mean() > 128 or sum(v[:-1]) % 2 != v[-1]:
        return None
    return sum(1 << i for i in range(BITS) if v[i])


def project(row, pts, vw, vh):
    _, p, r, u, fov, _ = row
    f = np.cross(u, r)
    q = pts - p
    z = q @ f
    k = vh / 2 / np.tan(np.radians(fov) / 2)
    with np.errstate(divide="ignore", invalid="ignore"):
        x = vw / 2 + (q @ r) / z * k
        y = vh / 2 - (q @ u) / z * k
    return np.where(z > .5, x, -1), np.where(z > .5, y, -1), z, k


def patch(g, x, y, r):
    x, y, r = int(round(x)), int(round(y)), int(max(1, r))
    if x - r < 0 or y - r < 14 or x + r >= W or y + r >= H:
        return None
    return float(np.median(g[y - r:y + r + 1, x - r:x + r + 1]))


RING = np.array([[0, 0], [3, 0], [-3, 0], [0, 3], [0, -3], [5, 5], [-5, 5], [5, -5], [-5, -5]], float)


def read(name):
    series = {}                                          # (lamp, part) -> list of (index, frame, value, distance)
    whole, keep, idx = [], [], 0
    for im in frames(name):
        n = code(im)
        idx += 1
        if n is None or n not in rows:
            continue
        g = im @ np.array([.299, .587, .114])
        whole.append((n, float(g[14::8, ::8].mean())))
        row = rows[n]
        near = seen_at[np.argmin(abs(seen_at - n))]
        if abs(near - n) > 25:
            continue
        for i, flags in seen[near].items():
            L = lamps[i]
            d = float(np.linalg.norm(L["at"] - row[1]))
            if "L" in flags and L["shown"]:
                x, y, z, k = project(row, L["at"][None], W, H)
                v = patch(g, x[0], y[0], .35 / max(z[0], 1) * k)
                if v is not None:
                    series.setdefault((i, "lamp"), []).append((idx, n, v, d))
            if "G" in flags and d < 160:
                q = np.array([[L["at"][0] + a, L["ground"] + .05, L["at"][2] + c] for a, c in RING])
                x, y, z, k = project(row, q, W, H)
                v = [patch(g, x[j], y[j], 2) for j in range(len(q))]
                v = [a for a in v if a is not None]
                if len(v) >= 5:
                    series.setdefault((i, "ground"), []).append((idx, n, float(np.median(v)), d))
    return series, whole


def jumps(series, whole):
    glob_v = dict(whole)
    out = []
    for (i, part), s in series.items():
        v = np.array([q[2] for q in s])
        last = -99
        for j in range(4, len(s) - 4):
            a, c = s[j - 4:j], s[j:j + 4]
            if s[j + 3][0] - s[j - 4][0] > 12:           # not one stretch
                continue
            before, after = np.median(v[j - 4:j]), np.median(v[j:j + 4])
            big, diff = max(before, after), abs(after - before)
            if diff < 6 or diff < .35 * big or j - last < 8:
                continue
            if max(v[j - 4:j].std(), v[j:j + 4].std()) > diff * .6:
                continue
            w0 = np.median([glob_v[q[1]] for q in a])
            w1 = np.median([glob_v[q[1]] for q in c])
            if abs(w1 - w0) > .3 * max(w0, w1):          # the whole picture changes: lightning or a cut
                continue
            last = j
            n = s[j][1]
            mine = [e for e in events if e[1] == i and abs(e[0] - n) <= 14]
            near = [e for e in events if e[1] != i and abs(e[0] - n) <= 10 and np.linalg.norm(lamps[e[1]]["at"] - lamps[i]["at"]) < 60]
            out.append(dict(film="", lamp=i, part=part, path=short(lamps[i]["path"]), mark=lamps[i]["mark"], frame=n, idx=s[j][0], t=round(rows[n][0], 2), dist=round(s[j][3]), before=round(float(before), 1), after=round(float(after), 1),
                            script=[e[2] for e in mine], others=["%s %s" % (short(lamps[e[1]]["path"]), e[2]) for e in near][:4], cut=rows[n][5], at=[round(float(q), 1) for q in lamps[i]["at"]]))
    return out


def strips(name, js):
    want = {}
    for j in js:
        for o in (-6, -2, 2, 6):
            want.setdefault(j["idx"] + o, []).append((id(j), o))
    got = {}
    for k, im in enumerate(frames(name), 1):
        for key in want.get(k, []):
            got[key] = Image.fromarray(im)
    for m, j in enumerate(js):
        S = Image.new("RGB", (4 * 552, 376))
        for c, o in enumerate((-6, -2, 2, 6)):
            im = got.get((id(j), o))
            if im is None:
                continue
            n = code(np.asarray(im))
            p = im.resize((552, 376))
            dr = ImageDraw.Draw(p)
            if n in rows:
                x, y, _, _ = project(rows[n], np.array([lamps[j["lamp"]]["at"]]), 552, 376)
                dr.ellipse((x[0] - 14, y[0] - 14, x[0] + 14, y[0] + 14), outline=(255, 0, 255))
            dr.text((4, 12), "%s %s  %s %+d" % (name, j["path"], j["part"], o), fill=(255, 255, 0))
            S.paste(p, (c * 552, 0))
        S.save(os.path.join(D, "jump_%s_%02d.jpg" % (name, m)), quality=85)


names = sys.argv[2:] or [os.path.basename(p)[:-6] for p in sorted(glob.glob(os.path.join(D, "*_video")))]
everything, text = [], []
for name in names:
    series, whole = read(name)
    ns = [n for n, _ in whole]
    text.append("== %s: %d film frames read, %s to %s, %d series" % (name, len(whole), ns[0] if ns else "-", ns[-1] if ns else "-", len(series)))
    js = sorted(jumps(series, whole), key=lambda j: j["frame"])
    for j in js:
        j["film"] = name
        text.append("%6.2f s %-46s %-6s %4d studs  %5.1f -> %5.1f  script: %s  near: %s%s%s" % (j["t"], j["path"], j["part"], j["dist"], j["before"], j["after"], ",".join(j["script"]) or "nothing", "; ".join(j["others"]) or "-", "  marked " + j["mark"] if j["mark"] != "-" else "", "  in a cut" if j["cut"] != "-" else ""))
    strips(name, js[:24])
    everything += js
    if ns:                                               # what scripts did to lamps in view during this film
        got = {}
        for n, i, what in events:
            if ns[0] <= n <= ns[-1] and rows.get(n) and len(seen_at):
                near = seen_at[np.argmin(abs(seen_at - n))]
                if i in seen[near]:
                    d = float(np.linalg.norm(lamps[i]["at"] - rows[n][1]))
                    got.setdefault((short(lamps[i]["path"]), what), []).append(round(d))
        text.append("   script events on lamps in view: " + ("; ".join("%s %s x%d (%s studs)" % (k[0], k[1], len(v), ",".join(map(str, v[:6]))) for k, v in sorted(got.items())) or "none"))
text += ["== state", *[s for s in lines("state")][::8]]
open(os.path.join(D, "jumps.txt"), "w", encoding="utf-8").write("\n".join(text) + "\n")
json.dump(everything, open(os.path.join(D, "jumps.json"), "w"), indent=1)
print("\n".join(text))
