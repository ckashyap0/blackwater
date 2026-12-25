"""R65: which lamp lights the lift hall at a low graphics level and not at a high one.
In Play, camera still inside the hall: one lamp group on at a time, at each level given. Then, at the last level, a few
what-ifs (all lamps without shadows, fittings and steel that cast no shadow). Leaves the graphics level at END.
  python tools/studio/r65/hall_groups.py OUTDIR END LEVEL [LEVEL...]      END: auto, a level number or asis
NOSHADOW=1 in the environment: every group is shown with its shadows off. LightingTiersController hands shadows to the few
nearest lamps that are on, so a group shown alone gets shadows it does not have when all lamps are on."""
import io, json, os, sys, time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge
from PIL import Image, ImageDraw, ImageStat

out, end = sys.argv[1], sys.argv[2]
levels = sys.argv[3:]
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
local RS=game:GetService("RunService") for _,n in {"R65Walk","R65Swap"} do pcall(function() RS:UnbindFromRenderStep(n) end) end
local G={} _G.R65G=G G.only=nil G.shadow=nil G.list={}
for _,d in workspace:GetDescendants() do if d:IsA("Light") then
 local par=d.Parent local p=par:IsA("Attachment") and par.WorldPosition or par:IsA("BasePart") and par.Position
 if p then p-=off
  if p.X>-120 and p.X<120 and p.Z>-200 and p.Z<80 then
   local g="other" local n=par.Name
   if n=="LampLight" then g=p.Z>-25 and "lamps z-20" or p.X>20 and "lamps x28" or p.X<-14 and "lamp x-16" or "lamps z-40"
   elseif n=="FloodLight" then g="floods"
   elseif d:FindFirstAncestor("02_ShaftHeadHouse") and n=="Lens" then g="head house"
   elseif d:FindFirstAncestor("FloodPole") then g="flood poles"
   elseif d:FindFirstAncestor("Elevator") then g="lift" end
   G.list[d]={g=g,on=d.Enabled} end end end end
local e=Vector3.new(1.5,108.5,-50)+off
RS:BindToRenderStep("R65Swap",Enum.RenderPriority.Last.Value+80,function() workspace.CurrentCamera.CFrame=CFrame.lookAt(e,e+Vector3.new(0,.12,1))
 if G.only then for l,v in G.list do l.Enabled=v.on and v.g==G.only end end
 if G.shadow~=nil then for l,v in G.list do if v.g~="other" then l.Shadows=G.shadow end end end end)
G.reset=function() G.only=nil G.shadow=nil for l,v in G.list do l.Enabled=v.on end end
local c={} for _,v in G.list do c[v.g]=(c[v.g] or 0)+1 end local o={} for k,v in c do o[#o+1]=k.." "..v end table.sort(o) return table.concat(o,", ")'''
STATE = '''local a,s,on=0,0,0 for l,v in _G.R65G.list do if v.g~="other" and l.Enabled then on+=1 if l.Shadows then s+=1 end end end return on.." lights on, "..s.." with shadows, level now "..tostring(settings().Rendering.AutoFRMLevel)'''
pics = []


def shot(name):
    im = Image.open(io.BytesIO(b.tool("screen_capture", {"studio_id": sid, "datamodel_type": "Client", "capture_id": "R65g%d" % len(pics)})[2][0][1])).convert("RGB")
    w, h = im.size
    m = lambda x0, y0, x1, y1: sum(ImageStat.Stat(im.crop((int(x0 * w), int(y0 * h), int(x1 * w), int(y1 * h)))).mean) / 3
    print("%-26s wallL %5.1f wallR %5.1f crates %5.1f floor %5.1f ceiling %5.1f | %s" % (name, m(.25, .5, .38, .62), m(.68, .5, .8, .62), m(.08, .62, .2, .72), m(.3, .8, .7, .95), m(.1, .02, .9, .1), lua("Client", STATE)), flush=True)
    s = im.resize((420, 305))
    ImageDraw.Draw(s).text((6, 6), name, fill=(255, 255, 0))
    pics.append(s)


def level(lv):
    if lv == "asis":  # do not touch the setting
        return
    lua("Client", 'settings().Rendering.QualityLevel=Enum.QualityLevel.%s return 1' % ("Automatic" if lv == "auto" else "Level%02d" % int(lv)))


try:
    print(lua("Server", OFF + 'local c=game.Players:GetPlayers()[1].Character c:PivotTo(CFrame.new(Vector3.new(1.5,105.8,-50)+off)*CFrame.Angles(0,math.pi,0)) return "in"'), lua("Client", SETUP))
    for lv in levels:
        level(lv)
        time.sleep(2)
        shot(lv + " all")
        for g in ("lamps z-20", "lamps z-40", "lamps x28", "lamp x-16", "floods", "head house", "flood poles", "lift", "other"):
            lua("Client", '_G.R65G.only="%s" _G.R65G.shadow=%s return 1' % (g, "false" if os.environ.get("NOSHADOW") else "nil"))
            time.sleep(.9)
            shot(lv + " only " + g)
        lua("Client", '_G.R65G.reset() return 1')
        time.sleep(.9)
    for name, val in (("no shadows", "false"), ("all shadows", "true")):
        lua("Client", '_G.R65G.shadow=%s return 1' % val)
        time.sleep(1.5)
        shot(levels[-1] + " " + name)
    lua("Client", '_G.R65G.reset() return 1')
    print(lua("Client", OFF + '''local n=0 for _,d in y["15_ShaftHall"]:GetDescendants() do if d:IsA("BasePart") and d.CastShadow and d.Position.Y-off.Y>115 then d.CastShadow=false n+=1 end end return n.." high parts cast no shadow"'''))
    time.sleep(1.5)
    shot(levels[-1] + " steel no shadow")
finally:
    level(end)
    lua("Client", 'pcall(function() _G.R65G.reset() game:GetService("RunService"):UnbindFromRenderStep("R65Swap") end) return 1')
    b.close()
    if pics:
        W = 5
        S = Image.new("RGB", (W * 420, 305 * ((len(pics) + W - 1) // W)))
        for i, p in enumerate(pics):
            S.paste(p, ((i % W) * 420, (i // W) * 305))
        S.save(os.path.join(out, "groups.jpg"), quality=88)
