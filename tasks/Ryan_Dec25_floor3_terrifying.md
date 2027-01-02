# Ryan's agent, 25 December, evening: Floor 3 made terrifying (R66)

Saved, **not published**. Studio Play does not start on Ryan's PC. In Edit: `ArtTools.CheckRun` = Level3Checks 23/23, `ArtTools.SceneTest` = every scene run start to end with a stand-in player. **Not seen in play yet: please playtest, solo and with two.**

## Ryan's orders
"not scary, I want it terrifying"; he plays steps that match his feet, not thumps; the screen beats with the heart when he is near; no torches going out; no bars; one simple objective a part; ceiling crawls in the small rooms; occasional jumpscares.

## Objectives (Config.Level3.Text)
Stop the leak (Dosing, Vent) / Test the water (Samples) / Shut the filters (Beds, Filter4) / Turn the power back on / Open the bypass / Get to the lift. The line never changes inside a part, only the outlines. Filters in any order. No gauges (`07_StepGauges` is in `BackupR66`), no timing, nothing kicks back. The header holds after 3 strokes for any crew.

## Torches and films
`Config.Level3.Light.Snuffs=false`, `Films=false`: no film on the valve, wheel or hatch, so their lamp switches have no prompt. The two hall films are scenery.

## Marty
- `Floors.MartyF3`: `Appear(spot, warn)` (stands there, then comes), lab hunt when the samples are done, roof hunt in Filter4, drop 3.5 s after the last breaker, `Final()` = the run to the lift (a catch there only sends you to the stairs, nobody goes down). `Config.Level3.Hunts`.
- Hiding places are open from Samples to Bypass.
- `Utilities.F3Scenes` (client): Gas, Glass 1 to 3, Pool, Breaker 1 to 3, Hatch, tied to the work; Ceiling and Behind from a shuffled bag every 38 to 70 s (5 a run). Attribute `EHF3Scene` on the player while one plays: the older beats wait.
- `Utilities.F3OldShift` is 4 s (was 8.6).

## Every floor
- `Utilities.FearPulse`: heart, narrowing view, by distance (`Near`), or after a hit (`Kick`). Screen `StarterGui.FearPulse`. MartyFear's own heart is quiet while it beats. Floors 3 and 4.
- `Utilities.MartyRunSteps`: heel and sole at each contact; `Crawl` = hands and shoes, four a stride.

## Other
- `FiltrationController`: each breaker brings part of the hall back (`HallPart`), brighter than before once all are on. Your breaker pilot lamp lines are kept (they were only in Studio, now in git).
- Loose pipes by filters 4 and 5 are capped and joined to the valve trees (trees moved 1.4 in X). Overlap sweep of props on Floors 3 and 4: nothing left that is not a joint.

## Later the same evening
- `InteractionController`: a prompt goes away once used (0.6 s, then only if the server still has it on; multi-step labels keep theirs), no TALK while Marty talks or once his second talk is done, no prompts behind an open job window.
- Floor 4 room signs: names centred (28 labels), the empty number block on the wall plates is covered (frame `Cover`). Old values in `R66Pos`/`R66Size`.

## Sounds and heartbeat (17:30)
- `Utilities.MartyNoise`: all his sounds (throat clicks, joints, gurgle, monster breath, inhale, giggle, hiss, six pained screams, shoe, palm). Pro Sound Effects only. Each clip has its measured peak (`AudioPlayer:GetWaveformAsync`), so all play at one level. `Fear.Scare` and the start of a chase use `Noise.Hit` on every floor; the stingers, chopped static and screeches are gone.
- `ImmersionConfig.ConcreteSound` is really "Wood Grab Muted Thuds 17" and very quiet: his steps now use Foot Stomp takes. The players' own steps still use it.
- `FearPulse`: edges, colour and heart only. No zoom, no blur. `MartyChaseFx` no longer kicks the view on his steps.
