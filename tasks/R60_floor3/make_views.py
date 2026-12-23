"""R60: writes views.json (rooms at player eye height) and props.json (one view per prop kind) from the dump.
python tasks/R60_floor3/make_views.py <dir>"""
import json, re, sys, collections
S = sys.argv[1]
U, H = -275.3, -287.3
V = {
    "land_out": ((0, U, -11), (0, U - 1, -40)), "land_back": ((8, U, -34), (-4, U, -8)),
    "conc_S": ((0, U, -36), (0, U - 1, -80)), "conc_W": ((20, U, -56), (-48, U - 1, -50)), "conc_E": ((-20, U, -56), (48, U - 1, -50)),
    "dos_in": ((-53, U, -54), (-100, U - 2, -62)), "dos_skid": ((-88, U, -52), (-93, -278, -67)), "dos_back": ((-124, U, -50), (-60, U - 2, -60)), "dos_lamp": ((-92, U, -44), (-87, -276, -30)),
    "fan_in": ((-133, U, -52), (-198, -274, -56)), "fan_end": ((-186, U, -58), (-199, -274, -52)), "fan_back": ((-190, U, -45), (-140, U - 1, -65)),
    "lab_in": ((53, U, -54), (110, U - 2, -48)), "lab_ana": ((90, U, -44), (90, -278, -32)), "lab_back": ((124, U, -62), (70, U - 2, -45)),
    "off_in": ((133, U, -54), (198, U - 2, -56)), "off_back": ((194, U, -45), (140, U - 2, -65)),
    "stair_top": ((0, U, -83), (0, -290, -160)), "hall_W": ((-20, H, -106), (-120, H - 1, -120)), "hall_E": ((20, H, -106), (120, H - 1, -120)),
    "hall_N": ((0, H, -225), (0, -280, -90)), "hall_lane_W": ((-52, H, -104), (-52, H - 1, -220)), "hall_lane_E": ((52, H, -104), (56, H - 1, -220)),
    "bed1": ((-58, H, -106), (-70, -290, -111)), "bed4": ((58, H, -106), (70, -289, -111)), "bed2_over": ((-62, H, -150), (-100, -292, -165)),
    "motor_W": ((-100, H, -95), (-100, -287, -82)), "motor_W1": ((-104, H, -91), (-112, -287, -83)), "motor_E": ((100, H, -95), (100, -287, -82)),
    "board": ((-22, H, -90), (-25, -286.5, -81)), "sumpsw": ((64, H, -97), (70, -288, -102)), "hatchsw": ((-2, H, -140), (-8, -288, -137)),
    "store_S": ((-158, H, -100), (-172, H - 2, -180)), "store_N": ((-170, H, -274), (-175, H - 2, -190)), "store_tap": ((-142, H, -134), (-150, -289, -142)),
    "pump_S": ((158, H, -100), (178, H - 2, -180)), "pump_N": ((170, H, -272), (180, H - 2, -190)), "pump_tap": ((142, H, -186), (150, -289, -192)),
    "tanks": ((-14, H, -112), (-34, H - 1, -165)), "pit_top": ((16, H, -148), (38, -297, -170)), "pit_in": ((26, -295.3, -182), (42, -298, -160)),
    "mezz_up": ((10, H, -228), (0, -276, -262)), "mezz_W": ((14, -276.3, -262), (-60, -277, -272)), "mezz_E": ((-14, -276.3, -262), (80, -277, -272)), "mezz_con": ((14, -276, -270), (18, -277, -279)), "mezz_key": ((-16, -276, -272), (-20, -277.5, -280)),
    "hatch": ((-8, H, -118), (0, -294, -128)), "cham_in": ((0, -301.3, -133), (0, -303, -152)), "cham_whl": ((-3, -301.3, -144), (1, -303, -152)), "cham_booth": ((-2, -301.3, -148), (8, -301, -130)),
    "roof": ((-40, H, -200), (20, -245, -130)), "south_W": ((-40, H, -238), (-120, H, -250)), "south_E": ((40, H, -238), (120, H, -250)),
}
json.dump([{"id": k, "cam": v[0], "at": v[1]} for k, v in V.items()], open(S + "/views.json", "w"))
P = [json.loads(l) for l in open(S + "/parts.jsonl", encoding="utf-8")]
P = [r for r in P if r["t"] == "P" and r["tr"] < .9]
K = collections.OrderedDict()
DEEP = {("06_Props", "BigPlant"): 3, ("06_Props", "Entry"): 3, ("06_Props", "HighBays"): 3}
for r in P:
    q = r["p"].split(".")
    if q[0] == "01_Shell":
        n = 2
    elif q[0] == "06_Props":
        n = 4 if q[1] == "BigPlant" or (q[1] == "Entry" and q[2] == "Services") else 3
    else:
        n = 3
    n = min(n, len(q))
    name = re.sub(r"[_ ]?[A-Z]?\d+$", "", q[n - 1]) or q[n - 1]
    K.setdefault((q[0][:2], name), []).append((".".join(q[:n]), r))
out, table = [], []
for (g, n), L in K.items():
    paths = list(collections.OrderedDict((p, 1) for p, _ in L))
    first = [r for p, r in L if p == paths[0]]
    key = lambda r: tuple(round(v, 1) for v in r["cf"][:3])
    i = re.sub(r"[^\w-]", "", g + "_" + n)
    front = [-first[0]["cf"][5], -first[0]["cf"][8], -first[0]["cf"][11]] if first else None
    item = {"id": i, "paths": [paths[0]], "front": front if front and abs(front[0]) + abs(front[2]) > .3 else None}
    # several copies can share one full name (same-named siblings): keep only parts near the first one
    big = max(first, key=lambda r: r["s"][0] * r["s"][1] * r["s"][2])
    item["near"] = big["cf"][:3]
    item["r"] = max(big["s"]) * .8 + 6
    out.append(item)
    mesh = sum(1 for r in first if r.get("m"))
    table.append({"id": i, "group": g, "name": n, "copies": len(paths), "parts_all": len(L), "path": paths[0], "mesh_share": round(sum(1 for _, r in L if r.get("m")) / len(L), 2), "own_map": round(sum(1 for _, r in L if "sac" in r) / len(L), 2), "near": item["near"]})
json.dump(out, open(S + "/props.json", "w"))
json.dump(table, open(S + "/kinds.json", "w"))
print("views", len(V), "kinds", len(out))
