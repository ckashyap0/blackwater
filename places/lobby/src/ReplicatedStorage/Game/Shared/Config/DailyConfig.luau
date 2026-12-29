--!strict
-- DAILY REWARDS (R95, lobby only): 30 rewards, one a day, then a NEW calendar (R96).
-- Every player is on their own calendar: which round they are on comes from how many rewards they have claimed, so
-- it doesn't matter when they started. (R97) The next reward opens CooldownHours after the last claim and then WAITS:
-- a missed day is never skipped, and the clock only starts again when they claim.
-- Config.Round(n) builds round n: the same for the server and every client, different from the round before, and worth
-- the same (895 coins, 3 Spook Tokens, 1 Extra Life Token and that round's prize), so nobody gets a worse one.
-- Each day is ONE of { Coins = n } | { Token = "Scare" | "Life" } | { Cosmetic = {slot,id} }
local TableUtil = require(script.Parent.Parent.Utilities.TableUtil) :: any

export type Reward = { Coins: number?, Token: string?, Cosmetic: { string }? }

local Config = {
	Store = "EHDailyV1",
	-- 20 and not 24, so someone who plays at the same time every day always finds the next one ready
	CooldownHours = 20,
	Days = 30,
	-- the lobby offer card (OfferController) stays away until a player is back from this many runs
	OfferAfterRuns = 2,
	-- the last day of round 1, 2, 3... (CosmeticsConfig.Beam, sold nowhere). Add more at the end, never reorder.
	Prizes = { "NightShift", "Undertow", "FirstLight", "SwampGas", "Brownout", "Static" },
	-- rounds after the last prize end with coins instead
	PrizeCoins = 250,
	-- the ordinary days, dealt out in a new order every round (20 of them)
	Small = { 15, 15, 20, 20, 20, 20, 20, 20, 20, 20, 20, 25, 25, 25, 25, 25, 25, 25, 30, 30 },
}

local built: { [number]: { Reward } } = {}
function Config.Round(round: number): { Reward }
	local known = built[round]
	if known then
		return known
	end
	local rng = Random.new(7919 * round + 17)
	local days: { [number]: Reward } = {}
	-- a free day between a and b
	local function put(a: number, b: number, reward: Reward)
		local day
		repeat
			day = rng:NextInteger(a, b)
		until not days[day]
		days[day] = reward
	end
	put(4, 7, { Token = "Scare" })
	put(6, 10, { Coins = 50 })
	put(11, 14, { Token = "Scare" })
	put(13, 17, { Coins = 75 })
	put(18, 21, { Token = "Scare" })
	put(20, 24, { Coins = 100 })
	-- the last stretch is always the best one
	put(26, 27, { Token = "Life" })
	days[28] = { Coins = 75 }
	days[29] = { Coins = 150 }
	local prize = Config.Prizes[round]
	days[30] = if prize then { Cosmetic = { "Beam", prize } } else { Coins = Config.PrizeCoins }
	local small = table.clone(Config.Small)
	rng:Shuffle(small)
	for day = 1, Config.Days do
		if not days[day] then
			days[day] = { Coins = table.remove(small) :: number }
		end
	end
	built[round] = TableUtil.DeepFreeze(days)
	return built[round]
end
-- claim number n (counted since the player's first ever) -> its reward, round, day
function Config.Claim(n: number): (Reward, number, number)
	local round, day = (n - 1) // Config.Days + 1, (n - 1) % Config.Days + 1
	return Config.Round(round)[day], round, day
end
return table.freeze(Config)
