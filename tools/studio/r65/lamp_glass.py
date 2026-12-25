"""The glass of the yard's street lamps and flood poles glows by itself, in the colour of its own light (R65, order of the lead).
Without it the lamps look dead at graphics level 21: the light shines straight down and nothing lights its own glass.

  python tools/studio/r65/lamp_glass.py upload                 one plain white glow map, id in lamp_glass_ids.json
  python tools/studio/r65/lamp_glass.py try OUT S [S ...]      running Play, drives over: one street lamp and two flood poles,
                                                               each strength S, levels 21 and 10, 15 and 40 studs. Run time only
  python tools/studio/r65/lamp_glass.py apply STREET FLOOD     Edit: strength for all street lamps and flood poles (0 = leave
                                                               them), old lenses copied to ServerStorage.BackupR65.LampGlass
  python tools/studio/r65/lamp_glass.py check                  Edit: what the lenses have now

Needs the Studio turn. The glow keeps the painted glass: map x tint x strength on top of the old SurfaceAppearance."""
import json
import os
import sys
import time

sys.path.insert(0, "tools/studio")
import studio_bridge as sb

IDS = "tools/studio/r65/lamp_glass_ids.json"
b = sb.Bridge(150)
sid = b.studio_id("Game")


def tool(name, **k):
    return b.tool(name, dict(k, studio_id=sid))


def lu(code, dm="Client"):
    return str(tool("execute_luau", code=code, datamodel_type=dm, timeout=50)[1])


# every lens of the two kinds: a MeshPart called Lens with a SpotLight in it
LENSES = """local street,flood={},{} for _,l in y:GetDescendants() do if l:IsA("SpotLight") and l.Parent.Name=="Lens" and l.Parent:IsA("MeshPart") then local p=l.Parent
 local list=if p.Parent.Name=="StreetLamp_R12" then street elseif p.Parent.Name=="FloodPole" then flood else nil
 if list and p:FindFirstChildOfClass("SurfaceAppearance") and not table.find(list,p) then table.insert(list,p) end end end
local function glow(p,s) local sa=p:FindFirstChildOfClass("SurfaceAppearance") local l=p:FindFirstChildOfClass("SpotLight")
 sa.EmissiveMaskContent=Content.fromUri("rbxassetid://%s") sa.EmissiveTint=l.Color sa.EmissiveStrength=s end """
PLAY = 'local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local off=y:FindFirstChild("MartyMarker_ShaftHall",true):GetPivot().Position-Vector3.new(-17,104.605,-67) '
EDIT = "local y=workspace.BlackwaterAuthoring.SurfaceYard "


def mask():
    return json.load(open(IDS))["mask"]


what = sys.argv[1]
if what == "upload":
    from PIL import Image

    import kit_upload as k
    png = "C:/Users/chinm/Downloads/BlackWaterModels/R65_drive/lamp_glass_mask.png"  # the folder shared with Studio
    Image.new("RGB", (64, 64), (255, 255, 255)).save(png)
    k.GAME = sid
    got = k.upload(k.Client(timeout=180), png, "Image", "BW_LampGlass_Glow")
    print("glow map", got)
    if got:
        json.dump({"mask": str(got)}, open(IDS, "w"))
elif what == "try":
    out = sys.argv[2]
    os.makedirs(out, exist_ok=True)
    from PIL import Image, ImageDraw
    VIEWS = {"street 15 studs": ((-2, 108, -284), (-7.4, 116, -270)), "street 40 studs": ((1.5, 108, -309), (-5, 113, -270)), "flood 20 and 38 studs": ((0, 108, -106), (0, 117, -70))}
    shots = {}
    lu("for _,g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g:IsA('ScreenGui') and g.Enabled then g:SetAttribute('R65Hid',true) g.Enabled=false end end return 1")
    for v, (c, a) in VIEWS.items():
        lu(PLAY + "local c=game.Players:GetPlayers()[1].Character c:PivotTo(CFrame.new(Vector3.new(%g,105.4,%g)+off)) return 1" % (c[0], c[2] - 6), "Server")
        lu(PLAY + """local RS=game:GetService("RunService") pcall(function() RS:UnbindFromRenderStep("R65Walk") end)
local c=CFrame.lookAt(Vector3.new(%g,%g,%g)+off,Vector3.new(%g,%g,%g)+off) RS:BindToRenderStep("R65Walk",Enum.RenderPriority.Last.Value+50,function() workspace.CurrentCamera.CFrame=c end) return 1""" % (*c, *a))
        for level in ("10", "21"):
            lu("settings().Rendering.QualityLevel=Enum.QualityLevel.Level%s return 1" % level)
            for s in [0.0] + [float(x) for x in sys.argv[3:]]:
                r = lu(PLAY + LENSES % mask() + """local n=0 for _,p in street do local q=p.Position-off if math.abs(q.X+7.4)<.5 and math.abs(q.Z+270)<1 then glow(p,%g) n+=1 end end
for _,p in flood do local q=p.Position-off if (q.X>0 and math.abs(q.Z+90)<3) or (q.X<0 and math.abs(q.Z+70)<3) then glow(p,%g) n+=1 end end return "lenses "..n""" % (s, s))
                time.sleep(1.5 if s else 2.5)
                im = tool("screen_capture", datamodel_type="Client", capture_id="R65glass")[2]
                if im:
                    p = os.path.join(out, "%s_%s_%g.jpg" % (v.split(" studs")[0].replace(" ", "_"), level, s))
                    open(p, "wb").write(im[0][1])
                    shots[v, level, s] = p
        print(v, r[:80], flush=True)
    lu("for _,g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g:GetAttribute('R65Hid') then g:SetAttribute('R65Hid',nil) g.Enabled=true end end pcall(function() game:GetService('RunService'):UnbindFromRenderStep('R65Walk') end) return 1")
    S = [0.0] + [float(x) for x in sys.argv[3:]]
    w, h = 460, 318
    for v in VIEWS:
        W = Image.new("RGB", (len(S) * w, 2 * h))
        for r, level in enumerate(("21", "10")):
            for c, s in enumerate(S):
                if (v, level, s) in shots:
                    im = Image.open(shots[v, level, s]).convert("RGB").resize((w, h))
                    ImageDraw.Draw(im).text((8, h - 18), "%s, level %s, %s" % (v, level, "as saved" if not s else "glow %g" % s), fill=(255, 255, 0))
                    W.paste(im, (c * w, r * h))
        W.save(os.path.join(out, "glass_%s.jpg" % v.split()[0] + ("" if v.startswith("flood") else v.split()[1]) + ".jpg"), quality=90)
elif what == "apply":
    street, flood = float(sys.argv[2]), float(sys.argv[3])
    print(lu(EDIT + LENSES % mask() + """local ss=game:GetService("ServerStorage") local box=ss.BackupR65:FindFirstChild("LampGlass")
if box then return "there is a backup already, nothing done" end
box=Instance.new("Folder") box.Name="LampGlass" local n={0,0}
for k,set in {{street,%g},{flood,%g}} do if set[2]>0 then for _,p in set[1] do
 local c=p:Clone() c.Name="Replaced_Lens" c:SetAttribute("BackupOf",p:GetFullName()) c:SetAttribute("At",p.Position) c.Parent=box glow(p,set[2]) n[k]+=1 end end end
box:SetAttribute("Note","R65 drive: lamp glass before it got its own glow. Undo: EmissiveStrength 1 and an empty EmissiveMaskContent on the lens") box.Parent=ss.BackupR65
return ("street lamps "..n[1]..", flood lenses "..n[2]..", copies "..#box:GetChildren())""" % (street, flood), "Edit")[:300])
else:
    print(lu(EDIT + LENSES % "0" + """local t={} for k,list in {street=street,flood=flood} do for _,p in list do local sa=p:FindFirstChildOfClass("SurfaceAppearance") local s=k.." glow "..sa.EmissiveStrength.." map "..tostring(sa.EmissiveMaskContent.Uri).." tint "..tostring(sa.EmissiveTint) t[s]=(t[s] or 0)+1 end end
local o={} for s,n in t do o[#o+1]=n.."x "..s end return table.concat(o,"\\n")""", "Edit")[:900])
b.close()
