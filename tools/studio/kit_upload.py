"""Upload one baked kit folder (maps + FBX) to the group. Resumable.
The folder must be one Studio's Assistant may read (Downloads/BlackWaterModels is shared).

  python tools/studio/kit_upload.py <folder with manifest.json> <asset name prefix> [more .png files...]

Writes upmap.json next to the manifest: {file name: asset id, or "BLACK" for an all-black metal map}.
Uses ffmpeg-free checks only, so it runs on a plain Python.
"""
import json, os, struct, sys, time, zlib
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "r51"))
from smcplib import Client
GROUP = "281081000"
GAME = None      # looked up by place name: Studio ids change on every reconnect


def is_black(path):
    """True when every colour byte of an 8-bit PNG is zero. Filter bytes are skipped: a black image filters to zeros."""
    d = open(path, "rb").read(); i, z = 8, b""
    while i < len(d):
        n = struct.unpack(">I", d[i:i + 4])[0]
        if d[i + 4:i + 8] == b"IHDR": w, h, bits, ct = struct.unpack(">IIBB", d[i + 8:i + 18])
        if d[i + 4:i + 8] == b"IDAT": z += d[i + 8:i + 8 + n]
        i += 12 + n
    ch = {0: 1, 2: 3, 6: 4}.get(ct)
    if bits != 8 or ch in (None, 4): return False
    raw = zlib.decompress(z); row = 1 + w * ch
    return all(not any(raw[k + 1:k + row]) for k in range(0, len(raw), row))


def upload(c, path, kind, name):
    body = {"request": {"assetType": kind, "displayName": name[:50], "description": "BlackWater yard kit " + kind.lower(),
                        "creationContext": {"creator": {"groupId": GROUP}}}}
    for attempt in range(4):
        _, t = c.tool("open_cloud_invoke", {"method": "POST", "endpoint": "/assets/v1/assets", "body": json.dumps(body),
                                            "files": [{"name": "fileContent", "path": path}], "scopes": ["asset:read", "asset:write"], "studio_id": GAME})
        try: op = json.loads(t[t.find("{"):])
        except ValueError: op = {}
        if op.get("done") and op.get("response"): return op["response"].get("assetId")
        oid = op.get("operationId") or (op.get("path") or "").split("/")[-1]
        if not oid:
            print("retry", os.path.basename(path), t[:200], flush=True); time.sleep(5 + 5 * attempt); continue
        for _ in range(40):
            time.sleep(1.5)
            _, t = c.tool("open_cloud_invoke", {"method": "GET", "endpoint": "/assets/v1/operations/" + oid, "scopes": ["asset:read"], "studio_id": GAME})
            try: o = json.loads(t[t.find("{"):])
            except ValueError: continue
            if o.get("done"):
                got = (o.get("response") or {}).get("assetId")
                if got: return got
                print("no asset", os.path.basename(path), t[:200], flush=True); break
    return None


def main():
    folder, prefix = os.path.abspath(sys.argv[1]), sys.argv[2]
    man = json.load(open(os.path.join(folder, "manifest.json"), encoding="utf-8"))
    mapf = os.path.join(folder, "upmap.json")
    up = json.load(open(mapf)) if os.path.exists(mapf) else {}
    files = [man["kit"] + ".fbx"]
    for s in man["texture_sets"].values():
        m = dict(s["maps"])
        if "Overlay" in m: m.pop("Color")          # the overlay map carries the same colour plus the paint mask
        files += m.values()
    files += [m["roblox"]["EmissiveMaskContent"] for m in man["meshes"] if "EmissiveMaskContent" in (m.get("roblox") or {})]
    files += sys.argv[3:]
    global GAME
    c = Client(timeout=180); bad = []
    for _ in range(10):
        _, t = c.tool("list_roblox_studios", {})
        try: GAME = next(s["id"] for s in json.loads(t[t.find("{"):])["studios"] if s["name"].startswith("Game "))
        except (ValueError, KeyError, StopIteration): time.sleep(1); continue
        break
    if not GAME: raise SystemExit("Game place is not open in Studio")
    for f in dict.fromkeys(files):
        if up.get(f): continue
        if not os.path.exists(os.path.join(folder, f)): print('not in folder, skipped', f, flush=True); continue
        p = os.path.join(folder, f)
        if f.endswith("_Metal.png") and is_black(p): up[f] = "BLACK"
        else: up[f] = upload(c, p, "Model" if f.endswith(".fbx") else "Image", prefix + "_" + os.path.splitext(f)[0])
        if not up[f]: bad.append(f)
        json.dump({k: v for k, v in up.items() if v}, open(mapf, "w"), indent=1)
        print(f, up[f], flush=True)
    c.close(); print("DONE failed:", bad)


if __name__ == "__main__": main()
