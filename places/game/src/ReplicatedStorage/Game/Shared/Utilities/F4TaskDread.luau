--!nonstrict
-- FLOOR 4 TASK DREAD (Dec 22, Ryan: 'good sound effects, no rock music but scary and creepy sound effects while doing
-- tasks'). Client only, this screen only, started and stepped by Utilities.F4Ambience. SOUND ONLY: no figure, no
-- jumpscare, no words, no music.
--   1. ROOM BEDS (EMITTERS): every room hums from its own machines (3D, quiet, looped, each drifting in pitch and level
--      so no loop is heard). Only the nearest MAX_NEAR play (MAX_NEAR_LOW on phones); the rest are stopped.
--   2. THE BUILD: while YOU have a job open the machines thin out and the ventilation dies away under you, and a very low
--      hum comes up (its overtones are what a phone speaker plays, the ear fills in the bottom).
--   3. EVENTS: now and then ONE thing happens behind your back, at a real place, out of view and MIN_DIST+ away. Never
--      the same event twice in a run. Some slots are left empty on purpose.
--   4. THE STOP: about once a floor everything stops dead for a second.
-- It gives way to Marty: while a scare of his, a whisper, the hammering or any Fear.Duck runs, the beds go down with it
-- and no event starts; a chase, the blackout, a cut, a death or leaving the floor stops everything.
-- Research: Alien: Isolation drops the station's own noise away when something is near; Amnesia: The Bunker keeps a barely
-- heard tone up and scares by taking it away; small speakers: overtones carry a bass note they cannot play.
--
-- SOUNDS (all creator ProSoundEffects, checked Dec 22: IsLoaded, TimeLength > 0)
--  beds   9112825161 Machine Room 2 (racks, tape drives)      9112825373 Machine Room 3 (racks, disk cabinets)
--         9112825488 Machine Room 4 (generator, compressor, store pump)
--         9120406603 Ventilator Deep Rumble 1 (fans, air handlers, vents)
--         9112889082 Transformer Hum 1 (UPS, terminal frames, MCC, and the low layer)
--         9112823813 Light Bulb Buzz 2 (lamps, monitors)       9125446564 Command Room Tone (control desk, core drum)
--         9112840450 Old Ice Machine 1 (fridge)                9112852465 Rain Drizzle, indoors (water in the pipes)
--         9120526794 / 9120526768 Drips into Tin 5 / 4 (leaks) 9112893331 Drips in Bathroom 2 (sink)
--  events 9120880314 Wood Grab 17 (the game's concrete footstep)   9116765714 / 9116764860 Pole Hit with Wrench 11 / 4 (pipes)
--         9125667687 File Cabinet Body Impact (duct)  9113523963 Body Impact (steps overhead)  9114225758 Echoing Metal Bang 5 (far tank)
--         9117916062 / 9117907519 Prison Door 1 / 3, very distant closes    9117909821 Prison Door 3 (latch)
--         9120829478 Rickety Chair  9120806410 Chair, sit down  9113704608 Cane Chair  9114513106 Folding Chair
--         9114493393 / 9114493656 Floor Creaks 2 / 8          9126003226 Steel Lockers 2
--         9119197054 Books Slide  9114061295 / 9114061433 Desk Drawer 4 / 6   9117373365 Blanket Pull (cloth)
--         9113677992 Camera Motor Wind (tape motor)           9116878304 Metal Stress 9
--         9114212934 Button Click 14 (relay, clock tick)      9113586909 Breathing Tone (a breath inside the fan)
--         9120519525 Water Drip   9114533169 the floor's clunk   9116275998 Electrical arc
--         9113603652 water in a pipe    9116822056 Metal Lid Scrape (Dec 23 e1: no drum-like tanks, no grit)
local ENABLED=true          -- false = Floor 4 sounds exactly as before Dec 22 (F4Ambience reads this too)
local EVENTS_ON=true        -- false = room beds only
local BED_GAIN=1            -- all room beds
local EVENT_GAIN=1          -- all events
local SUB_VOL=.05           -- the low layer at full build
local MAX_NEAR,MAX_NEAR_LOW=12,8   -- looped emitters playing at once (PC / phones and the low tier)
local HEAR=62               -- studs: past this an emitter is stopped
local THROUGH_WALL=.4       -- an emitter in another room
local FIRST={3,6}           -- s after a job opens before the first event
local GAP={5,14}            -- s between events
local EMPTY=.18             -- chance that a slot stays silent (never a job's first one)
local MIN_DIST,MAX_DIST=12,75
local BUILD_TAU=9           -- s: how fast the room thins while you work
local FLOOR_LEVEL={mach=.32,vent=.1,lamp=.6,water=.85} -- what is left of each kind at full build
local STOP_LEN={1,1.5}      -- s of dead silence

local RunService=game:GetService('RunService')
local SoundService=game:GetService('SoundService')
local Players=game:GetService('Players')
local ContentProvider=game:GetService('ContentProvider')
local Fear=require(script.Parent.MartyFear)
local Ledger=require(script.Parent.ScareLedger)
local Pitch=require(script.Parent.SoundPitch)
local MobilePerf=require(script.Parent.MobilePerf)
local player=Players.LocalPlayer
local STUDIO=RunService:IsStudio()

local Dread={Enabled=ENABLED}
local V=Vector3.new

-- all positions are where the thing stands in the authored Level4; frameOf() moves them with the floor's clone
local AUTH_CHECK=CFrame.new(-80,-127.5,-64)      -- Checkpoints.Checkpoint2_ServerDoor
local AUTH_PIVOT=CFrame.new(-8,-258.35,-97.25)
-- {name, x0,x1, z0,z1}; anything else is the halls
local ROOMS={
	{'Server Room',-154,-88,-90,-38},{'Wiring Room',-122,-88,-138,-102},{'Control Room',-24,24,-120,-71},
	{'Monitoring',88,122,-89,-54},{'Break Room',88,122,-138,-103},{'Records',24,57,-104,-71},{'Store',-57,-24,-121,-104},
	{'Locker Room',24,57,-121,-104},{"Supervisor's Office",-57,-24,-104,-71},{'Core Room',-44,44,-190,-151},
}
local MR2,MR3,MR4,VENT,TRANS,BULB,CMD,ICE,RAIN,TIN5,TIN4,SINK=9112825161,9112825373,9112825488,9120406603,9112889082,9112823813,9125446564,9112840450,9112852465,9120526794,9120526768,9112893331
-- {object it comes from, room, kind, position, id, volume, speed, high-end dB}
local EMITTERS={
	{'rack row, west end','Server Room','mach',V(-133,-126,-71),MR2,.11,.86,-4},
	{'rack row, middle','Server Room','mach',V(-121,-126,-56),MR3,.1,.94,-3},
	{'rack row, east end','Server Room','mach',V(-112,-126,-71),MR2,.09,1.03,-5},
	{'air handler','Server Room','vent',V(-151,-125,-82),VENT,.15,1,-4},
	{'UPS cabinet','Server Room','mach',V(-122,-126,-41),TRANS,.035,1,-8},
	{'leak in the aisle','Server Room','water',V(-128,-129,-64),TIN5,.07,.8,-6},
	{'generator','Wiring Room','mach',V(-106,-127,-115),MR4,.09,.62,-8},
	{'terminal frame','Wiring Room','mach',V(-112,-125,-134),TRANS,.055,1.02,-4},
	{'vent grille','Wiring Room','vent',V(-89,-122,-112),VENT,.12,.84,-7},
	{'caged lamp','Wiring Room','lamp',V(-104,-115,-128),BULB,.02,.9,-6},
	{'control desk','Control Room','mach',V(0,-126,-100),CMD,.09,1,-4},
	{'UPS cabinet','Control Room','mach',V(22,-126,-102),TRANS,.045,.98,-6},
	{'disk cabinet','Control Room','mach',V(21,-126,-76),MR3,.07,.9,-5},
	{'wall fan','Control Room','vent',V(22.5,-118,-116),VENT,.11,1.1,-3},
	{'caged lamp','Control Room','lamp',V(-16,-115,-84),BULB,.018,.95,-6},
	{'wall fan','Monitoring','vent',V(89,-119,-72),VENT,.12,1.14,-3},
	{'disk cabinet','Monitoring','mach',V(92,-126,-85),MR2,.08,.96,-4},
	{'monitors','Monitoring','lamp',V(106,-125,-64),BULB,.03,1.25,-2},
	{'fridge','Break Room','mach',V(112,-126,-105),ICE,.085,.8,-9},
	{'sink','Break Room','water',V(108,-127,-105),SINK,.06,.85,-5},
	{'work pendant','Break Room','lamp',V(104,-115,-120),BULB,.02,.85,-6},
	{'tape drives','Records','mach',V(54,-126,-82),MR3,.08,1.05,-3},
	{'pipe header','Records','water',V(25,-125,-86),RAIN,.06,.75,-14},
	{'caged lamp','Records','lamp',V(40,-115,-96),BULB,.022,.88,-6},
	{'pump','Store','mach',V(-27,-127,-116),MR4,.08,.55,-10},
	{'overhead pipe','Store','water',V(-40,-115,-107),RAIN,.07,.7,-14},
	{'wall fan','Locker Room','vent',V(24.5,-119,-112),VENT,.12,.95,-5},
	{'overhead pipe','Locker Room','water',V(40,-115,-107),RAIN,.06,.8,-14},
	{'wall fan',"Supervisor's Office",'vent',V(-55,-119,-100),VENT,.11,1.06,-5},
	{'sectional tank',"Supervisor's Office",'water',V(-47,-127,-79),TIN4,.06,.7,-8},
	{'MCC, west','Core Room','core',V(-39,-125,-166),TRANS,.06,.95,-6},
	{'MCC, east','Core Room','core',V(39,-125,-166),TRANS,.055,1.01,-6},
	{'core drum','Core Room','core',V(0,-122,-165),CMD,.13,.5,-8},
	{'leak by the filters','Core Room','water',V(-24,-129,-155),TIN4,.06,.78,-8},
	{'ceiling vent','Halls','vent',V(-63,-115,-80),VENT,.11,.88,-7},
	{'ceiling vent','Halls','vent',V(0,-115,-50),VENT,.1,.8,-7},
	{'duct','Halls','vent',V(62,-116,-90),VENT,.11,.92,-7},
	{'ceiling vent','Halls','vent',V(0,-115,-140),VENT,.1,.78,-8},
	{'compressor','Halls','mach',V(46,-127,-68),MR4,.07,.7,-9},
	{'caged lamp','Halls','lamp',V(-32,-115,-128),BULB,.022,.8,-6},
	{'caged lamp','Halls','lamp',V(48,-115,-128),BULB,.022,.92,-6},
	{'leak','Halls','water',V(-62,-129,-98),TIN5,.06,.74,-7},
	{'leak','Halls','water',V(36,-129,-130),TIN4,.06,.82,-7},
}
------------------------------------------------------------------ the events
local STEP,WR1,WR2,TANK10,TANK1,TANK4=9120880314,9116765714,9116764860,9125667687,9113523963,9114225758
local DOOR1,DOOR3,LATCH,CHAIR,SIT,CANE,FOLD=9117916062,9117907519,9117909821,9120829478,9120806410,9113704608,9114513106
local FL2,FL8,LOCK2,SLIDE,DRAW4,DRAW6,CLOTH=9114493393,9114493656,9126003226,9119197054,9114061295,9114061433,9117373365
local MOTOR,STRESS,CLICK,BREATH,DRIP1,CLUNK,ARC,PIPEW,SCRAPE=9113677992,9116878304,9114212934,9113586909,9120519525,9114533169,9116275998,9113603652,9116822056
-- a note is {time, id, volume, speed, how far along the path 0..1}
local function rep(n,gap,id,vol,speed,wander)
	local out={};local t=0
	for i=1,n do table.insert(out,{t,id,vol*(.85+math.random()*.3),speed,n>1 and (i-1)/(n-1) or 0});t+=gap*(1+(math.random()-.5)*(wander or .12)) end
	return out
end
local function join(...) local out={};for _,l in {...} do for _,x in l do table.insert(out,x) end end;return out end
local function pattern(times,id,vol,speed) local out={};for _,t in times do table.insert(out,{t,id,vol,speed,0}) end;return out end
-- at: places to choose from, {from} or {from,to}. cut={kind,seconds}: that kind of bed dies under the event.
-- follow=true: steps that go on only while you work. You stop, they stop. Then one more.
local EVENTS={
	Upload={
		{'racks_dying',at={{V(-112,-126,-56)}},cut={'mach',5},make=function() return join(rep(5,.8,CLICK,.4,.55),{{4.3,CLUNK,.3,.6,0}}) end},
		{'aisle_steps',at={{V(-118,-129,-64),V(-134,-129,-64)}},follow=true,make=function() return rep(16,.78,STEP,.55,.72) end},
		{'hall_door',at={{V(-64,-125,-64)},{V(-48,-125,-128)}},make=function() return {{0,DOOR1,.6,.9,0}} end},
		{'battery_drawer',at={{V(-104,-128,-43)},{V(-120,-127,-41)}},make=function() return {{0,DRAW4,.45,.72,0},{2.6,LATCH,.22,.85,0}} end},
		{'breath_in_the_racks',at={{V(-121,-125,-71)},{V(-124,-125,-56)}},cut={'mach',7},make=function() return {{.8,BREATH,.4,.62,0}} end},
		{'pipe_three_three_one',at={{V(-120,-115,-85)},{V(-110,-115,-45)}},make=function() return pattern({0,.5,1,2.6,3.1,3.6,6.4},WR1,.3,.62) end},
		{'duct_crawl',at={{V(-112,-122,-90),V(-112,-122,-104)}},make=function() return rep(5,1.05,TANK10,.32,.7,.5) end},
		{'reel_runs',at={{V(-100,-126,-83)}},make=function() return {{0,MOTOR,.35,.6,0},{1.6,MOTOR,.3,.5,0},{3.6,CLICK,.4,.5,0}} end},
	},
	Wires={
		{'drip_stops',at={{V(-94,-129,-107)},{V(-97,-129,-131)}},cut={'water',9},make=function() return rep(8,1.02,DRIP1,.5,.92,.04) end},
		{'reel_creak',at={{V(-97,-128,-118)},{V(-103,-128,-133)}},make=function() return {{0,CHAIR,.4,.62,0}} end},
		{'cloth_then_step',at={{V(-98,-127,-110),V(-101,-129,-112)}},make=function() return {{0,CLOTH,.28,.7,0},{1.9,STEP,.45,.7,1}} end},
		{'drag_in_the_hall',at={{V(-76,-129,-128),V(-60,-129,-128)}},make=function() return {{0,SCRAPE,.4,.7,0},{2.8,SCRAPE,.32,.66,1}} end},
		{'generator_cools',at={{V(-103,-128,-117)}},cut={'mach',8},make=function() return pattern({0,.45,1,1.7,2.6,3.9,5.9},CLICK,.42,.42) end},
		{'corridor_steps',at={{V(-64,-129,-84),V(-66,-129,-112)}},follow=true,make=function() return rep(16,.86,STEP,.7,.66) end},
		{'pipe_answer',at={{V(-94,-115,-120),V(-104,-115,-104)}},make=function() return {{0,WR2,.3,.66,0},{.55,WR2,.3,.66,0},{3.4,WR1,.24,.58,1},{3.95,WR1,.24,.58,1}} end},
		{'server_door',at={{V(-88,-125,-64)}},make=function() return {{0,DOOR3,.5,.86,0}} end},
	},
	Breakers={
		{'chair_shifts',at={{V(-11,-127,-108)},{V(-11,-127,-86)}},make=function() return {{0,CHAIR,.42,.82,0}} end},
		{'someone_sits',at={{V(-11,-127,-86)},{V(-11,-127,-108)}},make=function() return {{0,CLOTH,.2,.8,0},{1,SIT,.5,.78,0}} end},
		{'north_door_latch',at={{V(0,-126,-71)}},make=function() return {{0,LATCH,.4,.8,0}} end},
		{'steps_overhead',at={{V(-4,-111,-76),V(6,-111,-112)}},make=function() return rep(6,.95,TANK1,.22,.55,.1) end},
		{'locker_shuts',at={{V(41,-126,-107)}},make=function() return {{0,LOCK2,.55,.8,0}} end},
		{'paper_slides',at={{V(-8,-126,-100)}},make=function() return {{0,SLIDE,.4,.75,0},{1.5,FL8,.35,.8,0}} end},
		{'far_tank',at={{V(-27,-127,-116)},{V(0,-124,-150)}},cut={'vent',7},make=function() return {{0,TANK4,.6,.5,0}} end},
		{'room_steps',at={{V(-6,-129,-92),V(2,-129,-92)}},follow=true,make=function() return rep(12,.82,STEP,.55,.7) end},
	},
	Dials={
		{'empty_chair',at={{V(-11,-127,-86)},{V(10,-127,-86)}},make=function() return {{0,CANE,.45,.7,0},{2.2,CHAIR,.3,.7,0}} end},
		{'clock_stops',at={{V(10,-117,-72)}},cut={'vent',9},make=function() return rep(8,1,CLICK,.4,.7,0) end},
		{'metal_settles',at={{V(-22,-115,-76)},{V(20,-115,-74)}},make=function() return {{0,STRESS,.24,.55,0}} end},
		{'door_tried_twice',at={{V(0,-126,-71)},{V(0,-126,-120)}},make=function() return {{0,LATCH,.32,1,0},{1.7,LATCH,.4,.9,0}} end},
		{'hall_steps',at={{V(-26,-129,-64),V(16,-129,-64)},{V(24,-129,-128),V(-14,-129,-128)}},follow=true,make=function() return rep(16,.8,STEP,.8,.68) end},
		{'pipe_runs_dry',at={{V(18,-115,-76)},{V(-18,-115,-114)}},cut={'water',8},make=function() return {{0,PIPEW,.3,.75,0},{4.2,WR2,.2,.5,0}} end},
		{'breath_in_the_fan',at={{V(22.5,-118,-116)}},cut={'vent',7},make=function() return {{.6,BREATH,.42,.58,0}} end},
		{'store_box',at={{V(-40,-128,-111)}},make=function() return {{0,FL2,.4,.62,0},{1.4,TANK10,.28,.6,0}} end},
	},
	Radio={
		{'two_doors',at={{V(64,-125,-64),V(80,-125,-64)}},make=function() return {{0,DOOR1,.45,.86,0},{4.6,LATCH,.45,.8,1}} end},
		{'file_drawer',at={{V(94,-127,-57)},{V(92,-126,-85)}},make=function() return {{0,DRAW6,.5,.66,0}} end},
		{'chair_rolls',at={{V(97,-128,-68)}},make=function() return {{0,FOLD,.4,.7,0},{.9,CHAIR,.36,.78,0}} end},
		{'fridge_dies',at={{V(112,-126,-105)},{V(103,-126,-105)}},cut={'mach',9},make=function() return {{0,TANK10,.3,.6,0},{.7,TANK10,.2,.55,0},{1.6,CLICK,.35,.5,0}} end},
		{'steps_to_the_door',at={{V(66,-129,-64),V(86,-129,-64)}},make=function() return join(rep(6,.84,STEP,.7,.68),{{6.2,FL2,.4,.7,1}}) end},
		{'grate_taps',at={{V(88,-122,-80)}},make=function() return pattern({0,.32,.64,2.4},WR2,.18,1.05) end},
		{'cloth_by_the_shelf',at={{V(97,-126,-86)}},make=function() return {{0,CLOTH,.26,.76,0},{2.1,STEP,.38,.72,0}} end},
		{'lamp_arcs',at={{V(104,-115,-64)}},cut={'lamp',6},make=function() return {{0,ARC,.2,.8,0},{1.1,CLICK,.3,.5,0}} end},
	},
}
------------------------------------------------------------------ state
local S=nil -- everything that exists while you are on Floor 4 (nil anywhere else)
local usedEvents={}
local lastFloor=nil
local silenceUntil=-math.huge
local group=SoundService:FindFirstChild('BW_Ambience') -- (has a compressor that ducks under Marty's own group)
local function rnd(r) return r[1]+math.random()*(r[2]-r[1]) end
local function sid(id) return 'rbxassetid://'..id end
local function roomAt(p)
	for _,r in ROOMS do if p.X>=r[2] and p.X<=r[3] and p.Z>=r[4] and p.Z<=r[5] then return r[1] end end
	return 'Halls'
end
local function frameOf(floor)
	local c=floor:FindFirstChild('Checkpoints');local p=c and c:FindFirstChild('Checkpoint2_ServerDoor')
	if p and p:IsA('BasePart') then return p.CFrame*AUTH_CHECK:Inverse() end
	return floor:GetPivot()*AUTH_PIVOT:Inverse()
end
-- true while nothing at all may sound (F4Ambience keeps its beds and bangs quiet too)
function Dread.Silenced() return os.clock()<silenceUntil end
-- how far Fear.Duck has the plant pushed down right now (1 = not at all): a silent looped Sound it treats like any bed
function Dread.DuckLevel() return S and S.probe.Parent and math.clamp(S.probe.Volume/.5,0,1) or 1 end
-- F4Ambience: a job is open, so its own random building noises wait; Build = how far the room has thinned (0..1)
function Dread.Working() return S~=nil and S.job~=nil end
function Dread.Build() return S and S.build or 0 end
-- F4Ambience: a dread event is sounding, so a bang waits a moment
function Dread.Sounding() return S~=nil and (#S.live>0 or #S.pending>0) end
-- F4Ambience just banged on something: leave room round it
function Dread.Hold(sec) if S then S.nextAt=math.max(S.nextAt,os.clock()+sec) end end

local function note(text) if STUDIO and S then S.base:SetAttribute('Fired',(S.base:GetAttribute('Fired') or '')..text..' ') end end
local function build(floor)
	if lastFloor~=floor then lastFloor=floor;table.clear(usedEvents);silenceUntil=-math.huge end
	local base=Instance.new('Part');base.Name='F4Dread';base.Anchored=true;base.CanCollide=false;base.CanQuery=false;base.CanTouch=false
	base.Transparency=1;base.CastShadow=false;base.Size=V(1,1,1);base.CFrame=frameOf(floor)
	S={floor=floor,base=base,em={},live={},pending={},job=nil,jobs=0,seen={},build=0,nextAt=math.huge,stopped=false,fired=0,rank=0,
		cut={},breakerAt=-math.huge,acc=0,jobFired=0,room='Halls',scareUntil=-math.huge,subV=0}
	for i,e in EMITTERS do
		local a=Instance.new('Attachment');a.Name='Bed_'..e[2]..'_'..i;a.Position=e[4];a.Parent=base
		local s=Instance.new('Sound');s.Name=e[1];s.SoundId=sid(e[5]);s.Looped=true;s.Volume=0;s.PlaybackSpeed=e[7]
		s.RollOffMode=Enum.RollOffMode.InverseTapered;s.RollOffMinDistance=7;s.RollOffMaxDistance=HEAR;s.SoundGroup=group
		local eq=Instance.new('EqualizerSoundEffect');eq.HighGain=e[8];eq.MidGain=e[8]*.3;eq.LowGain=0;eq.Parent=s
		s.Parent=a
		S.em[i]={s=s,e=e,v=0,ph=math.random()*6.28,rate=.13+math.random()*.16,on=false}
	end
	local sub=Instance.new('Sound');sub.Name='F4DreadLow';sub.SoundId=sid(TRANS);sub.Looped=true;sub.Volume=0;sub.PlaybackSpeed=.5;sub:SetAttribute('Fear',true)
	local eq=Instance.new('EqualizerSoundEffect');eq.LowGain=3;eq.MidGain=-2;eq.HighGain=-24;eq.Parent=sub
	sub.SoundGroup=group;sub.Parent=SoundService;S.sub=sub
	local probe=Instance.new('Sound');probe.Name='F4DuckProbe';probe.Looped=true;probe.Volume=.5;probe.Parent=SoundService;S.probe=probe
	base.Parent=workspace
	-- the events' sounds are fetched ahead, so the first one is not late
	task.spawn(function()
		local seen,list={},{}
		for _,l in EVENTS do for _,ev in l do for _,n in ev.make() do
			if not seen[n[2]] then seen[n[2]]=true;local s=Instance.new('Sound');s.SoundId=sid(n[2]);table.insert(list,s) end
		end end end
		pcall(function() ContentProvider:PreloadAsync(list) end)
		for _,s in list do s:Destroy() end
	end)
end
-- stop the running event (fade s; 0 = dead)
local function hush(fade)
	if not S then return end
	for _,t in S.pending do pcall(task.cancel,t) end;table.clear(S.pending);S.follow=nil
	for _,x in S.live do
		if fade<=0 then x.a:Destroy()
		else local a,s=x.a,x.s;Fear.FadeOut(s,fade);task.delay(fade+.4,function() a:Destroy() end) end
	end
	table.clear(S.live)
end
local function clear()
	if not S then return end
	hush(0);local s=S;S=nil
	s.base:Destroy();s.sub:Destroy();s.probe:Destroy()
end
Dread.Clear=clear

------------------------------------------------------------------ one event
local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude
local function blocked(from,to)
	rp.FilterDescendantsInstances={player.Character or S.base,S.base}
	return workspace:Raycast(from,to-from,rp)~=nil
end
-- behind you or out of sight, and never close
local function goodSpot(cam,w)
	local d=w-cam.Position;local m=d.Magnitude
	if m<MIN_DIST or m>MAX_DIST then return false end
	return d.Unit:Dot(cam.LookVector)<.25 or blocked(cam.Position,w)
end
-- (Dec 23 e1) measured: where the hit starts, and a level trim, for takes that open with silence or sit too low or high
local START={[TANK1]=.06,[TANK4]=.28,[SCRAPE]=.12,[STRESS]=.14,[CLUNK]=.9}
local TRIM={[TANK10]=2,[TANK1]=.3,[TANK4]=1.4,[SCRAPE]=2.2,[STRESS]=2,[CLUNK]=3}
local LONG={[CLUNK]=2.2,[BREATH]=5,[PIPEW]=4} -- s: long library takes are faded out after this
local function voice(w,id,vol,speed)
	local cam=workspace.CurrentCamera;if not S or not cam then return end
	local d=(w-cam.CFrame.Position).Magnitude;local wall=blocked(cam.CFrame.Position,w)
	local a=Instance.new('Attachment');a.Name='Event';a.Parent=S.base;a.WorldPosition=w
	local s=Instance.new('Sound');s.SoundId=sid(id);s.Volume=vol*EVENT_GAIN*(TRIM[id] or 1);s.TimePosition=START[id] or 0;s.PlaybackSpeed=Pitch.Get(speed)
	s.RollOffMode=Enum.RollOffMode.InverseTapered;s.RollOffMinDistance=9;s.RollOffMaxDistance=110;s.SoundGroup=group
	-- far away and round corners a sound is narrow and dull
	local eq=Instance.new('EqualizerSoundEffect');eq.HighGain=-math.min(26,3+d*.22+(wall and 7 or 0));eq.MidGain=wall and -3 or 0;eq.LowGain=1;eq.Parent=s
	s.Parent=a;s:Play()
	local rec={a=a,s=s};local st=S;table.insert(st.live,rec)
	local function gone() local i=table.find(st.live,rec);if i then table.remove(st.live,i) end;a:Destroy() end
	s.Ended:Once(gone)
	task.delay(LONG[id] or 9,function() if a.Parent then Fear.FadeOut(s,1.2);task.wait(1.5);gone() end end) -- (never left behind)
end
local function run(ev,spot)
	usedEvents[ev[1]]=true
	local base=S.base.CFrame
	local A=base*spot[1];local B=spot[2] and base*spot[2] or A
	local last=0;local st=S
	for _,n in ev.make() do
		last=math.max(last,n[1])
		local w=A:Lerp(B,n[5] or 0)
		table.insert(S.pending,task.delay(n[1],function()
			if S~=st then return end
			-- (a walk never comes closer than MIN_DIST)
			local cam=workspace.CurrentCamera;if cam and (w-cam.CFrame.Position).Magnitude<MIN_DIST then return end
			if ev.follow then st.follow=w end
			voice(w,n[2],n[3],n[4])
		end))
	end
	if ev.cut then S.cut[ev.cut[1]]=os.clock()+ev.cut[2] end
	S.fired+=1;S.jobFired+=1;S.nextAt=os.clock()+last+rnd(GAP)
	note(string.format('%s:%s@%d',S.job or '?',ev[1],math.floor((A-workspace.CurrentCamera.CFrame.Position).Magnitude)))
end
local function pickEvent()
	local cam=workspace.CurrentCamera;local list=EVENTS[S.job];if not cam or not list then return end
	local ok={}
	for _,ev in list do
		if not usedEvents[ev[1]] then
			for _,sp in ev.at do if goodSpot(cam.CFrame,S.base.CFrame*sp[1]) then table.insert(ok,{ev,sp});break end end
		end
	end
	if #ok==0 then S.nextAt=os.clock()+3;return end
	local c=ok[math.random(1,#ok)];run(c[1],c[2])
end
-- everything stops dead, then the plant takes a while to come back
local function deadStop()
	S.stopped=true;hush(0);local len=rnd(STOP_LEN)
	silenceUntil=os.clock()+len;S.nextAt=silenceUntil+6+math.random()*6
	for _,m in S.em do m.v=0;m.s.Volume=0 end;S.sub.Volume=0;S.subV=0
	pcall(Fear.Duck,len,.03)
	note('STOP')
end
------------------------------------------------------------------ which job is open on this screen
local function jobOpen(floor,root,now)
	-- (R64, A13) the job this player has a hand on (set by the server), window or not; the breakers keep their own rule below
	local id=player:GetAttribute('EHL4Working');if id and id~='Breakers' then return EVENTS[id] and id or nil end
	-- the breakers have no window: from the first lever you hold until the bank is done or you walk off
	if string.find(floor:GetAttribute('JobsDone') or '','Breakers',1,true) then return nil end
	local act=player:GetAttribute('EHActiveInteraction')
	if type(act)=='string' and string.sub(act,1,10)=='BW4Breaker' and player:GetAttribute('EHInteractionState')=='Holding' then S.breakerAt=now end
	if now-S.breakerAt<25 and (root.Position-S.base.CFrame*V(21,-126,-90)).Magnitude<13 then return 'Breakers' end
	return nil
end
local BUSY={Chase=1,Kill=1,Bang=1,Hunt=1}
local scaresM=nil
local function martyActing(floor)
	if BUSY[floor:GetAttribute('MartyState') or ''] or Fear.Intense() then return true end
	if workspace:FindFirstChild('MartyF4Behind') then return true end
	if scaresM==nil then local ok,m=pcall(require,script.Parent.MartyF4Scares);scaresM=ok and m or false end
	return scaresM and scaresM.Busy() or false
end
------------------------------------------------------------------ called every frame by F4Ambience; works ten times a second
-- c={floor,root,here,chase,dark}
function Dread.Step(dt,c)
	if not ENABLED then return end
	if not c.here then if S then clear() end;return end
	if S and (S.floor~=c.floor or not S.base.Parent) then clear() end
	if not S then build(c.floor) end
	S.acc+=dt;if S.acc<.1 then return end
	local h=math.min(S.acc,.25);S.acc=0
	local now=os.clock();local floor=c.floor
	local cam=workspace.CurrentCamera;if not cam then return end
	local dead=(player:GetAttribute('EHLifeState') or 'Alive')~='Alive'
	local off=c.chase or dead or BUSY[floor:GetAttribute('MartyState') or '']~=nil
	local cutscene=player:GetAttribute('EHCinematic') and true or false
	-- from the blackout on the rooms are dead; only the core's own machines come back, once its restart is running
	local coreOnly=c.dark or type(floor:GetAttribute('BlackoutAt'))=='number'
	local coreUp=type(floor:GetAttribute('RebootStartedAt'))=='number'
	local duck=Dread.DuckLevel();local silent=now<silenceUntil
	local acting=martyActing(floor)
	if acting then S.scareUntil=now+6 end

	-- the job
	local job=not off and not coreOnly and not cutscene and floor:GetAttribute('Stage')=='Jobs' and jobOpen(floor,c.root,now) or nil
	if job~=S.job then
		if job then
			if not S.seen[job] then S.seen[job]=true;S.jobs+=1 end
			S.nextAt=now+rnd(FIRST);S.jobFired=0
		elseif S.follow then
			-- you stopped, so it stops. One step too many.
			local w=S.follow;local st=S
			hush(.12)
			if not off and not coreOnly and not acting then task.delay(.85,function() if S==st and not S.job then voice(w,STEP,.6,.66);note('onemore') end end) end
		end
		S.job=job
	end
	if (off or coreOnly or acting or cutscene) and (#S.live>0 or #S.pending>0) then hush(off and .1 or .3) end
	S.build+=((job and 1 or 0)-S.build)*(1-math.exp(-h/(job and BUILD_TAU or 2.5)))
	for i=#S.pending,1,-1 do if coroutine.status(S.pending[i])=='dead' then table.remove(S.pending,i) end end

	-- an event? never on top of him, a duck, or another event
	if job and EVENTS_ON and now>=S.nextAt and #S.pending==0 then
		local t=Ledger.LastHook()
		if duck<.8 or now<S.scareUntil or (t and now-t<6) or #S.live>0 then S.nextAt=now+1.5
		elseif Ledger.Critical(player) then S.nextAt=now+1
		elseif not S.stopped and S.fired>=1 and S.jobs>=2 and (S.jobs>=4 or math.random()<.35) then deadStop();return
		elseif S.jobFired>0 and math.random()<EMPTY then S.nextAt=now+rnd(GAP)
		else pickEvent() end
	end

	-- the beds: the nearest few play, the rest are stopped
	S.rank-=h
	if S.rank<=0 then
		S.rank=.5
		local lp=S.base.CFrame:PointToObjectSpace(cam.CFrame.Position);S.room=roomAt(lp)
		local order={}
		for _,m in S.em do
			local d=(m.e[4]-lp).Magnitude;m.same=m.e[2]==S.room
			table.insert(order,{m,d-(m.same and 25 or 0)-(m.on and 3 or 0),d})
		end
		table.sort(order,function(a,b) return a[2]<b[2] end)
		local max=(MobilePerf.ParticleScale()<1) and MAX_NEAR_LOW or MAX_NEAR
		for i,o in order do o[1].on=i<=max and o[3]<HEAR end
	end
	local all=(off or silent) and 0 or duck*(now<S.scareUntil-4 and .25 or 1)*(cutscene and .4 or 1)
	local playing=0
	for _,m in S.em do
		local kind=m.e[3];local want=0
		if m.on and all>0 then
			want=m.e[6]*BED_GAIN*all*(m.same and 1 or THROUGH_WALL)
			if kind=='core' then want*=coreUp and 1 or .35 elseif FLOOR_LEVEL[kind] then want*=1-(1-FLOOR_LEVEL[kind])*S.build end
			if coreOnly then want*=(coreUp and m.same and S.room=='Core Room') and .8 or 0 end
			if S.cut[kind] and now<S.cut[kind] then want=0 end
			want*=1+.18*math.sin(now*m.rate+m.ph)
		end
		m.v+=(want-m.v)*(1-math.exp(-h/((off or silent) and .05 or want<m.v and .7 or 1.6)))
		if m.v>.002 then
			if not m.s.IsPlaying then m.s.TimePosition=math.random()*math.max(0,m.s.TimeLength-2);m.s:Play() end
			m.s.Volume=m.v;m.s.PlaybackSpeed=m.e[7]*(1+.015*math.sin(now*m.rate*.6+m.ph*2));playing+=1
		elseif m.s.IsPlaying then m.s:Stop() end
	end
	-- the low layer
	local w=(job and not acting) and SUB_VOL*S.build*all or 0
	S.subV+=(w-S.subV)*(1-math.exp(-h/((off or silent) and .05 or 1.5)))
	if S.subV>.002 then if not S.sub.IsPlaying then S.sub:Play() end;S.sub.Volume=S.subV elseif S.sub.IsPlaying then S.sub:Stop() end
	if STUDIO then
		local b=S.base;b:SetAttribute('Room',S.room);b:SetAttribute('Beds',playing);b:SetAttribute('Job',job);b:SetAttribute('Build',math.floor(S.build*100)/100)
		b:SetAttribute('Voices',#S.live);b:SetAttribute('Duck',math.floor(duck*100)/100);b:SetAttribute('Acting',acting)
	end
end
-- (tests: checks the lists against the authored floor)
Dread._Data={Emitters=EMITTERS,Events=EVENTS,Rooms=ROOMS}
return Dread
