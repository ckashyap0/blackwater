--!strict
-- texlua tasks/R53_window_lifecycle_test.lua <trusted scratch Game src directory>
local base=assert(arg[1])
local function read(file)
 local f=assert(io.open(base..'/'..file,'r'))
 local s=f:read('*a');f:close();return s
end
local function signal()
 local slots={}
 local s={}
 function s:Connect(fn)
  local c={kind='RBXScriptConnection',Connected=true}
  function c:Disconnect() self.Connected=false;slots[self]=nil end
  slots[c]=fn
  return c
 end
 function s:count() local n=0;for _ in pairs(slots) do n=n+1 end;return n end
 function s:fire(...)
  local n=0
  for c,fn in pairs(slots) do if c.Connected then n=n+1;fn(...) end end
  return n
 end
 return s
end
local function noop()end
local now=500
local players={PlayerRemoving=signal()}
function players:GetPlayers() return self.list end
local event={OnServerEvent=signal()}
local network={FindFirstChild=function()return event end}
local game={GetService=function()return players end,ReplicatedStorage={Game={FindFirstChild=function()return network end}}}
local target={GetAttribute=noop,SetAttribute=noop,Position=0}
local env=setmetatable({game=game,MockRefs={Find=function()return target end},
 table=setmetatable({freeze=function(x)return x end},{__index=table}),
 typeof=function(v)return type(v)=='table' and v.kind or type(v) end,
 os={clock=function()return now end},warn=error},{__index=_G})
local Scope=assert(load(read('ReplicatedStorage/Game/Shared/Utilities/CleanupScope.luau'),'CleanupScope','t',env))()
local src=read('ServerScriptService/GameServer/Floors/Level3Windows.luau')
src=src:gsub('local Refs=require[^\n]+','local Refs=MockRefs'):gsub('self%._serial%+=1','self._serial=self._serial+1')
src=src:gsub(' in self%._locks do',' in pairs(self._locks) do'):gsub(' in Players:GetPlayers%(%)do',' in ipairs(Players:GetPlayers()) do')
local W=assert(load(src,'Level3Windows','t',env))()
local function player()
 local p={kind='Instance',Parent=true,EHLifeState='Alive',life=signal()}
 function p:GetAttribute(k)return self[k] end
 function p:SetAttribute(k,v) self[k]=v end
 function p:GetAttributeChangedSignal(k)assert(k=='EHLifeState');return self.life end
 function p:IsA(n)return n=='Player' end
 local pos=setmetatable({},{__sub=function()return {Magnitude=2}end})
 p.Character={FindFirstChild=function()return {Position=pos} end}
 return p
end
local remote=event.OnServerEvent
local function new(id)
 local n=0
 local f={_scope=Scope.new(),_state='Active',_stage=W.Jobs[id].stage,Model={SetAttribute=noop},
  _Now=function()return now end,_Publish=noop,_Noise=noop,InCut=function()return false end,
  _rng={NextInteger=function(_,lo)n=n+1;return lo+n%3 end},
  _context={IsSuspended=function()return false end,RegisterInteraction=noop}}
 local w=W.new(f);w:Prepare(f._context)
 assert(remote:count()==1 and players.PlayerRemoving:count()==1)
 return w,f._scope,id=='Dose' and w._dose or w._scope
end
for _,id in ipairs({'Dose','Scope'}) do
 local a,b=player(),player()
 players.list={a,b}
 local w,s,ans=new(id)
 assert(w:Open(a,id))
 local old=a.EHL3TaskSerial
 players.PlayerRemoving:fire(a);a.Parent=nil;players.list={b}
 assert(not w._locks[id] and a.life:count()==0,'leaving release')
 assert(w:Open(b,id))
 for _,action in ipairs({'Done','Cancel'}) do
  now=now+1;assert(remote:fire(a,action,id,old,ans)==1)
  assert(not w:Passed(id) and w._locks[id].player==b)
 end
 now=now+1;assert(remote:fire(b,'Done',id,b.EHL3TaskSerial,ans)==1 and w:Passed(id))
 s:Destroy()
 w,s,ans=new(id)
 assert(w:Open(b,id));remote:fire(b,'Cancel',id,b.EHL3TaskSerial)
 assert(w:Open(b,id));old=b.EHL3TaskSerial
 s:Destroy();s:Destroy()
 assert(not w._locks[id] and not b.EHL3Task and b.life:count()==0,'teardown release')
 assert(remote:fire(b,'Done',id,old,ans)==0 and players.PlayerRemoving:fire(b)==0 and b.life:fire()==0)
 assert(not w:Passed(id))
 w,s,ans=new(id)
 assert(w:Open(b,id) and old~=b.EHL3TaskSerial)
 for _,action in ipairs({'Done','Cancel'}) do
  now=now+1;assert(remote:fire(b,action,id,old,ans)==1)
  assert(not w:Passed(id) and w._locks[id].player==b)
 end
 now=now+1;assert(remote:fire(b,'Done',id,b.EHL3TaskSerial,ans)==1 and w:Passed(id))
 s:Destroy()
 w,s,ans=new(id);assert(w:Open(b,id));old=b.EHL3TaskSerial
 w.floor._stage='Vent';w:Enable(noop,true)
 assert(not w._locks[id] and not b.EHL3Task and b.life:count()==0,'stage release')
 now=now+1;assert(remote:fire(b,'Done',id,old,ans)==1 and not w:Passed(id))
 s:Destroy()
 print(id..' passed disconnect, teardown, next floor and stage change')
end
-- Use a new player for each job so both first opens would use serial 1 on v2.
for _,id in ipairs({'Dose','Scope'}) do
 if not arg[2] or arg[2]==id then
  local p=player()
  players.list={p}
  local w,s,answer=new(id)
  assert(w:Open(p,id))
  local old=p.EHL3TaskSerial
  s:Destroy()
  w,s,answer=new(id)
  assert(w:Open(p,id))
  local current=p.EHL3TaskSerial
  local finishes=0
  local finish=w._Finish
  w._Finish=function(self,...)
   finishes=finishes+1
   return finish(self,...)
  end
  for _,action in ipairs({'Cancel','Done'}) do
   now=now+1
   assert(remote:fire(p,action,id,old,answer)==1)
   assert(p.EHL3Task==id and w._locks[id] and w._locks[id].serial==current
    and not w:Passed(id) and finishes==0,id..' stale '..action..' changed new window')
  end
  assert(current>old)
  for _=1,2 do
   now=now+1
   assert(remote:fire(p,'Done',id,current,answer)==1)
  end
  assert(w:Passed(id) and finishes==1 and not p.EHL3Task)
  s:Destroy()
  print(id..' repeated-window serial passed')
 end
end
