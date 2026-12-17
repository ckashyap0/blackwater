"""Upload Room 1 HQ deliveries (images + FBX) to group 281081000. Resumable.

python upload.py  -> writes upmap.json {abs_path: assetId or "SKIP_BLACK" or "DUP:<path>"}
"""
import hashlib, json, os, sys, time
import numpy as np
from PIL import Image
from smcplib import Client, GAME

BW2 = r"C:\Users\chinm\Downloads\BlackWaterModels\BW2"
SETS = {"room1_console": "BW2C", "room1_hq_b": "BW2HB", "room1_hq_c": "BW2HC", "room2_a": "BW2R2A",
        "room2_a/tiling": "BW2R2T", "room2_b": "BW2R2B"}
GROUP = "281081000"
HERE = os.path.dirname(os.path.abspath(__file__))
MAPF = os.path.join(HERE, "upmap.json")
up = json.load(open(MAPF)) if os.path.exists(MAPF) else {}


def save():
    tmp = MAPF + ".tmp"
    json.dump(up, open(tmp, "w"), indent=1)
    os.replace(tmp, MAPF)


def jobs():
    seen = {}
    for d, pre in SETS.items():
        folder = os.path.join(BW2, d)
        for f in sorted(os.listdir(folder)):
            p = os.path.join(folder, f)
            if f.endswith(".fbx"):
                yield p, "Model", pre + "_" + f[:-4], None
                continue
            if not f.endswith(".png") or "_previews" in f or "_details" in f or f.endswith("_2x2.png"):
                continue
            if (f.endswith("_Metal.png") or f.endswith("_Metalness.png")) and np.asarray(Image.open(p).convert("RGB")).max() == 0:
                yield p, "SKIP", None, None
                continue
            h = hashlib.sha1(open(p, "rb").read()).hexdigest()
            if h in seen:
                yield p, "DUP", None, seen[h]
                continue
            seen[h] = p
            yield p, "Image", pre + "_" + f[:-4], None


def main():
    c = Client(timeout=180)
    n = 0
    for p, kind, name, dup in jobs():
        if p in up and not str(up[p]).startswith("ERR"):
            continue
        if kind == "SKIP":
            up[p] = "SKIP_BLACK"; save(); continue
        if kind == "DUP":
            up[p] = "DUP:" + dup; save(); continue
        desc = "BlackWater Floor 2 HQ prop %s (R51)" % ("map" if kind == "Image" else "kit")
        body = {"request": {"assetType": kind, "displayName": name[:50], "description": desc,
                            "creationContext": {"creator": {"groupId": GROUP}}}}
        aid = None
        for attempt in range(4):
            ok, t = c.tool("open_cloud_invoke", {"method": "POST", "endpoint": "/assets/v1/assets",
                                                 "body": json.dumps(body), "files": [{"name": "fileContent", "path": p}],
                                                 "scopes": ["asset:read", "asset:write"], "studio_id": GAME})
            js = t[t.find("{"):] if "{" in t else ""
            try:
                op = json.loads(js)
            except Exception:
                op = {}
            if op.get("done") and op.get("response"):
                aid = op["response"].get("assetId"); break
            opid = op.get("operationId") or (op.get("path", "").split("/")[-1] if op.get("path") else None)
            if not opid:
                print("upload fail", os.path.basename(p), t[:300], flush=True)
                time.sleep(5 + 5 * attempt)
                continue
            for _ in range(40):
                time.sleep(2)
                ok2, t2 = c.tool("open_cloud_invoke", {"method": "GET", "endpoint": "/assets/v1/operations/" + opid,
                                                       "scopes": ["asset:read"], "studio_id": GAME})
                js2 = t2[t2.find("{"):] if "{" in t2 else "{}"
                try:
                    o2 = json.loads(js2)
                except Exception:
                    continue
                if o2.get("done"):
                    aid = (o2.get("response") or {}).get("assetId")
                    if not aid:
                        print("op done no asset", os.path.basename(p), js2[:300], flush=True)
                    break
            if aid:
                break
        up[p] = aid or "ERR"
        save()
        n += 1
        print(n, os.path.basename(p), up[p], flush=True)
    c.close()
    errs = [k for k, v in up.items() if str(v).startswith("ERR")]
    print("DONE uploaded", n, "errors", len(errs), flush=True)


if __name__ == "__main__":
    main()
