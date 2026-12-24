-- Server, before play_wash.luau: plays the other player. When a filter was stopped early and our player holds START again,
-- this lands START first (through the Studio debug path). The held START must then not land as STOP.
local L=workspace.Runtime.DescentEnvironment.Level3 local p=game.Players:GetPlayers()[1]
local f=game.ServerScriptService:FindFirstChild('ElevatorDebug',true) local last,armed={},nil
task.spawn(function() local e=os.clock()+240 while os.clock()<e do for n=1,6 do local s=L:GetAttribute('WashStep'..n) if last[n]==4 and s==3 then armed=n end last[n]=s end
 if armed and L:GetAttribute('WashStep'..armed)==3 and p:GetAttribute('EHInteractionState')=='Holding' then task.wait(.3) local r=f:Invoke('L3:Do=BW3WashLever'..armed) workspace:SetAttribute('BWGuard',tostring(r)..' on filter '..armed) return end task.wait() end end)
return 'stand-in waits, stage '..tostring(L:GetAttribute('Stage'))
