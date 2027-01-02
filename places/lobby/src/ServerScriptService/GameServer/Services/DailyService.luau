--!strict
-- DAILY REWARDS (R95, lobby only). Rewards are in Config.DailyConfig; the look is StarterGui.ShopControls.DailyPanel.
-- Saved in its own DataStore, key "U_<userId>" -> {v=1, count=claims ever, last=time of the last claim,
--   runs=times back from a run, owed={["<n>"]=true}}
-- Replicated player attributes: EHDailyCount, EHDailyLast, EHRuns, EHDailyReady (true once loaded).
-- Network.Daily: client -> ("Claim")   server -> ("Claimed", n) / ("Failed")
--
-- The server picks the day and the reward; the client only asks. The claim is saved first, with the reward marked as
-- owed, then the reward is given with a key that pays once. If giving it fails, it is given on the next join.
local Players = game:GetService("Players")
local AnalyticsService = game:GetService("AnalyticsService")
local Shared = game.ReplicatedStorage.Game.Shared
local Scope = require(Shared.Utilities.CleanupScope) :: any
local Stores = require(Shared.Utilities.DataStores) :: any
local Config = require(Shared.Config.DailyConfig) :: any
local PlaceConfig = require(Shared.Config.PlaceConfig) :: any

type Record = { v: number, count: number, last: number, runs: number, owed: { [string]: boolean } }

local Service = {}
Service.__index = Service

local function whole(v: any): number
	local n = tonumber(v)
	return if n and n == n then math.max(0, math.floor(n)) else 0
end
local function clean(raw: any): Record
	local d: Record = { v = 1, count = 0, last = 0, runs = 0, owed = {} }
	if type(raw) == "table" then
		d.count, d.last, d.runs = whole(raw.count), whole(raw.last), whole(raw.runs)
		if type(raw.owed) == "table" then
			for k, v in raw.owed do
				if v == true and tonumber(k) then
					d.owed[tostring(k)] = true
				end
			end
		end
	end
	return d
end

function Service.new()
	return setmetatable({
		Name = "DailyService",
		Dependencies = { "CoinService", "TokenService", "CosmeticService" },
		_data = {} :: { [Player]: Record },
		_busy = {} :: { [Player]: boolean },
		_asked = {} :: { [Player]: number },
	} :: any, Service)
end
function Service.Init(self: any, deps: any)
	self._coins, self._tokens, self._cosmetics = deps.CoinService, deps.TokenService, deps.CosmeticService
	self._scope = Scope.new()
	local ok, store = pcall(function()
		return Stores.Get(Config.Store)
	end)
	self._store = ok and store or nil
	local network = game.ReplicatedStorage.Game.Network
	local remote = network:FindFirstChild("Daily")
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = "Daily"
		remote.Parent = network
	end
	self._remote = remote
end

local COOLDOWN = Config.CooldownHours * 3600
function Service._Apply(self: any, p: Player)
	local d = self._data[p]
	if not d or p.Parent ~= Players then
		return
	end
	p:SetAttribute("EHDailyCount", d.count)
	p:SetAttribute("EHDailyLast", d.last)
	p:SetAttribute("EHRuns", d.runs)
	p:SetAttribute("EHDailyReady", true)
end
-- change(record) -> false to leave the save alone. Returns ok, record (nil when left alone).
function Service._Write(self: any, userId: number, change: (Record, boolean) -> boolean?): (boolean, Record?)
	if not self._store then
		return false, nil
	end
	local ok, res = pcall(function()
		return self._store:UpdateAsync("U_" .. userId, function(old: any)
			local d = clean(old)
			if change(d, old == nil) == false then
				return nil
			end
			return d
		end)
	end)
	if not ok then
		warn("[ElevatorHorror] Daily reward save failed: " .. tostring(res))
		return false, nil
	end
	return true, res and clean(res) or nil
end
local function waitFor(p: Player, attr: string)
	local t = os.clock()
	while p.Parent == Players and not p:GetAttribute(attr) and os.clock() - t < 20 do
		task.wait(0.25)
	end
end

-- gives claim number n. true once it is saved (safe to call again: every path pays once)
function Service._Deliver(self: any, p: Player, n: number): boolean
	local r = Config.Claim(n)
	-- ("cbox" keys keep their own short history in both stores, so they never push out a purchase id)
	local key = "cbox:daily:" .. n
	if r.Token then
		return self._tokens:AddOnce(p, r.Token, 1, key) == true
	end
	if r.Cosmetic then
		if p.Parent ~= Players then
			return false -- (given on the next join)
		end
		return self._cosmetics:_Write(p, function(d: any)
			d.owned[r.Cosmetic[1] .. ":" .. r.Cosmetic[2]] = true
		end) == true
	end
	return self._coins:GiveOnce(p, r.Coins or 0, "Daily", key) == true
end
function Service._Settle(self: any, p: Player, n: number): boolean
	if not self:_Deliver(p, n) then
		return false
	end
	local _, res = self:_Write(p.UserId, function(d)
		if not d.owed[tostring(n)] then
			return false
		end
		d.owed[tostring(n)] = nil
		return true
	end)
	if res and self._data[p] then
		self._data[p] = res
	end
	return true
end

-- settle a claim, trying again for a while if a save is refused (after that it waits for the next join)
function Service._SettleSoon(self: any, p: Player, n: number)
	local ok, done = pcall(self._Settle, self, p, n)
	if ok and done then
		return
	end
	task.spawn(function()
		for attempt = 1, 4 do
			task.wait(attempt * 5)
			local ok2, done2 = pcall(self._Settle, self, p, n)
			if ok2 and done2 then
				return
			end
		end
		warn("[ElevatorHorror] Daily reward " .. n .. " still owed to " .. p.UserId)
	end)
end

function Service._Load(self: any, p: Player)
	-- back from the Game place = one run played (Roblox fills this in, the client can't)
	local fromRun = false
	pcall(function()
		fromRun = p:GetJoinData().SourcePlaceId == PlaceConfig.GamePlaceId
	end)
	waitFor(p, "EHCoinsReady")
	local hasCoins = self._coins:Get(p) > 0
	local ok, res
	-- keeps trying for as long as they are here, so a bad minute never costs anyone the calendar
	for attempt = 1, 60 do
		ok, res = self:_Write(p.UserId, function(d, new)
			if new and hasCoins then
				d.runs = Config.OfferAfterRuns -- (played before this existed: not a newcomer)
			end
			if fromRun then
				d.runs += 1
			end
			return true
		end)
		if ok or p.Parent ~= Players then
			break
		end
		task.wait(math.min(attempt * 2, 30))
	end
	if not ok or not res or p.Parent ~= Players then
		return
	end
	self._data[p] = res
	self:_Apply(p)
	if next(res.owed) then
		waitFor(p, "EHTokensReady")
		waitFor(p, "EHCosmeticsReady")
		local list = {}
		for k in res.owed do
			table.insert(list, k)
		end
		for _, k in list do
			self:_SettleSoon(p, tonumber(k) :: number)
		end
	end
end

function Service.Claim(self: any, p: Player): boolean
	if not self._data[p] or self._busy[p] then
		return false
	end
	self._busy[p] = true
	local n: number? = nil
	local ok, res = self:_Write(p.UserId, function(d)
		n = nil
		if os.time() - d.last < COOLDOWN then
			return false
		end
		d.count += 1
		d.last = os.time()
		d.owed[tostring(d.count)] = true
		n = d.count
		return true
	end)
	local done = ok and res ~= nil and n ~= nil
	if done and self._data[p] then
		self._data[p] = res
		self:_Apply(p)
	end
	if done then
		self:_SettleSoon(p, n :: number)
		pcall(function()
			AnalyticsService:LogCustomEvent(p, "DailyReward", select(3, Config.Claim(n :: number)))
		end)
		if p.Parent == Players then
			self._remote:FireClient(p, "Claimed", n)
		end
	end
	self._busy[p] = nil
	return done
end

function Service.Start(self: any)
	self._scope:Add(Players.PlayerAdded:Connect(function(p)
		self:_Load(p)
	end))
	self._scope:Add(Players.PlayerRemoving:Connect(function(p)
		self._data[p] = nil
		self._asked[p] = nil
	end))
	for _, p in Players:GetPlayers() do
		task.spawn(function()
			self:_Load(p)
		end)
	end
	self._scope:Add(self._remote.OnServerEvent:Connect(function(p: Player, action: any)
		if action ~= "Claim" or os.clock() - (self._asked[p] or -10) < 1 then
			return
		end
		self._asked[p] = os.clock()
		if not self:Claim(p) and p.Parent == Players and not self._busy[p] then
			self._remote:FireClient(p, "Failed")
		end
	end))
	-- Studio only: ServerStorage.DailyDebug:Invoke("Set",player,count,hoursAgo,runs) / ("Get",player)
	if game:GetService("RunService"):IsStudio() then
		local fn = Instance.new("BindableFunction")
		fn.Name = "DailyDebug"
		fn.OnInvoke = function(action: string, p: Player, count: number?, ago: number?, runs: number?)
			if action == "Set" then
				local ok, res = self:_Write(p.UserId, function(d)
					d.count = count or d.count
					d.last = os.time() - math.floor((ago or 24) * 3600)
					d.runs = runs or d.runs
					return true
				end)
				if ok and res then
					self._data[p] = res
					self:_Apply(p)
				end
				return ok
			end
			return self._data[p]
		end
		fn.Parent = game:GetService("ServerStorage")
		self._scope:Add(fn)
	end
end
function Service.Destroy(self: any)
	if self._scope then
		self._scope:Destroy()
	end
end
return table.freeze(Service)
