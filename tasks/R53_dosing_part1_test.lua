--!strict
-- texlua tasks/R53_dosing_part1_test.lua <scratch places/game/src>
local function read(path)
 local file=assert(io.open(arg[1]..'/'..path..'.luau'))
 local s=file:read('*a'):gsub('\r','')
 file:close()
 return s
end
local function slice(s,a,b)
 local i=assert(s:find(a,1,true),a)
 local j=assert(s:find(b,i+#a,true),b)
 return s:sub(i,j-1)
end
local server='ServerScriptService/GameServer/'
local src=read(server..'Floors/Level3Floor')
local win=read(server..'Floors/Level3Windows')
local cfg=read('ReplicatedStorage/Game/Shared/Config/Level3')
local service=read(server..'Services/InteractionService')
local Config={Light={},Text={}}
for _,k in ipairs({'DosingWakeDelay','DosingShowSeconds','Cover'}) do
 Config.Light[k]=assert(tonumber(cfg:match('%f[%w]'..k..'=([%d.]+)')))
end
for _,k in ipairs({'Dosing','DosingFilm','DosingGo','DosingWatch'})do
 Config.Text[k]=assert(cfg:match(k.."='([^']+)'"))
end
assert(Config.Text.DosingFilm:find('by the door'))
local env=setmetatable({Config=Config,Floor={},TAPS={},STAGES={'Dosing'},NEED=3,
 W={Text={Dose='Dose'}},Ref=function(m,k)return m[k] end,
 rootOf=function(p)return p end,
 at=function(stage)return stage=='Dosing' end},{__index=_G})
local function execute(s)
 s=s:gsub('in TAPS do','in ipairs(TAPS) do'):gsub('in self._water._reaches do','in ipairs(self._water._reaches) do')
 s=s:gsub('in self:_Crew%(%)do','in ipairs(self:_Crew()) do'):gsub('in self._locks do','in pairs(self._locks) do')
 return assert(load(s,'scratch','t',env))()
end
execute(slice(src,'function Floor:_Publish()', '-- the bypass key and header'):gsub('%-+$',''))
execute(slice(src,'function Floor:_ReachIn','-- (R45b) Filter 4:'))
execute(src:match('function Floor:_LureOut.-\nend'))
execute(slice(win,'function W:Passed','function W:Check'))
execute(slice(win,'function W:Objective','function W:Prepare'))
local switch=execute('return function(self) return '..slice(src,"job('BW3DosingLamp'",'\n  function()\n'):match("(function%(%)return at.-end),")..' end')
local gate=execute('return function(self) return '..slice(src,"stepJob('BW3DosingValve'",'-- 1b (R45)'):match("(function%(%)\n   if not at.-end)%)")..' end')
local function attrs(t)
 function t:GetAttribute(k)return self[k] end
 function t:SetAttribute(k,v)self[k]=v end
 return t
end
local function fixture(mode)
 local m=attrs({DosingValve={},DosingLure1=attrs({Position=0,Ref='DosingLure1'}),DosingLure2=attrs({})})
 local r={folder=attrs({Zone='Dosing',Asleep=true}),id=1}
 local water={_reaches={r},count=0}
 function water:Wake()self.count=self.count+1;r.folder.Asleep=nil end
 function water:Covers()return self.covered==true end
 function water:SetRest()end
 if mode=='noFilm' then water._reaches={} end
 if mode=='noLamp' then m.DosingLure1=nil end
 local on={}
 local f=setmetatable({_bedIdx=1,_state='Active',_stage='Dosing',_water=water,Model=m,time=0,
 _context={SetInteractionEnabled=function(k,v)on[k]=v end}},{__index=env.Floor})
 f._windows=setmetatable({_hasDose=mode~='noDose',_passed={},floor=f,_locks={}},{__index=env.W})
 function f:_Now()return self.time end
 function f:_KeyState()return '' end
 function f:_StageIndex()return 1 end
 local function player(dist)
  return {Position=setmetatable({},{__sub=function()return {Magnitude=dist}end})}
 end
 function f:_Crew()return {player(40),player(20)} end
 function f:set()
  self._windows._passed.Dose=true;m.WinDoseAt=self.time;self:_Publish()
 end
 function f:tick(t)
  self.time=t;self:_DosingStep()
  if self._state=='Active' then
   assert(on.BW3DosingLamp==switch(self)())
   assert(on.BW3DosingValve==gate(self)())
  end
 end
 f:_Publish()
 return f,m,on,water
end
for _,mode in ipairs({'event','timeout'}) do
 local f,m,on,water=fixture()
 for i=1,300 do f:tick(i/10);assert(water.count==0 and m.TaskTarget=='DosePump') end
 f:set();f:tick(30.99);assert(water.count==0 and on.BW3DosingValve)
 f:tick(31);assert(water.count==1 and m.DosingWokeAt==31)
 for i=1,8 do
  water.covered=i%2==1;f:tick(33+i*.1)
  assert(m.TaskTarget=='' and m.TaskText==Config.Text.DosingWatch and not on.BW3DosingLamp and on.BW3DosingValve==(not water.covered))
 end
 if mode=='event' then
  f.time=41;f:_LureOut(m.DosingLure1)
 else
  f:tick(45.99);assert(not on.BW3DosingLamp);f:tick(46)
 end
 assert(m.TaskTarget=='DosingLampSwitch' and on.BW3DosingLamp and switch(f)())
 local crew=f:_Crew()
 local function press(who)
  if not switch(f)(who) then return false end
  m.DosingLure2.Lit=true;f:_Publish();return true
 end
 assert(press(crew[1]) and not press(crew[2]))
 water.covered=true;f:tick(46.5)
 assert(m.DosingLure2.Lit and not on.BW3DosingValve and not gate(f)())
 water.covered=false;f:tick(47)
 assert(m.TaskTarget=='DosingValve' and on.BW3DosingValve and not on.BW3DosingLamp and water.count==1)
 m.DosingLure2.Ref='DosingLure2'
 m.DosingLure2.Lit=false
 f:_LureOut(m.DosingLure2)
 local function checkValve(dry)
  assert(on.BW3DosingValve==dry and gate(f)()==dry)
  assert(m.TaskTarget=='DosingLampSwitch' and m.TaskText==Config.Text.DosingFilm and on.BW3DosingLamp)
 end
 checkValve(true)
 water.covered=true;f:tick(48);checkValve(false)
 water.covered=false;f:tick(49);checkValve(true)
 print('PASS',mode,'lit but covered, clear at lamp expiry, return and torch diversion')
end
local f,m,on,water=fixture('noDose')
f:tick(0);assert(water.count==1 and m.DosingWokeAt==0)
for _,mode in ipairs({'noLamp','noFilm'}) do
 f,m,on,water=fixture(mode);f:tick(0);assert(not on.BW3DosingLamp)
 f:set();f:tick(0);assert(on.BW3DosingLamp and water.count==0)
end
for _,t in ipairs({.5,2})do
 f,m,on,water=fixture();f:set();f:tick(t)
 f._state='Stopped';local before=m.TaskRevision;f:tick(60);f:_LureOut(m.DosingLure1)
 assert(before==m.TaskRevision and water.count==(t<1 and 0 or 1))
end
print('PASS delay, event, timeout, flicker, prompt gates, two crew, doorway, missing props, removal')
local turns,settle,red=cfg:match('Dosing={Turns=(%d+),Settle=([%d.]+),RedAt=([%d.]+)')
local hold=cfg:match('Holds={.-,Step=([%d.]+)')+service:match('Service.HoldBonus = ([%d.]+)')-service:match('local RELEASE_GRACE = ([%d.]+)')
local earliest=turns*hold+(turns-1)*settle*(1-red)
f,m,on,water=fixture();f:set();f:tick(1);f:tick(2.8);assert(gate(f)())
water.covered=true;f:tick(2.81);assert(not gate(f)() and earliest>2.81)
print(string.format('Default scale, full release grace, no travel: %.2fs vs assumed cover 2.8s',earliest))
