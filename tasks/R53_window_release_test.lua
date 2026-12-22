--!strict
-- texlua tasks/R53_window_release_test.lua <scratch Level3Windows.luau>
-- Run only against a trusted local source copy. This is a Lua mock, not a Studio test.
local stream=assert(io.open(assert(arg[1]),'r'))
local src=stream:read('*a');stream:close()
local now,remove,remote=200
local players={GetPlayers=function() return {} end,PlayerRemoving={Connect=function(_,fn) remove=fn;return {} end}}
local event={OnServerEvent={Connect=function(_,fn) remote=fn;return {} end}}
local network={FindFirstChild=function() return event end}
local game={GetService=function() return players end,ReplicatedStorage={Game={FindFirstChild=function() return network end}}}
local function noop() end
local target={Position=0,GetAttribute=noop,SetAttribute=noop}
local refs={Find=function() return target end}
src=src:gsub('local Refs=require[^\n]+','local Refs=MockRefs'):gsub('self%._serial%+=1','self._serial=self._serial+1')
src=src:gsub(' in self%._locks do',' in pairs(self._locks) do'):gsub(' in Players:GetPlayers%(%)do',' in ipairs(Players:GetPlayers()) do')
local env=setmetatable({game=game,MockRefs=refs,os={clock=function()return now end},warn=error,
 typeof=function(p)return type(p)=='table' and p.kind or type(p) end},{__index=_G})
local W=assert(load(src,'Level3Windows','t',env))()
local function player()
 local p={kind='Instance',Parent=true,EHLifeState='Alive',distance=2,opens=0}
 local pos=setmetatable({},{__sub=function() return {Magnitude=p.distance} end})
 p.Character={FindFirstChild=function() return {Position=pos} end}
 function p:IsA(n)return n=='Player' end
 function p:GetAttribute(k)return self[k] end
 function p:SetAttribute(k,v)
  if self[k]==v then return end
  self[k]=v
  if k=='EHL3Task' then self.visible=v~=nil;if v then self.opens=self.opens+1 end end
 end
 function p:GetAttributeChangedSignal(k)
  assert(k=='EHLifeState')
  return {Connect=function(_,cb)
   local c={on=true,cb=cb,Disconnect=function(self)self.on=false end}
   self.listener=c;return c
  end}
 end
 return p
end
for _,id in ipairs({'Dose','Scope'}) do
 local w,a,b,f,clean,correct
 local function reset()
  now=now+300;clean={};a=player();b=player()
  local n=0
  f={_state='Active',_stage=W.Jobs[id].stage,Model={SetAttribute=noop},_Now=function()return now end,
   _Publish=noop,_Noise=noop,_Toast=function(self)self.toasted=true end,InCut=function()return false end,
   _scope={Add=function(_,v)if type(v)=='function' then table.insert(clean,v) end end},
   _rng={NextInteger=function(_,lo) n=n+1;return lo+n%3 end}}
  f._context={IsSuspended=function()return f.paused end,RegisterInteraction=noop}
  w=W.new(f);w:Prepare(f._context);correct=id=='Dose' and w._dose or w._scope
  assert(w:Open(a,id) and a.visible);assert(not w:Open(b,id))
 end
 local function done(p,answer)
  assert(p.visible);p.visible=false -- client closes without Cancel
  remote(p,'Done',id,p.EHL3TaskSerial,answer)
 end
 for _,reason in ipairs({'early','distance','wrong','suspended'}) do
  reset()
  if reason~='early' then now=now+1 end
  if reason=='distance' then a.distance=19 end
  f.paused=reason=='suspended'
  done(a,reason=='wrong' and -1 or correct)
  assert(not w:Passed(id) and not w._locks[id] and not a.EHL3Task,id..' stuck after '..reason)
  assert((not not f.toasted)==(reason=='wrong'))
  f.paused=false;a.distance=2
  assert(w:Open(a,id) and a.visible and a.opens==2)
  now=now+1;done(a,correct);assert(w:Passed(id) and not a.listener.on)
 end
 for _,reason in ipairs({'timeout','walk','downed','delayed'}) do
  reset();local old=a.listener;local serial=a.EHL3TaskSerial
  a.distance=20;now=now+119;assert(not w:Open(b,id))
  if reason=='timeout' then now=now+1
  elseif reason=='walk' then a.distance=20.01
  else a.EHLifeState='Downed';if reason=='downed' then old.cb() end;assert(not w:Open(a,id)) end
  assert(w:Open(b,id) and not old.on and not a.EHL3Task)
  old.cb();now=now+1
  w:_OnTask(a,'Done',id,serial,correct);w:_OnTask(a,'Cancel',id,serial)
  assert(w._locks[id].player==b and not w:Passed(id));done(b,correct);assert(w:Passed(id))
 end
 for _,reason in ipairs({'exit','stage','cleanup','cancel','dead','rapid'}) do
  reset()
  if reason=='exit' then remove(a)
  elseif reason=='stage' then f._stage='Other';w:Enable(noop,true)
  elseif reason=='cleanup' then for _,cb in ipairs(clean) do cb() end
  elseif reason=='dead' then a.EHLifeState='Dead';now=now+1;done(a,correct)
  elseif reason=='rapid' then remote(a,'Cancel',id,a.EHL3TaskSerial-1);done(a,correct)
  else w:_OnTask(a,'Cancel',id,a.EHL3TaskSerial-1);assert(a.visible);w:_OnTask(a,'Cancel',id,a.EHL3TaskSerial) end
  assert(not a.listener.on and not a.EHL3Task and not w._locks[id] and not w:Passed(id),reason)
 end
 reset();local old=a.listener;a.EHLifeState='Downed';old.cb();a.EHLifeState='Alive'
 assert(w:Open(a,id));old.cb();assert(a.visible and a.listener.on)
 print(id..' passed 15 scenarios')
end
