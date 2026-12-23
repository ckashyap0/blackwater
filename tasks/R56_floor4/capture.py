"""R56 read-only captures in a playtest this session started (Client view).
python tasks/R56_floor4/capture.py shots.json outdir [--torch]
Each shot: move the test character near the camera (floor found by raycast), wait for streaming, capture, save JPG."""
import io, json, os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "tools", "studio"))
from studio_bridge import Bridge
from PIL import Image

TP = """
local p=game.Players:GetPlayers()[1] local c=p and p.Character local r=c and c:FindFirstChild('HumanoidRootPart') if not r then return 'no character' end
local env=workspace.Runtime.DescentEnvironment local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances={c} rp.RespectCanCollide=true
local cam=Vector3.new(%f,%f,%f) local h=workspace:Raycast(cam,Vector3.new(0,-14,0),rp) if not h then return 'no floor' end
c:PivotTo(CFrame.lookAt(h.Position+Vector3.new(0,3.2,0),Vector3.new(%f,h.Position.Y+3.2,%f))) return 'ok '..tostring(h.Position.Y)
"""
shots = json.load(open(sys.argv[1], encoding="utf-8")); out = sys.argv[2]; os.makedirs(out, exist_ok=True)
b = Bridge(timeout=90); sid = b.studio_id("Game")
for s in shots:
    c, a = s["cam"], s["at"]
    if '--stay' in sys.argv: t = 'stay'
    else: ok, t, _ = b.tool("execute_luau", {"code": TP % (c[0], c[1], c[2], a[0], a[2]), "datamodel_type": "Server", "studio_id": sid})
    time.sleep(0 if "--stay" in sys.argv else s.get("wait", 1.2))
    ok2, t2, im = b.tool("screen_capture", {"studio_id": sid, "capture_id": s["id"], "datamodel_type": "Client", "camera_position": c, "look_at_position": a}, 90)
    if im:
        g = Image.open(io.BytesIO(im[0][1])).convert("RGB"); g.thumbnail((1280, 1280)); g.save(os.path.join(out, s["id"] + ".jpg"), quality=80)
    print(s["id"], t.strip()[:40], "saved" if im else "NO IMAGE " + t2[:120], flush=True)
b.close()
