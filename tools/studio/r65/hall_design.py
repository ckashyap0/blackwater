"""R65: try hall lights in Play, on the client only (nothing in the place changes), and picture them.
  python tools/studio/r65/hall_design.py OUTDIR VARIANTS.json END VARIANT[,VARIANT] LEVEL [LEVEL...]
VARIANTS.json: {"name": {"head": {prop: value}, "lamps": {..}, "floods": {..}, "fills": [[x, y, z, brightness, range, [r, g, b], [direction], angle]]}}  (the last two make it a spot)
Views p52 to p18: from the path at that z to the lift door; prints how bright each door post gets (mean / brightest twentieth).
"live" as a variant = what the place has. Coordinates are Edit coordinates. END: auto, a level number or asis."""
import io, json, os, sys, time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge
from PIL import Image, ImageDraw, ImageStat

out, variants, end = sys.argv[1], json.load(open(sys.argv[2])), sys.argv[3]
names, levels = sys.argv[4].split(","), sys.argv[5:]
os.makedirs(out, exist_ok=True)
VIEWS = {  # eye, look at
    "to lift": ((1.5, 108.5, -50), (1.5, 108.6, -49)),
    "to door": ((1.5, 107.6, -16), (-6, 111, -60)),
    "west": ((12, 107.6, -46), (-27, 111, -24)),
    "east": ((-12, 107.6, -26), (37, 111, -40)),
    "roof": ((-4, 107.6, -48), (10, 126, -24)),
    "jamb": ((1, 107.6, -34), (9, 111, -14)),
    "wside": ((-46, 107.6, -14), (-30, 103, -44)),
    "yard": ((0, 107.6, -108), (0, 120, -50)),
}
VIEWS["front"] = ((0, 107.6, -68), (0, 109, -50))
VIEWS.update({"p%d" % z: ((1, 107.6, -z), (1.5, 110, -11)) for z in (52, 44, 38, 34, 30, 24, 18)})
if os.environ.get("VIEWS"):
    VIEWS = {k: VIEWS[k] for k in os.environ["VIEWS"].split(",")}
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
local RS=game:GetService("RunService") for _,n in {"R65Walk","R65Swap","R65View"} do pcall(function() RS:UnbindFromRenderStep(n) end) end
if _G.R65D then for _,f in _G.R65D.fills do f:Destroy() end end
local D={off=off,fills={},old={}} _G.R65D=D
local function set(l,p) D.old[l]=D.old[l] or {} for k,v in p do if D.old[l][k]==nil then D.old[l][k]=l[k] end l[k]=v end end
D.apply=function(v)
 for l,p in D.old do for k,x in p do l[k]=x end end for _,f in D.fills do f:Destroy() end D.fills={}
 for _,l in y["15_ShaftHall"]:GetDescendants() do if l:IsA("SpotLight") then if l.Parent.Name=="LampLight" and v.lamps then set(l,v.lamps) elseif l.Parent.Name=="FloodLight" and v.floods then set(l,v.floods) end end end
 for _,l in y["15_ShaftHall"]:GetDescendants() do if l:IsA("Light") and l.Parent.Name=="FillLight" then l.Enabled=not v.fills end end
 if v.head then local n=0 for _,l in y["02_ShaftHeadHouse"]:GetDescendants() do if l:IsA("SpotLight") and l.Parent.Name=="Lens" and l.Parent.Position.Y-off.Y>130 then n+=1 set(l,v.head) end end assert(n==2,"head lamps "..n) end
 for _,f in v.fills or {} do local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.Transparency=1 p.CastShadow=false p.Size=Vector3.one*.2 p.Position=Vector3.new(f[1],f[2],f[3])+off
  local l=Instance.new(f[7] and "SpotLight" or "PointLight") if f[7] then p.CFrame=CFrame.lookAt(p.Position,p.Position+Vector3.new(table.unpack(f[7]))) l.Face=Enum.NormalId.Front l.Angle=f[8] end l.Brightness=f[4] l.Range=f[5] l.Color=Color3.fromRGB(table.unpack(f[6])) l.Shadows=false l.Parent=p p.Parent=workspace D.fills[#D.fills+1]=p end
end
D.cam=nil
RS:BindToRenderStep("R65View",Enum.RenderPriority.Last.Value+80,function() if D.cam then workspace.CurrentCamera.CFrame=D.cam end
 local c=game.Players.LocalPlayer.Character if c then for _,p in c:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier=1 end end end end)
return "ready"'''


def shot(tag):
    r = b.tool("screen_capture", {"studio_id": sid, "datamodel_type": "Client", "capture_id": "R65d" + tag})
    return Image.open(io.BytesIO(r[2][0][1])).convert("RGB")


def posts(im):
    """brightness of the two door posts (x 8.4 to 10.6, y 104.5 to 115.5) as drawn: left, right = mean / brightest twentieth"""
    q = lua("Client", """local c=workspace.CurrentCamera local o={} for _,s in {-1,1} do local a,b,d,e=9e9,9e9,-9e9,-9e9 for _,x in {8.4,10.6} do for _,y in {104.5,115.5} do local v=c:WorldToViewportPoint(Vector3.new(s*x,y,-11.4)+_G.R65D.off) a=math.min(a,v.X) b=math.min(b,v.Y) d=math.max(d,v.X) e=math.max(e,v.Y) end end o[#o+1]=table.concat({a,b,d,e},",") end return table.concat(o,";")..";"..c.ViewportSize.X""").split(";")
    k, r = im.size[0] / float(q[2]), []
    for s in q[:2]:
        x0, y0, x1, y1 = (float(v) * k for v in s.split(","))
        box = (max(0, int(x0)), max(0, int(y0)), min(im.size[0], int(x1)), min(im.size[1], int(y1)))
        px = sorted(im.convert("L").crop(box).tobytes()) if box[2] > box[0] and box[3] > box[1] else []
        r.append("%d/%d" % (sum(px) / len(px), px[int(len(px) * .95)]) if px else "out")
    return " ".join(r)


def level(lv):
    if lv != "asis":
        lua("Client", 'settings().Rendering.QualityLevel=Enum.QualityLevel.%s return 1' % ("Automatic" if lv == "auto" else "Level%02d" % int(lv)))


rows = []
try:
    print(lua("Server", OFF + 'local c=game.Players:GetPlayers()[1].Character c:PivotTo(CFrame.new(Vector3.new(1.5,105.8,-50)+off)*CFrame.Angles(0,math.pi,0)) return "in"'), lua("Client", SETUP))
    for lv in levels:
        level(lv)
        time.sleep(2)
        for n in names:
            v = {} if n == "live" else variants[n]
            r = lua("Client", '_G.R65D.apply(game:GetService("HttpService"):JSONDecode([==[%s]==])) return "ok"' % json.dumps(v))
            if r != "ok":
                print(r)
            row = []
            for k, (e, t) in VIEWS.items():
                lua("Client", '_G.R65D.cam=CFrame.lookAt(Vector3.new(%s)+_G.R65D.off,Vector3.new(%s)+_G.R65D.off) return 1' % (",".join(map(str, e)), ",".join(map(str, t))))
                time.sleep(1.3)
                im = shot("%d" % len(rows))
                im.save(os.path.join(out, "%s_%s_%s.jpg" % (n, lv, k.replace(" ", ""))), quality=90)
                w, h = im.size
                g = im.convert("L").crop((0, 0, w, int(h * .78)))
                px = sorted(g.resize((100, 60)).tobytes())
                if k[0] == "p" and k[1:].isdigit():
                    k += " posts " + posts(im)
                row.append((k, im, ImageStat.Stat(g).mean[0], px[600], px[3000], px[5400]))
            fps = lua("Client", 'local n,t=0,os.clock() while os.clock()-t<1.5 do game:GetService("RunService").RenderStepped:Wait() n+=1 end return string.format("%.0f fps",n/(os.clock()-t))')
            print("%-8s level %-4s %s | %s" % (n, lv, "  ".join("%s mean %.0f dark %d mid %d bright %d" % (k, m, a, c, d) for k, _, m, a, c, d in row), fps), flush=True)
            rows.append(("%s level %s" % (n, lv), row))
finally:
    level(end)
    lua("Client", 'pcall(function() _G.R65D.apply({}) _G.R65D.cam=nil game:GetService("RunService"):UnbindFromRenderStep("R65View") end) return 1')
    b.close()
    if rows:
        S = Image.new("RGB", (len(VIEWS) * 330, 240 * len(rows)))
        for j, (t, row) in enumerate(rows):
            for i, (k, im, *_) in enumerate(row):
                s = im.resize((330, 240))
                ImageDraw.Draw(s).text((5, 4), t + " " + k, fill=(255, 255, 0))
                S.paste(s, (i * 330, j * 240))
        S.save(os.path.join(out, "sheet.jpg"), quality=88)
