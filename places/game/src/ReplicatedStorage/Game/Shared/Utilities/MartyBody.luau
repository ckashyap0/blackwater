--!nonstrict
-- HIS BODY IS SOLID (R110, Ryan: 'fix Marty going through some walls'). Client only. The server says where his feet are a few times a second and every screen
-- carries him on in between, a little ahead of it: at a corner that was straight into the wall. Move() is that step with a body on it: a ball the width of his
-- shoulders is swept along it, he stops short of what is in the way and slides along it. He can never be stuck: the server's own place always wins.
--   Body.Move(from, step, truth, dt) -> where he is now      truth = where the server has him
local CollectionService=game:GetService('CollectionService')
local Players=game:GetService('Players')
local V=Vector3.new
local M={}
local R=.95
local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.RespectCanCollide=true
local at=-9
local function refresh()
 if os.clock()-at<1 then return end
 at=os.clock()
 local ex={workspace.CurrentCamera}
 for _,p in Players:GetPlayers() do if p.Character then table.insert(ex,p.Character) end end
 rp.FilterDescendantsInstances=ex
end
local function sweep(p,d)
 local m=d.Magnitude
 if m<1e-4 then return p end
 for _,h in {2.4,4.6} do
  local hit=workspace:Spherecast(p+V(0,h,0),R,d.Unit*(m+.1),rp)
  if hit and math.abs(hit.Normal.Y)<.6 then
   local n=V(hit.Normal.X,0,hit.Normal.Z);if n.Magnitude<.05 then return p end
   n=n.Unit
   local go=math.max(0,hit.Distance-.1)
   local rest=d-d.Unit*math.min(go,m)
   rest-=n*rest:Dot(n)
   local q=p+d.Unit*math.min(go,m)
   if rest.Magnitude>1e-3 then
    local again=workspace:Spherecast(q+V(0,h,0),R,rest.Unit*(rest.Magnitude+.1),rp)
    if not again or math.abs(again.Normal.Y)>=.6 then q+=rest end
   end
   return q
  end
 end
 return p+d
end
-- you are in a locker: he comes up to the door, never into it
local spot,spotAt
local function door()
 local me=Players.LocalPlayer
 if not me or not me:GetAttribute('EHHiding') then spot=nil;return nil end
 if spot and spot.Parent and os.clock()-spotAt<1 then return spot end
 spotAt=os.clock();spot=nil
 local r=me.Character and me.Character:FindFirstChild('HumanoidRootPart')
 if r then for _,m in CollectionService:GetTagged('BWHideSpot') do if m:GetAttribute('HideId')==me:GetAttribute('EHHiding') or (m:GetPivot().Position-r.Position).Magnitude<4.5 then if m:FindFirstChild('HideDoor') then spot=m;break end end end end
 return spot
end
M.Door=3.1
function M.KeepOut(p)
 local m=door();if not m then return p end
 local d=m.HideDoor.Position;local out=m:GetPivot().LookVector
 local rel=V(p.X-d.X,0,p.Z-d.Z);local f=rel:Dot(out);local side=(rel-out*f).Magnitude
 if math.abs(p.Y-d.Y)<9 and side<3.4 and f<M.Door and f>-4 then return p+out*(M.Door-f) end
 return p
end
function M.Move(from,step,truth,dt)
 refresh()
 local flat=V(step.X,0,step.Z)
 local p=sweep(from,flat)
 -- held back and the server has gone on: where it is clear between here and there he catches up, where it is not he is simply taken there
 local gap=V(truth.X-p.X,0,truth.Z-p.Z)
 if gap.Magnitude>3.2 and (p-from).Magnitude<flat.Magnitude*.4 then p=V(truth.X,p.Y,truth.Z):Lerp(p,math.exp(-(dt or 1/60)*10)) end
 return M.KeepOut(p)
end
return M
