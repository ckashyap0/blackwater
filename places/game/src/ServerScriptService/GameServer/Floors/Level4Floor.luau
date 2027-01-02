--!nonstrict
-- LEVEL 4: MAIN CONTROL ROOM.
--   1  Find the keycard (Break Room - it turns up in one of a few places each round) and put it
--      in the reader by the Server Room door. The door slides open.
--   2  Five jobs, any order, shared by the whole crew (Among Us style list):
--        Upload the security logs (Server Room terminal, on-screen upload)
--        Fix the wiring (Wiring Room panel, drag the coloured wires)
--        Flip the breakers in the order on the screen (Control Room walkway, 3D levers)
--        Line up the pump dials (Control Room main desk, on-screen dials)
--        Tune the radio (Monitoring Room, on-screen tuner)
--   3  Restart the system in the Core Room: press the button, then stay close while it loads
--      (the bar only fills while someone is near it).
--   4  Get in the lift and go down.
-- Creepy radio calls (Marty, and a faint warning from B. Mercer) come over the radios and PA.
-- The on-screen job windows are opened by the server (EHL4Task) and finished through the
-- Level4Task remote, which the server checks (right job, same crew member, close by, right answer).
local Config=require(game.ReplicatedStorage.Game.Shared.Config.Level4)
local Scope=require(game.ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local Refs=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
local Level5Floor=require(script.Parent.Level5Floor)
local Cinematic=require(game.ReplicatedStorage.Game.Shared.Utilities.Cinematic)
local Crew=require(script.Parent.F4Crew) -- (R64) idle players, who works on what, safe spots
local Machines=require(script.Parent.F4Machines) -- (R64) dials, radio and wires worked on the machine (off: Config.Level4.Machines)
local Rooms=require(game.ReplicatedStorage.Game.Shared.Utilities.F4Rooms)
local Policy=require(script.Parent.Parent.Data.ElevatorPolicy)
local Marty=require(script.Parent.MartyFloor4) -- (Nov 21) the blackout and Marty in the dark (see that module)
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local function Ref(root,name)return Refs.Find(root,name)end
local function fx(name,fn)local ok,err=pcall(fn);if not ok then warn('[ElevatorHorror] Level 4 effect failed ('..name..'): '..tostring(err))end end
-- (R43 phase 4) a set-piece beat: every client plays Config.Level4.Beats[name] (SetPieceController)
local function beat(model,name)model:SetAttribute('Beat_'..name,workspace:GetServerTimeNow())end
local Floor={};Floor.__index=Floor
-- crawlable vents work exactly as on Level 5 (same routes, covers, screws and climb)
Floor._PrepareVents=Level5Floor._PrepareVents
Floor._DropCover=Level5Floor._DropCover
local STAGES={'Keycard','Jobs','Reboot','Lift'}
local JOB={};for _,j in Config.Jobs do JOB[j.id]=j end
function Floor.new(model,number)
 return setmetatable({Model=model,Number=number,_state='Inactive',_stage='Keycard',_done={},_locks={},_flipped={},_breakerProgress=0,
  _reboot=nil,_scope=Scope.new(),_crew=Crew.new(),_machineOn={},_slips=0,_serial=0,_rng=Random.new()},Floor)
end
function Floor:_Now()return workspace:GetServerTimeNow() end
function Floor:_Live()return self._state=='Active' and not self._context.IsSuspended() end
function Floor:_StageIndex()return table.find(STAGES,self._stage) or 1 end
function Floor:_DoneCount()local n=0;for _ in self._done do n+=1 end;return n end
------------------------------------------------------------------ radio calls
function Floor:_Radio(entry,source)
 if not entry or self._state=='Stopped' then return end
 local m=self.Model
 m:SetAttribute('RadioText',entry.text);m:SetAttribute('RadioWho',entry.who or 'Marty');m:SetAttribute('RadioStyle',entry.style or 'calm')
 m:SetAttribute('RadioSource',source or 'All');m:SetAttribute('RadioAt',self:_Now())
 self._lastRadio=os.clock()
end
function Floor:_Toast(player,text)
 if typeof(player)=='Instance' then player:SetAttribute('EHL4Toast',text);player:SetAttribute('EHL4ToastSerial',(player:GetAttribute('EHL4ToastSerial') or 0)+1) end
end
------------------------------------------------------------------ publish
function Floor:_Publish()
 local m=self.Model;local active=self._state=='Active'
 local enable=self._context.SetInteractionEnabled
 local text,targets='',{}
 local card=Ref(m,'Keycard')
 if self._stage=='Keycard' and not self._metMarty then
  -- (Nov 24, Ryan: 'on floor 4 have it as an objective to talk to Marty') first: Marty in the lift lobby (no outline
  -- on people); the spine is walled off at the 4-way (Anchors.MartyTalkBarrier) until the talk is over
  text='Talk to Marty'
 elseif self._stage=='Keycard' then
  local carried=card and card:GetAttribute('EHItemState')=='Carried'
  if carried then self._cardTaken=true end
  -- (Nov 26, Ryan: 'when you drop the keycard the objective shouldn't change') once it has been picked up the
  -- objective stays on the door, whoever has it or wherever it was dropped
  text=(carried or self._cardTaken) and Config.Text.KeycardCarried or string.format(Config.Text.KeycardIn or 'Find the keycard: look in the %s',((m:GetAttribute('KeycardRoom') or 'Break Room'):gsub('^Monitoring$','Monitoring Room'))) -- (R113) 'in the Monitoring Room', the sign says MONITORING (Nov 13) the room it turned up in this round
  targets={carried and 'CardReader' or 'Keycard'}
 elseif self._stage=='Jobs' then
  text=string.format(Config.Text.Jobs,self:_DoneCount(),#Config.Jobs) -- (R64, A6) the only place that counts the jobs
  for _,j in Config.Jobs do
   if not self._done[j.id] then
    if j.id=='Breakers' then for i=1,5 do if not self._flipped[i] then table.insert(targets,'BreakerHit'..i) end end
    else
     table.insert(targets,j.target)
     if self._machineOn[j.id] then for _,name in Machines.Controls(j.id) do table.insert(targets,name) end end -- (R113) its knobs share its line
    end
   end
  end
 elseif self._stage=='Reboot' then
  local r=self._reboot
  if not r then text=Config.Text.Reboot;targets={'RebootButton'}
  else text=string.format(Config.Text.Rebooting,math.floor(r.progress));targets={'RebootScreen'} end -- (Nov 26, Ryan: the objective stays the same when you step out - he just comes)
 else text=Config.Text.Lift;targets={'ControlBox'} end
 if self._state=='Completed' then text=Config.Text.Lift;targets={'ControlBox'} end
 -- (Nov 22 d, Ryan: 'when you're running back the objective should be ...') the run back to the lift says nothing
 if self._chaseText then text=Config.Text.Chase or '...';targets={'ControlBox'} end
  -- (Dec 25, Ryan: 'the objective should say CLOSE the elevator during this time') the whole crew is in, he comes in slow motion
  if self._liftSlow then text='CLOSE THE ELEVATOR';targets={'ControlBox'} end
 if enable then
  for _,j in Config.Jobs do
   if j.id=='Breakers' then for i=1,5 do enable('BW4Breaker'..i,active and self._stage=='Jobs' and not self._done.Breakers and not self._flipped[i]) end
   elseif not self._machineOn[j.id] then enable('BW4Job'..j.id,active and self._stage=='Jobs' and not self._done[j.id]) end
  end
  if self._machines then self._machines:Enable(enable,active and self._stage=='Jobs') end
  enable('BW4Reboot',active and self._stage=='Reboot' and not self._reboot)
 end
 m:SetAttribute('TaskText',text)
 m:SetAttribute('TaskTargets',table.concat(targets,','));m:SetAttribute('TaskTarget',targets[1] or '')
 m:SetAttribute('TaskCount',#STAGES);m:SetAttribute('TaskIndex',self:_StageIndex())
 -- (Nov 21 d, Ryan) once the core-restart cutscene is over the objective bar goes away (the radio says what's next)
 m:SetAttribute('TaskActive',(active or self._state=='Completed') and not self._taskHidden);m:SetAttribute('Stage',self._stage)
 local done={};for _,j in Config.Jobs do if self._done[j.id] then table.insert(done,j.id) end end
 m:SetAttribute('JobsDone',table.concat(done,','))
 m:SetAttribute('TaskRevision',(m:GetAttribute('TaskRevision') or 0)+1)
end
------------------------------------------------------------------ keycard door
function Floor:_OpenDoor()
 if self._stage~='Keycard' then return end
 self._stage='Jobs';self:_Publish()
 local m=self.Model;local now=self:_Now()
 m:SetAttribute('ServerDoorOpenAt',now)
 fx('reader',function()local lamp=Ref(m,'ReaderLamp');if lamp then lamp.Color=Color3.fromRGB(90,255,120) end end)
 if self._context.SetStatus then self._context.SetStatus('SERVER ROOM OPEN') end
 -- every client slides the door from ServerDoorOpenAt; the server sets the final pose after
 task.delay(1.9,function()
  if self._state=='Stopped' then return end
  fx('door',function()
   local leaf=Ref(m,'ServerDoor');if not leaf then return end
   local off=leaf:GetAttribute('SlideOffset') or Vector3.new(0,0,8.3)
   for _,p in leaf.Parent:GetDescendants()do
    if p:IsA('BasePart') and (p==leaf or p:GetAttribute('SlidesWith')=='ServerDoor') then p.CFrame=p.CFrame+off end
   end
   leaf.CanCollide=false
  end)
 end)
 task.delay(3.5,function()if self._state=='Active' then self:_Radio(Config.Radio.DoorOpen,'GuardDeskRadio') end end)
end
------------------------------------------------------------------ jobs
-- (Nov 29, Ryan: 'make the lights for the color task only come on after all') the pump-dial console's coloured lamps
-- (F4DialConsole2 Green/Red/Amber) are dark until the Dials job is done, then they all come on
function Floor:_ConsoleLamps(on)
 local desk=self.Model:FindFirstChild('MainControlDesk',true);if not desk then return end
 for _,p in desk:GetDescendants() do
  if p:IsA('BasePart') and (p.Name:find('Lamp') or p.Name:find('Amber')) then
   local lit=p:GetAttribute('LitColor');if typeof(lit)~='Color3' then lit=p.Color;p:SetAttribute('LitColor',lit) end
   if on then p.Material=Enum.Material.Neon;p.Color=lit else p.Material=Enum.Material.SmoothPlastic;p.Color=lit:Lerp(Color3.new(0,0,0),.78) end
  end
 end
end
function Floor:_FinishJob(id,player)
 if self._done[id] then return end
 self._done[id]=true;self:_ReleaseLock(id)
 if player then player:SetAttribute('EHL4Task',nil) end
 for _,p in self._context.GetPlayers() do if p:GetAttribute('EHL4Working')==id then self._crew:Rest(p) end end
 local m=self.Model;m:SetAttribute('Job'..id..'At',self:_Now())
 -- (Nov 25, Ryan: 'connect the wires to the module') the wires in the box are now plugged in, every one into its colour
 if id=='Wires' and not self._machineOn.Wires then pcall(function() local t=Ref(m,'WirePanel');require(game.ReplicatedStorage.Game.Shared.Utilities.WireCables).Build(t and t.Parent,true) end) end
 if id=='Dials' then fx('console lamps',function() self:_ConsoleLamps(true) end) end
 if id=='Radio' then task.delay(1.2,function()if self._state=='Active' then if self._machineOn.Radio then if self._stage=='Jobs' then self:_RadioFound() end else self:_Radio(Config.Radio.Tuned,'Monitoring') end end end) end
 if self._marty then pcall(self._marty.JobsProgress,self._marty,self:_DoneCount()) end
 if self:_DoneCount()>=#Config.Jobs then
  self._stage='Reboot'
  if self._context.SetStatus then self._context.SetStatus('RESTART THE CORE') end
  -- (Nov 21) the moment the floor is "fixed", everything shuts off - and Marty is somewhere in the dark
  if self._marty then pcall(self._marty.Blackout,self._marty) end
 end
 self:_Publish()
end
function Floor:_ReleaseLock(id)
 local l=self._locks[id];if not l then return end
 self._locks[id]=nil
 if l.player and l.player.Parent and l.player:GetAttribute('EHL4Task')==id then l.player:SetAttribute('EHL4Task',nil) end
end
-- (R64, C6) a mistake at a machine: the lights of that room drop out for a moment and the machine barks (both on the
-- clients, from these attributes). Every second slip of the crew asks the scare planner to hurry (HurryScareAt). It is
-- never a catch and never a chase.
function Floor:_Slip(player,ref)
 local m=self.Model;local part=Ref(m,ref);if not part then return end
 self._slips+=1
 m:SetAttribute('SlipRoom',Rooms.RoomAt(m,part.Position));m:SetAttribute('SlipRef',ref);m:SetAttribute('SlipAt',self:_Now())
 if self._slips%2==0 then m:SetAttribute('HurryScareBy',typeof(player)=='Instance' and player.UserId or nil);m:SetAttribute('HurryScareAt',self:_Now()) end
end
-- (R64, C2) the right stop on the radio: Marty answers, in the talk box, for whoever stands near the set
function Floor:_RadioFound()
 local m=self.Model;local set=Ref(m,'RadioSet');if not set then return end
 local now=self:_Now();m:SetAttribute('RadioFoundAt',now)
 for _,p in self._context.GetPlayers() do
  local root=Crew.Standing(p) and Crew.RootOf(p)
  if root and (root.Position-set.Position).Magnitude<=30 then p:SetAttribute('EHMartyTalkSet','R4');p:SetAttribute('EHMartyTalkAt',now) end
 end
end
function Floor:_Breaker(i,player)
 local m=self.Model
 local expected=self._order[self._breakerProgress+1]
 if i==expected then
  self._flipped[i]=true;self._breakerProgress+=1
  m:SetAttribute('Breaker'..i..'At',self:_Now())
  if self._breakerProgress>=5 then self:_FinishJob('Breakers',nil) else self:_Publish() end
  return true,'Flipped'
 end
 -- wrong order: the whole bank trips back
 self._flipped={};self._breakerProgress=0
 for k=1,5 do m:SetAttribute('Breaker'..k..'At',nil) end
 m:SetAttribute('BreakerTripIndex',i) -- (Nov 13, Ryan) the spark flies off the exact wrong switch pressed (set before TripAt)
 m:SetAttribute('BreakerTripAt',self:_Now())
 self:_Toast(player,'Wrong breaker. They all tripped.')
 self:_Slip(player,'BreakerHit'..i)
 self:_Publish()
 return true,'Tripped'
end
local function near(player,part,range)
 local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 return root and part and (root.Position-part.Position).Magnitude<=range
end
-- (R64, A9) the gauges face the front of the desk: from behind it there is nothing to set
function Floor:_BehindDesk(player)
 local desk,root=Ref(self.Model,'DialDesk'),Crew.RootOf(player);if not desk or not root then return false end
 return desk.CFrame:PointToObjectSpace(root.Position).Z<0
end
function Floor:_OnTask(player,action,id,serial,answer)
 if type(action)~='string' or type(id)~='string' or not JOB[id] then return end
 local lock=self._locks[id]
 if action=='Cancel' then
  if lock and lock.player==player then self:_ReleaseLock(id) end
  return
 end
 if action~='Done' or not self:_Live() or self._stage~='Jobs' or self._done[id] then return end
 if not lock or lock.player~=player or lock.serial~=serial then return end
 if not Crew.Standing(player) then return end -- (R113) down: an answer sent in that same moment no longer counts
 if not near(player,Ref(self.Model,JOB[id].target),18) then return end
 local ok=false
 if id=='Upload' then ok=os.clock()-lock.at>=Config.UploadSeconds*.8
 elseif id=='Wires' then
  if type(answer)=='table' then
   ok=true
   for i=1,4 do local j=answer[i];if type(j)~='number' or self._wireOrder[j]~=i then ok=false end end
  end
 elseif id=='Dials' then
  if type(answer)=='table' then
   ok=true
   for k=1,3 do local v=answer[k];if type(v)~='number' or v~=v or math.abs(v-self._dials[k])>Config.DialTolerance then ok=false end end
  end
 elseif id=='Radio' then ok=type(answer)=='number' and answer==answer and math.abs(answer-self._freq)<=.25 end
 if ok then self:_FinishJob(id,player) else self:_Toast(player,"That's not quite right. Try again.") end
end
------------------------------------------------------------------ reboot
-- (Nov 22 e) how many of the crew still standing are inside the core room (Config.RebootRoom), and how many there are
function Floor:_InCore(p)
 local zone=Ref(self.Model,'RebootZone');local root=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
 if not zone or not root then return false end
 local o=root.Position-zone.Position;local b=Config.RebootRoom
 if b then return o.X>=b[1] and o.Y>=b[2] and o.Z>=b[3] and o.X<=b[4] and o.Y<=b[5] and o.Z<=b[6] end
 return false
end
function Floor:_CrewInCore()
 local inside,total,outside=0,0,{}
 for _,p in self._context.GetPlayers()do
  local h=p.Character and p.Character:FindFirstChildOfClass('Humanoid')
  local life=p:GetAttribute('EHLifeState')
  if h and h.Health>0 and (life==nil or life=='Alive') then
   total+=1;if self:_InCore(p) then inside+=1 else table.insert(outside,p) end
  end
 end
 return inside,total,outside
end
------------------------------------------------------------------ one idle player cannot hold the crew (R64, A4)
-- Everyone who is missing has to be idle, or nobody is moved: a player on the way gets there on their own.
-- Returns true when a move is on its way (the caller then says who the crew waits for).
function Floor:_AskIdle(missing,kind,presser)
 local now=os.clock()
 if self._move then return self._move.kind==kind end
 if #missing==0 then return false end
 for _,p in missing do if not (self._crew:IsIdle(p,now) and self._crew:CanMove(p,now)) then return false end end
 self._move={kind=kind,who=missing,at=now+Crew.MOVE_DELAY,presser=presser}
 for _,p in missing do self:_Toast(p,string.format(kind=='Core' and Config.Text.IdleCore or Config.Text.IdleLift,Crew.MOVE_DELAY)) end
 return true
end
function Floor:_WaitingFor(player)
 local names={};for _,p in self._move and self._move.who or {} do table.insert(names,p.DisplayName) end
 if #names>0 then self:_Toast(player,string.format(Config.Text.WaitingFor,table.concat(names,', '))) end
end
function Floor:_CoreSpots()
 local zone=Ref(self.Model,'RebootZone');local list={}
 for _,o in zone and Config.Chase.Slots or {} do table.insert(list,zone.Position+Vector3.new(o[1],2,o[2])) end
 return list
end
-- is he out there and near this player? (his state and place are the server's own)
function Floor:_MartyNear(player)
 local m,root=self._marty,Crew.RootOf(player)
 if not m or not root or not m.pos or (m.state~='Chase' and m.state~='Kill' and m.state~='Vanish') then return false end
 return (m.pos-root.Position).Magnitude<Crew.MARTY_NEAR
end
function Floor:_IdleStep()
 local now=os.clock();local players=self._context.GetPlayers();local standing={}
 local pause=self._reboot~=nil and (self._stage=='Reboot' or self._taskHidden==true) -- (nobody has to move during the restart and its cut)
 for _,p in players do self._crew:Watch(p,now,pause);if Crew.Standing(p) then table.insert(standing,p) end end
 local mv=self._move
 if mv then
  -- whoever moves again, leaves or goes down is off the list
  for i=#mv.who,1,-1 do local p=mv.who[i];if p.Parent~=Players or not Crew.Standing(p) or not self._crew:IsIdle(p,now) then table.remove(mv.who,i) end end
  if (mv.kind=='Core' and (self._stage~='Reboot' or self._reboot)) or (mv.kind=='Lift' and self._stage~='Lift') or #standing<2 then self._move=nil;return end
  if #mv.who>0 and now<mv.at then return end
  self._move=nil
  for _,p in mv.who do
   local spot=nil
   if mv.kind=='Core' then spot=Crew.FreeSpot(self:_CoreSpots(),self.Model,Vector3.new(0,0,-1),p,players)
   elseif not self:_MartyNear(p) then
    local list={};for _,x in {-3,3,-1,1} do table.insert(list,Vector3.new(x,27,2.5)) end
    spot=Crew.FreeSpot(list,self._context.Cabin,Vector3.new(0,0,-1),p,players)
   end
   if spot then self._crew:Place(p,spot,now) end
  end
  -- the press that was waiting for them counts now
  if mv.kind=='Core' and mv.presser and mv.presser.Parent==Players and Crew.Standing(mv.presser) then
   local inside,total=self:_CrewInCore();if total>0 and inside==total then self:_StartReboot() end
  end
  return
 end
 if self._stage=='Lift' and self._state=='Completed' and self._context.Cabin and #standing>1 then
  local missing={}
  for _,p in standing do local root=Crew.RootOf(p);if root and not Policy.InCabin(root.Position) then table.insert(missing,p) end end
  if #missing>0 and #missing<#standing then
   for _,p in missing do if self:_MartyNear(p) then return end end
   if self:_AskIdle(missing,'Lift') then for _,p in standing do if not table.find(missing,p) then self:_WaitingFor(p) end end end
  end
 end
end
-- (R64, A12) someone is down and the lift will not leave: whoever stands in it is told who, and for how long
function Floor:_LiftWaitStep()
 local down=nil
 if self._stage=='Lift' then
  for _,p in self._context.GetPlayers() do
   local at=p:GetAttribute('EHDownedDeadline')
   if p:GetAttribute('EHLifeState')=='Downed' and type(at)=='number' and (not down or at>down:GetAttribute('EHDownedDeadline')) then down=p end
  end
 end
 for _,p in self._context.GetPlayers() do
  local root=down and p~=down and Crew.Standing(p) and Crew.RootOf(p)
  local want=root and Policy.InCabin(root.Position) and down.UserId or nil
  if p:GetAttribute('EHL4LiftWait')~=want then p:SetAttribute('EHL4LiftWait',want) end
 end
end
-- (R64, A13) which job each player has a hand on
function Floor:_WorkStep()
 local now=os.clock();local open={}
 for id,l in self._locks do if l.player then open[l.player]=id end end
 for _,p in self._context.GetPlayers() do
  self._crew:Work(p,open[p],function(id) local job=JOB[id];return job and (id=='Breakers' and Ref(self.Model,'BreakerHit3') or Ref(self.Model,job.target)) end,
   function(id) return self._stage=='Jobs' and self._state=='Active' and JOB[id]~=nil and not self._done[id] end,now)
 end
end
function Floor:_StartReboot()
 if not self:_Live() or self._stage~='Reboot' or self._reboot then return end
 local m=self.Model
 self._reboot={progress=0,near=true,started=os.clock()};self._move=nil
 if self._marty then pcall(self._marty.SetCheckpoint,self._marty) end -- (Nov 26: revive here from now on)
 m:SetAttribute('RebootStartedAt',self:_Now());m:SetAttribute('RebootProgress',0)
 if self._context.SetStatus then self._context.SetStatus('RESTARTING...') end
 self:_Publish()
end
function Floor:_RebootStep(dt)
 local r=self._reboot;if not r or self._stage~='Reboot' then return end
 local anyone=false
 for _,p in self._context.GetPlayers()do
  -- (Nov 22 c) anywhere in the core room counts (Config.RebootRoom); (MP audit) a downed or dead body is not an operator
  if Crew.Standing(p) and self:_InCore(p) then anyone=true;break end
 end
 local before=math.floor(r.progress);local wasNear=r.near
 r.near=anyone
 -- (Nov 25 f, Ryan: 'if I leave at 50% it went to 49% and went back to 50% - make it go back up from 48%') leaving
 -- costs at once (RebootLeavePenalty) and it keeps draining while the room is empty; whatever was lost has to be
 -- earned back from where it dropped to
 if anyone then r.progress=math.min(100,r.progress+dt*100/Config.RebootSeconds)
 else
  if wasNear then r.progress=math.max(0,r.progress-(Config.RebootLeavePenalty or 2)) end
  r.progress=math.max(0,r.progress-dt*Config.RebootDrain)
 end
 -- (Nov 25 f) anyone standing outside the core room: Marty comes for them after a few seconds (MartyFloor4:CoreWatch)
 if self._marty then
  local out=false
  for _,p in self._context.GetPlayers() do
   local h=p.Character and p.Character:FindFirstChildOfClass('Humanoid');local life=p:GetAttribute('EHLifeState')
   if h and h.Health>0 and (life==nil or life=='Alive') and p:GetAttribute('EHInVent')==nil and not self:_InCore(p) then out=true;break end
  end
  pcall(self._marty.CoreWatch,self._marty,out)
 end
 local m=self.Model
 m:SetAttribute('RebootProgress',math.floor(r.progress*10)/10);m:SetAttribute('RebootNear',anyone)
 if r.progress>=50 and not r.half then
  r.half=true;self:_Radio(Config.Radio.RebootHalf,'All');m:SetAttribute('FlickerAt',self:_Now());beat(m,'RebootHalf')
 end
 if r.progress>=100 then self:_RebootDone();return end
 if math.floor(r.progress)~=before or wasNear~=anyone then self:_Publish() end
end
function Floor:_RebootDone()
 local m=self.Model
 if self._marty then pcall(self._marty.PowerBack,self._marty) end
 self._reboot.progress=100;m:SetAttribute('RebootProgress',100)
 self._taskHidden=true -- (R64, A2) the bar goes with the cut, so the lift line never flashes before the '...'
 local ok,code=self._context.CompleteObjective()
 if not ok then warn('[ElevatorHorror] Level 4 objective: '..tostring(code)) end
 self._stage='Lift';if ok then self._state='Completed' end
 m:SetAttribute('CircuitCoreAt',self:_Now());m:SetAttribute('Circuit'..'Core',true)
 -- (R43) the core comes back on camera: a short cut, and its lights come up a beat into it
 fx('core cut',function()Cinematic.Play(m,'CoreRestart');beat(m,'CoreOnline')end)
 -- (Nov 22, Ryan: 'make sure the lights fade in') every screen fades the core's lights up from this stamp
 -- (MartyFloor4 client, CORE_FADE s); the server only sets their final state once the fade is over
 m:SetAttribute('CoreLightsAt',self:_Now()+Cinematic.LEAD+Config.CoreLightsAt)
 task.delay(Cinematic.LEAD+Config.CoreLightsAt+2.6,function()
  if self._state=='Stopped' then return end
  fx('core lights',function()
   for _,v in m:GetDescendants()do
    if v:GetAttribute('Circuit')=='Core' then
     if v:IsA('Light') then v.Enabled=true
     elseif v:IsA('BasePart') then v.Material=Enum.Material.Neon;v.Color=v:GetAttribute('LitColor') or Color3.fromRGB(181,194,162) end
    end
   end
  end)
 end)
 if self._context.SetStatus then self._context.SetStatus('GO DOWN') end
 self:_Publish()
 task.delay(Cinematic.LEAD+Config.CoreCutSeconds+1,function()if self._state~='Stopped' then self:_Radio(Config.Radio.RebootDone,'All') end end)
 -- (Nov 22, Ryan) 100%: now he comes for you - the final chase to the lift (MartyFloor4:FinalChase)
 task.delay(Cinematic.LEAD+Config.CoreCutSeconds+1.6,function()
  if self._state=='Stopped' or not self._marty then return end
  local ok,err=pcall(self._marty.FinalChase,self._marty);if not ok then warn('[ElevatorHorror] Level 4 chase: '..tostring(err)) end
 end)
 task.delay(Cinematic.LEAD+Config.CoreCutSeconds+.4,function()
  if self._state=='Stopped' then return end
  self._taskHidden=false;self._chaseText=true;self:_Publish()
 end)
end
------------------------------------------------------------------ prepare
function Floor:Prepare(context)
 assert(not self._context,'Already prepared');self._context=context
 local m=self.Model;local rng=self._rng
 -- this round's puzzle values
 self._machineOn=Machines.Active(m) -- (R64) decided once, before the draws: the knobs only reach their own notches
 local order={1,2,3,4,5};for i=5,2,-1 do local j=rng:NextInteger(1,i);order[i],order[j]=order[j],order[i] end
 self._order=order;m:SetAttribute('BreakerOrder',table.concat(order,','))
 local wires={1,2,3,4};for i=4,2,-1 do local j=rng:NextInteger(1,i);wires[i],wires[j]=wires[j],wires[i] end
 self._wireOrder=wires;m:SetAttribute('WireOrder',table.concat(wires,','))
 -- (Nov 25) the box's wires start unplugged: each hangs off its left terminal, the cut end on the box floor
 if not self._machineOn.Wires then pcall(function() local t=Ref(m,'WirePanel');require(game.ReplicatedStorage.Game.Shared.Utilities.WireCables).Build(t and t.Parent,false) end) end
 fx('console lamps',function() self:_ConsoleLamps(false) end)
 if self._machineOn.Dials then self._dials=Machines.DrawDials(rng) else self._dials={};for k=1,3 do self._dials[k]=rng:NextInteger(3,17)*5 end end
 m:SetAttribute('DialTargets',table.concat(self._dials,','))
 self._freq=Config.RadioFrequencies[rng:NextInteger(1,#Config.RadioFrequencies)];m:SetAttribute('RadioFrequency',self._freq)
 -- the keycard turns up in one of its spots
 local card=Refs.Get(m,'Keycard')
 local spots={};for i=1,8 do local s=Ref(m,'KeycardSpot'..i);if s then table.insert(spots,s) end end
 -- (Nov 13) three spots, each lying flat on a desk or table in a different room (KeycardSpot Room attribute)
 local spot=spots[1]
 if #spots>0 and context.RunId~='HorrorFixture' then spot=spots[rng:NextInteger(1,#spots)];card.CFrame=spot.CFrame end
 m:SetAttribute('KeycardRoom',spot and spot:GetAttribute('Room') or 'Break Room')
 -- (Nov 26, Ryan: 'make the blue keycard pick up 0.4 seconds slower') .18 -> .58 s
 context.RegisterItem(Config.KeycardItemId,Config.KeycardKind,card,{hold=.58,label='TAKE KEYCARD'})
 context.RegisterSocket(Config.KeycardSocketId,Config.KeycardKind,Refs.Get(m,'CardReader'))
 card:SetAttribute('EHInteractionLabel','TAKE KEYCARD')
 Refs.Get(m,'CardReader'):SetAttribute('EHInteractionLabel','USE KEYCARD')
 self._scope:Add(Refs.Get(m,'CardReader'):GetAttributeChangedSignal('EHInstalledItem'):Connect(function()
  if self._state=='Active' and Refs.Get(m,'CardReader'):GetAttribute('EHInstalledItem')==Config.KeycardItemId then self:_OpenDoor() end
 end))
 -- (Nov 23 b, Ryan: 'the wire part - there's something in the way, you have to interact from a specific angle') the
 -- server's sight check counts anything SOLID: the wire cabinet's own invisible collider (RF_Collider, round its open
 -- door) stood between you and the panel from most angles. A job's own model never blocks its own prompt now.
 local function ownModel(t) local p=t and t.Parent;return (p and p:IsA('Model')) and p or nil end
 -- the four on-screen jobs
 for _,j in Config.Jobs do
  if j.id~='Breakers' and not self._machineOn[j.id] then
   local tgt=Refs.Get(m,j.target)
   context.RegisterInteraction({interactionId='BW4Job'..j.id,target=tgt,lineOfSightModel=ownModel(tgt),interactionType='Panel',label=j.label,holdDuration=.35,allowedRunPhases={FloorActive=true},
    canUse=function(player)
     if not self:_Live() or self._stage~='Jobs' or self._done[j.id] then return false,'Unavailable' end
     if j.id=='Dials' and self:_BehindDesk(player) then return false,'Unavailable' end
     local l=self._locks[j.id];if l and l.player~=player and l.player.Parent then return false,'Busy' end
     if player:GetAttribute('EHL4Task') and player:GetAttribute('EHL4Task')~=j.id then return false,'Busy' end
     return true
    end,
    complete=function(player)
     if not self:_Live() or self._stage~='Jobs' or self._done[j.id] then return false,'Unavailable' end
     local l=self._locks[j.id];if l and l.player~=player and l.player.Parent then return false,'Busy' end
     self._serial+=1
     self._locks[j.id]={player=player,serial=self._serial,at=os.clock()}
     player:SetAttribute('EHL4TaskSerial',self._serial);player:SetAttribute('EHL4Task',j.id)
     return true,'Opened'
    end})
  end
 end
 self._machines=Machines.new(self,self._machineOn);self._machines:Prepare()
 -- the breakers
 for i=1,5 do
  -- (Nov 22 b, Ryan: 'make the levers just like hold') a plain hold of E (no dragging the mouse), and no colour word
  local bh=Refs.Get(m,'BreakerHit'..i)
  context.RegisterInteraction({interactionId='BW4Breaker'..i,target=bh,lineOfSightModel=ownModel(bh),interactionType='Panel',label=JOB.Breakers.label,holdDuration=.8,allowedRunPhases={FloorActive=true},
   canUse=function()if not self:_Live() or self._stage~='Jobs' or self._done.Breakers or self._flipped[i] then return false,'Unavailable' end;return true end,
   complete=function(player)if not self:_Live() or self._stage~='Jobs' or self._done.Breakers or self._flipped[i] then return false,'Unavailable' end;return self:_Breaker(i,player) end})
 end
 -- the reboot button
 local rb=Refs.Get(m,'RebootButton')
 context.RegisterInteraction({interactionId='BW4Reboot',target=rb,lineOfSightModel=ownModel(rb),interactionType='Panel',label='RESTART CORE',holdDuration=.5,allowedRunPhases={FloorActive=true},
  canUse=function()if not self:_Live() or self._stage~='Reboot' or self._reboot then return false,'Unavailable' end;return true end,
  complete=function(player)
   if not self:_Live() or self._stage~='Reboot' or self._reboot then return false,'Unavailable' end
   -- (Nov 22 e, Ryan: 'all players need to be in the zone for it to start') everyone still standing has to be in
   -- the core room first
   local inside,total,outside=self:_CrewInCore()
   if inside<total then
    -- (R64, A4) everyone missing is idle: they are fetched in 5 s and this press counts then
    if self:_AskIdle(outside,'Core',player) then self:_WaitingFor(player)
    else self:_Toast(player,string.format(Config.Text.RebootWaitCrew or 'Everyone has to be in the core room (%d/%d)',inside,total)) end
    return false,'CrewMissing'
   end
   self:_StartReboot();return true,'Started'
  end})
 -- (Dec 5, Ryan) Floor 4's papers are props only now: they stay in the level, but you can no longer read them
 -- (no prompt, no reader). The old reader hook is in ServerStorage.BW_ScriptBackups.Level4Floor_Dec5papers.
 -- the job windows report back through this remote
 local network=game.ReplicatedStorage.Game:FindFirstChild('Network')
 if network then
  local remote=network:FindFirstChild('Level4Task')
  if not remote then remote=Instance.new('RemoteEvent');remote.Name='Level4Task';remote.Parent=network end
  local last=setmetatable({},{__mode='k'})
  self._scope:Add(remote.OnServerEvent:Connect(function(player,action,id,serial,answer)
   if os.clock()-(last[player] or 0)<.15 then return end;last[player]=os.clock()
   local ok,err=pcall(self._OnTask,self,player,action,id,serial,answer)
   if not ok then warn('[ElevatorHorror] Level 4 task: '..tostring(err)) end
  end))
 end
 -- (Nov 29, Ryan: 'be able to interact with it to turn on/off') the desk fans (Utilities.DeskFans spins them): a hit box
 -- round the whole fan, TURN OFF / TURN ON. Every fan part is non-colliding.
 do
  local n=0
  for _,fan in m:GetDescendants() do
   if fan:IsA('Model') and fan:GetAttribute('DeskFan') then
    n+=1
    for _,p in fan:GetDescendants() do if p:IsA('BasePart') then p.CanCollide=false;p.CanTouch=false end end
    local cf,size=fan:GetBoundingBox()
    local hit=fan:FindFirstChild('FanHitbox') or Instance.new('Part')
    hit.Name='FanHitbox';hit.Transparency=1;hit.Anchored=true;hit.CanCollide=false;hit.CanTouch=false;hit.CanQuery=true
    hit.Size=size+Vector3.new(.3,.3,.3);hit.CFrame=cf;hit.Parent=fan
    if fan:GetAttribute('FanOn')==nil then fan:SetAttribute('FanOn',true) end
    local function label() hit:SetAttribute('EHInteractionLabel',fan:GetAttribute('FanOn') and 'TURN OFF' or 'TURN ON') end
    label()
    context.RegisterInteraction({interactionId='BW4Fan'..n,target=hit,interactionType='Panel',label=fan:GetAttribute('FanOn') and 'TURN OFF' or 'TURN ON',holdDuration=.15,allowedRunPhases={FloorActive=true},
     canUse=function() if self._state=='Stopped' then return false,'Unavailable' end;return true end,
     complete=function() fan:SetAttribute('FanOn',not fan:GetAttribute('FanOn'));label();return true,'Toggled' end})
   end
  end
 end
 -- (Nov 21) Marty on this floor
 local okM,errM=pcall(function()self._marty=Marty.new(self);self._marty:Prepare(context)end)
 if not okM then warn('[ElevatorHorror] Level 4 Marty unavailable: '..tostring(errM));self._marty=nil end

 -- vents
 local okVents,errVents=pcall(function()self:_PrepareVents(context)end)
 if not okVents then warn('[ElevatorHorror] Level 4 vents unavailable: '..tostring(errVents)) end
 self:_Publish()
 local acc=0
 self._scope:Add(RunService.Heartbeat:Connect(function(dt)acc+=dt;if acc>=.2 then local step=acc;acc=0;local ok,err=pcall(self._Step,self,step);if not ok then warn('[ElevatorHorror] Level 4 step: '..tostring(err)) end end end))
 self._scope:Add(function()for _,p in Players:GetPlayers()do for _,a in {'EHL4Task','EHL4Working','EHL4Steps','EHL4StepAt','EHL4Wire','EHL4LiftWait'} do if p:GetAttribute(a)~=nil then p:SetAttribute(a,nil) end end end end)
end
-- (Nov 24) has anyone finished talking to the lobby Marty? (or is he not here at all) -> the 4-way opens
function Floor:_MartyTalkStep()
 if self._metMarty then return end
 local m=self.Model;local npc
 for _,x in game:GetService('CollectionService'):GetTagged('MartyNPC') do if x:IsDescendantOf(m) and x:GetAttribute('TalkSets')=='L4' then npc=x break end end
 local done=npc==nil
 if not done then
  local okT,Talk=pcall(require,game.ReplicatedStorage.Game.Shared.Utilities.MartyTalk)
  for _,p in Players:GetPlayers() do
   local at,set=p:GetAttribute('EHMartyTalkAt'),p:GetAttribute('EHMartyTalkSet')
   if p:GetAttribute('EHMartyTalkedL4') and (type(set)~='string' or set:sub(1,2)~='L4' or type(at)~='number' or not okT or self:_Now()>=at+Talk.Duration(set)) then done=true end
   -- (MP audit) the floor keeps its own clock for the talk, so the 4-way still opens if the listener leaves mid-talk
   if okT and type(at)=='number' and type(set)=='string' and set:sub(1,2)=='L4' then
    local ends=at+Talk.Duration(set);if not self._talkEndsAt or ends<self._talkEndsAt then self._talkEndsAt=ends end
   end
  end
  if self._talkEndsAt and self:_Now()>=self._talkEndsAt then done=true end
 end
 if not done then return end
 self._metMarty=true
 local b=Ref(m,'MartyTalkBarrier');if b then b.CanCollide=false end
 self:_Publish()
end
function Floor:_Step(dt)
 if self._state~='Active' and self._state~='Completed' then return end
 if self._state=='Active' then pcall(self._MartyTalkStep,self) end
 -- the keycard changing hands changes the objective line
 local card=Ref(self.Model,'Keycard');local carried=card and card:GetAttribute('EHItemState')=='Carried'
 if self._stage=='Keycard' and carried~=self._cardCarried then self._cardCarried=carried;self:_Publish() end
 -- job windows close if their crew member walks away or leaves
 for id,l in self._locks do
  local target=Ref(self.Model,JOB[id].target)
  -- (R64, A3) a player who goes down lets go of the job at once
  if not l.player.Parent or not Crew.Standing(l.player) or not near(l.player,target,20) or os.clock()-l.at>120 then self:_ReleaseLock(id) end
 end
 fx('crew',function() self._machines:Step();self:_WorkStep();self:_LiftWaitStep();if not self._context.IsSuspended() then self:_IdleStep() end end)
 if self._state=='Active' and not self._context.IsSuspended() then self:_RebootStep(dt) end
 if self._marty and (self._state=='Active' or self._state=='Completed') and not self._context.IsSuspended() then local ok,err=pcall(self._marty.Step,self._marty,dt);if not ok then warn('[ElevatorHorror] Level 4 Marty: '..tostring(err)) end end
 do local slow=self.Model:GetAttribute('LiftScene')=='Slow';if slow~=(self._liftSlow==true) then self._liftSlow=slow;self:_Publish() end end -- (Dec 25)
  -- now and then a radio crackles into life
 if self._state=='Active' and self._activeAt and os.clock()-self._activeAt>40 and os.clock()>(self._nextAmbient or 0) then
  self._nextAmbient=os.clock()+self._rng:NextNumber(70,120)
  if os.clock()-(self._lastRadio or 0)>25 then
   local list=Config.Radio.Ambient
   local radios={'BreakRoomRadio','GuardDeskRadio','SupervisorRadio','WiringRadio','Monitoring'}
   -- (R64, A14) never the same call twice in a row
   local n=self._rng:NextInteger(1,#list);if n==self._lastAmbient then n=n%#list+1 end;self._lastAmbient=n
   self:_Radio(list[n],radios[self._rng:NextInteger(1,#radios)])
  end
 end
end
function Floor:Activate()
 assert(self._context);self._state='Active';self._activeAt=os.clock();self._nextAmbient=os.clock()+60
 self:_Publish()
 if self._context.SetStatus then self._context.SetStatus('LEVEL 4') end
 task.delay(Config.Radio.Arrival.delay or 10,function()if self._state=='Active' then self:_Radio(Config.Radio.Arrival,'All') end end)
end
function Floor:GetObjectiveSnapshot()return {status=self._state,progress=self:_StageIndex()-1}end
function Floor:OnParticipantStateChanged(snapshot)self._participants=snapshot.participants end
function Floor:Stop()if self._machines then self._machines:Stop() end;if self._marty then pcall(self._marty.Stop,self._marty) end;self._state='Stopped';self.Model:SetAttribute('TaskActive',false);self._scope:Destroy()end
function Floor:Destroy()self:Stop();self.Model:Destroy()end
return table.freeze(Floor)
