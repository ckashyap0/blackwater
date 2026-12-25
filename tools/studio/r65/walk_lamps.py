"""The walk from the parked car to the lift, with a film and a log of every lamp (R65). Needs the Studio turn and a running
playtest whose two drives are over (drive.py ... --gate --keep). Changes nothing in the place.

  python tools/studio/r65/walk_lamps.py walk OUT             car, road, once round at the gate, through it, lift hall
  python tools/studio/r65/walk_lamps.py spot OUT             the dark street lamp: yard's spot, looked at again and again
  python tools/studio/r65/walk_lamps.py stand OUT [SECONDS]  stand still where the player is and film

Read the films with walk_read.py."""
import json
import os
import shutil
import sys
import time

sys.path.insert(0, "tools/studio")
import studio_bridge as sb

what, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
b = sb.Bridge(120)
sid = b.studio_id("Game")
T0 = time.time()


def tool(name, **k):
    return b.tool(name, dict(k, studio_id=sid))


def lu(code, dm="Client", t=50):
    return str(tool("execute_luau", code=code, datamodel_type=dm, timeout=t)[1])


def note(s):
    line = "%6.1f %s" % (time.time() - T0, s)
    print(line, flush=True)
    open(os.path.join(out, "notes.txt"), "a", encoding="utf-8").write(line + "\n")


def film(on, name):
    ok, t, _ = tool("video_capture", is_start=on, datamodel_type="Client")
    note("film %s %s %s" % (name, "on" if on else "off", t[:160].replace("\n", " ")))
    if not on:
        try:
            src = os.path.dirname(json.loads(t[t.find("{"):])["artifacts"]["manifest"])
            shutil.copytree(src, os.path.join(out, name + "_video"), dirs_exist_ok=True)
        except (ValueError, KeyError, OSError) as e:
            note("film not copied: %s" % e)


# The real character walks at the speed the game gives it. The camera looks where it walks, turning like a player does,
# and turns once round at the end of a piece when "spin" is asked for.
WALK = """
local RS=game:GetService("RunService") local p=game.Players.LocalPlayer local ch=p.Character local hum=ch.Humanoid
local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local off=y:FindFirstChild("MartyMarker_ShaftHall",true):GetPivot().Position-Vector3.new(-17,104.605,-67)
local pts={%s} local spin=%s
pcall(function() RS:UnbindFromRenderStep("R65Walk") end)
workspace:SetAttribute("R65WalkState","going")
local i,yaw,spun,last,lastAt,t0=1,nil,0,ch.HumanoidRootPart.Position,os.clock(),os.clock()
local function done(s) workspace:SetAttribute("R65WalkState",s) hum:Move(Vector3.zero,false) end
RS:BindToRenderStep("R65Walk",Enum.RenderPriority.Last.Value+50,function(dt)
 local r=ch:FindFirstChild("HumanoidRootPart") if not r then return end
 local cam=workspace.CurrentCamera
 if not yaw then local l=cam.CFrame.LookVector yaw=math.atan2(-l.X,-l.Z) end
 local goal=pts[i] local want=yaw
 if goal then
  local d=Vector3.new(goal.X+off.X-r.Position.X,0,goal.Z+off.Z-r.Position.Z)
  if d.Magnitude<1.5 then i+=1 if not pts[i] then hum:Move(Vector3.zero,false) if spin<=0 then done("arrived") end end
  else
   want=math.atan2(-d.X,-d.Z) hum:Move(d.Unit,false)
   if (r.Position-last).Magnitude>1 then last=r.Position lastAt=os.clock()
   elseif os.clock()-lastAt>2.5 then done(("stuck at %%.1f,%%.1f"):format(r.Position.X-off.X,r.Position.Z-off.Z)) i=#pts+1 spin=0 end
  end
  local diff=(want-yaw+math.pi)%%(2*math.pi)-math.pi local step=math.rad(110)*dt
  yaw+=math.clamp(diff,-step,step)
 elseif spin>0 and spun<math.pi*2 then
  local step=math.pi*2/spin*dt spun+=step yaw+=step
  if spun>=math.pi*2 then done("arrived") end
 end
 local eye=r.Position+Vector3.new(0,1.6,0)
 cam.CFrame=CFrame.new(eye)*CFrame.Angles(0,yaw,0)*CFrame.Angles(math.rad(1),0,0)
end)
return "walking, speed "..hum.WalkSpeed.." from "..tostring(ch.HumanoidRootPart.Position-off)"""


def walk(pts, spin=0, limit=27):
    code = WALK % (",".join("Vector3.new(%g,0,%g)" % q for q in pts), spin)
    note(lu(code)[:200])
    t = time.time()
    while time.time() - t < limit:
        r = lu("for i=1,40 do local s=workspace:GetAttribute('R65WalkState') if s~='going' then return s end task.wait(.05) end return 'going'")
        if "going" not in r:
            break
    note("piece over: " + r[:80])
    return r


def way(x, z):
    """The way a player would take from here to x, z (Roblox's own path finding), as corner points."""
    r = lu("""local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local off=y:FindFirstChild("MartyMarker_ShaftHall",true):GetPivot().Position-Vector3.new(-17,104.605,-67)
local root=game.Players.LocalPlayer.Character.HumanoidRootPart local path=game:GetService("PathfindingService"):CreatePath({AgentRadius=2.2,AgentHeight=5,AgentCanJump=false})
path:ComputeAsync(root.Position,Vector3.new(%g,root.Position.Y-off.Y-3,%g)+off) local w=path:GetWaypoints() local t={path.Status.Name} local dir
for i=2,#w do local d=(w[i].Position-w[i-1].Position)*Vector3.new(1,0,1) if d.Magnitude>.1 then d=d.Unit if (not dir or d:Dot(dir)<.985) and i>2 then local q=w[i-1].Position-off t[#t+1]=("%%.1f,%%.1f"):format(q.X,q.Z) end dir=d end end
return table.concat(t," ")""" % (x, z)).strip().strip('"')
    note("way: " + r[:300])
    q = r.split(" ")
    pts = [tuple(float(v) for v in c.split(",")) for c in q[1:] if "," in c] if q[0] == "Success" else []
    return pts + [(x, z)]


def hands_off():
    lu("pcall(function() game:GetService('RunService'):UnbindFromRenderStep('R65Walk') end) return 1")


def collect():
    lu("local w=game.ReplicatedStorage.R65Walk w:SetAttribute('Flush',w:GetAttribute('Flush')+1) task.wait(.2) return 1")
    names = lu("local t={} for _,v in game.ReplicatedStorage.R65Walk:GetChildren() do t[#t+1]=v.Name..'='..#v.Value end table.sort(t) return table.concat(t,',')").strip().strip('"')
    text = {}
    for item in names.split(","):
        n, size = item.split("=")
        for i in range(0, int(size), 60000):
            r = lu("return '['..game.ReplicatedStorage.R65Walk['%s'].Value:sub(%d,%d)..']'" % (n, i + 1, i + 60000))
            s = r[r.find("[") + 1:r.rfind("]")]
            text[n[:-4]] = text.get(n[:-4], "") + s
    for k, s in text.items():
        open(os.path.join(out, k + ".txt"), "w", encoding="utf-8", newline="\n").write(s)
    note("log: " + ", ".join("%s %d" % (k, len(s)) for k, s in text.items()))


def recorder():
    note(lu(open("tools/studio/r65/walk_rec.luau", encoding="utf-8").read())[:200])


GATE = """local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local p=game.Players:GetPlayers()[1]
p:SetAttribute("EHMartyTalkedGate",true) p:SetAttribute("EHMartyTalkAt",1)
y:FindFirstChild("KeycardReader",true):FindFirstChild("Reader_Body",true):SetAttribute("EHInstalledItem","SiteKeycard") return "card in""" + '"'
OPEN = """local r=game.ReplicatedStorage.Game:FindFirstChild("GateRequest",true) r:FireServer()
local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) for i=1,60 do if y:GetAttribute("GateOpenedAt") then return "gate opens" end task.wait(.05) end return "gate did not open" """
CUT = """local p=game.Players.LocalPlayer local seen=false for i=1,%d do local c=p:GetAttribute("EHCinematic") if c then seen=true elseif seen then return "cut over" end task.wait(.05) end return "no end of a cut, seen "..tostring(seen)"""

if what == "walk":
    recorder()
    film(True, "road")
    walk(way(-3, -259), spin=6)
    film(False, "road")
    note(lu(GATE, "Server"))
    hands_off()
    film(True, "gate")
    note(lu(OPEN)[:120])
    note(lu(CUT % 300)[:80])
    walk([(0, -254), (0, -216)], limit=14)
    film(False, "gate")
    note(lu("local y=workspace.Runtime:FindFirstChild('SurfaceYard',true) for i=1,400 do if y:GetAttribute('GateClosedAt') then return 'gate closes' end task.wait(.05) end return 'gate stays open'"))
    hands_off()
    film(True, "yard")
    note(lu(CUT % 200)[:80])
    walk([(0, -63)], limit=26)
    film(False, "yard")
    time.sleep(1)
    film(True, "hall")
    walk([(0, -40), (0, -19)], spin=7)
    film(False, "hall")
    hands_off()
    collect()
elif what == "spot":
    # yard's three pictures: come from somewhere, stand at the spot, look at the lamp; here 6 times, once from each side
    HOLD = """local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local off=y:FindFirstChild("MartyMarker_ShaftHall",true):GetPivot().Position-Vector3.new(-17,104.605,-67)
local RS=game:GetService("RunService") pcall(function() RS:UnbindFromRenderStep("R65Walk") end)
local c=CFrame.lookAt(Vector3.new(%g,%g,%g)+off,Vector3.new(%g,%g,%g)+off) RS:BindToRenderStep("R65Walk",Enum.RenderPriority.Last.Value+50,function() workspace.CurrentCamera.CFrame=c end) return "camera held" """
    GO = """local y=workspace.Runtime:FindFirstChild("SurfaceYard",true) local off=y:FindFirstChild("MartyMarker_ShaftHall",true):GetPivot().Position-Vector3.new(-17,104.605,-67)
local c=game.Players:GetPlayers()[1].Character c:PivotTo(CFrame.new(Vector3.new(%g,105.4,%g)+off)*CFrame.Angles(0,math.pi,0)) return "there" """
    recorder()
    away = [(0, -372), (0, -256), (0, -372), (0, -256), (0, -330), (0, -256)]
    for i, (x, z) in enumerate(away):
        if i % 3 == 0:                                   # Studio cuts a film off after 30 s
            film(True, "spot%d" % (i // 3 + 1))
        lu(GO % (x, z), "Server")
        lu(HOLD % (x, 108, z, x, 108, z + 20))
        time.sleep(1.2)
        lu(GO % (1.5, -290.4), "Server")
        lu(HOLD % (1.5, 108, -290.4, 0, 110.6, -250))
        note("at the spot, time %d" % i)
        time.sleep(2.6)
        if i % 3 == 2:
            film(False, "spot%d" % (i // 3 + 1))
    hands_off()
    collect()
elif what == "stand":
    recorder()
    film(True, "stand")
    time.sleep(float(sys.argv[3]) if len(sys.argv) > 3 else 25)
    film(False, "stand")
    collect()
b.close()
