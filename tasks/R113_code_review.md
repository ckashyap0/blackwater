# R113 code review: money, revive, skip vote, sessions (2 January 2027)

Session "arrival". Read only, no fixes: these files are Ryan's side's.
**Reviewed:** the live scripts, not main. Game place version 2359 = branch `claude/live-snapshot-2027-01-02`. Lobby place version 659 = branch `claude/live-snapshot-lobby-2027-01-02`. Line numbers belong to those branches.
**How:** two Codex runs (`gpt-6.2-astra`, read only): 22 and 15 findings. I read the code behind each one. F1 is mine, Codex missed it; F3 and F8 we both found. Nothing was played or tried in a live server.
Short paths: `G/` and `L/` = `places/game` and `places/lobby` `/src/ServerScriptService/GameServer`. `CoinService` and `TokenService` are the same file in both places.

## 1. In short
- No way found for a client to write itself coins, tokens or paid items. Every remote checks price, owner and amount on the server.
- Three things an ordinary player can do or meet **without any cheat**: F1 (back alive for free), F3 (Extra Life pass again and again), F4 (dead without a revive screen).
- The largest group needs a failed Roblox save: then coins or paid tokens get lost or doubled (F2, F6, F9). One cheater can make such failures more likely for everyone in the server (F5).
- My advice before publishing: F1 to F6. The rest can follow.

## 2. Findings worth fixing first

**F1. A dead player comes back alive for free. Medium to high. Sure from the code.**
Where: `G/Services/SessionService.luau` 160 to 162 (`advanced` sets life to Alive), 240 to 242, 284 to 292; `G/Services/SurvivalService.luau` 76 to 79.
How: die, wait until the crew is about to leave the floor, close the game, press Rejoin in the lobby after the crew has reached the next floor (place is held 120 s). You stand in the lift, alive. Dead crew who stay connected remain dead (`SurvivalService` 200), so this beats the token and the pass. It needs one living teammate.
Direction: keep `Dead` on rejoin, as for those who stayed. If Ryan wants the free return, it is a choice and not a fault.

**F2. Coins vanish when the last save fails. Medium to high. Sure from the code.**
Where: `CoinService.luau` 321 to 328, 141 to 165, 355 to 370.
How: nobody does it on purpose. On leaving there is one single save. Its result is ignored and the balance in memory is cleared. Coins picked up since the last save are gone. If the unsaved amount was a purchase, the item stays and was never paid. Same when a server closes.
Direction: retry on leaving and on closing, as floor pay already does.

**F3. The Extra Life pass works more than once per run. Medium. Sure from the code.**
Where: `G/Services/ReviveService.luau` 187 to 188, 433, 550.
How: pass owner in a crew dies, revives with the pass, leaves, rejoins the same run, dies, revives with the pass again. The "used" mark hangs on the player object and is wiped on leaving.
Direction: keep the mark by user id and run.

**F4. Dead without a revive screen. Medium. Sure from the code.**
- After a rejoin on the same floor: you come back dead, but `EHDeadAt` is set only at the moment of dying (`SurvivalService` 34 to 42; `RefreshPlayer` 80 does not set it). Screen and server both need it (`ReviveService` 85 to 96). You watch until the run ends, tokens in hand.
- After a failed trip: dead, press Lobby or Play Again, Roblox accepts the trip and then fails. The server keeps this death marked as declined (`ReviveService` 340 to 355), so Revive answers `Closed`. The handler for failed trips (`G/Services/PartyService.luau` 261) does not take the mark off.

**F5. One cheater can slow or break saving for the whole server. Medium. The calls are sure, the effect is not measured.**
Where: `L/Services/CosmeticService.luau` 277 to 280 and 528 (Equip of the item you already wear, 4 times a second); `L/Services/DailyService.luau` 202 to 219 (Claim during the 20 hours of waiting, once a second). Game: `CosmeticService.luau` 227 to 230.
How: an exploit client repeats these calls. Each one goes to the DataStore although nothing changes. All players share the server's limit, and a full limit makes saves fail. That feeds F2, F6 and F9.
Direction: answer from memory when nothing changes or the time is not up.

**F6. A save that worked but reports an error. Medium. Sure from the code, rare.**
- Coins: the same amount is added or taken twice (`CoinService` 141 to 165, no id per save). Floor pay can fall back to this path after three errors (182 to 221).
- Paid tokens: the token is gone and nobody stands up (`TokenService` 208 to 231; `ReviveService` 232 to 251).
- Refund: one failed revive can give two tokens back, or none after four errors (`TokenService` 235 to 263).
- Bought token not shown: the repeated receipt is accepted without refreshing the balance, so the screen offers a second purchase (`TokenService` 345 to 371). It is there after a rejoin.
Direction: one id per payment, kept in the saved record, as purchases and daily rewards already have.

**F7. The session record is not safe between two servers. Medium. Sure from the code, rare.**
Where: `Data/SessionStore.luau` 31 to 51 and 54 to 66 (same file in both places).
How: `UpdateAsync` there is a read and then a write, with a lock inside one server only. If the lobby cancels a trip (`L/Services/PartyService.luau` 315 to 325) in the same moment the Game server accepts it (`G/Data/SessionDirectory.luau` 38 to 47), both succeed and the crew's trip is marked as ended. Also: a write counts when only one of the two stores took it, and the read prefers MemoryStore, so an old record can win.
Direction: one store decides, with Roblox's own `UpdateAsync`.

**F8. A Spook Token lands while Marty hunts. Medium. Sure from the code.**
Where: `G/Services/TokenService.luau` 33 and 431 to 440. Floor 2 writes `F2Mode` (`G/Floors/MartyF2.luau` 80), which is not asked. Floor 3's `Search` and Floor 4's `Grab` are missing in the list, and Marty can catch you during `Search` (`G/Floors/MartyF3.luau` 98 to 110).
How: a teammate presses J. Your screen is covered for about 2.3 s.

**F9. A bought cosmetic is paid and not saved. Medium. Sure from the code.**
Where: `L/Services/CosmeticService.luau` 283 to 291, 229 to 253, 562.
How: coins are taken, then the save of the item fails and the player leaves. The result of the save is not looked at, and there is no last save on leaving. Without any error it can happen when a second item is bought and the player leaves within the same fraction of a second. An item from a coin box has the same gap (395 to 431).

## 3. Smaller findings (real, low)
| What | Where | How, and how bad |
|---|---|---|
| Skip button dead near the end of the drive | `G/Services/ElevatorService.luau` 1423, 1442 to 1445 | Votes count until the reading time started plus the length of the drive. The drive starts later, so votes in its last part do nothing. Annoying, no harm |
| Two servers, same coins | `CoinService` 98 to 116, 264 to 271 | Spend, change server before the old save lands, spend again. The balance stops at 0. Needs a very slow save |
| Coin box prize and money back | `L/Services/CosmeticService.luau` 395 to 431 | Prize saved but reported as failed, then the full refund. Or four failed refunds: both lost |
| Receipts forgotten after 60 newer purchases | `CoinService` 33, 54 to 66; `TokenService` 26, 58 to 75 | A very late repeat by Roblox pays twice |
| Daily reward twice | `L/Services/DailyService.luau` 142 to 155 | The "still owed" mark fails to clear, and 20 coin boxes follow before the next join |
| Robux case where random paid items are restricted | `L/Services/CosmeticService.luau` 108 to 131 | Only the shop button checks it, the receipt does not. [UNCLEAR] whether Roblox blocks the purchase itself. A rule question, so worth a look |
| Secret room items without the pass | `L/Services/CosmeticService.luau` 515 to 519 | A cheater moves into the room and takes them before being put out. A title and a flashlight look |
| Welcome gift lost | `G/Services/WelcomeGiftService.luau` 21 to 39 | Marked as given first, paid second. Leaving in between loses it |
| 2x Coins counts as 1x | `CoinService` 115 to 125 | For the first moments, or the whole session after three failed checks |
| Free revive used up without standing up | `G/Services/FreeRevive.luau` 54 to 75 | Only if all four give-back saves fail or the server closes in between |
| Countdown ticket usable before the launch | `L/Services/PartyService.luau` 242 to 255, 430 to 443 | Leave the lift in the countdown and press Rejoin at once (cheat client). You land in an ended trip and go back |
| Ready on and off reserves servers | `L/Services/PartyService.luau` 222 to 239 | A cheater makes many reservations and writes. Feeds F5 |
| Play Again leaves an open ticket | `L/Services/PartyService.luau` 374 to 397 | After a failed trip the next launch is refused for up to 30 s. The `playAgain` flag can also be forged, which only costs a reservation |
| Play Again loses the old crew | `G/Services/SessionService.luau` 345 to 365 | If that trip fails and you then drop out, the lobby no longer offers Rejoin |
| Lift stuck in "Launching" | `L/Services/PartyService.luau` 315 to 325 | Only if the ticket vanished from both stores. Lasts until the server restarts |
| Slow loader sent back early | `G/Services/SessionService.luau` 176 to 179, 224, 239 | Gets about 120 to 145 s once the crew has started, not 180 |
| Light on Marty is taken on trust | `G/Floors/MartyFloor4.luau` 168 to 195, 2677 to 2709 | A cheat client reports "lit" within 70 studs and he does not grab. It helps the whole crew, harms nobody |

## 4. Dismissed, one line each
- Two tickets for one user at once (Codex: high): a user is in one server and one party, I found no way to get two creators.
- Two Game servers claim one ticket (Codex: high): needs two processes for one reserved server, not shown. The cause is fixed with F7 anyway.
- Coin pile and puddle pay go to every player in the server: only the crew is in that server.
- "Pass bought" event faked: Roblox's reference says the server gets the real result. Checked on 1 January.
- Codex rated 16 items high. I rate none of them high: each needs a failed save or an exact moment.

## 5. Sound, checked
- **Skip vote:** right run, phase and body; one vote per user; recount when someone leaves; cleared for each ride. One client cannot vote for the others. This is the owed review of my own code: no fault in the vote itself. The late cutoff above is in the drive's vote.
- **Free revive:** one per account. Rejoin, new run, double click or second server do not give it again.
- **Two revives for one token:** not possible, the saved balance decides.
- **Purchases:** paid by user id, also after leaving. A repeat within the last 60 pays once.
- **Debug functions** for coins, tokens, boxes and daily rewards exist in Studio only.
- **Forged trip data:** server, crew list and expiry are checked.

## 6. Not checked
- Nothing was played, and no save error was forced. How often Roblox saves fail here is unknown.
- Codex did not read every floor job, every hiding rule on Floor 2, or the profile store line by line. Neither did I.
- F1 and F3 are the quickest to prove: two accounts in the published game, or Ryan's test place. Studio cannot rejoin a run.
