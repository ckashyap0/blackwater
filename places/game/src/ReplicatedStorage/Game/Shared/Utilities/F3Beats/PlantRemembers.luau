--!nonstrict
-- F3Beats.PlantRemembers (Dec 13, package B; vault Research/'Dec13 - Horror Research and Floor 3 Beat Map' A2).
-- A polled beat for Utilities.F3Anomalies (interface: F3Beats._README). Dosing -> Vent: the plant remembers 1974.
--   a  PUMPS WAKE: the dead dosing skid runs: motor spin-up, pipe ticks, a fine shiver, and the three needles on the
--      gauge board by the door (17_Anomalies.B.PlantRemembers.Needles) climb. It spins down the moment you look
--      AWAY from it (after at least 6 s; 16 s at most).
--   b  BACKWARDS FAN: before anyone primes it, the extract fan already turns slowly backwards (8 rpm), silent. It
--      stops when you are within 10 studs, or the moment it is primed (the real fan then takes over as normal).
--   c  QUARTER TURN: the three riser valve handwheels in the dosing room (17_Anomalies.B.PlantRemembers.Handwheels)
--      turn a quarter turn while none of them is on your screen; one soft creak the first time you look at one.
--      They stay turned for the rest of the floor.
-- Trigger: Stage=='Vent', 0-40 s into it, you in the dosing room or at the fan room door (b: inside the fan room).
-- Client only; everything it moves goes back exactly. Debug (Studio): EHF3Beat = 'plant|a' / 'plant|b' / 'plant|c'.
local AUTH_DOCK=Vector3.new(0,-280,-8) -- BlackwaterAuthoring.Level3 has its ElevatorDock here
local DOSING={min=Vector3.new(-130,-281,-80),max=Vector3.new(-50,-264,-30)}
local FANROOM={min=Vector3.new(-200,-281,-80),max=Vector3.new(-130,-264,-30)}
local DOOR=Vector3.new(-130,-277,-51)
local WINDOW=40
local function inBox(p,b)return p.X>=b.min.X and p.X<=b.max.X and p.Y>=b.min.Y and p.Y<=b.max.Y and p.Z>=b.min.Z and p.Z<=b.max.Z end
local function onScreen(pos)
	local cam=workspace.CurrentCamera;if not cam then return false end
	local v,vis=cam:WorldToViewportPoint(pos);return vis and v.Z>0 and v.Z<120
end
local function offset(ctx)local d=ctx.find('ElevatorDock');return d and (d.Position-AUTH_DOCK) or Vector3.zero end
local function art(ctx,name)
	local a=ctx.floor:FindFirstChild('17_Anomalies');local b=a and a:FindFirstChild('B');local p=b and b:FindFirstChild('PlantRemembers')
	return p and p:FindFirstChild(name)
end
local function pivots(folder)
	local t={};if not folder then return t end
	for _,m in folder:GetChildren() do local hub=m:FindFirstChild('Hub',true)
		if hub and hub:IsA('BasePart') then table.insert(t,{m=m,hub=hub,c=hub.CFrame,base=m:GetPivot()}) end end
	return t
end
local function turn(it,a)it.m:PivotTo(it.c*CFrame.Angles(0,0,a)*it.c:Inverse()*it.base) end -- + = clockwise from the room
local function fanRotor(ctx)
	local kept=ctx.floor:FindFirstChild('00_Kept');local fan=kept and kept:FindFirstChild('Fan');return fan and fan:FindFirstChild('FanRotor')
end
local V={}
function V.a(ctx)
	local off=offset(ctx);local skids={}
	local props=ctx.floor:FindFirstChild('06_Props');local dz=props and props:FindFirstChild('Dosing')
	if dz then for _,m in dz:GetChildren() do if m:IsA('Model') and m.Name=='F3DosingSkid' and inBox(m:GetPivot().Position-off,DOSING) then
		table.insert(skids,{m=m,base=m:GetPivot()}) end end end
	if #skids==0 then return false end
	if not ctx.claim() then return false end
	local needles=pivots(art(ctx,'Needles'))
	ctx.guard(function()
		for _,s in skids do pcall(function()s.m:PivotTo(s.base) end) end
		for _,n in needles do pcall(function()n.m:PivotTo(n.base) end) end
	end)
	local cf,sz=skids[1].m:GetBoundingBox();local centre=cf.Position
	local motor=ctx.sound('motor',centre,0,.6,30);if motor then motor.Looped=true;ctx.track(motor) end
	local t0=os.clock();local downAt=nil;local nextTick=t0+.6
	while ctx.alive() do
		local t=os.clock()-t0
		if not downAt and t>=6 and (not onScreen(centre) or t>=16) then downAt=os.clock() end
		local k=math.clamp(t/2,0,1);if downAt then k*=math.clamp(1-(os.clock()-downAt)/2.5,0,1) end
		if motor then motor.Volume=.45*k;motor.PlaybackSpeed=.6+.4*k end
		local a=.012*k
		for _,s in skids do s.m:PivotTo(s.base*CFrame.new((math.random()-.5)*a,(math.random()-.5)*a,(math.random()-.5)*a)) end
		for i,n in needles do turn(n,math.rad(150+12*math.sin(os.clock()*1.3+i))*k) end
		if not downAt and os.clock()>=nextTick then
			nextTick=os.clock()+.5+math.random()*.8
			ctx.sound('click',centre+Vector3.new((math.random()-.5)*sz.X,sz.Y*.4,(math.random()-.5)*sz.Z),.18,.7+math.random()*.3,2)
		end
		if downAt and os.clock()-downAt>=2.6 then break end
		if not ctx.wait(1/30) then break end
	end
	return true
end
function V.b(ctx)
	if ctx.attr('ExtractFanAt') then return false end
	local rotor=fanRotor(ctx);if not rotor then return false end
	if not ctx.claim() then return false end
	local base=rotor:GetPivot();local blade=rotor:FindFirstChildWhichIsA('BasePart',true)
	local axis=blade and blade.CFrame.LookVector or Vector3.xAxis;local c=blade and blade.Position or base.Position
	ctx.guard(function()if not ctx.attr('ExtractFanAt') then pcall(function()rotor:PivotTo(base) end) end end)
	local ang,speed,stopAt,t0,last=0,0,nil,os.clock(),os.clock()
	while ctx.alive() and not ctx.attr('ExtractFanAt') do
		local dt=os.clock()-last;last=os.clock()
		if not stopAt and (ctx.dist(c)<10 or os.clock()-t0>35) then stopAt=os.clock() end
		local want=stopAt and 0 or -8*2*math.pi/60 -- 8 rpm, BACKWARDS to how the real fan turns
		speed+=(want-speed)*math.min(1,dt*(stopAt and 2 or 1.2));ang+=speed*dt
		rotor:PivotTo(CFrame.new(c)*CFrame.fromAxisAngle(axis,ang)*CFrame.new(-c)*base)
		if stopAt and math.abs(speed)<.005 then break end
		if not ctx.wait(1/30) then break end
	end
	return true
end
function V.c(ctx)
	local wheels=pivots(art(ctx,'Handwheels'));if #wheels==0 then return false end
	local t0=os.clock();local turned=false
	while ctx.alive() and os.clock()-t0<30 do
		local seen=false;for _,w in wheels do if onScreen(w.c.Position) then seen=true break end end
		if not seen then turned=true break end
		if not ctx.wait(.1) then return false end
	end
	if not turned or not ctx.claim() then return false end
	for _,w in wheels do turn(w,math.pi/2) end
	-- keep them turned for the rest of this run (also if the beat is aborted); put them back when the run ends
	local floor,act=ctx.floor,ctx.attr('ActivatedAt')
	task.spawn(function()
		while floor.Parent and floor:GetAttribute('ActivatedAt')==act do task.wait(1) end
		for _,w in wheels do pcall(function()w.m:PivotTo(w.base) end) end
	end)
	local t1=os.clock()
	while ctx.alive() and os.clock()-t1<30 do
		for _,w in wheels do if onScreen(w.c.Position) and ctx.dist(w.c.Position)<40 then ctx.sound('creak',w.hub,.2,.7,3);return true end end
		task.wait(.1)
	end
	return true
end
local beat={id='plant',kind='E',variants={'a','b','c'}}
function beat.canRun(ctx)
	if ctx.stage()~='Vent' then return false end
	local at=ctx.attr('StageAt');if type(at)=='number' and ctx.now()-at>WINDOW then return false end
	local r=ctx.root();if not r then return false end
	local p=r.Position-offset(ctx)
	if ctx.variant=='b' and not ctx.attr('ExtractFanAt') then return inBox(p,FANROOM) or (p-DOOR).Magnitude<6 end
	return inBox(p,DOSING) or (p-DOOR).Magnitude<10
end
function beat.run(ctx,variant)
	local order=variant=='a' and {'a','c'} or {variant or 'a','c','a'}
	for _,v in order do
		local ok=V[v](ctx)
		if ok then ctx.hook('plant_'..v);return true end
		if ctx.claimed then return true end
	end
	return false
end
return beat
