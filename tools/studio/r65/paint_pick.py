"""Pictures of the yard's and lift doors' parts that had two paints.
paint_pick.py each OUT    in Play: every part with paint A alone, then paint B alone (this screen only; stop Play afterwards)
paint_pick.py asis OUT    in Play: the parts as the game shows them (after the fix, once per fresh start)"""
import io,sys,time,os
sys.path.insert(0,'tools/studio');import studio_bridge as sb
from PIL import Image,ImageDraw
mode,out=sys.argv[1:3];b=sb.Bridge(100);sid=b.studio_id('Game')
def L(c,d='Client'):
    ok,t,*_=b.tool('execute_luau',{'code':c,'datamodel_type':d,'studio_id':sid})
    if not ok: raise SystemExit(t)
    return t.strip().strip('"').replace('\\n','\n')
print(L("""local E=workspace.Runtime.DescentEnvironment _G.P={parts={}} for _,n in {'PumpSkid_Rail','Kiosk_Metal','DoorL_Trim','DoorR_Trim','Prop_CRT_BackPanel','Stall_Phone'} do for _,d in workspace:GetDescendants() do if d.Name==n and d:IsA('MeshPart') and (n:sub(1,4)~='Door' or d:FindFirstAncestor('Elevator')) then local s={} for _,x in d:GetChildren() do if x:IsA('SurfaceAppearance') then s[#s+1]=x:Clone() end end table.sort(s,function(a,b) return a.ColorMap>b.ColorMap end) _G.P.parts[#_G.P.parts+1]={d=d,s=s} end end end
local p=Instance.new('Part') p.Anchored=true p.CanCollide=false p.CanQuery=false p.Transparency=1 p.Size=Vector3.one*.1 local l=Instance.new('PointLight') l.Range=22 l.Brightness=1.3 l.Parent=p p.Parent=workspace _G.P.l=p
game:GetService('RunService'):BindToRenderStep('R65P',2090,function() if _G.P.cam then workspace.CurrentCamera.CFrame=_G.P.cam p.CFrame=_G.P.cam*CFrame.new(1,1.5,0) end end)
local o={} for _,q in _G.P.parts do o[#o+1]=q.d:GetFullName():sub(-60)..' '..tostring(q.d.Position)..' paints '..#q.s end return table.concat(o,'\\n')"""))
VIEWS=(('rail','PumpSkid_Rail','Vector3.new(-8,3,7)'),('kiosk','Kiosk_Metal','Vector3.new(-7,2,-10)'),('monitor back','Prop_CRT_BackPanel','Vector3.new(-1.2,.7,-1.6)'),('phone','Stall_Phone','Vector3.new(1.1,1.2,.9)'),('door, copies in the yard','DoorL_Trim','Vector3.new(0,0,-13)'))
# The lift is never entered: that starts the ride. Copies of both leaves stand closed in the yard, on this screen only.
DOOR="""if _G.P.dc then _G.P.dc:Destroy() end local m=Instance.new('Model') local L=workspace.Runtime.DescentEnvironment.Elevator.Doors for _,v in {{L.LeftLeafVisual,7.9},{L.RightLeafVisual,-7.9}} do for _,d in v[1]:GetDescendants() do if d:IsA('BasePart') then local c=d:Clone() c.Anchored=true c.CanCollide=false c.CanQuery=false c.CFrame=d.CFrame+Vector3.new(v[2],2,-60) c.Parent=m end end end m.Parent=workspace _G.P.dc=m return m.Parent.Name"""
states=('A','B') if mode=='each' else ('asis',)
W=Image.new('RGB',(560*len(states),len(VIEWS)*395));g=ImageDraw.Draw(W)
try:
    for j,s in enumerate(states):
        if s!='asis': print(s,L("local o={} for _,q in _G.P.parts do for _,x in q.d:GetChildren() do if x:IsA('SurfaceAppearance') then x:Destroy() end end q.s[%d]:Clone().Parent=q.d o[#o+1]=q.d.Name..' '..(q.s[%d] and q.s[%d].ColorMap or '-') end return table.concat(o,' | ')"%((j+1,)*3)))
        L(DOOR)
        for i,(t,n,off) in enumerate(VIEWS):
            r=L("for _,q in _G.P.parts do if q.d.Name=='%s' then local a=q.d.Position local e=a+%s if ('%s'):find('door') then a=Vector3.new(0,a.Y+2,a.Z-60) e=a+Vector3.new(0,0,-13) end _G.P.cam=CFrame.lookAt(e,a) return e.X..','..e.Y..','..e.Z end end return 'none'"%(n,off,t))
            if r=='none': print(t,'missing');continue
            x,y,z=map(float,r.split(','))
            L("local h=game.Players:GetPlayers()[1].Character.HumanoidRootPart h.Anchored=true h.Parent:PivotTo(CFrame.new(%f,%f,%f)) return 1"%(x,y-2,z),'Server');time.sleep(5)
            im=Image.open(io.BytesIO(b.tool('screen_capture',{'studio_id':sid,'datamodel_type':'Client','capture_id':'pp%d%d'%(i,j)})[2][0][1])).convert('RGB').resize((556,384))
            W.paste(im,(j*560,i*395+11));g.text((j*560+3,i*395),t+' '+s,fill='white')
    W.save(out,quality=88)
finally:
    L("game:GetService('RunService'):UnbindFromRenderStep('R65P') _G.P.l:Destroy() if _G.P.dc then _G.P.dc:Destroy() end return 1")
    L("game.Players:GetPlayers()[1].Character.HumanoidRootPart.Anchored=false return 1",'Server');b.close()
