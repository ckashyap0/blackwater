--!nonstrict
-- Coins: balance, coin-pack purchases and earning. Same file in the Lobby and Game places.
-- Saved in its own DataStore (Config.CoinConfig.Store), key "U_<userId>" -> {v=1,coins=n,receipts={[purchaseId]=time}}.
--
-- Replicated player attributes:
--   EHCoins          current balance (what the shop header shows)
--   EHCoinsReady     true once loaded
--   EHCoinMultiplier 2 for 2x Coins owners, else 1
-- Network.Coins (server -> client): ("Bought",coins,packId) after a pack is delivered,
--                                  ("Earned",coins,reason) after Award
--
-- Other services:
--   CoinService:Award(player,amount,reason) -> coins given (x2 with the gamepass); for in-game rewards
--   CoinService:AwardOnce(player,amount,reason,key) -> pays once per key, written straight away; for floor pay
--   CoinService:Give(player,amount,reason) -> gives coins as they are (no x2); refunds
--   CoinService:GiveOnce(player,amount,reason,key) -> no x2, once per key, saved before it returns true (also after
--                                                     the player left); for paid prizes and refunds that must not be lost
--   CoinService:Spend(player,amount)        -> true if they could afford it (and it was taken)
--   CoinService:Get(player)                 -> balance
--   CoinService:RegisterProduct(productId,function(receiptInfo)->granted end) for other Developer Products
--
-- Saving is delta-based: earned/spent coins collect in a pending total that is merged into the saved
-- number with UpdateAsync (every SaveInterval seconds and when the player leaves), so a failed load or
-- two servers at once can never overwrite a balance. Purchases are written straight away, and every
-- purchase id is remembered so a pack is never delivered twice.
local Players=game:GetService("Players")
local MarketplaceService=game:GetService("MarketplaceService")
local Shared=game.ReplicatedStorage.Game.Shared
local Scope=require(Shared.Utilities.CleanupScope)
local Stores=require(Shared.Utilities.DataStores)
local Config=require(Shared.Config.CoinConfig)
local Service={};Service.__index=Service
local KEEP_RECEIPTS=60
local KEEP_RUN_RECEIPTS=30 -- ("run:" keys, so a long play streak never pushes out a purchase id)
-- Economy telemetry (Creator Hub > Analytics > Economy): every coin source and sink is logged AFTER it
-- has been applied, with the balance it left. Never blocks or fails the coin change itself.
local AnalyticsService=game:GetService("AnalyticsService")
local function logEconomy(p,flow,amount,balance,kind,sku)
	if amount<=0 or p.Parent~=Players then return end
	pcall(function()
		AnalyticsService:LogEconomyEvent(p,flow,"Coins",amount,balance,kind.Name,sku)
	end)
end
local T=Enum.AnalyticsEconomyTransactionType

local function clean(raw)
	local d={v=1,coins=0,receipts={}}
	if type(raw)=="table" then
		local c=tonumber(raw.coins);if c and c==c then d.coins=math.max(0,math.floor(c)) end
		if type(raw.receipts)=="table" then for k,t in raw.receipts do if type(k)=="string" then d.receipts[k]=tonumber(t) or 0 end end end
	end
	return d
end
local KEEP_CBOX_RECEIPTS=20 -- ("cbox" keys: coin-box prizes and refunds, so they never push out a purchase id either)
local function trim(receipts)
	local bought,runs,cbox={},{},{}
	for k,t in receipts do
		local list=string.sub(k,1,4)=="run:" and runs or string.sub(k,1,4)=="cbox" and cbox or bought
		table.insert(list,{k,t})
	end
	for _,e in {{bought,KEEP_RECEIPTS},{runs,KEEP_RUN_RECEIPTS},{cbox,KEEP_CBOX_RECEIPTS}} do
		local list,keep=e[1],e[2]
		if #list>keep then
			table.sort(list,function(a,b)return a[2]>b[2] end)
			for i=keep+1,#list do receipts[list[i][1]]=nil end
		end
	end
end

function Service.new()
	return setmetatable({Name="CoinService",Dependencies={},_base={},_pending={},_ready={},_mult={},_saving={},_products={},_unsaved={},_paid={},_granted={}},Service)
end
function Service:Init()
	self._scope=Scope.new()
	local ok,store=pcall(function()return Stores.Get(Config.Store)end)
	self._store=ok and store or nil
	local network=game.ReplicatedStorage.Game.Network
	local remote=network:FindFirstChild("Coins")
	if not remote then remote=Instance.new("RemoteEvent");remote.Name="Coins";remote.Parent=network end
	self._remote=remote
	-- coin packs
	for _,pack in Config.Packs do
		if (pack.ProductId or 0)>0 then
			self:RegisterProduct(pack.ProductId,function(info)return self:_GrantPack(info,pack) end)
		end
	end
end

-- ===== balance =====
function Service:_Key(userId)return "U_"..userId end
function Service:Get(p)return (self._base[p] or 0)+(self._pending[p] or 0)+(self._unsaved[p] or 0) end
function Service:_Apply(p)
	if p.Parent~=Players then return end
	p:SetAttribute("EHCoins",self:Get(p))
	p:SetAttribute("EHCoinMultiplier",self._mult[p] or 1)
	if self._ready[p] then p:SetAttribute("EHCoinsReady",true) end
end
function Service:_Load(p)
	local raw,ok=nil,false
	if self._store then
		local fresh=Instance.new("DataStoreGetOptions");fresh.UseCache=false
		-- (Dec 11, R47 shop) a purchase written while this read was out would be missing from it: read again
		for _=1,4 do
			local seen=self._granted[p.UserId] or 0
			for attempt=1,3 do
				ok,raw=pcall(function()return self._store:GetAsync(self:_Key(p.UserId),fresh)end)
				if ok then break end
				task.wait(attempt)
			end
			if not ok or (self._granted[p.UserId] or 0)==seen then break end
		end
	end
	if p.Parent~=Players then return end
	if not ok then warn("[ElevatorHorror] Coins load failed for "..p.UserId.."; earned coins are still kept and merged on save") end
	self._base[p]=clean(ok and raw or nil).coins
	self._ready[p]=true
	self:_Apply(p)
	-- 2x Coins gamepass
	task.spawn(function()
		for attempt=1,3 do
			local okPass,owns=pcall(function()return MarketplaceService:UserOwnsGamePassAsync(p.UserId,Config.TwoXPassId)end)
			if okPass then if owns then self._mult[p]=Config.EarnMultiplier;self:_Apply(p) end return end
			task.wait(attempt*2)
		end
	end)
end
-- (Dec 11, R47 shop) one write at a time per player for writes that replace _base with the saved number, so an
-- older answer can never land after a newer one. fn() returns ok,res; res (the saved record) updates _base.
function Service:_Locked(p,fn)
	local here=p.Parent==Players
	if here then while self._saving[p] do task.wait() end;self._saving[p]=true end
	local ok,res=fn()
	if here then self._saving[p]=nil end
	if ok then
		self._granted[p.UserId]=(self._granted[p.UserId] or 0)+1
		if self._base[p]~=nil and res then self._base[p]=clean(res).coins end
	end
	return ok,res
end
-- merge pending earned/spent coins into the saved balance
function Service:_Flush(p,userId)
	if not self._store then return false end
	userId=userId or p.UserId
	local delta=self._pending[p] or 0
	if delta==0 then return true end
	while self._saving[p] do task.wait() end
	delta=self._pending[p] or 0
	if delta==0 then return true end
	self._saving[p]=true
	local ok,res=pcall(function()
		return self._store:UpdateAsync(self:_Key(userId),function(old)
			local d=clean(old)
			d.coins=math.max(0,d.coins+delta)
			return d
		end)
	end)
	self._saving[p]=nil
	if ok then
		self._pending[p]=(self._pending[p] or 0)-delta
		if self._base[p]~=nil then self._base[p]=clean(res).coins end
		self:_Apply(p)
	else
		warn("[ElevatorHorror] Coins save failed: "..tostring(res))
	end
	return ok
end

-- coins earned in game; x2 for 2x Coins owners. Returns the amount actually given.
function Service:Award(p,amount,reason)
	amount=math.floor(tonumber(amount) or 0)
	if amount<=0 or p.Parent~=Players then return 0 end
	local given=amount*(self._mult[p] or 1)
	self._pending[p]=(self._pending[p] or 0)+given
	self:_Apply(p)
	logEconomy(p,Enum.AnalyticsEconomyFlowType.Source,given,self:Get(p),T.Gameplay,"Earn:"..tostring(reason or "Gameplay"))
	self._remote:FireClient(p,"Earned",given,reason)
	return given
end
-- floor pay: x2 for 2x Coins owners, and each key pays once however many times it is asked, across
-- servers and rejoins (the key is saved with the coins). Written straight away, so the Lobby shows the
-- new balance after the teleport. If the save fails the coins fall back to the normal pending merge.
function Service:AwardOnce(p,amount,reason,key)
	amount=math.floor(tonumber(amount) or 0)
	if amount<=0 or p.Parent~=Players or type(key)~="string" then return 0 end
	local paid=self._paid[p] or {};self._paid[p]=paid
	if paid[key] then return 0 end
	paid[key]=true
	local given=amount*(self._mult[p] or 1)
	self._unsaved[p]=(self._unsaved[p] or 0)+given
	self:_Apply(p)
	logEconomy(p,Enum.AnalyticsEconomyFlowType.Source,given,self:Get(p),T.Gameplay,"Earn:"..tostring(reason or "Gameplay"))
	self._remote:FireClient(p,"Earned",given,reason)
	local userId=p.UserId
	task.spawn(function()
		local ok,res=false,nil
		if self._store then
			for attempt=1,3 do
				-- (Dec 11, R47 shop) in turn with the player's other writes, so the saved number lands in order
				ok,res=self:_Locked(p,function()
					return pcall(function()
						return self._store:UpdateAsync(self:_Key(userId),function(old)
							local d=clean(old)
							if d.receipts[key] then return nil end
							d.coins+=given
							d.receipts[key]=os.time()
							trim(d.receipts)
							return d
						end)
					end)
				end)
				if ok then break end
				task.wait(attempt)
			end
		end
		self._unsaved[p]=math.max(0,(self._unsaved[p] or 0)-given)
		if not ok then
			warn("[ElevatorHorror] Floor pay save failed, merging later: "..tostring(res))
			self._pending[p]=(self._pending[p] or 0)+given
			if p.Parent~=Players then self:_Flush(p,userId) end
		end
		self:_Apply(p)
	end)
	return given
end
-- coins handed back (a duplicate from a mystery box): never doubled, saved soon after
function Service:Give(p,amount,reason)
	amount=math.floor(tonumber(amount) or 0)
	if amount<=0 or p.Parent~=Players then return 0 end
	self._pending[p]=(self._pending[p] or 0)+amount
	self:_Apply(p)
	logEconomy(p,Enum.AnalyticsEconomyFlowType.Source,amount,self:Get(p),T.Gameplay,"Give:"..tostring(reason or "Give"))
	self._remote:FireClient(p,"Earned",amount,reason)
	task.spawn(function()self:_Flush(p) end)
	return amount
end
-- (Dec 11, R47 shop) coins that must land exactly once (a Robux box prize, a refund): written straight away with the
-- key in the same UpdateAsync, by user id, so it works after the player has left. true = saved (or paid before).
function Service:GiveOnce(p,amount,reason,key)
	amount=math.floor(tonumber(amount) or 0)
	if amount<=0 or type(key)~="string" or not self._store then return false end
	local userId=p.UserId
	local already=false
	local ok,res=self:_Locked(p,function()
		return pcall(function()
			return self._store:UpdateAsync(self:_Key(userId),function(old)
				local d=clean(old)
				if d.receipts[key] then already=true;return nil end
				d.coins+=amount
				d.receipts[key]=os.time()
				trim(d.receipts)
				return d
			end)
		end)
	end)
	if not ok then warn("[ElevatorHorror] Coin give failed (will retry): "..tostring(res));return false end
	if not already and p.Parent==Players then
		self:_Apply(p)
		logEconomy(p,Enum.AnalyticsEconomyFlowType.Source,amount,self:Get(p),T.Gameplay,"Give:"..tostring(reason or "Give"))
		self._remote:FireClient(p,"Earned",amount,reason)
	end
	return true
end
-- take coins if the player can afford it
function Service:Spend(p,amount,sku)
	amount=math.floor(tonumber(amount) or 0)
	if amount<=0 or not self._ready[p] or self:Get(p)<amount then return false end
	self._pending[p]=(self._pending[p] or 0)-amount
	self:_Apply(p)
	logEconomy(p,Enum.AnalyticsEconomyFlowType.Sink,amount,self:Get(p),T.Shop,tostring(sku or "Spend"))
	task.spawn(function()self:_Flush(p) end)
	return true
end

-- ===== Developer Products =====
function Service:RegisterProduct(productId,handler)
	self._products[productId]=handler
end
function Service:_GrantPack(info,pack)
	if not self._store then return false end
	local key=tostring(info.PurchaseId)
	local already=false
	local function write()
		return pcall(function()
			return self._store:UpdateAsync(self:_Key(info.PlayerId),function(old)
				local d=clean(old)
				if d.receipts[key] then already=true;return nil end
				d.coins+=pack.Coins
				d.receipts[key]=os.time()
				trim(d.receipts)
				return d
			end)
		end)
	end
	local p=Players:GetPlayerByUserId(info.PlayerId)
	local ok,res
	if p then ok,res=self:_Locked(p,write) else ok,res=write() end
	if not ok then warn("[ElevatorHorror] Coin pack delivery failed (will retry): "..tostring(res));return false end
	if p and not already then
		self:_Apply(p)
		logEconomy(p,Enum.AnalyticsEconomyFlowType.Source,pack.Coins,self:Get(p),T.IAP,"Pack:"..tostring(pack.Id))
		self._remote:FireClient(p,"Bought",pack.Coins,pack.Id)
	end
	return true
end

function Service:Start()
	MarketplaceService.ProcessReceipt=function(info)
		local handler=self._products[info.ProductId]
		if not handler then return Enum.ProductPurchaseDecision.NotProcessedYet end
		local ok,granted=pcall(handler,info)
		if ok and granted then return Enum.ProductPurchaseDecision.PurchaseGranted end
		if not ok then warn("[ElevatorHorror] Purchase handler error: "..tostring(granted)) end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	self._scope:Add(function()MarketplaceService.ProcessReceipt=nil end)
	-- buying 2x Coins in game turns the multiplier on straight away
	self._scope:Add(MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p,passId,bought)
		if bought and passId==Config.TwoXPassId then self._mult[p]=Config.EarnMultiplier;self:_Apply(p) end
	end))
	self._scope:Add(Players.PlayerAdded:Connect(function(p)self:_Load(p)end))
	self._scope:Add(Players.PlayerRemoving:Connect(function(p)
		local userId=p.UserId
		task.spawn(function()
			local t=os.clock()
			while (self._unsaved[p] or 0)>0 and os.clock()-t<15 do task.wait(.2) end
			self:_Flush(p,userId)
			self._base[p]=nil;self._pending[p]=nil;self._ready[p]=nil;self._mult[p]=nil;self._unsaved[p]=nil;self._paid[p]=nil
		end)
	end))
	for _,p in Players:GetPlayers() do task.spawn(function()self:_Load(p)end) end
	-- Studio only: a test hook (ServerStorage.CoinDebug) - Invoke("Award",player,n) / ("Buy",player,packIndex)
	if game:GetService("RunService"):IsStudio() then
		local fn=Instance.new("BindableFunction");fn.Name="CoinDebug";fn.Parent=game:GetService("ServerStorage")
		fn.OnInvoke=function(action,p,n)
			if action=="Award" then return self:Award(p,n,"Debug") end
			if action=="Spend" then return self:Spend(p,n) end
			if action=="Flush" then return self:_Flush(p) end
			if action=="Buy" then
				local pack=Config.Packs[n]
				return self:_GrantPack({PlayerId=p.UserId,PurchaseId="studio-"..os.clock(),ProductId=pack.ProductId},pack)
			end
		end
		self._scope:Add(fn)
	end
	-- periodic save of earned coins
	local alive=true
	self._scope:Add(function()alive=false end)
	task.spawn(function()
		while alive do
			task.wait(Config.SaveInterval)
			for p,delta in self._pending do if delta~=0 then task.spawn(function()self:_Flush(p) end) end end
		end
	end)
end
function Service:Destroy()
	-- server closing: save whatever is still pending
	local waiting=0
	for p,delta in self._pending do
		if delta~=0 then
			waiting+=1
			task.spawn(function()pcall(function()self:_Flush(p,p.UserId) end);waiting-=1 end)
		end
	end
	local t=os.clock()
	while os.clock()-t<20 do
		local unsaved=0
		for _,n in self._unsaved do unsaved+=n end
		if waiting<=0 and unsaved<=0 then break end
		task.wait()
	end
	if self._scope then self._scope:Destroy() end
end
return table.freeze(Service)
