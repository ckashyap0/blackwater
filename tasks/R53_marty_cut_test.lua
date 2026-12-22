--!strict
-- texlua tasks/R53_marty_cut_test.lua <trusted scratch MartyF3.luau> [case]
local f=assert(io.open(assert(arg[1]),'r'))
local src=f:read('*a');f:close()
-- Mechanical Luau syntax conversion only. Keep every method in the module.
src=src:gsub('([%w_%.]+)([+%-])=', '%1=%1%2')
src=src:gsub('for ([%w_,]+) in (.-) do', 'for %1 in pairs(%2) do')
local n
src,n=src:gsub('then continue end','then goto nextPlayer end');assert(n==4)
src,n=src:gsub('  end\n end\n return out\nend\nlocal rp=', '  end\n  ::nextPlayer::\n end\n return out\nend\nlocal rp=')
assert(n==1,'crew loop changed')
local clock=100
local function noop() end
local v={}
local function vec(x,y,z)return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},v)end
v.__add=function(a,b)return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
v.__sub=function(a,b)return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
local zero=vec(0,0,0)
local events={}
local net={FindFirstChild=function(_,name)
 local signal={Connect=function(_,cb)events[name]=cb;return {} end}
 return {OnServerEvent=signal}
end}
local env=setmetatable({os={clock=function()return clock end},workspace={GetServerTimeNow=function()return clock+1000 end},
 game={GetService=function()return {}end,ReplicatedStorage={Game={FindFirstChild=function()return net end}}},
 RaycastParams={new=function()return {}end},Enum={RaycastFilterType={Exclude=1}},
 Vector3={new=vec,zero=zero},math=setmetatable({clamp=function(x,a,b)return math.min(b,math.max(a,x)) end,
 atan2=math.atan},{__index=math})},{__index=_G})
local M=assert(load(src,'MartyF3','t',env))()
local function new()
 clock=100
 local model={FindFirstChild=noop,SetAttribute=function(self,k,val)self[k]=val end,
  GetAttributeChangedSignal=function()return {Connect=noop}end}
 local floor={Model=model,_scope={Add=noop},InCut=function(self)return self.cut end}
 local m=M.new(floor)
 m:Prepare({IsSuspended=function()return floor.suspended end})
 m:Activate();m.stage='Filter4';m.pos=zero
 m._Crew=function(self)return self.visible and {{p={},pos=vec(60,3,0),head=vec(60,5,0)}} or {} end
 m._MoveTo=noop;m._SearchQueue=function()return {vec(20,0,0)} end
 m._Sees=function()return true end;m._Seen=noop;m._Clear=function()return true end
 m._Graced=function()return false end
 m._Kill=function(self)self.kills=(self.kills or 0)+1 end
 return m
end
local function advance(m,seconds)
 clock=clock+seconds;m:Step(.2)
end
local function cut(m,seconds)
 m.floor.cut=true;m:Step(.2);advance(m,seconds)
 m.floor.cut=false;m:Step(.2)
end
local function tele(m)
 m._dropSpot=zero;m.hunts=1;m:_Enter('Telegraph')
end
local function touch()
 events.MartyF3Touch({GetAttribute=noop,Character={FindFirstChild=function()return {Position=vec(4.2,3,0)}end}})
end
local function warning(age)
 local m=new();tele(m);advance(m,age)
 local stamp=m.model.MF3TeleAt
 cut(m,5)
 assert(m.state=='Telegraph' and m.model.MF3TeleAt>stamp,'warning lost')
 assert(m.hunts==1 and m._dropSpot==zero)
 stamp=m.model.MF3TeleAt
 advance(m,3.99);assert(m.state=='Telegraph' and m.model.MF3TeleAt==stamp)
 advance(m,.02);assert(m.state=='Drop')
end
local tests={
 fade=function()
  local m=new();tele(m);local stamp=m.model.MF3TeleAt
  m.floor._cutUntil=clock+5
  m.floor.cut=true;m:Step(.2);m.floor.cut=false
  advance(m,5.49);assert(m.model.MF3TeleAt==stamp,'warning during fade')
  advance(m,.02);assert(m.model.MF3TeleAt>stamp and m.state=='Telegraph')
 end,
 spawn=function()
  local m=new();m._Graced=nil
  local p={GetAttribute=function()return 'Alive' end,Character={FindFirstChild=function()return {Position=zero} end}}
  assert(m:_Graced(p));advance(m,18);cut(m,5)
  assert(m:_Graced(p),'spawn grace consumed')
  advance(m,2.01);assert(not m:_Graced(p))
  cut(m,3);assert(not m:_Graced(p))
 end,
 early=function()warning(.2)end,
 late=function()warning(3.9)end,
 grace=function()
  local m=new();tele(m);advance(m,4);advance(m,.3);cut(m,6);advance(m,.8)
  assert(m.state=='Hunt');touch();assert(not m.kills,'lost grace')
  advance(m,1);touch();assert(m.kills==1)
 end,
 touch=function()
  local m=new();m.huntStart=clock-3;m:_Enter('Hunt',{lastAt=clock})
  m.floor.cut=true;touch();assert(not m.kills,'touch during cut');m:Step(.2)
  m.floor.cut=false;clock=clock+1;touch();assert(not m.kills,'touch before resume')
  m:Step(.2);m.floor.suspended=true;clock=clock+1;touch();assert(not m.kills,'touch while suspended')
  m.floor.suspended=false;advance(m,1);touch();assert(m.kills==1)
 end,
 fadeTouch=function()
  local m=new();m.huntStart=clock-3;m:_Enter('Hunt',{lastAt=clock})
  m.floor._cutUntil=clock-.25;touch();assert(not m.kills,'touch during fade')
  advance(m,.6);touch();assert(m.kills==1)
 end,
 hunt=function()
  local m=new();m.huntStart=clock;m:_Enter('Hunt',{lastAt=clock,last=vec(20,0,0)})
  advance(m,2);cut(m,5);advance(m,1.4);assert(m.state=='Hunt')
  advance(m,.2);assert(m.state=='Search')
 end,
 limits=function()
  local m=new();m.huntStart=clock;m.visible=true;m:_Enter('Hunt')
  advance(m,25);cut(m,4);advance(m,29.9);assert(m.state=='Hunt')
  advance(m,.2);assert(m.state=='Search')
  cut(m,3);advance(m,5.8);assert(m.state=='Search')
  advance(m,.2);assert(m.state=='Climb')
 end,
 search=function()
  local m=new();m.huntStart=clock;m:_Enter('Search');m.data.giveUp=clock+2
  cut(m,5);advance(m,1.9);assert(m.state=='Search')
  advance(m,.2);assert(m.state=='Climb')
 end,
 unchanged=function()
  local m=new();tele(m);advance(m,3.99);assert(m.state=='Telegraph')
  advance(m,.02);assert(m.state=='Drop');advance(m,.91);assert(m.state=='Hunt')
  touch();assert(not m.kills);advance(m,1.1);touch();assert(m.kills==1)
 end,
}
if arg[2] then tests[arg[2]]();print(arg[2]..' passed')
else for name,test in pairs(tests) do test();print(name..' passed') end end
