# Edit mode: back up F3HallLook and FiltrationController (BackupR61/BeforeOn), write git's F3HallLook, and change ONE comment
# line in the live controller (it carries floor3's breaker lamps, which are not on main: never write git's copy over it).
# argv: the lengths the live texts must have now (hall look, controller)
import sys,glob;sys.path.insert(0,'tools/studio');import studio_bridge as sb
hl=open(glob.glob('places/game/src/**/F3HallLook.luau',recursive=True)[0],encoding='utf-8',newline='').read();assert ']===]' not in hl
code='''assert(not game:GetService('RunService'):IsRunning(),'edit only')
local u=game.ReplicatedStorage.Game.Shared.Utilities.F3HallLook
local c=game.StarterPlayer.StarterPlayerScripts.GameClient.Controllers.FiltrationController
assert(#u.Source==%s and #c.Source==%s,'live changed '..#u.Source..' '..#c.Source)
local R=game.ServerStorage.BackupR61 assert(not R:FindFirstChild('BeforeOn'),'backup exists')
local a,z='sample light for the filter bed hall, off unless BWHallLook is set in Studio','light of the filter bed hall, off when the workspace attribute BWHallLook is false'
local s=c.Source local i,j=s:find(a,1,true) assert(i and not s:find(a,j,true),'comment line')
local b=Instance.new('Folder') b.Name='BeforeOn' for _,x in {u,c} do local k=x:Clone() k:SetAttribute('BackupOf',x:GetFullName()) k.Parent=b end b.Parent=R
u.Source=([===[
%s]===]) c.Source=s:sub(1,i-1)..z..s:sub(j+1)
return 'HL '..#u.Source..' FC '..#c.Source..' switch '..tostring(workspace:GetAttribute('BWHallLook'))'''%(sys.argv[1],sys.argv[2],hl)
b=sb.Bridge(120);print(str(b.tool('execute_luau',{'code':code,'datamodel_type':'Edit','studio_id':b.studio_id('Game'),'timeout':60})[1])[:800]);b.close()
print('want HL',len(hl.encode()),'FC',int(sys.argv[2])+6)
