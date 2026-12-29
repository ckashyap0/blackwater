# R95 (Dec 29, Ryan): cheaper things first in the shop, 30-day rewards, new offer card

Saved in both places, NOT published. Publish BOTH: the new beam (NightShift) must exist in the Game place too, or the
Game's cosmetics save would drop it.

- **Shop**: first tab is FEATURED (page still `Pages.Gamepasses`). Top row Spook Token, Extra Life Token, Pocket Change;
  under it VIP, 2x Coins, Extra Life. All visible without scrolling.
- **Daily rewards** (lobby only): `Config.DailyConfig` (table of 30), `Services.DailyService`, `Controllers.DailyController`,
  `StarterGui.ShopControls.DailyButton` / `DailyPanel`. New day at 00:00 UTC. A missed day keeps your place. After day 30
  it starts at day 1; the beam becomes 250 coins on later rounds. About 900 coins, 3 Spook Tokens, 1 Extra Life Token and
  the beam per round. The claim is saved first, then paid with a once-only key; an unpaid one is paid on the next join.
  Studio test: `ServerStorage.DailyDebug:Invoke("Set",player,count,daysAgo,runs)`.
- **Offer card**: nothing until `EHRuns` >= `DailyConfig.OfferAfterRuns` (2). Runs are counted when a player arrives from
  the Game place. Anyone who already had coins starts at 2. "LIMITED OFFER" ribbon gone (nothing was limited). The case
  opens its contents and chances; it is no longer sold from the card.
- **Prices**: Ryan set 15 (Spook) and 35 (Extra Life Token) on the dashboard; fallback labels match.
- **Not in git** (live Studio copies were already newer): small edits in lobby ShopController, FocusController,
  PartyController, LobbyPolish, LobbyBoards, client Bootstrap, and CosmeticsConfig in both places. Pull Studio first.
- Backups: `ServerStorage.BackupR95` in each place.
- Tested in Studio: 4 fast claims paid once; days 6, 15, 21, 27, 30, 31 and 60; case card to contents.
  Not tested: phone, controller, real trip back from the Game place, published game.
