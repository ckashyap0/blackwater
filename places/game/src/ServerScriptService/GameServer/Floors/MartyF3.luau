--!nonstrict
-- MARTY ON FLOOR 3 (Dec 5; vault "Floor 3 Rebuild Plan (Dec 5)" part 2, research "Research - Horror, Roblox & Code").
-- He changed: never the normal man again. He lives on the ROOF of the hall (the underside of the slab, between the
-- trusses), comes to NOISE, and hunts twice. Server = the truth; every client draws him (Utilities.MartyF3Client).
-- ONE state machine (enter/exit per state) + a director (Alien: Isolation's two brains):
--   Hidden    not in the hall (in the fan duct / roof void). Comes back after a pause.
--   Overhead  crawling upside down on the roof slab between two trusses, toward where the noise was (the director
--             nudges him to the noisiest bay, never to the exact player). Bays change only when nobody can see
--             either spot. A torch beam on him (clients report it) makes him SKITTER away out of the beam.
--   Telegraph 4 s: the lamps in his bay stutter, heartbeat, a long metal groan, drips (clients)
--   Drop      he drops to the floor 30-45 studs from the nearest player, out of sight, and lands crouched
--   Hunt      on all fours, by sight (clear line, 70 studs, cover blocks him) and by noise; fast when he sees you
--   Search    lost you: he slows, checks the last place, gets ANGRY (bangs on a tank) and gives up after a while
--   Climb     back up to the roof, then Hidden for a breather
--   Kill      the catch (same death scene + revive flow as Floor 4: EHMartyKillAt, context.Damage)
-- MENACE (the director): rises while he is near / in view of / right above someone; at the top he retreats
-- (Hidden 60-90 s). Hunts: at most two (Filter 4, Power; Dec 12 QA: none in Bypass, cap 2) and never in the first 3 minutes.
-- Scripted scares (ScareLedger F3 keys, per player, client side): the server only says who gets which one and when
-- (player attribute EHMF3Scare = 'id|serverTime').
-- Replicated floor attributes: MF3State, MF3Pos (feet: on the roof he hangs below it), MF3Yaw, MF3Speed, MF3At,
-- MF3Roof (bool), MF3TeleAt, MF3AngryAt, MF3KillUserId, MF3DropFrom, MF3Menace.
local Players=game:GetService('Players')
local PathfindingService=game:GetService('PathfindingService')
local M={};M.__index=M
local ROOF=-238.5          -- underside of the hall roof slab (authored; +300 in game)
local FLOOR=-292.5         -- the hall floor (authored)
local HALL={x0=-146,x1=146,z0=-84,z1=-276}
local BAYS={}              -- mid-lines between trusses (trusses every 25 from -92.5 to -267.5)
for z=-105,-255,-25 do table.insert(BAYS,z) end
local SPEED_CRAWL,SPEED_SKITTER,SPEED_HUNT,SPEED_SEARCH=5.5,12,17,9
local SIGHT=70
local KILL_SECONDS=3.6
local function now()return workspace:GetServerTimeNow() end
local function flat(v)return Vector3.new(v.X,0,v.Z) end

function M.new(floor)
 local self=setmetatable({floor=floor,model=floor.Model,state='Hidden',menace=0,noise=nil,hunts=0,lit={},
  pos=nil,yaw=0,path=nil,stateAt=os.clock(),data={}},M)
 return self
end
function M:_W(v)return v+self._offset end      -- authored -> world
function M:Prepare(context)
 self.context=context
 self._offset=Vector3.zero
 local dock=self.model:FindFirstChild('ElevatorDock',true)
 if dock and dock:IsA('BasePart') then self._offset=dock.Position-Vector3.new(0,-280,-8) end
 local m=self.model
 m:SetAttribute('MF3State','Hidden');m:SetAttribute('MF3Roof',true)
 self.floor._scope:Add(m:GetAttributeChangedSignal('Beat_LightsDie'):Connect(function()pcall(self._ShiftTape,self)end)) -- (Dec 11) Shift Change
 local net=game.ReplicatedStorage.Game:FindFirstChild('Network')
 if net then
  local r=net:FindFirstChild('MartyF3Lit') or Instance.new('RemoteEvent');r.Name='MartyF3Lit';r.Parent=net
  local last=setmetatable({},{__mode='k'})
  self.floor._scope:Add(r.OnServerEvent:Connect(function(player,lit)
   if os.clock()-(last[player] or 0)<.1 or type(lit)~='boolean' then return end
   last[player]=os.clock()
   if lit and player:GetAttribute('EHFlashlightOn')==true then self.lit[player]=os.clock() end
  end))
  local t=net:FindFirstChild('MartyF3Touch') or Instance.new('RemoteEvent');t.Name='MartyF3Touch';t.Parent=net
  local lastT=setmetatable({},{__mode='k'})
  self.floor._scope:Add(t.OnServerEvent:Connect(function(player)
   if os.clock()-(lastT[player] or 0)<.25 then return end;lastT[player]=os.clock()
   if self.state~='Hunt' and self.state~='Search' then return end
   local r=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
   if r and self.pos and flat(r.Position-self.pos).Magnitude<=6.5 and math.abs(r.Position.Y-3-self.pos.Y)<5 then self:_Kill(player) end
  end))
 end
end
-- (Dec 11) SHIFT CHANGE (the Floor 3 hook): when the hall lights die (Beat_LightsDie, stamped by Level3Floor after the
-- payoff cut) the tape speaks in the present tense, through the floor's own tape/RadioLine path. Clients draw the rest
-- (Utilities.F3ShiftChange). Marty is already Hidden for good at Lift (OnStage), so nothing can hunt during it.
function M:_ShiftTape()
 do return end -- (Dec 13, Ryan: radio only once at the start of floor 3) the Shift Change tape lines are off; the set-piece itself still plays
 if self._shiftSaid or self.stopped then return end;self._shiftSaid=true
 local C=require(game.ReplicatedStorage.Game.Shared.Config.Level3)
 for _,e in (C.ShiftChange and C.ShiftChange.Lines) or {} do
  task.delay(e.at or 0,function()
   if self.stopped or not self.floor._Line then return end
   for _,p in self.floor:_Crew() do pcall(self.floor._Line,self.floor,p,e.who or 'Shift Tape','Old',e.text) end
  end)
 end
end
function M:Activate()self.activeAt=os.clock();self:_Enter('Hidden',{until_=os.clock()+40}) end
function M:Stop()self.stopped=true;self.state='Gone';pcall(function()self.model:SetAttribute('MF3State','Gone')end) end
function M:Describe()return string.format('%s menace=%.0f hunts=%d pos=%s',self.state,self.menace,self.hunts,tostring(self.pos)) end
------------------------------------------------------------------ crew
function M:_Crew()
 local out={}
 for _,p in self.floor:_Crew() do
  if p:GetAttribute('EHInVent')~=nil then continue end -- (Dec 6) safe inside a duct, as on Floors 4 and 5
  if p:GetAttribute('EHHiding')~=nil then continue end -- (Dec 6) tucked away in a closet (HideSpots)
  local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart');local h=p.Character and p.Character:FindFirstChild('Head')
  if r and h then table.insert(out,{p=p,pos=r.Position,head=h.Position,look=h.CFrame.LookVector}) end
 end
 return out
end
local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.RespectCanCollide=true
function M:_Clear(a,b)
 local ex={}
 for _,p in Players:GetPlayers() do if p.Character then table.insert(ex,p.Character) end end
 rp.FilterDescendantsInstances=ex
 return workspace:Raycast(a,b-a,rp)==nil
end
-- can anyone see this point? (in front of them, within range, nothing solid between)
function M:_Seen(pt,range)
 for _,c in self:_Crew() do
  local d=pt-c.head
  if d.Magnitude<(range or 160) and (d.Magnitude<6 or c.look:Dot(d.Unit)>.42) and self:_Clear(c.head,pt) then return c end
 end
 return nil
end
------------------------------------------------------------------ publish
function M:_Pub(speed)
 local m=self.model
 if self.pos then m:SetAttribute('MF3Pos',self.pos) end
 m:SetAttribute('MF3Yaw',self.yaw);m:SetAttribute('MF3Speed',speed or 0);m:SetAttribute('MF3At',now())
end
function M:_Enter(state,data)
 -- exit actions
 if self.state=='Hunt' or self.state=='Search' then self.path=nil end
 self.state=state;self.stateAt=os.clock();self.data=data or {}
 local m=self.model
 m:SetAttribute('MF3State',state)
 m:SetAttribute('MF3Roof',state=='Overhead' or state=='Telegraph' or state=='Hidden')
 if state=='Telegraph' then m:SetAttribute('MF3TeleAt',now()) end
 if state=='Search' then self.data.giveUp=os.clock()+math.random(25,35) end
 self:_Pub(0)
end
------------------------------------------------------------------ noise (from Level3Floor) and stage hooks
function M:Noise(pos,amount)
 if not pos then return end
 local n=self.noise
 if not n or amount>=n.amount*.6 or os.clock()-n.at>8 then self.noise={pos=pos,amount=amount,at=os.clock()} end
 if self.state=='Search' or self.state=='Hunt' then self.data.heard=pos end
end
function M:OnStage(stage)
 self.stage=stage
 -- the two hunts: each stage that allows one arms it, the next loud noise after a short wait sets it off
 -- (Dec 5 b) the dark Power job and the loud pit pumps can set him off too; at most 3 a run, with breathers
 if stage=='Filter4' or stage=='Power' or stage=='Pumps' then self.huntArmed=os.clock()+(({Filter4=10,Power=6,Pumps=12,Bypass=18})[stage]) end
 -- (R45 playtest) the blackout is the scariest window: cut any breather short so he is back in the roof for it
 if stage=='Power' and self.state=='Hidden' and self.data then self.data.until_=math.min(self.data.until_ or 0,os.clock()+4) end
 if stage=='Lift' then self.huntArmed=nil;if self.state~='Kill' then self:_Enter('Hidden',{until_=math.huge}) end end
end
-- a scripted scare for the players it concerns (client side, ledger-guarded per player)
-- (Dec 11) cut beats (vault "Dec11 - Horror Direction"): never sent in a run; a forced Studio scare still plays them.
-- 'shift' (Studio only) stamps Beat_LightsDie: the hall lamps die and Shift Change runs. Abstract beats (breathe, late,
-- knock, lie) are normally picked by each client's director; L3:Scare=<id> forces one on the first player.
local CUT={scream=true,window=true,crawl=true,peek=true,fingers=true,stairs=true,duct=true,fan=true,dust=true,drum=true,rattle=true,arrival=true,table=true,objective=true}
function M:Scripted(id,force)
 if id=='shift' then if force then self.model:SetAttribute('Beat_LightsDie',now());return 'Shift' end;return 'ForcedOnly' end
 if CUT[id] and not force then return 'Cut '..tostring(id) end
 local crew=self:_Crew();if #crew==0 then return 'NoCrew' end
 local pick={}
 if id=='window' then -- whoever stands at the analyser
  local t=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs).Find(self.model,'Analyser')
  for _,c in crew do if t and (c.pos-t.Position).Magnitude<20 then table.insert(pick,c.p) end end
 elseif id=='scream' then -- the one in the fan room
  local best=crew[1].p
  for _,c in crew do if c.pos.X<self:_W(Vector3.new(-130,0,0)).X then best=c.p break end end
  pick={best}
 elseif id=='reflect' then -- whoever is nearest the header console
  local t=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs).Find(self.model,'HeaderScreen')
  local best,bd=crew[1].p,1e9
  for _,c in crew do local d=t and (c.pos-t.Position).Magnitude or 0;if d<bd then best,bd=c.p,d end end
  pick={best}
 elseif id=='sweep' then -- everyone: each screen plays it once, when its own torch is on in the hall
  for _,c in crew do table.insert(pick,c.p) end
 elseif id=='crawl' then
  local best,bd=crew[1].p,1e9
  local ref=self.pos or self:_W(Vector3.new(0,FLOOR,-160))
  for _,c in crew do local d=(c.pos-ref).Magnitude;if d<bd then best,bd=c.p,d end end
  pick={best}
 else pick={crew[1].p} end
 for _,p in pick do if p then p:SetAttribute('EHMF3Scare',id..'|'..string.format('%.2f',now())..(force and '|f' or '')) end end
 return 'Sent '..id
end
function M:Force(state)
 if state=='Hunt' then
  local n=self:_Nearest()
  self.noise={pos=n and n.pos or self:_W(Vector3.new(0,FLOOR,-150)),amount=1,at=os.clock()}
  self.hunts=math.min(self.hunts,1);self:_StartTelegraph();return 'Telegraph'
 elseif state=='Hidden' then self:_Enter('Hidden',{until_=os.clock()+10});return 'Hidden'
 elseif state=='Overhead' then return tostring(self:_SpawnOverhead()) end
 return 'Unknown'
end
------------------------------------------------------------------ helpers
function M:_Nearest()
 local best,bd=nil,1e9
 for _,c in self:_Crew() do local d=self.pos and flat(c.pos-self.pos).Magnitude or 0;if d<bd then best,bd=c,d end end
 return best,bd
end
function M:_InHall(pos)
 local a=pos-self._offset
 return a.X>HALL.x0 and a.X<HALL.x1 and a.Z<HALL.z0 and a.Z>HALL.z1
end
function M:_RoofPoint(x,bayZ)return self:_W(Vector3.new(math.clamp(x,HALL.x0+4,HALL.x1-4),ROOF,bayZ)) end
function M:_BayNear(pos)
 local a=pos-self._offset;local best,bd=BAYS[1],1e9
 for _,z in BAYS do local d=math.abs(a.Z-z);if d<bd then best,bd=z,d end end
 return best
end
-- appear on the roof, in a bay nobody is looking at (prefer one near the noise)
function M:_SpawnOverhead()
 local n=self:_Nearest()
 local target=(self.noise and self.noise.pos) or (n and n.pos) or self:_W(Vector3.new(0,FLOOR,-160))
 local order=table.clone(BAYS)
 local tz=(target-self._offset).Z
 table.sort(order,function(a,b)return math.abs(tz-a)<math.abs(tz-b) end)
 for _,z in order do
  for _,dx in {-60,60,-100,100,0} do
   local p=self:_RoofPoint((target-self._offset).X+dx,z)
   if not self:_Seen(p+Vector3.new(0,-2.5,0)) then
    self.pos=p;self.bay=z;self:_Enter('Overhead');return true
   end
  end
 end
 return false
end
------------------------------------------------------------------ step
function M:Step(dt)
 if self.stopped or not self.activeAt then return end
 -- a camera cut is playing: hold everything (deadlines slide so no timer expires off camera)
 if self.floor.InCut and self.floor:InCut() then
  if self.data and self.data.until_ then self.data.until_+=dt end
  if self.huntArmed then self.huntArmed+=dt end
  return
 end
 local dock=self._dock or self.model:FindFirstChild('ElevatorDock',true);self._dock=dock
 if dock then self._offset=dock.Position-Vector3.new(0,-280,-8) end
 local s=self.state
 local crew=self:_Crew()
 -- menace: close, in view, or right above someone
 if self.pos and (s=='Overhead' or s=='Hunt' or s=='Search') then
  local add=0
  for _,c in crew do
   local d=flat(c.pos-self.pos).Magnitude
   if d<45 then add+=(45-d)/45*8 end
   if self:_Seen(self.pos+Vector3.new(0,s=='Overhead' and -2.5 or 2.5,0),90)==c then add+=6 end
  end
  self.menace=math.clamp(self.menace+add*dt-(add==0 and 4*dt or 0),0,100)
 else self.menace=math.max(0,self.menace-6*dt) end
 self.model:SetAttribute('MF3Menace',math.floor(self.menace))
 if s=='Hidden' then
  if os.clock()>=(self.data.until_ or 0) and self.stage and self.stage~='Arrival' and self.stage~='Lift' and #crew>0 then self:_SpawnOverhead() end
 elseif s=='Overhead' then self:_OverheadStep(dt,crew)
 elseif s=='Telegraph' then
  if os.clock()-self.stateAt>=4 then self:_Drop() end
 elseif s=='Drop' then
  if os.clock()-self.stateAt>=.9 then self:_Enter('Hunt',{repath=0});self.menace=40 end
 elseif s=='Hunt' or s=='Search' then self:_HuntStep(dt,crew)
 elseif s=='Climb' then
  if os.clock()-self.stateAt>=1.6 then
   self.bay=self:_BayNear(self.pos)
   self.pos=self:_RoofPoint((self.pos-self._offset).X,self.bay)
   self:_Enter('Hidden',{until_=os.clock()+math.random(60,90)})
  end
 end
end
function M:_OverheadStep(dt,crew)
 -- the breather: menace at the top -> away for a while (R45: in the blackout he drops instead, while hunts remain)
 if self.menace>=100 then
  if self.stage=='Power' and self.hunts<2 then self.menace=60;self:_StartTelegraph();return end
  self.menace=60;self:_Enter('Hidden',{until_=os.clock()+math.random(60,90)});return
 end
 -- a beam on him: skitter away out of it
 local litBy=nil;for p,t in self.lit do if os.clock()-t<.4 then litBy=p end end
 local speed=SPEED_CRAWL
 local cur=(self.pos-self._offset).X
 local goalX=cur
 if litBy then
  local r=litBy.Character and litBy.Character:FindFirstChild('HumanoidRootPart')
  if r then local away=cur-((r.Position-self._offset).X);goalX=cur+(away>=0 and 30 or -30) end
  speed=SPEED_SKITTER;self.model:SetAttribute('MF3LitAt',now())
 elseif self.noise and os.clock()-self.noise.at<20 then
  local nx=(self.noise.pos-self._offset).X
  goalX=nx+((cur>nx) and 14 or -14) -- near it, never right over it
  -- the noise is in another bay: move bays when nobody can see either spot
  local nb=self:_BayNear(self.noise.pos)
  if nb~=self.bay then
   local to=self:_RoofPoint(goalX,nb)
   if not self:_Seen(self.pos+Vector3.new(0,-2.5,0)) and not self:_Seen(to+Vector3.new(0,-2.5,0)) then self.pos=to;self.bay=nb;self:_Pub(0);return end
  end
 else
  -- idle wandering within the bay
  self.data.wander=self.data.wander or (cur+math.random(-40,40))
  goalX=self.data.wander
  if math.abs(goalX-cur)<2 then self.data.wander=nil end
 end
 local stepX=math.clamp(goalX-cur,-speed*dt,speed*dt)
 if math.abs(goalX-cur)<1.5 then stepX=0 end
 self.pos=self:_RoofPoint(cur+stepX,self.bay)
 if stepX~=0 then self.yaw=stepX>0 and -math.pi/2 or math.pi/2 end
 self:_Pub(math.abs(stepX)/math.max(dt,1e-3))
 -- a hunt: armed by the stage, set off by a loud noise (or after a while anyway)
 if self.huntArmed and os.clock()>=self.huntArmed and self.hunts<2 and os.clock()-self.activeAt>180 then
  if (self.noise and os.clock()-self.noise.at<3 and self.noise.amount>=.5) or os.clock()-self.huntArmed>25 then self:_StartTelegraph() end
 end
end
function M:_StartTelegraph()
 self.huntArmed=nil;self.hunts+=1
 if not self.pos or self.state=='Hidden' then self:_SpawnOverhead() end
 self:_Enter('Telegraph')
end
-- he drops 30-45 studs from the nearest player, somewhere nobody is looking
function M:_Drop()
 local near=self:_Nearest()
 local centre=near and near.pos or self:_W(Vector3.new(0,FLOOR,-160))
 local spot=nil
 local fy=self:_W(Vector3.new(0,FLOOR,0)).Y
 for i=1,24 do
  local a=math.random()*math.pi*2;local r=math.random(30,45)
  local p=Vector3.new(centre.X+math.cos(a)*r,fy,centre.Z+math.sin(a)*r)
  if self:_InHall(p) then
   local down=workspace:Raycast(p+Vector3.new(0,6,0),Vector3.new(0,-12,0),rp)
   -- (Dec 5 b) the hall is full of machinery now: the spot must be open floor (nothing solid in a 4x5x4 box)
   local clear=true
   if down then
    local op=OverlapParams.new();op.FilterType=Enum.RaycastFilterType.Include;op.FilterDescendantsInstances={self.model};op.RespectCanCollide=true
    for _,h in workspace:GetPartBoundsInBox(CFrame.new(down.Position+Vector3.new(0,2.8,0)),Vector3.new(4,5,4),op) do if h~=down.Instance and (h.Position.Y+h.Size.Y/2)>down.Position.Y+.15 then clear=false break end end
   end
   if down and clear and math.abs(down.Position.Y-p.Y)<.6 and not self:_Seen(p+Vector3.new(0,2,0)) then spot=down.Position break end
  end
 end
 spot=spot or self:_W(Vector3.new(0,FLOOR,-160))
 self.model:SetAttribute('MF3DropFrom',self:_RoofPoint((spot-self._offset).X,self:_BayNear(spot)))
 self.pos=spot
 local f=near and flat(near.pos-spot) or Vector3.new(0,0,-1);if f.Magnitude>.1 then self.yaw=math.atan2(-f.X,-f.Z) end
 self:_Enter('Drop')
end
function M:_Path(from,to)
 local path=PathfindingService:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=false,AgentCanClimb=false,WaypointSpacing=4})
 local ok=pcall(function()path:ComputeAsync(from+Vector3.new(0,2.5,0),to)end)
 if not ok or path.Status~=Enum.PathStatus.Success then return nil end
 local pts={};for _,w in path:GetWaypoints() do table.insert(pts,w.Position) end
 return pts
end
function M:_HuntStep(dt,crew)
 local d=self.data
 local eye=self.pos+Vector3.new(0,3,0)
 local seen=nil
 for _,c in crew do
  local dd=(c.head-eye).Magnitude
  if dd<SIGHT and self:_Clear(eye,c.head) then if not seen or dd<(seen.head-eye).Magnitude then seen=c end end
 end
 local target
 if seen then
  if self.state=='Search' then self:_Enter('Hunt',{repath=0});d=self.data end
  d.last=seen.pos;d.lastAt=os.clock()
  target=seen.pos
 else
  if self.state=='Hunt' and os.clock()-(d.lastAt or self.stateAt)>4 then local h,l=d.heard,d.last;self:_Enter('Search',{repath=0,heard=h,last=l});d=self.data end
  target=d.heard or d.last
 end
 if self.state=='Search' then
  if not d.angry and os.clock()-self.stateAt>8 then d.angry=true;self.model:SetAttribute('MF3AngryAt',now()) end
  if os.clock()>=(d.giveUp or math.huge) then self:_Enter('Climb');return end
 end
 if not target then
  if self.state=='Hunt' then self:_Enter('Search',{repath=0}) end
  self:_Pub(0);return
 end
 local speed=(self.state=='Hunt' and seen) and SPEED_HUNT or SPEED_SEARCH
 local goal
 if seen and self:_Clear(eye,seen.pos) then goal=Vector3.new(target.X,self.pos.Y,target.Z);self.path=nil
 else
  d.repath=(d.repath or 0)-dt
  if not self.path or d.repath<=0 then self.path=self:_Path(self.pos,target);d.repath=1;self.pathI=2 end
  if self.path and self.path[self.pathI] then goal=self.path[self.pathI] else goal=nil end
  if goal and flat(goal-self.pos).Magnitude<2 then self.pathI+=1 end
 end
 if goal then
  local v=flat(goal-self.pos)
  local step=math.min(v.Magnitude,speed*dt)
  if v.Magnitude>.05 then
   self.pos=self.pos+v.Unit*step;self.pos=Vector3.new(self.pos.X,goal.Y,self.pos.Z)
   self.yaw=math.atan2(-v.X,-v.Z)
  end
  self:_Pub(step/math.max(dt,1e-3))
 else self:_Pub(0) end
 if not seen and target and flat(target-self.pos).Magnitude<3 then d.heard=nil;d.last=nil end
 if seen and flat(seen.pos-self.pos).Magnitude<4 and math.abs(seen.pos.Y-3-self.pos.Y)<5 then self:_Kill(seen.p) end
 if self.menace>=100 and self.state=='Search' then self:_Enter('Climb') end
end
function M:_Kill(p)
 if self.state=='Kill' then return end
 local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart');if not r then return end
 self:_Enter('Kill')
 local t0=now()
 -- (R45 council) a lone player is not wiped: decided when the catch starts, so a teammate's revive or exit
 -- during the scare cannot flip it; the push needs the same character, a live floor and a real checkpoint part
 local crew=self.floor and self.floor._Crew and self.floor:_Crew() or {}
 local cp=#crew<=1 and require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs).Find(self.model,'SoloCheckpoint')
 if cp and not cp:IsA('BasePart') then cp=nil end
 local char=p.Character
 self.model:SetAttribute('MF3KillUserId',p.UserId)
 p:SetAttribute('EHMartyKillAt',t0)
 r.Anchored=true
 task.delay(KILL_SECONDS,function()
  if r.Parent then r.Anchored=false end
  if cp then
   if not self.stopped and p.Parent and p.Character==char and cp.Parent then
    require(script.Parent.PushBack).Run({p},cp)
    self.model:SetAttribute('MF3SoloPushAt',now())
   end
  elseif p.Parent and self.context.Damage then
   local ok,code=self.context.Damage({targetUserId=p.UserId,sourceId='MartyF3',damageType='Attack',lethal=true,bypassDowned=true})
   if not ok then warn('[ElevatorHorror] Marty F3 catch not applied: '..tostring(code)) end
  end
  p:SetAttribute('EHMartyKillAt',nil);self.model:SetAttribute('MF3KillUserId',nil)
  if not self.stopped then self:_Enter('Climb') end
 end)
end
return M
