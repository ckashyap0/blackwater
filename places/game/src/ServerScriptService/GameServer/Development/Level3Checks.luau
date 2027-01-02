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
  -- the wheels the steps turn (Dec 25, Ryan: the gauges are gone)
  'DosingWheelProp','F4WheelProp','BypassWheelProp',
  -- (R45)
  'DosingLure1','DosingLure2','DosingLampSwitch','L3TalkBarrier','ChamberZone','CamPayA','CamPayB','BoothBulb','BoothPuddle','MartyArrival'} -- (Dec 21 R53) MartyArrival is back
  for i=1,6 do table.insert(names,'BedWater'..i) end
  for i=1,3 do table.insert(names,'SampleTap'..i) end
  for i=1,6 do table.insert(names,'BedStand'..i) end
  for _,n in names do assert(Refs.Find(m,n),'Missing Ref: '..n) end
  for _,n in {'GaugeDosing','GaugeFan','GaugeF4','GaugeHeader','GaugeWheel','GaugeBreaker1'} do assert(not Refs.Find(m,n),'a gauge bar is back: '..n) end
  local mk=m:FindFirstChild('MartyMarkers');assert(mk and mk:FindFirstChild('Marty'),'no landing Marty')
  assert(mk:FindFirstChild(Config.Stands.C),'no booth mark for the grey face')
  local n=0;for _,f in game:GetService('CollectionService'):GetTagged('BlackWaterReach')do if f:IsDescendantOf(m) then n+=1 end end
  assert(n==5,'expected 5 black water reaches, found '..n)
  local b=Refs.Find(m,'FloorBounds');local lo=b.Position.Y-b.Size.Y/2
  assert(Refs.Find(m,'BypassWheel').Position.Y>lo,'the bypass chamber is below FloorBounds')
 end)
 -- (R59, Chinmay) objectives read like Floors 5 and 4: no words in capitals (prompt labels are not objectives)
 test('Objectives and warnings are in sentence case',function()
  local label={ValveTurn=true,FanPrime=true,FanStart=true,Heave=true,Pump=true,WheelTurn=true}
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
  if Config.Arrival.Marty~=false then f._activeAt-=60 end;f:_Step(.2);assert(f._stage=='Arrival','arrival opened too early')
  assert(Refs.Find(m,'L3TalkBarrier').CanCollide,'barrier open before the talk')
  local open=require(game.ReplicatedStorage.Game.Shared.Utilities.MartyTalk).Sets.L3A1[Config.Arrival.OpenAtLine]
  assert(open and open.who=='him' and open.text:find('light'),'the passage does not open on the light warning')
  f:_OpenPassage();assert(f._stage=='Dosing' and not Refs.Find(m,'L3TalkBarrier').CanCollide)
  assert(Config.Arrival.Marty==false or f._marty:_OnLanding(),'the roof Marty is free while the landing Marty is still there')
  assert(m:GetAttribute('MetMartyAt')~=nil,'MetMartyAt not stamped')
  -- (Dec 14 f3windows) the dose window comes before the valve (Floors.Level3Windows); a wrong or foreign Done never counts
  local win=f._windows;assert(win,'no window jobs')
  assert(enabled.BW3Dose==true and enabled.BW3DosingValve==false and not enabled.BW3F4Wheel,'the dosing pump does not come before the valve')
  assert(m:GetAttribute('TaskTarget')=='DosePump','objective does not point at the dosing pump')
  local okN,whyN=use(defs,'BW3DosingValve');assert(not okN and whyN=='NeedDose','valve turned before the dose was set')
  local okO,whyO=use(defs,'BW3Dose');assert(not okO and whyO=='NeedWindow','the dose window opened for a non-player')
  assert(not win:Check('Dose',win._dose+5) and not win:Check('Dose',tostring(win._dose)) and win:Check('Dose',win._dose),'dose check')
  win:_OnTask(P,'Done','Dose',1,win._dose);assert(not win:Passed('Dose'),'a Done with no open window was accepted')
  win:_Finish('Dose',P);assert(win:Passed('Dose') and enabled.BW3DosingValve==true and not enabled.BW3Dose,'the valve did not open after the dose')
  -- (Dec 25, Ryan) one steady line a part, no film, no bars, no kick-back
  local T=Config.Text;local function line(s,a,k)assert(m:GetAttribute('TaskText')==T[k or s] and (not a or m:GetAttribute('TaskTargets')==a),(k or s)..' objective: '..tostring(m:GetAttribute('TaskText'))..' / '..tostring(m:GetAttribute('TaskTargets'))) end
  assert(T.Arrival=='','a line shows before the first job')
  assert(not enabled.BW3DosingLamp and not f:_DosingCovered());line('Dosing','DosingValve')
  for _=1,Config.Step.Dosing.Turns do assert(use(defs,'BW3DosingValve')) end
  assert(f._stage=='Vent','dosing did not lead to the fan');line('Vent','FanStarter')
  for _=1,Config.Step.Fan.Strokes+1 do assert(use(defs,'BW3FanPrime')) end
  assert(f._stage=='Samples' and m:GetAttribute('ExtractFanAt'),'vent did not lead to the samples');line('Samples','SampleTap1,SampleTap2')
  f._cutUntil=0
  assert(not use(defs,'BW3Analyse'),'analyser ran without samples')
  -- (R69) each tap opens the bottle window; only the right turn (or half a turn from it) counts
  for _,i in Config.Samples.Taps do
   local id,a='Jar'..i,win._jars[i]
   assert(use(defs,'BW3Tap'..i) and f._bottles[P].state=='Empty','no glass in hand') -- (R110) the glass first
    assert(not use(defs,'BW3Chute'),'an empty glass went down the chute')
    local okJ,whyJ=use(defs,'BW3Tap'..i);assert(not okJ and whyJ=='NeedWindow','a sample was taken without the bottle window')
   assert(win:Check(id,a) and win:Check(id,a+180) and win:Check(id,a-360) and not win:Check(id,a+40) and not win:Check(id,0/0) and not win:Check(id,'x'),'bottle check')
   win:_OnTask(P,'Done',id,1,a);assert(not f._taps[i],'a Done with no open bottle was accepted')
   win:_Finish(id,P);assert(f._taps[i]==P.UserId and f._bottles[P].state=='Full','the sample was not taken')
    assert(f._tapCount==i-1 and not use(defs,'BW3Analyse'),'a bottle counted before it was in the machine')
    if i==1 then local o2=use(defs,'BW3Tap2');assert(not o2 and not f._taps[2] and f._bottles[P].state=='Full','two bottles at once') end
    assert(use(defs,'BW3Chute') and f._tapCount==i and f._bottles[P]==nil,'the chute did not take it')
  end
  assert(not use(defs,'BW3Tap1'),'a tap was taken twice')
  local okA,whyA=use(defs,'BW3Analyse');assert(not okA and whyA=='NeedWindow' and not f._analyse,'the analyser ran without the scope window')
  local sr=win._scope;assert(type(m:GetAttribute('ScopeRef'))=='string' and type(m:GetAttribute('DoseLog'))=='string','window answers not published')
  assert(not win:Check('Scope',{sr[1],sr[2]%9+1}) and not win:Check('Scope',sr[1]) and win:Check('Scope',{sr[1],sr[2]}),'scope check')
  win:_Finish('Scope',P);assert(f._analyse,'a matched scope did not start the analyser');f._analyse.progress=100;f:_Step(.2);assert(f._stage=='Beds')
  local order=f._order;assert(#order==5 and not table.find(order,4));line('Beds','BedBoard','Board')
  -- (R69) in the board's order: the board is the outline until it is read. (R78) a wrong one is refused and the outlines stay where they are
  f._boardRead=true;f:_Publish();do local t={};for i=1,6 do if i~=4 then table.insert(t,'BedStand'..i) end end;line('Beds',table.concat(t,',')) end
  local okW,whyW=use(defs,'BW3Bed'..order[2]);assert(not okW and whyW=='WrongBed' and m:GetAttribute('WrongBedRef')==order[2] and f._bedIdx==1 and not f._beds[order[2]],'a filter out of order was shut');do local t={};for i=1,6 do if i~=4 then table.insert(t,'BedStand'..i) end end;line('Beds',table.concat(t,',')) end
  -- (R110) two right, one wrong: all of it starts again
   task.wait(.9);assert(use(defs,'BW3Bed'..order[1]) and use(defs,'BW3Bed'..order[2]) and f._bedIdx==3);task.wait(.9)
   assert(not use(defs,'BW3Bed'..order[4]) and f._bedIdx==1 and not f._beds[order[1]] and m:GetAttribute('Bed'..order[1]..'ShutAt')==nil,'a wrong filter did not start it over')
   for _,i in order do assert(use(defs,'BW3Bed'..i),'a filter was refused');assert(not use(defs,'BW3Bed'..i),'shut twice') end
  assert(f._stage=='Filter4');line('Filter4','F4Wheel')
  -- (R60 A11) HIDE: the two hunt stages, or while a hunt runs
  local function hideAt(stage,state)local s,o=f._stage,m:GetAttribute('MF3State');f._stage=stage;m:SetAttribute('MF3State',state);local a=f:HideAllowed();f._stage=s;m:SetAttribute('MF3State',o);return a end
  for _,s in {'Samples','Beds','Filter4','Power','Bypass','Lift'} do assert(hideAt(s,'Hidden'),'no HIDE in '..s) end
  for _,s in {'Dosing'} do for _,o in {'Hidden','Overhead','Climb'} do assert(not hideAt(s,o),'HIDE allowed in '..s..' while he is '..o) end end
  for _,o in {'Telegraph','Drop','Hunt','Search'} do assert(hideAt('Dosing',o),'a running hunt lost its HIDE: '..o) end
  assert(not f:_F4Covered() and not enabled.BW3SumpLamp)
  for _=1,Config.Step.Filter4.Heaves do assert(use(defs,'BW3F4Wheel')) end
  assert(f._stage=='Power' and m:GetAttribute('HallPower')==0,'filter 4 did not trip the hall')
  -- (R45b) nothing is worked while the Filter 4 cut plays
  f._cutUntil=os.clock()+5;assert(not defs.BW3Breaker1.canUse(P),'a breaker could start during a camera cut');f._cutUntil=0;assert(defs.BW3Breaker1.canUse(P),'breaker blocked after the cut')
  -- (R45) the hall black water wakes in the blackout
  for _,rr in f._water._reaches do if rr.folder:GetAttribute('Zone')=='Hall' then assert(not rr.folder:GetAttribute('Asleep'),'hall film still asleep in the blackout') end end
  -- (R60 A1) any order completes; two on one breaker: the second to land gets nothing and costs nothing
  local bo={4,2,3,1}
  assert(math.abs(defs.BW3Breaker1.holdDuration-.8)<1e-6 and defs.BW3BypassWheel.holdDuration==Config.Step.Wheel.Hold,'breaker hold length')
  assert(use(defs,'BW3Breaker4') and f._breakerCount==1)
  local okT,whyT=use(defs,'BW3Breaker4');assert(not okT and whyT=='Unavailable' and f._breakerCount==1,'a breaker counted twice')
  assert(m:GetAttribute('TaskTargets')=='Breaker1,Breaker2,Breaker3','the open breakers are not all outlined')
  table.remove(bo,1)
  for _,i in bo do assert(use(defs,'BW3Breaker'..i)) end
  assert(f._stage=='Bypass' and m:GetAttribute('HallPower')==1 and m:GetAttribute('HallPart')==4 and m:GetAttribute('PowerBackAt'),'hall power did not come back')
  assert(f._marty.plan and (f._marty.forceAt or not f._marty.plan.Bypass),'he does not come after the lights');line('Bypass','BypassKey,HeaderPump')
  assert(defs.BW3TankValve1==nil and defs.BW3PitPump1==nil,'cut jobs are still registered')
  local ok2,why2=use(defs,'BW3BypassWheel');assert(not ok2 and why2=='NeedKey','wheel turned without the key')
  Refs.Get(m,'BypassStand'):SetAttribute('EHInstalledItem',Config.KeyItemId)
  assert(not use(defs,'BW3BypassWheel'),'wheel turned with no header pressure')
  for _=1,Config.Step.Header.Strokes do assert(use(defs,'BW3Header')) end;assert(f._latched and not use(defs,'BW3Header'),'the header did not hold')
  for _=1,Config.Step.Wheel.Turns do assert(use(defs,'BW3BypassWheel')) end
  assert(f._stage=='Bypass' and type(m:GetAttribute('GreyFaceAt'))=='number','no grey face after the wheel')
  for _,sh in f._stepJobs do sh:Refresh() end -- (every gauge and label still draws)
  assert(not use(defs,'BW3BypassWheel'),'wheel turned twice')
  repeat task.wait() until f._stage=='Lift' -- (the floor steps itself as well: look at once)
  assert(f._stage=='Lift' and f._state=='Active' and count()==0,'the lift was free too early')
  line('Lift')
  f._liftFor=0;f:_Step(.2);assert(count()==0 and type(m:GetAttribute('Beat_LightsDie'))=='number' and m:GetAttribute('Beat_ClearWaterTurns')==nil,'the ending: lamps only, no black water yet')
  f:_Step(.3);assert(count()==1 and f._state=='Completed' and not f:InCut(),'the lift did not open at once, with no cut')
  f._finishNext=0;f:_Step(.2);f:_Step(1);assert(count()==1,'objective completed twice')
  assert(m:GetAttribute('FumesActive')==false,'the fumes never cleared after the fan')
 end)end)
 test('Jumping from Dosing to Samples releases the old window through Publish',function()fixture(function(f)
  f:_OpenPassage()
  local win=assert(f._windows)
  win._locks.Dose={player=P,serial=99,at=os.clock()}
  f:Debug('Stage=Samples')
  assert(f._stage=='Samples' and not win._locks.Dose and not win:Passed('Dose'),'stage jump retained or completed Dose')
 end)end)
 if Config.Arrival.Marty~=false then test('Roof Marty waits until landing Marty leaves',function()fixture(function(f)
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
 end)end) end
 if Config.Arrival.Marty~=false then test('An idle player on the landing cannot keep Marty there',function()fixture(function(f)
  f:_OpenPassage();local npc=assert(f._npc)
  local at=npc:GetPivot().Position+Vector3.new(0,3,10)
  f._Crew=function()return {{Character={FindFirstChild=function(_,n)return n=='HumanoidRootPart' and {Position=at} or nil end}}} end
  f._Seen=function()return false end
  f._metAt=os.clock()-Config.Arrival.LeaveAfter-1;f:_NpcStep();assert(npc.Parent,'he left with someone beside him')
  f._metAt=os.clock()-Config.Arrival.LeaveNearAfter-1
  f._Seen=function()return true end;f:_NpcStep();assert(npc.Parent,'he left in plain sight')
  f._Seen=function()return false end;f:_NpcStep();assert(not npc.Parent,'an idle player kept him')
 end)end) end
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
 if Config.Arrival.Marty~=false then test('Bypass booth stays empty with a teammate on the landing',function()fixture(function(f,_,m)
  assert(f._marty:_OnLanding())
  f:_OpenBypass()
  assert(f._marty:_OnLanding() and not m:GetAttribute('BoothMartyAt'))
 end)end) end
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
  f:_OpenPassage();mm.crawled=false;mm:Force('Hunt')
  assert(mm.state=='Telegraph' and mm.pos~=nil,'hunt did not produce a telegraph position')
  local stamp=mm.model:GetAttribute('MF3TeleAt')-10;mm.model:SetAttribute('MF3TeleAt',stamp)
  mm.stateAt=os.clock()-5
  f._cutUntil=os.clock()+5
  local pos=mm.pos;mm:Step(.2)
  assert(mm.state=='Telegraph' and mm.pos==pos,'Marty acted during a cut')
  f._cutUntil=0;mm:Step(.2)
  assert(mm.state=='Telegraph' and mm.model:GetAttribute('MF3TeleAt')~=stamp,'warning did not restart')
  mm.stateAt=os.clock()-2.8;mm:Step(.2)
  assert(mm.state=='Telegraph','Marty dropped before three seconds')
  mm.stateAt=os.clock()-3.1;mm:Step(.2)
  assert(mm.state=='Drop','Marty did not drop after the restarted warning')
 end)end)
 -- (R60 A6) no payoff at all, a pause in the middle, a refused completion
 test('The lift opens at once and a pause never loses it',function()fixture(function(f,_,_,count)
  local ctx=f._context;f:Debug('Stage=Bypass')
  f:_SetStage('Lift');assert(f._state=='Active' and count()==0)
  ctx.IsSuspended=function()return true end;for _=1,5 do f:_Step(20) end
  assert(count()==0,'suspended time counted')
  ctx.IsSuspended=function()return false end
  local real,tries=ctx.CompleteObjective,0
  f._finishWarned=true;ctx.CompleteObjective=function()tries+=1;return false,'Refused' end
  f:_Step(.5);f:_Step(.2);assert(tries==1 and f._state=='Active','a refusal was not spaced out')
  ctx.CompleteObjective=real;f._finishNext=0;f:_Step(.2);assert(count()==1 and f._state=='Completed')
 end)
 fixture(function(f,_,_,count)
  f:Debug('Stage=Bypass');f:_SetStage('Lift');f:_Step(.2);assert(count()==0);f:_Step(.3);assert(count()==1 and not f:InCut(),'the lift never opened')
 end)end)
 -- (Dec 25) he is already standing in the lab. (R78) in the last stretch he looks for you without end
 test('He can stand in the lab and hunt from there, and in the last stretch he searches without end',function()fixture(function(f)
  local mm=f._marty;f:_OpenPassage();f._cutUntil=0
  assert(mm:Appear(mm:_W(Vector3.new(90,-280,-72)),1.5) and mm.state=='Hunt','no lab hunt')
  local at=mm.pos;mm:_HuntStep(.1,{});assert(mm.pos==at,'he moved before the warning was over')
  mm:_Enter('Climb');assert(mm.state=='Hidden','he climbed through the lab ceiling')
  mm:Retire();assert(mm:Final() and mm.final and not mm.stopped and mm.state=='Search','he is not looking');mm:Step(.2);assert(mm.data.giveUp==math.huge,'he gives up')
 end)end)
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
 -- (R75) 'it should be INSTANT after I do it' and 'after I turn the breaker on there is nowhere to hide'
 test('He comes the moment a job is done, and there is a place for a crew near every breaker',function()fixture(function(f,defs,m)
  local mm=f._marty;f:_OpenPassage()
  -- (R84) one to five seconds after a job, never on the same beat, sometimes in the middle of one, and never more than three a run
  local function wait(at)return at and at-os.clock() or -1 end
  mm.plan={Filter4='after',Bypass='mid'}
  mm:OnStage('Beds');local w=wait(mm.labAt);assert(w>.9 and w<5.1,'the lab hunt: '..w)
  mm:OnStage('Filter4');w=wait(mm.forceAt);assert(w>.9 and w<5.1,'the filter 4 hunt: '..w)
  mm:OnStage('Power');assert(wait(mm.forceAt)<5.1 and mm.forceAt,'one he still owed was dropped');mm.forceAt=nil
  mm:OnStage('Bypass');w=wait(mm.forceAt);assert(w>10 and w<25,'the one in the middle of a job: '..w)
  for _,p in mm.Plans do local n=0;for _ in p do n+=1 end;assert(n==2,'a plan is two and the lab') end
  local spots={};for _,s in f._hideSpots or {} do table.insert(spots,s) end
  assert(#spots>=20,'hiding places: '..#spots)
  for i=1,4 do
   local b=Refs.Get(m,'Breaker'..i).Position;local n=0
   for _,s in spots do if (s.seat.Position-b).Magnitude<62 and math.abs(s.seat.Position.Y-b.Y)<9 then n+=1 end end
   assert(n>=1,'nowhere to hide near breaker '..i)
  end
  -- one person a place: a second one is refused there and welcome in the next
  f:_SetStage('Power');f._cutUntil=0
  local Q={UserId=1,GetAttribute=function()return nil end};local a,b=spots[1],spots[2];a.who={UserId=-1}
  assert(not defs['BW3Hide'..a.id].canUse(Q) and defs['BW3Hide'..b.id].canUse(Q),'two people in one place')
  a.who=nil;assert(defs['BW3Hide'..a.id].canUse(Q),'a freed place stays shut')
 end)end)
 test('His first warning tells the hall once, and only the hall',function()fixture(function(f)
  local mm=f._marty;f:_OpenPassage();mm.stage='Filter4';mm.crawled=false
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
  local function catch(p)mm:_Enter('Hunt',{repath=0});mm:_Kill(p);assert(mm.state=='Kill' and p.Character.PrimaryPart.Anchored);task.wait(3.85) end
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
  task.wait(2.6) -- (the catch is quicker now: let the protection after a revive run out first)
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
 -- (Dec 27, Ryan: 'add the UI back when you died, it shouldn't just respawn you')
 test('Alone, a catch is death and the death screen, not a trip back to the stairs',function()catchFixture(1,function(k)
  local a=k.people[1];local at=a.Character.PrimaryPart.Position
  k.catch(a);assert(#k.hits==1 and k.hits[1].lethal==true,'he was only put back')
  task.wait(1.3);assert((a.Character.PrimaryPart.Position-at).Magnitude<12,'moved to the checkpoint')
 end)end)
 test('He hears a loud voice: he goes to it, he finds the locker it comes from, and away he comes for it',function()catchFixture(1,function(k)
  local mm,p=k.mm,k.people[1];mm._Graced=function()return false end
  local r=p.Character.PrimaryPart
  mm:_Enter('Search',{repath=0});mm.pos=r.Position+Vector3.new(30,-3,0)
  assert(mm:Voice(p,1)=='Heard' and mm.data.heard==r.Position,'he did not hear it')
  mm.pos=r.Position+Vector3.new(90,-3,0);assert(mm:Voice(p,1)==nil and mm:Voice(p,2)=='Heard','loud carries too far, or a shout not far enough')
  local s={who=p};k.f._hideSpots={s};p:SetAttribute('EHHiding','x');mm.pos=r.Position+Vector3.new(20,-3,0);mm.data.voiceP=nil
  assert(mm:Voice(p,1)=='Heard' and not mm.closet,'one loud word gave the locker away');assert(mm:Voice(p,1)=='Locker' and mm.closet.s==s,'he does not know which locker')
  mm.closet=nil;p:SetAttribute('EHHiding',nil);k.f._hideSpots={}
  mm:_Enter('Hidden',{until_=math.huge});mm.stage='Dosing';for _=1,5 do assert(mm:Voice(p,2)==nil) end;assert(not mm.voiceSum,'he counts before the samples')
  mm.stage='Filter4';mm._Prowl=function()return true end;mm._InHall=function()return true end
  assert(mm:Voice(p,2)==nil and mm:Voice(p,2)=='Came' and mm:Voice(p,2)==nil,'two shouts bring him, once')
  local V=require(game.ReplicatedStorage.Game.Shared.Utilities.F3Voice);V.Reset();V.Usual=.03
  local n=0;for _=1,60 do n=math.max(n,V.Judge(.05,1/30)) end;assert(n==0,'ordinary talking is loud')
  for _=1,20 do n=math.max(n,V.Judge(.12,1/30)) end;assert(n==1,'loud talking: '..n);for _=1,20 do n=math.max(n,V.Judge(.3,1/30)) end;assert(n==2,'shouting: '..n);V.Reset()
 end)end)
 test('He looks round in quick snaps, not like a turntable',function()catchFixture(1,function(k)
  local mm=k.mm;mm._Graced=function()return true end;mm:_Enter('Search',{repath=0,giveUp=os.clock()+60});mm.huntStart=os.clock();mm.data.pauseUntil=os.clock()+5
  local y0=mm.yaw;for _=1,4 do mm:_HuntStep(.05,{}) end;assert(math.abs(mm.yaw-y0)>.6,'slow: '..math.abs(mm.yaw-y0))
  -- (R80: the look itself is put past its time, so a slow frame cannot skip one)
  mm.data.pauseUntil=os.clock()+5;mm.data.looks.at=os.clock()-2;local i=mm.data.looks.i;local y1=mm.yaw
  if i==1 then for _=1,4 do mm:_HuntStep(.05,{}) end;assert(math.abs(mm.yaw-y1)>.6 and (mm.yaw-y1)*(y1-y0)<0,'he does not look the other way') end
 end)end)
 -- (R80) walking off, he still notices whoever stands in the open; all four count, and somebody tucked away does not
 test('Walking away, he turns on whoever stands up and looks at him',function()catchFixture(4,function(k)
  local mm=k.mm;mm._Graced=function()return false end
  mm._Clear=function()return true end;mm._MoveTo=function()return 'ok' end;mm._Watched=function()return true end
  local at=mm.pos or mm:_W(Vector3.new(0,-292,-100));mm.pos=at;mm.yaw=0 -- (he faces -Z)
  local function person(i,z,look,vel)return {p=k.people[i],pos=at+Vector3.new(i,3,z),head=at+Vector3.new(i,4.5,z),look=Vector3.new(0,0,look),vel=vel or Vector3.zero} end
  local function leave()mm:_Enter('Search',{repath=0});mm.data.leaving=at+Vector3.new(0,0,-60);mm.data.leftAt=os.clock()-2;mm.data.unseen=0;mm.noReach=nil end
  local function after(crew,sec)for i=1,math.floor(sec/.2) do mm:_HuntStep(.2,crew);if mm.state=='Hunt' then return i*.2 end end;return nil end
  leave();local t=after({person(4,20,-1)},4);assert(t and t<=1.4 and mm.data.target==k.people[4],'looked at from behind, he does not turn: '..tostring(t))
  assert(mm.data.holdUntil>os.clock(),'no moment in which he turns round')
  leave();t=after({person(1,20,1),person(2,-25,1)},4);assert(t and t<=.5 and mm.data.target==k.people[2],'he walks past somebody in front of him')
  leave();assert(after({},3)==nil,'he turned on nobody')
  leave();t=after({person(3,40,1)},1.5);assert(not t,'he has eyes in his back')
  mm:_Enter('Hidden',{until_=math.huge})
 end)end)
 test('He is gone once the whole crew is in the lift, not before',function()catchFixture(4,function(k)
  local mm=k.mm;mm._Graced=function()return false end;mm:Retire();assert(mm:Final())
  local function put(i,v)local c=k.people[i].Character;c.PrimaryPart.Position=mm:_W(v);c.Head.Position=mm:_W(v)+Vector3.new(0,1.5,0) end
  for i=1,3 do put(i,Vector3.new(i-2,-277,-2)) end;put(4,Vector3.new(0,-289,-90))
  mm._HuntStep=function()end
  mm:Step(.2);assert(not mm.boardAt and mm.state=='Search','he left with one of you still out there')
  put(4,Vector3.new(2,-277,-1));local was=mm.pos;mm:Step(.2);assert(mm.boardAt,'he does not see that you are all in');mm.boardAt-=2;mm:Step(.2)
  assert((mm.pos-was).Magnitude<14,'he goes somewhere else to vanish')
  assert(mm.state=='Hidden' and k.m:GetAttribute('MF3VanishAt'),'he is still there')
  mm.data.until_=0;mm:Step(.2);assert(mm.state=='Hidden','he came back with everybody in')
  put(2,Vector3.new(0,-289,-90));mm:Step(.2);mm.outFor=0;mm:Step(.2);assert(mm.state=='Hunt' and k.m:GetAttribute('MF3FormAt'),'one stepped out again and he is not back: '..mm.state)
  assert(mm.data.holdUntil>os.clock()+.7,'no moment to get back in')
 end)end)
 -- (R81)
 test('One step out of the lift brings him back, further from it than you are',function()catchFixture(4,function(k)
  local mm=k.mm;mm._Graced=function()return false end;mm:Retire();assert(mm:Final())
  local function put(i,v)local c=k.people[i].Character;c.PrimaryPart.Position=mm:_W(v);c.Head.Position=mm:_W(v)+Vector3.new(0,1.5,0) end
  for i=1,4 do put(i,Vector3.new(i-2.5,-277,-2)) end
  mm._HuntStep=function()end;mm:Step(.2);mm.boardAt-=2;mm:Step(.2);assert(mm.state=='Hidden' and mm.banished,'he did not go')
  mm.data.until_=0;mm:Step(.2);assert(mm.state=='Hidden' and not mm.outAt,'he came back with everybody in')
  put(3,Vector3.new(0,-277,-16));mm:Step(.2);assert(mm.state=='Hidden' and mm.outAt,'on the very same beat');mm.outFor=0;mm:Step(.2);assert(mm.state=='Hunt','he did not come back')
  assert(#mm:_Crew()==1,'near the lift he cannot see you')
  local dock=mm._dock.Position;local me=k.people[3].Character.PrimaryPart.Position
  assert((mm.pos-dock).Magnitude>(me-dock).Magnitude,'he stands between them and the lift')
 end)end)
 test('A scare turns real only when it may, and never twice close together',function()catchFixture(4,function(k)
  local mm=k.mm;mm._Graced=function()return false end;mm.stage='Beds';mm.labAt=nil;mm.forceAt=nil
  local function put(i,v)local c=k.people[i].Character;c.PrimaryPart.Position=mm:_W(v);c.Head.Position=mm:_W(v)+Vector3.new(0,1.5,0) end
  for i=1,4 do put(i,Vector3.new(-90+i*4,-289,-150)) end
  mm:_Enter('Hidden',{until_=math.huge});mm.reals=nil;mm.realNext=nil
  mm.stage='Dosing';assert(not mm:Real(k.people[1]),'before there is anywhere to hide');mm.stage='Beds'
  assert(mm:Real(k.people[1]),'he did not come');assert(mm.state=='Hunt' and mm.data.target==k.people[1])
  for i=1,4 do assert((mm.pos-k.people[i].Character.PrimaryPart.Position).Magnitude>14,'he appeared on top of somebody') end
  assert(not mm:Real(k.people[2]),'twice at once')
  mm:_Enter('Hidden',{until_=math.huge});assert(not mm:Real(k.people[2]),'again right away')
  mm.realNext=0;mm.reals=3;assert(not mm:Real(k.people[2]),'more than three in a run')
 end)end)
 test('After the samples he comes even if everybody has run out of the lab',function()catchFixture(4,function(k)
  local mm=k.mm;mm._Graced=function()return false end
  local function put(i,v)local c=k.people[i].Character;c.PrimaryPart.Position=mm:_W(v);c.Head.Position=mm:_W(v)+Vector3.new(0,1.5,0) end
  for i=1,4 do put(i,Vector3.new(-90+i*4,-289,-150)) end
  mm:_Enter('Hidden',{until_=math.huge});mm.downUntil=nil;mm:OnStage('Beds');assert(mm.labAt>os.clock()+.9,'no wait');mm.labAt=os.clock();mm._HuntStep=function()end
  mm:Step(.2);assert(mm.state=='Search' and k.m:GetAttribute('MF3LabAt'),'he never came: '..mm.state)
 end)end)
 test('He listens at a locker he has worked out, keeps off its doors, and never opens it unless he saw',function()catchFixture(2,function(k)
  local mm=k.mm;local at=mm:_W(Vector3.new(-50,-292,-150));mm.pos=at
  local function part(p)local x=Instance.new('Part');x.Anchored=true;x.CanCollide=false;x.Position=p;x.Parent=k.m;return x end
  local s={id='test',door=part(at+Vector3.new(0,3,-20)),seat=part(at+Vector3.new(0,3,-22)),who=k.people[1],out=function()end}
  for i=1,3 do mm.huntStart=i;mm:_Learn(s);mm:_Learn(s) end
  assert(mm.used.test.n==3,'one hunt counts once');assert(mm:_Suspect()==mm.used.test,'he has not worked it out')
  mm.used.test.n=1;assert(mm:_Suspect()==nil,'he knows after one time')
  mm.used.test.n=3
  local opened=nil;mm._ClosetCatch=function(_,c)opened=c.p end;mm._Ground=function(_,p)return p end;mm._MoveTo=function()mm.pos=mm.goal return 'ok' end
  mm:_Enter('Search',{repath=0});mm.goal=s.door.Position+s.seat.CFrame.LookVector*4.4-Vector3.new(0,2.5,0)
  k.people[1]:SetAttribute('EHHiding','test')
  mm.data.check={u=mm.used.test,at=os.clock()}
  mm:_CheckStep(.2);assert(mm.data.check.there,'he does not get there');mm.data.check.there-=3;mm:_CheckStep(.2)
  assert(opened==nil and mm.data.check==nil,'he opened a locker he had not seen anybody get into')
   mm.floor._hideSpots={s};local q=mm:_KeepOut(s.door.Position+s.seat.CFrame.LookVector*1);assert((q-s.door.Position).Magnitude>4.2,'he stands in the doors');mm.closet={s=s};assert(mm:_KeepOut(s.door.Position)==s.door.Position,'he cannot get to the one he saw');mm.closet=nil;k.people[1]:SetAttribute('EHHiding',nil)
 end)end)
 test('In the last stretch the lift is safe',function()catchFixture(1,function(k)
  local mm=k.mm;mm:Retire();assert(mm:Final());local r=k.people[1].Character.PrimaryPart
  mm._Graced=function()return false end
  r.Position=mm:_W(Vector3.new(0,-277,-2));k.people[1].Character.Head.Position=r.Position+Vector3.new(0,1.5,0)
  assert(#mm:_Crew()==0,'he can take somebody out of the lift')
  mm.final=false;assert(#mm:_Crew()==1,'only the last stretch has that rule')
 end)end)
 test('No roof crawl in a run (R78), and after one he always runs',function()catchFixture(1,function(k)
  assert(k.mm.crawled,'the roof crawl is still on');k.mm.crawled=false -- (the old way in still works when it is asked for)
  k.mm.stage='Filter4';k.mm:_StartTelegraph();assert(k.mm.state=='Telegraph' and k.m:GetAttribute('MF3Gait')=='Crawl','the first is not the crawl')
  k.mm:_Enter('Hidden',{until_=math.huge});k.mm:_StartTelegraph();assert(k.mm.state=='Hunt' and k.m:GetAttribute('MF3Gait')=='Run','the second is not the run: '..k.mm.state)
 end)end)
 -- (R60 A8) the floor ends in the middle of a catch
 test('A catch at the very end still lands before the lift opens',function()catchFixture(2,function(k)
  local a=k.people[1];local f=k.f;local done=0
  f:Debug('Stage=Bypass');f._context.CompleteObjective=function()done+=1;return true end
  k.mm:_Enter('Hunt',{repath=0});k.mm:_Kill(a)
  f:_SetStage('Lift');assert(k.mm.state=='Kill','the catch was cut short')
  f._paid=os.clock()-20;f:_Step(.2);assert(done==0,'the lift opened during a catch')
  task.wait(3.85)
  assert(a:GetAttribute('EHLifeState')=='Downed','caught player is '..tostring(a:GetAttribute('EHLifeState')))
  assert(k.mm.state=='Hidden' or k.mm.final,'he went back to an ordinary hunt: '..k.mm.state) -- (R78: he comes back and looks)
  f:_Step(.2);assert(done==1,'the lift never opened')
 end)end)
 test('A catch that ends after the floor stopped hurts nobody',function()catchFixture(2,function(k)
  local a=k.people[1];k.mm:_Enter('Hunt',{repath=0});k.mm:_Kill(a);k.mm.stopped=true;task.wait(3.85)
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
 return {results=results}
end
return Checks
