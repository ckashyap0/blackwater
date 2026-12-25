--!nonstrict
-- MARTY ON LEVEL 4 - the client half (Nov 21, Ryan; plan: vault "Floor 4 - Marty Plan (Nov 21).md", server:
-- GameServer.Floors.MartyFloor4). Every screen draws, from the floor's attributes:
--   * the BLACKOUT: every ceiling light, monitor and hum on the floor dies with one clunk (BlackoutAt), the torch
--     stutters out for a second, then a few red emergency lamps strike up (MartyF4.EmergencyLamps). When the core
--     restart finishes (PowerBackAt) the lights come back one after another, the last one where he stood.
--   * MARTY: one copy of his rig (Utilities.MartyRig), posed from Config.MartyF4Poses (built in Blender). His walk is
--     driven by the ground he covers (his feet never slide); he turns smoothly; when a beam stops him he freezes
--     mid-step and only his head slowly cocks over; the grab lifts his arms to your face. Faint eyes in the dark.
--     Footsteps only while he moves.
--   * THE RULE: this screen tells the server whether its own torch beam is on him (and whether it can see him at
--     all) - Network.MartyF4Lit.
--   * the GRAB for the crew member he reaches: the view is pulled round to his face, black, and you come to on the
--     floor of another room (StarterGui.MartyF4).
--   * the CCTV beat (before the blackout): the Monitoring Room desk CRT (StarterGui.MartyF4CCTV) shows Hall B, with
--     him standing facing the wall. When a crew mate walks into the shot he is standing right behind them - only
--     on the screens of the people watching. Whoever walks there finds nothing; once anyone on this screen has
--     been there, he is gone from the feed.
--   * the WRONG LINE (three jobs done): the control room desk CRTs (StarterGui.MartyF4Line) read
--     "> [NOW] STAY IN THE CONTROL ROOM" until you have looked at one up close.
--   * WET FOOTPRINTS from where he last stood towards the lift, once the power is back.
local Pitch=require(game:GetService('ReplicatedStorage').Game.Shared.Utilities.SoundPitch) -- (Nov 23) 0.92-1.08 on every hit/step/pickup
local RunService=game:GetService('RunService')
local Players=game:GetService('Players')
local SoundService=game:GetService('SoundService')
local PathfindingService=game:GetService('PathfindingService')
local RS=game:GetService('ReplicatedStorage')
local Rig=require(RS.Game.Shared.Utilities.MartyRig)
local Poses=require(RS.Game.Shared.Config.MartyF4Poses)
local Order=require(RS.Game.Shared.Config.MartyPeekPoses).Order
local Fear=require(RS.Game.Shared.Utilities.MartyFear) -- (Nov 22) heartbeat, gasps, stings, the jumpscare
local GlitchFx=require(RS.Game.Shared.Utilities.MartyGlitchFx) -- (Nov 22 e) the one real glitch-out
-- his poses + the Blender glitch frames (G1..) for the glitch-outs
local ALLSETS=(function() local t={};for k,v in Poses.Poses do t[k]=v end;local ok,g=pcall(Rig.GlitchSets);if ok and g then for k,v in g do t[k]=v end end;return t end)()

local M={}
local started=false
local player=Players.LocalPlayer

local CLUNK='rbxassetid://9114533169'
local HUM='rbxassetid://9112889325'
local STING='rbxassetid://9047014318' -- (Dec 20 f5verify) APMOfficial 'Beautiful Horror - Stinger 1' (was a non-vetted upload)
local STEP='rbxasset://sounds/action_footsteps_plastic.mp3'
local STATIC='rbxassetid://9117060042'
local EYE=.28
-- (Nov 21 c, Ryan: 'no scary sound effects') sounds from Roblox's licensed library (Pro Sound Effects / APM - the
-- same libraries the rest of the game already uses):
local BREATH='rbxassetid://9120494464'    -- Washy Breathing: slowed, deep, reverberant (him, right behind you)
local BREATH_TONE='rbxassetid://9113586909' -- Breathing Tone: eerie hollow exhales (him, standing in the dark)
local CRACK1='rbxassetid://9113542363'    -- Bone Cracks 10: short, dry (the neck)
local CRACK2='rbxassetid://9113546532'    -- Bone Cracks 29: long, dry (the neck going all the way round)
local HELL='rbxassetid://9039981895'      -- 'Hellish' (APM dark soundscapes, 5 s): the big hit
local BOOM='rbxassetid://134785366676981' -- 'Boom Power Deep' (APM): the low impact under it
-- (Nov 22 c, Ryan: 'the sound effects were sooo cringy... much more subtle') no more horror hit: the moment lands as a
-- quiet narrowing of the view and one low sound from the building (Utilities.MartyFear)
local function hit(vol) Fear.Sting(.75*(vol or 1),{len=1.8}) end
-- his footsteps are the same concrete steps as everyone's (ImmersionConfig) - heavier, slower
local RunSteps=require(script.Parent.MartyRunSteps)
local Pulse=require(script.Parent.FearPulse)
local STEP_C=require(RS.Game.Shared.Config.ImmersionConfig).ConcreteSound or 'rbxasset://sounds/action_footsteps_plastic.mp3'
-- a small, smooth camera jolt for the hits (eased out, never a jitter)
local shake={t0=nil,amp=0}
local function jolt(amp) shake.t0=os.clock();shake.amp=amp end
local function shakeStep()
 if not shake.t0 then return end
 local t=os.clock()-shake.t0;if t>.55 then shake.t0=nil;return end
 local cam=workspace.CurrentCamera;if not cam then return end
 local k=shake.amp*(1-t/.55)^2
 cam.CFrame=cam.CFrame*CFrame.Angles(math.sin(t*41)*k*.02,math.sin(t*37+1.3)*k*.025,math.sin(t*29+.7)*k*.012)
end
local SCALE=3.57
local WALK_KEYS={'W1','W2','W3','W4','W5','W6','W7','W8'}
local SWEEP=3.4      -- seconds for the lights to come back across the floor
local CORE=Vector3.new(0,-130,-170)

local function smooth(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end
-- (Nov 21 b, Ryan: 'everything needs to transition smoothly - it was too instant, direct and jittery') every
-- change of light on this floor is a curve now, never a switch:
local function strike(u,seed) -- a tube warming up: a soft swell with one small settle (no flashes)
 u=math.clamp(u,0,1)
 local k=u*u*(3-2*u)
 return math.clamp(k-.1*math.sin(math.clamp((u-.4)/.4,0,1)*math.pi)*(1-u),0,1)
end
-- the power failing: it sags, catches for a moment, sags again and dies (about 1.6 s, all eased)
local DOWN={{0,1},{.25,.52},{.5,.74},{.66,.34},{1.65,0}}
local function powerDown(t)
 if t<=0 then return 1 end
 for i=1,#DOWN-1 do
  local a,b=DOWN[i],DOWN[i+1]
  if t<=b[1] then local u=(t-a[1])/(b[1]-a[1]);u=u*u*(3-2*u);return a[2]+(b[2]-a[2])*u end
 end
 return 0
end
-- a dip of the lamps (and torches): down and back in a smooth arc, never a cut
local DIP=.62
local function dipK(d) if d<0 or d>DIP then return 1 end;return 1-.96*math.sin(math.pi*d/DIP)^.7 end
local function sound(id,vol,speed,parent,life)
 local s=Instance.new('Sound');s.SoundId=id;s.Volume=vol;s.PlaybackSpeed=speed or 1;s.Parent=parent or SoundService
 if parent and parent:IsA('BasePart') or parent and parent:IsA('Attachment') then s.RollOffMinDistance=6;s.RollOffMaxDistance=80 end
 s:Play();task.delay(life or 6,function()s:Destroy()end)
 return s
end

------------------------------------------------------------------ floor + index
local F=nil -- the indexed floor
local function findFloor()
 local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment')
 if not env then return nil end
 for _,m in env:GetChildren() do if m:GetAttribute('EncounterId')=='Level4' then return m end end
 return nil
end
-- (Nov 21 d, Ryan: 'there are holes') one function sorts any one thing on the floor, so whatever streams in AFTER the
-- lights have gone (StreamingEnabled loads the floor bit by bit) is caught and put out too - nothing stays lit
local function addOne(f,d)
 local mf,console=f.mf,f.console
 -- (Nov 22) the core's own lights, faded up in the restart cut (coreStep)
 if d:GetAttribute('Circuit')=='Core' and (d:IsA('Light') or d:IsA('BasePart')) then
  f.core=f.core or {}
  table.insert(f.core,{obj=d,base=d:IsA('Light') and d.Brightness or nil,off=d:IsA('BasePart') and d.Color or nil,offMat=d:IsA('BasePart') and d.Material or nil})
 end
 local own=(mf and d:IsDescendantOf(mf)) or (console and d:IsDescendantOf(console)) or (d:IsA('BasePart') and d:GetAttribute('Ref')=='RebootButton')
 if d:IsA('Light') then
  if d:GetAttribute('EmergencyLight') then table.insert(f.emLights,{obj=d,base=d.Brightness,pos=(d:FindFirstAncestorWhichIsA('BasePart') or {Position=CORE}).Position})
  elseif d:GetAttribute('Circuit')~='Core' and not own then
   local p=d:FindFirstAncestorWhichIsA('BasePart')
   table.insert(f.lights,{obj=d,base=d.Brightness,pos=p and p.Position or CORE})
  end
 elseif d:IsA('BasePart') then
  if d:GetAttribute('EmergencyLens') then table.insert(f.emLens,{obj=d,off=d.Color,offMat=d.Material,offTr=d.Transparency,on=d:GetAttribute('LensOn') or Color3.fromRGB(255,70,50),pos=d.Position}) -- (Nov 29, Ryan: 'the red thing on the light makes no sense') unlit, the lens is plain frosted glass; it only glows red when the lamp strikes
  elseif d.Material==Enum.Material.Neon and d:GetAttribute('Circuit')~='Core' and not own then table.insert(f.parts,{obj=d,color=d.Color,pos=d.Position}) end
  if d.Name=='F4CRT3__Screen' or d.Name=='F4CRT2__Screen' then table.insert(f.crts,d) end
 elseif d:IsA('SurfaceGui') and d.Enabled then
  if not own then table.insert(f.guis,d);if f.guisBase then f.guisBase[d]=d.Brightness end end
 elseif d:IsA('Sound') and d.Looped then table.insert(f.sounds,{obj=d,vol=d.Volume})
 elseif d:IsA('ParticleEmitter') and not own and (d.LightEmission>.1 or d.Brightness>1.2) then
  -- glowing dust and haze in the light shafts: it goes with the light it hangs in
  local p=d:FindFirstAncestorWhichIsA('BasePart')
  table.insert(f.fx,{obj=d,on=d.Enabled,pos=p and p.Position or CORE})
 end
end
local function index(floor)
 local f={floor=floor,lights={},parts={},guis={},sounds={},emLights={},emLens={},crts={},fx={},monitorCrt=nil,dirty=false}
 f.mf=floor:FindFirstChild('MartyF4')
 -- the core restart console keeps its own screen and glow (it is the way out of the dark)
 local inter=floor:FindFirstChild('Interactables');f.console=inter and inter:FindFirstChild('RebootConsole')
 -- (Level 4 plays 150 studs above where it is authored: the core is found from the floor, not a fixed point)
 for _,x in floor:GetDescendants() do if x:GetAttribute('Ref')=='RebootZone' then CORE=x.Position-Vector3.new(0,3,9);break end end
 for _,d in floor:GetDescendants() do addOne(f,d) end
 f.indexedAt=os.clock()
 return f
end
------------------------------------------------------------------ shared helpers for the local scares
local KNOCK='rbxassetid://9114533169'
local function walkSpeed() return 2*Poses.Stride*SCALE/Poses.CycleSeconds end
local function grounded(floor,p)
 local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances={floor:FindFirstChild('Architecture') or floor}
 local h=workspace:Raycast(p+Vector3.new(0,3,0),Vector3.new(0,-8,0),rp)
 return h and h.Position or p
end
local function localRig(cf,pose)
 local a=Rig.Build(cf,ALLSETS);if not a then return nil end
 for _,x in a.model:GetDescendants() do if x:IsA('BasePart') then x.CanQuery=false;x.CanTouch=false end end
 a.model.Name='MartyF4Local_';a.model.Parent=workspace
 a.cur={};for _,n in Order do a.cur[n]=a.tf[pose or 'Stand'][n] end
 if pose then Rig.Set(a,pose) end
 return a
end
local function moveRig(a,cf) a.model:PivotTo(cf*a.feet:Inverse()*a.base) end

------------------------------------------------------------------ the blackout and the power coming back
local localDipAt=nil -- (a dip only this screen sees: the phantom behind you)
-- (Nov 22 c) a longer local darkness (MartyF4Core 'lamps'): the lamps sag out, stay out, come back
local localDark=nil
-- (Nov 22 d, Ryan: 'in the facility room do some flashes') the red lamps STROBE: hard bright pulses with black between
-- (MartyF4Core 'strobe' shows him only in the bright beats). Pattern: {start, end, level} seconds from kit.flash()
local localFlash=nil
local FLASH={{0,.1,2.0},{.1,.42,.15},{.42,.52,2.1},{.52,.9,.15},{.9,1.0,2.2},{1.0,1.45,.15},{1.45,1.53,2.0},{1.53,2.1,.15}} -- (Dec 16 flashfix) same 4 beats (~2/s) but never black->full: low .02->.15, peaks 3.2-3.6->2.0-2.2
local FLASH_LEN=2.7
-- (Nov 23 b) kit.flash(pattern,len) can play any pattern (MartyF4Core 'flicker'); the default is the strobe above
local flashPat,flashLen=FLASH,FLASH_LEN
local function flashK(t)
 if t<0 or t>flashLen then return 1 end
 local last=0
 for _,s in flashPat do if t>=s[1] and t<s[2] then return s[3] end;last=math.max(last,s[2]) end
 return smooth((t-last)/.6) -- (then the lamps warm back up)
end
local function darkK(t,len)
 if t<0 or t>len then return 1 end
 local down=1-smooth(t/.8);local up=smooth((t-(len-1.1))/1.1)
 return math.max(.02,math.max(t<.8 and down or 0,up))
end
-- (Nov 21 d, Ryan: 'make a VERY cool and seamless transition to the red - great idea, but there are holes')
--   1 THE WAVE  the power dies outward from the core at WAVE studs/s: each light sags, catches, dies on its own beat,
--               with relay clunks rolling along the halls - from far off you watch the dark come down the hall at you
--   2 BLACK     the ambient drains away and the colour goes out of everything (BlackoutGrade)
--   3 THE RELAY the red emergency lamps strike one after another outward from the core, each with its own clack and a
--               soft warm-up (never a flash); a deep red ambient and red fog fill everything between their pools, so
--               nowhere is left grey or black; the red slowly breathes (on battery)
-- Everything (Lighting, the grade) is put back exactly when the power returns or the floor goes.
local WAVE=55
local RELAY_AT,RELAY_SPEED=2.3,42
local RED_AMB,RED_OUT,RED_FOG=Color3.fromRGB(34,8,7),Color3.fromRGB(26,6,6),Color3.fromRGB(26,5,5)
local DARK_AMB,DARK_FOG=Color3.fromRGB(6,6,7),Color3.fromRGB(6,6,7)
local RELAY='rbxassetid://9114533169' -- the floor's own heavy clunk, pitched up = a relay clack
local mood=nil -- what Lighting was before, while we hold it
local function moodRestore()
 if not mood then return end
 local L=game:GetService('Lighting')
 L.Ambient=mood.amb;L.OutdoorAmbient=mood.out;L.FogColor=mood.fog
 if mood.grade then mood.grade:Destroy() end
 mood=nil
end
local function lampK(u) -- (Nov 22, Ryan: 'when the lights turn red make it fade') a pure, slow swell - no catch, no flicker
 if u<=0 then return 0 end
 u=math.clamp(u,0,1);return u*u*u*(u*(u*6-15)+10)
end
local function blackoutStep(f,now,dt)
 local floor=f.floor
 local bAt=floor:GetAttribute('BlackoutAt');local pAt=floor:GetAttribute('PowerBackAt')
 if type(bAt)~='number' then return end
 local t=now-bAt
 local L=game:GetService('Lighting')
 -- (once only) the sounds of it, and every element's beat in the wave
 if not f.blackDone then
  f.blackDone=true
  if t<3 then
   sound(CLUNK,1,.72,nil,4)
   local hum=sound(HUM,.5,1,nil,3)
   task.spawn(function() local t0=os.clock();while os.clock()-t0<2.4 and hum.Parent do local u=(os.clock()-t0)/2.4;hum.PlaybackSpeed=1-.72*u*u;hum.Volume=.5*(1-u);task.wait() end;hum:Stop() end)
   player:SetAttribute('EHTorchCutStart',os.clock()+.6);player:SetAttribute('EHTorchCutEnd',os.clock()+2.4)
  end
  for _,s in f.sounds do s.base=s.base or s.vol end
  f.guisBase=f.guisBase or {};for _,g in f.guis do f.guisBase[g]=f.guisBase[g] or g.Brightness end
  f.clunks={}
 end
 if f.restored then return end -- (all put back: nothing more to do, and Lighting is left alone)
 if not mood then
  mood={amb=L.Ambient,out=L.OutdoorAmbient,fog=L.FogColor}
  local g=Instance.new('ColorCorrectionEffect');g.Name='BlackoutGrade';g.Parent=L;mood.grade=g
 end
 local back=type(pAt)=='number' and now-pAt or nil
 local last=floor:GetAttribute('MartyLastPos')
 local from=typeof(last)=='Vector3' and last or CORE
 local cam=workspace.CurrentCamera;local eye=cam and cam.CFrame.Position or CORE
 -- 1 the wave: each thing dies on the sagging curve at its own moment (its distance from the core)
 local function beat(e) e.wave=e.wave or ((e.pos or CORE)-CORE).Magnitude/WAVE+math.random()*.08;return e.wave end
 local function level(e,i)
  local k=powerDown(t-beat(e))
  if back then
   e.delay=e.delay or (1-math.clamp(((e.pos or CORE)-from).Magnitude/140,0,1))*SWEEP
   k=math.max(k,strike((back-e.delay)/1.1,i))
  end
  return k
 end
 local clunks=0
 for i,e in f.lights do
  local o=e.obj;if not o.Parent then continue end
  local k=level(e,i)
  if k<=.002 then if o.Enabled then o.Enabled=false end
  else if not o.Enabled then o.Enabled=true end;o.Brightness=e.base*k end
  -- the relay clunks rolling with the wave (only the near ones, a few at a time)
  if not back and not e.clunked and t>=e.wave+.6 then
   e.clunked=true
   if i%4==0 and clunks<2 and (e.pos-eye).Magnitude<70 and t<e.wave+1.5 then
    clunks+=1
    local at=Instance.new('Attachment');at.Parent=workspace.Terrain;at.WorldPosition=e.pos
    local x=Instance.new('Sound');x.SoundId=CLUNK;x.Volume=.45;x.PlaybackSpeed=1.15+math.random()*.25;x.RollOffMinDistance=6;x.RollOffMaxDistance=70;x.Parent=at;x:Play()
    task.delay(2,function()at:Destroy()end)
   end
  end
 end
 for i,e in f.parts do
  local o=e.obj;if not o.Parent then continue end
  local k=level(e,i)
  local want=Color3.fromRGB(22,24,22):Lerp(e.color,k)
  if o.Color~=want then o.Color=want end
  local mat=k>.12 and Enum.Material.Neon or Enum.Material.SmoothPlastic
  if o.Material~=mat then o.Material=mat end
 end
 for i,e in f.fx do
  local o=e.obj;if not o.Parent then continue end
  local on=e.on and level(e,i)>.3
  if o.Enabled~=on then o.Enabled=on end
 end
 -- monitors fade with the power where they stand (and come back late in the sweep)
 for _,g in f.guis do
  if g.Parent then
   local host=g.Adornee or g.Parent
   local e=f.guiE and f.guiE[g];if not e then f.guiE=f.guiE or {};e={pos=host:IsA('BasePart') and host.Position or CORE};f.guiE[g]=e end
   local gk=powerDown(t-beat(e))
   if back then gk=math.max(gk,smooth((back-SWEEP*.5)/1.2)) end
   local on=gk>.12
   if g.Enabled~=on then g.Enabled=on end
   if on then g.Brightness=(f.guisBase[g] or 1)*gk end
  end
 end
 -- the hum goes with the power and returns with it
 local sk=powerDown(t*.8);if back then sk=math.max(sk,smooth((back-SWEEP*.5)/2)) end
 for _,s in f.sounds do if s.obj.Parent then s.obj.Volume=(s.base or s.vol)*sk end end
 -- 3 the relay: one lamp after another outward from the core
 local bl=floor:GetAttribute('BlinkAt')
 local dip=1
 if type(bl)=='number' then dip*=dipK(now-bl) end
 if localDipAt then dip*=dipK(os.clock()-localDipAt) end
 if localDark then dip*=darkK(os.clock()-localDark.t0,localDark.len) end
 if localFlash then dip*=flashK(os.clock()-localFlash) end
 local out=1;if back then out=1-smooth((back-SWEEP)/1.6) end
 local breathe=1+.07*math.sin(t*.85)
 local function relay(e)
  e.at=e.at or RELAY_AT+((e.pos or CORE)-CORE).Magnitude/RELAY_SPEED
  return lampK((t-e.at)/1.8)
 end
 for _,e in f.emLights do
  local o=e.obj
  if o.Parent then
   local k=relay(e)
   if not back and not e.clacked and t>=e.at then
    e.clacked=true
    if (e.pos-eye).Magnitude<80 and t<e.at+1 then
     local at=Instance.new('Attachment');at.Parent=workspace.Terrain;at.WorldPosition=e.pos
     local x=Instance.new('Sound');x.SoundId=RELAY;x.Volume=.55;x.PlaybackSpeed=1.45+math.random()*.1;x.RollOffMinDistance=8;x.RollOffMaxDistance=80;x.Parent=at;x:Play()
     task.delay(2,function()at:Destroy()end)
    end
   end
   local em=k*dip*out*breathe
   local on=em>.005;if o.Enabled~=on then o.Enabled=on end;o.Brightness=e.base*em
  end
 end
 for _,e in f.emLens do local o=e.obj;if o.Parent then local em=relay(e)*dip*out;o.Color=e.off:Lerp(e.on,em);local mat=em>.25 and Enum.Material.Neon or (e.offMat or Enum.Material.SmoothPlastic);if o.Material~=mat then o.Material=mat end;local tr=em>.25 and 0 or (e.offTr or 0);if o.Transparency~=tr then o.Transparency=tr end end end
 -- 2 + 3 the whole floor: drained to black, then filled deep red (so there is no grey and no black hole anywhere)
 local dark=smooth((t-.3)/1.8)
 local red=smooth((t-RELAY_AT)/2.6)*dip*out*breathe
 local home=back and smooth((back-SWEEP*.4)/2.2) or 0
 local amb=mood.amb:Lerp(DARK_AMB,dark):Lerp(RED_AMB,math.clamp(red,0,1))
 local outA=mood.out:Lerp(DARK_AMB,dark):Lerp(RED_OUT,math.clamp(red,0,1))
 local fog=mood.fog:Lerp(DARK_FOG,dark):Lerp(RED_FOG,math.clamp(red,0,1))
 L.Ambient=amb:Lerp(mood.amb,home);L.OutdoorAmbient=outA:Lerp(mood.out,home);L.FogColor=fog:Lerp(mood.fog,home)
 local g=mood.grade
 local gk=math.max(0,1-home)
 g.Saturation=(-.35*dark-.12*math.clamp(red,0,1))*gk -- (Dec 4 c) never MORE colour in the chase
 g.Contrast=(.08*dark+.1*math.clamp(red,0,1))*gk
 g.Brightness=(-.03*dark)*gk
 g.TintColor=Color3.new(1,1,1):Lerp(Color3.fromRGB(246,238,234),math.clamp(red,0,1)*gk)
 -- the torch dips with the lamps
 if type(bl)=='number' and now-bl<DIP and f.lastBlink~=bl then f.lastBlink=bl;player:SetAttribute('EHTorchDipAt',os.clock()-(now-bl)) end
 if back and back>SWEEP+2.5 and not f.restored then
  f.restored=true
  for _,e in f.lights do if e.obj.Parent then e.obj.Enabled=true;e.obj.Brightness=e.base end end
  for _,e in f.parts do if e.obj.Parent then e.obj.Color=e.color;e.obj.Material=Enum.Material.Neon end end
  for _,e in f.fx do if e.obj.Parent then e.obj.Enabled=e.on end end
  for _,g2 in f.guis do if g2.Parent then g2.Enabled=true;g2.Brightness=f.guisBase[g2] or 1 end end
  for _,s in f.sounds do if s.obj.Parent then s.obj.Volume=s.base or s.vol end end
  moodRestore()
 end
end
------------------------------------------------------------------ Marty's body
local A=nil -- the rig on this screen
local function feetCF(pos,yaw) return CFrame.new(pos)*CFrame.Angles(0,yaw,0) end
-- (Dec 23e, Ryan: 'it goes through his body, but his running stances are good') OPEN: measured on his real mesh over the whole
-- cycle, his hands ran .64 studs into his thighs and .46 into his hips. The stances stay; each upper arm is only held a
-- little further out from the ribs (OUT) and turned out along its own length (TURN), so elbows and hands pass outside him,
-- and his steps are a touch wider (LEG). Degrees; w = how much. Under .03 studs everywhere now: running, turning,
-- starting, stopping, swiping. Axes measured on the rig, + = away from him
local OPEN={
 Left={OUT=9.5,TURN=7,LEG=1.2,out=Vector3.new(-.2014,-.0615,.9776).Unit,along=Vector3.new(0,-1,0),leg=Vector3.new(-.0945,.0812,.9922).Unit},
 Right={OUT=10,TURN=11,LEG=1.2,out=Vector3.new(-.2014,.0615,-.9776).Unit,along=Vector3.new(0,1,0),leg=Vector3.new(-.0945,-.0812,-.9922).Unit},
}
local OPEN_STAND=.4 -- (the share he keeps when he stands in the chase)
local function openUp(want,w,legs)
 for s,q in OPEN do
  local u=s..'UpperArm'
  if want[u] then want[u]=CFrame.fromAxisAngle(q.out,math.rad(q.OUT)*w)*want[u]*CFrame.fromAxisAngle(q.along,math.rad(q.TURN)*w) end
  local l=s..'UpperLeg'
  if legs>0 and want[l] then want[l]=CFrame.fromAxisAngle(q.leg,math.rad(q.LEG)*legs)*want[l] end
 end
 return want
end
local function build(pos,yaw)
 local a=Rig.Build(feetCF(pos,yaw),ALLSETS)
 if not a then return nil end
 for _,d in a.model:GetDescendants() do if d:IsA('BasePart') then d.CanQuery=false;d.CanTouch=false;d.CastShadow=true end end
 a.model.Name='MartyF4Local';a.model.Parent=workspace
 a.base0=a.base;a.feet0=a.feet
 a.cur={};for _,n in Order do a.cur[n]=a.tf.Stand[n] end
 a.tf.StandRun=openUp(table.clone(a.tf.Stand),OPEN_STAND,0) -- (Dec 23e)
 for _,k in WALK_KEYS do if a.tf[k] then openUp(a.tf[k],.6,0) end end
 a.phase=0;a.pos=pos;a.yaw=yaw;a.headK=0;a.lastStep=0
 local att=Instance.new('Attachment');att.Name='Feet';att.Parent=a.model.PrimaryPart;a.feetAtt=att
 Rig.Eyes(a,EYE)
 return a
end
local function place(a)
 -- the rig was fitted standing on feet0: move that fit to where he is now
 local cf=feetCF(a.pos,a.yaw)
 -- (Nov 29) the run's whole-body motion (set in the Chase pose below): the body drops on each footfall and rises
 -- into the flight, sways a touch side to side, and leans forward from the feet with his speed
 if a.bob or a.sway or a.lean then cf=cf*CFrame.new(a.sway or 0,a.bob or 0,0)*CFrame.Angles(-(a.lean or 0),0,a.bank or 0) end -- (Nov 30: + banks into turns)
 a.model:PivotTo(cf*a.feet0:Inverse()*a.base0)
end
local function sampleWalk(a,phase)
 local x=(phase%1)*#WALK_KEYS
 local i=math.floor(x);local u=x-i
 local A1,B1=a.tf[WALK_KEYS[i+1]],a.tf[WALK_KEYS[(i+1)%#WALK_KEYS+1]]
 local out={};for _,n in Order do out[n]=A1[n]:Lerp(B1[n],u) end
 return out
end
-- (Nov 26) arm hinge axes, in each bone's own space (measured on the rig): + swings the left arm forward / closes the
-- left elbow; the right shoulder axis is mirrored (- swings it forward), ELBOW_R closes the right elbow
local SHOULDER_L=Vector3.new(.954,-.204,.217).Unit
local SHOULDER_R=Vector3.new(-.954,-.204,.217).Unit
local ELBOW_L=Vector3.new(.986,-.098,.136).Unit
local ELBOW_R=Vector3.new(.986,.098,-.136).Unit
local function drive(a,want,k,dt)
 local w=1-math.exp(-dt*k)
 for _,n in Order do a.cur[n]=a.cur[n]:Lerp(want[n],w);a.bones[n].Transform=a.cur[n] end
end
local function bodyPoints(a)
 local b=a.bones
 return {b.Head.TransformedWorldCFrame.Position,b.UpperTorso.TransformedWorldCFrame.Position,b.LowerTorso.TransformedWorldCFrame.Position}
end
local function removeRig()
 if A and A.burst then A.burst:Finish();A.burst=nil end
 if A and A.gfx then A.gfx:Finish();A.gfx=nil end
 if A and A.model.Parent then A.model:Destroy() end
 A=nil
end

------------------------------------------------------------------ the beam: is mine on him?
local lastSent,lastLit,lastSeen=0,nil,nil
local function los(from,to,ignore)
 local p=RaycastParams.new();p.FilterType=Enum.RaycastFilterType.Exclude;p.FilterDescendantsInstances=ignore;p.RespectCanCollide=true
 local r=workspace:Raycast(from,to-from,p)
 return r==nil or (r.Position-to).Magnitude<1
end
local function report(a)
 local cam=workspace.CurrentCamera;if not cam then return end
 local o=cam.CFrame.Position;local look=cam.CFrame.LookVector
 local torch=player:GetAttribute('EHFlashlightOn')==true and not player:GetAttribute('EHLightBlocked')
 local lit,seen=false,false
 local ign={player.Character,a.model,cam}
 local half=math.cos(math.rad(cam.FieldOfView*.62))
 for _,p in bodyPoints(a) do
  local d=p-o;local dist=d.Magnitude;if dist<.1 then continue end
  local dot=look:Dot(d.Unit)
  if dot>half and dist<90 and los(o,p,ign) then
   seen=true
   -- inside the torch's cone (22 degree beam, a little slack for his width)
   local slack=math.deg(math.atan(1.1/dist))
   if torch and dist<60 and math.deg(math.acos(math.clamp(dot,-1,1)))<11+slack then lit=true end
  end
 end
 local nowc=os.clock()
 if lit~=lastLit or seen~=lastSeen or nowc-lastSent>(lit and .2 or .5) then
  lastLit,lastSeen,lastSent=lit,seen,nowc
  local net=RS.Game:FindFirstChild('Network');local r=net and net:FindFirstChild('MartyF4Lit')
  if r then r:FireServer(lit,seen) end
 end
end

------------------------------------------------------------------ the grab (on the screen of the one he reaches)
local grab=nil
local function grabStep(floor,now,dt)
 local id=floor:GetAttribute('MartyGrabUserId');local at=floor:GetAttribute('MartyGrabAt')
 local gui=player:FindFirstChild('PlayerGui') and player.PlayerGui:FindFirstChild('MartyF4')
 if id==player.UserId and type(at)=='number' and (not grab or grab.at~=at) then
  grab={at=at,stung=false}
 end
 if grab then
  local t=now-grab.at
  local cam=workspace.CurrentCamera
  -- (Nov 22 c, Ryan: 'remove when he jumps on you - it makes no sense') no lunge into your face: his hands reach you,
  -- a breath, and the view sinks to black
  if t>=.2 and not grab.stung then
   grab.stung=true
   Fear.Cue('exhale',{vol=.7,muffle=false,life=4});Fear.Sting(.6,{silent=true,len=1})
  end
  local black=smooth((t-.3)/.45)
  -- (black until the server has moved you, then you come to, slowly)
  local wake=floor:GetAttribute('MartyGrabUserId')~=player.UserId and t>1.2
  if wake then grab.wakeAt=grab.wakeAt or now;black=1-smooth((now-grab.wakeAt-.6)/2.2) end
  if gui then gui.Enabled=black>.001;gui.Black.BackgroundTransparency=1-black end
  if wake and black<=.001 then grab=nil end
 elseif gui and gui.Enabled then gui.Enabled=false end
end

------------------------------------------------------------------ Marty each frame
-- (Nov 21 b) he never pops in or out where you can see: a fade in the red light when he first stands there, a fade
-- when he goes - and in a dip of the lamps (BlinkAt) he is simply gone, or somewhere else, in the dark
local CREAK='rbxassetid://9116799448'
local function onScreen(a)
 local cam=workspace.CurrentCamera;if not cam then return false end
 for _,p in bodyPoints(a) do
  local d=p-cam.CFrame.Position
  if d.Magnitude<90 and cam.CFrame.LookVector:Dot(d.Unit)>math.cos(math.rad(cam.FieldOfView*.62)) and los(cam.CFrame.Position,p,{player.Character,a.model,cam}) then return true end
 end
 return false
end
local function fade(a,alpha)
 if a.alpha==alpha then return end
 a.alpha=alpha
 a.parts=a.parts or (function() local t={};for _,d in a.model:GetDescendants() do if d:IsA('BasePart') then table.insert(t,d) end end;return t end)()
 for _,p in a.parts do p.LocalTransparencyModifier=1-alpha end
 Rig.Eyes(a,a.glow and (alpha>.5 and 2 or 0) or EYE*alpha) -- (Nov 24 c: MartyGlow - burning eyes when he stands far off in the red)
end
-- (Nov 22 c) the final chase: the ceiling lights near him sag and stutter as he passes under them (this screen only;
-- only after the power is back and the floor's lights are all restored). flickerNear(nil) puts every one back.
local flick={touched={},t=0}
local function flickerNear(pos,dt)
 if not F or not F.restored and F.floor:GetAttribute('BlackoutAt') then pos=nil end
 local R=15
 flick.t+=dt or 0
 local tick=flick.t>=.34;if tick then flick.t=0 end -- (Dec 16 flashfix) lamp changes <=3/s (was 14/s)
 for e,_ in flick.touched do
  if not pos or not e.pos or (e.pos-pos).Magnitude>R+2 then
   if e.obj.Parent then e.obj.Brightness=e.base;e.obj.Enabled=true end
   flick.touched[e]=nil
  end
 end
 if not pos or not F then return end
 for _,e in F.lights do
  if e.pos and (e.pos-pos).Magnitude<R and e.obj.Parent then
   flick.touched[e]=true
   if tick then
    local near=1-(e.pos-pos).Magnitude/R
    local k=math.random()<.35*near and .25 or (1-.6*near*math.random()) -- (Dec 16 flashfix) dips, never to black
    e.obj.Brightness=e.base*k
    -- (Nov 22 d) the tube arcs as it dies over him
    if not Fear.QUIET and k<.3 and os.clock()-(flick.zap or 0)>.45 then flick.zap=os.clock();Fear.Cue('elec',{at=e.pos,vol=.8,near=6,far=70,life=2.5}) end
   end
  end
 end
end
local ChaseFx=require(script.Parent.MartyChaseFx) -- (Nov 29) what the chase feels like on screen. (Dec 4 c) moved up here: it was
-- required BELOW martyStep, so inside martyStep it was nil - every frame he was not chasing, martyStep stopped at
-- ChaseFx.Clear before posing him (frozen bones), and in the chase everything after his footsteps was skipped
local Anim=require(script.Parent.MartyAnim) -- (Dec 4 c) one module for his keyframed acting (the lift door)
local LiftBang=require(script.Parent.MartyLiftBang) -- (Dec 23b) the end scene at the lift door
local Roar=require(script.Parent.MartyRoar) -- (Dec 2) used by the hunt's roar (martyStep) and the unused hall run
local function martyStep(floor,now,dt)
 local state=floor:GetAttribute('MartyState')
 -- (Dec 24) the grab in the lift is over (Utilities.LiftScene drew him in it): this body goes too, and the next chase builds a
 -- fresh one where he really is. It used to fade back in inside the cabin
 local lift=floor:GetAttribute('LiftScene')
 if A then if A.liftScene=='Grab' and lift~='Grab' then removeRig() else A.liftScene=lift end end
 local pos=floor:GetAttribute('MartyPos');local yaw=floor:GetAttribute('MartyYaw') or 0
 local visible=(state=='Standing' or state=='Walking' or state=='Frozen' or state=='Grab' or state=='Neck' or state=='Lean' or state=='Glitch' or state=='Chase' or state=='Kill' or state=='Vanish' or state=='Bang') and typeof(pos)=='Vector3'
 local blink=floor:GetAttribute('BlinkAt');local inDip=type(blink)=='number' and now-blink>=0 and now-blink<DIP
 if A then local g=floor:GetAttribute('MartyGlow')==true and floor:GetAttribute('HuntAt')==nil;if A.glow~=g then A.glow=g;A.alpha=nil end end
 if not visible then
  if A then
   -- (Nov 22 b) he already faded out at the lift doors ('Vanish'): nothing left to show, just clear him
   if A.vanished then removeRig();return end
   -- gone in the dark of a dip (or of the power coming back): at once. Anywhere else he fades, never pops.
   if inDip or (state=='Gone' and not onScreen(A)) then removeRig()
   elseif state~='Gone' and onScreen(A) and not A.out and now<(A.holdTill or (function() A.holdTill=now+5;return A.holdTill end)()) then
    -- (after a grab: he stays standing where you are looking, and is only gone once you look away)
    drive(A,A.tf.Stand,4,dt)
   else
    -- (Nov 22 c, Ryan: 'subtle and immersive') no stutter-glitch any more: he sinks back into the dark in half a second
    A.out=(A.out or 0)+dt/.55
    fade(A,1-smooth(A.out))
    if A.out>=1 then removeRig() end
   end
  end
  return
 end
 local snapAt=floor:GetAttribute('MartySnapAt')
 if not A then
  A=build(pos,yaw);if not A then return end
  A.snapAt=snapAt
  -- standing there in plain view the first time: he comes out of the dark (no pop)
  fade(A,0);A.fadeIn=onScreen(A) and 0 or 1
  -- (Dec 4 c, the Dark Rayman look) seen arriving: he forms out of a black silhouette with a low dark cloud
  if A.fadeIn==0 then pcall(GlitchFx.ShadowIn,A.model,1.4,A.feetAtt) end
 end
 A.out=nil;A.holdTill=nil
 -- (Dec 5, Ryan: 'when you go into the cutscene THEN make him disappear') a cutscene of yours starts (EHCinematic: the
 -- lift ride, the reactor restart...) while he is on your screen: he poofs (MartyGlitchFx) and stays gone until it ends.
 -- Not his own death scene (MartyDeathCut draws its own him).
 do
  local cine=player:GetAttribute('EHCinematic') and not (player:GetAttribute('EHMartyKillAt')) and floor:GetAttribute('LiftScene')~='Grab'
  if cine then
   if not A.cineFx and not A.cineHidden then local a=A;A.cineFx=GlitchFx.new(A,{att=A.feetAtt,setAlpha=function(k) fade(a,k) end}) end
   if A.cineFx and A.cineFx:Step(dt) then A.cineFx=nil;A.cineHidden=true end
   if A.cineHidden then fade(A,0) end
   return
  elseif A.cineHidden or A.cineFx then
   if A.cineFx then A.cineFx:Finish();A.cineFx=nil end
   A.cineHidden=nil;A.fadeIn=0
  end
 end
 if A.fadeIn<1 then A.fadeIn=math.min(1,A.fadeIn+dt/1.6) end
 if state=='Vanish' then
  -- (Nov 22 e, Ryan: 'when Marty is near the elevator... the glitch isn't glitching, it looks horrible') at the lift
  -- doors he breaks up like a dying video signal (Utilities.MartyGlitchFx) and is gone
  if A.vanished then fade(A,0);return end
  -- (Dec 25) the lift goes down and he is left behind: no smoke, he only slides up and out of the crack between the doors
  local gone=floor:GetAttribute('MartyLeftBehind')
  if type(gone)=='number' then
   local u=math.max(0,now-gone);A.leftBase=A.leftBase or A.model:GetPivot()
   A.model:PivotTo(A.leftBase+Vector3.new(0,math.min(3.4*u*u,14),0))
   if u>1.7 then A.vanished=true end
   return
  end
  if not A.gfx then
   local a=A
   A.gfx=GlitchFx.new(A,{len=.85,att=A.feetAtt,setAlpha=function(k) fade(a,k) end,onScreen=function() return onScreen(a) end,dip=function() localDipAt=os.clock() end})
  end
  if A.gfx:Step(dt) then A.gfx=nil;A.vanished=true end
  return
 else
  if A.gfx then A.gfx:Finish();A.gfx=nil end
  A.vanished=nil
  fade(A,smooth(A.fadeIn))
 end
 -- where he is: the server's sample, carried on at his speed, eased onto (no steps between network updates)
 local at=floor:GetAttribute('MartyAt') or now;local speed=floor:GetAttribute('MartySpeed') or 0
 local fwd=Vector3.new(-math.sin(yaw),0,-math.cos(yaw))
 local target=pos+fwd*speed*math.clamp(now-at,0,.3)
 local before=A.pos
 local snapped=false
 -- (Nov 21 d, Ryan: 'it doesn't stay in place') frozen in a beam or turning his head he is nailed to the spot:
 -- no easing towards the server's sample, no turning, nothing slides
 local pinned=(state=='Frozen' or state=='Neck' or state=='Glitch')
 if snapAt~=A.snapAt then A.snapAt=snapAt;A.pos=target;A.yaw=yaw;snapped=true -- (moved in the dark of a dip)
 elseif pinned then -- stays exactly where he stopped
 elseif (target-A.pos).Magnitude>12 then A.pos=target;snapped=true
 elseif state=='Chase' then
  -- (Dec 23b, Ryan: 'fix his running') he has a real speed of his own here: it is eased towards the server's and may only
  -- run a little over it to make up a gap (the old ease could throw him forward at 32 studs/s for a moment)
  local gap=Vector3.new(target.X-A.pos.X,0,target.Z-A.pos.Z)
  local go=Vector3.new(fwd.X*speed,0,fwd.Z*speed)+gap*4
  local cap=math.max(math.abs(speed)*1.15,3)+math.max(0,gap.Magnitude-4)*1.5 -- (Dec 24: below 0 = dragged backwards out of the lift)
  if go.Magnitude>cap then go=go.Unit*cap end
  A.vel=(A.vel or Vector3.zero):Lerp(go,1-math.exp(-dt*12))
  A.pos=Vector3.new(A.pos.X,A.pos.Y+(target.Y-A.pos.Y)*(1-math.exp(-dt*7)),A.pos.Z)+A.vel*dt
 else A.pos=A.pos:Lerp(target,1-math.exp(-dt*7)) end
 if state~='Chase' or snapped then A.vel=nil end
 if not pinned or snapped then
  local dy=(yaw-A.yaw+math.pi)%(2*math.pi)-math.pi
  A.yaw+=dy*(1-math.exp(-dt*(state=='Chase' and 11 or 6))) -- (Dec 23b: the server already turns him smoothly)
 end
 local moved=snapped and 0 or Vector3.new(A.pos.X-before.X,0,A.pos.Z-before.Z).Magnitude
 -- (feet on the real floor under him: the route's points sit a little above or below it in places)
 A.gp=A.gp or (function() local p=RaycastParams.new();p.FilterType=Enum.RaycastFilterType.Include;p.FilterDescendantsInstances={floor:FindFirstChild('Architecture') or floor};return p end)()
 local g=workspace:Raycast(A.pos+Vector3.new(0,3,0),Vector3.new(0,-8,0),A.gp)
 if g and not (pinned and A.gy and not snapped) then A.gy=(A.gy and not snapped) and (A.gy+(g.Position.Y-A.gy)*(1-math.exp(-dt*14))) or g.Position.Y;A.pos=Vector3.new(A.pos.X,A.gy,A.pos.Z) end
 place(A)
 if state~='Neck' then A.neck=nil end
 if state~='Chase' and A.burst then A.burst:Finish();A.burst=nil end
 if state~='Chase' then A.bob,A.sway,A.lean,A.bank=nil,nil,nil,nil;A.lunge=nil;A.lastYawRun=nil;A.accLean=nil;A.chaseSteps=nil;pcall(ChaseFx.Clear) end
 -- the pose
 if state~='Bang' then A.bangT=nil end
 if state=='Bang' then
  -- (Dec 4 c, Ryan: 'make an animation where he bangs on the elevator door') the crew is in the lift and the doors are
  -- shutting on him: he pounds on them with both fists (Utilities.MartyAnim.Bang - two quick blows, a pause pressed to
  -- the door, one heavy blow; loops), eased in from where he stood. Each blow: a heavy metal hit on the door, and
  -- inside the lift the view jolts.
  local e0=A.bangT or 0
  if not A.bangT then A.bangFrom=Rig.Snapshot(A) end
  A.bangT=e0+dt
  -- (Dec 23b) the whole crew is in and the doors are closing: the blows run on the server's plan, the same for everyone.
  -- Utilities.MartyLiftBang plays their sound, the jolt of the door and cabin and the dip of the light (it goes on after
  -- this floor is gone); here he only acts them. No plan (someone was left behind) = the loop as before.
  local plan=LiftBang.Plan()
  if plan then
   -- (Dec 23e) his whole body, hands on the real door leaves, feet nailed down, staring at you (MartyLiftBang.Act)
   LiftBang.Act(A,plan.hits,now-plan.at,e0,workspace.CurrentCamera.CFrame.Position)
  else Anim.Bang.Blend(A,A.bangT,math.clamp(A.bangT/.35,0,1)) end
  for _,n in Order do A.cur[n]=A.bones[n].Transform end
  local door=A.pos+Vector3.new(0,5.2,2.45)
  for _,h in plan and {} or Anim.Bang.Hits(e0,A.bangT) do
   Fear.Cue('metal',{at=door,vol=h.heavy and 2.2 or 1.5,speed=h.heavy and .6 or .72,near=10,far=120,life=3,muffle=false})
   Fear.Cue('impact',{at=door,vol=h.heavy and 1.4 or .9,speed=.8,near=10,far=120,life=3})
   if h.heavy then Fear.Cue('rattle',{at=door,vol=1,near=8,far=80,life=3}) end
   local me=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
   if me and (me.Position-door).Magnitude<16 then jolt(h.heavy and 2 or 1.1);Fear.Beat(h.heavy and 1.4 or .9) end
  end
  local me=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
  if me then local d=(A.pos-me.Position).Magnitude;Fear.Threat('chase',math.clamp(1.15-d/70,.55,1),.4) end
 elseif state=='Chase' then
  -- (Nov 22) THE FINAL CHASE: the sprint (Config.MartyF4Poses R1..R16), driven by the ground he covers; standing
  -- still for a beat first, head up, looking straight at you
  -- (Nov 22 b, Ryan: 'make his running smooth') the cycle runs off a SMOOTHED ground speed (network updates no
  -- longer make it stutter) and the 16 keys are blended linearly, so there is no hitch on each key
  local sp=floor:GetAttribute('MartySpeed') or 0
  local v=moved/math.max(dt,1/240)
  A.runV=(A.runV or v)+(v-(A.runV or v))*(1-math.exp(-dt*14)) -- (Dec 23b: was 6; his speed is smooth now, so his legs match it)
  -- (Dec 24, THE LIFT SCENE) his time rate (the server's LiftSceneRate): in slow motion he covers little ground but it is
  -- still the full sprint, seen slowly. pv = the speed his pose is for; the cycle goes on with the ground he covers
  local rate=math.clamp(floor:GetAttribute('LiftSceneRate') or 1,.1,1);local slowMo=rate<.97
  if A.rate~=rate then A.rate=rate;A.model:SetAttribute('Rate',rate) end
  local runStart=A.phase
   local pv=slowMo and math.clamp(A.runV/rate,11,14.25) or A.runV
  if pv>1.2 then
   local NF=Poses.RunFrames or 4
   local b0=A.phase
   -- (Dec 23b) starting and stopping: shorter, lower steps out of (and back into) standing, not a full sprint in slow motion
   local gait=math.clamp(pv/9,0,1)^.7
   A.phase+=(speed<0 and -1 or 1)*(slowMo and math.max(A.runV,1.3) or A.runV)*dt/(2*Poses.RunStride*SCALE*math.max(gait,.4))
   local x=(A.phase%1)*NF;local i=math.floor(x);local u=x-i
    local A1,B1=A.tf['R'..(i+1)],A.tf['R'..((i+1)%NF+1)]
    local A0,B2=A.tf['R'..((i-1)%NF+1)],A.tf['R'..((i+2)%NF+1)]
    if A1 and B1 then
     -- (Nov 30, Ryan: 'make martys run as realistic as possible') the keys are joined by a smooth curve (a Bezier
     -- through each key, handles from the keys either side) instead of straight lines: the limbs speed up and slow
     -- down through each key like a real swing, instead of changing direction with a jolt on every key
     local want={}
     for _,n in Order do
      local p0,p1,p2,p3=A0 and A0[n] or A1[n],A1[n],B1[n],B2 and B2[n] or B1[n]
      local c1=p1*CFrame.identity:Lerp(p0:Inverse()*p2,1/6)
      local c2=p2*CFrame.identity:Lerp(p3:Inverse()*p1,1/6)
      local q1,q2,q3=p1:Lerp(c1,u),c1:Lerp(c2,u),c2:Lerp(p2,u)
      want[n]=q1:Lerp(q2,u):Lerp(q2:Lerp(q3,u),u)
      if gait<1 and A.tf.StandRun[n] then want[n]=A.tf.StandRun[n]:Lerp(want[n],gait) end
     end
    -- (Nov 25 g / Nov 26, Ryan: 'his whole arms should move - his first half moves but the other doesn't'; 'improve his
    -- running, a bit more movement from his upper arm') a sprinter's arms: the shoulder swings ~45-60 deg each way and
    -- the elbow works with it - tighter as the arm drives forward, opening as it goes back. The sprint keys swung the
    -- shoulder only ~31 deg and held the elbow nearly fixed, so the arm read as a stiff L. On top of the keys now: the
    -- shoulder swings 20 deg further each way and the elbow +-16, in step with the stride (left arm furthest forward
    -- at R10), eased in with his speed. Hinge axes measured on the rig.
    local k=math.clamp(pv/8,0,1)
    local ph=2*math.pi*(A.phase%1)
    local swL=math.cos(ph-2*math.pi*.5625);local swR=math.cos(ph-2*math.pi*.0625)
    if want.LeftUpperArm then want.LeftUpperArm=want.LeftUpperArm*CFrame.fromAxisAngle(SHOULDER_L,math.rad(20)*k*swL) end
    if want.RightUpperArm then want.RightUpperArm=want.RightUpperArm*CFrame.fromAxisAngle(SHOULDER_R,-math.rad(20)*k*swR) end
    if want.LeftLowerArm then want.LeftLowerArm=want.LeftLowerArm*CFrame.fromAxisAngle(ELBOW_L,math.rad(16)*k*swL) end
    if want.RightLowerArm then want.RightLowerArm=want.RightLowerArm*CFrame.fromAxisAngle(ELBOW_R,math.rad(16)*k*swR) end
    do local open=smooth((pv-1.2)/2.5);openUp(want,open,open) end -- (Dec 23e) arms clear of his body
    -- (Nov 29, Ryan: 'the running is much better but it still feels a bit off - look online') what real runs have and the
    -- keys lacked (run-cycle references: Animation Mentor, AnimSchool, Game Developer 'Animating the run cycle'):
    --   * the body is never level: lowest just after each footfall (the 'down'), highest in the flight between steps
    --   * a little side-to-side weight shift over the planted foot
    --   * the chest turns against the hips - the shoulder of the forward arm comes forward with it
    --   * the head stays steady and on target while all of that moves under it
    --   * the whole body leans into the run from the feet, more the faster he goes
     -- (Nov 30, Ryan: 'make martys run as realistic as possible - research') from sprint biomechanics (Wikipedia
     -- 'Biomechanics of sprint running'; Clark et al. 2020 'Whip from the hip'; Clark et al. 2025 top-speed angular
     -- kinematics; Nagahara 2018 trunk motion):
     --   * a step is a SHORT ground contact (~35%) and a LONGER flight: the body dips quickly under the planted foot
     --     and floats up through the flight (not an even up-and-down)
     --   * the PELVIS turns with the swinging leg (~8 deg each way) and drops a little on the side of the leg in the
     --     air; the CHEST turns the other way (the arms counter the legs) and the head stays level and on target
     --   * the trunk leans forward from the hips, more while he is still picking up speed (acceleration lean)
     --   * he banks into turns like any runner, and no two strides are exactly alike
     local st=(A.phase*2)%1 -- 0 = a foot strikes (the footstep sound)
     local stepN=math.floor(A.phase*2)
     if A.stepN~=stepN then A.stepN=stepN;A.stepJit=1+math.noise(stepN*.73,1.3)*.16 end
     local jit=A.stepJit or 1
     local CONTACT=.36
     local y
     if st<CONTACT then y=-math.sin(math.pi*st/CONTACT)
     else local u2=(st-CONTACT)/(1-CONTACT);y=4*u2*(1-u2)*.62 end
     A.bob=.12*k*jit*(y+.12)
     A.sway=.015*k*math.sin(ph) -- (Nov 30 b, Ryan: 'a tad less swaying') was .045
     local acc=((A.runV or 0)-(A.prevRunV or A.runV or 0))/math.max(dt,1/240);A.prevRunV=A.runV
     A.accLean=(A.accLean or 0)+(math.clamp(acc/30,0,1)-(A.accLean or 0))*(1-math.exp(-dt*4))
     A.lean=math.rad(3)*k+math.rad(6)*A.accLean
     local yr=0;if A.lastYawRun then yr=math.atan2(math.sin(A.yaw-A.lastYawRun),math.cos(A.yaw-A.lastYawRun))/math.max(dt,1/240) end
     A.lastYawRun=A.yaw
     A.bank=(A.bank or 0)+(math.clamp(yr*(A.runV or 0)*.008,-.12,.12)-(A.bank or 0))*(1-math.exp(-dt*6))
     local pelvis=math.rad(6)*k*swL
     local drop=math.rad(1.8)*k*math.sin(ph)
     if want.LowerTorso then want.LowerTorso=want.LowerTorso*CFrame.Angles(0,pelvis,drop) end
     local twist=math.rad(7)*k*swR-pelvis
     local hipLean=math.rad(5)*k+math.rad(4)*A.accLean
     if want.UpperTorso then want.UpperTorso=want.UpperTorso*CFrame.Angles(-hipLean,twist,-drop*.6) end
     if want.Head then want.Head=want.Head*CFrame.Angles(hipLean+A.lean*.7,-(twist+pelvis)*.9,-drop*.4-A.bank*.6) end
    -- (Nov 29) the near miss: at arm's length he swipes for you - arms only, the legs keep running (.45 s)
    if A.lunge and A.tf.Reach then
     local lu=(os.clock()-A.lunge)/.45
     if lu>=1 then A.lunge=nil else
      local kk=math.sin(math.pi*lu)
      for _,n in {'LeftUpperArm','LeftLowerArm','LeftHand','RightUpperArm','RightLowerArm','RightHand'} do if want[n] and A.tf.Reach[n] then want[n]=want[n]:Lerp(A.tf.Reach[n],kk) end end
     end
    end
    drive(A,want,30,dt)
   end
   if slowMo and math.floor(A.phase*2)~=math.floor(b0*2) then
    -- (Nov 29, research - Outlast 2's chase audio: pursuer steps are exaggerated so he always feels close) the nearer he
    -- is, the heavier and louder each footfall, and it carries further down the halls
    local me=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
    local dm=me and (A.pos-me.Position).Magnitude or 999;local near=math.clamp(1-dm/95,0,1)^1.4 -- (Dec 1, Ryan: 'his footsteps approach you - the closer, the louder')
    -- (R62) the first two steps of a chase start low, then he is at full weight
    A.chaseSteps=(A.chaseSteps or 0)+1;local soft=(A.chaseSteps==1 and .4 or A.chaseSteps==2 and .7 or 1)*(slowMo and .35 or 1) -- (Dec 24: Utilities.LiftScene plays the slow steps)
    local st=Instance.new('Sound');st.SoundId=STEP_C;st.Volume=(.55+2.6*near)*soft;st.PlaybackSpeed=Pitch.Get(.72-.1*near);st.RollOffMinDistance=16+14*near;st.RollOffMaxDistance=220;st.Parent=A.feetAtt;st:Play()
    if dm<28 then Fear.Cue('whomp',{at=A.feetAtt,vol=(.5+1.2*(1-dm/28))*soft,speed=.36,exact=true,near=8,far=60,life=1.2}) end
    if me then pcall(ChaseFx.Footfall,(A.pos-me.Position).Magnitude) end
    task.delay(1.5,function()st:Destroy()end)
   end
  else
   -- (Dec 23b) standing at the lift he looks in at someone, then turns his head to the next one before he goes (the
   -- server's MartyLook: where he looks)
   local want=A.tf.StandRun;local look=floor:GetAttribute('MartyLook')
   local y=0
   if typeof(look)=='Vector3' then
    local rel=feetCF(A.pos,A.yaw):PointToObjectSpace(look);y=math.clamp(math.atan2(-rel.X,-rel.Z),-1.15,1.15)
   end
   A.lookY=(A.lookY or 0)+(y-(A.lookY or 0))*(1-math.exp(-dt*7))
   if math.abs(A.lookY)>.01 then
    want=table.clone(want);want.Head=want.Head*CFrame.Angles(0,A.lookY*.72,0);want.UpperTorso=want.UpperTorso*CFrame.Angles(0,A.lookY*.28,0)
   end
   drive(A,want,8,dt);A.bob,A.sway,A.lean,A.bank=nil,nil,nil,nil;A.lastYawRun=nil
  end
  local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
  local cam0=workspace.CurrentCamera
  -- (Dec 5, Ryan: 'when you leave the room only play the loud noise once you SEE him') research (Alien: Isolation's
   -- threat-aware mix, Doors' Rush): an unseen hunter is TOLD by sound - distant, placed, quieter, building - and the
   -- loud stinger is saved for the moment of contact. So in the core hunt the chase hit + pulse wait until he has been
   -- on your screen; until then you only hear him coming (his steps, a far-off roar)
   local huntNow=floor:GetAttribute('HuntAt')~=nil and not floor:GetAttribute('PowerBackAt') and not floor:GetAttribute('ChaseAt')
   if root then local d=(A.pos-root.Position).Magnitude;Fear.Threat('chase',math.clamp(1.15-d/70,.55,1),.4);if not floor:GetAttribute('LiftSceneEnd') then Pulse.Near('chase',math.min(d,46),.3) end;if Fear.QUIET then Fear.Quiet(.5) elseif not huntNow or A.huntSeen then Fear.Music(math.clamp(1.2-d/80,.45,1),.6) end end
  -- (Nov 22 c, Ryan: 'the scariest part should be the chase back to the elevator') the lamps fail where he runs: every
  -- light he passes under sags and stutters, and catches again behind him
  flickerNear(A.pos,dt)
  -- (Nov 26, Ryan: 'I didn't see him when I got caught outside') the core hunt: a dim red glow rides on him so you see
  -- him coming down the hall in the dark (his eyes burn too: MartyGlow), and a far-off roar from where he appears
  do
   local ha=floor:GetAttribute('HuntAt')
   local hunting=ha~=nil and not floor:GetAttribute('PowerBackAt') and not floor:GetAttribute('ChaseAt')
   -- (Nov 30, Ryan: 'he shouldn't be glowing but he SHOULD GLITCH A LOT, and make the camera slightly startle') no glow:
   -- he glitches near constantly while he hunts (below), and your view flinches when he comes and when you first see him
   if A.huntLight then A.huntLight:Destroy();A.huntLight=nil end
   A.hunting=hunting
   if hunting and A.roared~=ha then A.roared=ha;A.huntSeen=nil;Fear.Cue('roar',{at=A.feetAtt,vol=.75,speed=.5,near=14,far=220,life=4,fadeAfter=2.5}) end -- (Dec 5: the far-off telegraph only - no jolt until you see him)
   if hunting and not A.huntSeen and onScreen(A) then A.huntSeen=true;jolt(2.8);hit(.8)
     -- (Dec 2, Ryan: 'he still roars at you') he stops dead and ROARS at you (Utilities.MartyRoar), then glitches forward
     A.roarAt=os.clock();A.roarHold=A.model:GetPivot();A.roarFrom=Rig.Snapshot(A);A.roarVel=Vector3.new(-math.sin(A.yaw),0,-math.cos(A.yaw))*math.min(A.runV or 0,30);A.roarOut=nil;A.roarHit=nil;A.gNext=os.clock()+Roar.LEN+.1;A.lookTick=Roar.LEN
    end
  end
  -- (Nov 22 d, Ryan: 'he should glitch out when he runs after you') every second or two, for a fifth of a second, he
  -- breaks: wrong poses, a jump sideways, frames dropping, a crackle - then he is running again
  -- (Nov 22 e) the burst is the shared signal-break (Utilities.MartyGlitchFx, keep=true): frozen frame, tearing
  -- sideways, dark afterimages, a crackle - then he snaps back to where he really is, still running
  -- (Dec 4 c, Ryan: 'he SHOULD NOT turn different colours while running - complete removal') no bursts while he runs
  if false and (sp>.5 or A.hunting) and not A.burst then
   A.gNext=A.gNext or os.clock()+2
   if A.hunting and A.gNext-os.clock()>1.2 then A.gNext=os.clock()+.3 end
   if A.hunting and os.clock()>=A.gNext then
    -- hunting: a break every 0.4-1.2 s, a proper tear (his body AND your screen when close) half the time
    A.gNext=os.clock()+.4+math.random()*.8
    local big=math.random()<.5
    local a=A;A.burst=GlitchFx.new(A,{len=big and (.22+math.random()*.12) or (.08+math.random()*.06),keep=true,loud=big and root~=nil and (A.pos-root.Position).Magnitude<40,quiet=not big,att=A.feetAtt,setAlpha=function(k) fade(a,k) end,onScreen=function() return onScreen(a) end})
   elseif os.clock()>=A.gNext then
    -- (Nov 23 c, Ryan: 'the glitch is fine but it's overdoing it') a tick every 2.5-5 s, mostly a silent dropped
    -- frame on HIM; a proper tear (crackle, your screen) only 1 in 4, and only when he is close
    A.gNext=os.clock()+2.5+math.random()*2.5
    local big=math.random()<.25 and root and (A.pos-root.Position).Magnitude<30
    local a=A;A.burst=GlitchFx.new(A,{len=big and (.2+math.random()*.08) or (.06+math.random()*.04),keep=true,loud=big,quiet=not big,att=A.feetAtt,setAlpha=function(k) fade(a,k) end,onScreen=function() return onScreen(a) end})
   end
  end
  if A.burst and A.burst:Step(dt) then A.burst=nil end
  -- (Dec 1, Ryan: 'other monstrous sounds... if you look back have him glitch out - very seamless, horror, a GREY glitch')
  -- closing in he stops sounding like a man: a low snarl, a throat-tearing screech, a guttural roar - the nearer he
  -- is, the more often (licensed PSE pools, pitched down). Look back at him and he breaks: the picture eases into
  -- grey (no hard cut - it bleeds in over a few frames and out again when you look away), his body flickers ash-grey
  -- and he tears and stutters for as long as you watch him.
  if sp>.5 and root then
   local dd=(A.pos-root.Position).Magnitude
   if not Fear.QUIET and dd<45 then
    A.mon=(A.mon or 1.5)-dt
    if A.mon<=0 then
     local c=math.clamp(1-dd/45,0,1)
     A.mon=(3.6-2.2*c)+math.random()*1.2
     local r=math.random()
     if r<.45 then Fear.Cue('growl',{at=A.feetAtt,vol=1+.8*c,speed=.38+math.random()*.08,near=6,far=110,life=3,fadeAfter=1.6,fadeTime=.5})
     elseif r<.75 then Fear.Cue('screech',{at=A.feetAtt,vol=.7+.7*c,speed=.5+math.random()*.08,near=6,far=110,life=2,fadeAfter=.8,fadeTime=.3})
     else Fear.Cue('roar',{at=A.feetAtt,vol=1.1+.8*c,speed=.48+math.random()*.06,near=8,far=160,life=3,fadeAfter=1.4,fadeTime=.5}) end
    end
   end
   local looking=dd<80 and onScreen(A)
  
   if looking then
    A.lookTick=(A.lookTick or 0)-dt
    if false and (not A.lookWas or A.lookTick<=0) and not A.burst then
     A.lookTick=.22+math.random()*.3
     local a=A;A.burst=GlitchFx.new(A,{len=(A.lookWas and (.1+math.random()*.12) or (.3+math.random()*.12)),keep=true,loud=not A.lookWas,quiet=A.lookWas,att=A.feetAtt,setAlpha=function(kk) fade(a,kk) end,onScreen=function() return onScreen(a) end})
    end
    -- (Dec 4 c) no static when you look back: the glitch is only for vanishing
    A.lookWas=true
   else A.lookWas=false end
  else A.lookT=0 end
  -- (Nov 22 d, Ryan: 'when Marty is running there should be a lot of sound effects') his breath rasping as he runs, and
  -- the building rattling and scraping round him
  if sp>.5 then
   A.rasp=(A.rasp or .6)-dt
   if not Fear.QUIET and A.rasp<=0 then A.rasp=1.2+math.random()*.9;Fear.Cue('growl',{at=A.feetAtt,vol=.9,speed=.5+math.random()*.1,near=6,far=90,life=3,fadeAfter=1.4,fadeTime=.5}) end
   if not Fear.QUIET and math.random()<dt*.4 then Fear.Cue(math.random()<.5 and 'scrape' or 'rattle',{at=A.pos+Vector3.new(0,4,0),vol=.75,near=8,far=100,life=4,fadeAfter=2}) end
   -- (Nov 24 c, Ryan: 'add him whispering to himself and more SFX during the chase') he mutters as he runs - a
   -- reverberant whisper riding on him, never the same take twice (headphones: you can hear where he is) - and the
   -- building takes it: walls bang as he goes past, a metal hit now and then, lamps crackle over him
   A.whis=(A.whis or 1.2)-dt
   if not Fear.QUIET and A.whis<=0 then
    A.whis=2.4+math.random()*1.8;A.mut=2.2
    local long=math.random()<.5
    Fear.Cue('whisper',{at=A.feetAtt,vol=1,speed=.82+math.random()*.12,near=5,far=55,life=3.2,fadeAfter=2.2,fadeTime=.8,startAt=long and math.random()*4 or nil})
   end
   -- (Nov 24 c) his face while he hunts (FACS rig): the snarl, and his mouth working while he whispers
   if A.fp then
    -- (Nov 24 d: the Blender face poses) the snarl, and his jaw working while he whispers
    A.mut=math.max(0,(A.mut or 0)-dt)
    local c=os.clock();local talk=A.mut>0 and (.05+.13*math.abs(math.sin(c*10.5))*(.5+.5*math.noise(c*3,1.7))) or 0
    -- (Nov 29, Ryan: 'when Marty runs at you he should have a normal expression - only his teeth out if he gets you')
    Rig.FaceMix(A,{stare=.35,jaw=talk,funnel=A.mut>0 and .2+.25*math.abs(math.sin(c*7)) or 0})
   elseif A.fc then
    A.mut=math.max(0,(A.mut or 0)-dt)
    local w={} -- (Nov 29: a normal face while he runs - no snarl)
    if A.mut>0 then local c=os.clock();w.JawDrop=.06+.16*math.abs(math.sin(c*10.5))*(.5+.5*math.noise(c*3,1.7));w.Funneler=.15+.2*math.abs(math.sin(c*7)) end
    Rig.Expr(A,w)
   end
   -- (Dec 2) the roar overrides his run pose and holds him where he stood; when it ends he snaps back to where
   -- he really is with a glitch burst (seamless: it reads as him glitching toward you)
   if A.roarAt then
    local re=os.clock()-A.roarAt
    if re<Roar.LEN then
     if A.burst then A.burst:Finish();A.burst=nil end
     Roar.Step(A,re,{from=A.roarFrom});A.model:PivotTo(A.roarHold+A.roarVel*(.12*(1-math.exp(-re/.12))));A.roarLast=Rig.Snapshot(A);A.roarPiv=A.model:GetPivot() -- (Dec 12, agent scream) eased in from his stride, and he skids to a stop (~.4 s) instead of freezing mid-step
     if not A.roarHit and re>=Roar.HIT then A.roarHit=true;Roar.Sound(A.feetAtt) end
    else
     A.roarAt=nil;local a=A;if A.roarLast then A.roarOut={at=os.clock(),snap=A.roarLast,piv=A.roarPiv} end
     A.burst=nil
    end
   end
   -- (Dec 12, agent scream) out of the roar: the run takes him back over .4 s from the roar's last frame (no pop), and he
   -- closes the ground he lost while roaring over .55 s with his stride sped up to match (no foot slide, no teleport)
   if A.roarOut and not A.roarAt then
    local o=A.roarOut;local w=os.clock()-o.at
    if w>=.55 then A.roarOut=nil else
     if w<.4 then Rig.BlendFrom(A,o.snap,w/.4,{ease=Rig.Ease.smooth}) end
     local live=A.model:GetPivot();local want=o.piv:Lerp(live,Rig.Ease.inOut(w/.55))
     local gap=(live.Position-want.Position).Magnitude
     A.phase+=math.max(0,(o.gap or gap)-gap)/(2*Poses.RunStride*SCALE);o.gap=gap
     A.model:PivotTo(want)
    end
   end
   if not Fear.QUIET and math.random()<dt*.35 then Fear.Cue('knock',{at=A.pos+Vector3.new(0,3.5,0),vol=1,speed=.7,near=8,far=90,life=2}) end
   if not Fear.QUIET and math.random()<dt*.15 then Fear.Cue('metal',{at=A.pos+Vector3.new(0,4,0),vol=.8,speed=.75,near=10,far=110,life=3}) end
   if not Fear.QUIET and math.random()<dt*.25 then Fear.Cue('elec',{at=A.pos+Vector3.new(0,9,0),vol=.7,near=6,far=60,life=1.5}) end
  end
  -- Sample after the held roar pose and its catch-up, including the extra phase on recovery.
  if not slowMo and not snapped and not A.roarAt and moved>.001 and RunSteps.Contact(runStart,A.phase) then
   local footPos=A.roarOut and A.model.PrimaryPart.Position or A.pos
   local distance=root and (footPos-root.Position).Magnitude or 999
   RunSteps.Strike(footPos,feetCF(A.pos,A.yaw).RightVector,A.phase,distance)
   if root then pcall(ChaseFx.Footfall,distance,Fear.QUIET) end
  end
  -- (Nov 22 e, Ryan: 'during the chase more sound effects - research past horror games') a layered chase mix in the
  -- way the big ones do it (Alien: Isolation's threat-driven mix, Outlast's chase beds, the old heartbeat trick) -
  -- every layer tied to how close he really is, all from the licensed PSE/APM pools (Utilities.MartyFear):
  --   * the drone under everything climbs in pitch as he closes in (and sinks again as you pull away)
  --   * close behind you (< 16 studs) you hear HIM breathing - fast, ragged, right at your back
  --   * under his feet: wet slaps through the standing water, the odd pipe hissing as he tears past it
  --   * ahead of you in the dark the building answers: a slam off to one side, metal rattling - you never know if
  --     the way ahead is clear
  --   * a near miss (< 7 studs): the rush of air as he grabs for you
  if sp>.5 then
   local rootP=root and root.Position
   local d=rootP and (A.pos-rootP).Magnitude or 99
   local close=math.clamp(1-(d-6)/50,0,1)
   if F and F.rumble then F.rumble.PlaybackSpeed=F.rumble.PlaybackSpeed+((.72+.5*close)-F.rumble.PlaybackSpeed)*(1-math.exp(-dt*2)) end
   if d<16 and not Fear.QUIET then
    A.nb=(A.nb or 0)-dt
    if A.nb<=0 then A.nb=.5+math.random()*.25;Fear.Cue('exhale',{at=A.feetAtt,vol=.45+.5*(1-d/16),speed=1.25+math.random()*.15,near=3,far=30,life=2,fadeAfter=.55,fadeTime=.2}) end
    -- (Nov 24 c) right on you: his whisper slips into one ear (headphones), side picked from where he actually is
    A.earW=(A.earW or 0)-dt
    if A.earW<=0 and cam0 then
     A.earW=3.5+math.random()*2
     local side=cam0.CFrame.RightVector:Dot(A.pos-rootP)>=0 and 1 or -1
     Fear.Ear('whisper',side,{vol=.75,speed=.8+math.random()*.08,life=2.4,fadeAfter=1.5,fadeTime=.6})
    end
   end
   A.wet=(A.wet or 1.5)-dt
   if not Fear.QUIET and A.wet<=0 then A.wet=.9+math.random()*1.4;Fear.Cue(math.random()<.7 and 'water' or 'hiss',{at=A.pos+Vector3.new(0,.5,0),vol=.6,speed=.9+math.random()*.2,near=6,far=70,life=3,fadeAfter=1.2}) end
   A.ahead=(A.ahead or 4)-dt
   if not Fear.QUIET and A.ahead<=0 and rootP and cam0 then
    A.ahead=3.5+math.random()*3
    local lv=Vector3.new(cam0.CFrame.LookVector.X,0,cam0.CFrame.LookVector.Z);if lv.Magnitude>.1 then lv=lv.Unit else lv=Vector3.new(0,0,-1) end
    local side=Vector3.new(-lv.Z,0,lv.X)*(math.random()<.5 and -1 or 1)
    Fear.Cue(math.random()<.55 and 'impact' or 'rattle',{at=rootP+lv*(18+math.random()*14)+side*(6+math.random()*8)+Vector3.new(0,3,0),vol=.65,speed=.75+math.random()*.2,near=10,far=110,life=4,fadeAfter=2})
   end
   if Fear.QUIET then elseif d<7 and not A.nearMiss then A.nearMiss=true;Fear.Cue('suck',{vol=.55,speed=1.4,muffle=false,life=2,fadeAfter=.8,fadeTime=.3}) elseif d>12 then A.nearMiss=nil end
   pcall(ChaseFx.Step,d,dt)
   -- (Nov 29) you are still sprinting and he is right behind: he swipes and just misses (once per close pass)
   local myV=root and Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z).Magnitude or 0
   if d<5.5 and d>2.5 and myV>11 and not A.swiped then
    A.swiped=true;A.lunge=os.clock();pcall(ChaseFx.Jolt)
    if not Fear.QUIET then Fear.Cue('whoosh',{vol=.9,speed=1.15,muffle=false,life=2,fadeAfter=.6,fadeTime=.25}) end
   elseif d>10 then A.swiped=nil end
  end
  -- the first time you SEE him coming: your breath catches - and then you are panting
  if not A.sawYou and onScreen(A) then A.sawYou=true;-- (Nov 30 b: no gasp / pant when you see him)
   Fear.Threat('chase',1,5) end
 elseif state=='Kill' then
  -- someone is caught: if it is YOU, the death cut (Utilities.MartyDeathCut) has its own copy of him in front of
  -- your face, so this one is hidden; everyone else sees him holding them, bent over their face
  if floor:GetAttribute('MartyKillUserId')==player.UserId then fade(A,0)
  else
   -- (Nov 22 e, Ryan: 'Marty shall hold them by their neck so other people can see') his right hand round their
   -- neck, holding them up off the floor at arm's length (Hold1); after 3 s he draws them in to his face (Hold2) -
   -- the server moves them with his hand, every screen poses them hanging there (heldStep). His arm is dead steady
   -- (Nov 22 f, Ryan: 'his fingers go up and down, I don't like that').
   local kAt=floor:GetAttribute('MartyKillAt') or now
   local want=(now-kAt<1.15) and (A.tf.Hold1 or A.tf.Reach) or (A.tf.Hold2 or A.tf.Close) -- (Nov 26 b: 1.15, server HOLD_IN)
   drive(A,want,now-kAt<.45 and 16 or 4,dt)
   A.bones.Head.Transform=A.cur.Head*CFrame.Angles(0,0,math.rad(math.sin(now*1.3)*4))
   -- watching him take someone: a hit for you too (once per catch, if you can see it)
   local uid=floor:GetAttribute('MartyKillUserId')
   if A.killSeen~=uid and onScreen(A) then A.killSeen=uid;Fear.Sting(.7,{len=2.4}) end
   -- what you hear when someone else is caught: his rasp, and them, struggling for breath
   if A.killHeard~=uid then
    A.killHeard=uid
    Fear.Cue('growl',{at=A.feetAtt,vol=1,speed=.45,near=8,far=110,life=4,fadeAfter=2.5})
    local vp=Players:GetPlayerByUserId(uid);local vr=vp and vp.Character and vp.Character:FindFirstChild('HumanoidRootPart')
    if vr then Fear.Cue('pant',{at=vr,vol=1,near=6,far=80,life=4,fadeAfter=2.6}) end
   end
  end
 elseif state=='Walking' then
  -- his walk advances with the ground he covers: one cycle = two steps = 2*Stride metres
  local b0=A.phase
  A.phase+=moved/(2*Poses.Stride*SCALE)
  drive(A,sampleWalk(A,A.phase),18,dt)
  A.headK=math.max(0,A.headK-dt*1.5)
  -- a footfall on each step (the contact keys, at phase 0 and 0.5)
  -- (Nov 21 c) after he says your name on the radio, for a while he walks without a sound
  local silent=(floor:GetAttribute('MartySilentUntil') or 0)>now
  if math.floor(A.phase*2)~=math.floor(b0*2) and not silent then
   local st=Instance.new('Sound');st.SoundId=STEP_C;st.Volume=.75;st.PlaybackSpeed=Pitch.Get(.66+.03);st.RollOffMinDistance=8;st.RollOffMaxDistance=85;st.Parent=A.feetAtt;st:Play()
   task.delay(2,function()st:Destroy()end)
  end
 elseif state=='Frozen' then
  -- caught in a beam: he stops dead mid-step; only his head slowly cocks over
  local want=sampleWalk(A,A.phase)
  A.headK=math.min(1,A.headK+dt*.45)
  want.Head=want.Head:Lerp(A.tf.Tilt.Head,smooth(A.headK))
  drive(A,want,22,dt)
 elseif state=='Neck' then
  -- stared at too long: everything else stays dead still while the head keeps turning, slowly at first, then
  -- further than a neck can go - and a dry creak with it
  -- (Nov 21 d, Ryan) the body stays dead still; ONLY the head turns, exactly 180 degrees round its own neck (it
  -- ends facing straight backwards), slow to start then smooth; ONE long dry crack as it goes - nothing else
  if not A.neck then
   A.neck={t=0,from={}}
   for _,n in Order do A.neck.from[n]=A.cur[n] end
   local head=Instance.new('Attachment');head.Name='HeadSnd';head.Parent=A.model.PrimaryPart;head.WorldPosition=A.bones.Head.TransformedWorldCFrame.Position
   local x=Instance.new('Sound');x.SoundId=CRACK2;x.Volume=.85;x.PlaybackSpeed=.78;x.RollOffMinDistance=6;x.RollOffMaxDistance=70;x.Parent=head
   task.delay(.12,function() if x.Parent then x:Play() end end);task.delay(5,function()head:Destroy()end)
  end
  A.neck.t+=dt
  local u=math.clamp(A.neck.t/2.1,0,1);u=u*u*u*(u*(u*6-15)+10)
  for _,n in Order do A.cur[n]=A.neck.from[n];A.bones[n].Transform=A.neck.from[n] end
  -- turn the head about the vertical through its own pivot, in world space, then hand that back as its Transform
  local hb=A.bones.Head
  local base=hb.TransformedWorldCFrame*A.neck.from.Head:Inverse() -- the head's frame before its own Transform
  local pivot=hb.TransformedWorldCFrame.Position
  local turn=CFrame.new(pivot)*CFrame.Angles(0,math.pi*u,0)*CFrame.new(-pivot)
  local t=base:Inverse()*turn*hb.TransformedWorldCFrame
  hb.Transform=t;A.cur.Head=t
 elseif state=='Glitch' then
  -- (Nov 21 d) stared at again after his neck: he stutters on the spot - poses snapping, jumping sideways, frames
  -- dropping, static - and then he is gone (the server hides him after GLITCH_SECONDS)
  A.gt=(A.gt or 0)+dt
  if A.gt>=1/15 then
   A.gt=0
   local keys={'Stand','Tilt','Reach','Close','Lean','Neck'};local k=keys[math.random(1,#keys)]
   for _,n in Order do A.cur[n]=A.tf[k][n];A.bones[n].Transform=A.cur[n] end
   local side=Vector3.new(math.cos(A.yaw),0,-math.sin(A.yaw))
   A.model:PivotTo(A.model:GetPivot()+side*(math.random()-.5)*.9)
   fade(A,1) -- (Dec 17 martymech) photosensitivity: no blinking out (was ~15 Hz); the poses still stutter
  end
  if not A.glitchSnd then A.glitchSnd=true;local x=sound(STATIC,.55,.8,A.feetAtt,1.5);task.delay(.5,function()if x.Parent then x:Stop() end end) end
 elseif state=='Lean' then
  -- just back out of the dark, much closer, bent towards you (he is already there when the lamps come up)
  drive(A,A.tf.Lean,snapped and 1000 or 26,dt)
  A.headK=0
  if snapped then
   -- (Nov 22 c) the building, not a stinger: something heavy shifts somewhere, and his breath
   Fear.Cue('impact',{at=A.feetAtt,vol=.6,speed=.7,near=10,far=120,life=5})
   local y=Instance.new('Sound');y.SoundId=BREATH_TONE;y.Volume=.3;y.TimePosition=4;y.RollOffMinDistance=6;y.RollOffMaxDistance=60;y.Parent=A.feetAtt;y:Play()
   task.delay(2.4,function() for i=1,15 do if not y.Parent then break end;y.Volume*=.8;task.wait(.04) end;y:Destroy() end)
  end
 elseif state=='Grab' then
  local gAt=floor:GetAttribute('MartyGrabAt') or now
  local u=now-gAt
  -- (Nov 22 c, Ryan: 'remove when he jumps on you') his hands come up to you slowly - no lunge
  drive(A,A.tf.Reach,u<.6 and 4 or 2,dt)
 else
  -- standing: still, head bowed and cocked (eased in from whatever he was doing)
  drive(A,A.tf.Stand,4,dt)
  A.headK=math.max(0,A.headK-dt*.6)
 end
 report(A)
end

local function greyHl(rig) local h=rig.model:FindFirstChild('GlitchGrey');if not h then h=Instance.new('Highlight');h.Name='GlitchGrey';h.FillColor=Color3.fromRGB(100,102,104);h.FillTransparency=1;h.OutlineTransparency=1;h.DepthMode=Enum.HighlightDepthMode.Occluded;h.Adornee=rig.model;h.Parent=rig.model end;return h end -- (Dec 1: he drains to grey on a broken frame)
------------------------------------------------------------------ the one behind you (this screen only)
-- (Nov 21 c, Ryan: 'not only in that room - spread them out on floor 4, multiple times') "don't look back", anywhere
-- on the floor, up to three times for each player: whenever you stand still with your back to a room for a while -
-- most of all when you are bent over one of the on-screen jobs - he is standing right at your shoulder, arms
-- hanging dead, head bowed down over you. You HEAR him first: slow, deep breathing, right behind your head.
-- Nothing happens until you turn round. Then: the hit, a jolt, the lamps dip - and in the dip he is gone.
-- Walk away without turning and the breathing simply fades. Never while the real one is close.
local behind={count=0,last=-999,spots={},a=nil,look=0}
-- (Nov 23, Ryan: 'it happens wayy too often... quality over quantity') ONCE a run, and not before 2 minutes into the jobs
local MAX_BEHIND,BEHIND_GAP=1,120
local function behindStep(floor,now,dt)
 local char=player.Character;local root=char and char:FindFirstChild('HumanoidRootPart');local cam=workspace.CurrentCamera
 if not root or not cam then return end
 local stage=floor:GetAttribute('Stage');local opened=floor:GetAttribute('ServerDoorOpenAt');local back=floor:GetAttribute('PowerBackAt')
 local a=behind.a
 -- (Dec 5, Ryan: 'you know how he breathes and looks at you? make him do that on floor 4 AND floor 5') the same scare
 -- runs on Floor 5 too (once per floor): there it comes while you are working any job, a minute or more in
 local f5=floor:GetAttribute('EncounterId')=='Level5'
 if behind.floorRef~=floor then behind.floorRef=floor;behind.count=0;behind.spots={};behind.floorAt=os.clock();behind.last=-999 end
 if not a then
  if behind.count>=MAX_BEHIND or os.clock()-behind.last<BEHIND_GAP or back or player:GetAttribute('EHInVent')~=nil then return end
  if f5 then
   -- (Dec 12, Ryan: 'only scares on floor 5 are in the lift to floor 4, keep the peek') Config.Level5.TaskScares
   if not require(RS.Game.Shared.Config.Level5).TaskScares then behind.look=0;return end
   local Led=require(RS.Game.Shared.Utilities.ScareLedger)
   if Led.Used('behind5') or os.clock()-behind.floorAt<60 or player:GetAttribute('EHActiveInteraction')==nil then behind.look=0;return end
   if root.AssemblyLinearVelocity.Magnitude<3 then behind.look+=dt else behind.look=0 end
   if behind.look<1.2 then return end
   behind.look=0
   behind.ledger='behind5'
  else
  behind.ledger='behind'
  -- (Nov 24) jobs only: the red phase has its own three beats and nothing else (server MartyFloor4)
  -- (Nov 26, Ryan: 'the jumpscare at the lever task: make the player look behind, THEN trigger') at the breaker levers
  -- he comes as soon as you are working them (not only 2 minutes into the jobs)
  local nearBreaker=false
  for i=1,5 do local h=floor:FindFirstChild('BreakerHit'..i,true);if h and h:IsA('BasePart') and (h.Position-root.Position).Magnitude<10 then nearBreaker=true;break end end
  -- (Nov 29, Ryan: 'DON'T have a jumpscare for the 5 levers task, but for everything else it's possible') never at the
  -- breaker levers; working any other job (a job window open) he can come straight away, otherwise 2 minutes in
  behind.lever=false
  if nearBreaker then behind.look=0;return end
  local onJob=player:GetAttribute('EHL4Task')~=nil
  if not (stage=='Jobs' and type(opened)=='number' and (workspace:GetServerTimeNow()-opened>120 or onJob) and not floor:GetAttribute('BlackoutAt')) then return end
  if require(script.Parent.MartyF4Scares).Busy() or require(RS.Game.Shared.Utilities.ScareLedger).Used('behind') then return end
  local pos=floor:GetAttribute('MartyPos');local st=floor:GetAttribute('MartyState')
  local far=typeof(pos)~='Vector3' or st=='Hidden' or st=='Gone' or (pos-root.Position).Magnitude>30
  if not far then behind.look=0;return end
  for _,p in behind.spots do if (p-root.Position).Magnitude<25 then return end end
  -- standing still (or working on a job) - longer if you are only standing
  local working=player:GetAttribute('EHL4Task')~=nil or behind.lever or (stage=='Reboot' and floor:GetAttribute('RebootStartedAt'))
  if root.AssemblyLinearVelocity.Magnitude<3 then behind.look+=dt else behind.look=math.max(0,behind.look-dt*3) end
  if behind.look<(working and 1.2 or 4) then return end
  behind.look=0
  end
  local lv=cam.CFrame.LookVector;local bk=Vector3.new(lv.X,0,lv.Z);if bk.Magnitude<.2 then return end;bk=bk.Unit
  -- there has to be room behind you (never inside a wall or a machine)
  local p=RaycastParams.new();p.FilterType=Enum.RaycastFilterType.Exclude;p.FilterDescendantsInstances={char,cam}
  if workspace:Raycast(root.Position,-bk*3.4,p) or workspace:Raycast(root.Position+Vector3.new(0,2,0),-bk*3.4,p) then return end
  local feet=grounded(floor,root.Position-Vector3.new(0,3,0)-bk*2.4)
  local rig=Rig.Build(CFrame.lookAt(feet,feet+bk),Poses.Poses);if not rig then return end
  for _,x in rig.model:GetDescendants() do if x:IsA('BasePart') then x.CanQuery=false;x.CanTouch=false end end
  rig.model.Name='MartyF4Behind';rig.model.Parent=workspace;Rig.Set(rig,'Behind');Rig.Eyes(rig,EYE*.6)
  local att=Instance.new('Attachment');att.Parent=rig.model.PrimaryPart;att.WorldPosition=rig.bones.Head.TransformedWorldCFrame.Position
  local br=Instance.new('Sound');br.SoundId=BREATH;br.Looped=true;br.Volume=0;br.PlaybackSpeed=.9;br.RollOffMinDistance=2;br.RollOffMaxDistance=22;br.Parent=att;br:Play()
  local eq=Instance.new('EqualizerSoundEffect');eq.HighGain=-6;eq.MidGain=-1;eq.LowGain=1;eq.Parent=br
  behind.a={rig=rig,br=br,placed=os.clock(),from=root.Position,att=att}
  -- (Nov 22 f, Ryan: 'when you are doing tasks and Marty is behind you add a whoosh or an unsettling sound') the
  -- air moves at the back of your neck as he arrives
  Fear.Cue('whoosh',{at=att,vol=.7,speed=1.5,near=3,far=24,life=2,fadeAfter=.9,fadeTime=.4})
  -- (Nov 26) a slow creak right at your back: something to turn round for
  task.delay(.9,function() if behind.a and not behind.a.caught then Fear.Cue('creak',{at=att,vol=1.1,speed=.75,near=3,far=30,life=3,fadeAfter=2}) end end)
  behind.a_bk=bk
  -- (Nov 23 b, headphones) the plant goes quiet, and the breath is in ONE ear, right behind your head
  Fear.Duck(6,.15)
  local ear=math.random()<.5 and -1 or 1
  task.delay(.35,function() Fear.Ear('exhale',ear,{vol=1,life=3}) end)
  task.delay(2.6,function() if behind.a and not behind.a.caught then Fear.Ear('exhale',ear,{vol=.9,life=3,speed=.9}) end end)
  behind.count+=1;behind.last=os.clock();table.insert(behind.spots,root.Position);require(RS.Game.Shared.Utilities.ScareLedger).Take(behind.ledger or 'behind')
  return
 end
 local rig=a.rig
 -- (Nov 30, Ryan: 'when he pops up behind you he just appears and it's not scary - PLEASE make it scary, do research')
 -- the reveal is now a beat, not an instant (Doors / FNAF / Pressure all do the same: a delay the player fills with
 -- dread, then ONE sudden sound+motion): you turn and he is standing there, head bowed, and the breathing STOPS -
 -- dead silence for a third of a second. Then his head SNAPS up into your face with his mouth torn open, he lurches
 -- at you, the sting and the jolt hit together, his whole face glitches - and he breaks up and is gone.
 if a.reveal then
  local e=os.clock()-a.reveal
  local hb=rig.bones.Head
  local function aimHead(extra)
   hb.Transform=CFrame.identity
   local W=hb.TransformedWorldCFrame;local pv=W.Position
   local to=cam.CFrame.Position-pv;local fwd=a.fwd
   if to.Magnitude<.1 then return end
   local ax=fwd:Cross(to.Unit);local ang=math.acos(math.clamp(fwd:Dot(to.Unit),-1,1))
   local rot=ax.Magnitude>1e-3 and CFrame.fromAxisAngle(ax.Unit,ang) or CFrame.identity
   local turn=CFrame.new(pv)*rot*(extra or CFrame.identity)*CFrame.new(-pv)
   hb.Transform=W:Inverse()*turn*W
  end
  if e<.22 then -- (Dec 1: 'he stays a bit too long') shorter beat
   -- the beat: still, silent, head bowed
   return
  end
  if not a.snapped then
   a.snapped=true
   local hp=hb.TransformedWorldCFrame.Position
   Fear.Scare(hp,1.35,'behind');hit(1.1);jolt(4.5)
   -- (Dec 1, Ryan: 'a weird sound I don't like, it doesn't fit') no extra scream or crackle - just the hit
   localDipAt=os.clock();player:SetAttribute('EHTorchDipAt',os.clock())
  end
  -- the lurch: 1.3 studs at you in a tenth of a second
  local u=math.clamp((e-.22)/.08,0,1)
  rig.model:PivotTo(a.pivot0+a.toYou*(1.3*(1-(1-u)^3)))
  -- his face: snapped up at you, then torn about frame by frame
  if e<.5 then
   a.gAcc=(a.gAcc or 0)+dt
   if not a.gRot or a.gAcc>=a.gNext then
    a.gAcc=0;a.gNext=({1/30,1/20,1/12})[math.random(1,3)]
    local r=function(x) return math.rad((math.random()-.5)*2*x) end
    local g=e>.32
    a.gRot=g and CFrame.Angles(r(24),r(32),r(20)) or CFrame.identity
    a.gFace=g and (math.random()<.6 and 1.08 or math.random()*.3) or 1.08
    a.gOff=false -- (Dec 17 martymech) photosensitivity: no blinking out (was up to 30 Hz)
    if g then Fear.Static(true,.2+math.random()*.15) end
    greyHl(rig).FillTransparency=1 -- (Dec 4 c) no grey / colour flashes on him, ever
   end
   aimHead(a.gRot);pcall(Rig.Face,rig,a.gFace);Rig.Eyes(rig,1)
   for _,x in rig.parts do x.LocalTransparencyModifier=a.gOff and 1 or 0 end
   return
  end
  Fear.Static(false)
  a.reveal=nil;a.caught=os.clock()
  a.gfx=GlitchFx.new(rig,{len=.26,att=a.att,quiet=true,setAlpha=function(k) for _,x in rig.parts do x.LocalTransparencyModifier=1-k end;Rig.Eyes(rig,k) end,onScreen=function() return true end,dip=function() localDipAt=os.clock();player:SetAttribute('EHTorchDipAt',os.clock()) end})
  return
 end
 if a.caught then
  if a.gfx and a.gfx:Step(dt) then a.gfx=nil;if rig.model.Parent then rig.model:Destroy() end end
  if not a.gfx and os.clock()-a.caught>DIP then behind.a=nil end
  return
 end
 -- the breathing swells in slowly, so you notice it before you understand it
 local t=os.clock()-a.placed
 a.br.Volume=math.min(.45,t/4*.45)
 if t>1.5 then Fear.Beat(math.min(1.4,.5+t*.12)) end
 -- keep him at your back while you stay put (a shuffle of your feet does not leave him behind)
 local head=rig.bones.Head.TransformedWorldCFrame.Position
 local d=head-cam.CFrame.Position
 -- (Nov 26) only once you have really turned round to face him (not a glance to the side)
 local turned=not behind.a_bk or Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z).Unit:Dot(behind.a_bk)<-.35
 if turned and cam.CFrame.LookVector:Dot(d.Unit)>.62 and d.Magnitude<12 then
  -- you turned round: there he is
  -- (Nov 22 c) no hit, no jolt: the breathing just STOPS, the lamps sag - and he is not there
  -- (Nov 22 f, Ryan: 'you need a SUDDEN SOUND for each') the stab and the shriek, and he breaks up in front of you
  a.reveal=os.clock();a.br:Stop();Fear.Duck(2,.05)
  rig.parts=rig.parts or (function() local l={};for _,x in rig.model:GetDescendants() do if x:IsA('BasePart') then table.insert(l,x) end end;return l end)()
  a.pivot0=rig.model:GetPivot();a.fwd=behind.a_bk or a.pivot0.LookVector
  local ty=-d;a.toYou=Vector3.new(ty.X,0,ty.Z).Magnitude>.1 and Vector3.new(ty.X,0,ty.Z).Unit or -a.fwd
 elseif (root.Position-a.from).Magnitude>8 or t>16 then
  -- you walked off without ever turning round: the breathing fades out, and he was never there
  task.spawn(function() local v=a.br.Volume;for i=1,20 do a.br.Volume=v*(1-i/20);task.wait(.04) end;rig.model:Destroy() end)
  behind.a=nil
 end
end

-- (Dec 20 cleanup) the old run-at-you scare (runStep) was cut on Nov 23 and is removed; run.r stays nil (the busy checks read it).
local run={count=0,stageDone={},r=nil}

------------------------------------------------------------------ footsteps that are not yours
-- (Nov 21 b) in the dark your own steps have an echo a few paces behind you - a little late and a little heavier -
-- and when you stop, it takes one more step than you do. Only while he is far away (so it is never him).
local echo={dist=0,last=nil,moving=false,stoppedAt=nil,extra=false}
local function echoStep(floor,now,dt)
 local bAt=floor:GetAttribute('BlackoutAt');if type(bAt)~='number' or floor:GetAttribute('PowerBackAt') or now-bAt<6 then return end
 local char=player.Character;local root=char and char:FindFirstChild('HumanoidRootPart');local h=char and char:FindFirstChildOfClass('Humanoid')
 if not root or not h or player:GetAttribute('EHInVent')~=nil then return end
 local pos=floor:GetAttribute('MartyPos')
 if typeof(pos)=='Vector3' and (pos-root.Position).Magnitude<34 then echo.last=root.Position;return end
 local p=Vector3.new(root.Position.X,0,root.Position.Z)
 local step=echo.last and (p-echo.last).Magnitude or 0;echo.last=p
 local function play()
  local back=root.CFrame.LookVector;back=Vector3.new(back.X,0,back.Z)
  local at=root.Position-Vector3.new(0,2.8,0)-back.Unit*7
  local att=Instance.new('Attachment');att.WorldPosition=at;att.Parent=workspace.Terrain
  local st=Instance.new('Sound');st.SoundId=STEP_C;st.Volume=.28;st.PlaybackSpeed=Pitch.Get(.82+.03);st.RollOffMinDistance=5;st.RollOffMaxDistance=40;st.Parent=att;st:Play()
  task.delay(2,function()att:Destroy()end)
 end
 if step>.02 and h.FloorMaterial~=Enum.Material.Air then
  echo.moving=true;echo.stoppedAt=nil;echo.extra=false
  echo.dist+=step
  if echo.dist>3.1 then echo.dist=0;task.delay(.34,play) end
 elseif echo.moving then
  echo.moving=false;echo.stoppedAt=os.clock()
 end
 -- you stopped: one more step behind you, a beat later
 if echo.stoppedAt and not echo.extra and os.clock()-echo.stoppedAt>.85 then echo.extra=true;play() end
end

------------------------------------------------------------------ Round 3 (Nov 21 c, Ryan: 'we need more')

-- (1) CROSSING: during the jobs, looking down a hall, he walks out of the control room door, across the hall and
-- into the dark opening opposite - and half way across, without breaking step, his head turns to you.
local crossing=nil
local function crossStep(floor,now,dt)
 if crossing and crossing.done then return end
 local opened=floor:GetAttribute('ServerDoorOpenAt')
 if floor:GetAttribute('Stage')~='Jobs' or type(opened)~='number' or workspace:GetServerTimeNow()-opened<50 then return end
 local cam=workspace.CurrentCamera;local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 if not cam or not root then return end
 local mf=floor:FindFirstChild('MartyF4');local list=mf and mf:FindFirstChild('Crossings');if not list then return end
 if not crossing then
  for _,c in list:GetChildren() do
   local from=c.Position;local to=c:GetAttribute('To');if typeof(to)~='Vector3' then continue end
   local mid=(from+to)/2
   local rp=root.Position
   -- you are in that hall, well along it, looking towards the crossing
   local inHall=math.abs(rp.Z-mid.Z)<7 and math.abs(rp.X)>26 and math.abs(rp.X)<84
   local d=(mid+Vector3.new(0,4,0))-cam.CFrame.Position
   if inHall and cam.CFrame.LookVector:Dot(d.Unit)>.9 and d.Magnitude<70 then
    local a=localRig(CFrame.lookAt(grounded(floor,from),grounded(floor,from)+(to-from)),'W1')
    if a then crossing={a=a,from=grounded(floor,from),to=grounded(floor,to),t=0,phase=0,side=(rp.X>0 and 1 or -1),turn=0};return end
   end
  end
  return
 end
 local c=crossing;local a=c.a
 local len=(c.to-c.from).Magnitude
 c.t+=dt
 local dist=math.min(len,c.t*walkSpeed())
 local p=c.from:Lerp(c.to,dist/len)
 moveRig(a,CFrame.lookAt(p,p+(c.to-c.from)))
 c.phase=dist/(2*Poses.Stride*SCALE)
 local want=sampleWalk(a,c.phase)
 -- the head comes round to you over the middle of the crossing, and stays on you as he walks on
 local u=dist/len;c.turn+=((u>.35 and u<.9) and 1 or 0)*dt*1.1;c.turn=math.min(1,c.turn)
 drive(a,want,20,dt)
 -- (turned in WORLD space about the up axis through his head, whatever the bone's own axes are)
 local fwd=(c.to-c.from);fwd=Vector3.new(fwd.X,0,fwd.Z).Unit
 local look=cam.CFrame.Position-p;look=Vector3.new(look.X,0,look.Z).Unit
 local yawTo=math.atan2(fwd:Cross(look).Y,fwd:Dot(look))
 local th=math.clamp(yawTo,-1.45,1.45)*smooth(c.turn)*.85
 if math.abs(th)>.001 then
  local hb=a.bones.Head;local T=hb.TransformedWorldCFrame
  local desired=CFrame.new(T.Position)*CFrame.Angles(0,th,0)*T.Rotation
  hb.Transform=hb.Transform*(T:Inverse()*desired)
 end
 if dist>=len then a.model:Destroy();c.done=true end
end

-- (2) THE LOCKER: the first time you are in the Locker Room during the jobs, three slow knocks from inside a locker -
-- and his badge on the handle next to it starts to swing, as if the door behind it had just moved.
local knock=nil
local function knockStep(floor,now,dt)
 if knock and knock.done and not knock.swing then return end
 local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');if not root then return end
 local mf=floor:FindFirstChild('MartyF4');local clues=mf and mf:FindFirstChild('Clues');local badge=clues and clues:FindFirstChild('MartyBadge')
 if not badge then return end
 if not knock then
  if floor:GetAttribute('Stage')~='Jobs' or floor:GetAttribute('BlackoutAt') then return end
  local rp=root.Position
  if rp.X>24 and rp.X<56 and rp.Z>-119 and rp.Z<-104 and (rp-badge.Position).Magnitude<14 then
   knock={done=true,t0=os.clock()}
   local att=Instance.new('Attachment');att.WorldPosition=badge.Position+Vector3.new(-.6,.6,.9);att.Parent=workspace.Terrain
   for k=0,2 do task.delay(.6+k*.62+(k==2 and .25 or 0),function()
    local snd=Instance.new('Sound');snd.SoundId=KNOCK;snd.Volume=.55;snd.PlaybackSpeed=1.7-k*.05;snd.RollOffMinDistance=4;snd.RollOffMaxDistance=40
    local eq=Instance.new('EqualizerSoundEffect');eq.HighGain=-8;eq.MidGain=-2;eq.LowGain=2;eq.Parent=snd
    snd.Parent=att;snd:Play()
   end) end
   task.delay(5,function()att:Destroy()end)
   -- the badge swings from its hook: a pendulum that dies away
   local hook=badge.Position+Vector3.new(0,1.1,0)
   local parts={badge};for _,d in badge:GetDescendants() do if d:IsA('BasePart') then table.insert(parts,d) end end
   local home={};for _,p in parts do home[p]=p.CFrame end
   knock.swing={hook=hook,parts=parts,home=home,start=os.clock()+2.4}
  end
  return
 end
 local sw=knock.swing
 if sw then
  local t=os.clock()-sw.start
  if t<0 then return end
  local ang=.22*math.exp(-t/1.8)*math.sin(t*4.6)*math.min(1,t/.25)
  local pivot=CFrame.new(sw.hook)*CFrame.Angles(0,0,ang)*CFrame.new(-sw.hook)
  for _,p in sw.parts do if p.Parent then p.CFrame=pivot*sw.home[p] end end
  if t>9 then for _,p in sw.parts do if p.Parent then p.CFrame=sw.home[p] end end;knock.swing=nil end
 end
end

-- (3) THE CHAIR: leave the Break Room and come back - the chair that was pulled out is now turned to face the door
-- you walk in through. (It only ever moves while nobody on this screen is looking at it.)
local chair=nil
local function chairStep(floor,now,dt)
 if chair and chair.done then return end
 local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local cam=workspace.CurrentCamera;if not root or not cam then return end
 local dress=floor:FindFirstChild('Dressing');local br=dress and dress:FindFirstChild('BreakRoom');if not br then return end
 chair=chair or {state='wait'}
 local inRoom=root.Position.X>89 and root.Position.X<121 and root.Position.Z>-137 and root.Position.Z<-104
 if chair.state=='wait' then if inRoom and floor:GetAttribute('Stage')=='Jobs' then chair.state='seen' end
 elseif chair.state=='seen' then if not inRoom then chair.state='away';chair.awayAt=os.clock() end
 elseif chair.state=='away' then
  if inRoom then chair.state='seen' return end
  if os.clock()-chair.awayAt>8 then
   local c=nil;for _,x in br:GetChildren() do if x:GetAttribute('MartyMoved') then c=x end end
   if not c then chair.done=true;return end
   local cf=c:GetPivot();local d=cf.Position-cam.CFrame.Position
   local visible=d.Magnitude<70 and cam.CFrame.LookVector:Dot(d.Unit)>.5
   if not visible then
    local door=Vector3.new(88,cf.Y,-128)
    local face=CFrame.lookAt(cf.Position,Vector3.new(door.X,cf.Y,door.Z))
    -- (the stack chair's seat faces its -Z: turn it so the seat faces the door, square to the floor)
    c:PivotTo(face*CFrame.Angles(0,math.pi,0))
    chair.done=true
   end
  end
 end
end

-- (4) THE LAST LIGHT: when the power comes back, the last lamp to come on is the one over where he stood - and for
-- a moment, as it warms up, he is still standing under it. Then, as it reaches full, he is not.
local reveal=nil
local function revealStep(floor,now,dt)
 local pAt=floor:GetAttribute('PowerBackAt');local last=floor:GetAttribute('MartyLastPos')
 if type(pAt)~='number' or typeof(last)~='Vector3' or (reveal and reveal.done) then return end
 local back=now-pAt
 if back<SWEEP-.4 then return end
 if not reveal then
  local cam=workspace.CurrentCamera
  local feet=grounded(floor,last)
  local look=cam and Vector3.new(cam.CFrame.Position.X,feet.Y,cam.CFrame.Position.Z) or feet+Vector3.new(0,0,-1)
  local a=localRig(CFrame.lookAt(feet,look),'Stand')
  if not a then reveal={done=true};return end
  reveal={a=a}
  for _,x in a.model:GetDescendants() do if x:IsA('BasePart') then x.LocalTransparencyModifier=0 end end
  Rig.Eyes(a,0)
 end
 local a=reveal.a
 local k=1-smooth((back-(SWEEP+.35))/.45)
 for _,x in a.model:GetDescendants() do if x:IsA('BasePart') then x.LocalTransparencyModifier=1-k end end
 if k<=0 then a.model:Destroy();reveal.done=true end
end

------------------------------------------------------------------ the camera feed (before the blackout)
local feed=nil
-- (R62) the feed's fixed spots are written for the floor as authored; it plays about 150 studs higher. The lift dock tells how far.
local function feedShift(floor)
 local anchors=floor:FindFirstChild('Anchors');local dock=anchors and anchors:FindFirstChild('ElevatorDock')
 return dock and dock.Position-Vector3.new(0,-130,-8) or nil
end
local function feedBuild(f)
 local floor=f.floor;local mf=floor:FindFirstChild('MartyF4');local cc=mf and mf:FindFirstChild('CCTV')
 local camPart=cc and cc:FindFirstChild('Camera');local spot=cc and cc:FindFirstChild('WallSpot')
 if not camPart or not spot then return nil end
 local shift=feedShift(floor);if not shift then return nil end
 -- the desk CRT in the Monitoring Room (the one nearest the radio desk)
 local screen,bd=nil,math.huge
 for _,c in f.crts do local d=(c.Position-shift-Vector3.new(99,-126,-66)).Magnitude;if d<bd then screen,bd=c,d end end
 if not screen or bd>6 then return nil end
 -- (R62) the picture is copied once: wait until you are in the room, so the hall behind it has streamed in
 local me=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 if not me or (me.Position-screen.Position).Magnitude>22 then return nil end
 local tpl=player.PlayerGui:FindFirstChild('MartyF4CCTV');if not tpl then return nil end
 local gui=tpl;gui.Adornee=screen;gui.Enabled=true
 local vf=gui.Bg.Feed
 vf:ClearAllChildren()
 local wm=Instance.new('WorldModel');wm.Parent=vf
 local cam=Instance.new('Camera');cam.FieldOfView=62;cam.CFrame=camPart.CFrame;cam.Parent=vf;vf.CurrentCamera=cam
 -- the hall as the camera sees it: architecture and dressing in a box around the shot
 local lo,hi=shift+Vector3.new(28,-131,-137),shift+Vector3.new(92,-113,-119)
 local function inBox(p) return p.X>lo.X and p.X<hi.X and p.Y>lo.Y and p.Y<hi.Y and p.Z>lo.Z and p.Z<hi.Z end
 local n=0
 for _,root in {floor:FindFirstChild('Architecture'),floor:FindFirstChild('Dressing'),floor:FindFirstChild('Services'),floor:FindFirstChild('LightingGroups'),floor:FindFirstChild('RoomPipework')} do
  if root then for _,d in root:GetDescendants() do
   if d:IsA('BasePart') and d.Transparency<.9 and inBox(d.Position) and n<900 then
    local c=d:Clone();for _,k in c:GetChildren() do if not (k:IsA('SurfaceAppearance') or k:IsA('SpecialMesh') or k:IsA('Decal') or k:IsA('Texture')) then k:Destroy() end end
    c.Anchored=true;c.Parent=wm;n+=1
   end
  end end
 end
 -- him, facing the wall
 local a=Rig.Build(spot.CFrame,Poses.Poses)
 if a then a.model.Parent=wm;Rig.Set(a,'Wall1');Rig.Eyes(a,0) end
 return {gui=gui,vf=vf,wm=wm,cam=cam,spot=spot,screen=screen,shift=shift,a=a,ghosts={},next=0,gone=false,staticUntil=0}
end
local function inHallB(p) return p.X>36 and p.X<90 and p.Z>-136 and p.Z<-120 end
local function ghostOf(fd,p)
 local g=fd.ghosts[p]
 if g and g.Parent then return g end
 local c=p.Character;if not c then return nil end
 local was=c.Archivable;c.Archivable=true
 local ok,copy=pcall(function()return c:Clone()end)
 c.Archivable=was
 if not ok or not copy then return nil end
 for _,d in copy:GetDescendants() do if d:IsA('LuaSourceContainer') or d:IsA('Sound') or d:IsA('Humanoid') and false then d:Destroy() elseif d:IsA('BasePart') then d.Anchored=true;d.CanCollide=false end end
 copy.Parent=fd.wm;fd.ghosts[p]=copy
 return copy
end
local function feedStep(f,now,dt)
 local floor=f.floor
 if floor:GetAttribute('BlackoutAt') or (floor:GetAttribute('Stage')~='Jobs') then
  if feed then feed.gui.Enabled=false;feed.vf:ClearAllChildren();feed=nil end
  return
 end
 if not feed then feed=feedBuild(f);if not feed then return end end
 local fd=feed
 -- CCTV runs at a few frames a second
 local g=fd.gui.Bg
 g.Roll.Position=UDim2.fromScale(0,(now*.11)%1.1-.08)
 g.Rec.Visible=math.floor(now*2)%2==0
 if now<fd.next then return end
 fd.next=now+1/7
 g.Time.Text=string.format('03:12:%02d',math.floor(now)%60)
 g.Static.Visible=now<fd.staticUntil
 if g.Static.Visible then for _,c in g.Static:GetChildren() do local v=math.random(30,190);c.BackgroundColor3=Color3.fromRGB(v,v,v) end end
 local me=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 -- (Nov 21 c) CAM 02: once Hall B is done for you, stay and watch the screen - the feed jumps to the camera in this
 -- room: you, at the desk, from behind and above. And him, right behind your chair. Turn round: nobody. The feed is
 -- NO SIGNAL from then on.
 if fd.mode=='cam2' or fd.mode=='nosignal' then
  if fd.mode=='nosignal' then g.Cam.Text='CAM 02  NO SIGNAL';fd.vf.Visible=false;g.Static.Visible=now<fd.staticUntil;return end
  local cam=workspace.CurrentCamera
  if me and fd.me then fd.me:PivotTo(me.CFrame) end
  if me and fd.a2 then
   local lv=cam.CFrame.LookVector;local back=Vector3.new(lv.X,0,lv.Z).Unit
   local feet=me.Position-Vector3.new(0,3,0)-back*2.2
   fd.a2.model:PivotTo(CFrame.lookAt(feet,feet+back)*fd.a2.feet:Inverse()*fd.a2.base)
  end
  -- you turned round (or walked off): static, and it never comes back
  local d=fd.screen.Position-cam.CFrame.Position
  if cam.CFrame.LookVector:Dot(d.Unit)<.2 or d.Magnitude>12 then
   fd.mode='nosignal';fd.staticUntil=now+.6
   local snd=Instance.new('Sound');snd.SoundId=STATIC;snd.Volume=.3;snd.PlaybackSpeed=.9;snd.RollOffMaxDistance=24;snd.Parent=fd.screen;snd:Play();task.delay(2,function()snd:Destroy()end)
  end
  return
 end
 if fd.gone and me and not fd.cam2done then
  local cam=workspace.CurrentCamera;local d=fd.screen.Position-cam.CFrame.Position
  if d.Magnitude<8 and cam.CFrame.LookVector:Dot(d.Unit)>.9 then fd.watch=(fd.watch or 0)+1/7 else fd.watch=0 end
  if fd.watch>2.6 then
   fd.cam2done=true;fd.mode='cam2';fd.staticUntil=now+.45
   -- rebuild the picture: this room, from the corner camera
   local floor=f.floor;local cc=floor.MartyF4.CCTV;local c2=cc:FindFirstChild('Camera2')
   fd.wm:ClearAllChildren()
   local lo,hi=fd.shift+Vector3.new(86,-131,-89),fd.shift+Vector3.new(122,-113,-55)
   local n=0
   for _,root in {floor:FindFirstChild('Architecture'),floor:FindFirstChild('Dressing'),floor:FindFirstChild('LightingGroups'),floor:FindFirstChild('Interactables')} do
    if root then for _,dd in root:GetDescendants() do
     local p=dd:IsA('BasePart') and dd.Position
     if p and dd.Transparency<.9 and p.X>lo.X and p.X<hi.X and p.Y>lo.Y and p.Y<hi.Y and p.Z>lo.Z and p.Z<hi.Z and n<1100 then
      local cl=dd:Clone();for _,k in cl:GetChildren() do if not (k:IsA('SurfaceAppearance') or k:IsA('SpecialMesh') or k:IsA('Decal') or k:IsA('Texture')) then k:Destroy() end end
      cl.Anchored=true;cl.Parent=fd.wm;n+=1
     end
    end end
   end
   fd.cam.CFrame=c2.CFrame;fd.cam.FieldOfView=70
   g.Cam.Text='CAM 02  MONITORING'
   fd.me=ghostOf(fd,player)
   local a=Rig.Build(CFrame.new(me.Position-Vector3.new(0,3,0)),Poses.Poses)
   if a then a.model.Parent=fd.wm;Rig.Set(a,'Behind');Rig.Eyes(a,.2);fd.a2=a end
   local snd=Instance.new('Sound');snd.SoundId=STATIC;snd.Volume=.2;snd.PlaybackSpeed=.65;snd.RollOffMaxDistance=20;snd.Parent=fd.screen;snd:Play();task.delay(2,function()snd:Destroy()end)
  end
 end
 -- once this screen's player has been in the hall, he is gone from the feed for good (a short burst of static)
 if me and inHallB(me.Position) and not fd.gone then fd.gone=true;fd.staticUntil=now+.35;if fd.a then fd.a.model:Destroy();fd.a=nil end end
 -- crew mates in the shot (drawn from where they really are); he is right behind the first one in it
 local walker=nil
 for _,p in Players:GetPlayers() do
  local r=p~=player and p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  if r and inHallB(r.Position) then
   local gh=ghostOf(fd,p)
   if gh then gh:PivotTo(r.CFrame);walker=walker or r end
  elseif fd.ghosts[p] then fd.ghosts[p]:Destroy();fd.ghosts[p]=nil end
 end
 if fd.a and not fd.gone then
  if walker then
   -- (only for the people watching: right behind their friend's back, head bowed over them)
   local back=walker.CFrame.LookVector;back=Vector3.new(back.X,0,back.Z).Unit
   local feet=walker.Position-Vector3.new(0,3,0)-back*2.3
   local cf=CFrame.lookAt(feet,feet+back)
   if not fd.behind then fd.behind=true;fd.staticUntil=now+.2
    -- watching it: a low swell of static from the screen itself
    local s=Instance.new('Sound');s.SoundId=STATIC;s.Volume=.18;s.PlaybackSpeed=.7;s.RollOffMaxDistance=20;s.Parent=fd.screen;s:Play();task.delay(2.5,function()s:Destroy()end)
   end
   fd.a.model:PivotTo(cf*fd.a.feet:Inverse()*fd.a.base);Rig.Set(fd.a,'Stand')
  else
   if fd.behind then fd.behind=false;fd.staticUntil=now+.3;fd.gone=true;fd.a.model:Destroy();fd.a=nil -- (when they leave the shot, so does he - for good)
   else Rig.Set(fd.a,math.floor(now/2.6)%2==0 and 'Wall1' or 'Wall2') end
  end
 end
end

------------------------------------------------------------------ the wrong line on the control room screens
local lines=nil
local function lineStep(f,now)
 local floor=f.floor
 local at=floor:GetAttribute('StayLineAt')
 if type(at)~='number' or floor:GetAttribute('BlackoutAt') then
  if lines then for _,g in lines.guis do g:Destroy() end;lines=nil end
  return
 end
 if not lines then
  lines={guis={},done=false,look=0}
  local tpl=player.PlayerGui:FindFirstChild('MartyF4Line')
  if tpl then
   for _,c in f.crts do
    if c.Position.X>-30 and c.Position.X<30 and c.Position.Z<-74 and c.Position.Z>-118 then -- the control room desks
     local g=tpl:Clone();g.Name='MartyF4LineCopy';g.Adornee=c;g.Enabled=true;g.Parent=player.PlayerGui
     table.insert(lines.guis,g)
    end
   end
  end
 end
 if lines.done then return end
 -- the line blinks its cursor; once you have stood and looked at one up close, it is gone (never again)
 local cam=workspace.CurrentCamera
 for _,g in lines.guis do
  local l=g:FindFirstChild('Line',true)
  if l then l.Text='> [NOW] STAY IN THE CONTROL ROOM'..(math.floor(now*2)%2==0 and '_' or ' ') end
  if cam and g.Adornee then
   local d=g.Adornee.Position-cam.CFrame.Position
   if d.Magnitude<9 and cam.CFrame.LookVector:Dot(d.Unit)>.93 then lines.look+=1/60 end
  end
 end
 if lines.look>.9 then
  lines.done=true
  task.delay(.15,function() if lines then for _,g in lines.guis do g:Destroy() end end end)
 end
end

------------------------------------------------------------------ the building, alive round you (this screen only)
-- (Nov 22 d, Ryan: 'MUCH MORE SFX - unique and unsettling and fitting. make it immersive') somewhere in the plant, never
-- the same kind twice running: metal groaning and being dragged, a chain-link rattle, a tube arcing, a tank booming,
-- pipes gurgling, water dripping, air letting go, a door creaking, a burst of radio static. Placed in the world, 18-45
-- studs off (more often BEHIND you), some up in the ceiling services. Every 6-12 s in the dark; every 16-30 s with
-- the lights on (quieter); never during a cutscene.
local amb={next=nil,recent={}}
local AMB_POOLS={'groan','scrape','rattle','elec','impact','water','drip','hiss','creak','static','groan','scrape'}
local function ambientStep(floor,now,dt)
 local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local cam=workspace.CurrentCamera
 if not root or not cam or player:GetAttribute('EHCinematic') then return end
 local bAt=floor:GetAttribute('BlackoutAt');local back=floor:GetAttribute('PowerBackAt')
 local dark=type(bAt)=='number' and not back
 local chase=floor:GetAttribute('ChaseAt')~=nil and floor:GetAttribute('MartyState')~='Hidden'
 if not amb.next then amb.next=os.clock()+(dark and 4 or 12);return end
 if os.clock()<amb.next then return end
 amb.next=os.clock()+(dark and (6+math.random()*6) or chase and (5+math.random()*4) or (16+math.random()*14))
 local pool
 for _=1,12 do local p=AMB_POOLS[math.random(1,#AMB_POOLS)];if not table.find(amb.recent,p) then pool=p;break end end
 pool=pool or 'groan'
 table.insert(amb.recent,1,pool);while #amb.recent>3 do table.remove(amb.recent) end
 local lv=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z);if lv.Magnitude<.1 then lv=Vector3.new(0,0,-1) end;lv=lv.Unit
 local a=(math.random()<.6 and math.pi or 0)+(math.random()-.5)*2.2
 local dir=(CFrame.Angles(0,a,0)*CFrame.new(lv)).Position
 local at=root.Position+dir*(18+math.random()*27)+Vector3.new(0,(pool=='drip' or pool=='water' or pool=='elec' or pool=='hiss') and 5+math.random()*4 or math.random()*3,0)
 Fear.Cue(pool,{at=at,vol=(dark and .9 or .6)*(.75+math.random()*.35),speed=.8+math.random()*.3,near=10,far=140,life=7,fadeAfter=3.5+math.random()*2})
end

------------------------------------------------------------------ wet footprints to the lift
local function footprints(f)
 local floor=f.floor
 local from=floor:GetAttribute('MartyLastPos');if typeof(from)~='Vector3' then return end
 local dock=nil
 local anchors=floor:FindFirstChild('Anchors');dock=anchors and anchors:FindFirstChild('ElevatorDock')
 local to=dock and dock.Position or Vector3.new(0,-130,-8)
 task.spawn(function()
  local path=PathfindingService:CreatePath({AgentRadius=1.4,AgentHeight=7,AgentCanJump=false})
  local ok=pcall(function()path:ComputeAsync(from+Vector3.new(0,2,0),to)end)
  if not ok or path.Status~=Enum.PathStatus.Success then return end
  local pts={};for _,w in path:GetWaypoints() do table.insert(pts,w.Position) end
  local folder=Instance.new('Folder');folder.Name='MartyF4Prints';folder.Parent=workspace
  local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances={floor:FindFirstChild('Architecture') or floor}
  local dist,side,count=0,1,0
  for i=1,#pts-1 do
   local a,b=pts[i],pts[i+1];local seg=Vector3.new(b.X-a.X,0,b.Z-a.Z);local len=seg.Magnitude
   if len<.01 then continue end
   local dir=seg.Unit
   while dist<len and count<46 do
    local p=a+dir*dist
    local right=Vector3.new(-dir.Z,0,dir.X)
    local at=p+right*side*.42
    local hit=workspace:Raycast(at+Vector3.new(0,3,0),Vector3.new(0,-8,0),rp)
    if hit then
     local fp=Instance.new('Part');fp.Name='Print';fp.Anchored=true;fp.CanCollide=false;fp.CanQuery=false;fp.CanTouch=false;fp.CastShadow=false
     fp.Size=Vector3.new(.55,.02,1.15);fp.Material=Enum.Material.Glass;fp.Color=Color3.fromRGB(26,30,30);fp.Reflectance=.12;fp.Transparency=.38+count*.009
     local mesh=Instance.new('SpecialMesh');mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=fp
     fp.CFrame=CFrame.lookAt(hit.Position+Vector3.new(0,.012,0),hit.Position+Vector3.new(0,.012,0)+dir)*CFrame.Angles(0,math.rad(side*6),0)
     fp.Parent=folder;count+=1
    end
    side=-side;dist+=1.45
   end
   dist-=len
  end
 end)
end

------------------------------------------------------------------ the core room (Utilities.MartyF4Core)
-- (Nov 21 d) pop-ins on the way, pops/peeks in the dark core room, and the run at you if you stay out of the restart
-- zone - its own module; it gets this module's helpers here
local Core=require(script.Parent.MartyF4Core)
local Scares=require(script.Parent.MartyF4Scares)
-- (ChaseFx is required at the top: Dec 4 c) -- (Nov 22 f) the sightline scares while you do the jobs
local kit={
 hit=hit,jolt=jolt,grounded=grounded,
 dip=function() localDipAt=os.clock();player:SetAttribute('EHTorchDipAt',os.clock()) end,
 -- (Nov 22 c) the lamps AND your torch out for a while (MartyF4Core 'lamps')
 dark=function(sec) localDark={t0=os.clock(),len=sec};player:SetAttribute('EHTorchCutStart',os.clock()+.35);player:SetAttribute('EHTorchCutEnd',os.clock()+sec-.9) end,
 -- (Nov 22 d) the strobe: returns the pattern so the scare can show him in the bright beats only; your torch is out
 flash=function(pat,len) flashPat,flashLen=pat or FLASH,len or FLASH_LEN;localFlash=os.clock();player:SetAttribute('EHTorchCutStart',os.clock());player:SetAttribute('EHTorchCutEnd',os.clock()+flashLen-.3);return flashPat,flashLen end,
 busy=function() return behind.a~=nil or run.r~=nil or Scares.Busy() end,
 realClose=function(p) if not A then return false end;if onScreen(A) then return true end;return A.pos~=nil and (A.pos-p).Magnitude<22 end,
 realSeen=function() return A~=nil and A.alpha~=nil and A.alpha>.05 and onScreen(A) end,
}

------------------------------------------------------------------ the core coming back (restart cut)
-- (Nov 22, Ryan: 'in the cutscene where the reactor turns on, make sure the lights fade in') from CoreLightsAt the
-- core's lights warm up over CORE_FADE seconds on this screen (the server sets their final state after)
local CORE_FADE=2.2
local function coreStep(f,now)
 local at=f.floor:GetAttribute('CoreLightsAt');if type(at)~='number' or not f.core then return end
 local t=now-at
 if t<0 or f.coreDone then return end
 local u=math.clamp(t/CORE_FADE,0,1);local k=u*u*u*(u*(u*6-15)+10)
 for _,e in f.core do
  local o=e.obj
  if o.Parent then
   if o:IsA('Light') then
    if not o.Enabled then o.Enabled=true end
    o.Brightness=(e.base or 1)*k
   else
    local lit=o:GetAttribute('LitColor') or Color3.fromRGB(181,194,162)
    o.Color=(e.off or lit):Lerp(lit,k)
    local mat=k>.2 and Enum.Material.Neon or (e.offMat or Enum.Material.SmoothPlastic)
    if o.Material~=mat then o.Material=mat end
   end
  end
 end
 if u>=1 then f.coreDone=true end
end

------------------------------------------------------------------ main loop
------------------------------------------------------------------ held by the neck (every screen)
-- (Nov 22 e, Ryan: 'Marty shall hold them by their neck so other people can see') whoever he has caught
-- (EHMartyHeldAt, the server lifts and anchors them in his hand) hangs there: both hands clawing up at his grip,
-- head forced back, legs kicking - weaker as it goes on. Written in PreSimulation over their animation (the
-- HazardController way), eased in and out.
local HELD_J={Waist={'UpperTorso','Waist'},Neck={'Head','Neck'},LSh={'LeftUpperArm','LeftShoulder'},RSh={'RightUpperArm','RightShoulder'},
 LEl={'LeftLowerArm','LeftElbow'},REl={'RightLowerArm','RightElbow'},LHip={'LeftUpperLeg','LeftHip'},RHip={'RightUpperLeg','RightHip'},
 LKn={'LeftLowerLeg','LeftKnee'},RKn={'RightLowerLeg','RightKnee'}}
local held={} -- [character]={w=,seed=}
local function heldStep(dt)
 local now=workspace:GetServerTimeNow()
 for _,p in Players:GetPlayers() do
  local c=p.Character;if not c then continue end
  local at=p:GetAttribute('EHMartyHeldAt')
  local h=held[c]
  if type(at)=='number' then
   if not h then h={w=0,seed=math.random()*10,j={}};held[c]=h
    for k,v in HELD_J do local part=c:FindFirstChild(v[1]);local m=part and part:FindFirstChild(v[2]);if m and (m:IsA('Motor6D') or m:IsA('AnimationConstraint')) then h.j[k]=m end end -- (R51) both joint types: R15 avatars move to AnimationConstraint joints
   end
   h.at=at;h.w=math.min(1,h.w+dt/.35)
  elseif h then
   h.w-=dt/.4;if h.w<=0 then held[c]=nil;continue end
  else continue end
  local t=now-(h.at or now);local s=h.seed
  -- (Nov 25, Ryan: 'his hands still move like they rock') no more even, looping sway: a short frantic struggle that
  -- gives out by the time he draws you in, then only a tremor (irregular noise, never a rhythm)
  local fight=math.clamp(1-(t-.5)/1.9,0,1)^1.5
  local trem=.12
  local w=h.w*h.w*(3-2*h.w)
  local kick=math.noise(t*6+s,1)*2*fight+math.noise(t*17,s)*trem;local kick2=math.noise(t*5.3+s,2)*2*fight+math.noise(t*15,s+3)*trem
  local claw=math.noise(t*8+s,3)*2*fight+math.noise(t*19,s+5)*trem
  local pose={
   Waist={-8+4*kick,0,0},Neck={24+3*claw,math.sin(t*5+s)*6*fight,0},
   LSh={142+6*claw,0,-12},RSh={146-6*claw,0,12},LEl={98+10*claw,0,0},REl={102-10*claw,0,0},
   LHip={10+22*kick,0,-4},RHip={10-22*kick2,0,4},LKn={-25-20*math.max(0,kick),0,0},RKn={-28-20*math.max(0,-kick2),0,0},
  }
  for k,m in h.j do
   if m.Parent then local v=pose[k];local cf=CFrame.Angles(math.rad(v[1]),math.rad(v[2]),math.rad(v[3]))
    pcall(function() m.Transform=m.Transform:Lerp(cf,w) end)
   end
  end
 end
 for c,_ in held do if not c.Parent then held[c]=nil end end
end

local reverbSet=nil -- (the reverb that was there before this floor)
function M.Start()
 if started or not RunService:IsClient() then return end
 started=true
 pcall(LiftBang.Start)
 pcall(function() require(script.Parent.LiftScene).Start() end) -- (Dec 24) the lift scene, seen and heard
 pcall(function() require(script.Parent.F4Ambience).Start() end) -- (Nov 25) Floor 4's soundscape
 RunService.PreSimulation:Connect(function(dt) pcall(heldStep,math.min(dt,1/20)) end)
 RunService:BindToRenderStep('BlackwaterMartyF4',Enum.RenderPriority.Camera.Value+8,function(dt)
  dt=math.min(dt,1/20)
  local floor=findFloor()
  -- (Dec 5) Floor 5: only the one behind you runs there (and the fear/shake it needs)
  if not floor then
   local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment')
   local f5=nil;if env then for _,x in env:GetChildren() do if x:GetAttribute('EncounterId')=='Level5' then f5=x end end end
   if f5 then pcall(behindStep,f5,workspace:GetServerTimeNow(),dt);pcall(Fear.Step,dt);pcall(shakeStep);return end
  end
  if not floor then
   pcall(Core.Clear);pcall(Scares.Clear);pcall(moodRestore);pcall(Fear.Clear)
   if reverbSet then SoundService.AmbientReverb=reverbSet;reverbSet=nil end
   if F and F.rumble then F.rumble:Destroy();F.rumble=nil end;flick.touched={};localDark=nil
   if F then removeRig();if feed then feed.gui.Enabled=false;feed=nil end;if lines then for _,g in lines.guis do g:Destroy() end;lines=nil end;local p=workspace:FindFirstChild('MartyF4Prints');if p then p:Destroy() end;F=nil end
   return
  end
  if not F or F.floor~=floor then F=index(floor);F.conn=floor.DescendantAdded:Connect(function(d)if F then if F.floor:GetAttribute('BlackoutAt') then task.defer(function() if F and d.Parent then pcall(addOne,F,d) end end) else F.dirty=true end end end) end
  -- (the floor streams in: anything that arrives later is picked up, once, before the lights go)
  if F.dirty and not floor:GetAttribute('BlackoutAt') and os.clock()-F.indexedAt>2 then local c=F.conn;F=index(floor);F.conn=c end
  -- (Nov 23 b, headphones) the concrete halls ring: stone-corridor reverb while you are on this floor
  if not reverbSet then reverbSet=SoundService.AmbientReverb;SoundService.AmbientReverb=Enum.ReverbType.StoneCorridor end
  local now=workspace:GetServerTimeNow()
  pcall(blackoutStep,F,now,dt)
  pcall(coreStep,F,now)
  do local okM,errM=pcall(martyStep,floor,now,dt);if not okM and M._lastErr~=errM then M._lastErr=errM;warn('[ElevatorHorror] martyStep: '..tostring(errM)) end end -- (Dec 4 c: errors are reported once, never silent)
  if floor:GetAttribute('MartyState')~='Chase' then pcall(flickerNear,nil,dt) end
  -- (Nov 22 c) the moment the final chase starts: the lamps sag once, a relay clunks somewhere, and under everything
  -- a low hollow rumble that stays until it is over
  pcall(function()
   local ca=floor:GetAttribute('ChaseAt')
   -- (Nov 25 f) the core hunt (out of the core room mid-restart) starts the same way
   local ha=floor:GetAttribute('HuntAt')
   if type(ha)=='number' and F.huntSeen~=ha and now-ha<3 then
    F.huntSeen=ha;Fear.Threat('chase',.9,4) -- (Nov 25 g: no lamp dip or clunk - just him coming)
   end
   if type(ca)=='number' and F.chaseSeen~=ca and now-ca<3 then
    F.chaseSeen=ca;localDipAt=os.clock();player:SetAttribute('EHTorchDipAt',os.clock())
     pcall(function() require(script.Parent.LiftScene).Blink() end) -- (Dec 25) tape and one blink: the chase is on
    if not Fear.QUIET then Fear.Cue('clunk',{vol=.8,speed=.8,life=4}) end;Fear.Threat('chase',.9,4)
   end
   local st=floor:GetAttribute('MartyState')
   local live=(type(ca)=='number' and (st=='Chase' or st=='Kill' or st=='Vanish' or (st=='Hidden' and now-ca<120)))
    or (type(ha)=='number' and not floor:GetAttribute('PowerBackAt') and (st=='Chase' or st=='Kill' or st=='Vanish'))
   if live and not Fear.QUIET and not F.rumble then
    local s=Instance.new('Sound');s.SoundId=Fear.POOLS.rumble[math.random(1,#Fear.POOLS.rumble)];s.Looped=true;s.Volume=0;s.Parent=SoundService;s:Play();F.rumble=s
   end
   if F.rumble then
    local want=live and .38 or 0
    F.rumble.Volume+=(want-F.rumble.Volume)*(1-math.exp(-dt*(live and .8 or 1.5)))
    if not live and F.rumble.Volume<.01 then F.rumble:Destroy();F.rumble=nil end
   end
  end)
  pcall(grabStep,floor,now,dt)
  -- (Nov 23 b, Ryan: 'I collided with him and it got me after a bit') the chase catch is decided by what YOU see: the
  -- moment your body touches the one on your screen, tell the server (Floors.MartyFloor4 checks it and catches you)
  pcall(function()
   if floor:GetAttribute('MartyState')~='Chase' or not A or not A.pos or (A.alpha or 0)<.5 then return end
   local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');if not root then return end
   local feet=root.Position-Vector3.new(0,3,0)
   if Vector3.new(feet.X-A.pos.X,0,feet.Z-A.pos.Z).Magnitude<3.2 and math.abs(feet.Y-A.pos.Y)<5 and os.clock()-(F.touchAt or 0)>.3 then
    F.touchAt=os.clock()
    local net=RS.Game:FindFirstChild('Network');local r=net and net:FindFirstChild('MartyF4Touch');if r then r:FireServer() end
   end
  end)
  -- (Nov 25 g, Ryan: 'when you go out of the room MARTY should come after you - there shouldn't be that weird stuff,
  -- only he comes to you') out of the core room while the restart runs: no local scare starts (one already on
  -- screen finishes) - only the real Marty (server core hunt)
  local outCore=false
  do
   local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
   outCore=root~=nil and floor:GetAttribute('Stage')=='Reboot' and floor:GetAttribute('RebootStartedAt')~=nil
    and not floor:GetAttribute('PowerBackAt') and not Core.InRoom(root.Position)
  end
  if outCore then
   if Core.Busy() then pcall(Core.Clear) end
   if Scares.Busy() then pcall(Scares.Clear) end
  end
  -- (a local scare never starts on top of a core-room one)
  local coreBusy=Core.Busy() or Scares.Busy()
  if behind.a or (not outCore and not coreBusy) then pcall(behindStep,floor,now,dt) end
  if not outCore then pcall(crossStep,floor,now,dt) end
  -- (Nov 23 b, Ryan: 'throughout jumpscares he should NEVER RUN AT YOU') the run-at-you is gone (runStep removed Dec 20)
  if not outCore then
   pcall(Core.Step,floor,now,dt,kit)
   pcall(Scares.Step,floor,now,dt,kit,not Core.Busy() and not behind.a and not run.r and not (A and onScreen(A)))
  end
  -- (Nov 22) the heart: faster and louder the nearer the real one is (more if he is walking at you in the dark)
  pcall(function()
   local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
   local pos=floor:GetAttribute('MartyPos');local st=floor:GetAttribute('MartyState')
   if root and typeof(pos)=='Vector3' and st and st~='Hidden' and st~='Gone' then
    local d=(pos-root.Position).Magnitude
    Fear.Threat('marty',math.clamp(1-(d-6)/55,0,1)*(st=='Walking' and 1 or .85),.4)
    if not floor:GetAttribute('LiftSceneEnd') then Pulse.Near('marty',d,.3) end -- (Dec 25) the lift scene has its own
   end
   if floor:GetAttribute('BlackoutAt') and not floor:GetAttribute('PowerBackAt') then Fear.Threat('dark',.22,.4) end
   if (floor:GetAttribute('MartyGrabUserId'))==player.UserId and not F.gasped then F.gasped=true;Fear.Gasp(1);Fear.Threat('grab',1,6) end
  end)
  -- (Nov 22) caught in the final chase: the death cut (Utilities.MartyDeathCut), once per catch
  pcall(function()
   local k=player:GetAttribute('EHMartyKillAt')
   if type(k)=='number' and F.killSeen~=k and workspace:GetServerTimeNow()-k<1.5 then F.killSeen=k;require(script.Parent.MartyDeathCut).Play(k) end
  end)
    pcall(Fear.Step,dt)
  pcall(ambientStep,floor,now,dt)
  pcall(shakeStep)
  pcall(knockStep,floor,now,dt)
  pcall(chairStep,floor,now,dt)
  pcall(revealStep,floor,now,dt)
  pcall(echoStep,floor,now,dt)
  pcall(feedStep,F,os.clock(),dt)
  pcall(lineStep,F,os.clock())
  if floor:GetAttribute('PowerBackAt') and not F.prints then F.prints=true;pcall(footprints,F) end
 end)
end

return M
