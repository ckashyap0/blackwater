-- Playtest, Client. The player's own eyes turn to Marty while he hunts (torch on, HUD on), and a log of what happens.
local P=game.Players.LocalPlayer local R=game:GetService('RunService') local L=game.Lighting
local env=workspace.Runtime.DescentEnvironment.Level3
local old=game.ReplicatedStorage:FindFirstChild('BWChaseLog') if old then old:Destroy() end
local out=Instance.new('StringValue') out.Name='BWChaseLog' out.Parent=game.ReplicatedStorage
local bays={} for _,l in env:GetDescendants() do if l:IsA('SpotLight') and l.Parent.Name=='HBLight' and l.Angle>30 then bays[#bays+1]=l end end
local t0,last,lastAt=workspace:GetServerTimeNow(),'',0
local rows={}
pcall(function() R:UnbindFromRenderStep('BWEyes') end)
R:BindToRenderStep('BWEyes',Enum.RenderPriority.Camera.Value+1,function()
	local st,mp=env:GetAttribute('MF3State'),env:GetAttribute('MF3Pos')
	local cam,head=workspace.CurrentCamera,P.Character and P.Character:FindFirstChild('Head')
	local look=workspace:GetAttribute('BWLookAt')
	if head and not P:GetAttribute('EHCinematic') and not P:GetAttribute('EHHiding') then
		local at=(st=='Telegraph' or st=='Drop' or st=='Hunt' or st=='Search') and mp and mp+Vector3.new(0,2.5,0) or look
		at=workspace:GetAttribute('BWForceLook') or at -- hiding: face the closet first
		if at and (at-cam.CFrame.Position).Magnitude>3 then cam.CFrame=CFrame.lookAt(cam.CFrame.Position,at) end
	end
	local sum=0 for _,l in bays do if l.Enabled then sum+=l.Brightness end end
	local s=string.format('%s hide=%s cine=%s kill=%s power=%s',tostring(st),tostring(P:GetAttribute('EHHiding')),tostring(P:GetAttribute('EHCinematic')),tostring(P:GetAttribute('EHMartyKillAt')~=nil),tostring(env:GetAttribute('HallPower')))
	if s~=last or os.clock()-lastAt>1 then last,lastAt=s,os.clock()
		rows[#rows+1]=string.format('%.1f %s exp %.2f bays %.1f dist %.0f',workspace:GetServerTimeNow()-t0,s,L.ExposureCompensation,sum,head and mp and (mp-head.Position).Magnitude or -1)
		if #rows>150 then table.remove(rows,1) end out.Value=table.concat(rows,'\n') end
end)
return #bays..' bays'
