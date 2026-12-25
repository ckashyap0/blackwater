--!nonstrict
-- Rain over the surface yard (client only). A sheet of emitters rides above (and a little ahead of) the
-- camera wherever it goes - cutscene cameras included - throwing fast streaks down past it, with small
-- splashes on whatever is below the camera and a looped rain bed. Under a roof (anything solid straight
-- above the camera) the streaks stop and the sound goes dull, so it never rains inside the stall or a
-- building. (Box-volume emission and >400/s rates on one emitter do not render reliably, so the density
-- comes from several surface emitters on one sheet.)
local RunService=game:GetService('RunService')
local SoundService=game:GetService('SoundService')
local MobilePerf=require(script.Parent.MobilePerf) -- (R51) fewer streaks and splashes on phones and the low tier
local M={}
local conn,sheet,floor,snd,eq
local streaks,splashes={},{}
local STREAK_RATE,SPLASH_RATE,LAYERS=400,300,7
local function part(name,size)
 local p=Instance.new('Part');p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
 p.Transparency=1;p.Size=size;p.Parent=workspace;return p
end
function M.Start()
 if conn then return end
 sheet=part('LocalRainSheet',Vector3.new(44,1,44))
 for i=1,LAYERS do
  local em=Instance.new('ParticleEmitter');em.Name='Rain'..i
  em.Color=ColorSequence.new(Color3.fromRGB(186,196,208));em.LightEmission=.5;em.LightInfluence=.35
  em.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.7),NumberSequenceKeypoint.new(.2,.38),NumberSequenceKeypoint.new(1,.45)})
  em.Size=NumberSequence.new(({.3,.26,.22,.2,.18,.24,.2})[i] or .2);em.Squash=NumberSequence.new(-2.9)
  em.Orientation=Enum.ParticleOrientation.VelocityParallel;em.EmissionDirection=Enum.NormalId.Bottom
  em.Speed=NumberRange.new(70,95);em.SpreadAngle=Vector2.new(3,3);em.Acceleration=Vector3.new(7,0,3)
  em.Lifetime=NumberRange.new(.5,.6);em.Rate=STREAK_RATE;em.Parent=sheet;streaks[i]=em;MobilePerf.Track(em)
 end
 floor=part('LocalRainSplash',Vector3.new(50,.2,50))
 for i=1,2 do
  local sp=Instance.new('ParticleEmitter');sp.Name='Splash'..i
  sp.Color=ColorSequence.new(Color3.fromRGB(205,214,222));sp.LightEmission=.3;sp.LightInfluence=.6
  sp.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.4),NumberSequenceKeypoint.new(1,1)})
  sp.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.06),NumberSequenceKeypoint.new(1,.18)})
  sp.EmissionDirection=Enum.NormalId.Top;sp.Speed=NumberRange.new(1,3);sp.SpreadAngle=Vector2.new(60,60)
  sp.Acceleration=Vector3.new(0,-30,0);sp.Lifetime=NumberRange.new(.12,.2);sp.Rate=SPLASH_RATE;sp.Parent=floor;splashes[i]=sp;MobilePerf.Track(sp)
 end
 snd=Instance.new('Sound');snd.Name='SurfaceRain';snd.SoundId='rbxassetid://1516791621';snd.Looped=true;snd.Volume=.55
 eq=Instance.new('EqualizerSoundEffect');eq.Parent=snd
 snd.Parent=SoundService;snd:Play()
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
 local cover,ground,t,on=0,nil,0,nil
 -- (Dec 25, R65) the drops fall straight through roofs and the sheet hangs 16 studs ahead of the camera, so from a doorway
 -- it rained inside the lift hall. The sheet and the splashes now stay clear of that building's roof edge.
 local box,boxFrom=nil,nil
 local function findBox()
  if boxFrom and boxFrom.Parent then return end
  box,boxFrom=nil,nil
  local rt=workspace:FindFirstChild('Runtime');local yard=rt and rt:FindFirstChild('SurfaceYard',true);if not yard then return end
  local x0,x1,z0,z1=math.huge,-math.huge,math.huge,-math.huge
  for _,name in {'15_ShaftHall','02_ShaftHeadHouse'} do local m=yard:FindFirstChild(name);if m then for _,d in m:GetDescendants() do
   if d:IsA('BasePart') and (d.Parent.Name=='Roof' or string.find(d.Name,'Cladding',1,true)) then
    local c,s=d.CFrame,d.Size/2;local hx=math.abs(c.RightVector.X)*s.X+math.abs(c.UpVector.X)*s.Y+math.abs(c.LookVector.X)*s.Z
    local hz=math.abs(c.RightVector.Z)*s.X+math.abs(c.UpVector.Z)*s.Y+math.abs(c.LookVector.Z)*s.Z
    x0=math.min(x0,c.X-hx);x1=math.max(x1,c.X+hx);z0=math.min(z0,c.Z-hz);z1=math.max(z1,c.Z+hz)
   end end end end
  if x0<x1 then box,boxFrom={x0,x1,z0,z1},yard end
 end
 local function dry(c,p,half) -- c: where a square of rain (half its width) wants to be; p: the camera
  if not box then return c end
  local x0,x1,z0,z1=box[1]-half,box[2]+half,box[3]-half,box[4]+half
  if c.X<=x0 or c.X>=x1 or c.Z<=z0 or c.Z>=z1 then return c end
  -- outside, it goes to the side of the building you stand on; under the roof, to the nearest edge
  local out={box[1]-p.X,p.X-box[2],box[3]-p.Z,p.Z-box[4]};local side,far=1,out[1]
  for i=2,4 do if out[i]>far then side,far=i,out[i] end end
  if far<0 then local need={c.X-x0,x1-c.X,c.Z-z0,z1-c.Z};side=1;for i=2,4 do if need[i]<need[side] then side=i end end end
  if side==1 then return Vector3.new(x0,c.Y,c.Z) elseif side==2 then return Vector3.new(x1,c.Y,c.Z) elseif side==3 then return Vector3.new(c.X,c.Y,z0) end
  return Vector3.new(c.X,c.Y,z1)
 end
  local entry,deep,outside=nil,0,nil
  M.Level=function()return cover end -- (Oct 25) in the lift building the rain fades further the deeper in you walk
 conn=RunService.RenderStepped:Connect(function(dt)
  local cam=workspace.CurrentCamera;if not cam then return end
  local p=cam.CFrame.Position;local look=cam.CFrame.LookVector
  local ahead=Vector3.new(look.X,0,look.Z);ahead=ahead.Magnitude>.05 and ahead.Unit*16 or Vector3.zero
  sheet.CFrame=CFrame.new(dry((cover==2 and outside) or (p+ahead),p,25)+Vector3.new(0,24,0)) -- (inside the lift building the sheet sits outside, past the roof, where you look)
  t+=dt
  if t>.12 then t=0;findBox()
   -- (Oct 25) the fade to black into the lift scene: the rain is gone while the screen is black, before the cutscene fades in
   local pg=game:GetService('Players').LocalPlayer:FindFirstChild('PlayerGui');local df=pg and pg:FindFirstChild('DescentFade');local bk=df and df.Enabled and df:FindFirstChild('Black',true)
   if bk and bk.Visible and bk.BackgroundTransparency<.05 then M.Stop();return end
   local ex={cam,sheet,floor};local pl=game:GetService('Players').LocalPlayer;if pl and pl.Character then table.insert(ex,pl.Character) end
   local f=workspace:FindFirstChild('ArrivalDriveLocal');if f then table.insert(ex,f) end
   params.FilterDescendantsInstances=ex
   local roof=workspace:Raycast(p,Vector3.new(0,60,0),params)
   local sides=0
   if roof then for k=0,7 do local a=k*math.pi/4;if workspace:Raycast(p,Vector3.new(math.cos(a),0,math.sin(a))*32,params) then sides+=1 end end end
   -- (Oct 25) only the lift building muffles the rain; small roofs (the check-in shed) never dim it
    local env=workspace:FindFirstChild('Runtime') and workspace.Runtime:FindFirstChild('DescentEnvironment');local lift=env and env:FindFirstChild('Elevator');local car=lift and lift:FindFirstChild('Cabin')
    local hall=roof and (roof.Instance:FindFirstAncestor('15_ShaftHall') or roof.Instance:FindFirstAncestor('02_ShaftHeadHouse') or (lift and roof.Instance:IsDescendantOf(lift)))
    cover=not roof and 0 or (hall and 2 or 1)
    -- (Oct 25) standing in the lift car itself: no rain at all - not overhead and not the "rain seen outside"
    -- sheet either (that sheet is wide and its drops fall straight through roofs, so from the car it rained
    -- inside). Decided by the car's own box, so it holds whatever the roof ray happens to hit.
    local inCar=false
    if car then local okB,cf,sz=pcall(function()return car:GetBoundingBox()end);if okB and cf then local l=cf:PointToObjectSpace(p);inCar=math.abs(l.X)<=sz.X/2+.5 and math.abs(l.Y)<=sz.Y/2+.5 and math.abs(l.Z)<=sz.Z/2+.5 end end
    if inCar then cover=2 end
    if cover==2 and inCar then outside=nil elseif cover==2 then local f=Vector3.new(look.X,0,look.Z);f=f.Magnitude>.05 and f.Unit or Vector3.zAxis;outside=nil;for d=4,64,4 do local q=p+f*d;if not workspace:Raycast(q,Vector3.new(0,60,0),params) then outside=q+f*22;break end end else outside=nil end
    if hall then entry=entry or p;local h=Vector3.new(p.X-entry.X,0,p.Z-entry.Z).Magnitude;deep=math.clamp(h/28,0,1) else entry=nil;deep=0 end
   local dn=workspace:Raycast(p+Vector3.new(0,1,0),Vector3.new(0,-60,0),params)
   ground=dn and dn.Position.Y or nil
  end
  local want=(cover==2 and outside) and 3 or cover
  if want~=on then on=want;for k,e in streaks do e.Enabled=(want==0) or (want==1 and k<=6) or (want==3 and k<=4) end end -- (open: all; a small roof: barely lighter; an enclosed hall: much lighter)
  for _,e in splashes do local w=want<2 and ground~=nil;if e.Enabled~=w then e.Enabled=w end end
  if ground then floor.CFrame=CFrame.new(dry(Vector3.new(p.X+ahead.X*.3,ground+.12,p.Z+ahead.Z*.3),p,25.5)) end
  local wantVol=want>=2 and (.38-.34*deep) or .55;snd.Volume+=(wantVol-snd.Volume)*math.min(1,dt*3)
  local wantHi=want>=2 and (-10-16*deep) or 0;eq.HighGain+=(wantHi-eq.HighGain)*math.min(1,dt*3)
 end)
end
function M.Stop()
 if conn then conn:Disconnect();conn=nil end
 for _,o in {sheet,floor,snd} do if o then o:Destroy() end end
 sheet,floor,snd,eq=nil,nil,nil,nil;table.clear(streaks);table.clear(splashes)
end
return M
