--!nonstrict
-- THE DEATH SCREEN, client half (Nov 26, Ryan's sketch). Server half: GameServer.Services.ReviveService.
-- Authored: StarterGui.ReviveOffer > Dim, Panel (a Frame, AutoScale - not a CanvasGroup: the token's viewport must draw on every device) > Title (YOU DIED), Timer.Fill, Buttons > Revive (Label,
--   Caption, Ring > Viewport (the lobby's Life Token, turning), Glow, Shine; MinusOne; Pulse), PlayAgain, Third;
--   Spectate > Prev, Next, Spectating, Username, Back. Lobby style (gold / near-black), not the task UI style.
--   * the Extra Life pass, unused this run: no screen - the server stands you straight back up
--   * REVIVE: with tokens it spends one (a -1 floats off the token) and you are back where you fell (or at the area's
--     checkpoint); with none it opens the Roblox purchase and revives you as soon as it is bought
--   * PLAY AGAIN: a new run from the very beginning - the lobby sends you straight back down (no lift, Nov 29). LOBBY (solo) / SPECTATE (crew still standing)
--   * SPECTATE: white arrows either side of the name, BACK to this screen (you can still revive from it)
--   * the gold line under the title is the time left to come back (only shown when it runs out: nobody else standing)
-- Honest by design (Roblox rules): the real price from Roblox, no fake timers, discounts or pressure.
-- Also here: a dead crew member's body fades smoothly away on every screen (and back in if they come back).
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")
local MarketplaceService=game:GetService("MarketplaceService")
local Shared=game.ReplicatedStorage.Game.Shared
local AuthoredGui=require(Shared.Utilities.AuthoredGui)
local Scope=require(Shared.Utilities.CleanupScope)
local SurvivalConfig=require(Shared.Config.SurvivalConfig)
local TokenConfig=require(Shared.Config.TokenConfig)
local Controller={};Controller.__index=Controller
local LIFE;for _,t in TokenConfig.Tokens do if t.Id=="Life" then LIFE=t end end
local BODY_FADE=1.4

function Controller.new(player,gui) return setmetatable({Name="ReviveOfferController",Dependencies={"StateController"},_player=player,_gui=gui,_bodies={}},Controller) end
function Controller:Init(deps)
	self._state=deps and deps.StateController
	self._scope=Scope.new()
	local g=AuthoredGui.Get(self._gui,"ReviveOffer");self._screen=g
	local panel=g:WaitForChild("Panel");local row=panel:WaitForChild("Buttons")
	self._panel=panel;self._dim=g:WaitForChild("Dim");self._fill=panel:WaitForChild("Timer"):WaitForChild("Fill");self._timer=panel.Timer
	self._revive=row:WaitForChild("Revive");self._again=row:WaitForChild("PlayAgain");self._third=row:WaitForChild("Third")
	self._caption=self._revive:WaitForChild("Caption");self._minus=self._revive:WaitForChild("MinusOne");self._pulse=self._revive:FindFirstChild("Pulse")
	local ring=self._revive:WaitForChild("Ring");self._shine=ring:FindFirstChild("Shine") and ring.Shine:FindFirstChildOfClass("UIGradient")
	local vp=ring:WaitForChild("Viewport");self._coin=vp:FindFirstChildWhichIsA("Model")
	-- (the token's camera is made here: a viewport's camera is not kept with the saved place)
	if not vp.CurrentCamera then local cam=Instance.new("Camera");cam.Name="TokenCam";cam.FieldOfView=27;cam.CFrame=CFrame.lookAt(Vector3.new(2.05,.1,0),Vector3.zero);cam.Parent=vp;vp.CurrentCamera=cam end
	self._spec=g:WaitForChild("Spectate");self._name=self._spec:WaitForChild("Username")
end
local function remote() return game.ReplicatedStorage.Game.Network:FindFirstChild("ReviveOffer") end
function Controller:_Others()
	local run=self._player:GetAttribute("EHRunId")
	for _,o in Players:GetPlayers() do if o~=self._player and o:GetAttribute("EHRunId")==run and o:GetAttribute("EHLifeState")=="Alive" then return true end end
	return false
end
-- is the screen up? (and how long is left, when it counts down)
function Controller:_Open()
	local p=self._player;local at=p:GetAttribute("EHDeadAt")
	if p:GetAttribute("EHLifeState")~="Dead" or type(at)~="number" or self._declined==at then return false,0 end
	if p:GetAttribute("EHLifePassOwned") and not p:GetAttribute("EHLifePassUsed") then return false,0 end -- (the pass brings you back)
	if self:_Others() then return true,math.huge end -- (the run goes on: no clock while a crew mate is standing)
	if p:GetAttribute("EHContext")=="Results" then return true,math.huge end -- (the run is over: PLAY AGAIN / LOBBY stay up)
	local left=SurvivalConfig.ReviveOfferSeconds-(workspace:GetServerTimeNow()-at)
	-- (Dec 2) the time ran out but the run's end has not arrived yet: the screen STAYS (black, only PLAY AGAIN / LOBBY)
	-- instead of dropping for a second and showing the world - and the lift everyone is put back into when a run ends
	if left<=0 then return true,0 end
	return true,left
end
function Controller:_Price()
	if self._price~=nil or not LIFE or (LIFE.ProductId or 0)<=0 then return self._price end
	self._price=false
	task.spawn(function()
		local ok,info=pcall(function() return MarketplaceService:GetProductInfo(LIFE.ProductId,Enum.InfoType.Product) end)
		if ok and info and info.PriceInRobux then self._price=info.PriceInRobux end
	end)
	return self._price
end
function Controller:_MinusOne()
	local m=self._minus;local p0=m.Position
	m.TextTransparency=0;m.Position=p0
	self._burst=os.clock()
	TweenService:Create(m,TweenInfo.new(.7,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=p0+UDim2.fromOffset(0,-46),TextTransparency=1}):Play()
	task.delay(.75,function() m.Position=p0 end)
end
function Controller:_Revive()
	local r=remote();if self._busy or not r then return end
	local p=self._player
	-- (Nov 26, Ryan: 'if i own a revive token it shouldnt prompt to charge me ... if i have more than 0 tokens spend one')
	-- the SERVER decides: it spends a token if you have one; only when it answers NeedPurchase is the purchase offered
	self._busy=true
	-- (Dec 4 c) the token is spent the moment the server starts waiting for a safe spot (EHReviveHold): the -1 plays,
	-- then the screen goes fully black while Marty moves off, and fades back in once you are standing
	local shown,shownAt=false,0
	local free=p:GetAttribute('EHFreeRevive')==true -- (R111) the one free revive of this account goes first; no token is touched
	local conn=p:GetAttributeChangedSignal("EHReviveHold"):Connect(function()
		-- (Dec 11, R47 shop) after the -1, the same calm card as the pass: EXTRA LIFE USED, and how many tokens are left
		if p:GetAttribute("EHReviveHold") and not shown then shown=true;shownAt=os.clock();if free then self._burst=os.clock() else self:_MinusOne() end;task.delay(.55,function() if self._busy then self:_Life(true,free and 'YOUR FREE REVIVE' or self:_TokenLine());self._screen.Enabled=false end end) end
	end)
	local ok,done,why=pcall(function() return r:InvokeServer("Revive",free and "Free" or "Token") end)
	conn:Disconnect()
	if ok and done then
		self._spectating=false
		-- (a quick answer: let the card come all the way up first (.55 s wait + 1.05 s fade in), so it is always read
		-- whole and never starts after this)
		if shown then task.wait(math.max(0,1.65-(os.clock()-shownAt))) end
		if self._lifeOn then
			self._screen.Enabled=false;self:_Life(false)
		else
			if not shown and not free then self:_MinusOne();task.wait(.55) end
			self:_FadeOut()
		end
		self._busy=false
		return
	end
	if self._lifeOn then self._screen.Enabled=true;self:_Life(false) end
	self._panel.Visible=true
	self._busy=false
	-- (Nov 30) only ever offer the purchase when you really have none left
	local have=p:GetAttribute(LIFE and LIFE.Attr or "EHLifeTokens") or 0
	if ok and why=="NeedPurchase" and have<=0 and LIFE and (LIFE.ProductId or 0)>0 then MarketplaceService:PromptProductPurchase(p,LIFE.ProductId) end
end
-- (Dec 4 c) black -> the world, smoothly (eased, all the way to clear), then the screen is switched off
function Controller:_FadeOut()
	self._panel.Visible=false;self._spec.Visible=false;self._dim.Visible=true
	local d=self._dim;d.BackgroundTransparency=0
	task.wait(.25)
	if self._player:GetAttribute('EHEyesShut') then self._screen.Enabled=false;self._panel.Visible=true;return end -- (R110: your own eyelids are shut under it)
	local t0=os.clock()
	while os.clock()-t0<.9 do local u=(os.clock()-t0)/.9;d.BackgroundTransparency=u*u*(3-2*u);RunService.RenderStepped:Wait() end
	d.BackgroundTransparency=1;self._screen.Enabled=false;self._panel.Visible=true;d.BackgroundTransparency=0
end
-- the Extra Life card: on = black in (.45 s, eased), the words a beat later; off = the words go, then the black lifts
-- (it is shown at least 1.8 s so it can be read). Everything is one eased curve, all the way to clear.
-- the Extra Life card's second line for a token revive (the authored line names the gamepass)
function Controller:_TokenLine()
	local n=self._player:GetAttribute(LIFE and LIFE.Attr or "EHLifeTokens") or 0
	return "EXTRA LIFE TOKEN  ·  "..(n>0 and (n.." LEFT") or "NONE LEFT")
end
-- sub: the second line (nil = the authored gamepass line)
function Controller:_Life(on,sub)
	local pg=self._player:FindFirstChild("PlayerGui");local g=pg and pg:FindFirstChild("LifeNotice");if not g then return end
	if on then
		if self._lifeOn then return end
		local line=g.Card.Sub;self._lifeSub=self._lifeSub or line.Text;line.Text=sub or self._lifeSub
		self._lifeOn=true;self._lifeAt=os.clock();g.Enabled=true
		local b,c=g.Black,g.Card
		-- (R87, Ryan: 'right before it shows the screen sometimes') coming from the black death screen, or straight from the catch, it starts black: it
		-- used to fade in from clear, and for half a second the room showed through
		if self._screen.Enabled or self._player:GetAttribute('EHLifeState')=='Dead' then b.BackgroundTransparency=0 end
		local from=b.BackgroundTransparency
		task.spawn(function()
			local t0=os.clock()
			while self._lifeOn and os.clock()-t0<1.05 do
				local t=os.clock()-t0
				local u=math.clamp(t/.45,0,1);u=u*u*(3-2*u);b.BackgroundTransparency=from*(1-u)
				local w=math.clamp((t-.4)/.6,0,1);w=w*w*(3-2*w)
				c.Title.TextTransparency=1-w;c.Sub.TextTransparency=1-w;c.Line.BackgroundTransparency=1-w
				if c:FindFirstChild('Wait') then c.Wait.TextTransparency=1-.75*w end -- (R110) Please wait...
				RunService.RenderStepped:Wait()
			end
			if self._lifeOn then b.BackgroundTransparency=0;c.Title.TextTransparency=0;c.Sub.TextTransparency=0;c.Line.BackgroundTransparency=0;if c:FindFirstChild('Wait') then c.Wait.TextTransparency=.25 end end
		end)
	else
		if not self._lifeOn then return end
		self._lifeOn=false
		local b,c=g.Black,g.Card
		task.spawn(function()
			local wait=1.8-(os.clock()-(self._lifeAt or 0));if wait>0 then task.wait(wait) end
			local t0=os.clock()
			while os.clock()-t0<1.15 and not self._lifeOn do
				local t=os.clock()-t0
				local w=math.clamp(t/.25,0,1);w=w*w*(3-2*w)
				c.Title.TextTransparency=w;c.Sub.TextTransparency=w;c.Line.BackgroundTransparency=w
				if c:FindFirstChild('Wait') then c.Wait.TextTransparency=.25+.75*w end
				if w>=1 and self._player:GetAttribute('EHEyesShut') then break end -- (R110: straight to the eyelids, which are shut under it)
				local u=math.clamp((t-.25)/.9,0,1);u=u*u*(3-2*u);b.BackgroundTransparency=u
				RunService.RenderStepped:Wait()
			end
			if not self._lifeOn then b.BackgroundTransparency=1;g.Enabled=false end
		end)
	end
end
function Controller:_Leave(again)
	-- (Dec 2, Ryan: 'when you go back go a black screen then does the BlackWater . . . loading screen and does NOT show you
	-- in the elevator at all') the screen is NOT taken down: the loading card (ReplicatedFirst.LoadingScreen) goes up over
	-- it, black at once, and stays through the teleport. If the trip can't happen it clears EHLeavingLocal and this
	-- screen is simply still here.
	self._leaving=true;self._spectating=false
	self._player:SetAttribute("EHLeavingLocal","black")
	local r=remote();if r then task.spawn(pcall,r.InvokeServer,r,"Leave",again==true) end
end
function Controller:_Render(dt)
	if self._busy then return end -- (holds the screen while a revive is answered and the -1 plays)
	if self._leaving then
		if self._player:GetAttribute("EHLeavingLocal")~=nil then return end -- (on the way out: nothing changes under the card)
		self._leaving=false
	end
	local p=self._player;local open,left=self:_Open()
	-- (Dec 5, Ryan: 'with the Extra Life gamepass it should say EXTRA LIFE USED from the gamepass on a black screen, then
	-- respawn - too many things go on, make it smoother') the pass revive is ONE calm beat: StarterGui.LifeNotice
	-- (black, two lines) for as long as the server waits for a safe spot, then you stand up and the black lifts
	local hold=p:GetAttribute("EHReviveHold")
	local passDue=p:GetAttribute('EHLifeState')=='Dead' and p:GetAttribute('EHLifePassOwned') and not p:GetAttribute('EHLifePassUsed') and self._declined~=p:GetAttribute('EHDeadAt') and p:GetAttribute('EHContext')~='Results'
	if hold=='Pass' or passDue then self:_Life(true);self._screen.Enabled=false;return end -- (R87) from the very frame you are dead, not once the server has answered
	if self._lifeOn and not hold then self:_Life(false) end
	if hold then self._held=true;self._screen.Enabled=true;self._panel.Visible=false;self._spec.Visible=false;self._dim.Visible=true;self._dim.BackgroundTransparency=0;return end
	if self._held then self._held=false;if p:GetAttribute("EHLifeState")~="Dead" then self._busy=true;task.spawn(function() self:_FadeOut();self._busy=false end);return end;self._panel.Visible=true end
	if not open then self._spectating=false end
	self._screen.Enabled=open
	if p:GetAttribute("EHSpectateUI")~=(open and self._spectating or nil) then p:SetAttribute("EHSpectateUI",(open and self._spectating) or nil) end
	if not open then return end
	local others=self:_Others()
	if self._spectating and not others then self._spectating=false end
	self._panel.Visible=not self._spectating;self._dim.Visible=not self._spectating;self._spec.Visible=self._spectating==true
	if self._spectating then
		local id=p:GetAttribute("EHSpectatingUserId");local who=id and Players:GetPlayerByUserId(id)
		self._name.Text=who and who.Name or ""
		return
	end
	self._dim.BackgroundTransparency=0 -- (Nov 26: a complete black screen)
	self._third.Text=others and "SPECTATE" or "LOBBY"
	self._timer.Visible=left~=math.huge
	if left~=math.huge then self._fill.Size=UDim2.fromScale(math.clamp(left/SurvivalConfig.ReviveOfferSeconds,0,1),1) end
	-- (Dec 5) the seconds left, under the line (which sits under the buttons)
	local secs=self._panel:FindFirstChild("Seconds")
	if secs then secs.Visible=left~=math.huge and left>0;if secs.Visible then secs.Text=math.ceil(left).." s" end end
	local n=p:GetAttribute(LIFE and LIFE.Attr or "EHLifeTokens") or 0
	local over=p:GetAttribute("EHContext")=="Results" or left<=0
	local free=p:GetAttribute('EHFreeRevive')==true
	-- (R64) a floor that sells no way back shows no price, no button and no clock to someone without a life or the free
	-- revive (EHNoPurchase, set by ReviveService, which decides either way)
	local offered=not over and (n>0 or free or p:GetAttribute("EHNoPurchase")~=true or p:GetAttribute("EHTokensReady")~=true) -- (balance still loading: the server waits for it)
	self._revive.Visible=offered -- (Nov 30: every token is a life - no once-per-run limit)
	if offered then self:_Tick(left) else self._tickN=nil;self._timer.Visible=false;if secs then secs.Visible=false end end
	if not self._busy then self._revive.Label.Text=free and 'FREE REVIVE' or 'REVIVE' end
	if free and not self._busy then self._caption.Text='ONE TIME ONLY'
	elseif not self._busy then
		local price=self:_Price()
		self._caption.Text=n>0 and ("x"..n) or (price and p:GetAttribute("EHNoPurchase")~=true and ("R$ "..price) or "")
	end
end
-- the token turns, the ring breathes, the light runs over it; it spins up for a moment when one is spent
-- (R93, Ryan: 'when I click revive the coin animation stops ... it should keep going until the button fades out') its own
-- step, every frame the button is on screen, also while the revive is being answered
function Controller:_Animate(dt)
	if not (self._screen.Enabled and self._panel.Visible and self._revive.Visible) then return end
	local t=os.clock()
	local burst=self._burst and math.clamp(1-(t-self._burst)/.9,0,1) or 0
	self._spin=(self._spin or 0)+dt*(1.3+14*burst*burst)
	if self._coin then self._coin:PivotTo(CFrame.Angles(0,self._spin,0)*CFrame.Angles(math.rad(8)*math.sin(t*.9),0,0)) end
	if self._pulse then local k=.5+.5*math.sin(t*2.4);self._pulse.Thickness=2+4*k;self._pulse.Transparency=.35+.5*k end
	if self._shine then self._shine.Offset=Vector2.new(((t*.45)%1.6)*2-1.6+.3,0) end
end
-- (R87, Ryan: 'each second add a clock ticking sound') one tick a second for as long as the clock under the title really runs (never with a crew mate
-- standing, there is no clock then). Authored: StarterGui.ReviveOffer.Tick. Every other one is the tock; the last five are a little louder
function Controller:_Tick(left)
	local n=left~=math.huge and left>0 and math.ceil(left) or nil
	if n==self._tickN then return end
	self._tickN=n
	local s=n and self._screen:FindFirstChild('Tick')
	if not (s and s:IsA('Sound')) then return end
	s.PlaybackSpeed=n%2==0 and 1 or .84
	s.Volume=n<=5 and .75 or .45
	s.TimePosition=0;s:Play()
end
-- a dead body fades out (all screens), and back in when they stand up again
function Controller:_Bodies(dt)
	for _,o in Players:GetPlayers() do
		local c=o.Character
		if c then
			local b=self._bodies[o];if not b or b.c~=c then b={c=c,k=0};self._bodies[o]=b end
			local want=o:GetAttribute("EHLifeState")=="Dead" and 1 or 0
			if b.k~=want or (want==1 and os.clock()-(b.tick or 0)>1) then
				b.k=want>b.k and math.min(want,b.k+dt/BODY_FADE) or math.max(want,b.k-dt/.6);b.tick=os.clock()
				local u=b.k*b.k*(3-2*b.k)
				for _,d in c:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier=u end end
			end
		end
	end
	for o in self._bodies do if o.Parent~=Players then self._bodies[o]=nil end end
end
function Controller:Start()
	local p=self._player
	self._scope:Add(self._revive.Activated:Connect(function() task.spawn(function() self:_Revive() end) end))
	self._scope:Add(self._again.Activated:Connect(function() self:_Leave(true) end))
	self._scope:Add(self._third.Activated:Connect(function()
		if self:_Others() then self._spectating=true else self:_Leave(false) end
	end))
	local function nudge(dir) local v=p:GetAttribute("EHSpectateNudge") or 0;p:SetAttribute("EHSpectateNudge",(math.abs(v)+1)*dir) end
	self._scope:Add(self._spec.Prev.Activated:Connect(function() nudge(-1) end))
	self._scope:Add(self._spec.Next.Activated:Connect(function() nudge(1) end))
	self._scope:Add(self._spec.Back.Activated:Connect(function() self._spectating=false end))
	-- bought from the screen: revive straight away (you bought it to come back)
	local tokens=game.ReplicatedStorage.Game.Network:FindFirstChild("Tokens")
	if tokens then self._scope:Add(tokens.OnClientEvent:Connect(function(kind,id) if kind=="Bought" and id=="Life" and self:_Open() then task.delay(.4,function() self:_Revive() end) end end)) end
	self._scope:Add(RunService.RenderStepped:Connect(function(dt) dt=math.min(dt,.1);pcall(self._Render,self,dt);pcall(self._Animate,self,dt);pcall(self._Bodies,self,dt) end))
end
function Controller:Destroy() if self._scope then self._scope:Destroy();self._scope=nil end end
return table.freeze(Controller)
