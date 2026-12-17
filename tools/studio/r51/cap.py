"""screen_capture shots through StudioMCP. python cap.py shots.json outdir
shots.json: [{"id": "name", "cam": [x,y,z], "at": [x,y,z], "torch": true}]
"torch": a temporary flashlight (SpotLight) at the camera for that shot, to check props in places that are dark
at runtime. It is removed after the run; never save the place mid-run."""
import base64, json, os, sys
from smcplib import Client, GAME

shots = json.load(open(sys.argv[1]))
outdir = sys.argv[2]
os.makedirs(outdir, exist_ok=True)
c = Client(timeout=90)
TORCH = """local t = workspace:FindFirstChild("_R51CapTorch")
if not %s then if t then t:Destroy() end return 'off' end
if not t then
	t = Instance.new("Part"); t.Name = "_R51CapTorch"; t.Size = Vector3.new(.2, .2, .2)
	t.Anchored = true; t.CanCollide = false; t.CanQuery = false; t.CanTouch = false; t.Transparency = 1
	local l = Instance.new("SpotLight"); l.Face = Enum.NormalId.Front; l.Brightness = 2.5; l.Range = 45
	l.Angle = 55; l.Shadows = true; l.Color = Color3.fromRGB(255, 244, 225); l.Parent = t
	t.Archivable = false; t.Parent = workspace
end
t.CFrame = CFrame.lookAt(Vector3.new(%s), Vector3.new(%s)) * CFrame.new(.6, -.5, 0)
return 'on'
"""
used_torch = False
for s in shots:
    on = bool(s.get("torch"))
    if on or used_torch:
        c.luau(TORCH % ("true" if on else "false", ",".join(map(str, s["cam"])), ",".join(map(str, s["at"]))))
        used_torch = used_torch or on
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
if used_torch:
    c.luau(TORCH % ("false", "0,0,0", "0,0,1"))
c.close()
