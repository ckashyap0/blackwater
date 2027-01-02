--!nonstrict
-- HIDDEN COIN STASHES (Nov 16). Floors 5 and 4 each carry ~30 authored hiding spots
-- (Level<n>.CoinSpots: invisible marker parts, made with ServerStorage.ArtTools.CoinSpotFinder and
-- free to move / add / delete by hand). Every time a floor opens, 4 or 5 of them get a small pile of
-- coins (ServerStorage.GameAssets.CoinStash - the shop's coin pile mesh). Anyone can pick one up
-- (PICK UP); the first to finish the hold gets a random 1-50 coins, low amounts far more likely than
-- high ones, through CoinService:Award (so the 2x Coins pass applies and the "+N coins" line shows
-- under the objective). The pile is gone for everyone after that.
--   Place(model, context, coinService, floorNumber) - called by ElevatorService right after a floor's
--   Prepare, with that floor's context (interactions are cleaned up with the floor).
local Pitch=require(game:GetService('ReplicatedStorage').Game.Shared.Utilities.SoundPitch) -- (Nov 23) 0.92-1.08 on every hit/step/pickup
local M={}
-- (Nov 21, Ryan) 5 piles on each floor, 25 coins in every pile, picked at random from the floor's 25 spots
-- (Nov 25, Ryan: 'add more spots the coins could spawn at... add coin piles, like 4-5') 4-5 MORE piles: 9-10 a floor,
-- from the bigger spot list (Floor 4 now has ~45 spots)
M.MIN,M.MAX=9,10           -- piles per floor
M.LOW,M.HIGH=25,25         -- coins per pile
M.CREW=10                  -- (R97) every living crewmate gets this too, so friends don't split what one player would find
M.CURVE=3                  -- higher = big piles rarer (1 + 49*r^3: half of all piles are 6 or less, ~7% are 40+)
local PICKUP_SFX='rbxassetid://9113867249'
function M.Roll(rng)
 rng=rng or Random.new()
 return M.LOW+math.floor((M.HIGH-M.LOW+1)*rng:NextNumber()^M.CURVE)
end
function M.Place(model,context,coins,floorNumber)
 local folder=model:FindFirstChild('CoinSpots')
 if not folder then return 0 end
 local spots={}
 for _,p in folder:GetChildren()do if p:IsA('BasePart') then table.insert(spots,p) end end
 return M.PlaceAt(model,context,coins,floorNumber,spots)
end
-- (Dec 13 D) the same piles on a given list of spots: count piles (default MIN-MAX) in a folder called name
-- (default CoinStashes). Floor 3 uses it for 2 piles next to the anomaly beats (Floors.F3LogPages).
function M.PlaceAt(model,context,coins,floorNumber,spots,count,name)
 local template=game.ServerStorage.GameAssets:FindFirstChild('CoinStash')
 if not template or #spots==0 then return 0 end
 spots=table.clone(spots)
 local rng=Random.new()
 for i=#spots,2,-1 do local j=rng:NextInteger(1,i);spots[i],spots[j]=spots[j],spots[i] end
 count=math.min(#spots,count or rng:NextInteger(M.MIN,M.MAX))
 local stashes=Instance.new('Folder');stashes.Name=name or 'CoinStashes';stashes.Parent=model
 for i=1,count do
  local spot=spots[i]
  local pile=template:Clone();pile.Name='CoinStash'..i
  -- (Nov 21) the pile's underside sits exactly on the surface under the spot (it used to sink half its height
  -- into the floor), turned a random way so no two look alike
  local base=CFrame.new(spot.Position-Vector3.new(0,spot.Size.Y/2,0))*CFrame.Angles(0,rng:NextNumber(0,2*math.pi),0)
  pile:PivotTo(base)
  local bcf,bsz=pile:GetBoundingBox()
  pile:PivotTo(pile:GetPivot()+Vector3.new(0,base.Position.Y-(bcf.Position.Y-bsz.Y/2)+.01,0))
  pile.Parent=stashes
  local hit=pile.PrimaryPart or pile:FindFirstChildWhichIsA('BasePart')
  local taken=false
  local id='BWCoins'..tostring(floorNumber)..'_'..(name and name..'_' or '')..i
  context.RegisterInteraction({interactionId=id,target=hit,interactionType='Panel',label='PICK UP',holdDuration=.35,quick=true,
   lineOfSightModel=pile,allowedRunPhases={FloorActive=true},
   canUse=function()if taken then return false,'Unavailable' end;return true end,
   complete=function(player)
    if taken then return false,'Unavailable' end
    taken=true
    local amount=M.Roll(rng)
    if coins then
     coins:Award(player,amount,'HiddenCoins')
     for _,mate in game:GetService('Players'):GetPlayers() do
      if mate~=player and mate:GetAttribute('EHLifeState')~='Dead' then coins:Award(mate,M.CREW,'HiddenCoins') end
     end
    end
    if context.SetInteractionEnabled then context.SetInteractionEnabled(id,false) end
    -- a little chink where it lay, then the pile is gone
    local a=Instance.new('Attachment');a.WorldPosition=hit.Position;a.Parent=workspace.Terrain
    local s=Instance.new('Sound');s.SoundId=PICKUP_SFX;s.Volume=.6;s.PlaybackSpeed=Pitch.Get(1.25);s.RollOffMinDistance=4;s.RollOffMaxDistance=40;s.Parent=a;s:Play()
    game:GetService('Debris'):AddItem(a,3)
    pile:Destroy()
    return true,'Collected'
   end})
 end
 return count
end
return table.freeze(M)
