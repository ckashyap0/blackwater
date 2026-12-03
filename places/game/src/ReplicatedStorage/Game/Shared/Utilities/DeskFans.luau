--!nonstrict
-- DESK FANS (Nov 29, Ryan: 'the fan next to the computer - redo the whole model, make it spin PERFECTLY on an axle, no
-- overlapping, no collisions, and have a noise... be able to interact with it to turn it on/off').
-- The model is BW_F4DeskFan2 (Blender, Assets/Blender/BW_F4_Nov29_Models.blend): the blades are their own part
-- (F4DeskFan2__Blades) and only ever turn about the axle - the axle point and axis are stored on the blades when the
-- fan is placed (attributes AxleLocal / AxisLocal, in the blades' own space), so the spin is exact whatever the
-- blades' bounding box is. Every fan part is non-colliding.
-- Server: the floor registers TURN OFF / TURN ON on each fan and sets the model's FanOn attribute.
-- Client (this): Step(floor, dt) every frame - spin up / run down, and the motor hum follows the speed.
local M={}
local HUM='rbxassetid://127510969655408' -- (the hum already used for the Level 5 gallery fans)
local MAX_SPIN=24  -- rad/s at full speed
local cache=setmetatable({},{__mode='k'})
local function fansOf(floor)
	local c=cache[floor]
	if c and os.clock()-c.at<5 then return c.list end
	local list=(c and c.list) or {}
	local known={};for _,f in list do known[f.model]=true end
	for _,d in floor:GetDescendants() do
		if d:IsA('Model') and d:GetAttribute('DeskFan') and not known[d] then
			local bl=d:FindFirstChild('F4DeskFan2__Blades')
			if bl then
				local axL=bl:GetAttribute('AxleLocal') or Vector3.zero
				local axisL=bl:GetAttribute('AxisLocal') or Vector3.new(0,0,1)
				local mot=d:FindFirstChild('F4DeskFan2__Charcoal') or bl
				local s=Instance.new('Sound');s.Name='FanHum';s.SoundId=HUM;s.Looped=true;s.Volume=0;s.RollOffMinDistance=3;s.RollOffMaxDistance=28;s.Parent=mot
				table.insert(list,{model=d,blades=bl,base=bl.CFrame,axL=axL,axisL=axisL.Unit,speed=d:GetAttribute('FanOn')~=false and 1 or 0,angle=math.random()*6.28,hum=s})
			end
		end
	end
	for i=#list,1,-1 do if not list[i].model.Parent then if list[i].hum then list[i].hum:Destroy() end;table.remove(list,i) end end
	cache[floor]={list=list,at=os.clock()}
	return list
end
function M.Step(floor,dt)
	if not floor then return end
	for _,f in fansOf(floor) do
		local on=f.model:GetAttribute('FanOn')~=false
		-- spins up in ~1.5 s, runs down slowly (~3 s) when switched off
		local want=on and 1 or 0
		local rate=on and .7 or .33
		if f.speed<want then f.speed=math.min(want,f.speed+dt*rate) elseif f.speed>want then f.speed=math.max(want,f.speed-dt*rate) end
		local k=f.speed*f.speed*(3-2*f.speed)
		f.angle=(f.angle+MAX_SPIN*k*dt)%(math.pi*2)
		-- turn about the axle: base frame, rotated about the axle point on the axle axis
		local axleW=f.base:PointToWorldSpace(f.axL)
		local axisW=f.base:VectorToWorldSpace(f.axisL)
		local rot=CFrame.new(axleW)*CFrame.fromAxisAngle(axisW,f.angle)*CFrame.new(-axleW)
		local cf=rot*f.base
		if f.blades.Parent then f.blades.CFrame=cf end
		if f.hum then
			if k>.01 and not f.hum.IsPlaying then f.hum:Play() end
			f.hum.Volume=.32*k;f.hum.PlaybackSpeed=.75+.3*k
			if k<=.01 and f.hum.IsPlaying then f.hum:Stop() end
		end
	end
end
return M
