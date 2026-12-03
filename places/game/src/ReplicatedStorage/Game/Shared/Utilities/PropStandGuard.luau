--!nonstrict
-- PROP STAND GUARD (Nov 30, Ryan: 'in game you shouldnt be able to walk on top of stuff ... the hale area can be
-- walked over ... also MANY objects')
-- Client only, your own character. Every frame it looks at what you are standing on: if it is a PROP (anything in
-- a dressing / props / machinery / interactables folder, or marked NoStand) and the real floor is more than a step
-- below it, you are eased straight back off it, away from the prop. Floors, stairs, the lift and vents are never
-- touched (they are not in those folders), and a part marked Walkable=true is always allowed.
local Guard={}
local PROP_ROOTS={Dressing=true,Dressing_Nov26=true,PropCollections=true,Machinery=true,['06_Props']=true,['12_Props']=true,
 YardProps=true,Interactables=true,['04_Interactables']=true,Records=true,RoomPipework=true,Services=true,Checkpoint=true,
 RoadBarriers=true,Clutter=true,Gatehouse=true}
local cache=setmetatable({},{__mode='k'})
local function isProp(part)
 local c=cache[part];if c~=nil then return c end
 local r=false
 if part:GetAttribute('Walkable')==true then r=false
 elseif part:GetAttribute('NoStand')==true then r=true
 else
  local a=part.Parent
  while a and a~=workspace do
   if a:GetAttribute('Walkable')==true then r=false;break end
   if a:GetAttribute('NoStand')==true or PROP_ROOTS[a.Name] then r=true;break end
   a=a.Parent
  end
 end
 cache[part]=r;return r
end
Guard.IsProp=isProp
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
local onFor=0
function Guard.Step(player,dt)
 local ch=player.Character;local h=ch and ch:FindFirstChildOfClass('Humanoid');local root=ch and ch:FindFirstChild('HumanoidRootPart')
 if not (h and root) or h.Health<=0 or h.FloorMaterial==Enum.Material.Air then onFor=0;return end
 if player:GetAttribute('EHInVent')~=nil or player:GetAttribute('EHCinematic') or h.Sit then onFor=0;return end
 params.FilterDescendantsInstances={ch}
 local hit=workspace:Raycast(root.Position,Vector3.new(0,-(h.HipHeight+root.Size.Y/2+1.2),0),params)
 if not hit or not isProp(hit.Instance) then onFor=0;return end
 -- how far below is the real floor? (look straight down past every prop)
 local skip={ch};local pos=hit.Position;local floorY=nil
 for _=1,6 do
  table.insert(skip,hit.Instance);params.FilterDescendantsInstances=skip
  hit=workspace:Raycast(pos+Vector3.new(0,0.05,0),Vector3.new(0,-12,0),params)
  if not hit then break end
  if not isProp(hit.Instance) then floorY=hit.Position.Y;break end
  pos=hit.Position
 end
 local feet=root.Position.Y-(h.HipHeight+root.Size.Y/2)
 if floorY and feet-floorY<1.0 then onFor=0;return end -- a low lip (a mat, a plinth): fine
 onFor+=dt
 if onFor<0.12 then return end
 -- ease off: away from the middle of what you are on
 local m=skip[2]:FindFirstAncestorWhichIsA('Model');local centre=(m and m~=workspace and m:GetBoundingBox().Position) or skip[2].Position
 local away=Vector3.new(root.Position.X-centre.X,0,root.Position.Z-centre.Z)
 if away.Magnitude<0.05 then away=-root.CFrame.LookVector end
 away=away.Unit
 local v=root.AssemblyLinearVelocity
 root.AssemblyLinearVelocity=Vector3.new(away.X*16,math.min(v.Y,-6),away.Z*16)
end
return Guard
