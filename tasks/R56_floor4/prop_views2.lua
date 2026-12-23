-- R56, Edit datamodel, READ ONLY: one clear view per distinct visible prop kind. Camera stands in the open room, never in a void.
-- Coordinates are authored ones: add 150 to y in Play. FROM/TO pick a slice of the kind list.
local FROM,TO=__A,__B
local L=workspace.BlackwaterAuthoring.Level4
local skip={CeilingPlate=1,WallCollar=1,ClevisStrap=1,Coupling=1,KeycardSpots=1,LiveWires=1}
local kinds,order={},{}
local box={Circulation=1,BreakRoom=1,StoreRoom=1,SupervisorOffice=1,MonitoringRoom=1,LockerRoom=1,CoreRoom=1,ControlRoom=1,ServerRoom=1,WiringRoom=1,RecordsOffice=1,Radios=1,CorridorServices=1,CoreSurrounds=1,LiveWires=1}
local function fold(u) return u:IsA('Folder') or box[u.Name]~=nil end
local function vis(p) return p:IsA('BasePart') and p.Transparency<.9 and p.LocalTransparencyModifier<.9 end
local function bounds(m)
 local mn,mx=Vector3.one*1e9,-Vector3.one*1e9 local n,t,sa,ids,blk=0,0,0,{},0
 local list=m:IsA('BasePart') and {m} or m:GetDescendants()
 for _,p in list do if vis(p) then n+=1
  local c,s=p.CFrame,p.Size local e=Vector3.new(math.abs(c.RightVector.X)*s.X+math.abs(c.UpVector.X)*s.Y+math.abs(c.LookVector.X)*s.Z,math.abs(c.RightVector.Y)*s.X+math.abs(c.UpVector.Y)*s.Y+math.abs(c.LookVector.Y)*s.Z,math.abs(c.RightVector.Z)*s.X+math.abs(c.UpVector.Z)*s.Y+math.abs(c.LookVector.Z)*s.Z)/2
  mn=mn:Min(p.Position-e) mx=mx:Max(p.Position+e)
  if p:IsA('MeshPart') then table.insert(ids,p.MeshId:match('%d+') or '?') if p:FindFirstChildOfClass('SurfaceAppearance') then sa+=1 end else blk+=1 end end end
 return mn,mx,n,ids,sa,blk
end
local n0=0
for _,root in {'Dressing','Dressing_Nov26','Interactables','Ventilation','CeilingDrips','LightingGroups','RoomPipework','Services','MartyF4','Wayfinding_R48','SecurityCameras','CoinSpots'} do
 local R=L:FindFirstChild(root)
 if R then for _,m in R:GetDescendants() do n0+=1 if n0%400==0 then task.wait() end
  local take=false
  if fold(m) then elseif m:IsA('Model') then local up=m.Parent while up~=R and fold(up) do up=up.Parent end take=(up==R) or root=='Interactables' and m.Parent.Parent==R
  elseif m:IsA('BasePart') and vis(m) then local up=m.Parent while up~=R and fold(up) do up=up.Parent end take=(up==R) end
  if take then local k=root:sub(1,4)..'.'..(m.Name:gsub('[_ ]?%d+$',''):gsub('%d+$',''))
   if not skip[m.Name] then if not kinds[k] then kinds[k]={} table.insert(order,k) end table.insert(kinds[k],m) end end
 end end
end
if FROM==0 then return tostring(#order) end
local base=RaycastParams.new() base.FilterType=Enum.RaycastFilterType.Exclude
local function ray(o,d,ex) -- first VISIBLE thing
 local f=table.clone(ex) for _=1,14 do base.FilterDescendantsInstances=f local h=workspace:Raycast(o,d,base) if not h then return nil end if h.Instance.Transparency<.9 then return h end table.insert(f,h.Instance) end return nil end
local out={}
for i=FROM,math.min(TO,#order) do local k=order[i] local best
 for j,m in kinds[k] do if j>5 then break end
  local mn,mx,n,ids,sa,blk=bounds(m)
  if n>0 then local c,s=(mn+mx)/2,mx-mn local big=math.max(s.X,s.Y,s.Z) local d=math.clamp(big*1.05+1.1,1.5,15)
   local ex={m}
   local floorH=workspace.Terrain
   for a=0,15 do for _,el in {.12,.4,-.25,-.7} do
    local ang=a*math.pi/8 local dir=Vector3.new(math.cos(ang),el,math.sin(ang)).Unit
    for _,dk in {1,.72,.5} do local dd=math.max(d*dk,1.4) local cam=c+dir*dd
     if cam.Y>-129.2 and cam.Y<-113 then
      local seen=0 for _,q in {Vector3.zero,Vector3.new(s.X*.35,0,s.Z*.35),Vector3.new(-s.X*.35,0,-s.Z*.35),Vector3.new(0,s.Y*.4,0),Vector3.new(0,-s.Y*.4,0)} do
       local t=c+q-cam local h=ray(cam,t,ex) if not h or h.Distance>=t.Magnitude-.12 then seen+=1 end end
      -- inside the room: something above and below, nothing touching the lens
      if seen>=3 then
       local dn=ray(cam,Vector3.new(0,-18,0),ex) local up=ray(cam,Vector3.new(0,18,0),ex)
       local tight=false for _,w in {Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis} do if ray(cam,w*.6,{}) then tight=true end end
       if dn and up and not tight then
        local wide=(s.X>=s.Z) and math.abs(dir.Z) or math.abs(dir.X)
        local score=seen+dk*1.2+wide*.8-(el<0 and c.Y<-118 and 1 or 0)-(el==.4 and .1 or 0)
        if not best or score>best.score then best={score=score,m=m,cam=cam,at=c,s=s,n=n,ids=ids,sa=sa,blk=blk,seen=seen} end end end
     end end end end end end
 task.wait()
 local paths={} for j,m in kinds[k] do if j<=20 then table.insert(paths,(m:GetFullName():gsub('^.-Level4%.',''))) end end
 if best then local b=best table.insert(out,{id=k,cam={b.cam.X,b.cam.Y+150,b.cam.Z},at={b.at.X,b.at.Y+150,b.at.Z},path=(b.m:GetFullName():gsub('^.-Level4%.','')),size=string.format('%.1fx%.1fx%.1f',b.s.X,b.s.Y,b.s.Z),n=#kinds[k],parts=b.n,blk=b.blk,sa=b.sa,seen=b.seen,mesh=b.ids,paths=paths})
 else local _,_,n,ids=bounds(kinds[k][1]) table.insert(out,{id=k,none=true,n=#kinds[k],vis=n,mesh=ids,paths=paths}) end
end
return game:GetService('HttpService'):JSONEncode(out)
