--!nonstrict
-- F3Beats.Clocks (Dec 13, package B "Time and the other shift"; vault Research/'Dec13 - Horror Research and Floor 3
-- Beat Map' A4 + the A9 clock callback). A THREAD (Start) for Utilities.F3Anomalies (interface: F3Beats._README).
-- Four wall clocks (BlackwaterAuthoring.Level3.17_Anomalies.B.Clocks: landing, lab, office, motor control):
--   a  from arrival every clock runs (7:26, real time) but only the LANDING clock ticks.
--   b  the analyser finishes (AnalyseProgress>=100) or the stage reaches Beds: the ticking stops and every clock reads
--      7:40 and stays there. A clock on your screen freezes where it is and only jumps to 7:40 once it is off screen.
--   c  the blackout (HallPower==0): 6 s in, all four tick in step for 8 s, then dead silence (never during a hunt).
--   d  Shift Change (Beat_LightsDie): every clock runs BACKWARDS, silent (no new sound over the knocks).
-- Client only: the hands are turned with PivotTo on this screen, restored when the run ends.
-- Art: each clock Model has Hub (a Part on the face centre, its Z axis INTO the wall), HandHour and HandMinute
-- (authored pointing at 12). Debug (Studio): EHF3Beat = 'clocks|b' / 'clocks|c' / 'clocks|d' / 'clocks|a'.
local RunService=game:GetService('RunService')
local Shared=game.ReplicatedStorage.Game.Shared
local L3=require(Shared.Config.Level3)
local START=7*60+26 -- clock minutes when the floor activates
local STOP=7*60+40  -- shift change
local BACK=1        -- (d) clock minutes per real second, backwards, one step a second
local TICK_VOL,TICK_RANGE=.5,40
local shared={force=nil} -- debug: the polled run() hands a forced phase to the thread
local function onScreen(pos)
	local cam=workspace.CurrentCamera;if not cam then return false end
	local v,vis=cam:WorldToViewportPoint(pos);return vis and v.Z>0 and v.Z<120
end
local function stageIndex(name)
	for i,n in L3.Stages or {} do if n==name or (type(n)=='table' and (n.Id==name or n.Name==name)) then return i end end
	return nil
end
local function bind(floor)
	local a=floor:FindFirstChild('17_Anomalies');local b=a and a:FindFirstChild('B');local f=b and b:FindFirstChild('Clocks')
	if not f then return nil end
	local list={}
	for _,m in f:GetChildren() do
		local hub=m:FindFirstChild('Hub');local hr=m:FindFirstChild('HandHour');local mn=m:FindFirstChild('HandMinute')
		if hub and hr and mn and hub:IsA('BasePart') then
			table.insert(list,{hub=hub,c=hub.CFrame,hr=hr,mn=mn,hr0=hr:GetPivot(),mn0=mn:GetPivot(),landing=m:GetAttribute('Landing')==true})
		end
	end
	return #list>0 and list or nil
end
-- + angle about the hub's Z (into the wall) = clockwise as seen from the room
local function setTime(c,minutes)
	if c.shown==minutes then return end
	c.shown=minutes
	local ma=(minutes%60)/60*math.pi*2;local ha=(minutes%720)/720*math.pi*2
	local inv=c.c:Inverse()
	c.mn:PivotTo(c.c*CFrame.Angles(0,0,ma)*inv*c.mn0)
	c.hr:PivotTo(c.c*CFrame.Angles(0,0,ha)*inv*c.hr0)
end
local function tick(c,vol)
	local id=L3.Sounds and L3.Sounds.click;if type(id)~='string' then return end
	local s=Instance.new('Sound');s.SoundId=id;s.Volume=vol;s.RollOffMode=Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance=4;s.RollOffMaxDistance=TICK_RANGE;s.Parent=c.hub;s:Play()
	game:GetService('Debris'):AddItem(s,2)
end
local beat={id='clocks',kind='M',noSkip=true,ledger=false}
function beat.Start(ctx)
	local floor=ctx.floor
	local clocks=bind(floor);if not clocks then ctx.log('no clock art (17_Anomalies.B.Clocks)') return end
	shared.force=nil
	local st={phase='a',t0=os.clock(),lastSec=-1,blackAt=nil,cDone=false,backAt=nil,lastTick=nil}
	local conn
	ctx.guard(function()
		if conn then conn:Disconnect() end
		for _,c in clocks do pcall(function()c.mn:PivotTo(c.mn0);c.hr:PivotTo(c.hr0) end) end
	end)
	local function stopped()
		if shared.force=='b' or shared.force=='c' then return true end
		local ap=floor:GetAttribute('AnalyseProgress');if type(ap)=='number' and ap>=100 then return true end
		local i,j=stageIndex(floor:GetAttribute('Stage')),stageIndex('Beds')
		return i~=nil and j~=nil and i>=j
	end
	conn=RunService.Heartbeat:Connect(function()
		local ok,err=pcall(function()
			if not ctx.alive() then conn:Disconnect() return end
			-- d: Shift Change -> backwards, silent
			local ld=floor:GetAttribute('Beat_LightsDie')
			if st.phase~='d' and (shared.force=='d' or (type(ld)=='number' and ctx.now()-ld<90)) then
				st.phase='d';st.backAt=os.clock();shared.force=nil;ctx.hook('clocks_d')
			end
			if st.phase=='d' then
				local s=math.floor((os.clock()-st.backAt)*BACK)
				for _,c in clocks do setTime(c,STOP-s) end
				return
			end
			if shared.force=='a' then shared.force=nil;st.phase='a';st.t0=os.clock();st.cDone=false;st.blackAt=nil;for _,c in clocks do c.frozen=nil end end
			-- b: the analyser says 1974 -> every clock stops at 7:40
			if st.phase=='a' and stopped() then
				st.phase='b';ctx.hook('clocks_b')
				for _,c in clocks do c.frozen=true end
				if shared.force=='b' then shared.force=nil end
			end
			if st.phase=='a' then
				local sec=math.floor(os.clock()-st.t0)
				if sec~=st.lastSec then
					st.lastSec=sec
					for _,c in clocks do setTime(c,START+sec/60);if c.landing then tick(c,TICK_VOL) end end
				end
				return
			end
			for _,c in clocks do if c.frozen and not onScreen(c.hub.Position) then c.frozen=nil;setTime(c,STOP) end end
			-- c: the blackout -> 6 s later, all four tick in step for 8 s (once)
			if shared.force=='c' then shared.force=nil;st.cDone=false;st.blackAt=os.clock()-6 end
			if not st.cDone then
				local hp=floor:GetAttribute('HallPower')
				local dark=type(hp)=='number' and hp<=0
				if dark and not st.blackAt then st.blackAt=os.clock() end
				if not dark and st.blackAt and os.clock()-st.blackAt<6 then st.blackAt=nil end
				if st.blackAt then
					local u=os.clock()-st.blackAt-6
					if u>=0 then
						local k=math.floor(u)
						if ctx.busy() or k>=8 then st.cDone=true
						elseif k~=st.lastTick then
							st.lastTick=k;if k==0 then ctx.hook('clocks_c') end
							for _,c in clocks do tick(c,TICK_VOL*.8) end
						end
					end
				end
			end
		end)
		if not ok then warn('[ElevatorHorror] F3 clocks: '..tostring(err));conn:Disconnect() end
	end)
end
-- debug only: never polled (canRun false); a forced run hands the phase to the thread
function beat.canRun()return false end
function beat.run(ctx,variant)
	shared.force=(variant=='a' or variant=='c' or variant=='d') and variant or 'b'
	ctx.log('forced phase',shared.force);return 0
end
return beat
