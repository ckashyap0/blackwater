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
 local function fixture(fn)
  local m=template():Clone();m.Parent=workspace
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
  'DosingLure1','DosingLure2','DosingLampSwitch','L3TalkBarrier','ChamberZone','CamPayA','CamPayB','BoothBulb','BoothPuddle'} -- (Dec 17) MartyArrival dropped: no Marty talk on Floor 3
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
  -- (Dec 17) no Marty talk on Floor 3: the arrival passage opens on its own and still stamps MetMartyAt
  f._activeAt-=60;f:_Step(.2);assert(f._stage=='Dosing' and not Refs.Find(m,'L3TalkBarrier').CanCollide,'arrival did not open on its own')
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
  -- (R45) the film over the valve blocks it; the far work lamp draws it off
  local r=f:_ReachIn('Dosing');assert(r,'no dosing reach')
  f._water:SetHead(r.id,Config.Light.DosingCover);assert(f:_DosingCovered(),'film at cover length does not cover the valve')
  local okV,whyV=use(defs,'BW3DosingValve');assert(not okV and whyV=='BlackWater','valve turned under the film')
  f:_Publish();assert(m:GetAttribute('TaskTarget')=='DosingLampSwitch','objective does not point at the lamp switch')
  assert(use(defs,'BW3DosingLamp'));assert(Refs.Find(m,'DosingLure2'):GetAttribute('Lit')==true,'work lamp did not light')
  f._water:SetHead(r.id,0);assert(not f:_DosingCovered())
  -- (Dec 11 tasks) StepHold: three turns; a turn while the needle is in the red kicks back and costs one
  local dv=f._stepJobs.BW3DosingValve
  assert(use(defs,'BW3DosingValve') and dv.step==1,'first valve turn')
  local okK,whyK=use(defs,'BW3DosingValve');assert(not okK and whyK=='TooSoon','a turn in the red was accepted')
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
 test('Marty stays hidden through arrival and holds still during a camera cut',function()fixture(function(f)
  local mm=f._marty;assert(mm,'no Marty')
  for _=1,20 do f:_Step(.2) end;assert(mm.state=='Hidden','Marty showed during arrival: '..tostring(mm.state))
  f._cutUntil=os.clock()+5;mm:Force('Hunt');local pos=mm.pos;mm:Step(.2);assert(mm.pos==pos,'Marty moved during a cut')
 end)end)
 return {results=results}
end
return Checks
