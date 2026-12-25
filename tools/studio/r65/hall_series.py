"""R65: camera still inside the lift hall, a picture about every second, wall brightness beside graphics quality and frame time.
  hall_series.py OUTDIR [levels... auto]   Afterwards set settings().Rendering.QualityLevel to Automatic in EDIT too: the last level stays there."""
import io, os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge
from PIL import Image, ImageStat
b = Bridge(60); sid = b.studio_id("Game")
def lua(dm, c): return b.tool("execute_luau", {"studio_id": sid, "datamodel_type": dm, "code": c})[1]
OFF = 'local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local off=y:FindFirstChild("MartyMarker_ShaftHall",true):GetPivot().Position-Vector3.new(-17,104.605,-67) '
print(lua("Server", OFF + 'local c=game.Players:GetPlayers()[1].Character c:PivotTo(CFrame.new(Vector3.new(1.5,105.8,-50)+off)*CFrame.Angles(0,math.pi,0)) return "in"'))
print(lua("Client", OFF + '''local RS=game:GetService("RunService") pcall(function()RS:UnbindFromRenderStep("R65Swap")end) local e=Vector3.new(1.5,108.5,-50)+off
local n,t=0,os.clock() RS:BindToRenderStep("R65Swap",Enum.RenderPriority.Last.Value+80,function() workspace.CurrentCamera.CFrame=CFrame.lookAt(e,e+Vector3.new(0,.12,1)) n+=1 if os.clock()-t>.5 then workspace:SetAttribute("R65Fps",math.floor(n/(os.clock()-t))) n=0 t=os.clock() end end) return "cam"'''))
Q = '''local o={"fps "..tostring(workspace:GetAttribute("R65Fps"))} for _,k in {"AutoFRMLevel","QualityLevel","EditQualityLevel"} do local ok,v=pcall(function() return settings().Rendering[k] end) o[#o+1]=k.." "..(ok and tostring(v) or "no access") end
local ok,v=pcall(function() return UserSettings():GetService("UserGameSettings").SavedQualityLevel end) o[#o+1]="saved "..tostring(v) o[#o+1]="tier "..tostring(workspace:GetAttribute("BWLightTier") or workspace:GetAttribute("BWForceTier")) return table.concat(o," ")'''
LEVELS = sys.argv[2:]  # graphics levels to step through (Studio's own setting, put back to Automatic at the end); none = 16 pictures as it is
t0 = time.time()
try:
    for i, lv in enumerate(LEVELS or [None] * 16):
        if lv: lua("Client", 'settings().Rendering.QualityLevel=Enum.QualityLevel.%s return 1' % ("Automatic" if lv == "auto" else "Level%02d" % int(lv))); time.sleep(2)
        im = Image.open(io.BytesIO(b.tool("screen_capture", {"studio_id": sid, "datamodel_type": "Client", "capture_id": "R65s%d" % i})[2][0][1])).convert("RGB")
        if lv: im.save(os.path.join(sys.argv[1], "level_%02d_%s.jpg" % (i, lv)), quality=88)
        w, h = im.size
        m = lambda x0, y0, x1, y1: sum(ImageStat.Stat(im.crop((int(x0 * w), int(y0 * h), int(x1 * w), int(y1 * h)))).mean) / 3
        print("%.1fs wallL %.1f wallR %.1f crates %.1f floor %.1f ceiling %.1f | %s" % (time.time() - t0, m(.25, .5, .38, .62), m(.68, .5, .8, .62), m(.08, .62, .2, .72), m(.3, .8, .7, .95), m(.1, .02, .9, .1), lua("Client", Q)), flush=True)
finally:
    if LEVELS: print(lua("Client", 'settings().Rendering.QualityLevel=Enum.QualityLevel.Automatic return "setting "..tostring(settings().Rendering.QualityLevel)'))
lua("Client", 'game:GetService("RunService"):UnbindFromRenderStep("R65Swap") return 1'); b.close()
