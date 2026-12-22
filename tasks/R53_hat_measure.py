"""Offline comparison for a single R53_hat_measure.luau capture. Studs and degrees."""
import json
import sys
from pathlib import Path
import numpy as np


def frame(raw):
    a = np.asarray(raw, dtype=float)
    if a.shape != (12,) or not np.isfinite(a).all():
        raise ValueError("invalid frame")
    r = a[3:].reshape(3, 3)
    if not np.allclose(r.T @ r, np.eye(3), atol=1e-4) or np.linalg.det(r) < .999:
        raise ValueError("non-rigid frame")
    return a[:3], r


def box(row):
    p, r = frame(row["frame"])
    frame(row["pivot"])
    size = np.asarray(row["size"], dtype=float)
    if size.shape != (3,) or not np.isfinite(size).all() or min(size) <= 0:
        raise ValueError("invalid bounds for " + row["path"])
    return p, r, size


def compare(data):
    if str(data["place"]) != '96605018559143' or len(data["slots"]) != 5:
        raise ValueError("expected Game, five slots")
    if len(data["parts"]) != data["count"] or data["count"] < 15:
        raise ValueError("incomplete part list")
    box(data["rail"])
    for part in data["parts"]:
        box(part)
    pivot, basis = frame(data["rail"]["pivot"])
    pins = []
    for i, slot in enumerate(data["slots"], 1):
        for role in ("hook", "hat", "wet"):
            if slot[role]["path"] != data["rail"]["path"] + "." + role.title() + str(i):
                raise ValueError("wrong direct child")
            box(slot[role])
        pin = slot["pin"]
        if not pin["path"].startswith(slot["hook"]["path"] + ".") or not pin["path"].endswith(".Pin"):
            raise ValueError("misplaced pin")
        pins.append(box(pin)[0])
    up = np.array([0., 1., 0.])
    delta = pins[-1] - pins[0]
    axis = delta - up * delta[1]
    if np.linalg.norm(axis) < 1e-5:
        raise ValueError("no horizontal pin span")
    axis /= np.linalg.norm(axis)
    normal = np.cross(axis, up)
    center = np.mean(pins, axis=0)
    result = dict(version=data["version"], utc=data["utc"], parts=data["count"],
                  pinMeanMinusRailPivot=(center-pivot).tolist(), slots=[])
    warnings = []
    result["warnings"] = warnings
    if data["count"] != 48:
        warnings.append("Expected 48 pre-swap parts")
    look = -basis[:, 2]
    placements = json.loads((Path(__file__).resolve().parents[1] /
                             "art/hq/out/r53_hat_v3/placements.json").read_text())
    walls = []
    last = None
    for i, (pos, slot) in enumerate(zip(pins, data["slots"])):
        _, rotation, _ = box(slot["pin"])
        angle = np.degrees(np.arccos(np.clip(abs(normal @ rotation[:, 2]), 0, 1)))
        p, r, size = box(slot["hat"])
        wp, _, _ = box(slot["wet"])
        # Match Hats.drop's actual size.Y formula and compare to world bounds.
        start_y = p[1] - size[1]/2 - .05
        lower_y = p[1] - np.abs(r[1]) @ size/2
        gap = start_y - wp[1]
        expected = center + axis * (i-2)*1.24
        offset = wp-p
        row = dict(slot=i+1, pitch=None if last is None else float(axis @ (pos-last)),
                   pinAxisErrorDeg=float(angle), pinMinusPreview=(pos-expected).tolist(),
                   dropHeight=float(gap), dropBelowWorldBox=float(lower_y-start_y),
                   wetOffsetXZ=offset[[0, 2]].tolist(),
                   dripInsideHorizontalBounds=bool(np.all(np.abs(offset[[0,2]]) <=
                                                          (np.abs(r) @ size)[[0,2]] / 2)))
        local = basis.T @ (p-pos)
        preview = placements[i]
        assert preview["slot"] == i+1
        target = np.array(preview["center"]) - [(2-i)*1.24, 0, -.164167]
        row.update(hatFromPin=local.tolist(), offsetMinusV3=(local-target).tolist(),
                   wall="unproven", floor=slot["floor"], forward=slot["forward"],
                   backward=slot["backward"])
        candidates = []
        for key, direction in (("forward", look), ("backward", -look)):
            hit = slot[key]
            if hit["status"] != "hit":
                continue
            n = np.array(hit["normal"], dtype=float)
            if abs(n[1]) < .25 and n @ direction < -.1 and 0 < hit["distance"] <= 3:
                candidates.append((key, n, float(-hit["distance"]*(n @ direction))))
        if len(candidates) == 1:
            key, n, distance = candidates[0]
            walls.append(n)
            row.update(wall=key, pinGap=distance, gapMinusV3=distance-.164167,
                       facingDeg=float(np.degrees(np.arccos(np.clip(n @ look,-1,1)))))
            if row["facingDeg"] > 2:
                warnings.append(f"Hook{i+1} facing skewed from wall")
        else:
            warnings.append(f"Hook{i+1} wall unproven or ambiguous")
        if slot["floor"]["status"] != "hit":
            warnings.append(f"Wet{i+1} surface unproven")
        result["slots"].append(row)
        last = pos
    result["hook1RoomSide"] = "unproven"
    if len(walls) == 5 and min(np.array(walls) @ walls[0]) > .999:
        outward = np.mean(walls, axis=0)
        outward /= np.linalg.norm(outward)
        left = np.cross(up, -outward)
        span = np.array(pins) @ left
        if abs(span[0]-span[-1]) > .01:
            result["hook1RoomSide"] = "left" if span[0] > span[-1] else "right"
        if not np.all(np.diff(span) < 0):
            warnings.append("Reversed or unordered hooks")
        result["railFacingDeg"] = float(np.degrees(np.arccos(np.clip(look @ outward,-1,1))))
        if abs(axis @ outward) > np.sin(np.radians(2)):
            warnings.append("Pin line skewed from wall")
    else:
        warnings.append("Room side unproven without five consistent wall normals")
    return result


if __name__ == "__main__":
    capture = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8-sig"))
    print(json.dumps(compare(capture), indent=2, allow_nan=False))

