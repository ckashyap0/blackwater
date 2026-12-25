"""In a running Play (drive.py ... --keep): the parked car's glass with several amounts of mirror, on this screen only.
  python tools/studio/r65/glass_looks.py OUTDIR [0 .08 .16]     then stops Play"""
import json
import os
import sys

sys.path.insert(0, "tools/studio")
import studio_bridge as sb

out, looks = sys.argv[1], sys.argv[2:] or ["0", ".08", ".16"]
os.makedirs(out, exist_ok=True)
b = sb.Bridge(60)
sid = b.studio_id("Game")
CAMS = {c["id"]: c for c in json.load(open("tools/studio/r65/stills.json"))}
CODE = """local car=workspace.Runtime:FindFirstChild('SurfaceYard',true):FindFirstChild('ArrivalCar',true)
car:FindFirstChild('Car_Glass',true).Reflectance=%s
local b=car.PrimaryPart.CFrame local c,l=b*Vector3.new(%s),b*Vector3.new(%s) local rs=game:GetService('RunService')
pcall(function() rs:UnbindFromRenderStep('R65Cam') end)
for _,g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g:IsA('ScreenGui') then g.Enabled=false end end
rs:BindToRenderStep('R65Cam',Enum.RenderPriority.Last.Value+90,function() workspace.CurrentCamera.CFrame=CFrame.lookAt(c,l) workspace.CurrentCamera.FieldOfView=55 end)
task.wait(.6) return 'ok'"""
for r in looks:
    for n in ("front34", "window", "screen", "rear34"):
        c = CAMS[n]
        t = b.tool("execute_luau", dict(studio_id=sid, datamodel_type="Client", timeout=20, code=CODE % (r, ",".join(map(str, c["cam"])), ",".join(map(str, c["at"])))))[1]
        im = b.tool("screen_capture", dict(studio_id=sid, datamodel_type="Client", capture_id="look"))[2]
        if im:
            open(os.path.join(out, "%s_%s.jpg" % (n, r.replace(".", ""))), "wb").write(im[0][1])
        else:
            print("no picture", n, r, str(t)[:100])
print(str(b.tool("start_stop_play", dict(studio_id=sid, is_start=False))[1])[:80])
b.close()
