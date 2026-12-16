"""screen_capture shots through StudioMCP. python cap.py shots.json outdir
shots.json: [{"id": "name", "cam": [x,y,z], "at": [x,y,z]}]"""
import base64, json, os, sys
from smcplib import Client, GAME

shots = json.load(open(sys.argv[1]))
outdir = sys.argv[2]
os.makedirs(outdir, exist_ok=True)
c = Client(timeout=90)
for s in shots:
    try:
        r = c._call("tools/call", {"name": "screen_capture", "arguments": {
            "studio_id": GAME, "capture_id": s["id"], "camera_position": s["cam"], "look_at_position": s["at"]}})
    except TimeoutError:
        print(s["id"], "TIMEOUT", flush=True)
        continue
    res = r.get("result", {})
    saved = False
    for part in res.get("content", []):
        if part.get("type") == "image":
            ext = ".png" if "png" in part.get("mimeType", "png") else ".jpg"
            p = os.path.join(outdir, s["id"] + ext)
            open(p, "wb").write(base64.b64decode(part["data"]))
            print(s["id"], "saved", p, flush=True)
            saved = True
        elif part.get("type") == "text":
            print(s["id"], "text:", part["text"][:300], flush=True)
    if not saved:
        print(s["id"], "no image", json.dumps(r)[:300], flush=True)
c.close()
