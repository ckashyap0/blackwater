--!nonstrict
-- SMALL, REAL, QUICK (R110, Ryan: 'gritty, practical horror instead of flashy or cartoony ... tight, fast, and reactive'). Client only, any floor.
-- What the references say (vault: Floor 3 - R110): grain and colour fringes are tiring when they are always on, so here they exist only as bursts of a
-- quarter of a second; the effect belongs to the room (its lamps, its dust, its damp air), not to the lens; and nothing of it is ever in the way.
--   Fx.Grain(seconds, k)        a burst of film grain                       Fx.Fringe(seconds, k)   red to one side, blue to the other, at the edges only
--   Fx.Shake(seconds, degrees)  a knock through the floor, dying away       Fx.Lamps(at, n)         the lamps near him sag and catch again (never a strobe)
--   Fx.Dust(at, k)              what he shook loose: grit falling            Fx.Air(at, k, dir)      a low push of damp air, along the floor
--   Fx.Arrive(at, style)        he is there. styles below, never the same twice running     Fx.Leave(at)     he is not there any more
--   Fx.Grab()                   the instant a hand closes on you
-- at = where he stands (his feet). Authored: StarterGui.HorrorFx (Grain, Fringe, Mask). EHReduceMotion: no shake. EHReduceFlashing: no grain, no lamps.
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local Debris=game:GetService('Debris')
local V=Vector3.new
local T=require(script.Parent.Parent.Config.FX).Textures
local MobilePerf=require(script.Parent.MobilePerf)
local player=Players.LocalPlayer
local Fx={}
local function calm(a)return player~=nil and player:GetAttribute(a)==true end
local function gui()local pg=player and player:FindFirstChild('PlayerGui');return pg and pg:FindFirstChild('HorrorFx') end
Fx.Gui=gui
local S={grain=0,grainK=0,grainT=1,fringe=0,fringeK=0,fringeT=1,shake=0,shakeA=0,shakeT=1,seed=0}
local bound=false
local function seq(...)local k,a={},{...};for i=1,#a,2 do table.insert(k,NumberSequenceKeypoint.new(a[i],a[i+1])) end;return NumberSequence.new(k) end
local function bind()
 if bound or not RunService:IsClient() then return end
 bound=true
 RunService:BindToRenderStep('BlackwaterHorrorFx',Enum.RenderPriority.Last.Value-2,function(dt)
  local g=gui()
  S.grain=math.max(0,S.grain-dt);S.fringe=math.max(0,S.fringe-dt);S.shake=math.max(0,S.shake-dt)
  local gk,fk=S.grainK*(S.grain/S.grainT)^.7,S.fringeK*(S.fringe/S.fringeT)
  if g then
   local on=gk>.01
   if g.Grain.Visible~=on then g.Grain.Visible=on end
   if on then for _,d in g.Grain:GetChildren() do d.Position=UDim2.fromScale(math.random(),math.random());local w=math.random(1,3);d.Size=UDim2.fromOffset(w,math.random(1,3));d.BackgroundTransparency=1-gk*(.25+.5*math.random()) end end
   on=fk>.01
   if g.Fringe.Visible~=on then g.Fringe.Visible=on end
   if on then for _,d in g.Fringe:GetChildren() do d.BackgroundTransparency=1-.34*fk end end
  end
  if S.shake>0 then
   local cam=workspace.CurrentCamera
   local k=(S.shake/S.shakeT)^2*math.rad(S.shakeA);local t=os.clock()*13+S.seed
   if cam then cam.CFrame=cam.CFrame*CFrame.Angles(math.noise(t,1)*k*2,math.noise(t,7)*k*2,math.noise(t,13)*k*3) end
  end
  if S.grain<=0 and S.fringe<=0 and S.shake<=0 then bound=false;RunService:UnbindFromRenderStep('BlackwaterHorrorFx');if g then g.Grain.Visible=false;g.Fringe.Visible=false end end
 end)
end
function Fx.Grain(sec,k) if calm('EHReduceFlashing') then return end;S.grainT=math.clamp(sec or .22,.05,.5);S.grain=S.grainT;S.grainK=k or .6;bind() end
function Fx.Fringe(sec,k) S.fringeT=math.clamp(sec or .22,.05,.5);S.fringe=S.fringeT;S.fringeK=k or .7;bind() end
function Fx.Shake(sec,deg) if calm('EHReduceMotion') then return end;S.shakeT=math.clamp(sec or .2,.05,.6);S.shake=S.shakeT;S.shakeA=deg or .5;S.seed=math.random()*99;bind() end
-- at most three, and each only once: a sag, a hold, a slow catch (MartyGlitchFx.LampDip: well under three changes a second)
function Fx.Lamps(at,n)
 if calm('EHReduceFlashing') then return end
 local G=require(script.Parent.MartyGlitchFx)
 for i=1,n or 2 do task.delay((i-1)*.11,function()pcall(G.LampDip,at,.3+.15*i,.09,.45,.05) end) end
end
local function emitter(p,o)
 local e=Instance.new('ParticleEmitter');e.Rate=0;e.Enabled=false;e.LightInfluence=1;e.LightEmission=0;e.Rotation=NumberRange.new(0,360)
 for k,v in o do e[k]=v end
 e.Parent=p;return e
end
local function holder(cf,size)
 local p=Instance.new('Part');p.Name='HorrorFxPoint';p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Transparency=1;p.Size=size;p.CFrame=cf;p.Parent=workspace
 Debris:AddItem(p,3.2);return p
end
local function count(n)local ok,k=pcall(function()return MobilePerf.ParticleScale and MobilePerf.ParticleScale() or 1 end);return math.max(1,math.floor(n*(ok and type(k)=='number' and k or 1)+.5)) end
-- grit from whatever is over him: small, grey, heavy, gone in a second
function Fx.Dust(at,k)
 k=k or 1
 local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={workspace.CurrentCamera,player and player.Character}
 local up=workspace:Raycast(at+V(0,2,0),V(0,13,0),rp)
 local y=up and up.Position.Y-.15 or at.Y+8
 local p=holder(CFrame.new(at.X,y,at.Z),V(3.4,.1,3.4))
 emitter(p,{Texture=T.Mist,Color=ColorSequence.new(Color3.fromRGB(118,112,100)),Shape=Enum.ParticleEmitterShape.Box,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,EmissionDirection=Enum.NormalId.Bottom,
  Size=seq(0,.05,1,.03),Transparency=seq(0,.1,.8,.3,1,1),Lifetime=NumberRange.new(.6,1),Speed=NumberRange.new(1,4),SpreadAngle=Vector2.new(20,20),Acceleration=V(0,-24,0)}):Emit(count(34*k))
 emitter(p,{Texture=T.Mist,Color=ColorSequence.new(Color3.fromRGB(128,122,110)),Shape=Enum.ParticleEmitterShape.Box,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,EmissionDirection=Enum.NormalId.Bottom,
  Size=seq(0,.5,1,2.2),Transparency=seq(0,1,.2,.84,1,1),Lifetime=NumberRange.new(.7,1.3),Speed=NumberRange.new(1.5,4),SpreadAngle=Vector2.new(26,26),Drag=2.5,Acceleration=V(0,-2,0)}):Emit(count(6*k))
end
-- the air he moved: low, thin, outward
function Fx.Air(at,k,dir)
 k=k or 1
 local p=holder(CFrame.new(at+V(0,.35,0)),V(1.6,.2,1.6))
 emitter(p,{Texture=T.Mist,Color=ColorSequence.new(Color3.fromRGB(104,110,108)),Shape=Enum.ParticleEmitterShape.Cylinder,ShapeStyle=Enum.ParticleEmitterShapeStyle.Surface,EmissionDirection=Enum.NormalId.Top,
  Size=seq(0,.9,1,4),Transparency=seq(0,1,.12,.8,1,1),Lifetime=NumberRange.new(.5,.95),Speed=NumberRange.new(3,8),SpreadAngle=Vector2.new(84,84),Drag=4,RotSpeed=NumberRange.new(-20,20),Acceleration=(dir or Vector3.zero)*5+V(0,-.5,0)}):Emit(count(9*k))
end
-- HE IS THERE. Four ways, dealt so that none comes twice running. All of them under half a second
local STYLES={
 lamps=function(at)Fx.Lamps(at+V(0,6,0),2);Fx.Air(at,.7) end,           -- the light gives way, and when it is back he is under it
 dust=function(at)Fx.Dust(at,1);Fx.Shake(.16,.28) end,                  -- something heavy has just put its weight down
 air=function(at,dir)Fx.Air(at,1.3,dir);Fx.Fringe(.2,.4) end,           -- he came round that corner fast
 grain=function(at)Fx.Grain(.24,.5);Fx.Lamps(at+V(0,6,0),1) end,        -- the picture itself does not like it
}
local ORDER={'lamps','dust','air','grain'}
local last
function Fx.Arrive(at,style,dir)
 if not STYLES[style] then repeat style=ORDER[math.random(#ORDER)] until style~=last end
 last=style;STYLES[style](at,dir);return style
end
function Fx.Leave(at)Fx.Air(at,1);Fx.Lamps(at+V(0,6,0),1);Fx.Grain(.16,.35) end
function Fx.Grab()Fx.Grain(.3,.75);Fx.Fringe(.32,.9) end
return Fx
