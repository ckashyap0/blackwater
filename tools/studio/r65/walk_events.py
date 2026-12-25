"""Can a player see it when the light script switches a lamp's shadow in view? (R65)

  python tools/studio/r65/walk_events.py DIR

For each switch on a lamp in view: how much the picture changes in that very frame (turning taken out, 95th percentile of the
5 x 5 block areas) beside the ordinary frames round it. Writes DIR/events_seen.txt and DIR/events_seen.jpg (before, after,
difference times 6)."""
import glob
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import walk_pops as P

todo = []
for f, i, what in P.events:
    if f in P.rows and P.rows[f][2] == "-" and i in P.seen[P.seen_at[np.argmin(abs(P.seen_at - f))]]:
        todo.append((f, i, what))
out, strips = [], []
for v in sorted(glob.glob(os.path.join(P.D, "*_video")), key=os.path.getmtime):
    name = os.path.basename(v)[:-6]
    small, full, ns = [], {}, []
    for im in P.frames(name):
        n = P.code(im)
        if n is None or n not in P.rows or (ns and n <= ns[-1]):
            continue
        ns.append(n)
        small.append(Image.fromarray(im).convert("L").resize((P.w, P.h), Image.Resampling.BOX).filter(ImageFilter.GaussianBlur(1.5)).point(lambda q: min(q, 253)))
        if any(abs(n - f) <= 9 for f, _, _ in todo):
            full[n] = Image.fromarray(im)
    if not ns:
        continue
    step = [np.nanpercentile(np.abs(P.area(P.blocks(small[k + 1]) - P.blocks(P.turned(small[k], P.rows[ns[k]], P.rows[ns[k + 1]])))), 95) for k in range(len(ns) - 1)]
    a = np.array(ns)
    for f, i, what in todo:
        if not ns[0] < f < ns[-1]:
            continue
        k = int(np.searchsorted(a, f))                   # first film frame at or after the switch
        at = range(max(k - 1, 0), min(k + 2, len(step)))
        near = [step[j] for j in range(max(k - 12, 0), min(k + 13, len(step))) if j not in at]
        hit = max(at, key=lambda j: step[j])
        d = np.linalg.norm(P.lamps[i][1] - P.rows[f][1])
        seen = step[hit] > max(near) and step[hit] > 2 * np.median(near)
        out.append("%-5s %6.2f s  %-34s %3.0f studs  %s  change %.2f, ordinary frames %.2f (largest %.2f)  %s" % (name, P.rows[f][0], P.short(P.lamps[i][0]) + str(i), d, what, step[hit], np.median(near), max(near), "STANDS OUT" if seen else "not visible"))
        x, y = full.get(ns[hit]), full.get(ns[hit + 1])
        if x is not None and y is not None:
            S = Image.new("RGB", (3 * 460, 313))
            xs = x.convert("RGB").resize((460, 313))
            ys = y.convert("RGB").resize((460, 313))
            dd = np.clip(np.abs(np.asarray(ys).astype(float) - np.asarray(xs)) * 6, 0, 255).astype(np.uint8)
            for q, im in enumerate((xs, ys, Image.fromarray(dd))):
                S.paste(im, (q * 460, 0))
            ImageDraw.Draw(S).text((6, 298), out[-1][:140], fill=(255, 255, 0))
            strips.append(S)
open(os.path.join(P.D, "events_seen.txt"), "w", encoding="utf-8").write("\n".join(out) + "\n")
if strips:
    W = Image.new("RGB", (3 * 460, 313 * len(strips)))
    for q, S in enumerate(strips):
        W.paste(S, (0, q * 313))
    W.save(os.path.join(P.D, "events_seen.jpg"), quality=85)
print("\n".join(out))
