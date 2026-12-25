-- Playtest, Server, stage Filter4: does the black water still run to the sump lamp?
local f=game.ServerScriptService:FindFirstChild('ElevatorDebug',true) local env=workspace.Runtime.DescentEnvironment.Level3
local r for _,d in env:GetDescendants() do if d:GetAttribute('Head') and d:GetAttribute('Zone')=='Filter4' then r=d end end
if not r then return 'no reach' end
local o={'before head '..tostring(r:GetAttribute('Head'))} o[#o+1]='lamp '..tostring(f:Invoke('L3:Do=BW3SumpLamp'))
for i=1,8 do task.wait(1.5) o[#o+1]=string.format('%.1f s head %s',i*1.5,tostring(r:GetAttribute('Head'))) end return table.concat(o,'\n')
