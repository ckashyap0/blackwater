--!nonstrict
-- LEVEL 3: THE CHEMICAL PLANT, client side (Dec 5 rebuild; presentation only, the server owns all state).
-- The old filtration client is in ServerStorage.BW_ScriptBackups.FiltrationController_Dec5f3.
--  * FOG: the floor's own dark fog, grade and specular (Config.Level3.Lighting) while you are on it; closer and ochre
--    in the FAN ROOM until the extract fan has run. The station's values are put back when the floor is gone.
--  * FUMES: the only gas on the floor is in the fan room (00_Kept.Fog.FumeSource*); it thins out once the fan runs
--    (ExtractFanAt). The hall dust motes thin less. You only cough in the fan room.
--  * LIGHTS (Dec 11 vfx): safe flicker (Config.Level3.Lighting.Flicker: <=8 Hz dips, short bursts, long gaps, none
--    with EHReduceMotion/EHReduceFlashing); hall dust beams dim with the hall power; sparks when the power goes.
-- Fan shaft runs along local X. Both the power-up and reverse scare use the hub pivot.
--  * BED BOARD: the authored SurfaceGui on BedBoard shows this run's order (BedOrder) and dims the shut ones.
--  * BEDS: a shut bed's water sinks a little (Bed<n>ShutAt).
--  * TOAST: EHL3Toast in the authored FiltrationHud (Toast).
--  * MARTY: Utilities.MartyF3Client draws him from the floor attributes.
local RunService=game:GetService('RunService')
local TweenService=game:GetService('TweenService')
local Lighting=game:GetService('Lighting')
local Shared=game.ReplicatedStorage.Game.Shared
local Scope=require(Shared.Utilities.CleanupScope)
local MobilePerf=require(Shared.Utilities.MobilePerf) -- (R51) fume rates go through the tier particle scale
local AuthoredGui=require(Shared.Utilities.AuthoredGui)
local Refs=require(Shared.Utilities.FloorRefs)
local Config=require(Shared.Config.Level3)
local HallLook=require(Shared.Utilities.F3HallLook) -- (R61) light of the filter bed hall, off when the workspace attribute BWHallLook is false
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
local function clearPowered(b)
 if not b then return end
 for lamp,entry in b.powered do
  if lamp.Parent then lamp.Brightness=entry.base end
  entry.dip=nil
 end
end
-- (R75, multiplayer) everything _Bind reads has to be here: the floor is taken on once its parts have stopped arriving for .6 s (or after 9 s)
function Controller:_Arrived(m)
 local a=self._arriving;local t=os.clock()
 if not a or a.m~=m then a={m=m,n=-1,t0=t,same=t,ask=0};self._arriving=a end
 if t>=a.ask then a.ask=t+.2;local n=#m:GetDescendants();if n~=a.n then a.n=n;a.same=t end end
 return t-a.same>.6 or t-a.t0>9
end
function Controller:_Floor()
 local f=self._floor
 if f and f.Parent and f:GetAttribute('EncounterId')=='Level3' then return f end
 clearPowered(self._bound);self._floor=nil;self._bound=nil
 local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment')
 if env then for _,m in env:GetChildren() do if m:GetAttribute('EncounterId')=='Level3' then if not self:_Arrived(m) then return nil end;self._floor=m;self:_Bind(m);return m end end end
 return nil
end
function Controller:_Offset(floor)
 local dock=floor:FindFirstChild('ElevatorDock',true)
 return dock and (dock.Position-Vector3.new(0,-280,-8)) or Vector3.zero
end
-- (R75) the floor reaches a phone or a slow connection in pieces, and the first piece used to decide what moves for the whole run: a pump or a
-- starter that arrived a moment later stayed dead. So this is asked again until everything is there
local function bindMachines(m,b)
 if not b.fanDone then
  local kept=m:FindFirstChild('00_Kept');local fan=kept and kept:FindFirstChild('Fan')
  b.rotor=fan and fan:FindFirstChild('FanRotor')
  if b.rotor then
   b.fanCentre=b.rotor:GetPivot().Position
   b.pilot=fan:FindFirstChild('FanPilot')
   local panel=fan:FindFirstChild('StarterAssembly')
   if panel then
    b.needle=panel:FindFirstChild('Needle')
    b.gauge=panel:FindFirstChild('Spindle')
    b.plunger={}
    for _,p in panel:GetChildren() do if p:GetAttribute('Plunger') then b.plunger[p]=p.CFrame end end -- (R75) the T handle: three meshes that move as one
   end
  end
  b.fanDone=b.rotor~=nil and b.pilot~=nil and b.needle~=nil and b.gauge~=nil and (function()local n=0;for _ in b.plunger do n+=1 end;return n>=3 end)()
 end
 if b.pump then return end
 -- (R75) the header's hand pump: a lever on a pin, the rod it lifts, a needle
 local acts=m:FindFirstChild('04_Interactables');local set=acts and acts:FindFirstChild('HeaderPumpSet')
 local lever,rod,needle=set and set:FindFirstChild('Lever'),set and set:FindFirstChild('Rod__Galv'),set and set:FindFirstChild('Needle')
 if lever and rod and needle and lever.PrimaryPart and needle.PrimaryPart and #lever:GetChildren()>=4 and #needle:GetChildren()>=3 then b.pump={lever=lever,rod=rod,needle=needle,l0=lever:GetPivot(),r0=rod.CFrame,n0=needle:GetPivot()*CFrame.Angles(0,0,-math.rad(120)),show=0} end
end
function Controller:_Bind(m)
 local b={emitters={},bedWater={}}
 local kept=m:FindFirstChild('00_Kept')
 local fog=kept and kept:FindFirstChild('Fog')
 if fog then for _,e in fog:GetDescendants() do if e:IsA('ParticleEmitter') then table.insert(b.emitters,{e=e,rate=MobilePerf.AuthoredRate(e),hall=string.find(e.Parent.Name,'^HallFog')~=nil}) end end end
 bindMachines(m,b)
 -- (Dec 11, Ryan: 'the gas ONLY in the fan area') the fume zone is the fan room (01_Shell.FanRoom); the fan clears it
 b.fanRoomZone={c=Vector3.new(-165,-272,-55),h=Vector3.new(35,8,25)}
 -- (Dec 11 vfx) fumes run at half rate on low graphics quality
 local okQ,q=pcall(function()return UserSettings():GetService('UserGameSettings').SavedQualityLevel.Value end)
 if okQ and q>=1 and q<=3 then for _,e in b.emitters do if e.e.Name=='Fumes' then e.rate*=.5 end end end
 -- hall dust beams (00_Kept.Fog.HallFogShaft*.DustBeam) follow the hall power
 b.beams={};if fog then for _,d in fog:GetDescendants() do if d:IsA('Beam') then table.insert(b.beams,{b=d,base=d.Brightness}) end end end
 local shell=m:FindFirstChild('01_Shell');local beds=shell and shell:FindFirstChild('Beds')
 if beds then for i=1,6 do local bf=beds:FindFirstChild('Bed'..i);local w=bf and bf:FindFirstChild('Water');if w then b.bedWater[i]={part=w,base=w.CFrame} end end end
 local it=m:FindFirstChild('04_Interactables')
 b.board=it and it:FindFirstChild('BedBoard')
 -- (Dec 5 b) air-scour bubbles on each running bed, and the old lamps that flicker (BW3Flicker attribute on the light)
 b.bubbles={};b.flicker={};b.hall={}
 -- hall lights that go out with the hall power (Power job)
 local props=m:FindFirstChild('06_Props');local hb=props and props:FindFirstChild('HighBays')
 b.bulbs={};b.live={}
 if hb then for _,l in hb:GetDescendants() do
  if l:IsA('Light') and not l:GetAttribute('BW3Flicker') then table.insert(b.hall,{l=l,base=l.Brightness}) end
  if l:IsA('Light') and l.Enabled and not l:GetAttribute('BW3Dead') then table.insert(b.live,l) end
  if l:IsA('BasePart') and l.Material==Enum.Material.Neon then table.insert(b.bulbs,{p=l,base=l.Color}) end
 end end
 for _,d in m:GetDescendants() do
  -- (R60) the pilot lamps on the four breaker panels are fed by the hall too: dark in the blackout, back with the last breaker (the other F3MCC cabinets on the floor stay lit)
  if d:IsA('BasePart') and d.Material==Enum.Material.Neon and d.Parent.Name=='F3MCC' and d.Parent.Parent.Name=='NorthStrip' then table.insert(b.bulbs,{p=d,base=d.Color}) end
  if d.Name=='BedBubbles' and d:GetAttribute('Bed') then local e=d:FindFirstChildOfClass('ParticleEmitter');if e then b.bubbles[d:GetAttribute('Bed')]=e end end
  if d:IsA('Light') and d:GetAttribute('BW3Flicker') and not d:GetAttribute('BW3Dead') then table.insert(b.flicker,{l=d,base=d.Brightness,next=os.clock()+2+math.random()*10}) end
 end
 -- (Dec 20 f3list) each dust shaft belongs to the high bay it hangs under: it only shows while that lamp is lit on
 -- this screen (the Lift payoff's lights-die beat and dead bays left shafts glowing under dark lamps)
 if hb then for _,e in b.beams do local a=e.b.Attachment0;local top=a and a.WorldPosition
  if top then for _,p in hb:GetDescendants() do if p.Name=='HBLight' and p:IsA('BasePart') and (p.Position-top).Magnitude<2 then
   e.lamp={};for _,l in p:GetChildren() do if l:IsA('Light') then table.insert(e.lamp,l) end end;break end end end end end
 b.powered={}
 for _,entry in b.hall do b.powered[entry.l]=entry end
 for _,entry in b.flicker do b.powered[entry.l]=entry end
 if self._hallLook then HallLook.Restore(self._hallLook) end
 self._hallLook=HallLook.new(m,self:_Offset(m),b.powered,b.beams,b.emitters)
 self._bound=b
end
local Voice=require(game.ReplicatedStorage.Game.Shared.Utilities.F3Voice) -- (R79)
function Controller:_Threat(floor)
 local state=floor and floor:GetAttribute('MF3State')
 local concealed=floor and self._player:GetAttribute('EHHiding') and not self._player:GetAttribute('EHInVent')
  and not self._player:GetAttribute('EHCinematic') and (self._player:GetAttribute('EHLifeState') or 'Alive')=='Alive' and state~='Kill'
 if concealed and not self._concealed then
  local label=Instance.new('TextLabel')
  label.Name='ShelterState';label.BackgroundTransparency=1;label.AnchorPoint=Vector2.new(.5,.5)
  label.Size=UDim2.fromOffset(140,22);label.Position=UDim2.fromScale(.5,.73)
  label.Text='';label.Font=Enum.Font.Code;label.TextSize=15;label.TextStrokeTransparency=.45
  label.TextColor3=Color3.fromRGB(207,218,210);label.ZIndex=19;label.Parent=self._screen
  self._concealed=label
 end
 -- (Dec 27) he saw you get in: say so, while there is still time to run
 if self._concealed then self._concealed.Visible=not not concealed and not floor:GetAttribute('MF3ClosetAt');self._concealed.Text=concealed and floor:GetAttribute('MF3SawUserId')==self._player.UserId and '—  HE SAW YOU  —' or '' end -- (R78, Ryan: no HIDDEN label)
 if concealed then self._screen.Enabled=true end
 local eligible=floor and not self._player:GetAttribute('EHHiding') and not self._player:GetAttribute('EHInVent')
  and (not self._player:GetAttribute('EHL3InChamber') or floor:GetAttribute('MF3Below')==true) -- (R87: unless he is on his way down) -- (R78: he is up there, not down here with you: the word comes as you climb out)
  and not self._player:GetAttribute('EHCinematic') -- (R76: a small scene that was running no longer holds HIDE back)
  and (self._player:GetAttribute('EHLifeState') or 'Alive')=='Alive'
 local danger=state=='Telegraph' or state=='Drop' or state=='Hunt' or state=='Search' and floor:GetAttribute('MF3Prowl')==true
 if not danger and state~='Search' then self._freshHunt=true end
 if not eligible or not danger then
  self._threat=nil
  local h=self._screen:FindFirstChild("HallWarning")
  -- (R76) the word can arrive a moment before he does. It used to be wiped on that very frame and never came back: that was the long wait for HIDE
  if h and os.clock()>(self._sayUntil or 0) and (not eligible or os.clock()-(self._warnAt or -30)>2.7) then h.Visible=false end
  return
 end
 -- (R84, Ryan: 'don't say HIDE when he reappears, it should be a surprise') the last run says HE'S BACK once and never again
 local last=floor:GetAttribute('Stage')=='Lift'
 if not self._threat and not (last and self._saidBack==floor) then self:_Toast(Config.Text.RoomWarning) end
 if last then self._saidBack=floor end
 self._threat=state
end
-- (R78, Ryan: 'show it where HIDE was, don't have another weird UI thing for that') every word on this floor is in the one place
function Controller:_Word(text,size,hold)
 local h=self._screen:FindFirstChild("HallWarning") or Instance.new("TextLabel")
 self._screen.Enabled=true
 h.Name="HallWarning";h.Visible=true;h.BackgroundTransparency=1;h.AnchorPoint=Vector2.new(.5,.5)
 h.Position=UDim2.fromScale(.5,.34);h.Size=UDim2.fromOffset(620,38)
 h.Text=text;h.Font=Enum.Font.GothamBold;h.TextSize=size;h.TextColor3=Color3.new(1,1,1);h.TextWrapped=true
 h.TextStrokeTransparency=.35;h.TextTransparency=0;h.ZIndex=20;h.Parent=self._screen
 if self._hideFade then self._hideFade:Cancel() end
 self._hideFade=TweenService:Create(h,TweenInfo.new(.6,Enum.EasingStyle.Sine,Enum.EasingDirection.Out,0,false,hold),{TextTransparency=1,TextStrokeTransparency=1})
 self._hideFade:Play()
end
function Controller:_Toast(text)
 if text==Config.Text.HeardVoice then self._sayUntil=os.clock()+1.9;self:_Word('HE HEARD YOU',26.4,1.3);return end -- (R79: also in the middle of a hunt, that is when it matters)
 if text==Config.Text.RoomWarning or text==Config.Text.RoofWarning then
  if self._player and (self._player:GetAttribute('EHHiding') or self._player:GetAttribute('EHInVent') or self._player:GetAttribute('EHMartyKillAt')) then return end
  local existing=self._screen:FindFirstChild("HallWarning")
  -- (Dec 27, Ryan: too repetitive) once a chase, however often it is asked for. (R75: 'it should be INSTANT') but every new chase shows it at
  -- once: he has been away since the last one
  local ago=os.clock()-(self._warnAt or -30)
  if ago<3 or (ago<18 and not self._freshHunt) then return end
  self._freshHunt=false
  self._warnN=(self._warnN or 0)+1
  self._warnAt=os.clock()
  self._toastSerial=(self._toastSerial or 0)+1
  self._toast.Visible=false
  self._screen.Enabled=true
  -- (R76) the word is the right advice for that hunt: in the lab and after the breakers you hide, after the filters you run. (R78) the end: he is back
  local at=self._floor and self._floor:GetAttribute('Stage');self._sayUntil=0
  require(game.ReplicatedStorage.Game.Shared.Utilities.MartyNoise).Play('Alarm',nil,.8) -- (R84) the building says it with the word
  self:_Word((at=='Filter4' and 'RUN') or (at=='Lift' and "HE'S BACK") or 'HIDE',26.4,1.65)
  return
 end
 if self._threat then return end -- (his word stands while he is about)
 self._sayUntil=os.clock()+math.max(2.2,.8+#text*.05)+.6
 self:_Word(text,19,math.max(2.2,.8+#text*.05))
end
function Controller:_Fog(floor,b,dt,eye)
 local fanAt=floor:GetAttribute('ExtractFanAt')
 local now=workspace:GetServerTimeNow()
 local thin=1
 if type(fanAt)=='number' then thin=1-smooth((now-fanAt-Config.Fumes.FanSpinUp)/Config.Fumes.ThinSeconds) end
 if b.thin~=thin then
  b.thin=thin
  for _,e in b.emitters do local k=e.hall and (Config.Fumes.HallThin+(1-Config.Fumes.HallThin)*thin) or thin;MobilePerf.SetRate(e.e,e.rate*k);e.e.Enabled=k>.02 end
  if b.gasGlow==nil then local g=floor:FindFirstChild('GasGlow',true);b.gasGlow=g and g:FindFirstChildOfClass('Light') or false;b.gasBase=b.gasGlow and b.gasGlow.Brightness or 0 end -- (R88, Ryan: 'see the gas in the fan room from far away') a dim sick light in it, gone with the gas
  if b.gasGlow then b.gasGlow.Brightness=b.gasBase*thin;b.gasGlow.Enabled=thin>.02 end
 end
 local z=b.fanRoomZone;local p=eye-(z.c+self:_Offset(floor))
 local inZone=math.abs(p.X)<=z.h.X and math.abs(p.Y)<=z.h.Y and math.abs(p.Z)<=z.h.Z
 -- (Dec 6, Ryan: 'the gas loads in once you get in here') the fume haze builds up as you walk towards the room
 -- (full at the doorway, nothing 35 studs out) instead of snapping on at the door; the room's own fume clouds
 -- (00_Kept.Fog.FumeSource*) are what you see from across the hall
 local out=Vector3.new(math.max(0,math.abs(p.X)-z.h.X),math.max(0,math.abs(p.Y)-z.h.Y),math.max(0,math.abs(p.Z)-z.h.Z)).Magnitude
 local near=1-smooth(out/35)
 local want=thin*(inZone and 1 or .55*near)
 self._fog=(self._fog or 0)+(want-(self._fog or 0))*(1-math.exp(-dt*2.5))
 local F=Config.Lighting;local k=self._fog
 if not self._fogBase then
  self._fogBase={Lighting.FogEnd,Lighting.FogColor,Lighting.FogStart,Lighting.EnvironmentSpecularScale}
  if F.EnvironmentSpecularScale then Lighting.EnvironmentSpecularScale=F.EnvironmentSpecularScale end
  local cc=Lighting:FindFirstChild('BlackwaterGrade')
  if cc and F.Grade then self._gradeBase={cc,cc.Contrast,cc.Saturation,cc.TintColor};cc.Contrast=F.Grade.Contrast;cc.Saturation=F.Grade.Saturation;cc.TintColor=F.Grade.TintColor end
 end
 Lighting.FogEnd=F.FogEnd+(45-F.FogEnd)*k;Lighting.FogStart=F.FogStart*(1-k)
 Lighting.FogColor=F.FogColor:Lerp(Color3.fromRGB(88,80,50),k)
 -- (Dec 6 / Dec 11) coughing: only in the fan-room fumes, now and then, until the fan has cleared them
 local dose=inZone and thin or 0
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
-- (R75) every stroke of the header throws the lever down and lets it rise; the needle climbs with the pressure
function Controller:_Pump(floor,b,dt)
 if not (b.pump and b.fanDone) and os.clock()>(b.askAt or 0) then b.askAt=os.clock()+.5;bindMachines(floor,b) end
 local p=b.pump
 if not p or not p.lever.Parent then return end
 local since=workspace:GetServerTimeNow()-(tonumber(floor:GetAttribute('Beat_StepPump')) or -100)
 local k=since<0 and 0 or since<.16 and smooth(since/.16) or 1-smooth((since-.16)/.42)
 local want=(floor:GetAttribute('HeaderPressure') or 0)/100
 local show=p.show+(want-p.show)*(1-math.exp(-dt*4))
 if k==p.k and math.abs(show-p.show)<1e-4 then return end
 p.k=k;p.show=show
 p.lever:PivotTo(p.l0*CFrame.Angles(math.rad(33)*k,0,0))
 p.rod.CFrame=p.r0+Vector3.new(0,-.34*k,0)
 p.needle:PivotTo(p.n0*CFrame.Angles(0,0,math.rad(120-190*show-9*k)))
end
function Controller:_Fan(floor,b,dt)
 local fanAt=floor:GetAttribute('ExtractFanAt')
 if not b.rotor or not b.rotor.Parent then return end
 local start=type(fanAt)=='number' and fanAt or nil
 local t=workspace:GetServerTimeNow()
 local elapsed=start and math.max(0,t-start) or 0
 local duration=math.max(.1,Config.Fumes.FanSpinUp)
 local u=math.min(1,elapsed/duration)
 local spin=u*u*(3-2*u)
 local stroke=floor:GetAttribute('Beat_StepFan')
 if b.plunger and (b.lastPrime~=stroke or b.lastStart~=start or b.moving) then
  b.lastPrime=stroke;b.lastStart=start
  local since=t-math.max(tonumber(stroke) or -100,start or -100)
  local push=math.sin(math.pi*math.clamp(since/.36,0,1))^2
  for p,cf in b.plunger do p.CFrame=cf+Vector3.new(-p:GetAttribute('Plunger')*push,0,0) end
  if b.needle and b.gauge then
   b.needle.CFrame=b.gauge.CFrame*CFrame.new(-.019,0,0)*CFrame.Angles(2.09-2.9*spin-.4*push,0,0)*CFrame.new(0,.14,0)
  end
  b.moving=since<.37 or start and u<1
 end
 if not start or elapsed<=0 then return end
 if not b.running then
  b.running=true
  b.rotorBase=b.rotor:GetPivot()
  b.fanCentre=b.rotorBase.Position
  if b.pilot then
   b.pilot.Color=Color3.fromRGB(88,177,109)
   local lamp=b.pilot:FindFirstChildWhichIsA('Light')
   if lamp then lamp.Color=b.pilot.Color end
  end
 end
 local c=b.fanCentre
 -- Integral of smoothstep. No accumulating angle error on a slow phone.
 local angle=14*(duration*(u^3-.5*u^4)+math.max(0,elapsed-duration))
 b.rotor:PivotTo(b.rotorBase*CFrame.Angles(angle%(math.pi*2),0,0))
 if not b.fanSound then
  local s=Instance.new('Sound');s.Name='ExtractFanLoop';s.SoundId=Config.Sounds.fan;s.Looped=true;s.Volume=0;s.RollOffMinDistance=10;s.RollOffMaxDistance=110
  local at=Instance.new('Attachment');at.WorldPosition=c;at.Parent=workspace.Terrain;s.Parent=at;s:Play();b.fanSound=s
  self._scope:Add(at)
 end
 b.fanSound.Volume=.55*spin;b.fanSound.PlaybackSpeed=.6+.9*spin
end
function Controller:_Board(floor,b)
 local board=b.board
 if not board or not board.Parent then
  local it=floor:FindFirstChild('04_Interactables')
  board=it and it:FindFirstChild('BedBoard')
  b.board=board;b.boardKey=nil
 end
 if not board then return end
 local g=board:FindFirstChildOfClass('SurfaceGui');local list=g and g:FindFirstChild('List',true)
 if not list then return end
 local order=floor:GetAttribute('BedOrder') or ''
 local down={};for n in string.gmatch(order,'%d+') do if floor:GetAttribute('Bed'..n..'ShutAt') then table.insert(down,n) end end
 local key=order..'|'..table.concat(down,',')
 if b.boardKey==key then return end;b.boardKey=key
 local i=0
 for n in string.gmatch(order,'%d+') do
  i+=1
  local row=list:FindFirstChild('Row'..i)
  if row then row.Text=string.format('%d.  FILTER %s',i,n);row.TextTransparency=table.find(down,n) and .7 or 0 end
 end
end
function Controller:_Beds(floor,b)
 -- (R110) the wrong filter: a flat buzz from the wheel you turned, heard by whoever is near
 local wrong=floor:GetAttribute('WrongBedAt')
 if wrong~=b.wrongAt then
  if b.wrongKnown and wrong then
   local at=Refs.Find(floor,'BedStand'..tostring(floor:GetAttribute('WrongBedRef') or 1))
   if at then for i,sp in {.62,.5} do task.delay((i-1)*.2,function()local a=Instance.new('Attachment');a.WorldPosition=at.Position;a.Parent=workspace.Terrain;local s=Instance.new('Sound');s.SoundId='rbxassetid://9119592127';s.Volume=1.1;s.PlaybackSpeed=sp;s.RollOffMinDistance=12;s.RollOffMaxDistance=90;s.Parent=a;s:Play();game:GetService('Debris'):AddItem(a,4) end) end end
  end
  b.wrongAt=wrong
 end
 b.wrongKnown=true
 for i,w in b.bedWater do
  if floor:GetAttribute('Bed'..i..'ShutAt') and not w.sunk then w.sunk=true;TweenService:Create(w.part,TweenInfo.new(8,Enum.EasingStyle.Sine),{CFrame=w.base*CFrame.new(0,-.6,0)}):Play()
  -- (Dec 12 QA) a wrong filter opens every bed again: the water comes back up
  elseif not floor:GetAttribute('Bed'..i..'ShutAt') and w.sunk then w.sunk=false;TweenService:Create(w.part,TweenInfo.new(2.5,Enum.EasingStyle.Sine),{CFrame=w.base}):Play() end
 end
 for i,e in b.bubbles do e.Enabled=not floor:GetAttribute('Bed'..i..'ShutAt') end
 -- hall power: out for the Power job (a heavy clunk), back on with the last breaker
 -- (Dec 25, Ryan: 'the lights should work after you turn it on') every breaker brings a part of the hall back; once all four are on
 -- the hall is brighter than it was before the cut
 local want=(floor:GetAttribute('HallPower')==0) and .05+.13*(floor:GetAttribute('HallPart') or 0) or (floor:GetAttribute('PowerBackAt') and 1.35 or 1)
 if b.powerWant~=nil and b.powerWant~=want and want<1 then
  local s=Instance.new('Sound');s.SoundId=Config.Sounds.clunk;s.Volume=1;s.PlaybackSpeed=.45;s.Parent=game:GetService('SoundService');s:Play();game:GetService('Debris'):AddItem(s,4)
  self:_Sparks(b)
 end
 b.powerWant=want
 b.power=(b.power or 1)+(want-(b.power or 1))*math.min(1,(want<1 and 6 or 1.2)*(1/60))
 for _,h in b.hall do h.l.Brightness=h.base*b.power*(h.dip or 1)*(h.look or 1) end
 for _,e in b.beams do
  -- (Dec 20 f3list) fades with its own lamp (about half a second), off entirely once the lamp is dark
  local on=1;if e.lamp then on=0;for _,l in e.lamp do if l.Enabled and l.Brightness>.05 then
   local record=b.powered[l]
   on=math.max(on,(record and record.dip) or 1)
  end end end
  e.k=(e.k or on)+(on-(e.k or on))*math.min(1,4*(1/60));e.b.Enabled=e.k>.02
  e.b.Brightness=e.base*b.power*e.k*(e.look or 1)
 end
 if b.bulbPower~=math.floor(b.power*50) then b.bulbPower=math.floor(b.power*50)
  for _,u in b.bulbs do u.p.Color=Color3.new(.04,.035,.03):Lerp(u.base,math.min(1,b.power)) end
 end
 -- old lamps: mostly steady, now and then a short stutter (never a strobe). Photosensitivity: dips (not black-outs)
 -- at <=8 Hz, bursts <=.6 s, >=8 s apart; steady for players with reduced motion / flashing
 local t=os.clock();local FL=Config.Lighting.Flicker or {Hz=6,Burst=.5,Gap=8,Low=.35}
 local calm=self._player:GetAttribute('EHReduceMotion')==true or self._player:GetAttribute('EHReduceFlashing')==true
 for _,f in b.flicker do
  local k=1
  if not calm then
   if f.start and t-f.start>math.min(FL.Burst,.6) then f.start=nil;f.next=t+math.max(FL.Gap,8)+math.random()*8 end
   if not f.start and t>=f.next then f.start=t end
   if f.start then local hz=math.min(FL.Hz,8);k=(math.floor((t-f.start)*hz*2)%2==0) and (FL.Low or .35) or 1 end
  end
  f.l.Brightness=f.base*(f.dip or k)*b.power*(f.look or 1)
  -- (Dec 20 lightshaft) a flickering lamp's dust shaft (BWShaft attribute) dims once per burst with it, gently, never strobing
  local sh=f.l:GetAttribute('BWShaft');if sh then for _,e in b.beams do if e.b:GetAttribute('BWShaft')==sh then e.b.Brightness=e.base*b.power*(e.k or 1)*(f.start and .8 or 1)*(e.look or 1) end end end
 end
end
-- (Dec 11 vfx) sparks when the hall power goes: a few live high bays spit sparks and flash once (at most every 4 s)
local SPARKTEX='rbxasset://textures/particles/sparkles_main.dds'
function Controller:_Sparks(b)
 local S=Config.Lighting.Sparks or {Emit=12,Flash=.1,MinGap=4}
 if os.clock()<(self._sparkAt or 0) then return end;self._sparkAt=os.clock()+math.max(S.MinGap,4)
 local cam=workspace.CurrentCamera;local eye=cam and cam.CFrame.Position or Vector3.zero
 local list={};for _,l in b.live do local p=l.Parent;if p and p:IsA('BasePart') then table.insert(list,p) end end
 table.sort(list,function(x,y)return (x.Position-eye).Magnitude<(y.Position-eye).Magnitude end)
 local calm=self._player:GetAttribute('EHReduceMotion')==true or self._player:GetAttribute('EHReduceFlashing')==true
 for i=1,math.min(3,#list) do
  local at=Instance.new('Attachment');at.Name='BW3Sparks';at.WorldPosition=list[i].Position;at.Parent=workspace.Terrain
  local e=Instance.new('ParticleEmitter');e.Texture=SPARKTEX;e.Enabled=false;e.Color=ColorSequence.new(Color3.fromRGB(255,196,120));e.LightEmission=1;e.LightInfluence=0
  e.Size=NumberSequence.new(.14,0);e.Lifetime=NumberRange.new(.4,.8);e.Speed=NumberRange.new(6,12);e.SpreadAngle=Vector2.new(70,70);e.EmissionDirection=Enum.NormalId.Bottom
  e.Acceleration=Vector3.new(0,-60,0);e.Drag=1;e.Parent=at;e:Emit(S.Emit)
  if not calm and i==1 then local pl=Instance.new('PointLight');pl.Color=Color3.fromRGB(255,196,120);pl.Brightness=3;pl.Range=10;pl.Parent=at;task.delay(math.min(S.Flash,.12),function()pl:Destroy()end) end
  game:GetService('Debris'):AddItem(at,2)
 end
end
function Controller:Start()
 if Shared.Parent:GetAttribute('PlaceRole')=='Lobby' then return end
 if okRL then pcall(RadioLine.Start) end
 self._scope:Add(self._player:GetAttributeChangedSignal('EHL3ToastSerial'):Connect(function()
  local t=self._player:GetAttribute('EHL3Toast');if t then self:_Toast(t) end
 end))
 local okM,MartyF3=pcall(require,Shared.Utilities.MartyF3Client)
 if okM then pcall(MartyF3.Start,function()return self:_Floor()end,self._scope,function(l)
  return self._bound and self._bound.powered[l]
 end) else warn('[ElevatorHorror] Marty F3 client missing: '..tostring(MartyF3)) end
 -- the cough shake runs after the camera has been placed
 RunService:BindToRenderStep('BW3Cough',Enum.RenderPriority.Camera.Value+5,function(dt)pcall(self._CoughStep,self,dt)end)
 self._scope:Add(function()RunService:UnbindFromRenderStep('BW3Cough')end)
 self._scope:Add(RunService.RenderStepped:Connect(function(dt)
  dt=math.min(dt,1/20)
  local floor=self:_Floor();local b=self._bound
  self:_Threat(floor)
  if floor then local okV,errV=pcall(Voice.Step,floor,function(t)self:_Toast(t)end);if not okV and not self._voiceWarned then self._voiceWarned=true;warn('[ElevatorHorror] Level 3 voice: '..tostring(errV)) end elseif self._hadFloor then Voice.Stop() end
  self._hadFloor=floor~=nil
  local cam=workspace.CurrentCamera;local eye=cam and cam.CFrame.Position or Vector3.zero
  if floor and b then
   local ok,err=pcall(function()self:_Fog(floor,b,dt,eye);self:_Fan(floor,b,dt);self:_Pump(floor,b,dt);self:_Board(floor,b);self:_Beds(floor,b);HallLook.Step(self._hallLook,self._player,eye,dt,b.power,self._fog,b.thin,Config.Fumes.HallThin)end)
   if not ok and not self._warned then self._warned=true;warn('[ElevatorHorror] Level 3 client: '..tostring(err)) end
  elseif self._fogBase then
   self:_RestoreLighting()
  end
 end))
end
function Controller:_RestoreLighting()
 if self._hallLook then HallLook.Restore(self._hallLook);self._hallLook=nil end
 local base=self._fogBase;self._fogBase=nil;self._fog=0
 if base then Lighting.FogEnd,Lighting.FogColor,Lighting.FogStart,Lighting.EnvironmentSpecularScale=base[1],base[2],base[3],base[4] end
 local g=self._gradeBase;self._gradeBase=nil
 if g and g[1].Parent then g[1].Contrast,g[1].Saturation,g[1].TintColor=g[2],g[3],g[4] end
end
function Controller:Destroy()
 clearPowered(self._bound)
 if self._fogBase then self:_RestoreLighting() end
 if self._scope then self._scope:Destroy() end
end
return table.freeze(Controller)
