local f=game.ServerScriptService:FindFirstChild("ElevatorDebug", true)
local env=workspace.Runtime.DescentEnvironment
local function id() for _,m in env:GetChildren() do local e=m:GetAttribute("EncounterId") if e then return e,m end end end
local log={} local t0=os.clock()
while os.clock()-t0<230 do
 local e,m=id()
 if e=="Level4" and m:GetAttribute("TaskActive") then break end
 local r=tostring(f:Invoke(e and "SkipFloor" or "SkipIntro")) if log[#log]~=r then table.insert(log,r) end
 task.wait(3)
end
local e,m=id() local p=game.Players:GetPlayers()[1]
local h=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
local a={} if m then for k,v in m:GetAttributes() do table.insert(a,k.."="..tostring(v)) end end
return tostring(e).." "..table.concat(log," > "):sub(1,600).." | "..tostring(h and h.Position).." life "..tostring(p:GetAttribute("EHLifeState")).." | "..table.concat(a,", "):sub(1,1500)
