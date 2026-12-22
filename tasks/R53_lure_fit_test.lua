--!strict
-- Offline test only. texlua tasks/R53_lure_fit_test.lua
local f=assert(io.open('tasks/R53_lure_fit.luau'))
local src=f:read('*a');f:close()
src=src:gsub(': %b{}',''):gsub(': any',''):gsub(': CFrame',''):gsub(': Vector3','')
src=src:gsub(': number','')
local Vector3={}
local mt={}
function Vector3.new(x,y,z)return setmetatable({X=x,Y=y,Z=z},mt)end
mt.__add=function(a,b)return Vector3.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
mt.__mul=function(a,k)return Vector3.new(a.X*k,a.Y*k,a.Z*k)end
mt.__index={Cross=function(a,b)return Vector3.new(b.Z,0,-b.X)end}
Vector3.zero=Vector3.new(0,0,0)
local items={}
local level={GetDescendants=function()return items end}
local props={FindFirstChild=function()return level end}
local workspace={FindFirstChild=function()return props end}
local running=false
local service={IsRunning=function()return running end,JSONEncode=function(_,result)return result end}
local game={PlaceId=96605018559143,PlaceVersion=123,GetService=function()return service end}
local function run()
 return assert(load(src,'probe','t',setmetatable({game=game,RaycastParams={new=function()return {}end},Enum={RaycastFilterType={Exclude=1}},workspace=workspace,typeof=type,Vector3=Vector3,math=setmetatable({round=function(x)return math.floor(x+.5)end},{__index=math})},{__index=_G})))()
end
local function make(name,class,ref,parent,x)
 local frame={GetComponents=function()return x,0,0,1,0,0,0,1,0,0,0,1 end,
 PointToObjectSpace=function(_,v)return {X=v.X-x,Y=0,Z=0}end}
 local size=setmetatable({X=1,Y=2,Z=3},{__mul=function(v,n)return {X=v.X*n,Y=v.Y*n,Z=v.Z*n}end})
 local o={CanCollide=true,CanQuery=true,Transparency=0,Name=name,ClassName=class,Position={X=x},Parent=parent,Size=size,CFrame=frame,WorldCFrame=frame,
 GetFullName=function()return name end,GetPivot=function()return frame end,Material={Name='Metal'},
 Color={ToHex=function()return '333333' end},Face={Name='Front'},Range=17,Shadows=true,
 GetAttribute=function(_,k)if k=='Ref' then return ref end end,
 IsA=function(_,kind)return kind==class or (kind=='Light' and class=='SpotLight') or (kind=='PVInstance' and (class=='BasePart' or class=='Model')) end,
 FindFirstAncestorOfClass=function()if parent~=level then return parent end end,
 FindFirstAncestorWhichIsA=function()return parent end}
 items[#items+1]=o
 return o
end
local skid=make('skid','Model','DosingSkid',level,0)
local lamp=make('bulb','BasePart','DosingLure1',level,0)
make('spot','SpotLight',nil,lamp,0)
local blocker=make('panel','BasePart','DosePump',skid,2)
make('remote skid detail','BasePart',nil,skid,45)
make('DosingLampSwitch','BasePart',nil,level,3)
make('SumpLure','BasePart','Wrong',level,1)
local spare=make('spare','BasePart','DosingLure1',level,0)
make('gland','Attachment',nil,lamp,0)
make('plate','SurfaceGui',nil,lamp,0)
make('far','BasePart',nil,level,60)
local rotated=make('rotated','BasePart',nil,level,7.25)
rotated.CFrame.PointToObjectSpace=function(_,v)return {X=v.Z or 0,Y=0,Z=7.25-v.X}end
rotated.CFrame.GetComponents=function()return 7.25,0,0,0,0,1,0,1,0,-1,0,0 end
local calls=0
blocker.Transparency=.95
blocker.CanCollide=false
local limit=false
function workspace:Raycast(p,d,params)
 calls=calls+1
 if d.X==-6 then
 assert(p.X==5)
 if not params or limit then return {Instance=blocker,Distance=1,Normal=Vector3.new(1,0,0)} end
 assert(params.FilterType==1 and params.FilterDescendantsInstances[1]==blocker)
 return {Instance=lamp,Distance=2.123456,Normal=Vector3.new(1,0,0)} end
end
local r=run()
assert(calls==5445 and #r.grids==4 and r.grids[1].runs[1][1]==1089 and r.grids[1].runs[1][3]==2.12346)
assert(r.parts[7].frame[6]==1 and r.labels[1].owner==r.parts[1].id)
assert(#r.refs.DosingLure1==2 and #r.refs.SumpLure==0 and r.refs.DosingLampSwitch[1].legacy)
assert(r.expected.parts==7 and r.parts[2].model=='skid' and r.parts[2].frame[1]==2)
assert(#r.lights==1 and r.lights[1].range==17 and r.lights[1].owner==r.parts[1].id)
assert(r.labels[1].size[3]==3 and #r.attachments==1)
assert(r.grids[1].skipped[1].rays==1089 and not r.grids[1].skipped[1].collide)
if arg[1]=='json' then
 spare.GetAttribute=function()return 'SumpLure' end
 for _,key in ipairs({'DosingLure2','HatchLure','SumpLampSwitch','HatchLampSwitch'})do
  make(key,'BasePart',key,level,1)
 end
 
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
 
 print(encode(run()))
 return
end
limit=true
local blocked=run().grids[1]
assert(blocked.blocked==1089 and blocked.runs[1][2]==-2)
running=true;assert(not pcall(run));running=false
game.PlaceId=1;assert(not pcall(run))
print('PASS actual capture with mock instances, duplicate, missing, legacy, parent, bounds, lights, labels, attachment, Edit guards')
