"""Does a lamp's light go out for a moment when it gets its shadow, and at which graphics level does the street lamp at the
gate go dark? (R65) Needs the Studio turn and a running playtest whose two drives are over (drive.py ... --gate --keep).
Run time only: stopping Play takes everything back.

  python tools/studio/r65/lamp_blink.py levels OUT                    yard's spot, one picture per graphics level 10 to 21
  python tools/studio/r65/lamp_blink.py blink OUT WALKDIR LEVEL...    camera fixed at three places; the lamps that switched on
                                                                      the walk in WALKDIR get their shadow one by one, twice

Read the films with walk_blink.py OUT."""
import os
import sys
import time

# walk_lamps.py does its work on import, so only its helpers are taken from it
SRC = open("tools/studio/r65/walk_lamps.py", encoding="utf-8").read()
exec(compile(SRC[:SRC.index('if what == "walk":')], "walk_lamps.py", "exec"))

OFF = 'local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local off=y:FindFirstChild("MartyMarker_ShaftHall",true):GetPivot().Position-Vector3.new(-17,104.605,-67) '


def stand(x, z, aim):
    lu(OFF + "local c=game.Players:GetPlayers()[1].Character c:PivotTo(CFrame.new(Vector3.new(%g,105.4,%g)+off)*CFrame.Angles(0,math.pi,0)) return 1" % (x, z), "Server")
    lu(OFF + """local RS=game:GetService("RunService") pcall(function() RS:UnbindFromRenderStep("R65Walk") end)
local c=CFrame.lookAt(Vector3.new(%g,108,%g)+off,Vector3.new(%g,%g,%g)+off) RS:BindToRenderStep("R65Walk",Enum.RenderPriority.Last.Value+50,function() workspace.CurrentCamera.CFrame=c end) return 1""" % (x, z, *aim))


def level(n):
    lu("settings().Rendering.QualityLevel=Enum.QualityLevel.Level%s return 1" % n)


# each lamp keeps its shadow for 1.4 s; in the same frame the lamp before it loses its own, as the light script does it
SWITCH = """local want={} for s in ("%s"):gmatch("[^;]+") do want[s]=true end
local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local c=workspace.CurrentCamera.CFrame local at=c.Position+c.LookVector*25 local t={}
for _,l in y:GetDescendants() do if l:IsA("Light") and l.Enabled then local p=l.Parent
 local q=if p:IsA("Attachment") then p.WorldPosition elseif p:IsA("BasePart") then p.Position else nil
 if q and want[("%%.2f,%%.2f,%%.2f"):format(q.X,q.Y,q.Z)] and (q-at).Magnitude<62 then l.Shadows=false t[#t+1]={l,(q-at).Magnitude} end end end
table.sort(t,function(a,b) return a[2]<b[2] end)
local n=math.min(#t,8) workspace:SetAttribute("R65Blink","going")
task.spawn(function() task.wait(1) for turn=1,2 do for i=1,n do local before=t[(i-2)%%n+1][1] if before~=t[i][1] then before.Shadows=false end
 t[i][1].Shadows=true task.wait(1.4) end t[n][1].Shadows=false task.wait(.6) end workspace:SetAttribute("R65Blink","done") end)
return n.." of "..#t.." lamps near" """
VIEWS = {"yard": ((0, -106), (0, 108, -60)), "gate": ((1.5, -290.4), (0, 110.6, -250)), "hall": ((0, -62), (0, 109, -20))}

if what == "blink":
    pos, spots = {}, set()
    for q in open(os.path.join(sys.argv[3], "lamps.txt"), encoding="utf-8").read().splitlines():
        pos[q.split("|")[0]] = q.split("|")[3]
    for q in open(os.path.join(sys.argv[3], "events.txt"), encoding="utf-8").read().splitlines():
        if " Shadows=true" in q:
            spots.add(pos[q.split(" ")[1]])
    note("lamps that get a shadow on the walk: %d" % len(spots))
    recorder()
    lu("workspace:SetAttribute('BWForceTier',3) return 1")  # the light script leaves shadows alone at tier 3
    for n in sys.argv[4:]:
        level(n)
        for v, ((x, z), aim) in VIEWS.items():
            stand(x, z, aim)
            time.sleep(2)
            film(True, v + n)
            note("%s %s: %s" % (v, n, lu(SWITCH % ";".join(sorted(spots)))[:120]))
            for _ in range(36):
                if "done" in lu("return workspace:GetAttribute('R65Blink')"):
                    break
                time.sleep(.6)
            film(False, v + n)
    lu("workspace:SetAttribute('BWForceTier',nil) return 1")
    hands_off()
    collect()
else:
    stand(1.5, -290.4, (0, 110.6, -250))
    for k, n in enumerate(list(range(10, 22)) + [10]):   # 10 once more at the end: the first picture must come back
        level(n)
        time.sleep(1.6)
        im = tool("screen_capture", datamodel_type="Client", capture_id="R65level")[2]
        name = "level_%02d%s.jpg" % (n, "_again" if k == 12 else "")
        if im:
            open(os.path.join(out, name), "wb").write(im[0][1])
        note(name)
    hands_off()
b.close()
