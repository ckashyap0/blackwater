# R107 lobby, money and lift: what is on main now (1 January 2027, 7:45 PM)

Session "arrival". Read only, from `origin/main` at d839ee5 (main moved to c480054 while I read; no script changed in between). Studio was not opened. "On main" is not "played": nobody on our side has played any of this, and nothing is published.
Short paths: `L/` = `places/lobby/src/ServerScriptService/GameServer`, `G/` = `places/game/src/ServerScriptService/GameServer`.

## 1. In short
- Lift: the skip vote on the server is on main exactly as I wrote it. The button looks the way Ryan ordered (old look with a count).
- **One of my fixes is missing on main: `Rain.luau`.** Do not push main's copy to Studio, or it rains inside the lift hall again.
- Lobby and money: I found no way for a client to give itself coins, tokens or items. One real gap: a Spook Token works on Floor 2 while Marty hunts.

## 2. Lift: my pieces
| Piece | State | Proof |
|---|---|---|
| Skip vote, server | On main, same as mine | `G/Services/ElevatorService.luau` 130 to 176 |
| `FloorReadyGate` | On main, same as mine | `G/Services/FloorReadyGate.luau` |
| Words "1 of 4 want to skip" | No longer fits | Ryan's look stays: "Skip" plus "0 / 1 voted" (e018be2, 8fd58ba), `ArrivalController` about 622 to 640. Chinmay disliked "0/1" on 24 December: for the owners |
| Large plate on touch screens | No longer fits | Ryan removed it. Small words on phones are back: for the owners. Unused code is left in `ArrivalController` 50, 93 to 102, 717. It does nothing |
| Rain stays out of the lift hall | **Still needed on main** | `findBox` and `dry` in `Shared/Utilities/Rain.luau` 48 to 80 on my branch, absent on main. Saved in Studio since v2001; today's live script not checked |
| Codex review of the vote | Still owed | Not started, waits for the lead |

New from Ryan's side in the lift: a floor goes live with the doors 35% open; the ride to Floor 4 lasts 10.5 s, to Floor 3 10 s, others 5 s; the old lift scare (`MartyFlash`) is back; the cabin box reaches the walls; the yard copy goes out earlier; the trip gives a crew 25 s from the first arrival and stays open while somebody joins. `LiftScene` is new and belongs to the end of Floor 4 (slow heart, doors closed in time or the grab).

## 3. What a player can do in the lobby now
- Scare another player with a Spook Token: stand near, hold E. In a run: J for a random teammate, or the SCARE button while watching after death.
- Claim a daily reward, 20 hours after the last one. 30 days a round, new order each round.
- Shop: first tab FEATURED (both tokens, coin pack, VIP, 2x Coins, Extra Life). Coin packs give double. VIP gives 3 Spook and 3 Extra Life once.
- See an offer card, from the second return out of a run on.
- Leave faster: the crew's server is reserved during the countdown.
- Play Again after death starts a new solo run without the lift.
- In a run: floors 5, 4, 3 pay 25, 40, 60 coins. A coin pile pays the finder, and 10 to every mate who is not dead.

## 4. Server calls that take input from the client
| Call | Client sends | Server checks | My view |
|---|---|---|---|
| `Tokens` (`L/` and `G/Services/TokenService.luau` 465, same file) | "Spook", a user id | owns a token; 12 s per sender; 20 s per target; lobby: 12 + 6 studs; run: same run, on the floor; checks again after saving, refund if it fails | Good, except U1 |
| `Daily` (`L/Services/DailyService.luau` 250) | "Claim" | 1 s limit; the server's clock and the saved record decide; the reward pays once | Good |
| `Cosmetics` (`L/Services/CosmeticService.luau` 528) | "Equip", "Buy" or "OpenBox", slot, id | .25 s limit; item exists; owned; price and prize from the server; one box at a time | Good |
| Group button (same file, 527) | "Joined" | 5 s limit; asks Roblox for the groups | Good |
| `ClientAction` (`L/Services/NetworkService.luau` 93) | party size, access, ready, leave, launch, rejoin | exact keys and types; 16 at once, 8 a second; only the host of a full, ready crew launches | Good |
| Revive (`G/Services/ReviveService.luau` 341) | "Revive", "Leave", "Decline" | dead and open; one at a time; token or pass checked | Good |
| Skip vote (`G/Services/ElevatorService.luau` 1529) | run id, character number | right run, phase and body; one vote per player | Good |
| Teleport data on arrival (`L/Services/PartyService.luau` 467 to 471) | a notice, `playAgain` | length of the notice; only affects that player | Low, see U3 |

Coins have no call of their own. Purchases go through `ProcessReceipt` and pay once per purchase id (`CoinService.luau` 307). Admin chat commands need an owner or a group rank (`L/Services/AdminService.luau` 50). The debug functions for tokens, coins and daily rewards exist in Studio only.

## 5. Unsafe or doubtful
**U1. A spook lands in the middle of a Floor 2 hunt. Sure from the code, not played.**
`TokenService.luau` 431 to 440 asks only for `MF3State` (Floor 3) and `MartyState` (Floor 4). Floor 2 writes `F2Mode` (`G/Floors/MartyF2.luau` 73). So a teammate can cover your screen for about 2.3 s while he hunts you, which R93 meant to rule out. The list on line 33 also lacks Floor 4's `Grab` and Floor 3's `Search`.
Fix: read `F2Mode` too (`Hunt`, `Slam`, `Dive`, `Rise`, `Come`, `Kill`) and add `Grab`. Same file in both places. Floor 2 and this file are Ryan's side's: a note to them.

**U2. Main's `Rain.luau` is older than the one we saved in Studio.** See section 2.

**U3. Small things.**
- Runs are counted from "came from the Game place" (`DailyService.luau` 163), not from a finished floor. Going in and out twice shows the offers. No money in it.
- A failed launch shows up to 70 characters of Roblox's raw error to the crew (`PartyService.luau` 299). Meant for us, better hidden before publishing.
- `playAgain` in teleport data reserves one server per arrival. A cheater could repeat it by rejoining.
- Dead code after `if true then return end` (`PartyService.luau` 398).

**Checked and NOT a hole: the "pass bought" event.** Seven handlers give things on `PromptGamePassPurchaseFinished` without asking Roblox again (`TokenService` 410, `CoinService` 317, `CosmeticService` 545 and 392, `ReviveService` 515, `LobbyFeatureService` 100). Forum posts of April 2024 call that fakeable. Later posts in the same thread take it back: only an owner can repeat the event. Roblox's reference says the value on the server is the real outcome. I checked that a repeat gives nothing twice here. We did not try it ourselves.
Sources: https://devforum.roblox.com/t/2945804 and the `MarketplaceService` page in github.com/Roblox/creator-docs.

## 6. Before publishing
- Publish BOTH places: the Game place needs the new beams, or its save drops them (Ryan's note R95).
- Product descriptions on the dashboard still name the old coin amounts (Ryan's note R97).

## 7. What I would do first
1. Compare the live `Rain` script with my branch and put it on main (one file, needs Studio for the reading).
2. Tell Ryan's side about U1.
3. Codex review of token, coin, daily, party and vote code, on the lead's word.

## 8. Not checked
- The live scripts: Studio was closed, and Studio is ahead of git in places (lobby shop, party screen).
- Any play: two players, phone, controller, real purchase, real trip between the places, published game.
- The client side of the shop, offer card and daily panel: I read the server, not the screens.
- `LiftScene` and `MartyFlash`: header and callers only. The remotes of Floors 2, 3 and 4: not my area, not read.
