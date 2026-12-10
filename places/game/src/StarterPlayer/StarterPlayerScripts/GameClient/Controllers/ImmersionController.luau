--!nonstrict
local Pitch=require(game:GetService('ReplicatedStorage').Game.Shared.Utilities.SoundPitch) -- (Nov 23) 0.92-1.08 on every hit/step/pickup
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local Shared=game.ReplicatedStorage.Game.Shared
local Scope=require(Shared.Utilities.CleanupScope)
local Config=require(Shared.Config.ImmersionConfig)
local Guard=require(Shared.Utilities.PropStandGuard) -- (Nov 30) never standing on top of props
-- Standard cinematic motion blur: {per radian/sec of turning, while sprinting, max size}.
local MOTION_BLUR={.45,1.0,2.4} -- (Nov 29, Ryan: 'a TAD bit of motion blur') turning reads a little more; still subtle
-- (Nov 29) your own breathing after a run: winded as stamina runs out, slowing as you recover. PSE only.
local PANT={'rbxassetid://9125573322','rbxassetid://9125573009','rbxassetid://9120658787'} -- PSE panting (MartyFear's pool)
local RECOVER='rbxassetid://9114555699' -- PSE 'Gasp Trouble Breathing 3'
local LAND={'rbxassetid://9113551901','rbxassetid://9113551773'} -- PSE 'Boom Thump Rattling Impacts'
local Controller={};Controller.__index=Controller
function Controller.new(player)return setmetatable({Name='ImmersionController',Dependencies={'CameraController','InputController'},_player=player,_characters={},_weight=0,_sprint=0,_exert=0},Controller)end
function Controller:Init(deps)self._input=deps.InputController;self._scope=Scope.new()end
function Controller:_Attach(player,character)
 local old=self._characters[player];if old then old.scope:Destroy()end
 local r={character=character,scope=Scope.new(),distance=0};self._characters[player]=r
 local function mute(v)
  if (v:IsA('Sound') or v:IsA('AudioPlayer')) and v.Name=='Running' then
   v.Volume=0
   r.scope:Add(v:GetPropertyChangedSignal('Volume'):Connect(function()if v.Volume~=0 then v.Volume=0 end end))
  end
 end
 for _,v in character:GetDescendants()do mute(v)end
 r.scope:Add(character.DescendantAdded:Connect(mute))
end
function Controller:_Audio(dt)
 for player,r in self._characters do
  local h=r.character:FindFirstChildOfClass('Humanoid');local root=r.character:FindFirstChild('HumanoidRootPart')
  if not root or not h or not root.Parent then continue end
  if not r.sound then
   r.sound=r.scope:Add(Instance.new('Sound'));r.sound.Name='BlackwaterSteps';r.sound.RollOffMode=Enum.RollOffMode.InverseTapered;r.sound.RollOffMinDistance=4;r.sound.RollOffMaxDistance=Config.StepRange;r.sound.Volume=Config.StepVolume;r.sound.Parent=root
   local eq=Instance.new('EqualizerSoundEffect',r.sound);eq.HighGain=-8;eq.MidGain=-2;eq.LowGain=1
  end
  local pos=root.Position;local delta=r.last and (pos-r.last).Magnitude or 0;r.last=pos
  -- (Nov 29) landing after a drop: a heavy, dull thud under the feet (PSE 'Boom Thump Rattling Impacts')
  if h.FloorMaterial==Enum.Material.Air then r.fall=math.min(r.fall or 0,root.AssemblyLinearVelocity.Y)
  elseif r.fall then
   local k=math.clamp((-r.fall-16)/40,0,1);r.fall=nil
   if k>.02 and h.Health>0 then
    local t=Instance.new('Sound');t.SoundId=LAND[math.random(#LAND)];t.Volume=.12+.3*k;t.PlaybackSpeed=.85+math.random()*.1
    t.RollOffMode=Enum.RollOffMode.InverseTapered;t.RollOffMinDistance=4;t.RollOffMaxDistance=Config.StepRange
    local eq=Instance.new('EqualizerSoundEffect');eq.HighGain=-12;eq.MidGain=-3;eq.LowGain=2;eq.Parent=t
    t.Parent=root;t:Play();game:GetService('Debris'):AddItem(t,3)
   end
  end
  local context=player:GetAttribute('EHContext')
  local moving=h.Health>0 and h.FloorMaterial~=Enum.Material.Air and Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z).Magnitude>.7 and (context=='ActiveFloor' or context=='Transit')
  if not moving or delta>10 then r.distance=0;continue end
  r.distance+=delta
  if r.distance>=Config.StepDistance then
   r.distance%=Config.StepDistance
   local metal=h.FloorMaterial==Enum.Material.Metal or h.FloorMaterial==Enum.Material.DiamondPlate or h.FloorMaterial==Enum.Material.CorrodedMetal
   local id=metal and Config.MetalSound or Config.ConcreteSound
   if r.sound.SoundId~=id then r.sound.SoundId=id end
   r.sound.Volume=(metal and Config.StepVolume*.55 or Config.StepVolume)*(player:GetAttribute("EHSprinting")and 1.25 or player:GetAttribute("EHCrouching")and .45 or 1)
   -- (Nov 29) no two steps alike: the feet land unevenly and each step's weight varies a little
   r.foot=not r.foot
   r.sound.Volume*=(r.foot and 1.08 or .9)*(.9+math.random()*.2)
   r.sound.PlaybackSpeed=Pitch.Get()*(r.foot and 1 or .97);r.sound:Play()
  end
 end
end
function Controller:_Camera(dt)
 local camera=workspace.CurrentCamera;if not camera then return end
 local context=self._input:GetContext()
 local character=self._player.Character
 local h=character and character:FindFirstChildOfClass('Humanoid')
 local root=character and character:FindFirstChild('HumanoidRootPart')
 local active=(context=='ActiveFloor' or context=='Transit') and camera.CameraType==Enum.CameraType.Custom and h and root and h.Health>0
 local velocity=root and root.AssemblyLinearVelocity or Vector3.zero
 local planar=Vector3.new(velocity.X,0,velocity.Z)
 local speed=planar.Magnitude
 local grounded=active and h.FloorMaterial~=Enum.Material.Air
 local moving=grounded and h.MoveDirection.Magnitude>.05 and speed>.1
 local blend=1-math.exp(-Config.MotionResponse*math.min(dt,.1))
 self._weight+=(math.clamp(moving and speed/12 or 0,0,1)-self._weight)*blend
 local sprintTarget=moving and self._player:GetAttribute('EHSprinting')==true and 1 or 0
 self._sprint+=(sprintTarget-self._sprint)*blend
 if not active or self._menu then
  self._wasActive=false
  self._lastLook=nil
  if self._blur then self._blur.Size=0 end
  return
 end
 local reduced=self._player:GetAttribute('EHReduceMotion')==true
 local ok,pref=pcall(function()return game.GuiService.ReducedMotionEnabled end);reduced=reduced or (ok and pref)
 local targetFOV=Config.IdleFOV+(reduced and 0 or (Config.WalkFOV-Config.IdleFOV)*self._weight+(Config.SprintFOV-Config.WalkFOV)*self._sprint)
 -- (Nov 25 g, Ryan: 'the FOV changes after the cutscene for a bit then goes back to normal - it should just be
 -- normal') whenever this camera takes the view back (after a cutscene, being down, spectating, a revive) it starts
 -- at the right FOV: whatever was left behind is never eased back from on screen
 if not self._wasActive then self._wasActive=true;camera.FieldOfView=targetFOV end
 camera.FieldOfView+=(targetFOV-camera.FieldOfView)*blend
 if self._blur then
  self._blur.Parent=camera
  local turning=self._lastLook and math.acos(math.clamp(camera.CFrame.LookVector:Dot(self._lastLook),-1,1))/math.max(dt,.001) or 0
  self._lastLook=camera.CFrame.LookVector
  local inspecting=self._player:GetAttribute('EHInteractionState')=='Holding'
  local tier=MOTION_BLUR -- one standard (cinematic) motion blur for everyone
  local amount=(not reduced and not inspecting)and math.clamp(turning*tier[1]+self._sprint*tier[2],0,tier[3])or 0
  local bk=amount>self._blur.Size and blend*1.6 or blend*.6 -- quick in, slow out: a smear, not a pulse
  self._blur.Size+=(amount-self._blur.Size)*math.min(bk,1)
 end
 -- Walk bob and mouse sway are handled by the character LocalScripts.
end
function Controller:_Exertion(dt)
 local p=self._player
 local ctx=p:GetAttribute('EHContext')
 local ch=p.Character;local h=ch and ch:FindFirstChildOfClass('Humanoid')
 local ok=(ctx=='ActiveFloor' or ctx=='Transit') and h~=nil and h.Health>0 and not p:GetAttribute('EHCinematic')
 local st=math.clamp((p:GetAttribute('EHStamina') or 100)/100,0,1)
 local sprinting=p:GetAttribute('EHSprinting')==true
 -- how winded you are: builds as stamina drains, eases off slowly once you stop
 local target=ok and math.clamp((1-st)*1.15,0,1) or 0
 local rate=target>self._exert and .9 or .22
 self._exert+=(target-self._exert)*(1-math.exp(-rate*dt))
 if not ok then return end
 local fear=self._fear
 if fear==nil then local good,m=pcall(require,Shared.Utilities.MartyFear);self._fear=good and m or false;fear=self._fear end
 if fear and fear.pantAt and os.clock()-fear.pantAt<2.5 then self._breathT=.6;return end
	if not (fear and fear.Intense and fear.Intense()) then self._breathT=.6;return end -- (Dec 4 c, Ryan: gasping only for intense events, never while just working) -- the chase's own panting has it
 self._breathT=(self._breathT or 0)-dt
 local e=self._exert
 if e<.6 or self._breathT>0 then return end -- (Nov 30 b: only when really winded - no random breaths)
 self._breathT=(2.7-1.7*e)*(.85+math.random()*.3)
 local pool=(sprinting or e>.5) and PANT or {RECOVER}
 local id=pool[math.random(#pool)]
 if id==self._lastBreath and #pool>1 then id=pool[(table.find(pool,id)%#pool)+1] end
 self._lastBreath=id
 local snd=Instance.new('Sound');snd.Name='BlackwaterBreath';snd.SoundId=id
 snd.Volume=(.05+.2*e)*(sprinting and 1 or .8);snd.PlaybackSpeed=(sprinting and 1.06 or .96)*(.97+math.random()*.06)
 local eq=Instance.new('EqualizerSoundEffect');eq.HighGain=-6;eq.MidGain=-1;eq.LowGain=0;eq.Parent=snd
 snd.Parent=game:GetService('SoundService');snd:Play()
 task.delay(1.6,function()if snd.Parent then game:GetService('TweenService'):Create(snd,TweenInfo.new(.5),{Volume=0}):Play()end end)
 game:GetService('Debris'):AddItem(snd,3)
end
function Controller:Start()
 local role=Shared.Parent:GetAttribute('PlaceRole') or require(Shared.Config.PlaceConfig).Resolve(game.PlaceId,RunService:IsStudio(),workspace:GetAttribute('EHStudioPlaceRole'))
 if role~='Game' then return end
 self._originalFOV=workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView
 self._blur=self._scope:Add(Instance.new('BlurEffect'));self._blur.Name='BlackwaterMotionBlur';self._blur.Size=0;self._blur.Parent=workspace.CurrentCamera
 self._player:SetAttribute('EHMotionMode','Cinematic')
 self._scope:Add(game.GuiService.MenuOpened:Connect(function()self._menu=true end));self._scope:Add(game.GuiService.MenuClosed:Connect(function()self._menu=false end))
 local function add(p)
  self._scope:Add(p.CharacterAdded:Connect(function(c)self:_Attach(p,c)end))
  self._scope:Add(p.CharacterRemoving:Connect(function(c)local r=self._characters[p];if r and r.character==c then r.scope:Destroy();self._characters[p]=nil end end))
  if p.Character then self:_Attach(p,p.Character)end
 end
 self._scope:Add(Players.PlayerAdded:Connect(add));for _,p in Players:GetPlayers()do add(p)end
 self._scope:Add(Players.PlayerRemoving:Connect(function(p)local r=self._characters[p];if r then r.scope:Destroy();self._characters[p]=nil end end))
 self._scope:Add(RunService.Heartbeat:Connect(function(dt)self:_Audio(dt);self:_Exertion(dt);Guard.Step(self._player,dt)end))
 RunService:BindToRenderStep('BlackwaterMotion',Enum.RenderPriority.Camera.Value+2,function(dt)self:_Camera(dt)end)
 self._scope:Add(function()RunService:UnbindFromRenderStep('BlackwaterMotion')end)
end
function Controller:Destroy()
 if self._scope then self._scope:Destroy()end
 for _,r in self._characters do r.scope:Destroy()end
 if self._originalFOV and workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView=self._originalFOV end
end
return table.freeze(Controller)