"""Same three minutes in a running playtest: two spots, level 21 and 10 in turn. Prints brightness, railing colour (red minus blue), character height."""
import sys,time,io,json;sys.path.insert(0,'tools/studio');import studio_bridge as sb
from PIL import Image,ImageStat
b=sb.Bridge(100);sid=b.studio_id('Game');tag=sys.argv[1];D='C:/Users/chinm/Downloads/BlackWaterModels/R65_tex/'
L=lambda c,d='Client':str(b.tool('execute_luau',{'code':c,'datamodel_type':d,'studio_id':sid})[1])
S=json.load(open(D+'spots.json'))
L("local p=Instance.new('Part') p.Name='R65TLamp' p.Anchored=true p.CanCollide=false p.CanQuery=false p.Transparency=1 p.Size=Vector3.one*.1 local l=Instance.new('PointLight') l.Range=16 l.Brightness=1.2 l.Parent=p p.Parent=workspace _G.X={p=p} game:GetService('RunService'):BindToRenderStep('R65T',2090,function() if _G.X.cam then workspace.CurrentCamera.CFrame=_G.X.cam p.CFrame=_G.X.cam*CFrame.new(.6,.8,0) end end) return 1")
t0=time.time();r=0
try:
    while time.time()-t0<180:
        for q in (21,10):
            L("settings().Rendering.QualityLevel=Enum.QualityLevel.Level%d return 1"%q);o=[]
            for k in (1,55,28):
                c,a=S[k]['cam'],S[k]['at'];L("local ch=game.Players:GetPlayers()[1].Character ch.HumanoidRootPart.Anchored=true ch:PivotTo(CFrame.new(%f,24,%f)) return 1"%(c[0],c[2]),'Server')
                L('_G.X.cam=CFrame.lookAt(Vector3.new(%f,%f,%f),Vector3.new(%f,%f,%f)) task.wait(3) return 1'%(*c,*a))
                im=Image.open(io.BytesIO(b.tool('screen_capture',{'studio_id':sid,'datamodel_type':'Client','capture_id':'p%d'%k})[2][0][1])).convert('RGB');m=ImageStat.Stat(im).mean
                o.append('%d: %.0f'%(k,sum(m)/3)+(' r-b %.0f'%(m[0]-m[2]) if k==1 else ''))
                if r<2 or sum(m)/3<5: im.resize((553,382)).save(D+'probe_%s_%d_%d.jpg'%(tag,q,k))
            print('%3.0f s L%d'%(time.time()-t0,q),' | '.join(o),flush=True)
        r+=1
finally:
    L("game:GetService('RunService'):UnbindFromRenderStep('R65T') _G.X.p:Destroy() return 1");L("game.Players:GetPlayers()[1].Character.HumanoidRootPart.Anchored=false return 1",'Server');b.close()
