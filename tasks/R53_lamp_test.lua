--!strict
-- texlua tasks/R53_lamp_test.lua <trusted scratch Game src> [baseline|slow|normal] [filler]
local function read(name)
 local file=assert(io.open(arg[1]..'/'..name,'r'))
 local text=file:read('*a');file:close();return text
end
local function section(source,first,last)
 local start=assert(source:find(first,1,true))
 return source:sub(start,assert(source:find(last,start,true))-1)
end
local a=read('ReplicatedStorage/Game/Shared/Utilities/MartyF3Client.luau')
local b=read('StarterPlayer/StarterPlayerScripts/GameClient/Controllers/FiltrationController.luau')
local lamps=section(a,'local LampsOf','local function telegraph(')
local beds=section(b,'function Controller:_Beds','-- (Dec 11 vfx)')
local config=read('ReplicatedStorage/Game/Shared/Config/Level3.luau'):gsub('%-%-[^\n]*','')
local low=assert(tonumber(config:match('Flicker%s*=%s*{[^}]-Low%s*=%s*([%d.]+)')))
local slow=arg[2]=='slow'
local baseline=arg[2]=='baseline'
local cleanup=not baseline and section(b,'local function clearPowered','function Controller:_Floor()') or ''
local events=''
if not baseline then
 events=section(a,'local function busy(floor)','\nend')..'\nend\n'..
  section(a,'function X.Abort()','function X.Reset()')..
  section(a,'local function guard(fn)','-- A1 breathe'):gsub('%-+$','')..
  section(a,'local function telegraph(','-- (Dec 5 b) SCARE')..
  section(a,'function X.breathe(floor)','-- A2 late'):gsub('%-+$','')..
  section(a,'function M.Start(getFloor','  local ok,err=pcall(frame'):gsub('%s+$','')..'\n'..
  section(a,'  if X.running and busy(floor) and','  if not X.running then local okS')..'\n end)) end\n'
end
local src=lamps..beds..cleanup..events..[[
LampsOf=function()return lights end
]]..(baseline and '' or 'managedLamp=function(l)return binding.powered[l] end\n')..[[
return lampSet,lampK,Controller._Beds,clearLamps,clearPowered,warningSet,telegraph]]
src=src:gsub('for ([%w_,]+) in (.-) do','for %1 in pairs(%2) do')
local clock=0
local function lamp()
 return {Enabled=true,Brightness=10,Parent={Position=setmetatable({},{__sub=function()return {Magnitude=5}end})},
  IsA=function()return true end,GetAttribute=function()return nil end}
end
local h,f,plain=lamp(),lamp(),lamp()
local function shaft(id)
 return {GetAttribute=function()return id end}
end
local sh1,sh2=shaft(1),shaft(2)
f.GetAttribute=function()return 2 end
local hall={l=h,base=10}
local flicker={l=f,base=10,next=1e6}
local power=1
local state
local floor={GetAttribute=function(_,name)
 if name=='HallPower' then return power elseif name=='MF3Pos' then return 0 elseif name=='MF3State' then return state end
end}
local binding={hall={hall},flicker={flicker},powered={[h]=hall,[f]=flicker},beams={{b=sh1,lamp={h},base=1},{b=sh2,lamp={f},base=1}},bulbs={},bubbles={},bedWater={}}
local player={GetAttribute=function(self,k)return self[k] end}
local controller={_player=player}
local threads={}
local due={}
local function resume(co)
 local ok,delay=coroutine.resume(co)
 assert(ok,delay)
 due[co]=clock+(delay or 0)
end
local function spawn(fn)
 local co=coroutine.create(fn)
 threads[#threads+1]=co
 resume(co)
 return co
end

local env=setmetatable({lights={h,f,plain,lamp()},M={},X={Reset=function()end},REALISM=true,
 typeof=function()return 'Vector3' end,rootPart=function()return {Position=0}end,
 take=function()return true end,
 table=setmetatable({find=function(tbl,item)for i,v in ipairs(tbl)do if v==item then return i end end end},{__index=table}),
 atPoint=function()end,sound=function()return {Parent=true,Destroy=function()end} end,
 smooth=function(x)x=math.max(0,math.min(1,x));return x*x*(3-2*x)end,binding=binding,Controller={},player=player,Config={Sounds={},Lighting={Flicker={Low=low}}},
 math=setmetatable({random=function()return .99 end,clamp=function(x,l,r)return math.min(r,math.max(l,x))end},{__index=math}),
 task={spawn=function(fn)envThread=spawn(fn)end,wait=coroutine.yield},
 os={clock=function()return clock end}},{__index=_G})
local set,k,step,clear,unbind,warning,telegraph=assert(load(src,'real lamp helpers','t',env))()
local function frame()
 step(controller,floor,binding)
end
local function check(v,label)
 assert(math.abs(h.Brightness-v)<1e-6,label)
 assert(math.abs(f.Brightness-v)<1e-6,label..' flicker')
end
frame()
local cue=set(floor,0,70)
k(cue,function()return low end)
for i=1,20 do frame();check(10*low,'dip overwritten') end
assert(plain.Brightness==10*low)
for _,shaftLight in ipairs({sh1,sh2}) do
 assert(shaftLight.Brightness>low and shaftLight.Brightness<1,'shaft easing')
end
for i=1,300 do frame() end
assert(math.abs(sh1.Brightness-low)<1e-6 and math.abs(sh2.Brightness-low)<1e-6)
power=0;binding.powerWant=.05 -- isolate sound and spark trigger from the actual power envelope
frame();assert(binding.power<1);check(10*low*binding.power,'blackout')
for i=1,400 do frame() end
check(.5*low,'blackout settled')
k(cue,1);frame();check(.5,'still blacked out');assert(plain.Brightness==10)
power=1
for i=1,1500 do frame() end
check(10,'power restored')
assert(math.abs(sh1.Brightness-1)<1e-6 and math.abs(sh2.Brightness-1)<1e-6)
for _,option in ipairs({'EHReduceMotion','EHReduceFlashing'}) do
 player[option]=true
 clock=0;local randomSet=warning(floor,0,70,4);assert(#randomSet==0)
 for _,t in ipairs({.5,1,2,3,3.5,4}) do
  clock=t;assert(coroutine.resume(envThread));frame()
  check(t==4 and 10 or ((t==.5 or t==3.5) and 5*(1+low) or 10*low),'calm')
 end
 player[option]=false
end
local old=set(floor,0,70);k(old,.45)
local active=set(floor,0,70);k(active,low);k(old,1);frame();assert(h.Brightness<10,'old cue released current owner')
clear();k(active,low);frame();check(10,'clear');assert(plain.Brightness==10)
local disabled=set(floor,0,70);k(disabled,.25)
plain.Enabled=false;k(disabled,.5);assert(plain.Brightness==10)
plain.Enabled=true;clear()
local last=set(floor,0,70);k(last,low);frame();unbind(binding);clear()
assert(h.Brightness==10 and f.Brightness==10 and not hall.dip and not flicker.dip)
print('PASS persistent dip, blackout, restore, both reduced modes, overlap and cleanup')

env.X.List=function()return env.lights end
local current=floor
local render,shutdown
env.RunService={RenderStepped={Connect=function(_,fn)render=fn end}}
env.M.Start(function()return current end,{Add=function(_,fn)if fn then shutdown=fn end end},function(l)return binding.powered[l]end)
render(1/60)
local function advance(t)
 local dt=t-clock
 clock=t
 render(math.max(0,dt))
 for _,co in ipairs(threads) do
  if coroutine.status(co)=='suspended' and t+1e-8>=due[co] then resume(co) end
 end
 frame()
end
for _,mode in ipairs({'normal','EHReduceMotion','EHReduceFlashing'}) do
 player[mode]=true
 clock=0
 telegraph(floor)
 local lowest=10
 for i=1,250 do
  advance(i/60)
  lowest=math.min(lowest,h.Brightness)
  if slow and i==223 then check(10,'steady before drop') end
 end
 assert(math.abs(lowest-10*((slow and mode=='normal') and .35 or low))<1e-6,mode..' '..lowest)
 check(10,'drop ended')
 assert(plain.Brightness==10 and not hall.dip)
 player[mode]=false
end
-- Run the real scare dispatcher after admission, with an isolated ledger.
local dispatch=section(a,'if fn then local isX=','    else FORCED=false end')..' else FORCED=false end'
dispatch=dispatch:gsub('D.marty%+=1','D.marty=D.marty+1'):gsub('D.marty%-=1','D.marty=D.marty-1')
local runScare=assert(load('local floor=...;local id,fn,forced="breathe",X.breathe,false;local NEW,MARTY={},{};'..
 a:match('local ABSTRACT=[^\n]+')..'\n'..dispatch,'real dispatch','t',env))
env.beatDone=function()end
local function breathe()
 runScare(floor)
 assert(env.X.running)
 return threads[#threads]
end
local breath
for _,fps in ipairs({15,30,60,120}) do
clock=0
breath=breathe()
advance(1.8);check(2.2,'breath before power cut')
player.EHCinematic=true;power=0;binding.powerWant=.05
for i=1,2*fps+60 do
 advance(1.8+i/fps)
 assert(h.Brightness<=2.200001 and f.Brightness<=2.200001,'power cut brightened lamps at frame '..i)
end
assert(coroutine.status(breath)=='dead' and not hall.dip,'blackout must stop breath')
for i=1,400 do frame() end
check(.5,'blackout after breath');player.EHCinematic=nil
power=1
for i=1,1500 do frame() end
end
for _,mode in ipairs({'normal','EHReduceMotion','EHReduceFlashing'}) do
 player[mode]=true
 clock=0
 breath=breathe()
 local prev,largest,lowest=10,0,10
 for i=1,960 do
  advance(i/60)
  largest=math.max(largest,math.abs(h.Brightness-prev),math.abs(f.Brightness-prev),math.abs(plain.Brightness-prev))
  lowest=math.min(lowest,h.Brightness)
  prev=h.Brightness
 end
 assert(lowest<2.01 and coroutine.status(breath)=='dead')
 assert((mode=='normal' and largest>7.9) or (mode~='normal' and largest<.21),mode..' step '..largest)
 check(10,'end of breath')
 print(mode,'largest frame change',largest)
 player[mode]=false
end
if not slow then
 env.math.random=function()return math.floor(clock/.5)%2==0 and .01 or .99 end
 clock=0;telegraph(floor)
 local swaps,prev=0,h.Brightness
 for i=1,250 do
  advance(i/60)
  if h.Brightness~=prev then swaps=swaps+1 end
  prev=h.Brightness
 end
 assert(swaps>=4 and math.abs(h.Brightness-10)<1e-6,'random warning '..swaps)
 env.math.random=function()return .99 end
end
clock=0;breath=breathe()
advance(1.8);env.X.Abort();advance(1.9);assert(h.Brightness<4,'abrupt abort')
for i=1,80 do advance(1.9+i/60) end
check(10,'abort')
assert(coroutine.status(breath)=='dead')
local outside=env.lights[4]
outside.Parent.Position=setmetatable({},{__sub=function()return {Magnitude=80}end})
for _,mode in ipairs({'normal','EHReduceMotion','EHReduceFlashing'}) do
 for _,order in ipairs({'abortFirst','warningFirst'}) do
  player[mode]=true
  clock=0;breath=breathe();advance(1.8)
  check(2.2,'handoff begin');assert(math.abs(outside.Brightness-2.2)<1e-6)
  state='Telegraph'
  if order=='abortFirst' then render(0) end
  telegraph(floor)
  local prev,prevOut,peak,inner=2.2,2.2,0,0
  for i=1,250 do
   advance(1.8+i/60)
   local change=math.max(math.abs(h.Brightness-prev),math.abs(outside.Brightness-prevOut))
   if i<=60 or mode~='normal' then peak=math.max(peak,change);inner=math.max(inner,math.abs(h.Brightness-prev)) end
   prev,prevOut=h.Brightness,outside.Brightness
   if i==75 then
    assert(math.abs(outside.Brightness-10)<1e-6)
    check(10*((slow and mode=='normal') and .35 or low),'takeover')
   end
  end
  print('handoff',mode,order,peak,inner)
  assert(peak<=.21 and not env.X.running)
  check(10,'returned')
  player[mode]=false;state=nil
 end
end
clock=0;breath=breathe();advance(1.8);env.X.Abort()
current=nil;render(1/60);frame();check(10,'release on floor removal')
current=floor;render(1/60);advance(2)
clock=0;telegraph(floor);advance(1.4)
assert(h.Brightness<10)
current=nil;render(1/60);frame();check(10,'floor removed')
advance(2);advance(4.1);check(10,'floor stays clear')
assert(plain.Brightness==10 and not hall.dip and not flicker.dip)
print('PASS real telegraph, breathe, shaft links, floor removal. Low',low,arg[2])

if arg[3]=='filler' then
 current=floor;render(1/60)
 local dir='ReplicatedStorage/Game/Shared/'
 local cfg=read(dir..'Config/F3Anomalies.luau'):match('lamp%s*=%s*(%b{})')
 assert(cfg:match('^%{[%w=.,%s]+%}$'))
 env.F={lamp=assert(load('return '..cfg,'lamp config','t',{}))()}
 local beat=section(read(dir..'Utilities/F3Beats/Fillers.luau'),"B[4]={id='lamp'","-- F5 chime"):gsub('%-+$','')
 beat=beat:gsub('in ctx.lights%(%) do','in ipairs(ctx.lights()) do')
 env.B={}
 env.game={ReplicatedStorage={Game={Shared={Utilities={MartyF3Client=env.M}}}}}
 env.require=function(module)return module end
 assert(load(beat,'actual filler','t',env))()
 local pick=h
 local anomaly=read(dir..'Utilities/F3Anomalies.luau')
 local code='local ctx=...;local beats={} local function log()end\n'..
  section(anomaly,'function ctx.guard(fn)','function ctx.track')..
  section(anomaly,'local function finish(ctx)','-- playing a beat'):gsub('%-+$','')..'return abort'
 code=code:gsub('in ctx._tracked do','in ipairs(ctx._tracked) do')
 local claims=0
 local ctx={root=env.rootPart,lights=function()return {pick}end,claim=function()claims=claims+1;return true end,
  lookingAt=function()return true end,rng={NextNumber=function()return .9 end},
  wait=function(s)local t=clock;while clock-t<s do coroutine.yield()end end}
 ctx._tracked={};ctx._restore={};ctx.alive=function()return not ctx._dead end
 local abort=assert(load(code,'F3Anomalies guard and abort','t',env))(ctx)
 local function start()
  clock=0
  pick.Parent.Position=setmetatable({},{__sub=function()return {Magnitude=50}end})
  return spawn(function()assert(env.B[4].run(ctx))end)
 end
 for _,which in ipairs({h,plain}) do
  pick=which
  local co=start()
  for i=1,450 do
   advance(i/60)
   if i==200 then assert(math.abs(pick.Brightness-10*env.F.lamp.To)<.005,'far fade') end
  end
  assert(coroutine.status(co)=='dead' and math.abs(pick.Brightness-10)<1e-6)
 end
 pick=h
 start()
 for i=1,100 do advance(i/60) end
 telegraph(floor)
 for i=101,450 do
  advance(i/60)
  if i==180 then check(10*(slow and .35 or low),'far warning') end
 end
 check(10,'far recovery')
 start()
 for i=1,500 do
  if i==200 then power=0;binding.powerWant=.05 end
  advance(i/60)
  if i>=200 then assert(h.Brightness<2.51,'far cut') end
 end
 check(.5,'far black')
 assert(not hall.dip)
 power=1;for i=1,1500 do frame() end
 local held=set(floor,0,70);k(held,.75)
 local before=claims
 assert(env.B[4].run(ctx)==false and claims==before,'busy claim')
 clear();frame()
 start()
 for i=1,200 do advance(i/60)end
 abort(ctx);frame()
 assert(h.Brightness<2.51 and ctx._dead and ctx._finished)
 for i=201,300 do advance(i/60)end
 check(10,'runner abort')
 pick=plain
 for _,mode in ipairs({'normal','EHReduceMotion','EHReduceFlashing'}) do
  player[mode]=true
  for _,when in ipairs({90,200}) do
   for _,action in ipairs({'warning','abort'}) do
    ctx._dead=false;ctx._finished=false
    local co=start()
    for i=1,when do advance(i/60) end
    local at=plain.Brightness
    assert(at<7)
    if action=='warning' then telegraph(floor) else abort(ctx) end
    assert(math.abs(plain.Brightness-at)<1e-6,'unmanaged takeover jump')
    for i=when+1,when+500 do advance(i/60) end
    assert(coroutine.status(co)=='dead' and math.abs(plain.Brightness-10)<1e-6,'unmanaged restore')
   end
  end
  player[mode]=false
 end
 print('PASS unmanaged warning and abort in fade and hold')
 print('PASS real far lamp fade, unmanaged fade, warning takeover, power cut')
end

current=floor;render(1/60);clock=0;breath=breathe();advance(1.8);env.X.Abort()
shutdown();frame();check(10,'shutdown during release')
