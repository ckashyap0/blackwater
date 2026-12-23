local p=game.Players:GetPlayers()[1] p.Character:PivotTo(CFrame.new(60,24,-128)) task.wait(1.5)
local H=game.ServerStorage.R57H local p=game.Players:GetPlayers()[1]
local m for _,x in workspace.Runtime.DescentEnvironment:GetChildren() do if x:GetAttribute("EncounterId")=="Level4" then m=x end end
local o={} local function add(s) o[#o+1]=string.format("%.2f %s",workspace:GetServerTimeNow()%1000,s) end
for _,a in {"EHLifeState","EHMartyKillAt","EHDeadAt","EHReviveHold","EHMartyHeldAt"} do p:GetAttributeChangedSignal(a):Connect(function() add(a.."="..tostring(p:GetAttribute(a))) end) end
m:GetAttributeChangedSignal("MartyState"):Connect(function() add("Marty "..tostring(m:GetAttribute("MartyState")).." "..tostring(m:GetAttribute("MartyPos"))) end)
add("player "..tostring(p.Character.HumanoidRootPart.Position).." -> "..tostring(H:Invoke("chase")))
local t=os.clock() while os.clock()-t<45 and not p:GetAttribute("EHMartyKillAt") do task.wait(.2) end
if not p:GetAttribute("EHMartyKillAt") then add("no catch in 45 s, state "..tostring(H:Invoke()).." pos "..tostring(m:GetAttribute("MartyPos"))) workspace:SetAttribute("R57Dir",Vector3.new(0,0,-9)) add(tostring(H:Invoke("near"))) end
t=os.clock() while os.clock()-t<20 do task.wait(.2) end
local r=p.Character.HumanoidRootPart add("end life "..tostring(p:GetAttribute("EHLifeState")).." at "..tostring(r.Position).." anchored "..tostring(r.Anchored))
return table.concat(o,"\n")
