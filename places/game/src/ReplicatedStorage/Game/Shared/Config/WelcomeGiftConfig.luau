--!strict
-- The welcome gift (Services.WelcomeGiftService): coins for a brand-new player, a few seconds after they first join.
-- 100 coins = a Pocket Change pack (CoinConfig) - about four floors' pay. Shared by the Lobby and Game places.
local Freeze=require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
return Freeze({
	Store="EHWelcomeV1",
	Coins=100,
	Delay=6, -- seconds after the wallet loads (well inside the first 15 s)
})
