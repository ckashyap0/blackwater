"""R56: close-ups of every distinct prop in the running playtest, tiled into contact sheets.
python tasks/R56_floor4/sheets.py views.json outdir [start] [count]"""
import io, json, os, sys, time, re
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "tools", "studio"))
from studio_bridge import Bridge
from PIL import Image, ImageDraw
TP = """
local p=game.Players:GetPlayers()[1] local r=p and p.Character and p.Character:FindFirstChild('HumanoidRootPart') if not r then return 'nochar' end
r.Anchored=true p.Character:PivotTo(CFrame.new(%f,%f,%f)) return 'ok'
"""
LAMP = """
local c=workspace.CurrentCamera local n='R56InspectLamp' local p=workspace:FindFirstChild(n) or Instance.new('Part') p.Name=n p.Anchored=true p.CanCollide=false p.CanQuery=false p.Transparency=1 p.Size=Vector3.one*.1
p.CFrame=CFrame.lookAt(Vector3.new(%f,%f,%f)+Vector3.new(0,.6,0),Vector3.new(%f,%f,%f)) p.Parent=workspace
local l=p:FindFirstChildOfClass('SpotLight') or Instance.new('SpotLight',p) l.Angle=80 l.Range=30 l.Brightness=%f l.Shadows=false l.Color=Color3.fromRGB(255,244,225)
return 'ok'"""
views = [v for v in json.load(open(sys.argv[1], encoding="utf-8")) if not v.get("none")]
out = sys.argv[2]; os.makedirs(out, exist_ok=True)
st = int(sys.argv[3]) if len(sys.argv) > 3 else 0; ct = int(sys.argv[4]) if len(sys.argv) > 4 else 999
b = Bridge(timeout=90); sid = b.studio_id("Game")
for v in views[st:st + ct]:
    c, a = v["cam"], v["at"]; f = os.path.join(out, re.sub(r"\W", "_", v["id"]) + ".jpg")
    b.tool("execute_luau", {"code": TP % (c[0], c[1] - 1.5, c[2]), "datamodel_type": "Server", "studio_id": sid})
    b.tool("execute_luau", {"code": LAMP % (*c, *a, 1.1), "datamodel_type": "Client", "studio_id": sid}); time.sleep(.25)
    ok, t, im = b.tool("screen_capture", {"studio_id": sid, "capture_id": v["id"], "datamodel_type": "Client", "camera_position": c, "look_at_position": a}, 90)
    if im:
        g = Image.open(io.BytesIO(im[0][1])).convert("RGB"); w, h = g.size; s = min(w, h * 4 // 3)
        g = g.crop(((w - s) // 2, 0, (w + s) // 2, h)); g.thumbnail((760, 760)); g.save(f, quality=78)
    print(v["id"], "ok" if im else t[:80], flush=True)
b.close()
