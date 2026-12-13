# Shop / tokens: audit and switch-on checklist (2026-12-11, branch claude/shop-d2bf80)

Nothing here was written to Studio, saved, uploaded or published. Studio was only read.

## Status found in Studio (read-only)
- `Config.TokenConfig` in BOTH places already has `OnSale=true` for Spook (3731064291) and Extra Life (3731064377), and `LifePassId=2013464483`. Ryan's Nov 30 edit turned them on. The git copy of the Lobby (from Nov 5) still showed `OnSale=false` with the old product ids, so the brief's "OnSale=false" came from stale git.
- Whether the published Lobby has them on sale is [UNCLEAR]. Check the live shop: if the cards show a price and a buy button, they are live.
- Nothing needs flipping. If the owner wants them off until the fixes below are live, set `OnSale=false` in both copies and keep the ProductIds.

## Audit findings

| # | Where | Finding | Fixed? |
|---|---|---|---|
| 1 | Game `TokenService` | The Spook handler was gated on `not self._coins`. The Game place got CoinService in R33, so J / SPOOK never reached a handler: players could buy Spook Tokens that do nothing. | Fixed: gated on the Game place (`ReviveService` exists there only). |
| 2 | Lobby `TokenService` | The Lobby copy lacked the Dec 4 hardening (Use counted a failed save as spent, no Refund, no `EHTokensFailed`). The Game copy lacked `Take` (admin /taketokens). "Same file in both places" was false. | Fixed: one file for both places. |
| 3 | `TokenService:Add` | A failed save left the +n on the live copy, so the player saw (and could spend) a token that was never saved. | Fixed: Add takes it back off on failure (Refund no longer does that itself). |
| 4 | Lobby `CosmeticService` Robux mystery box | ProcessReceipt answered "granted" before the prize saved (token add and item grant ran in `task.spawn`; coins sat in the pending merge). A DataStore failure lost a paid box. The receipt mark lived in server memory only, so a retry on another server (or after a restart) rolled and paid a second prize. | Fixed: the roll is saved first under `Roll_box:<purchaseId>` in the cosmetics store, then delivered with the purchase id as the receipt key (`CoinService:GiveOnce`, `TokenService:AddOnce`; items are owned-or-not). Granted only once the prize saved. One box receipt at a time per player, so two boxes cannot pay for one item. Waits up to 10 s for the cosmetics to load. |
| 5 | Lobby `CosmeticService` coin box | A token prize whose save failed kept the coins. Coin prizes and duplicate refunds sat in the pending merge. | Fixed: coins and tokens save before the result; a failed one refunds the box price with `GiveOnce` (by user id, also after leave). Coin-box receipt keys (`cbox...`) have their own 20-entry history so they never push a purchase id out. |
| 5b | `CoinService` / `TokenService` | Grants replaced the live balance with their saved record out of order with other writes, so an older answer could land last. A purchase delivered while the join load was reading went missing from the live balance (Life could read 0 and the revive screen offered another purchase). | Fixed: coin grants (`GiveOnce`, packs, floor pay) go through `_Locked`, token grants wait on `_saving`; both loads read again if a grant landed during the read. |
| 5c | Lobby `CosmeticService` policy | A failed PolicyService lookup set `EHPaidRandomRestricted=false` (allowed). | Fixed: stays unknown, which the box checks treat as restricted. |
| 5d | Game `TokenService` Spook | After the save yield the target was not rechecked for a camera cut. | Fixed. |
| 6 | `SurvivalService:Damage` Extra Life | `SetExtraLife` is never called, so the R33 "spend instead of going down" path is dead and `EHExtraLifeUsedAt` is never set. The live Extra Life is the revive screen (ReviveService). | Left as is (dead code, no risk). Do not wire it back: ReviveService would then spend a second token for the same death. |
| 7 | `ReviveOfferController` | A token revive showed only a -1 and a black screen; the player was never told what happened. | Fixed: the authored `StarterGui.LifeNotice` card (as the pass uses) shows EXTRA LIFE USED with "EXTRA LIFE TOKEN · N LEFT". No new screen. |
| 8 | `ReviveService` | `_tokenUsed` is never set, so `EHLifeTokenUsed` is always false. Harmless (tokens have no once-per-run limit since Nov 30). | Not changed. |
| 9 | `CoinService` | Receipts: dedupe by purchase id inside UpdateAsync, works when the buyer has left. Good. Coin `Spend` checks the live balance only; if the Game loads before the Lobby's leave flush lands, a coin sink there could overspend and `_Flush` clamps at 0. The Game place has no coin shop UI today, so low risk. | Not changed; note for later. |
| 10 | Robux mystery box + PolicyService | The coin box refuses `EHPaidRandomRestricted` players, but a Robux box receipt cannot be refused after payment. The shop client must never prompt that product for restricted players. | Check in the live test (below). |
| 11 | VIP gift | Given once (`vip` flag in the same UpdateAsync as the tokens). A failed save re-gifts on the next join, never twice in the store. Fine. |


## Push to Studio (integrator session only)
Files changed (sync each by full text with a hash check):
- Game + Lobby `ServerScriptService.GameServer.Services.TokenService` (identical)
- Game + Lobby `ServerScriptService.GameServer.Services.CoinService` (identical)
- Lobby `ServerScriptService.GameServer.Services.CosmeticService` (the Game copy is older and has no box config, so its box code never runs; left alone)
- Game `StarterPlayer.StarterPlayerScripts.GameClient.Controllers.ReviveOfferController`
Lobby `TokenConfig` in git now matches Studio; no change to push.

## Live test checklist (published game, a non-owner test account, real Robux)
Do not use CoinDebug or TokenDebug on the owner's account.

Extra Life Token
1. Lobby shop: the Extra Life card shows the live price, a buy button and your count. Buy one. The card count goes up by 1 and the "Bought" toast plays.
2. Rejoin the Lobby: the count is still there (saved).
3. Start a run, die solo. The revive screen shows the token with "x1". Press REVIVE: -1 floats, then the black card reads EXTRA LIFE USED / EXTRA LIFE TOKEN · NONE LEFT, then you stand up where you fell (or at the checkpoint).
4. Die again with 0 tokens: REVIVE opens the Roblox purchase. Buy: you come back straight away, and the count ends at 0.
5. Cancel the purchase prompt: nothing changes, the screen stays.
6. With 2 tokens, revive twice in one run: each spends one (no once-per-run limit).
7. Leave the game while the revive black card is up: on rejoin the token is not lost (it is refunded if the revive did not happen).
8. Buy a token while in the Game place's revive screen on a weak connection (or two quick taps): exactly one token arrives per purchase.

Extra Life (FOREVER) pass
9. Owner of pass 2013464483 dies: no screen, the card reads EXTRA LIFE USED / FROM YOUR EXTRA LIFE GAMEPASS, back up. Second death in the same run: the revive screen.

Spook Token
10. Two accounts on a floor. Press J (or tap SPOOK) with a Spook Token: the teammate gets the scare, you see who you spooked, your count drops by 1. Solo: "nobody to spook", nothing spent. A second press inside 12 s does nothing.

Mystery boxes
11. Open a coin box until a token comes out: the count goes up, and stays after a rejoin.
12. Buy a Robux box: the reveal plays and the prize is there after a rejoin. Buy two boxes quickly: two prizes, never one item paid twice.
12b. Buy a Robux box, then leave the game before the reveal: rejoin, the prize is there (Roblox retries the receipt).
13. On an account under paid-random-item restrictions: the box buy buttons are hidden or refused; no Robux box prompt appears.

Console
14. F9 server log: no "Token delivery failed", "Token save failed" or "Purchase handler error" lines.

## Only testable in the live game
Real Robux purchases and receipt retries, PolicyService answers for restricted accounts, two servers at once, a player leaving mid-purchase, the Extra Life card on a real phone. Studio cannot test any of these with real receipts.

## Codex review (gpt-6.2-sol, read-only, three passes)
- Pass 1 on 06b8d6e: 10 findings. Fixed: box receipt not durable across servers (H), coin prizes acknowledged before saving (H), failed cosmetic save rerolls (H), receipt before cosmetics load (part: waits 10 s), load/purchase race (M), coin-box refund lost after leave (M), policy fails open (M), Spook cinematic recheck (M), card timing (L). Dismissed: token receipt history of 60 (needs 60 newer purchases while one stays unacknowledged). Left: a Robux box receipt that reaches the Game place waits for the next Lobby join (Roblox retries it).
- Pass 2 on 535d85f: 6 findings. Fixed: two boxes rolling the same unowned item, cbox keys evicting purchase ids, out-of-order balance snapshots, card cut off. Left: a prize write that commits but errors on the reply refunds as well (rare DataStore case); a cosmetic coin-box item whose save fails stays in the live copy and saves with the next write.
- Pass 3 on 9e58abb: confirmed 1, 3 and 6; fixed the two leftovers it named (floor pay `AwardOnce` now in turn; a token grant after a rejoin is not applied to the new player object). Left: the card is skipped (fade only) if the server answers before the client sees `EHReviveHold`; the box queue per player has no timeout (a stuck DataStore call holds that player's later box receipts, which Roblox retries).
- Not changed: Robux box eligibility is enforced by the shop client (`ShopController` refuses to prompt restricted players); a receipt cannot be refused after payment.
