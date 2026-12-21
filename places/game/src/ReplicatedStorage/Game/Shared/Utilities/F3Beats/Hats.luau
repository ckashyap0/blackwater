--!nonstrict
-- F3Beats.Hats (Dec 13, package B; vault Research/'Dec13 - Horror Research and Floor 3 Beat Map' A1 + the A9 hats
-- callback). A THREAD (Start) for Utilities.F3Anomalies (interface: F3Beats._README).
-- The OTHER SHIFT: a hook rail on the landing wall (BlackwaterAuthoring.Level3.17_Anomalies.B.HatRail), five hooks,
-- and ONE MORE hard hat than there are crew (2-5 shown; the last one shown is the extra one).
--   open    MetMartyAt is set and you are within 18 studs of the rail: the extra hat is wet (darker, glossy), a wet
--           patch under it, and now and then a single drop falls with a soft drip.
--   middle  the stage is Filter4 and the rail is off your screen: the wet hat is GONE. The next time you see the rail,
--           its empty hook is still swinging (decays over 6 s, one creak).
--   payoff  Shift Change (Beat_LightsDie): every hat on the rail is wet and a wet footprint trail runs to the lift.
-- Client only (this screen); every change is put back when the run ends.
-- Debug (Studio): EHF3Beat = 'hats|open' / 'hats|middle' / 'hats|payoff'.
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local WET=Color3.fromRGB(70,62,48)
local shared={force=nil}
local function onScreen(pos)
	local cam=workspace.CurrentCamera;if not cam then return false end
	local v,vis=cam:WorldToViewportPoint(pos);return vis and v.Z>0 and v.Z<90
end
local function parts(m)
	local t={};if m:IsA('BasePart') then table.insert(t,m) end
	for _,d in m:GetDescendants() do if d:IsA('BasePart') then table.insert(t,d) end end;return t
end
local function box(m)if m:IsA('Model') then return m:GetBoundingBox() end;return m.CFrame,m.Size end
local function bind(floor)
	local a=floor:FindFirstChild('17_Anomalies');local b=a and a:FindFirstChild('B');local r=b and b:FindFirstChild('HatRail')
	if not r then return nil end
	local S={rail=r,slots={},saved={}}
	for i=1,5 do
		local hook=r:FindFirstChild('Hook'..i);local hat=r:FindFirstChild('Hat'..i);local wet=r:FindFirstChild('Wet'..i)
		if hook and hat then
			local pin=hook:FindFirstChild('Pin',true)
			table.insert(S.slots,{hook=hook,hat=hat,wet=wet,pin=pin,pin0=pin and pin.CFrame,hook0=hook:GetPivot()})
		end
	end
	return #S.slots>0 and S or nil
end
local function save(S,p,props)
	local s=S.saved[p];if not s then s={};S.saved[p]=s end
	for _,k in props do if s[k]==nil then s[k]=p[k] end end
end
local function hide(S,m,on)for _,p in parts(m) do save(S,p,{'Transparency'});p.Transparency=on and 1 or S.saved[p].Transparency end end
local function wetHat(S,sl)
	for _,p in parts(sl.hat) do save(S,p,{'Color','Reflectance'});p.Color=S.saved[p].Color:Lerp(WET,.55);p.Reflectance=.18 end
	if sl.wet then for _,p in parts(sl.wet) do save(S,p,{'Transparency'});p.Transparency=p:GetAttribute('WetTransparency') or .35 end end
end
local function drop(ctx,sl)
	if not sl.wet then return end
	local hb,size=box(sl.hat);local wp=box(sl.wet)
	local top=Vector3.new(wp.Position.X,hb.Position.Y-size.Y/2-.05,wp.Position.Z)
	local d=ctx.part({Name='HatDrop',Shape=Enum.PartType.Ball,Size=Vector3.new(.09,.09,.09),Material=Enum.Material.Glass,
		Color=Color3.fromRGB(30,32,30),Transparency=.25,Position=top})
	task.spawn(function()
		local t0=os.clock();local h=top.Y-wp.Position.Y
		while d.Parent and os.clock()-t0<.4 do local u=math.min((os.clock()-t0)/.4,1);d.Position=top-Vector3.new(0,h*u*u,0);task.wait() end
		if d.Parent then d:Destroy() end
		if ctx.alive() then ctx.sound('drip',wp.Position,.22,1.1,3) end
	end)
end
local function trail(ctx,S)
	local dock=ctx.find('ElevatorDock');if not dock then return end
	local rcf=S.rail:GetPivot()
	local from=rcf.Position+rcf.LookVector*2.2
	local flat=Vector3.new(dock.Position.X-from.X,0,dock.Position.Z-from.Z);local L=flat.Magnitude;if L<4 then return end
	local dir=flat.Unit;local side=dir:Cross(Vector3.yAxis);L-=2.5
	local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.RespectCanCollide=true
	local ex={};for _,p in Players:GetPlayers() do if p.Character then table.insert(ex,p.Character) end end;rp.FilterDescendantsInstances=ex
	for k=0,math.floor(L/1.35) do
		local p=from+dir*(k*1.35)+side*((k%2==0) and .32 or -.32)
		-- cast from just above the landing floor (the dock's height), and only print on the floor itself
		local hit=workspace:Raycast(Vector3.new(p.X,dock.Position.Y+3,p.Z),Vector3.new(0,-6,0),rp)
		if hit and hit.Normal.Y>.9 and math.abs(hit.Position.Y-dock.Position.Y)<1.5 then
			ctx.part({Name='WetPrint',Size=Vector3.new(.42,.02,.95),Material=Enum.Material.Glass,Color=Color3.fromRGB(26,28,27),
				Transparency=.45,Reflectance=.12,CFrame=CFrame.lookAt(hit.Position,hit.Position+dir)*CFrame.new(0,.01,0)})
		end
	end
end
local beat={id='hats',kind='M',noSkip=true,ledger=false}
function beat.Start(ctx)
	local floor=ctx.floor
	local S=bind(floor);if not S then ctx.log('no hat rail art (17_Anomalies.B.HatRail)') return end
	shared.force=nil
	local conn
	ctx.guard(function()
		if conn then conn:Disconnect() end
		for p,s in S.saved do for k,v in s do pcall(function()p[k]=v end) end end
		for _,sl in S.slots do pcall(function()sl.hook:PivotTo(sl.hook0) end) end
	end)
	local shown=math.clamp(#Players:GetPlayers()+1,2,#S.slots)
	for k,sl in S.slots do sl.shown=k<=shown;if not sl.shown then hide(S,sl.hat,true) end end
	local extra=S.slots[shown]
	local st={phase='idle',nextDrop=0,gone=false,pendingSwing=false,swingAt=nil}
	conn=RunService.Heartbeat:Connect(function()
		local ok,err=pcall(function()
			if not ctx.alive() then conn:Disconnect() return end
			local root=ctx.root()
			local railPos=S.rail:GetPivot().Position
			local dist=root and (root.Position-railPos).Magnitude or math.huge
			local f=shared.force
			-- payoff
			local ld=floor:GetAttribute('Beat_LightsDie')
			if st.phase~='payoff' and (f=='payoff' or (type(ld)=='number' and ctx.now()-ld<90)) then
				st.phase='payoff';shared.force=nil;st.swingAt=nil;st.pendingSwing=false;extra.hook:PivotTo(extra.hook0)
				for _,sl in S.slots do if sl.shown and not (sl==extra and st.gone) then wetHat(S,sl) end end
				trail(ctx,S);ctx.hook('hats_payoff')
				return
			end
			if st.phase=='payoff' then return end
			-- open
			if st.phase=='idle' and (f=='open' or f=='middle' or (type(floor:GetAttribute('MetMartyAt'))=='number' and dist<18)) then
				st.phase='open';if f=='open' then shared.force=nil end;wetHat(S,extra);ctx.hook('hats_open')
			end
			if st.phase=='open' and not st.gone and dist<30 and os.clock()>=st.nextDrop then
				st.nextDrop=os.clock()+2.4+math.random()*1.6;drop(ctx,extra)
			end
			-- middle
			if st.phase=='open' and not st.gone and (shared.force=='middle' or (floor:GetAttribute('Stage')=='Filter4' and not onScreen(railPos))) then
				st.gone=true;shared.force=nil;hide(S,extra.hat,true);if extra.wet then hide(S,extra.wet,true) end
				st.pendingSwing=true
			end
			if st.pendingSwing and onScreen(railPos) and dist<45 then
				st.pendingSwing=false;st.swingAt=os.clock();ctx.hook('hats_middle')
				ctx.sound('creak',extra.pin or railPos,.3,1.4,3)
			end
			if st.swingAt then
				local u=os.clock()-st.swingAt
				if u>=6 then extra.hook:PivotTo(extra.hook0);st.swingAt=nil
				else
					local a=math.rad(16)*math.exp(-u/2.2)*math.sin(u*2*math.pi/1.5) -- ~0.7 Hz pendulum, decaying
					local pc=extra.pin0 or extra.hook0 -- the pin's Z axis is the wall normal: swing in the wall plane
					extra.hook:PivotTo(pc*CFrame.Angles(0,0,a)*pc:Inverse()*extra.hook0)
				end
			end
		end)
		if not ok then warn('[ElevatorHorror] F3 hats: '..tostring(err));conn:Disconnect() end
	end)
end
function beat.canRun()return false end
function beat.run(ctx,variant)
	shared.force=(variant=='middle' or variant=='payoff') and variant or 'open'
	ctx.log('forced',shared.force);return 0
end
return beat
