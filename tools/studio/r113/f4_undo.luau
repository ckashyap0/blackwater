
local bk=game.ServerStorage.BackupR113_F4 local out=0
local function find(full) local at=game for _,k in full:split('.') do at=at:FindFirstChild(k) end return at end
for _,c in bk.Scripts:GetChildren() do find(c:GetAttribute('BackupOf')).Source=c.Source out+=1 end
for _,p in {'ReplicatedStorage.Game.Shared.Utilities.F4Hands','ReplicatedStorage.Game.Shared.Utilities.F4Index','ReplicatedStorage.Game.Shared.Utilities.F4Marks','ReplicatedStorage.Game.Shared.Utilities.F4Rooms','ServerScriptService.GameServer.Development.Level4Checks','ServerScriptService.GameServer.Floors.F4Crew','ServerScriptService.GameServer.Floors.F4Machines'} do local d=find(p) if d then d:Destroy() end end
local L4=workspace.BlackwaterAuthoring.Level4
for _,d in L4:GetDescendants() do if d:GetAttribute('BWRound')=='R113' then d:Destroy() end end
for _,d in L4:GetDescendants() do if d:GetAttribute('Ref')=='KeycardSpot2' then d:SetAttribute('Room','Monitoring Room') end end
L4.Interactables.BreakerBank:FindFirstChild('BW5_BreakerArmYellow',true):FindFirstChildWhichIsA('SurfaceAppearance').Color=Color3.new(1,1,1)
return 'undone '..out
