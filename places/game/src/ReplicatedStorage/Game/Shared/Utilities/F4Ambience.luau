--!nonstrict
-- (Nov 25, Ryan: 'IMPROVE TEXTURE, SFX, ENVIRONMENT AND THE VIBE OF FLOOR 4') FLOOR 4'S SOUNDSCAPE - client only.
-- While you are on Level 4 the building is alive round you:
--   beds (looped, quiet, fade in/out with the floor): a deep ventilator churn, the control rooms' air-con tone, and
--     water leaking somewhere behind the walls (a drizzle with the top cut off)
--   the building (one-shots in 3D, somewhere 18-45 studs from you, never on top of you): pipe knocks, metal
--     settling, distant clunks, water, a groan from the structure, a lamp crackling
-- All Pro Sound Effects (Roblox-licensed). During the blackout the building goes quiet (only the beds, lower) so the
-- red phase keeps its two fades and one appearance (Nov 24 rule); during the final chase MartyFloor4 owns the sound.
local RunService=game:GetService('RunService')
local SoundService=game:GetService('SoundService')
local Players=game:GetService('Players')
local Fear=require(script.Parent.MartyFear)
local Pitch=require(script.Parent.SoundPitch)
local MobilePerf=require(script.Parent.MobilePerf) -- (R51) dust thins on phones and the low tier
-- (Dec 22, Ryan: 'scary and creepy sound effects while doing tasks') every room's own sounds, and the dread while a job
-- is open, live in F4TaskDread (its ENABLED=false gives the old soundscape back). While it runs: these three beds sit
-- lower (BED_2D), thin out while you work, go down with Fear.Duck and stop dead with it; the random building noises
-- wait while a job is open; a bang waits for an event to finish, and an event keeps clear of a bang
local okD,Dread=pcall(require,script.Parent.F4TaskDread)
if not okD then warn('[F4Ambience] F4TaskDread: '..tostring(Dread)) end
local DREAD=okD and Dread.Enabled
local BED_2D=.7

local M={}
local BEDS={
 {id='rbxassetid://9120407189',vol=.16,speed=.82},            -- Ventilator, Deep Rumble, Airy Churn and Tone 2
 {id='rbxassetid://9125446564',vol=.09,speed=.9},             -- Command Room Tone, Deep Air Conditioning Hum 2
 {id='rbxassetid://9112852465',vol=.07,speed=.85,treble=-14}, -- Rain, Continuous Drizzle, Heard From Building Interior
}
-- {pool, volume, speed, weight}
local SHOTS={
 {'knock',.45,.75,3},{'metal',.35,.7,2},{'clunk',.4,.8,3},{'creak',.5,.75,8},{'drip',.5,1,3},{'water',.3,.9,2},{'groan',.35,.6,3},{'elec',.35,1,1},
}
local started=false
local function level4()
 local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment')
 if env then for _,x in env:GetChildren() do if x:GetAttribute('EncounterId')=='Level4' then return x end end end
 return nil
end
function M.Start()
 if started or not RunService:IsClient() then return end
 started=true
 local beds={}
 for i,b in BEDS do
  local s=Instance.new('Sound');s.Name='F4Bed'..i;s.SoundId=b.id;s.Looped=true;s.Volume=0;s.PlaybackSpeed=b.speed;s:SetAttribute('Fear',true)
  if b.treble then local eq=Instance.new('EqualizerSoundEffect');eq.HighGain=b.treble;eq.MidGain=b.treble*.4;eq.LowGain=2;eq.Parent=s end
  s.Parent=SoundService;beds[i]={s=s,b=b,k=0}
 end
 -- dust: slow motes hanging in the air round you, lit only by the lamps (built-in particle texture, no upload)
 local dustBox=Instance.new('Part');dustBox.Name='F4Dust';dustBox.Anchored=true;dustBox.CanCollide=false;dustBox.CanQuery=false;dustBox.CanTouch=false
 dustBox.Transparency=1;dustBox.Size=Vector3.new(40,14,40);dustBox.CastShadow=false
 local pe=Instance.new('ParticleEmitter');pe.Texture='rbxasset://textures/particles/sparkles_main.dds'
 pe.Shape=Enum.ParticleEmitterShape.Box;pe.ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume;pe.ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward
 pe.Rate=0;pe.Lifetime=NumberRange.new(7,12);pe.Speed=NumberRange.new(.05,.25);pe.SpreadAngle=Vector2.new(180,180)
 pe.Size=NumberSequence.new(.05,.09);pe.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.25,.55),NumberSequenceKeypoint.new(.75,.6),NumberSequenceKeypoint.new(1,1)})
 pe.Color=ColorSequence.new(Color3.fromRGB(196,190,176));pe.LightEmission=0;pe.LightInfluence=1;pe.Acceleration=Vector3.new(0,-.02,0)
 pe.RotSpeed=NumberRange.new(-10,10);pe.Drag=.4;pe.Parent=dustBox
 dustBox.Parent=workspace
 local nextShot=os.clock()+6
 local nextBang=nil
 local hammer={count=0,on=false,next=nil}
 local check=0;local floor=nil
 local total=0;for _,e in SHOTS do total+=e[4] end
 RunService.Heartbeat:Connect(function(dt)
  check-=dt
  if check<=0 then check=1;floor=level4() end
  local char=Players.LocalPlayer.Character;local root=char and char:FindFirstChild('HumanoidRootPart')
  local here=floor~=nil and root~=nil and (root.Position-floor:GetPivot().Position).Magnitude<400
  local chase=here and (type(floor:GetAttribute('ChaseAt'))=='number' or floor:GetAttribute('MartyState')=='Chase')
  local dark=here and type(floor:GetAttribute('BlackoutAt'))=='number' and not (type(floor:GetAttribute('PowerBackAt'))=='number')
  local want=here and (chase and .35 or dark and .55 or 1) or 0
  if root then dustBox.CFrame=CFrame.new(root.Position+Vector3.new(0,3,0)) end
  pe.Rate=here and (chase and 0 or 55*MobilePerf.ParticleScale()) or 0
  local bedK=1
  if DREAD then
   local ok,err=pcall(Dread.Step,dt,{floor=floor,root=root,here=here,chase=chase,dark=dark})
   if not ok then DREAD=false;pcall(Dread.Clear);warn('[F4Ambience] F4TaskDread stopped: '..tostring(err)) end
   bedK=Dread.Silenced() and 0 or BED_2D*Dread.DuckLevel()*(1-.6*Dread.Build())
  end
  for _,e in beds do
   e.k+= (want-e.k)*(1-math.exp(-dt*(want>e.k and .6 or 1.5)))
   local v=e.b.vol*e.k*bedK
   if v>.002 then if not e.s.IsPlaying then e.s.TimePosition=math.random()*20;e.s:Play() end;e.s.Volume=v
   elseif e.s.IsPlaying then e.s:Stop() end
  end
  -- the building, now and then (not in the blackout, not in the chase)
  if DREAD and (Dread.Working() or Dread.Silenced()) then nextShot=math.max(nextShot,os.clock()+3) end
  if here and not chase and not dark and os.clock()>=nextShot then
   nextShot=os.clock()+5+math.random()*9
   local r=math.random()*total;local pick=SHOTS[1]
   for _,e in SHOTS do r-=e[4];if r<=0 then pick=e;break end end
   local a=math.random()*math.pi*2;local d=18+math.random()*27
   local at=root.Position+Vector3.new(math.cos(a)*d,math.random(2,9),math.sin(a)*d)
   Fear.Cue(pick[1],{at=at,vol=pick[2],speed=Pitch.Get(pick[3]),exact=true,near=10,far=110,life=6,fadeAfter=4})
  end
  -- (Nov 25 f, Ryan: 'add banging noises and knocks randomly to make it more scary whilst doing tasks') during the
  -- jobs: something hits the wall close by - a run of heavy bangs, or three slow knocks - from behind you or the side,
  -- never in front. More often while you have a job window open (your eyes on the screen, your back to the room).
  local plr=Players.LocalPlayer
  local jobs=here and floor:GetAttribute('Stage')=='Jobs' and not chase and not dark and not plr:GetAttribute('EHCinematic')
  -- (Nov 26, Ryan: 'one noise in the background: VERY VERY LOUD continuous banging, on and off, for a period of time - not
  -- much, but it should instil fear') up to twice a floor during the jobs: someone hammering on a metal door somewhere
  -- close - three bursts of heavy blows with dead silences between, the rest of the building gone quiet under it
  if jobs and not hammer.on and hammer.count<2 then
   hammer.next=hammer.next or os.clock()+70+math.random()*50
   if os.clock()>=hammer.next and not (DREAD and (Dread.Sounding() or Dread.Silenced())) then
    if DREAD then Dread.Hold(16) end
    hammer.on=true;hammer.count+=1;hammer.next=os.clock()+150+math.random()*90
    local cam=workspace.CurrentCamera;local lv=cam and Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z) or Vector3.zAxis
    if lv.Magnitude<.1 then lv=Vector3.zAxis end;lv=lv.Unit
    local a=math.pi*(.6+math.random()*.8)*(math.random()<.5 and 1 or -1)
    local at=root.Position+(CFrame.Angles(0,a,0)*CFrame.new(lv)).Position*(22+math.random()*14)+Vector3.new(0,3,0)
    Fear.Duck(11,.2)
    task.spawn(function()
     for burst=1,3 do
      local n=math.random(5,8)
      for i=1,n do
       if not hammer.on then return end
       local hit=Fear.Cue(i%2==0 and 'metal' or 'impact',{at=at,vol=2.2+.3*math.random(),speed=Pitch.Get(.74+math.random()*.08),exact=true,near=14,far=160,life=2.5,fadeAfter=1.6,muffle=false})
       Fear.Cue('thump',{at=at,vol=1.6,speed=Pitch.Get(.68),exact=true,near=14,far=140,life=2,muffle=false})
       task.wait(.32+math.random()*.16)
      end
      task.wait(1.4+math.random()*1.4)
     end
     hammer.on=false
    end)
   end
  elseif not jobs then hammer.on=false end
  if not jobs then nextBang=nil
  else
   -- (R64, A13) hands on a job, not a window on the screen: Dials, Radio and Wires lose their windows. Not at the breakers, as before
   local job=plr:GetAttribute('EHL4Working');local busy=job~=nil and job~='Breakers'
   nextBang=nextBang or os.clock()+(busy and 16 or 28)+math.random()*14 -- (Nov 30 b: less often, more impact)
   if DREAD and (Dread.Sounding() or Dread.Silenced()) then nextBang=math.max(nextBang,os.clock()+2.5) end
   if os.clock()>=nextBang then
    if DREAD then Dread.Hold(6) end
    nextBang=os.clock()+(busy and 22 or 36)+math.random()*(busy and 14 or 20)
    local cam=workspace.CurrentCamera;local lv=cam and Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z) or Vector3.zAxis
    if lv.Magnitude<.1 then lv=Vector3.zAxis end;lv=lv.Unit
    local a=math.pi+(math.random()-.5)*2.4 -- (behind you, give or take a side)
    local dir=(CFrame.Angles(0,a,0)*CFrame.new(lv)).Position
    local at=root.Position+dir*(9+math.random()*9)+Vector3.new(0,1+math.random()*3,0)
    if math.random()<.35 then
     -- three slow knocks, like knuckles on the other side of the wall
     for i=0,2 do task.delay(i*(.55+math.random()*.15),function() Fear.Cue('knock',{at=at,vol=.9,speed=Pitch.Get(.7),exact=true,near=8,far=90,life=3,fadeAfter=2}) end) end
    else
     -- a run of bangs, heavier as it goes, then it stops dead
     local n=math.random(2,5);local t=0
     for i=1,n do
      local pool=(i==n and math.random()<.5) and 'impact' or (math.random()<.5 and 'metal' or 'knock')
      local k=i/n
      task.delay(t,function()
        -- (Nov 30 b, Ryan: 'the BANGING NEEDS MORE IMPACT') heavier: louder, lower, a body thump under every hit, the room ducks
        Fear.Cue(pool,{at=at+Vector3.new((math.random()-.5),0,(math.random()-.5)),vol=1.5+1.0*k,speed=Pitch.Get(.7+math.random()*.1),exact=true,near=12,far=140,life=4,fadeAfter=2.5,muffle=false})
        Fear.Cue('thump',{at=at,vol=1.3+.9*k,speed=Pitch.Get(.66),exact=true,near=12,far=120,life=2.5,muffle=false})
        if k>=1 then Fear.Duck(1.2,.4) end
       end)
      t+=.22+math.random()*.35
     end
    end
   end
  end
 end)
end
return M
