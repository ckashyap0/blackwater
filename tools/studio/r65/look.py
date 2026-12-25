"""R65 pictures in a running playtest, nothing in the place changes.
look.py shots <json> <outdir> [--torch]      fixed spots, eye height
look.py props <Level5|Level4> <outdir> A,B   named props (mesh or model name) close up, @3 or @8 = studs away, from the side with the clearest view
The character stands at the camera, so the lamps near a player are on. Light = the game's own, torch = the player's own."""
import io, json, os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge
from PIL import Image, ImageDraw
b = Bridge(timeout=60); sid = b.studio_id("Game")
run = lambda dm, c: b.tool("execute_luau", {"code": c, "datamodel_type": dm, "studio_id": sid})[1].strip()
TP = """local p=game.Players:GetPlayers()[1] local c=p.Character local rp=RaycastParams.new() rp.FilterDescendantsInstances={c} rp.RespectCanCollide=true
local cam=Vector3.new(%f,%f,%f) local h=workspace:Raycast(cam,Vector3.new(0,-16,0),rp) if not h then return 'no floor' end
c:PivotTo(CFrame.lookAt(h.Position+Vector3.new(0,3.2,0),Vector3.new(%f,h.Position.Y+3.2,%f))) return ('floor %%.1f %%s'):format(h.Position.Y,h.Instance.Name)"""
FIND = """local f=workspace.Runtime.DescentEnvironment:FindFirstChild('%s') local n='%s' local rp=RaycastParams.new() rp.FilterDescendantsInstances={game.Players.LocalPlayer.Character}
local best for _,d in f:GetDescendants() do if d:IsA('MeshPart') and (d.Name:sub(1,#n)==n or d.Parent.Name==n) and d.Transparency<.5 then
 local r=%s for _,q in {1} do r=r>0 and r+math.min(d.Size.X,d.Size.Z)/2 or math.max(3.4,d.Size.Magnitude*1.05) end for i=0,7 do local a=i*math.pi/4 local v=d.CFrame:VectorToWorldSpace(Vector3.new(math.sin(a),0,-math.cos(a))) local eye=d.Position+v*r eye=Vector3.new(eye.X,math.clamp(eye.Y,d.Position.Y-1,24.5)+.8,eye.Z)
  local clear=0 for _,o in {Vector3.zero,Vector3.new(d.Size.X*.3,0,0),Vector3.new(-d.Size.X*.3,0,0),Vector3.new(0,d.Size.Y*.35,0)} do local t=d.CFrame*o local h=workspace:Raycast(eye,(t-eye)*.99,rp) if not h or h.Instance==d or h.Instance.Parent==d.Parent then clear+=1 end end
  local s=clear*10+(i==0 and 3 or i==4 and 2 or 0) if not best or s>best[1] then best={s,eye,d.Position} end end end end
if not best then return 'none' end local e,p=best[2],best[3] return ('%%f,%%f,%%f,%%f,%%f,%%f'):format(e.X,e.Y,e.Z,p.X,p.Y,p.Z)"""
mode, src, out = sys.argv[1:4]; os.makedirs(out, exist_ok=True); torch = "--torch" in sys.argv
if mode == "shots": shots = json.load(open(src))
else:
    shots = []
    for n in sys.argv[4].split(","):
        n, _, far = n.partition("@")
        v = run("Client", FIND % (src, n, far or "0")).strip('"')
        if "," not in v: print(n, v); continue
        f = [float(x) for x in v.split(",")]; shots.append({"id": n + ("_" + far if far else ""), "cam": f[:3], "at": f[3:]})
print("torch", run("Server", "local p=game.Players:GetPlayers()[1] p:SetAttribute('EHFlashlightWanted',%s) p:SetAttribute('EHFlashlightOn',%s) return tostring(p:GetAttribute('EHFlashlightAllowed'))" % ((str(torch).lower(),) * 2)))
ims = []
for s in shots:
    c, a = s["cam"], s["at"]; t = run("Server", TP % (*c, a[0], a[2])); time.sleep(1.1); im = None
    for _ in range(2):
        try: ok, t2, im = b.tool("screen_capture", {"studio_id": sid, "capture_id": s["id"], "datamodel_type": "Client", "camera_position": c, "look_at_position": a}, 45)
        except TimeoutError: b.close(); b = Bridge(timeout=60); continue
        if im: break
    if im:
        g = Image.open(io.BytesIO(im[0][1])).convert("RGB"); g.thumbnail((1280, 1280)); p = os.path.join(out, s["id"] + ("_torch" if torch else "") + ".jpg"); g.save(p, quality=85); ims.append(p)
    print(s["id"], t[:50], "ok" if im else "NO IMAGE", flush=True)
b.close()
W = Image.new("RGB", (1650, 400 * ((len(ims) + 2) // 3))); d = ImageDraw.Draw(W)
for i, p in enumerate(ims):
    x, y = (i % 3) * 550, (i // 3) * 400; W.paste(Image.open(p).resize((550, 400)), (x, y)); d.text((x + 6, y + 384), os.path.basename(p), fill="white")
W.save(os.path.join(out, ("torch_" if torch else "") + "sheet_" + os.path.basename(src).split(".")[0] + ".jpg"), quality=85)
