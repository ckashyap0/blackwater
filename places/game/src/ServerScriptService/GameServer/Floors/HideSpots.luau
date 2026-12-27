--!nonstrict
-- HIDE SPOTS (Dec 6). Closets you can step into and tables you can slip under (HideSpot='Table', Dec 25). Any floor can use it: call HideSpots.Prepare(floor,context)
-- from the floor's Prepare. A closet is a Model with the attribute HideSpot='Closet' holding three invisible parts:
--   HideDoor   the front of the closet (HIDE prompt, from the room)
--   HideLeave  just inside the doors (LEAVE prompt, from inside)
--   HideSeat   where you stand inside, facing out (its LookVector points out through the louvres)
-- While hidden the player's attribute EHHiding is set (the closet's id) and the body is held still inside. Marty
-- machines skip anyone with EHHiding (see MartyF3._Crew). One person per closet.
local Players=game:GetService('Players')
local CollectionService=game:GetService('CollectionService')
local Glide=require(script.Parent.Glide) -- (Dec 25, Ryan) a clean quick move in and out instead of a jump
local IN,OUT=.5,.42
local KINDS={Closet=true,Table=true}
local H={}
local HOLD=.39 -- (Dec 27, Ryan: .06 quicker)
-- (Dec 6 review) a closet is not a permanent safe room: after MAX_HIDE seconds the doors are forced open and you
-- stumble out with a loud bang (a Marty noise), so you have to move on.
local MAX_HIDE=45
local function rootOf(p)return p.Character and p.Character:FindFirstChild('HumanoidRootPart') end
local function hum(p)return p.Character and p.Character:FindFirstChildOfClass('Humanoid') end
function H.Prepare(floor,context)
 local spots={}
 local n=0
 local function allowed()return not floor.HideAllowed or floor:HideAllowed() end -- (R45b) a freed closet only shows HIDE when hiding is allowed
 for _,m in floor.Model:GetDescendants() do
  if m:IsA('Model') and KINDS[m:GetAttribute('HideSpot')] then
   local door,leave,seat=m:FindFirstChild('HideDoor',true),m:FindFirstChild('HideLeave',true),m:FindFirstChild('HideSeat',true)
   if door and leave and seat then
    n+=1
    local fast=floor.Number==3 and m:GetAttribute('HideSpot')=='Closet'
    local s={id=floor.Number..'_'..n,model=m,door=door,leave=leave,seat=seat,who=nil}
    spots[s.id]=s
    m:SetAttribute('HideId',s.id);CollectionService:AddTag(m,'BWHideSpot')
    s.low=m:GetAttribute('Lower') or 0 -- a table: the body sits this much lower, so your eyes are under the top
    local function out(p,calm)
     local r=rootOf(p);local h=hum(p)
     if r then
      local look=s.seat.CFrame.LookVector;look=Vector3.new(look.X,0,look.Z).Unit
      local front=s.door.Position+look*1.6
      local y=(h and h.HipHeight or 2)+r.Size.Y/2
      local floorY=s.seat.Position.Y-s.seat.Size.Y/2
      local hit=workspace:Raycast(front+Vector3.new(0,2,0),Vector3.new(0,-8,0))
      if hit then floorY=hit.Position.Y end
      local at=CFrame.lookAt(Vector3.new(front.X,floorY+y,front.Z),Vector3.new(front.X,floorY+y,front.Z)+look)
      p:SetAttribute('EHHiding',nil)
      local under=m:GetAttribute('HideSpot')=='Table'
      local pts=under and {CFrame.lookAlong(s.seat.Position+look*3.6+Vector3.new(0,y-s.low-s.seat.Size.Y/2,0),look),at} or {at}
      if not (calm and Glide.Go(p,{kind=under and 'slideout' or 'leave',seconds=under and .55 or OUT,points=pts,id=s.id})) then
       Glide.Stop(p);r.Anchored=false
       r.CFrame=at
       r.AssemblyLinearVelocity=Vector3.zero
      end
     end
     p:SetAttribute('EHHiding',nil);p:SetAttribute('EHHidingAt',nil)
     if s.who==p then s.who=nil end
     context.SetInteractionEnabled('BW3Hide'..s.id,allowed());context.SetInteractionEnabled('BW3Leave'..s.id,false)
    end
    s.out=out
    context.RegisterInteraction({interactionId='BW3Hide'..s.id,target=door,interactionType='Panel',label='HIDE',holdDuration=floor.Number==3 and .18 or HOLD,quick=floor.Number==3,allowedRunPhases={FloorActive=true},
     canUse=function(player)
      if floor._state~='Active' or s.who or context.IsSuspended() then return false,'Unavailable' end
      -- (R45b) a floor can say when hiding makes sense, and nobody hides during a camera cut
      if floor.HideAllowed and not floor:HideAllowed() then return false,'Unavailable' end
      if floor.InCut and floor:InCut() then return false,'Unavailable' end
      if Glide.Busy(player) or player:GetAttribute('EHInVent') or player:GetAttribute('EHHiding') then return false,'Unavailable' end
      if (player:GetAttribute('EHKnockedUntil') or 0)>workspace:GetServerTimeNow() then return false,'Knocked' end
      return true
     end,
     complete=function(player)
      if s.who or player:GetAttribute('EHHiding') then return false,'Unavailable' end
      local r=rootOf(player);local h=hum(player);if not r or not h or h.Health<=0 then return false,'Unavailable' end
      s.who=player;s.char=player.Character
      local y=h.HipHeight+r.Size.Y/2
      local base=s.seat.Position-Vector3.new(0,s.seat.Size.Y/2,0)
      y-=s.low
      local look=s.seat.CFrame.LookVector
      local seat=CFrame.lookAt(base+Vector3.new(0,y,0),base+Vector3.new(0,y,0)+look)
      local mouth=seat+look*2.6+Vector3.new(0,s.low*.4,0)
      -- (R75, Ryan: 'the table you can slide under, make a smooth animation for it') down on the run, under on your side, turning as you go
      local under=m:GetAttribute('HideSpot')=='Table'
      if under then mouth=seat+look*3.4+Vector3.new(0,.15,0) end
      if not Glide.Go(player,{kind=under and 'slide' or 'hide',seconds=under and .58 or fast and .32 or IN,points={mouth,seat},id=s.id,hold=true}) then r.CFrame=seat;r.Anchored=true end
      player:SetAttribute('EHHiding',s.id);player:SetAttribute('EHHidingAt',workspace:GetServerTimeNow())
      context.SetInteractionEnabled('BW3Hide'..s.id,false);context.SetInteractionEnabled('BW3Leave'..s.id,true)
      if floor._marty and floor._marty.OnHide then pcall(floor._marty.OnHide,floor._marty,player,s) end -- (Dec 27) did he see you get in?
      if floor._Noise then pcall(floor._Noise,floor,door.Position,.25) end
      return true,'Hidden'
     end})
    context.RegisterInteraction({interactionId='BW3Leave'..s.id,target=leave,interactionType='Panel',label='LEAVE',holdDuration=.25,enabled=false,requiresLineOfSight=false,allowedRunPhases={FloorActive=true},
     canUse=function(player) if s.who~=player or s.held or Glide.Busy(player) then return false,'Unavailable' end return true end,
     complete=function(player) if s.who~=player then return false,'Unavailable' end out(player,true) return true,'Left' end})
   end
  end
 end
 -- anyone who dies, drops or is downed while hidden is let out
 local acc=0
 floor._scope:Add(game:GetService('RunService').Heartbeat:Connect(function(dt)
  acc+=dt;if acc<.25 then return end;acc=0
  for _,s in spots do local p=s.who
   if p then local h=hum(p)
    if not p.Parent or p.Character~=s.char or not h or h.Health<=0 or p:GetAttribute('EHLifeState')~='Alive' then
     -- died, respawned (a new body never inherits the hiding) or left
     if p.Parent then p:SetAttribute('EHHiding',nil);p:SetAttribute('EHHidingAt',nil) end
     if p.Parent and p.Character==s.char then pcall(s.out,p) else s.who=nil;s.char=nil;context.SetInteractionEnabled('BW3Hide'..s.id,allowed());context.SetInteractionEnabled('BW3Leave'..s.id,false) end
    elseif workspace:GetServerTimeNow()-(p:GetAttribute('EHHidingAt') or math.huge)>MAX_HIDE and not s.held then
     pcall(s.out,p,true)
     if floor._Noise then pcall(floor._Noise,floor,s.door.Position,1) end
    end
   end
  end
 end))
 floor._scope:Add(function() for _,s in spots do if s.who then pcall(s.out,s.who) end end end)
 floor._hideSpots=spots
 return n
end
-- true when this player is tucked away in a closet
function H.IsHidden(player) return player:GetAttribute('EHHiding')~=nil end
return H
