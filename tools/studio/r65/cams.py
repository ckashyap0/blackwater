"""Still pictures in a running playtest, from cameras in the car's own frame. Used by drive.py; also by itself while Play runs:

  python tools/studio/r65/cams.py OUT TAG STILLS.json [--luau FILE]     --luau: client code to run first (to try values)
"parked": n takes the frame of the n-th parked car of the approach road (west to east) instead of the crew car.
"torch": true lights the picture with a copy of the player's own torch (EquipmentController, line 101 on), held right of the camera.
A number instead of true opens its beam to that many degrees (30 is the real torch): to look a car over in one picture.
"""
import json
import os
import sys

CAM = """local y=workspace.Runtime:FindFirstChild('SurfaceYard',true) local car=y:FindFirstChild('ArrivalCar',true)
local b=car.PrimaryPart.CFrame local n=%d
if n>0 then local t={} for _,d in y:GetDescendants()do if d.Name=='ParkedCar'and d:IsA('Model')then table.insert(t,d)end end
 table.sort(t,function(a,e)local p,q=a:GetPivot().Position,e:GetPivot().Position return p.X+p.Z*.01<q.X+q.Z*.01 end) b=t[n]:GetPivot() end
local c,l=Vector3.new(%s),Vector3.new(%s) if %s then c,l=b*c,b*l end
local rs=game:GetService('RunService') pcall(function() rs:UnbindFromRenderStep('R65Cam') end)
local old=workspace:FindFirstChild('R65Torch') if old then old:Destroy() end
if %s then
 local A=%s local p=Instance.new('Part') p.Name='R65Torch' p.Size=Vector3.new(.1,.1,.1) p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false
 local f=CFrame.lookAt(c,l) local at=f*Vector3.new(.55,-.45,-.4) p.CFrame=CFrame.lookAt(at,l)
 local function s(a,r,br,col,sh) local x=Instance.new('SpotLight') x.Angle=a x.Range=r x.Brightness=br x.Face=Enum.NormalId.Front x.Color=col x.Shadows=sh x.Parent=p end
 s(A,64,2.6,Color3.fromRGB(237,231,196),true) s(48,16,.12,Color3.new(1,1,1),false) s(9,56,.8,Color3.new(1,1,1),false) p.Parent=workspace
end
for _,g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g:IsA('ScreenGui') and g.Enabled then g:SetAttribute('R65Hid',true) g.Enabled=false end end
rs:BindToRenderStep('R65Cam',Enum.RenderPriority.Last.Value+90,function() workspace.CurrentCamera.CFrame=CFrame.lookAt(c,l) workspace.CurrentCamera.FieldOfView=%s end)
task.wait(.5) return 'ok'"""
CAM_OFF = """pcall(function() game:GetService('RunService'):UnbindFromRenderStep('R65Cam') end)
local t=workspace:FindFirstChild('R65Torch') if t then t:Destroy() end
for _,g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g:GetAttribute('R65Hid') then g:SetAttribute('R65Hid',nil) g.Enabled=true end end return 'off'"""


def take(tool, file, tag, out, note=print):
    def lu(code):
        return str(tool("execute_luau", code=code, datamodel_type="Client", timeout=50)[1])

    for s in json.load(open(file)):
        if s.get("when") and s["when"] != tag:
            continue
        yes = lambda v: "true" if v else "false"
        r = lu(CAM % (s.get("parked", 0), ",".join(map(str, s["cam"])), ",".join(map(str, s["at"])), yes(s.get("rel", True)), yes(s.get("torch")), s["torch"] if s.get("torch", True) not in (True, False) else 30, s.get("fov", 55)))
        ok, t, im = tool("screen_capture", datamodel_type="Client", capture_id=s["id"])
        if im:
            open(os.path.join(out, tag + "_" + s["id"] + ".jpg"), "wb").write(im[0][1])
        else:
            note("no picture %s: %s %s" % (s["id"], r[:120], t[:160]))
    lu(CAM_OFF)
    note("stills " + tag)


if __name__ == "__main__":
    sys.path.insert(0, "tools/studio")
    import studio_bridge as sb

    a = sys.argv[1:]
    os.makedirs(a[0], exist_ok=True)
    b = sb.Bridge(120)
    sid = b.studio_id("Game")

    def tool(name, **k):
        k["studio_id"] = sid
        return b.tool(name, k)

    if "--luau" in a:
        print(str(tool("execute_luau", code=open(a[a.index("--luau") + 1], encoding="utf-8").read(), datamodel_type="Client", timeout=50)[1])[:1500])
    take(tool, a[2], a[1], a[0])
    b.close()
