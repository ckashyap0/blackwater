--!nonstrict
-- Unlockable cosmetics (chat titles, flashlight skins, beam colours). Same file in the Lobby and Game places.
-- Saved in their own DataStore (Config.CosmeticsConfig.Store) so a found item follows the player between
-- places and rejoins. Every write is an UpdateAsync merge, so a failed load can never wipe a save.
-- Replicated player attributes (everyone can read them):
--   EHOwnedCosmetics   "Beam:Phantom,Flashlight:Phantom,Title:Secret"
--   EHTitle            "Secret" or ""   (chat tag)
--   EHFlashlightSkin   "Phantom" or ""  (held flashlight model)
--   EHFlashlightColor  "Phantom" or ""  (beam colour)
--   EHCosmeticsReady   true once loaded
-- Network.Cosmetics: client -> ("Equip",slot,id) / ("Buy",slot,id) / ("OpenBox",boxId)
--                   server -> ("BoxResult",boxId,slot,id,refundCoins,rarity) / ("BoxFailed",boxId,reason)
--                             slot "Token" = a token (TokenService), id = its TokenConfig Id
--                             slot "Coins" = a coin prize, id = its MysteryBoxConfig.CoinPrizes Id
--                   server -> ("Found",collectibleName) / ("Unlocked",passItemName)
--                             ("Bought",slot,id) / ("BuyFailed",slot,id,reason)  reason: "Funds" | "Owned" | "Unavailable"
-- Coin purchases (entries with a Price) need CoinService, which only the Lobby has: buying there unlocks
-- the item and equips it straight away; the Game place just reads what is equipped.
-- Lobby only: hold-E pickups in SecretRoom.Collectibles, placed at a random SecretRoom.HidingSpots part
-- each server, claimable once per player from inside the secret room.
local Players=game:GetService("Players")
local DataStoreService=game:GetService("DataStoreService")
local MarketplaceService=game:GetService("MarketplaceService")
-- Gamepasses (Config.GamePasses) unlock their items on every join and right after an in-game purchase.
local Shared=game.ReplicatedStorage.Game.Shared
local Scope=require(Shared.Utilities.CleanupScope)
local Config=require(Shared.Config.CosmeticsConfig)
-- mystery boxes (Lobby only: needs CoinService and Config.MysteryBoxConfig)
local BoxConfig=Shared.Config:FindFirstChild("MysteryBoxConfig") and require(Shared.Config.MysteryBoxConfig)
local Service={};Service.__index=Service
local ATTR={Title="EHTitle",Flashlight="EHFlashlightSkin",Beam="EHFlashlightColor"}

local function known(slot,id)
	if type(slot)~="string" or type(id)~="string" or not Config[slot] then return nil end
	for _,entry in Config[slot] do if entry.Id==id then return entry end end
	return nil
end
-- leaderboard titles are owned while you hold a place on that board (EHDonorRank / EHCoinRank)
local RANK_ATTR={Donor="EHDonorRank",Coin="EHCoinRank"}
local function rankLabel(p,e)
	local r=p:GetAttribute(RANK_ATTR[e.Leaderboard] or "")
	if type(r)~="number" then return nil end
	return (r<=10 and ("#"..r) or "TOP 100").." "..(e.Leaderboard=="Donor" and "DONOR" or "COINS")
end
local function rename(key)return Config.Renamed[key] or key end
local function clean(raw)
	local data={owned={},equipped={}}
	if type(raw)=="table" then
		if type(raw.owned)=="table" then
			for key,flag in raw.owned do
				key=rename(tostring(key))
				local slot,id=key:match("^(%w+):(%w+)$")
				if flag==true and known(slot,id) then data.owned[key]=true end
			end
			-- a collectible unlocks its items together: owning any part of one (e.g. a save from before the
			-- Phantom Flashlight also gave a beam colour) means owning all of it
			for _,spec in Config.Collectibles do
				local any=false
				for _,g in spec.Grants do if data.owned[g[1]..":"..g[2]] then any=true end end
				if any then for _,g in spec.Grants do data.owned[g[1]..":"..g[2]]=true end end
			end
		end
		if type(raw.equipped)=="table" then
			for _,slot in Config.Slots do
				local id=raw.equipped[slot]
				if type(id)=="string" then
					id=(rename(slot..":"..id)):match(":(%w+)$")
					-- (leaderboard titles are never in the saved owned list - they are owned while you hold a rank -
					-- so an equipped one is kept here; RefreshRanks takes it off if the rank is gone)
					local ke=known(slot,id)
					if id~="Default" and (data.owned[slot..":"..id] or (ke and ke.Leaderboard)) then data.equipped[slot]=id end
				end
			end
		end
		-- saves from before beam colours were their own slot: the Phantom Flashlight brought its purple beam with it
		if (tonumber(raw.v) or 0)<3 and data.equipped.Flashlight=="Phantom" and not data.equipped.Beam and data.owned["Beam:Phantom"] then
			data.equipped.Beam="Phantom"
		end
	end
	return data
end

function Service.new()
	-- CoinService is only a dependency where it exists (the Lobby), so this file stays the same in both places
	local deps=script.Parent:FindFirstChild("CoinService") and {"EnvironmentService","CoinService"} or {"EnvironmentService"}
	-- tokens can come out of a mystery box (TokenService is registered before this service)
	if script.Parent:FindFirstChild("TokenService") then table.insert(deps,"TokenService") end
	return setmetatable({Name="CosmeticService",Dependencies=deps,_data={},_last={},_saving={}},Service)
end
function Service:Init(deps)
	self._env=deps.EnvironmentService
	self._coins=deps.CoinService
	self._tokens=deps.TokenService
	self._scope=Scope.new()
	local ok,store=pcall(function()return require(Shared.Utilities.DataStores).Get(Config.Store)end)
	self._store=ok and store or nil
	local network=game.ReplicatedStorage.Game.Network
	local remote=network:FindFirstChild("Cosmetics")
	if not remote then remote=Instance.new("RemoteEvent");remote.Name="Cosmetics";remote.Parent=network end
	self._remote=remote
	-- the Robux mystery box is a Developer Product; CoinService owns ProcessReceipt and routes it here
	-- (Dec 11, R47 shop) a Robux box is granted only once its prize is SAVED, and one purchase id gives one prize
	-- across servers and retries: the roll is saved first under "Roll_box:<purchaseId>" in this store (a retry, here or
	-- on another server, finds it and delivers that same prize), then delivered with the purchase id as the receipt key
	-- in the coin / token record, so coins and tokens land once. Items are owned-or-not, so they land once anyway.
	self._boxBusy={}
	self._degraded={} -- (R49) [player]=true while their cosmetics could not be read: no purchases until a reload works
	if BoxConfig and self._coins then
		for _,box in BoxConfig.Boxes do
			if (box.ProductId or 0)>0 then
				self._coins:RegisterProduct(box.ProductId,function(info)
					local p=Players:GetPlayerByUserId(info.PlayerId)
					if not p then return false end
					-- (a receipt can arrive while the cosmetics are still loading after a join)
					local t0=os.clock()
					while p.Parent==Players and not self._data[p] and os.clock()-t0<10 do task.wait(.25) end
					if not self._data[p] or not self._store or self._degraded[p] then return false end
					local key="box:"..tostring(info.PurchaseId)
					-- one box receipt at a time per player: two paid boxes rolled side by side could both pick the same
					-- unowned item (each sees it unowned) and pay for one item twice
					if self._boxBusy[key] then return false end
					self._boxBusy[key]=true
					while self._boxBusy[p] do task.wait() end
					self._boxBusy[p]=true
					local okR,r=pcall(self._BoxReceipt,self,p,box,key)
					self._boxBusy[p]=nil
					self._boxBusy[key]=nil
					if not okR then warn("[ElevatorHorror] Box delivery error: "..tostring(r));return false end
					if not r then return false end -- (Roblox retries the receipt)
					if p.Parent==Players then self._remote:FireClient(p,"BoxResult",box.Id,r.slot,r.id,r.refund,r.tier) end
					return true
				end)
			end
		end
	end
end

-- ===== data =====
function Service:_Key(p)return "U_"..p.UserId end
function Service:_Apply(p)
	local d=self._data[p];if not d or p.Parent~=Players then return end
	local list={}
	for key in d.owned do table.insert(list,key) end
	for _,e in Config.Title do if e.Leaderboard and rankLabel(p,e) then table.insert(list,"Title:"..e.Id) end end
	table.sort(list)
	p:SetAttribute("EHOwnedCosmetics",table.concat(list,","))
	for slot,attr in ATTR do p:SetAttribute(attr,d.equipped[slot] or "") end
	p:SetAttribute("EHCosmeticsReady",true)
	self:_Tag(p)
end
-- name tags are Roblox's own (smooth, and never shown to the player themselves - only to everyone else).
-- An equipped title floats just above that name, in its own colour and without brackets: a small
-- BillboardGui on the Head (the same part Roblox's name rides on, so the two move together), drawn a
-- fixed number of pixels higher so it never slides into the name at any distance, and hidden from
-- the player themselves.
local TAG_FONT=Font.new("rbxasset://fonts/families/GothamSSm.json",Enum.FontWeight.Heavy)
function Service:_Tag(p)
	local char=p.Character
	local hum=char and char:FindFirstChildOfClass("Humanoid")
	local head=char and char:FindFirstChild("Head")
	if not hum or not head then return end
	hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.Viewer
	hum.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.NameOcclusion=Enum.NameOcclusion.OccludeAll
	hum.DisplayName=p.DisplayName
	local d=self._data[p]
	local e=d and d.equipped.Title and known("Title",d.equipped.Title)
	local g=head:FindFirstChild("EHTitleTag")
	local label=e and e.Label
	if e and e.Leaderboard then label=rankLabel(p,e) end
	if not e or not e.Color or not label then if g then g:Destroy() end return end
	if not g then
		g=Instance.new("BillboardGui");g.Name="EHTitleTag"
		local l=Instance.new("TextLabel");l.Name="Label";l.Parent=g
	end
	g.Size=UDim2.fromOffset(220,64);g.StudsOffset=Vector3.new(0,head.Size.Y/2+1.65,0);g.MaxDistance=60;g.LightInfluence=0
	g.AlwaysOnTop=false;g.Adornee=head;g.PlayerToHideFrom=p;g.ResetOnSpawn=false
	local l=g.Label
	l.BackgroundTransparency=1;l.AnchorPoint=Vector2.new(.5,0);l.Position=UDim2.new(.5,0,0,0);l.Size=UDim2.new(1,0,0,18)
	l.FontFace=TAG_FONT;l.TextSize=15;l.Text=label;l.TextColor3=Color3.fromHex(e.Color)
	l.TextStrokeColor3=Color3.new(0,0,0);l.TextStrokeTransparency=.35
	g.Parent=head
end
function Service:_Load(p)
	local raw,ok=nil,false
	if self._store then
		local fresh=Instance.new("DataStoreGetOptions");fresh.UseCache=false -- never trust a cached copy across places
		for attempt=1,3 do
			ok,raw=pcall(function()return self._store:GetAsync(self:_Key(p),fresh)end)
			if ok then break end
			task.wait(attempt)
		end
	end
	if p.Parent~=Players then return end
	if not ok then
		warn("[ElevatorHorror] Cosmetics load failed for "..p.UserId.."; using an empty set and retrying")
		-- (R49, Codex audit) an empty set must not pass for the real one: owned items would roll as new and be bought
		-- again. Purchases and box receipts wait (receipts are retried by Roblox) until a read works.
		self._degraded[p]=true
		if self._store then task.spawn(function()
			for _=1,30 do
				task.wait(10)
				if p.Parent~=Players then return end
				local okR,again=pcall(function()local o=Instance.new("DataStoreGetOptions");o.UseCache=false;return self._store:GetAsync(self:_Key(p),o)end)
				if okR then
					if p.Parent~=Players then return end
					-- ownership only grows: keep anything granted while this read was in flight (Codex R49 review)
					local live=self._data[p];local d=clean(again)
					if live then for k in live.owned do d.owned[k]=true end end
					self._data[p]=d;self._degraded[p]=nil;self:_Apply(p);return
				end
			end
		end) end
	end
	self._data[p]=clean(ok and raw or nil)
	self:_Apply(p)
	self:_CheckPasses(p)
	self:_CheckGroups(p) -- (Nov 13) the group flashlight + title
	-- paid random items (mystery boxes - bought with Robux, or with coins that can be bought with Robux)
	-- are not allowed for every player: PolicyService says who. Restricted players can still buy every
	-- cosmetic directly in the shop; only the box purchase path is closed for them.
	task.spawn(function()
		local okP,info=pcall(function()return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(p)end)
		-- (Dec 11, R47 shop) a failed lookup stays unknown (nil), which the box checks treat as restricted
		if p.Parent==Players and okP and type(info)=="table" then p:SetAttribute("EHPaidRandomRestricted",info.ArePaidRandomItemsRestricted==true) end
	end)
end
-- merge a change into the saved record and the live copy; returns true when the save went through
function Service:_Write(p,change)
	local d=self._data[p];if not d then return false end
	change(d)
	self:_Apply(p)
	if not self._store then return false end
	-- one save at a time per player, so quick equips can't overtake each other
	while self._saving[p] do task.wait() end
	if p.Parent~=Players then return false end
	self._saving[p]=true
	local ok,result=pcall(function()
		return self._store:UpdateAsync(self:_Key(p),function(old)
			local merged=clean(old)
			for key in d.owned do merged.owned[key]=true end
			change(merged)
			return {v=3,owned=merged.owned,equipped=merged.equipped}
		end)
	end)
	self._saving[p]=nil
	if ok and p.Parent==Players then
		self._data[p]=clean(result)
		self:_Apply(p)
	elseif not ok then
		warn("[ElevatorHorror] Cosmetics save failed: "..tostring(result))
	end
	return ok
end
Service.RankLabel=rankLabel
function Service:Owns(p,slot,id)
	if id=="Default" then return true end
	local le=known(slot,id)
	if le and le.Leaderboard then return rankLabel(p,le)~=nil end
	local d=self._data[p];return d~=nil and d.owned[slot..":"..id]==true
end
-- grants = {{slot,id},...}; returns true if anything new was unlocked
function Service:Grant(p,grants)
	local fresh={}
	for _,g in grants do if known(g[1],g[2]) and not self:Owns(p,g[1],g[2]) then table.insert(fresh,g[1]..":"..g[2]) end end
	if #fresh==0 then return false end
	self:_Write(p,function(d)for _,key in fresh do d.owned[key]=true end end)
	return true
end
-- a rank went up, down or away: unequip a leaderboard title you no longer hold, refresh the tag
function Service:RefreshRanks(p)
	local d=self._data[p];if not d then return end
	local t=d.equipped.Title;local e=t and known("Title",t)
	if e and e.Leaderboard and not rankLabel(p,e) then self:_Write(p,function(x)x.equipped.Title=nil end) end
	self:_Apply(p)
end
function Service:Equip(p,slot,id)
	if not known(slot,id) or not self:Owns(p,slot,id) then return false end
	self:_Write(p,function(d)d.equipped[slot]=(id~="Default") and id or nil end)
	return true
end
-- coin-shop purchase: takes the price, unlocks the item and equips it. Returns ok, reason.
function Service:Buy(p,slot,id)
	local e=known(slot,id)
	if not e or type(e.Price)~="number" or e.Pass or not self._coins or not self._data[p] or self._degraded[p] then return false,"Unavailable" end
	if self:Owns(p,slot,id) then return false,"Owned" end
	if not self._coins:Spend(p,e.Price,"Cosmetic:"..slot..":"..id) then return false,"Funds" end
	-- ownership lands in the live copy before anything yields, so a double click can't pay twice
	self:Grant(p,{{slot,id}})
	self:Equip(p,slot,id)
	return true
end

-- ===== mystery boxes =====
-- everything a box can give, grouped by rarity: only the box exclusives (Box = true - flashlights and
-- colours never sold in the shop; a "Jackpot" item is only ever won by its jackpot roll) and the tokens
-- (Nov 13) one prize pool per case: the shared box pool plus that case's own exclusives (Box = its Id), or
-- ONLY its exclusives (+ Extra) for an Only case like the Flame Case. Matches MysteryBoxConfig.Contents.
local function boxPool(box)
	local pool={}
	local function add(r,item)pool[r]=pool[r] or {};table.insert(pool[r],item) end
	for _,slot in {"Flashlight","Beam","Title"} do
		for _,e in Config[slot] do
			if (e.Box==true and not box.Only) or e.Box==box.Id then add(BoxConfig.Rarity(slot,e),{slot=slot,e=e}) end
		end
	end
	for _,x in box.Extra or {} do
		local list=Config[x[1]] or {}
		for _,e in list do if e.Id==x[2] then add(x[3],{slot=x[1],e=e}) end end
	end
	local tok,coin={},{}
	for _,id in box.Tokens or {} do tok[id]=true end
	for _,id in box.CoinIds or {} do coin[id]=true end
	for _,t in BoxConfig.Tokens or {} do if (not box.Only) or tok[t.Id] then add(t.Rarity,{slot="Token",e={Id=t.Id}}) end end
	for _,c in BoxConfig.CoinPrizes or {} do if (not box.Only and not box.CoinIds) or coin[c.Id] then add(c.Rarity,{slot="Coins",e=c}) end end
	return pool
end
-- roll a box: the jackpot first (if the box has one), then a rarity by the box's odds and any item of that
-- rarity. A new item is unlocked; one they already own pays back part of its coin value instead; a token
-- is simply added to the ones they have. force = {slot,id} (Studio testing only) skips the rolls.
-- (Dec 11, R47 shop) _Roll only picks (nothing is given); _Deliver gives a roll, keyed so a repeat gives nothing more.
function Service:_Roll(p,box,force)
	self._pools=self._pools or {}
	local id=box.Id
	if not self._pools[id] then self._pools[id]=boxPool(box) end
	self._pool=self._pools[id]
	self._rng=self._rng or Random.new()
	local pick,tier
	if force then
		local e=force[1]=="Token" and {Id=force[2]} or force[1]=="Coins" and BoxConfig.CoinPrize(force[2]) or known(force[1],force[2])
		if e then pick={slot=force[1],e=e} end
	end
	local jp=box.Jackpot
	if not pick and jp and self._rng:NextNumber()*100<(jp.Chance or 0) then
		local e=known(jp.Slot,jp.Id)
		if e then pick={slot=jp.Slot,e=e} end
	end
	if not pick then
		local total=0
		for r,w in box.Odds do if self._pool[r] then total+=w end end
		local roll=self._rng:NextNumber()*total
		for _,r in BoxConfig.Order do
			local w=box.Odds[r]
			if w and self._pool[r] then tier=r;roll-=w;if roll<=0 then break end end
		end
		local list=self._pool[tier]
		pick=list[self._rng:NextInteger(1,#list)]
	end
	if pick.slot=="Coins" then
		return {slot="Coins",id=pick.e.Id,refund=0,tier=pick.e.Rarity,amount=pick.e.Amount}
	end
	if pick.slot=="Token" then
		for _,t in BoxConfig.Tokens or {} do if t.Id==pick.e.Id then tier=t.Rarity end end
		return {slot="Token",id=pick.e.Id,refund=0,tier=tier}
	end
	tier=BoxConfig.Rarity(pick.slot,pick.e)
	for _,x in box.Extra or {} do if x[1]==pick.slot and x[2]==pick.e.Id then tier=x[3] end end
	local refund=0
	if self:Owns(p,pick.slot,pick.e.Id) then refund=math.floor((pick.e.Price or pick.e.Value or 0)*BoxConfig.Refund) end
	return {slot=pick.slot,id=pick.e.Id,refund=refund,tier=tier}
end
-- gives a roll; key = the receipt key for coins and tokens. true once it is saved.
function Service:_Deliver(p,r,key)
	if r.slot=="Coins" then return self._coins~=nil and self._coins:GiveOnce(p,r.amount,"Box",key) end
	if r.slot=="Token" then return self._tokens~=nil and self._tokens:AddOnce(p,r.id,1,key) end
	if (r.refund or 0)>0 then return self._coins~=nil and self._coins:GiveOnce(p,r.refund,"Box",key) end
	if not known(r.slot,r.id) then return false end
	-- (marked owned in the live copy at once; a failed save stays there and rides along with the next cosmetics write,
	-- and a retry of the same roll writes it again)
	local owned=r.slot..":"..r.id
	return self:_Write(p,function(d)d.owned[owned]=true end)
end
-- roll + give in one go (coin boxes, Studio BoxDebug). The result's `saved` says whether the prize was written.
function Service:_OpenBox(p,box,force)
	local r=self:_Roll(p,box,force)
	r.saved=self:_Deliver(p,r,"cbox:"..game:GetService("HttpService"):GenerateGUID(false))==true
	return r
end
-- a Robux box receipt: the saved roll for this purchase (made now if there is none), then delivered. nil = retry later.
function Service:_BoxReceipt(p,box,key)
	local fresh=self:_Roll(p,box)
	local roll
	local ok,err=pcall(function()
		self._store:UpdateAsync("Roll_"..key,function(old)
			if type(old)=="table" and type(old.slot)=="string" and type(old.id)=="string" then roll=old;return nil end
			roll={slot=fresh.slot,id=fresh.id,refund=fresh.refund,tier=fresh.tier,amount=fresh.amount}
			return roll
		end)
	end)
	if not ok or not roll then warn("[ElevatorHorror] Box roll save failed (will retry): "..tostring(err));return nil end
	if not self:_Deliver(p,roll,key) then return nil end
	return roll
end
-- a coin box from the shop. Returns the result, or nil + "Funds" | "Unavailable".
function Service:BuyBox(p,boxId)
	if not BoxConfig or not self._coins or not self._data[p] or self._degraded[p] then return nil,"Unavailable" end
	local box
	for _,b in BoxConfig.Boxes do if b.Id==boxId then box=b end end
	if not box or type(box.Coins)~="number" then return nil,"Unavailable" end
	if p:GetAttribute("EHPaidRandomRestricted")~=false then return nil,"Restricted" end -- (unknown yet counts as restricted)
	-- (R49, Codex audit) the same per-player lock as the Robux box receipts, so a coin box and a Robux box can't both
	-- roll the same unowned item. Taken before the coins are spent, so a player who left while waiting pays nothing.
	-- An error counts as not saved, which refunds the coins below.
	local t0=os.clock()
	while self._boxBusy[p] do
		if p.Parent~=Players or os.clock()-t0>15 then return nil,"Unavailable" end
		task.wait()
	end
	if p.Parent~=Players or not self._data[p] then return nil,"Unavailable" end
	self._boxBusy[p]=true
	if not self._coins:Spend(p,box.Coins,"Box:"..tostring(box.Id)) then self._boxBusy[p]=nil;return nil,"Funds" end
	local okO,r=pcall(self._OpenBox,self,p,box)
	self._boxBusy[p]=nil
	if not okO then warn("[ElevatorHorror] Coin box error: "..tostring(r));r={slot="Coins",saved=false} end
	-- an item that could not be saved for a player who has gone is lost with the live copy: refund it too
	if not r.saved and p.Parent~=Players then r.slot="Coins" end
	-- (Dec 11, R47 shop) coins or a token that could not be saved are not a prize: the box's coins go back, saved by
	-- user id (also after the player left). An item stays owned in the live copy (see _Deliver).
	if (r.slot=="Token" or r.slot=="Coins" or (r.refund or 0)>0) and not r.saved then
		local userId=p.UserId
		local key="cboxrefund:"..game:GetService("HttpService"):GenerateGUID(false)
		task.spawn(function()
			for attempt=1,4 do
				if self._coins:GiveOnce(p,box.Coins,"BoxRefund",key) then return end
				task.wait(attempt*2)
			end
			warn("[ElevatorHorror] Coin box refund failed for "..userId)
		end)
		return nil,"Unavailable"
	end
	return r
end

-- ===== gamepasses =====
-- (Nov 13) group rewards (Config.Groups): members get the items on every join
function Service:_CheckGroups(p)
	for _,spec in Config.Groups or {} do
		task.spawn(function()
			for attempt=1,3 do
				local ok,isIn=pcall(function()return p:IsInGroup(spec.GroupId)end)
				if ok then
					if isIn and p.Parent==Players then self:Grant(p,spec.Grants) end
					return
				end
				task.wait(attempt*2)
			end
		end)
	end
end
-- a player who joins the group while in the lobby (GroupController tells us) gets the items straight away;
-- membership is re-read fresh from GroupService so it can't be faked from the client
function Service:_GroupJoined(p)
	if os.clock()-((self._groupAsk or {})[p] or 0)<5 then return end
	self._groupAsk=self._groupAsk or setmetatable({},{__mode="k"});self._groupAsk[p]=os.clock()
	local ok,groups=pcall(function()return game:GetService("GroupService"):GetGroupsAsync(p.UserId)end)
	if not ok or type(groups)~="table" then return end
	for _,spec in Config.Groups or {} do
		for _,g in groups do if g.Id==spec.GroupId and p.Parent==Players then self:Grant(p,spec.Grants) end end
	end
end
function Service:_CheckPasses(p)
	for _,spec in Config.GamePasses do
		task.spawn(function()
			for attempt=1,3 do
				local ok,owns=pcall(function()return MarketplaceService:UserOwnsGamePassAsync(p.UserId,spec.Id)end)
				if ok then
					if owns and p.Parent==Players then self:Grant(p,spec.Grants) end
					return
				end
				task.wait(attempt*2)
			end
		end)
	end
end

-- ===== lobby pickups =====
function Service:_InRoom(p,room)
	local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	local bounds=room:FindFirstChild("Bounds")
	if not root or not bounds then return false end
	local o=bounds.CFrame:PointToObjectSpace(root.Position);local h=bounds.Size/2
	return math.abs(o.X)<=h.X and math.abs(o.Y)<=h.Y and math.abs(o.Z)<=h.Z
end
function Service:_OwnsAll(p,spec)
	for _,g in spec.Grants do if not self:Owns(p,g[1],g[2]) then return false end end
	return true
end
function Service:_SetupPickups()
	local room=self._env.Model:FindFirstChild("SecretRoom")
	local items=room and room:FindFirstChild("Collectibles")
	if not items then return end
	local spots=room:FindFirstChild("HidingSpots")
	local rng=Random.new()
	for _,item in items:GetChildren() do
		local spec=Config.Collectibles[item.Name]
		if spec and item:IsA("Model") and item.PrimaryPart then
			-- a different hiding place every server keeps it a hunt
			local options={}
			if spots then for _,s in spots:GetChildren() do if s:GetAttribute("For")==item.Name then table.insert(options,s) end end end
			local forced=room:GetAttribute("ForceSpot_"..item.Name) -- Studio testing: pin a spot by name
			if forced then for _,s in options do if s.Name==forced then options={s} break end end end
			if #options>0 then
				local pick=options[rng:NextInteger(1,#options)]
				item:PivotTo(pick.CFrame)
				item:SetAttribute("Spot",pick.Name)
			end
			-- the prompt hangs a little above the item so it can be seen over drawer fronts and shelf lips,
			-- but it still needs line of sight: you have to actually find it
			local point=Instance.new("Attachment");point.Name="PromptPoint";point.Parent=item.PrimaryPart
			point.WorldPosition=item.PrimaryPart.Position+Vector3.new(0,item:GetAttribute("PromptLift") or 1.1,0)
			local pp=Instance.new("ProximityPrompt")
			pp.Name="TakePrompt";pp.ActionText="Take";pp.ObjectText="???";pp.HoldDuration=.8
			pp.MaxActivationDistance=5;pp.RequiresLineOfSight=true;pp.KeyboardKeyCode=Enum.KeyCode.E
			pp.Parent=point
			self._scope:Add(pp.Triggered:Connect(function(p)
				if self:_OwnsAll(p,spec) or not self:_InRoom(p,room) then return end
				local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if not root or (root.Position-item.PrimaryPart.Position).Magnitude>Config.ClaimDistance then return end
				if self:Grant(p,spec.Grants) then self._remote:FireClient(p,"Found",item.Name) end
			end))
		end
	end
end

function Service:Start()
	do local gp=game.ReplicatedStorage.Game:WaitForChild("Network"):FindFirstChild("GroupPrompt")
		if gp and gp:IsA("RemoteEvent") then self._scope:Add(gp.OnServerEvent:Connect(function(p,what)if what=="Joined" then task.spawn(function()self:_GroupJoined(p)end) end end)) end end
	self._scope:Add(self._remote.OnServerEvent:Connect(function(p,action,slot,id)
		if os.clock()-(self._last[p] or 0)<.25 then return end
		self._last[p]=os.clock()
		if action=="Equip" then self:Equip(p,slot,id)
		elseif action=="OpenBox" then
			local r,reason=self:BuyBox(p,slot)
			if p.Parent==Players then
				if r then self._remote:FireClient(p,"BoxResult",slot,r.slot,r.id,r.refund,r.tier)
				else self._remote:FireClient(p,"BoxFailed",slot,reason) end
			end
		elseif action=="Buy" then
			local ok,reason=self:Buy(p,slot,id)
			if p.Parent==Players then
				if ok then self._remote:FireClient(p,"Bought",slot,id) else self._remote:FireClient(p,"BuyFailed",slot,id,reason) end
			end
		end
	end))
	self._scope:Add(MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p,passId,purchased)
		if not purchased then return end
		for _,spec in Config.GamePasses do
			if spec.Id==passId and self:Grant(p,spec.Grants) then self._remote:FireClient(p,"Unlocked",spec.Name) end
		end
	end))
	local function watch(p)
		self._scope:Add(p.CharacterAdded:Connect(function(char)
			char:WaitForChild("Head",10);char:WaitForChild("HumanoidRootPart",10)
			-- (once the body is in the world and its joints have placed the head, so its height is right)
			if not char:IsDescendantOf(workspace) then char.AncestryChanged:Wait() end
			task.wait(.25)
			if p.Parent==Players and p.Character==char then self:_Tag(p) end
		end))
	end
	for _,p in Players:GetPlayers() do watch(p) end
	self._scope:Add(Players.PlayerAdded:Connect(function(p)watch(p);self:_Load(p)end))
	self._scope:Add(Players.PlayerRemoving:Connect(function(p)self._data[p]=nil;self._last[p]=nil;self._saving[p]=nil;self._degraded[p]=nil end))
	for _,p in Players:GetPlayers() do task.spawn(function()self:_Load(p)end) end
	if self._env.Role=="Lobby" then self:_SetupPickups() end
	-- Studio only: ServerStorage.BoxDebug:Invoke(player,boxId,slot?,id?) opens a box for free (slot/id force
	-- the prize, e.g. "Flashlight","Supernova" or "Token","Life") and plays the reveal
	if BoxConfig and game:GetService("RunService"):IsStudio() then
		local fn=Instance.new("BindableFunction");fn.Name="BoxDebug";fn.Parent=game:GetService("ServerStorage")
		fn.OnInvoke=function(p,boxId,slot,id)
			local box;for _,b in BoxConfig.Boxes do if b.Id==boxId then box=b end end
			if not box or not self._data[p] then return nil end
			local r=self:_OpenBox(p,box,slot and {slot,id} or nil)
			self._remote:FireClient(p,"BoxResult",box.Id,r.slot,r.id,r.refund,r.tier)
			return r.slot..":"..r.id.." "..tostring(r.tier).." refund "..r.refund
		end
		self._scope:Add(fn)
	end
end
function Service:Destroy()if self._scope then self._scope:Destroy()end end
return table.freeze(Service)
