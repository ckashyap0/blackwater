"""Shadow test in a running playtest, standing in the yard after the drive. Nothing in the place changes: the parts of
shadow_off.luau lose their shadow on this screen only, on and off at the same spot (with, without, with again).
shadow_ab.py OUTDIR [levels, e.g. 21,10]   Setting a level changes Studio's SAVED graphics mode: afterwards put it back
to Automatic by hand in the playtest menu (Esc, Settings, Graphics Mode). The script prints what it stands at."""
import io,os,sys,time,json,subprocess
sys.path.insert(0,'tools/studio');import studio_bridge as sb
from PIL import Image,ImageDraw,ImageChops,ImageStat
out=sys.argv[1];os.makedirs(out,exist_ok=True);levels=(sys.argv[2] if len(sys.argv)>2 else '21,10').split(',')
b=sb.Bridge(120);sid=b.studio_id('Game')
def lua(dm,c):
    ok,t,*_=b.tool('execute_luau',{'code':c,'datamodel_type':dm,'studio_id':sid,'timeout':100})
    if not ok: raise SystemExit(t)
    return t.strip().strip('"')
bake=lambda:b'\nblender.exe' in subprocess.run(['tasklist'],capture_output=True).stdout.lower()
SPOTS={'landing':([-8,26,-18],[-8,26,-100]),'lift front':([-15,26,-60],[25,26,-100]),'gate plaza':([-13,26,-235],[-13,28,-150]),'middle':([-13,26,-150],[-13,28,-60]),
 'end of drive':([-3,26,-400],[1,28,-250]),'site fence from the road':([-70,26,-447],[-35,24,-415])}
SETUP=r'''
local Y=workspace.Runtime.DescentEnvironment.SurfaceYard local L={} local C={} local N={} local lamps={}
for _,d in Y:GetDescendants() do if d:IsA('Light') then local p=d.Parent local q=p:IsA('Attachment') and p.WorldPosition or p:IsA('BasePart') and p.Position if q then lamps[#lamps+1]={q,d.Range} end end end
for i,d in Y:GetDescendants() do if i%4000==0 then task.wait() end if d:IsA('BasePart') and d.CastShadow and d.Transparency<1 and not d.Name:find('^BW28_') and not d:FindFirstAncestor('ArrivalCar') then
 local t=d while t.Parent~=Y do t=t.Parent end t=t.Name local m=d:FindFirstAncestorWhichIsA('Model')
 if not (t=='19_MartyMarkers' or m and m:FindFirstChildOfClass('Humanoid') or d.Name:find('^FD_') or d.Name:find('^Stall_') or d.Name:find('^Prop_') or d.Name:find('^Reader') or d.Name:find('^SH_')) then
  local s=math.max(d.Size.X,d.Size.Y,d.Size.Z) local w=d.Name:find('Buried',1,true) and 'buried' or s>=200 and (t=='18_Outskirts' or t=='21_Borderlands' or t=='20_Horizon') and 'backdrop' or d.Name:find('Paper',1,true) and 'paper' or s<1 and 'small'
  if w then L[#L+1]=d C[w]=(C[w] or 0)+1 else local lit=false for _,l in lamps do if (l[1]-d.Position).Magnitude<l[2]+d.Size.Magnitude/2 then lit=true break end end if not lit then N[#N+1]=d end end end end end
_G.R65S={list=L,nolamp=N,cam=nil}
local RS=game:GetService('RunService') pcall(function() RS:UnbindFromRenderStep('R65S') end)
RS:BindToRenderStep('R65S',Enum.RenderPriority.Last.Value+80,function() if _G.R65S.cam then workspace.CurrentCamera.CFrame=_G.R65S.cam end end)
local o={} for k,v in C do o[#o+1]=k..' '..v end return #L..' parts: '..table.concat(o,', ')..'; nolamp '..#N'''
READ='''local ST=game:GetService('Stats') local f,s={},{0,0,0,0} local t=os.clock() while os.clock()-t<3 do local dt=game:GetService('RunService').RenderStepped:Wait() f[#f+1]=dt*1000 s[1]+=ST.SceneDrawcallCount s[2]+=ST.SceneTriangleCount s[3]+=ST.ShadowsDrawcallCount s[4]+=ST.ShadowsTriangleCount end table.sort(f) local n=#f
return ('%.1f %.0f %d %.2f %d %.2f'):format(f[n//2+1],n/(os.clock()-t),s[1]/n,s[2]/n/1e6,s[3]/n,s[4]/n/1e6)'''
SET='for _,d in _G.R65S.list do d.CastShadow=%s end task.wait(1.5) return 1'
def pic(k): return Image.open(io.BytesIO(b.tool('screen_capture',{'studio_id':sid,'datamodel_type':'Client','capture_id':k})[2][0][1])).convert('RGB')
print(lua('Client',SETUP));print('saved graphics mode',lua('Client',"return tostring(UserSettings():GetService('UserGameSettings').SavedQualityLevel)"))
rows=[]
try:
    for lv in levels:
        if lv!='asis': lua('Client','settings().Rendering.QualityLevel=Enum.QualityLevel.Level%02d return 1'%int(lv))
        time.sleep(2);ims=[]
        for n,(c,a) in SPOTS.items():
            print(lua('Server',"local ch=game.Players:GetPlayers()[1].Character local rp=RaycastParams.new() rp.FilterDescendantsInstances={ch} rp.RespectCanCollide=true local h=workspace:Raycast(Vector3.new(%f,%f,%f),Vector3.new(0,-16,0),rp) if not h then return 'NO FLOOR' end ch:PivotTo(CFrame.lookAt(h.Position+Vector3.new(0,3.2,0),Vector3.new(%f,h.Position.Y+3.2,%f))) return 'floor'"%(*c,a[0],a[2])),end=' ')
            lua('Client','_G.R65S.cam=CFrame.lookAt(Vector3.new(%f,%f,%f),Vector3.new(%f,%f,%f)) task.wait(2) return 1'%(*c,*a))
            b0=bake();r=[];p=[]
            for k in ('true','false','true'):
                lua('Client',SET%k);r.append(lua('Client',READ));p.append(pic('ab%d%s'%(len(rows),k)))
            NL="for _,d in _G.R65S.nolamp do d.CastShadow=%s end task.wait(1.5) return 1"
            lua('Client',NL%'false');nl=lua('Client',READ);lua('Client',NL%'true')
            d=ImageChops.difference(p[0],p[1]).convert('L');d0=ImageChops.difference(p[0],p[2]).convert('L')
            q=lambda x:'%.2f/%d'%(ImageStat.Stat(x).mean[0],sorted(x.resize((160,90)).tobytes())[-15])
            print(f"level {lv} {n} {'BAKE' if b0 or bake() else 'no bake'}\n  ms fps draws tri(M) shadowdraws shadowtri(M)\n  with    {r[0]}\n  without {r[1]}\n  with    {r[2]}\n  only nolamp off {nl}\n  picture change {q(d)}, by itself {q(d0)}",flush=True)
            s=n.replace(' ','_');p[0].save(f'{out}/{s}_{lv}_with.jpg',quality=90);p[1].save(f'{out}/{s}_{lv}_without.jpg',quality=90);ims.append((n,p[0],p[1]));rows.append(r)
        W=Image.new('RGB',(1610,len(ims)*465));g=ImageDraw.Draw(W)
        for i,(n,x,y) in enumerate(ims):
            for j,im in enumerate((x,y)): W.paste(im.resize((800,445)),(j*810,i*465+18));g.text((j*810+6,i*465+3),f"{n}, level {lv}, {'now' if j==0 else '252 shadows off'}",fill='white')
        W.save(f'{out}/sheet_{lv}.jpg',quality=88)
finally:
    lua('Client',"if _G.R65S then for _,d in _G.R65S.list do d.CastShadow=true end for _,d in _G.R65S.nolamp do d.CastShadow=true end _G.R65S.cam=nil end pcall(function() game:GetService('RunService'):UnbindFromRenderStep('R65S') end) return 1")
    print('graphics mode now',lua('Client',"return tostring(settings().Rendering.QualityLevel)..' saved '..tostring(UserSettings():GetService('UserGameSettings').SavedQualityLevel)"));b.close()
