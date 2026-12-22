"""Crawl every Floor 3 vent with ordinary key input (E, W), in a playtest you started on Floor 3.

  python tools/studio/r53/vent_walk.py [31A 31B ...]     (hold the Studio turn; Game in Play, Floor 3 open)

The character is put in front of each cover by the server; everything after that is real input.
"""
import os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge

B = Bridge()


SID = B.studio_id("Game")


def tool(name, **a):
    ok, text, _ = B.tool(name, a)
    return text if ok else "ERROR " + text


def luau(code, dm):
    return tool("execute_luau", studio_id=SID, datamodel_type=dm, code=code)


def keys(*acts):
    out = []
    for a in acts:
        if isinstance(a, int):
            out.append({"action": "wait", "wait_time_ms": a})
        else:
            out.append({"action": "keyDown" if a[0] == "+" else "keyUp", "key_code": a[1:]})
    tool("user_keyboard_input", studio_id=SID, datamodel_type="Client", actions=out)


FIND = """local l=workspace.Runtime.DescentEnvironment.Level3 local R={}
for _,d in l.Ventilation:GetDescendants() do local r=d:GetAttribute('Ref') if r then R[r]=d end end
local c,m,far,fc=R['VentCover%s'],R['VentMouth%s'],R['VentMouth%s'],R['VentCover%s'] local p=game.Players:GetPlayers()[1]
"""
runs = sys.argv[1:] or [f"{r}{e}" for r in range(31, 37) for e in "AB"]
res = []
for key in runs:
    other = key[:2] + ("B" if key[2] == "A" else "A")
    f = FIND % (key, key, other, other)
    luau("for _,a in {'EHInVent','EHVentAt','EHVentEnd'} do game.Players:GetPlayers()[1]:SetAttribute(a,nil) end task.wait(1.5)", "Server")
    where = luau(f + """
local route=l.Ventilation:GetChildren() local open for _,r in route do if tostring(r:GetAttribute('VentId'))=='%s' then open=r:GetAttribute('Cover%sOpenAt') end end
local mp=m.Position local away=(m.CFrame.LookVector*-1) if not open then away=(c.Position-mp).Unit end
local rp=RaycastParams.new() rp.FilterDescendantsInstances={p.Character}
local hit=workspace:Raycast(mp+away*4,Vector3.new(0,-20,0),rp) if not hit then return 'NO FLOOR' end
local pos=hit.Position+Vector3.new(0,3.6,0) p.Character:PivotTo(CFrame.lookAt(pos,Vector3.new(mp.X,pos.Y,mp.Z)))
return (open and 'open ' or 'closed ')..hit.Instance.Name..' drop '..string.format('%%.1f',mp.Y-hit.Position.Y)""" % (key[:2], key[2]), "Server")
    luau(f + """
_G.vstop=(_G.vstop or 0)+1 local me=_G.vstop
task.spawn(function() local t0=os.clock() while _G.vstop==me and os.clock()-t0<40 do local cam=workspace.CurrentCamera
 local pos=p.Character:GetPivot().Position local out=-far.CFrame.LookVector
 local tgt=m.Position if p:GetAttribute('EHInVent') then local off=(pos-far.Position)*Vector3.new(1,0,1) off-=out*off:Dot(out) tgt=off.Magnitude<1.3 and Vector3.new(pos.X,far.Position.Y,pos.Z)+out*8 or far.Position-out*2.2 end
 cam.CFrame=CFrame.lookAt(cam.CFrame.Position,tgt) game:GetService('RunService').RenderStepped:Wait() end end)""", "Client")
    time.sleep(2.2)
    if where.find("closed") >= 0:
        keys("+E", 2300, "-E", 900)
    opened = luau(f + "return tostring(m:GetAttribute('EHInteractionEnabled'))", "Server")
    keys("+E", 700, "-E", 1500)
    inv = luau(f + "return tostring(p:GetAttribute('EHInVent'))", "Server")
    keys("+W", 50)
    out = luau(f + """local t0=os.clock() while os.clock()-t0<7 and p:GetAttribute('EHInVent') do task.wait(.1) end
local t=os.clock()-t0 task.wait(.4) local pos=p.Character:GetPivot().Position
return string.format('left=%s after %.1fs, %.1f studs from far mouth, %.1f from near, health %s',tostring(p:GetAttribute('EHInVent')==nil),t,(pos-far.Position).Magnitude,(pos-m.Position).Magnitude,p.Character.Humanoid.Health)""", "Server")
    keys("-W", 200)
    if out.startswith("left=false"):  # the far cover is still shut: open it from inside, then crawl out
        keys("+E", 2400, "-E", 700, "+W", 50)
        out += " | far cover from inside: " + luau(f + """local t0=os.clock() while os.clock()-t0<6 and p:GetAttribute('EHInVent') do task.wait(.1) end
task.wait(.4) return 'left='..tostring(p:GetAttribute('EHInVent')==nil)..string.format(', %.1f studs past',(p.Character:GetPivot().Position-far.Position).Magnitude)""", "Server")
        keys("-W", 200)
    luau("_G.vstop=(_G.vstop or 0)+1", "Client")
    line = f"{key}->{other} | {where} | climb enabled {opened} | in vent {inv} | {out}"
    print(line, flush=True)
    res.append(line)
