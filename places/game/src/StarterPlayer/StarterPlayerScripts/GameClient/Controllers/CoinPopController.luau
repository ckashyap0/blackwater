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
local IN,HOLD,OUT=.28,1.8,.55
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
local function back(u) u=math.clamp(u,0,1);local c=1.9;return 1+(c+1)*(u-1)^3+c*(u-1)^2 end -- (overshoot, then settle)

function Controller.new(player,gui) return setmetatable({Name='CoinPopController',Dependencies={},_player=player,_gui=gui},Controller) end
function Controller:Init()
	self._scope=Scope.new()
	local g=AuthoredGui.Get(self._gui,'CoinPop');self._pop=g:WaitForChild('Pop');self._sound=g:WaitForChild('CoinSound')
	self._scale=self._pop:WaitForChild('Pop');self._amount=self._pop:WaitForChild('Amount');self._home=self._pop.Position
end
function Controller:_Show(n)
	local live=self._t and os.clock()-self._t<IN+HOLD
	self._total=(live and self._total or 0)+n
	self._amount.Text='+'..self._total
	self._t=live and (os.clock()-IN) or os.clock() -- (adding to a pill already up: no second pop-in, just a fresh hold)
	if live then self._bump=os.clock() end
	self._sound.PlaybackSpeed=Pitch.Get();self._sound:Play()
end
function Controller:_Step()
	if self._held and not quiet(self._player) then local n=self._held;self._held=nil;self:_Show(n) end
	local t=self._t and os.clock()-self._t;local pop=self._pop
	if not t or t>IN+HOLD+OUT then if pop.Visible then pop.Visible=false end;return end
	pop.Visible=true
	local a,s,rise=1,1,0
	if t<IN then a=ease(t/IN*1.6);s=.6+.4*back(t/IN)
	elseif t>IN+HOLD then local u=ease((t-IN-HOLD)/OUT);a=1-u;rise=-14*u end
	if self._bump then local u=(os.clock()-self._bump)/.22;if u<1 then s*=1+.12*math.sin(math.pi*u) else self._bump=nil end end
	local cam=workspace.CurrentCamera
	local k=cam and HudScale.Factor(cam.ViewportSize,{referenceSize=Vector2.new(960,600),min=.6,max=1.15,consoleBoost=1.15},HudScale.IsTenFoot()) or 1
	pop.GroupTransparency=1-a;self._scale.Scale=s*k
	pop.Position=self._home+UDim2.fromOffset(0,rise)
end
function Controller:Start()
	task.spawn(function()
		local remote=game.ReplicatedStorage.Game:WaitForChild('Network'):WaitForChild('Coins',30)
		if remote then self._scope:Add(remote.OnClientEvent:Connect(function(kind,amount,reason) if kind=='Earned' and type(amount)=='number' and amount>0 then if reason~='Welcome' and quiet(self._player) then self._held=(self._held or 0)+amount else self:_Show(amount) end end end)) end
	end)
	self._scope:Add(RunService.RenderStepped:Connect(function() pcall(self._Step,self) end))
end
function Controller:Destroy() if self._scope then self._scope:Destroy() end end
return table.freeze(Controller)
