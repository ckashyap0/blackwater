# pics.py <tag> <stage or -> <spot,spot|all> : the hall look off and on from fixed spots, torch off, HUD hidden, in a running playtest on Floor 3
import sys,time;sys.path.insert(0,'tools/studio');import studio_bridge as sb
S={'marty':(-3,12.5,-118,0,-.03,-1),'door':(0,18,-88,0,-.12,-1),'sign4':(40,14,-100,1,.05,-.15),'filter':(48,14,-128,.62,-.1,.78),'south':(-40,13.5,-225,.35,-.02,1),'mezz':(-60,25,-262,.35,-.25,1),'board':(-25,13,-100,0,0,1)}
tag,stage,which=sys.argv[1:4]
b=sb.Bridge(120);sid=b.studio_id('Game')
def run(c,d):return str(b.tool('execute_luau',{'code':c,'datamodel_type':d,'studio_id':sid,'timeout':60})[1])
if stage!='-':print(run("return tostring(game.ServerScriptService:FindFirstChild('ElevatorDebug',true):Invoke('L3:Stage=%s'))"%stage,'Server'));time.sleep(9)
HIDE="""local P=game.Players.LocalPlayer P:SetAttribute('EHCinematic',nil) local R=game:GetService('RunService') pcall(function() R:UnbindFromRenderStep('BWHide') end)
R:BindToRenderStep('BWHide',5000,function() local tb=workspace:FindFirstChild('LocalFlashlightBeam') if tb then for _,l in tb:GetDescendants() do if l:IsA('Light') then l.Enabled=false end end end for _,g in P.PlayerGui:GetChildren() do if g:IsA('ScreenGui') and g.Enabled then g.Enabled=false end end
 for _,m in workspace.CurrentCamera:GetChildren() do if m:IsA('Model') then for _,p in m:GetDescendants() do if p:IsA('BasePart') then p.LocalTransparencyModifier=1 end end end end end) return 'hidden'"""
print(run(HIDE,'Client'))
for n in (S if which=='all' else which.split(',')):
    v=S[n]
    for on in (0,1):
        print(run("local p=game.Players:GetPlayers()[1] p:SetAttribute('EHFlashlightOn',false) workspace:SetAttribute('BWHallLook',%s) local f=workspace:FindFirstChild('BWMeasureFocus') if f then f.CFrame=CFrame.new(%f,%f,%f) end workspace:SetAttribute('BWMeasure',game:GetService('HttpService'):JSONEncode({floor='x',spot='%s%d',kind='move',settle=0,p={%f,%f,%f},l={%f,%f,%f}})) return 'ok'"%('true' if on else 'false',*v[:3],n,on,*v),'Server')[:20],end=' ')
        time.sleep(5.5)
        print(run("local L=game.Lighting return string.format('exp %.2f cine %s torch %s power %s',L.ExposureCompensation,tostring(game.Players.LocalPlayer:GetAttribute('EHCinematic')),tostring(game.Players.LocalPlayer:GetAttribute('EHFlashlightOn')),tostring(workspace.Runtime.DescentEnvironment.Level3:GetAttribute('HallPower')))",'Client'))
        ok,t,im=b.tool('screen_capture',{'datamodel_type':'Client','capture_id':'%s_%s_%d'%(tag,n,on),'studio_id':sid})
        if im:open('tasks/r61_pictures/%s_%s_%s.jpg'%(tag,n,'after' if on else 'before'),'wb').write(im[0][1])
        else:print('no image',t[:150])
b.close()
