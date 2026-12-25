for i=1,60 do if workspace:FindFirstChild("Runtime") and workspace.Runtime:FindFirstChild("SurfaceYard",true) then break end task.wait(.25) end
local y=workspace.Runtime:FindFirstChild("SurfaceYard",true)
local now=workspace:GetServerTimeNow()
y:SetAttribute("ArrivalSkipAt",now) y:SetAttribute("ArrivalForceSkipAt",now)
task.wait(12)
local p=game.Players:GetPlayers()[1]
local o={"boot "..tostring(game.ServerScriptService.GameServer:GetAttribute("BootstrapState")),"char "..tostring(p.Character and p.Character:GetPivot().Position),"ctx "..tostring(p:GetAttribute("EHContext"))}
return table.concat(o," | ")
