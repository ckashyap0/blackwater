--!nonstrict
local Config=require(game.ReplicatedStorage.Game.Shared.Config.Level5)
local Scope=require(game.ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local TweenService=game:GetService('TweenService')
local Refs=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
local Motion=require(game.ReplicatedStorage.Game.Shared.Utilities.ClientMotion) -- (R54) every screen draws the move itself
local Hazards=require(script.Parent.SlipHazards)
-- Operable parts are found by their Ref attribute, never by where they sit in Explorer.
local function Ref(root,name)return Refs.Find(root,name)end
local Floor={};Floor.__index=Floor
-- Gauge readings are re-rolled every round and never repeat the previous round's values on this
-- server (the first round also avoids the old fixed defaults: 50 PSI tank, 122 PSI line).
local lastTankStart,lastLinePressure,lastTankTarget=5,122,30
local function text(part,value)local label=part and part:FindFirstChildWhichIsA('TextLabel',true);if label then label.Text=value end end
-- Cosmetic effects (tweens, sounds, readouts) must never be able to abort a task: progress is
-- committed and published first, then effects run protected.
-- seconds after the lever: GateCut is fully black from 4.85 s until REGROUP_HOLD (5.6 s)
local REGROUP_AT=4.95
local function fx(name,fn)local ok,err=pcall(fn);if not ok then warn('[ElevatorHorror] Level 5 effect failed ('..name..'): '..tostring(err))end end
-- (R43 phase 4) a set-piece beat: every client plays Config.Level5.Beats[name] (SetPieceController)
local function beat(model,name)model:SetAttribute('Beat_'..name,workspace:GetServerTimeNow())end
function Floor.new(model,number)return setmetatable({Model=model,Number=number,_state='Inactive',_stage=1,_circuits={},_count=0,_pressure=5,_target=3,_compressor=false,_verified=false,_verifying=false,_scope=Scope.new()},Floor)end
------------------------------------------------------------------ air receiver control module
-- The lift brakes' air receiver is run from a wall-mounted control module beside the old cabinet:
--   1 START COMPRESSOR (heavy toggle switch, amber RUN lamp)
--   2 SET PSI with FILL / RELEASE on the cabinet
--   3 SEAL CHECK (key switch): three status lamps - PRESSURE, VALVES, SEAL - go amber, then green,
--     one after another; changing the pressure afterwards voids the check
--   4 LOCK
-- A green phosphor readout shows the state of every step. (The dev-check fixture keeps the old
-- three-button flow it asserts against: _simplePanel.)
local LAMP_OFF,LAMP_AMBER,LAMP_GREEN,LAMP_RED=Color3.fromRGB(46,24,18),Color3.fromRGB(255,176,60),Color3.fromRGB(90,255,120),Color3.fromRGB(255,70,50)
function Floor:_Lamp(name,color,glow)
 local lamp=Ref(self.Model,name);if not lamp then return end
 lamp.Color=color;lamp.Material=glow and Enum.Material.Neon or Enum.Material.Glass
 local light=lamp:FindFirstChild('Glow');if light then light.Enabled=glow==true;light.Color=color end
end
function Floor:_AirReadout()
 local screen=Ref(self.Model,'AirReadout');local label=screen and screen:FindFirstChildWhichIsA('TextLabel',true)
 if not label then return end
 local function c(t,col)return '<font color="'..col..'">'..t..'</font>' end
 local G,A,R,D='#78E68C','#FFB13C','#FF5A46','#3E7A4C'
 local bar=string.rep('#',self._pressure)..string.rep('.',6-self._pressure)
 local seal=self._verified and c('PASS',G) or self._verifying and c('RUNNING',A) or c('---',D)
 local nextStep
 if self._stage~=4 then nextStep=self._stage>4 and c('RECEIVER LOCKED',G) or c('STANDBY - NO SUPPLY',D)
 elseif not self._compressor then nextStep=c('START COMPRESSOR',A)
 elseif self._pressure~=self._target then nextStep=c('SET RECEIVER TO '..(self._target*10)..' PSI',A)
 elseif not self._verified then nextStep=c(self._verifying and 'CHECKING SEALS...' or 'RUN SEAL CHECK',A)
 else nextStep=c('LOCK RECEIVER',G) end
 label.Text=table.concat({
  'AIR RECEIVER R-2  //  LIFT BRAKES',
  'COMPRESSOR   '..(self._compressor and c('RUNNING',G) or c('OFF',R)),
  'RECEIVER     '..string.format('%3d',self._pressure*10)..' PSI  ['..bar..']',
  'SEAL CHECK   '..seal,
  '> '..nextStep..'_',
 },'\n')
end
function Floor:_ResetSeal()
 self._verified=false;self._verifying=false;self._sealSerial=(self._sealSerial or 0)+1
 self.Model:SetAttribute('SealVerified',false)
 fx('seal reset',function()for _,n in {'LampPressure','LampValves','LampSeal'}do self:_Lamp(n,LAMP_OFF,false)end end)
end
-- The text of task i as players read it (the air tank task names this round's random target).
function Floor:_TaskText(i)
 local step=Config.Tasks[i];if not step then return nil end
 return (string.gsub(step.text,'%%d',tostring(self._target*10)))
end
-- Mechanisms move about their authored pivots (hinges, stems, dial centres) and always make a sound.
local SOUNDS={valve={'rbxassetid://9116644054',.7,.55},lever={'rbxassetid://9119727134',.9,.6},fit={'rbxassetid://9120089122',1,.6}}
function Floor:_Sound(part,key)
 if not part then return end
 local d=SOUNDS[key];local s=part:FindFirstChild('Mechanism_'..key)
 if not s then s=Instance.new('Sound');s.Name='Mechanism_'..key;s.SoundId=d[1];s.PlaybackSpeed=d[2];s.Volume=d[3];s.RollOffMaxDistance=50;s.RollOffMinDistance=6;s.Parent=part end
 s:Play()
end
function Floor:_Swing(part,degrees,seconds,axis)
 if not part then return end
 local pivot=part:GetAttribute('PivotFrame')
 if not pivot then Motion.Move(part,Motion.Pose(part)*(axis=='x' and CFrame.Angles(math.rad(degrees),0,0) or CFrame.Angles(0,0,math.rad(degrees))),seconds);return end
 local from=Motion.Pose(part)
 local offset=pivot:ToObjectSpace(from)
 local turn=axis=='x' and CFrame.Angles(math.rad(degrees),0,0) or CFrame.Angles(0,0,math.rad(degrees))
 local target=pivot*turn*offset
 Motion.Move(part,target,seconds)
 -- detail parts riding on the lever (LeverOf = its Ref) swing with it
 local ref=part:GetAttribute('Ref')
 if ref and part.Parent then
  for _,p in part.Parent:GetDescendants()do
   if p:IsA('BasePart') and p~=part and p:GetAttribute('LeverOf')==ref then Motion.Move(p,target*from:ToObjectSpace(Motion.Pose(p)),seconds) end
  end
 end
end
-- Needles pivot at the dial centre: angle 0 points straight up.
function Floor:_Needle(needle,degrees,seconds)
 if not needle then return end
 local pivot=needle:GetAttribute('PivotFrame')
 local target=pivot and pivot*CFrame.Angles(0,0,math.rad(degrees))*CFrame.new(0,needle.Size.Y/2,0) or CFrame.new(needle.Position)*CFrame.Angles(0,0,math.rad(degrees))
 Motion.Move(needle,target,seconds)
end
function Floor:_Linkage(name)
 for _,p in self.Model:GetDescendants()do
  local offset=p:IsA('BasePart') and p:GetAttribute('MechanismOf')==name and p:GetAttribute('MoveOffset')
  if offset then Motion.Move(p,Motion.Pose(p)+offset,.45)end
 end
end
function Floor:_Available(stage)return self._state=='Active' and self._stage==stage and (stage~=1 or self._metMarty) and (stage~=4 or not self._again) and not self._context.IsSuspended(),'Unavailable'end
function Floor:_Tween(part,properties,seconds)
 if not part then return end
 local tween=TweenService:Create(part,TweenInfo.new(seconds,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),properties)
 self._scope:Add(function()tween:Cancel()end);tween:Play()
end
function Floor:_Target()
 local step=Config.Tasks[self._stage];local target=step and step.target or 'ReturnGuide'
 local targets={target}
 if self._stage==1 and not self._metMarty then
  target='';targets={} -- talking to Marty comes first (no outline on people, same as Floor 4)
 elseif self._stage==2 then
  local link=Ref(self.Model,'ReplacementLink')
  if link and link:GetAttribute('EHItemState')=='Carried' then target='LinkSocket';targets={target} end
 elseif self._stage==3 then
  -- Outline every circuit still to reset, not just the next one.
  targets={}
  for _,id in Config.SwitchIds do if not self._circuits[id] then table.insert(targets,'Switch'..id)end end
  target=targets[1]or target
 elseif self._stage==4 and self._again then
  target='';targets={}
 elseif self._stage==4 then
  -- all three panel buttons are outlined for the whole step
  if self._simplePanel then targets={'TankFill','TankBleed','TankLock'}
  elseif not self._compressor then targets={'CompressorSwitch'}
  elseif self._pressure~=self._target then targets={'TankFill','TankBleed'}
  elseif not self._verified then targets={'SealCheck'}
  else targets={'TankLock'} end
  target=targets[1]
 end
 if self.Model:GetAttribute('TaskTarget')~=target then self.Model:SetAttribute('TaskTarget',target)end
 local list=table.concat(targets,',')
 if self.Model:GetAttribute('TaskTargets')~=list then self.Model:SetAttribute('TaskTargets',list)end
end
function Floor:_Publish()
 local step=Config.Tasks[self._stage];local active=self._state=='Active'
 local enable=self._context.SetInteractionEnabled
 if enable then
  enable('BW5Isolation',active and self._stage==1 and self._metMarty==true)
  enable('BW5GateRelease',active and self._stage==5)
  for _,id in {'BW5TankFill','BW5TankBleed','BW5TankConfirm'}do enable(id,active and self._stage==4 and not self._again)end
  if not self._simplePanel then
   enable('BW5SealCheck',active and self._stage==4)
   enable('BW5Compressor',active and self._stage==4 and not self._compressor)
  end
  enable(Config.LinkSocketId,active and self._stage==2)
  for _,id in Config.SwitchIds do enable('BW5Switch'..id,active and self._stage==3 and not self._circuits[id])end
 end
 local taskText=step and self:_TaskText(self._stage) or 'Going down to Level 4'
 local link=Ref(self.Model,'ReplacementLink')
 if self._stage==2 and link and link:GetAttribute('EHItemState')=='Carried'then taskText='Put the fuse in the fuse box'end
 if self._state=='Active' and self._stage==1 and not self._metMarty then taskText='Talk to Marty' end
 if self._state=='Active' and self._stage==4 and self._again then taskText='Talk to Marty' end
 self.Model:SetAttribute('TaskText',taskText)
 self.Model:SetAttribute('TaskCount',#Config.Tasks);self.Model:SetAttribute('TaskIndex',self._stage);self.Model:SetAttribute('TaskActive',active or self._state=='Completed');self.Model:SetAttribute('BreakerProgress',self._count)
 self.Model:SetAttribute('TaskRevision',(self.Model:GetAttribute('TaskRevision') or 0)+1);self:_Target()
 fx('terminals',function()self:_Terminals()end)
end
-- The SCADA outstation screens double as the crew's live task list: every finished objective as
-- "[DONE] <task>" and the current one as "[NOW] <task>" (nothing past it is shown).
function Floor:_Terminals()
 local lines={}
 local finished=self._state=='Completed' and #Config.Tasks or math.min(self._stage-1,#Config.Tasks)
 for i=math.max(1,finished-2),finished do table.insert(lines,'> [DONE] '..self:_TaskText(i)) end -- (Dec 21) the last three only, so it always fits the screen
 if self._state=='Active' and Config.Tasks[self._stage] then table.insert(lines,'> [NOW] '..self:_TaskText(self._stage)) end
 -- the optional side protocol, filed under the job list in the same flat terminal voice
 local total=self.Model:GetAttribute('SpillsTotal')
 if Config.SideQuest and type(total)=='number' and total>0 then
  local cleared=total-(self.Model:GetAttribute('SpillsRemaining') or total)
  table.insert(lines,'OPTIONAL: MOP UP THE SPILLS')
  table.insert(lines,'> '..string.upper(string.format(Config.SideQuest.Counter,cleared,total)))
 end
 self._terminals=self._terminals or {}
 if not self._terminalsScanned then
  self._terminalsScanned=true
  for _,d in self.Model:GetDescendants()do
   if d:IsA('BasePart') and d.Name=='Screen' and d.Parent and d.Parent.Name=='DiagnosticTerminal' then
    local label=d:FindFirstChildWhichIsA('TextLabel',true)
    if label then table.insert(self._terminals,{label=label,header=(label.Text:match('^[^\n]*') or 'BLACKWATER WATER WORKS  LEVEL 5')}) end
   end
  end
 end
 for _,t in self._terminals do
  if t.label.Parent then t.label.Text=t.header..'\nJOBS\n'..table.concat(lines,'\n')..(self._state=='Active' and '\n> _' or '') end
 end
end
function Floor:_Power(id)
 self._circuits[id]=true;self._count+=1;self.Model:SetAttribute('Circuit'..id..'At',workspace:GetServerTimeNow());self.Model:SetAttribute('Circuit'..id,true)
 if self._count==3 then self.Model:SetAttribute('PowerRestored',true);self._stage=4;beat(self.Model,'PowerBack');fx('marty again',function()self:_BringMarty()end) end
 self:_Publish()
 fx('circuit',function()
  local index=table.find(Config.SwitchIds,id)
  local color=Color3.fromRGB(134,171,117)
  for _,lamp in {Ref(self.Model,'Indicator'..index),self._context.Cabin and Ref(self._context.Cabin,'BreakerIndicator'..index)}do if lamp then lamp.Color=color end end
  -- the breaker handle itself is animated by every client from Circuit<id>At (MechanismController),
   -- so the heavy pull is perfectly smooth instead of stepping along with network updates
  for _,v in self.Model:GetDescendants()do
   if v:GetAttribute('Circuit')==id then
    if v:IsA('Light')then v.Enabled=true
    elseif v:IsA('BasePart')and v:GetAttribute('Diffuser')then v.Material=Enum.Material.Neon;v.Color=Color3.fromRGB(173,187,162)end
   end
  end
  local switch=Ref(self.Model,'Switch'..id);local sound=switch and switch:FindFirstChild('Contactor');if sound then sound:Play()end
 end)
 if self._count==3 then
  fx('supply',function()
   if self._context.RestoreCabinSupply then self._context.RestoreCabinSupply()end
   if self._context.SetStatus then self._context.SetStatus('NEXT: AIR TANK TO '..(self._target*10)..' PSI')end
   self:_AirReadout()
  end)
 end
end
function Floor:TestLift()
 if not self:_Available(6)then return false,'ObjectiveIncomplete'end
 local ok,reason=self._context.CompleteObjective();if not ok then return false,reason end
 self._state='Completed';self._stage=7
 self:_Publish()
 fx('lift',function()
  text(Ref(self.Model,'PanelReadout'),'POWER ON')
  if self._context.SetStatus then self._context.SetStatus('GOING DOWN')end
 end)
 return true,'LiftTested'
end
function Floor:Prepare(context)
 assert(not self._context,'Already prepared');self._context=context
 text(Ref(self.Model,'PanelReadout'),'NO POWER')
 -- (R43) the valve is cranked shut (circle the mouse, stick or finger) and the gate lever is pulled down
 context.RegisterInteraction({interactionId='BW5Isolation',target=Refs.Get(self.Model,'IsolationValve'),interactionType='Panel',label='CLOSE VALVE',holdDuration=3,allowedRunPhases={FloorActive=true},
  -- (Dec 20 f5fix, Ryan: 'something is in the way' on the valve) the valve's own hand wheel (solid mesh in front of the
  -- valve body) blocked the server's sight check; nothing in the ValveStation itself counts as in the way now
  lineOfSightModel=Refs.Get(self.Model,'IsolationValve').Parent,
  canUse=function()return self:_Available(1)end,
  complete=function()
   if not self:_Available(1)then return false,'Unavailable'end
   self.Model:SetAttribute('LineIsolated',true);self._stage=2;self:_Publish();beat(self.Model,'ValveShut')
   fx('isolation',function()
    local wheel=Ref(self.Model,'ValveWheel')
    if wheel then
     -- the whole hand wheel (rim and spokes) turns about the stem axis
     local pivot=Motion.Pose(wheel);local turn=CFrame.Angles(0,0,math.rad(165))
     Motion.Move(wheel,pivot*turn,1)
     for _,p in self.Model:GetDescendants()do if p:IsA('BasePart')and p:GetAttribute('RotatesWith')=='ValveWheel'then Motion.Move(p,pivot*turn*pivot:ToObjectSpace(Motion.Pose(p)),1)end end
     self:_Sound(wheel,'valve')
    end
    self:_Needle(Ref(self.Model,'GaugeNeedle'),70,1.4)
    local hiss=Refs.Get(self.Model,'IsolationValve'):FindFirstChild('Pressure');if hiss then self:_Tween(hiss,{Volume=.025},1.2)end
    text(Ref(self.Model,'PressureGauge'),'3 PSI')
   end)
   return true,'Isolated'
  end})
 context.RegisterInteraction({interactionId='BW5GateRelease',target=Refs.Get(self.Model,'GateRelease'),interactionType='Panel',label='OPEN GATE',holdDuration=.5,quick=true,allowedRunPhases={FloorActive=true}, -- (Dec 20 f5fix, Ryan) a plain 0.5 s hold, no lever gesture
  canUse=function()return self:_Available(5)end,
  complete=function(player)
   if not self:_Available(5)then return false,'Unavailable'end
   self._stage=6;self.Model:SetAttribute('GateReleased',true);self:_Publish();beat(self.Model,'GateOpen')
   fx('gate',function()
    local gate=Ref(self.Model,'ReturnGate')
    if gate then
     -- Every client slides the gate leaf up into its header from this shared timestamp
     -- (Exponential in/out, 2.4 s, full travel). The server only owns the collision, which
     -- clears once the leaf is above head height.
     self.Model:SetAttribute('ReturnGateOpenedAt',workspace:GetServerTimeNow())
     local motor=self.Model:FindFirstChild('GateMotor',true);if motor then motor:Play()end
     task.delay(1.1,function()if self._state~='Stopped' and gate.Parent then gate.CanCollide=false end end)
    end
    local release=Refs.Get(self.Model,'GateRelease')
    -- (every client animates the pull itself from this timestamp - MechanismController - so it is
    -- frame-smooth; tweening it here only reached players in network-sized steps)
    self.Model:SetAttribute('GateReleaseAt',workspace:GetServerTimeNow());self:_Sound(release,'lever')
    if self._context.SetStatus then self._context.SetStatus('LIFT READY')end
   end)
   -- (Dec 22, Ryan) the whole crew comes together at the lever while every screen is black (GateCut)
   task.delay(REGROUP_AT,function()if self._state=='Active' then fx('regroup',function()self:_Regroup(player)end)end end)
   -- (R88, Ryan: 'an invisible barrier so players can't go right, you must go left and see Marty') the two walls have been on the floor since
   -- November; what switched them on had been lost
   task.delay(REGROUP_AT+.2,function()
    if self._state=='Stopped' then return end
    for _,n in {'GateRouteBarrierSouth','MartyRouteBarrier'} do local w=Ref(self.Model,n);if w then w.CanCollide=true end end
   end)
   return true,'GateReleased'
  end})
 -- The air task is the plain three-button panel again (FILL / RELEASE to the PSI on the task,
 -- then LOCK): no compressor or seal-check steps. The panel itself carries the extra detail.
 -- (The compressor / seal-check code below only runs if a map still has that module.)
 self._simplePanel=true
 local function pressureDisplay()
  self.Model:SetAttribute('TankPressure',self._pressure*10)
  fx('air readout',function()self:_AirReadout()end)
  -- one slim gold plate shows the reading; the target lives only in the objective text
  text(Refs.Get(self.Model,'TankGauge'),tostring(self._pressure*10)..' PSI')
  local reading=Refs.Get(self.Model,'TankGauge'):FindFirstChildWhichIsA('TextLabel',true)
  if reading then reading.TextColor3=self._pressure==self._target and Color3.fromRGB(110,235,120) or Color3.fromRGB(255,176,64) end
  local needle=Ref(self.Model,'TankNeedle')
  self:_Needle(needle,90-self._pressure*30,.35)
 end
 for _,entry in {{'BW5TankFill','TankFill',1,'FILL +10 PSI'},{'BW5TankBleed','TankBleed',-1,'RELEASE -10 PSI'}}do
  context.RegisterInteraction({interactionId=entry[1],target=Refs.Get(self.Model,entry[2]),interactionType='Panel',label=entry[4],holdDuration=.52,quick=true,allowedRunPhases={FloorActive=true}, -- (FILL / RELEASE are quick taps; LOCK stays a deliberate hold)
   canUse=function()
    local ok,r=self:_Available(4);if not ok then return false,r end
    if not self._simplePanel and not self._compressor then return false,'CompressorOff' end
    if self._verifying then return false,'Busy' end
    return true
   end,
   complete=function()
    if not self:_Available(4)then return false,'Unavailable'end
    if not self._simplePanel and not self._compressor then return false,'CompressorOff' end
    self._pressure=math.clamp(self._pressure+entry[3],0,6)
    -- any change after a passed seal check voids it
    if self._verified or self._verifying then self:_ResetSeal() end
    fx('pressure',function()pressureDisplay();local hiss=Refs.Get(self.Model,entry[2]):FindFirstChild('Air');if hiss then hiss:Play()end end)
    fx('pressure lamp',function()self:_Lamp('LampPressure',self._pressure==self._target and LAMP_AMBER or LAMP_OFF,self._pressure==self._target)end)
    self:_Target()
    return true,'Adjusted'
   end})
 end
 -- step 1: the compressor (heavy toggle)
 local compressor=not self._simplePanel and Ref(self.Model,'CompressorSwitch')
 if compressor then
  context.RegisterInteraction({interactionId='BW5Compressor',target=compressor,interactionType='Panel',label='START COMPRESSOR',holdDuration=1,allowedRunPhases={FloorActive=true},
   canUse=function()local ok,r=self:_Available(4);if not ok then return false,r end;if self._compressor then return false,'Unavailable' end;return true end,
   complete=function()
    if not self:_Available(4) or self._compressor then return false,'Unavailable' end
    self._compressor=true;self.Model:SetAttribute('CompressorOn',true)
    if self._context.SetInteractionEnabled then self._context.SetInteractionEnabled('BW5Compressor',false) end
    fx('compressor',function()
     local lever=Ref(self.Model,'CompressorLever');self:_Swing(lever,60,.35,'x');self:_Sound(lever,'lever')
     self:_Lamp('LampCompressor',LAMP_AMBER,true)
     local hum=compressor:FindFirstChild('CompressorRun')
     if not hum then hum=Instance.new('Sound');hum.Name='CompressorRun';hum.SoundId='rbxassetid://9112825161';hum.Looped=true;hum.Volume=.18;hum.PlaybackSpeed=1.35;hum.RollOffMinDistance=5;hum.RollOffMaxDistance=40;hum.Parent=compressor end
     hum:Play()
     self:_AirReadout()
    end)
    self:_Target();self:_Publish()
    return true,'CompressorStarted'
   end})
 end
 -- step 3: seal check (key switch) - three lamps light in turn, then the receiver can be locked
 local seal=not self._simplePanel and Ref(self.Model,'SealCheck')
 if seal then
  context.RegisterInteraction({interactionId='BW5SealCheck',target=seal,interactionType='Panel',label='RUN SEAL CHECK',holdDuration=1.5,allowedRunPhases={FloorActive=true},
   canUse=function()
    local ok,r=self:_Available(4);if not ok then return false,r end
    if not self._compressor then return false,'CompressorOff' end
    if self._pressure~=self._target then return false,'PressureUnbalanced' end
    if self._verified or self._verifying then return false,'Busy' end
    return true
   end,
   complete=function()
    if not self:_Available(4) or not self._compressor or self._pressure~=self._target or self._verified or self._verifying then return false,'Unavailable' end
    self._verifying=true;self._sealSerial=(self._sealSerial or 0)+1;local serial=self._sealSerial
    fx('seal start',function()
     local key=Ref(self.Model,'VerifyKey');self:_Swing(key,90,.25,'z');self:_Sound(seal,'fit')
     self:_AirReadout()
    end)
    -- PRESSURE, VALVES, SEAL: each goes amber, then green, one after another
    for i,n in {'LampPressure','LampValves','LampSeal'}do
     task.delay(.15+(i-1)*.55,function()if self._sealSerial==serial and self._state=='Active' then fx('seal lamp',function()self:_Lamp(n,LAMP_AMBER,true)end) end end)
     task.delay(.45+(i-1)*.55,function()if self._sealSerial==serial and self._state=='Active' then fx('seal lamp',function()self:_Lamp(n,LAMP_GREEN,true)end) end end)
    end
    task.delay(1.9,function()
     if self._sealSerial~=serial or self._state~='Active' then return end
     self._verifying=false;self._verified=true;self.Model:SetAttribute('SealVerified',true)
     fx('seal done',function()self:_AirReadout();local key=Ref(self.Model,'VerifyKey');self:_Swing(key,-90,.25,'z')end)
     self:_Target();self:_Publish()
    end)
    self:_Target()
    return true,'SealCheckStarted'
   end})
 end
 context.RegisterInteraction({interactionId='BW5TankConfirm',target=Refs.Get(self.Model,'TankLock'),interactionType='Panel',label='LOCK',holdDuration=.55,allowedRunPhases={FloorActive=true},
  canUse=function()return self:_Available(4)end,
  complete=function()
   if not self:_Available(4)then return false,'Unavailable'end
   if self._pressure~=self._target then return false,'PressureUnbalanced'end
   if not self._simplePanel and not self._verified then return false,'SealCheck' end
   fx('lock readout',function()self._stage=5;self:_AirReadout();self:_Lamp('LampSeal',LAMP_GREEN,true)end)
   fx('lock',function()local clunk=Refs.Get(self.Model,'TankLock'):FindFirstChildWhichIsA('Sound');if clunk then clunk.PlaybackSpeed=.6;clunk:Play()end end)
   self.Model:SetAttribute('TankBalanced',true);self._stage=5;self:_Publish();return true,'PressureLocked'
  end})
 if context.RunId~='HorrorFixture' then -- the dev checks keep the fixed 50 PSI start they assert against
  local rng=Random.new()
  -- a new target every round (never the same as last round), and a start reading that is never
  -- already on it
  local targets={}
  for _,psi in Config.TankTargets do if psi~=lastTankTarget then table.insert(targets,psi)end end
  self._target=targets[rng:NextInteger(1,#targets)]//10;lastTankTarget=self._target*10
  local options={}
  for p=0,6 do if p~=self._target and p~=lastTankStart then table.insert(options,p)end end
  self._pressure=options[rng:NextInteger(1,#options)];lastTankStart=self._pressure
  local line;repeat line=rng:NextInteger(96,138) until math.abs(line-lastLinePressure)>=4
  lastLinePressure=line;self.Model:SetAttribute('LinePressure',line);self.Model:SetAttribute('TankStartPressure',self._pressure*10)
  fx('gauges',function()
   text(Ref(self.Model,'PressureGauge'),line..' PSI')
   -- line gauge dial: 3 PSI sits at +70 degrees, 122 PSI at -40 degrees
   local needle=Ref(self.Model,'GaugeNeedle');if needle then self:_Needle(needle,70-(line-3)*110/119,.05)end
  end)
 end
 pressureDisplay()
 context.RegisterItem(Config.LinkItemId,Config.LinkKind,Refs.Get(self.Model,'ReplacementLink'),{hold=.68}) -- (Oct 25: taking the fuse is half a second slower)
 context.RegisterSocket(Config.LinkSocketId,Config.LinkKind,Refs.Get(self.Model,'LinkSocket'))
 Refs.Get(self.Model,'ReplacementLink'):SetAttribute('EHInteractionLabel','TAKE FUSE')
 Refs.Get(self.Model,'LinkSocket'):SetAttribute('EHInteractionLabel','PUT IN FUSE')
 self._scope:Add(Refs.Get(self.Model,'LinkSocket'):GetAttributeChangedSignal('EHInstalledItem'):Connect(function()
  if self._state=='Active' and self._stage==2 and Refs.Get(self.Model,'LinkSocket'):GetAttribute('EHInstalledItem')==Config.LinkItemId then self._stage=3;self:_Publish();text(Ref(self.Model,'PanelReadout'),'TURN ON ALL 3 SWITCHES');fx('fit',function()self:_Sound(Refs.Get(self.Model,'LinkSocket'),'fit')end)end
 end))
 for _,id in Config.SwitchIds do
  context.RegisterInteraction({interactionId='BW5Switch'..id,target=Refs.Get(self.Model,'Switch'..id),interactionType='Panel',label='SWITCH ON',holdDuration=0,quick=true,allowedRunPhases={FloorActive=true}, -- (Dec 20 f5fix, Ryan) one press, no pull-down, no bar (handle still swings from Circuit<id>At)
   canUse=function()return self:_Available(3) and not self._circuits[id],'Unavailable'end,
   complete=function()if not self:_Available(3) or self._circuits[id]then return false,'Unavailable'end;self:_Power(id);return true,'Powered'end})
 end
 for _,part in self.Model:GetDescendants()do
  local excerpt=part:GetAttribute('LoreExcerpt');local id=part:GetAttribute('LoreId')
  if part:IsA('BasePart')and type(excerpt)=='string' and type(id)=='string'then
   -- Loose papers are their own interaction class so prompts, audio and the reader all treat them as paper.
   local paper=part:GetAttribute('LoreKind')=='Paper'
   context.RegisterInteraction({interactionId=id,target=part,interactionType=paper and 'Paper' or 'Panel',label=paper and 'READ PAPER' or 'READ',holdDuration=.3,allowedRunPhases={FloorActive=true},
    canUse=function()return self._state~='Stopped' and not context.IsSuspended(),'Unavailable'end,
    complete=function(player)
     if self._state=='Stopped' or context.IsSuspended()then return false,'Unavailable'end
     player:SetAttribute('EHLoreLevel',5);player:SetAttribute('EHLoreTitle',part:GetAttribute('LoreTitle')or 'Maintenance record');player:SetAttribute('EHLoreAuthor',part:GetAttribute('LoreAuthor')or 'Station maintenance');player:SetAttribute('EHLoreExcerpt',excerpt);player:SetAttribute('EHLoreBody',part:GetAttribute('LoreBody')or excerpt);player:SetAttribute('EHLoreKind',part:GetAttribute('LoreKind')or 'Record')
     player:SetAttribute('EHLoreSerial',(player:GetAttribute('EHLoreSerial')or 0)+1);return true,'Read'
    end})
  end
 end
 -- Side task: wet-floor slips and the Janitor Closet mops (never blocks the main objective chain).
 local okHazards,errHazards=pcall(function()self._hazards=Hazards.new(self.Model);self._hazards:Prepare(context)end)
 if not okHazards then warn('[ElevatorHorror] slip hazards unavailable: '..tostring(errHazards))end
 -- keep the Protocol 04 counter on the job terminals current (silently)
 self._scope:Add(self.Model:GetAttributeChangedSignal('SpillsRemaining'):Connect(function()fx('terminals',function()self:_Terminals()end)end))
 -- Side routes: crawlable vents (never part of the objective chain).
 local okVents,errVents=pcall(function()self:_PrepareVents(context)end)
 if not okVents then warn('[ElevatorHorror] vents unavailable: '..tostring(errVents))end
 self:_Publish()
 local elapsed=0;self._scope:Add(game:GetService('RunService').Heartbeat:Connect(function(dt)elapsed+=dt;if elapsed>=.2 then elapsed=0;self:_Step()end end))
end
------------------------------------------------------------------ vents
-- Each VentRoute (Workspace.BlackwaterAuthoring.Level5.Ventilation) is a duct between two rooms,
-- with a louvred cover above head height at BOTH ends (EndA / EndB). Either cover can be opened -
-- from the room (hold E / tap: OPEN VENT) or from inside the duct once you reach it - and it comes
-- loose and drops to the floor. Wherever a cover is open you can CLIMB IN. While inside (player
-- attributes EHInVent = route, EHVentEnd = the end you came in by) you are locked crouched; it
-- clears the moment you drop out of either open end (or otherwise leave the duct).
local function inside(volume,pos)
 local p=volume.CFrame:PointToObjectSpace(pos);local h=volume.Size/2
 return math.abs(p.X)<=h.X and math.abs(p.Y)<=h.Y and math.abs(p.Z)<=h.Z
end
local CLIMB_SECONDS=1.05 -- the climb-in (matches the clients' HazardController CLIMB_SECONDS)
local ventSeen=setmetatable({},{__mode='k'}) -- player -> has been seen inside the duct since climbing in
local ventOut=setmetatable({},{__mode='k'})  -- player -> seconds spent outside the duct after that
local function clearVent(p)ventSeen[p]=nil;ventOut[p]=nil;p:SetAttribute('EHInVent',nil);p:SetAttribute('EHVentAt',nil);p:SetAttribute('EHVentEnd',nil)end
-- Everyone still standing is placed in a ring round whoever pulled the gate lever, facing the way they face. A spot must
-- have a clear line from the opener and real floor under it; the opener's own spot is the fallback.
function Floor:_Regroup(opener)
 local Players=game:GetService('Players')
 local function rootOf(p)local c=p and p.Character;local r=c and c:FindFirstChild('HumanoidRootPart');local h=c and c:FindFirstChildWhichIsA('Humanoid');if r and h and h.Health>0 then return r,h end end
 local lead,leadHum=rootOf(opener)
 local at,look,feetY
 if lead then at,look=lead.Position,lead.CFrame.LookVector;feetY=at.Y-leadHum.HipHeight-lead.Size.Y/2
 else local g=Refs.Get(self.Model,'GateRelease');at=g.Position+Vector3.new(0,-2,4.5);look=Vector3.new(0,0,1);feetY=at.Y-3 end
 look=Vector3.new(look.X,0,look.Z);look=look.Magnitude>.01 and look.Unit or Vector3.new(0,0,1)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.RespectCanCollide=true
 local skip={};for _,p in Players:GetPlayers()do if p.Character then table.insert(skip,p.Character)end end;params.FilterDescendantsInstances=skip
 local taken={}
 local function free(pos)
  for _,t in taken do if (t-pos).Magnitude<2.6 then return nil end end
  if workspace:Spherecast(at,1,pos-at,params)then return nil end
  local down=workspace:Raycast(pos+Vector3.new(0,1,0),Vector3.new(0,-9,0),params)
  if not down or math.abs(down.Position.Y-feetY)>1.5 then return nil end
  return down.Position.Y
 end
 local moved=0
 for _,p in Players:GetPlayers()do
  if p==opener or (p:GetAttribute('EHLifeState')or'Alive')~='Alive' then continue end
  local r,h=rootOf(p);if not r then continue end
  if self._participants and next(self._participants)and self._participants[tostring(p.UserId)]==nil then continue end
  -- nobody is left behind in a crawl duct
  if p:GetAttribute('EHInVent')then p:SetAttribute('EHInVent',nil);p:SetAttribute('EHVentAt',nil);p:SetAttribute('EHVentEnd',nil)end
  local spot,floorY
  for _,radius in {3.6,5.4,7.2}do
   for i=0,9 do
    local a=math.rad(180+(i%2==0 and 1 or -1)*math.ceil(i/2)*36)
    local pos=at+CFrame.fromAxisAngle(Vector3.yAxis,a):VectorToWorldSpace(look)*radius
    local y=free(pos);if y then spot,floorY=pos,y;break end
   end
   if spot then break end
  end
  if not spot then spot,floorY=at,feetY end
  table.insert(taken,spot)
  local stand=Vector3.new(spot.X,floorY+h.HipHeight+r.Size.Y/2+.05,spot.Z)
  task.spawn(function()pcall(function()p:RequestStreamAroundAsync(stand,2)end)end)
  p.Character:PivotTo(CFrame.lookAt(stand,stand+look)*r.CFrame:ToObjectSpace(p.Character:GetPivot()))
  r.AssemblyLinearVelocity=Vector3.zero;r.AssemblyAngularVelocity=Vector3.zero
  moved+=1
 end
 self.Model:SetAttribute('RegroupedAt',workspace:GetServerTimeNow());self.Model:SetAttribute('RegroupMoved',moved)
end
function Floor:_PrepareVents(context)
 self._vents={}
 local root=self.Model:FindFirstChild('Ventilation');if not root then return end
 for _,route in root:GetChildren()do
  local id=route:GetAttribute('VentId');local volume=id and Ref(route,'VentVolume'..id)
  if volume then
   local v={id=id,route=route,volume=volume,ends={}}
   self._vents[id]=v
   for _,E in {'A','B'}do
    local cover=Ref(route,'VentCover'..id..E);local mouth=Ref(route,'VentMouth'..id..E)
    if cover and mouth then
     local e={key=id..E,side=E,cover=cover,mouth=mouth,open=false}
     v.ends[E]=e
     context.RegisterInteraction({interactionId='BW5VentCover'..e.key,target=cover,interactionType='Panel',label='OPEN VENT',holdDuration=1.85,allowedRunPhases={FloorActive=true},lineOfSightModel=cover.Parent and cover.Parent.Parent,
      canUse=function(player)
       if self._state~='Active' or e.open or context.IsSuspended() then return false,'Unavailable'end
       -- from inside, only the duct you are crawling through
       local inVent=player:GetAttribute('EHInVent');if inVent and inVent~=id then return false,'Unavailable'end
       return true
      end,
      complete=function()
       if e.open or self._state~='Active' then return false,'Unavailable'end
       e.open=true;route:SetAttribute('Cover'..E..'OpenAt',workspace:GetServerTimeNow())
       context.SetInteractionEnabled('BW5VentCover'..e.key,false);context.SetInteractionEnabled('BW5VentEnter'..e.key,true)
       -- any screws still in go down with the cover (no UNSCREW prompt on a falling plate)
       for n in e.screws or {} do context.SetInteractionEnabled('BW5Screw'..e.key..n,false) end
       fx('vent cover',function()self:_DropCover(e)end)
       return true,'Opened'
      end})
     -- Four corner screws on the room side. Each one comes out with a quick twist (UNSCREW); with
     -- all four out the cover pulls free 25% faster. It can still be forced with them in, and from
     -- inside the duct (where the screw heads cannot be reached) it is always the full hold.
     e.screws={};e.screwsOut=0
     for n=1,4 do
      local hit=Ref(route,'VentScrew'..e.key..n)
      if hit then
       local sid='BW5Screw'..e.key..n
       local s={hit=hit,model=hit.Parent,out=false}
       e.screws[n]=s
       context.RegisterInteraction({interactionId=sid,target=hit,interactionType='Panel',label='UNSCREW',holdDuration=.3,quick=true,allowedRunPhases={FloorActive=true},lineOfSightModel=cover.Parent and cover.Parent.Parent,
        canUse=function(player)
         if self._state~='Active' or e.open or s.out or context.IsSuspended() then return false,'Unavailable'end
         if player:GetAttribute('EHInVent') then return false,'Unavailable'end
         return true
        end,
        complete=function()
         if s.out or e.open or self._state~='Active' then return false,'Unavailable'end
         s.out=true;e.screwsOut+=1
         context.SetInteractionEnabled(sid,false)
         -- every client spins its own copy out of the hole the moment this arrives
         s.model:SetAttribute('UnscrewedAt',workspace:GetServerTimeNow())
         task.delay(.6,function()if s.model.Parent and not e.open then s.model:Destroy()end end)
         if e.screwsOut>=4 and context.SetInteractionHoldScale then
          context.SetInteractionHoldScale('BW5VentCover'..e.key,.75)
          route:SetAttribute('Cover'..E..'Loose',true)
         end
         return true,'Unscrewed'
        end})
      end
     end
     context.RegisterInteraction({interactionId='BW5VentEnter'..e.key,target=mouth,interactionType='Panel',label='CLIMB IN',holdDuration=.25,enabled=false,requiresLineOfSight=false,allowedRunPhases={FloorActive=true},
      canUse=function(player)
       if not e.open or self._state~='Active' then return false,'Unavailable'end
       if player:GetAttribute('EHInVent') then return false,'Unavailable'end
       if (player:GetAttribute('EHKnockedUntil')or 0)>workspace:GetServerTimeNow() then return false,'Knocked'end
       return true
      end,
      complete=function(player)
       if not e.open or player:GetAttribute('EHInVent') then return false,'Unavailable'end
       player:SetAttribute('EHVentAt',workspace:GetServerTimeNow());player:SetAttribute('EHVentEnd',E);player:SetAttribute('EHInVent',id)
       return true,'Entered'
      end})
    end
   end
  end
 end
 local elapsed=0
 self._scope:Add(game:GetService('RunService').Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<.1 then return end;local step=elapsed;elapsed=0
  for _,p in game:GetService('Players'):GetPlayers()do
   local id=p:GetAttribute('EHInVent')
   if id then
    local v=self._vents[id];local root=p.Character and p.Character:FindFirstChild('HumanoidRootPart');local h=p.Character and p.Character:FindFirstChildOfClass('Humanoid')
    local since=workspace:GetServerTimeNow()-(p:GetAttribute('EHVentAt')or 0)
    local dead=not v or not root or not h or h.Health<=0
    local isIn=not dead and inside(v.volume,root.Position)
     -- (R107) a duct with a corner in it (Floor 2): any of its pieces counts
     if not dead and not isIn and v.route:GetAttribute('Corner') then for _,q in v.route:GetChildren() do if q.Name=='VentSegment' and inside(q,root.Position) then isIn=true;break end end end
    -- The climb is driven by the climber's own client and reaches the server over the network, so
    -- nothing is judged until the body has actually arrived inside the duct (a slow connection can
    -- never drop you out mid-climb and stand you up inside it). After that, being out of the duct
    -- for a beat means you have climbed out of an open end.
    if isIn then ventSeen[p]=true end
    if dead then clearVent(p)
    elseif not ventSeen[p] then
     if since>CLIMB_SECONDS+4 then clearVent(p) end -- the climb never arrived: give up cleanly
    else
     ventOut[p]=isIn and 0 or (ventOut[p] or 0)+step
     if ventOut[p]>=.35 or since>600 then clearVent(p) end
    end
   end
  end
 end))
 self._scope:Add(function()for _,p in game:GetService('Players'):GetPlayers()do if p:GetAttribute('EHInVent')then clearVent(p)end end end)
end
-- The cover comes free: every piece is welded to the plate, unanchored, pushed off the wall into
-- the room (whichever side it was opened from) and left to fall and clatter on the floor.
function Floor:_DropCover(e)
 local plate=e.cover;local model=plate.Parent
 local s=Instance.new('Sound');s.Name='VentClatter';s.SoundId='rbxassetid://9116643017';s.Volume=.8;s.PlaybackSpeed=1.1;s.RollOffMaxDistance=60;s.Parent=plate
 for _,p in model:GetDescendants()do if p:IsA('BasePart')then p.Anchored=false;p.CollisionGroup='Default' end end
 plate.CanCollide=true
 local away=(plate.Position-e.mouth.Position);away=Vector3.new(away.X,0,away.Z)
 away=away.Magnitude>.01 and away.Unit or -e.mouth.CFrame.LookVector
 pcall(function()plate:SetNetworkOwner(nil)end)
 plate.AssemblyLinearVelocity=away*4+Vector3.new(0,1.5,0)
 plate.AssemblyAngularVelocity=Vector3.new(math.random()-.5,0,math.random()-.5)*4+plate.CFrame.RightVector*3
 s:Play()
 task.delay(.9,function()if plate.Parent then local t=Instance.new('Sound');t.SoundId='rbxassetid://9116642648';t.Volume=.9;t.RollOffMaxDistance=60;t.Parent=plate;t:Play();game:GetService('Debris'):AddItem(t,4)end end)
 -- once it has come to rest it is fixed where it lies and stops colliding, so a crew member
 -- climbing in or dropping out never steps on a loose plate (no tripping, no physics jitter)
 local t0=os.clock()
 task.spawn(function()
  repeat task.wait(.2) until not plate.Parent or os.clock()-t0>4 or (os.clock()-t0>1.2 and plate.AssemblyLinearVelocity.Magnitude<.3)
  if not plate.Parent then return end
  for _,p in model:GetDescendants()do if p:IsA('BasePart')then p.Anchored=true;p.CanCollide=false;p.CanQuery=false end end
 end)
 -- the duct exhales as the cover comes away: a stronger gust of dust and air that settles back
 local exhaust=e.mouth.Parent and e.mouth.Parent:FindFirstChild('ExhaustSource')
 if exhaust then exhaust:SetAttribute('GustAt',workspace:GetServerTimeNow()) end
end
-- (Dec 5) talking to Marty (waiting by the service panel, TalkSets L5) is the floor's first objective: the valve
-- stays locked until someone has heard him out (the talk has finished), or straight away if he is not on the floor
function Floor:_MartyTalkStep()
 if self._metMarty then return end
 local npc
 for _,x in game:GetService('CollectionService'):GetTagged('MartyNPC') do if x:IsDescendantOf(self.Model) and x:GetAttribute('TalkSets')=='L5' then npc=x break end end
 local done=npc==nil
 if not done then
  local okT,Talk=pcall(require,game.ReplicatedStorage.Game.Shared.Utilities.MartyTalk);local now=workspace:GetServerTimeNow()
  for _,p in game:GetService('Players'):GetPlayers() do
   local at,set=p:GetAttribute('EHMartyTalkAt'),p:GetAttribute('EHMartyTalkSet')
   if p:GetAttribute('EHMartyTalkedL5') and (type(set)~='string' or set:sub(1,2)~='L5' or type(at)~='number' or not okT or now>=at+Talk.Duration(set)) then done=true end
   -- (MP audit) the floor keeps its own clock for the talk, so the valve still unlocks if the listener leaves mid-talk
   if okT and type(at)=='number' and type(set)=='string' and set:sub(1,2)=='L5' then
    local ends=at+Talk.Duration(set);if not self._talkEndsAt or ends<self._talkEndsAt then self._talkEndsAt=ends end
   end
  end
  if self._talkEndsAt and now>=self._talkEndsAt then done=true end
 end
 if not done then return end
 self._metMarty=true;self:_Publish()
end
-- (R88, Ryan: 'right before the gate, after you flick the three levers, you have to talk to him again. Not scary, just normal Marty, but unexpected') the
-- third breaker goes over, and he is standing behind you. He gets there while nobody is looking, has a word, and is gone before the gate
local AGAIN={Vector3.new(8,20,-171),Vector3.new(-6,20,-172),Vector3.new(24,20,-172),Vector3.new(8,20,-178),Vector3.new(-20,20,-176),Vector3.new(40,20,-176)}
function Floor:_BringMarty()
 if self._context.RunId=='HorrorFixture' then return end
 local npc
 for _,x in game:GetService('CollectionService'):GetTagged('MartyNPC') do if x:IsDescendantOf(self.Model) and x:GetAttribute('TalkSets')=='L5' and x.PrimaryPart then npc=x break end end
 local dock=Ref(self.Model,'ElevatorDock')
 if not npc or not dock then return end
 self._again=true;self._againNpc=npc;self:_Publish()
 local off=dock.Position-Vector3.new(0,20,-8)
 task.spawn(function()
  local Seen=require(script.Parent.Parent.Services.MartyDirector).Seen
  local Players=game:GetService('Players')
  local t0=os.clock()
  while self._state=='Active' and self._again and npc.Parent do
   local best,bd=nil,1e9
   for i,v in AGAIN do
    local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances={self.Model};rp.RespectCanCollide=true
    local hit=workspace:Raycast(v+off+Vector3.new(0,4,0),Vector3.new(0,-9,0),rp)
    if hit then
     local near,look=1e9,nil
     for _,p in Players:GetPlayers() do local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart');if r then local d=(r.Position-hit.Position).Magnitude;if d<near then near,look=d,r.Position end end end
     local hidden=not Seen(hit.Position+Vector3.new(0,5.2,0),npc) and not Seen(hit.Position+Vector3.new(0,1.5,0),npc)
     local late=os.clock()-t0>6
     if look and near>7 and (hidden or late) then local k=math.abs(near-15)+i*.5+(hidden and 0 or 60);if k<bd then best,bd={at=hit.Position,look=look},k end end
    end
   end
   if best then
    local flat=Vector3.new(best.look.X-best.at.X,0,best.look.Z-best.at.Z)
    local f=CFrame.lookAlong(best.at,flat.Magnitude>.1 and flat.Unit or Vector3.zAxis)
    npc:PivotTo(f*npc.PrimaryPart.CFrame:ToObjectSpace(npc:GetPivot()))
    npc:SetAttribute('TalkSets','L5B');npc:SetAttribute('SpotSerial',(npc:GetAttribute('SpotSerial') or 0)+1)
    self._againAt=os.clock()
    return
   end
   task.wait(.2)
  end
 end)
end
function Floor:_AgainStep()
 local npc=self._againNpc;local done=npc==nil or npc.Parent==nil
 if not done and self._againAt then
  local okT,Talk=pcall(require,game.ReplicatedStorage.Game.Shared.Utilities.MartyTalk);local now=workspace:GetServerTimeNow()
  for _,p in game:GetService('Players'):GetPlayers() do
   local at,set=p:GetAttribute('EHMartyTalkAt'),p:GetAttribute('EHMartyTalkSet')
   if okT and type(at)=='number' and type(set)=='string' and set:sub(1,3)=='L5B' then
    local ends=at+Talk.Duration(set);if not self._againEnds or ends<self._againEnds then self._againEnds=ends end
   end
  end
  if self._againEnds and now>=self._againEnds then done=true end
 end
 if not done then return end
 self._again=nil;self.Model:SetAttribute('MetAgainAt',workspace:GetServerTimeNow());self:_Publish()
end
function Floor:_Step()
 if self._state~='Active' or self._context.IsSuspended()then return end
 if self._stage==1 and not self._metMarty then local ok,err=pcall(self._MartyTalkStep,self);if not ok then warn('[ElevatorHorror] Level 5 Marty talk: '..tostring(err))end end
 if self._again then local ok,err=pcall(self._AgainStep,self);if not ok then warn('[ElevatorHorror] Level 5 Marty again: '..tostring(err))end end
 local link=Ref(self.Model,'ReplacementLink');local carried=link and link:GetAttribute('EHItemState')=='Carried'
 if self._stage==2 and carried~=self._linkCarried then self._linkCarried=carried;self:_Publish()else self:_Target()end
end
function Floor:Activate()assert(self._context);self._state='Active';self:_Publish();if self._context.SetStatus then self._context.SetStatus(Config.TrippedMessage)end end
function Floor:GetObjectiveSnapshot()return {status=self._state,progress=self._stage-1}end
function Floor:OnParticipantStateChanged(snapshot)self._participants=snapshot.participants end
function Floor:Stop()if self._hazards then pcall(function()self._hazards:Stop()end)end;self._state='Stopped';self.Model:SetAttribute('TaskActive',false);pcall(function()self:_Publish()end);self._scope:Destroy()end
-- (R88) Studio only, through ElevatorService:_Debug: "L5:Stage=3" jumps to a stage, "L5:Power" throws the next breaker, "L5:Gate" fills the tank and is ready to open
function Floor:Debug(cmd)
 if not game:GetService('RunService'):IsStudio() then return 'StudioOnly' end
 if cmd=='Power' then for _,id in Config.SwitchIds do if self._stage==3 and not self._circuits[id] then self:_Power(id);return id..' '..self._count end end return 'NoBreaker' end
 local n=tonumber(string.match(cmd,'^Stage=(%d)$'));if not n then return 'Unknown' end
 self._metMarty=true;self._again=nil;self._stage=n;self:_Publish();return 'Stage '..n
end
function Floor:Destroy()self:Stop();self.Model:Destroy()end

return table.freeze(Floor)
