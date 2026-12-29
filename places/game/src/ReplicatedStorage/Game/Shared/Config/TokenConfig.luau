--!strict
-- TOKENS: consumables bought with Robux in the shop (GAMEPASSES tab, under the passes). Shared by the Lobby
-- and Game places (keep both copies identical).
--
-- Each token is a DEVELOPER PRODUCT, not a gamepass: a gamepass can only be bought once, a token can be
-- bought again and again. Create one per token on the Creator Dashboard (Monetization > Developer
-- Products) and paste its id into ProductId. With ProductId 0 the card shows COMING SOON.
-- Price is only the fallback label; the real price is read live from Roblox.
-- OnSale=false shows COMING SOON and hides the buy button. Keep ProductId, so a purchase Roblox is still
-- retrying gets delivered. (Nov 30) Both are on sale: Life = REVIVE after you die (ReviveOffer), Scare = SpookController / TokenService.
--
-- How many each player has is saved by TokenService (DataStore Store) and replicated as the player
-- attribute in Attr:   player:GetAttribute("EHScareTokens")  -> 3
-- Server code: TokenService:Get(player,"Scare") / :Add(player,"Life",1) / :Use(player,"Life") -> true if they had one
local Freeze=require(script.Parent.Parent.Utilities.TableUtil).DeepFreeze
return Freeze({
	Store="EHTokensV1",
	Tokens={
		{Id="Scare",Name="Spook Token",Attr="EHScareTokens",ProductId=3731064291,OnSale=true,Price=15,Amount=1,Model="JumpscareToken",Accent="16C454",
			Reach=12,Rest=20, -- (R93) lobby: how near you stand; seconds one player is left alone after a scare
			Description="Jumpscare another player: walk up to them in the lobby, or scare a teammate during a run."},
		{Id="Life",Name="Extra Life Token",Attr="EHLifeTokens",ProductId=3731064377,OnSale=true,Price=35,Amount=1,Model="LifeToken",Accent="CD3E48",
			Description="One extra life: press REVIVE after you die to come back."},
	},
	-- the VIP gamepass comes with these tokens, given once (R97, Ryan: 3 and 3; it was one Spook Token, so VIPs who
	-- already had that one get the difference). VipGiftKey is the once-only mark: change it only to give again.
	VipPassId=2017910251,
	-- (Nov 22 e) the permanent EXTRA LIFE (FOREVER) gamepass from the lobby shop: owners can come back from the dead once
	-- per run from the revive screen (StarterGui.ReviveOffer). 0 = not linked yet (the card shows COMING SOON).
	LifePassId=2013464483, -- (Dec 2) the shop's Extra Life (FOREVER) pass - was 0, so owners got nothing in a run
	VipGift={Scare=3,Life=3},
	VipGiftKey="vip:2",
	VipGiftBefore={Scare=1}, -- what a save marked vip=true has already had
})
