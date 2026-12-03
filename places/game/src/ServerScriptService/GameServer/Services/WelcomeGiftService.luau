--!nonstrict
-- WELCOME GIFT (Nov 23, Ryan: 'within 15 seconds the player must have a massive dopamine rush - give them something
-- free'). The first time ever a player joins, WelcomeGiftConfig.Coins land in their wallet a few seconds in, with
-- the coin pop and its sound (Controllers.CoinPopController shows reason 'Welcome' straight away, even during the
-- arrival). Once per account, ever: a flag in its own DataStore, set atomically BEFORE the coins are given, so a
-- rejoin, a second server or a failed save can never pay it twice - and nobody ever sees a gift they don't get.
-- Same file in the Lobby and Game places (whichever a new player reaches first pays it).
local Players=game:GetService("Players")
local Shared=game.ReplicatedStorage.Game.Shared
local Scope=require(Shared.Utilities.CleanupScope)
local Stores=require(Shared.Utilities.DataStores)
local Config=require(Shared.Config.WelcomeGiftConfig)
local Service={};Service.__index=Service

function Service.new() return setmetatable({Name="WelcomeGiftService",Dependencies={"CoinService"}},Service) end
function Service:Init(deps)
	self._coins=deps.CoinService;self._scope=Scope.new()
	local ok,store=pcall(function() return Stores.Get(Config.Store) end);self._store=ok and store or nil
end
-- true only the very first time for this account (and only if the DataStore answered)
function Service:_Claim(userId)
	if not self._store then return false end
	local first=false
	local ok=pcall(function()
		self._store:UpdateAsync("U_"..userId,function(old)
			if old then first=false;return nil end -- (already had it: write nothing)
			first=true;return {at=os.time()}
		end)
	end)
	return ok and first
end
function Service:_Player(p)
	task.spawn(function()
		-- the wallet has to be loaded first (CoinService), then a short beat into the game
		local t0=os.clock()
		while p.Parent==Players and not p:GetAttribute("EHCoinsReady") and os.clock()-t0<20 do task.wait(.25) end
		if p.Parent~=Players then return end
		task.wait(math.max(0,Config.Delay-(os.clock()-t0)))
		if p.Parent==Players and self:_Claim(p.UserId) then self._coins:Award(p,Config.Coins,"Welcome") end
	end)
end
function Service:Start()
	self._scope:Add(Players.PlayerAdded:Connect(function(p) self:_Player(p) end))
	for _,p in Players:GetPlayers() do self:_Player(p) end
end
function Service:Destroy() if self._scope then self._scope:Destroy() end end
return Service
