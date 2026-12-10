--!nonstrict
-- LEVEL 3: THE CHEMICAL PLANT, client side (Dec 5 rebuild; presentation only, the server owns all state).
-- The old filtration client is in ServerStorage.BW_ScriptBackups.FiltrationController_Dec5f3.
--  * FOG: the floor's own dark, long fog (Config.Level3.Lighting) while you are on it; closer and ochre in the dosing
--    room until the extract fan has run. The station's fog is put back when the floor is gone.
--  * FUMES: the kept fume emitters (00_Kept.Fog) thin out once the fan runs (ExtractFanAt); the hall haze thins less.
--  * FAN: the kept extract fan's ROTOR spins about its own shaft (the blade mesh's LookVector: out of the wall). The
--    old client turned the ExtractFan part about its local Z, which lies in the wall plane - the wrong axis.
--  * BED BOARD: the authored SurfaceGui on BedBoard shows this run's order (BedOrder) and dims the shut ones.
--  * BEDS: a shut bed's water sinks a little (Bed<n>ShutAt).
--  * TOAST: EHL3Toast in the authored FiltrationHud (Toast).
--  * MARTY: Utilities.MartyF3Client draws him from the floor attributes.
local RunService=game:GetService('RunService')
local TweenService=game:GetService('TweenService')
local Lighting=game:GetService('Lighting')
local Shared=game.ReplicatedStorage.Game.Shared
local Scope=require(Shared.Utilities.CleanupScope)
local AuthoredGui=require(Shared.Utilities.AuthoredGui)
local Refs=require(Shared.Utilities.FloorRefs)
local Config=require(Shared.Config.Level3)
local okRL,RadioLine=pcall(require,Shared.Utilities.RadioLine)
local Controller={};Controller.__index=Controller
function Controller.new(player,gui)return setmetatable({Name='FiltrationController',Dependencies={},_player=player,_gui=gui},Controller)end
local function smooth(u)u=math.clamp(u,0,1);return u*u*(3-2*u)end
function Controller:Init()
 self._scope=Scope.new()
 local gui=AuthoredGui.Get(self._gui,'FiltrationHud');gui.Enabled=false;self._screen=gui
 self._toast=gui:WaitForChild('Toast');self._toastLabel=self._toast:WaitForChild('Label');self._toast.GroupTransparency=1;self._toast.Visible=false
 for _,n in {'Gauge','Torch'} do local g=gui:FindFirstChild(n);if g then g.Visible=false end end
 local b=gui:FindFirstChild('Black');if b then b.BackgroundTransparency=1 end
end
function Controller:_Floor()
 local f=self._floor
 if f and f.Parent and f:GetAttribute('EncounterId')=='Level3' then return f end
 self._floor=nil;self._bound=nil
 local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment')
 if env then for _,m in env:GetChildren() do if m:GetAttribute('EncounterId')=='Level3' then self._floor=m;self:_Bind(m);return m end end end
 return nil
end
function Controller:_Offset(floor)
 local dock=floor:FindFirstChild('ElevatorDock',true)
 return dock and (dock.Position-Vector3.new(0,-280,-8)) or Vector3.zero
end
function Controller:_Bind(m)
 local b={emitters={},bedWater={}}
 local kept=m:FindFirstChild('00_Kept')
 local fog=kept and kept:FindFirstChild('Fog')
 if fog then for _,e in fog:GetDescendants() do if e:IsA('ParticleEmitter') then table.insert(b.emitters,{e=e,rate=e.Rate,hall=string.find(e.Parent.Name,'^HallFog')~=nil}) end end end
 local fan=kept and kept:FindFirstChild('Fan')
 b.rotor=fan and fan:FindFirstChild('FanRotor')
 if b.rotor then
  b.rotorBase=b.rotor:GetPivot()
  local blade=b.rotor:FindFirstChildWhichIsA('BasePart',true)
  b.fanAxis=blade and blade.CFrame.LookVector or Vector3.xAxis
  b.fanCentre=blade and blade.Position or b.rotorBase.Position
 end
 b.dosingZone={c=Vector3.new(-90,-272,-55),h=Vector3.new(40,8,25)}
 b.hazeParts={};if fog then for _,p in fog:GetChildren() do if p:IsA('BasePart') and string.find(p.Name,'^HallFog%d') then table.insert(b.hazeParts,p) end end end
 local shell=m:FindFirstChild('01_Shell');local beds=shell and shell:FindFirstChild('Beds')
 if beds then for i=1,6 do local bf=beds:FindFirstChild('Bed'..i);local w=bf and bf:FindFirstChild('Water');if w then b.bedWater[i]={part=w,base=w.CFrame} end end end
 b.board=Refs.Find(m,'BedBoard')
 -- (Dec 5 b) air-scour bubbles on each running bed, and the old lamps that flicker (BW3Flicker attribute on the light)
 b.bubbles={};b.flicker={};b.hall={}
 -- hall lights that go out with the hall power (Power job)
 local props=m:FindFirstChild('06_Props');local hb=props and props:FindFirstChild('HighBays')
 b.bulbs={}
 if hb then for _,l in hb:GetDescendants() do
  if l:IsA('Light') and not l:GetAttribute('BW3Flicker') then table.insert(b.hall,{l=l,base=l.Brightness}) end
  if l:IsA('BasePart') and l.Material==Enum.Material.Neon then table.insert(b.bulbs,{p=l,base=l.Color}) end
 end end
 for _,d in m:GetDescendants() do
  if d.Name=='BedBubbles' and d:GetAttribute('Bed') then local e=d:FindFirstChildOfClass('ParticleEmitter');if e then b.bubbles[d:GetAttribute('Bed')]=e end end
  if d:IsA('Light') and d:GetAttribute('BW3Flicker') then table.insert(b.flicker,{l=d,base=d.Brightness,seed=math.random()*100}) end
 end
 self._bound=b
end
function Controller:_Toast(text)
 local t=self._toast;self._screen.Enabled=true;t.Visible=true;self._toastLabel.Text=text
 TweenService:Create(t,TweenInfo.new(.25),{GroupTransparency=0}):Play()
 local serial=(self._toastSerial or 0)+1;self._toastSerial=serial
 task.delay(2.6,function()if self._toastSerial==serial then local tw=TweenService:Create(t,TweenInfo.new(.4),{GroupTransparency=1});tw:Play();tw.Completed:Wait();if self._toastSerial==serial then t.Visible=false end end end)
end
function Controller:_Fog(floor,b,dt,eye)
 local fanAt=floor:GetAttribute('ExtractFanAt')
 local now=workspace:GetServerTimeNow()
 local thin=1
 if type(fanAt)=='number' then thin=1-smooth((now-fanAt-Config.Fumes.FanSpinUp)/Config.Fumes.ThinSeconds) end
 if b.thin~=thin then
  b.thin=thin
  for _,e in b.emitters do local k=e.hall and (Config.Fumes.HallThin+(1-Config.Fumes.HallThin)*thin) or thin;e.e.Rate=e.rate*k;e.e.Enabled=k>.02 end
 end
 local z=b.dosingZone;local p=eye-(z.c+self:_Offset(floor))
 local inZone=math.abs(p.X)<=z.h.X and math.abs(p.Y)<=z.h.Y and math.abs(p.Z)<=z.h.Z
 -- (Dec 6, Ryan: 'the gas loads in once you get in here') the fume haze builds up as you walk towards the room
 -- (full at the doorway, nothing 35 studs out) instead of snapping on at the door; the room's own fume clouds
 -- (00_Kept.Fog.FumeSource*) are what you see from across the hall
 local out=Vector3.new(math.max(0,math.abs(p.X)-z.h.X),math.max(0,math.abs(p.Y)-z.h.Y),math.max(0,math.abs(p.Z)-z.h.Z)).Magnitude
 local near=1-smooth(out/35)
 local want=thin*(inZone and 1 or .55*near)
 self._fog=(self._fog or 0)+(want-(self._fog or 0))*(1-math.exp(-dt*2.5))
 if not self._fogBase then self._fogBase={Lighting.FogEnd,Lighting.FogColor,Lighting.FogStart} end
 local F=Config.Lighting;local k=self._fog
 Lighting.FogEnd=F.FogEnd+(45-F.FogEnd)*k;Lighting.FogStart=F.FogStart*(1-k)
 Lighting.FogColor=F.FogColor:Lerp(Color3.fromRGB(88,80,50),k)
 -- (Dec 6) coughing: in the dosing fumes, or low in the hall haze near a fume bank, you cough now and then
 local inHaze=false
 if thin>.3 and b.hazeParts then
  for _,hp in b.hazeParts do local q=hp.CFrame:PointToObjectSpace(eye);if math.abs(q.X)<hp.Size.X/2+6 and math.abs(q.Z)<hp.Size.Z/2+6 and q.Y<7.5 then inHaze=true break end end
 end
 local dose=inZone and thin or (inHaze and .6*thin or 0)
 self._dose=math.clamp((self._dose or 0)+(dose>0 and dt*.25*dose or -dt*.2),0,1)
 if self._dose>.35 and os.clock()>(self._coughAt or 0) and not self._player:GetAttribute('EHInVent') then
  self._coughAt=os.clock()+5.5+math.random()*6*(1.3-self._dose)
  self:_Cough(self._dose)
 end
end
-- a cough: a hacking burst (two to three barks), the view jerks down with each and the edges blur and tint
local COUGH=Config.Sounds and Config.Sounds.cough or ''
function Controller:_Cough(strength)
 local barks=math.random(2,3)
 self._coughT=os.clock();self._coughBarks=barks;self._coughK=.6+.4*strength
 if COUGH~='' then
  for i=1,barks do task.delay((i-1)*(.28+math.random()*.08),function()
   local snd=Instance.new('Sound');snd.Name='Cough';snd.SoundId=COUGH;snd.Volume=.32+.12*math.random();snd.PlaybackSpeed=(1.02+math.random()*.12)*(i==barks and .94 or 1)
   snd.Parent=game:GetService('SoundService');snd:Play();game:GetService('Debris'):AddItem(snd,3)
  end) end
 end
end
function Controller:_CoughStep(dt)
 local t0=self._coughT;local cam=workspace.CurrentCamera
 if not t0 or not cam then return end
 local t=os.clock()-t0;local barks=self._coughBarks or 2;local span=barks*.32+.5
 if t>span then self._coughT=nil
  if self._coughBlur then self._coughBlur:Destroy();self._coughBlur=nil end
  if self._coughCC then self._coughCC:Destroy();self._coughCC=nil end
  return end
 local k=self._coughK or 1
 local phase=(t%.32)/.32;local bark=t<barks*.32 and math.exp(-phase*7)*math.sin(phase*math.pi) or 0
 local fade=1-smooth((t-barks*.32)/.5)
 if self._player:GetAttribute('EHReduceMotion')~=true then
  cam.CFrame=cam.CFrame*CFrame.Angles(math.rad(-3.2*bark*k),0,math.rad(.9*bark*k*(math.random()<.5 and -1 or 1)))
 end
 if not self._coughBlur then self._coughBlur=Instance.new('BlurEffect');self._coughBlur.Name='CoughBlur';self._coughBlur.Parent=cam end
 if not self._coughCC then self._coughCC=Instance.new('ColorCorrectionEffect');self._coughCC.Name='CoughTint';self._coughCC.Parent=Lighting end
 self._coughBlur.Size=(3+7*bark)*k*fade
 self._coughCC.TintColor=Color3.new(1,1,1):Lerp(Color3.fromRGB(232,224,196),.6*fade*k);self._coughCC.Saturation=-.15*fade*k
end
function Controller:_Fan(floor,b,dt)
 local fanAt=floor:GetAttribute('ExtractFanAt')
 if not b.rotor or type(fanAt)~='number' then return end
 local spin=smooth((workspace:GetServerTimeNow()-fanAt)/Config.Fumes.FanSpinUp)
 b.fanAngle=((b.fanAngle or 0)+dt*spin*14)%(math.pi*2)
 local c=b.fanCentre
 b.rotor:PivotTo(CFrame.new(c)*CFrame.fromAxisAngle(b.fanAxis,b.fanAngle)*CFrame.new(-c)*b.rotorBase)
 if not b.fanSound then
  local s=Instance.new('Sound');s.Name='ExtractFanLoop';s.SoundId=Config.Sounds.fan;s.Looped=true;s.Volume=0;s.RollOffMinDistance=10;s.RollOffMaxDistance=110
  local at=Instance.new('Attachment');at.WorldPosition=c;at.Parent=workspace.Terrain;s.Parent=at;s:Play();b.fanSound=s
  self._scope:Add(at)
 end
 b.fanSound.Volume=.55*spin;b.fanSound.PlaybackSpeed=.6+.9*spin
end
function Controller:_Board(floor,b)
 local board=b.board;if not board then return end
 local g=board:FindFirstChildOfClass('SurfaceGui');local list=g and g:FindFirstChild('List',true)
 if not list then return end
 local order=floor:GetAttribute('BedOrder') or ''
 local shut=floor:GetAttribute('BedsShut') or 0
 local key=order..'|'..shut
 if b.boardKey==key then return end;b.boardKey=key
 local i=0
 for n in string.gmatch(order,'%d+') do
  i+=1
  local row=list:FindFirstChild('Row'..i)
  if row then row.Text=string.format('%d.  FILTER %s',i,n);row.TextTransparency=(i<=shut) and .7 or 0 end
 end
end
function Controller:_Beds(floor,b)
 for i,w in b.bedWater do
  if floor:GetAttribute('Bed'..i..'ShutAt') and not w.sunk then w.sunk=true;TweenService:Create(w.part,TweenInfo.new(8,Enum.EasingStyle.Sine),{CFrame=w.base*CFrame.new(0,-.6,0)}):Play() end
 end
 for i,e in b.bubbles do e.Enabled=not floor:GetAttribute('Bed'..i..'ShutAt') end
 -- hall power: out for the Power job (a heavy clunk), back on with the last breaker
 local want=(floor:GetAttribute('HallPower')==0) and .05 or 1
 if b.powerWant~=nil and b.powerWant~=want and want<1 then
  local s=Instance.new('Sound');s.SoundId=Config.Sounds.clunk;s.Volume=1;s.PlaybackSpeed=.45;s.Parent=game:GetService('SoundService');s:Play();game:GetService('Debris'):AddItem(s,4)
 end
 b.powerWant=want
 b.power=(b.power or 1)+(want-(b.power or 1))*math.min(1,(want<1 and 6 or 1.2)*(1/60))
 for _,h in b.hall do h.l.Brightness=h.base*b.power end
 if b.bulbPower~=math.floor(b.power*50) then b.bulbPower=math.floor(b.power*50)
  for _,u in b.bulbs do u.p.Color=Color3.new(.04,.035,.03):Lerp(u.base,b.power) end
 end
 -- old lamps: mostly steady, now and then a short stutter (never a strobe)
 local t=os.clock()
 for _,f in b.flicker do
  local n=math.noise(t*1.7,f.seed)
  local k=(n>.38) and (.15+.85*math.abs(math.noise(t*30,f.seed))) or 1
  f.l.Brightness=f.base*k*b.power
 end
end
function Controller:Start()
 if Shared.Parent:GetAttribute('PlaceRole')=='Lobby' then return end
 if okRL then pcall(RadioLine.Start) end
 self._scope:Add(self._player:GetAttributeChangedSignal('EHL3ToastSerial'):Connect(function()
  local t=self._player:GetAttribute('EHL3Toast');if t then self:_Toast(t) end
 end))
 local okM,MartyF3=pcall(require,Shared.Utilities.MartyF3Client)
 if okM then pcall(MartyF3.Start,function()return self:_Floor()end,self._scope) else warn('[ElevatorHorror] Marty F3 client missing: '..tostring(MartyF3)) end
 -- the cough shake runs after the camera has been placed
 RunService:BindToRenderStep('BW3Cough',Enum.RenderPriority.Camera.Value+5,function(dt)pcall(self._CoughStep,self,dt)end)
 self._scope:Add(function()RunService:UnbindFromRenderStep('BW3Cough')end)
 self._scope:Add(RunService.RenderStepped:Connect(function(dt)
  dt=math.min(dt,1/20)
  local floor=self:_Floor();local b=self._bound
  local cam=workspace.CurrentCamera;local eye=cam and cam.CFrame.Position or Vector3.zero
  if floor and b then
   local ok,err=pcall(function()self:_Fog(floor,b,dt,eye);self:_Fan(floor,b,dt);self:_Board(floor,b);self:_Beds(floor,b)end)
   if not ok and not self._warned then self._warned=true;warn('[ElevatorHorror] Level 3 client: '..tostring(err)) end
  elseif self._fogBase then
   local base=self._fogBase;self._fogBase=nil;self._fog=0
   Lighting.FogEnd,Lighting.FogColor,Lighting.FogStart=base[1],base[2],base[3]
  end
 end))
end
function Controller:Destroy()
 if self._fogBase then local base=self._fogBase;Lighting.FogEnd,Lighting.FogColor,Lighting.FogStart=base[1],base[2],base[3] end
 if self._scope then self._scope:Destroy() end
end
return table.freeze(Controller)
