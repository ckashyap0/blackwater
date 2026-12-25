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
-- prop's in-world gauge (Level3.07_StepGauges; the dead HeaderScreen is scenery); a refused step kicks back with noise (Config.Step)
local StepHold=require(script.Parent.StepHold)
local Level3Windows=require(script.Parent.Level3Windows) -- (Dec 14 f3windows) the pop-up window jobs (Dose, Scope); hooks marked (Dec 14 f3windows)
local CUT={Arrival=5.7,Filter4=4.7,FanStart=4.3,Payoff=6.2} -- shot seconds + fades (Config.Cinematics.Level3)
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local function Ref(root,name)return Refs.Find(root,name)end
local STAGES=Config.Stages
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
  _breakers={},_breakerCount=0,_inChamber={},_lastMove=setmetatable({},{__mode='k'})},Floor)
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
 -- (Dec 11 tasks) Filter 4's overflow surges run on this clock (the first one comes Step.Filter4.Surge[1] s in)
 if stage=='Filter4' then self._f4T0=self:_Now();self.Model:SetAttribute('F4SurgeAt',self._f4T0) end
 if self._marty then pcall(self._marty.OnStage,self._marty,stage) end
 local tape={Dosing='T1'} -- (Dec 13, Ryan) one radio line on this floor, at the start
 -- the hall power: off for the whole Power job (emergency light only), back on when the last breaker is set
 self.Model:SetAttribute('HallPower',stage=='Power' and 0 or 1)
 if stage=='Power' then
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
 if st=='Arrival' then text=Config.Text.Arrival -- (R47, owner) no outline on Marty: no outline on people, same as Floors 5 and 4
 elseif st=='Dosing' then
  -- (Dec 11: 'it just cycles between the 2 tasks') the film chases torches back and forth across the valve, so once it
  -- has covered the valve the objective stays on the lamp until the lamp is lit, instead of flipping with every pass
  if self:_DosingCovered() then self._dosingFilmSeen=true end
  if self._dosingFilmSeen and not self:_LureLit('DosingLure2') then
   if self:_DosingShown() then text=Config.Text.DosingFilm;targets={'DosingLampSwitch'}
   else text=Config.Text.DosingWatch end
  elseif self:_LureLit('DosingLure2') then text=Config.Text.DosingGo;targets={'DosingValve'} -- (R45 playtest) say the lamp buys time
  else text=Config.Text.Dosing;targets={'DosingValve'} end
 elseif st=='Samples' then
  if self._tapCount<NEED then
   text=string.format(Config.Text.Samples,self._tapCount,NEED)
   for _,i in TAPS do if not self._taps[i] then table.insert(targets,'SampleTap'..i) end end
  elseif self._analyse then text=string.format(Config.Text.Analysing,math.floor(self._analyse.progress));targets={'Analyser'}
  else text=Config.Text.SamplesLab;targets={'Analyser'} end
 elseif st=='Beds' then
  text=string.format(Config.Text.Beds,self._order[self._bedIdx] or 0,self._bedIdx-1) -- (Dec 12 QA) names the next filter
  local nxt=self._order[self._bedIdx];if nxt then targets={'BedBoard','BedStand'..nxt} end -- (R59) the wheel too: the line already names it
 elseif st=='Filter4' then
  -- (Dec 11) like the dosing room: once the overflow has covered the wheel, the objective stays on the sump lamp
  if self:_F4Covered() then self._f4FilmSeen=true end
  if self._f4FilmSeen and not self:_LureLit('SumpLure') then text=Config.Text.Filter4Film;targets={'SumpLampSwitch'}
  elseif self:_LureLit('SumpLure') then text=Config.Text.Filter4Go;targets={'F4Wheel'}
  else text=Config.Text.Filter4;targets={'F4Wheel'} end
 elseif st=='Power' then
  text=string.format(Config.Text.Power,self._breakerCount)
  for i=1,4 do if not self._breakers[i] then table.insert(targets,'Breaker'..i) end end
 elseif st=='Vent' then
  text=Config.Text.Vent;targets={'FanStarter'} -- (R45) the primer is a plain hold since Dec 6: no pump percentage
 elseif st=='Bypass' then
  local key=self:_KeyState()
  if self._bypassOpen then text=Config.Text.BypassOpen;targets={'HatchLadder'} -- (R59) the way out
  elseif self._turns>0 or key=='Installed' then
   text=string.format(Config.Text.Wheel,self._turns);targets={'BypassWheel'}
   if self:_Pressure()<Config.Header.WheelNeeds and not self._latched then text=text..' · '..string.format(Config.Text.Header,math.floor(self:_Pressure())) ;table.insert(targets,'HeaderPump') end
  elseif key=='Carried' then text=Config.Text.KeyDown;targets={'BypassStand'}
  elseif key=='Dropped' then text=Config.Text.KeyDropped;targets={'BypassKey'}
  -- (Dec 12 QA) solo: the header first (it latches), then the key, so the mezzanine is one trip
  elseif #self:_Crew()<=1 and not self._latched and Config.Text.KeyOnHookSolo then text=Config.Text.KeyOnHookSolo;targets={'HeaderPump'}
  else text=Config.Text.KeyOnHook;targets={'BypassKey'} end
  -- (R45c) the hatch film: a side job for whoever is free
  if not self._bypassOpen and self._hatchOn and self:_HatchCovered() and not self:_LureLit('HatchLure') then text=text..' · '..Config.Text.HatchFilm;table.insert(targets,'HatchLampSwitch') end
 else text=Config.Text.Lift;targets={'ControlBox'} end
 if self._windows then text,targets=self._windows:Objective(st,text,targets) end -- (Dec 14 f3windows)
 local enable=self._context.SetInteractionEnabled
 if enable then
  local live=self._state=='Active'
  enable('BW3DosingValve',live and st=='Dosing' and self:_DosingValveReady()) -- (R46) no prompt under the film
  enable('BW3DosingLamp',live and st=='Dosing' and self:_DosingLampReady())
  for _,i in TAPS do enable('BW3Tap'..i,live and st=='Samples' and not self._taps[i]) end
  enable('BW3Analyse',live and st=='Samples' and self._tapCount>=NEED and not self._analyse)
  for i=1,6 do if i~=4 then enable('BW3Bed'..i,live and st=='Beds' and not self._beds[i]) end end
  enable('BW3F4Wheel',live and st=='Filter4' and not self:_F4Covered()) -- (Dec 11) no E prompt under the film
  enable('BW3SumpLamp',live and st=='Filter4' and not self:_LureLit('SumpLure'))
  enable('BW3HatchLamp',live and st=='Bypass' and self._hatchOn==true and not self._bypassOpen and not self:_LureLit('HatchLure')) -- (Dec 12 QA) crews of 3+ only (Dec 13 multiplayer: latched when the film comes up, so the lamp stays if the crew shrinks)
  -- (R45b playtest) the key stays on its hook until the bypass job; HIDE only shows while Marty can hunt
  if self:_KeyState()=='AtSpawn' then enable(Config.KeyItemId,live and st=='Bypass') end
  if self._hideSpots then
   local on=live and self:HideAllowed()
   for _,s in self._hideSpots do if not s.who then enable('BW3Hide'..s.id,on) end end
  end
  enable('BW3FanPrime',live and st=='Vent')
  for i=1,4 do enable('BW3Breaker'..i,live and st=='Power' and not self._breakers[i]) end
  enable('BW3BypassWheel',live and st=='Bypass')
  enable('BW3Header',live and st=='Bypass')
  if self._windows then self._windows:Enable(enable,live) end -- (Dec 14 f3windows) (after the floor's own enables)
 end
 m:SetAttribute('TaskText',text)
 m:SetAttribute('TaskTargets',table.concat(targets,','));m:SetAttribute('TaskTarget',targets[1] or '')
 m:SetAttribute('TaskCount',#STAGES);m:SetAttribute('TaskIndex',self:_StageIndex())
 m:SetAttribute('TaskActive',self._state=='Active' or self._state=='Completed');m:SetAttribute('Stage',st)
 m:SetAttribute('SamplesTaken',self._tapCount);m:SetAttribute('BedsShut',self._bedIdx-1);m:SetAttribute('WheelTurns',self._turns)
 m:SetAttribute('TaskRevision',(m:GetAttribute('TaskRevision') or 0)+1)
end
------------------------------------------------------------------ the bypass key and header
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
-- (Dec 11 tasks) a wrong filter: the lever is pulled, the stand clanks loud enough to bring Marty and every filter
-- opens again (the board un-dims, the levers swing back)
function Floor:_WrongBed(player,i)
 local m=self.Model
 self._beds={};self._bedIdx=1
 for _,k in Config.Beds.Running do
  m:SetAttribute('Bed'..k..'ShutAt',nil)
  local j=self._stepJobs and self._stepJobs['BW3Bed'..k];if j then j:Reset() end
 end
 local st=Ref(m,'BedStand'..i)
 self:_Toast(player,Config.Text.WrongBed);m:SetAttribute('WrongBedAt',self:_Now());self:_Beat('BedWrong');self:_Noise(st and st.Position,1)
 self:_Publish()
end
local HUNTING={Telegraph=true,Drop=true,Hunt=true,Search=true}
function Floor:HideAllowed()
 -- (R60 A11) while he can come: the two hunt stages, or a hunt that is still running
 if self._stage=='Filter4' or self._stage=='Power' then return true end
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
function Floor:_Payoff()
 if self._paid then return end
 self._paid=os.clock()
 local m=self.Model
 self:_Cut('Payoff')
 m:SetAttribute('Beat_ClearWaterTurns',self:_Now())
 task.delay(Cinematic.LEAD+CUT.Payoff+1,function()if self._state~='Stopped' then m:SetAttribute('Beat_LightsDie',self:_Now()) end end)
end
function Floor:_PayoffStep()
 if self._stage~='Lift' or self._paid or not self._greyDoneAt then return end
 if next(self._inChamber)==nil or os.clock()-self._greyDoneAt>Config.Payoff.After then self:_Payoff() end
end
-- (R60 A6) the lift opens for them once the camera is back from the payoff cut. No payoff at all: after LIFT_WAIT s in
-- Lift, counted here so suspended time never counts. A catch in progress ends first (A8), KILL_WAIT s at most.
local LIFT_WAIT,KILL_WAIT=18,6
function Floor:_FinishStep(dt)
 if self._stage~='Lift' or self._state~='Active' then return end
 self._liftFor=(self._liftFor or 0)+dt
 if self._paid then
  if os.clock()-self._paid<Cinematic.LEAD+CUT.Payoff+1.5 then return end
 elseif self._liftFor<LIFT_WAIT then return end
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
-- (Dec 11 tasks) the header: each pump stroke pushes it up, it drains Step.Header.Decay %/s; latched (solo) it holds
function Floor:_Pressure()
 if self._latched then return 100 end
 local h=self._header;if not h then return 0 end
 return math.max(0,h.p-Config.Step.Header.Decay*math.max(0,self:_Now()-h.t))
end
-- (R60 A2) who is working: standing, and moved 2 studs or held a job in the last WORK_IDLE s. Distance does not count.
local WORK_IDLE=60
function Floor:_TrackWork()
 local t=self:_Now()
 for _,p in self:_Crew()do
  local r=rootOf(p);local e=self._lastMove[p]
  if r and (not e or (r.Position-e.pos).Magnitude>=2 or p:GetAttribute('EHActiveInteraction')~=nil) then self._lastMove[p]={pos=r.Position,at=t} end
 end
end
-- the header latches when one working player at most is left: alone, the others down, or nobody else has moved for a while
function Floor:_HeaderAlone()
 local t,n=self:_Now(),0
 for _,p in self:_Crew()do local e=self._lastMove[p];if not e or t-e.at<=WORK_IDLE then n+=1 end end
 return n<=1
end
function Floor:_SetPressure(p)self._header={p=math.clamp(p,0,100),t=self:_Now()} end
-- a set piece on every screen (SetPieceController plays Config.Level3.Beats[name])
function Floor:_Beat(name)self.Model:SetAttribute('Beat_'..name,self:_Now()) end
------------------------------------------------------------------ prepare
function Floor:Prepare(context)
 assert(not self._context,'Already prepared');self._context=context
 local m=self.Model;local W=Config.Work
 m:SetAttribute('Stage','Arrival');m:SetAttribute('ExtractFanAt',nil);m:SetAttribute('FumesActive',true);m:SetAttribute('HallPower',1)
 -- this run's filter order (Filter 4 is out of service: it overflows later)
 self._order=table.clone(Config.Beds.Running)
 for i=#self._order,2,-1 do local j=self._rng:NextInteger(1,i);self._order[i],self._order[j]=self._order[j],self._order[i] end
 m:SetAttribute('BedOrder',table.concat(self._order,','))
 -- (R45) black water: the reaches, the lure lamps (the near dosing work lamp starts lit)
 self._water=BlackWater.new(m);self._water:Prepare(context)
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
 local GREEN,AMBER,RED,DIM=Color3.fromRGB(120,220,140),Color3.fromRGB(235,190,90),Color3.fromRGB(240,90,80),Color3.fromRGB(214,208,190)
 local function stepJob(id,refName,stage,def,can)
  def.id=id;def.target=Refs.Get(m,refName);def.now=function()return self:_Now() end
  if def.gaugeRef then def.gauge=Ref(m,def.gaugeRef) end
  local sh=StepHold.new(def);sh.stage=stage;self._stepJobs[id]=sh
  job(id,refName,def.firstLabel or 'USE',{holdDuration=def.hold or Config.Holds.Step}, -- (R60) a heavier job may ask for a longer step
   function(player)local ok,why=can(player);if not ok then return false,why end;return sh:Can(player) end,
   function(player)return sh:Land(player) end)
  sh:_Spin();sh:Refresh() -- (after RegisterInteraction, which sets the target's label and work attributes)
  return sh
 end
 -- 1 dosing valve: quarter-turns; each throws the pressure needle up and it settles. A turn in the red kicks back.
 local DS=S.Dosing
 local function dosingNeedle(j,now)return math.clamp(1-(now-(j.pushAt or -1e9))/DS.Settle,0,1) end
 stepJob('BW3DosingValve','DosingValve','Dosing',{steps=DS.Turns,spin=true,gaugeRef='GaugeDosing',title='PRESSURE',firstLabel='SHUT VALVE',
  zones={green={0,DS.RedAt},red={DS.RedAt,1}},
  label=function(j,now)if dosingNeedle(j,now)>DS.RedAt then return T.ValveWait end;return string.format(T.ValveTurn,math.min(j.step+1,DS.Turns),DS.Turns) end,
  read=function(j,now)
   if j.finished then return 0,'SHUT',GREEN end
   local v=dosingNeedle(j,now)
   if v>DS.RedAt then return v,'WAIT',RED end
   return v,string.format('TURN %d/%d',math.min(j.step+1,DS.Turns),DS.Turns),GREEN
  end,
  check=function(j,phase,now)if dosingNeedle(j,now)>DS.RedAt then return 'TooSoon' end end,
  kick=function(j,player)j.pushAt=self:_Now();self:_Toast(player,T.ValveKick);self:_Beat('ValveKick');self:_Noise(pos('DosingValve'),.5);return 1 end,
  step=function(j)j.pushAt=self:_Now();self:_Beat('StepValve') end,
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
    self._taps[i]=player.UserId;self._tapCount+=1
    m:SetAttribute('Tap'..i..'At',self:_Now())
    self:_Noise(pos('SampleTap'..i),.25)
    self:_Publish();return true,'Taken'
   end)
 end
 job('BW3Analyse','Analyser','RUN SAMPLES',{holdDuration=Config.Holds.Analyse},
  function()if not at('Samples') or self._analyse then return false,'Unavailable' end;if self._tapCount<NEED then return false,'NeedSamples' end;return true end,
  function(player)
   if self._windows and not self._windows:Passed('Scope') then return self._windows:Open(player,'Scope') end -- (Dec 14 f3windows) match the trace first
   self._analyse={progress=0,started=os.clock()};m:SetAttribute('AnalyseStartedAt',self:_Now())
   self:_Publish();return true,'Started'
  end)
 -- 3 beds: a lever pull per running stand, in the board's order. A wrong stand opens every filter again (_WrongBed).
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
 -- 4 filter 4: heaves between the overflow surges (a heave started in a surge, or still going when one hits, clangs back)
 local F4=S.Filter4
 local function surgeAt(now)local c=(now-(self._f4T0 or now))%F4.Period;return c>=F4.Surge[1] and c<F4.Surge[2],c end
 -- (Dec 12 QA) a heave lands Holds.Step+.5 s after it starts: from the moment one would land past the grace, the
 -- wheel shows WAIT (a press then is refused quietly, no clang), so green never turns into a clang
 local F4HOLD=Config.Holds.Step+.5
 local function preSurge(now)local s,c=surgeAt(now);return not s and c<F4.Surge[1] and c>=F4.Surge[1]-F4HOLD+F4.Grace end
 local function f4Needle(now)
  local _,c=surgeAt(now);local a,b=F4.Surge[1],F4.Surge[2]
  if c<a-1 then return .15 elseif c<a then return .15+.75*(c-(a-1)) elseif c<b then return .95 end
  return .95-.8*math.clamp((c-b)/math.max(F4.Period-b,.01),0,1)
 end
 stepJob('BW3F4Wheel','F4Wheel','Filter4',{steps=F4.Heaves,spin=true,gaugeRef='GaugeF4',title='OVERFLOW',firstLabel='SHUT FILTER 4',
  zones={red={.75,1}},
  label=function(j,now)if (surgeAt(now)) or preSurge(now) then return T.HeaveWait end;return string.format(T.Heave,math.min(j.step+1,F4.Heaves),F4.Heaves) end,
  read=function(j,now)
   if j.finished then return .05,'SHUT',GREEN end
   if (surgeAt(now)) then return f4Needle(now),'SURGE',RED end
   if preSurge(now) then return f4Needle(now),'WAIT',AMBER end
   return f4Needle(now),string.format('HEAVE %d/%d',math.min(j.step+1,F4.Heaves),F4.Heaves),GREEN
  end,
  check=function(j,phase,now)local s,c=surgeAt(now);if phase=='begin' and preSurge(now) then return 'SurgeSoon' end;if s and (phase=='begin' or c-F4.Surge[1]>F4.Grace) then return 'Surge' end end,
  kick=function(j,player,key)if key=='SurgeSoon' then return 0 end;self:_Toast(player,T.Surge);self:_Beat('F4Clang');self:_Noise(pos('F4Wheel'),.5);return 1 end,
  step=function()self:_Beat('StepHeave') end,
  done=function()m:SetAttribute('Bed4ShutAt',self:_Now());self:_Noise(pos('F4Wheel'),1);self:_Cut('Filter4');self:_Next();return true,'Shut' end},
  function()
   if not at('Filter4') then return false,'Unavailable' end
   if self:_F4Covered() then return false,'BlackWater' end
   return true
  end)
 -- 4a (R45b) the sump lamp: the overflow runs back to the drain under it
 job('BW3SumpLamp','SumpLampSwitch','SUMP LAMP',{holdDuration=Config.Holds.Lamp},
  function()return at('Filter4') and not self:_LureLit('SumpLure'),'Unavailable' end,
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
  stepJob('BW3Breaker'..i,'Breaker'..i,'Power',{steps=1,gaugeRef='GaugeBreaker'..i,noTrack=true,title='BREAKER '..i,firstLabel='RESET BREAKER',hold=Config.Holds.Breaker,
   read=function(j)if j.finished then return nil,'ON',GREEN end;return nil,'OFF',RED end,
   done=function()
    self._breakers[i]=true;self._breakerCount+=1;m:SetAttribute('Breaker'..i..'At',self:_Now())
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
 local FAN_PRIME_Z,FAN_START_Z={},{green={FS.Window[1],FS.Window[2]}}
 local function fanSweep(j,now)return ((now-(j.primedAt or now))/FS.Sweep)%1 end
 local function fanWindow(j,now)
  local u=fanSweep(j,now)
  if u>=FS.Window[1] and u<=FS.Window[2] then return true end
  return ((u-FS.Window[2])%1)*FS.Sweep<=FS.Grace -- (a press seen just after the band: the screen was a moment behind)
 end
 stepJob('BW3FanPrime','FanStarter','Vent',{steps=FS.Strokes+1,gaugeRef='GaugeFan',title='PRIME',firstLabel='PRIME FAN',
  zones=function(j)return j.step>=FS.Strokes and FAN_START_Z or FAN_PRIME_Z end,
  label=function(j,now)if j.step>=FS.Strokes then return fanWindow(j,now) and T.FanStart or (T.FanWait or 'WAIT') end; -- (Dec 12 QA) follows the gauge
  return string.format(T.FanPrime,j.step+1,FS.Strokes) end,
  read=function(j,now)
   if j.finished then return 1,'RUNNING',GREEN end
   if j.step<FS.Strokes then return j.step/FS.Strokes,string.format('PRIME %d/%d',j.step,FS.Strokes),AMBER end
   local ok=fanWindow(j,now);return fanSweep(j,now),ok and 'START NOW' or 'WAIT',ok and GREEN or DIM
  end,
  check=function(j,phase,now)if phase=='begin' and j.step>=FS.Strokes and not fanWindow(j,now) then return 'Misfire' end end,
  kick=function(j,player)self:_Toast(player,T.Misfire);self:_Beat('FanMisfire');self:_Noise(pos('FanStarter'),1);return 1 end,
  step=function(j,player,now)if j.step==FS.Strokes then j.primedAt=now end;if j.step<=FS.Strokes then self:_Beat('StepFan') end end,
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
   context.RegisterInteraction({interactionId='BW3'..l[1],target=target,interactionType='Panel',label=l[2],holdDuration=.2,quick=true,requiresLineOfSight=false,allowedRunPhases={FloorActive=true},
    canUse=function(player)
     if self._state~='Active' or self:InCut() or LG.Busy(player) or player:GetAttribute('EHHiding') then return false,'Unavailable' end
     local r=rootOf(player);if not r then return false,'Unavailable' end
     return (r.Position.Y>target.Position.Y-4 and r.Position.Y<target.Position.Y+7),'Unavailable'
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
     local down={at(fT+off+y,z,false),at(fB+off+y,z,false),at(fB+off+y,z-1.6,true)}
     local up={at(fB+off+y,z,false),at(fT+off+y+.6,z,false),at(fT+off+y,z-3.6,true)}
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
 local HP,WN,WH=S.Header,Config.Header.WheelNeeds,S.Wheel
 local function pressured()return self._latched or self:_Pressure()>=WN end
 stepJob('BW3BypassWheel','BypassWheel','Bypass',{steps=WH.Turns,spin=true,gaugeRef='GaugeWheel',title='HEADER',firstLabel='TURN',
  zones={green={WN/100,1}},
  label=function(j)return string.format(T.WheelTurn,math.min(j.step+1,WH.Turns),WH.Turns) end,
  read=function(j)
   local p=self:_Pressure()
   if j.finished then return p/100,'OPEN',GREEN end
   if pressured() then return p/100,string.format('TURN %d/%d',math.min(j.step+1,WH.Turns),WH.Turns),GREEN end
   return p/100,'NO PRESSURE',RED
  end,
  check=function()if not pressured() then return 'NeedPressure' end end,
  kick=function(j,player)self:_Toast(player,T.NoPressure);self:_Noise(pos('BypassWheel'),.3);return 0 end,
  step=function(j)self._turns=j.step;self:_Beat('StepWheel');self:_Noise(pos('BypassWheel'),.6);self:_Publish() end,
  done=function()self:_Noise(pos('BypassWheel'),1);self:_OpenBypass();return true,'Open' end},
  function()
   if not at('Bypass') or self._bypassOpen then return false,'Unavailable' end
   if Refs.Get(m,'BypassStand'):GetAttribute('EHInstalledItem')~=Config.KeyItemId then return false,'NeedKey' end
   return true
  end)
 stepJob('BW3Header','HeaderPump','Bypass',{gaugeRef='GaugeHeader',title='HEADER PRESSURE',firstLabel='PUMP',
  zones={green={WN/100,HP.SafeUnder/100},red={HP.SafeUnder/100,1}},
  label=function()return self:_Pressure()>HP.SafeUnder and T.PumpHigh or T.Pump end,
  read=function()
   local p=self:_Pressure()
   if self._latched then return 1,'LATCHED',GREEN end
   if p<WN then return p/100,string.format('LOW  %d%%',math.floor(p)),AMBER end
   if p<=HP.SafeUnder then return p/100,string.format('GOOD  %d%%',math.floor(p)),GREEN end
   return p/100,string.format('HIGH  %d%%',math.floor(p)),RED
  end,
  check=function(j,phase)if phase=='land' and self:_Pressure()+HP.Stroke>100 then return 'Relief' end end,
  kick=function(j,player)self:_SetPressure(HP.Relief);self:_Toast(player,T.Relief);self:_Beat('HeaderRelief');self:_Noise(pos('HeaderPump'),.6);self:_Publish();return 0 end,
  step=function()
   self:_SetPressure(self:_Pressure()+HP.Stroke);self:_Beat('StepPump');self:_Noise(pos('HeaderPump'),.3)
   self:_Publish()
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
  self:_ChamberStep();self:_PayoffStep();return
 end
 if not self:_Live() then
  if self._state=='Active' then self._pausedAt=self._pausedAt or self:_Now() end
  return
 end
 -- (R60 A2) a pause (someone reconnecting) is not idle time
 if self._pausedAt then local gap=self:_Now()-self._pausedAt;self._pausedAt=nil;for _,e in self._lastMove do e.at+=gap end end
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
 self:_TrackWork()
 self:_DosingStep();self:_F4Step();self:_HatchStep();self:_ChamberStep();self:_PayoffStep();self:_HideStep();self:_FinishStep(dt)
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
  if not self._latched and p>=Config.Header.WheelNeeds and self:_HeaderAlone() then self._latched=true;self:_Publish() end
  if (self._lastPressure or -1)~=math.floor(p/5) then self._lastPressure=math.floor(p/5);self:_Publish() end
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
 for _,p in Players:GetPlayers()do for _,a in {'EHL3InChamber','EHMartyTalkedL3A','EHL3Toast'} do p:SetAttribute(a,nil) end end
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
  if past('Samples') then self._tapCount=NEED;for _,i in TAPS do self._taps[i]=self._taps[i] or 0 end;self._analysed=true end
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
 elseif cmd=='Open' then self:_OpenBypass();return 'Open'
 elseif cmd=='Payoff' then self._greyDoneAt=self._greyDoneAt or os.clock();self:_Payoff();return 'Payoff'
 elseif cmd=='State' then
  return string.format('stage=%s taps=%d beds=%d/%d turns=%d pressure=%.0f latched=%s marty=%s',self._stage,self._tapCount,self._bedIdx-1,#self._order,self._turns,
   self._stage=='Bypass' and self:_Pressure() or 0,tostring(self._latched),self._marty and self._marty:Describe() or '-')
 end
 return 'Unknown'
end
return Floor
