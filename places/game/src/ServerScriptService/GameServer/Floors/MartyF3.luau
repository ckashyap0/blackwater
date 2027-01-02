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
local Config=require(game.ReplicatedStorage.Game.Shared.Config.Level3)
local StairMotion=require(game.ReplicatedStorage.Game.Shared.Utilities.BW3Motion)
local M={};M.__index=M
local MAX_SCENES=3 -- (R84) HIDE this many times a run; the last run to the lift is on top
local ROOF=-238.5          -- underside of the hall roof slab (authored; +300 in game)
local FLOOR=-292.5         -- the hall floor (authored)
local HALL={x0=-146,x1=146,z0=-84,z1=-276}
local BAYS={}              -- mid-lines between trusses (trusses every 25 from -92.5 to -267.5)
for z=-105,-255,-25 do table.insert(BAYS,z) end
local SPEED_CRAWL,SPEED_SKITTER,SPEED_HUNT,SPEED_SEARCH=5.5,12,17,6.5 -- (R78: he WALKS when he looks for you)
local SIGHT=82 -- (R90, Ryan: 'a tad bit more able to see you from far away'; it was 70)
local UNDER_QUIET=15 -- (R90) nobody up here, and nothing to hear from below for this long: he goes
local KILL_SECONDS,KILL_CLOSET=3.6,2.8 -- (R80: the whole of it plays; it was cut to 2.3) = MartyF3Client CATCH.len / CATCH_CLOSET.len
-- (Dec 14 martymech) SENSES AND FAIRNESS. Nobody sees him on the ROOF except in a chase (clients hide him on the
-- roof; MartyF3Client F3_NO_SIGHT), and the chase must be fair. Alien: Isolation's two brains: the director (menace,
-- the drop) may know roughly where you are; the hunter only knows what he SEES (a cone ahead, all round when close or
-- locked on; walls and machines block) and HEARS (running feet carry, walking only close by). Lost you: the last place,
-- where you were heading, a few spots round it, then he gives up and climbs away. Players walk 12 and sprint 18 (5 s,
-- then ~3 s at a walk = ~15.75 on average): seen he runs 15.5 (a walker is caught, a runner who keeps going holds
-- his lead), lost he runs 13, searching 9. Breaking his line of sight or hiding is how you get away.
SPEED_HUNT=16.2 -- (Dec 27, Ryan: 'a bit faster') on two legs; sprint 18, walk 12
local SPEED_CRAWL_HUNT=17 -- the one hunt on all fours
local SPEED_LOST=13
local SPEED_LEAVE,SPEED_ANGRY=9,11 -- (R78) a jog
local TUCKED=2.4 -- (R78) everybody out of sight in a hiding place this long: he gives up and goes
local VIEW_COS=math.cos(math.rad(75)) -- 150 degree cone ahead
local NEAR=10                          -- inside this he feels you all round
local HEAR_SPRINT,HEAR_WALK=42,14      -- footsteps heard this far (half as far through walls)
local GRACE=2                          -- from the drop: fall + unfold, no catch before this
local HUNT_MAX=55                      -- the longest chase; then he loses interest (search, then gone)
local CAMP=20                          -- chasing one player this long: anyone else in view comes first
local CLOSET_PRE=2.05                -- (Dec 27) = Utilities.F3Closet Pre: the doors, the laugh, the grab; then the catch
local DOWN_T,JUMP_T=2.05,.5             -- (R87) = Utilities.F3Down: down the hatch ladder, and off it at you
local AFK=45                           -- not moved this long (and not working a job): last pick as a target
local LOST_AFTER=3.5                   -- out of sight this long: the chase becomes a search
local DOOR_OFF=4.3 -- (R110) how near he comes to a locker with somebody in it that he has not seen
local PACE,PACE_MAX=1.25,2.45 -- (R110, Ryan: 'every time he comes back, make both him and his audio 1.25x faster')
local REACH=4                          -- the catch (flat studs, clear line between bodies)
-- (Dec 20 martymech, Ryan: 'when you spawn in he doesn't see you') SPAWN GRACE: a player who has just arrived on the
-- floor (first seen, incl. a late arrival or a rejoin) or just came back (new character, revive, checkpoint push or
-- any teleport) does not exist for him - no sight, hearing, targeting, drop spot, menace or catch - for this long,
-- and never while standing by the lift (the landing)
local GRACE_ARRIVE,GRACE_RESPAWN,LIFT_SAFE=20,10,30
local GRACE_BACK=5 -- (R111, Ryan: 'make it so he can see you also') back from a death: exactly as long as SurvivalService protects you, then you are there for him again
local function now()return workspace:GetServerTimeNow() end
local function flat(v)return Vector3.new(v.X,0,v.Z) end

function M.new(floor)
 local self=setmetatable({floor=floor,model=floor.Model,state='Hidden',menace=0,noise=nil,hunts=0,lit={},
  scenes=0,crawled=true, -- (R78, Ryan: no spider Marty in the water part) he never comes out of the roof on all fours any more
  pos=nil,yaw=0,path=nil,stateAt=os.clock(),data={},_moved=setmetatable({},{__mode='k'})},M)
 return self
end
function M:_W(v)return v+self._offset end      -- authored -> world
-- The camera returns before the final 0.15 s hold and 0.35 s fade-in.
local function cameraHeld(floor)
 return (floor.InCut and floor:InCut()) or (floor._cutUntil and floor._cutUntil>0 and os.clock()<floor._cutUntil+.5)
end
function M:Prepare(context)
 self.context=context
 self._offset=Vector3.zero
 local dock=self.model:FindFirstChild('ElevatorDock',true)
 if dock and dock:IsA('BasePart') then self._offset=dock.Position-Vector3.new(0,-280,-8) end
 local m=self.model
 m:SetAttribute('MF3State','Hidden');m:SetAttribute('MF3Roof',true)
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
   if self._cutHeldAt or cameraHeld(self.floor) or context.IsSuspended() then return end
   if os.clock()-(lastT[player] or 0)<.25 then return end;lastT[player]=os.clock()
    if self.state~='Hunt' and self.state~='Search' or self.data.leaving then return end
    -- (Dec 14 martymech) believable only: not hidden or in a vent, past the landing grace, and no wall between the
    -- bodies (6.5 studs covers the network delay between your screen and the server)
    if player:GetAttribute('EHHiding')~=nil or player:GetAttribute('EHInVent')~=nil or player:GetAttribute('EHMartyKillAt') then return end
    if player:GetAttribute('EHLifeState')~='Alive' then return end -- (R58) someone down or dead is never caught again
    if os.clock()-(self.huntStart or 0)<GRACE or self:_Graced(player) then return end -- (Dec 20) spawn grace
    local r=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
    if r and self.pos and flat(r.Position-self.pos).Magnitude<=6.5 and math.abs(r.Position.Y-3-self.pos.Y)<5 and self:_Clear(self.pos+Vector3.new(0,2.5,0),r.Position) then self:_Kill(player) end
  end))
 end
end
-- (R60 A8) the floor is done: hidden for good. A catch already playing runs to its end first (_Kill), so whoever he has
-- still goes down or back to the checkpoint. Not Stop(), which would cut it short.
function M:Retire()
 self.retired=true;self.huntArmed=nil
 if not self.stopped and self.state~='Kill' and self.state~='Closet' and self.state~='Hidden' then self:_Enter('Hidden',{until_=math.huge}) end
end
function M:Activate()self.activeAt=os.clock();self:_Enter('Hidden',{until_=os.clock()+40}) end
function M:Stop()self.stopped=true;self.state='Gone';pcall(function()self.model:SetAttribute('MF3State','Gone')end) end
function M:Describe()return string.format('%s menace=%.0f hunts=%d pos=%s',self.state,self.menace,self.hunts,tostring(self.pos)) end
------------------------------------------------------------------ crew
local LIFT_IN=-9 -- authored Z of the lift's sill (ElevatorDock is at -8)
function M:_Crew()
 local out={}
 for _,p in self.floor:_Crew() do
  local graced=self:_Graced(p) -- (Dec 20) evaluated first, so positions are tracked even while in a vent or closet
  if p:GetAttribute('EHInVent')~=nil then continue end
  if graced then continue end -- (Dec 6) safe inside a duct, as on Floors 4 and 5
  if p:GetAttribute('EHHiding')~=nil then continue end -- (Dec 6) tucked away in a closet (HideSpots)
  -- (Dec 14 martymech) being caught, down or dead: not his any more
  local life=p:GetAttribute('EHLifeState');if life=='Dead' or life=='Downed' or p:GetAttribute('EHMartyKillAt') then continue end
  local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart');local h=p.Character and p.Character:FindFirstChild('Head')
  local hum=p.Character and p.Character:FindFirstChildOfClass('Humanoid')
  -- (R78) the last stretch: in the lift you made it. He does not come in after anybody who is waiting there for the others
  if r and self.final then
   local a=r.Position-self._offset
   if a.Z>LIFT_IN and math.abs(a.X)<10 and a.Y>-284 then continue end
  end
  if r and h and (not hum or hum.Health>0) then
   -- (Dec 14 martymech) AFK: not moved 3 studs in AFK s (and not working a job) = his last pick
   local mv=self._moved and self._moved[p]
   if not mv or (r.Position-mv.pos).Magnitude>3 then mv={pos=r.Position,at=os.clock()};if self._moved then self._moved[p]=mv end end
   local afk=os.clock()-mv.at>AFK and p:GetAttribute('EHActiveInteraction')==nil
   table.insert(out,{p=p,pos=r.Position,head=h.Position,look=h.CFrame.LookVector,vel=r.AssemblyLinearVelocity,afk=afk})
  end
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
 -- (Dec 25) from the upper rooms there is no roof to climb to: he is simply gone
 if state=='Climb' and self.pos and not self:_InHall(self.pos) then state='Hidden';data={until_=math.max(os.clock()+math.random(40,60),self.downUntil or 0)} end
 -- exit actions
 if self.state=='Hunt' or self.state=='Search' then self.path=nil end
 self.state=state;self.stateAt=os.clock();self.data=data or {}
 local m=self.model
 m:SetAttribute('MF3State',state)
 m:SetAttribute('MF3Roof',state=='Overhead' or state=='Telegraph' or state=='Hidden')
 if state=='Telegraph' then m:SetAttribute('MF3TeleAt',now()) end
 if state=='Search' then self.data.giveUp=os.clock()+math.random(18,26) end -- (Dec 14) was 25-35
 if state~='Search' and state~='Hunt' then self:_SetBelow(false);self.leaveTo=nil;m:SetAttribute('MF3Prowl',nil) end -- (R76)
 self:_Pub(0)
end
------------------------------------------------------------------ noise (from Level3Floor) and stage hooks
function M:Noise(pos,amount)
 if not pos then return end
 local n=self.noise
 if not n or amount>=n.amount*.6 or os.clock()-n.at>8 then self.noise={pos=pos,amount=amount,at=os.clock()} end
 if self.state=='Search' or self.state=='Hunt' then self.data.heard=pos;self.data.heardAt=os.clock() end
end
-- (R79, Ryan: 'add a voice chat thing where if you talk too loud he can find you') Level3Windows passes on how loud somebody was: 1 = loud,
-- 2 = shouting. Nothing of what is said ever leaves their own machine. Hunting: he goes to it, and a locker does not help you if you shout in it.
-- Away: he has had enough of it after a while, and comes to look
function M:Voice(p,level)
 local C=Config.Voice
 if self.stopped or self.state=='Kill' or self.state=='Closet' or self:_Graced(p) or p:GetAttribute('EHInVent')~=nil then return nil end
 if p:GetAttribute('EHL3InChamber') then -- (R90) down there it only tells him that somebody is
  local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  if r and self.pos and flat(r.Position-self.pos).Magnitude<C.Hear[level] then self.underLoud=os.clock() end
  return nil
 end
 local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart');if not r or p:GetAttribute('EHLifeState')~='Alive' then return nil end
 local t=os.clock()
 if self.state=='Hunt' or self.state=='Search' then
  if not self.pos or flat(r.Position-self.pos).Magnitude>C.Hear[level] or math.abs(r.Position.Y-self.pos.Y)>14 then return nil end
  local d=self.data
  if d.leaving and p:GetAttribute('EHHiding')==nil and not self.leaveTo then d.leaving=nil end
  if p:GetAttribute('EHHiding')~=nil then
   -- in a locker: once and he comes to listen, near it. Again, with him this close, and he knows which one
   if not self.closet and not d.leaving and (level>=2 or d.voiceP==p) and flat(r.Position-self.pos).Magnitude<C.Locker then
    for _,s in self.floor._hideSpots or {} do if s.who==p then
     self.closet={p=p,s=s,char=p.Character,at=t,stuck=0};self.model:SetAttribute('MF3SawUserId',p.UserId);return 'Locker'
    end end
   end
   d.voiceP=p
  end
  d.leaving=nil;d.tucked=0;d.heard=r.Position;d.heardAt=t;d.pauseUntil=nil;self.path=nil
  self.noise={pos=r.Position,amount=1,at=t}
  return 'Heard'
 end
 if self.final or (self.scenes or 0)>=MAX_SCENES or not self.stage or not C.Stages[self.stage] or t<(self.downUntil or 0) or t<(self.voiceNext or 0) then return nil end
 if t-(self.voiceAt or 0)>C.Forget then self.voiceSum=0 end
 self.voiceAt=t;self.voiceSum=(self.voiceSum or 0)+level
 self.noise={pos=r.Position,amount=1,at=t}
 if self.voiceSum<C.Enough then return nil end
 local came=false
 if self:_InHall(r.Position) then came=self:_Prowl(self:_Crew()) else came=self:_LabHunt(self:_Crew())~=false and self.state=='Hunt' end
 if came then self.voiceSum=0;self.voiceNext=t+C.Rest;return 'Came' end
 return nil
end
-- (R85, Ryan: 'majority of the things should not be random, only a few things') the same three every time. Only the 1-5 s before each is dealt
M.Plans={{Filter4='after',Bypass='mid'}}
function M.Wait()local w=Config.Hunts.Wait;return w[1]+math.random()*(w[2]-w[1]) end
function M:OnStage(stage)
 self.stage=stage
 if stage~='Beds' then self.labAt=nil end
 -- the two hunts: each stage that allows one arms it, the next loud noise after a short wait sets it off
 -- (Dec 5 b) the dark Power job and the loud pit pumps can set him off too; at most 3 a run, with breathers
 -- (Dec 25, Ryan: 'not scary at all') he can catch you from the samples on. Filter 4: from the roof, soon. The lights come back
 -- on: he is gone, and a moment later he drops. The samples are done: he is already standing in the lab.
 local HC=Config.Hunts
 -- (R75, Ryan: 'I had to wait an awful long time before it said HIDE ... it should be INSTANT after I do it') all three come on the next step
 -- (R84, Ryan: 'max 2-3 times, I would prefer 3 ... randomized 1-5 seconds before triggering the hide ... not every time after I finish a task, maybe
 -- during one') MAX_SCENES a run. The one in the lab always comes. The others are dealt at the start of the run: right after a job, or in the middle
 -- of the next one. One that found no moment is still owed on the next stage
 self.plan=self.plan or M.Plans[math.random(1,#M.Plans)]
 local when=self.plan[stage]
 local owed=self.forceAt~=nil and (stage=='Power' or stage=='Bypass')
 self.forceAt=when=='after' and os.clock()+M.Wait() or when=='mid' and os.clock()+HC.Mid[1]+math.random()*(HC.Mid[2]-HC.Mid[1]) or owed and os.clock()+M.Wait() or nil
 if stage=='Beds' then local w=M.Wait();self.labAt=os.clock()+w;self.labUntil=os.clock()+w+16 end
 -- (R45 playtest) the blackout is the scariest window: cut any breather short so he is back in the roof for it
 if stage=='Power' and self.state=='Hidden' and self.data then self.data.until_=math.min(self.data.until_ or 0,math.max(os.clock()+4,self.downUntil or 0)) end -- (R58) never while someone he caught can still be revived
 if stage=='Lift' then self.huntArmed=nil;self.forceAt=nil;self.labAt=nil;if self.state~='Kill' then self:_Enter('Hidden',{until_=math.huge}) end end
end
-- a scripted scare for the players it concerns (client side, ledger-guarded per player)
-- (Dec 11) cut beats (vault "Dec11 - Horror Direction"): never sent in a run; a forced Studio scare still plays them.
-- 'shift' (Studio only) stamps Beat_LightsDie: the hall lamps die and Shift Change runs. Abstract beats (breathe, late,
-- knock) are normally picked by each client's director; L3:Scare=<id> forces one on the first player.
-- (Dec 14 martymech) the beam (sweep) and the black screen (reflect) are cut too. (Dec 21 R53, Chinmay) they stay cut: outside a
-- chase he may be seen on Floor 3 as the supervisor (landing, booth), never as a jump scare
local CUT={sweep=true,reflect=true,scream=true,window=true,crawl=true,peek=true,fingers=true,stairs=true,duct=true,fan=true,dust=true,drum=true,rattle=true,arrival=true,table=true,objective=true}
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
function M:_Graced(p)
 local g=self._grace;if not g then g=setmetatable({},{__mode='k'});self._grace=g end
 local ch=p.Character;local r=ch and ch:FindFirstChild('HumanoidRootPart')
 if not r then return true end
 local t=os.clock();local life=p:GetAttribute('EHLifeState');local e=g[p]
 if not e then e={char=ch,until_=t+GRACE_ARRIVE,pos=r.Position,life=life};g[p]=e
 else
  local up=e.life~=life and (e.life=='Dead' or e.life=='Downed') and life=='Alive' -- (R111)
  if up then e.back=true end
  local rest=up and GRACE_BACK or GRACE_RESPAWN
  if e.char~=ch then e.char=ch;e.until_=math.max(e.until_,t+rest) end
  if (r.Position-e.pos).Magnitude>40 then e.until_=math.max(e.until_,t+rest) end -- moved by the game (checkpoint, revive)
  if e.life~=life and (e.life=='Dead' or e.life=='Downed') then e.until_=math.max(e.until_,t+rest) end
  e.pos=r.Position;e.life=life
  -- (R78) up out of the hatch: a moment to see where he is before he can see you
  local below=p:GetAttribute('EHL3InChamber')==true
  if e.below and not below then e.until_=math.max(e.until_,t+3) end;e.below=below
 end
 if t<e.until_ then return true end
 if e.back then e.back=nil;self:_HeardUp(p,r) end
 -- (R84, Ryan: 'after he disappeared and reappeared he lost interest') near the lift nobody existed for him, so he let you go on the stairs. On the
 -- last run only the lift itself is safe (_Crew)
 if self.final then return false end
 local dock=self._dock or self.model:FindFirstChild('ElevatorDock',true)
 return dock~=nil and dock:IsA('BasePart') and flat(r.Position-dock.Position).Magnitude<LIFT_SAFE
end
-- (R111) somebody he had is on their feet again. If he is out there looking, he has heard it, and comes to see
function M:_HeardUp(p,r)
 if (self.state~='Hunt' and self.state~='Search') or self.data.leaving or self.closet or self.leaveTo then return end
 if p:GetAttribute('EHHiding')~=nil or p:GetAttribute('EHInVent')~=nil or p:GetAttribute('EHL3InChamber')==true then return end
 local d=self.data;d.heard=r.Position;d.heardAt=os.clock()+4;d.dazed=nil;d.pauseUntil=nil;self.path=nil
end
-- (R111, Ryan: 'after you die his speed should reset back to normal') he has had somebody: him and his sounds start from the beginning
function M:_Calm() self.pace=1;self.model:SetAttribute('MF3Pace',nil) end
function M:_Nearest()
 local best,bd=nil,1e9
 for _,c in self:_Crew() do local d=(self.pos and flat(c.pos-self.pos).Magnitude or 0)+(c.afk and 5000 or 0);if d<bd then best,bd=c,d end end -- (Dec 14) AFK last
 return best,(best and best.afk) and bd-5000 or bd
end
function M:_InHall(pos)
 local a=pos-self._offset
 return a.X>HALL.x0 and a.X<HALL.x1 and a.Z<HALL.z0 and a.Z>HALL.z1
end
-- the hall, or one of the rooms along it upstairs
function M:_Inside(pos)
 if self:_InHall(pos) then return true end
 local a=pos-self._offset;return math.abs(a.X)<198 and a.Z>-79 and a.Z<-31 and a.Y>-284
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
 -- Pause wall-clock deadlines once per cut. Kill uses its own scheduled sequence.
 if cameraHeld(self.floor) then
  if self.state~='Kill' and not self._cutHeldAt then self._cutHeldAt=os.clock() end
  return
 end
 if self._cutHeldAt then
  local t=os.clock()
  local held=t-self._cutHeldAt
  if self._grace then
   for _,entry in self._grace do
    if entry.until_>self._cutHeldAt then entry.until_=entry.until_+held end
   end
  end
  self._cutHeldAt=nil
  if self.state~='Kill' then
   if self.state=='Telegraph' then
    -- Replay the full client warning without rerolling the spot or starting another hunt.
    self.stateAt=t
    self.model:SetAttribute('MF3TeleAt',now())
   elseif self.stateAt then self.stateAt=math.min(t,self.stateAt+held) end
   if self.huntStart then self.huntStart+=held end
   if self.huntArmed then self.huntArmed+=held end
   if self.noReach then self.noReach+=held end
   if self._prog and self._prog.at then self._prog.at+=held end
   local d=self.data
   if d then
    if d.until_ then d.until_+=held end
    if d.targetSince then d.targetSince+=held end
    if d.lastAt then d.lastAt+=held end
    if d.heardAt then d.heardAt+=held end
    if d.giveUp then d.giveUp+=held end
    if d.pauseUntil then d.pauseUntil+=held end
    if d.holdUntil then d.holdUntil+=held end
   end
  end
 end
 local dock=self._dock or self.model:FindFirstChild('ElevatorDock',true);self._dock=dock
 if dock then self._offset=dock.Position-Vector3.new(0,-280,-8) end
 local s=self.state
 self:_WheelOn() -- (R87: asked every step, or he forgets when it was last touched)
 local crew=self:_Crew()
 -- menace: close, in view, or right above someone
 if self.pos and (s=='Overhead' or s=='Hunt' or s=='Search') then
  local add=0
  for _,c in crew do
   local d=flat(c.pos-self.pos).Magnitude
   if d<45 then add+=(45-d)/45*8 end
   if s~='Overhead' and self:_Seen(self.pos+Vector3.new(0,2.5,0),90)==c then add+=6 end -- (Dec 14) nobody sees him on the roof now
  end
  self.menace=math.clamp(self.menace+add*dt-(add==0 and 4*dt or 0),0,100)
 else self.menace=math.max(0,self.menace-6*dt) end
 self.model:SetAttribute('MF3Menace',math.floor(self.menace))
 -- (Dec 25) the two scenes that always happen
 -- (R81, Ryan: 'that's amazing, the only issue is sometimes it didn't trigger') it asked for somebody inside the lab for 25 s and then dropped
 -- it for good: run out quickly and it never came. Now it is owed. He comes into the lab if you are there; if everybody has gone, he comes
 -- looking in the hall instead. A hunt that is already on is let finish first
 if self.labAt and os.clock()>=self.labAt then
  if s=='Hunt' or s=='Search' or s=='Kill' or s=='Closet' or os.clock()<(self.downUntil or 0) then self.labUntil=os.clock()+16
  elseif self:_LabHunt(crew) then self.labAt=nil
  elseif os.clock()>(self.labUntil or 0) or not self:_AnyUpstairs() then
   if self:_Prowl(crew) then self.labAt=nil;self.model:SetAttribute('MF3LabAt',now()) else self.labAt=os.clock()+1 end
  end
  s=self.state
 end
 self:_UnderStep(dt,crew);s=self.state
 if self.forceAt and os.clock()>=self.forceAt and not self:_WheelOn() and (s=='Hidden' or s=='Overhead') and os.clock()>=(self.downUntil or 0) then
  local inHall=false;for _,c in crew do if self:_InHall(c.pos) then inHall=true end end
  if (self.scenes or 0)>=MAX_SCENES then self.forceAt=nil
  elseif inHall then self.forceAt=nil;if self.stage=='Filter4' or not self:_Prowl(crew) then self:_StartTelegraph() end;return end
 end
 -- (R80, Ryan: 'after you get in the elevator he disappears') the last of you is in: he stops where he is and looks in at you, the light goes, and he
 -- is not there. Whoever steps out again finds out that he had not gone far
 if self.final and (s=='Hunt' or s=='Search') then
  if self:_AllAboard() then
   if not self.boardAt then
    self.boardAt=os.clock();self.boardFor=.35+math.random()*.45;self.model:SetAttribute('MF3StareAt',now())
   end
   -- (R84, Ryan: 'he should spoof wherever he is while running towards you') he never stops for it: he is coming, flat out, and he goes in mid stride
   local sill=self:_W(Vector3.new(0,-280,-10));local to=flat(sill-self.pos)
   if to.Magnitude>9 then self:_MoveTo(sill,SPEED_HUNT,dt) else self.yaw=math.atan2(-to.X,-to.Z);self:_Pub(0) end
   -- (R81, Ryan: 'he spoofs like the Dark Rayman ghost ... then if you go out to a certain point he reappears and starts chasing you') he goes in
   -- on himself, black, eyes last. He is still out there: past OUT studs from the lift he comes back out of the same black, and he comes for you
   if os.clock()-self.boardAt>self.boardFor then self.boardAt=nil;self.banished=true;self.model:SetAttribute('MF3VanishAt',now());self.outAt=nil;self:_Enter('Hidden',{until_=os.clock()+1.2+math.random()*1.2}) end
   return
  end
  self.boardAt=nil
 end
 self:_Heat(crew,dt)
 -- (R110, Ryan: 'the scare while leaving the water sample room didn't trigger after I died') the door scare was armed only when he walked out of the lab by himself. If he
 -- caught somebody instead it was lost. Now it is owed until he has gone, however that came about, and it waits until somebody is on their feet again
 if self.labOwed and (s=='Hidden' or s=='Overhead') then
  for _,p in self.floor:_Crew() do if p:GetAttribute('EHLifeState')=='Alive' and p:GetAttribute('EHReviveHold')==nil then self.labOwed=nil;self.model:SetAttribute('MF3LabLeftAt',now());break end end
 end
 if s=='Hidden' and self.final and self.banished then
  if os.clock()>=(self.data.until_ or 0) then self:_Return() end
 elseif s=='Hidden' and self.final then
  if os.clock()>=(self.data.until_ or 0) and #self.floor:_Crew()>0 and not self:_AllAboard() then self:Final() end
 elseif s=='Hidden' then
  if os.clock()>=(self.data.until_ or 0) and self.stage and self.stage~='Arrival' and self.stage~='Lift' and #crew>0 and not self:_OnLanding() then self:_SpawnOverhead() end
 elseif s=='Overhead' then
  -- (Dec 14 martymech) running feet carry up to the roof (a soft noise: it steers him, it never sets a hunt off)
  for _,c in crew do if self.pos and flat(c.vel or Vector3.zero).Magnitude>15 and flat(c.pos-self.pos).Magnitude<40 and (not self.noise or os.clock()-self.noise.at>4) then self:Noise(c.pos,.3) end end
  self:_OverheadStep(dt,crew)
 elseif s=='Telegraph' then
  if os.clock()-self.stateAt>=3 then self:_Drop() end -- (R75: was 4; the client's crouch before the drop moves with it)
 elseif s=='Drop' then
  if os.clock()-self.stateAt>=.9 then local n=self:_Nearest();self:_Enter('Hunt',{repath=0,last=n and n.pos});self.menace=40 end -- (Dec 14) the director's hint: roughly where the nearest one is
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
  if self.stage=='Power' and self.hunts<2 and (self.scenes or 0)<MAX_SCENES then self.menace=60;self:_StartTelegraph();return end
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
 if self.huntArmed and os.clock()>=self.huntArmed and self.hunts<Config.Hunts.Max and os.clock()-self.activeAt>Config.Hunts.After then
  if (self.noise and os.clock()-self.noise.at<3 and self.noise.amount>=.5) or os.clock()-self.huntArmed>10 then self:_StartTelegraph() end
 end
end
-- (Dec 21 R53) he is never in two places: no roof Marty while the landing one still stands there
function M:_OnLanding()local n=self.floor._npc;return n~=nil and n.Parent~=nil end
-- (Dec 25) HE IS ALREADY HERE: no drop, he stands on the floor at `spot`, looks at you for `warn` seconds, then he comes
function M:Appear(spot,warn)
 if self.stopped or self.state=='Kill' or self.state=='Closet' then return false end
 local feet=self:_Ground(spot);if not feet then return false end
 local t=os.clock()
 if not self.final then self.scenes=(self.scenes or 0)+1 end
 self.pos=feet;self.path=nil;self._prog=nil;self._pathFail=0;self.menace=0;self.huntArmed=nil;self.hunts+=1
 self.huntStart=t+warn-GRACE
 local n=self:_Nearest()
 if n then local f=flat(n.pos-feet);if f.Magnitude>.1 then self.yaw=math.atan2(-f.X,-f.Z) end end
 self.model:SetAttribute('MF3Gait','Run');self.resumed=nil
 self:_Enter('Hunt',{repath=0,holdUntil=t+warn,last=n and n.pos,lastAt=t+warn})
 return true
end
-- the emptiest of these places: nobody within `least` studs, then the nearest one
-- (R76, Ryan: 'I want a SEAMLESS experience') and one nobody is looking at, if there is one: he is never simply switched on in front of you
function M:_PlaceFor(list,least,crew,unseen)
 local best,bd=nil,math.huge -- (nobody in sight: every place is as good, and one of them is still taken)
 for _,v in list do
  local w=self:_W(v);local d=1e9
  for _,c in crew do d=math.min(d,(c.pos-w).Magnitude) end
  local g=self:_Ground(w) -- (on the floor itself: never on a bed wall or a plinth he cannot get down from)
  if d>=least and g and math.abs(g.Y-w.Y+.5)<1.1 then
   if self:_Seen(w+Vector3.new(0,3,0)) or self:_Seen(w+Vector3.new(0,5,0)) then if unseen then continue end;d+=500 end
   if d<bd then best,bd=w,d end
  end
 end
 return best
end
-- places in the hall with a way out to everywhere else (checked with a path from each, Dec 27: some spots between the beds have none)
local function hallSpots()
 local list={}
 for _,z in {-110,-150,-185,-215,-245,-262} do for _,x in {-125,-90,-50,-20,20,50,90,125} do
  if not (z==-150 and (x==20 or x==50)) then table.insert(list,Vector3.new(x,FLOOR+1,z)) end
 end end
 return list
end
-- is this point on anybody's screen? Hidden players look out through the slats, so they count too
function M:_Watched(p)
 for _,q in self.floor:_Crew() do
  local h=q.Character and q.Character:FindFirstChild('Head')
  if h then local d=p-h.Position;if d.Magnitude<140 and (d.Magnitude<8 or h.CFrame.LookVector:Dot(d.Unit)>.3) and self:_Clear(h.Position,p) then return true end end
 end
 return false
end
-- the nearest place to walk off to that nobody is looking at
function M:_WayOut()
 local list=self:_InHall(self.pos) and hallSpots() or {Vector3.new(34,-280,-66),Vector3.new(28,-280,-40),Vector3.new(142,-280,-66),Vector3.new(144,-280,-40),Vector3.new(-34,-280,-60),Vector3.new(-142,-280,-60)}
 local best,bd=nil,1e9
 for _,v in list do
  local w=self:_W(v);local g=self:_Ground(w);local d=flat(w-self.pos).Magnitude
  if g and math.abs(g.Y-w.Y+.5)<1.1 and d>12 and d<bd and not self:_Watched(w+Vector3.new(0,4,0)) then best,bd=w,d end
 end
 return best
end
function M:_AnyUpstairs()
 for _,p in self.floor:_Crew() do local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  if r and not self:_InHall(r.Position) and (r.Position-self._offset).Y>-284 and p:GetAttribute('EHL3InChamber')~=true then return true end end
 return false
end
function M:_LabHunt(crew)
 local inLab={}
 for _,c in crew do local a=c.pos-self._offset;if a.X>50 and a.X<130 and a.Z>-80 and a.Z<-28 and a.Y>-284 then table.insert(inLab,c) end end
 -- (R77) somebody already in the locker when the machine stops: he comes all the same, and looks round the room
 local tucked=false
 for _,p in self.floor:_Crew() do local h=p:GetAttribute('EHHiding')~=nil and p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  if h then local a=h.Position-self._offset;if a.X>50 and a.X<130 and a.Z>-80 and a.Z<-28 and a.Y>-284 then tucked=true end end end
 if (#inLab==0 and not tucked) or self.state=='Kill' or self.state=='Closet' then return false end
 -- (R76, Ryan: 'as soon as the water task is completed it should say HIDE') the word first, whatever he does next
 if not self.labSaid then self.labSaid=true;for _,c in inLab do self.floor:_Toast(c.p,Config.Text.RoomWarning) end end
 -- he comes in through the door, at a run: from the concourse, or from the office if somebody would see him start
 local spot=self:_PlaceFor({Vector3.new(40,-280,-66),Vector3.new(36,-280,-38),Vector3.new(28,-280,-62),Vector3.new(142,-280,-66),Vector3.new(144,-280,-40)},24,crew,true)
  or self:_PlaceFor({Vector3.new(90,-280,-74),Vector3.new(74,-280,-73),Vector3.new(106,-280,-73),Vector3.new(60,-280,-70),Vector3.new(120,-280,-70)},22,crew)
 if not spot or not self:Appear(spot,.15) then return false end
 if not self.data.last then self.data.last=self:_W(Vector3.new(90,-280,-42)) end
 self.data.lastAt=os.clock()+3.5 -- (he knows where the noise was: he does not lose heart in the doorway)
 self.leaveTo=self:_W(Vector3.new(34,-280,-66));self.labOwed=true
 self.model:SetAttribute('MF3LabAt',now())
 return true
end
-- (R76) HE IS LOOKING FOR YOU. The one after the breakers is not a chase: he comes walking, from far off, listening, to where the last lever went
-- over, and then round about. Keep out of his sight and he goes past. HIDE shows just the same (MF3Prowl)
function M:_Prowl(crew)
 local list=hallSpots()
 local at=self:_PlaceFor(list,36,crew,true) or self:_PlaceFor(list,24,crew,true) or self:_PlaceFor(list,36,crew) -- (R84, Ryan: 'don't spawn really close, but within a radius where he can get you')
 local near=self:_Nearest()
 if not at or not near or not self:Appear(at,0) then return false end
 self:_Enter('Search',{repath=0,heard=self.noise and self.noise.pos or near.pos,heardAt=os.clock(),last=near.pos})
 self.data.giveUp=os.clock()+24
 self.data.dazed=os.clock()+7 -- (you get these seconds to hide: he only notices what is right in front of him)
 self.model:SetAttribute('MF3Prowl',true)
 for _,c in crew do if self:_InHall(c.pos) then self.floor:_Toast(c.p,Config.Text.RoomWarning) end end
 return true
end
-- (Dec 25) THE LAST RUN: the bypass is open, the lights die, and he comes down the hall behind whoever is still in it. A catch here
-- only takes you back to the foot of the stairs, so it can never strand a crew at the lift.
function M:Final()
 if self.state=='Kill' or self.state=='Closet' then return false end
 self.under=nil;self.stopped=false;self.retired=nil;self.final=true;self.state=self.state=='Gone' and 'Hidden' or self.state
 local dock=self.model:FindFirstChild('ElevatorDock',true);if dock then self._offset=dock.Position-Vector3.new(0,-280,-8) end
 -- (R78) HE'S BACK. He does not come at you: he is somewhere in the hall, angry, and he goes on looking until the lift has gone
 local crew=self:_Crew()
 local list={};for _,v in hallSpots() do if Vector3.new(v.X,0,v.Z+127).Magnitude>55 then table.insert(list,v) end end
 local spot=self:_PlaceFor(list,45,crew,true) or self:_PlaceFor(list,30,crew,true) or self:_PlaceFor(list,45,crew) or self:_PlaceFor(list,28,crew)
 if not spot or not self:Appear(spot,0) then return false end
 self:_Enter('Search',{repath=0,giveUp=math.huge})
 self.data.dazed=os.clock()+2
 self.model:SetAttribute('MF3Prowl',true);self.model:SetAttribute('MF3AngryAt',now())
 return true
end
-- where he looks next in the last stretch: round somebody, never straight at them, and never sitting on the hatch while people are still down there
function M:_AngryQueue()
 local all=self.floor:_Crew();local who=all[math.random(1,math.max(1,#all))]
 local r=who and who.Character and who.Character:FindFirstChild('HumanoidRootPart')
 local hid=who and who:GetAttribute('EHHiding')~=nil
 local below=false;for _,p in all do if p:GetAttribute('EHL3InChamber') then below=true end end
 local best={}
 for _,v in hallSpots() do
  local w=self:_W(v);local mine=flat(w-self.pos).Magnitude;local d=r and flat(r.Position-w).Magnitude or 30
  if mine>14 and not (below and Vector3.new(v.X,0,v.Z+127).Magnitude<34) then
   local want=hid and 48 or 12 -- (tucked away: he moves on and tries somewhere else)
   table.insert(best,{w=w,k=math.abs(d-want)+mine*.35+math.random()*26})
  end
 end
 table.sort(best,function(a,b)return a.k<b.k end)
 local q={};for i=1,math.min(2,#best) do table.insert(q,best[i].w-Vector3.new(0,1,0)) end
 return q
end
-- (R81, Ryan: 'why it may feel staged') A SCARE THAT IS NOT ONE. Somebody has just seen him on their own screen; now and then he was really
-- there. At most REALS a run for the whole crew, REAL_REST apart, only where there is somewhere to hide, never on top of anybody. at = where they saw
-- him (used if it will do), else the nearest place out of sight
local REALS,REAL_REST=3,95
function M:Real(p,at)
 local t=os.clock()
 if self.stopped or self.retired or self.final or (self.state~='Hidden' and self.state~='Overhead') or not self.stage or not Config.Voice.Stages[self.stage] then return false end
 -- (R84) it counts as one of the scenes of the run, and never takes the lab's turn
 if (self.scenes or 0)>=MAX_SCENES-((self.stage=='Dosing' or self.stage=='Vent' or self.stage=='Samples') and 1 or 0) then return false end
 if (self.reals or 0)>=REALS or t<(self.realNext or 0) or t<(self.downUntil or 0) or self.labAt or self.forceAt then return false end
 if self:_Graced(p) or p:GetAttribute('EHLifeState')~='Alive' or p:GetAttribute('EHHiding')~=nil or p:GetAttribute('EHInVent')~=nil or p:GetAttribute('EHL3InChamber') then return false end
 local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart');if not r or not self:_InHall(r.Position) then return false end
 local crew=self:_Crew()
 local spot=at and self:_Ground(at) or nil
 if spot then
  if not self:_InHall(spot) or math.abs(spot.Y-(r.Position.Y-3))>2 or flat(spot-r.Position).Magnitude>70 then spot=nil end
  for _,c in crew do if spot and flat(c.pos-spot).Magnitude<24 then spot=nil end end
 end
 spot=spot or self:_PlaceFor(hallSpots(),26,crew,true)
 if not spot or not self:Appear(spot,1.2) then return false end -- (he looks at you for a second first: time to run)
 self.reals=(self.reals or 0)+1;self.realNext=t+REAL_REST
 self.data.target=p;self.data.targetSince=t
 self:_WarnHall()
 return true
end
function M:_StartTelegraph()
 if not self.stage or self.stage=='Arrival' or self.stage=='Lift' then return end -- (Dec 20) never on arrival or at the lift
 self.huntArmed=nil
 -- (Dec 27, Ryan: 'only be used at max twice, be abstract') he comes out of the roof on all fours ONCE a run. After that he is simply there, at the
 -- far end of what you can see, and runs
 if self.crawled then
  local crew=self:_Crew();local list=hallSpots()
  local at=self:_PlaceFor(list,34,crew,true) or self:_PlaceFor(list,22,crew,true) or self:_PlaceFor(list,34,crew)
  at=at or self:_PlaceFor(list,28,crew)
  if at and self:Appear(at,.9) then self:_WarnHall();return end
  self.forceAt=os.clock()+1;return -- (nowhere to stand right now: asked again in a second)
 end
 self.crawled=true;self.hunts+=1
 self.model:SetAttribute('MF3Gait','Crawl')
 -- (Dec 14 martymech) the telegraph happens WHERE he will drop: for its 4 s he hangs above that spot (the first time
 -- anyone sees him), the lamps round it stutter, the groan and drips come from it - so everyone can tell where the
 -- chase comes from and has time to move
 local spot=self:_PickDrop()
 local a=spot-self._offset
 self._dropSpot=spot;self.bay=self:_BayNear(spot)
 self.pos=self:_W(Vector3.new(math.clamp(a.X,HALL.x0+4,HALL.x1-4),ROOF,a.Z))
 self:_Enter('Telegraph')
 self:_WarnHall()
end
-- (R60 A11) the first warning says what to do: once per player per run, to whoever is in the hall
function M:_WarnHall()
 if not self.floor._Toast then return end
 self._warned=self._warned or {}
 for _,p in self.floor:_Crew()do
  local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  if r and not self._warned[p.UserId] and self:_InHall(r.Position) then
   self._warned[p.UserId]=true;self.floor:_Toast(p,Config.Text.RoofWarning)
  end
 end
end
-- a drop spot: open floor in the hall, 26-40 studs from the nearest (non-AFK) player and 18+ from everyone, between
-- two trusses (the body above it never clips one), out of everybody's sight if any such spot exists
function M:_PickDrop()
 local near=self:_Nearest()
 local crew=self:_Crew()
 local centre=near and near.pos or self:_W(Vector3.new(0,FLOOR,-160))
 local fy=self:_W(Vector3.new(0,FLOOR,0)).Y
 local op=OverlapParams.new();op.FilterType=Enum.RaycastFilterType.Include;op.FilterDescendantsInstances={self.model};op.RespectCanCollide=true
 local params=self:_Rp()
 local fallback=nil
 for _=1,32 do
  local ang=math.random()*math.pi*2;local r=math.random(26,40)
  local p=Vector3.new(centre.X+math.cos(ang)*r,fy,centre.Z+math.sin(ang)*r)
  p=Vector3.new(p.X,fy,self._offset.Z+self:_BayNear(p)+math.random(-4,4))
  local far=true;for _,c in crew do if flat(c.pos-p).Magnitude<18 then far=false break end end
  if far and self:_InHall(p) then
   local down=workspace:Raycast(p+Vector3.new(0,6,0),Vector3.new(0,-12,0),params)
   local clear=down~=nil and math.abs(down.Position.Y-p.Y)<.6
   if clear then
    for _,h in workspace:GetPartBoundsInBox(CFrame.new(down.Position+Vector3.new(0,2.8,0)),Vector3.new(4,5,4),op) do if h~=down.Instance and (h.Position.Y+h.Size.Y/2)>down.Position.Y+.15 then clear=false break end end
   end
   if clear then
    if not self:_Seen(down.Position+Vector3.new(0,2,0)) then return down.Position end
    fallback=fallback or down.Position
   end
  end
 end
 return fallback or self:_W(Vector3.new(0,FLOOR,-160))
end
-- he drops straight down from where the telegraph was (only somewhere else if someone is standing on the spot)
function M:_Drop()
 local spot=self._dropSpot;self._dropSpot=nil
 if spot then for _,c in self:_Crew() do if flat(c.pos-spot).Magnitude<4 then spot=nil break end end end
 spot=spot or self:_PickDrop()
 local a=spot-self._offset
 self.model:SetAttribute('MF3DropFrom',self:_W(Vector3.new(a.X,ROOF,a.Z)))
 self.pos=spot;self.huntStart=os.clock();self.path=nil;self._prog=nil;self._pathFail=0
 local near=self:_Nearest()
 local f=near and flat(near.pos-spot) or Vector3.new(0,0,-1);if f.Magnitude>.1 then self.yaw=math.atan2(-f.X,-f.Z) end
 self:_Enter('Drop')
end
function M:_Path(from,to)
 local path=PathfindingService:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=false,AgentCanClimb=false,WaypointSpacing=4})
 -- (Dec 14) someone pressed against a machine has no free floor under them: try a few spots round them too
 for _,o in {Vector3.zero,Vector3.new(4,0,0),Vector3.new(-4,0,0),Vector3.new(0,0,4),Vector3.new(0,0,-4)} do
  local ok=pcall(function()path:ComputeAsync(from+Vector3.new(0,2.5,0),to+o)end)
  if ok and path.Status==Enum.PathStatus.Success then
   local pts={};for _,w in path:GetWaypoints() do table.insert(pts,w.Position) end
   return pts
  end
 end
 return nil
end
------------------------------------------------------------------ (Dec 14 martymech) the hunter's senses and legs
function M:_Rp()
 local ex={};for _,p in Players:GetPlayers() do if p.Character then table.insert(ex,p.Character) end end
 rp.FilterDescendantsInstances=ex;return rp
end
function M:_Ground(p)
 local hit=workspace:Raycast(Vector3.new(p.X,p.Y+4,p.Z),Vector3.new(0,-14,0),self:_Rp())
 return hit and hit.Position or nil
end
-- sight: a cone ahead (all round when close, or while locked on); eyes to head OR chest, nothing solid between
function M:_Sees(eye,c,allRound)
 local d=c.head-eye;local m=d.Magnitude
 if m>SIGHT then return false end
 if m>NEAR and not allRound then
  local fwd=Vector3.new(-math.sin(self.yaw),0,-math.cos(self.yaw));local fl=Vector3.new(d.X,0,d.Z)
  if fl.Magnitude>.1 and fwd:Dot(fl.Unit)<VIEW_COS then return false end
 end
 return self:_Clear(eye,c.head) or self:_Clear(eye,c.pos)
end
-- a straight run only when nothing is in the way at knee and chest height, either side of his body
function M:_RunClear(from,to)
 local d=flat(to-from);if d.Magnitude<.1 then return true end
 local side=Vector3.new(-d.Unit.Z,0,d.Unit.X)*1.2
 local params=self:_Rp()
 for _,h in {1.2,3} do for _,o in {Vector3.zero,side,-side} do if workspace:Raycast(from+Vector3.new(0,h,0)+o,d,params) then return false end end end
 return true
end
function M:_Level(from,to)
 local d=flat(to-from);local n=math.floor(d.Magnitude/5)
 for i=1,n do local p=from+d*(i/(n+1));local g=self:_Ground(Vector3.new(p.X,from.Y,p.Z));if not g or math.abs(g.Y-from.Y)>1.5 then return false end end
 return true
end
-- paths are worked out off the step (ComputeAsync yields): the step never stalls and two never run at once
function M:_RequestPath(to)
 if self._computing then return end
 self._computing=true
 local from=self.pos
 task.spawn(function()
  local ok,pts=pcall(self._Path,self,from,to)
  self._computing=false
  if self.stopped or (self.state~='Hunt' and self.state~='Search') then return end
  if ok and pts and #pts>0 then
   local best,bd=1,math.huge;for i,pt in pts do local dd=flat(pt-self.pos).Magnitude;if dd<bd then best,bd=i,dd end end
   self.path=pts;self.pathI=math.min(#pts,best+1);self._pathFail=0
  else self.path=nil;self._pathFail=(self._pathFail or 0)+1 end
 end)
end
-- one step toward a point: straight when the floor between is open and level, otherwise along a path (several
-- waypoints a step, so he never stutters at corners). 'stuck' = no headway for 2.5 s, or no route twice running.
-- (R110, Ryan: 'Marty's whole body always goes through the door ... he only goes near it, and only opens it if he saw you') somebody is in there and he does not
-- know it: nobody's path comes nearer to those doors than this
function M:_KeepOut(p)
 for _,s in self.floor._hideSpots or {} do
  if s.who and s.door and s.door.Parent and not (self.closet and self.closet.s==s) then
   local out=flat(s.seat.CFrame.LookVector);if out.Magnitude<.1 then continue end;out=out.Unit
   local rel=flat(p-s.door.Position);local f=rel:Dot(out);local side=(rel-out*f).Magnitude
   if math.abs(p.Y-s.door.Position.Y)<9 and side<3.6 and f<DOOR_OFF and f>-5 then p+=out*(DOOR_OFF-f) end
  end
 end
 return p
end
function M:_MoveTo(target,speed,dt)
 if self.final then speed*=self.pace or 1 end -- (R110) faster every time he comes back
 target=self:_KeepOut(target)
 local feet=self:_Ground(target) or Vector3.new(target.X,self.pos.Y,target.Z)
 local d=self.data
 -- (Dec 27) he once sat still for 3.5 s where he had landed, 33 studs from someone, waiting for his first path. An open level floor
 -- needs none: now up to 70 studs, with the floor itself checked every few studs (so never over an edge or a pit)
 local direct=flat(feet-self.pos).Magnitude<70 and math.abs(feet.Y-self.pos.Y)<1.5 and self:_RunClear(self.pos,feet) and self:_Level(self.pos,feet)
 local pos,dir=self.pos,nil
 local left=speed*dt
 if direct then
  self.path=nil
  local v=flat(feet-pos);local s=math.min(v.Magnitude,left)
  if v.Magnitude>.05 then dir=v.Unit;pos=pos+dir*s;pos=Vector3.new(pos.X,feet.Y,pos.Z) end
 else
  d.repath=(d.repath or 0)-dt
  if not self.path or d.repath<=0 or (self._pathGoal and flat(self._pathGoal-feet).Magnitude>5) then d.repath=.6;self._pathGoal=feet;self:_RequestPath(feet) end
  while self.path and left>0 and self.path[self.pathI] do
   local g=self.path[self.pathI];local tf=flat(g-pos)
   if tf.Magnitude<=left then pos=g;left-=tf.Magnitude;self.pathI+=1;if tf.Magnitude>.01 then dir=tf.Unit end
   else dir=tf.Unit;pos=pos:Lerp(g,left/tf.Magnitude);left=0 end
  end
 end
 local moved=flat(pos-self.pos).Magnitude
 if dir then local want=math.atan2(-dir.X,-dir.Z);local dy=(want-self.yaw+math.pi)%(2*math.pi)-math.pi;self.yaw+=math.clamp(dy,-10*dt,10*dt) end
 local on=StairMotion.Ground(pos,self._offset)
 if on==pos then
  -- (R84, Ryan: 'he was floating in the air above the staircase') off the stairs his feet are on the floor that is really there
  local g=self:_Ground(pos);if g and g.Y<pos.Y+1.6 and g.Y>pos.Y-6 then on=Vector3.new(pos.X,g.Y,pos.Z) end
 end
 self.pos=self:_KeepOut(on)
 self:_Pub(moved/math.max(dt,1e-3))
 if (self._pathFail or 0)>=2 then self._pathFail=0;return 'stuck' end
 local pr=self._prog
 if not pr or flat(pos-pr.pos).Magnitude>1.5 or flat(feet-pos).Magnitude<3 then self._prog={pos=pos,at=os.clock()}
 elseif os.clock()-pr.at>2.5 then self._prog={pos=pos,at=os.clock()};self.path=nil;return 'stuck' end
 return 'ok'
end
-- where he looks once he has lost you: the last place, where you were heading, then a few spots round it
function M:_SearchQueue(last,vel)
 local q={}
 local c=last or self.pos
 if last then
  local g=self:_Ground(last);if g then table.insert(q,g) end
  local v=vel and flat(vel) or Vector3.zero
  if v.Magnitude>4 then local g2=self:_Ground(last+v.Unit*12);if g2 and self:_Inside(g2) then table.insert(q,g2) end end
 end
 for _=1,3 do
  local a=math.random()*math.pi*2;local r=math.random(10,24)
  local g=self:_Ground(c+Vector3.new(math.cos(a)*r,0,math.sin(a)*r))
  if g and self:_Inside(g) then table.insert(q,g) end
 end
 return q
end
-- (R80, Ryan: 'if he goes away from you, and you stand up and look at him, he doesn't do anything. Have him still react, and when he sees you, he
-- chases you') what he picks up while he is walking off, from anybody in the crew: in front of him he sees you almost at once. Behind him he feels
-- you: standing in the open, looking at him, moving, near. It adds up, so there is a moment to get down again. Returns the one he noticed
function M:_Notice(eyes,crew,dt)
 local d=self.data
 d.felt=d.felt or {};d.tuckedIn=d.tuckedIn or {}
 for _,p in self.floor:_Crew() do if p:GetAttribute('EHHiding')~=nil then d.tuckedIn[p]=true end end
 if os.clock()-d.leftAt<.5 or os.clock()<(self.noReach or 0) then return nil end
 for _,c in crew do
  local far=(c.head-eyes).Magnitude
  local rate=-.3
  local moving=flat(c.vel or Vector3.zero).Magnitude
  -- a locker door that opens behind him: he has half turned already
  if d.tuckedIn[c.p] then d.tuckedIn[c.p]=nil;if far<48 then d.felt[c.p]=math.max(d.felt[c.p] or 0,.6) end end
  if far<70 and self:_Sees(eyes,c,true) then
   if self:_Sees(eyes,c,false) then rate=far<30 and 5 or 2.6
   else
    local at=c.look and c.look:Dot((eyes-c.head).Unit)>.6
    rate=(at and .9 or .3)+(moving>15 and .9 or moving>5 and .35 or 0)+(far<22 and .5 or 0)
   end
  elseif far<34 and moving>5 then rate=moving>15 and .7 or .2 -- (something is in the way: he can still hear feet)
  end
  local f=math.clamp((d.felt[c.p] or 0)+rate*dt,0,1);d.felt[c.p]=f
  if f>=1 then return c end
 end
 return nil
end
function M:_Return()
 local dock=self._dock;if not dock then return end
 -- (R84, Ryan: 'then reappear if any player gets out ... it should be a surprise') one foot over the sill is enough. Not on the same beat every time
 local who,far=nil,0
 for _,p in self.floor:_Crew() do
  local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  if r and (p:GetAttribute('EHLifeState') or 'Alive')=='Alive' and p:GetAttribute('EHHiding')==nil and p:GetAttribute('EHInVent')==nil and p:GetAttribute('EHL3InChamber')~=true then
   local a=r.Position-self._offset
   if not (a.Z>LIFT_IN-2 and math.abs(a.X)<10 and a.Y>-284) then local d=flat(r.Position-dock.Position).Magnitude;if d>far then who,far=r,d end end
  end
 end
 if not who then self.outAt=nil;return end
 if not self.outAt then self.outAt=os.clock();self.outFor=.25+math.random()*1.1 end
 if os.clock()-self.outAt<self.outFor then return end
 -- in front of them, further from the lift than they are: the way back is always open
 local best,bd=nil,1e9
 local list=hallSpots()
 for _,v in {Vector3.new(0,-280,-66),Vector3.new(30,-280,-66),Vector3.new(-30,-280,-66),Vector3.new(34,-280,-40),Vector3.new(-34,-280,-40),Vector3.new(0,-280,-34),Vector3.new(12,-280,-42),Vector3.new(-12,-280,-42),Vector3.new(0,-280,-52),Vector3.new(16,-280,-56),Vector3.new(-16,-280,-56)} do table.insert(list,v) end
 for _,v in list do
  local g=self:_Ground(self:_W(v))
  if g and math.abs(g.Y-(who.Position.Y-3))<9 then
   local d=flat(g-who.Position).Magnitude
   if d>17 and d<60 and flat(g-dock.Position).Magnitude>far+6 then
    local k=math.abs(d-27)+(self:_Clear(who.Position+Vector3.new(0,1.5,0),g+Vector3.new(0,4,0)) and 0 or 25)
    if k<bd then best,bd=g,k end
   end
  end
 end
 if not best then self.data.until_=os.clock()+.5;return end
 self.model:SetAttribute('MF3FormAt',now())
 if self:Appear(best,.95) then self.pace=math.min((self.pace or 1)*PACE,PACE_MAX);self.model:SetAttribute('MF3Pace',self.pace);self.banished=nil;self.outAt=nil;self.data.giveUp=math.huge;self.model:SetAttribute('MF3AngryAt',now()) end
end
-- everybody still on their feet is in the lift (hiding or crawling somewhere is not in the lift)
function M:_AllAboard()
 local n=0
 for _,p in self.floor:_Crew() do
  local life=p:GetAttribute('EHLifeState');if life=='Dead' or life=='Downed' then continue end
  local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart');if not r then return false end
  local a=r.Position-self._offset
  if not (a.Z>LIFT_IN and math.abs(a.X)<10 and a.Y>-284) then return false end
  n+=1
 end
 return n>0
end
function M:_HuntStep(dt,crew)
 local d=self.data
 if d.holdUntil and os.clock()<d.holdUntil then
  local n=self:_Nearest();if d.holdOn then for _,c in crew do if c.p==d.holdOn then n=c end end end;if n then local f=flat(n.pos-self.pos);if f.Magnitude>.1 then self.yaw=math.atan2(-f.X,-f.Z) end end
  self:_Pub(0);return
 end
 if self.closet and self:_ClosetStep(dt) then return end
 if d.check then if #crew>0 and self.state=='Search' then for _,c in crew do if self:_Sees(self.pos+Vector3.new(0,3,0),c,false) then d.check=nil end end end;if d.check and self:_CheckStep(dt) then return end;d=self.data end
 -- (R76, Ryan: 'after he leaves make it obvious'; R77: 'one time I saw him walking and like disappear') he has lost interest: he goes off at a walk, and
 -- he is only gone once nobody has him in sight, the ones in the lockers included
 if d.leaving then
  local eyes=self.pos+Vector3.new(0,3,0)
  local c=self:_Notice(eyes,crew,dt)
  if c then
   -- he stops dead, turns round to you, and comes
   self.huntStart=os.clock();self:_Enter('Hunt',{repath=0,target=c.p,targetSince=os.clock(),last=c.pos,lastAt=os.clock()+.7,holdUntil=os.clock()+.7,holdOn=c.p})
   self.path=nil;self.model:SetAttribute('MF3AngryAt',now());self:_Pub(0);return
  end
  local res=self:_MoveTo(d.leaving,SPEED_LEAVE,dt)
  local watched=self:_Watched(eyes) or self:_Watched(self.pos+Vector3.new(0,5.4,0))
  d.unseen=watched and 0 or (d.unseen or 0)+dt
  local there=flat(d.leaving-self.pos).Magnitude<2.5 or res=='stuck'
  -- (R80) with somebody out in the open near him he goes on being there a while longer round the corner: he may yet turn back
  local near=false;for _,q in crew do if (q.head-eyes).Magnitude<50 then near=true end end
  if d.unseen>(near and 2.6 or .7) and (there or os.clock()-d.leftAt>3) or os.clock()-d.leftAt>32 then
   if self.leaveTo then self.labOwed=nil;self.model:SetAttribute('MF3LabLeftAt',now()) end
   self:_Enter('Hidden',{until_=os.clock()+math.random(45,70)});return
  end
  if there then d.leaving=self:_WayOut() or d.leaving;self.path=nil end
  return
 end
 if self.final then d.giveUp=math.huge;self.menace=0 end
 if self:_BelowStep(dt,crew) then return end
 -- (R78, Ryan: 'when I hide I expect him to be gone') nobody left to be seen: he looks round once, and goes
 if self.under then d.tucked=nil;d.moved=nil -- (R90) everybody is down the hatch: _UnderStep has him
 elseif #crew==0 and not self.final and os.clock()-(self.huntStart or 0)>5 then
  local tucked=false;for _,p in self.floor:_Crew() do if p:GetAttribute('EHHiding')~=nil then tucked=true end end
  d.tucked=tucked and (d.tucked or 0)+dt or 0
  if d.tucked>TUCKED and not d.checked and self.pos then
   d.checked=true;local u=self:_Suspect()
   if u then if self.state=='Hunt' then self:_Enter('Search',{repath=0,checked=true});d=self.data end;d.check={u=u,at=os.clock()};d.tucked=0;self.path=nil;return end
  end
  if d.tucked>TUCKED then d.leaving=self.leaveTo or self:_WayOut();if d.leaving then d.leftAt=os.clock();d.unseen=0;self.path=nil;return end end
 elseif self.final and #crew==0 then
  -- (the last stretch: he does not leave the hall, but he does leave you)
  d.tucked=(d.tucked or 0)+dt;if d.tucked>TUCKED and not d.moved then d.moved=true;d.heard=nil;d.queue=self:_AngryQueue();self.path=nil end
 else d.tucked=nil;d.moved=nil end
 local eye=self.pos+Vector3.new(0,3,0)
 local locked=self.state=='Hunt' and d.lastAt~=nil and os.clock()-d.lastAt<1.5
 -- SIGHT: the nearest he can see - but not the one he has chased for CAMP s if someone else is in view, and an AFK
 -- player only when nobody else is
 local active=0;for _,c in crew do if not c.afk then active+=1 end end
 local seen,best=nil,math.huge
 for _,c in crew do
  if self:_Sees(eye,c,locked) and not (d.dazed and os.clock()<d.dazed and (c.head-eye).Magnitude>13) then
   local score=(c.head-eye).Magnitude
   if c.afk and active>0 then score+=1000 end
   if d.target==c.p and d.targetSince and os.clock()-d.targetSince>CAMP then score+=25 end
   if score<best then seen,best=c,score end
  end
 end
 -- HEARING: running feet within HEAR_SPRINT, walking within HEAR_WALK; through a wall only half as far
 for _,c in crew do
  local sp=flat(c.vel or Vector3.zero).Magnitude
  local r=(sp>15 and HEAR_SPRINT) or (sp>6 and HEAR_WALK) or 0
  local dd=flat(c.pos-self.pos).Magnitude
  if r>0 and dd<r and (not seen or seen==c) and (dd<r*.5 or self:_Clear(eye,c.head)) then d.heard=c.pos;d.heardAt=os.clock() end
 end
 if d.heardAt and os.clock()-d.heardAt>6 then d.heard=nil;d.heardAt=nil end
 local age=os.clock()-(self.huntStart or self.stateAt)
 local huntMax=self.final and math.huge or self.leaveTo and 24 or HUNT_MAX -- (R76) the lab is one room: a short, hard chase
 if seen then
  if self.state=='Search' then
   -- (R54) past HUNT_MAX the chase is over: seeing someone no longer restarts it
   if age<=huntMax then self:_Enter('Hunt',{repath=0,target=d.target,targetSince=d.targetSince});d=self.data end
  end
  if d.target~=seen.p then d.target=seen.p;d.targetSince=os.clock() end
  d.last=seen.pos;d.lastVel=seen.vel;d.lastAt=os.clock()
 end
 if self.state=='Hunt' and ((not seen and os.clock()-(d.lastAt or self.stateAt)>(self.final and 7 or LOST_AFTER)) or age>huntMax) then
  local h,l,v=d.heard,d.last,d.lastVel
  self:_Enter('Search',{repath=0,heard=h,heardAt=h and os.clock() or nil,last=l,lastVel=v});d=self.data
  seen=nil
 end
 local target,speed
 if self.state=='Hunt' then
  if seen then target,speed=seen.pos,self.model:GetAttribute('MF3Gait')=='Crawl' and SPEED_CRAWL_HUNT or SPEED_HUNT else target,speed=d.heard or d.last,SPEED_LOST end
 else
  if not d.angry and os.clock()-self.stateAt>8 then d.angry=true;self.model:SetAttribute('MF3AngryAt',now()) end
  -- (R54) however the search began, it ends 6 s after HUNT_MAX
  if not self.final then d.giveUp=math.min(d.giveUp or math.huge,(self.huntStart or self.stateAt)+HUNT_MAX+6) end
  if self.leaveTo then d.giveUp=math.min(d.giveUp,self.stateAt+9) end
  if os.clock()>=d.giveUp or self.menace>=100 then
   if self.leaveTo or self.model:GetAttribute('MF3Gait')=='Run' then -- (only the crawler goes back to the roof)
    d.leaving=self.leaveTo or self:_WayOut()
    if d.leaving then d.leftAt=os.clock();d.unseen=0;self.path=nil;return end
   end
   self:_Enter('Climb');return
  end
  speed=self.final and not self.under and SPEED_ANGRY or SPEED_SEARCH
  if d.pauseUntil and os.clock()<d.pauseUntil then
   -- (R79, Ryan: 'when he looks around it's so stupid, he turns so slowly') he turned like something on a turntable. Now he snaps to a side,
   -- holds it, and snaps to the next: that is how an animal listens
   local L=d.looks
   if not L then
    local s=math.random()<.5 and -1 or 1
    L={at=os.clock(),i=1,from=self.yaw,{s*(.9+math.random()*.7),.26+math.random()*.22},{-s*(.6+math.random()*.9),.24+math.random()*.3},{s*(1.7+math.random()*.8),.3}};d.looks=L
   end
   if L[L.i+1] and os.clock()-L.at>L[L.i][2] then L.i+=1;L.at=os.clock() end
   local want=L.from+L[L.i][1];local dy=(want-self.yaw+math.pi)%(2*math.pi)-math.pi
   self.yaw+=dy*(1-math.exp(-dt*17));self:_Pub(0);return
  end
  if d.heard then target=d.heard
  else
   d.queue=d.queue or self:_SearchQueue(d.last,d.lastVel)
   if self.final and not d.last and not d.round then d.round=true;d.queue={} end
   if #d.queue==0 then d.queue=self.final and self:_AngryQueue() or self:_SearchQueue(nil,nil);local h=not self.final and self:_Habit();if h then table.insert(d.queue,1,h) end end
   target=d.queue[1]
  end
 end
 if not target then
  -- (Dec 27) nobody to go for (everyone hidden or just revived): he prowls, he never just sits there
  if self.state=='Hunt' and os.clock()-self.stateAt>1 then self:_Enter('Search',{repath=0}) end
  self:_Pub(0);return
 end
 local res=self:_MoveTo(target,speed,dt)
 local arrived=flat(target-self.pos).Magnitude<3
 if self.state=='Search' and (arrived or res=='stuck') then
  if d.heard then d.heard=nil;d.heardAt=nil elseif d.queue then table.remove(d.queue,1) end
  d.pauseUntil=os.clock()+(self.final and .3+math.random()*.35 or .65+math.random()*.7);d.turn=nil;d.looks=nil;self.path=nil
 elseif self.state=='Hunt' and not seen then
  if arrived and d.heard then d.heard=nil;d.heardAt=nil end
  if res=='stuck' then local h,l,v=d.heard,d.last,d.lastVel;self:_Enter('Search',{repath=0,heard=h,last=l,lastVel=v});return end
 elseif self.state=='Hunt' and seen and res=='stuck' then
  -- he cannot get to you from here: he gives up soon instead of pacing under you
  d.stuckN=(d.stuckN or 0)+1
  if self.final then self:_Enter('Search',{repath=0,queue=self:_AngryQueue(),round=true});self.data.dazed=os.clock()+5;return end -- (R78: out of his reach up there: he goes round and tries again)
  if d.stuckN>=2 then self.noReach=os.clock()+20;self:_Enter('Search',{repath=0,last=seen.pos});self.data.giveUp=os.clock()+8;return end
 end
 -- THE CATCH: only someone he can see, past the landing grace, within REACH on his level, nothing between
 if seen and age>GRACE and flat(seen.pos-self.pos).Magnitude<REACH and math.abs(seen.pos.Y-3-self.pos.Y)<5 and self:_Clear(self.pos+Vector3.new(0,2.5,0),seen.pos) then self:_Kill(seen.p) end
end
------------------------------------------------------------------ (Dec 27, Ryan) HE SAW YOU GET IN THE LOCKER
-- HideSpots tells him when someone gets in. If he was looking at you (or had you a second ago) he comes to the door. Get out and
-- run before he is there and it is an ordinary chase again; stay, and he opens it (Utilities.F3Closet, then the shared catch).
-- Get in while he can't see you and he never knows: that rule has not changed.
-- (R81, Ryan: 'I like the learning idea') HE LEARNS. Every hunt remembers the place somebody got away from him in. The second time one is used he
-- goes and stands at it and listens before he leaves, whoever is in it; the third time he opens it. Spread out and he never works it out
function M:_Learn(s)
 self.used=self.used or {}
 local u=self.used[s.id] or {n=0,hunt=-1};self.used[s.id]=u
 if u.hunt==self.huntStart then return end
 u.hunt=self.huntStart;u.n+=1;u.s=s
end
function M:_Suspect()
 local best,bn=nil,1
 for _,u in self.used or {} do
  if u.n>bn and u.s.door and u.s.door.Parent and flat(u.s.door.Position-self.pos).Magnitude<75 and math.abs(u.s.door.Position.Y-self.pos.Y)<8 then best,bn=u,u.n end
 end
 return best
end
-- true while he is on his way to it or stands at it
function M:_CheckStep(dt)
 local k=self.data.check
 local s=k.u.s
 local out=s.seat.CFrame.LookVector
 local front=self:_Ground(s.door.Position+out*(DOOR_OFF+.1)-Vector3.new(0,2.5,0))
 if not front or os.clock()-k.at>14 then self.data.check=nil;return false end
 if not k.there then
  local res=self:_MoveTo(front,SPEED_SEARCH,dt)
  if flat(front-self.pos).Magnitude<1.3 then k.there=os.clock();self.model:SetAttribute('MF3ListenAt',now()) elseif res=='stuck' then self.data.check=nil;return false end
  return true
 end
 local yaw=math.atan2(out.X,out.Z);local dy=(yaw-self.yaw+math.pi)%(2*math.pi)-math.pi
 self.yaw+=dy*(1-math.exp(-dt*8));self:_Pub(0)
 if os.clock()-k.there<2.1 then return true end
 self.data.check=nil
 return false
end
-- where they like to walk: the hall in squares, and how long anybody has been in each
function M:_Heat(crew,dt)
 self.heat=self.heat or {}
 for _,c in crew do if self:_InHall(c.pos) and flat(c.vel or Vector3.zero).Magnitude>4 then
  local a=c.pos-self._offset;local k=math.floor(a.X/18)..','..math.floor(a.Z/18)
  local h=self.heat[k] or {t=0};self.heat[k]=h;h.t+=dt;h.p=c.pos
 end end
end
function M:_Habit()
 local best,bk=nil,3
 for _,h in self.heat or {} do local d=flat(h.p-self.pos).Magnitude;if d>12 and d<70 and not (h.at and os.clock()-h.at<40) then local k=h.t-d*.05;if k>bk then best,bk=h,k end end end
 if best then best.at=os.clock();return self:_Ground(best.p) end
 return nil
end
function M:OnHide(p,s)
 if not self.stopped and (self.state=='Hunt' or self.state=='Search') then self:_Learn(s) end
 if self.stopped or self.state~='Hunt' or self.closet or not self.pos or self:_Graced(p) then return end
 local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart');local h=p.Character and p.Character:FindFirstChild('Head')
 if not (r and h) or flat(r.Position-self.pos).Magnitude>60 then return end
 local d=self.data
 local saw=d.target==p and d.lastAt~=nil and os.clock()-d.lastAt<1 and not (d.holdUntil and os.clock()<d.holdUntil) -- (R112: a hold that is long over counted as well, so he hardly ever knew that he had seen you get in)
 if not saw and not self:_Sees(self.pos+Vector3.new(0,3,0),{p=p,head=h.Position,pos=r.Position},false) then return end
 self.closet={p=p,s=s,char=p.Character,at=os.clock(),stuck=0}
 self.model:SetAttribute('MF3SawUserId',p.UserId)
end
function M:_ForgetCloset()self.closet=nil;self.model:SetAttribute('MF3SawUserId',nil) end
local function inside(k)
 return k.p.Parent~=nil and k.p.Character==k.char and k.s.who==k.p and k.p:GetAttribute('EHHiding')==k.s.id and (k.p:GetAttribute('EHLifeState') or 'Alive')=='Alive'
end
function M:_ClosetStep(dt)
 local k,d=self.closet,self.data
 local out=k.s.seat.CFrame.LookVector
 local front=self:_Ground(k.s.door.Position+out*((k.s.door.Parent and k.s.door.Parent:FindFirstChild('HideLeaf1')) and 3.3 or 2.5)-Vector3.new(0,2.5,0))
 local r=k.char and k.char:FindFirstChild('HumanoidRootPart')
 if not front or not r or not inside(k) or os.clock()-k.at>16 then
  self:_ForgetCloset();d.lastAt=os.clock();if r and r.Parent then d.last=r.Position end;return false
 end
 d.lastAt=os.clock();d.last=front
 local res=self:_MoveTo(front,SPEED_HUNT,dt)
 if flat(front-self.pos).Magnitude<1.3 and math.abs(front.Y-self.pos.Y)<4 then self:_ClosetCatch(k,front,out)
 elseif res=='stuck' then k.stuck+=1;if k.stuck>=2 then self:_ForgetCloset();self:_Enter('Search',{repath=0,last=front}) end end
 return true
end
function M:_ClosetCatch(k,front,out)
 local r=k.char:FindFirstChild('HumanoidRootPart')
 self.closet=nil;k.s.held=true;r.Anchored=true
 self.pos=front;self.yaw=math.atan2(out.X,out.Z)
 self:_Enter('Closet');self:_Pub(0)
 local m=self.model
 m:SetAttribute('MF3ClosetId',k.s.id);m:SetAttribute('MF3ClosetUserId',k.p.UserId);m:SetAttribute('MF3ClosetAt',now())
 task.delay(CLOSET_PRE,function()
  k.s.held=nil
  m:SetAttribute('MF3ClosetAt',nil);m:SetAttribute('MF3SawUserId',nil)
  local still=inside(k)
  if still then pcall(k.s.out,k.p) end -- (out of the locker, standing in front of him)
  if self.stopped or self.state~='Closet' then return end
  if still and r.Parent then self:_Kill(k.p,'Closet') elseif self.final then self:_Enter('Hidden',{until_=os.clock()+3}) else self:_Enter('Climb') end
 end)
end
------------------------------------------------------------------ (R87) DOWN THE HATCH
-- (Ryan: 'if you have to hide and a player is underground, he obviously goes to the closest player ... he comes down the ladder and jumps on you, but he
-- actually takes your life. The only way he shouldn't be able to see you is if you're under a table or in a closet') the bypass chamber used to be safe.
-- Now, if the nearest one he could have is down there and he has nobody in sight up here, he runs to the hatch and climbs down after them. There is a
-- locker in the chamber. Not while somebody has their hands on the bypass wheel (that moment belongs to the window), or for a while after
function M:_WheelOn()
 for _,p in Players:GetPlayers() do if p:GetAttribute('EHActiveInteraction')=='BW3BypassWheel' then self.wheelAt=os.clock() end end
 return self.wheelAt~=nil and os.clock()-self.wheelAt<14
end
function M:_SetBelow(on)
 if not on then self.belowAt=nil;self.belowStuck=0 end
 if (self.model:GetAttribute('MF3Below')==true)~=on then self.model:SetAttribute('MF3Below',on or nil) end
end
local function climbing(p) return (p:GetAttribute('EHGlideUntil') or 0)>now() end
-- (R90, Ryan: 'if I'm under the ladder and he's above, in the closet and not making noise, after like 15 seconds he loses interest and walks away. But if he
-- hears you loudly, or you're going up, he gets alerted again') everybody who is left is down there. While they are out of sight and quiet he stays round
-- the hatch and listens; after UNDER_QUIET he walks off to the far end. Running, a raised voice, or a foot on the ladder up brings him straight back.
-- Walking and standing still are safe once he has gone
local function round(at,a,b) local t,r=math.random()*math.pi*2,a+math.random()*(b-a);return at+Vector3.new(math.cos(t)*r,0,math.sin(t)*r) end
function M:_UnderStep(dt,crew)
 local s=self.state
 if s=='Kill' or s=='Closet' or not self.pos then return end
 local any,open,loud=false,false,self.underLoud~=nil and os.clock()-self.underLoud<.5
 self.underY=self.underY or setmetatable({},{__mode='k'})
 for _,p in self.floor:_Crew() do
  local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  if r and p:GetAttribute('EHL3InChamber')==true and (p:GetAttribute('EHLifeState') or 'Alive')=='Alive' and p:GetAttribute('EHMartyKillAt')==nil then
   any=true
   if p:GetAttribute('EHHiding')==nil then open=true;if flat(r.AssemblyLinearVelocity).Magnitude>15 then loud=true end end
   if climbing(p) and r.Position.Y>(self.underY[p] or 1e9)+.05 then loud=true end -- (up, not down)
   self.underY[p]=r.Position.Y
  end
 end
 local above=false
 for _,c in crew do if c.p:GetAttribute('EHL3InChamber')~=true then above=true end end
 for _,p in self.floor:_Crew() do if p:GetAttribute('EHHiding')~=nil and p:GetAttribute('EHL3InChamber')~=true then above=true end end
 local top=any and not above and require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs).Find(self.model,'HatchClimbTop')
 if not top or self.leaveTo then self.under=nil;self.model:SetAttribute('MF3Under',nil);return end
 local u=self.under
 local hunting=s=='Hunt' or s=='Search'
 if u and u.away and hunting then u=nil end -- (a new hunt: he starts listening from the beginning)
 if not u then if not hunting then return end;u={t=0};self.under=u end
 if not hunting then u.away=true end
 local at=Vector3.new(top.Position.X,self:_W(Vector3.new(0,FLOOR,0)).Y,top.Position.Z-3.6)
 if loud then
  u.t=0;u.all=0
  if u.gone then
   u.gone=nil;self.belowWait=0;self.model:SetAttribute('MF3Under','Heard')
   if hunting then
    self.path=nil;self.huntStart=os.clock();self:_Enter('Hunt',{repath=0,last=at,lastAt=os.clock()+2,heard=at,heardAt=os.clock()+4,holdUntil=os.clock()+.6})
    if self.final then self.data.giveUp=math.huge end
    self.model:SetAttribute('MF3AngryAt',now())
   elseif not self.final then self.forceAt=os.clock();self.under=nil end
  end
  return
 end
 if not hunting then return end
 local d=self.data
 if open and not u.gone then u.t=0;u.all=0;return end -- (somebody he could have: he goes down)
 u.all=(u.all or 0)+dt
 if u.gone or flat(self.pos-at).Magnitude<24 or u.all>45 then u.t+=dt end -- (the time only runs once he is over you)
 if not u.gone and u.t>=UNDER_QUIET then
  u.gone=true;self:_SetBelow(false);self.model:SetAttribute('MF3Under','Gone')
  if s=='Hunt' then self:_Enter('Search',{repath=0});d=self.data end
  d.heard=nil;d.heardAt=nil;d.last=nil;d.pauseUntil=nil;d.queue={};self.path=nil
  if self.final then d.giveUp=math.huge
  else d.leaving=self:_WayOut();if d.leaving then d.leftAt=os.clock();d.unseen=0 end end
 end
 if d.leaving then return end
 if u.gone then
  if not d.queue or #d.queue==0 then
   local best={}
   for _,v in hallSpots() do local w=self:_W(v);local far=flat(w-at).Magnitude;if far>60 and flat(w-self.pos).Magnitude>10 then table.insert(best,{w=w,k=-far+math.random()*30}) end end
   table.sort(best,function(a,b)return a.k<b.k end)
   if best[1] then d.queue={best[1].w-Vector3.new(0,1,0)} end
  end
 else
  self.model:SetAttribute('MF3Under','Listening')
  if not self.final then d.giveUp=math.max(d.giveUp or 0,os.clock()+4) end
  if s=='Search' and (not d.queue or #d.queue==0 or flat(d.queue[1]-at).Magnitude>16) and not d.heard then
   for _=1,4 do local g=self:_Ground(round(at,5,13));if g and math.abs(g.Y-at.Y)<1.5 then d.queue={g};break end end
  end
 end
end
-- true while he is on his way to the hatch
function M:_BelowStep(dt,crew)
 local d=self.data
 local best,bd,up=nil,1e9,1e9
 for _,c in crew do
  local far=flat(c.pos-self.pos).Magnitude
  if c.p:GetAttribute('EHL3InChamber') then if far+10<bd then best,bd=c,far+10 end
  else up=math.min(up,far+(c.afk and 1000 or 0));if self:_Sees(self.pos+Vector3.new(0,3,0),c,false) then up=0 end end
 end
 if not best or up<bd or (self.under and self.under.gone) or self:_WheelOn() or os.clock()<(self.belowWait or 0) or not self:_InHall(self.pos) or os.clock()-(self.huntStart or self.stateAt)<3 then self:_SetBelow(false);return false end
 local top=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs).Find(self.model,'HatchClimbTop')
 if not top then return false end
 self:_SetBelow(true);self.belowAt=self.belowAt or os.clock()
 d.lastAt=os.clock();if d.giveUp then d.giveUp=math.max(d.giveUp,os.clock()+4) end;self.menace=math.min(self.menace,50)
 local stand=Vector3.new(top.Position.X,self:_W(Vector3.new(0,FLOOR,0)).Y,top.Position.Z-3.6)
 if flat(stand-self.pos).Magnitude>1.6 then
  if self:_MoveTo(stand,SPEED_HUNT,dt)=='stuck' then
   self.belowStuck=(self.belowStuck or 0)+1
   if self.belowStuck>=2 then self.belowWait=os.clock()+20;self:_SetBelow(false) end
  end
  return true
 end
 -- at the hatch. Never on top of somebody who is on the ladder, and never sooner than you could have got out or into the locker
 local f=flat(top.Position-self.pos);if f.Magnitude>.1 then self.yaw=math.atan2(-f.X,-f.Z) end
 self:_Pub(0)
 local free=os.clock()-self.belowAt>3.5
 for _,p in Players:GetPlayers() do if climbing(p) then local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart');if r and flat(r.Position-top.Position).Magnitude<8 then free=false end end end
 if free then self:_Down(stand) end
 return true
end
function M:_Down(stand)
 local m=self.model
 self:_SetBelow(false)
 self:_Enter('Closet');self:_Pub(0)
 m:SetAttribute('MF3JumpAt',nil);m:SetAttribute('MF3DownUserId',nil);m:SetAttribute('MF3DownBackAt',nil);m:SetAttribute('MF3DownAt',now())
 local function clear() for _,a in {'MF3DownAt','MF3JumpAt','MF3DownUserId','MF3DownBackAt'} do m:SetAttribute(a,nil) end end
 local function on() return not self.stopped and self.state=='Closet' end
 local bottom=require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs).Find(m,'HatchClimbBottom')
 local function ok(p,char)
  return p.Parent~=nil and p.Character~=nil and (char==nil or p.Character==char) and p:GetAttribute('EHL3InChamber')==true and p:GetAttribute('EHHiding')==nil
   and (p:GetAttribute('EHLifeState') or 'Alive')=='Alive' and p:GetAttribute('EHMartyKillAt')==nil and not climbing(p) and not self:_Graced(p)
 end
 task.delay(DOWN_T,function()
  if not on() then clear();return end
  local who,wd,root=nil,1e9,nil
  for _,p in self.floor:_Crew() do
   local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
   if r and ok(p) then local far=bottom and flat(r.Position-bottom.Position).Magnitude or 0;if far<wd then who,wd,root=p,far,r end end
  end
  if not who then
   -- nobody to be seen: he hangs there and looks, and goes back up
   m:SetAttribute('MF3DownBackAt',now())
   task.delay(2.2,function()
    clear();if not on() then return end
    self.pos=stand;self.belowWait=os.clock()+20
    self:_Enter('Search',{repath=0});if self.final then self.data.giveUp=math.huge end
   end)
   return
  end
  local char=who.Character
  root.AssemblyLinearVelocity=Vector3.zero;root.Anchored=true
  m:SetAttribute('MF3DownUserId',who.UserId);m:SetAttribute('MF3JumpAt',now())
  task.delay(JUMP_T,function()
   local good=on() and root.Parent~=nil and ok(who,char)
   if good then
    local dir=bottom and flat(bottom.Position-root.Position) or Vector3.new(0,0,1);dir=dir.Magnitude>.2 and dir.Unit or Vector3.new(0,0,1)
    self.pos=self:_Ground(root.Position+dir*2.6) or root.Position+dir*2.6-Vector3.new(0,3,0);self.yaw=math.atan2(dir.X,dir.Z)
    self:_Kill(who,'Closet')
   elseif root.Parent then root.Anchored=false end
   clear()
   if not good and on() then self:_Enter('Hidden',{until_=os.clock()+20}) end
  end)
 end)
end
function M:_Kill(p,from)
 if self.state=='Kill' then return end
 local r=p.Character and p.Character:FindFirstChild('HumanoidRootPart');if not r then return end
 self:_Enter('Kill')
 local t0=now()
 -- (Dec 27, Ryan: 'add the UI back when you died, it shouldn't just respawn you') alone you die like everywhere else: the death screen
 -- (ReviveService). It used to put a lone player back at the stairs. Only the last run with a crew still does that, so nobody is left
 -- behind while the lift is waiting; the push needs the same character, a live floor and a real checkpoint part
 local crew=self.floor and self.floor._Crew and self.floor:_Crew() or {}
 -- (the last one standing while a friend is still down on the floor also gets up again: they are that friend's only way back)
 -- (R78, Ryan: 'if he finds you, you are dead') the last stretch no longer puts anybody back at the stairs
 local cp=(#crew<=1 and self.downP~=nil and self.downP~=p and self.downP:GetAttribute('EHLifeState')=='Downed') and require(game.ReplicatedStorage.Game.Shared.Utilities.FloorRefs).Find(self.model,'SoloCheckpoint')
 if cp and not cp:IsA('BasePart') then cp=nil end
 local char=p.Character
 self.model:SetAttribute('MF3CatchFrom',from)
 self.model:SetAttribute('MF3KillUserId',p.UserId)
 self.model:SetAttribute('MF3CatchAt',t0)
 p:SetAttribute('EHMartyKillAt',t0)
 r.Anchored=true
 task.delay(from=='Closet' and KILL_CLOSET or KILL_SECONDS,function()
  if r.Parent then r.Anchored=false end
  if cp then
   if not self.stopped and p.Parent and p.Character==char and cp.Parent then
    require(script.Parent.PushBack).Run({p},cp)
    self.model:SetAttribute('MF3SoloPushAt',now());self:_Calm()
   end
  elseif not self.stopped and p.Parent and self.context.Damage then -- (Dec 12, code review) no catch lands after the floor stopped
   -- (R58, Chinmay) you go DOWN and a teammate can pick you up, once per floor. A second catch, or nobody left standing,
   -- is still death (SurvivalService.Damage). He stays hidden at least until the downed time is over (downUntil), so the
   -- 4 s hold has room, and GRACE_RESPAWN keeps him off whoever was just revived for longer than their protection.
   local ok,code=self.context.Damage({targetUserId=p.UserId,sourceId='MartyF3',damageType='Attack',lethal=true,bypassDowned=false})
   -- his crew scan only sees people standing, so note the fall here or the grace after a revive never starts
   local e=self._grace and self._grace[p];if ok and e and (code=='Downed' or code=='Dead') then e.life=code end
   if not ok then warn('[ElevatorHorror] Marty F3 catch not applied: '..tostring(code))
   else self:_Calm() end
   if ok and code=='Downed' then self.downP=p;self.downUntil=os.clock()+require(game.ReplicatedStorage.Game.Shared.Config.SurvivalConfig).DownedSeconds end
  end
  if p:GetAttribute('EHMartyKillAt')==t0 then p:SetAttribute('EHMartyKillAt',nil) end
  self.model:SetAttribute('MF3KillUserId',nil);self.model:SetAttribute('MF3CatchAt',nil)
  if not self.stopped then if self.retired then self:_Enter('Hidden',{until_=math.huge}) elseif self.final then self:_Enter('Hidden',{until_=os.clock()+5}) else self:_Enter('Climb') end end
 end)
end
return M
