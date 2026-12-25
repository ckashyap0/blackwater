"""Does a light go out for a moment when the light script gives a lamp its shadow? (R65)

  python tools/studio/r65/walk_blink.py DIR

Found on 25 December: after Shadows=true a lamp's light is gone from frame +4 to about +12 and then comes back (0.17 s). For
every shadow switch on foot, in view or not, this compares three pictures: just before (-7..0), in the gap (+5..+10), after
(+15..+22), turned to the same camera, and counts the 24 pixel blocks that are darker in the gap by a quarter and by 3 levels
than both others. The same count at every 5th frame WITHOUT a switch near is the check. Writes DIR/blinks.txt and
DIR/blinks.jpg (before, gap, after; brightened 1.8 times)."""
import glob
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import walk_pops as P

out, strips, tally = [], [], []
sw = {}
for f, i, what in P.events:
    if what.startswith("Shadows") and f in P.rows and P.rows[f][2] == "-":
        sw.setdefault(f, []).append((i, what))
for v in sorted(glob.glob(os.path.join(P.D, "*_video")), key=os.path.getmtime):
    name = os.path.basename(v)[:-6]
    ns, small, full = [], [], {}
    for im in P.frames(name):
        n = P.code(im)
        if n is None or n not in P.rows or (ns and n <= ns[-1]):
            continue
        ns.append(n)
        small.append(Image.fromarray(im).convert("L").resize((P.w, P.h), Image.Resampling.BOX).filter(ImageFilter.GaussianBlur(1.5)).point(lambda q: min(q, 253)))
        if any(-9 <= n - f <= 24 for f in sw):
            full[n] = Image.fromarray(im).resize((460, 313))
    a = np.array(ns)

    def dip(f):
        sets = [np.where((a >= f + lo) & (a <= f + hi))[0] for lo, hi in ((-7, 0), (5, 10), (15, 22))]
        if any(len(s) < 2 for s in sets):
            return None
        ref = P.rows[ns[sets[1][0]]]
        with np.errstate(all="ignore"):
            A, G, C = (np.nanmedian([P.blocks(P.turned(small[j], P.rows[ns[j]], ref)) for j in s], 0) for s in sets)
            d1, d2, base = P.area(G - A), P.area(G - C), P.area(np.minimum(A, C))
        hit = (d1 < -2) & (d2 < -2) & (np.maximum(d1, d2) < -.15 * base)
        return int(hit.sum()), [j[len(j) // 2] for j in sets], float(np.nanmean(A[hit])) if hit.any() else 0, float(np.nanmean(G[hit])) if hit.any() else 0, float(np.nanmean(C[hit])) if hit.any() else 0
    quiet = [r[0] for f in ns[::5] if P.rows[f][2] == "-" and not any(-26 <= f - q <= 26 for q in sw) for r in [dip(f)] if r]
    out.append("== %s: check at %d moments without a switch: typical %d blocks, most %d" % (name, len(quiet), np.median(quiet) if quiet else -1, max(quiet) if quiet else -1))
    for f in sorted(sw):
        if not ns[0] < f < ns[-1]:
            continue
        r = dip(f)
        if r is None:
            continue
        near = P.seen[P.seen_at[np.argmin(abs(P.seen_at - f))]]
        who = "; ".join("%s%d %s %.0f studs%s" % (P.short(P.lamps[i][0]), i, w[8:], np.linalg.norm(P.lamps[i][1] - P.rows[f][1]), "" if i in near else " (lamp itself outside the picture)") for i, w in sw[f])
        blink = r[0] > max([20] + quiet)
        tally.append(blink)
        out.append("%7.2f s %4d blocks  %4.1f -> %4.1f -> %4.1f  %s | %s" % (P.rows[f][0], r[0], *r[2:], "BLINKS" if blink else "-     ", who))
        if blink:
            S = Image.new("RGB", (3 * 460, 313))
            for q, j in enumerate(r[1]):
                if ns[j] in full:
                    S.paste(full[ns[j]].point(lambda t: min(255, int(t * 1.8))), (q * 460, 0))
            ImageDraw.Draw(S).text((6, 298), "%.2f s  %s" % (P.rows[f][0], who[:150]), fill=(255, 255, 0))
            strips.append(S)
out.append("switches on foot %d, of them with a blink %d" % (len(tally), sum(tally)))
open(os.path.join(P.D, "blinks.txt"), "w", encoding="utf-8").write("\n".join(out) + "\n")
if strips:
    W = Image.new("RGB", (3 * 460, 313 * len(strips)))
    for q, S in enumerate(strips):
        W.paste(S, (0, q * 313))
    W.save(os.path.join(P.D, "blinks.jpg"), quality=86)
print("\n".join(out))
