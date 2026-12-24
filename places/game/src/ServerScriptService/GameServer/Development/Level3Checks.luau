--!nonstrict
-- Development checks for Level 3 (Dec 5 rebuild: the chemical plant; R45 Dec 9: six jobs, Marty on the landing,
-- black water, grey face, payoff). Studio only; run with Workspace.RunDevChecks = true.
-- A copy of the Level 3 template and a stand-in floor context, never the live run. The R44 checks are in
-- ServerStorage.BW_ScriptBackups.Level3Checks_Dec5f3.
local Checks={}
function Checks.Run()
 local root=script.Parent.Parent
 local Floor=require(root.Floors.Level3Floor)
 local Config=require(game.ReplicatedStorage.Game.Shared.Config.Level3)
 local Refs=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
 local Contract=require(game.ReplicatedStorage.Game.Shared.Contracts.FloorContract)
 local results={};local function test(name,fn)local ok,err=xpcall(fn,debug.traceback);table.insert(results,{name=name,passed=ok,error=not ok and tostring(err)or nil})end
 local function template()return game.ServerStorage.GameAssets.FloorTemplates.Level3 end
 local function fixture(fn,withoutPump)
  local m=template():Clone()
  if withoutPump then Refs.Get(m,'DosePump'):Destroy() end
  -- (R60 C3) until the wash tables stand in the template, the levers are stand-ins at the wheel
  for i=1,6 do if i~=4 then for _,n in {'WashAir','WashLever'} do if not Refs.Find(m,n..i) then
   local p=Instance.new('Part');p.Name=n..i;p.Size=Vector3.one;p.Anchored=true;p.CanCollide=false;p.CFrame=Refs.Get(m,'BedStand'..i).CFrame;p:SetAttribute('Ref',n..i);p.Parent=m
  end end end end
  m.Parent=workspace
  local f=Floor.new(m,3);local defs={};local count=0;local enabled={};local work={}
  f:Prepare({RunId='HorrorFixture',IsSuspended=function()return false end,RegisterInteraction=function(d)defs[d.interactionId]=d end,
   RegisterItem=function()end,RegisterSocket=function()end,SetInteractionEnabled=function(id,on)enabled[id]=on end,SetStatus=function()end,
   GetPlayers=function()return {}end,DrainStamina=function()return true end,SetSpeedModifier=function()return true end,Damage=function()return true end,
   GetInteractionProgress=function(id)local d=defs[id];return work[id] or 0,d and d.work or 1 end,
   SetInteractionProgress=function(id,v)work[id]=v;return true end,
   CompleteObjective=function()count+=1;return true,'Test'end})
  f:Activate()
  local ok,err=xpcall(function()fn(f,defs,m,function()return count end,enabled,work)end,debug.traceback);f:Destroy();m:Destroy();assert(ok,err)
 end
 local P={UserId=1}
 local function use(defs,id)local d=assert(defs[id],'no interaction '..id);return d.complete(P) end
 test('Level 3 template has its anchors, every job target and its camera markers',function()
  local m=template();Contract.ValidateTemplate(m)
  local names={'DosingValve','Analyser','BedBoard','F4Wheel','FanStarter','ExtractFan','BypassKey','BypassStand','BypassWheel','HeaderPump','StairLamp',
   'CamArrivalA','CamArrivalB','CamF4A','CamF4B','CamFanA','CamFanB','HeaderScreen',
  'Breaker1','Breaker2','Breaker3','Breaker4',
  -- (Dec 11 tasks) StepHold gauges (authored SurfaceGuis) and the wheels the steps turn
  'GaugeDosing','GaugeFan','GaugeF4','GaugeHeader','GaugeWheel','GaugeBreaker1','GaugeBreaker2','GaugeBreaker3','GaugeBreaker4',
  'DosingWheelProp','F4WheelProp','BypassWheelProp',
  -- (R45)
  'DosingLure1','DosingLure2','DosingLampSwitch','L3TalkBarrier','ChamberZone','CamPayA','CamPayB','BoothBulb','BoothPuddle','MartyArrival'} -- (Dec 21 R53) MartyArrival is back
  for i=1,6 do table.insert(names,'BedWater'..i) end
  for i=1,2 do table.insert(names,'SampleTap'..i) end -- (R60 B1) the third tap is gone
  for i=1,6 do table.insert(names,'BedStand'..i) end
  for _,n in names do assert(Refs.Find(m,n),'Missing Ref: '..n) end
  local mk=m:FindFirstChild('MartyMarkers');assert(mk and mk:FindFirstChild('Marty'),'no landing Marty')
  assert(mk:FindFirstChild(Config.Stands.C),'no booth mark for the grey face')
  local n=0;for _,f in game:GetService('CollectionService'):GetTagged('BlackWaterReach')do if f:IsDescendantOf(m) then n+=1 end end
  assert(n==5,'expected 5 black water reaches, found '..n)
  local b=Refs.Find(m,'FloorBounds');local lo=b.Position.Y-b.Size.Y/2
  assert(Refs.Find(m,'BypassWheel').Position.Y>lo,'the bypass chamber is below FloorBounds')
 end)
 -- (R59, Chinmay) objectives read like Floors 5 and 4: no words in capitals (prompt labels are not objectives)
 test('Objectives and warnings are in sentence case',function()
  local label={ValveTurn=true,ValveWait=true,FanPrime=true,FanStart=true,FanWait=true,Heave=true,HeaveWait=true,Pump=true,PumpHigh=true,WheelTurn=true}
  for key,t in Config.Text do if not label[key] then assert(not t:find('%u%u'),'Text.'..key..' has a word in capitals') end end
  for key,t in require(root.Floors.Level3Windows).Text do assert(not t:find('%u%u'),'Windows '..key..' has a word in capitals') end
 end)
 test('Each filter wheel and the way out of the hatch have something to outline',function()
  local m=template()
  for i=1,6 do local s=Refs.Find(m,i==4 and 'F4Wheel' or 'BedStand'..i);local ov=s and s:FindFirstChild('OutlineTarget')
   assert(ov and ov.Value and ov.Value:IsDescendantOf(m),'filter '..i..' has no outline target') end
  assert(Refs.Find(m,'HatchLadder'),'no HatchLadder')
 end)
 test('Every tape and PA line is short and plain',function()
  for group,list in {Tape=Config.Tape,Marty=Config.Marty} do
   for key,e in list do
    local t=type(e)=='table' and e.text or e
    assert(type(t)=='string' and #t>0 and #t<=120,group..'.'..key..' length')
    assert(not t:lower():find('http') and not t:find('www'),group..'.'..key..' has a link')
   end
  end
 end)
 test('Six jobs run in order, the grey face plays and the lift completes the floor exactly once',function()fixture(function(f,defs,m,count,enabled,work)
  assert(f._stage=='Arrival')
  -- (Dec 21 R53) the passage stays shut until a talk with Marty reaches Arrival.OpenAtLine
  f._activeAt-=60;f:_Step(.2);assert(f._stage=='Arrival','arrival opened without the talk')
  assert(Refs.Find(m,'L3TalkBarrier').CanCollide,'barrier open before the talk')
  local open=require(game.ReplicatedStorage.Game.Shared.Utilities.MartyTalk).Sets.L3A1[Config.Arrival.OpenAtLine]
  assert(open and open.who=='him' and open.text:find('light'),'the passage does not open on the light warning')
  f:_OpenPassage();assert(f._stage=='Dosing' and not Refs.Find(m,'L3TalkBarrier').CanCollide)
  assert(f._marty:_OnLanding(),'the roof Marty is free while the landing Marty is still there')
  assert(m:GetAttribute('MetMartyAt')~=nil,'MetMartyAt not stamped')
  -- (Dec 14 f3windows) the dose window comes before the valve (Floors.Level3Windows); a wrong or foreign Done never counts
  local win=f._windows;assert(win,'no window jobs')
  assert(enabled.BW3Dose==true and enabled.BW3DosingValve==false and not enabled.BW3F4Wheel,'the dosing pump does not come before the valve')
  assert(m:GetAttribute('TaskTarget')=='DosePump','objective does not point at the dosing pump')
  local okN,whyN=use(defs,'BW3DosingValve');assert(not okN and whyN=='NeedDose','valve turned before the dose was set')
  local okO,whyO=use(defs,'BW3Dose');assert(not okO and whyO=='NeedWindow','the dose window opened for a non-player')
  assert(not win:Check('Dose',win._dose+5) and not win:Check('Dose',tostring(win._dose)) and win:Check('Dose',win._dose),'dose check')
  win:_OnTask(P,'Done','Dose',1,win._dose);assert(not win:Passed('Dose'),'a Done with no open window was accepted')
  local r=f:_ReachIn('Dosing');assert(r,'no dosing reach')
  local now=f:_Now();local clock=f._Now;f._Now=function()return now end
  local pump=Refs.Get(m,'DosePump').Position
  local employee=Instance.new('Folder');employee.Parent=m
  local crew,waterCrew=f._Crew,f._water._Crew
  f._Crew=function()return {{Character={FindFirstChild=function()return {Position=pump} end}}} end
  f._water._Crew=function()return {{player=employee,pos=pump,feet=pump-Vector3.new(0,3,0),lit=true}} end
  for _=1,300 do
   now+=.1;f._water:Step(.1);f:_DosingStep()
   assert(r.folder:GetAttribute('Asleep') and not employee:GetAttribute('EHLightSnuffAt') and not employee:GetAttribute('EHLightBlocked'))
  end
  f._Crew=crew;f._water._Crew=waterCrew
  win:_Finish('Dose',P);assert(win:Passed('Dose') and enabled.BW3DosingValve==true and not enabled.BW3Dose,'the valve did not open after the dose')
  -- (R45) the film over the valve blocks it; the far work lamp draws it off
  now=m:GetAttribute('WinDoseAt')+Config.Light.DosingWakeDelay-.01
  f:_DosingStep();assert(r.folder:GetAttribute('Asleep'))
  now+=.02;f:_DosingStep();assert(not r.folder:GetAttribute('Asleep') and m:GetAttribute('DosingWokeAt')==now)
  f._Now=clock
  f._water:SetHead(r.id,Config.Light.DosingCover);assert(f:_DosingCovered(),'film at cover length does not cover the valve')
  local okV,whyV=use(defs,'BW3DosingValve');assert(not okV and whyV=='BlackWater','valve turned under the film')
  f:_DosingStep()
  assert(m:GetAttribute('TaskText')==Config.Text.DosingWatch and m:GetAttribute('TaskTarget')=='' and not enabled.BW3DosingLamp)
  assert(not use(defs,'BW3DosingLamp'),'premature lamp')
  m:SetAttribute('LureOut_DosingLure1',f:_Now());f:_DosingStep()
  assert(enabled.BW3DosingLamp and m:GetAttribute('TaskTarget')=='DosingLampSwitch','objective does not point at the lamp switch')
  assert(use(defs,'BW3DosingLamp'));assert(Refs.Find(m,'DosingLure2'):GetAttribute('Lit')==true,'work lamp did not light')
  assert(not enabled.BW3DosingValve and not use(defs,'BW3DosingValve'),'lit lamp bypassed the film')
  f._water:SetHead(r.id,0);f:_DosingStep();assert(enabled.BW3DosingValve)
  local far=Refs.Get(m,'DosingLure2')
  far:SetAttribute('Lit',false);f:_LureOut(far)
  assert(enabled.BW3DosingValve and m:GetAttribute('TaskTarget')=='DosingLampSwitch','dry valve locked when lamp expired')
  -- (Dec 11 tasks) StepHold: three turns; a turn while the needle is in the red kicks back and costs one
  local dv=f._stepJobs.BW3DosingValve
  assert(use(defs,'BW3DosingValve') and dv.step==1,'first valve turn')
  local okK,whyK=use(defs,'BW3DosingValve');assert(not okK and whyK=='TooSoon' and dv.step==1,'a press in the red was accepted or cost a turn') -- (Dec 12) FreeBegin
  okK,whyK=dv:Land(P);assert(not okK and whyK=='TooSoon','a turn that landed in the red was accepted')
  assert(dv.step==0,'the kickback did not cost a turn')
  for _=1,Config.Step.Dosing.Turns do dv.pushAt=nil;assert(use(defs,'BW3DosingValve')) end
  assert(f._stage=='Vent','dosing did not lead to the fan')
  -- primer strokes, then START only while the sweep is in the green (a misfire costs a stroke)
  local fp=f._stepJobs.BW3FanPrime;local FS=Config.Step.Fan
  for _=1,FS.Strokes do assert(use(defs,'BW3FanPrime')) end
  fp.primedAt=f:_Now()-.3*FS.Sweep -- (the mark well before the green band)
  local okM,whyM=use(defs,'BW3FanPrime');assert(not okM and whyM=='Misfire' and fp.step==FS.Strokes-1,'a START outside the window was accepted')
  assert(use(defs,'BW3FanPrime'));fp.primedAt=f:_Now()-(FS.Window[1]+FS.Window[2])/2*FS.Sweep
  assert(use(defs,'BW3FanPrime'))
  assert(f._stage=='Samples' and m:GetAttribute('ExtractFanAt'),'vent did not lead to the samples')
  f._cutUntil=0
  assert(not use(defs,'BW3Analyse'),'analyser ran without samples')
  for _,i in Config.Samples.Taps do assert(use(defs,'BW3Tap'..i)) end
  assert(not use(defs,'BW3Tap1'),'a tap was taken twice')
  local okA,whyA=use(defs,'BW3Analyse');assert(not okA and whyA=='NeedWindow' and not f._analyse,'the analyser ran without the scope window')
  local sr=win._scope;assert(type(m:GetAttribute('ScopeRef'))=='string' and type(m:GetAttribute('DoseLog'))=='string','window answers not published')
  assert(not win:Check('Scope',{sr[1],sr[2]%9+1}) and not win:Check('Scope',sr[1]) and win:Check('Scope',{sr[1],sr[2]}),'scope check')
  win:_Finish('Scope',P);assert(f._analyse,'a matched scope did not start the analyser');assert(m:GetAttribute('SamplesInUnit')==true,'the bottles are not in the unit')
  -- (R60 C1) nobody is near it (the fixture has no crew): it runs, answers, and only then the filters start
  for _=1,26 do f:_Step(.2) end;assert(m:GetAttribute('AnalysedAt') and f._stage=='Samples' and f._analyse,'no answer after five seconds')
  assert(m:GetAttribute('TaskText')==Config.Text.Analysed and not enabled.BW3Analyse,'the answer is not on the bar, or the prompt came back')
  for _=1,21 do f:_Step(.2) end;assert(f._stage=='Beds' and not f._analyse)
  -- (R60 C3) the filter wash through the floor's own jobs; its rules have their own checks below
  local wash=f._wash;local set=wash:List();assert(#set==2 and set[1]<=3 and set[2]>=5,'no crew: two filters, one on each side')
  local function doJob(kind,i)f._wash._set[i].at=0;local id=({Wheel='BW3Bed',Air='BW3WashAir',Wash='BW3WashLever'})[kind]..i;assert(enabled[id],'no prompt for '..id);return (use(defs,id)) end
  assert(not enabled['BW3WashAir'..set[1]] and not (use(defs,'BW3WashAir'..set[1])),'AIR before the wheel is shut')
  assert(string.find(m:GetAttribute('TaskTargets'),'BedBoard',1,true),'the panel is not outlined at the start')
  for n,i in set do
   assert(doJob('Wheel',i) and m:GetAttribute('Wash'..i)=='Washing' and m:GetAttribute('Bed'..i..'ShutAt'));assert(doJob('Air',i) and doJob('Wash',i))
   f._wash._set[i].clearAt=0;wash:Step();assert(doJob('Wash',i))
   if n==1 then assert(doJob('Wheel',i) and m:GetAttribute('Wash'..i)=='Service' and m:GetAttribute('Bed'..i..'ShutAt')==nil) else assert(m:GetAttribute('Wash'..i)=='Black') end
  end
  assert(f._stage=='Filter4')
  -- (R60 A11) HIDE: the two hunt stages, or while a hunt runs
  local function hideAt(stage,state)local s,o=f._stage,m:GetAttribute('MF3State');f._stage=stage;m:SetAttribute('MF3State',state);local a=f:HideAllowed();f._stage=s;m:SetAttribute('MF3State',o);return a end
  for _,s in {'Filter4','Power'} do assert(hideAt(s,'Hidden'),'no HIDE in '..s) end
  for _,s in {'Beds','Bypass','Lift'} do for _,o in {'Hidden','Overhead','Climb'} do assert(not hideAt(s,o),'HIDE allowed in '..s..' while he is '..o) end end
  for _,o in {'Telegraph','Drop','Hunt','Search'} do assert(hideAt('Bypass',o),'a running hunt lost its HIDE: '..o) end
  -- (R45b) the overflow over the wheel blocks it; the sump lamp draws it off
  local r4=f:_ReachIn('Filter4');assert(r4,'no Filter 4 reach')
  assert(f:_F4Covered(),'the overflow did not cover the wheel at once')
  assert(game:GetService('CollectionService'):HasTag(Refs.Find(m,'SumpLure'),'BWLure'),'sump lamp is not a lure')
  f._water:SetHead(r4.id,r4.max);assert(f:_F4Covered(),'full overflow does not cover the Filter 4 wheel')
  local okF,whyF=use(defs,'BW3F4Wheel');assert(not okF and whyF=='BlackWater','Filter 4 wheel turned under the film')
  f:_Publish();assert(m:GetAttribute('TaskTarget')=='SumpLampSwitch','objective does not point at the sump lamp')
  assert(use(defs,'BW3SumpLamp'));assert(Refs.Find(m,'SumpLure'):GetAttribute('Lit')==true,'sump lamp did not light')
  f._water:SetHead(r4.id,0);assert(not f:_F4Covered())
  -- (Dec 11 tasks) heaves between surges: one in a surge clangs back
  f._f4T0=f:_Now()-Config.Step.Filter4.Surge[1]-.3
  local okS,whyS=use(defs,'BW3F4Wheel');assert(not okS and whyS=='Surge','a heave in a surge was accepted')
  f._f4T0=f:_Now()
  for _=1,Config.Step.Filter4.Heaves do assert(use(defs,'BW3F4Wheel')) end
  assert(f._stage=='Power' and m:GetAttribute('HallPower')==0,'filter 4 did not trip the hall')
  -- (R45b) nothing is worked while the Filter 4 cut plays
  f._cutUntil=os.clock()+5;assert(not defs.BW3Breaker1.canUse(P),'a breaker could start during a camera cut');f._cutUntil=0;assert(defs.BW3Breaker1.canUse(P),'breaker blocked after the cut')
  -- (R45) the hall black water wakes in the blackout
  for _,rr in f._water._reaches do if rr.folder:GetAttribute('Zone')=='Hall' then assert(not rr.folder:GetAttribute('Asleep'),'hall film still asleep in the blackout') end end
  -- (R60 A1) any order completes; two on one breaker: the second to land gets nothing and costs nothing
  local bo={4,2,3,1}
  assert(math.abs(defs.BW3Breaker1.holdDuration-.8)<1e-6 and defs.BW3BypassWheel.holdDuration==Config.Holds.Step,'breaker hold length')
  assert(use(defs,'BW3Breaker4') and f._breakerCount==1)
  local okT,whyT=use(defs,'BW3Breaker4');assert(not okT and whyT=='Unavailable' and f._breakerCount==1,'a breaker counted twice')
  assert(m:GetAttribute('TaskTargets')=='Breaker1,Breaker2,Breaker3','the open breakers are not all outlined')
  table.remove(bo,1)
  f._Crew=function()return {{},{},{}} end -- (Dec 12) the hatch film only comes up for crews of 3+
  for _,i in bo do assert(use(defs,'BW3Breaker'..i)) end
  assert(f._stage=='Bypass' and m:GetAttribute('HallPower')==1,'hall power did not come back')
  -- (R45c) the hatch film wakes for the bypass job; the hatch lamp draws it off
  local rh=f:_ReachIn('Hatch');assert(rh and not rh.folder:GetAttribute('Asleep') and rh.rest>0,'hatch film did not wake')
  f._water:SetHead(rh.id,rh.max);assert(f:_HatchCovered(),'full hatch film does not cover the hatch')
  f:_Publish();assert(string.find(m:GetAttribute('TaskTargets') or '','HatchLampSwitch',1,true),'objective does not offer the hatch lamp')
  assert(use(defs,'BW3HatchLamp'));assert(Refs.Find(m,'HatchLure'):GetAttribute('Lit')==true,'hatch lamp did not light')
  f._Crew=nil
  assert(defs.BW3TankValve1==nil and defs.BW3PitPump1==nil,'cut jobs are still registered')
  local ok2,why2=use(defs,'BW3BypassWheel');assert(not ok2 and why2=='NeedKey','wheel turned without the key')
  Refs.Get(m,'BypassStand'):SetAttribute('EHInstalledItem',Config.KeyItemId)
  assert(not use(defs,'BW3BypassWheel'),'wheel turned with no header pressure')
  f._latched=true
  for _=1,Config.Step.Wheel.Turns do assert(use(defs,'BW3BypassWheel')) end
  assert(f._stage=='Bypass' and type(m:GetAttribute('GreyFaceAt'))=='number','no grey face after the wheel')
  for _,sh in f._stepJobs do sh:Refresh() end -- (every gauge and label still draws)
  assert(not use(defs,'BW3BypassWheel'),'wheel turned twice')
  assert(rh.rest==0,'hatch film does not drain once the bypass is open')
  task.wait(Config.Grey.Delay+Config.Grey.End+.4)
  assert(f._stage=='Lift' and f._state=='Active' and count()==0,'the lift was free before the payoff cut was over')
  assert(rh.folder:GetAttribute('Head')==0,'hatch film still over the hatch at the lift')
  f:_Step(.2);assert(count()==0 and type(m:GetAttribute('Beat_ClearWaterTurns'))=='number','payoff did not play with nobody in the chamber')
  f._paid-=20;f:_Step(.2);assert(count()==1 and f._state=='Completed','the floor did not complete after the payoff')
  f._finishNext=0;f:_Step(.2);f:_Step(1);assert(count()==1,'objective completed twice')
  assert(m:GetAttribute('FumesActive')==false,'the fumes never cleared after the fan')
 end)end)
 -- (Dec 11 tasks) the header is pumped in strokes; the wheel turns only while it is green; too much trips the relief
 test('Header strokes free the wheel; overshooting trips the relief valve',function()fixture(function(f,defs,m,count,enabled,work)
  f:Debug('Stage=Bypass');assert(f._stage=='Bypass')
  Refs.Get(m,'BypassStand'):SetAttribute('EHInstalledItem',Config.KeyItemId)
  local okP,whyP=use(defs,'BW3BypassWheel');assert(not okP and whyP=='NeedPressure','wheel turned before the header was pumped')
  local H=Config.Step.Header
  for _=1,math.ceil(Config.Header.WheelNeeds/H.Stroke) do assert(use(defs,'BW3Header')) end
  assert(f:_Pressure()>=Config.Header.WheelNeeds,'strokes did not fill the header')
  assert(use(defs,'BW3BypassWheel') and f._turns==1,'wheel refused with the header in the green')
  f:_SetPressure(100-H.Stroke/2)
  local okR,whyR=use(defs,'BW3Header');assert(not okR and whyR=='Relief','an overshooting stroke was accepted')
  assert(math.abs(f:_Pressure()-H.Relief)<1,'the relief valve did not drop the header')
  local okW=use(defs,'BW3BypassWheel');assert(not okW and f._turns==1,'wheel turned below the green')
  f._latched=true
  for _=2,Config.Step.Wheel.Turns do assert(use(defs,'BW3BypassWheel')) end
  assert(type(m:GetAttribute('GreyFaceAt'))=='number','no grey face after three turns')
 end)end)
 test('Dosing switch timeout republishes without lamp event',function()fixture(function(f,_,m,_,enabled)
  f:_OpenPassage();f._windows:_Finish('Dose',P)
  m:SetAttribute('WinDoseAt',f:_Now()-Config.Light.DosingWakeDelay-1);f:_DosingStep()
  f._water:SetHead(f:_ReachIn('Dosing').id,Config.Light.DosingCover);f:_DosingStep()
  assert(not enabled.BW3DosingLamp)
  m:SetAttribute('DosingWokeAt',f:_Now()-Config.Light.DosingShowSeconds);f:_DosingStep()
  assert(enabled.BW3DosingLamp and m:GetAttribute('TaskTarget')=='DosingLampSwitch')
 end)end)
 test('Without DosePump the doorway still wakes the film',function()fixture(function(f,_,m)
  f:_OpenPassage();assert(not f._windows._hasDose)
  local lamp=Refs.Get(m,'DosingLure1')
  f._Crew=function()return {{Character={FindFirstChild=function()return lamp end}}} end
  f:_DosingStep();assert(m:GetAttribute('DosingWokeAt') and not f:_ReachIn('Dosing').folder:GetAttribute('Asleep'))
 end,true)end)
 test('Jumping from Dosing to Samples releases the old window through Publish',function()fixture(function(f)
  f:_OpenPassage()
  local win=assert(f._windows)
  win._locks.Dose={player=P,serial=99,at=os.clock()}
  f:Debug('Stage=Samples')
  assert(f._stage=='Samples' and not win._locks.Dose and not win:Passed('Dose'),'stage jump retained or completed Dose')
 end)end)
 test('Roof Marty waits until landing Marty leaves',function()fixture(function(f)
  f:_OpenPassage()
  local mm=assert(f._marty);local npc=assert(f._npc);assert(npc.Parent)
  mm:Force('Hidden');mm.data.until_=0;f._cutUntil=0
  local calls=0
  mm._Crew=function()return {{pos=Vector3.zero,vel=Vector3.zero}} end
  mm._SpawnOverhead=function()calls+=1;return true end
  mm:Step(.2);assert(calls==0,'roof Marty overlapped landing Marty')
  f._metAt=os.clock()-Config.Arrival.LeaveAfter-1
  f:_NpcStep()
  assert(not npc.Parent and f.Model:GetAttribute('MartyLeftAt')~=nil,'landing Marty stayed behind')
  mm:Step(.2);assert(calls==1,'roof Marty stayed blocked after landing Marty left')
 end)end)
 test('An idle player on the landing cannot keep Marty there',function()fixture(function(f)
  f:_OpenPassage();local npc=assert(f._npc)
  local at=npc:GetPivot().Position+Vector3.new(0,3,10)
  f._Crew=function()return {{Character={FindFirstChild=function(_,n)return n=='HumanoidRootPart' and {Position=at} or nil end}}} end
  f._Seen=function()return false end
  f._metAt=os.clock()-Config.Arrival.LeaveAfter-1;f:_NpcStep();assert(npc.Parent,'he left with someone beside him')
  f._metAt=os.clock()-Config.Arrival.LeaveNearAfter-1
  f._Seen=function()return true end;f:_NpcStep();assert(npc.Parent,'he left in plain sight')
  f._Seen=function()return false end;f:_NpcStep();assert(not npc.Parent,'an idle player kept him')
 end)end)
 test('Bypass booth retires the roof actor before the reveal',function()fixture(function(f,_,m)
  local roof=assert(f._marty)
  if f._npc then f._npc.Parent=nil end
  assert(not roof:_OnLanding())
  roof:Noise(Vector3.zero,1)
  f._boothFigure=true;f:_OpenBypass()
  assert(roof.stopped and not roof.noise and not roof.huntArmed)
  assert(type(m:GetAttribute('GreyFaceAt'))=='number' and m:GetAttribute('BoothMartyAt')==m:GetAttribute('GreyFaceAt'))
 end)end)
 test('Bypass booth stays empty while the figure is switched off',function()fixture(function(f,_,m)
  if f._npc then f._npc.Parent=nil end
  f._boothFigure=false;f:_OpenBypass()
  assert(f._marty.stopped and type(m:GetAttribute('GreyFaceAt'))=='number' and m:GetAttribute('BoothMartyAt')==nil)
 end)end)
 test('Bypass booth stays empty with a teammate on the landing',function()fixture(function(f,_,m)
  assert(f._marty:_OnLanding())
  f:_OpenBypass()
  assert(f._marty:_OnLanding() and not m:GetAttribute('BoothMartyAt'))
 end)end)
 test('Bypass booth stays empty during a chase',function()fixture(function(f,_,m)
  local roof=assert(f._marty)
  if f._npc then f._npc.Parent=nil end
  roof:_Enter('Hunt',{repath=0})
  f:_OpenBypass()
  assert(not roof.stopped and roof.state=='Hunt')
  assert(type(m:GetAttribute('GreyFaceAt'))=='number' and m:GetAttribute('BoothMartyAt')==nil)
 end)end)
 test('Marty stays hidden through arrival and holds still during a camera cut',function()fixture(function(f)
  local mm=f._marty;assert(mm,'no Marty')
  for _=1,20 do f:_Step(.2) end;assert(mm.state=='Hidden','Marty showed during arrival: '..tostring(mm.state))
  f:_OpenPassage();mm:Force('Hunt')
  assert(mm.state=='Telegraph' and mm.pos~=nil,'hunt did not produce a telegraph position')
  local stamp=mm.model:GetAttribute('MF3TeleAt')-10;mm.model:SetAttribute('MF3TeleAt',stamp)
  mm.stateAt=os.clock()-5
  f._cutUntil=os.clock()+5
  local pos=mm.pos;mm:Step(.2)
  assert(mm.state=='Telegraph' and mm.pos==pos,'Marty acted during a cut')
  f._cutUntil=0;mm:Step(.2)
  assert(mm.state=='Telegraph' and mm.model:GetAttribute('MF3TeleAt')~=stamp,'warning did not restart')
  mm.stateAt=os.clock()-3.8;mm:Step(.2)
  assert(mm.state=='Telegraph','Marty dropped before four seconds')
  mm.stateAt=os.clock()-4.1;mm:Step(.2)
  assert(mm.state=='Drop','Marty did not drop after the restarted warning')
 end)end)
 -- (R60 A6) no payoff at all, a pause in the middle, a refused completion
 test('The lift waits for the ending and a pause never loses it',function()fixture(function(f,_,_,count)
  local ctx=f._context;f:Debug('Stage=Bypass')
  f:_SetStage('Lift');assert(f._state=='Active' and count()==0)
  f:_Step(17);assert(count()==0,'completed before the payoff had its time')
  ctx.IsSuspended=function()return true end;for _=1,5 do f:_Step(20) end
  assert(count()==0 and not f._paid,'suspended time counted')
  ctx.IsSuspended=function()return false end
  f._greyDoneAt=os.clock();f:_Step(.2);assert(f._paid and count()==0,'no cut after the pause')
  f:_Step(5);assert(count()==0,'completed in the middle of the cut')
  local real,tries=ctx.CompleteObjective,0
  f._finishWarned=true;ctx.CompleteObjective=function()tries+=1;return false,'Refused' end
  f._paid-=20;f:_Step(.2);f:_Step(.2);assert(tries==1 and f._state=='Active','a refusal was not spaced out')
  ctx.CompleteObjective=real;f._finishNext=0;f:_Step(.2);assert(count()==1 and f._state=='Completed')
 end)
 fixture(function(f,_,_,count)
  f:Debug('Stage=Bypass');f:_SetStage('Lift');f:_Step(17.5);assert(count()==0);f:_Step(.6);assert(count()==1,'no payoff: the lift never opened')
 end)end)
 -- (R60 A2) crews of stand-ins; the clock is the floor's own
 test('The header latches only when one working player is left',function()
  local function crewCase(n,fn)fixture(function(f,defs)
   f:Debug('Stage=Bypass');local now=f:_Now();f._Now=function()return now end
   local crew={}
   for i=1,n do local at={};local root={Position=Vector3.new(i*300,0,0)};crew[i]={root=root,at=at,UserId=-i,Character={FindFirstChild=function()return root end},GetAttribute=function(_,k)return at[k] end} end
   f._Crew=function()return crew end;f._water=nil;f._marty=nil
   f:_Step(.2);f:_SetPressure(80)
   fn(f,crew,function(s,each)for _=1,s do now+=1;if each then each() end;f:_Step(.2) end end,function()f:_SetPressure(80) end)
  end)end
  crewCase(1,function(f)f:_Step(.2);assert(f._latched,'a solo header did not latch') end)
  crewCase(2,function(f,crew,wait,pump)
   wait(70,function()for _,c in crew do c.root.Position+=Vector3.new(3,0,0) end end);assert(not f._latched,'latched with two walking')
   pump();local p=f:_Pressure();wait(2,function()crew[1].root.Position+=Vector3.new(3,0,0) end)
   assert(math.abs(p-f:_Pressure()-2*Config.Step.Header.Decay)<.1,'the needle does not fall')
   crew[2].at.EHActiveInteraction='BW3BypassWheel';wait(61,function()crew[1].root.Position+=Vector3.new(3,0,0) end);pump();f:_Step(.2)
   assert(not f._latched,'someone holding a job counted as idle')
   crew[2].at.EHActiveInteraction=nil;f._context.IsSuspended=function()return true end;wait(90);f._context.IsSuspended=function()return false end
   pump();f:_Step(.2);assert(not f._latched,'a pause counted as idle time')
   wait(61,function()crew[1].root.Position+=Vector3.new(3,0,0) end);pump();f:_Step(.2);assert(f._latched,'an idle partner still holds the header')
   f._Crew=function()return crew end;crew[2].root.Position+=Vector3.new(9,0,0);f:_Step(.2);assert(f._latched and f:_Pressure()==100,'the latch was taken back')
  end)
  crewCase(2,function(f,crew)table.remove(crew,2);f:_Step(.2);assert(f._latched,'a partner who is down still counted') end)
 end)
 -- (R60 A7) the key at the top, middle and foot of the ladder, over nothing, and where it should stay
 test('A dropped key always ends where someone can pick it up',function()fixture(function(f,_,m)
  local key,stand,ladder=Refs.Get(m,'BypassKey'),Refs.Get(m,'BypassStand'),Refs.Get(m,'HatchLadder')
  local home=key.CFrame
  f:Debug('Stage=Bypass')
  for _,dy in {6.5,0,-6.3} do
   key.CFrame=CFrame.new(ladder.Position+Vector3.new(.5,dy,-1));assert(f:_RescueKey(),'left in the shaft at '..dy)
   local d=key.Position-stand.Position;assert(Vector3.new(d.X,0,d.Z).Magnitude<4.5 and d.Y<0 and d.Y>-6,'not in front of the stand: '..tostring(d))
   assert(key.Anchored and not f:_KeyLost(key),'still lost after the rescue')
  end
  key.CFrame=home+Vector3.new(0,60,0);assert(f:_KeyLost(key),'a key over nothing counts as fine')
  key.CFrame=CFrame.new(ladder.Position+Vector3.new(3,7.7,0));assert(not f:_RescueKey(),'a key beside the hatch on the hall floor was moved')
  key.CFrame=CFrame.new(ladder.Position+Vector3.new(.5,0,0));key:SetAttribute('EHItemState','Dropped');task.wait(1.4)
  assert((key.Position-stand.Position).Magnitude<7,'the drop was not watched')
  assert(string.find(m:GetAttribute('TaskTargets') or '','BypassKey',1,true),'the dropped key lost its outline')
 end)end)
 test('His first warning tells the hall once, and only the hall',function()fixture(function(f)
  local mm=f._marty;f:_OpenPassage();mm.stage='Filter4'
  local said={};f._Toast=function(_,p,t)table.insert(said,{p,t}) end
  local function stand(id,pos)return {UserId=id,Character={FindFirstChild=function()return {Position=mm:_W(pos)} end}} end
  local a,b=stand(-1,Vector3.new(0,-289.5,-160)),stand(-2,Vector3.new(-90,-277,-60))
  f._Crew=function()return {a,b} end;mm._Crew=function()return {} end
  mm:_StartTelegraph();assert(mm.state=='Telegraph' and #said==1 and said[1][1]==a and said[1][2]==Config.Text.RoofWarning,'warning')
  mm:_StartTelegraph();assert(#said==1,'said twice')
 end)end)
 -- (R58) a catch with stand-in players: the real MartyF3._Kill, the real life rules (Data.SurvivalModel), no live player
 local function catchFixture(count,fn)fixture(function(f,_,m)
  local Model=require(root.Data.SurvivalModel);local mm=f._marty;local people={};local hits={};local states={}
  for i=1,count do
   local c=Instance.new('Model');local r=Instance.new('Part');r.Name='HumanoidRootPart';r.Size=Vector3.new(2,2,1);r.Anchored=true
   r.Position=mm:_W(Vector3.new(i*6,-289.5,-160));r.Parent=c;c.PrimaryPart=r
   local h=Instance.new('Part');h.Name='Head';h.Size=Vector3.one;h.Anchored=true;h.Position=r.Position+Vector3.new(0,1.5,0);h.Parent=c;c.Parent=m
   local at={EHLifeState='Alive'};local p={UserId=-900-i,Character=c,Parent=game}
   function p:GetAttribute(k)return at[k] end
   function p:SetAttribute(k,v)at[k]=v end
   people[i]=p;states[p.UserId]=Model.New()
  end
  function f:_Crew()local out={};for _,p in people do if p:GetAttribute('EHLifeState')=='Alive' then table.insert(out,p) end end;return out end
  local function set(p,s)states[p.UserId]=s;p:SetAttribute('EHLifeState',s.lifeState) end
  mm.context=table.clone(mm.context)
  mm.context.Damage=function(d)
   table.insert(hits,d);local s,why=Model.Damage(states[d.targetUserId],d,os.clock());if not s then return false,why end
   for _,p in people do if p.UserId==d.targetUserId then set(p,s) end end
   return true,s.lifeState
  end
  mm:OnStage('Filter4');mm.pos=people[1].Character.PrimaryPart.Position
  local function catch(p)mm:_Enter('Hunt',{repath=0});mm:_Kill(p);assert(mm.state=='Kill' and p.Character.PrimaryPart.Anchored);task.wait(3.9) end
  local function revive(target,by)local s,why=Model.Revive(states[target.UserId],states[by.UserId],os.clock());assert(s,why);set(target,s) end
  mm:_Crew();for _,p in people do mm._grace[p].until_=0 end -- past the landing grace
  assert(#mm:_Crew()==count,'stand-ins are not in his crew')
  fn({f=f,m=m,mm=mm,people=people,hits=hits,states=states,catch=catch,revive=revive})
 end)end
 test('A catch leaves you down for a teammate, and a second catch is death',function()catchFixture(2,function(k)
  local a,b=k.people[1],k.people[2]
  k.catch(a)
  assert(a:GetAttribute('EHLifeState')=='Downed','caught player is '..tostring(a:GetAttribute('EHLifeState')))
  assert(not a.Character.PrimaryPart.Anchored and a:GetAttribute('EHMartyKillAt')==nil and k.m:GetAttribute('MF3KillUserId')==nil,'the catch did not let go')
  assert(k.mm.state=='Climb','he stayed on the rescuer: '..k.mm.state)
  k.mm.stateAt=os.clock()-2;k.mm:Step(.1)
  k.mm:OnStage('Power') -- the blackout cuts his break short, but never into the downed time
  assert(k.mm.state=='Hidden' and k.mm.data.until_-os.clock()>28,'he is back before the downed time ends')
  k.revive(a,b);assert(a:GetAttribute('EHLifeState')=='Alive')
  local seen=k.mm:_Crew();assert(#seen==1 and seen[1].p==b,'he can hunt somebody just revived')
  k.catch(a);assert(a:GetAttribute('EHLifeState')=='Dead','second catch on the floor was not death')
 end)end)
 test('The last one standing goes to the checkpoint and can come back for the other',function()catchFixture(2,function(k)
  local a,b=k.people[1],k.people[2]
  k.catch(a);assert(a:GetAttribute('EHLifeState')=='Downed')
  local cp=assert(Refs.Find(k.m,'SoloCheckpoint'),'no SoloCheckpoint');local downAt=a.Character.PrimaryPart.Position
  k.catch(b);assert(#k.hits==1 and b:GetAttribute('EHLifeState')=='Alive','the last one standing was hurt')
  task.wait(1.3)
  assert((b.Character.PrimaryPart.Position-cp.Position).Magnitude<12,'not moved to the checkpoint')
  assert((a.Character.PrimaryPart.Position-cp.Position).Magnitude>12 or (downAt-cp.Position).Magnitude<=12,'the push moved the one who is down')
  k.revive(a,b)
 end)end)
 -- (R60 A8) the floor ends in the middle of a catch
 test('A catch at the very end still lands, then he is gone',function()catchFixture(2,function(k)
  local a=k.people[1];local f=k.f;local done=0
  f:Debug('Stage=Bypass');f._context.CompleteObjective=function()done+=1;return true end
  k.mm:_Enter('Hunt',{repath=0});k.mm:_Kill(a)
  f:_SetStage('Lift');assert(k.mm.state=='Kill','the catch was cut short')
  f._paid=os.clock()-20;f:_Step(.2);assert(done==0,'the lift opened during a catch')
  task.wait(3.9)
  assert(a:GetAttribute('EHLifeState')=='Downed','caught player is '..tostring(a:GetAttribute('EHLifeState')))
  assert(k.mm.state=='Hidden' and k.m:GetAttribute('MF3State')=='Hidden' and k.mm.data.until_==math.huge,'he is still about: '..k.mm.state)
  f:_Step(.2);assert(done==1,'the lift never opened')
 end)end)
 test('A catch that ends after the floor stopped hurts nobody',function()catchFixture(2,function(k)
  local a=k.people[1];k.mm:_Enter('Hunt',{repath=0});k.mm:_Kill(a);k.mm.stopped=true;task.wait(3.9)
  assert(#k.hits==0 and a:GetAttribute('EHLifeState')=='Alive' and not a.Character.PrimaryPart.Anchored)
 end)end)
 -- (R60 D4) the look of the black water, with plain parts in place of the art
 local function film(head,fn)
  local Film=require(game.ReplicatedStorage.Game.Shared.Utilities.BlackWaterFilm)
  local kit=Instance.new('Folder');local folder=Instance.new('Folder');local segs,cum={},{}
  for n,s in {FilmA=Vector3.new(4,.12,4.6),FilmB=Vector3.new(4,.12,4.6),FilmC=Vector3.new(4,.12,4.6),FilmHead=Vector3.new(5,.12,12.8),FilmPool=Vector3.new(6,.12,6)} do
   local p=Instance.new('MeshPart');p.Name=n;p.Size=s;Instance.new('SurfaceAppearance').Parent=p;p.Parent=kit
  end
  local st=Instance.new('SurfaceAppearance');st.Name='StainLook';st.Parent=kit
  for i=1,6 do
   local g=Instance.new('Part');g.Name='Seg'..i;g.Size=Vector3.new(3.2,.1,4.9);g.CFrame=CFrame.new(0,10,-(i-.5)*4);g.Parent=folder
   Instance.new('Texture').Parent=g;segs[i]=g;cum[i]=i*4
  end
  local v=Film.new(folder,segs,cum,kit,head)
  local function run(sec,target,calm)for _=1,math.round(sec*60)do v:Step(1/60,target,calm==true) end end
  local ok,err=xpcall(function()fn(v,folder,run)end,debug.traceback);folder:Destroy();kit:Destroy();assert(ok,err)
 end
 local function front(p)return -(p.Position.Z)+p.Size.Z/2 end -- how far along the path a part reaches
 test('The film never lies in front of its own head, and never leaves a gap behind it',function()film(1,function(v,folder,run)
  for step=1,24*4 do
   run(.1,math.min(24,1+step*.3))
   local h=folder.FilmHead;assert(h.Transparency==0,'the head is gone')
   assert(math.abs(front(h)-(v.Head+.5))<.05,'the head is not at the front')
   local back=-h.Position.Z-h.Size.Z/2;local reach=3 -- the pool
   for i=1,6 do local p=folder['Film'..i];if p.Transparency<1 then assert(front(p)<=front(h)-5.9,'the cut end of piece '..i..' shows beside the front');reach=math.max(reach,front(p)) end end
   assert(back<reach-.3,string.format('a gap of %.2f behind the head at %.1f',back-reach,v.Head))
  end
  run(1.5,24);for i=1,4 do local p=folder['Film'..i];assert(p.Transparency==0 and math.abs(p.Size.X-4)<.01,'piece '..i..' is not whole') end
  assert(v:Count()<=24)
 end)end)
 test('The old boxes and their rings stay hidden, and the film lies on the floor',function()film(9,function(_,folder,run)
  run(1,9)
  for i=1,6 do assert(folder['Seg'..i].Texture.Transparency==1,'rings still draw') end
  for _,p in folder:GetChildren()do if p.Name:match('^Film') then local low=p.Position.Y-p.Size.Y/2;assert(low>=9.95-1e-3 and low<=9.98,p.Name..' at '..low) end end
  assert(math.abs(folder.Film1.Position.Y-folder.Film2.Position.Y)>.009,'two pieces lie in one plane')
  assert(not folder.Film1.CanQuery and not folder.FilmHead.CanCollide)
 end)end)
 test('It swells once before it goes, holds still in Reduce Motion, and always catches up',function()
  film(9,function(v,folder,run)
   run(1,9);local most=0;for _=1,24 do run(1/60,14);most=math.max(most,folder.FilmHead.Size.X) end
   assert(most>5.6 and most<5.8,'swell '..most);assert(math.abs(v.Head-9)<.3,'it left before the swell was over')
   run(1.2,14);assert(math.abs(v.Head-14)<.1 and math.abs(folder.FilmHead.Size.X-5)<.01)
  end)
  film(9,function(v,folder,run)
   run(1,9,true);for _=1,90 do run(1/60,17,true);assert(math.abs(folder.FilmHead.Size.X-5)<.01,'swelled');for i=1,6 do local p=folder['Film'..i];assert(p.Transparency==1 or math.abs(p.Size.X-4)<.01,'a piece grew') end end
   assert(math.abs(v.Head-17)<.1)
  end)
 end)
 test('Where it has been a dull stain dries in twenty seconds, and wet film comes back over it',function()film(24,function(v,folder,run)
  run(3,0);local p=folder.Film3
  assert(folder.FilmHead.Transparency==1 and folder.FilmPool.Transparency==1,'the drain is still wet')
  assert(p.Transparency>.15 and p.Transparency<.45,'no stain: '..p.Transparency);assert(p:FindFirstChild('StainLook'),'the stain still shines')
  run(3,24);assert(p.Transparency==0 and not p:FindFirstChild('StainLook'),'it did not get wet again')
  run(24,0);for i=1,6 do assert(folder['Film'..i].Transparency==1,'stain '..i..' is still there') end
  assert(p.Parent==folder and v.Head<.05,'TimeSlip needs every piece in the folder')
 end)end)
 test('No bare strip shows behind the head on any real path, bends included',function()
  local Film=require(game.ReplicatedStorage.Game.Shared.Utilities.BlackWaterFilm)
  local kit=Instance.new('Folder')
  for n,s in {FilmA=Vector3.new(4.3,.12,4.6),FilmB=Vector3.new(4.3,.12,4.6),FilmC=Vector3.new(4.3,.12,4.6),FilmHead=Vector3.new(5.7,.12,12.8),FilmPool=Vector3.new(5.8,.12,5.5)} do
   local p=Instance.new('Part');p.Name=n;p.Size=s;p.Parent=kit end
  local ok,err=xpcall(function()
   local seen=0
   for _,authored in template():FindFirstChild('07_BlackWater'):GetChildren()do if authored:FindFirstChild('Seg1') then
    local folder=authored:Clone();local segs,cum,total={},{},0
    while folder:FindFirstChild('Seg'..(#segs+1)) do local g=folder['Seg'..(#segs+1)];total+=g.Size.Z-.9;table.insert(segs,g);table.insert(cum,total) end
    local v=Film.new(folder,segs,cum,kit,0);seen+=1
    -- solid = where a piece hides the floor for certain: inside its fading rim, and for the head only the sheet behind the front (measured on the painted outline: from 5.6 behind the tip it is 2.0 to its narrowest side, the tail thins out over the last 1.4)
    local function solid(p,at,wide,front,back)
     local l=p.CFrame:PointToObjectSpace(at);return p.Transparency==0 and math.abs(l.X)<=wide and l.Z>=-p.Size.Z/2+front and l.Z<=p.Size.Z/2-back end
    local s=0
    while s<total do
     s=math.min(total,s+.1);v.Head=s;v:Step(1/60,s,true);for _=1,45 do v:Step(1/60,s,true) end
     -- the last piece shown ends 5.6 behind the head at the least: from there back nothing may be bare
     for d=0,s-5.6,.1 do for _,x in {-1.1,0,1.1} do
      local at=(v:_At(d)*CFrame.new(x,0,0)).Position
      local hid=solid(folder.FilmPool,at,2.2,.5,.5) or solid(folder.FilmHead,at,1.7,5.6*folder.FilmHead.Size.Z/12.8,1.4*folder.FilmHead.Size.Z/12.8)
      for i=1,#segs do hid=hid or solid(folder['Film'..i],at,1.3,.12,.12) end
      assert(hid,string.format('%s: bare floor %.1f from the drain, %.1f to the side, head at %.1f',authored.Name,d,x,s))
     end end
    end
    folder:Destroy()
   end end
   assert(seen==5,'paths tested: '..seen)
  end,debug.traceback)
  kit:Destroy();assert(ok,err)
 end)
 -- (R60 batch 3) the props on the client: a bare floor with stand-in parts
 test('A reset breaker shows green in the dark, and only its own cabinet',function()
  local W=require(game.ReplicatedStorage.Game.Shared.Utilities.F3WorkProps)
  local red,green=Color3.new(.9,.2,.1),Color3.new(.2,.9,.3)
  local function same(x,y)return math.abs(x.R-y.R)+math.abs(x.G-y.G)+math.abs(x.B-y.B)<.01 end
  assert(same(W.LampColour({base=red,green=false},false,1),red) and same(W.LampColour({base=green,green=true},false,1),green),'lamps changed before the blackout')
  assert(W.LampColour({base=green,green=true},false,.05).G<.12 and W.LampColour({base=red,green=false},false,.05).R<.12,'a lamp burns in the blackout')
  assert(W.LampColour({base=green,green=true},true,.05)==green and W.LampColour({base=red,green=false},true,1).R<.05,'a reset cabinet is not green')
  local v=W.new(template());local n,per=#v._lamps,{};for _,l in v._lamps do per[l.breaker]=(per[l.breaker] or 0)+1 end
  assert(n==12 and per[1]==3 and per[2]==3 and per[3]==3 and per[4]==3,'expected 3 lamps on each breaker cabinet, found '..n);v:Destroy()
 end)
 test('A bottle leaves the hand when the samples go in, or when the floor stops',function()fixture(function(f,defs,m)
  local seen=0;f._ClearBottles=function()seen+=1 end
  f:_SamplesIn();assert(seen==1 and m:GetAttribute('SamplesInUnit')==true)
  f:Stop();assert(seen==2,'a bottle stays in the hand after the floor')
 end)end)
 -- (R60 C3) the filter wash on its own: a clock and a crew we set by hand
 local function wash(crew,seed)
  local W=require(root.Floors.FilterWash);local s={t=100,crew=crew,attr={},finished=0,events={}}
  s.w=W.new({now=function()return s.t end,alive=function()return s.crew end,set=function(k,v)s.attr[k]=v end,changed=function()end,
   finish=function()s.finished+=1 end,event=function(e,n)table.insert(s.events,e..n) end},Config.Wash,Random.new(seed or 1))
  local HOLD={Wheel=2.5,Air=3,Wash=.8}
  function s.go(kind,n)s.t+=HOLD[kind];s.w:Step();return s.w:Land(kind,n,nil) end -- one player holds, then it lands
  function s.clear(n)s.t=math.max(s.t,s.attr['WashClearAt'..n]);s.w:Step() end
  function s.state(n)return s.attr['Wash'..n] end
  s.w:Start();return s
 end
 test('The wash: 2, 2, 3 or 4 filters, one on each side, never Filter 4',function()
  for crew,want in {[0]=2,[1]=2,[2]=2,[3]=3,[4]=4,[7]=4} do for seed=1,40 do
   local s=wash(crew,seed);local l=s.w:List();local left,right=false,false
   for _,n in l do assert(n~=4);if n<4 then left=true else right=true end;assert(s.state(n)=='Due') end
   assert(#l==want and left and right,'crew '..crew..' got '..#l)
  end end
 end)
 test('The wash: alone, one filter comes back and the other turns black, whatever the order',function()
  for seed=1,40 do for flip=1,2 do
   local s=wash(1,seed);local l=s.w:List();local a,b=l[flip],l[3-flip]
   for _,n in {a,b} do assert(s.go('Wheel',n) and s.go('Air',n) and s.go('Wash',n));s.clear(n);assert(s.go('Wash',n));if n==a then assert(s.finished==0 and s.go('Wheel',n)) end end
   assert(s.state(a)=='Service' and s.state(b)=='Black' and s.finished==1 and s.attr['WashTurned'..a]==nil)
  end end
 end)
 test('The wash: two washes in the same second, one turns black and the stage ends once',function()
  for seed=1,40 do
   local s=wash(2,seed);local l=s.w:List();local a,b=l[1],l[2]
   s.t+=2.5;assert(s.w:Land('Wheel',a) and s.w:Land('Wheel',b));s.t+=3;assert(s.w:Land('Air',a) and s.w:Land('Air',b));s.t+=.8;assert(s.w:Land('Wash',a) and s.w:Land('Wash',b))
   s.clear(a);s.clear(b);assert(s.w:Label('Wash',b)=='SHUT IT' and s.w:Label('Wash',a)=='STOP WASH')
   s.t+=.8;assert(s.w:Land('Wash',b) and s.finished==0 and s.w:Text(Config.Text)==string.format(Config.Text.WashStop,a))
   assert(s.w:Land('Wash',a));s.t+=2.5;assert(s.w:Land('Wheel',a) and s.finished==1)
  end
 end)
 test('The wash: stopping early costs one wash, also for the black one',function()
  local s=wash(1,3);local l=s.w:List()
  for _,n in l do
   s.go('Wheel',n);s.go('Air',n);s.go('Wash',n);assert(s.go('Wash',n) and s.attr['WashStep'..n]==3 and s.events[#s.events]=='Early'..n and s.state(n)=='Washing')
   assert(s.go('Wash',n));s.clear(n);assert(s.go('Wash',n));if n==l[1] then s.go('Wheel',n) end
  end
  assert(s.finished==1 and s.state(l[2])=='Black')
  assert(s.attr['WashStep'..l[2]]==5 and s.w:Kind(l[2])==nil,'the lever of the black filter stays down, or its wheel can be opened')
 end)
 test('The wash: a second hand on the same lever never undoes the first',function()
  local s=wash(1,5);local n=s.w:List()[1]
  s.go('Wheel',n);s.go('Air',n);s.go('Wash',n) -- another player began this hold a moment later: it lands on STOP
  s.t+=.3;assert(not s.w:Land('Wash',n) and s.attr['WashStep'..n]==4,'START by one player landed as STOP for the other')
  s.clear(n);assert(s.go('Wash',n));s.t+=.1;assert(not s.w:Land('Wheel',n) and s.attr['WashStep'..n]==5)
 end)
 test('The wash: whoever leaves at any step, the floor can still be finished',function()
  for seed=1,25 do for crew=2,4 do for after=0,14 do for left=0,crew-1 do
   local s=wash(crew,seed);local did,guard=0,0
   while s.finished==0 do
    guard+=1;assert(guard<80,string.format('dead end: crew %d to %d after %d',crew,left,after))
    if did==after then s.crew=left;s.w:Step();if left==0 then s.crew=1 end end
    local moved=false
    for _,n in s.w:List() do local k=s.w:Kind(n);if k and s.finished==0 then if s.attr['WashStep'..n]==4 then s.clear(n) end;moved=s.go(k,n) or moved;did+=1;if did>=after then break end end end
    assert(moved or s.finished==1,'nothing left to do')
   end
   local black=0;for n=1,6 do if s.state(n)=='Black' then black+=1 elseif n~=4 then assert(s.state(n)=='Service') end end
   assert(black==1 and s.finished==1,'black filters: '..black)
  end end end end
 end)
 test('The wash: two players need at most 65 percent of the time of one',function()
  -- hands and water only, no walking: one player does one thing at a time, two each keep to a filter
  local solo,pair=0,0
  for seed=1,60 do
   local s=wash(1,seed);local t0=s.t;for i,n in s.w:List() do s.go('Wheel',n);s.go('Air',n);s.go('Wash',n);s.clear(n);s.go('Wash',n);if i==1 then s.go('Wheel',n) end end;solo+=s.t-t0
   local worst=0;local p=wash(2,seed);for i=1,2 do local c=Random.new(seed*7+i):NextNumber(Config.Wash.Clear[1],Config.Wash.Clear[2]);worst=math.max(worst,2.5+3+.8+c+.8+(i==1 and 2.5 or 0)) end;pair+=worst
  end
  assert(pair/solo<=.65,string.format('pair needs %.0f%%',100*pair/solo))
 end)
 test('The panel: lamps for every state, and Filter 4 blinks only when it overflows',function()
  local V=require(game.ReplicatedStorage.Game.Shared.Utilities.F3WashView)
  local function on(...)local l=V.Lamps(...);return (l.Service and 'S' or '')..(l.Wash and 'W' or '')..(l.Washing and 'A' or '') end
  assert(on('Due',1,'Beds',true,0,false)=='W' and on('Washing',1,'Beds',true,0,false)=='A' and on('Service',1,'Beds',true,0,false)=='S' and on(nil,1,'Dosing',true,0,false)=='S')
  assert(on('Black',2,'Beds',true,0,false)=='' and on('Service',1,'Power',false,0,false)=='')
  assert(on(nil,4,'Beds',true,.7,false)=='WA' and on(nil,4,'Filter4',true,.2,false)=='WA' and on(nil,4,'Filter4',true,.7,false)=='' and on(nil,4,'Filter4',true,.7,true)=='WA')
  assert(V.Clearness(3,nil,0,9)==0 and V.Clearness(4,16,10,10)==0 and V.Clearness(4,16,10,13)==.5 and V.Clearness(4,16,10,20)==1 and V.Clearness(5,16,10,20)==1)
 end)
 return {results=results}
end
return Checks
