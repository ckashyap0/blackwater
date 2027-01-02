# R97 (Dec 29, Ryan): progression check, VIP tokens, calendar timer

Saved in both places, NOT published. Publish BOTH.

## What one run pays (three built floors, no 2x pass)
Assumption, not data: a solo player finds half of the ~30 hidden piles, a crew of four finds 80 percent between them.

| | Before | Now |
|---|---|---|
| Solo | ~460 | ~530 |
| Each of a crew of 4 | ~230 | ~475 |

- Floor pay 5/4/3: 10/20/25 -> 25/40/60. Floors 2 and 1 and the escape bonus unchanged until those floors are built.
- A hidden pile: finder 25 as before, every other living crewmate 10 (`CoinStashes.CREW`).
- First buys: Standard Issue 400 -> 250, Gunmetal 500 -> 400, Hazard 600 -> 500, Amber 200 -> 150, Sodium 250 -> 200.
- Coin packs give twice the coins (200/500/1120/2400/6400/14000), same Robux. Product descriptions on the dashboard
  still say the old amounts: Ryan changes them when he publishes.
- Mystery cases checked: none pays back more coins on average than it costs. Abyssal Case (R$99) gives back ~650 coins on
  average, which used to beat the R$100 pack (560); the new pack (1120) is ahead again until a player owns most of it.
- Look at Creator Hub > Economy after a week of players and tune from real numbers.

## Also
- VIP gives 3 Spook and 3 Extra Life Tokens once (`TokenConfig.VipGift`, receipt `vip:2`, never trimmed). Old VIPs get
  the difference on their next join. Card shows the five things as icons, tokens with a 3x.
- Daily reward: opens 20 h after the last claim, then waits; nothing is skipped. Red "!" on the button. A refused save is
  retried, then paid on the next join. `DailyDebug:Invoke("Set",player,count,hoursAgo,runs)`.
- CosmeticsConfig price edits are in Studio (both places), not in git (git was already behind).
- Tested in Studio: early claim refused, claim restarts the clock, VIP top-up once and not again after rejoining, pile pay with
  a living / dead / no crewmate, floor 5 pay, PersistenceChecks. Not tested: real 4-player run, phone, published game.
- Backups: `ServerStorage.BackupR97` in each place.
