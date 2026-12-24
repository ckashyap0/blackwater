-- Playtest, Server: blackout and back. Finishes the four breakers one by one, then the sump lamp check in Filter 4 (black water).
local f=game.ServerScriptService:FindFirstChild('ElevatorDebug',true) local env=workspace.Runtime.DescentEnvironment.Level3
local o={} local t0=os.clock() local function add(s) o[#o+1]=string.format('%.1f %s',os.clock()-t0,s) end
for i=1,4 do add('breaker '..i..' '..tostring(f:Invoke('L3:Do=BW3Breaker'..i))..' power '..tostring(env:GetAttribute('HallPower'))) task.wait(2) end
task.wait(6) add('power '..tostring(env:GetAttribute('HallPower'))..' stage '..tostring(env:GetAttribute('Stage')))
return table.concat(o,'\n')
