--!nonstrict
-- (Dec 13, package C) A8 THE LOOP - Bypass, the gallery stair up to the mezzanine. Vault: Research/'Dec13 - Horror Research
-- and Floor 3 Beat Map' (Part 5, A8). Client only, once a run (ledger f3a_loop).
-- NO LAYOUT CHANGE (that needs Ryan/Jay's OK): this is the stair fallback. The gallery stair is a straight, even flight
-- (16 identical treads), so moving your own character back down exactly K treads, keeping your camera and speed, is
-- invisible at the moment it happens: you climb the last part of the flight twice. One thing has changed the second
-- time - the stair lamp is out and a line of wet boot prints leads up ahead of you. The second climb exits normally.
-- Safety (checked Dec 13): the server has no position/teleport validator (no anti-cheat; InventoryService only recovers
-- ITEMS that leave FloorBounds, and the move stays well inside them). The move is along the stair you are standing on,
-- 6 treads (~4.5 studs down), onto a tread found by raycast first. Never while carrying anything (EHCarriedItem/Kind,
-- CarriedObjective - so the bypass key can't desync), hiding, in a job, in a hunt/cut, or with a crewmate within 20 studs.
-- Art: 17_Anomalies.C.LoopTrail (prints, PendingFBX = BW3_WetFootprint), the existing StairLampModel (restored after).
local RunService=game:GetService('RunService')
local B={id='loop',kind='E'}
local K=6

local function smooth(u)u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function art(ctx)local a=ctx.floor:FindFirstChild('17_Anomalies');return a and a:FindFirstChild('C') end
local function stair(ctx)
	if ctx._st~=nil then return ctx._st end
	local f=ctx.find('Stairs');local steps={}
	if f then for _,c in f:GetChildren() do if c.Name=='GalleryStep' and c:IsA('BasePart') then table.insert(steps,c) end end end
	if #steps<10 then ctx._st=false;return false end
	table.sort(steps,function(a,b)return a.Position.Y<b.Position.Y end)
	local n=#steps;local d=(steps[n].Position-steps[1].Position)/(n-1)
	ctx._st={steps=steps,n=n,d=d,dir=d.Unit,half=steps[1].Size.X/2};return ctx._st
end
local function where(st,pos) -- tread index (1..n) along the flight, and the sideways offset
	local rel=pos-st.steps[1].Position
	local i=1+rel:Dot(st.d)/st.d:Dot(st.d)
	local side=(rel-st.d*(i-1));side=Vector3.new(side.X,0,side.Z).Magnitude
	return i,side
end
local function free(ctx)
	local p=ctx.player
	if p:GetAttribute('EHCarriedItem')~=nil or p:GetAttribute('EHCarriedKind')~=nil or p:GetAttribute('EHHiding')~=nil or p:GetAttribute('EHActiveInteraction')~=nil then return false end
	local c=p.Character;if not c or c:FindFirstChild('CarriedObjective') or c:FindFirstChildWhichIsA('Tool') then return false end
	return ctx.alone(20)
end
function B.canRun(ctx)
	if ctx.stage()~='Bypass' then return false end
	local st=stair(ctx);local r=ctx.root();if not st or not r then return false end
	local i,side=where(st,r.Position-Vector3.new(0,3,0))
	if i<1.5 or i>st.n-K or side>st.half+.5 then return false end
	local v=r.AssemblyLinearVelocity;if Vector3.new(v.X,0,v.Z):Dot(Vector3.new(st.dir.X,0,st.dir.Z).Unit)<2 then return false end -- climbing
	return free(ctx)
end

function B.run(ctx)
	local st=stair(ctx);local C=art(ctx);if not st or not C then return false end
	local shift=-st.d*K
	-- wait until you are near the top of the flight (still climbing, still alone); give up quietly if you turn back
	local t0=os.clock()
	while true do
		if not ctx.alive() or ctx.busy() or os.clock()-t0>15 then return false end
		local r=ctx.root();if not r then return false end
		local i,side=where(st,r.Position-Vector3.new(0,3,0))
		if side>st.half+1 or i<-3 then return false end -- (Dec 20 playtest: a forced run can start at the stair foot)
		if i>=st.n-2.6 then break end
		task.wait()
	end
	local r=ctx.root();if not r or not free(ctx) then return false end
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances=st.steps
	local land=workspace:Raycast(r.Position+shift+Vector3.new(0,2,0),Vector3.new(0,-9,0),rp)
	if not land then return false end
	if not ctx.claim() then return false end
	-- the change: the stair lamp is out, wet prints lead on up
	local lampM=ctx.find('StairLampModel');local bulb=lampM and lampM:FindFirstChild('Bulb');local light=bulb and bulb:FindFirstChildWhichIsA('Light')
	local L=light and {en=light.Enabled,b=light.Brightness,wb=0} or nil
	local B0=bulb and {m=bulb.Material,c=bulb.Color} or nil
	local prints={};local lt=C:FindFirstChild('LoopTrail')
	if lt then for _,p in lt:GetChildren() do if p:IsA('BasePart') then table.insert(prints,p) end end end
	local restore,over=ctx.guard(function()
		for _,p in prints do if p.Parent then p.Transparency=1 end end
		if light and light.Parent and math.abs(light.Brightness-L.wb)<1e-3 then light.Brightness=L.b;light.Enabled=L.en end
		if bulb and bulb.Parent then bulb.Material=B0.m;bulb.Color=B0.c end
	end)
	if light then light.Brightness=0;L.wb=0 end
	if bulb then bulb.Material=Enum.Material.SmoothPlastic;bulb.Color=Color3.fromRGB(40,38,34) end
	for _,p in prints do p.Transparency=p:GetAttribute('ShowT') or .15 end
	-- the move: once, before the camera updates this frame, so the view never jumps
	local done=false
	RunService:BindToRenderStep('F3C_Loop',Enum.RenderPriority.First.Value,function()
		if done then return end;done=true
		local rr=ctx.root();if rr then rr.CFrame=rr.CFrame+shift end
	end)
	local w0=os.clock();while not done and os.clock()-w0<1 do task.wait() end
	RunService:UnbindFromRenderStep('F3C_Loop')
	-- silence is the scare: nothing plays. Restore once you are off the stair (or after 40 s).
	local off=nil;t0=os.clock()
	while not over() and ctx.alive() and os.clock()-t0<40 do
		local rr=ctx.root();if not rr then break end
		local i,side=where(st,rr.Position-Vector3.new(0,3,0))
		if i>st.n+.5 or i<.5 or side>st.half+2 then off=off or os.clock() else off=nil end
		if off and os.clock()-off>6 then break end
		task.wait(.2)
	end
	local f0=os.clock() -- prints dry off, the lamp comes back (slow, no flicker)
	while not over() and os.clock()-f0<2 do
		local k=smooth((os.clock()-f0)/2)
		for _,p in prints do p.Transparency=1-(1-(p:GetAttribute('ShowT') or .15))*(1-k) end
		if light and light.Parent and math.abs(light.Brightness-L.wb)<1e-3 then light.Enabled=L.en;L.wb=L.b*k;light.Brightness=L.wb end
		task.wait()
	end
	restore();return true
end
function B.cleanup(ctx)
	pcall(function()RunService:UnbindFromRenderStep('F3C_Loop')end)
	local C=art(ctx);local lt=C and C:FindFirstChild('LoopTrail')
	if lt then for _,p in lt:GetChildren() do if p:IsA('BasePart') then p.Transparency=1 end end end
end
return B
