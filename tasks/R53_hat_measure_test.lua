--!strict
-- texlua tasks/R53_hat_measure_test.lua. Run the actual probe with type annotations stripped.
local f=assert(io.open('tasks/R53_hat_measure.luau'))
local src=f:read('*a');f:close()
for _,kind in ipairs({'Instance%??','boolean','string','any','CFrame','Vector3'})do src=src:gsub(': '..kind,'') end
local function vec(x,y,z)
 return setmetatable({X=x,Y=y,Z=z},{__mul=function(a,b)return vec(a.X*b,a.Y*b,a.Z*b)end})
end
local function node(name,parent,part,x,y,z)
 x,y,z=x or 0,y or 4,z or 0
 local t={Name=name,ClassName=part and 'Part' or 'Model',children={},Size={X=1,Y=2,Z=3}}
 t.Position=vec(x,y,z)
 t.Transparency=0;t.CanCollide=true;t.CanQuery=true
 t.Color={R=.9,G=.8,B=.7};t.Material={Name='Metal'};t.MaterialVariant='Rust';t.Reflectance=.1
 t.CFrame={ZVector=vec(1,0,0),LookVector=vec(-1,0,0),GetComponents=function()return x,y,z,0,0,1,0,1,0,-1,0,0 end}
 function t:GetChildren()return self.children end
 function t:GetDescendants()
  local all={}
  for _,kid in ipairs(self.children)do
   all[#all+1]=kid
   for _,d in ipairs(kid:GetDescendants())do all[#all+1]=d end
  end
  return all
 end
 function t:GetFullName()return parent and parent:GetFullName()..'.'..name or name end
 function t:GetPivot()return self.CFrame end
 function t:GetBoundingBox()return self.CFrame,self.Size end
 function t:GetAttribute()return .35 end
 function t:FindFirstChildOfClass()return nil end
 function t:IsA(k)return (part and k=='BasePart') or (not part and k=='Model')end
 if parent then table.insert(parent.children,t) end
 return t
end
local root=node('Workspace')
local rail=root
for _,n in ipairs({'BlackwaterAuthoring','Level3','17_Anomalies','B','HatRail'})do rail=node(n,rail) end
local hook
for i=1,5 do
 local z=(i-3)*1.24
 hook=node('Hook'..i,rail,false,0,4,z)
 node('Pin',node('Joint',hook),true,0,4,z)
 local hat=node('Hat'..i,rail,false,-.4,3.5,z)
 for k=1,4 do
  node('Bracket'..k,hook,true,0,4,z)
  if k<4 then node('Shell'..k,hat,true,-.4,3.5,z) end
 end
 node('Wet'..i,rail,true,-.4,.02,z)
end
for k=1,3 do node('Board'..k,rail,true) end
function root:Raycast(o,d,p)
 assert(p.FilterDescendantsInstances[1]==rail and p.FilterType=='Exclude')
 if math.abs(d.Z)==3 then
  assert(o.X==0 and o.Y==4 and o.Z==2.48)
  local blocker=node('Invisible',nil,true)
  blocker.Transparency=.95;blocker.CanCollide=false
  return {Instance=blocker,Distance=1,Normal=vec(0,0,-d.Z/3),Position=vec(0,4,o.Z+d.Z/3)}
 end
 if d.X==-3 then return nil end
 if d.X==3 then
  assert(o.X==0 and o.Y==4)
  return {Instance=node('Wall',nil,true),Distance=.164167,Normal=vec(-1,0,0),Position=vec(.164167,4,o.Z)}
 end
 assert(d.Y==-30 and o.X==-.4 and math.abs(o.Y-2.45)<.00001)
 return {Instance=node('Floor',nil,true),Distance=o.Y,Normal=vec(0,1,0),Position=vec(o.X,0,o.Z)}
end
local play=false
local service={IsRunning=function()return play end,JSONEncode=function(_,x)return x end}
local game={PlaceId=96605018559143,PlaceVersion=42,GetService=function()return service end}
local function run()
 return assert(load(src,'hat capture','t',setmetatable({workspace=root,game=game,Vector3={new=vec},RaycastParams={new=function()return {}end},Enum={RaycastFilterType={Exclude="Exclude"}}},{__index=_G})))()
end
local result=run()
assert(result.count==48 and #result.slots==5 and result.slots[5].pin.path:match('Hook5.Joint.Pin'))
assert(result.slots[3].wet.wetTransparency==.35 and #result.rail.pivot==12)
assert(result.slots[1].forward.status=='unproven')
if arg[1]=='json' then
 local function encode(v)
  if type(v)=='string' then return string.format('%q',v) end
  if type(v)~='table' then return tostring(v) end
  local items={}
  if #v>0 then
   for i,x in ipairs(v) do items[i]=encode(x) end
   return '['..table.concat(items,',')..']'
  end
  for k,x in pairs(v) do items[#items+1]=encode(k)..':'..encode(x) end
  return '{'..table.concat(items,',')..'}'
 end
 print(encode(result))
 return
end
for _,slot in ipairs(result.slots) do
 assert(slot.pinPositiveZ.path=='Wall' and slot.pinNegativeZ.status=='unproven')
 for _,ray in ipairs({slot.floor,slot.backward,slot.pinPositiveZ}) do
  assert(ray.transparency==0 and ray.query and ray.collide)
 end
end
local pin=hook.children[1].children[1]
pin.CFrame={ZVector=vec(0,0,1),GetComponents=function()return 0,4,2.48,1,0,0,0,1,0,0,0,1 end}
local slot=run().slots[5]
assert(slot.backward.path=='Wall' and slot.forward.status=='unproven')
assert(slot.pinPositiveZ.normal[3]==-1 and slot.pinNegativeZ.normal[3]==1)
assert(slot.pinPositiveZ.transparency==.95 and slot.pinPositiveZ.collide==false and slot.pinPositiveZ.query)
print('PASS independent pin axes, transparent hit and collision flags')
play=true;assert(not pcall(run));play=false
game.PlaceId=1;assert(not pcall(run));game.PlaceId=96605018559143
node('Pin',hook,true);assert(not pcall(run));table.remove(hook.children)
node('Hat1',rail,true);assert(not pcall(run));table.remove(rail.children)
table.remove(rail.children,1);assert(not pcall(run))
print('PASS nested pins, five slots, pivots, wet attributes, missing, duplicate, Game and Edit guards')


