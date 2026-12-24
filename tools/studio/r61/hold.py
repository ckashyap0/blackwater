# hold.py <0|1 look> x y z lx ly lz : hold the player's camera at one spot with the hall look off/on, print the live values
import sys;sys.path.insert(0,'tools/studio');import studio_bridge as sb
on,*v=sys.argv[1:];v=[float(x) for x in v]
b=sb.Bridge(120);sid=b.studio_id('Game')
def run(c,d):return str(b.tool('execute_luau',{'code':c,'datamodel_type':d,'studio_id':sid,'timeout':60})[1])
print(run("workspace:SetAttribute('BWHallLook',%s) local f=workspace:FindFirstChild('BWMeasureFocus') if f then f.CFrame=CFrame.new(%f,%f,%f) end workspace:SetAttribute('BWMeasure',game:GetService('HttpService'):JSONEncode({floor='x',spot='hold',kind='move',settle=0,p={%f,%f,%f},l={%f,%f,%f}})) return 'set'"%('true' if on=='1' else 'false',*v[:3],*v),'Server'))
print(run("""game.Players.LocalPlayer:SetAttribute('EHFlashlightWanted',false) task.wait(5) for _,g in game.Players.LocalPlayer.PlayerGui:GetChildren() do if g:IsA('ScreenGui') and g.Enabled then g:SetAttribute('BWHid',true) g.Enabled=false end end
local L=game:GetService('Lighting') local o={'cine '..tostring(game.Players.LocalPlayer:GetAttribute('EHCinematic')),'attr '..tostring(workspace:GetAttribute('BWHallLook')),string.format('exp %.3f spec %.3f amb %s',L.ExposureCompensation,L.EnvironmentSpecularScale,tostring(L.Ambient))}
for _,n in {'BlackwaterGrade','FixtureBloom'} do local e=L:FindFirstChild(n) if e then o[#o+1]=n..' '..(e:IsA('BloomEffect') and string.format('%s I%.3f S%.1f T%.2f',tostring(e.Enabled),e.Intensity,e.Size,e.Threshold) or string.format('C%.3f',e.Contrast)) end end
local a,n,r=0,0,0 for _,m in workspace.Runtime.DescentEnvironment:GetDescendants() do if m:IsA('SpotLight') and m.Parent.Name=='HBLight' and m.Enabled then a+=m.Brightness r+=m.Range n+=1 end end o[#o+1]=string.format('bays %d bright %.2f range %.1f',n,a/n,r/n)
local P=game.Players.LocalPlayer for k,x in P:GetAttributes() do if k:lower():find('torch') or k:lower():find('flash') then o[#o+1]=k..'='..tostring(x) end end
return table.concat(o,' | ')""",'Client'));b.close()
