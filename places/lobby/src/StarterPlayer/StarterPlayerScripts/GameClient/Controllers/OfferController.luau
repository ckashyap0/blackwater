--!nonstrict
-- OfferController: one offer card per visit, authored in StarterGui.OfferPopup (edit the look there).
-- (R95, Ryan) Nobody sees one until they are back from Config.DailyConfig.OfferAfterRuns runs (attribute EHRuns).
-- Then, now and then (OFFER_CHANCE), one of: the VIP pass, the Extra Life pass, the Flame Case - never a pass they own.
-- The case is a random item, so its button opens the shop on what's inside (with the chances); it never sells from here.
-- Never over another menu, never the case where paid random items are restricted. X, "Not now" or buying closes it.
--   Card > Art > View (ViewportFrame), Kicker, Title, Blurb, Buy, Later, Close
local Players=game:GetService("Players")
local Marketplace=game:GetService("MarketplaceService")
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local Shared=game.ReplicatedStorage.Game.Shared
local Scope=require(Shared.Utilities.CleanupScope)
local AuthoredGui=require(Shared.Utilities.AuthoredGui)
local Responsive=require(Shared.Utilities.ResponsiveScale)
local Tokens=require(Shared.Config.TokenConfig)
local Boxes=require(Shared.Config.MysteryBoxConfig)
local Daily=require(Shared.Config.DailyConfig)
local OFFER_DELAY=14      -- seconds after joining
local OFFER_CHANCE=.75    -- (Nov 30, Ryan: "appears to people who MOST need it which should be a lot") how often a returning player sees an offer
local Controller={};Controller.__index=Controller
function Controller.new(player,gui)return setmetatable({Name="OfferController",Dependencies={"ShopController"},_player=player,_gui=gui},Controller)end
function Controller:Init(deps)self._shop=deps.ShopController;self._scope=Scope.new()end
-- owns it, or we couldn't find out: either way, don't offer it
local function canOffer(player,pass)
	if not pass or pass<=0 then return false end
	local ok,r=pcall(function()return Marketplace:UserOwnsGamePassAsync(player.UserId,pass)end)
	return ok and not r
end
local function price(id,kind)
	local ok,info=pcall(function()return Marketplace:GetProductInfo(id,kind)end)
	return ok and info and info.PriceInRobux or nil
end
function Controller:_Pick()
	local p=self._player
	if math.random()>OFFER_CHANCE then return nil end
	local list={}
	if canOffer(p,Tokens.VipPassId) then
		table.insert(list,{kind="Pass",id=Tokens.VipPassId,kicker="GAME PASS",title="VIP",art="VIPFlashlight",accent="E2B651",
			blurb="Gold flashlight, emerald beam, VIP chat tag, 3 Spook Tokens and 3 Extra Life Tokens."})
	end
	if canOffer(p,Tokens.LifePassId) then
		table.insert(list,{kind="Pass",id=Tokens.LifePassId,kicker="GAME PASS",title="Extra Life",art="HeartDisplay",accent="CD3E48",
			blurb="Come back once in every run, for good."})
	end
	if p:GetAttribute("EHPaidRandomRestricted")==false then
		for _,b in Boxes.Boxes do if b.Id=="Flame" and (b.ProductId or 0)>0 then
			table.insert(list,{kind="Box",boxId=b.Id,id=b.ProductId,kicker="MYSTERY CASE",title=b.Name,art=b.Model,box=true,accent=b.Accent,blurb=b.Blurb})
		end end
	end
	return #list>0 and list[math.random(#list)] or nil
end
-- (Nov 30, Ryan: "when you open other UI it gets a bit messy") is any other menu on screen? (the shop, the locker,
-- the gallery, the party/boarding screens...) - checked before it shows, and every moment while it is up
function Controller:_Busy()
	-- (Dec 3) in a lift crew (the boarding panel) counts as busy too
	if self._player:GetAttribute("EHPartyView")~=nil then return true end
	for _,g in self._gui:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled and g.Name~="OfferPopup" then
			if g.Name:find("Panel") then for _,f in g:GetChildren() do if f:IsA("GuiObject") and f.Visible then return true end end end
			for _,f in g:GetChildren() do
				if f:IsA("GuiObject") and f.Visible and (f.Name:find("Panel") or f.Name:find("Menu") or f.Name:find("Screen")) then return true end
			end
		end
	end
	return false
end
function Controller:_Show(o)
	local g=AuthoredGui.Get(self._gui,"OfferPopup")
	local card,dim=g:WaitForChild("Card"),g:WaitForChild("Dim")
	local accent=Color3.fromHex(o.accent)
	card.Kicker.Text=o.kicker;card.Kicker.TextColor3=accent;card.Title.Text=o.title;card.Blurb.Text=o.blurb
	card.Art.Glow.BackgroundColor3=accent
	local r=price(o.id,o.kind=="Pass" and Enum.InfoType.GamePass or Enum.InfoType.Product)
	card.Buy.Text=o.box and "SEE WHAT'S INSIDE" or (r and "\u{E002} "..r or "BUY")
	-- the art: the item rocking slowly in the viewport
	local art=card.Art.View;art:ClearAllChildren()
	local shop=game.ReplicatedStorage.Game:FindFirstChild("ShopArt")
	local src=shop and (o.box and shop.Boxes:FindFirstChild(o.art) or shop:FindFirstChild(o.art) or shop.Skins:FindFirstChild(o.art))
	local spin
	if src then
		local wm=Instance.new("WorldModel");wm.Parent=art
		local m=src:Clone();m.Parent=wm
		if m:IsA("Model") then
			local cf,size=m:GetBoundingBox()
			local cam=Instance.new("Camera");cam.FieldOfView=30;cam.Parent=art;art.CurrentCamera=cam
			local d=size.Magnitude*1.75
			local t0=os.clock()
			spin=RunService.RenderStepped:Connect(function()
				local a=math.sin((os.clock()-t0)*.7)*.45
				cam.CFrame=CFrame.lookAt(cf.Position+Vector3.new(math.sin(a)*d,size.Y*.3,math.cos(a)*d),cf.Position)
			end)
		end
	end
	-- fits the card to the screen (520 x 236 as designed)
	local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
	card.AutoScale.Scale=math.max(.4,math.min(Responsive.Global(vp),vp.Y*.72/236,vp.X*.9/520))
	card.GroupTransparency=1;dim.BackgroundTransparency=1
	g.Enabled=true
	local soft=TweenInfo.new(.28,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)
	TweenService:Create(card,soft,{GroupTransparency=0}):Play()
	TweenService:Create(dim,soft,{BackgroundTransparency=.5}):Play()
	local conns={}
	local closing=false
	local function close()
		if closing then return end
		closing=true
		for _,c in conns do c:Disconnect() end
		TweenService:Create(card,soft,{GroupTransparency=1}):Play()
		local tw=TweenService:Create(dim,soft,{BackgroundTransparency=1});tw:Play()
		tw.Completed:Wait();g.Enabled=false;if spin then spin:Disconnect() end;art:ClearAllChildren()
	end
	for _,b in {card.Later,card.Close} do table.insert(conns,b.Activated:Connect(close)) end
	-- another menu opens while the offer is up: the offer just steps aside (it never sits on top of a menu)
	table.insert(conns,RunService.Heartbeat:Connect(function()
		if not closing and self:_Busy() then task.spawn(close) end
	end))
	table.insert(conns,card.Buy.Activated:Connect(function()
		if o.box then
			task.spawn(close)
			self._shop:OpenBoxInfo(o.boxId)
		else
			pcall(function()Marketplace:PromptGamePassPurchase(self._player,o.id)end)
			task.delay(.2,close)
		end
	end))
end
function Controller:Start()
	task.spawn(function()
		-- (Dec 3) just back from a run (the Game place marks the trip with fromRun): give them a minute first - the
		-- first thing after dying should be the lobby, not a price
		local fromRun=false
		pcall(function() local d=game:GetService("TeleportService"):GetLocalPlayerTeleportData();fromRun=type(d)=="table" and d.fromRun==true end)
		task.wait(fromRun and 60 or OFFER_DELAY)
		if self._player.Parent~=Players then return end
		-- (R95) new players: no offers until they have played (DailyService counts the runs)
		if (self._player:GetAttribute("EHRuns") or 0)<Daily.OfferAfterRuns then return end
		local o=self:_Pick()
		if not o then return end
		-- wait until no menu is open; still in one after a minute: skip this visit
		for _=1,30 do if not self:_Busy() then break end task.wait(2) end
		if not self:_Busy() then self:_Show(o) end
	end)
	-- Studio only: StarterPlayer test hook, PlayerGui attribute OfferTest="VIP"|"Extra Life"|"Flame Case"
	if RunService:IsStudio() then
		self._scope:Add(self._gui:GetAttributeChangedSignal("OfferTest"):Connect(function()
			local want=self._gui:GetAttribute("OfferTest")
			if not want then return end
			for _=1,60 do local o=self:_Pick();if o and o.title==want then self:_Show(o);break end end
		end))
	end
end
function Controller:Destroy()if self._scope then self._scope:Destroy()end end
return table.freeze(Controller)
