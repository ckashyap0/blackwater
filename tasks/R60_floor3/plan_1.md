# Floor 3 (Chemical Plant): action plan

Round R60, 23 December 2026. Answers `R60_floor3_audit.md` (finding IDs F3-01 to F3-44). Written for a builder who has read nothing else.
**Do not start before Chinmay and Ryan have both agreed.** Nothing in this plan has been built.

## Decisions for the owners
The plan is written around the defaults. Changing an answer changes only the items named.

| # | Question | Default | Items |
|---|---|---|---|
| Q1 | May one real backwash replace the five wheels in a random order? | Yes | C2, C3 |
| Q2 | May the four breakers be reset in any order? Floor 4 keeps its ordered five. The council's chairman would keep a drawn order that can only be read by torch light, while the light calls the water | Yes, any order | A1 |
| Q3 | May the sample taps move from the chemical store and pump room to the foot of the stair? | Yes | B1, B3 |
| Q4 | May the "Go back to the lift" lie leave the objective bar? | Yes, dropped | A3 |
| Q5 | Do the later machines (reverse osmosis, UV, speed drive, UPS, digital analyser rack) leave this 1974 floor? | Yes | E2 |
| Q6 | Which sign option, A, B or C? Asked in `R59_floor3_signs.md` | Not answered. F1 waits for it | F1 |

Settled, not questions: Marty may be seen and heard here outside a chase as the supervisor (Chinmay, 21 December, replaces Ryan's 14 December rule). A teammate can revive someone he catches (Chinmay, 22 December, replaces the instant death). The booth shows ordinary Marty. Every step keeps its white outline, never on a person. Objectives are in sentence case. Do not say on this floor that the bad water reaches a town: that belongs to Floor 1.

## Read this first
- **Where things are.** Models: `Workspace.BlackwaterAuthoring.Level3`, written `L3.` below. Positions are authored coordinates. In play the whole floor is moved up, so scripts use Refs and offsets from a part, never world numbers. Floors: upper rooms y -280, hall -292.5, mezzanine -280.8, chamber about -306. +z points to the lift.
- **Scripts** (git mirror `places/game/src`). Server, in `ServerScriptService/GameServer/Floors`: `Level3Floor` (all jobs), `StepHold` (stepped holds with a gauge), `Level3Windows` (dose and scope), `BlackWaterReach` (film), `MartyF3`, `HideSpots`. Shared: `Config/Level3`, `Utilities/MartyF3Client`, `Utilities/MartyTalk`, `Utilities/F3Beats/*`, `Utilities/F3ShiftChange`. Client: `FiltrationController`, `BlackWaterController`, `F3WindowController`, `ObjectiveController`.
- **Holds.** `Config.Level3.Holds.Step` is .3 and `InteractionService` adds .5, so a step is .8 s. A new step length is written below as the total the player feels: that minus .5 is the value in the script. `stepJob` uses `Holds.Step` for every job today (`Level3Floor`, inside `stepJob`). Batch 1 gives it an optional `def.hold`, default `Holds.Step`: 1.3 s felt = `hold=.8`, 1.6 = 1.1, 3 = 2.5.
- **StepHold.** A job is `stepJob(id,refName,stage,def,can)`. `def.read` drives the gauge, `def.check` may refuse a step at `begin` or `land`, `def.kick` returns how many steps are lost, `def.done` ends the job. One target can carry one job only: `InteractionService` keeps one id per target. Progress only rises.
- **Moving parts.** `SetPieceController` turns a part when its target has `LeverRef` (with `LeverDeg`, `LeverAxis`) or `SpinRef`, and `EHWorkProgress` changes. It moves one part per target, and `SpinRef` wins over `LeverRef`. A `stepJob` publishes that number only with `spin=true` in its `def`, and only when a step lands, so the part moves after each step, not during the hold. A plain `job` sets `EHWorkProgress` to 1 on its target in `complete`. An endless job (the header pump) sets 1, then 0 after .4 s. Put each moving part in a Model of its own with the pivot at its hinge: the controller turns the whole parent Model.
- **Refs.** Scripts find parts by the attribute `Ref`. Keep every `Ref`, tag and attribute named under an item.
- **Security.** The server decides everything. A client sends nothing except through `InteractionService` and the existing `Level3Task` remote. Every `complete` checks stage, distance and `EHLifeState` Alive. After a change to a server file run the server review from `CLAUDE.md`.
- **Checks.** `Development.Level3Checks` has 14 checks. An item that changes a rule changes its check in the same commit.
- **Backup.** Before a batch copy its scripts and models to `ServerStorage.BackupR60.<Batch>`, each with `BackupOf` = its full name. Never edit `BW28_*`.
- **Models.** Blender only, one FBX per batch, 1 stud = 0.28 m. Imports arrive at 100 times scale. Local Y up, local -Z front, pivot at the base centre. Box collision. Own colour, normal and roughness maps. 256 px per stud on what a player holds or reads, 128 elsewhere. Wear: chips at edges and hand height, rust under bolts, runs below flanges, dust on top. Colours: cream enamel (196,186,160), works green (86,104,92), dark steel (56,57,56), oxide red (118,38,30). Print is Arimo.
- **White after import:** a blank surface needs its colour map and its normal map uploaded fresh, on a new SurfaceAppearance (end of `tasks/R55_yard.md`).
- **Proof codes:** R1 fixed Play captures beside the reference shots. R2 gap and overlap script (`R60_floor3/geom.py`). R3 triangle and mesh count. R4 walks and runs. R5 blind critic. R6 clean console, checks pass, Floor 2 loads.

## Build order
Each batch is one Studio turn of 45 minutes at most, leaves the floor playable, and ends with a save. Offline work comes first.

| Order | Batch | Items | Offline first | Needs | Score after |
|---|---|---|---|---|---|
| 1 | Honest and fair | A1 to A12 | All scripts, checks | - | 64 |
| 2 | The monster | D4 | Film mesh, controller | - | 67 |
| 3 | Work at hand | B1, B3, B4, B5, C1 | Models, scripts | 1 | 71 |
| 4 | The filter hall's job | C2, C3 | Panel, tables, script | 3 | 77 |
| 5 | The bypass and the way out | D1, D2, D3 | Main, console, script | 1, 2 | 80 |
| 6 | Surfaces and rooms | E1 to E5, F1 | Texture bake, kits | 3 to 5, Q6 | 83 |

After batch 1, before anything big: measure the frame rate (`R61_frame_rate_and_room_light.md`), play once with two real people and once on a phone. Write the numbers down. They are the baseline for every later batch. The last points to 85 come from a real crew, a phone and a listening pass, not from building.

# Batch 1: honest and fair
Backup `BackupR60.B1_Scripts` (every script named here). No models change except A9.

### A1. Breakers in any order
- **Solves** F3-03, F3-08, part of F3-14 (G2, H2). **Priority** 1. **Size** small. **Scripts** `Level3Floor` (Prepare, `_BreakerTrip`), `Config.Level3`, `Level3Checks`.
- **Now:** a drawn order counts, but all four breakers are outlined.
- **New:** remove `_breakerOrder`, the attribute `BreakerOrder`, the `check` and `kick` of `BW3Breaker1` to `4`, `orderText` and the loop that writes `ResetOrder` labels. Gauge title becomes `BREAKER 1` to `4`, state `OFF` or `ON`. Text `Power='The hall has lost power. Reset the four breakers at motor control (%d/4)'`. Keep all open breakers outlined. Delete `BreakerTrip` text and the beats `BreakerTrip1` to `4`.
- **Step length:** `def.hold=.8`, so 1.3 s each: a breaker feels heavier than a switch. The light rule stays in the job: both hall pools lie in front of the cabinets and come for a lit torch.
- **Edge cases:** two players on one breaker: the first to land takes it, the other gets `Unavailable`. A player who leaves in mid-hold loses only that hold.
- **Accept:** any order finishes. Two stand-ins on both sides finish in one pass. Check "wrong breaker resets" is replaced by "any order completes". (R4, R6)

### A2. The header needs two people while two are standing
- **Solves** F3-13 (H2, H4). **Priority** 1. **Size** small. **Script** `Level3Floor:_HeaderAlone`.
- **Now:** latches for good when one player at most is within 40 studs of the pump or the wheel.
- **New:** latch when the number of working players is one or none. A player counts as working when `EHLifeState` is Alive and their root has moved 2 studs or more, or held an interaction, in the last 60 s. Keep one table `self._lastMove[player]={pos,at}` updated in `_Step`, weak keys. `at` uses `self:_Now()`, so the checks can move the clock. A player seen for the first time counts as moved now. Distance no longer matters.
- **Edge cases:** the partner goes down: only one is Alive, it latches, the rescuer can finish. The partner is revived: the latch stays, because taking it back would punish the rescue. The partner stands still for 60 s: it latches.
- **Accept:** stand-in crew of two, one walks from pump to wheel: no latch, needle falls 4% a second. One idle 61 s: latch. Solo: latch at 60% as now. New check for each. Then once with two real players. (R4)

### A3. The objective bar never lies
- **Solves** F3-18, F3-26. **Priority** 1. **Size** small. **Script** `MartyF3Client` (POOL, ABSTRACT, `X.lie`).
- **New:** `POOL={'breathe','late','knock','phones'}`, three drawn. Remove `X.lie` and `Config.Level3.Scares.Lie`. No replacement text.
- **Accept:** 20 forced draws: three playable beats each time. No script outside `ObjectiveController` writes the objective label. (R6)

### A4. Remove the five scares that never play
- **Solves** F3-25. **Priority** 3. **Size** small. **Script** `Level3Floor`.
- **New:** delete the calls `Scripted(...,'sweep')`, `'window'`, `'crawl'`, `'scream'`, `'reflect'` and the flags `_crawlSent`, `_reflectSent`. The debug command `L3:Scare` stays.
- **Accept:** search finds no caller except the debug line. The floor plays from lift to lift. (R6)

### A5. Words
- **Solves** F3-12, F3-20 to F3-23. **Priority** 2. **Size** small. **Scripts** `Config.Level3`, `MartyTalk`.

| Key | Now | New |
|---|---|---|
| `Text.Vent` | Start the extract fan in the fan room | Fumes are building up. Start the extract fan in the fan room |
| `Text.DosingWatch` | Black water on the valve | Black water on the valve. Wait and watch where it goes |
| `Text.Filter4` | Filter 4 is overflowing. Shut its wheel | same |
| `Text.KeyOnHook` | Take the bypass key from the mezzanine | The filters are lost. Take the bypass key from the mezzanine |
| `Text.KeyOnHookSolo` | Pump the header on the mezzanine, then take the key | The filters are lost. Pump the header on the mezzanine, then take the key |
| `Text.BypassOpen` | Bypass is open. Climb out | same |
| `Text.Lift` | Get back up to the lift and go down | Take the lift down |
| `L3A1` line 4 | Your arms were black. Are you even human? | You ran at us! Are you even human? |

- Delete `KeyIn`, `TapDone`, `UnderFilm`, `WrongBed` (with C3), `AnalyserResult` (with C1) tapes `T2` to `T7` and `TP`, and `ShiftChange.Lines` with `MartyF3:_ShiftTape`, after a search shows no reader. Ryan asked for one radio line only, at the start of the floor (13 December). Keep it so.
- **Accept:** `OpenAtLine` is still 8 and the barrier opens on the light warning. Each line fits the bar at 375 px wide in two lines. (R6)

### A6. The lift waits for the ending
- **Solves** F3-16 (H5). **Priority** 2. **Size** small. **Script** `Level3Floor` (`_SetStage`, `_Payoff`, `_Step`).
- **Now:** `CompleteObjective` runs the moment the stage becomes Lift. The payoff cut comes when the chamber is empty, or 8 s later (`Payoff.After`).
- **New:** in `_SetStage('Lift')` only set the stage. A new function `_Finish` calls `CompleteObjective`. When that returns ok it sets `_state='Completed'` and is done. When it refuses, try again each second.
- **When:** `Cinematic.LEAD+CUT.Payoff+1.5` seconds after `_Payoff` starts (the cut's fades are not in `CUT.Payoff`, the camera returns at about 7.5 s). Only if `_Payoff` has not started at all: after 18 s in Lift, counted in `_Step`, so that suspended time does not count. Once `_Payoff` has started, always wait for it.
- **Edge cases:** `_state` stays Active for these seconds, so `_Step` keeps running its normal branch. That is wanted: the payoff check runs there too, and a catch in progress can end (A8). Everyone left: the run ends as now. `Level3Checks` expects `Completed` right after the wheel: move its clock past the wait first.
- **Accept:** a stand-in waiting in the lift cannot leave before the camera is back. A run suspended in the middle of Lift still shows the cut, then completes. `CompleteObjective` succeeds once. (R4, R6)

### A7. The key can always be reached
- **Solves** F3-17 (H4). **Priority** 2. **Size** small. **Script** `Level3Floor`.
- **New:** on `EHItemState` = `Dropped`, after 1 s test the key's place. Inside the hatch shaft (within 4 studs of `HatchLadder` in x and z, between chamber floor and hall floor) or with no floor within 6 studs below: move it to 4 studs in front of `BypassStand`, on the chamber floor, found by a ray.
- **Accept:** carrier leaves the game, dies and drops at the top, middle and foot of the ladder: the key ends in reach each time and stays outlined. (R4)

### A8. Marty leaves when the floor is done
- **Solves** F3-29. **Priority** 3. **Size** small. **Scripts** `MartyF3`, `Level3Floor`. Needs A6.
- **Now:** `OnStage('Lift')` hides him, unless he is in the middle of a catch (`Kill`). Then nothing hides him, because `MartyF3:Step` no longer runs once the floor is complete.
- **New:** add `MartyF3:Retire()`: sets `self.retired=true`. When a `Kill` ends and `retired` is set, enter `Hidden` with `until_=math.huge`. `_SetStage('Lift')` calls it. If a catch still runs when `_Finish` is due, `_Finish` waits for it, 6 s at most. Do not use `Stop()`: it ends him in the middle.
- **Accept:** force a catch, complete the floor in the middle of it: the caught player still goes down or returns, and `MF3State` is Hidden before the lift can leave. (R4)

### A9. The PRESSURE board stops hiding the valve
- **Solves** part of F3-34 (G3). **Priority** 2. **Size** small. **Place:** `L3.07_StepGauges.GaugeDosing`, `GaugeDosingBracket`, `GaugeDosingPost`.
- **New:** move the three together 3 studs towards -x and lower the board's centre from y -275 to -276.5, until B5 replaces it.
- **Accept:** from the valve, the lamp switch and the door the red wheel and its prompt are in view. (R1, R2)

### A10. Windows and gauges on a phone
- **Solves** F3-41 (H3). **Priority** 2. **Size** medium. **Place:** `StarterGui.F3Tasks`, `StarterGui.FiltrationHud`, the `Gauge` SurfaceGuis.
- **New:** close button 44 x 44 px (picture may stay small, the button area grows). Window text at least 16 px, dial buttons at least 56 x 56. Gauge state text at least 22% of the board's height. The shift log gets the head `Shift log, March 1974`. Write every date as `4 MAR 74`, also the stamp in the microscope window (`F3WindowController`, two places say `04.03.74`), because Americans read that as April.
- **Accept:** device preview at 375 x 812 and 812 x 375: every button at least 44 px on screen, nothing cut off. A real phone when one is available. (R1)

### A11. HIDE only when he can come, and one line that explains it
- **Solves** F3-27, F3-44. **Priority** 2. **Size** small. **Scripts** `Level3Floor:HideAllowed`, `MartyF3:_StartTelegraph`.
- **New:** true in Filter4 and Power, or while `MF3State` is Telegraph, Drop, Hunt or Search. A player already inside when it turns false may stay until they leave or 45 s pass.
- **The line:** at the first Telegraph of a run, `_Toast` to everyone in the hall: `Something is on the roof. Get into a locker or out of its sight`. Once per player per run.
- **Accept:** no HIDE prompt in Beds or Bypass. A hunt that runs past the end of Power keeps it. The line shows before he drops, and once only. (R4)

### A12. Everyone gets the 1974 morning
- **Solves** F3-15. **Priority** 2. **Size** small. **Script** `F3Beats/TimeSlip` (`canRun`).
- **New:** the mezzanine rule stays. Add: in Bypass, a player who stands on the hall floor, 25 studs or more from the hatch, for 6 s. It cannot start once the stage is Lift.
- **Edge cases:** the player is in a hold, carries nothing special, is hunted or in a cut: the existing `claim` refuses, try again. Reduce Motion keeps its slow fade.
- **Accept:** one stand-in crosses the hall from Power straight to the hatch and sees it. One on the mezzanine sees it. Nobody sees it twice. (R4)

