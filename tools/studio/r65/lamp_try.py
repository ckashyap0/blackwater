"""Does a street lamp's own hood block its light? (R65) Needs the Studio turn and a running playtest (drive over).
Run time only: stopping Play takes everything back.

  python tools/studio/r65/lamp_try.py views OUT      three views, each with shadow / without / hood casts none, levels 21 and 10
  python tools/studio/r65/lamp_try.py hoods off|on   only switch the hoods' CastShadow for this playtest (for a walk with the fix)"""
import os
import sys
import time

sys.path.insert(0, "tools/studio")
import studio_bridge as sb

b = sb.Bridge(120)
sid = b.studio_id("Game")


def tool(name, **k):
    return b.tool(name, dict(k, studio_id=sid))


def lu(code, dm="Client"):
    return str(tool("execute_luau", code=code, datamodel_type=dm, timeout=50)[1])


OFF = 'local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local off=y:FindFirstChild("MartyMarker_ShaftHall",true):GetPivot().Position-Vector3.new(-17,104.605,-67) '
# every opaque part of a lamp's model within 3 studs of its light that is not the pole: that is the hood (written down, so it can go back)
HOODS = OFF + """local n,names=0,{} for _,l in y:GetDescendants() do if l:IsA("SpotLight") and l.Shadows~=nil and l.Parent:IsA("BasePart") and l.Parent.Name=="Lens" and l.Parent.Parent.Name:find("StreetLamp") then
 for _,d in l.Parent.Parent:GetChildren() do if d:IsA("BasePart") and d.Name=="Head" then if %s then if d:GetAttribute("R65ShadowTry")==nil then d:SetAttribute("R65ShadowTry",d.CastShadow) end d.CastShadow=false else local w=d:GetAttribute("R65ShadowTry") if w~=nil then d.CastShadow=w end end n+=1 names[d.Name]=(names[d.Name] or 0)+1 end end end end
local s="" for k,v in names do s..=k.." x"..v.." " end return "hoods "..n.." "..s"""
PARTS = OFF + """local l=y["16_Approach"].RoadLamps:GetChildren()[1] local lens=l:FindFirstChild("Lens",true) local t={} for _,d in lens.Parent:GetChildren() do if d:IsA("BasePart") then local q=lens.CFrame:PointToObjectSpace(d.Position) t[#t+1]=string.format("%s size %.2f,%.2f,%.2f at %.2f,%.2f,%.2f cast %s",d.Name,d.Size.X,d.Size.Y,d.Size.Z,q.X,q.Y,q.Z,tostring(d.CastShadow)) end end return table.concat(t," | ")"""


def hoods(off):
    return lu(HOODS % ("true" if off else "false"))


if sys.argv[1] == "hoods":
    print(hoods(sys.argv[2] == "off")[:200])
else:
    out = sys.argv[2]
    os.makedirs(out, exist_ok=True)
    print(lu(PARTS)[:900])
    VIEWS = {"gate": ((1.5, 108, -290.4), (0, 110.6, -250)), "road": ((0, 107.5, -300), (-2, 109, -370)), "park": ((-20, 107.5, -282), (-50, 108.5, -298))}
    shots = {}
    for level in ("10", "21"):
        lu("settings().Rendering.QualityLevel=Enum.QualityLevel.Level%s return 1" % level)
        for v, (c, a) in VIEWS.items():
            lu(OFF + "local c=game.Players:GetPlayers()[1].Character c:PivotTo(CFrame.new(Vector3.new(%g,105.4,%g)+off)) return 1" % (c[0], c[2]), "Server")
            lu(OFF + """local RS=game:GetService("RunService") pcall(function() RS:UnbindFromRenderStep("R65Walk") end)
local c=CFrame.lookAt(Vector3.new(%g,%g,%g)+off,Vector3.new(%g,%g,%g)+off) RS:BindToRenderStep("R65Walk",Enum.RenderPriority.Last.Value+50,function() workspace.CurrentCamera.CFrame=c end) return 1""" % (*c, *a))
            time.sleep(1)
            for look, tier, off in (("shadow", 1, False), ("none", 3, False), ("hoodfree", 1, True)):
                hoods(off)
                lu("workspace:SetAttribute('BWForceTier',%d) return 1" % tier)
                time.sleep(1.2)
                im = tool("screen_capture", datamodel_type="Client", capture_id="R65lamp")[2]
                if im:
                    p = os.path.join(out, "%s_%s_%s.jpg" % (v, level, look))
                    open(p, "wb").write(im[0][1])
                    shots[v, level, look] = p
    hoods(False)
    lu("workspace:SetAttribute('BWForceTier',nil) pcall(function() game:GetService('RunService'):UnbindFromRenderStep('R65Walk') end) return 1")
    from PIL import Image, ImageDraw, ImageStat
    w, h = 552, 380
    for v in VIEWS:
        S = Image.new("RGB", (3 * w, 2 * h))
        for r, level in enumerate(("21", "10")):
            for c, look in enumerate(("shadow", "none", "hoodfree")):
                p = shots.get((v, level, look))
                if p:
                    im = Image.open(p).convert("RGB").resize((w, h))
                    print(v, level, look, "mean %.2f" % ImageStat.Stat(im.convert("L")).mean[0])
                    ImageDraw.Draw(im).text((8, h - 20), "level %s: %s" % (level, {"shadow": "lamps with shadow", "none": "without shadow", "hoodfree": "with shadow, hood casts none"}[look]), fill=(255, 255, 0))
                    S.paste(im, (c * w, r * h))
        S.save(os.path.join(out, "try_%s.jpg" % v), quality=90)
b.close()
