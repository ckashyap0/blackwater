"""R65: why the lift hall's back wall and ceiling look lit from the rain and dark up close.
In Play: stand outside, then inside, record every global light setting, then force the outside set inside and the other
way round with the camera held still. If the wall follows the settings, they are the cause.
  python tools/studio/r65/hall_swap.py OUTDIR"""
import io, json, os, sys, time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge
from PIL import Image, ImageStat

out = sys.argv[1]
os.makedirs(out, exist_ok=True)
b = Bridge(60)
sid = b.studio_id("Game")


def lua(dm, code):
    t = b.tool("execute_luau", {"studio_id": sid, "datamodel_type": dm, "code": code})[1]
    try:
        return json.loads('"' + t + '"')
    except ValueError:
        return t


OFF = 'local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local off=y:FindFirstChild("MartyMarker_ShaftHall",true):GetPivot().Position-Vector3.new(-17,104.605,-67) '
SETUP = OFF + r'''
pcall(function() game:GetService("RunService"):UnbindFromRenderStep("R65Walk") end)
pcall(function() game:GetService("RunService"):UnbindFromRenderStep("R65Swap") end)
local L=game.Lighting
local P={L={"Ambient","OutdoorAmbient","Brightness","ExposureCompensation","EnvironmentDiffuseScale","EnvironmentSpecularScale","GlobalShadows","ColorShift_Top","ColorShift_Bottom","FogStart","FogEnd","FogColor","ClockTime"},
 Atmosphere={"Density","Offset","Haze","Glare","Color","Decay"},ColorCorrectionEffect={"Enabled","Brightness","Contrast","Saturation","TintColor"},BloomEffect={"Enabled","Intensity","Size","Threshold"},ColorGradingEffect={"Enabled","TonemapperPreset"}}
_G.R65=_G.R65 or {}
_G.R65.read=function() local t={} for _,k in P.L do t["L."..k]={L,k,L[k]} end
 for _,e in L:GetChildren() do for _,k in P[e.ClassName] or {} do t[e.Name.."."..k]={e,k,e[k]} end end
 for _,e in workspace.CurrentCamera:GetChildren() do for _,k in P[e.ClassName] or {} do t["cam "..e.Name.."."..k]={e,k,e[k]} end end return t end
_G.R65.cam=nil _G.R65.force=nil
game:GetService("RunService"):BindToRenderStep("R65Swap",Enum.RenderPriority.Last.Value+80,function()
 if _G.R65.cam then workspace.CurrentCamera.CFrame=_G.R65.cam end
 if _G.R65.force then for _,v in _G.R65.force do v[1][v[2]]=v[3] end end end)
return "ready"'''
STAND = OFF + '''local c=game.Players:GetPlayers()[1].Character local rp=RaycastParams.new() rp.FilterDescendantsInstances={c} rp.RespectCanCollide=true
local h=workspace:Raycast(Vector3.new(1.5,112,%s)+off,Vector3.new(0,-40,0),rp) c:PivotTo(CFrame.lookAt(h.Position+Vector3.new(0,3.2,0),h.Position+Vector3.new(0,3.2,20))) return "on "..h.Instance.Name'''
CAM = OFF + '''local e=Vector3.new(1.5,108.5,%s)+off _G.R65.cam=CFrame.lookAt(e,e+Vector3.new(0,.12,1)) return "cam"'''
# points on the back wall and the ceiling, found by rays from inside the hall, and where they are on the screen now
POINTS = OFF + '''local rp=RaycastParams.new() rp.FilterDescendantsInstances={game.Players.LocalPlayer.Character} local o={} local cam=workspace.CurrentCamera
for _,r in {{"wallL",-13,112,-50,0,0,60},{"wallR",16,112,-50,0,0,60},{"wallHi",1.5,121,-50,0,0,60},{"ceilL",-8,112,-34,0,40,0},{"ceilR",11,112,-34,0,40,0}} do
 local h=workspace:Raycast(Vector3.new(r[2],r[3],r[4])+off,Vector3.new(r[5],r[6],r[7]),rp)
 if h then local v,on=cam:WorldToViewportPoint(h.Position) local s=cam.ViewportSize o[#o+1]=string.format("%s,%.4f,%.4f,%s,%s",r[1],v.X/s.X,v.Y/s.Y,tostring(on),h.Instance.Name) end end return table.concat(o,";")'''


def shot(name):
    im = b.tool("screen_capture", {"studio_id": sid, "datamodel_type": "Client", "capture_id": "R65" + name})[2]
    pic = Image.open(io.BytesIO(im[0][1])).convert("RGB")
    pic.save(os.path.join(out, name + ".jpg"), quality=90)
    row = []
    for p in lua("Client", POINTS).split(";"):
        n, x, y, on, part = p.split(",")
        if on == "true":
            cx, cy = float(x) * pic.width, float(y) * pic.height
            m = ImageStat.Stat(pic.crop((int(cx - 12), int(cy - 12), int(cx + 12), int(cy + 12)))).mean
            row.append(f"{n} {sum(m) / 3:.1f}")
    print(name.ljust(22), " | ".join(row), flush=True)


try:
    print(lua("Client", SETUP))
    for spot, z in (("out", -78), ("in", -50)):
        print(spot, lua("Server", STAND % z), lua("Client", CAM % z))
        time.sleep(4)
        print(lua("Client", f'_G.R65.{spot}=_G.R65.read() return "read"'))
        shot(spot)
    print(lua("Client", '''local o={} for k,v in _G.R65["in"] do local w=_G.R65.out[k] if w and w[3]~=v[3] then o[#o+1]=k..": outside "..tostring(w[3]).." | inside "..tostring(v[3]) end end table.sort(o) return #o.." settings differ\\n"..table.concat(o,"\\n")'''))
    lua("Client", '_G.R65.force=_G.R65.out return "f"'); time.sleep(1.2); shot("in_with_out_light")
    lua("Client", '''local t={} for k,v in _G.R65["in"] do t[k]=v end for k,v in _G.R65.out do if v[1]:IsA("Atmosphere") then t[k]=v end end _G.R65.force=t return "f"'''); time.sleep(1.2); shot("in_with_out_haze")
    lua("Client", '_G.R65.force=nil return "f"')
    lua("Server", STAND % -78); lua("Client", CAM % -78); time.sleep(3)
    lua("Client", '_G.R65.force=_G.R65["in"] return "f"'); time.sleep(1.2); shot("out_with_in_light")
    lua("Client", '_G.R65.force=nil return "f"')
    lua("Server", STAND % -50); time.sleep(3); shot("cam_out_body_in")
    print(lua("Client", OFF + '''local o={} for _,m in {"15_ShaftHall","02_ShaftHeadHouse"} do for _,d in y[m]:GetDescendants() do if d:IsA("Light") then local p=d.Parent:IsA("Attachment") and d.Parent.WorldPosition or d.Parent.Position p-=off
 o[#o+1]=string.format("%s/%s %s b%.1f r%.0f %s%s at %.0f,%.0f,%.0f",m:sub(1,2),d.Parent.Name,d.ClassName,d.Brightness,d.Range,d.Enabled and "on" or "off",d.Shadows and " S" or "",p.X,p.Y,p.Z) end end end return table.concat(o,"\\n")'''))
finally:
    lua("Client", 'pcall(function() game:GetService("RunService"):UnbindFromRenderStep("R65Swap") end) return "off"')
    b.close()
