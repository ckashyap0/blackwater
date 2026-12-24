# Puts the hall look into Studio (Edit): backup, guard on the live text, write, read back.
import sys,glob;sys.path.insert(0,'tools/studio');import studio_bridge as sb
def f(n):return open(glob.glob('places/game/src/**/%s.luau'%n,recursive=True)[0],encoding='utf-8',newline='').read()
fc,hl=f('FiltrationController'),f('F3HallLook')
assert ']===]' not in fc+hl
code='''assert(not game:GetService('RunService'):IsRunning(),'edit only')
assert(#game.Players:GetPlayers()<=1,'someone else is here')
local function H(s) local h=5381 for i=1,#s do h=(h*33+s:byte(i))%%4294967296 end return h end
local c=game.StarterPlayer.StarterPlayerScripts.GameClient.Controllers.FiltrationController
local u=game.ReplicatedStorage.Game.Shared.Utilities
assert(#c.Source==19525 and H(c.Source)==1499178708,'live FiltrationController changed '..#c.Source)
assert(not u:FindFirstChild('F3HallLook'),'F3HallLook exists')
local b=Instance.new('Folder') b.Name='BackupR61' b:SetAttribute('BackupOf',c:GetFullName()) c:Clone().Parent=b b.Parent=game.ServerStorage
local m=Instance.new('ModuleScript') m.Name='F3HallLook' m.Source=([===[
%s]===]) m.Parent=u
c.Source=([===[
%s]===])
return 'FC '..#c.Source..' '..H(c.Source)..' HL '..#m.Source..' '..H(m.Source)..' lock '..tostring(workspace:GetAttribute('BW_PlayLock'))..' at '..tostring(workspace:GetAttribute('BW_PlayLockAt'))..' players '..#game.Players:GetPlayers()'''%(hl,fc)
b=sb.Bridge(120);print(str(b.tool('execute_luau',{'code':code,'datamodel_type':'Edit','studio_id':b.studio_id('Game'),'timeout':60})[1])[:1500]);b.close()
def h(s):
    x=5381
    for c in s.encode():x=(x*33+c)%4294967296
    return x
print('want FC',len(fc.encode()),h(fc),'HL',len(hl.encode()),h(hl))
