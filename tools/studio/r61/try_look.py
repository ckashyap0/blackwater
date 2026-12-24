# try_look.py tag bayB bayR mainB mainR r,g,b exposure spots : stand-in lamps over the real ones, only for tuning in a running playtest (after = tried look)
import sys,time;sys.path.insert(0,'tools/studio');import studio_bridge as sb
sys.argv,a=[sys.argv[0]],sys.argv[1:]
tag,bb,br,mb,mr,amb,ex,which=a
src=open('tools/studio/r61/pics.py').read();S=eval(src[src.index('S={')+2:src.index('}')+1])
b=sb.Bridge(120);sid=b.studio_id('Game')
def run(c,d):return str(b.tool('execute_luau',{'code':c,'datamodel_type':d,'studio_id':sid,'timeout':60})[1])
print(run("""for _,l in workspace.Runtime.DescentEnvironment.Level3:GetDescendants() do if l.Name=='BWTry' then l:Destroy() end end
local n,rr=0,0 for _,l in workspace.Runtime.DescentEnvironment.Level3:GetDescendants() do if l:IsA('SpotLight') and l.Parent.Name=='HBLight' and l.Angle>30 and (l.Enabled or l:GetAttribute('BWWas')) then
 l:SetAttribute('BWWas',true) l.Enabled=false local main=(l.Parent.Position-Vector3.new(0,49,-168)).Magnitude<3 local c=l:Clone() c.Name='BWTry' c.Brightness=main and %s or %s c.Range=main and %s or %s c.Enabled=true c.Parent=l.Parent n+=1 rr=c.Range end end
local R=game:GetService('RunService') pcall(function() R:UnbindFromRenderStep('BWTryL') end) R:BindToRenderStep('BWTryL',5001,function() game.Lighting.Ambient=Color3.fromRGB(%s) game.Lighting.ExposureCompensation=%s end) return n..' lamps range '..rr"""%(mb,bb,mr,br,amb,ex),'Client'))
for n in which.split(','):
    v=S[n]
    run("workspace:SetAttribute('BWHallLook',true) workspace.BWMeasureFocus.CFrame=CFrame.new(%f,%f,%f) workspace:SetAttribute('BWMeasure',game:GetService('HttpService'):JSONEncode({floor='x',spot='%s',kind='move',settle=0,p={%f,%f,%f},l={%f,%f,%f}}))"%(*v[:3],tag+n,*v),'Server')
    time.sleep(4.5);ok,t,im=b.tool('screen_capture',{'datamodel_type':'Client','capture_id':tag+n,'studio_id':sid})
    if im:open('tasks/r61_pictures/%s_%s_after.jpg'%(tag,n),'wb').write(im[0][1])
b.close()
