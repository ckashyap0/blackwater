--!nonstrict
-- LEVEL 3: FILTRATION (R43 rebuild on the shared set-piece systems). Design: vault Floors/Floor 3.md and
-- repo tasks/R43_active_redesign_plan.md.
--   1  Arrival  (R44) Marty waits by the lift (TalkSets L3A, portrait shown). Talking to him is the first
--               objective; the passage stays walled off (Ref L3TalkBarrier) until the talk is over. He sends the crew
--               to the dosing room and hands them to the intercom, then leaves the landing unseen.
--   2  Dosing   The light rule. A black film (Zone Dosing) lies asleep in the bund. When the crew comes close it
--               runs to the work lamp at the kerb (a lure, BWLure), sits on it and puts it out, then stays over the
--               drum valve, which will not turn under it. The WORK LAMP switch lights a second lamp at the far end
--               of the bund: the film runs there and the valve is free for a while.
--   3  Beds     The service board by the hall door lists the five running filters in a random order. Close
--               them in that order (each bed air-scours as it shuts). The wrong one makes every bed surge.
--   4  Filter4  Filter 4's console is dead. A cut shows it lift over its weir and the hall starts to flood
--               (Floors.RisingWater). Shut its hand wheel down in the pipe gallery. The gallery film is already on
--               the valve when the stage starts; the SUMP LAMP switch by the stairs draws it off. If the flood gets too
--               high the crew is pushed back to the passage (Floors.PushBack) and the water drops a stage.
--   5  Bypass   THE SPLIT-UP. Marty is not at the hook any more: he briefs it over the box. The key carrier goes down the one-person hatch and cranks the bypass wheel (three
--               turns); it only moves while the crew keep the header pumped (a Pump job that drains). The
--               intercoms speak under each other's names. When it opens: the grey face at the booth glass.
--   6  Lift     A cut: the clean channel in the office turns black and the panel shows the town main is next.
--               The hall lights die from the far end toward the lift. Marty waits at the passage end.
-- Black water, the light rule and the fumes live in BlackWaterReach. Everything the clients show is published as
-- attributes (floor: stage, timestamps, pressure, Beat_*; player: EHL3*, EHRadio*).
-- Marty: moves between stands only while nobody can see him, never touches the water, hurts nobody.
local Config=require(game.ReplicatedStorage.Game.Shared.Config.Level3R44)
local Scope=require(game.ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local Refs=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
local Cinematic=require(game.ReplicatedStorage.Game.Shared.Utilities.Cinematic)
local BlackWater=require(script.Parent.BlackWaterReach)
local Beats=require(script.Parent.BeatRunner)
local Water=require(script.Parent.RisingWater)
local PushBack=require(script.Parent.PushBack)
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local function Ref(root,name)return Refs.Find(root,name)end
local function fx(name,fn)local ok,err=pcall(fn);if not ok then warn('[ElevatorHorror] Level 3 effect failed ('..name..'): '..tostring(err))end end
local Floor={};Floor.__index=Floor
local STAGES=Config.Stages
local H=Config.Holds
local W=Config.Work
function Floor.new(model,number)
 return setmetatable({Model=model,Number=number,_state='Inactive',_stage='Arrival',_inlets={},_inletCount=0,_turns=0,
  _valveShut=false,_order={},_orderIdx=1,_f4Shut=false,_greeted={},
  _said={},_queue=setmetatable({},{__mode='k'}),_scope=Scope.new(),_rng=Random.new(),_martyAt=nil},Floor)
end
function Floor:_Now()return workspace:GetServerTimeNow() end
function Floor:_Live()return self._state=='Active' and not self._context.IsSuspended() end
function Floor:_StageIndex()return table.find(STAGES,self._stage) or 1 end
function Floor:_Crew()
 local out={}
 for _,p in self._context.GetPlayers()do
  if typeof(p)=='Instance' and p:IsA('Player') and p:GetAttribute('EHLifeState')=='Alive' and p.Character and p.Character:FindFirstChild('HumanoidRootPart') then table.insert(out,p) end
 end
 return out
end
local function rootOf(p)return p.Character and p.Character:FindFirstChild('HumanoidRootPart')end
local function inside(zone,pos)
 if not zone or not pos then return false end
 local q=zone.CFrame:PointToObjectSpace(pos);local h=zone.Size/2
 return math.abs(q.X)<=h.X and math.abs(q.Y)<=h.Y and math.abs(q.Z)<=h.Z
end
function Floor:_Progress()self._progressAt=os.clock()end
function Floor:_Toast(player,text)
 if typeof(player)=='Instance' then player:SetAttribute('EHL3Toast',text);player:SetAttribute('EHL3ToastSerial',(player:GetAttribute('EHL3ToastSerial') or 0)+1) end
end
function Floor:_Work(id)
 local get=self._context.GetInteractionProgress
 if not get then return 0,1 end
 local p,w=get(id);return p or 0,w or 1
end
function Floor:_SetWork(id,v)local set=self._context.SetInteractionProgress;if set then set(id,v) end end
-- a beat that can play more than once (wrong valve, wrong bed)
function Floor:_Replay(name)if self._beats then self._beats:Reset({name});self._beats:Fire(name) end end
------------------------------------------------------------------ intercom lines
-- One line to one player: who (shown name), face (a user id for a headshot, 0 = none), kind
-- ('Marty' | 'Crew' | 'Old'). Lines to the same player never overlap: a second one waits its turn.
function Floor:_Line(player,who,face,kind,text,urgent)
 if self._state=='Stopped' or typeof(player)~='Instance' or not player.Parent then return end
 local t=os.clock();local free=self._queue[player] or 0
 local wait=urgent and 0 or math.max(0,free-t);local len=2.2+#text*.055
 self._queue[player]=math.max(free,t+wait+len+.4)
 local function show()
  if self._state=='Stopped' or not player.Parent then return end
  -- (R44) nobody but Marty talks over the grey face: other lines wait until it has gone
  local g=self.Model:GetAttribute('GreyFaceAt')
  if kind~='Marty' and g then
   local hushEnd=g+Config.Grey.Hold+Config.Grey.Dark+Config.Grey.Empty+.5
   local now=self:_Now()
   -- queue it again once the face has gone, so the held lines come one after another, not all at once
   if now>=g-.5 and now<hushEnd then task.delay(hushEnd-now,function()self:_Line(player,who,face,kind,text,urgent) end);return end
  end
  player:SetAttribute('EHRadioLine',text);player:SetAttribute('EHRadioWho',who);player:SetAttribute('EHRadioFace',face or 0)
  player:SetAttribute('EHRadioKind',kind);player:SetAttribute('EHRadioSeconds',len);player:SetAttribute('EHRadioAt',self:_Now())
 end
 task.delay(wait,show)
end
function Floor:_Say(targets,who,face,kind,text)for _,p in targets do self:_Line(p,who,face,kind,text) end end
-- Marty over the intercoms and PA (once per key). targets: nil = the whole crew
function Floor:_Marty(key,targets,urgent)
 if self._said[key] or self._state=='Stopped' then return end
 local entry=Config.Marty[key];if not entry then return end
 self._said[key]=true
 self.Model:SetAttribute('MartyLine',key);self.Model:SetAttribute('MartyLineAt',self:_Now())
 for _,p in targets or self:_Crew()do self:_Line(p,'Marty',0,'Marty',entry.text,urgent) end
end
function Floor:_Hint(key)
 local text=Config.Hints[key];if not text then return end
 self:_Say(self:_Crew(),'Marty',0,'Marty',text)
end
function Floor:_Knock(refName)
 self.Model:SetAttribute('KnockRef',refName);self.Model:SetAttribute('KnockAt',self:_Now())
end
------------------------------------------------------------------ the key and who is sent
function Floor:_KeyState()
 local key=Ref(self.Model,'BypassKey');local stand=Ref(self.Model,'WheelStand')
 local installed=stand and stand:GetAttribute('EHInstalledItem')==Config.KeyItemId
 local state=key and key:GetAttribute('EHItemState') or 'AtSpawn'
 local carrier=nil
 for _,p in self._context.GetPlayers()do if typeof(p)=='Instance' and p:GetAttribute('EHCarriedItem')==Config.KeyItemId then carrier=p;break end end
 return installed,state,carrier,key
end
function Floor:_Sent()
 local id=self.Model:GetAttribute('SentUserId')
 return id and Players:GetPlayerByUserId(id) or nil
end
function Floor:_SetSent(player)
 local id=player and player.UserId or nil
 if self.Model:GetAttribute('SentUserId')==id then return end
 self.Model:SetAttribute('SentUserId',id)
 for _,p in self._context.GetPlayers()do if typeof(p)=='Instance' then p:SetAttribute('EHL3Sent',p==player and true or nil) end end
end
------------------------------------------------------------------ publish
function Floor:_Pressure()
 if not self._header then return 0 end
 return self._header.progress
end
function Floor:_Publish()
 local m=self.Model;local active=self._state=='Active'
 local T=Config.Text
 local text,sentText,targets='','',{}
 if self._stage=='Arrival' then text=T.Arrival;targets={'L3ArrivalStand'}
 elseif self._stage=='Dosing' then
  local covered=self:_DosingCovered()
  text=covered and T.DosingFilm or T.Dosing;targets={'BundValve'}
  if covered then table.insert(targets,'DosingLampSwitch') end
 elseif self._stage=='Beds' then
  text=string.format(T.Beds,self._orderIdx-1);targets={'ServiceBoard'}
  local nxt=self._order[self._orderIdx];if nxt then table.insert(targets,'FilterConsole'..nxt) end
 elseif self._stage=='Filter4' then
  local stalled=self:_F4Stalled()
  text=stalled and T.Filter4Film or T.Filter4;targets={'F4HandWheel'}
  if stalled then table.insert(targets,'SumpLampSwitch') end
 elseif self._stage=='Bypass' then
  local installed,state,carrier=self:_KeyState()
  local h=self._header
  local solo=#self:_Crew()<=1
  if solo and not installed and not (h and h.latched) then
   -- (R44) a crew of one pumps the header first; the objective says so
   text=string.format(T.SoloPump,math.floor(h and h.progress or 0));sentText=text;targets={'HeaderConsole','BypassKey'}
  elseif not installed and not carrier then
   text=state=='Dropped' and T.KeyDropped or T.KeyOnHook;sentText=text;targets={'BypassKey'}
  else
   if not h or h.progress<=0 then text=T.CrewStart
   elseif h.near or h.latched then text=string.format(T.CrewHold,math.floor(h.progress))
   else text=string.format(T.CrewAway,math.floor(h.progress)) end
   if not installed then sentText=self._occupant and T.SentKey or T.SentAbove
   else sentText=string.format(T.SentWheel,self._turns) end
   targets={'HeaderConsole',installed and 'BypassWheel' or (self._occupant and 'WheelStand' or 'ChamberHatch')}
  end
 else text=T.Lift;sentText=T.Lift;targets={'ControlBox'} end
 if self._state=='Completed' then text=T.Lift;sentText=T.Lift;targets={'ControlBox'} end
 local enable=self._context.SetInteractionEnabled
 if enable then
  local st=self._stage
  enable('BW3BundValve',active and st=='Dosing' and not self._valveShut)
  enable('BW3DosingLamp',active and st=='Dosing' and not self._valveShut and not self:_LureLit('DosingLure2'))
  enable('BW3SumpLamp',active and st=='Filter4' and not self._f4Shut and not self:_LureLit('SumpLure'))
  for _,i in Config.Beds.Running do enable('BW3Bed'..i,active and st=='Beds' and not self._inlets[i]) end
  enable('BW3F4Wheel',active and st=='Filter4' and not self._f4Shut)
  enable('BW3Header',active and st=='Bypass')
  enable('BW3Wheel',active and st=='Bypass' and self._turns<Config.Wheel.Turns)
  enable('BW3HatchDown',(active or self._state=='Completed') and (st=='Bypass' or st=='Lift') and not self._occupant)
  enable('BW3HatchUp',self._occupant~=nil and not self._greyRunning)
  enable(Config.KeyItemId,active and st=='Bypass')
 end
 m:SetAttribute('TaskText',text);m:SetAttribute('TaskTextSent',sentText~='' and sentText or text)
 m:SetAttribute('TaskTargets',table.concat(targets,','));m:SetAttribute('TaskTarget',targets[1] or '')
 m:SetAttribute('TaskCount',#STAGES);m:SetAttribute('TaskIndex',self:_StageIndex())
 m:SetAttribute('TaskActive',active or self._state=='Completed');m:SetAttribute('Stage',self._stage)
 m:SetAttribute('InletsClosed',self._inletCount);m:SetAttribute('WheelTurns',self._turns)
 m:SetAttribute('TaskRevision',(m:GetAttribute('TaskRevision') or 0)+1)
end
function Floor:_SetStage(stage)
 if self._stage==stage then return end
 self._stage=stage;self:_Progress();self._lastHint=nil
 local m=self.Model;m:SetAttribute('Stage'..stage..'At',self:_Now())
 if stage=='Dosing' then
  task.delay(Config.Arrival.FirstLine,function()if self._state~='Stopped' then self:_Marty('M1') end end)
 elseif stage=='Filter4' then self:_StartFlood()
 elseif stage=='Bypass' then
  -- a quiet beat after the drain; then the brief (unless someone already has the key)
  task.delay(Config.Arrival.QuietAfterDrain,function()
   if self._state=='Stopped' or self._stage~='Bypass' then return end
   local installed,_,carrier=self:_KeyState()
   if not installed and not carrier then self:_Marty('D1') end
  end)
 elseif stage=='Lift' then
  -- every bed and the gallery rest further out for the walk back
  self._water:SetRestWhere(function(r)return r.folder:GetAttribute('Bed')~=nil end,Config.Light.LiftRestBed)
  self._water:SetRestWhere(function(r)return r.folder:GetAttribute('Zone')=='Gallery' end,Config.Light.LiftRestGallery)
 end
 if self._context.SetStatus then self._context.SetStatus(stage=='Lift' and 'GO DOWN' or 'LEVEL 3') end
 self:_Publish()
end
------------------------------------------------------------------ 1 arrival
-- the talk at the landing is over for someone (or there is no Marty): open the passage
function Floor:_ArrivalStep()
 if self._stage~='Arrival' then return end
 local done=self._marty==nil
 if not done then
  local okT,Talk=pcall(require,game.ReplicatedStorage.Game.Shared.Utilities.MartyTalk)
  for _,p in Players:GetPlayers()do
   local at,set=p:GetAttribute('EHMartyTalkAt'),p:GetAttribute('EHMartyTalkSet')
   if p:GetAttribute('EHMartyTalkedL3A') and (type(set)~='string' or set:sub(1,3)~='L3A' or type(at)~='number' or not okT or self:_Now()>=at+Talk.Duration(set)) then done=true end
  end
 end
 if not done then return end
 self:_OpenPassage()
end
function Floor:_OpenPassage()
 local b=Ref(self.Model,'L3TalkBarrier');if b then b.CanCollide=false end
 self.Model:SetAttribute('MetMartyAt',self:_Now())
 for _,p in self:_Crew()do self._greeted[p]=true end
 self:_SetStage('Dosing')
end
------------------------------------------------------------------ 2 dosing: the light rule
function Floor:_ReachIn(zone)
 if not self._water then return nil end
 for _,r in self._water._reaches do if r.folder:GetAttribute('Zone')==zone then return r end end
end
function Floor:_LureLit(name)local l=Ref(self.Model,name);return l~=nil and l:GetAttribute('Lit')==true end
function Floor:_DosingCovered()
 local r=self:_ReachIn('Dosing');local valve=Ref(self.Model,'BundValve')
 return r~=nil and valve~=nil and self._water:Covers(r,valve.Position,Config.Light.Cover)
end
-- the crew comes up to the bund: the film wakes and goes for the work lamp
function Floor:_DosingStep()
 if self._stage~='Dosing' then return end
 local r=self:_ReachIn('Dosing');local lamp=Ref(self.Model,'DosingLure1')
 if r and lamp and r.folder:GetAttribute('Asleep') then
  for _,p in self:_Crew()do
   local root=rootOf(p)
   if root and (root.Position-lamp.Position).Magnitude<=24 then self._water:Wake(r.id);self.Model:SetAttribute('DosingWokeAt',self:_Now());break end
  end
 end
end
function Floor:_LureOut(lamp)
 if self._state=='Stopped' then return end
 local ref=lamp:GetAttribute('Ref')
 self.Model:SetAttribute('LureOut_'..tostring(ref),self:_Now())
 if ref=='DosingLure1' then
  -- after the lesson the film stays over the valve
  local r=self:_ReachIn('Dosing');if r then self._water:SetRest(r.id,Config.Light.DosingCover) end
 end
 self:_Publish()
end
function Floor:_ShutBundValve()
 if self._valveShut then return end
 self._valveShut=true;self:_Progress()
 self.Model:SetAttribute('BundValveShutAt',self:_Now())
 self:_Marty('B1')
 self:_SetStage('Beds')
end
------------------------------------------------------------------ 3 beds
function Floor:_WriteBoard()
 local board=Ref(self.Model,'ServiceBoard');local label=board and board:FindFirstChild('Label',true)
 if not label then return end
 local th={'1st','2nd','3rd','4th','5th'}
 local lines={'<b>FILTERS - SHUTDOWN ORDER</b>',''}
 for k,i in self._order do table.insert(lines,th[k]..'   Filter '..i) end
 table.insert(lines,'');table.insert(lines,'F4 OUT OF SERVICE. DO NOT TOUCH.')
 label.Text=table.concat(lines,'\n')
end
function Floor:_CloseBed(i,player)
 if self._inlets[i] then return end
 if self._order[self._orderIdx]~=i then
  -- the wrong filter: every bed surges and the black water lunges up the drains for a while
  self:_Replay('BedSurge')
  self:_Toast(player,Config.Text.WrongBed)
  local surge=Config.Beds.Surge
  for b=1,6 do local r=self._water:Get(b);if r then self._water:SetRest(b,r.rest+surge) end end
  task.delay(Config.Beds.SurgeSeconds,function()
   if self._state=='Stopped' then return end
   for b=1,6 do local r=self._water:Get(b);if r then self._water:SetRest(b,math.max(0,r.rest-surge)) end end
  end)
  return
 end
 self._inlets[i]=true;self._inletCount+=1;self._orderIdx+=1;self:_Progress()
 self.Model:SetAttribute('Inlet'..i..'ClosedAt',self:_Now())
 self._water:SetRest(i,Config.Light.InletRest)
 fx('console',function()
  local m=self.Model
  local lever=Ref(m,'ConsoleLever'..i);local model=lever and lever.Parent
  if model and model:IsA('Model') then model:PivotTo(model:GetPivot()*CFrame.Angles(math.rad(-56),0,0)) end
  local pilot=Ref(m,'ConsolePilot'..i)
  if pilot then pilot.Color=Color3.fromRGB(255,60,50);local li=pilot:FindFirstChildWhichIsA('Light');if li then li.Color=pilot.Color end end
 end)
 if self._inletCount>=#Config.Beds.Running then self:_SetStage('Filter4') else self:_Publish() end
end
------------------------------------------------------------------ 4 filter 4 and the flood
function Floor:_StartFlood()
 local m=self.Model
 fx('console4',function()
  local c=Ref(m,'FilterConsole4');local label=c and c.Parent and c.Parent:FindFirstChild('Label',true)
  for _,d in m:GetDescendants() do
   if d:IsA('TextLabel') and d.Text:find('FILTER 4') and d.Parent and d.Parent:IsA('SurfaceGui') and d:FindFirstAncestor('FilterConsole4') then d.Text='FILTER 4  NO POWER';d.TextColor3=Color3.fromRGB(220,80,60) end
  end
 end)
 self._beats:Fire('Filter4Surge')
 -- (R44) the gallery film is already sitting on the hand wheel when the stage starts
 local g=self:_ReachIn('Gallery')
 if g then self._galleryRest=self._galleryRest or g.rest;self._water:SetRest(g.id,Config.Light.GalleryCover);self._water:SetHead(g.id,Config.Light.GalleryCover) end
 task.delay(Cinematic.LEAD+5.5,function()if self._state~='Stopped' then self:_Marty('E1') end end)
 if self._flood then
  self._floodStage=2;self._flood:ToStage(2,Config.Flood.FirstSeconds)
  self._floodNext=os.clock()+Config.Flood.FirstSeconds+Config.Flood.StageSeconds
 end
end
function Floor:_FloodStep()
 local f=self._flood;if not f or self._stage~='Filter4' or self._f4Shut then return end
 if self._floodNext and os.clock()>=self._floodNext and not self._pushing then
  self._floodStage=math.min((self._floodStage or 1)+1,#f.Stages)
  f:ToStage(self._floodStage,Config.Flood.StageSeconds*.8)
  self._floodNext=os.clock()+Config.Flood.StageSeconds
 end
end
function Floor:_FloodFailed()
 if self._state=='Stopped' or self._pushing or self._f4Shut then return end
 self._pushing=true
 local cp=Ref(self.Model,'L3Checkpoint')
 PushBack.Run(self:_Crew(),cp,{onMoved=function()
  if self._state=='Stopped' then return end
  self._said.E2=nil;self:_Marty('E2')
  self._floodStage=Config.Flood.DropTo
  self._flood:ToStage(self._floodStage,3)
  self._floodNext=os.clock()+Config.Flood.StageSeconds
  self._pushing=false
 end})
end
-- the black water on the gallery floor sits on the Filter 4 valve unless something draws it away
function Floor:_F4Stalled()
 local wheel=Ref(self.Model,'F4HandWheel');local r=self:_ReachIn('Gallery')
 return wheel~=nil and r~=nil and self._water:Covers(r,wheel.Position,Config.Flood.StallDistance)
end
function Floor:_ShutF4()
 if self._f4Shut then return end
 self._f4Shut=true;self:_Progress()
 self.Model:SetAttribute('F4ShutAt',self:_Now())
 if self._flood then self._flood:ToStage(1,Config.Flood.DrainSeconds) end
 local g=self:_ReachIn('Gallery');if g and self._galleryRest then self._water:SetRest(g.id,self._galleryRest) end
 local sump=Ref(self.Model,'SumpLure');if sump then BlackWater.SetLure(sump,false) end
 self:_Marty('E3')
 task.delay(4,function()if self._state~='Stopped' then self:_SetStage('Bypass') end end)
end
------------------------------------------------------------------ 5 bypass
function Floor:_HeaderStep(dt)
 if self._stage~='Bypass' then return end
 local p,w=self:_Work('BW3Header')
 local h=self._header or {progress=0,near=false,latched=false,last=0}
 self._header=h
 local before=math.floor(h.progress)
 local pct=math.clamp(p/w*100,0,100)
 -- a crew of one: once the header reaches what the wheel needs it stays there
 if not h.latched and #self:_Crew()<=1 and pct>=Config.Header.WheelNeeds then h.latched=true;self.Model:SetAttribute('HeaderLatched',true) end
 if h.latched and p<w then self:_SetWork('BW3Header',w);pct=100 end
 h.near=pct>h.progress+.05 or (h.near and pct>=h.progress-.01 and os.clock()-h.last<1.3)
 if pct>h.progress+.05 then h.last=os.clock() end
 h.progress=pct
 local m=self.Model
 if pct>0 and not m:GetAttribute('HeaderStartedAt') then m:SetAttribute('HeaderStartedAt',self:_Now()) end
 m:SetAttribute('HeaderPressure',math.floor(pct*10)/10);m:SetAttribute('HeaderHeld',h.near or h.latched==true)
 if math.floor(pct)~=before then self:_Publish() end
end
function Floor:_WheelStep()
 if self._stage~='Bypass' then return end
 local p=self:_Work('BW3Wheel')
 local turns=math.floor(p+1e-4)
 while self._turns<math.min(turns,Config.Wheel.Turns) do self:_TurnWheel(self._occupant or self:_Sent()) end
end
function Floor:_TurnWheel(player)
 self._turns+=1;self:_Progress()
 local m=self.Model;local t=self:_Now()
 m:SetAttribute('WheelTurn'..self._turns..'At',t)
 if self._turns==2 then
  m:SetAttribute('ChamberLampOffAt',t+1.2);m:SetAttribute('HB3OffAt',t+1.2)
  -- (R44) the one time it breaks the rule: the chamber film comes for the wheel with no light to chase,
  -- and stops short of whoever is on it
  fx('chamberFilm',function()
   local r=self:_ReachIn('Chamber');local who=player and rootOf(player)
   if r and who then
    local sNear=BlackWater.Closest(r,who.Position-Vector3.new(0,3,0),0,r.max)
    if sNear then self._water:SetRestSpeed(r.id,math.max(r.rest,sNear-Config.Light.ChamberShort),1.6);m:SetAttribute('ChamberCreepAt',t) end
   end
  end)
  fx('lamps',function()
   task.delay(1.2,function()
    for _,n in {'ChamberLamp','HB3'} do
     local lamp=Ref(m,n);local li=lamp and lamp:FindFirstChildWhichIsA('Light');if li then li.Enabled=false end
     if lamp then lamp.Material=Enum.Material.Glass;lamp.Color=Color3.fromRGB(70,64,54) end
    end
   end)
  end)
 end
 if self._turns>=Config.Wheel.Turns and player then
  m:SetAttribute('BypassOpenAt',t);m:SetAttribute('GreyFaceAt',t+Config.Grey.Delay)
  self._greyRunning=true;self._greyFor=player
  task.delay(Config.Grey.Delay+Config.Grey.LineAt,function()if self._state~='Stopped' and player.Parent then self:_Marty('F1',{player},true) end end)
  task.delay(Config.Grey.Delay+Config.Grey.End,function()
   if self._state=='Stopped' then return end
   self._greyRunning=false;self._greyDoneAt=os.clock()
   local ok,code=self._context.CompleteObjective()
   if not ok then warn('[ElevatorHorror] Level 3 objective: '..tostring(code)) end
   if ok then self._state='Completed' end
   self:_SetStage('Lift');self:_Publish()
  end)
 end
 self:_Publish()
end
------------------------------------------------------------------ 6 the payoff and the walk out
function Floor:_Payoff()
 if self._paid then return end
 self._paid=os.clock()
 self._beats:Fire('ClearWaterTurns')
 fx('mimic',function()
  local panel=Ref(self.Model,'MimicPanel');local g=panel and panel:FindFirstChild('Mimic')
  if not g then return end
  local function lamp(name,c)local f=g:FindFirstChild(name);local l=f and f:FindFirstChild('Lamp');if l then l.BackgroundColor3=c end end
  task.delay(Cinematic.LEAD+1.5,function()
   lamp('Filters',Color3.fromRGB(150,30,26));lamp('Bypass',Color3.fromRGB(230,150,40));lamp('Tank',Color3.fromRGB(230,150,40))
   local l1=g:FindFirstChild('Line1');if l1 then l1.BackgroundColor3=Color3.fromRGB(20,22,22) end
   local lb=g:FindFirstChild('LineBypass');if lb then lb.BackgroundColor3=Color3.fromRGB(20,22,22) end
   local l2=g:FindFirstChild('Line2');if l2 then l2.BackgroundColor3=Color3.fromRGB(20,22,22) end
   -- the route the water takes now: round the filters, through the bypass, into the clear water tank
   for _,nm in {'LineBypass','LineBypassTank','LineBypassTankUp'} do local f=g:FindFirstChild(nm);if f then f.BackgroundColor3=Color3.fromRGB(230,150,40) end end
  end)
 end)
 task.delay(Cinematic.LEAD+7.4,function()if self._state~='Stopped' then self:_Marty('G1') end end)
 task.delay(Cinematic.LEAD+12,function()if self._state~='Stopped' then self._beats:Fire('LightsDie') end end)
end
------------------------------------------------------------------ the hatch
function Floor:_Ladder(player,down)
 local m=self.Model
 local to=Ref(m,down and 'LadderBottom' or 'LadderTop');if not to then return false,'Unavailable' end
 player:SetAttribute('EHL3LadderDir',down and 'Down' or 'Up');player:SetAttribute('EHL3LadderAt',self:_Now())
 if down then self._occupant=player;player:SetAttribute('EHL3InChamber',true);if self._stage=='Bypass' then self._chamberAt=self._chamberAt or os.clock() end
 else self._leaving=player end
 self:_Publish()
 -- the screen is black for the middle of the climb (FiltrationController); move then
 task.delay(Config.Ladder.Seconds*.5,function()
  local ch=player.Character;local root=ch and ch:FindFirstChild('HumanoidRootPart')
  if root and self._state~='Stopped' then
   local yaw=down and CFrame.Angles(0,math.rad(-90),0) or CFrame.Angles(0,math.rad(180),0)
   ch:PivotTo(CFrame.new(to.Position)*yaw);root.AssemblyLinearVelocity=Vector3.zero
  end
  if not down then
   if self._occupant==player then self._occupant=nil end
   self._leaving=nil;player:SetAttribute('EHL3InChamber',nil)
   if self.Model:GetAttribute('BypassOpenAt') then self._exitAt=self._exitAt or os.clock() end
   self:_Publish()
  end
 end)
 return true,down and 'ClimbedDown' or 'ClimbedUp'
end
------------------------------------------------------------------ Marty
local VIEW_COS=math.cos(math.rad(65))
function Floor:_Seen(point,ignore)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
 local list={ignore}
 for _,p in Players:GetPlayers()do if p.Character then table.insert(list,p.Character) end end
 params.FilterDescendantsInstances=list;params.RespectCanCollide=true
 for _,p in self:_Crew()do
  local head=p.Character:FindFirstChild('Head');local root=rootOf(p)
  if head and root then
   local d=point-head.Position;local flat=Vector3.new(d.X,0,d.Z);local look=root.CFrame.LookVector
   local inView=flat.Magnitude<4 or Vector3.new(look.X,0,look.Z).Unit:Dot(flat.Unit)>VIEW_COS
   if d.Magnitude<140 and inView then
    local hit=workspace:Raycast(head.Position,d,params)
    if not hit or (hit.Position-point).Magnitude<1 then return true end
   end
  end
 end
 return false
end
function Floor:_StandFrame(name)
 local mk=self._markers and self._markers:FindFirstChild(name);local stand=mk and mk:FindFirstChild('MartyStand')
 if not stand then return nil end
 local look=stand.CFrame.LookVector*Vector3.new(1,0,1)
 local p=Vector3.new(stand.Position.X,stand.Position.Y-stand.Size.Y/2,stand.Position.Z)
 return CFrame.lookAt(p,p+look.Unit),stand
end
function Floor:_MartyTo(where)
 local marty=self._marty;if not marty then return end
 if where==nil then marty.Parent=nil;self._martyAt=nil;return end
 local f=self:_StandFrame(Config.Stands[where]);if not f or not marty.PrimaryPart then return end
 marty:PivotTo(f*marty.PrimaryPart.CFrame:ToObjectSpace(marty:GetPivot()))
 marty:SetAttribute('SpotSerial',(marty:GetAttribute('SpotSerial') or 0)+1)
 marty.Parent=self._markers;self._martyAt=where
end
function Floor:_MartyStep()
 local marty=self._marty;if not marty then return end
 local where=self._martyAt
 local function hidden(standKey)
  local f=self:_StandFrame(Config.Stands[standKey]);if not f then return true end
  return not self:_Seen(f.Position+Vector3.new(0,5.2,0),marty) and not self:_Seen(f.Position+Vector3.new(0,2,0),marty)
 end
 if where=='R' then
  -- (R44) he leaves the landing once the talk is over, nobody can see him and nobody stands close
  if self._stage~='Arrival' then
   local close=false
   local f=self:_StandFrame(Config.Stands.R)
   for _,p in self:_Crew()do local r=rootOf(p);if r and f and (r.Position-f.Position).Magnitude<Config.Arrival.LeaveDistance then close=true end end
   if not close and hidden('R') then self:_MartyTo(nil);self.Model:SetAttribute('MartyLeftLandingAt',self:_Now()) end
  end
 elseif where==nil and not self._aDone and not self._hallAt and (self._stage=='Dosing' or self._stage=='Beds') and self.Model:GetAttribute('MartyLeftLandingAt') then
  -- then he is out on the cross walk when the crew first looks into the hall
  if hidden('A') then self._aDone=true;self:_MartyTo('A') end
 elseif where=='A' then
  -- he leaves the cross walk once the crew has seen the hall and nobody is looking
  local entered=self._hallAt
  local go=(self._inletCount>=1) or (entered and os.clock()-entered>40) or self:_StageIndex()>=table.find(STAGES,'Filter4')
  if go and hidden('A') then self:_MartyTo(nil) end
 elseif where==nil and self._stage=='Lift' and self._paid and hidden('D') then
  -- the walk out: he is at the end of the passage, between the crew and the lift
  self:_MartyTo('D')
 end
 local talk=marty:FindFirstChild('MartyTalk')
 if talk then
  local on=self._martyAt=='R'
  if talk:GetAttribute('EHInteractionEnabled')~=on then talk:SetAttribute('EHInteractionEnabled',on) end
 end
end
------------------------------------------------------------------ the imitation
function Floor:_Others(sent)
 local out={};for _,p in self:_Crew()do if p~=sent then table.insert(out,p) end end;return out
end
function Floor:_Imitate(key,sent)
 if self._said[key] or not sent or not sent.Parent then return end
 self._said[key]=true
 local R=Config.Radio
 local others=self:_Others(sent)
 local solo=#others==0
 if not self._voices then
  local a=others[1] and others[self._rng:NextInteger(1,#others)] or sent
  local b=a
  if #others>1 then repeat b=others[self._rng:NextInteger(1,#others)] until b~=a end
  self._voices={a,b}
 end
 local v1,v2=self._voices[1],self._voices[2]
 if not v1.Parent then v1=sent end;if not v2.Parent then v2=v1 end
 local function crew(p,entry)self:_Line(sent,p.DisplayName,p.UserId,'Crew',entry.text)end
 if key=='S1' then if solo then crew(sent,R.SoloS1) else crew(v1,R.S1) end
 elseif key=='S2' then if solo then self:_Line(sent,R.SoloS2.who,0,'Old',R.SoloS2.text) else crew(v2,R.S2) end
 elseif key=='S3' then if solo then self:_Line(sent,R.SoloS3.who,0,'Old',R.SoloS3.text) else crew(v1,R.S3) end
 elseif key=='S4' then crew(solo and sent or v1,R.S4)
 elseif key=='K1' or key=='K2' or key=='K3' then
  if not solo then self:_Say(others,sent.DisplayName,sent.UserId,'Crew',R[key].text) end
 elseif key=='R1' then
  self:_Say(self:_Crew(),sent.DisplayName,sent.UserId,'Crew',R.R1.text)
  task.delay(4,function()if self._state~='Stopped' then self:_Knock('GalleryKnock') end end)
 end
end
function Floor:_RadioStep()
 local m=self.Model;local t=os.clock()
 local sent=self._greyFor or self._occupant or self:_Sent()
 if self._chamberAt and self._occupant then
  local e=t-self._chamberAt
  if e>=10 then self:_Imitate('S1',self._occupant) end
  if e>=14 then self:_Imitate('K1',self._occupant) end
  -- (R44) one line only the sent player hears (never solo)
  if e>=4 and #self:_Others(self._occupant)>0 then self:_Marty('D9',{self._occupant}) end
 end
 local function since(attr)local at=m:GetAttribute(attr);return at and (self:_Now()-at) or nil end
 local t1,t2,g=since('WheelTurn1At'),since('WheelTurn2At'),since('GreyFaceAt')
 if sent then
  if t1 and t1>=2 then self:_Imitate('S2',sent) end
  if t1 and t1>=6 then self:_Imitate('K2',sent) end
  if t2 and t2>=2 then self:_Imitate('S3',sent) end
  if t2 and t2>=6 then self:_Imitate('K3',sent) end
  local G=Config.Grey
  if g and g>=G.Hold+G.Dark+G.Empty+.5 then self:_Imitate('S4',sent) end
  -- the reveal: the sent player is back with the crew and the intercom still begs in their name
  if self._exitAt and not self._said.R1 then
   local root=rootOf(sent);local ready=t-self._exitAt>25
   if root and root.Position.Y>18 then
    local others=self:_Others(sent)
    if #others==0 then ready=true end
    for _,p in others do local r=rootOf(p);if r and (r.Position-root.Position).Magnitude<=20 then ready=true end end
   end
   if ready then self:_Imitate('R1',sent) end
  end
 end
end
------------------------------------------------------------------ prepare
function Floor:Prepare(context)
 assert(not self._context,'Already prepared');self._context=context
 local m=self.Model
 m:SetAttribute('FumesActive',false);m:SetAttribute('HeaderPressure',0);m:SetAttribute('InletsClosed',0);m:SetAttribute('WheelTurns',0)
 self._water=BlackWater.new(m);self._water:Prepare(context)
 self._markers=m:FindFirstChild('MartyMarkers')
 self._marty=self._markers and self._markers:FindFirstChild('Marty')
 if self._marty then
  -- (R44) he meets the crew at the landing, face to face (TalkSets L3A: portrait shown, turns to the talker)
  self._marty:SetAttribute('TalkSets','L3A');self._marty:SetAttribute('NoTurn',false);self:_MartyTo('R')
  if self._martyAt~='R' then self._marty:SetAttribute('TalkSets','L3');self:_MartyTo('A') end
 end
 -- the lure lamps: the dosing work lamp starts lit, the others dark
 self._water.OnLureOut=function(lamp)self:_LureOut(lamp)end
 for name,on in {DosingLure1=true,DosingLure2=false,SumpLure=false} do
  local l=Ref(m,name);if l and on then l:SetAttribute('Lit',false);BlackWater.SetLure(l,true) end
 end
 local b=Ref(m,'L3TalkBarrier');if b then b.CanCollide=self._marty~=nil and self._martyAt=='R' end
 -- this run's puzzle: the order the board gives
 self._order=table.clone(Config.Beds.Running)
 for i=#self._order,2,-1 do local j=self._rng:NextInteger(1,i);self._order[i],self._order[j]=self._order[j],self._order[i] end
 self:_WriteBoard()
 -- the flood over the hall
 local zone=Water.All(m)[1]
 if zone then
  self._flood=Water.new(zone,{crew=function()return self:_Crew()end,
   drain=function(p,amount)context.DrainStamina(p,amount)end,
   slow=function(p,mult)context.SetSpeedModifier(p,'L3Flood',mult)end,
   onFail=function()self:_FloodFailed()end})
 end
 -- beats
 self._beats=Beats.new(m,{
  BedSurge={when={manual=true}},
  Filter4Surge={when={manual=true},cinematic='Filter4'},
  ClearWaterTurns={when={manual=true},cinematic='Payoff'},
  LightsDie={when={manual=true}},
 },{crew=function()return self:_Crew()end})
 local function job(id,refName,label,def,can,done)
  def.interactionId=id;def.target=Refs.Get(m,refName);def.label=label;def.allowedRunPhases={FloorActive=true}
  def.canUse=function(player)
   if self._state=='Stopped' or context.IsSuspended() then return false,'Unavailable' end
   return can(player)
  end
  def.complete=function(player)
   if self._state=='Stopped' or context.IsSuspended() then return false,'Unavailable' end
   local ok,why=can(player);if not ok then return false,why or 'Unavailable' end
   return done(player)
  end
  context.RegisterInteraction(def)
 end
 local function live(stage)return self:_Live() and self._stage==stage end
 -- 2 dosing: the drum valve will not turn under the film; the work lamp draws it off
 job('BW3BundValve','BundValve','SHUT VALVE',{mode='Crank',work=W.BundValve,rate=function()return self:_DosingCovered() and 0 or 1 end},
  function()return live('Dosing') and not self._valveShut,'Unavailable' end,function()self:_ShutBundValve();return true,'Shut' end)
 local function lampJob(id,switchRef,lampRef,stage,label)
  job(id,switchRef,label,{holdDuration=.4},
   function()return live(stage) and not self:_LureLit(lampRef),'Unavailable' end,
   function()
    local l=Ref(m,lampRef);if l then BlackWater.SetLure(l,true) end
    m:SetAttribute('LureOn_'..lampRef,self:_Now());self:_Progress();self:_Publish();return true,'On'
   end)
 end
 lampJob('BW3DosingLamp','DosingLampSwitch','DosingLure2','Dosing','WORK LAMP')
 lampJob('BW3SumpLamp','SumpLampSwitch','SumpLure','Filter4','SUMP LAMP')
 -- 3 beds (Filter 4's console has no power)
 for _,i in Config.Beds.Running do
  job('BW3Bed'..i,'FilterConsole'..i,'CLOSE INLET',{holdDuration=H.Bed},
   function()return live('Beds') and not self._inlets[i],'Unavailable' end,function(p)self:_CloseBed(i,p);return true,'Closed' end)
 end
 -- 4 filter 4 by hand
 job('BW3F4Wheel','F4HandWheel','SHUT FILTER 4',{mode='Crank',work=W.F4Wheel,rate=function()return self:_F4Stalled() and 0 or 1 end},
  function()return live('Filter4') and not self._f4Shut,'Unavailable' end,function()self:_ShutF4();return true,'Shut' end)
 -- 5 bypass: the header pump and the wheel
 job('BW3Header','HeaderConsole','PUMP',{mode='Pump',work=W.Header,sustain=true,decay=Config.Header.Decay,pumpGap=Config.Header.PumpGap,exclusive=false},
  function(player)return live('Bypass') and player~=self._occupant,'Unavailable' end,function()return true,'Pumping' end)
 job('BW3Wheel','BypassWheel','TURN WHEEL',{mode='Crank',work=W.BypassWheel,
   rate=function(player)return (player==self._occupant and self:_Pressure()>=Config.Header.WheelNeeds) and 1 or 0 end},
  function(player)
   if not live('Bypass') or self._turns>=Config.Wheel.Turns then return false,'Unavailable' end
   local installed=self:_KeyState()
   if not installed or player~=self._occupant then return false,'Unavailable' end
   return true
  end,function(player)self:_WheelStep();return true,'Turned' end)
 job('BW3HatchDown','ChamberHatch','CLIMB DOWN',{holdDuration=H.Hatch},function(player)
  if self._occupant or self._leaving then return false,'Busy' end
  if self._stage~='Bypass' and self._stage~='Lift' then return false,'Unavailable' end
  local installed,_,carrier,key=self:_KeyState()
  local keyBelow=key and inside(Ref(m,'ChamberZone'),key.Position)
  local sent=self:_Sent()
  if carrier==player then return true end
  if (installed or keyBelow) and (sent==nil or sent==player) then return true end
  return false,'NeedKey'
 end,function(player)return self:_Ladder(player,true) end)
 job('BW3HatchUp','ChamberLadder','CLIMB UP',{holdDuration=H.Hatch,requiresLineOfSight=false},function(player)
  return player==self._occupant and not self._greyRunning and not self._leaving,'Unavailable'
 end,function(player)return self:_Ladder(player,false) end)
 local key=Refs.Get(m,'BypassKey');local stand=Refs.Get(m,'WheelStand')
 context.RegisterItem(Config.KeyItemId,Config.KeyKind,key,{hold=H.Key,label='TAKE KEY'})
 context.RegisterSocket(Config.KeySocketId,Config.KeyKind,stand,{hold=H.Socket,label='PUT IN KEY'})
 key:SetAttribute('EHInteractionLabel','TAKE KEY');stand:SetAttribute('EHInteractionLabel','PUT IN KEY')
 self._scope:Add(stand:GetAttributeChangedSignal('EHInstalledItem'):Connect(function()
  if stand:GetAttribute('EHInstalledItem')==Config.KeyItemId then
   if self._occupant then self:_SetSent(self._occupant) end
   self:_Progress();self:_Marty(#self:_Crew()<=1 and 'D8s' or 'D8',self._occupant and {self._occupant} or nil);self:_Publish()
  end
 end))
 -- readable papers (same reader as the other floors)
 for _,part in m:GetDescendants()do
  local excerpt=part:GetAttribute('LoreExcerpt');local id=part:GetAttribute('LoreId')
  if part:IsA('BasePart') and type(excerpt)=='string' and type(id)=='string' then
   context.RegisterInteraction({interactionId=id,target=part,interactionType='Paper',label='READ PAPER',holdDuration=.3,allowedRunPhases={FloorActive=true},
    canUse=function()return self._state~='Stopped' and not context.IsSuspended(),'Unavailable'end,
    complete=function(player)
     if self._state=='Stopped' or context.IsSuspended() then return false,'Unavailable' end
     player:SetAttribute('EHLoreLevel',3)
     player:SetAttribute('EHLoreTitle',part:GetAttribute('LoreTitle') or 'Note');player:SetAttribute('EHLoreAuthor',part:GetAttribute('LoreAuthor') or '')
     player:SetAttribute('EHLoreExcerpt',excerpt);player:SetAttribute('EHLoreBody',part:GetAttribute('LoreBody') or excerpt);player:SetAttribute('EHLoreKind',part:GetAttribute('LoreKind') or 'Paper')
     player:SetAttribute('EHLoreSerial',(player:GetAttribute('EHLoreSerial') or 0)+1);return true,'Read'
    end})
  end
 end
 self:_Publish()
 local acc,slow=0,0
 self._scope:Add(RunService.Heartbeat:Connect(function(dt)
  acc+=dt
  if acc>=Config.Light.Step then
   local step=acc;acc=0;slow+=step
   local ok,err=pcall(self._Step,self,step);if not ok then warn('[ElevatorHorror] Level 3 step: '..tostring(err)) end
   if slow>=.5 then slow=0;local ok2,err2=pcall(self._MartyStep,self);if not ok2 then warn('[ElevatorHorror] Level 3 Marty: '..tostring(err2)) end end
  end
 end))
 self._scope:Add(function()
  if self._flood then self._flood:Stop() end
  for _,p in Players:GetPlayers()do
   for _,a in {'EHL3Sent','EHL3InChamber','EHL3LadderAt','EHL3LadderDir','EHL3Toast','EHRadioLine','EHRadioWho','EHRadioFace','EHRadioKind','EHRadioAt','EHRadioSeconds','EHMartyTalkedL3','EHMartyTalkedL3A','EHPushBackAt','EHWading'} do
    if p:GetAttribute(a)~=nil then p:SetAttribute(a,nil) end
   end
  end
 end)
end
function Floor:_Step(dt)
 if self._state~='Active' and self._state~='Completed' then return end
 local m=self.Model
 local live=not self._context.IsSuspended()
 if live then self._water:Step(dt) end
 if self._beats and live then self._beats:Step() end
 if self._flood and live then self._flood:Step(dt);self:_FloodStep() end
 -- who carries the key is the one who is sent (until it sits in the stand)
 if self._stage=='Bypass' then
  local installed,state,carrier=self:_KeyState()
  if not installed then self:_SetSent(carrier or (self._occupant) or nil) end
  local sent=self:_Sent()
  if installed and self.Model:GetAttribute('SentUserId') and not sent then self:_SetSent(nil) end
  local sig=tostring(installed)..state..tostring(carrier and carrier.UserId)..tostring(self._occupant and self._occupant.UserId)
  if sig~=self._keySig then
   if carrier and not self._said.D7 then self:_Marty('D7') end
   self._keySig=sig;self:_Progress();self:_Publish()
  end
 end
 -- the occupant left the chamber some other way (left the game, died)
 local occ=self._occupant
 if occ and not self._leaving then
  local root=occ.Parent and rootOf(occ)
  if not root or occ:GetAttribute('EHLifeState')~='Alive' or not inside(Ref(m,'ChamberZone'),root.Position) then
   local at=occ.Parent and occ:GetAttribute('EHL3LadderAt')
   if not at or self:_Now()-at>Config.Ladder.Seconds+1 then
    if occ.Parent then occ:SetAttribute('EHL3InChamber',nil) end
    self._occupant=nil
    if m:GetAttribute('BypassOpenAt') then self._exitAt=self._exitAt or os.clock() end
    self:_Publish()
   end
  end
 end
 if self._state=='Active' and live then self:_HeaderStep(dt);self:_WheelStep();self:_ArrivalStep();self:_DosingStep() end
 -- the drum valve and the Filter 4 valve: say why they will not turn
 local function stallToast(id,stalled,hint)
  if not stalled then return end
  for _,p in self:_Crew()do
   if p:GetAttribute('EHActiveInteraction')==id and os.clock()-(self._stallToast or 0)>6 then
    self._stallToast=os.clock();self:_Toast(p,Config.Text.Stalled)
    if not self._said[hint..'Said'] then self._said[hint..'Said']=true;self:_Hint(hint) end
   end
  end
 end
 if self._stage=='Dosing' and not self._valveShut then stallToast('BW3BundValve',self:_DosingCovered(),'DosingFilm') end
 if self._stage=='Filter4' and not self._f4Shut then stallToast('BW3F4Wheel',self:_F4Stalled(),'Stalled') end
 -- the objective follows the film on and off the valves
 local cover=(self._stage=='Dosing' and self:_DosingCovered()) or (self._stage=='Filter4' and self:_F4Stalled()) or false
 if cover~=self._coverSig then self._coverSig=cover;self:_Publish() end
 -- (R44) someone who missed the talk at the landing hears where to go
 if self._stage=='Dosing' then
  for _,p in self:_Crew()do
   if not self._greeted[p] then self._greeted[p]=true;self:_Line(p,'Marty',0,'Marty',Config.Marty.Late.text) end
  end
 end
 -- the payoff: once the sent player is back up, or a while after the face
 if self._stage=='Lift' and not self._paid and ((self._exitAt and os.clock()-self._exitAt>1.5) or (self._greyDoneAt and os.clock()-self._greyDoneAt>20)) then self:_Payoff() end
 -- first look at the hall
 if not self._hallAt then
  local zone=Ref(m,'HallEntryZone')
  for _,p in self:_Crew()do local r=rootOf(p);if r and inside(zone,r.Position) then self._hallAt=os.clock();m:SetAttribute('HallEnteredAt',self:_Now());break end end
 end
 if m:GetAttribute('FirstSnuffAt') and not self._said.C2 then self:_Marty('C2') end
 pcall(self._RadioStep,self)
 -- last line: the first crew member back in the cabin
 if self._stage=='Lift' and not self._said.G2 then
  for _,p in self:_Crew()do
   local r=rootOf(p)
   if r and math.abs(r.Position.X)<8 and r.Position.Z>-7 and r.Position.Z<8 and r.Position.Y>18 and r.Position.Y<35 then self:_Marty('G2');break end
  end
 end
 -- stuck hints
 if self._state=='Active' and self._progressAt and os.clock()-self._progressAt>Config.HintSeconds and os.clock()-(self._lastHint or 0)>Config.HintSeconds then
  self._lastHint=os.clock()
  local key=self._stage
  if key=='Arrival' then key=nil end
  if key=='Dosing' and self:_DosingCovered() then key='DosingFilm' end
  if key=='Filter4' and self:_F4Stalled() then key='Stalled' end
  if key=='Bypass' then
   local installed,_,carrier=self:_KeyState()
   key=(not installed and not carrier) and 'BypassKey' or 'BypassPressure'
   if key=='BypassPressure' and self:_Pressure()>=Config.Header.WheelNeeds then key=nil end
  end
  if key then self:_Hint(key) end
 end
end
function Floor:Activate()
 assert(self._context);self._state='Active';self._activeAt=os.clock();self:_Progress()
 self:_Publish()
 if self._context.SetStatus then self._context.SetStatus('LEVEL 3') end
 -- the doors open onto the landing: a short look out over the filter hall first
 task.delay(.8,function()if self._state=='Active' then Cinematic.Play(self.Model,'Arrival') end end)
end
-- STUDIO ONLY (reached through ElevatorService's ElevatorDebug BindableFunction: "L3:<cmd>")
function Floor:Debug(cmd)
 if not RunService:IsStudio() then return 'StudioOnly' end
 local p=self:_Crew()[1]
 local k,v=string.match(cmd,'^(%w+)=(%w+)$')
 if k=='Stage' and table.find(STAGES,v) then
  local idx=table.find(STAGES,v)
  if idx>1 and self._stage=='Arrival' then local b=Ref(self.Model,'L3TalkBarrier');if b then b.CanCollide=false end end
  if idx>2 then self._valveShut=true end
  if idx>3 then for _,i in Config.Beds.Running do if not self._inlets[i] then self._inlets[i]=true;self._inletCount+=1;self.Model:SetAttribute('Inlet'..i..'ClosedAt',self:_Now()) end end;self._orderIdx=#self._order+1 end
  if idx>4 then self._f4Shut=true;if self._flood then self._flood:ToStage(1,1) end end
  self:_SetStage(v);return 'Stage '..v
 elseif cmd=='Order' then return table.concat(self._order,',')
 elseif cmd=='Flood' then if self._flood then self._flood:ToStage(#self._flood.Stages,3) end;return 'Flooding'
 elseif cmd=='F4' then self:_ShutF4();return 'F4 shut'
 elseif cmd=='Payoff' then self:_Payoff();return 'Payoff'
 elseif cmd=='Sent' and p then
  self:_SetStage('Bypass')
  local stand=Refs.Get(self.Model,'WheelStand');stand:SetAttribute('EHInstalledItem',Config.KeyItemId)
  self._header=self._header or {progress=100,near=true,latched=true,last=0};self._header.latched=true
  self:_Ladder(p,true);task.wait(1.2);self:_SetSent(p);return 'Sent '..p.Name
 elseif cmd=='Turn' and p then
  if self._turns<Config.Wheel.Turns then self:_SetWork('BW3Wheel',self._turns+1);self:_WheelStep() end;return 'Turns '..self._turns
 elseif cmd=='Snuff' and p then return tostring(self._water:Snuff(p))
 elseif cmd=='Reveal' and p then self._said.R1=nil;self:_Imitate('R1',p);return 'Reveal'
 elseif cmd=='State' then
  return string.format('stage=%s beds=%d/%s turns=%d pressure=%.0f flood=%s occupant=%s marty=%s',self._stage,self._inletCount,table.concat(self._order,','),self._turns,self:_Pressure(),
   self._flood and string.format('%.1f',self._flood:Rise()) or '-',tostring(self._occupant),tostring(self._martyAt))
 end
 return 'Unknown'
end
function Floor:GetObjectiveSnapshot()return {status=self._state,progress=self:_StageIndex()-1}end
function Floor:OnParticipantStateChanged(snapshot)self._participants=snapshot.participants end
function Floor:Stop()
 self._state='Stopped';self.Model:SetAttribute('TaskActive',false)
 if self._water then pcall(function()self._water:Stop()end) end
 self._scope:Destroy()
end
function Floor:Destroy()self:Stop();self.Model:Destroy()end
return table.freeze(Floor)
