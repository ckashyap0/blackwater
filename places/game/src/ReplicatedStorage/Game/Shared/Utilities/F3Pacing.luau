-- One client budget for optional Floor 3 events. Real hunts never wait for it.
-- (Dec 27) two kinds. The floor's own scenes (key=true: set off by the work, Utilities.F3Scenes) always get their turn: at most KEYS a
-- run, never within REST seconds of another event. Everything small shares what is left, and gives way to them.
local P={}
-- (R75, Ryan: 'more more more ... it seems too staged') more of them, and no two gaps alike: a rest is drawn from a range every time
local KEYS,SMALL=48,8
-- (R81: 'why it may feel staged') evenly spaced scares are a timetable, and after three of them you know when you are safe. Now and then the next
-- one is right on top of the last; mostly it is a while; now and then there is nothing at all for more than a minute
local function rest(loud)
 local u=math.random()
 -- (R84, Ryan: 'you have SO many creative scares and you don't choose to include them ... the player should be on their feet') shorter, still never even
 if loud then return u<.32 and math.random(4,8) or u<.84 and math.random(10,18) or math.random(22,32) end
 return u<.4 and math.random(2,5) or u<.86 and math.random(6,13) or math.random(17,26)
end
local runs=setmetatable({}, {__mode="k"})
local threat={Hunt=true,Search=true,Kill=true,Closet=true,Telegraph=true,Drop=true,Climb=true}
local function clock() return workspace:GetServerTimeNow() end
local function state(f)
 local act=f:GetAttribute("ActivatedAt")
 if type(act)~="number" then return end
 local r=runs[f]
 if not r or r.act~=act then
  r={act=act,nextAt=act+55,restAt=act+10,count=0,keys=0,seen={}}
  runs[f]=r
 end
 return r
end
function P.Observe(f)
 if threat[f:GetAttribute("MF3State")] then
  local r=state(f)
  if r then
   r.nextAt=math.max(r.nextAt,clock()+30)
   r.restAt=math.max(r.restAt,clock()+6)
  end
 end
end
function P.Ready(f,key,owed)
 local r=state(f)
 if not r or threat[f:GetAttribute("MF3State")] then return false end
 if key then if r.keys>=KEYS then return false end elseif r.count>=SMALL then return false end
 local t=clock()
 if r.lock and t-r.lock.at>50 then P.Finish(r.lock,true) end
 return not r.lock and (owed or t>=(key and r.restAt or r.nextAt)) and f:GetAttribute("Stage")~="Arrival" and f:GetAttribute("Stage")~="Lift"
end
function P.Begin(f,id,key,again,owed)
 if not P.Ready(f,key,owed) then return end
 local r=runs[f]
 if r.seen[id] and not again then return end
 r.lock={r=r,id=id,at=clock(),key=key}
 return r.lock
end
-- loud: the scene ended in a scream, so everything rests longer
function P.Finish(token,played,loud)
 if not token or token.r.lock~=token then return end
 local r=token.r
 r.lock=nil
 local t=clock()
 if played or t-token.at>.7 then
  if token.key then r.keys+=1 else r.count+=1 end
  r.seen[token.id]=true
  r.restAt=math.max(r.restAt,t+rest(loud))
  r.nextAt=math.max(r.nextAt,t+math.random(45,75))
 end
end
return P
