--!nonstrict
-- Development checks for Level 3 (Dec 5 rebuild: the chemical plant). Studio only; run with Workspace.RunDevChecks = true.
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
  'Breaker1','Breaker2','Breaker3','Breaker4','TankValve1','TankValve2','TankValve3','PitPump1','PitPump2','PitPump3'}
  for i=1,3 do table.insert(names,'SampleTap'..i) end
  for i=1,6 do table.insert(names,'BedStand'..i) end
  for _,n in names do assert(Refs.Find(m,n),'Missing Ref: '..n) end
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
 test('Nine jobs run in order and the lift completes the floor exactly once',function()fixture(function(f,defs,m,count,enabled,work)
  assert(f._stage=='Arrival')
  f._activeAt-=60;f:_Step(.2);assert(f._stage=='Dosing','arrival never opened dosing')
  assert(enabled.BW3DosingValve==true and not enabled.BW3F4Wheel)
  assert(use(defs,'BW3DosingValve'));assert(f._stage=='Samples')
  assert(not use(defs,'BW3Analyse'),'analyser ran without samples')
  for i=1,3 do assert(use(defs,'BW3Tap'..i)) end
  assert(not use(defs,'BW3Tap1'),'a tap was taken twice')
  assert(use(defs,'BW3Analyse'));f._analyse.progress=100;f:_Step(.2);assert(f._stage=='Beds')
  local order=f._order;assert(#order==5 and not table.find(order,4))
  local ok,why=use(defs,'BW3Bed'..order[2]);assert(not ok and why=='WrongBed','out-of-order bed was accepted')
  for _,i in order do assert(use(defs,'BW3Bed'..i)) end
  assert(f._stage=='Filter4');assert(use(defs,'BW3F4Wheel'));assert(f._stage=='Power' and m:GetAttribute('HallPower')==0,'filter 4 did not trip the hall')
  for i=1,4 do assert(use(defs,'BW3Breaker'..i)) end
  assert(f._stage=='Vent' and m:GetAttribute('HallPower')==1,'hall power did not come back')
  assert(use(defs,'BW3FanPrime'));assert(f._stage=='Tanks' and m:GetAttribute('ExtractFanAt'))
  for i=1,3 do assert(use(defs,'BW3TankValve'..i)) end
  assert(f._stage=='Pumps')
  local okP,whyP=use(defs,'BW3PitPump2');assert(not okP,'pump 2 started before pump 1')
  for i=1,3 do assert(use(defs,'BW3PitPump'..i)) end
  assert(f._stage=='Bypass')
  local ok2,why2=use(defs,'BW3BypassWheel');assert(not ok2 and why2=='NeedKey','wheel turned without the key')
  Refs.Get(m,'BypassStand'):SetAttribute('EHInstalledItem',Config.KeyItemId)
  assert(defs.BW3BypassWheel.rate()==0,'wheel turns with no header pressure')
  work.BW3Header=defs.BW3Header.work;assert(defs.BW3BypassWheel.rate()==1)
  assert(use(defs,'BW3BypassWheel'));assert(f._stage=='Lift' and count()==1)
  f:_Step(.2);assert(count()==1,'objective completed twice')
 end)end)
 test('A solo header latches once it reaches wheel pressure',function()fixture(function(f,defs,m,count,enabled,work)
  f:Debug('Stage=Bypass');assert(f._stage=='Bypass')
  work.BW3Header=defs.BW3Header.work;f:_Step(.2);assert(f._latched)
  work.BW3Header=0;assert(defs.BW3BypassWheel.rate()==1,'latched header lost pressure')
 end)end)
 test('Marty stays hidden through arrival and holds still during a camera cut',function()fixture(function(f)
  local mm=f._marty;assert(mm,'no Marty')
  for _=1,20 do f:_Step(.2) end;assert(mm.state=='Hidden','Marty showed during arrival: '..tostring(mm.state))
  f._cutUntil=os.clock()+5;mm:Force('Hunt');local pos=mm.pos;mm:Step(.2);assert(mm.pos==pos,'Marty moved during a cut')
 end)end)
 return {results=results}
end
return Checks
