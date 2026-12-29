--!strict
-- DAILY REWARDS (R95, lobby only): 30 rewards, one a day, then it starts again from day 1.
-- Missing a day never loses your place: the next visit gives the next reward. A new day starts at 00:00 UTC.
-- Each entry is ONE of:
--   Coins = n                         coins (never doubled by 2x Coins)
--   Token = "Scare" | "Life"          a TokenConfig token (Amount, default 1)
--   Cosmetic = {slot,id}              a CosmeticsConfig item, first time round; Else = coins on later rounds
-- What a day looks like (icon, border) is authored in StarterGui.ShopControls.DailyPanel.Grid.Day<n>: if you change
-- a reward here, change that card's Label / icon too.
local Freeze = require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
return Freeze({
	Store = "EHDailyV1",
	DaySeconds = 86400,
	-- the lobby offer card (OfferController) stays away until a player is back from this many runs
	OfferAfterRuns = 2,
	Rewards = {
		{ Coins = 15 },
		{ Coins = 15 },
		{ Coins = 20 },
		{ Coins = 20 },
		{ Token = "Scare" },
		{ Coins = 20 },
		{ Coins = 50 },
		{ Coins = 20 },
		{ Coins = 20 },
		{ Coins = 30 },
		{ Coins = 20 },
		{ Coins = 20 },
		{ Coins = 20 },
		{ Coins = 75 },
		{ Token = "Scare" },
		{ Coins = 25 },
		{ Coins = 25 },
		{ Coins = 25 },
		{ Coins = 25 },
		{ Coins = 25 },
		{ Coins = 100 },
		{ Coins = 25 },
		{ Coins = 25 },
		{ Coins = 25 },
		{ Token = "Scare" },
		{ Coins = 30 },
		{ Token = "Life" },
		{ Coins = 75 },
		{ Coins = 150 },
		{ Cosmetic = { "Beam", "NightShift" }, Else = 250 },
	},
})
