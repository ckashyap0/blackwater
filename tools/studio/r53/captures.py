"""Run the rows of tasks/R53_edit_session.md that this install needs, read-only, in one go.

  python tools/studio/r53/captures.py        (hold the Studio turn first; Game must be in Edit)

Rows 4, 2, 3 and 5. Row 1 (pipes) stays with Codex. Evidence goes to tasks/R53_session_<UTC>/.
"""
import datetime, json, os, subprocess, sys

BRIDGE = [sys.executable, "tools/studio/studio_bridge.py"]
E = -275.4  # eye height, dosing room and landing (floor -280)
L = -287.4  # eye height, lower hall (floor -292)
SHOTS = {
    "reach": [
        ("pump_to_wheel", [-92.5, E, -60.5], [-96, -278.5, -67]),
        ("pump_to_lamp1", [-92.5, E, -60.5], [-79, -278.2, -60]),
        ("under_skid_front", [-92, -278.6, -58], [-92, -279.9, -66.5]),
        ("under_skid_side", [-84, -277, -58], [-92, -279.9, -66.6]),
        ("approach", [-72, E, -52], [-90, -278, -65]),
    ],
    "lure": [
        ("control_box", [-92.4, -277.2, -60.5], [-92.4, -278, -64.9]),
        ("control_box_oblique", [-88.5, -276.2, -61], [-92.4, -278, -64.9]),
        ("dosing_switch", [-55, -275.6, -44.2], [-50.8, -275.6, -44.2]),
        ("dosing_bay", [-88, E, -37], [-88, -275.6, -30.9]),
        ("dosing_lamp1", [-83, -276.5, -56], [-79, -278.2, -60]),
        ("sump_switch", [65.5, -288, -102], [69.75, -288, -102]),
        ("sump_lamp", [46, -289, -120.5], [49.5, -290.7, -124.5]),
        ("hatch_switch", [-5.3, -287.5, -133.8], [-8, -288, -137]),
    ],
    "hats": [
        ("rail_front", [11, -274.5, -25.2], [18, -275, -25.2]),
        ("rail_side", [13.5, -274.5, -18.5], [17.8, -275, -24]),
    ],
}
PROBES = [("edit_reach", "reach"), ("lure_fit", "lure"), ("hat_measure", "hats"), ("edit_cam", "cam")]
CHECKS = {"lure": "tasks/R53_lure_fit.py", "hats": "tasks/R53_hat_measure.py"}


def main():
    out = "tasks/R53_session_" + datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    os.makedirs(out)
    for probe, name in PROBES:
        r = subprocess.run(BRIDGE + ["luau", f"tasks/R53_{probe}.luau", "--place", "Game", "--dm", "Edit"],
                           capture_output=True, text=True, encoding="utf-8")
        path = f"{out}/{name}.json"
        open(path, "w", encoding="utf-8").write(r.stdout)
        try:
            data = json.loads(r.stdout)
        except ValueError:
            print(name, "FAILED", (r.stdout + r.stderr)[:300])
            continue
        ok = str(data.get("place")) == "96605018559143"
        print(name, "version", data.get("version"), "OK" if ok else "WRONG PLACE")
        if not ok:
            raise SystemExit(1)
        if name in CHECKS:
            c = subprocess.run([sys.executable, CHECKS[name], path], capture_output=True, text=True, encoding="utf-8")
            open(f"{out}/{name}_report.txt", "w", encoding="utf-8").write(c.stdout + c.stderr)
            print(name, "analysis exit", c.returncode)
    for name, shots in SHOTS.items():
        lst = f"{out}/{name}_shots.json"
        json.dump([{"id": i, "cam": c, "at": a} for i, c, a in shots], open(lst, "w", encoding="utf-8"), indent=1)
        r = subprocess.run(BRIDGE + ["shots", lst, f"{out}/{name}_views", "--place", "Game"], capture_output=True, text=True, encoding="utf-8")
        print(r.stdout + r.stderr)
    print(out)


main()
