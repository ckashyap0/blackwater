--!nonstrict
-- MARTY ON LEVEL 4 (Nov 21, Ryan; plan in the vault: "Floor 4 - Marty Plan (Nov 21).md"). Server side.
-- Stage 2 of Marty: he still looks completely human, he only ever WALKS, and he never kills.
--   * Three of the five jobs done: the control room screens show one wrong line (StayLineAt, ControlRoom clients).
--   * All five jobs done (the moment the crew "fixed" the floor): EVERYTHING SHUTS OFF (BlackoutAt). Ceiling
--     lights, monitors and hum die with one clunk, torches stutter out for a second, a few dim red emergency
--     lamps come on. The objective becomes the existing core restart (Core Room button, stay close while it loads).
--   * A few seconds in, Marty is standing at the end of a hall under a red lamp. THE RULE: while any torch beam is
--     on him he does not move at all; when no beam is on him he walks towards the nearest crew member (each
--     client reports whether its own beam is on him - MartyF4Lit - and whether it can see him at all).
--     Out of everybody's sight he walks a little faster: he is always closer than you think.
--   * If he reaches you: his arms come up to your face, black, and you wake on the floor of a nearby room with
--     your torch knocked out of your hand (it lies beside you: PICK UP). No death, no damage.
--   * The core restart finishes: the power comes back (PowerBackAt) hall by hall, he is gone, and wet
--     footprints lead from where he stood towards the lift. If the restart is never finished, after
--     MAX_BLACKOUT seconds he simply stops coming (he is never seen again on this floor).
-- Everything players see (his body and its animation, the lights, the footprints) is drawn by every client
-- from the floor attributes below (Utilities.MartyFloor4); the server only keeps the truth:
--   BlackoutAt, PowerBackAt, StayLineAt              (server time)
--   MartyState  'Hidden' | 'Standing' | 'Walking' | 'Frozen' | 'Grab' | 'Gone'
--   MartyPos (Vector3, feet), MartyYaw (radians), MartySpeed (studs/s), MartyAt (server time of the sample)
--   MartyGrabUserId, MartyGrabAt
local Players=game:GetService('Players')
local PathfindingService=game:GetService('PathfindingService')
local Refs=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs)
local Poses=require(game.ReplicatedStorage.Game.Shared.Config.MartyF4Poses)
local M={};M.__index=M
-- his walk is played so his feet never slide: one cycle (two steps) covers 2*Stride metres, at his scale
local SCALE=3.57                      -- studs per metre at his 7.5-stud height (MartyRig fits the rig to that)
local WALK=2*Poses.Stride*SCALE/Poses.CycleSeconds -- ~3.4 studs/s
local UNSEEN=1.75                     -- out of everybody's sight he covers ground this much faster
local APPEAR=4.5                      -- seconds after the lights die that he is standing at the end of a hall
local FIRST_HOLD=3                    -- he stands still this long once he appears (the crew gets to see the rule)
local REACH=3.1                       -- studs (flat) to the target's body: the grab
local GRAB_SECONDS=1.05               -- the lunge, then the cut to black
local AWAY_SECONDS=7                  -- after a grab he is gone this long, then back at the far end of a hall
local LIT_HOLD=.45                    -- a beam report keeps him frozen this long (covers the network)
local MAX_BLACKOUT=180
local KNOCK_SECONDS=3.4
local function now() return workspace:GetServerTimeNow() end
local function flat(v) return Vector3.new(v.X,0,v.Z) end

function M.new(floor)
 local self=setmetatable({floor=floor,model=floor.Model,state='Idle',lit={},seen={},torches={}},M)
 local root=self.model:FindFirstChild('MartyF4')
 self.root=root
 return self
end

-- called once from Level4Floor:Prepare
function M:Prepare(context)
 self.context=context
 local m=self.model
 m:SetAttribute('MartyState','Hidden')
 -- the remote every client reports its beam / sight on
 local net=game.ReplicatedStorage.Game:FindFirstChild('Network')
 if net then
  local r=net:FindFirstChild('MartyF4Lit')
  if not r then r=Instance.new('RemoteEvent');r.Name='MartyF4Lit';r.Parent=net end
  local last=setmetatable({},{__mode='k'})
  self.floor._scope:Add(r.OnServerEvent:Connect(function(player,lit,seen)
   if os.clock()-(last[player] or 0)<.08 then return end;last[player]=os.clock()
   if type(lit)~='boolean' or type(seen)~='boolean' then return end
   -- a beam only counts from someone whose torch is really on and who is close enough to light him
   local pos=m:GetAttribute('MartyPos');local rootPart=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
   if lit and (player:GetAttribute('EHFlashlightOn')~=true or not pos or not rootPart or (rootPart.Position-pos).Magnitude>70) then lit=false end
   if lit then self.lit[player]=os.clock() end
   if seen then self.seen[player]=os.clock() end
  end))
 end
 -- the torches that get knocked out of your hand (one per crew slot), picked up again with PICK UP
 local dropped=self.root and self.root:FindFirstChild('DroppedTorches')
 if dropped then
  for _,t in dropped:GetChildren() do
   local hit=t.PrimaryPart
   local rec={model=t,hit=hit,owner=nil,home=t:GetPivot()}
   table.insert(self.torches,rec)
   local id='BW4Torch_'..t.Name
   rec.id=id
   context.RegisterInteraction({interactionId=id,target=hit,interactionType='Panel',label='PICK UP',holdDuration=.35,quick=true,lineOfSightModel=t,allowedRunPhases={FloorActive=true},
    canUse=function(player) if rec.owner~=player then return false,'Unavailable' end;return true end,
    complete=function(player)
     if rec.owner~=player then return false,'Unavailable' end
     rec.owner=nil;t:PivotTo(rec.home)
     player:SetAttribute('EHLightBlocked',nil) -- the torch is back in your hand (switch it on again)
     if context.SetInteractionEnabled then context.SetInteractionEnabled(id,false) end
     return true,'PickedUp'
    end})
   if context.SetInteractionEnabled then context.SetInteractionEnabled(id,false) end
  end
 end
end

-- three of the five jobs done: the wrong line on the control room screens
function M:JobsProgress(done)
 if done>=3 and not self.model:GetAttribute('StayLineAt') then self.model:SetAttribute('StayLineAt',now()) end
end

function M:Blackout()
 if self.state~='Idle' then return end
 self.state='Dark';self.darkAt=os.clock()
 self.model:SetAttribute('BlackoutAt',now())
end

function M:PowerBack()
 if self.state=='Done' then return end
 local m=self.model
 self.state='Done'
 -- he leaves footprints from where he last stood (clients draw them towards the lift)
 m:SetAttribute('MartyLastPos',m:GetAttribute('MartyPos'))
 self:_Set('Gone')
 m:SetAttribute('PowerBackAt',now())
 for _,r in self.torches do if r.owner then local p=r.owner;r.owner=nil;r.model:PivotTo(r.home);if p.Parent then p:SetAttribute('EHLightBlocked',nil) end;if self.context.SetInteractionEnabled then self.context.SetInteractionEnabled(r.id,false) end end end
end

function M:Stop()
 for _,r in self.torches do if r.owner and r.owner.Parent then r.owner:SetAttribute('EHLightBlocked',nil) end end
 for _,p in Players:GetPlayers() do if p:GetAttribute('EHMartyGrabbed') then p:SetAttribute('EHMartyGrabbed',nil) end end
end

------------------------------------------------------------------ helpers
function M:_Players()
 local out={}
 for _,p in self.context.GetPlayers() do
  local c=p.Character;local r=c and c:FindFirstChild('HumanoidRootPart');local h=c and c:FindFirstChildOfClass('Humanoid')
  if r and h and h.Health>0 and p:GetAttribute('EHLifeState')~='Dead' and not p:GetAttribute('EHMartyGrabbed') and p:GetAttribute('EHInVent')==nil then table.insert(out,{p=p,pos=r.Position}) end
 end
 return out
end
function M:_Set(state)
 if self.model:GetAttribute('MartyState')~=state then self.model:SetAttribute('MartyState',state) end
end
function M:_Publish(pos,yaw,speed)
 local m=self.model
 self.pos,self.yaw=pos,yaw
 m:SetAttribute('MartyPos',pos);m:SetAttribute('MartyYaw',yaw);m:SetAttribute('MartySpeed',speed or 0);m:SetAttribute('MartyAt',now())
end
-- the spawn at the end of a hall farthest from (and out of sight of) everyone
function M:_FarSpawn()
 local list=self.root and self.root:FindFirstChild('Spawns');if not list then return nil end
 local crew=self:_Players()
 local best,score=nil,-1
 for _,s in list:GetChildren() do
  local d=math.huge
  for _,c in crew do d=math.min(d,(c.pos-s.Position).Magnitude) end
  if #crew==0 then d=0 end
  if d>score then best,score=s,d end
 end
 return best
end
function M:_Path(from,to)
 local path=PathfindingService:CreatePath({AgentRadius=1.4,AgentHeight=7.4,AgentCanJump=false,AgentCanClimb=false,WaypointSpacing=3})
 local ok=pcall(function() path:ComputeAsync(from+Vector3.new(0,2.5,0),to) end)
 if not ok or path.Status~=Enum.PathStatus.Success then return nil end
 local pts={}
 for _,w in path:GetWaypoints() do table.insert(pts,w.Position+Vector3.new(0,.1,0)) end -- (feet on the ground: up the steps into the core room too)
 return pts
end
function M:_WakeSpot(victimPos)
 local list=self.root and self.root:FindFirstChild('WakeSpots');if not list then return nil end
 -- a nearby room, but never the one he is standing in
 local best,bd=nil,math.huge
 for _,s in list:GetChildren() do
  local dv=(s.Position-victimPos).Magnitude;local dm=self.pos and (s.Position-self.pos).Magnitude or 99
  if dm>18 and dv<bd then best,bd=s,dv end
 end
 return best
end

------------------------------------------------------------------ the grab
function M:_Grab(victim)
 local m=self.model;local p=victim.p
 self.state='Grab';self.grabAt=os.clock();self.victim=p
 local face=flat(victim.pos-self.pos);local yaw=face.Magnitude>.01 and math.atan2(-face.X,-face.Z) or self.yaw
 self:_Publish(self.pos,yaw,0)
 m:SetAttribute('MartyGrabUserId',p.UserId);m:SetAttribute('MartyGrabAt',now())
 p:SetAttribute('EHMartyGrabbed',true)
 self:_Set('Grab')
 task.delay(GRAB_SECONDS,function()
  if self.state=='Done' or not p.Parent then return end
  local c=p.Character;local r=c and c:FindFirstChild('HumanoidRootPart')
  local spot=r and self:_WakeSpot(r.Position)
  if r and spot then
   -- you come to on the floor of a nearby room
   local look=flat(spot.CFrame.LookVector);if look.Magnitude<.1 then look=Vector3.new(0,0,-1) end
   c:PivotTo(CFrame.lookAt(spot.Position+Vector3.new(0,3,0),spot.Position+Vector3.new(0,3,0)+look))
   r.AssemblyLinearVelocity=Vector3.zero
   local t=now()
   p:SetAttribute('EHKnockStyle',nil);p:SetAttribute('EHKnockedAt',t);p:SetAttribute('EHKnockedUntil',t+KNOCK_SECONDS)
   -- your torch was knocked out of your hand: it lies on the floor beside you
   p:SetAttribute('EHLightBlocked',true)
   for _,rec in self.torches do
    if not rec.owner then
     rec.owner=p
     local side=Vector3.new(math.cos(p.UserId%7),0,math.sin(p.UserId%7))*2.2
     rec.model:PivotTo(CFrame.new(spot.Position+side+Vector3.new(0,.17,0))*CFrame.Angles(0,(p.UserId%13)*.4,math.rad(90)))
     if self.context.SetInteractionEnabled then self.context.SetInteractionEnabled(rec.id,true) end
     break
    end
   end
  end
  p:SetAttribute('EHMartyGrabbed',nil)
  m:SetAttribute('MartyGrabUserId',nil)
  -- he is gone for a while, then stands at the far end of a hall again
  self.state='Away';self.awayUntil=os.clock()+AWAY_SECONDS
  self:_Set('Hidden')
 end)
end

------------------------------------------------------------------ every server step (Level4Floor:_Step)
function M:Step(dt)
 local st=self.state
 if st=='Idle' or st=='Done' or st=='Grab' then return end
 local m=self.model
 if os.clock()-(self.darkAt or os.clock())>MAX_BLACKOUT then
  -- the restart was never finished: he stops coming (never seen again on this floor)
  if m:GetAttribute('MartyState')~='Gone' then m:SetAttribute('MartyLastPos',nil);self:_Set('Gone') end
  return
 end
 if st=='Dark' then
  if os.clock()-self.darkAt>=APPEAR then
   local s=self:_FarSpawn()
   if s then
    local yaw=math.atan2(-s.CFrame.LookVector.X,-s.CFrame.LookVector.Z)
    self:_Publish(s.Position,yaw,0);self:_Set('Standing')
    self.state='Hunt';self.holdUntil=os.clock()+FIRST_HOLD;self.path=nil;self.repath=0
   end
  end
  return
 end
 if st=='Away' then
  if os.clock()>=self.awayUntil then
   local s=self:_FarSpawn()
   if s then
    self:_Publish(s.Position,math.atan2(-s.CFrame.LookVector.X,-s.CFrame.LookVector.Z),0);self:_Set('Standing')
    self.state='Hunt';self.holdUntil=os.clock()+1.5;self.path=nil;self.repath=0
   end
  end
  return
 end
 -- HUNT
 local crew=self:_Players();if #crew==0 then return end
 local litNow=false;for p,t in self.lit do if not p.Parent then self.lit[p]=nil elseif os.clock()-t<=LIT_HOLD then litNow=true end end
 local seenNow=false;for p,t in self.seen do if not p.Parent then self.seen[p]=nil elseif os.clock()-t<=.6 then seenNow=true end end
 -- the nearest crew member
 local target,td=nil,math.huge
 for _,c in crew do local d=(c.pos-self.pos).Magnitude;if d<td then target,td=c,d end end
 if flat(target.pos-self.pos).Magnitude<=REACH and math.abs(target.pos.Y-3-self.pos.Y)<5 and not litNow then self:_Grab(target);return end
 if litNow or os.clock()<(self.holdUntil or 0) then
  -- in a beam he is completely still (a lit stop mid-step: the clients hold his pose where it is)
  self:_Publish(self.pos,self.yaw,0);self:_Set(litNow and 'Frozen' or 'Standing')
  return
 end
 -- walking: follow a path to the target, re-planned now and then
 self.repath-=dt
 if not self.path or self.repath<=0 or (self.pathGoal and (self.pathGoal-target.pos).Magnitude>6) then
  self.repath=.9;self.pathGoal=target.pos
  -- (planned off the server step - ComputeAsync waits - and used once it is ready)
  if not self.computing then
   self.computing=true
   local from,goal=self.pos,target.pos-Vector3.new(0,3,0)
   task.spawn(function()
    local route=self:_Path(from,goal)
    self.computing=false
    if route and self.state=='Hunt' then
     -- start from the waypoint nearest where he is now (he kept walking while it was planned)
     local best,bd=1,math.huge
     for i,pt in route do local d=flat(pt-self.pos).Magnitude;if d<bd then best,bd=i,d end end
     self.path=route;self.wp=math.min(#route,best+1)
    end
   end)
  end
 end
 -- (no route yet - he never walks through a wall: he waits where he is until there is one)
 if not self.path then self:_Publish(self.pos,self.yaw,0);self:_Set('Standing');return end
 -- (at the end of a route: wait for the next plan)
 if not self.path[self.wp] then self:_Publish(self.pos,self.yaw,0);self:_Set('Standing');self.repath=0;return end
 local speed=WALK*(seenNow and 1 or UNSEEN)
 local left=speed*dt;local pos=self.pos;local dir=nil
 while left>0 and self.path and self.path[self.wp] do
  local goal=self.path[self.wp];local to=flat(goal-pos)
  if to.Magnitude<=left then pos=goal;left-=to.Magnitude;self.wp+=1;if to.Magnitude>.01 then dir=to.Unit end
  else dir=to.Unit;pos=pos:Lerp(goal,left/to.Magnitude);left=0 end
 end
 local yaw=self.yaw
 if dir then
  -- he turns smoothly towards where he walks (never snaps round)
  local want=math.atan2(-dir.X,-dir.Z)
  local d=(want-yaw+math.pi)%(2*math.pi)-math.pi
  yaw+=math.clamp(d,-3.2*dt,3.2*dt)
 end
 self:_Publish(pos,yaw,speed);self:_Set('Walking')
end

return M
