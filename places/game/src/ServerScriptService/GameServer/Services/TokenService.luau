--!nonstrict
-- TOKENS (Spook Token, Extra Life Token): how many each player has. Same file in the Lobby and Game places.
-- Saved in its own DataStore (Config.TokenConfig.Store), key "U_<userId>" ->
--   {v=1, tokens={Scare=n,Life=n}, receipts={[purchaseId]=time}, vip=true once the VIP gift was given}
-- Replicated player attributes: one per token (TokenConfig Attr, e.g. EHScareTokens = 3) and EHTokensReady.
-- Network.Tokens (server -> client): ("Bought",tokenId,amount) after a purchase is delivered
--
-- Other services:
--   TokenService:Get(player,id)    -> how many they have
--   TokenService:Add(player,id,n)  -> gives n (saved straight away)
--   TokenService:Use(player,id)    -> true if they had one (it is taken and saved)
--   TokenService:AddOnce(player,id,n,key) -> gives n once per key (a Robux box prize), saved before it returns true
--
-- Buying (Lobby): each token is a Developer Product. CoinService owns MarketplaceService.ProcessReceipt and
-- hands these product ids to this service; every purchase id is remembered so one is never delivered twice.
-- Every save is an UpdateAsync that applies just the change, so two servers (or a failed load) can never
-- overwrite each other.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local Shared = game.ReplicatedStorage.Game.Shared
local Scope = require(Shared.Utilities.CleanupScope)
local Stores = require(Shared.Utilities.DataStores)
local Config = require(Shared.Config.TokenConfig)
local Service = {}
Service.__index = Service
local KEEP_RECEIPTS = 60
local byId = {}
for _, t in Config.Tokens do
	byId[t.Id] = t
end

local function clean(raw)
	local d = { v = 1, tokens = {}, receipts = {}, vip = false }
	if type(raw) == "table" then
		if type(raw.tokens) == "table" then
			for id in byId do
				local n = tonumber(raw.tokens[id])
				if n and n == n then
					d.tokens[id] = math.max(0, math.floor(n))
				end
			end
		end
		if type(raw.receipts) == "table" then
			for k, t in raw.receipts do
				if type(k) == "string" then
					d.receipts[k] = tonumber(t) or 0
				end
			end
		end
		d.vip = raw.vip == true
	end
	return d
end
-- (Dec 11, R47 shop) coin-box keys ("cbox...") keep their own short history, so they never push out a purchase id
local KEEP_CBOX_RECEIPTS = 20
local function trim(receipts)
	local bought, cbox = {}, {}
	for k, t in receipts do
		table.insert(string.sub(k, 1, 4) == "cbox" and cbox or bought, { k, t })
	end
	for _, e in { { bought, KEEP_RECEIPTS }, { cbox, KEEP_CBOX_RECEIPTS } } do
		local list, keep = e[1], e[2]
		if #list > keep then
			table.sort(list, function(a, b)
				return a[2] > b[2]
			end)
			for i = keep + 1, #list do
				receipts[list[i][1]] = nil
			end
		end
	end
end

function Service.new()
	-- CoinService routes Developer Product purchases (both places have it since R33); the file stays the same in both
	local deps = script.Parent:FindFirstChild("CoinService") and { "CoinService" } or {}
	-- (Dec 11, R47 shop) the Spook Token is spent in the Game place only. It used to be gated on "no CoinService",
	-- but the Game place got CoinService in R33, so the J / SPOOK button never reached a handler. ReviveService
	-- exists only in the Game place.
	local isGame = script.Parent:FindFirstChild("ReviveService") ~= nil
	return setmetatable({
		Name = "TokenService",
		Dependencies = deps,
		_data = {},
		_saving = {},
		_isGame = isGame,
		_granted = {}, -- [userId] = receipt grants written for them (a load that raced one reads again)
	}, Service)
end
function Service:Init(deps)
	self._coins = deps.CoinService
	self._scope = Scope.new()
	local ok, store = pcall(function()
		return Stores.Get(Config.Store)
	end)
	self._store = ok and store or nil
	local network = game.ReplicatedStorage.Game.Network
	local remote = network:FindFirstChild("Tokens")
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = "Tokens"
		remote.Parent = network
	end
	self._remote = remote
	if self._coins then
		for _, t in Config.Tokens do
			if (t.ProductId or 0) > 0 then
				self._coins:RegisterProduct(t.ProductId, function(info)
					return self:_Purchase(info, t)
				end)
			end
		end
	end
end

function Service:_Key(userId)
	return "U_" .. userId
end
function Service:Get(p, id)
	local d = self._data[p]
	return d and d.tokens[id] or 0
end
function Service:_Apply(p)
	local d = self._data[p]
	if not d or p.Parent ~= Players then
		return
	end
	for _, t in Config.Tokens do
		p:SetAttribute(t.Attr, d.tokens[t.Id] or 0)
	end
	p:SetAttribute("EHTokensReady", true)
end
-- change(record) is applied to the live copy straight away (so nothing can be used twice), then to the
-- saved record inside UpdateAsync
function Service:_Write(p, change)
	local d = self._data[p]
	if not d then
		return false
	end
	change(d)
	self:_Apply(p)
	if not self._store then
		return false
	end
	while self._saving[p] do
		task.wait()
	end
	if p.Parent ~= Players then
		return false
	end
	self._saving[p] = true
	local userId = p.UserId
	local ok, res = pcall(function()
		return self._store:UpdateAsync(self:_Key(userId), function(old)
			local m = clean(old)
			change(m)
			return m
		end)
	end)
	self._saving[p] = nil
	if ok then
		if self._data[p] and res then
			self._data[p] = clean(res)
			self:_Apply(p)
		end
	else
		warn("[ElevatorHorror] Token save failed: " .. tostring(res))
	end
	return ok
end
function Service:Add(p, id, n)
	n = math.floor(tonumber(n) or 0)
	if not byId[id] or n <= 0 or not self._data[p] then
		return false
	end
	local before = self._data[p]
	local ok = self:_Write(p, function(d)
		d.tokens[id] = (d.tokens[id] or 0) + n
	end)
	if not ok then
		-- (Dec 11, R47 shop) nothing was saved: take the n back off the live copy, so the player is never shown (or
		-- able to spend) a token that does not exist. Only if the live copy is still the one we added to.
		local d = self._data[p]
		if d and d == before then
			d.tokens[id] = math.max(0, (d.tokens[id] or 0) - n)
			self:_Apply(p)
		end
	end
	return ok
end
-- (Dec 4 c) take up to n away (admin /taketokens, /settokens in the Lobby); never below 0
function Service:Take(p, id, n)
	n = math.floor(tonumber(n) or 0)
	if not byId[id] or n <= 0 or not self._data[p] then
		return false
	end
	return self:_Write(p, function(d)
		d.tokens[id] = math.max(0, (d.tokens[id] or 0) - n)
	end)
end
-- true only when the SAVED balance had a token and the save went through. `spent` ends up describing the saved
-- record (UpdateAsync runs the change last), so a balance another server already spent grants nothing.
function Service:Use(p, id)
	if not byId[id] or self:Get(p, id) < 1 then
		return false
	end
	local spent = false
	local before = self._data[p]
	local ok = self:_Write(p, function(d)
		local n = d.tokens[id] or 0
		spent = n >= 1
		if spent then
			d.tokens[id] = n - 1
		end
	end)
	if not ok then
		-- nothing was saved: give the live copy its token back and grant nothing. Only if the live copy is still the
		-- one we took it from: a write queued ahead of this one replaces it with the saved record, which never lost it
		local d = self._data[p]
		if d and d == before then
			d.tokens[id] = (d.tokens[id] or 0) + 1
			self:_Apply(p)
		end
		return false, "SaveFailed"
	end
	return spent
end
-- (Dec 4) give back a token that was spent on something that then did not happen. Retries, and still works after
-- the player has left (straight onto the saved record by user id). Returns true once the token is saved.
function Service:Refund(p, id)
	if not byId[id] then
		return false
	end
	local userId = p.UserId
	for attempt = 1, 4 do
		if p.Parent == Players and self._data[p] then
			-- (a failed Add takes its +1 back off the live copy itself)
			if self:Add(p, id, 1) then
				return true
			end
		elseif self._store then
			local ok = pcall(function()
				self._store:UpdateAsync(self:_Key(userId), function(old)
					local m = clean(old)
					m.tokens[id] = (m.tokens[id] or 0) + 1
					return m
				end)
			end)
			if ok then
				return true
			end
		else
			return false
		end
		task.wait(attempt * 2)
	end
	warn("[ElevatorHorror] Token refund failed for " .. userId .. " (" .. id .. ")")
	return false
end

function Service:_Load(p)
	local raw, ok = nil, false
	if self._store then
		local fresh = Instance.new("DataStoreGetOptions")
		fresh.UseCache = false
		-- (Dec 11, R47 shop) a purchase delivered while this read was out would be missing from it (and the live copy
		-- did not exist yet to take it): read again until no grant landed in between
		for _ = 1, 4 do
			local seen = self._granted[p.UserId] or 0
			for attempt = 1, 3 do
				ok, raw = pcall(function()
					return self._store:GetAsync(self:_Key(p.UserId), fresh)
				end)
				if ok then
					break
				end
				task.wait(attempt)
			end
			if not ok or (self._granted[p.UserId] or 0) == seen then
				break
			end
		end
	end
	if p.Parent ~= Players then
		return
	end
	if not ok then
		warn("[ElevatorHorror] Tokens load failed for " .. p.UserId .. "; showing 0 this session")
	end
	-- (Dec 4) a balance that never loaded is not a confirmed zero: ReviveService never offers a purchase on it
	p:SetAttribute("EHTokensFailed", (not ok) or nil)
	self._data[p] = clean(ok and raw or nil)
	self:_Apply(p)
	-- VIP comes with a Spook Token: given once
	if not self._data[p].vip and (Config.VipPassId or 0) > 0 then
		for attempt = 1, 3 do
			local okPass, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(p.UserId, Config.VipPassId)
			end)
			if okPass then
				if owns and p.Parent == Players then
					self:_GiveVipGift(p)
				end
				break
			end
			task.wait(attempt * 2)
		end
	end
end
function Service:_GiveVipGift(p)
	if not self._data[p] or self._data[p].vip then
		return
	end
	self:_Write(p, function(d)
		if d.vip then
			return
		end
		d.vip = true
		for id, n in Config.VipGift do
			d.tokens[id] = (d.tokens[id] or 0) + n
		end
	end)
end
-- n tokens once per receipt key, by user id (the player may have left). Returns ok, fresh (false = given before).
function Service:_Grant(userId, id, n, key)
	if not self._store or not byId[id] then
		return false, false
	end
	local already = false
	-- one write at a time per player (shared with _Write), so whole-record snapshots land in order
	local here = Players:GetPlayerByUserId(userId)
	if here then
		while self._saving[here] do
			task.wait()
		end
		self._saving[here] = true
	end
	local ok, res = pcall(function()
		return self._store:UpdateAsync(self:_Key(userId), function(old)
			local d = clean(old)
			if d.receipts[key] then
				already = true
				return nil
			end
			d.tokens[id] = (d.tokens[id] or 0) + n
			d.receipts[key] = os.time()
			trim(d.receipts)
			return d
		end)
	end)
	if here and self._saving[here] then
		self._saving[here] = nil
	end
	if not ok then
		warn("[ElevatorHorror] Token delivery failed (will retry): " .. tostring(res))
		return false, false
	end
	self._granted[userId] = (self._granted[userId] or 0) + 1
	-- (only onto the player object this write waited behind: after a rejoin the new one loaded its own copy)
	local p = here
	if p and p.Parent == Players and not already and self._data[p] and res then
		self._data[p] = clean(res)
		self:_Apply(p)
	end
	return true, not already
end
-- (Dec 11, R47 shop) a token prize that must land exactly once (a Robux mystery box): true once saved
function Service:AddOnce(p, id, n, key)
	n = math.floor(tonumber(n) or 0)
	if n <= 0 or type(key) ~= "string" then
		return false
	end
	return (self:_Grant(p.UserId, id, n, key))
end
-- a Developer Product purchase (Lobby). Returns true once it's safely saved.
function Service:_Purchase(info, t)
	local ok, fresh = self:_Grant(info.PlayerId, t.Id, t.Amount or 1, tostring(info.PurchaseId))
	local p = ok and fresh and Players:GetPlayerByUserId(info.PlayerId)
	if p then
		self._remote:FireClient(p, "Bought", t.Id, t.Amount or 1)
	end
	return ok
end

function Service:Start()
	self._scope:Add(Players.PlayerAdded:Connect(function(p)
		self:_Load(p)
	end))
	self._scope:Add(Players.PlayerRemoving:Connect(function(p)
		task.delay(5, function()
			if p.Parent ~= Players then
				self._data[p] = nil
				self._saving[p] = nil
			end
		end)
	end))
	for _, p in Players:GetPlayers() do
		task.spawn(function()
			self:_Load(p)
		end)
	end
	-- buying VIP in game gives the token straight away
	self._scope:Add(MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p, passId, bought)
		if bought and passId == Config.VipPassId then
			task.spawn(function()
				self:_GiveVipGift(p)
			end)
		end
	end))
	-- (Nov 30) SPOOK TOKEN (Game place only): Network.Tokens:FireServer("Spook") spends one to
	-- give a random teammate who is out on the floor with you a short scare (SpookController). Nothing is spent if
	-- nobody can be spooked; at most one every 12 s.
	if self._isGame then
		local last = {}
		self._scope:Add(self._remote.OnServerEvent:Connect(function(p, action)
			if action ~= "Spook" then
				return
			end
			local now = os.clock()
			if last[p] and now - last[p] < 12 then
				return
			end
			if
				p:GetAttribute("EHContext") ~= "ActiveFloor"
				or p:GetAttribute("EHCinematic")
				or self:Get(p, "Scare") < 1
			then
				return
			end
			local pool = {}
			for _, o in Players:GetPlayers() do
				local h = o.Character and o.Character:FindFirstChildOfClass("Humanoid")
				if
					o ~= p
					and h
					and h.Health > 0
					and o:GetAttribute("EHContext") == "ActiveFloor"
					and not o:GetAttribute("EHCinematic")
				then
					table.insert(pool, o)
				end
			end
			if #pool == 0 then
				self._remote:FireClient(p, "SpookNone")
				return
			end
			last[p] = now
			local target = pool[math.random(#pool)]
			if not self:Use(p, "Scare") then
				return
			end
			-- (Dec 4) the save yields: check the teammate again, and give the token back if the scare cannot land
			local th = target.Parent == Players
				and target.Character
				and target.Character:FindFirstChildOfClass("Humanoid")
			if
				not (
					th
					and th.Health > 0
					and target:GetAttribute("EHContext") == "ActiveFloor"
					and not target:GetAttribute("EHCinematic")
				)
			then
				task.spawn(self.Refund, self, p, "Scare")
				self._remote:FireClient(p, "SpookNone")
				return
			end
			self._remote:FireClient(target, "Spooked", p.DisplayName)
			self._remote:FireClient(p, "SpookSent", target.DisplayName)
		end))
		self._scope:Add(Players.PlayerRemoving:Connect(function(p)
			last[p] = nil
		end))
	end
	-- Studio only: a test hook (ServerStorage.TokenDebug) - Invoke("Add",player,"Scare",n) / ("Use",player,"Life") / ("Buy",player,"Scare")
	if game:GetService("RunService"):IsStudio() then
		local fn = Instance.new("BindableFunction")
		fn.Name = "TokenDebug"
		fn.Parent = game:GetService("ServerStorage")
		fn.OnInvoke = function(action, p, id, n)
			if action == "Add" then
				return self:Add(p, id, n or 1)
			end
			if action == "Use" then
				return self:Use(p, id)
			end
			if action == "Get" then
				return self:Get(p, id)
			end
			if action == "Buy" then
				return self:_Purchase(
					{ PlayerId = p.UserId, PurchaseId = "studio-" .. os.clock(), ProductId = 0 },
					byId[id]
				)
			end
		end
		self._scope:Add(fn)
	end
end
function Service:Destroy()
	if self._scope then
		self._scope:Destroy()
	end
end
return table.freeze(Service)
