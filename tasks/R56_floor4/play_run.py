"""R56: drives Floor 4 in a playtest THIS session started, no pictures needed. Jobs go through the real remotes.
python tasks/R56_floor4/play_run.py setup|jobs|restart_run|restart_stand|log|stop   (saved to play_<step>.txt)
restart_run: leave the core room for 7 s, come back, finish, then sprint to the lift.
restart_stand: the same, then stand still and get caught."""
import os, re, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "tools", "studio"))
from studio_bridge import Bridge

b = Bridge(timeout=100); sid = b.studio_id("Game"); T0 = time.time()
HERE = os.path.dirname(os.path.abspath(__file__)); step = sys.argv[1]
F = open(os.path.join(HERE, "play_%s.txt" % step), "a", encoding="utf-8")


def say(*a):
    s = "[%6.1f] " % (time.time() - T0) + " ".join(str(x) for x in a)
    print(s, flush=True); F.write(s + "\n"); F.flush()


PRE = """
local L local env=workspace:FindFirstChild('Runtime') and workspace.Runtime:FindFirstChild('DescentEnvironment')
for _,m in (env and env:GetChildren() or {}) do if m:GetAttribute('EncounterId')=='Level4' then L=m end end
local function Ref(n) if not L then return end local h=L:FindFirstChild(n) if h then return h end
 for _,d in L:GetDescendants() do if d:GetAttribute('Ref')==n then return d end end end
local P=game.Players:GetPlayers()[1] local R=P and P.Character and P.Character:FindFirstChild('HumanoidRootPart')
"""


def run(dm, code):
    ok, t, _ = b.tool("execute_luau", {"code": PRE + code, "datamodel_type": dm, "studio_id": sid})
    return t if ok else "ERR " + t


S = lambda c: run("Server", c)
C = lambda c: run("Client", c)

STATE = """return table.concat({'stage='..tostring(L and L:GetAttribute('Stage')),'text='..tostring(L and L:GetAttribute('TaskText')),
'done='..tostring(L and L:GetAttribute('JobsDone')),'reboot='..tostring(L and L:GetAttribute('RebootProgress')),
'life='..tostring(P and P:GetAttribute('EHLifeState')),'pos='..tostring(R and R.Position)},' | ')"""

LOG = """
if not L then return 'no floor' end
local v=game.ServerStorage:FindFirstChild('R56Log') if v then return 'on' end
v=Instance.new('StringValue') v.Name='R56Log' v.Parent=game.ServerStorage
local t0=os.clock() local function put(s) v.Value=v.Value..string.format('%.1f %s\\n',os.clock()-t0,s) end
local skip={TaskRevision=1,RebootProgress=1,TaskTargets=1,TaskTarget=1,MartyPos=1,MartyYaw=1,MartySpeed=1,R56n=1}
local function hook(i,tag) i.AttributeChanged:Connect(function(a) if not skip[a] then put(tag..a..'='..tostring(i:GetAttribute(a))) end end) end
hook(L,'') hook(P,'P.') return 'log on'"""

NEAR = """
local t=Ref('%s') if not t then return 'no ref' end local c=t:IsA('BasePart') and t.Position or t:GetPivot().Position
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.FilterDescendantsInstances={P.Character} rp.RespectCanCollide=true
local best for d=3,7 do for a=0,23 do local o=Vector3.new(math.cos(a*math.pi/12),0,math.sin(a*math.pi/12))*d
 local h=workspace:Raycast(c+o+Vector3.new(0,1.5,0),Vector3.new(0,-14,0),rp)
 if h and h.Position.Y<c.Y+1 then
  local eye=h.Position+Vector3.new(0,4.5,0) local los=workspace:Raycast(eye,c-eye,rp)
  local bad=0 for _,q in workspace:GetPartBoundsInBox(CFrame.new(h.Position+Vector3.new(0,3,0)),Vector3.new(2,4,2)) do if q.CanCollide and not q:IsDescendantOf(P.Character) then bad+=1 end end
  local ok=(not los) or los.Instance==t or (t.Parent:IsA('Model') and los.Instance:IsDescendantOf(t.Parent))
  local s=(ok and 100 or 0)-bad*20-d if not best or s>best.s then best={s=s,p=h.Position,los=ok,bad=bad} end
 end end end
if not best then return 'no spot' end
P.Character:PivotTo(CFrame.lookAt(best.p+Vector3.new(0,3.1,0),Vector3.new(c.X,best.p.Y+3.1,c.Z)))
return 'at '..tostring(best.p)..' los='..tostring(best.los)..' blocked='..best.bad..' label='..tostring(t:GetAttribute('EHInteractionLabel'))"""


SPOT = {"DialDesk": (0, 23.7, -95.5, 0, -101)}  # in front of the gauges (NEAR picked the desk top)


def act(ref, hold, iid=None):
    S("if R then R.Anchored=false end return 1")
    if ref in SPOT:
        r = S("P.Character:PivotTo(CFrame.lookAt(Vector3.new(%s,%s,%s),Vector3.new(%s,23.7,%s))) return 'spot'" % SPOT[ref])
    else: r = S(NEAR % ref)
    time.sleep(.5)
    idc = "'%s'" % iid if iid else "(Ref('%s') and Ref('%s'):GetAttribute('EHInteractionId'))" % (ref, ref)
    q = C("""local id=%s if not id then return 'no id' end local N=game.ReplicatedStorage.Game.Network local e=P:GetAttribute('EHCharacterEpoch')
local n=P:GetAttribute('R56n') or 600000
local function f(a) n+=1 P:SetAttribute('R56n',n) N.ClientAction:FireServer({schemaVersion=5,requestId=n,action=a,payload={characterEpoch=e,interactionId=id}}) end
f('BeginInteraction') local t=os.clock() while os.clock()-t<%f do task.wait(.4) f('ContinueInteraction') end f('EndInteraction') return 'sent '..id""" % (idc, hold))
    say("act", ref, r, q); time.sleep(.3)


CCTV = """local g=P.PlayerGui:FindFirstChild('MartyF4CCTV') local near,bd=nil,1e9
for _,d in L:GetDescendants() do if d:IsA('BasePart') and (d.Name:find('CRT') or d.Name:find('Screen')) then
 local x=(d.Position-Vector3.new(99,24,-66)).Magnitude if x<bd then near,bd=d,x end end end
local vf=g and g:FindFirstChild('Feed',true) local cc=L:FindFirstChild('MartyF4') and L.MartyF4:FindFirstChild('CCTV') local cam=cc and cc:FindFirstChild('Camera')
return 'gui='..tostring(g)..' enabled='..tostring(g and g.Enabled)..' adornee='..tostring(g and g.Adornee)..' feedParts='..tostring(vf and #vf:GetDescendants())
..' nearest='..tostring(near and near.Name)..' dist='..string.format('%.1f',bd)..' at='..tostring(near and near.Position)..' cam='..tostring(cam and cam.Position)
..' viewport='..tostring(workspace.CurrentCamera.ViewportSize)"""
TASK = """local N=game.ReplicatedStorage.Game.Network local id=P:GetAttribute('EHL4Task') local s=P:GetAttribute('EHL4TaskSerial')
if not id then return 'no window' end N.Level4Task:FireServer('Done',id,s,%s) return 'fired '..id"""
WIRES = "(function() local a={} local j=0 for x in L:GetAttribute('WireOrder'):gmatch('%d+') do j+=1 a[tonumber(x)]=j end return a end)()"
DIALS = "(function() local w={} for x in L:GetAttribute('DialTargets'):gmatch('%d+') do w[#w+1]=tonumber(x) end return w end)()"
MARTY = """local out={} local seen={} local list={L} for _,d in L:GetDescendants() do if d:GetAttribute('MartyState')~=nil then table.insert(list,d) end end
for _,i in list do for k,v in i:GetAttributes() do if k:find('^Marty') then out[#out+1]=k..'='..tostring(v) end end end
table.sort(out) return table.concat(out,' ')..' me='..tostring(R and R.Position)..' life='..tostring(P:GetAttribute('EHLifeState'))"""


def setup():
    ok, t, _ = b.tool("get_studio_state", {"studio_id": sid}); say("before", t[:160])
    if "Mode: Play" not in t: say("run boot.py first (starts the playtest and repairs the running copy)"); return
    D = "local f=game.ServerScriptService:FindFirstChild('ElevatorDebug',true) return f and tostring(f:Invoke('%s')) or 'nodebug'"
    for _ in range(14):
        r = S(D % "SkipIntro"); say("SkipIntro", r[:120])
        if "Phase:" in r and "Intro" not in r: break
        time.sleep(6)
    for _ in range(40):
        if "stage=nil" not in S(STATE): break
        say("SkipFloor", S(D % "SkipFloor")[:80]); time.sleep(4)
    a = ""
    for _ in range(30):
        a = S("return tostring(L and L:GetAttribute('TaskActive'))")
        if "true" in a: break
        time.sleep(2)
    say("task active", a); say(S(LOG)); say(S(STATE))
    say(S("local c=Ref('RebootZone') return 'RebootZone '..tostring(c and c.Position)")); say("cctv", C(CCTV))


def jobs(rest=False):
    if not rest:
        say(S("""local n for _,x in game:GetService('CollectionService'):GetTagged('MartyNPC') do if x:IsDescendantOf(L) and x:GetAttribute('TalkSets')=='L4' then n=x end end
    if not n then return 'no marty' end local p=n:GetPivot().Position P.Character:PivotTo(CFrame.new(p.X,R.Position.Y,p.Z+6)) return 'marty '..tostring(p)"""))
        time.sleep(1); t = time.time(); say(C("game.ReplicatedStorage.Game.Network.MartyTalk:FireServer() return 'talk'"))
        while "Talk to Marty" in S(STATE) and time.time() - t < 60: time.sleep(.5)
        say("talk gate opened after %.1f s" % (time.time() - t), S(STATE))
        act("Keycard", .9); say(S(STATE)); act("CardReader", 1.4); time.sleep(2.5); say(S(STATE))
        if step == "open": return
        act("UploadTerminal", .7, "BW4JobUpload"); say("task", S("return tostring(P:GetAttribute('EHL4Task'))"))
        S("P.Character:PivotTo(P.Character:GetPivot()+Vector3.new(25,0,0)) return 1"); time.sleep(.8)
        say("25 studs away, task", S("return tostring(P:GetAttribute('EHL4Task'))"))
    act("UploadTerminal", .7, "BW4JobUpload"); time.sleep(5.2); say(C(TASK % "nil")); time.sleep(.5); say(S(STATE))
    o = [int(x) for x in S("return L:GetAttribute('BreakerOrder')").replace('"', "").strip().split(",")]; say("order", o)
    for k in (o[0], o[2]): act("BreakerHit%d" % k, 1.1, "BW4Breaker%d" % k)
    say("wrong lever:", S("return tostring(P:GetAttribute('EHL4Toast'))"))
    act("WirePanel", .7, "BW4JobWires"); say(C(TASK % WIRES)); time.sleep(.5); say(S(STATE))
    act("RadioSet", .7, "BW4JobRadio"); time.sleep(3); say("cctv beside the desk", C(CCTV))
    say(C(TASK % "L:GetAttribute('RadioFrequency')")); time.sleep(2); say(S(STATE)); say("cctv", C(CCTV))
    act("DialDesk", .7, "BW4JobDials"); say(C(TASK % DIALS)); time.sleep(.5); say(S(STATE))
    for k in o: act("BreakerHit%d" % k, 1.1, "BW4Breaker%d" % k)
    say(S(STATE))
    for _ in range(1 if rest else 18): say("dark", S(MARTY)[:420]); time.sleep(2)


def restart(ran):
    act("RebootButton", 1.6, "BW4Reboot"); say(S(STATE)); time.sleep(4)
    S("P.Character:PivotTo(CFrame.new(0,R.Position.Y,-135)) return 1"); say("left the core room")
    for _ in range(7): time.sleep(.8); say("outside", S("return tostring(L:GetAttribute('RebootProgress'))"), S(MARTY)[:320])
    say("back in", S("P.Character:PivotTo(CFrame.new(8,23.7,-172)) return tostring(P.Character:GetPivot().Position)")); s = ""
    for _ in range(26):
        time.sleep(1.5); s = S(STATE)
        if "stage=Lift" in s: break
    say(s); t = time.time()
    while "text=..." not in S(STATE) and time.time() - t < 20: time.sleep(.3)
    say("chase text %.1f s after 100%%" % (time.time() - t))
    if ran:
        say(C("""local h=P.Character:FindFirstChildOfClass('Humanoid') local n=(P:GetAttribute('R56n') or 600000)+1 P:SetAttribute('R56n',n)
game.ReplicatedStorage.Game.Network.ClientAction:FireServer({schemaVersion=5,requestId=n,action='BeginSprint',payload={characterEpoch=P:GetAttribute('EHCharacterEpoch')}})
local path=game:GetService('PathfindingService'):CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=false}) path:ComputeAsync(R.Position,Vector3.new(0,R.Position.Y-2,-5))
if path.Status~=Enum.PathStatus.Success then return 'nopath' end
task.spawn(function() local t0=os.clock() for _,w in path:GetWaypoints() do local t=os.clock()
 repeat h:MoveTo(w.Position) task.wait(.05) until (Vector3.new(w.Position.X,0,w.Position.Z)-Vector3.new(R.Position.X,0,R.Position.Z)).Magnitude<2.5 or os.clock()-t>4 end
 P:SetAttribute('R56RunSeconds',os.clock()-t0) end) return 'running '..#path:GetWaypoints()"""))
    for _ in range(34):
        say("chase", re.sub(r"Marty(At|Glow|LastPos|SilentUntil|SnapAt|VanishAt|Yaw)=(-?[\d.]+(, )?)+|MartyGlow=true", "", S(MARTY))[:200], S("return 'spd '..tostring(R and R.AssemblyLinearVelocity.Magnitude)")); time.sleep(.5)
    if ran: say("run seconds", C("return tostring(P:GetAttribute('R56RunSeconds'))"))
    say(S(STATE))


if step == "setup": setup()
elif step in ("jobs", "open"): jobs()
elif step == "jobs2": jobs(True)
elif step == "door":
    for _ in range(3):
        if "stage=Keycard" not in S(STATE): break
        act("Keycard", 1.2); act("CardReader", 1.6); time.sleep(2.5); say(S(STATE))
elif step == "restart_run": restart(True)
elif step == "restart_stand": restart(False)
elif step == "log": say(S("local v=game.ServerStorage:FindFirstChild('R56Log') return v and v.Value or 'none'"))
elif step == "stop": say(b.tool("start_stop_play", {"is_start": False, "studio_id": sid})[1][:100])
if __name__ == "__main__": b.close()
