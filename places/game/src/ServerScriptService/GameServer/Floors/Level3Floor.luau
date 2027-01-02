--!nonstrict
-- LEVEL 3: THE CHEMICAL PLANT (Dec 5 rebuild; the old filtration floor is in ServerStorage.BW_ScriptBackups
-- Level3Floor_Dec5f3 and the old build in ServerStorage.BW_Level3_Old_Dec5).
-- One stage machine. Each stage owns its jobs; Marty is a separate machine (MartyF3) that only hears about
-- noise and stage changes from here (concurrent machines, research note "Research - Horror, Roblox & Code").
--   Arrival  (R45) Marty waits on the landing as the crew's supervisor (TalkSets L3A). The passage
--            (Ref L3TalkBarrier) opens on his warning about the light. He leaves once nobody sees him.
--   Dosing   Shut the dosing valve on the skid. (R45) The black water film wakes after the dose is set, runs to
--            the lit work lamp, puts it out and then lies over the valve; the WORK LAMP switch lights a lamp at
--            the far end, the film runs there and the valve is free for a while (the light rule).
--   Vent     (R45c: moved here, next to the dosing room) Prime the fan in the fan room; the extract fan spins up
--            and the dosing fumes thin
--   Samples  Hold at the two sample taps (hall west, hall east), then stay at the lab analyser
--   Beds     Hold the five running filter stands in the order on the board
--   Filter4  Crank Filter 4's wheel (hunt 1 can start here). (R45b) The overflow puts black water over the wheel;
--            the SUMP LAMP switch on the tank wall lights a lamp by the drain and the film runs back to it.
--   Power    Filter 4's overflow trips the hall: four breakers in the dark, in any order (R60). (R45) The black water on the breaker
--            walkway wakes and goes for lit torches.
--   Bypass   Take the key off the hook, down the hatch, into the stand; crank the wheel 3 turns while the
--            header is pumped above (one working player's header latches at WheelNeeds, _HeaderAlone) (hunt 2 can start here)
--            (R60: with two or more working, someone has to keep pumping while the wheel turns.)
--            (R45) When it opens: the grey face at the booth glass for whoever is in the chamber (MartyGrey).
--            (R45c) A job for a third player: black water comes up a drain to the hatch and goes for torches on the
--            ladder; the HATCH LAMP switch draws it back for a while. It never blocks anything.
--   Lift     back to the lift, which leaves once the payoff cut is over (R60). (R45) The payoff cut: the filter beds turn black, the hall lights die from the back.
-- (R45) Tanks and Pumps were cut for a simpler floor; their valves and pumps stay as scenery.
local Config=require(game.ReplicatedStorage.Game.Shared.Config.Level3)
local Scope=require(game.ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local Refs=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
local Cinematic=require(game.ReplicatedStorage.Game.Shared.Utilities.Cinematic)
local BlackWater=require(script.Parent.BlackWaterReach)
-- (Dec 11 tasks) Dosing, Vent, Beds, Filter 4, Power and Bypass are StepHold jobs: short holds judged against the
-- prop itself. (Dec 25, Ryan: no bars) no gauges, no timing, nothing kicks back (Config.Step)
local StepHold=require(script.Parent.StepHold)
local Level3Windows=require(script.Parent.Level3Windows) -- (Dec 14 f3windows) the pop-up window jobs (Dose, Scope); hooks marked (Dec 14 f3windows)
local CUT={Arrival=5.7,Filter4=4.7,FanStart=4.3,Payoff=6.2} -- shot seconds + fades (Config.Cinematics.Level3)
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local function Ref(root,name)return Refs.Find(root,name)end
local STAGES=Config.Stages
local PART={Arrival=1,Dosing=1,Vent=1,Samples=2,Beds=3,Filter4=3,Power=4,Bypass=5,Lift=6} -- (Dec 25) the parts the crew sees
local VIEW_COS=math.cos(math.rad(65))
local function inside(zone,pos)
 if not zone then return false end
 local l=zone.CFrame:PointToObjectSpace(pos);local h=zone.Size/2
 return math.abs(l.X)<=h.X and math.abs(l.Y)<=h.Y and math.abs(l.Z)<=h.Z
end
local Floor={};Floor.__index=Floor
-- (Dec 6) crawlable vents work exactly as on Levels 5 and 4 (Ventilation routes 31-33: covers, screws, climb)
local Level5Floor=require(script.Parent.Level5Floor)
Floor._PrepareVents=Level5Floor._PrepareVents
Floor._DropCover=Level5Floor._DropCover

function Floor.new(model,number)
 return setmetatable({Model=model,Number=number,_state='Inactive',_stage='Arrival',_scope=Scope.new(),_rng=Random.new(),
  _taps={},_tapCount=0,_beds={},_bedIdx=1,_queue=setmetatable({},{__mode='k'}),_said={},_turns=0,
  _breakers={},_breakerCount=0,_inChamber={}},Floor)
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
-- (R45, from R44) can any of the crew see this point (65 degree view, clear line)?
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
------------------------------------------------------------------ lines (RadioLine client protocol, same as before)
function Floor:_Line(player,who,kind,text,urgent)
 if self._state=='Stopped' or typeof(player)~='Instance' or not player.Parent then return end
 -- (Dec 6, Ryan) no Marty broadcast box on screen: Marty shows up in scenes instead of talking over the intercom
 if kind=='Marty' then return end
 local t=os.clock();local free=self._queue[player] or 0
 local wait=urgent and 0 or math.max(0,free-t);local len=2.2+#text*.055
 self._queue[player]=math.max(free,t+wait+len+.4)
 task.delay(wait,function()
  if self._state=='Stopped' or not player.Parent then return end
  player:SetAttribute('EHRadioLine',text);player:SetAttribute('EHRadioWho',who);player:SetAttribute('EHRadioFace',0)
  player:SetAttribute('EHRadioKind',kind);player:SetAttribute('EHRadioSeconds',len);player:SetAttribute('EHRadioAt',self:_Now())
 end)
end
-- (Dec 11, Ryan: 'way less text, only for the radio') the radio keeps only the story beats; job instructions
-- live in the task bar alone
-- (Dec 13, Ryan: 'remove the whole radio thing, I only want it on floor 3 and ONLY once at the beginning')
local RADIO_KEEP={T1=true}
function Floor:_Tape(key)
 if not RADIO_KEEP[key] then return end
 if self._said[key] then return end;self._said[key]=true
 local e=Config.Tape[key];if not e then return end
 for _,p in self:_Crew()do self:_Line(p,e.who or 'Shift Tape','Old',e.text) end
end
function Floor:_PA(key)
 if self._said[key] then return end;self._said[key]=true
 local e=Config.Marty[key];if not e then return end
 for _,p in self:_Crew()do self:_Line(p,'PA','Marty',e.text,true) end
end
function Floor:_Toast(player,text)
 if typeof(player)=='Instance' then player:SetAttribute('EHL3Toast',text);player:SetAttribute('EHL3ToastSerial',(player:GetAttribute('EHL3ToastSerial') or 0)+1) end
end
function Floor:_Work(id)local get=self._context.GetInteractionProgress;if not get then return 0,1 end;local p,w=get(id);return p or 0,w or 1 end
function Floor:_SetWork(id,v)local set=self._context.SetInteractionProgress;if set then set(id,v) end end
-- noise for Marty (cranks, pumps, metal). Position in world space.
function Floor:_Noise(pos,amount)if self._marty and pos then pcall(self._marty.Noise,self._marty,pos,amount) end end
-- (R45 playtest) the sample taps in use (Config.Level3.Samples.Taps); the pump house tap is scenery now
local TAPS=Config.Samples.Taps
local NEED=#TAPS
------------------------------------------------------------------ stages
function Floor:_SetStage(stage)
 if self._stage==stage then return end
 self._stage=stage
 self.Model:SetAttribute('Stage',stage);self.Model:SetAttribute('StageAt',self:_Now())
 if self._marty then pcall(self._marty.OnStage,self._marty,stage) end
 local tape={Dosing='T1'} -- (Dec 13, Ryan) one radio line on this floor, at the start
 -- the hall power: off for the whole Power job (emergency light only), back on when the last breaker is set
 self.Model:SetAttribute('HallPower',stage=='Power' and 0 or 1)
 if stage=='Bypass' then self.Model:SetAttribute('PowerBackAt',self:_Now()) end
 if stage=='Power' then
  self.Model:SetAttribute('HallPart',0) -- (Dec 25) each breaker brings a part of the hall back (FiltrationController)
  self.Model:SetAttribute('PowerCutAt',self:_Now())
  -- (R45) the black water on the breaker walkway wakes in the dark (and stays awake)
  if self._water then for _,r in self._water._reaches do if r.folder:GetAttribute('Zone')=='Hall' then self._water:Wake(r.id) end end end
 end
 -- (R45b) Filter 4 overflows: the film runs out from the drain over the wheel; once it is shut it sinks back
 local f4=self:_ReachIn('Filter4')
 if f4 then
  -- (the head jumps to full at once, so the wheel is never free before the lamp; clients still draw it spreading)
  if stage=='Filter4' then self._water:Wake(f4.id);self._water:SetRestSpeed(f4.id,f4.max,Config.Light.OverflowSpeed);self._water:SetHead(f4.id,f4.max)
  elseif self:_StageIndex()>(table.find(STAGES,'Filter4') or 5) then self._water:SetRestSpeed(f4.id,2,nil) end
 end
 -- (R45c) the hatch film comes up during the bypass job and sinks back after it
 local hr=self:_ReachIn('Hatch')
 if hr then
  -- (Dec 12 QA) the hatch film is a third player's side job: it only comes up for crews of 3+
  if stage=='Bypass' then if #self:_Crew()>=3 then self._hatchOn=true;self._water:Wake(hr.id);self._water:SetRestSpeed(hr.id,hr.max,Config.Light.HatchSpeed) end
  elseif stage=='Lift' then self._water:SetRestSpeed(hr.id,0,nil);self._water:SetHead(hr.id,0);hr.folder:SetAttribute('Head',0) end
 end
 if tape[stage] then task.delay(1.2,function()if self._state=='Active' then self:_Tape(tape[stage]) end end) end
 -- (R60 A6) the floor stays Active until the payoff cut is over (_FinishStep); (A8) Marty is done for good
 if stage=='Lift' then self._liftFor=0;if self._marty then pcall(self._marty.Retire,self._marty) end end
 self:_Publish()
end
function Floor:_Next()
 local i=self:_StageIndex();if STAGES[i+1] then self:_SetStage(STAGES[i+1]) end
end
------------------------------------------------------------------ publish (objective bar + interaction enables)
function Floor:_Publish()
 local m=self.Model;local st=self._stage
 local text,targets='',{}
  -- (Dec 25, Ryan) one steady line for each part (Config.Text); only the outlines move with the work
 text=self:_Line2(st)
 if st=='Dosing' then targets={'DosingValve'}
 elseif st=='Vent' then targets={'FanStarter'}
 elseif st=='Samples' then
  if self._tapCount<NEED then
   for _,i in TAPS do if not self._taps[i] then table.insert(targets,'SampleTap'..i) end end
   if #targets==0 then targets={'SampleChute'} end -- (R110) both are in somebody's hand: the chute is next
  else targets={'Analyser'} end
 elseif st=='Beds' then 
  -- (Dec 27) the board first: once someone has been to it, every filter still open is outlined. Which one is next is only on
  -- the board. A wrong one sends the outline back to the board
  if not self._boardRead then targets={'BedBoard'} else for i=1,6 do if table.find(self._order,i) and not self._beds[i] then table.insert(targets,'BedStand'..i) end end end
 elseif st=='Filter4' then targets={'F4Wheel'}
 elseif st=='Power' then for i=1,4 do if not self._breakers[i] then table.insert(targets,'Breaker'..i) end end
 elseif st=='Bypass' then
  local key=self:_KeyState()
  if self._bypassOpen then targets={'HatchLadder'} -- (R59) the way out
  else
   if key=='AtSpawn' or key=='Dropped' then targets={'BypassKey'} elseif key=='Carried' then targets={'BypassStand'} elseif self._latched then targets={'BypassWheel'} end
   if not self._latched then table.insert(targets,'HeaderPump') end
  end
 elseif st=='Lift' then targets=next(self._inChamber)~=nil and {'HatchLadder','ControlBox'} or {'ControlBox'} end -- (R78: the way out of the hatch stays lit while somebody is down there)
 if self._windows then text,targets=self._windows:Objective(st,text,targets) end -- (Dec 14 f3windows)
 local enable=self._context.SetInteractionEnabled
 if enable then
  local live=self._state=='Active'
  enable('BW3DosingValve',live and st=='Dosing' and self:_DosingValveReady()) -- (R46) no prompt under the film
  enable('BW3DosingLamp',live and st=='Dosing' and self:_DosingLampReady())
  for _,i in TAPS do enable('BW3Tap'..i,live and st=='Samples' and not self._taps[i]) end
  enable('BW3Chute',live and st=='Samples' and self._tapCount<NEED and self:_AnyBottle('Full'))
  enable('BW3Analyse',live and st=='Samples' and self._tapCount>=NEED and not self._analyse)
  for i=1,6 do if i~=4 then enable('BW3Bed'..i,live and st=='Beds' and not self._beds[i]) end end
  enable('BW3F4Wheel',live and st=='Filter4' and not self:_F4Covered()) -- (Dec 11) no E prompt under the film
  enable('BW3SumpLamp',live and st=='Filter4' and self:_ReachIn('Filter4')~=nil and not self:_LureLit('SumpLure'))
  enable('BW3HatchLamp',live and st=='Bypass' and self._hatchOn==true and not self._bypassOpen and not self:_LureLit('HatchLure')) -- (Dec 12 QA) crews of 3+ only (Dec 13 multiplayer: latched when the film comes up, so the lamp stays if the crew shrinks)
  -- (R45b playtest) the key stays on its hook until the bypass job; HIDE only shows while Marty can hunt
  if self:_KeyState()=='AtSpawn' then enable(Config.KeyItemId,live and st=='Bypass') end
  if self._hideSpots then
   local on=(live or self._state=='Completed') and self:HideAllowed() -- (R78) the last stretch is played with the lift already open
   for _,s in self._hideSpots do if not s.who then enable('BW3Hide'..s.id,on) end end
  end
  enable('BW3FanPrime',live and st=='Vent')
  for i=1,4 do enable('BW3Breaker'..i,live and st=='Power' and not self._breakers[i]) end
  -- (R78, Ryan: 'when something is finished fade out the prompt, same if you can't use the thing yet')
  local keyIn=st=='Bypass' and (Ref(m,'BypassStand') and Ref(m,'BypassStand'):GetAttribute('EHInstalledItem'))==Config.KeyItemId
  enable('BW3BypassWheel',live and st=='Bypass' and self._latched==true and keyIn and not self._bypassOpen)
  enable('BW3Header',live and st=='Bypass' and not self._latched)
  if self._windows then self._windows:Enable(enable,live) end -- (Dec 14 f3windows) (after the floor's own enables)
 end
 m:SetAttribute('TaskText',text)
 m:SetAttribute('TaskTargets',table.concat(targets,','));m:SetAttribute('TaskTarget',targets[1] or '')
 m:SetAttribute('TaskCount',6);m:SetAttribute('TaskIndex',PART[st] or 1)
 m:SetAttribute('TaskActive',self._state=='Active' or self._state=='Completed');m:SetAttribute('Stage',st)
 self:_OwnTargets()
 m:SetAttribute('SamplesTaken',self._tapCount);m:SetAttribute('BedsShut',self._bedIdx-1);m:SetAttribute('WheelTurns',self._turns)
 m:SetAttribute('TaskRevision',(m:GetAttribute('TaskRevision') or 0)+1)
end
------------------------------------------------------------------ the bypass key and header
-- (R110, Ryan: 'make players grab the glass, do the task so the bottle fills up, and only allow one at a time ... they must put it in the lab before
-- returning back down') ONE BOTTLE EACH. player attribute EHSample: nil -> 'Empty' (the glass out of the sink) -> 'Full' -> down the chute in the lab.
-- _taps[i] = who filled it; _tapCount = how many are IN THE MACHINE. Go down or leave with a full one and that tap is open again
function Floor:_Bottle(player,state,tap)
 local b=self._bottles;if not b then b={};self._bottles=b end
 b[player]=state and {state=state,tap=tap} or nil
 local Hand=require(script.Parent.HandProp)
 if typeof(player)=='Instance' then
  player:SetAttribute('EHSample',state)
  if state then Hand.Give(player,state=='Full' and 'SampleGlassFull' or 'SampleGlass') else Hand.Clear(player) end
 end
end
function Floor:_AnyBottle(state)for _,b in self._bottles or {} do if b.state==state then return true end end;return false end
function Floor:_BottleStep()
 for p,b in self._bottles or {} do
  if typeof(p)=='Instance' and (not p.Parent or p:GetAttribute('EHLifeState')~='Alive') then
   self:_Bottle(p,nil)
   if b.state=='Full' and b.tap then self._taps[b.tap]=nil;if self._windows then self._windows._passed['Jar'..b.tap]=nil end end
   self:_Publish()
  end
 end
end
-- the one with a full bottle has the chute for a target, whatever the others are doing (ObjectiveController: EHOwnTargets / EHOwnText)
function Floor:_OwnTargets()
 local on=self._state=='Active' and self._stage=='Samples'
 for _,p in Players:GetPlayers() do
  local b=on and self._bottles and self._bottles[p]
  local full=b and b.state=='Full'
  p:SetAttribute('EHOwnTargets',full and 'SampleChute' or nil);p:SetAttribute('EHOwnText',full and Config.Text.Chute or nil)
 end
end
function Floor:_KeyState()
 local k=Ref(self.Model,'BypassKey');return k and k:GetAttribute('EHItemState') or 'AtSpawn'
end
-- (R60 A7) a dropped key never stays where nobody can pick it up: in the hatch shaft, or with no floor under it
function Floor:_KeyLost(key)
 local ex={key};for _,p in Players:GetPlayers()do if p.Character then table.insert(ex,p.Character) end end
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances=ex;params.RespectCanCollide=true
 local ladder=Ref(self.Model,'HatchLadder')
 if ladder then
  -- the shaft: chamber floor (6.5 under the ladder's anchor) to just under the hall floor (7.5 over it)
  local d=key.Position-ladder.Position
  if math.abs(d.X)<=4 and math.abs(d.Z)<=4 and d.Y>-8 and d.Y<7.3 then return true,params end
 end
 return workspace:Raycast(key.Position+Vector3.new(0,.5,0),Vector3.new(0,-6.5,0),params)==nil,params
end
function Floor:_RescueKey()
 local key,stand,ladder=Ref(self.Model,'BypassKey'),Ref(self.Model,'BypassStand'),Ref(self.Model,'HatchLadder')
 if not (key and stand and ladder) then return false end
 local lost,params=self:_KeyLost(key);if not lost then return false end
 local d=ladder.Position-stand.Position;local front=Vector3.new(d.X,0,d.Z).Unit
 local hit=workspace:Raycast(stand.Position+front*4+Vector3.new(0,1,0),Vector3.new(0,-9,0),params)
 if not hit then return false end
 key.AssemblyLinearVelocity=Vector3.zero;key.AssemblyAngularVelocity=Vector3.zero
 key.Anchored=true;key.CanCollide=false;key.CFrame=CFrame.new(hit.Position+Vector3.new(0,key.Size.Y/2+.05,0))
 return true
end
function Floor:_WatchKey()
 self._keySerial=(self._keySerial or 0)+1;local serial=self._keySerial
 if self:_KeyState()~='Dropped' then return end
 task.spawn(function()
  -- 1 s after the drop, then until it lies still (a thrown item tumbles for 5 s at most, InventoryService:_Toss)
  for _=1,8 do
   task.wait(1)
   if self._state=='Stopped' or self._keySerial~=serial or self:_KeyState()~='Dropped' then return end
   if self:_RescueKey() then return end
   local key=Ref(self.Model,'BypassKey');if not key or key.Anchored then return end
  end
 end)
end
------------------------------------------------------------------ (R45) black water and the light rule
function Floor:_ReachIn(zone)
 if not self._water then return nil end
 for _,r in self._water._reaches do if r.folder:GetAttribute('Zone')==zone then return r end end
end
function Floor:_LureLit(name)local l=Ref(self.Model,name);return l~=nil and l:GetAttribute('Lit')==true end
function Floor:_DosingCovered()
 local r=self:_ReachIn('Dosing');local valve=Ref(self.Model,'DosingValve')
 if not (r and valve) then return false end
 -- (R46: 'the outlines glitch') a stud of slack before the valve counts as clear again, so the prompt,
 -- the objective and the outline never flick back and forth while the film's edge sits on the valve
 local wet=self._water:Covers(r,valve.Position,Config.Light.Cover+(self._dosingWet and 1 or 0))
 self._dosingWet=wet;return wet
end
-- The first lamp teaches the rule. A missing prop must never lock the switch.
function Floor:_DosingShown()
 local m=self.Model
 if m:GetAttribute('LureOut_DosingLure1') or not self:_ReachIn('Dosing') or not Ref(m,'DosingLure1') then return true end
 local woke=m:GetAttribute('DosingWokeAt')
 return woke~=nil and self:_Now()-woke>=Config.Light.DosingShowSeconds
end
function Floor:_DosingLampReady()
 if not self:_ReachIn('Dosing') then return false end -- (Dec 25) no film, no lamp job
 return (not self._windows or self._windows:Passed('Dose')) and self:_DosingShown() and not self:_LureLit('DosingLure2')
end
function Floor:_DosingValveReady()
 if self._windows and not self._windows:Passed('Dose') then return false end
 return not self:_DosingCovered()
end
function Floor:_DosingStep()
 if self._state~='Active' or self._stage~='Dosing' then return end
 local r=self:_ReachIn('Dosing');local lamp=Ref(self.Model,'DosingLure1')
 if r and lamp and r.folder:GetAttribute('Asleep') then
  local wake=false
  if self._windows and self._windows._hasDose then
   local dose=self.Model:GetAttribute('WinDoseAt')
   wake=dose~=nil and self:_Now()-dose>=Config.Light.DosingWakeDelay
  else
   for _,p in self:_Crew()do
    local root=rootOf(p)
    if root and (root.Position-lamp.Position).Magnitude<=24 then wake=true;break end
   end
  end
  if wake then self._water:Wake(r.id);self.Model:SetAttribute('DosingWokeAt',self:_Now()) end
 end
 local covered,shown=self:_DosingCovered(),self:_DosingShown()
 if covered~=self._wasCovered or shown~=self._wasShown then
  self._wasCovered,self._wasShown=covered,shown
  self:_Publish()
 end
end
-- (R45b) Filter 4: the overflow lies over the wheel until the sump lamp draws it back to the drain
function Floor:_F4Covered()
 local r=self:_ReachIn('Filter4');local w=Ref(self.Model,'F4Wheel')
 if not (r and w) then return false end
 -- (Dec 11) a stud of slack before the wheel counts as clear again, so the prompt never flickers at the film's edge
 local wet=self._water:Covers(r,w.Position,Config.Light.Cover+(self._f4Wet and 1 or 0))
 self._f4Wet=wet;return wet
end
-- (R45c) the hatch film lies over the hatch mouth (torches on the ladder go out)
function Floor:_HatchCovered()
 local r=self:_ReachIn('Hatch');local h=self._jobs and self._jobs.BW3HatchLamp and r and r.pts[#r.pts]
 return h~=nil and self._water:Covers(r,h,Config.Light.Cover)
end
function Floor:_F4Step()
 if self._stage~='Filter4' then return end
 local covered=self:_F4Covered()
 if covered~=self._wasF4Covered then self._wasF4Covered=covered;self:_Publish() end
end
function Floor:_HatchStep()
 if self._stage~='Bypass' then return end
 local covered=self:_HatchCovered()
 if covered~=self._wasHatchCovered then self._wasHatchCovered=covered;self:_Publish() end
end
local HIDE_IN={Samples=true,Beds=true,Filter4=true,Power=true,Bypass=true,Lift=true}
-- (Dec 27) the wrong filter: the lever does not take, it clanks, and the outline goes back to the board. Nothing you have shut opens
function Floor:_WrongBed(player,i)
 -- (R78, Ryan: 'the water treatment task glitches') the outlines used to jump back to the board and the filters you still had to shut lost
 -- theirs. Nothing moves now: he is told, and the board is where it was
 -- (R110, Ryan: 'allow players to hold down the wrong filters; if they mess up, play an error sound and make them restart') the whole hold goes
 -- through, it buzzes at the wheel you turned, and every filter you had shut opens again
 self:_Toast(player,Config.Text.WrongBed);self.Model:SetAttribute('WrongBedRef',i);self.Model:SetAttribute('WrongBedAt',self:_Now());self:_Beat('BedWrong')
 self._bedIdx=1
 for k=1,6 do if k~=4 and self._beds[k] then self._beds[k]=nil;self.Model:SetAttribute('Bed'..k..'ShutAt',nil);local sh=self._stepJobs and self._stepJobs['BW3Bed'..k];if sh then sh:Reset() end end end
 self:_Noise((Ref(self.Model,'BedStand'..i) or Ref(self.Model,'BedBoard')).Position,.7);self:_Publish()
end
local BOARD_NEAR=13
function Floor:_BoardStep()
 if self._stage~='Beds' or self._boardRead then return end
 local b=Ref(self.Model,'BedBoard');if not b then self._boardRead=true;return self:_Publish() end
 for _,p in Players:GetPlayers() do
  local r=rootOf(p)
  if r and p:GetAttribute('EHLifeState')=='Alive' then
   local d=b.Position-r.Position;local flat=Vector3.new(d.X,0,d.Z)
   -- in front of it and turned to it for a moment
   if d.Magnitude<BOARD_NEAR and flat.Magnitude>.1 and r.CFrame.LookVector:Dot(flat.Unit)>.45 then
    self._boardAt=self._boardAt or os.clock()
    if os.clock()-self._boardAt>.8 then self._boardRead=true;self:_Publish() end
    return
   end
  end
 end
 self._boardAt=nil
end
local HUNTING={Telegraph=true,Drop=true,Hunt=true,Search=true}
function Floor:HideAllowed()
 -- (R60 A11) while he can come: the two hunt stages, or a hunt that is still running
 -- (Dec 25) from the samples on he can come at any time, so a locker is always open
 if HIDE_IN[self._stage] then return true end
 return HUNTING[self.Model:GetAttribute('MF3State')]==true
end
-- the HIDE prompts follow his state, not only the stage
function Floor:_HideStep()
 local on=self:HideAllowed()
 if on~=self._wasHide then self._wasHide=on;self:_Publish() end
end
function Floor:_LureOut(lamp)
 if self._state=='Stopped' then return end
 local ref=lamp:GetAttribute('Ref')
 self.Model:SetAttribute('LureOut_'..tostring(ref),self:_Now())
 -- after the lesson the film stays over the valve (until the far work lamp draws it off)
 if ref=='DosingLure1' or ref=='DosingLure2' then local r=self:_ReachIn('Dosing');if r then self._water:SetRest(r.id,Config.Light.DosingCover) end end
 self:_Publish()
end
------------------------------------------------------------------ (R45) the landing: Marty the supervisor
function Floor:_ArrivalStep()
 if self._stage~='Arrival' then return end
 local done=self._npc==nil
 if not done then
  local okT,Talk=pcall(require,game.ReplicatedStorage.Game.Shared.Utilities.MartyTalk)
  for _,p in Players:GetPlayers()do
   local at,set=p:GetAttribute('EHMartyTalkAt'),p:GetAttribute('EHMartyTalkSet')
   -- (R45 playtest) the passage opens when he starts giving directions (line Config.Arrival.OpenAtLine), not at the very end
   local function opens(t0,s) local tl=Talk.Timelines and Talk.Timelines[s];local l=tl and tl[Config.Arrival.OpenAtLine];return t0+(l and l.start or Talk.Duration(s)) end
   if p:GetAttribute('EHMartyTalkedL3A') and (type(set)~='string' or set:sub(1,3)~='L3A' or type(at)~='number' or not okT or self:_Now()>=opens(at,set)) then done=true end
   -- (R45) the floor keeps its own clock for the talk, so the passage still opens if the listener leaves mid-talk
   if okT and type(at)=='number' and type(set)=='string' and set:sub(1,3)=='L3A' then
    local ends=opens(at,set);if not self._talkEndsAt or ends<self._talkEndsAt then self._talkEndsAt=ends end
   end
  end
  if self._talkEndsAt and self:_Now()>=self._talkEndsAt then done=true end
 end
 if done then self:_OpenPassage() end
end
function Floor:_OpenPassage()
 local b=Ref(self.Model,'L3TalkBarrier');if b then b.CanCollide=false end
 self.Model:SetAttribute('MetMartyAt',self:_Now());self._metAt=os.clock()
 self:_SetStage('Dosing')
end
-- he goes once the talk is over, nobody is near and nobody can see him (he is never seen walking off)
function Floor:_NpcStep()
 local npc=self._npc
 if not npc or not npc.Parent or not self._metAt or os.clock()-self._metAt<Config.Arrival.LeaveAfter then return end
 local pos=npc:GetPivot().Position+Vector3.new(0,3,0)
 -- (R53) someone idling by the lift may not keep him (and so hold back the roof Marty) for the whole floor
 if os.clock()-self._metAt<Config.Arrival.LeaveNearAfter then
  for _,p in self:_Crew()do local r=rootOf(p);if r and (r.Position-pos).Magnitude<Config.Arrival.LeaveDistance then return end end
 end
 if self:_Seen(pos,npc) or self:_Seen(pos+Vector3.new(0,-2.5,0),npc) then return end
 self._npcParent=npc.Parent;npc.Parent=nil;self.Model:SetAttribute('MartyLeftAt',self:_Now())
end
------------------------------------------------------------------ (R45) the grey face, then the payoff
function Floor:_ChamberStep()
 local zone=Ref(self.Model,'ChamberZone')
 self._inChamber={} -- (R45) rebuilt each step, so a player who left the game never holds the payoff up
 for _,p in Players:GetPlayers()do
  local r=rootOf(p);local inC=r~=nil and inside(zone,r.Position) and p:GetAttribute('EHLifeState')=='Alive'
  if (p:GetAttribute('EHL3InChamber')==true)~=inC then p:SetAttribute('EHL3InChamber',inC or nil) end
  self._inChamber[p]=inC or nil
 end
 local some=next(self._inChamber)~=nil;if some~=self._someBelow then self._someBelow=some;if self._stage=='Lift' then self:_Publish() end end
end
function Floor:_OpenBypass()
 if self._bypassOpen then return end
 local m=self.Model;local t=self:_Now();local G=Config.Grey
 self._bypassOpen=true;self._turns=Config.Work.BypassWheel
 if self._boothFigure==nil then self._boothFigure=G.Figure end
 -- (R45c) the hatch film drains while the grey face plays (the water loop stops at Lift)
 local hr=self:_ReachIn('Hatch');if hr and self._water then self._water:SetRestSpeed(hr.id,0,nil) end
 -- Reserve the booth only after the roof actor has retired. A chase keeps the room empty.
 local roof=self._marty
 local at=t+G.Delay
 local clear=roof and not roof:_OnLanding() and (roof.state=='Hidden' or roof.state=='Overhead' or roof.state=='Gone')
 -- (R78) with everybody down here with you there is nobody up there to see that he is in two places: he is always at that window
 if roof and not clear and not roof:_OnLanding() and roof.state~='Kill' and roof.state~='Closet' then
  local crew=self:_Crew();local all=#crew>0;for _,p in crew do if not self._inChamber[p] then all=false end end;clear=all
 end
 if clear then
  roof.huntArmed=nil;roof.noise=nil
  roof:Stop()
 end
 m:SetAttribute('BoothMartyAt',clear and self._boothFigure and at or nil)
 m:SetAttribute('BypassOpenAt',t);m:SetAttribute('GreyFaceAt',at)
 self:_Publish()
 task.delay(G.Delay+G.End,function()
  -- (R45) never complete while the run waits for a reconnect: the completion would be refused and lost
  while self._state=='Active' and self._context.IsSuspended() do task.wait(.5) end
  if self._state~='Active' then return end
  self._greyDoneAt=os.clock();self:_SetStage('Lift')
 end)
end
-- (R78, Ryan: 'remove the cutscene at the end'; 'he's back now ... Marty should be angry and consistently try to find you ... the goal is to
-- escape without him seeing') nothing takes your view any more. The hall lights die, he is back, and he does not stop looking
function Floor:_Payoff()
 if self._paid then return end
 self._paid=os.clock()
 self.Model:SetAttribute('Beat_LightsDie',self:_Now())
end
function Floor:_PayoffStep()
 if self._stage~='Lift' then return end
 if not self._paid then self:_Payoff() end
 if not self._lastRun and self._marty and os.clock()-self._paid>=Config.Hunts.Last and not self:InCut() then
  local ok,on=pcall(self._marty.Final,self._marty);self._lastRun=ok and on==true
  if not ok and not self._lastWarned then self._lastWarned=true;warn('[ElevatorHorror] Level 3 last run: '..tostring(on)) end
 end
end
-- (R60 A6) the lift opens for them once the camera is back from the payoff cut. No payoff at all: after LIFT_WAIT s in
-- Lift, counted here so suspended time never counts. A catch in progress ends first (A8), KILL_WAIT s at most.
local LIFT_WAIT,KILL_WAIT=.4,6 -- (R78: no cut to wait for)
function Floor:_FinishStep(dt)
 if self._stage~='Lift' or self._state~='Active' then return end
 self._liftFor=(self._liftFor or 0)+dt
 if self._liftFor<LIFT_WAIT then return end
 if self._marty and self._marty.state=='Kill' then
  self._killWait=(self._killWait or 0)+dt;if self._killWait<KILL_WAIT then return end
 end
 self:_Finish()
end
function Floor:_Finish()
 local t=os.clock();if t<(self._finishNext or 0) then return end
 self._finishNext=t+1 -- (refused, e.g. while the run changes phase: asked again a second later)
 local ok,code=self._context.CompleteObjective()
 if ok then self._state='Completed';self:_Publish()
 elseif not self._finishWarned then self._finishWarned=true;warn('[ElevatorHorror] Level 3 objective: '..tostring(code)) end
end
-- (Dec 25, Ryan: no bars) the header: Step.Header.Strokes strokes by anyone and it stays up. Before: each pump stroke pushes it up, it drains Step.Header.Decay %/s; latched (solo) it holds
function Floor:_Pressure()
 return self._latched and 100 or 100*(self._pumps or 0)/Config.Step.Header.Strokes
end
-- (R78, Ryan: 'guide the player more') the one thing to do next, in plain words (Config.Text)
function Floor:_Line2(st)
 local T=Config.Text;local k=st
 if st=='Dosing' and self._windows and self._windows._hasDose and not self._windows:Passed('Dose') then k='Dose'
 elseif st=='Samples' and self._tapCount>=NEED then k=self._analyse and 'Analysing' or 'Scope'
 elseif st=='Beds' and not self._boardRead then k='Board'
 elseif st=='Bypass' then
  local key=self:_KeyState();local free=key=='AtSpawn' or key=='Dropped'
  if self._bypassOpen then k='Out'
  elseif free then k=self._latched and 'Key' or 'Bypass'
  elseif not self._latched then k='Pump1'
  elseif key=='Carried' then k='Socket' else k='Wheel' end
 end
 return T[k] or T[st] or ''
end
-- a set piece on every screen (SetPieceController plays Config.Level3.Beats[name])
function Floor:_Beat(name)self.Model:SetAttribute('Beat_'..name,self:_Now()) end
------------------------------------------------------------------ prepare
function Floor:Prepare(context)
 assert(not self._context,'Already prepared');self._context=context
 local m=self.Model;local W=Config.Work
 m:SetAttribute('Stage','Arrival');m:SetAttribute('ExtractFanAt',nil);m:SetAttribute('FumesActive',true);m:SetAttribute('HallPower',1)
 -- the running filters (Filter 4 is out of service: it overflows later)
 self._order=table.clone(Config.Beds.Running)
 -- (Dec 27, Ryan: 'have the filters go back in order by looking at the board') a new order every round, written on the board
 for i=#self._order,2,-1 do local j=self._rng:NextInteger(1,i);self._order[i],self._order[j]=self._order[j],self._order[i] end
 m:SetAttribute('BedOrder',table.concat(self._order,','))
 -- (R45) black water: the reaches, the lure lamps (the near dosing work lamp starts lit)
 self._water=BlackWater.new(m);self._water:Prepare(context)
 if not Config.Light.Films then -- (Dec 25) only the two hall films are left, and they are scenery
  local keep={};for _,r in self._water._reaches do if r.folder:GetAttribute('Zone')=='Hall' then table.insert(keep,r) end end
  self._water._reaches=keep
 end
 self._water.OnLureOut=function(lamp)self:_LureOut(lamp)end
 for name,on in {DosingLure1=true,DosingLure2=false,SumpLure=false,HatchLure=false} do
  local l=Ref(m,name)
  if l then
   -- (R45b) a lamp without its tag would light but never draw the film (and never go out): tag it here
   game:GetService('CollectionService'):AddTag(l,'BWLure')
   l:SetAttribute('Lit',false);if on then BlackWater.SetLure(l,true) end
  end
 end
 -- (R45) Marty on the landing: the passage stays shut until a talk with him is over
 local mk=m:FindFirstChild('MartyMarkers');self._npc=mk and mk:FindFirstChild('Marty')
 -- (Dec 21 R53, Chinmay) replaces the Dec 14 rule: outside a chase Marty may be seen and heard here as the crew's
 -- supervisor. He briefs them on the landing, then leaves unseen (_NpcStep). The roof Marty waits until he has gone.
 if self._npc and Config.Arrival.Marty==false then self._npc.Parent=nil;self._npc=nil;self._shiftFirst=true end -- (Dec 25, Ryan) nobody to talk to here
 if self._npc then self._npc:SetAttribute('TalkSets','L3A');self._npc:SetAttribute('NoTurn',false) end
 local barrier=Ref(m,'L3TalkBarrier');if barrier then barrier.CanCollide=self._npc~=nil or self._shiftFirst==true end
 local HOLD_FOR={Crank=2,Lever=1.5,Pump=2} -- (R45b phone pass: was 3/2/3, plus InteractionService's .5 s)
 local function job(id,refName,label,def,can,done)
  -- (Dec 6, Ryan: 'remove the circle dot thing, just hold') cranks, levers and pumps are plain holds on Floor 3
  if def.mode and HOLD_FOR[def.mode] then def.holdDuration=def.holdDuration or HOLD_FOR[def.mode];def.mode=nil;def.work=nil;def.rate=nil;def.decay=nil;def.sustain=nil;def.pumpGap=nil end
  def.interactionId=id;def.target=Refs.Get(m,refName);def.label=label;def.allowedRunPhases={FloorActive=true}
  -- (R45c phone pass) small switches, taps and valves get aim slack (InteractionController reads EHAimAssist)
  local sz=def.target.Size;if math.max(sz.X,sz.Y,sz.Z)<2.5 and def.target:GetAttribute('EHAimAssist')==nil then def.target:SetAttribute('EHAimAssist',.8) end
  def.canUse=function(player)
   if self._state~='Active' or context.IsSuspended() then return false,'Unavailable' end
   if self:InCut() then return false,'Unavailable' end -- (R45b) nothing is worked while a camera cut plays
   return can(player)
  end
  def.complete=function(player)
   if self._state~='Active' or context.IsSuspended() then return false,'Unavailable' end
   local ok,why=can(player);if not ok then return false,why or 'Unavailable' end
   return done(player)
  end
  self._jobs=self._jobs or {};self._jobs[id]=def
  context.RegisterInteraction(def)
 end
 local function at(stage)return self._stage==stage end
 local function pos(ref)local t=Ref(m,ref);return t and t.Position end
 -- (Dec 11 tasks) stepped jobs (Floors.StepHold): a few short holds on the real prop, judged against its gauge. can()
 -- is the job's own gate (stage, film, key); StepHold judges the moment a step starts and the moment it lands.
 self._stepJobs={}
 local S=Config.Step;local T=Config.Text
 local function stepJob(id,refName,stage,def,can)
  def.id=id;def.target=Refs.Get(m,refName);def.now=function()return self:_Now() end
  local sh=StepHold.new(def);sh.stage=stage;self._stepJobs[id]=sh
  job(id,refName,def.firstLabel or 'USE',{holdDuration=def.hold or Config.Holds.Step}, -- (R60) a heavier job may ask for a longer step
   function(player)local ok,why=can(player);if not ok then return false,why end;return sh:Can(player) end,
   function(player)return sh:Land(player) end)
  sh:_Spin();sh:Refresh() -- (after RegisterInteraction, which sets the target's label and work attributes)
  return sh
 end
 -- 1 dosing valve: quarter-turns; each throws the pressure needle up and it settles. A turn in the red kicks back.
 local DS=S.Dosing
 stepJob('BW3DosingValve','DosingValve','Dosing',{steps=DS.Turns,spin=true,firstLabel='SHUT VALVE',
  label=function(j)return string.format(T.ValveTurn,math.min(j.step+1,DS.Turns),DS.Turns) end,
  step=function()self:_Beat('StepValve') end,
  done=function()self:_Noise(pos('DosingValve'),.5);self:_Next();return true,'Shut' end},
  function()
   if not at('Dosing') then return false,'Unavailable' end
   if self._windows and not self._windows:Passed('Dose') then return false,'NeedDose' end -- (Dec 14 f3windows) the dose first
   if not self:_DosingValveReady() then return false,'BlackWater' end
   return true
  end)
 -- 1b (R45) the far work lamp: the film runs to it and leaves the valve
 job('BW3DosingLamp','DosingLampSwitch','WORK LAMP',{holdDuration=Config.Holds.Lamp},
  function()return at('Dosing') and self:_DosingLampReady(),'Unavailable' end,
  function()
   local l=Ref(m,'DosingLure2');if l then l:SetAttribute('LureSeconds',Config.Light.WorkLampSeconds);BlackWater.SetLure(l,true) end
   -- (Dec 11 fix: 'cant press E, it cycles between the 2 tasks') the film always draws off the valve while the lamp
   -- burns, even if it cannot reach the lamp along its path, and the lamp always goes out on time. Before this, a lamp
   -- off the film's path stayed lit forever with the film on the valve: no valve prompt, no lamp prompt, no way on.
   local r=self:_ReachIn('Dosing');if r then self._water:SetRest(r.id,Config.Light.DosingRest) end
   self._lampSerial=(self._lampSerial or 0)+1;local serial=self._lampSerial
   task.delay(Config.Light.WorkLampSeconds+1,function()
    if self._state=='Stopped' or self._lampSerial~=serial or not l then return end
    if BlackWater.SetLure(l,false) then self:_LureOut(l) end
   end)
   m:SetAttribute('LureOn_DosingLure2',self:_Now());self:_Publish();return true,'On'
  end)
 -- 2 samples: the taps in TAPS (hold), then the analyser (stay near it while it runs)
 for _,i in TAPS do
  job('BW3Tap'..i,'SampleTap'..i,'TAKE SAMPLE',{holdDuration=Config.Holds.Sample},
   function()if not at('Samples') or self._taps[i] then return false,'Unavailable' end;return true end,
   function(player)
    local have=self._bottles and self._bottles[player]
    if have and have.state=='Full' then self:_Toast(player,Config.Text.HandsFull);return false,'HandsFull' end
    if not have then self:_Bottle(player,'Empty');m:SetAttribute('Glass'..i..'At',self:_Now());return true,'Glass' end -- (the glass first)
    if self._windows and not self._windows:Passed('Jar'..i) then return self._windows:Open(player,'Jar'..i) end -- (R69) turn the bottle in the light first
    self._taps[i]=player.UserId
    self:_Bottle(player,'Full',i)
    m:SetAttribute('Tap'..i..'At',self:_Now())
    self:_Noise(pos('SampleTap'..i),.25)
    self:_Publish();return true,'Taken'
   end)
 end
 -- (R110) the chute on the side of the analyser: the bottle goes in, and you see it stand behind the glass
 job('BW3Chute','SampleChute','PUT BOTTLE IN',{holdDuration=Config.Holds.Sample},
  function(player)
   if not at('Samples') then return false,'Unavailable' end
   local b=self._bottles and self._bottles[player];if not b or b.state~='Full' then return false,'NeedBottle' end;return true
  end,
  function(player)
   self:_Bottle(player,nil)
   self._tapCount+=1
   m:SetAttribute('ChuteN',self._tapCount);m:SetAttribute('ChuteAt',self:_Now())
   self:_Noise(pos('SampleChute'),.25);self:_Publish();return true,'In'
  end)
 job('BW3Analyse','Analyser','RUN SAMPLES',{holdDuration=Config.Holds.Analyse},
  function()if not at('Samples') or self._analyse then return false,'Unavailable' end;if self._tapCount<NEED then return false,'NeedSamples' end;return true end,
  function(player)
   if self._windows and not self._windows:Passed('Scope') then return self._windows:Open(player,'Scope') end -- (Dec 14 f3windows) match the trace first
   self._analyse={progress=0,started=os.clock()};m:SetAttribute('AnalyseStartedAt',self:_Now())
   self:_Publish();return true,'Started'
  end)
 -- 3 beds: a lever pull per running stand, in the order on the board (Dec 27)
 for i=1,6 do
  if i~=4 then
   stepJob('BW3Bed'..i,'BedStand'..i,'Beds',{steps=1,spin=true,firstLabel='SHUT FILTER',
    check=function(j,phase)if phase=='land' and self._order[self._bedIdx]~=i then return 'WrongBed' end end,
    kick=function(j,player)self:_WrongBed(player,i);return 0 end,
    done=function()
     self:_Noise(pos('BedStand'..i),.35)
     self._beds[i]=true;self._bedIdx+=1;m:SetAttribute('Bed'..i..'ShutAt',self:_Now())
     if self._bedIdx>#self._order then self:_Next() else self:_Publish() end
     return true,'Shut'
    end},
    function()if not at('Beds') or self._beds[i] then return false,'Unavailable' end;return true end)
  end
 end
 -- 4 filter 4: a few heaves on the wheel
 local F4=S.Filter4
 stepJob('BW3F4Wheel','F4Wheel','Filter4',{steps=F4.Heaves,spin=true,firstLabel='SHUT FILTER 4',
  label=function(j)return string.format(T.Heave,math.min(j.step+1,F4.Heaves),F4.Heaves) end,
  step=function()self:_Beat('StepHeave') end,
  done=function()m:SetAttribute('Bed4ShutAt',self:_Now());self:_Noise(pos('F4Wheel'),1);self:_Next();return true,'Shut' end},
  function()
   if not at('Filter4') then return false,'Unavailable' end
   if self:_F4Covered() then return false,'BlackWater' end
   return true
  end)
 -- 4a (R45b) the sump lamp: the overflow runs back to the drain under it
 job('BW3SumpLamp','SumpLampSwitch','SUMP LAMP',{holdDuration=Config.Holds.Lamp},
  function()return at('Filter4') and self:_ReachIn('Filter4')~=nil and not self:_LureLit('SumpLure'),'Unavailable' end,
  function()
   local l=Ref(m,'SumpLure');if l then l:SetAttribute('LureSeconds',Config.Light.SumpLampSeconds);BlackWater.SetLure(l,true) end
   m:SetAttribute('LureOn_SumpLure',self:_Now());self:_Publish();return true,'On'
  end)
 -- 6b (R45c) the hatch lamp: the hatch film runs back to the drain under it (never required)
 -- (only when the switch and its lamp are both authored: a template without them still loads)
 if Ref(m,'HatchLampSwitch') and Ref(m,'HatchLure') then
  job('BW3HatchLamp','HatchLampSwitch','HATCH LAMP',{holdDuration=Config.Holds.Lamp},
   function()return at('Bypass') and not self._bypassOpen and not self:_LureLit('HatchLure'),'Unavailable' end,
   function()
    local l=Ref(m,'HatchLure');l:SetAttribute('LureSeconds',Config.Light.HatchLampSeconds);BlackWater.SetLure(l,true)
    m:SetAttribute('LureOn_HatchLure',self:_Now());self:_Publish();return true,'On'
   end)
 end
 -- 4b power (Floor 4's breakers): the Filter 4 overflow trips the hall; four levers on the cabinets, in the dark
 -- (R60 A1) any order: the dark, the walk and the hall's black water are the job, not a number to find
 for i=1,4 do
  stepJob('BW3Breaker'..i,'Breaker'..i,'Power',{steps=1,firstLabel='RESET BREAKER',hold=Config.Holds.Breaker,
   done=function()
    self._breakers[i]=true;self._breakerCount+=1;m:SetAttribute('HallPart',self._breakerCount);m:SetAttribute('Breaker'..i..'At',self:_Now())
    self:_Noise(pos('Breaker'..i),.7)
    if self._breakerCount>=4 then self:_Next() else self:_Publish() end
    return true,'Reset'
   end},
   function()if not at('Power') or self._breakers[i] then return false,'Unavailable' end;return true end)
 end
 -- 5 the extract fan: pump the primer, then the fan spins up and the fumes thin
 -- (Dec 11 tasks) primer strokes fill the sight gauge, then START while the sweeping mark is in the green (a misfire
 -- bangs and costs a stroke)
 local FS=S.Fan
 stepJob('BW3FanPrime','FanStarter','Vent',{steps=FS.Strokes+1,firstLabel='PRIME FAN',
  label=function(j)if j.step>=FS.Strokes then return T.FanStart end;return string.format(T.FanPrime,j.step+1,FS.Strokes) end,
  step=function()self:_Beat('StepFan') end,
  done=function()
   m:SetAttribute('ExtractFanAt',self:_Now()+Cinematic.LEAD+.6);self:_Noise(pos('FanStarter'),1)
   -- (R45c) the fumes really clear once the fan is up to speed (they drained stamina for the rest of the floor)
   task.delay(Cinematic.LEAD+.6+Config.Fumes.FanSpinUp,function()if self._state~='Stopped' then m:SetAttribute('FumesActive',false) end end)
   self:_Cut('FanStart')
   self:_Next();return true,'Started'
  end},
  function()return at('Vent'),'Unavailable' end)
 -- (Dec 25, Ryan: 'the ladder physics are horrible') the hatch ladder is one press: Glide carries you down or up it
 local LG=require(script.Parent.Glide)
 for _,l in {{'HatchClimbTop','CLIMB DOWN',true},{'HatchClimbBottom','CLIMB UP',false}} do
  local target=Ref(m,l[1])
  if target then
   target:SetAttribute('EHAimAssist',1.4) -- (Dec 27) looking roughly at the hatch is enough
   context.RegisterInteraction({interactionId='BW3'..l[1],target=target,interactionType='Panel',label=l[2],holdDuration=.05,quick=true,requiresLineOfSight=false,allowedRunPhases={FloorActive=true},
    canUse=function(player)
     -- (Dec 27, Ryan: 'sometimes it doesn't work, this should NEVER happen') it also works once the floor is done (it used to
     -- go dead then, with people still in the chamber) and in a cut; a plain tap is enough
     if self._state=='Stopped' or LG.Busy(player) or player:GetAttribute('EHHiding') then return false,'Unavailable' end
     if m:GetAttribute('MF3DownAt')~=nil then return false,'Unavailable' end -- (R87) he is on it
     local r=rootOf(player);if not r then return false,'Unavailable' end
     return true
    end,
    complete=function(player)
     local r=rootOf(player);local h=player.Character and player.Character:FindFirstChildOfClass('Humanoid')
     if not r or not h or h.Health<=0 then return false,'Unavailable' end
     local top,low=Ref(m,'HatchClimbTop').Position,Ref(m,'HatchClimbBottom').Position
     local y=h.HipHeight+r.Size.Y/2
     local fT,fB=Config.Ladder.TopFloor,Config.Ladder.BottomFloor
     local x,z=top.X,top.Z
     local function at(yy,zz,back)return CFrame.lookAlong(Vector3.new(x,yy,zz),Vector3.new(0,0,back and -1 or 1)) end
     local off=top.Y-Config.Ladder.TopAt
     -- (Dec 27, Ryan) you face the ladder the whole way and still do when you let go: you back off it, no turning round
     local down={at(fT+off+y,z,false),at(fB+off+y,z,false),at(fB+off+y,z-1.6,false)}
     local up={at(fB+off+y,z,false),at(fT+off+y+.6,z,false),at(fT+off+y,z-3.6,false)}
     return LG.Go(player,{kind='ladder',seconds=Config.Ladder.Seconds,points=l[3] and down or up}),'Climbed'
    end})
  end
 end
 -- 6 the bypass: key item + socket, wheel (crank, needs header pressure), header pump (decays)
 context.RegisterItem(Config.KeyItemId,Config.KeyKind,Refs.Get(m,'BypassKey'),{hold=Config.Holds.Key,label='TAKE KEY',
  canUse=function()return self._stage=='Bypass' and not self:InCut(),'Unavailable' end}) -- (R45b) the key waits on its hook for the bypass job
 context.RegisterSocket(Config.KeySocketId,Config.KeyKind,Refs.Get(m,'BypassStand'),{label='USE KEY'})
 Refs.Get(m,'BypassKey'):SetAttribute('EHInteractionLabel','TAKE KEY')
 for _,n in {'BypassKey','BypassStand'} do local t=Refs.Get(m,n);if t:GetAttribute('EHAimAssist')==nil then t:SetAttribute('EHAimAssist',.8) end end
 self._scope:Add(Refs.Get(m,'BypassStand'):GetAttributeChangedSignal('EHInstalledItem'):Connect(function()self:_Publish() end))
 self._scope:Add(Refs.Get(m,'BypassKey'):GetAttributeChangedSignal('EHItemState'):Connect(function()self:_Publish();self:_WatchKey() end))
 -- (Dec 11 tasks) twin gauges: the header pump fills the console gauge (a stroke over 100 % trips the relief valve
 -- back to Relief %), the wheel below turns only while its gauge is green (a solo player's header latches, _Step)
 local HP,WH=S.Header,S.Wheel
 stepJob('BW3BypassWheel','BypassWheel','Bypass',{steps=WH.Turns,spin=true,hold=WH.Hold,firstLabel='TURN',
  label=function(j)return string.format(T.WheelTurn,math.min(j.step+1,WH.Turns),WH.Turns) end,
  check=function()if not self._latched then return 'NeedPressure' end end,
  kick=function(j,player)self:_Toast(player,T.NoPressure);return 0 end,
  step=function(j)self._turns=j.step;self:_Beat('StepWheel');self:_Noise(pos('BypassWheel'),.6);self:_Publish() end,
  done=function()self:_Noise(pos('BypassWheel'),1);self:_OpenBypass();return true,'Open' end},
  function()
   if not at('Bypass') or self._bypassOpen then return false,'Unavailable' end
   if Refs.Get(m,'BypassStand'):GetAttribute('EHInstalledItem')~=Config.KeyItemId then return false,'NeedKey' end
   return true
  end)
 stepJob('BW3Header','HeaderPump','Bypass',{firstLabel='PUMP',
  label=function()return string.format(T.Pump,math.min((self._pumps or 0)+1,HP.Strokes),HP.Strokes) end,
  step=function()
   self._pumps=(self._pumps or 0)+1;self._latched=self._pumps>=HP.Strokes or nil
   self:_Beat('StepPump');self:_Noise(pos('HeaderPump'),.3);self:_Publish()
  end},
  function()return at('Bypass') and not self._latched,'Unavailable' end)
 -- (Dec 14 f3windows) the window jobs: the dosing pump (before the valve) and the analyser's scope (before the run)
 self._windows=Level3Windows.new(self)
 local okWin,errWin=pcall(function()self._windows:Prepare(context)end)
 if not okWin then warn('[ElevatorHorror] Level 3 windows unavailable: '..tostring(errWin));self._windows=nil end
 -- Marty (separate machine)
 local okM,errM=pcall(function()
  local MartyF3=require(script.Parent.MartyF3)
  self._marty=MartyF3.new(self);self._marty:Prepare(context)
 end)
 if not okM then warn('[ElevatorHorror] Level 3 Marty unavailable: '..tostring(errM));self._marty=nil end
 -- side routes: crawlable vents (never part of the job chain; Marty does not target anyone inside)
 local okV,errV=pcall(function()self:_PrepareVents(context)end)
 if not okV then warn('[ElevatorHorror] Level 3 vents unavailable: '..tostring(errV)) end
 -- closets you can hide in (HideSpots; Marty skips anyone hidden)
 local okH,errH=pcall(function()require(script.Parent.HideSpots).Prepare(self,context)end)
 if not okH then warn('[ElevatorHorror] Level 3 hide spots unavailable: '..tostring(errH)) end
 self:_Publish()
 local acc=0
 self._scope:Add(RunService.Heartbeat:Connect(function(dt)
  acc+=dt;if acc<.2 then return end;local step=acc;acc=0
  local ok,err=pcall(self._Step,self,step);if not ok then warn('[ElevatorHorror] Level 3 step: '..tostring(err)) end
 end))
 -- (Dec 11 tasks) the current stage's StepHold gauges and prompt labels, about 12 times a second
 local accG=0
 self._scope:Add(RunService.Heartbeat:Connect(function(dt)
  accG+=dt;if accG<1/12 then return end;accG=0
  if self._state~='Active' then return end
  for _,sh in self._stepJobs do if sh.stage==self._stage then local ok,err=pcall(sh.Refresh,sh);if not ok and not self._gaugeWarned then self._gaugeWarned=true;warn('[ElevatorHorror] Level 3 gauge: '..tostring(err)) end end end
 end))
end
------------------------------------------------------------------ step (5 Hz)
function Floor:_Step(dt)
 -- the floor is complete (_FinishStep); the crew is on its way into the lift
 if self._state=='Completed' and not self._context.IsSuspended() then
  self:_ChamberStep();self:_PayoffStep();self:_HideStep()
  if self._marty and self._marty.final then pcall(self._marty.Step,self._marty,dt) end -- (Dec 25) the last run to the lift
  return
 end
 if not self:_Live() then
  return
 end
 -- (R60 A2) a pause (someone reconnecting) is not idle time
 local m=self.Model
 -- (R45) arrival: the passage opens when a talk with Marty is over (no Marty: after a moment, as before)
 if self._stage=='Arrival' then
  if self._npc then self:_ArrivalStep() elseif not self._shiftFirst or os.clock()-self._activeAt>=Config.Arrival.ShiftSeconds then self:_OpenPassage() end -- (no landing Marty in the template: open at once)
 end
 self:_NpcStep()
 -- at Lift the black water is done with them: stop it once (clears torch blocks, haze and film slowdowns)
 if self._water and self._stage=='Lift' then
  if not self._waterStopped then self._waterStopped=true;pcall(function()self._water:Stop()end) end
 elseif self._water then self._water:Step(dt) end
 self:_DosingStep();self:_F4Step();self:_HatchStep();self:_ChamberStep();self:_PayoffStep();self:_HideStep();self:_BoardStep();self:_BottleStep();self:_FinishStep(dt)
 -- the analyser runs while someone stands close to it
 local a=self._analyse
 if a and self._stage=='Samples' then
  local t=Ref(m,'Analyser');local near=false
  if t then for _,p in self:_Crew()do local r=rootOf(p);if r and (r.Position-t.Position).Magnitude<Config.Analyse.Range then near=true break end end end
  local before=math.floor(a.progress)
  if near then a.progress=math.min(100,a.progress+dt*100/Config.Analyse.Seconds) end
  m:SetAttribute('AnalyseProgress',a.progress)
  if a.progress>=100 then
   self._analyse=nil;self._analysed=true
   local r=nil -- (Dec 13) no radio line for the analyser result
   self:_Next()
  elseif math.floor(a.progress)~=before then self:_Publish() end
 end
 -- the header (StepHold strokes, Floor:_Pressure): a solo player's header latches. Wheel turns and pump noise
 -- are counted by the StepHold jobs since Dec 11.
 if self._stage=='Bypass' then
  local p=self:_Pressure()
  m:SetAttribute('HeaderPressure',p)
 end
 if self._marty then local ok,err=pcall(self._marty.Step,self._marty,dt);if not ok and not self._martyWarned then self._martyWarned=true;warn('[ElevatorHorror] Level 3 Marty step: '..tostring(err)) end end
end
------------------------------------------------------------------ lifecycle
function Floor:Activate()
 assert(self._context);self._state='Active';self._activeAt=os.clock()
 self.Model:SetAttribute('ActivatedAt',self:_Now())
 if self._context.SetStatus then self._context.SetStatus('LEVEL 3') end
 if self._marty then pcall(self._marty.Activate,self._marty) end
 -- (Dec 6, Ryan) no arrival camera cut: the lift doors open straight onto the landing, you keep your own view
 self:_Publish()
end
-- camera cuts (Utilities.Cinematic). Marty holds still while one plays so nothing happens off camera.
function Floor:_Cut(id)
 local ok,err=pcall(Cinematic.Play,self.Model,id)
 if not ok then warn('[ElevatorHorror] Level 3 cut '..id..': '..tostring(err)) return end
 self._cutUntil=os.clock()+Cinematic.LEAD+(CUT[id] or 5)
end
function Floor:InCut()return os.clock()<(self._cutUntil or 0) end
function Floor:GetObjectiveSnapshot()return {status=self._state,progress=self:_StageIndex()-1}end
function Floor:OnParticipantStateChanged(snapshot)self._participants=snapshot.participants end
function Floor:Stop()
 if self._marty then pcall(self._marty.Stop,self._marty) end
 if self._water then pcall(function()self._water:Stop()end) end
 if self._npc and self._npcParent and not self._npc.Parent then self._npc.Parent=self._npcParent end
 for _,p in Players:GetPlayers()do if p:GetAttribute('EHSample') then pcall(function()require(script.Parent.HandProp).Clear(p) end) end;for _,a in {'EHSample','EHOwnTargets','EHOwnText','EHL3InChamber','EHMartyTalkedL3A','EHL3Toast'} do p:SetAttribute(a,nil) end end
 self._state='Stopped';self.Model:SetAttribute('TaskActive',false);self._scope:Destroy()
end
function Floor:Destroy()self:Stop()end
-- STUDIO ONLY (ElevatorService's ElevatorDebug BindableFunction: "L3:<cmd>")
--   Stage=<name>   jump to a stage (earlier jobs count as done)     State   one-line dump
--   Marty=<state>  force Marty's state (Hunt, Hidden, Overhead)     Scare=<id>  send a scripted scare (crawl, window, scream, reflect, sweep)
--   Do=<interactionId>  finish that job now (BW3F4Wheel, BW3FanPrime, BW3Bed2...)
--   Open   (R45) the bypass opens now (grey face timer, then Lift)     Payoff  (R45) play the payoff cut now
function Floor:Debug(cmd)
 if not RunService:IsStudio() then return 'StudioOnly' end
 local k,v=string.match(cmd,'^(%w+)=(%w+)$')
 if k=='Stage' and table.find(STAGES,v) then
  local idx=table.find(STAGES,v)
  local function past(name)return idx>(table.find(STAGES,name) or math.huge) end -- (R45c) by name, so the order can change
  if past('Arrival') then local b=Ref(self.Model,'L3TalkBarrier');if b then b.CanCollide=false end;self._metAt=self._metAt or os.clock() end
  if past('Dosing') and self._water then local r=self:_ReachIn('Dosing');if r then self._water:SetRest(r.id,0) end end
  if past('Vent') then self.Model:SetAttribute('ExtractFanAt',self:_Now());self.Model:SetAttribute('FumesActive',false) end
  if past('Samples') then self._tapCount=NEED;self.Model:SetAttribute('ChuteN',NEED);for p in table.clone(self._bottles or {}) do self:_Bottle(p,nil) end;for _,i in TAPS do self._taps[i]=self._taps[i] or 0 end;self._analysed=true end
  if past('Beds') then for _,i in self._order do self._beds[i]=true end;self._bedIdx=#self._order+1 end
  if past('Filter4') and self._water then local r=self:_ReachIn('Filter4');if r then self._water:SetRest(r.id,0) end end
  if past('Power') then for i=1,4 do self._breakers[i]=true end;self._breakerCount=4 end
  self:_SetStage(v);return 'Stage '..v
 elseif k=='Marty' and self._marty then return tostring(self._marty:Force(v))
 elseif k=='Scare' and self._marty then return tostring(self._marty:Scripted(v,true))
 elseif k=='Do' and self._jobs and self._jobs[v] then
  -- finish a job as the first player (crank/pump work is skipped)
  local p=Players:GetPlayers()[1];if not p then return 'NoPlayer' end
  -- (Dec 11 tasks) a StepHold job is finished whole (every step, no gauge checks); the header pump just latches
  local sh=self._stepJobs and self._stepJobs[v]
  if v=='BW3Header' then self._latched=true;self:_Publish();return 'Latched' end
  if sh then return tostring((sh:Finish(p))) end
  return table.concat({tostring((self._jobs[v].complete(p)))},' ')
 elseif cmd=='Order' then return table.concat(self._order,',')
 elseif cmd=='Hide' then -- (R110) the first player gets into the nearest place to hide
  local p=Players:GetPlayers()[1];local r=p and rootOf(p);local best,bd;for _,s in self._hideSpots or {} do local d=r and (s.door.Position-r.Position).Magnitude or 1e9;if not bd or d<bd then best,bd=s,d end end
  return best and tostring((best.hide(p))) or 'none'
 elseif cmd=='Leave' then -- (R112) and out again
  for _,x in self._hideSpots or {} do if x.who then pcall(x.out,x.who,true) end end;return 'Left'
 elseif cmd=='Open' then self:_OpenBypass();return 'Open'
 elseif cmd=='Payoff' then self._greyDoneAt=self._greyDoneAt or os.clock();self:_Payoff();return 'Payoff'
 elseif cmd=='State' then
  return string.format('stage=%s taps=%d beds=%d/%d turns=%d pressure=%.0f latched=%s marty=%s',self._stage,self._tapCount,self._bedIdx-1,#self._order,self._turns,
   self._stage=='Bypass' and self:_Pressure() or 0,tostring(self._latched),self._marty and self._marty:Describe() or '-')
 end
 return 'Unknown'
end
return Floor
