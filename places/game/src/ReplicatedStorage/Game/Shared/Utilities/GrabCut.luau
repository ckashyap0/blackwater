--!nonstrict
-- FROM HIS HANDS INTO THE SCREAM, IN ONE PIECE (R110, Ryan's brief). Client only. Any Marty, any place he can take you.
--   0.00            your view is taken (Scriptable) and comes round to his face, leaning over, shaking as you are pulled in
--   seconds - lead  the scream starts: you hear it before you see it (a J-cut)
--   seconds - .10   the picture smears (BlurEffect) and goes dark
--   seconds         the frame nobody sees: onCut() runs under the black. Whatever comes next starts here
--   + .12           the dark and the smear clear off it
-- On its own:
--   local h = Grab.Play(target, { seconds=.35, tilt=8, shake=1, lead=.12, mask='black' | 'glitch', scream=fn, onCut=fn, keep=false })
--   target = a Marty (any Model with a Head bone or part), a Bone, an Attachment, a part, or a function that returns a Vector3
--   keep = true: what onCut started owns the camera now (MartyCatch, a cutscene); otherwise it goes back to you, just as it was
--   h:Stop() ends it at once and cleans up. Grab.Play yields nothing; h.Done is true when it is over
-- Inside a scene that already owns the camera (MartyCatch, F3Closet, F3Down):
--   local a = Grab.At(t, seconds, eye, face, {side=1,tilt=8,shake=1,to=CFrame?})   a.cf, a.fov (to add), a.blur, a.dark        Grab.Blur(size) / Grab.Blur(0)
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local Lighting=game:GetService('Lighting')
local Fx=require(script.Parent.HorrorFx)
local V=Vector3.new
local Grab={}
local MASK=.1
local function sat(u)return math.clamp(u,0,1) end
local function smooth(u)u=sat(u);return u*u*(3-2*u) end
local function still()
 local p=Players.LocalPlayer
 local ok,r=pcall(function()return game:GetService('GuiService').ReducedMotionEnabled end)
 return p~=nil and p:GetAttribute('EHReduceMotion')==true or ok and r==true
end
-- where his face is right now
function Grab.Face(target)
 if type(target)=='function' then return target() end
 if typeof(target)~='Instance' then return nil end
 if target:IsA('Model') then
  local h=target:FindFirstChild('Head',true)
  if not h then return target:GetPivot().Position+V(0,5,0) end
  target=h
 end
 if target:IsA('Bone') then return (target.TransformedWorldCFrame*CFrame.new(0,.4,0)).Position end
 if target:IsA('Attachment') then return target.WorldPosition end
 if target:IsA('BasePart') then return target.Position end
 return nil
end
-- the shot, t seconds in. eye = the CFrame your view had; face = a point
function Grab.At(t,seconds,eye,face,o)
 o=o or {}
 local side=o.side or 1
 local u=sat(t/seconds)
 local turn=1-(1-sat(u/.72))^3              -- your head is round before you are all the way there
 local pull=u*u*(1.6-.6*u)                   -- slow, and then all at once
 local d=face-eye.Position
 local far=d.Magnitude
 local dir=far>.05 and d.Unit or eye.LookVector
 local at=eye.Position+dir*math.max(0,far-(o.stop or 1.25))*pull*(o.reach or .8)
 local look=CFrame.lookAt(at,at+(face-at).Unit)
 local calm=still() and .25 or 1
 local k=(o.shake or 1)*calm*(.35+.65*u)
 local s=t*17
 local jerk=math.exp(-t*16)*calm             -- the first tug
 local cf=CFrame.new(at)*eye.Rotation:Lerp(look.Rotation,turn)
  *CFrame.Angles(math.rad(-3.2*jerk+1.5*k*math.noise(s,3)),math.rad(1.5*k*math.noise(s,9)),math.rad(side*(o.tilt or 8)*smooth(u)*calm+2.2*k*math.noise(s,15)))
 local m=sat((t-(seconds-MASK))/MASK)
 return {cf=cf,fov=(o.fov or -9)*smooth(u),blur=26*m*m,dark=smooth((m-.25)/.75),u=u}
end
local blur
function Grab.Blur(size)
 if size<=.05 then if blur then blur:Destroy();blur=nil end;return end
 if not blur or not blur.Parent then blur=Instance.new('BlurEffect');blur.Name='GrabBlur';blur.Parent=Lighting end
 blur.Size=size
end
local live
function Grab.Busy()return live~=nil end
function Grab.Play(target,o)
 o=o or {}
 if live then live:Stop() end
 local cam=workspace.CurrentCamera
 local first=Grab.Face(target)
 if not cam or not first then return nil end
 local seconds,lead=o.seconds or .35,o.lead or .12
 local eye,fov,was=cam.CFrame,cam.FieldOfView,cam.CameraType
 local side=o.side or (math.random()<.5 and -1 or 1)
 local h={Done=false}
 local t0,cut,screamed,conn=os.clock(),false,false,nil
 local g=Fx.Gui();local mask=g and g:FindFirstChild('Mask')
 local function dark(k) if mask then mask.Visible=k>.005;mask.BackgroundTransparency=1-k end end
 cam.CameraType=Enum.CameraType.Scriptable
 Fx.Grab()
 function h:Stop()
  if self.Done then return end
  self.Done=true;if live==self then live=nil end
  RunService:UnbindFromRenderStep('BlackwaterGrabCut')
  Grab.Blur(0);dark(0)
  if not (cut and o.keep) then cam.CameraType=was==Enum.CameraType.Scriptable and Enum.CameraType.Custom or was;cam.FieldOfView=fov end
 end
 live=h
 RunService:BindToRenderStep('BlackwaterGrabCut',Enum.RenderPriority.Camera.Value+45,function()
  local ok,err=pcall(function()
   local t=os.clock()-t0
   if not screamed and t>=seconds-lead then screamed=true;if o.scream then task.spawn(o.scream) end end
   if t<seconds then
    first=Grab.Face(target) or first
    local a=Grab.At(t,seconds,eye,first,{side=side,tilt=o.tilt,shake=o.shake,fov=o.fov,reach=o.reach,stop=o.stop})
    cam.CFrame=a.cf;cam.FieldOfView=fov+a.fov;Grab.Blur(a.blur);dark(a.dark)
    return
   end
   if not cut then
    cut=true;dark(1)
    if o.mask=='glitch' then Fx.Grain(.3,.9);Fx.Fringe(.3,1) end
    if not o.keep then cam.CameraType=was==Enum.CameraType.Scriptable and Enum.CameraType.Custom or was;cam.FieldOfView=fov end
    if o.onCut then task.spawn(o.onCut) end
   end
   local k=1-smooth((t-seconds-.03)/.12)
   Grab.Blur(20*k);dark(k)
   if k<=0 then h:Stop() end
  end)
  if not ok then warn('[GrabCut] '..tostring(err));h:Stop() end
 end)
 return h
end
return Grab
