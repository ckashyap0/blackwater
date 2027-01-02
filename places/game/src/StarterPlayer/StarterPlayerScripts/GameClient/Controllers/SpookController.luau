--!nonstrict
-- SPOOK TOKEN, client half. Same file in the Lobby and Game places. Server half: GameServer.Services.TokenService
-- (Network.Tokens "Spook", targetUserId). The scare itself: Shared.Utilities.SpookScare.
-- Authored: StarterGui.SpookToken > Use (Key, Label, Count, AutoScale), Toast, Stage (the scare);
--           StarterGui.ReviveOffer.Spectate.Spook (Game place)
--   * LOBBY (R93): Roblox's own prompt, like the secret door's, stands on the nearest player within reach: SCARE <name>
--   * WATCHING a teammate after you died (R93): SCARE, beside BACK, gets the one you are watching (also J / DPad left)
--   * OUT ON A FLOOR: J, DPad left or the button: a random teammate on the floor
-- No token left: the prompt and the watching button show the price and open the Roblox purchase (Ryan: 'if they don't have
-- any bring up the buy screen'). Nothing is spent if they cannot be scared right now (the server decides).
local Players=game:GetService("Players")
local CAS=game:GetService("ContextActionService")
local TweenService=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local MarketplaceService=game:GetService("MarketplaceService")
local Shared=game.ReplicatedStorage.Game.Shared
local AuthoredGui=require(Shared.Utilities.AuthoredGui)
local Scope=require(Shared.Utilities.CleanupScope)
local SpookScare=require(Shared.Utilities.SpookScare)
local TokenConfig=require(Shared.Config.TokenConfig)
local Controller={};Controller.__index=Controller
local SCARE;for _,t in TokenConfig.Tokens do if t.Id=="Scare" then SCARE=t end end
local WAIT=12 -- seconds between two of yours (the server has the same)
local NONE={Nobody="NOBODY TO SCARE RIGHT NOW",Busy="NOT RIGHT NOW. TRY AGAIN IN A MOMENT",Again="THEY WERE JUST SCARED"}

function Controller.new(player,gui) return setmetatable({Name="SpookController",Dependencies={},_player=player,_gui=gui},Controller) end
function Controller:Init()
	self._scope=Scope.new()
	local g=AuthoredGui.Get(self._gui,"SpookToken");self._screen=g
	self._btn=g:WaitForChild("Use");self._count=self._btn:WaitForChild("Count");self._key=self._btn:WaitForChild("Key")
	self._toast=g:WaitForChild("Toast");self._stage=g:WaitForChild("Stage")
	-- (only the Game place has the death screen)
	self._lobby=game.StarterGui:FindFirstChild("ReviveOffer")==nil
	if not self._lobby then
		self._watch=AuthoredGui.Get(self._gui,"ReviveOffer"):WaitForChild("Spectate")
		self._watchBtn=self._watch:WaitForChild("Spook")
	end
end
function Controller:_Have() return SCARE and (self._player:GetAttribute(SCARE.Attr) or 0) or 0 end
-- you have one, or you have none for certain (the saved count has loaded) and can buy one
function Controller:_Ready()
	if self:_Have()>0 then return true end
	return self._player:GetAttribute("EHTokensReady")==true and SCARE~=nil and SCARE.OnSale==true and (SCARE.ProductId or 0)>0
end
-- "x2", or the real price (read from Roblox once) when you have none
function Controller:_CountText()
	local n=self:_Have()
	if n>0 then return "x"..n end
	if self._price==nil then
		self._price=false
		task.spawn(function()
			local ok,info=pcall(function() return MarketplaceService:GetProductInfo(SCARE.ProductId,Enum.InfoType.Product) end)
			if ok and info and info.PriceInRobux then self._price=info.PriceInRobux end
		end)
	end
	return self._price and "R$ "..self._price or "BUY"
end
local function root(p) local c=p.Character;return c and c:FindFirstChild("HumanoidRootPart") end
-- who the token would go to: "Near",player | "Watch",player | "Floor",nil | nil
function Controller:_Target()
	local p=self._player
	if not self:_Ready() or p:GetAttribute("EHCinematic") or SpookScare.Playing() then return nil end
	if self._lobby then
		local mine=root(p);if not mine then return nil end
		local best,bestD=nil,SCARE.Reach or 12
		for _,o in Players:GetPlayers() do
			local r=o~=p and root(o)
			if r then local d=(r.Position-mine.Position).Magnitude;if d<bestD then best,bestD=o,d end end
		end
		if best then return "Near",best end
		return nil
	end
	if p:GetAttribute("EHLifeState")=="Dead" then
		local id=p:GetAttribute("EHSpectateUI") and p:GetAttribute("EHSpectatingUserId");local o=id and Players:GetPlayerByUserId(id)
		if o and o~=p and o:GetAttribute("EHContext")=="ActiveFloor" then return "Watch",o end
		return nil
	end
	if p:GetAttribute("EHContext")~="ActiveFloor" or self:_Have()<1 then return nil end -- (no buying in the middle of a floor)
	for _,o in Players:GetPlayers() do if o~=p and o:GetAttribute("EHContext")=="ActiveFloor" then return "Floor",nil end end
	return nil
end
function Controller:_Waiting() return self._sentAt~=nil and os.clock()-self._sentAt<WAIT end
-- the lobby's prompt: one, moved to whoever is nearest (it goes with their body when they respawn, so it is made again)
function Controller:_Prompt(who)
	local pp=self._prompt
	local at=who and root(who)
	if not at then if pp then pp.Enabled=false end;return end
	if not pp or pp.Parent==nil then
		pp=Instance.new("ProximityPrompt")
		pp.Name="ScarePrompt";pp.KeyboardKeyCode=Enum.KeyCode.E;pp.HoldDuration=.4;pp.RequiresLineOfSight=false
		pp.MaxActivationDistance=SCARE.Reach or 12
		pp.Triggered:Connect(function() self:_Use(self._promptFor) end)
		self._prompt=pp
	end
	self._promptFor=who
	local action,object="SCARE "..who.DisplayName,"Spook Token  "..self:_CountText()
	if pp.ActionText~=action then pp.ActionText=action end
	if pp.ObjectText~=object then pp.ObjectText=object end
	if pp.Parent~=at then pp.Parent=at end
	pp.Enabled=true
end
function Controller:_Refresh()
	local how,who=self:_Target()
	if self._lobby then self:_Prompt(how=="Near" and not self:_Waiting() and who or nil) end
	local show=how=="Floor" and not self:_Waiting()
	if self._btn.Visible~=show then self._btn.Visible=show end
	if show then
		self._count.Text="x"..self:_Have()
		self._key.Visible=UIS.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
	end
	if self._watchBtn then
		local on=how=="Watch"
		if self._watchBtn.Visible~=on then
			self._watchBtn.Visible=on
			-- BACK stands in the middle on its own, or shares the row
			self._watch.Back.Position=UDim2.new(.5,on and -95 or 0,1,0)
		end
		if on then self._watchBtn.Text="SCARE  "..self:_CountText();self._watchBtn.TextTransparency=self:_Waiting() and .6 or 0 end
	end
end
function Controller:_Toast(text)
	local t=self._toast;t.Text=text;t.TextTransparency=0
	local stroke=t:FindFirstChildOfClass("UIStroke");if stroke then stroke.Transparency=.4 end
	self._toastSerial=(self._toastSerial or 0)+1;local s=self._toastSerial
	task.delay(2.6,function()
		if s~=self._toastSerial then return end
		TweenService:Create(t,TweenInfo.new(.6),{TextTransparency=1}):Play()
		if stroke then TweenService:Create(stroke,TweenInfo.new(.6),{Transparency=1}):Play() end
	end)
end
-- named = the player the prompt was on when you pressed it
function Controller:_Use(named)
	local how,who=self:_Target()
	if not how or self:_Waiting() then return end
	if named and how=="Near" then who=named end
	if self:_Have()<1 then -- (the token is yours a moment after you buy it; then press again)
		MarketplaceService:PromptProductPurchase(self._player,SCARE.ProductId)
		return
	end
	self._sentAt=os.clock()
	if self._remote then self._remote:FireServer("Spook",who and who.UserId or nil) end
	self:_Refresh()
end
function Controller:_Scare(from)
	SpookScare.Play(self._stage,not self._lobby)
	self:_Toast(string.upper(from).." SCARED YOU")
end
function Controller:Start()
	local net=game.ReplicatedStorage.Game:WaitForChild("Network")
	task.spawn(function()
		self._remote=net:WaitForChild("Tokens",30)
		if not self._remote then return end
		self._scope:Add(self._remote.OnClientEvent:Connect(function(kind,a)
			if kind=="Spooked" then self:_Scare(a or "SOMEONE")
			elseif kind=="SpookSent" then self:_Toast("YOU SCARED "..string.upper(a or "A TEAMMATE"))
			elseif kind=="SpookNone" then self._sentAt=nil;self:_Toast(NONE[a] or NONE.Nobody) end
		end))
	end)
	task.delay(8,SpookScare.Preload) -- (after the place itself has loaded)
	self._scope:Add(self._btn.Activated:Connect(function()self:_Use()end))
	if self._watchBtn then self._scope:Add(self._watchBtn.Activated:Connect(function()self:_Use()end)) end
	if not self._lobby then
		CAS:BindAction("BlackwaterSpook",function(_,state)
			if state~=Enum.UserInputState.Begin or not self:_Target() then return Enum.ContextActionResult.Pass end
			self:_Use();return Enum.ContextActionResult.Sink
		end,false,Enum.KeyCode.J,Enum.KeyCode.DPadLeft)
		self._scope:Add(function()CAS:UnbindAction("BlackwaterSpook")end)
	end
	self._scope:Add(function() if self._prompt then self._prompt:Destroy();self._prompt=nil end end)
	self._scope:Add(RunService.Heartbeat:Connect(function()
		self._tick=(self._tick or 0)+1;if self._tick%10==0 then self:_Refresh() end
	end))
	self:_Refresh()
end
function Controller:Destroy() if self._scope then self._scope:Destroy() end end
return table.freeze(Controller)
