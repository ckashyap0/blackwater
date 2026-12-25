"""Light that jumps in a film of walk_lamps.py (R65), whoever does it: script or engine.

  python tools/studio/r65/walk_pops.py DIR [NAME ...]

The picture is cut into 24 pixel blocks (median of each, so rain does not count). A pop is a moment when many blocks change
between two neighbouring frames far more than they do around that moment, and stay changed. Lightning comes back down and
drops out. Beside each pop stand the script events on lamps within four frames. Writes DIR/pops.txt and a strip per pop:
before, after, difference times 5."""
import glob
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

D = sys.argv[1]
CELL, BITS, LEFT, W, H, B = 10, 14, 300, 1104, 752, 24


def lines(name):
    p = os.path.join(D, name + ".txt")
    return [s for s in open(p, encoding="utf-8").read().splitlines() if s] if os.path.exists(p) else []


lamps = {int(s.split("|")[0]): (s.split("|")[2], np.array([float(v) for v in s.split("|")[3].split(",")])) for s in lines("lamps")}
rows = {}
for s in lines("rows"):
    q = s.split(" ")
    if len(q) >= 13:
        rows[int(q[0])] = (float(q[1]), np.array([float(v) for v in q[2:5]]), q[12], np.array([float(v) for v in q[5:8]]), np.array([float(v) for v in q[8:11]]), float(q[11]))
seen = {int(s.split(" ")[0]): {int(v.rstrip("LG")) for v in s.split(" ")[1:] if v} for s in lines("seen")}
seen_at = np.array(sorted(seen))
events = [(int(s.split(" ")[0]), int(s.split(" ")[1]), s.split(" ")[2]) for s in lines("events")]


def short(p):
    q = p.split(".")
    return "/".join(q[-4:-2]) + " #"


def code(im):
    g = im[2:8].mean((0, 2))
    v = [g[LEFT + CELL * i + 3:LEFT + CELL * i + 7].mean() > 128 for i in range(1, BITS + 2)]
    if g[LEFT + 2:LEFT + 7].mean() <= 128 or sum(v[:-1]) % 2 != v[-1]:
        return None
    return sum(1 << i for i in range(BITS) if v[i])


def frames(name):
    v = glob.glob(os.path.join(D, name + "_video", "*.mp4"))[0]
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-i", v, "-fps_mode", "passthrough", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    while True:
        raw = p.stdout.read(W * H * 3)
        if len(raw) < W * H * 3:
            break
        yield np.frombuffer(raw, np.uint8).reshape(H, W, 3)


def describe(n):
    out = []
    for f, i, what in events:
        if abs(f - n) <= 4:
            near = seen_at[np.argmin(abs(seen_at - f))]
            d = np.linalg.norm(lamps[i][1] - rows[n][1])
            out.append((d, "%s%d %s %.0f studs%s" % (short(lamps[i][0]), i, what, d, "" if i in seen[near] else " (not in view)")))
    return [t for _, t in sorted(out)][:7]


w, h, b = W // 2, H // 2, B // 2                         # compared at half size


def axes(row):
    r, u = row[3], row[4]
    return np.stack([r, -u, np.cross(u, r)])             # picture right, picture down, forward


def turned(g, a, c):
    """Picture g of moment a as the camera of moment c would have seen it: the turning is taken out, the walking is not."""
    f = h / 2 / np.tan(np.radians(c[5]) / 2)
    K = np.array([[f, 0, w / 2], [0, f, h / 2], [0, 0, 1]])
    M = K @ axes(a) @ axes(c).T @ np.linalg.inv(K)       # from the new picture back into the old one
    M = M / M[2, 2]
    return g.transform((w, h), Image.Transform.PERSPECTIVE, M.flatten()[:8].tolist(), Image.Resampling.BILINEAR, fillcolor=255)


def blocks(g):
    g = np.asarray(g).astype(np.float32)
    q = g[:h // b * b, :w // b * b].reshape(h // b, b, w // b, b).transpose(0, 2, 1, 3).reshape(h // b, w // b, b * b)
    m = np.median(q, 2)
    m[q.max(2) >= 254] = np.nan                          # outside the old picture (or burnt out)
    m[0] = np.nan                                        # time code
    return m


def area(q):
    """Signed change over 5 x 5 blocks: an edge that moves is bright on one side and dark on the other and cancels out."""
    m = ~np.isnan(q)
    z = np.pad(np.where(m, q, 0), 2)
    c = np.pad(m.astype(float), 2)
    f = lambda v: sum(v[i:i + q.shape[0], j:j + q.shape[1]] for i in range(5) for j in range(5))
    return f(z) / np.maximum(f(c), 8)


def run(name, text):
    a, ns, at = [], [], []
    for k, im in enumerate(frames(name)):
        n = code(im)
        if n is None or n not in rows or (ns and n <= ns[-1]):
            continue                                     # the film repeats pictures: each game frame once
        a.append(Image.fromarray(im).convert("L").resize((w, h), Image.Resampling.BOX).filter(ImageFilter.GaussianBlur(1.5)).point(lambda v: min(v, 253)))
        ns.append(n)
        at.append(k)
    d = []
    for k in range(len(a) - 1):
        q = blocks(a[k + 1]) - blocks(turned(a[k], rows[ns[k]], rows[ns[k + 1]]))
        d.append(np.abs(area(q)) * (ns[k + 1] - ns[k] < 12))
    pops = []
    for k in range(6, len(d) - 6):                       # step from frame k to k + 1
        n = ns[k + 1]
        calm = np.maximum(np.median(d[k - 6:k - 1], 0), np.median(d[k + 2:k + 7], 0))
        first = (d[k] > 1.5) & (d[k] > 4 * calm + .7)
        if first.sum() < 6:
            continue
        stays = blocks(a[k + 3]) - blocks(turned(a[k - 2], rows[ns[k - 2]], rows[ns[k + 3]]))
        stays = area(stays)
        hit = first & (np.abs(stays) > .6 * d[k])
        c = int(hit.sum())
        if c >= 6:
            pops.append((c, k, n, float(stays[hit].mean()), hit))
    pops.sort(key=lambda p: -p[0])
    kept = []
    for p in pops:                                       # one line per moment
        if all(abs(p[1] - q[1]) > 3 for q in kept):
            kept.append(p)
    kept.sort(key=lambda p: p[1])
    good = ns
    t = [rows[n][0] for n in good]
    walked = [q for q in kept if rows[q[2]][2] == "-"]
    text.append("== %s: %d frames, %.1f to %.1f s, light jumps on foot: %d, in a camera cut: %d" % (name, len(a), min(t), max(t), len(walked), len(kept) - len(walked)))
    want = {}
    for m, (c, k, n, s, hit) in enumerate(kept):
        ev = describe(n)
        whole = " WHOLE PICTURE" if c > .5 * hit.size else ""
        text.append("%7.2f s  %4d blocks (%2d%%)  %+5.1f%s%s  | %s" % (rows[n][0], c, 100 * c / hit.size, s, whole, "  in a cut" if rows[n][2] != "-" else "", "; ".join(ev) or "NO script event on a lamp"))
        want[at[k]], want[at[k + 1]] = (m, 0), (m, 1)
    got = {}
    for k, im in enumerate(frames(name)):
        if k in want:
            got[want[k]] = im.astype(float)
    for m, (c, k, n, s, hit) in enumerate(kept):
        x, y = got.get((m, 0)), got.get((m, 1))
        if x is None or y is None:
            continue
        S = Image.new("RGB", (3 * 552, 376))
        for q, im in enumerate((x, y, np.clip(np.abs(y - x) * 5, 0, 255))):
            S.paste(Image.fromarray(im.astype(np.uint8)).resize((552, 376)), (q * 552, 0))
        ImageDraw.Draw(S).text((6, 360), "%s %.2f s %+.1f, %d blocks | %s" % (name, rows[n][0], s, c, "; ".join(describe(n))[:150]), fill=(255, 255, 0))
        S.save(os.path.join(D, "pop_%s_%02d.jpg" % (name, m)), quality=88)
    if good:                                             # what the scripts did in this film, in view
        tally = {}
        for f, i, what in events:
            if good[0] <= f <= good[-1] and f in rows and len(seen_at) and i in seen[seen_at[np.argmin(abs(seen_at - f))]]:
                tally[what] = tally.get(what, 0) + 1
        text.append("   script changes on lamps in view: " + (", ".join("%s x%d" % kv for kv in sorted(tally.items())) or "none"))


if __name__ == "__main__":
    names = sys.argv[2:] or [os.path.basename(p)[:-6] for p in sorted(glob.glob(os.path.join(D, "*_video")), key=os.path.getmtime)]
    report = []
    for p in glob.glob(os.path.join(D, "pop_*.jpg")):
        os.remove(p)
    for name in names:
        run(name, report)
    open(os.path.join(D, "pops.txt"), "w", encoding="utf-8").write("\n".join(report) + "\n")
    print("\n".join(report))
