--!nonstrict
-- LEVEL 3 (R45): the black water, the torch snuff and the grey face monitor, client side. Runs beside
-- FiltrationController (the Chemical Plant's own client: fog, fumes, fan, bed board, toasts, roof Marty).
-- Presentation only; the server owns all state (Floors.BlackWaterReach, Floors.Level3Floor).
--  * BLACK WATER: each reach (a Folder tagged BlackWaterReach) publishes Head, its wet length. The film
--    parts up to Head fade in; the rest fade out. Nearby film ripples with nothing touching it. A wet crawl
--    sound follows the head while it moves. (R60 D4) On Level 3 the film is drawn with meshes by
--    Utilities.BlackWaterFilm; Floors 2 and 1 keep the fading boxes below.
--  * TORCH OUT: the authored FiltrationHud.Torch panel while black water holds the flashlight dead, a fizz as
--    the beam dies and a dead click on F.
--  * HAZE: the player's own blur and grade from EHL3Haze (standing on film).
--  * MONITOR: CAM 07 on the header console shows the booth glass, and the grey face when it comes.
--  * KNOCKS on the cabin roof (RoofKnockAt).
-- Starts the grey face (MartyGrey). FiltrationController starts the intercom box (RadioLine).
local RunService=game:GetService('RunService')
local TweenService=game:GetService('TweenService')
local Lighting=game:GetService('Lighting')
local SoundService=game:GetService('SoundService')
local UIS=game:GetService('UserInputService')
local CS=game:GetService('CollectionService')
local Shared=game.ReplicatedStorage.Game.Shared
local Scope=require(Shared.Utilities.CleanupScope)
local AuthoredGui=require(Shared.Utilities.AuthoredGui)
local HudScale=require(Shared.Utilities.HudScale)
local Refs=require(Shared.Utilities.FloorRefs)
local Config=require(Shared.Config.Level3)
local Knock=require(Shared.Utilities.KnockSignal)
local MartyGrey=require(Shared.Utilities.MartyGrey)
local BlackWaterFilm=require(Shared.Utilities.BlackWaterFilm)
local Controller={};Controller.__index=Controller
local EASE=TweenInfo.new(.3,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)
local L=Config.Light
local ENCOUNTERS={Level3=true,Level2=true,Level1=true} -- (Floor 1) the gallery and valve film use the same reaches
function Controller.new(player,gui)return setmetatable({Name='BlackWaterController',Dependencies={},_player=player,_gui=gui},Controller)end
local function smooth(u)u=math.clamp(u,0,1);return u*u*(3-2*u)end
local function touch()return UIS.TouchEnabled and not UIS.KeyboardEnabled end
function Controller:Init()
 self._scope=Scope.new()
 local gui=AuthoredGui.Get(self._gui,'FiltrationHud');self._screen=gui
 self._torch=gui:WaitForChild('Torch');self._torch.GroupTransparency=1;self._torch.Visible=false
 local stroke=self._torch:FindFirstChild('Outline');if stroke then stroke.Transparency=1 end
 self._fades={[self._torch]=false}
 local _,release=HudScale.Attach(self._torch,{referenceSize=Vector2.new(960,600),min=.7,max=1.15,consoleBoost=1.15});self._scope:Add(release)
end
function Controller:_Floor()
 local f=self._floor
 if f and f.Parent and ENCOUNTERS[f:GetAttribute('EncounterId')] then return f end
 self._floor=nil;self._bound=nil
 local runtime=workspace:FindFirstChild('Runtime');local env=runtime and runtime:FindFirstChild('DescentEnvironment')
 if env then for _,m in env:GetChildren()do if ENCOUNTERS[m:GetAttribute('EncounterId')] then self._floor=m;self:_Bind(m);return m end end end
 return nil
end
------------------------------------------------------------------ bind a floor copy
function Controller:_Bind(floor)
 local b={reaches={}}
 local kit=floor:GetAttribute('EncounterId')=='Level3' and BlackWaterFilm.Kit() or nil
 for _,f in CS:GetTagged('BlackWaterReach')do
  if f:IsDescendantOf(floor) then
   local segs={}
   for _,s in f:GetChildren()do local n=s:IsA('BasePart') and tonumber(string.match(s.Name,'^Seg(%d+)$'));if n then segs[n]=s end end
   local cum,total={},0
   for i,s in ipairs(segs)do total+=math.max(0,s.Size.Z-.9);cum[i]=total;s.LocalTransparencyModifier=0;s.Transparency=1 end
   local head=f:GetAttribute('Head') or 0
   table.insert(b.reaches,{folder=f,segs=segs,cum=cum,alpha=table.create(#segs,0),head=head,film=kit and #segs>0 and BlackWaterFilm.new(f,segs,cum,kit,head) or nil})
  end
 end
 b.monitor=Refs.Find(floor,'ChamberMonitor')
 self._bound=b
end
------------------------------------------------------------------ black water film
function Controller:_Film(b,dt,eye)
 local range=touch() and L.RippleRangeTouch or L.RippleRange
 local budget=touch() and L.RipplePartsTouch or L.RippleParts
 local t=os.clock()
 for _,r in b.reaches do
  local target=r.folder:GetAttribute('Head') or 0
  if r.film then r.film:Step(dt,target,self._player:GetAttribute('EHReduceMotion')==true);r.head=r.film.Head
  else r.head+=(target-r.head)*(1-math.exp(-dt*6)) end
  -- (R44) a wet crawl you can hear while the film is moving, from its head
  local moving=math.abs(target-r.head)>.3
  -- (R45b playtest) the film's rings stream the way it moves, so a film drawn to a lamp reads as running to it
  if moving then r.flow=(r.flow or 0)+(target>r.head and 1 or -1)*dt*4 end
  if (moving or r.crawl) and Config.Sounds.crawl~='' then
   local seg,frac=nil,0
   for i,sg in ipairs(r.segs)do
    local a0=r.cum[i-1] or 0
    if r.head<=r.cum[i] or i==#r.segs then seg=sg;frac=math.clamp((r.head-a0)/math.max(r.cum[i]-a0,.01),0,1);break end
   end
   if seg then
    if not r.crawl then
     local at=Instance.new('Attachment');at.Name='CrawlAt';at.Parent=seg
     local snd=Instance.new('Sound');snd.Name='Crawl';snd.SoundId=Config.Sounds.crawl;snd.Looped=true;snd.Volume=0;snd.PlaybackSpeed=.55
     snd.RollOffMinDistance=6;snd.RollOffMaxDistance=50;snd.Parent=at;snd:Play()
     r.crawl={at=at,snd=snd,vol=0}
    end
    local c=r.crawl
    if c.at.Parent~=seg then c.at.Parent=seg end
    c.at.WorldPosition=(seg.CFrame*CFrame.new(0,.1,seg.Size.Z/2-frac*seg.Size.Z)).Position
    c.vol+=((moving and .55 or 0)-c.vol)*(1-math.exp(-dt*4))
    c.snd.Volume=c.vol
   end
  end
  if not r.film then for i,s in ipairs(r.segs)do
   local start=(r.cum[i-1] or 0)
   local want=r.head>start+.4 and 1 or 0
   local a=r.alpha[i]
   if a~=want then
    a=want>a and math.min(1,a+dt/.6) or math.max(0,a-dt/.9)
    r.alpha[i]=a;s.Transparency=1-smooth(a)
   end
   -- ripples with nothing touching it: the film's ring texture drifts and pulses near you
   if a>.5 and budget>0 and (s.Position-eye).Magnitude<range then
    local tex=s:FindFirstChildOfClass('Texture')
    if tex then
     budget-=1
     tex.OffsetStudsU=(t*.35+i*1.7)%tex.StudsPerTileU
     tex.OffsetStudsV=((r.flow or 0)+math.sin(t*.6+i)*.4)%tex.StudsPerTileV
     tex.Transparency=.55+.3*math.sin(t*1.3+i*2.1)
    end
   end
  end end
 end
end
------------------------------------------------------------------ beds
function Controller:_Haze(dt)
 local want=self._player:GetAttribute('EHL3Haze') or 0
 if self._player:GetAttribute('EHCinematic') then want=0 end -- (R43) a camera cut is never blurred by where you stand
 local kind=self._player:GetAttribute('EHL3HazeKind')
 local rate=want>(self._haze or 0) and 1/Config.Fumes.RiseSeconds or 1/Config.Fumes.ClearSeconds
 local h=self._haze or 0
 h=want>h and math.min(want,h+dt*rate) or math.max(want,h-dt*rate)
 self._haze=h
 if h>.005 then
  local cam=workspace.CurrentCamera
  if not self._blur or not self._blur.Parent then
   self._blur=Instance.new('BlurEffect');self._blur.Name='FiltrationHaze';self._blur.Parent=cam
   self._grade=Instance.new('ColorCorrectionEffect');self._grade.Name='FiltrationHazeGrade';self._grade.Parent=Lighting
  end
  if kind then self._hazeKind=kind end
  local fume=self._hazeKind=='Fume'
  self._blur.Size=(fume and 12 or 10)*h
  self._grade.Saturation=-.3*h;self._grade.Contrast=.06*h
  self._grade.TintColor=Color3.new(1,1,1):Lerp(fume and Color3.fromRGB(236,226,182) or Color3.fromRGB(196,206,208),h)
  -- fumes: a cough now and then
  if fume and want>.3 and os.clock()>(self._coughAt or 0) then
   self._coughAt=os.clock()+Config.Fumes.CoughMin+math.random()*(Config.Fumes.CoughMax-Config.Fumes.CoughMin)
   local id=Config.Sounds.cough~='' and Config.Sounds.cough or Config.Sounds.gasp
   local s=Instance.new('Sound');s.SoundId=id;s.Volume=.5;s.PlaybackSpeed=1.1+math.random()*.15;s.Parent=SoundService;s:Play();game:GetService('Debris'):AddItem(s,4)
  end
 elseif self._blur then
  self._blur:Destroy();self._blur=nil;self._grade:Destroy();self._grade=nil;self._hazeKind=nil
 end
end
------------------------------------------------------------------ HUD
function Controller:_Fade(group,shown)
 self._fades=self._fades or {}
 if self._fades[group]==shown then return end
 self._fades[group]=shown
 -- (a UIStroke does not follow GroupTransparency: fade the outline with the panel and hide it when gone)
 local stroke=group:FindFirstChild('Outline')
 if shown then group.Visible=true end
 local tween=TweenService:Create(group,EASE,{GroupTransparency=shown and 0 or 1});tween:Play()
 if stroke then TweenService:Create(stroke,EASE,{Transparency=shown and .35 or 1}):Play() end
 if not shown then tween.Completed:Connect(function()if self._fades[group]==false then group.Visible=false end end) end
end
------------------------------------------------------------------ HUD
function Controller:_Hud(floor)
 local p=self._player
 local onFloor=floor~=nil and p:GetAttribute('EHContext')=='ActiveFloor' and not p:GetAttribute('EHLoreOpen')
 local blocked=onFloor and p:GetAttribute('EHLightBlocked')==true
 -- (FiltrationController owns this screen's toast and turns it off; only ever switch it ON here)
 if blocked and not self._screen.Enabled then self._screen.Enabled=true end
 self:_Fade(self._torch,blocked)
end
------------------------------------------------------------------ knocks on the cabin roof
function Controller:_RoofKnock()
 local runtime=workspace:FindFirstChild('Runtime');local env=runtime and runtime:FindFirstChild('DescentEnvironment');local cabin=env and env:FindFirstChild('Elevator')
 local at=cabin and cabin:GetAttribute('RoofKnockAt')
 if type(at)=='number' and self._roofAt~=at then
  self._roofAt=at
  if self._player:GetAttribute('EHContext')~='Lobby' then Knock.At(nil,at,.55) end
 end
end
------------------------------------------------------------------ CAM 07 on the header console
function Controller:_Monitor(b,floor,now)
 local screen=b.monitor;local gui=screen and screen:FindFirstChildOfClass('SurfaceGui')
 if not gui then return end
 local dark,lit,eyes,empty,static=gui:FindFirstChild('Dark'),gui:FindFirstChild('Lit'),gui:FindFirstChild('Eyes'),gui:FindFirstChild('Empty'),gui:FindFirstChild('Static')
 local at=floor:GetAttribute('GreyFaceAt');local G=Config.Grey
 local state='Dark'
 if type(at)=='number' then
  local t=now-at
  if t>=0 and t<G.Hold then
   if MartyGrey.OnCamera(floor,at,now) then state=t<G.EyesAt and 'Lit' or 'Eyes' else state='Empty' end
  elseif t>=G.Hold and t<G.Hold+G.Dark then state='Static'
  elseif t>=G.Hold+G.Dark and t<G.Hold+G.Dark+G.Empty then state='Empty' end
 end
 if b.monitorState~=state then
  b.monitorState=state
  if dark then dark.Visible=state=='Dark' or state=='Static' end
  if lit then lit.Visible=state=='Lit' end
  if eyes then eyes.Visible=state=='Eyes' end
  if empty then empty.Visible=state=='Empty' end
 end
 if static then
  -- crt snow: always a little, a lot on the cut
  static.ImageTransparency=state=='Static' and .15 or .82+.06*math.sin(now*31)
  static.Position=UDim2.fromScale(-math.random()*.2,-math.random()*.2)
 end
 local stamp=gui:FindFirstChild('Stamp')
 if stamp then stamp.Text=string.format('CAM 07  BYPASS BOOTH   03:12:%02d',math.floor(now)%60) end
end
function Controller:Start()
 if Shared.Parent:GetAttribute('PlaceRole')=='Lobby' then return end
 pcall(MartyGrey.Start)
 -- a dead torch still clicks
 self._scope:Add(UIS.InputBegan:Connect(function(io,gp)
  if gp or io.KeyCode~=Enum.KeyCode.F or not self._player:GetAttribute('EHLightBlocked') then return end
  local s=Instance.new('Sound');s.SoundId=Config.Sounds.torchOn;s.Volume=.25;s.PlaybackSpeed=.8;s.Parent=SoundService;s:Play();game:GetService('Debris'):AddItem(s,2)
 end))
 -- the snuff: a short wet fizz as the beam dies
 self._scope:Add(self._player:GetAttributeChangedSignal('EHLightSnuffAt'):Connect(function()
  if type(self._player:GetAttribute('EHLightSnuffAt'))~='number' then return end
  local id=Config.Sounds.fizz~='' and Config.Sounds.fizz or Config.Sounds.crackle
  local s=Instance.new('Sound');s.SoundId=id;s.Volume=.3;s.PlaybackSpeed=1.3;s.Parent=SoundService;s:Play()
  task.delay(.8,function()s:Stop();s:Destroy();local c=Instance.new('Sound');c.SoundId=Config.Sounds.torchOff;c.Volume=.45;c.Parent=SoundService;c:Play();game:GetService('Debris'):AddItem(c,2)end)
 end))
 self._scope:Add(RunService.RenderStepped:Connect(function(dt)
  dt=math.min(dt,1/20)
  local now=workspace:GetServerTimeNow()
  local floor=self:_Floor()
  local cam=workspace.CurrentCamera;local eye=cam and cam.CFrame.Position or Vector3.zero
  local b=self._bound
  if floor and b then
   local ok,err=pcall(function()self:_Film(b,dt,eye);self:_Monitor(b,floor,now)end)
   if not ok and not self._warned then self._warned=true;warn('[ElevatorHorror] Level 3 black water client: '..tostring(err)) end
  end
  pcall(self._Haze,self,dt);pcall(self._RoofKnock,self)
  local okH,errH=pcall(self._Hud,self,floor)
  if not okH and not self._warnedHud then self._warnedHud=true;warn('[ElevatorHorror] Level 3 torch HUD: '..tostring(errH)) end
 end))
end
function Controller:Destroy()
 if self._blur then self._blur:Destroy() end;if self._grade then self._grade:Destroy() end
 if self._scope then self._scope:Destroy() end
end
return table.freeze(Controller)
