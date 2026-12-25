"""Walk the real character along a line in Play and take pictures all the way (R65).
  python tools/studio/r65/walk.py OUTDIR NAME x0,z0 x1,z1 [speed] [lookx,lookz]
Points are in the authored yard's coordinates (Edit); the running yard's offset is read from the game."""
import sys, os, time, json
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from studio_bridge import Bridge
out, name, a, c = sys.argv[1:5]
speed = float(sys.argv[5]) if len(sys.argv) > 5 else 9
look = sys.argv[6] if len(sys.argv) > 6 else None
x0, z0 = map(float, a.split(",")); x1, z1 = map(float, c.split(","))
lx, lz = map(float, look.split(",")) if look else (x1 * 2 - x0, z1 * 2 - z0)
os.makedirs(out, exist_ok=True)
b = Bridge(60); sid = b.studio_id("Game")
def lua(dm, code):
    r = b.tool("execute_luau", {"studio_id": sid, "datamodel_type": dm, "code": code}); return r[1] if isinstance(r, tuple) else r
OFF = 'local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local off=y:FindFirstChild("MartyMarker_ShaftHall",true):GetPivot().Position-Vector3.new(-17,104.605,-67) '
print(lua("Server", OFF + f'''local p=game.Players:GetPlayers()[1] local pos=Vector3.new({x0},112,{z0})+off
local rp=RaycastParams.new() rp.FilterDescendantsInstances={{p.Character}} rp.FilterType=Enum.RaycastFilterType.Exclude rp.RespectCanCollide=true
local h=workspace:Raycast(pos,Vector3.new(0,-40,0),rp) if not h then return "no floor" end
p.Character:PivotTo(CFrame.lookAt(h.Position+Vector3.new(0,3.2,0),Vector3.new({x1},0,{z1})+Vector3.new(off.X,h.Position.Y+3.2,off.Z))) return "at "..tostring(h.Position).." on "..h.Instance.Name'''))
time.sleep(1.2)
print(lua("Client", OFF + f'''local p=game.Players.LocalPlayer local ch=p.Character local hum=ch.Humanoid local RS=game:GetService("RunService")
pcall(function()RS:UnbindFromRenderStep("R65Walk")end)
local goal=Vector3.new({x1},0,{z1})+off local lookAt=Vector3.new({lx},0,{lz})+off local t0=os.clock()
workspace:SetAttribute("R65Walk",os.clock()-(workspace:GetAttribute("R65T0") or 0))
RS:BindToRenderStep("R65Walk",Enum.RenderPriority.Last.Value+50,function()
 local r=ch:FindFirstChild("HumanoidRootPart") if not r then return end
 local eye=r.Position+Vector3.new(0,1.6,0) local cam=workspace.CurrentCamera
 cam.CFrame=CFrame.lookAt(eye,Vector3.new(lookAt.X,eye.Y+.5,lookAt.Z))
 local d=Vector3.new(goal.X-r.Position.X,0,goal.Z-r.Position.Z)
 if os.clock()-t0>1 then if d.Magnitude>1.5 then hum:Move(d.Unit*{speed}/math.max(hum.WalkSpeed,1),false) else hum:Move(Vector3.zero,false) end end
end) return "walking, speed "..hum.WalkSpeed'''))
t = time.time(); n = 0; dist = ((x1 - x0) ** 2 + (z1 - z0) ** 2) ** .5; total = min(dist / speed + 2.5, 26)
rows = []
while time.time() - t < total:
    r = b.tool("screen_capture", {"studio_id": sid, "capture_id": f"{name}{n}", "datamodel_type": "Client"}, 30)
    im = r[2] if isinstance(r, tuple) and len(r) > 2 else None
    if im:
        p = os.path.join(out, f"{name}_{n:02d}.jpg"); open(p, "wb").write(im[0][1]); rows.append((round(time.time() - t, 2), p))
    n += 1
print(lua("Client", OFF + 'local r=game.Players.LocalPlayer.Character.HumanoidRootPart.Position-off return "ended at "..tostring(r)'))
b.close()
from PIL import Image, ImageDraw
if rows:
    step = max(1, len(rows) // 20); pick = rows[::step][:20]; W = 5; w, h = 440, 320
    S = Image.new("RGB", (W * w, h * ((len(pick) + W - 1) // W)))
    for i, (tt, p) in enumerate(pick):
        im = Image.open(p).convert("RGB").resize((w, h)); ImageDraw.Draw(im).text((6, 6), f"{tt}s", fill=(255, 255, 0)); S.paste(im, ((i % W) * w, (i // W) * h))
    S.save(os.path.join(out, name + "_sheet.jpg"), quality=88)
print(len(rows), "pictures", rows[-1][0] if rows else 0, "s")
