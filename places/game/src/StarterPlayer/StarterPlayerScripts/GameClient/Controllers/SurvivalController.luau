--!nonstrict
local AuthoredGui=require(game.ReplicatedStorage.Game.Shared.Utilities.AuthoredGui)
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")
local Shared=game.ReplicatedStorage.Game.Shared
local Scope=require(Shared.Utilities.CleanupScope)
local Spectator=require(Shared.Utilities.SpectatorPolicy)
local Level4=require(Shared.Config.Level4)
local Controller={};Controller.__index=Controller
function Controller.new(player,gui)
	return setmetatable({Name="SurvivalController",Dependencies={"InputController","CameraController"},_player=player,_gui=gui,_ids={}},Controller)
end
function Controller:Init(deps)
	self._input=deps.InputController;self._scope=Scope.new();self._tweens={}
	-- SurvivalPresentation (the whole physical screen: no top-bar inset, no notch / home-indicator
	-- safe area, so the eyelids reach every edge on phones in either orientation)
	--   > Lids > UpperLid, LowerLid      (black, overscanned past the left and right edges)
	--   > Status (safe-area padded)  > SurvivalStatus
	local gui=AuthoredGui.Get(self._gui,"SurvivalPresentation")
	local lids=gui:WaitForChild("Lids")
	self._lids={lids:WaitForChild("UpperLid"),lids:WaitForChild("LowerLid")}
	self._label=gui:WaitForChild("Status"):WaitForChild("SurvivalStatus");self._label.Text=""
	-- (Nov 22 f) downed: a dim vignette (DownedVignette: Top/Bottom/Left/Right gradients) and a loud heartbeat
	self._vig=gui:FindFirstChild("DownedVignette");self._heart=gui:FindFirstChild("Heartbeat");self._downK=0
end
-- (Nov 22 f, Ryan: 'visually down... crawl on the ground... heartbeat louder... a very dim vignette') while you are
-- down your view sinks to the floor (CameraOffset), the edges of the screen darken and your heart pounds - faster
-- and louder as the time for a teammate to reach you runs out. Movement is a slow crawl (CharacterService).
function Controller:_Downed(downed,dt)
	local p=self._player;local now=workspace:GetServerTimeNow()
	self._downK+=((downed and 1 or 0)-self._downK)*(1-math.exp(-dt*(downed and 3 or 5)))
	local k=self._downK;if k<.002 and not downed then k=0;self._downK=0 end
	local left=downed and math.max(0,(p:GetAttribute("EHDownedDeadline") or now)-now) or 0
	local urgency=downed and 1-math.clamp(left/30,0,1) or 0
	local beat=(math.sin(os.clock()*math.pi*2*(1.1+.9*urgency))*.5+.5)^4
	if self._vig then for _,f in self._vig:GetChildren() do if f:IsA("Frame") then f.BackgroundTransparency=1-k*(.42+.12*beat+.15*urgency) end end end
	-- (Dec 25, Ryan: one heartbeat for the whole game) the same lub-dub as everywhere else, faster as the time runs out
	if k>.05 then
		local okF,Fear=pcall(require,game.ReplicatedStorage.Game.Shared.Utilities.MartyFear)
		self._beatT=(self._beatT or 0)-dt
		if okF then Fear.Quiet(.3) end
		if okF and self._beatT<=0 then
			self._beatT=1/(1.1+.9*urgency);local v=k*(1.2+.8*urgency)
			Fear.Thump(v,.56);task.delay(.2,function() Fear.Thump(v*.62,.48) end)
		end
	else self._beatT=0 end
	local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if h then local want=Vector3.new(0,-2.6*k,0);if (h.CameraOffset-want).Magnitude>.005 then h.CameraOffset=want end end
end
-- (R110, Ryan: 'remove the getting-up animation when revived and only play the eye-opening') you come back with your eyes shut and standing still: no
-- rise from the floor, no drop. The lids are shut first, under whatever black card is up; EHEyesShut tells that card to just go; then they open
local function covered(pg)
	for _,q in {{'LifeNotice','Black'},{'ReviveOffer','Dim'},{'MartyJumpscare','Black'}} do
		local g=pg and pg:FindFirstChild(q[1]);local f=g and g.Enabled and g:FindFirstChild(q[2])
		if f and f.Visible and f.BackgroundTransparency<.9 then return true end
	end
	return false
end
function Controller:_EyesOpen()
	for _,t in self._tweens do t:Cancel() end;self._tweens={}
	self._eyes=(self._eyes or 0)+1;local mine=self._eyes
	local p=self._player;local pg=p:FindFirstChild('PlayerGui')
	self._downK=0
	local h=p.Character and p.Character:FindFirstChildOfClass('Humanoid');if h then h.CameraOffset=Vector3.zero end
	self._lids[1].Parent.Visible=true
	for _,lid in self._lids do lid.Size=UDim2.fromScale(1.2,.56) end
	p:SetAttribute('EHEyesShut',true)
	local t0=os.clock()
	while os.clock()-t0<9 and self._eyes==mine and covered(pg) do RunService.RenderStepped:Wait() end
	if self._eyes~=mine then return end
	p:SetAttribute('EHEyesShut',nil)
	for _,lid in self._lids do
		lid.Size=UDim2.fromScale(1.2,.56)
		local tween=TweenService:Create(lid,TweenInfo.new(1.7,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,.3),{Size=UDim2.fromScale(1.2,0)})
		table.insert(self._tweens,tween);tween:Play()
	end
end
function Controller:_Targets()
	local ids={};local p=self._player
	for _,other in Players:GetPlayers() do
		local c=other.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local head=c and c:FindFirstChild("Head")
		if Spectator.Eligible(p.UserId,p:GetAttribute("EHRunId"),other.UserId,other:GetAttribute("EHRunId"),other:GetAttribute("EHLifeState"),other.Parent==Players,h and h.Health>0 and head~=nil) then table.insert(ids,other.UserId) end
	end
	table.sort(ids);self._ids=ids;self._target=Spectator.Select(ids,self._target,0)
end
-- how many people are in this run (you included)
function Controller:_CrewSize()
	local run=self._player:GetAttribute("EHRunId");if run==nil then return #Players:GetPlayers() end
	local n=0;for _,o in Players:GetPlayers() do if o:GetAttribute("EHRunId")==run then n+=1 end end
	return n
end
function Controller:_OnLevel4()
	local runtime=workspace:FindFirstChild("Runtime");local environment=runtime and runtime:FindFirstChild("DescentEnvironment")
	for _,floor in environment and environment:GetChildren() or {} do if floor:GetAttribute("EncounterId")=="Level4" then return true end end
	return false
end
-- (R64, A12) you stand in the lift and it waits for someone who is down (EHL4LiftWait: their user id, set by Level4Floor)
function Controller:_LiftWait(now)
	local id=self._player:GetAttribute("EHL4LiftWait");local who=type(id)=="number" and Players:GetPlayerByUserId(id)
	local deadline=who and who:GetAttribute("EHDownedDeadline")
	if type(deadline)~="number" or deadline<=now then return nil end
	return string.format(Level4.Text.LiftDown,who.DisplayName,math.ceil(deadline-now))
end
function Controller:_Render()
	local p=self._player;local context=self._input:GetContext();local now=workspace:GetServerTimeNow()
	-- picked up by a team mate: the same eyes, no climbing up off the floor
	local life=p:GetAttribute('EHLifeState')
	if self._lifeWas=='Downed' and life=='Alive' then task.spawn(function() self:_EyesOpen() end) end
	self._lifeWas=life
	local dead=context=="Dead";local downed=context=="Downed"
	local dt=math.min(.1,os.clock()-(self._lastR or os.clock()));self._lastR=os.clock();pcall(self._Downed,self,downed,dt)
	if dead then self:_Targets() else self._target=nil;self._ids={} end
	self._input:SetAvailable("SpectateNext",dead and #self._ids>1)
	self._input:SetAvailable("SpectatePrevious",dead and #self._ids>1)
	local text=""
	if dead then
		local target=self._target and Players:GetPlayerByUserId(self._target)
		local head=target and target.Character and target.Character:FindFirstChild("Head")
		local camera=workspace.CurrentCamera
		if camera then
			camera.CameraType=Enum.CameraType.Scriptable
			if head then
				camera.CFrame=head.CFrame*CFrame.new(0,.15,-.55)
			else
				local runtime=workspace:FindFirstChild("Runtime")
				local environment=runtime and runtime:FindFirstChild("DescentEnvironment")
				local spawn=environment and environment:FindFirstChild("GameSpawn")
				camera.CFrame=spawn and CFrame.lookAt(spawn.Position+Vector3.new(0,4,0),spawn.Position+Vector3.new(0,4,5)) or CFrame.new(0,25,0)
			end
		end
		-- playing solo there is nobody to wait for: no "waiting for a teammate" line at all
		text=target and ("Watching "..target.DisplayName) or (self:_CrewSize()>1 and "Waiting for a teammate…" or "")
		if #self._ids>1 then text..="\n"..self._input:GetPrompt("SpectatePrevious").."  ·  "..self._input:GetPrompt("SpectateNext") end
	elseif downed then
		text="You're down! "..math.max(0,math.ceil((p:GetAttribute("EHDownedDeadline") or now)-now)).."s for a teammate to revive you"
		-- (R64, A12) Floor 4: the second catch on a floor is final (SurvivalModel), so the first one says it
		if self:_OnLevel4() then text..="\nNext time he catches you, it is over" end
	elseif (p:GetAttribute("EHProtectionUntil") or 0)>now and context~="Results" then
		text="" -- (R110: nobody gets up, the eyes open)
	else
		text=self:_LiftWait(now) or ""
	end
	if p:GetAttribute("EHAwaitingReconnect") and self:_CrewSize()>1 then text="Waiting for a teammate to reconnect…" end
	-- (Nov 26) who you are watching, for the death screen's SPECTATING bar (which replaces this line while it is up)
	local watching=dead and self._target or nil
	if p:GetAttribute("EHSpectatingUserId")~=watching then p:SetAttribute("EHSpectatingUserId",watching) end
	if dead and p:GetAttribute("EHSpectateUI") then text="" end
	self._label.Text=text
end
function Controller:Start()
	for _,pair in {{"SpectateNext",1},{"SpectatePrevious",-1}} do
		self._scope:Add(self._input:Register(pair[1],function(state)
			if state=="Begin" and self._input:GetContext()=="Dead" then self:_Targets();self._target=Spectator.Select(self._ids,self._target,pair[2]) end
		end))
	end
	self._scope:Add(self._player:GetAttributeChangedSignal("EHReturnSerial"):Connect(function() task.spawn(function() self:_EyesOpen() end) end))
	-- (Nov 26) the death screen's white arrows: + next, - previous
	self._scope:Add(self._player:GetAttributeChangedSignal("EHSpectateNudge"):Connect(function()
		local v=self._player:GetAttribute("EHSpectateNudge") or 0
		if v~=0 and self._input:GetContext()=="Dead" then self:_Targets();self._target=Spectator.Select(self._ids,self._target,v>0 and 1 or -1) end
	end))
	RunService:BindToRenderStep("EHSurvivalCamera",Enum.RenderPriority.Camera.Value+2,function() self:_Render() end)
	self._scope:Add(function() RunService:UnbindFromRenderStep("EHSurvivalCamera") end)
end
function Controller:Destroy()
	for _,t in self._tweens do t:Cancel() end
	if self._scope then self._scope:Destroy() end
end
return table.freeze(Controller)
