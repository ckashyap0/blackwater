--!nonstrict
-- MARTY ON FLOOR 3, client side (presentation only; the server owns where he is: Floors.MartyF3).
-- One rig (Utilities.MartyRig) posed from Config.MartyF3Poses (baked in Blender with IK):
--   roof (Overhead/Telegraph): upside down on the roof slab, the K cycle (head bent back: his face looks down at you)
--   floor (Hunt/Search): the C cycle, low and fast;  Drop: a half twist from the roof down to a crouch (Land)
--   Climb: back up to the roof;  Hidden: gone with the black poof (MartyGlitchFx.Puff + ShadowIn) if anyone sees it
-- Plus what you HEAR and FEEL: grating creaks when he crawls overhead near you, the telegraph (lamps stutter,
-- heartbeat, a long groan, drips), the hunt (MartyChaseFx kicks, his footfalls), the angry bang, the death scene
-- (MartyDeathCut, same as Floor 4), and the scripted scares sent to YOU (EHMF3Scare; ScareLedger once per run).
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local SoundService=game:GetService('SoundService')
local Shared=game.ReplicatedStorage.Game.Shared
local Rig=require(Shared.Utilities.MartyRig)
local Poses=require(Shared.Config.MartyF3Poses)
local Config=require(Shared.Config.Level3)
local GFX=require(Shared.Utilities.MartyGlitchFx)
local okL,Ledger=pcall(require,Shared.Utilities.ScareLedger)
local okC,ChaseFx=pcall(require,Shared.Utilities.MartyChaseFx)
local okD,DeathCut=pcall(require,Shared.Utilities.MartyDeathCut)
local player=Players.LocalPlayer
-- (R48) REALISM: stop-start roof crawl, head that tracks you in quick glances, weight on every plant, plant-synced grating
-- ticks, an escalating telegraph, and living scare copies (breath, head turns, crawling bolt). false = the Dec 11 code.
local REALISM=true
-- (Dec 21 R53, Chinmay) the ROOF Marty stays unseen until a chase; the landing and booth Marty are the visible supervisor
-- and are not drawn here. (Dec 14 martymech) On the roof (Overhead) he is not drawn - only a
-- creak above you now and then; scare beats that show his body are off (martyCap 0). From the telegraph on he is drawn.
local F3_NO_SIGHT=true
local ARMS=Rig.ARMS or {'LeftUpperArm','RightUpperArm'}
local M={}
local A=nil
local FORCED=false -- Studio debug: a scare sent with force (L3:Scare=<id>) skips the once-per-run ledger
local S={phase=0,shown=false,pos=nil,yaw=0,roof=true,lastState=nil,stepAt=0,lastLit=0}
local function now()return workspace:GetServerTimeNow() end
local function smooth(u)u=math.clamp(u,0,1);return u*u*(3-2*u) end
local function eInQuad(u)u=math.clamp(u,0,1);return u*u end -- (R48) local eases (no new dependency on MartyRig.Ease)
local function eIn(u)u=math.clamp(u,0,1);return u*u*u end
local function eOut(u)u=1-math.clamp(u,0,1);return 1-u*u*u end
local function sound(id,parent,vol,speed,life)
 local s=Instance.new('Sound');s.SoundId=id;s.Volume=vol or .5;s.PlaybackSpeed=(speed or 1)*(.92+math.random()*.16)
 s.RollOffMinDistance=8;s.RollOffMaxDistance=120
 -- (Dec 11) Marty's one-shots play in the sound designer's BW_Marty group (BW_Ambience ducks under it), if it exists
 local g=SoundService:FindFirstChild('BW_Marty');if g and g:IsA('SoundGroup') then s.SoundGroup=g end
 s.Parent=parent or SoundService;s:Play()
 game:GetService('Debris'):AddItem(s,life or 6);return s
end
local function atPoint(pos)
 local a=Instance.new('Attachment');a.WorldPosition=pos;a.Parent=workspace.Terrain
 game:GetService('Debris'):AddItem(a,8);return a
end
local function build()
 if A then return A end
 local sets={}
 for k,v in Poses.Poses do sets[k]=v end
 A=Rig.Build(CFrame.new(0,-1000,0),sets)
 if not A then return nil end
 A.model.Name='MartyF3';A.model.Parent=nil
 return A
end
local function place(F) A.model:PivotTo(F*A.feet:Inverse()*A.base) end
local function show(on)
 if not A then return end
 if on and not S.shown then A.model.Parent=workspace;S.shown=true
 elseif not on and S.shown then A.model.Parent=nil;S.shown=false end
end
local function onScreen(pos)
 local cam=workspace.CurrentCamera;if not cam then return false end
 local v,vis=cam:WorldToViewportPoint(pos);return vis and v.Z>0
end
local function cycle(prefix,phase)
 -- (Dec 11 anim) planted hands/feet re-timed so they never slide, eased steps, head and chest trailing (MartyRig)
 Rig.Cycle(A,prefix,Poses.Frames,phase);Rig.Settle(A,S.dt or 1/60)
end
-- (R48) ROOF CRAWL REALISM. A crawler reads as alive when it stops dead mid-reach, holds, then bursts on (a constant
-- cadence reads as a loop). Visual only: the server position stays the truth; the drawn body lags it by at most 6 studs,
-- only on the roof (never in Hunt/Search, where the touch check runs).
local ROOF={near=40,maxLag=6,burst=1.3,burstFor=.9,look=35,lookYaw=math.rad(35),lookPitch=math.rad(20)}
local function rnd(a,b)return a+math.random()*(b-a) end
local function roofMotion(st,pos,yaw,speed,dt)
 dt=math.min(dt,1/30)
 local t=os.clock()
 local H=S.halt;if not H then H={next=t+rnd(4,9)};S.halt=H end
 local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 local near=root and (root.Position-S.pos).Magnitude<ROOF.near
 local moving=speed>.5 and st=='Overhead'
 if H.untilT then
  if t>=H.untilT or not moving or (S.pos-pos).Magnitude>ROOF.maxLag then
   H.untilT=nil;H.next=t+rnd(4,9)
   if moving then H.burstUntil=t+ROOF.burstFor;sound(Config.Sounds.creak,atPoint(S.pos),.2,.38,4) end -- moves off: one long low creak
  end
 elseif moving and near and t>=H.next then
  H.untilT=t+rnd(.6,1.4);sound(Config.Sounds.creak,atPoint(S.pos),.1,.75,3) -- stops dead: the grating settles under him
 end
 local halted=H.untilT~=nil
 local burst=not halted and H.burstUntil and t<H.burstUntil
 S.mul=halted and 0 or (burst and ROOF.burst or 1)
 if not halted then S.pos=S.pos:Lerp(pos,1-math.exp(-dt*(burst and 14 or 8))) end
 -- turns: the head goes first (roofExtras), the body follows a beat later and slower
 local dy=math.atan2(math.sin(yaw-S.yaw),math.cos(yaw-S.yaw))
 if math.abs(dy)>math.rad(25) and not S.turnAt then S.turnAt=t end
 if S.turnAt and math.abs(dy)<math.rad(8) then S.turnAt=nil end
 local rate=halted and 0 or ((S.turnAt and t-S.turnAt<.15) and 3 or 10)
 local step=dy*(1-math.exp(-dt*rate));S.yaw+=step;S.yawRate=step/math.max(dt,1e-3)
 return true
end
-- after the pose and place(): weight on each plant, chest drag on turns, the head glancing at you, plant-synced sound
local function roofExtras(speed,yaw,dt,dist,cam)
 dt=math.min(dt,1/30)
 local t=os.clock()
 if t-(S.extrasAt or 0)>.5 then S.look=nil;S.drag=0;S.plantQ=nil;S.dipAt=nil end;S.extrasAt=t -- back on the roof: start fresh
 local q=math.floor(S.phase*4) -- a hand or a knee lands every quarter cycle
 if S.plantQ and q~=S.plantQ and speed>.5 and (S.mul or 1)>0 then
  S.dipAt=t
  if dist<60 and t-(S.tickAt or 0)>.25 then -- at most 4 a second
   S.tickAt=t;local f=1-dist/60
   if q%2==0 then sound(Config.Sounds.creak,atPoint(S.pos),.05+.16*f,1.15,2) -- a hand: light, high grating tick
   else sound(Config.Sounds.clunk,atPoint(S.pos),.07+.2*f,.5,2) end -- a knee: heavy, low
   if math.random()<.08 then sound(Config.Sounds.crawl,atPoint(S.pos),.05+.1*f,.8,3) end -- now and then a scrape
  end
 end
 S.plantQ=q
 local x=S.dipAt and t-S.dipAt or 9
 if x<.35 then local k=x<.04 and x/.04 or math.exp(-(x-.04)/.07);Rig.Nudge(A,'UpperTorso',Rig.Rot(A,'UpperTorso','X',math.rad(1.5)*k),ARMS) end
 -- chest drags behind the body's turn (about world up, so it reads the same upside down)
 local want=math.clamp(-(S.yawRate or 0)*.08,-math.rad(8),math.rad(8))
 S.drag=(S.drag or 0)+(want-(S.drag or 0))*(1-math.exp(-dt/.1))
 local ut=A.bones.UpperTorso
 if ut and math.abs(S.drag)>1e-3 then Rig.Nudge(A,'UpperTorso',CFrame.fromAxisAngle(ut.TransformedWorldCFrame:VectorToObjectSpace(Vector3.yAxis),S.drag),ARMS) end
 -- head: quick re-target (~0.12 s), then hold 0.5-1.5 s while the body carries it; leads every sharp turn
 local hd=A.bones.Head;local ax=A.axes and A.axes.Head
 if not (hd and ax) then return end
 local L=S.look;if not L then L={y=0,p=0,ty=0,tp=0,next=0};S.look=L end
 local target
 if S.turnAt then target=S.pos+CFrame.Angles(0,yaw,0).LookVector*12
 elseif cam and dist<ROOF.look and (S.gather or 0)==0 then target=cam.CFrame.Position end
 if (S.turnAt~=nil)~=(L.turning==true) then L.next=0 end;L.turning=S.turnAt~=nil
 if t>=L.next then
  if target then
   local W=hd.TransformedWorldCFrame;local d=W:VectorToObjectSpace(target-W.Position)
   local fx,fy,fz=d:Dot(ax.X),d:Dot(ax.Y),-d:Dot(ax.Z)
   L.ty=math.clamp(-math.atan2(fx,fz),-ROOF.lookYaw,ROOF.lookYaw)
   L.tp=math.clamp(math.atan2(fy,math.sqrt(fx*fx+fz*fz)),-ROOF.lookPitch,ROOF.lookPitch)
   L.next=t+(S.turnAt and .15 or rnd(.5,1.5))
  else L.ty=0;L.tp=0;L.next=t+.3 end
 end
 local k=1-math.exp(-dt/(target and .035 or .25))
 L.y+=(L.ty-L.y)*k;L.p+=(L.tp-L.p)*k
 if math.abs(L.y)+math.abs(L.p)>1e-3 then Rig.Nudge(A,'Head',Rig.Rot(A,'Head','Y',L.y)*Rig.Rot(A,'Head','X',L.p)) end
end
local function frame(floor,dt)
 local st=floor:GetAttribute('MF3State') or 'Hidden'
 local pos=floor:GetAttribute('MF3Pos');local yaw=floor:GetAttribute('MF3Yaw') or 0
 local speed=floor:GetAttribute('MF3Speed') or 0
 if not build() then return end
 S.dt=dt
 local cam=workspace.CurrentCamera;local eye=cam and cam.CFrame.Position or Vector3.zero
 local visible=((st=='Overhead' and not F3_NO_SIGHT) or st=='Telegraph' or st=='Drop' or st=='Hunt' or st=='Search' or st=='Climb' or st=='Kill') and typeof(pos)=='Vector3'
 if not visible then
  if S.shown and S.pos and onScreen(S.pos) then pcall(GFX.ShadowIn,A.model,.25);pcall(GFX.Puff,CFrame.new(S.pos+(S.roof and Vector3.new(0,-2.5,0) or Vector3.new(0,2,0))),1);sound(Config.Sounds.static,atPoint(S.pos),.35,.7,2) end
  if F3_NO_SIGHT and st=='Overhead' and typeof(pos)=='Vector3' and speed>.5 then -- (Dec 14 martymech) unseen on the roof: a creak above you
   local rt=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local dist=rt and (rt.Position-pos).Magnitude or 999
   if dist<60 and os.clock()-S.stepAt>1+math.random()*1.4 then S.stepAt=os.clock();sound(Config.Sounds.creak,atPoint(pos),.1+.22*(1-dist/60),.55,3) end
  end
  show(false);S.pos=nil;S.lastState=st
  if okC and S.chase then S.chase=false;pcall(ChaseFx.Clear) end
  return
 end
 if not S.pos or (S.pos-pos).Magnitude>40 or st~=S.lastState and (st=='Drop' or st=='Climb') then S.pos=pos end
 local roofReal=REALISM and (st=='Overhead' or st=='Telegraph')
 if roofReal and not S.xfail then local okM,eM=pcall(roofMotion,st,pos,yaw,speed,dt);if not okM then S.xfail=true;warn('[ElevatorHorror] Marty F3 realism off: '..tostring(eM)) end end
 if not roofReal or S.xfail then S.mul=1
 S.pos=S.pos:Lerp(pos,1-math.exp(-dt*8))
 local dy=math.atan2(math.sin(yaw-S.yaw),math.cos(yaw-S.yaw));S.yaw+=dy*(1-math.exp(-dt*10))
 end
 -- a planted limb slides Stride back over Duty of the cycle, so the body covers Stride/Duty per cycle (no foot slide)
 local scale=A.scale or 3.57;local strideStuds=Poses.Stride/(Poses.Duty or 1)*scale
 local F
 if st=='Overhead' or st=='Telegraph' then
  S.roof=true
  F=CFrame.new(S.pos)*CFrame.Angles(0,S.yaw,0)*CFrame.Angles(0,0,math.pi)
  if REALISM then -- (R48) the body rolls a touch from side to side with the stride (weight moving hand to hand)
   S.rollW=(S.rollW or 0)+((speed>.5 and 1 or 0)-(S.rollW or 0))*(1-math.exp(-dt/.2))
   F=F*CFrame.Angles(0,0,math.rad(2)*S.rollW*math.sin(S.phase*2*math.pi))
  end
  -- (Dec 11 anim) crawl (crossfaded with the hang, never a pop), or the hang: still, breathing, now and then a slow
  -- head roll. The last 0.25 s of the telegraph he gathers (chest and head curl in) before he lets go.
  if speed>.5 then S.phase+=speed*dt/strideStuds*(REALISM and S.mul or 1) end
  Rig.Locomote(A,dt,{prefix='K',n=Poses.Frames,phase=S.phase,moving=speed>.5,idle={from='KI1',to='KI2',u=.5,breath=1.5,roll=st=='Overhead' and 25 or nil}})
  local tele=st=='Telegraph' and now()-(floor:GetAttribute('MF3TeleAt') or now()) or 0
  S.gather=tele>3.75 and Rig.Ease.inOut((tele-3.75)/.25) or 0
  if S.gather>0 then Rig.Nudge(A,'UpperTorso',Rig.Rot(A,'UpperTorso','X',math.rad(-12)*S.gather),Rig.ARMS);Rig.Nudge(A,'Head',Rig.Rot(A,'Head','X',math.rad(-10)*S.gather)) end
 elseif st=='Drop' then
  -- (Dec 11 anim) STRAIGHT down (never toward anyone): falls .55 s under gravity with the half twist, a .08 s
  -- compress on landing, then holds; the unfold (.6 s, hips first) plays as the hunt starts. The server allows .9 s.
  local from=floor:GetAttribute('MF3DropFrom');local t=now()-(floor:GetAttribute('MF3At') or now())
  local top=typeof(from)=='Vector3' and from.Y or pos.Y+50
  local TF=.55;local u=math.clamp(t/TF,0,1)
  local p=Vector3.new(pos.X,top+(pos.Y-top)*u*u,pos.Z)
  F=CFrame.new(p)*CFrame.Angles(0,S.yaw,0)*CFrame.Angles(0,0,math.pi*(1-Rig.Ease.inOut(u/.8)))
  if t<TF then
   Rig.Pose(A,'KI1','KI2',.5);local snap=Rig.Snapshot(A);Rig.Set(A,'Land');Rig.BlendFrom(A,snap,Rig.Ease.inOut(u))
   local k=(S.gather or 0)*(1-Rig.Ease.outQuad(u/.4))
   if k>0 then Rig.Nudge(A,'UpperTorso',Rig.Rot(A,'UpperTorso','X',math.rad(-12)*k),Rig.ARMS);Rig.Nudge(A,'Head',Rig.Rot(A,'Head','X',math.rad(-10)*k)) end
  else
   local x=t-TF;local c=x<.08 and Rig.Ease.outQuad(x/.08) or 1-Rig.Ease.inOut((x-.08)/.25)
   Rig.Idle(A,dt,{from='Land',breath=1})
   if c>0 then Rig.Nudge(A,'UpperTorso',Rig.Rot(A,'UpperTorso','X',math.rad(-9)*c),Rig.ARMS);Rig.Nudge(A,'Head',Rig.Rot(A,'Head','X',math.rad(-6)*c)) end
  end
  if t>=TF and not S.landed then S.landed=true;sound(Config.Sounds.clunk,atPoint(pos),.9,.6,3) end
  S.roof=false
 elseif st=='Climb' then
  S.climbAt=S.climbAt or os.clock()
  local u=smooth((os.clock()-S.climbAt)/1.6)
  local top=pos+Vector3.new(0,54,0)
  F=CFrame.new(pos:Lerp(top,u))*CFrame.Angles(0,S.yaw,0)*CFrame.Angles(math.rad(90)*math.min(1,u*3),0,0)*CFrame.Angles(0,0,math.pi*math.max(0,(u-.7)/.3))
  S.phase+=dt*1.6;cycle('C',S.phase)
 else
  if S.lastState=='Drop' then S.unfoldAt=os.clock() end
  S.roof=false;S.landed=nil
  F=CFrame.new(S.pos)*CFrame.Angles(0,S.yaw,0)
  if speed>.5 then
   local before=S.phase
   S.phase+=speed*dt/strideStuds
   if math.floor(S.phase*2)~=math.floor(before*2) then
    if REALISM then -- (R48) a heavy plant, then a light one (never the same clunk twice), now and then a low scrape
     S.foot=not S.foot;sound(Config.Sounds.clunk,atPoint(S.pos),S.foot and .42 or .22,S.foot and 1.35 or 1.9,2)
     if math.random()<.12 then sound(Config.Sounds.crawl,atPoint(S.pos),.18,1.2,2) end
    else
    sound(Config.Sounds.clunk,atPoint(S.pos),.35,1.6,2)
    end
    if okC then pcall(ChaseFx.Footfall,(eye-S.pos).Magnitude) end
   end
  end
  -- (Dec 11 anim) skitter (crossfaded with the crouch), or the crouch: still, breathing, a rare twitch (at most one
  -- per 8 s), and while searching the listening head-tilt (quick tick, hold, finish). After the drop he unfolds
  -- out of the landing crouch over .6 s, hips first, chest and head after.
  Rig.Locomote(A,dt,{prefix='C',n=Poses.Frames,phase=S.phase,moving=speed>.5,idle={from='Land',to='C1',u=.2,breath=1,twitch=true,tilt=st=='Search' and 16 or nil}})
  if S.unfoldAt then local w=(os.clock()-S.unfoldAt)/.6;if w>=1 then S.unfoldAt=nil else Rig.BlendFrom(A,'Land',w,{ease='inOut',delay=Rig.STAND}) end end
  -- (Dec 20, agent scream) his head LEADS (MartyRig.Look): hunting, it fixes on you in quick decisive looks and the
  -- chest follows a beat later; searching, it sweeps the dark in uneven looks with a slow listening cock
  if Rig.Look and (st=='Hunt' or st=='Search') then local hd=player.Character and player.Character:FindFirstChild('Head');pcall(Rig.Look,A,dt,{at=(st=='Hunt' and hd and (hd.Position-S.pos).Magnitude<70) and hd.Position or nil,scan=st=='Search',k=1}) end
 end
 if st~='Climb' then S.climbAt=nil end
 place(F)
 if not S.shown then show(true);if onScreen(S.pos) then pcall(GFX.ShadowIn,A.model,.8) end end
 S.lastState=st
 local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 local dist=root and (root.Position-S.pos).Magnitude or 999
 if roofReal and not S.xfail then local okX,eX=pcall(roofExtras,speed,yaw,dt,dist,cam);if not okX then S.xfail=true;warn('[ElevatorHorror] Marty F3 realism off: '..tostring(eX)) end end
 if (not roofReal or S.xfail) and st=='Overhead' and speed>.5 and dist<60 and os.clock()-S.stepAt>.7+math.random()*.8 then
  S.stepAt=os.clock();sound(Config.Sounds.creak,atPoint(S.pos),.18+.3*(1-dist/60),.55,3)
 end
 if st=='Overhead' and os.clock()-S.lastLit>.15 and player:GetAttribute('EHFlashlightOn')==true and cam then
  S.lastLit=os.clock()
  local d=(S.pos+Vector3.new(0,-2.5,0))-cam.CFrame.Position
  if d.Magnitude<70 and cam.CFrame.LookVector:Dot(d.Unit)>.975 then
   local net=game.ReplicatedStorage.Game:FindFirstChild('Network');local r=net and net:FindFirstChild('MartyF3Lit')
   if r then r:FireServer(true) end
   if okL and Ledger.Take('sweep') then sound(Config.Sounds.crawl,atPoint(S.pos),.7,1.3,3) end
  end
 end
 if st=='Hunt' or st=='Search' then
  if okC then S.chase=true;pcall(ChaseFx.Step,dist) end
  if dist<4.5 and root and os.clock()-(S.touchAt or 0)>.3 then
   S.touchAt=os.clock()
   local net=game.ReplicatedStorage.Game:FindFirstChild('Network');local r=net and net:FindFirstChild('MartyF3Touch')
   if r then r:FireServer() end
  end
 elseif okC and S.chase then S.chase=false;pcall(ChaseFx.Clear) end
end
-- (Dec 12, code review) LAMP DIPS for the telegraph and the scare cues: Brightness only, never Enabled (a lamp the Power
-- blackout switched off stays off on this screen), dipped toward the FiltrationController flicker Low level instead of
-- black, from the cached X.List lights (no floor scan per call). Each lamp goes back to exactly what it had, unless
-- something else (a blackout, a set piece) changed it meanwhile.
local LampsOf -- (bound below, once X.List exists)
local DIP_LOW=(Config.Lighting and Config.Lighting.Flicker and Config.Lighting.Flicker.Low) or .35
-- Filtration owns the final brightness of powered lights. Keep one current cue per lamp.
local managedLamp
local activeLamps={}
local function lampEntry(l)
 return {l=l,b=l.Brightness,w=l.Brightness,record=managedLamp and managedLamp(l)}
end
local function lampSet(floor,pos,radius)
 local set={}
 for _,l in (LampsOf and LampsOf(floor) or {}) do
  if l.Parent and (l:IsA('SpotLight') or l:IsA('PointLight')) and l.Enabled and l.Brightness>0 and (l.Parent.Position-pos).Magnitude<radius then
   table.insert(set,lampEntry(l))
  end
 end
 return set
end
-- Only lamps changing owner or easing back are stepped between cue updates.
local blending={}
local function writeLamp(e,factor,done)
 local l=e.l
 e.level=factor
 if e.record then
  if done then e.record.dip=nil else e.record.dip=factor end
 elseif not l.Parent or math.abs(l.Brightness-e.w)>1e-3 then done=true
 elseif not l.Enabled then l.Brightness=e.b;done=true
 else e.w=e.b*factor;l.Brightness=e.w end
 if done then
  blending[e]=nil;activeLamps[l]=nil;e.skip=true
 end
end
local function lampK(set,k)
 for _,e in set do
  if not e.skip then
   if not e.started then
    e.started=true
    local previous=activeLamps[e.l]
    if previous then
     previous.skip=true;blending[previous]=nil
     e.b=previous.b;e.w=previous.w;e.level=previous.level
     blending[e]=true;e.age=0
    end
    activeLamps[e.l]=e
   end
   e.goal=type(k)=='function' and k(e) or k
   if k==1 or not blending[e] then writeLamp(e,e.goal,k==1) end
  end
 end
end
local function releaseLamps(set)
 for _,e in set do
  if activeLamps[e.l]==e then
   e.goal=1;e.age=0;e.release=true;e.from=e.level
   blending[e]=true
  end
 end
end
local function stepLamps(dt,floor)
 if not next(blending) then return end
 if floor:GetAttribute('HallPower')==0 then dt=math.min(dt,1/30) end
 for e in blending do
  e.age=math.min(1,e.age+dt)
  if e.release then
   local u=e.age
   writeLamp(e,e.from+(1-e.from)*u*u*(3-2*u),u>=1)
  else
   -- Limit movement even when the incoming cue changes target during the blend.
   local gap=e.goal-e.level
   local change=math.clamp(gap,-dt,dt)
   writeLamp(e,e.level+change,false)
   if e.age>=1 and math.abs(gap)<=dt then blending[e]=nil end
  end
 end
end
local function clearLamps()
 for _,e in activeLamps do lampK({e},1) end
end
local function warningSet(floor,pos,radius,seconds)
 local set=lampSet(floor,pos,radius)
 if player:GetAttribute('EHReduceMotion') or player:GetAttribute('EHReduceFlashing') then
  -- One slow dip and recovery, independent of the existing audio schedule.
  task.spawn(function()
   local start=os.clock()
   while os.clock()-start<seconds do
    local t=(os.clock()-start)/seconds
    local level=1-(1-DIP_LOW)*math.clamp(math.min(t,1-t)*4,0,1)
    lampK(set,function()return level end)
    task.wait()
   end
   lampK(set,1)
  end)
  return {}
 end
 return set
end
-- The optional far-lamp beat yields to any warning already in progress.
function M.FarLamp(l)
 if activeLamps[l] then return false end
 local entry=lampEntry(l)
 local set={entry}
 return function(k)
  if k==nil then releaseLamps(set) elseif k==false then lampK(set,1) else lampK(set,function()return k end) end
 end
end
local function telegraph(floor)
 local pos=floor:GetAttribute('MF3Pos');if typeof(pos)~='Vector3' then return end
 local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 if REALISM then
  -- (R48) the 4 s build ESCALATES: lamps sparse then dense (at most three warning changes per second), the heartbeat speeds up, the
  -- drips come closer together, then the last 0.3 s: lamps steady, the heart drops away, one faint creak. Then he drops.
  sound(Config.Sounds.creak,atPoint(pos),.9,.35,6)
  local hb=sound(Config.Sounds.heart,SoundService,.55,.85,5)
  local lights=warningSet(floor,pos,70,4) -- (Dec 12, code review)
  task.spawn(function()
   local t0=os.clock();local hushed=false
   while true do
    local e=os.clock()-t0;if e>=4 then break end
    local k=math.clamp(e/3.7,0,1)
    if hb.Parent then hb.PlaybackSpeed=.85+.35*k;if e>3.7 then hb.Volume=.55*(1-smooth((e-3.7)/.2))+.04 end end
    if e<3.7 then
     local pOn=.85-.45*k
     lampK(lights,function()return math.random()<pOn and 1 or DIP_LOW end)
     task.wait(.34+math.random()*.06) -- (Dec 16 bugfix) photosensitivity: lamp toggles <=3/s (was up to ~8 Hz)
    else
     if not hushed then hushed=true;lampK(lights,1);sound(Config.Sounds.creak,atPoint(pos),.16,.5,3) end
     task.wait(.05)
    end
   end
   lampK(lights,1) -- (Dec 12, code review) each lamp back to what it had
  end)
  if root and (root.Position-pos).Magnitude<80 then for _,at in {1.4,2.4,3.1} do task.delay(at,function()sound(Config.Sounds.drip,atPoint(pos+Vector3.new(0,-50,0)),.6,1,2)end) end end
  return
 end
 sound(Config.Sounds.creak,atPoint(pos),.9,.35,6)
 sound(Config.Sounds.heart,SoundService,.55,1,5)
 local lights=warningSet(floor,pos,70,4) -- (Dec 12, code review)
 task.spawn(function()
  local t0=os.clock()
  while os.clock()-t0<4 do lampK(lights,function()return math.random()>.45 and 1 or DIP_LOW end);task.wait(.34+math.random()*.11) end -- (Dec 16 bugfix) <=3 toggles/s (was ~6-11 Hz)
  lampK(lights,1)
 end)
 if root and (root.Position-pos).Magnitude<80 then for i=1,3 do task.delay(i*1.1,function()sound(Config.Sounds.drip,atPoint(pos+Vector3.new(0,-50,0)),.6,1,2)end) end end
end
-- (Dec 5 b) SCARE CUES: every scripted scare gets a short warning first (research: the fair-warning window, The
-- Intruder / Alien: Isolation). Lamps near `pos` stutter for `seconds`, then come back.
local function stutter(floor,pos,radius,seconds)
 local lights=warningSet(floor,pos,radius,seconds) -- (Dec 12, code review)
 task.spawn(function()
  local t0=os.clock()
  while os.clock()-t0<seconds do lampK(lights,function()return math.random()>.4 and 1 or DIP_LOW end);task.wait(.34+math.random()*.1) end -- (Dec 16 bugfix) <=3 toggles/s (was ~6-11 Hz)
  lampK(lights,1)
 end)
end
local function angry(floor)
 local pos=floor:GetAttribute('MF3Pos');if typeof(pos)~='Vector3' then return end
 for i=0,2 do task.delay(i*.32+(i==2 and .4 or 0),function()sound(Config.Sounds.clunk,atPoint(pos+Vector3.new(0,3,0)),1,.55,3)end) end
end
local function offsetOf(floor)
 local dock=floor:FindFirstChild('ElevatorDock',true);return dock and (dock.Position-Vector3.new(0,-280,-8)) or Vector3.zero
end
local function scareCrawl(floor)
 -- A "the drip": two drips by your boots, then he is upside down right above you; look up and he skitters off
 if okL and not FORCED and not Ledger.Take('crawl') then return end
 local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');if not root or not build() then return end
 local base=root.Position
 sound(Config.Sounds.drip,atPoint(base+Vector3.new(-1,-2.5,0)),.7,1,2)
 task.wait(2.5)
 sound(Config.Sounds.drip,atPoint(base+Vector3.new(.4,-2.5,.3)),.8,1,2)
 local roofY=offsetOf(floor).Y-238.5
 sound(Config.Sounds.creak,atPoint(Vector3.new(base.X,roofY,base.Z)),.35,.5,3)
 local m=A.model:Clone();m.Name='MartyF3Scare'
 local bones={};for _,d in m:GetDescendants() do if d:IsA('Bone') then bones[d.Name]=d end end
 for n,t in A.tf.KI1 do if bones[n] then bones[n].Transform=t end end
 local yaw=math.random()*math.pi*2
 m:PivotTo(CFrame.new(base.X,roofY,base.Z)*CFrame.Angles(0,yaw,0)*CFrame.Angles(0,0,math.pi)*A.feet:Inverse()*A.base)
 m.Parent=workspace
 local t0=os.clock();local seenAt=nil
 while os.clock()-t0<10 do
  local cam=workspace.CurrentCamera
  if cam and cam.CFrame.LookVector.Y>.6 and not seenAt then seenAt=os.clock();sound(Config.Sounds.gasp,SoundService,.5,1,3) end
  if seenAt and os.clock()-seenAt>.6 then break end
  task.wait()
 end
 if seenAt then
  local p0=m:GetPivot();local dir=CFrame.Angles(0,yaw,0).LookVector
  local s0=os.clock()
  sound(Config.Sounds.crawl,atPoint(p0.Position),.8,1.4,3)
  while os.clock()-s0<1.2 do local u=(os.clock()-s0)/1.2;m:PivotTo(p0+dir*u*u*26);task.wait() end
  pcall(GFX.Puff,CFrame.new(m:GetPivot().Position),1)
 end
 m:Destroy()
end
local function scareWindow(floor)
 -- C "observation window": he slides head-first down into the lab window, looking in; look at him and he snaps up
 if okL and not FORCED and not Ledger.Take('window') then return end
 if not build() then return end
 local off=offsetOf(floor)
 local x=90+off.X;local zOut=-81.6+off.Z;local finalY=-264.5+off.Y
 local m=A.model:Clone();m.Name='MartyF3Window'
 local bones={};for _,d in m:GetDescendants() do if d:IsA('Bone') then bones[d.Name]=d end end
 for n,t in A.tf.D1 do if bones[n] then bones[n].Transform=t end end
 local function at(y) m:PivotTo(CFrame.new(x,y,zOut)*CFrame.Angles(0,math.pi,0)*CFrame.Angles(0,0,math.pi)*A.feet:Inverse()*A.base) end
 -- wait until you are actually in the lab (the analyser keeps you there), then give it a beat
 local t0w=os.clock()
 while os.clock()-t0w<90 do
  local r=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
  if r and os.clock()-t0w>4 then local l=r.Position-off;if l.X>52 and l.X<128 and l.Z<-32 and l.Z>-79 then break end end
  task.wait(.2)
 end
 -- cue: three soft taps on the glass, the lab lamps stutter
 for i=0,2 do task.delay(i*.45,function()sound(Config.Sounds.click,atPoint(Vector3.new(x+(i-1)*3,finalY-4,zOut+.4)),.7,.7,2)end) end
 stutter(floor,Vector3.new(90,-270,-55)+off,40,1.4)
 task.wait(2.2)
 at(finalY+9);m.Parent=workspace
 local s0=os.clock()
 while os.clock()-s0<3 do local u=smooth((os.clock()-s0)/3);at(finalY+9-u*9);task.wait() end
 local cam=workspace.CurrentCamera;local t0=os.clock();local look=0
 while os.clock()-t0<8 do
  local d=Vector3.new(x,finalY-6.5,zOut)-cam.CFrame.Position
  if cam.CFrame.LookVector:Dot(d.Unit)>.96 then look+=1/60 end
  if look>.4 then break end
  task.wait()
 end
 s0=os.clock()
 while os.clock()-s0<.18 do at(finalY+(os.clock()-s0)/.18*14);task.wait() end
 m:Destroy()
 for i=0,2 do task.delay(.2+i*.45,function()sound(Config.Sounds.clunk,atPoint(Vector3.new(x+i*6,finalY+20,zOut-6)),.9-i*.2,.6,3)end) end
end
-- a posed copy of the rig (scares never touch the live one)
local function posed(pose,name)
 local m=A.model:Clone();m.Name=name
 local bones={};for _,d in m:GetDescendants() do if d:IsA('Bone') then bones[d.Name]=d end end
 for n,t in A.tf[pose] do if bones[n] then bones[n].Transform=t end end
 return m
end
-- (R48) living scare copies: the same layered turns as MartyRig (Nudge / Rot / Pose / Cycle), done on a copy's own
-- bones, so a scare figure can breathe, turn its head and crawl without touching the live rig
local function cloneBones(m)local b={};for _,d in m:GetDescendants() do if d:IsA('Bone') then b[d.Name]=d end end;return b end
local function cloneBase(bones)local t={};for n,b in bones do t[n]=b.Transform end;return t end
local function cloneReset(bones,base,names)for _,n in names do local b=bones[n];if b and base[n] then b.Transform=base[n] end end end
local function cloneNudge(bones,name,delta,keep)
 local b=bones[name];if not b or delta==CFrame.identity then return end
 b.Transform=b.Transform*delta
 if keep then local inv=delta:Inverse();for _,c in keep do local cb=bones[c];if cb then cb.Transform=cb.CFrame:Inverse()*inv*cb.CFrame*cb.Transform end end end
end
local function clonePose(bones,from,to,u)
 local P,Q=A.tf[from],A.tf[to];if not (P and Q) then return end
 for n,t in P do local b=bones[n];if b and Q[n] then b.Transform=t:Lerp(Q[n],u) end end
end
local function cloneCycle(bones,prefix,phase)local n=Poses.Frames;local f=(phase%1)*n;local i=math.floor(f);clonePose(bones,prefix..(i%n+1),prefix..((i+1)%n+1),f-i) end
local function rot(name,axis,ang)local ok,r=pcall(Rig.Rot,A,name,axis,ang);return ok and r or CFrame.identity end
local function tiltK(t)local ok,v=pcall(Rig.TiltK,t);return ok and type(v)=='number' and v or math.clamp(t,0,1) end
local BREATH={'UpperTorso','LeftUpperArm','RightUpperArm','Head'}
local function rootPart()return player.Character and player.Character:FindFirstChild('HumanoidRootPart') end
local function screech(m)
 local okR,Roar=pcall(require,Shared.Utilities.MartyRoar)
 if not(okR and type(Roar.Play)=='function' and pcall(Roar.Play,m)) then sound(Config.Sounds.gasp,SoundService,1,.6,3) end
end
local function shake(seconds,amount)
 local cam=workspace.CurrentCamera;local s1=os.clock()
 while os.clock()-s1<seconds do if cam then cam.CFrame=cam.CFrame*CFrame.new(math.noise(os.clock()*30)*amount,math.noise(1,os.clock()*30)*amount,0) end;task.wait() end
end
local function scareScream(floor)
 -- D "the corner": walking out of the fan room into dosing, he LUNGES sideways out from behind the door jamb (he was
 -- crouched against the dosing-room wall the whole time), screams at head height, then is snatched back round the
 -- jamb (poof). Floor 4's door scare drops from above; this one comes from the side, low.
 if okL and not FORCED and not Ledger.Take('scream') then return end
 if not build() then return end
 local off=offsetOf(floor)
 local fy=-280+off.Y
 local door=Vector3.new(-130,fy,-51)+Vector3.new(off.X,0,off.Z)
 local root
 local t0=os.clock();local cued=false
 while os.clock()-t0<90 do
  root=rootPart()
  local d=root and (Vector3.new(root.Position.X,fy,root.Position.Z)-door).Magnitude or 1e9
  -- cue at 15 studs: something scrapes behind the jamb and the doorway lamp stutters
  if root and not cued and root.Position.X<door.X-.5 and d<15 then
   cued=true;sound(Config.Sounds.crawl,atPoint(Vector3.new(door.X+2.4,fy+1,door.Z-6.6)),.45,.8,3);stutter(floor,door,22,.9)
  end
  -- on the fan-room side, inside 8 studs of the doorway, walking toward it
  if root and root.Position.X<door.X-.5 and d<8 then break end
  task.wait(.05)
 end
 if not root then return end
 local m=posed('Land','MartyF3Corner')
 local hide=Vector3.new(door.X+2.4,fy,door.Z-6.6) -- behind the south jamb, dosing side
 -- in the opening, facing the fan room (-X), LEAPT up to your eye level (a low arc, not standing on anything)
 local hit=Vector3.new(door.X-.3,fy+2.4,door.Z-.5)
 local function at(p,yaw) m:PivotTo(CFrame.new(p)*CFrame.Angles(0,yaw,0)*A.feet:Inverse()*A.base) end
 local face=math.pi/2
 at(hide,face);m.Parent=workspace
 sound(Config.Sounds.crawl,atPoint(hit),.9,1.6,2)
 local s0=os.clock()
 while os.clock()-s0<.17 do local u=smooth((os.clock()-s0)/.17);at(hide:Lerp(hit,u)+Vector3.new(0,math.sin(u*math.pi)*.9,0),face);task.wait() end
 at(hit,face)
 screech(m)
 shake(.75,.09)
 s0=os.clock()
 while os.clock()-s0<.12 do local u=(os.clock()-s0)/.12;at(hit:Lerp(hide,u),face);task.wait() end
 pcall(GFX.Puff,CFrame.new(hide+Vector3.new(0,3,0)),1)
 m:Destroy()
end
local function scareReflect(floor)
 -- B "the black screen": pumping the header you face the dead monitor above the console. In its dark glass you can
 -- see the mezzanine behind you... and him, crouched right behind your shoulder. Turn round: nothing is there (he is
 -- on the roof). Keep watching the glass instead and he leans in until the screen cuts out.
 if okL and not FORCED and not Ledger.Take('reflect') then return end
 if not build() then return end
 local scr
 for _,d in floor:GetDescendants() do if d:GetAttribute('Ref')=='HeaderScreen' then scr=d break end end
 if not scr then return end
 local cam=workspace.CurrentCamera
 -- wait for you to be at the console looking at the screen for a moment
 local t0=os.clock();local held=0
 while os.clock()-t0<180 do
  local r=rootPart()
  if r and cam and (r.Position-scr.Position).Magnitude<9 and cam.CFrame.LookVector:Dot((scr.Position-cam.CFrame.Position).Unit)>.8 then held+=.1 else held=0 end
  if held>=1.8 then break end
  task.wait(.1)
 end
 if held<1.8 then return end
 -- cue: the dead monitor crackles once
 sound(Config.Sounds.static,atPoint(scr.Position),.3,1.2,2)
 task.wait(.7)
 -- (Dec 12, code review) you can die, leave or lose the screen in that .7 s: check before building anything
 if not rootPart() or not scr.Parent then return end
 local conn -- (Dec 12, code review) declared here so the safety net below can always clean up
 local gui=Instance.new('SurfaceGui');gui.Name='MartyF3Reflect';gui.Adornee=scr;gui.Face=Enum.NormalId.Front
 gui.LightInfluence=0;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=120;gui.ResetOnSpawn=false
 local vp=Instance.new('ViewportFrame');vp.Size=UDim2.fromScale(1,1);vp.BackgroundColor3=Color3.fromRGB(6,7,7);vp.BorderSizePixel=0
 vp.Ambient=Color3.fromRGB(70,72,72);vp.LightColor=Color3.fromRGB(160,154,140);vp.LightDirection=Vector3.new(0,-1,-.3)
 vp.ImageTransparency=1;vp.Parent=gui
 local wm=Instance.new('WorldModel');wm.Parent=vp
 local vc=Instance.new('Camera');vc.Parent=vp;vp.CurrentCamera=vc
 gui.Parent=player:FindFirstChildOfClass('PlayerGui')
 task.delay(12,function()if conn then conn:Disconnect() end;if gui.Parent then gui:Destroy() end end) -- (Dec 12, code review) an error mid-scare never leaves the screen behind
 local r=rootPart();if not r then gui:Destroy();return end;local look=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z).Unit
 local spot=r.Position-look*5+cam.CFrame.RightVector*1.6;spot=Vector3.new(spot.X,r.Position.Y-r.Size.Y/2-2,spot.Z)
 local m=posed('Land','MartyF3Reflection')
 local yaw=math.atan2(-look.X,-look.Z) -- facing the screen, like you
 m:PivotTo(CFrame.new(spot)*CFrame.Angles(0,yaw,0)*A.feet:Inverse()*A.base);m.Parent=wm
 local n=scr.CFrame.LookVector;local S=scr.Position
 local mcf,msz=m:GetBoundingBox()
 local headOff=(mcf.Position+Vector3.new(0,msz.Y/2-.7,0))-m:GetPivot().Position
 -- the camera stands where your mirror image would (behind the glass) and looks at HIS face, a touch wider than
 -- the glass. A real mirror this high would only show the roof behind you; on a dark screen nobody can tell.
 local function aim()
  local P=cam.CFrame.Position;local Pm=P-2*((P-S):Dot(n))*n
  local head=m:GetPivot().Position+headOff
  local d=(head-Pm).Magnitude
  vc.CFrame=CFrame.lookAt(Pm,head-Vector3.new(0,.5,0));vc.FieldOfView=math.clamp(math.deg(2*math.atan(2.6/math.max(d,1))),10,40)
 end
 conn=RunService.RenderStepped:Connect(aim);aim()
 -- fade in slowly, like your eyes picking it out
 local s0=os.clock();local outcome='stare'
 -- (R48) he breathes; his head starts turned past you and, at 3 s, turns (tick, hold, finish) to meet your eyes in the
 -- glass while a faint hiss rises; the lean is timed (not per frame) and starts slow
 local rb=REALISM and cloneBones(m);local rbase=rb and cloneBase(rb);local p0=m:GetPivot();local F0=CFrame.new(spot)*CFrame.Angles(0,yaw,0)
 local side=math.random()<.5 and 1 or -1;local hiss=nil
 while os.clock()-s0<6.5 do
  local u=os.clock()-s0
  vp.ImageTransparency=1-math.clamp(u/2.2,0,1)*.72
  local toHim=(spot-cam.CFrame.Position);toHim=Vector3.new(toHim.X,0,toHim.Z).Unit
  local lv=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z).Unit
  if u>.8 and lv:Dot(toHim)>.35 then outcome='turned' break end
  if REALISM then
   local lean=look*7*eInQuad((u-3.6)/2.9)
   m:PivotTo(p0+lean)
   if rb then
    cloneReset(rb,rbase,BREATH)
    cloneNudge(rb,'UpperTorso',rot('UpperTorso','X',math.rad(2.2)*math.sin(u*2*math.pi/3.1)),ARMS)
    local P=cam.CFrame.Position;local Pm=P-2*((P-S):Dot(n))*n
    local l=F0:VectorToObjectSpace(Pm-(p0.Position+lean+headOff))
    local th=math.clamp(-math.atan2(l.X,-l.Z),-math.rad(40),math.rad(40))
    local ph=math.clamp(math.atan2(l.Y,math.sqrt(l.X*l.X+l.Z*l.Z)),-math.rad(15),math.rad(15))
    local k=u>=3 and tiltK(u-3) or 0
    if rb.Head then rb.Head.Transform=rb.Head.Transform*rot('Head','Y',th+side*math.rad(32)*(1-k))*rot('Head','X',ph*k) end
   end
   if u>=3 then
    if not hiss then hiss=sound(Config.Sounds.static,atPoint(scr.Position),0,.75,10);hiss.Looped=true end
    hiss.Volume=.14*smooth((u-3)/2)
   end
  elseif u>3.6 then m:PivotTo(m:GetPivot()+look*(.6*1/60*8)) end -- leaning in
  task.wait()
 end
 if hiss then hiss:Destroy() end
 if outcome=='turned' then
  m:Destroy();vp.ImageTransparency=1
  if REALISM then -- (R48) two creaks overhead, moving off behind you: you can hear where he went
   local up=Vector3.new(spot.X,offsetOf(floor).Y-238.5,spot.Z)
   sound(Config.Sounds.creak,atPoint(up),.5,.7,3)
   task.delay(.5,function()sound(Config.Sounds.creak,atPoint(up-look*9),.32,.62,3)end)
  else
  sound(Config.Sounds.creak,atPoint(Vector3.new(spot.X,offsetOf(floor).Y-238.5,spot.Z)),.5,.7,3) -- above you
  end
 else
  for i=1,2 do vp.ImageTransparency=(i%2==1) and .45 or 1;vp.ImageColor3=Color3.fromRGB(255,255,255);task.wait(.36) end -- (Dec 16 flashfix) photosensitivity: one soft pulse, changes >=.34 s apart (was 6 hard flips at .07 s, ~7 Hz)
  sound(Config.Sounds.static,SoundService,.55,.9,2)
 end
 conn:Disconnect();task.wait(.3);gui:Destroy()
 return true
end
local function scareSweep(floor)
 -- E "in the beam": your flashlight passes over the hall floor and he is just THERE, crouched, looking at you. He only
 -- exists inside the beam. Sweep away and back: gone. Hold the light on him: he bolts out of it.
 if okL and not FORCED and not Ledger.Take('sweep') then return end
 if not build() then return end
 local off=offsetOf(floor)
 local fy=-292.5+off.Y
 local cam=workspace.CurrentCamera
 local spot=nil;local tries=0
 while not spot and tries<400 do
  tries+=1
  local r=rootPart()
  local inHall=r and (r.Position.Z-off.Z)<-86 and (r.Position.Z-off.Z)>-275 and math.abs(r.Position.X-off.X)<145 and math.abs(r.Position.Y-(fy+3))<3
  if inHall and player:GetAttribute('EHFlashlightOn') then
   -- 30 degrees off to one side, 16-22 studs out, on clear floor nobody can see yet
   local lv=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z).Unit
   local side=math.random()<.5 and 1 or -1
   local dir=(CFrame.Angles(0,side*math.rad(30),0)*CFrame.new(Vector3.zero,lv)).LookVector
   local p=Vector3.new(r.Position.X,fy,r.Position.Z)+dir*math.random(16,22)
   local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={player.Character}
   local down=workspace:Raycast(p+Vector3.new(0,6,0),Vector3.new(0,-10,0),rp)
   local clear=down and math.abs(down.Position.Y-fy)<.4 and not workspace:Raycast(cam.CFrame.Position,(p+Vector3.new(0,3,0))-cam.CFrame.Position,rp)
   if clear then spot=down.Position end
  end
  task.wait(.25)
 end
 if not spot then return end
 -- cue: a quick, quiet scuttle from where he is (you hear him a beat before your beam finds him)
 sound(Config.Sounds.crawl,atPoint(spot+Vector3.new(0,1,0)),.4,1.3,3)
 local m=posed('Land','MartyF3Beam')
 local r=rootPart();local f=Vector3.new(r.Position.X-spot.X,0,r.Position.Z-spot.Z).Unit
 local yaw=math.atan2(-f.X,-f.Z)
 m:PivotTo(CFrame.new(spot)*CFrame.Angles(0,yaw,0)*A.feet:Inverse()*A.base)
 local head=spot+Vector3.new(0,3.2,0)
 local function inBeam()
  if not player:GetAttribute('EHFlashlightOn') then return false end
  local d=head-cam.CFrame.Position;return d.Magnitude<40 and cam.CFrame.LookVector:Dot(d.Unit)>.972
 end
 if REALISM then
  -- (R48) lit, he holds dead still .4 s, then one listening head tilt. Keep the light on him: he gathers (.12 s),
  -- turns and CRAWLS out of the beam on a slight arc (the baked skitter, not a sliding statue), hands ticking.
  local bones=cloneBones(m);local base=cloneBase(bones)
  local offR=A.feet:Inverse()*A.base;local scl=A.scale or 3.57 -- (A can go nil if the floor ends mid-scare)
  local t0=os.clock();local last=t0;local seen=0;local passes=0;local was=false
  local okRun=pcall(function()
  while os.clock()-t0<40 do
   local tn=os.clock();local dts=math.min(tn-last,1/30);last=tn
   local lit=inBeam()
   if lit then m.Parent=workspace;seen+=dts
    if not was and passes==0 then sound(Config.Sounds.gasp,SoundService,.35,1.1,3) end
    if bones.Head and base.Head then bones.Head.Transform=base.Head*rot('Head','Z',math.rad(13)*tiltK(seen-.4)) end
    if seen>1.3 then
     local sv=cam.CFrame.RightVector*(math.random()<.5 and 1 or -1);sv=Vector3.new(sv.X,0,sv.Z).Unit
     local away=-f;local yaw1=math.atan2(-sv.X,-sv.Z)
     local function at(p,y)m:PivotTo(CFrame.new(p)*CFrame.Angles(0,y,0)*offR) end
     sound(Config.Sounds.crawl,atPoint(spot),.9,1.5,3)
     local s0=os.clock()
     while os.clock()-s0<.12 do -- gather: drops a touch, chest curls, turns toward where he will go
      local u=(os.clock()-s0)/.12;local dyw=math.atan2(math.sin(yaw1-yaw),math.cos(yaw1-yaw))
      at(spot-Vector3.new(0,.2*u,0),yaw+dyw*smooth(u))
      cloneReset(bones,base,BREATH);cloneNudge(bones,'UpperTorso',rot('UpperTorso','X',math.rad(-9)*u),ARMS)
      task.wait()
     end
     local stride=(Poses.Stride/(Poses.Duty or 1))*scl*1.8;local qPrev=nil;local tick=0
     s0=os.clock()
     while os.clock()-s0<.5 do
      local u=(os.clock()-s0)/.5;local s=14*u^1.6
      local p=spot+sv*s+away*math.sin(math.pi*u)*1.4
      cloneCycle(bones,'C',s/stride);at(p,yaw1)
      local q=math.floor(s/stride*4)
      if qPrev and q~=qPrev and os.clock()-tick>.09 then tick=os.clock();sound(Config.Sounds.click,atPoint(p),.22,1.6,1) end
      qPrev=q;task.wait()
     end
     break
    end
   else
    if was then passes+=1 end
    m.Parent=nil
    if passes>=1 then break end
   end
   was=lit;task.wait()
  end
  end)
  m:Destroy()
  if not okRun then return false end
  return passes>0 or seen>0
 end
 local t0=os.clock();local seen=0;local passes=0;local was=false
 while os.clock()-t0<40 do
  local now_=inBeam()
  if now_ then m.Parent=workspace;seen+=1/60
   if not was and passes==0 then sound(Config.Sounds.gasp,SoundService,.35,1.1,3) end
   if seen>1.3 then -- you held the light on him: he bolts sideways out of the beam
    local side=cam.CFrame.RightVector*(math.random()<.5 and 1 or -1);local p0=m:GetPivot();local s0=os.clock()
    sound(Config.Sounds.crawl,atPoint(spot),.9,1.5,3)
    while os.clock()-s0<.35 do local u=(os.clock()-s0)/.35;m:PivotTo(p0+side*u*u*14);task.wait() end
    break
   end
  else
   if was then passes+=1 end
   m.Parent=nil
   if passes>=1 then break end -- swept away: when you come back he is gone
  end
  was=now_;task.wait()
 end
 m:Destroy()
 return passes>0 or seen>0 -- (Dec 11) true only if he was really in your beam (the director's Marty budget)
end
------------------------------------------------------------------ (Dec 6) FIFTEEN NEW FLOOR 3 SCARES
-- Research (vault "Research - Jumpscares and Clean Animation (Dec 6)"): quiet first, a fair cue, then a short sharp
-- reveal; reveal scares (something is simply THERE) beat lunges; most of them are fake-outs or glimpses, he never runs at
-- you. Each one is self-triggered on THIS screen by what you are doing, once per run (ScareLedger), never during a
-- hunt or a camera cut, at least 50 s apart and not in the first 75 s. Motion is eased (smootherstep in, quick out)
-- and every moving piece follows an arc; poses are the Blender-baked IK poses (Config.MartyF3Poses).
-- No gore: shapes, sound, light and timing only.
local X={}
local NEW={'closet','table','duct','peek','phones','rattle','drum','bed','fan','dust','mimic','fingers','objective','arrival','stairs'}
local function smoother(u)u=math.clamp(u,0,1);return u*u*u*(u*(u*6-15)+10) end
local function eyeOf()local c=workspace.CurrentCamera;return c and c.CFrame end
local function lookingAt(pos,dot)local c=workspace.CurrentCamera;if not c then return false end;local d=pos-c.CFrame.Position;return d.Magnitude>.1 and c.CFrame.LookVector:Dot(d.Unit)>(dot or .95) end
local function busy(floor)
 local st=floor:GetAttribute('MF3State')
 return st=='Hunt' or st=='Search' or st=='Kill' or st=='Drop' or st=='Telegraph' or player:GetAttribute('EHCinematic')~=nil
  or (player:GetAttribute('EHLifeState') or 'Alive')~='Alive'
end
local function track(inst)X.spawned=X.spawned or {};table.insert(X.spawned,inst);return inst end
local function figure(pose,name)if not build() then return nil end;return track(posed(pose,name)) end
local function put(m,F)if A and m then m:PivotTo(F*A.feet:Inverse()*A.base) end end
local function floorUnder(pos,ignore)
 local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances=ignore or {player.Character};rp.RespectCanCollide=true
 local h=workspace:Raycast(pos+Vector3.new(0,2,0),Vector3.new(0,-30,0),rp);return h and h.Position.Y
end
local function vanish(m,at)pcall(GFX.Puff,CFrame.new(at or m:GetPivot().Position),1);m:Destroy() end
local function take(id)if FORCED then return true end;return (okL and Ledger.Take('f3_'..id)) or not okL end
X.last=0;X.start=nil
-- one scan of the floor per run (mobile: never walk thousands of parts every tick)
function X.List(floor,kind)
 if X.cacheFor~=floor then
  X.cacheFor=floor;X.cache={closet={},table={},phone={},drum={},column={},light={}}
  for _,d in floor:GetDescendants() do
   if d:IsA('Model') then
    if d:GetAttribute('HideSpot')=='Closet' then table.insert(X.cache.closet,d)
    elseif d.Name=='F3HideTable' then table.insert(X.cache.table,d)
    elseif d.Name=='F3WallPhone' then table.insert(X.cache.phone,d)
    elseif d.Name=='F3Drum' then table.insert(X.cache.drum,d)
    elseif d:GetAttribute('VentId')~=nil then X.cache.vent=X.cache.vent or {};table.insert(X.cache.vent,d) end
   elseif d:IsA('BasePart') and (d.Name=='Column' or d.Name=='Pilaster') then table.insert(X.cache.column,d)
    elseif d:IsA('Light') and d.Parent and d.Parent:IsA('BasePart') then table.insert(X.cache.light,d) end
  end
 end
 return X.cache[kind]
end
LampsOf=function(floor)return X.List(floor,'light') end -- (Dec 12, code review) telegraph()/stutter() share the one floor scan
function X.Find(floor,name)
 X.List(floor,'closet');X.cache.found=X.cache.found or {}
 local v=X.cache.found[name];if v==nil or not v.Parent then v=floor:FindFirstChild(name,true);X.cache.found[name]=v end
 return v
end
function X.Abort()
 if X.spawned then for _,i in X.spawned do pcall(function()i:Destroy() end) end end;X.spawned={}
 if X.restore then for _,f in X.restore do pcall(f) end end;X.restore={}
end
function X.Reset()
 X.gen=(X.gen or 0)+1
 if X.spawned then for _,i in X.spawned do pcall(function()i:Destroy() end) end end;X.spawned={}
 if X.restore then for _,f in X.restore do pcall(f) end end;X.restore={}
 X.cacheFor=nil;X.last=0;X.start=nil;X.running=false;X.arrivalDone=false;X.hideAt=nil;X.stillAt=nil;X.underAt=nil end
------------------------------------------------------------------ 1 closet: his eye at the louvres while you hide
function X.closet(floor)
 local id=player:GetAttribute('EHHiding');if not id then return false end
 if os.clock()-(X.hideAt or os.clock())<7 then return false end
 local spot;for _,m in X.List(floor,'closet') do do local s=m:FindFirstChild('HideSeat');local r=rootPart();if s and r and (s.Position-r.Position).Magnitude<4 then spot=m break end end end
 if not spot or not take('closet') then return false end
 local door=spot:FindFirstChild('HideDoor');local out=spot.HideSeat.CFrame.LookVector
 for i=0,3 do task.delay(i*.7,function()sound(Config.Sounds.clunk,atPoint(door.Position+out*(6-i*1.3)-Vector3.new(0,3,0)),.25+i*.08,.55,2)end) end
 task.wait(3.4)
 local m=figure('S2','MartyF3Closet');if not m then return true end
 local stand=door.Position+out*1.9;local fy=floorUnder(stand,{spot,player.Character}) or (stand.Y-4)
 stand=Vector3.new(stand.X,fy,stand.Z)
 put(m,CFrame.lookAt(stand,stand-out));m.Parent=workspace
 local base=m:GetPivot()
 sound(Config.Sounds.crawl,atPoint(door.Position+out),.5,.6,3)
 local t0=os.clock()
 if REALISM then -- (R48) same lean, but he breathes through it, and halfway his head tilts once, slowly (tick, hold, finish)
  local cb=cloneBones(m);local cbase=cloneBase(cb)
  while os.clock()-t0<3.8 do
   local x=os.clock()-t0;local u=smoother(x/2.6)
   m:PivotTo(base*CFrame.new(0,0,-.3*u)*CFrame.Angles(math.rad(-4*u),0,0))
   cloneReset(cb,cbase,BREATH);cloneNudge(cb,'UpperTorso',rot('UpperTorso','X',math.rad(1.6)*math.sin(x*2*math.pi/3.4)),ARMS)
   if cb.Head then cb.Head.Transform=cb.Head.Transform*rot('Head','Z',math.rad(9)*tiltK(x-1.6)) end
   task.wait()
  end
 else
 while os.clock()-t0<2.6 do local u=smoother((os.clock()-t0)/2.6);m:PivotTo(base*CFrame.new(0,0,-.3*u)*CFrame.Angles(math.rad(-4*u),0,0));task.wait() end
 task.wait(1.2)
 end
 sound(Config.Sounds.static,SoundService,.5,.6,2);vanish(m,door.Position+out)
 return true
end
------------------------------------------------------------------ 2 table: his feet walk past, stop, then he looks under
function X.table(floor)
 local r=rootPart();if not r or not player:GetAttribute('EHCrouching') then X.underAt=nil return false end
 local tbl;for _,m in X.List(floor,'table') do do local l=m:GetPivot():PointToObjectSpace(r.Position);if math.abs(l.X)<3.8 and math.abs(l.Z)<1.8 then tbl=m break end end end
 if not tbl then X.underAt=nil return false end
 X.underAt=X.underAt or os.clock();if os.clock()-X.underAt<4 or not take('table') then return false end
 local piv=tbl:GetPivot()
 -- which long side of the table you are nearer: he comes to the other one
 local l=piv:PointToObjectSpace(r.Position);local side=-1 -- the open side (the modesty panel is on +Z)
 for i=0,5 do local p=(piv*CFrame.new(-10+i*1.9,0,side*3.6)).Position;task.delay(i*.55,function()sound(Config.Sounds.clunk,atPoint(p),.22+i*.03,1.3,2)end) end
 task.wait(3.6)
 local m=figure('U1','MartyF3Table');if not m then return true end
 local stand=(piv*CFrame.new(l.X*.5,0,side*3.9)).Position;local fy=floorUnder(stand,{tbl,player.Character}) or (stand.Y-2)
 stand=Vector3.new(stand.X,fy,stand.Z)
 local toward=(piv*CFrame.new(l.X*.5,0,0)).Position;toward=Vector3.new(toward.X,fy,toward.Z)
 put(m,CFrame.lookAt(stand,toward));m.Parent=workspace
 local b0=m:GetPivot();local t0=os.clock()
 while os.clock()-t0<.5 do m:PivotTo(b0*CFrame.new(0,.4*(1-smoother((os.clock()-t0)/.5)),0));task.wait() end
 task.wait(.7);screech(m);shake(.4,.06)
 task.wait(.35);vanish(m)
 return true
end
------------------------------------------------------------------ 3 duct: crawling, his face fills the far cover's louvres
function X.duct(floor)
 local id=player:GetAttribute('EHInVent');local at=player:GetAttribute('EHVentAt')
 if not id or type(at)~='number' or now()-at<4 then return false end
 X.List(floor,'drum');local route;for _,d in X.cache.vent or {} do if d:GetAttribute('VentId')==id then route=d break end end
 if not route then return false end
 local r=rootPart();local far,fd;for _,E in {'A','B'} do local f=route:GetAttribute('EntryFrame'..E);if typeof(f)=='CFrame' and r then local d=(f.Position-r.Position).Magnitude;if not fd or d>fd then far,fd=f,d end end end
 if not far or fd<8 or not take('duct') then return false end
 local outward=-far.LookVector;local cover=far.Position+outward*2.1
 sound(Config.Sounds.creak,atPoint(cover),.5,.4,3);task.wait(1.8)
 local m=figure('U1','MartyF3Duct');if not m then return true end
 local st=cover+outward*2.6;local fy=floorUnder(st) or (st.Y-2);st=Vector3.new(st.X,fy,st.Z)
 put(m,CFrame.lookAt(st,st-outward));m.Parent=workspace
 local t0=os.clock()
 while os.clock()-t0<5 do if lookingAt(cover,.97) then break end;task.wait() end
 task.wait(.7);sound(Config.Sounds.clunk,atPoint(cover),1,.5,3);shake(.25,.05);vanish(m,cover+outward)
 return true
end
------------------------------------------------------------------ 4 peek: still at a job, he leans out from a column edge behind you
function X.peek(floor)
 local r=rootPart();if not r then return false end
 local v=r.AssemblyLinearVelocity;if Vector3.new(v.X,0,v.Z).Magnitude>.5 then X.stillAt=nil return false end
 X.stillAt=X.stillAt or os.clock();if os.clock()-X.stillAt<6 then return false end
 local cam=eyeOf();if not cam then return false end;local back=-Vector3.new(cam.LookVector.X,0,cam.LookVector.Z).Unit
 local best;for _,p in X.List(floor,'column') do do local d=p.Position-r.Position;d=Vector3.new(d.X,0,d.Z);if d.Magnitude>9 and d.Magnitude<26 and d.Unit:Dot(back)>.75 and (not best or d.Magnitude<(best.Position-r.Position).Magnitude) then best=p end end end
 if not best or not take('peek') then return false end
 local side=best.CFrame.RightVector;local edge=best.Position+side*(best.Size.X/2+.4)
 local fy=floorUnder(r.Position) or (r.Position.Y-3)
 local m=figure('S3','MartyF3Peek');if not m then return true end
 local hidden=CFrame.lookAt(Vector3.new(edge.X,fy,edge.Z)-side*1.4,Vector3.new(r.Position.X,fy,r.Position.Z))
 put(m,hidden);m.Parent=workspace
 sound(Config.Sounds.creak,atPoint(edge),.3,.45,3)
 local b0=m:GetPivot();local t0=os.clock()
 while os.clock()-t0<1.5 do local u=smoother((os.clock()-t0)/1.5);m:PivotTo(b0*CFrame.new(u*1.5,0,0)*CFrame.Angles(0,0,math.rad(-14*u)));task.wait() end
 t0=os.clock()
 while os.clock()-t0<7 do if lookingAt(edge+Vector3.new(0,3,0),.96) then break end;task.wait() end
 local p1=m:GetPivot();t0=os.clock()
 while os.clock()-t0<.14 do m:PivotTo(p1:Lerp(b0,(os.clock()-t0)/.14));task.wait() end
 m:Destroy();return true
end
------------------------------------------------------------------ 5 phones: every wall phone near you rings at once, then silence
function X.phones(floor)
 local r=rootPart();if not r then return false end
 local near={};for _,m in X.List(floor,'phone') do if (m:GetPivot().Position-r.Position).Magnitude<120 then table.insert(near,m) end end
 if #near<3 or not take('phones') then return false end
 local rings={}
 for _,m in near do table.insert(rings,m:GetPivot().Position+Vector3.new(0,4.5,0)) end
 for k=1,4 do for _,p in rings do sound(Config.Sounds.crackle,atPoint(p),.5,2.4,1);sound(Config.Sounds.click,atPoint(p),.6,3.2,1) end;task.wait(.9) end
 for _,p in rings do sound(Config.Sounds.click,atPoint(p),.8,.8,1) end
 task.wait(.6);sound(Config.Sounds.heart,SoundService,.45,1,4)
 return true
end
------------------------------------------------------------------ 6 rattle: a closet you walk past shakes violently, then nothing
function X.rattle(floor)
 local r=rootPart();if not r or player:GetAttribute('EHHiding') then return false end
 local c;for _,m in X.List(floor,'closet') do if (m:GetPivot().Position-r.Position).Magnitude<7 then c=m break end end
 if not c or not take('rattle') then return false end
 local parts={};for _,p in c:GetDescendants() do if p:IsA('BasePart') and p.Transparency<1 then parts[p]=p.CFrame end end
 local t0=os.clock()
 sound(Config.Sounds.clunk,atPoint(c:GetPivot().Position+Vector3.new(0,4,0)),1,.9,2)
 while os.clock()-t0<1.1 do local k=1-(os.clock()-t0)/1.1;for p,cf in parts do p.CFrame=cf*CFrame.new(math.noise(os.clock()*40,1)*.06*k,0,math.noise(os.clock()*40,2)*.05*k) end
  if math.random()<.25 then sound(Config.Sounds.clunk,atPoint(c:GetPivot().Position+Vector3.new(0,math.random()*6,0)),.6,1.2,1) end;task.wait() end
 for p,cf in parts do p.CFrame=cf end
 return true
end
------------------------------------------------------------------ 7 drum: a drum tips and rolls out of a dark aisle toward you (fake-out)
function X.drum(floor)
 local r=rootPart();if not r then return false end
 local d;for _,m in X.List(floor,'drum') do if m.Parent then local dd=(m:GetPivot().Position-r.Position).Magnitude;if dd>14 and dd<30 and not lookingAt(m:GetPivot().Position,.6) then d=m break end end end
 if not d or not take('drum') then return false end
 local home=d.Parent
 local c=d:Clone();for _,p in c:GetDescendants() do if p:IsA('BasePart') then p.CanCollide=false end end
 c.Parent=workspace;d.Parent=nil
 local p0=c:GetPivot();local dir=Vector3.new(r.Position.X-p0.X,0,r.Position.Z-p0.Z);local L=math.max(0,dir.Magnitude-5);dir=dir.Unit
 do local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={c,player.Character};rp.RespectCanCollide=true
  local hit=workspace:Raycast(p0.Position+Vector3.new(0,1.2,0),dir*(L+1.3),rp);if hit then L=math.max(0,hit.Distance-1.3) end end
 local axis=dir:Cross(Vector3.yAxis)
 local tip=CFrame.new(p0.Position)*CFrame.fromAxisAngle(axis,-math.pi/2)*p0.Rotation
 sound(Config.Sounds.clunk,atPoint(p0.Position),1,.7,2)
 local t0=os.clock()
 while os.clock()-t0<.35 do c:PivotTo(p0:Lerp(tip+Vector3.new(0,-.9,0),smoother((os.clock()-t0)/.35)));task.wait() end
 sound(Config.Sounds.scour or Config.Sounds.drone,atPoint(p0.Position),.5,1.6,4)
 t0=os.clock();local base=c:GetPivot()
 while os.clock()-t0<2.2 do local u=(os.clock()-t0)/2.2;local s=L*(1-(1-u)^2);c:PivotTo(CFrame.new(base.Position+dir*s)*CFrame.fromAxisAngle(axis,-s/1.1)*base.Rotation);task.wait() end
 sound(Config.Sounds.clunk,atPoint(c:GetPivot().Position),.7,.9,2)
 track(c);X.restore=X.restore or {};local back=function()if c.Parent then c:Destroy() end;if d and not d.Parent and home and home.Parent then d.Parent=home end end
 table.insert(X.restore,back);task.delay(40,back)
 return true
end
------------------------------------------------------------------ 8 bed: his head and shoulders rise out of a filter bed, then sink
function X.bed(floor)
 local r=rootPart();if not r then return false end
 local beds=X.Find(floor,'Beds');if not beds then return false end
 local w,spot
 for _,b in beds:GetChildren() do local wt=b:FindFirstChild('Water')
  if wt and wt:IsA('BasePart') then
   local l=wt.CFrame:PointToObjectSpace(r.Position);local hx,hz=wt.Size.X/2-3,wt.Size.Z/2-3
   local edge=Vector3.new(math.max(0,math.abs(l.X)-hx),0,math.max(0,math.abs(l.Z)-hz)).Magnitude
   if edge<14 then
    for _=1,12 do -- a point on the water 12-22 studs from you, a little in from the coping
     local c=Vector3.new((math.random()*2-1)*hx,0,(math.random()*2-1)*hz)
     local d=Vector3.new(c.X-l.X,0,c.Z-l.Z).Magnitude
     if d>12 and d<22 then w=wt;spot=wt.CFrame:PointToWorldSpace(Vector3.new(c.X,wt.Size.Y/2,c.Z));break end
    end
   end
  end
  if w then break end
 end
 if not w or not take('bed') then return false end
 sound(Config.Sounds.lap or Config.Sounds.drip,atPoint(spot),.8,.7,3)
 local m=figure('W1','MartyF3Bed');if not m then return true end
 local F=CFrame.lookAt(spot-Vector3.new(0,9,0),spot-Vector3.new(0,9,0)+Vector3.new(r.Position.X-spot.X,0,r.Position.Z-spot.Z))
 put(m,F);m.Parent=workspace
 local b0=m:GetPivot();local t0=os.clock()
 if REALISM then -- (R48) two stages: the head breaks the water and stops (lapping), then the shoulders come up
  local function rise(a,b,dur)local s0=os.clock();while os.clock()-s0<dur do m:PivotTo(b0*CFrame.new(0,a+(b-a)*smoother((os.clock()-s0)/dur),0));task.wait() end;m:PivotTo(b0*CFrame.new(0,b,0)) end
  rise(0,4,1.4);sound(Config.Sounds.lap or Config.Sounds.drip,atPoint(spot),.4,.9,3)
  t0=os.clock();while os.clock()-t0<.8 do task.wait() end
  rise(4,5.6,1.2)
 else
 while os.clock()-t0<3.5 do local u=smoother((os.clock()-t0)/3.5);m:PivotTo(b0*CFrame.new(0,u*5.6,0));task.wait() end
 end
 t0=os.clock();while os.clock()-t0<5 do if lookingAt(spot+Vector3.new(0,1.5,0),.97) then break end;task.wait() end
 task.wait(.8);local b1=m:GetPivot();t0=os.clock()
 if REALISM then -- (R48) sinks slowly at first, then is gone quickly
  while os.clock()-t0<.7 do m:PivotTo(b1*CFrame.new(0,-6*eIn((os.clock()-t0)/.7),0));task.wait() end
 else
 while os.clock()-t0<.5 do m:PivotTo(b1*CFrame.new(0,-6*smoother((os.clock()-t0)/.5),0));task.wait() end
 end
 m:Destroy();sound(Config.Sounds.lap or Config.Sounds.drip,atPoint(spot),1,.5,3)
 return true
end
------------------------------------------------------------------ 9 fan: once the extract fan runs, a figure strobes behind the blades
-- (Dec 13, pkg A) REMOVED: it blinked a figure at 6 Hz (a photosensitivity risk; WCAG 2.3.1 allows <= 3 flashes/s).
-- It is on the cut list and now can never play, not even forced (L3:Scare=fan). Old code: BW_ScriptBackups.MartyF3Client_Dec13A.
function X.fan(floor)
 return false
end
------------------------------------------------------------------ 10 dust: across the hall, a figure stands in a lit dust column, then is dust
function X.dust(floor)
 local r=rootPart();if not r then return false end
 local fog=X.Find(floor,'Fog');if not fog then return false end
 local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={fog,player.Character};rp.RespectCanCollide=true
 local s,fy;for _,p in fog:GetChildren() do if p:IsA('BasePart') and p.Name:match('^HallFogShaft') then local d=(p.Position-r.Position).Magnitude
  if d>45 and d<110 and lookingAt(p.Position,.93) then local hit=workspace:Raycast(p.Position,Vector3.new(0,-40,0),rp)
   if hit and hit.Instance.Name~='Water' and hit.Normal.Y>.9 then s=p;fy=hit.Position.Y break end end end end
 if not s or not take('dust') then return false end
 local m=figure('S2','MartyF3Dust');if not m then return true end
 put(m,CFrame.lookAt(Vector3.new(s.Position.X,fy,s.Position.Z),Vector3.new(r.Position.X,fy,r.Position.Z)));m.Parent=workspace
 for _,p in m:GetDescendants() do if p:IsA('BasePart') then p.LocalTransparencyModifier=.35 end end
 task.wait(1.6)
 local t0=os.clock()
 while os.clock()-t0<1.2 do local u=(os.clock()-t0)/1.2;for _,p in m:GetDescendants() do if p:IsA('BasePart') then p.LocalTransparencyModifier=.35+.65*u end end;task.wait() end
 pcall(GFX.Puff,CFrame.new(s.Position),1.6);m:Destroy();return true
end
------------------------------------------------------------------ 11 mimic: a crewmate stands facing a wall far away; walk closer and its head turns too far
function X.mimic(floor)
 local r=rootPart();if not r then return false end
 local who;for _,p in Players:GetPlayers() do if p~=player and p.Character and p.Character:FindFirstChild('HumanoidRootPart') then local d=(p.Character.HumanoidRootPart.Position-r.Position).Magnitude;if d>60 then who=p break end end end
 local spot;for _,p in X.List(floor,'column') do if p.Name=='Pilaster' then local d=(p.Position-r.Position).Magnitude;if d>30 and d<55 and lookingAt(p.Position,.8) then spot=p break end end end
 if not who or not spot or not who.Character or not take('mimic') then return false end
 local arch=who.Character.Archivable;who.Character.Archivable=true;local c=who.Character:Clone();who.Character.Archivable=arch
 if not c then return true end
 for _,d in c:GetDescendants() do if d:IsA('LuaSourceContainer') or d:IsA('Sound') or d:IsA('Tool') or d:IsA('ParticleEmitter') then d:Destroy() elseif d:IsA('BasePart') then d.Anchored=(d.Name=='HumanoidRootPart');d.CanCollide=false;d.CanQuery=false;d.CanTouch=false end end
 local h=c:FindFirstChildOfClass('Humanoid');if h then h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;h.PlatformStand=true;local an=h:FindFirstChildOfClass('Animator');if an then an:Destroy() end end
 track(c)
 local fy=spot.Position.Y-spot.Size.Y/2;local face=spot.CFrame.LookVector;if face:Dot(r.Position-spot.Position)<0 then face=-face end
 local at=spot.Position+face*(spot.Size.Z/2+1.2);at=Vector3.new(at.X,fy+3,at.Z)
 c:PivotTo(CFrame.lookAt(at,at-face));c.Parent=workspace
 local neck=c:FindFirstChild('Neck',true)
 local t0=os.clock()
 while os.clock()-t0<25 do if (at-r.Position).Magnitude<16 then break end;task.wait(.1) end
 -- (R51) R15 avatars move to AnimationConstraint joints, which have no C0: turn those through Transform instead
 local isAC=neck and neck:IsA('AnimationConstraint')
 if neck and (neck:IsA('Motor6D') or isAC) then local c0=not isAC and neck.C0;t0=os.clock()
  local function turn(a) if isAC then neck.Transform=CFrame.Angles(0,a,0) else neck.C0=c0*CFrame.Angles(0,a,0) end end
  sound(Config.Sounds.creak,atPoint(at+Vector3.new(0,2,0)),.7,1.6,2)
  if REALISM then -- (R48) the turn catches twice (quick, stop; quick, stop), then grinds slowly the rest of the way
   local a=0
   for i,seg in {{.22,40},{.3,40},{.22,112},{.38,112},{1.05,180}} do
    local s0=os.clock();local a0=a;local a1=math.rad(seg[2])
    if a1~=a0 and i>1 then sound(Config.Sounds.click,atPoint(at+Vector3.new(0,2,0)),.35,.6,1) end
    while os.clock()-s0<seg[1] do local u=(os.clock()-s0)/seg[1];a=a0+(a1-a0)*(i==5 and Rig.Ease.inOut(u) or eOut(u));turn(a);task.wait() end
    a=a1;turn(a)
   end
  else
  while os.clock()-t0<1.4 do local u=smoother((os.clock()-t0)/1.4);turn(math.pi*u);task.wait() end
  end
 end
 task.wait(.5);sound(Config.Sounds.static,SoundService,.6,.7,2);vanish(c,at);return true
end
------------------------------------------------------------------ 12 fingers: at the mezzanine rail, long hands curl over the deck edge and pull back down
function X.fingers(floor)
 local r=rootPart();if not r then return false end
 local edgeP=X.Find(floor,'MezzEdge')
 if not edgeP or not edgeP:IsA('BasePart') then return false end
 local l=edgeP.CFrame:PointToObjectSpace(r.Position)
 if math.abs(l.X)>edgeP.Size.X/2 or math.abs(l.Z)>6 or math.abs(l.Y)>6 then return false end
 local out=edgeP.CFrame.LookVector
 -- a stretch of open edge near you: deck under the hands, a clear drop just outside (no stair, rail post or kit)
 local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={player.Character};rp.RespectCanCollide=false
 local edge
 for _,dx in {3,-3,6,-6,9,-9,12,-12} do
  local x=math.clamp(l.X+dx,-edgeP.Size.X/2+2,edgeP.Size.X/2-2)
  local c=edgeP.CFrame*CFrame.new(x,edgeP.Size.Y/2,0)
  local inside=workspace:Raycast(c.Position-out*.5+Vector3.new(0,2,0),Vector3.new(0,-3,0),rp)
  local okDrop=true
  for _,w in {-1.2,0,1.2} do local side=edgeP.CFrame.RightVector*w
   if workspace:Raycast(c.Position+out*.9+side+Vector3.new(0,2,0),Vector3.new(0,-10,0),rp) then okDrop=false break end end
  if inside and math.abs(inside.Position.Y-(edgeP.Position.Y+edgeP.Size.Y/2))<.5 and okDrop then edge=CFrame.new(Vector3.new(c.Position.X,inside.Position.Y,c.Position.Z))*edgeP.CFrame.Rotation break end
 end
 if not edge or not take('fingers') then return false end
 sound(Config.Sounds.creak,atPoint(edge.Position),.5,.6,3);task.wait(1.2)
 local m=figure('H1','MartyF3Fingers');if not m then return true end
 local hang=edge.Position+out*.6-Vector3.new(0,8.9,0)
 put(m,CFrame.lookAt(hang,hang-out));m.Parent=workspace
 local b0=m:GetPivot();local t0=os.clock()
 while os.clock()-t0<1.6 do m:PivotTo(b0*CFrame.new(0,1.1*smoother((os.clock()-t0)/1.6),0));task.wait() end
 t0=os.clock();while os.clock()-t0<3 do if lookingAt(edge.Position,.95) then break end;task.wait() end
 task.wait(.35);local b1=m:GetPivot();t0=os.clock()
 while os.clock()-t0<.12 do m:PivotTo(b1:Lerp(b0*CFrame.new(0,-3,0),(os.clock()-t0)/.12));task.wait() end
 m:Destroy();sound(Config.Sounds.clunk,atPoint(edge.Position-Vector3.new(0,10,0)),.9,.6,2);return true
end
------------------------------------------------------------------ 13 objective: the task bar glitches to TURN AROUND for a heartbeat (existing authored label)
function X.objective(floor)
 local gui=player:FindFirstChild('PlayerGui');local tb=gui and gui:FindFirstChild('TaskBar',true);local lab=tb and tb:FindFirstChild('Objective')
 if not lab or not lab:IsA('TextLabel') or not lab.Visible or not take('objective') then return false end
 local old=lab.Text
 for _,t in {'T','TU','TURN AR','TURN AROUND','TURN AROUND'} do lab.Text=t;sound(Config.Sounds.crackle,SoundService,.15,1.4,1);task.wait(.07) end
 task.wait(.5);if lab.Text=='TURN AROUND' then lab.Text=old end;return true
end
------------------------------------------------------------------ 14 arrival: the lift doors open; down the landing he stands for one lamp flicker
function X.arrival(floor)
 if not take('arrival') then return false end
 local dock=X.Find(floor,'ElevatorDock');if not dock then return true end
 local fwd=-dock.CFrame.LookVector;local base=dock.Position-Vector3.new(0,dock.Size.Y/2,0)
 local m=figure('S1','MartyF3Arrival');if not m then return true end
 local p=base+fwd*55
 put(m,CFrame.lookAt(p,p-fwd))
 stutter(floor,base+fwd*30,60,1.2)
 task.wait(.45);m.Parent=workspace;task.wait(.09);m:Destroy();task.wait(.2)
 m=figure('S2','MartyF3Arrival2');p=base+fwd*36;put(m,CFrame.lookAt(p,p-fwd));m.Parent=workspace;task.wait(.07);m:Destroy()
 return true
end
------------------------------------------------------------------ 15 stairs: going down a stair, his face looks up at you between the treads
function X.stairs(floor)
 local r=rootPart();if not r or r.AssemblyLinearVelocity.Y>-2 then return false end
 local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={player.Character};rp.RespectCanCollide=true
 local ray=workspace:Raycast(r.Position,Vector3.new(0,-6,0),rp)
 if not ray or not ray.Instance or not (ray.Instance.Name=='Step' or ray.Instance.Name=='GalleryStep' or ray.Instance.Name=='StepNose') then return false end
 if not take('stairs') then return false end
 local m=figure('H1','MartyF3Stairs');if not m then return true end
 local fwd=Vector3.new(r.AssemblyLinearVelocity.X,0,r.AssemblyLinearVelocity.Z);fwd=fwd.Magnitude>.1 and fwd.Unit or Vector3.zAxis
 local p=ray.Position+fwd*3-Vector3.new(0,8.4,0)
 put(m,CFrame.lookAt(p,p-fwd));m.Parent=workspace
 sound(Config.Sounds.gasp,SoundService,.35,.8,2)
 local t0=os.clock();while os.clock()-t0<2.5 do if lookingAt(p+Vector3.new(0,6,0),.93) then break end;task.wait() end
 task.wait(.25);sound(Config.Sounds.crawl,atPoint(p+Vector3.new(0,6,0)),.8,1.5,2);vanish(m,p+Vector3.new(0,6,0));return true
end
------------------------------------------------------------------ (Dec 11) ABSTRACT SCARES (vault "Dec11 - Horror Direction")
-- The building breaking its own rules: no figure, nothing to point at. Per player, client side, once a run (ScareLedger
-- f3_<id>), and each one puts back exactly what it touched (only if nobody else changed it meanwhile). A hunt, a cut or
-- leaving the floor runs X.Abort, which runs the same restore at once. No flashing: every change is slow (< 1 Hz).
local function guard(fn) -- a restore that runs once, from the scare's end or from X.Abort
 local done=false;local r
 r=function()
  if done then return end;done=true;pcall(fn)
  local i=X.restore and table.find(X.restore,r);if i then table.remove(X.restore,i) end
 end
 X.restore=X.restore or {};table.insert(X.restore,r)
 return r,function()return done end
end
------------------------------------------------------------------ A1 breathe: every lamp around you dims and swells together, like breathing
function X.breathe(floor)
 local r=rootPart();if not r or floor:GetAttribute('HallPower')==0 then return false end
 local set={}
 for _,l in X.List(floor,'light') do
  if l.Parent and l.Enabled and l.Brightness>0 and (l.Parent.Position-r.Position).Magnitude<85 then table.insert(set,lampEntry(l)) end
 end
 if #set<4 or not take('breathe') then return false end
 local hum=sound(Config.Sounds.drone,SoundService,0,.42,40);hum.Looped=true
 local full=false
 local restore,over=guard(function()
  if full then lampK(set,1) else releaseLamps(set) end
  if hum then hum:Destroy() end
 end)
 local function setK(k)lampK(set,function()return k end) end
 local T,N=3.6,3;local t0=os.clock()
 while not over() and os.clock()-t0<T*N do
  if busy(floor) or floor:GetAttribute('HallPower')==0 then break end
  local u=(os.clock()-t0)/T
  local d=.5-.5*math.cos(u*2*math.pi) -- 0 -> 1 -> 0 each breath (0.28 Hz, every lamp in step)
  setK(1-.78*d);hum.Volume=.22*d
  task.wait()
 end
 -- the last breath out... and it holds. Then the lamps simply come back (one step up, no flicker).
 local function interrupted()return over() or busy(floor) or floor:GetAttribute('HallPower')==0 end
 if not interrupted() then
  local t1=os.clock();while os.clock()-t1<1.2 and not interrupted() do local u=smooth((os.clock()-t1)/1.2);setK(1-.8*u);hum.Volume=.22*(1-u);task.wait() end
  local t2=os.clock();while os.clock()-t2<2.2 and not interrupted() do task.wait(.1) end
  if not interrupted() then sound(Config.Sounds.click,SoundService,.25,.7,1) end
 end
 full=not interrupted() and not player:GetAttribute('EHReduceMotion') and not player:GetAttribute('EHReduceFlashing')
 restore();return true
end
------------------------------------------------------------------ A2 late: your own footsteps, a beat behind you; one more after you stop
function X.late(floor)
 local r=rootPart();if not r then return false end
 local v=r.AssemblyLinearVelocity
 if Vector3.new(v.X,0,v.Z).Magnitude<7 then X.walkAt=nil return false end
 X.walkAt=X.walkAt or os.clock();if os.clock()-X.walkAt<2.5 or not take('late') then return false end
 local restore,over=guard(function()end)
 local function step(vol,back)
  local rr=rootPart();if not rr then return end
  local lv=rr.CFrame.LookVector;lv=Vector3.new(lv.X,0,lv.Z);lv=lv.Magnitude>.01 and lv.Unit or Vector3.zAxis
  local p=rr.Position-lv*back-Vector3.new(0,2.6,0)
  sound(Config.Sounds.clunk,atPoint(p),vol,1.8,2) -- a boot on metal
 end
 local last=r.Position;local acc=0;local t0=os.clock();local stopAt=nil
 while not over() and os.clock()-t0<14 do
  if busy(floor) then break end
  local rr=rootPart();if not rr then break end
  local d=Vector3.new(rr.Position.X-last.X,0,rr.Position.Z-last.Z).Magnitude;last=rr.Position
  local vv=rr.AssemblyLinearVelocity
  if Vector3.new(vv.X,0,vv.Z).Magnitude>3 then
   acc+=d;stopAt=nil
   if acc>=4.4 then acc=0;task.delay(.42,function()if not over() then step(.2,7) end end) end -- your stride, late
  else
   stopAt=stopAt or os.clock()
   if os.clock()-stopAt>.2 and os.clock()-t0>3.5 then break end
  end
  task.wait()
 end
 -- you stopped. it takes one more step. then nothing.
 task.wait(.75)
 if not over() and not busy(floor) then step(.36,4) end
 task.wait(.5);restore();return true
end
------------------------------------------------------------------ A3 knock: the floor goes silent, then ONE knock right above you
function X.knock(floor)
 local r=rootPart();local head=player.Character and player.Character:FindFirstChild('Head')
 if not r or not head or floor:GetAttribute('HallPower')==0 or not take('knock') then return false end
 local list={}
 local function grab(root)for _,s in root:GetDescendants() do
  if s:IsA('Sound') and s.Playing and s.Looped and s.Volume>0 and not (player.Character and s:IsDescendantOf(player.Character)) then table.insert(list,{s=s,v=s.Volume,w=s.Volume}) end
 end end
 grab(floor);grab(SoundService)
 local function setK(k)
  for _,e in list do if not e.skip and e.s.Parent then
   if math.abs(e.s.Volume-e.w)>1e-3 then e.skip=true else e.w=e.v*k;e.s.Volume=e.w end
  end end
 end
 local restore,over=guard(function()for _,e in list do if not e.skip and e.s.Parent then e.s.Volume=e.v end end end)
 local function ramp(a,b,sec)local t0=os.clock();while os.clock()-t0<sec and not over() do setK(a+(b-a)*smooth((os.clock()-t0)/sec));task.wait() end;if not over() then setK(b) end end
 local function hold(sec)local t0=os.clock();while os.clock()-t0<sec and not over() and not busy(floor) do task.wait(.05) end end
 ramp(1,.05,.9);hold(2.6)
 if not over() and not busy(floor) then
  local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={player.Character}
  local up=workspace:Raycast(head.Position,Vector3.new(0,80,0),rp)
  local at=up and (up.Position-Vector3.new(0,.4,0)) or (head.Position+Vector3.new(0,14,0))
  local K=Config.Knock;local s=sound(K and K.Sound or Config.Sounds.clunk,atPoint(at),1,K and K.Speed or .8,4);s.RollOffMinDistance=14
 end
 hold(2.4);ramp(.05,1,2.5)
 restore();return true
end
------------------------------------------------------------------ A4 lie: the objective says to go back to the lift. Once. Then it is right again.
function X.lie(floor)
 local gui=player:FindFirstChild('PlayerGui');local tb=gui and gui:FindFirstChild('TaskBar',true);local lab=tb and tb:FindFirstChild('Objective')
 if not lab or not lab:IsA('TextLabel') or not lab.Visible or lab.Text=='' then return false end
 local st=floor:GetAttribute('Stage')
 if st=='Arrival' or st=='Lift' or string.find(string.lower(lab.Text),'lift',1,true) then return false end
 local LIE=(Config.Scares and Config.Scares.Lie) or 'Go back to the lift'
 if not take('lie') then return false end
 local old=lab.Text
 -- put back only if the bar still shows the lie (a real new objective always wins)
 local restore,over=guard(function()if lab.Parent and lab.Text==LIE then lab.Text=old end end)
 sound(Config.Sounds.crackle,SoundService,.12,1.3,1);lab.Text=LIE
 local t0=os.clock();while not over() and os.clock()-t0<6 and lab.Text==LIE and not busy(floor) do task.wait(.1) end
 if not over() and lab.Text==LIE then sound(Config.Sounds.crackle,SoundService,.12,.8,1) end
 restore();return true
end
------------------------------------------------------------------ (Dec 11) THE DIRECTOR: menace, not a clock
-- Per run: 3 of the 6 POOL beats, shuffled. Nothing for 90 s after arrival. Menace builds while it is quiet (faster
-- alone or in the dark; Marty's own pressure holds it down); when it is due the director plays the next beat that
-- fits the moment, or once a floor decides 'nothing happens' and lets the quiet go on. After any beat: 40-60 s
-- forced quiet. At most 6 beats a floor, at most 2 that SHOW Marty (1 before the Bypass, so the black screen keeps
-- its slot). Server-sent beats (reflect, sweep) go through the same budget. Cut beats stay in the file, dormant.
local POOL={'breathe','late','knock','lie','phones','bed'}
local REACT={'closet','mimic'} -- only when the moment offers itself (hiding a while; a crewmate far off)
local ABSTRACT={'breathe','late','knock','lie'}
local MARTY={reflect=true,sweep=true,closet=true,bed=true,crawl=true,window=true,table=true,arrival=true,scream=true,peek=true,duct=true,fan=true,dust=true,fingers=true,stairs=true}
local CUT={peek=true,fingers=true,stairs=true,duct=true,fan=true,dust=true,scream=true,drum=true,rattle=true, -- the brief's cut list
 arrival=true,table=true,crawl=true,window=true,objective=true} -- not on the keep list (objective -> the lie)
local MAX_BEATS=6
local D={}
local function dReset(floor)
 D={floor=floor,pick={},used={},count=0,marty=0,menace=0,need=math.random(30,55),quiet=0,nothing=1,rolled=false}
 local bag=table.clone(POOL)
 for i=#bag,2,-1 do local j=math.random(i);bag[i],bag[j]=bag[j],bag[i] end
 for i=1,3 do D.pick[i]=bag[i] end
end
local function martyCap(floor)if F3_NO_SIGHT then return 0 end;local st=floor:GetAttribute('Stage');return (st=='Bypass' or st=='Lift') and 2 or 1 end
local function allowed(floor,id)
 if CUT[id] then return false end
 if MARTY[id] and D.marty>=martyCap(floor) then return false end
 return D.count<MAX_BEATS
end
local function beatDone(id)
 D.used[id]=true;D.count+=1;D.rolled=false;D.menace=0;D.need=math.random(30,55)
 D.quiet=os.clock()+math.random(40,60);X.last=os.clock()
end
function X.Step(floor)
 if X.running or busy(floor) then return end
 if D.floor~=floor then dReset(floor) end
 if player:GetAttribute('EHHiding') then X.hideAt=X.hideAt or os.clock() else X.hideAt=nil end
 local dt=math.min(os.clock()-(D.tickAt or os.clock()),.5);D.tickAt=os.clock()
 local act=floor:GetAttribute('ActivatedAt')
 if type(act)~='number' or now()-act<90 then return end
 if os.clock()<D.quiet or D.count>=MAX_BEATS then return end
 local r=rootPart();if not r then return end
 local rate=1
 local alone=true
 for _,p in Players:GetPlayers() do local h=p~=player and p.Character and p.Character:FindFirstChild('HumanoidRootPart');if h and (h.Position-r.Position).Magnitude<35 then alone=false break end end
 if alone then rate+=.6 end
 if floor:GetAttribute('HallPower')==0 then rate+=.5 end
 if (floor:GetAttribute('MF3Menace') or 0)>35 or floor:GetAttribute('MF3State')=='Climb' then rate=-2 end
 D.menace=math.clamp(D.menace+rate*dt,0,100)
 if D.menace<D.need then return end
 if os.clock()-(X.tick or 0)<.5 then return end;X.tick=os.clock()
 if not D.rolled then
  D.rolled=true
  if D.nothing>0 and math.random()<.33 then D.nothing-=1;D.rolled=false;D.menace=0;D.quiet=os.clock()+math.random(20,35);return end
 end
 local tries={}
 for _,id in REACT do table.insert(tries,id) end
 for _,id in D.pick do table.insert(tries,id) end
 for _,id in tries do
  if not D.used[id] and X[id] and allowed(floor,id) then
   X.running=true
   local isM=MARTY[id];if isM then D.marty+=1 end -- reserved while it plays, refunded if it never showed
   task.spawn(function()
    local ok,res=pcall(X[id],floor)
    if not ok then warn('[ElevatorHorror] F3 scare '..id..': '..tostring(res)) end
    if ok and res==true then beatDone(id) elseif isM then D.marty-=1 end
    X.running=false
   end)
   if X.running then return end
  end
 end
end
function X.Director()return D end -- (Studio debug: inspect from the command bar)
function M.Start(getFloor,scope,lookup)
 managedLamp=lookup
 local lampFloor
 scope:Add(function()clearLamps();managedLamp=nil end)
 local lastTele,lastAngry,lastScare,lastKill=nil,nil,nil,nil
 X.Reset()
 scope:Add(RunService.RenderStepped:Connect(function(dt)
  dt=math.min(dt,1/20)
  local floor=getFloor()
  if floor~=lampFloor then clearLamps();lampFloor=floor end
  if floor then stepLamps(dt,floor) end
  -- (Dec 12, code review) leaving the floor also aborts a running scare (its figures, restores and looped sounds)
  if not floor then if A and S.shown then show(false) end;if (X.spawned and #X.spawned>0) or (X.restore and #X.restore>0) then X.Abort() end;if okC and S.chase then S.chase=false;pcall(ChaseFx.Clear) end;return end -- (R48) no stuck chase grade after the floor ends
  local ok,err=pcall(frame,floor,dt)
  if not ok and not S.warned then S.warned=true;warn('[ElevatorHorror] Marty F3 client: '..tostring(err)) end
  local t=floor:GetAttribute('MF3TeleAt');if t and t~=lastTele then lastTele=t;if now()-t<3 then pcall(telegraph,floor) end end
  local a=floor:GetAttribute('MF3AngryAt');if a and a~=lastAngry then lastAngry=a;if now()-a<3 then pcall(angry,floor) end end
  local sc=player:GetAttribute('EHMF3Scare')
  if sc and sc~=lastScare then
   lastScare=sc
   local id,at,f=string.match(sc,'^(%w+)|([%d%.]+)(|?f?)$')
   if id and tonumber(at) and now()-tonumber(at)<5 then
    FORCED=(f=='|f') and RunService:IsStudio()
    local fn=({crawl=scareCrawl,window=scareWindow,scream=scareScream,reflect=scareReflect,sweep=scareSweep})[id] or ((table.find(NEW,id) or table.find(ABSTRACT,id)) and X[id])
    -- (Dec 11) server-sent beats go through the director's budget (cut list, max 6, Marty shown at most 2);
    -- a forced Studio scare (L3:Scare=<id>) skips all of it
    local forced=FORCED
    if D.floor~=floor then dReset(floor) end
    if fn and not forced and not allowed(floor,id) then fn=nil end
    if fn then local isX=(table.find(NEW,id) or table.find(ABSTRACT,id))~=nil;if isX then X.running=true end
     local isM=MARTY[id] and not forced;if isM then D.marty+=1 end
     task.spawn(function()local ok2,e2=pcall(fn,floor);if not ok2 then warn('[ElevatorHorror] F3 scare '..id..': '..tostring(e2)) end
      if not forced then if ok2 and e2==true then beatDone(id) elseif isM then D.marty-=1 end end
      FORCED=false;if isX then X.running=false end end)
    else FORCED=false end
   end
  end
  if X.running and busy(floor) and ((X.spawned and #X.spawned>0) or (X.restore and #X.restore>0)) then X.Abort() end -- a hunt/cutscene/going down wipes a scare figure at once
  if not X.running then local okS,eS=pcall(X.Step,floor);if not okS and not X.warned then X.warned=true;warn('[ElevatorHorror] F3 scares: '..tostring(eS)) end end
  local k=player:GetAttribute('EHMartyKillAt')
  if k and k~=lastKill and floor:GetAttribute('MF3KillUserId')==player.UserId then lastKill=k;if okD then pcall(DeathCut.Play,k) end end
 end))
 scope:Add(function()X.Reset();if A then A.model:Destroy();A=nil end end)
 -- (Dec 11) SHIFT CHANGE, the Floor 3 hook set-piece (its own module; starts on the floor's Beat_LightsDie stamp)
 local okSC,Shift=pcall(require,Shared.Utilities.F3ShiftChange)
 if okSC then pcall(Shift.Start,getFloor,scope) else warn('[ElevatorHorror] F3 shift change: '..tostring(Shift)) end
 local okA,Anom=pcall(require,Shared.Utilities.F3Anomalies);if okA then pcall(Anom.Start,getFloor,scope) else warn('[ElevatorHorror] F3 anomalies: '..tostring(Anom)) end -- (Dec 13 A) hook clock + F3Beats
end
return M
