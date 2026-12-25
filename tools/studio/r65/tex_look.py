"""Close pictures of every surface the texture swap touches, same spots before and after.
tex_look.py before|after OUTDIR [levels] [Level5]   Playtest in the yard, or on that floor (go_floor5.luau). 'before' picks the spots (spots.json), 'after' reuses them.
A lamp and a frozen camera on this screen only. The character is held still: when it fell through the ground, level 10 drew all black. Numbers: mean picture change, and the part of near-white pixels."""
import io,json,os,re,sys,time
sys.path.insert(0,'tools/studio');import studio_bridge as sb
from PIL import Image,ImageDraw,ImageChops,ImageStat
mode,out=sys.argv[1:3];levels=(sys.argv[3] if len(sys.argv)>3 else '21,10').split(',');floor=sys.argv[4] if len(sys.argv)>4 else 'SurfaceYard';yard=floor=='SurfaceYard';os.makedirs(out,exist_ok=True)
b=sb.Bridge(120);sid=b.studio_id('Game')
def lua(dm,c):
    ok,t,*_=b.tool('execute_luau',{'code':c,'datamodel_type':dm,'studio_id':sid,'timeout':100})
    if not ok: raise SystemExit(t)
    return t.strip().strip('"').replace('\\n','\n')
sj=out+'/spots.json'
if mode=='before':
    src=open('tools/studio/r65/tex_swap.py',encoding='utf-8').read();ids=[]
    for l in open('tasks/R65_texture_doubles.md',encoding='utf-8'):
        c=[x.strip() for x in l.split('|')]
        if len(c)>8 and c[2]=='goes': ids.append(c[4])
    skip={'134516221061942','72641882003924','140133971291742'}
    if floor=='Level5': ids=['85535196465164','77290745841358','83768574386542','127767273664164','71704385451071']
    t=lua('Edit',"local W={%s} local Y=workspace.BlackwaterAuthoring['%s'] local o={} for i,d in Y:GetDescendants() do if i%%4000==0 then task.wait() end if d:IsA('SurfaceAppearance') then local id=d.ColorMap:match('%%d+$') local p=d.Parent if id and W[id] and p:IsA('BasePart') and p.Transparency<1 then o[#o+1]=table.concat({id,(p.Name:gsub('[%%s,]','_')),p.Position.X,p.Position.Y,p.Position.Z,p.Size.Magnitude},',') end end end return table.concat(o,'\\n')"%(','.join("['%s']=true"%i for i in ids if i not in skip),floor))
    rows=[x.split(',') for x in t.splitlines()];best={}
    for r in rows:
        k=(r[0],r[1]);best.setdefault(k,r)
    S=[]
    off=(0,0,0)
    if not yard:
        ref="for _,d in %s:GetDescendants() do if d:IsA('BasePart') and d:GetAttribute('Ref')=='PlayerRecovery' then return ('%%f,%%f,%%f'):format(d.Position.X,d.Position.Y,d.Position.Z) end end return '0,0,0'"
        A=lua('Edit',ref%("workspace.BlackwaterAuthoring['%s']"%floor));P=lua('Client',"local m for _,x in workspace.Runtime.DescentEnvironment:GetChildren() do if x:GetAttribute('EncounterId')=='%s' then m=x end end "%floor+ref%'m')
        off=tuple(float(p)-float(a) for a,p in zip(A.split(','),P.split(',')));print('floor stands off by',off)
    for (i,n),r in best.items():
        q=lua('Client',"""local at=Vector3.new(%s,%s,%s) %s
local rp=RaycastParams.new() rp.FilterDescendantsInstances={game.Players.LocalPlayer.Character} rp.RespectCanCollide=false local s=%s local R=math.clamp(s*1.1,1.6,12) local b
for _,up in {.35,.9,0} do for i=0,7 do local a=i*math.pi/4 local eye=at+Vector3.new(math.sin(a),up,math.cos(a)).Unit*R local h=workspace:Raycast(eye,(at-eye)*.98,rp) local d=h and (h.Position-at).Magnitude or 0 local sc=d<s*.55 and 0 or d if not b or sc<b[1]-.05 then b={sc,eye} end end end return ('%%f,%%f,%%f,%%f,%%f,%%f,%%f'):format(b[1],b[2].X,b[2].Y,b[2].Z,at.X,at.Y,at.Z)"""%(r[2],r[3],r[4],"local e=workspace.Runtime.DescentEnvironment.SurfaceYard local f=e:FindFirstChild('Bake_O5_SiteFence_0a',true) at+=Vector3.new(0,f.Position.Y-107.941,0)" if yard else 'at+=Vector3.new(%f,%f,%f)'%off,r[5]))
        v=[float(x) for x in q.split(',')];S.append({'id':i,'n':n,'cam':v[1:4],'at':v[4:],'hidden':v[0]})
    json.dump(S,open(sj,'w'))
S=json.load(open(sj));print(len(S),'surfaces, view maybe blocked:',[s['n'] for s in S if s['hidden']>0])
lua('Client',"""local RS=game:GetService('RunService') pcall(function() RS:UnbindFromRenderStep('R65T') end) local p=Instance.new('Part') p.Name='R65TLamp' p.Anchored=true p.CanCollide=false p.CanQuery=false p.Transparency=1 p.Size=Vector3.one*.1 local l=Instance.new('PointLight') l.Range=16 l.Brightness=1.2 l.Parent=p p.Parent=workspace _G.R65T={p=p}
RS:BindToRenderStep('R65T',Enum.RenderPriority.Last.Value+90,function() if _G.R65T.cam then workspace.CurrentCamera.CFrame=_G.R65T.cam p.CFrame=_G.R65T.cam*CFrame.new(.6,.8,0) end end) return 1""")
try:
    for lv in levels:
        lua('Client','settings().Rendering.QualityLevel=Enum.QualityLevel.Level%02d return 1'%int(lv));time.sleep(2);cells=[]
        for k,s in enumerate(S):
            c,a=s['cam'],s['at']
            lua('Server',"local ch=game.Players:GetPlayers()[1].Character ch.HumanoidRootPart.Anchored=true ch:PivotTo(CFrame.new(%f,%f,%f)) return 1"%(c[0],24 if yard else c[1]-1.5,c[2]))
            lua('Client','_G.R65T.cam=CFrame.lookAt(Vector3.new(%f,%f,%f),Vector3.new(%f,%f,%f)) task.wait(1.6) return 1'%(*c,*a))
            im=Image.open(io.BytesIO(b.tool('screen_capture',{'studio_id':sid,'datamodel_type':'Client','capture_id':'tx%d'%k})[2][0][1])).convert('RGB').resize((960,534));w,h=im.size
            im=im.crop((w//5,h//6,w*4//5,h*9//10));im.save(f'{out}/{k:02d}_{lv}_{mode}.jpg',quality=92)
            white=sum(1 for p in im.resize((96,65)).getdata() if min(p)>225)/62.4;t=f"{k} {s['n']} L{lv} white {white:.0f}%"
            if mode=='after':
                o=Image.open(f'{out}/{k:02d}_{lv}_before.jpg').convert('RGB');t+=' change %.1f'%ImageStat.Stat(ImageChops.difference(im,o).convert('L')).mean[0];cells.append((t,o,im))
            else: cells.append((t,im))
            print(t,flush=True)
        n=2 if mode=='after' else 5;cw=290*(len(cells[0])-1);W=Image.new('RGB',(cw*n,((len(cells)+n-1)//n)*215));g=ImageDraw.Draw(W)
        for i,cc in enumerate(cells):
            x,y=(i%n)*cw,(i//n)*215;g.text((x+4,y+2),cc[0],fill='white')
            for j,im in enumerate(cc[1:]): W.paste(im.resize((286,196)),(x+j*290,y+16))
        W.save(f'{out}/sheet_{mode}_{lv}.jpg',quality=88)
finally:
    lua('Client',"pcall(function() game:GetService('RunService'):UnbindFromRenderStep('R65T') end) if _G.R65T then _G.R65T.p:Destroy() end return 1");lua('Server',"game.Players:GetPlayers()[1].Character.HumanoidRootPart.Anchored=false return 1");b.close()
