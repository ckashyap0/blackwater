--!nonstrict
-- COINS EARNED (Nov 22 f, Ryan: 'when coins are collected make a coin sound and keyframe a thing that pops up, fades in
-- then fades out, like your coin counter'). Authored: StarterGui.CoinPop > Pop (CanvasGroup: Coin, Amount; UIScale Pop)
-- + CoinSound (Pro Sound Effects 'Coins Drop'). Each Network.Coins ('Earned',amount) pops the pill in (overshoots and
-- settles), holds, then drifts up and fades. Several in a row add up into the one pill instead of stacking.
local Pitch=require(game:GetService('ReplicatedStorage').Game.Shared.Utilities.SoundPitch) -- (Nov 23) 0.92-1.08 on every hit/step/pickup
local RunService=game:GetService('RunService')
local Shared=game.ReplicatedStorage.Game.Shared
local AuthoredGui=require(Shared.Utilities.AuthoredGui)
local Scope=require(Shared.Utilities.CleanupScope)
local HudScale=require(Shared.Utilities.HudScale)
local Controller={};Controller.__index=Controller
-- (Dec 13 uiscale, Ryan: 'improve the + coins when the player receives them') Pop is now the HUD card family (dark panel,
-- thin outline, gold accent bar) with a coin built from frames (Coin > Rim, Ring > Mark, Shine), the amount (+N) and a
-- Total line. A pickup eases the card in from the right, the amount and the total tick up smoothly, the coin flips once;
-- more coins while it is up add into the same card (count-up + a small bump + a fresh hold).
-- (Dec 21, Ryan: 'make it disappear and not drop, like fade out slowly', 'use the coin icon in the shop') the card stays
-- where it is and fades slowly; Coin is the shop's own coin model in a ViewportFrame and turns once per pickup.
-- (R87) all of that is gone again: +N and the token, white, no card. Edit the look in StarterGui.CoinPop.
local IN,HOLD,OUT=.35,1.7,.9
local function commas(n) local s=tostring(math.floor(n+.5));local r=s:reverse():gsub('(%d%d%d)','%1,'):reverse();return (r:gsub('^,','')) end
-- (Nov 23, Ryan: 'the coin thing happened during like the reactor') never in a tense moment: a cutscene, being down,
-- or a floor's set piece (the blackout, the core restart, the chase back to the lift). Coins earned then wait, and pop
-- (added together) the moment it is over.
local QUIET_STAGES={Reboot=true,Lift=true} -- (Level 4: the core restart, the run back to the lift)
local function quiet(player)
	if player:GetAttribute('EHCinematic') or player:GetAttribute('EHLifeState')=='Downed' then return true end
	local rt=workspace:FindFirstChild('Runtime');local env=rt and rt:FindFirstChild('DescentEnvironment')
	if env then for _,f in env:GetChildren() do if QUIET_STAGES[f:GetAttribute('Stage') or ''] or (f:GetAttribute('BlackoutAt') and not f:GetAttribute('PowerBackAt')) then return true end end end
	return false
end
local function ease(u) u=math.clamp(u,0,1);return u*u*(3-2*u) end

function Controller.new(player,gui) return setmetatable({Name='CoinPopController',Dependencies={'ShopController'},_player=player,_gui=gui},Controller) end
-- (R96, Lobby) the look and motion are the Game's. Here the SHOP decides when it shows (ShopController:_ReleaseCoins),
-- because it also covers bought coins and holds a mystery box's coins back until the box opens.
function Controller:Init(deps)
	deps.ShopController:SetCoinPop(function(n) self:_Show(n) end)
	self._scope=Scope.new()
	local g=AuthoredGui.Get(self._gui,'CoinPop');self._pop=g:WaitForChild('Pop');self._sound=g:WaitForChild('CoinSound')
	self._scale=self._pop:WaitForChild('Pop');self._amount=self._pop:WaitForChild('Amount');self._home=self._pop.Position
	self._totalLabel=self._pop:FindFirstChild('Total');local view=self._pop:FindFirstChild('Coin');self._coin=view and view:FindFirstChild('Coins')
	if view and view:GetAttribute('CamCFrame') then local cam=Instance.new('Camera');cam.CFrame=view:GetAttribute('CamCFrame');cam.FieldOfView=view:GetAttribute('CamFov') or 30;cam.Parent=view;view.CurrentCamera=cam end
	self._outline=self._pop:FindFirstChildOfClass('UIStroke');self._outlineT=self._outline and self._outline.Transparency or 0
	self._shown,self._target=0,0
end
function Controller:_Show(n)
	local now=os.clock()
	local live=self._t and now-self._t<IN+HOLD+OUT -- (still fading counts: it comes back up from where it is)
	self._from=live and (self._alpha or 1) or 0
	if not live then self._shown,self._target=0,0 end
	self._target+=n
	local bal=self._player:GetAttribute('EHCoins')
	local goal=type(bal)=='number' and math.max(bal,(self._totGoal or 0)) or (self._totGoal or 0)+n
	if not live or not self._totShown then self._totShown=math.max(0,goal-self._target) end
	self._totGoal=goal
	self._t=now -- (adding to one already up: a fresh hold)
	self._sound.PlaybackSpeed=Pitch.Get();self._sound:Play()
end
function Controller:_Step()
	if self._held and not quiet(self._player) then local n=self._held;self._held=nil;self:_Show(n) end
	local t=self._t and os.clock()-self._t;local pop=self._pop
	if not t or t>IN+HOLD+OUT then if pop.Visible then pop.Visible=false end;return end
	pop.Visible=true
	-- (R87, Ryan: 'very simple, no box, just + the amount and the token next to it, white, fade in, fade out') it does not move at all
	local a=1
	if t<IN then a=self._from+(1-self._from)*ease(t/IN) elseif t>IN+HOLD then a=1-ease((t-IN-HOLD)/OUT) end
	-- amount and total tick up smoothly toward their targets
	local dt=math.min(os.clock()-(self._lastStep or os.clock()),.1);self._lastStep=os.clock()
	local f=1-math.exp(-dt*11)
	self._shown+= (self._target-self._shown)*f;if math.abs(self._target-self._shown)<.5 then self._shown=self._target end
	self._amount.Text='+'..commas(self._shown)
	if self._totalLabel and self._totGoal then
		self._totShown+=(self._totGoal-self._totShown)*(1-math.exp(-dt*7));if math.abs(self._totGoal-self._totShown)<.5 then self._totShown=self._totGoal end
		self._totalLabel.Text='TOTAL  '..commas(self._totShown)
	end
	local cam=workspace.CurrentCamera
	local k=cam and HudScale.Factor(cam.ViewportSize,{referenceSize=Vector2.new(960,600),min=.6,max=1.15,consoleBoost=1.15},HudScale.IsTenFoot()) or 1
	self._alpha=a;pop.GroupTransparency=1-a;if self._outline then self._outline.Transparency=1-(1-self._outlineT)*a end -- (the outline is not part of the group fade)
	self._scale.Scale=k
	local g=cam and HudScale.Global(cam.ViewportSize) or 1;local h=self._home -- (margins keep their proportion to the screen)
	pop.Position=UDim2.new(h.X.Scale,math.floor(h.X.Offset*g+.5),h.Y.Scale,math.floor(h.Y.Offset*g+.5))
end
function Controller:Start()
	self._scope:Add(RunService.RenderStepped:Connect(function() pcall(self._Step,self) end))
end
function Controller:Destroy() if self._scope then self._scope:Destroy() end end
return table.freeze(Controller)
