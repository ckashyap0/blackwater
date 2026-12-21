--!nonstrict
-- (Dec 13, package D) A6 1974 ROOM TONE (vault Research/'Dec13 - Horror Research and Floor 3 Beat Map', card A6).
-- In the Power blackout (HallPower==0 for 10+ s, you in the hall, not hunted) the hall is heard the way it was in 1974:
--  a  the whole plant RUNNING (drone, motor, fan, a slow pump stroke) from the far end of a dead hall. It backs off
--     if you walk at it, and cuts the instant the power comes back.
--  b  rain on the roof, though this floor has no rain: a muffled patter overhead for ~15 s.
-- Sound only, nothing to look at, no lights touched. The room tone (SoundService.BW_Ambience) is ducked while it plays.
-- Audio: Config.Level3.Sounds. plantRun / rain are STAND-INS (drone / scour) until the owner uploads the originals in
-- Assets/Audio/F3 (Config.Level3.PendingAudio); every stand-in Sound carries the attribute PendingAudio=<file>.
-- Debug: EHF3Beat = 'roomtone|a' or 'roomtone|b' (a forced run also plays with the lights on).
local SoundService=game:GetService('SoundService')
local T={After=10,PlantSeconds=26,RainSeconds=15,Keep=55,Duck=.45,FadeIn=3,FadeOut=2.5,Cut=.15,Stroke=2.4}
local B={id='roomtone',kind='E',variants={'a','b'}}
local hallFor,hall,darkFor,darkSince=nil,nil,nil,nil
local function hallBox(floor)
 if hallFor==floor and hall then return hall end
 local shell=floor:FindFirstChild('01_Shell');local h=shell and shell:FindFirstChild('Hall')
 if not h then return nil end
 local mn,mx=Vector3.one*1e9,-Vector3.one*1e9
 for _,p in h:GetDescendants() do if p:IsA('BasePart') then local e=p.Size/2;mn=mn:Min(p.Position-e);mx=mx:Max(p.Position+e) end end
 hallFor=floor;hall={mn=mn,mx=mx};return hall
end
local function inHall(floor,pos)
 local b=hallBox(floor);if not b then return false end
 return pos.X>b.mn.X and pos.X<b.mx.X and pos.Z>b.mn.Z and pos.Z<b.mx.Z and pos.Y<b.mx.Y and pos.Y>b.mn.Y-5
end
function B.canRun(ctx)
 if ctx.attr('HallPower')~=0 then if darkFor==ctx.floor then darkSince=nil end;return false end
 if darkFor~=ctx.floor or not darkSince then darkFor=ctx.floor;darkSince=os.clock() end
 if os.clock()-darkSince<T.After then return false end
 local r=ctx.root();return r~=nil and inHall(ctx.floor,r.Position)
end
local function pending(ctx,key)
 local S,P=ctx.L3.Sounds,ctx.L3.PendingAudio or {}
 local stand={plantRun='drone',rain='scour'}
 return P[key] and stand[key] and S[key]==S[stand[key]] and P[key] or nil
end
function B.run(ctx,variant)
 local r=ctx.root();local b=hallBox(ctx.floor);if not r or not b then return false end
 if not ctx.claim() then return false end
 local S=ctx.L3.Sounds
 local amb=SoundService:FindFirstChild('BW_Ambience')
 if amb and amb:IsA('SoundGroup') then
  local base=amb.Volume;local set=base*T.Duck;amb.Volume=set
  ctx.guard(function()if amb.Parent and math.abs(amb.Volume-set)<1e-3 then amb.Volume=base end end)
 end
 local layers={}
 local function loop(key,vol,speed,parent,eq)
  local id=S[key];if not id then return nil end
  local s=Instance.new('Sound');s.Name='F3RoomTone_'..key;s.SoundId=id;s.Looped=true;s.Volume=0;s.PlaybackSpeed=speed*(.96+ctx.rng:NextNumber()*.08)
  s.RollOffMode=Enum.RollOffMode.InverseTapered;s.RollOffMinDistance=25;s.RollOffMaxDistance=300
  local p=pending(ctx,key);if p then s:SetAttribute('PendingAudio',p) end
  if eq then local e=Instance.new('EqualizerSoundEffect');e.LowGain=2;e.MidGain=-8;e.HighGain=-26;e.Parent=s end
  s.Parent=parent;ctx.track(s);s:Play();table.insert(layers,{s=s,v=vol});return s
 end
 local function dark()return ctx.forced or ctx.attr('HallPower')==0 end
 local master,t0=0,os.clock()
 local function mix(k)master=k;for _,l in layers do l.s.Volume=l.v*k end end
 if variant=='b' then
  -- rain on a roof that is not there: 2D, muffled, a little uneven
  local standIn=pending(ctx,'rain')~=nil
  loop('rain',.55,standIn and .5 or 1,SoundService,true)
  if standIn then loop('fan',.12,.45,SoundService,true) end
  while ctx.alive() and not ctx.busy() and dark() do
   local e=os.clock()-t0;if e>T.RainSeconds then break end
   local k=math.min(1,e/T.FadeIn)*math.min(1,(T.RainSeconds-e)/T.FadeOut)*(.9+.1*math.sin(e*.7))
   mix(math.max(0,k));task.wait(1/20)
  end
 else
  -- the far end of the hall from you, high up in the dark
  local farZ=(r.Position.Z-b.mn.Z)>(b.mx.Z-r.Position.Z) and b.mn.Z+14 or b.mx.Z-14
  local x=math.clamp(r.Position.X*.3,b.mn.X+20,b.mx.X-20)
  local emitter=ctx.part({Name='F3RoomTone1974',Size=Vector3.one,Transparency=1,Position=Vector3.new(x,b.mn.Y+14,farZ)})
  local standIn=pending(ctx,'plantRun')~=nil
  if standIn then -- stand-in: build the running plant out of the licensed layers
   loop('plantRun',.5,.8,emitter);loop('motor',.28,.7,emitter);loop('fan',.25,.85,emitter)
  else loop('plantRun',.7,1,emitter) end
  local nextStroke=os.clock()+1
  while ctx.alive() and not ctx.busy() and dark() do
   local e=os.clock()-t0;if e>T.PlantSeconds then break end
   local k=math.min(1,e/T.FadeIn)*math.min(1,(T.PlantSeconds-e)/T.FadeOut)
   -- it backs away from you; at the end wall it just goes quieter
   local rr=ctx.root()
   if rr then
    local d=Vector3.new(emitter.Position.X-rr.Position.X,0,emitter.Position.Z-rr.Position.Z)
    if d.Magnitude<T.Keep then
     local dir=d.Magnitude>.1 and d.Unit or Vector3.new(0,0,farZ<rr.Position.Z and -1 or 1)
     local want=rr.Position+dir*T.Keep
     local nx,nz=math.clamp(want.X,b.mn.X+6,b.mx.X-6),math.clamp(want.Z,b.mn.Z+6,b.mx.Z-6)
     emitter.Position=emitter.Position:Lerp(Vector3.new(nx,emitter.Position.Y,nz),.25)
     local left=Vector3.new(emitter.Position.X-rr.Position.X,0,emitter.Position.Z-rr.Position.Z).Magnitude
     k*=math.clamp(left/T.Keep,0,1)^2
    end
   end
   mix(math.max(0,k))
   if standIn and os.clock()>=nextStroke then nextStroke=os.clock()+T.Stroke;ctx.sound('squelch',emitter,.3*master,.6,3) end
   task.wait(1/20)
  end
 end
 -- power back: cut at once (a 0.15 s ramp, no click); otherwise a slow fade
 local fade=(not dark()) and T.Cut or T.FadeOut
 local from,f0=master,os.clock()
 while os.clock()-f0<fade do mix(from*(1-(os.clock()-f0)/fade));task.wait() end
 mix(0)
 return true
end
function B.cleanup(ctx)end
return B
