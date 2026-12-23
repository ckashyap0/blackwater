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
  for i=1,3 do table.insert(names,'SampleTap'..i) end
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
  win:_Finish('Scope',P);assert(f._analyse,'a matched scope did not start the analyser');f._analyse.progress=100;f:_Step(.2);assert(f._stage=='Beds')
  local order=f._order;assert(#order==5 and not table.find(order,4))
  local ok,why=use(defs,'BW3Bed'..order[2]);assert(not ok and why=='WrongBed','out-of-order bed was accepted')
  -- (Dec 11 tasks) a wrong stand opens every filter again
  assert(use(defs,'BW3Bed'..order[1]) and f._bedIdx==2)
  local ok3,why3=use(defs,'BW3Bed'..order[3]);assert(not ok3 and why3=='WrongBed' and f._bedIdx==1 and not f._beds[order[1]],'a wrong filter did not open the others')
  assert(m:GetAttribute('Bed'..order[1]..'ShutAt')==nil,'a reopened filter still reads shut')
  for _,i in order do assert(use(defs,'BW3Bed'..i)) end
  assert(f._stage=='Filter4')
  assert(f:HideAllowed() and not (function()f._stage='Beds';local a=f:HideAllowed();f._stage='Filter4';return a end)(),'HIDE allowed before Filter 4')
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
  -- (Dec 11 tasks) Floor 4's breaker rules: the order, and a wrong one trips the bank back
  local bo=f._breakerOrder;assert(#bo==4,'no breaker order')
  assert(use(defs,'BW3Breaker'..bo[1]) and f._breakerCount==1)
  local okT,whyT=use(defs,'BW3Breaker'..bo[3]);assert(not okT and whyT=='Trip' and f._breakerCount==0 and type(m:GetAttribute('BreakerTripAt'))=='number','a wrong breaker did not trip the bank')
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
  assert(f._stage=='Lift' and count()==1,'grey face did not hand over to the lift')
  assert(rh.folder:GetAttribute('Head')==0,'hatch film still over the hatch at the lift')
  f:_Step(.2);assert(count()==1,'objective completed twice')
  assert(type(m:GetAttribute('Beat_ClearWaterTurns'))=='number','payoff did not play with nobody in the chamber')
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
 test('A catch that ends after the floor stopped hurts nobody',function()catchFixture(2,function(k)
  local a=k.people[1];k.mm:_Enter('Hunt',{repath=0});k.mm:_Kill(a);k.mm.stopped=true;task.wait(3.9)
  assert(#k.hits==0 and a:GetAttribute('EHLifeState')=='Alive' and not a.Character.PrimaryPart.Anchored)
 end)end)
 return {results=results}
end
return Checks
