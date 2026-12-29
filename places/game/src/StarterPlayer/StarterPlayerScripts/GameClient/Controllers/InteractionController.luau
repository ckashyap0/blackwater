--!nonstrict
local AuthoredGui=require(game.ReplicatedStorage.Game.Shared.Utilities.AuthoredGui)
local Players=game:GetService("Players")
local Tags=game:GetService("CollectionService")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local Scope=require(game.ReplicatedStorage.Game.Shared.Utilities.CleanupScope)
local HeldView=require(game.ReplicatedStorage.Game.Shared.Utilities.HeldView)
local Reveal=require(game.ReplicatedStorage.Game.Shared.Utilities.HudReveal)
local Work=require(game.ReplicatedStorage.Game.Shared.Utilities.WorkInput) -- (R43) crank, lever and pump input
local Controller={};Controller.__index=Controller
function Controller.new(player,gui)
	return setmetatable({Name="InteractionController",Dependencies={"StateController","InputController"},_player=player,_gui=gui,_targets={},_work={}},Controller)
end
function Controller:Init(deps)
	self._state=deps.StateController;self._input=deps.InputController;self._scope=Scope.new()
	-- authored in StarterGui.InteractionHint (PromptStack > Prompt, HoldProgress > Fill) and
	-- StarterGui.InteractionReticle (AimCursor)
	local gui=AuthoredGui.Get(self._gui,"InteractionHint")
	local cursorGui=AuthoredGui.Get(self._gui,"InteractionReticle")
	local stack=gui:WaitForChild("PromptStack")
	self._hint=gui;self._stack=stack;self._stackLayout=stack:FindFirstChildOfClass("UIListLayout")
	self._stackHome={anchor=stack.AnchorPoint,position=stack.Position}
	self._label=stack:WaitForChild("Prompt");self._label.Text=""
	-- the hold bar sits on its own, always centred at the bottom of the screen under the prompt
	self._bar=gui:WaitForChild("HoldProgress");self._fill=self._bar:WaitForChild("Fill")
 self._focus=gui:WaitForChild("FocusPrompt")
 self._bar.Visible=false
 self._edge=self._focus.FocusEdge:Clone()
 self._edge.Parent=self._gui -- (Dec 25) under PlayerGui: directly in Workspace a Highlight switched occlusion culling off
 self._scope:Add(self._edge)
 gui.PaperCard.Visible=false
 self._scope:Add(self._focus.InputBegan:Connect(function(input)
  if input.UserInputType~=Enum.UserInputType.Touch or self._finger or not self._focus.Active then return end
  if self._target and self._target==self:_Target() and self._input:Handle("Interact","Begin",input) then self._finger=input end
 end))
 self._scope:Add(UserInputService.InputEnded:Connect(function(input)
  if input==self._finger then self._finger=nil;self._input:Handle("Interact","End",input) end
 end))
 self._scope:Add(UserInputService.WindowFocusReleased:Connect(function()self._finger=nil end))
	self._barHome={anchor=self._bar.AnchorPoint,position=self._bar.Position}
	local cursor=cursorGui:WaitForChild("AimCursor")
	self._cursor=cursor;self._cursorBase=cursor.BackgroundTransparency
end
-- prompt / hold bar / paper card size: 1.2 on a 1080p monitor, shrinking with the SMALLER of the screen's
-- height and width so phones (short and narrow) and tablets (narrow) get proportionally smaller text
-- Same uniform scale as the objective text (HudScale, 960x600 design size), so every HUD line keeps
-- the same proportions on PC, phone, tablet and console.
local HudScaleUtil=require(game.ReplicatedStorage.Game.Shared.Utilities.HudScale)
local PROMPT_SCALE={referenceSize=Vector2.new(960,600),min=.6,max=1.15,consoleBoost=1.15}
local function promptScale(cam)
	if not cam then return 1 end
	return HudScaleUtil.Factor(cam.ViewportSize,PROMPT_SCALE,HudScaleUtil.IsTenFoot())
end
function Controller:_Send(action,id,epoch,work)
	epoch=epoch or self._player:GetAttribute("EHCharacterEpoch")
	if type(epoch)~="number" or epoch<1 then return false end
	local payload={characterEpoch=epoch};if id then payload.interactionId=id end
	if work~=nil then payload.work=math.clamp(work,0,20) end
	return self._state:SendAction(action,payload)
end
function Controller:_Cancel()
	if self._localHold and self._localHold.target:GetAttribute("EHKeycardReader") then pcall(function()require(game.ReplicatedStorage.Game.Shared.Utilities.KeycardSwipe).Cancel()end) end
	self._localHold=nil
	self:_EndWork()
	-- let go with the ring (all but) full: the server counts that as finished, so the ring stays full
	-- and closes with the completion instead of running back as if the job had been abandoned
	local finished=self._holding~=nil and (self._progress or 0)>=.95
	if self._holding then self:_Send("EndInteraction",self._holding.id,self._holding.epoch);self._holding=nil;self._ending=true end
	self._press=nil;self._ignoreStarted=self._player:GetAttribute("EHInteractionStarted")
	if finished then
		self._released=false;self._wasHolding=false;self._progress=1;self._progressHold=.3
		return
	end
	-- let go early: the ring runs back from this frame on, without waiting for the server to confirm
	self._released=true;self:_HideProgress()
end
-- (R43) work modes: input capture for cranks, levers and pumps lives in Utilities.WorkInput
function Controller:_BeginWork(target,mode)
	if mode=="Crank" or mode=="Lever" or mode=="Pump" then Work.Begin(self,target,mode) end
end
function Controller:_EndWork()
	if self._work.mode then Work.End(self) end
end
-- (Dec 24 f) the ring runs back to empty (DRAIN seconds for a full one) instead of blinking out
local DRAIN=.18
function Controller:_HideProgress()
	self._progressHold=0;self._progressId=nil;self._wasHolding=false;self._press=nil
	self._drain=(self._progress or 0)>0
end
-- (Dec 24 f) aim help: phones as before (Nov 21, Dec 20: 'on iPad/phones it's too specific'), a gamepad a little less
local TOUCH_SLACK,TOUCH_REACH=1.1,.8
local PAD_SLACK=.55
local STEADY=.1 -- s another target has to stay picked before the prompt moves to it
local PULL,PULL_X,PULL_Y=.5,.1,.09 -- the prompt rests near the middle of the view and only leans towards the thing
local REST=.009 -- (of the screen's height) moves smaller than this do not move it at all: no shake from walking
local HOLD_GRACE=.25 -- a hold survives this long without its target in view
local Talk=require(game.ReplicatedStorage.Game.Shared.Utilities.MartyTalk)
local OutlineBody=require(game.ReplicatedStorage.Game.Shared.Utilities.OutlineBody)
local Aim=require(game.ReplicatedStorage.Game.Shared.Utilities.InteractAim) -- the one rule for what you look at (server too)
local function onTouch() return UserInputService.PreferredInput==Enum.PreferredInput.Touch end
function Controller:_Allow(t)
	local p=self._player
	if t.Name=="MartyTalk" and t.Parent and t.Parent:GetAttribute("BWExitAt") then return false end
	-- (Dec 25, Ryan) the prompt goes away once you have used it: no TALK while he is talking, or when he has nothing new to say
	if t==self._usedTarget and os.clock()<(self._usedUntil or 0) then return false end
	if t.Name=="MartyTalk" then
		if Talk.State() then return false end
		local spot=t.Parent and t.Parent:GetAttribute("TalkSets") or "Gate"
		if p:GetAttribute("EHMartyTalked"..spot) and (not Talk.Sets[spot.."2"] or p:GetAttribute("EHMartyTalkSet")==spot.."2") then return false end
	end
 local owner=t:GetAttribute("EHInUseBy")
	if owner~=nil and owner~=p.UserId then return false end
	-- some prompts only make sense for you right now: RETURN MOP shows only while you carry a mop
	if t:GetAttribute("EHNeedsMop") and not p:GetAttribute("EHCarryingMop") then return false end
	-- (Nov 3) and a slot that asks for an item (EHNeedsKind, e.g. the gate card reader) only while you carry one
	local needs=t:GetAttribute("EHNeedsKind");if needs and p:GetAttribute("EHCarriedKind")~=needs then return false end
	-- Inside a duct the only prompt is the cover of the duct you are in (to push it out from the inside).
	local inVent=p:GetAttribute("EHInVent")
	if inVent~=nil then
		local id=tostring(t:GetAttribute("EHInteractionId"))
		if id:sub(1,12)~="BW5VentCover" or id:sub(13,13+#tostring(inVent)-1)~=tostring(inVent) then return false end
	end
	return true
end
-- just used: hidden while the server answers. A job of several steps ("TURN (1/3)") keeps its prompt for the next step
function Controller:_Used(t)
	if not t or string.find(tostring(t:GetAttribute("EHInteractionLabel")),"%d+/%d+") then return end
	self._usedTarget=t;self._usedUntil=os.clock()+.6
end
-- where you look from and what never counts as in the way
function Controller:_View()
	local context=self._input:GetContext()
	if context~="ActiveFloor" and context~="Transit" then return nil end
	-- (Dec 25) nothing to press behind an open job window
	if self._player:GetAttribute("EHL3Task") or self._player:GetAttribute("EHL4Task") then return nil end
	if (self._player:GetAttribute("EHProtectionUntil") or 0)>workspace:GetServerTimeNow() then return nil end
	local character=self._player.Character;local root=character and character:FindFirstChild("HumanoidRootPart")
	local camera=workspace.CurrentCamera;if not root or not camera then return nil end
	local ray=camera:ViewportPointToRay(camera.ViewportSize.X*.5,camera.ViewportSize.Y*.5)
	local ignore={character,camera};for _,v in Tags:GetTagged("EHInvisibleCollider") do table.insert(ignore,v) end
	local input=UserInputService.PreferredInput
	return {targets=self._targets,eye=camera.CFrame.Position,dir=ray.Direction.Unit,root=root.Position,ignore=ignore,prev=self._target,
		help=input==Enum.PreferredInput.Touch and TOUCH_SLACK or input==Enum.PreferredInput.Gamepad and PAD_SLACK or 0,
		extra=input==Enum.PreferredInput.Touch and TOUCH_REACH or 0,
		allow=function(t)return self:_Allow(t)end}
end
function Controller:_Target()
	local view=self:_View()
	local held=self._localHold and self._localHold.target or (self._holding and self._progressTarget) or nil
	if held then
		if view and held:GetAttribute("EHInteractionEnabled")==true and self:_Allow(held) and Aim.Keep(view,held) then self._lostAt=nil;return held end
		-- a small slip or a step is forgiven; so is the moment between a job closing and the server's answer
		self._lostAt=self._lostAt or os.clock()
		if view and held.Parent and os.clock()-self._lostAt<HOLD_GRACE then return held end
		return nil
	end
	self._lostAt=nil
	-- (Dec 25, Ryan: 'make the cursors more stable') a graze past the edge or a neighbour for a frame or two does not move the prompt
	local t=view and Aim.Pick(view) or nil
	local now,cur=os.clock(),self._target
	if t==cur or not cur or not view then self._steadyAt=now;return t end
	if now-(self._steadyAt or 0)<STEADY and cur.Parent and cur:GetAttribute("EHInteractionEnabled")==true and self:_Allow(cur) and Aim.Keep(view,cur) then return cur end
	return t
end
local TITLES={FanHitbox="DESK FAN",CoverPlate="VENT",VentMouth="VENT",CardSlot="CARD READER",Coins="COINS",RadioSet="RADIO",MartyTalk="MARTY",UploadTerminal="TERMINAL",DialDesk="CONTROL DESK",PanelHitbox="LIFT",WirePanel="WIRE PANEL",RebootButton="CONSOLE",Keycard="KEYCARD"}
local function caption(t,action)
 local title=t:GetAttribute("EHObjectName") or TITLES[t.Name] or (t.Name:match("^BreakerHit") and "BREAKER") or ""
 local kind=t:GetAttribute("EHInteractionType")
 local text=string.upper(action)
 if kind=="Paper" then return string.upper(t:GetAttribute("LoreTitle") or "PAPER"),"READ" end
 if kind=="Pickup" or text=="PICK UP" then
  local object=text:match("^TAKE (.+)") or text:match("^PICK UP (.+)")
  return object or string.upper(title),"PICK UP"
 end
 if text=="TUNE RADIO" then text="TUNE" elseif text=="OPEN VENT" then text="OPEN" end
 return string.upper(title),text
end
-- Bind the prompt to the player's sightline. Only the visual can linger after aim is lost.
local function opacity(self,k)
 if self._opacity==k then return end
 self._opacity=k
 if not self._inks then
  self._inks={}
  for _,v in self._focus:GetDescendants() do
   local function track(key)
    if v[key]<1 then table.insert(self._inks,{v,key,1-v[key]}) end
   end
   if v:IsA("TextLabel") then track("TextTransparency");track("TextStrokeTransparency")
   elseif v:IsA("Frame") then track("BackgroundTransparency")
   elseif v:IsA("UIStroke") then track("Transparency") end
  end
 end
 for _,ink in self._inks do ink[1][ink[2]]=1-ink[3]*k end
end
local FADE_IN,FADE_OUT=.12,.13

function Controller:_Focus(action,amount,dt)
 local b=self._focus
 local t=self._target
 local cam=workspace.CurrentCamera
 local edge=self._edge or b.FocusEdge
 local area=self._hint.AbsoluteSize
 local alpha=Reveal.Alpha()
 local hide=not cam or area.X<1 or area.Y<1 or alpha<.1 or self._player:GetAttribute("EHLoreOpen")
 local on=not hide and t~=nil and action~=nil
 if on then
  if self._display~=t then
   -- one prompt to the next: it glides over with a short dip, it never blinks out and in
   if (self._fade or 0)<=.02 then self._screenPos=nil;self._fade=0 else self._fade=math.min(self._fade,.55);self._glide=.3 end
   self._display=t;self._screenVelocity=Vector2.zero
  end
  self._fade=math.min(1,(self._fade or 0)+dt/FADE_IN)
 else
  self._fade=hide and 0 or math.max(0,(self._fade or 0)-dt/FADE_OUT)
 end
 local shown=self._display
 if self._fade<=0 or not shown or not shown.Parent then
  b.Active=false;b.Visible=false;edge.Enabled=false;edge.Adornee=nil;self._display=nil;self._fade=0
  return
 end
 local k=alpha*(1-(1-self._fade)^2)
 opacity(self,k)
 local touch=onTouch()
 local s=.78*math.min(math.clamp(cam.ViewportSize.Y/440,touch and .94 or .86,1.48),area.X/245,area.Y/110)
 b.UIScale.Scale=s
 local box=b.Box
 local talk=shown.Name=="MartyTalk"
 -- the icon sits on the handle, button or reader itself (EHPromptAt), kept near the middle of the view
 local pos=Aim.Anchor(shown)
 if talk then pos=shown.Position+Vector3.new(0,shown.Size.Y*.18,0) end
 local point=cam:WorldToScreenPoint(pos)
 local center=cam.ViewportSize*.5-game:GetService("GuiService"):GetGuiInset()
 local x,y=center.X,center.Y
 if point.Z>0 then
  if talk then x+=math.clamp(point.X-center.X,-area.X*.19,area.X*.19) else x+=math.clamp((point.X-center.X)*PULL,-area.X*PULL_X,area.X*PULL_X) end
  if talk then y=math.clamp(point.Y,center.Y-area.Y*.13,center.Y+area.Y*.15) else y+=math.clamp((point.Y-center.Y)*PULL,-area.Y*PULL_Y,area.Y*PULL_Y) end
 end
 if talk then x+=36*s end -- (Marty's face stays clear)
 local goal=Vector2.new(x,y)
 local restAt,slack=self._restAt,area.Y*REST
 if restAt and self._screenPos and self._restFor==shown and self._eyeArea==area then
  local off=goal-restAt
  goal=off.Magnitude>slack and goal-off.Unit*slack or restAt
 end
 self._restAt=goal;self._restFor=shown
 if self._eyeArea~=area then self._eyeArea=area;self._screenPos=nil end
 -- Exact critically damped spring integrated after the camera. Small movements are damped more.
 local last=self._screenPos
 if not last or dt>=.095 then
  self._screenPos=goal;self._screenVelocity=Vector2.zero
 else
  local errorV=last-goal
  local step=math.clamp(errorV.Magnitude/math.max(1,area.Y*.095),0,1)
  local omega=13+25*step*step*(3-2*step)
  if self._glide and self._glide>0 then
   self._glide=math.max(0,self._glide-dt)
   omega=math.min(omega,20)
  end
  local v=self._screenVelocity or Vector2.zero
  -- Limit each velocity component as damping changes, so a fast pan can't carry past the goal.
  local bound=-errorV*omega
  v=Vector2.new(math.clamp(v.X,math.min(bound.X,0),math.max(bound.X,0)),
                math.clamp(v.Y,math.min(bound.Y,0),math.max(bound.Y,0)))
  local delta=v+errorV*omega
  local decay=math.exp(-omega*dt)
  self._screenPos=goal+(errorV+delta*dt)*decay
  self._screenVelocity=(v-delta*(omega*dt))*decay
 end
 x,y=self._screenPos.X,self._screenPos.Y
 if on then
  local title,text=caption(shown,action)
  if b.Action.Text~=text or b.ObjectName.Text~=title or self._promptWidth~=area.X or self._promptScale~=s then
   self._promptWidth=area.X;self._promptScale=s
   b.Action.Text=text;b.ObjectName.Text=title;b.ObjectName.Visible=title~=""
   local measure=game:GetService("TextService")
   local w=math.max(measure:GetTextSize(text,17,Enum.Font.RobotoMono,Vector2.new(1200,60)).X,measure:GetTextSize(title,11,Enum.Font.RobotoMono,Vector2.new(1200,60)).X)
   b.Size=UDim2.fromOffset(math.min(math.clamp(w+84,134,292),(area.X-16)/s),64)
   b.Action.Size=UDim2.new(1,-76,0,44);b.Action.Position=UDim2.fromOffset(70,title=="" and 10 or 12)
  end
 end
 b.Position=UDim2.fromScale(math.clamp(x-32*s,6,math.max(6,area.X-b.Size.X.Offset*s-6))/area.X,math.clamp(y-32*s,8,math.max(8,area.Y-64*s-6))/area.Y)
 box.Rise.Size=UDim2.fromScale(1,math.clamp(amount,0,1))
 local pad=UserInputService.PreferredInput==Enum.PreferredInput.Gamepad
 box.Key.Visible=pad;box.Arrow.Visible=not pad
 if pad then box.Key.Text=string.match(self._input:GetPrompt("Interact") or "[X]","^%[(.-)%]") or "X" end
 local mesh=shown
 if shown.Parent and shown.Parent:IsA("Model") and (shown:GetAttribute("EHWholeModel") or (shown.Transparency>=.95 and TITLES[shown.Name] and shown.Parent.Name~="Marty")) then mesh=shown.Parent end
 -- (Dec 25) one line round the outer part of it, over its own buttons and levers
 if mesh:IsA("Model") then mesh=OutlineBody.Adornee(mesh) end
 -- (Dec 25, Ryan: one main outline round the whole task) part of the task: no line of its own. The task's line stays lit
 -- while you look at it, so there is only ever one
 local task_=OutlineBody.Task[shown]
 if task_ then local look=OutlineBody.Look;look.obj=task_;look.k=k;look.at=os.clock() end
 edge.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
 edge.Adornee=mesh;edge.OutlineTransparency=1-.95*k;edge.Enabled=not task_ and shown:GetAttribute('EHItemState')=='Dropped' and (mesh~=shown or shown.Transparency<.95) -- (R88, Ryan: 'the only things which should fade in a white outline are keycards when you drop them, not vents')
 b.Active=touch and on;b.Visible=true
end
function Controller:_Render()
	self._renderAt=os.clock()
	local p=self._player;self._target=self:_Target()
 if self._holding and (not self._target or self._target:GetAttribute("EHInteractionId")~=self._holding.id) then
  self._input:Handle("Interact","Cancel")
  if self._holding then self:_Cancel() end
 end
	self._input:SetAvailable("Interact",self._target~=nil)
 local state=p:GetAttribute("EHInteractionState")
	-- after you let go the server may still say Holding for a moment; the bar ignores that
	local holding=(state=="Holding" or state=="Waiting") and not self._released
	-- A local hold (the surface gate: EHLocalHold names the remote to fire when it completes). The
	-- bar fills on this screen; letting go, looking away or walking off cancels it.
	local lh=self._localHold
	if lh then
		if self._target~=lh.target or lh.target:GetAttribute("EHInteractionEnabled")~=true then
			if lh.target:GetAttribute("EHKeycardReader") then require(game.ReplicatedStorage.Game.Shared.Utilities.KeycardSwipe).Cancel() end
			self._localHold=nil;self:_HideProgress();lh=nil
		else
			local u=math.clamp((os.clock()-lh.started)/lh.duration,0,1)
			self._bar.BackgroundTransparency=0;self._fill.BackgroundTransparency=0;self._fill.Size=UDim2.fromScale(u,1)
			if u>=1 then
				self._localHold=nil
				local network=game.ReplicatedStorage.Game:FindFirstChild("Network");local remote=network and network:FindFirstChild(lh.remote)
				if remote then remote:FireServer() end
				self._progress=1;self._progressHold=.18;self._wasHolding=false
				self:_Used(lh.target)
			end
		end
	end
	local now=os.clock();local dt=math.clamp(now-(self._lastRender or now),0,.1);self._lastRender=now
	-- (Dec 24 f) the ring starts on the frame you press (self._press, this screen's clock) and is steered gently to the
	-- server's clock once its answer is here, so it moves every frame, never jumps and never runs backwards.
	local started=p:GetAttribute("EHInteractionStarted")
	local fresh=started~=nil and started~=self._ignoreStarted -- (or do the server's times still belong to the hold before this one?)
	holding=(holding and fresh and self._press==nil) or (self._holding~=nil and not self._released)
	if holding then
		self._wasHolding=true;self._drain=nil
		local press=self._press
		if self._work.mode and self._work.target then
			-- work modes: the bar follows the job's own progress (it can fall back: a pump drains)
			local id="work"..tostring(self._holding and self._holding.id)
			if self._progressId~=id then self._progressId=id;self._progress=Work.Shown(self) end
			local w=Work.Shown(self)
			self._progress+=(w-self._progress)*(1-math.exp(-dt*12))
		else
			local synced=fresh and (state=="Holding" or state=="Waiting")
			local duration=math.max(.01,synced and p:GetAttribute("EHInteractionDuration") or press and press.duration or 1)
			local id=press or self._holding or started
			if self._progressId~=id then self._progressId=id;self._progress=press and math.clamp((now-press.at)/duration,0,1) or 0
			else
				local pace=1
				if synced then
					local target=math.clamp((workspace:GetServerTimeNow()-started)/duration,0,1)
					pace=math.clamp(1+(target-self._progress)*4,.6,1.6)
				end
				self._progress=math.clamp(self._progress+dt/duration*pace,0,1)
			end
		end
		-- picking something up: it goes into your hand the instant the bar is full, on this screen,
		-- without waiting for the server's answer to come back (EquipmentController shows it)
		local h=self._holding
		if h and self._progress>=.999 and p:GetAttribute("EHPredictCarry")~=h.id then
			local t=self._target
			if t and t:GetAttribute("EHInteractionId")==h.id and t:GetAttribute("EHInteractionType")=="Pickup" then
				p:SetAttribute("EHPredictCarry",h.id);p:SetAttribute("EHPredictCarryAt",os.clock())
			end
		end
	else
		if self._wasHolding then
			-- only a finished hold lingers (full ring for a beat); a released or refused one runs back
			self._wasHolding=false
			if state=="Completed" and not self._released then self._progressHold=.18 else self:_HideProgress() end
		end
		if self._progressHold and self._progressHold>0 then
			self._progressHold-=dt;self._progress=math.min(1,(self._progress or 0)+dt*8)
			if self._progressHold<=0 then self:_HideProgress() end
		elseif self._drain then
			self._progress=math.max(0,(self._progress or 0)-dt/DRAIN);if self._progress<=0 then self._drain=nil end
		else self._progressId=nil end
	end
	local shown=holding or (self._progressHold or 0)>0 or self._drain==true or self._localHold~=nil
	-- (Dec 20 f5fix) one-press jobs (hold time 0, e.g. the Floor 5 lift breakers) never show a bar
	if self._noBar and not self._localHold then shown=false end
	-- (kept in the layout and faded rather than hidden, so the prompt above never shifts)
	self._bar.BackgroundTransparency=shown and 0 or 1;self._fill.BackgroundTransparency=shown and 0 or 1
	-- (a job that keeps its progress between holds - mopping a spill - starts the bar where it left off)
	local base=math.clamp(self._progressBase or 0,0,.999)
	if shown and not self._localHold then self._fill.Size=UDim2.fromScale(base+(1-base)*(self._progress or 0),1)end
	local context=self._input:GetContext()
	self._cursor.Visible=not self._target and (context=="ActiveFloor"or context=="Transit") and p:GetAttribute("EHLoreOpen")~=true
	self._cursor.Position=UDim2.fromScale(.5,.5)
	self._cursor.BackgroundTransparency=1-(1-self._cursorBase)*Reveal.Alpha()
	self._cursor.BackgroundColor3=Color3.new(1,1,1)
 local lines={}
 local actionText=nil
	if self._target then
  local action=self._target:GetAttribute('EHInteractionLabel')or 'Use'
  if state=="Waiting" and not self._released then action='WAITING FOR CREW' else action=Work.Hint(self,self._target,action) end
  -- one zone, one prompt: the mop station reads RETURN MOP while you are carrying a mop
  local withMop=self._target:GetAttribute('EHLabelWithMop')
  if withMop and p:GetAttribute('EHCarryingMop') then action=withMop end
  actionText=action
 end
 local same=self._target and self._progressTarget==self._target
 self:_Focus(actionText,shown and same and self._fill.Size.X.Scale or 0,dt)
	local carried=p:GetAttribute("EHCarriedKind");if carried=="SupplyLink"then carried="Fuse"end
	-- no drop button while holding the mop (it only goes back on its rack)
	self._input:SetAvailable("DropObjectiveItem",carried~=nil and p:GetAttribute("EHCarryingMop")==nil)
	-- No "Fuse / G / Drop" line while carrying: the item's name only shows as the task prompt.
	if not actionText and self._message and os.clock()<(self._messageUntil or 0) and not (self._target and self._target:GetAttribute('EHLabelWithMop')~=nil) then table.insert(lines,self._message) end
	self._label.RichText=false
	self._label.Text=table.concat(lines,"\n")
 local sc=self._stack:FindFirstChild("HudScale") or Instance.new("UIScale")
 sc.Name="HudScale";sc.Scale=promptScale(workspace.CurrentCamera);sc.Parent=self._stack
end
function Controller:Start()
	for _,t in Tags:GetTagged("EHInteractable") do if t:IsA("BasePart") then self._targets[t]=true end end
	self._scope:Add(Tags:GetInstanceAddedSignal("EHInteractable"):Connect(function(t) if t:IsA("BasePart") then self._targets[t]=true end end))
	self._scope:Add(Tags:GetInstanceRemovedSignal("EHInteractable"):Connect(function(t) self._targets[t]=nil end))
	self._scope:Add(self._input:Register("Interact",function(state)
		if state=="Begin" then self._target=self:_Target();self._progressTarget=self._target;self._message=nil end -- (doing something else clears the last notice)
		if state=="Begin" and self._target and type(self._target:GetAttribute("EHLocalHold"))=="string" then
			-- (Oct 25) the works gate's card reader: only the keycard holder can swipe
			local KS=self._target:GetAttribute("EHKeycardReader") and require(game.ReplicatedStorage.Game.Shared.Utilities.KeycardSwipe)
			if KS and not KS.Allowed() then KS.Toast("You need the SITE KEYCARD - whoever checked in at the gatehouse has it",4);return end
			self._released=false;self._progressHold=0;self._progressBase=0
			self._localHold={target=self._target,started=os.clock(),duration=math.max(.1,self._target:GetAttribute("EHHoldDuration") or 1),remote=self._target:GetAttribute("EHLocalHold")}
			if KS then KS.Begin(self._target) end
		elseif state=="Begin" and self._target then
			local id=self._target:GetAttribute("EHInteractionId");local epoch=self._player:GetAttribute("EHCharacterEpoch")
			local mode=self._target:GetAttribute("EHInteractionMode") or "Hold"
			-- (R43) a pump stroke on the pump you are already working: one tap, no new hold
			if mode=="Pump" and self._holding and self._holding.id==id then
				self._work.lastTap=os.clock();self:_Send("ContinueInteraction",id,epoch,1);Work.Pulse(self);return
			end
			self._progressBase=self._target:GetAttribute("EHProgressBase") or 0
			self._noBar=(self._target:GetAttribute("EHHoldDuration") or 1)<=.05 -- (Dec 20 f5fix)
			if self:_Send("BeginInteraction",id,epoch) then
				self._holding={id=id,epoch=epoch,mode=mode};self._elapsed=0;self._released=false;self._progressHold=0;self._drain=nil;self._lostAt=nil
				self._ignoreStarted=self._player:GetAttribute("EHInteractionStarted")
				if not (mode=="Crank" or mode=="Lever" or mode=="Pump") then self._press={at=os.clock(),duration=math.max(.01,self._target:GetAttribute("EHHoldDuration") or 1)} end
				self:_BeginWork(self._target,mode)
				-- (Dec 5) Marty's whisper, once per job (not for picking things up)
				if self._target:GetAttribute("EHInteractionType")~="Pickup" then local t=self._target;pcall(function() require(game.ReplicatedStorage.Game.Shared.Utilities.MartyWhisper).Task(t:GetAttribute("EHInteractionId") or t.Name) end) end
				if mode=="Pump" then self._work.lastTap=os.clock();self:_Send("ContinueInteraction",id,epoch,1);Work.Pulse(self) end
			end
		elseif state=="End" or state=="Cancel" then
			-- a pump keeps going between taps (it lapses on its own when the beat stops)
			if not (self._holding and self._holding.mode=="Pump" and state=="End") then self:_Cancel() end
		end
	end))
	self._scope:Add(self._input:Register("DropObjectiveItem",function(state)
		if state=="Begin" then
			self:_Cancel()
			if self._player:GetAttribute("EHCarryingMop") then return end -- the mop cannot be dropped
			local epoch=self._player:GetAttribute("EHCharacterEpoch")
						if type(epoch)~="number" or epoch<1 or not self._player:GetAttribute("EHCarriedItem") then return end
			-- The hand view releases the item this frame and reports where it left the hand.
			local frame=HeldView.BeginDrop and HeldView.BeginDrop() or nil
			self._state:SendAction("DropObjectiveItem",{characterEpoch=epoch,frame=frame})
		end
	end))
	-- Picking up a mop: a 4 s reminder in the usual notification line at the bottom of the screen.
	self._scope:Add(self._player:GetAttributeChangedSignal("EHCarryingMop"):Connect(function()
		if self._player:GetAttribute("EHCarryingMop") then
			-- (once per mop: never again after a cancelled return or anything else you do with it)
			if os.clock()-(self._mopRemindAt or -1e9)>90 then
				self._message="Put the mop back in the Janitor Closet when you're done.";self._messageUntil=os.clock()+4;self._mopRemindAt=os.clock()
			end
		else
			if self._message and self._message:find("mop back",1,true) then self._message=nil end
		end
	end))
	-- short notices from other controllers on this client (e.g. "No room to stand up here.")
	self._scope:Add(self._player:GetAttributeChangedSignal("EHLocalNotice"):Connect(function()
		local text=self._player:GetAttribute("EHLocalNotice")
		if type(text)=="string" and text~="" then self._message=text;self._messageUntil=os.clock()+1.8;self._player:SetAttribute("EHLocalNotice",nil) end
	end))
	self._scope:Add(self._player:GetAttributeChangedSignal("EHInteractionSerial"):Connect(function()
		local state=self._player:GetAttribute("EHInteractionState")
		-- (Dec 24 f) letting go and pressing again quickly: the answer to the first release must not end the new hold
		if state=="Holding" or state=="Waiting" then self._ending=nil end
		if state=="Canceled" and self._ending and self._holding and self._player:GetAttribute("EHInteractionReason")=="Released" then self._ending=nil;return end
		if state=="Completed" and self._holding and self._progressTarget and self._progressTarget:GetAttribute("EHInteractionId")==self._holding.id then self:_Used(self._progressTarget) end
		if state=="Completed" or state=="Rejected" or state=="Canceled" then self._holding=nil;self._press=nil;self._ending=nil;self:_EndWork() end
		-- a finished job: the bar runs to full and closes (whether or not the key is still held)
		if state=="Completed" then self._released=false;self._progress=math.max(self._progress or 0,.98);self._progressHold=math.max(self._progressHold or 0,.18);self._wasHolding=false end
		if state=="Canceled" or state=="Rejected" then if (self._progressHold or 0)>0 and not self._localHold then self:_HideProgress() end end
		if state=="Rejected" or state=="Canceled" then self._player:SetAttribute("EHPredictCarry",nil) end
		if state=="Rejected" then
   self._message=nil;self._messageUntil=0;self:_HideProgress()
		end
	end))
	self._scope:Add(RunService.Heartbeat:Connect(function(dt)
		self._elapsed=(self._elapsed or 0)+dt
		if self._holding and self._work.mode then Work.Step(self,dt)
		elseif self._holding and self._elapsed>=.5 then self._elapsed=0;self:_Send("ContinueInteraction",self._holding.id,self._holding.epoch) end
		if os.clock()-(self._renderAt or 0)>.12 then self:_Render() end -- (nothing is being drawn: a hold still has to end properly)
	end))
	-- (Dec 24 f) drawn after every camera script of the frame: a frame late, the prompt shook against the view
	RunService:BindToRenderStep("BlackwaterInteract",Enum.RenderPriority.Last.Value-1,function() self:_Render() end)
	self._scope:Add(function() pcall(function() RunService:UnbindFromRenderStep("BlackwaterInteract") end) end)
	self:_Render()
end
function Controller:Destroy()
	self:_Cancel();if self._scope then self._scope:Destroy() end;table.clear(self._targets)
end
return table.freeze(Controller)
