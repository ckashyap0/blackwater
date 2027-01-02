# Floor 3 (Chemical Plant): action plan

## Checked against main on 1 January 2027 (R107)
Read from `origin/main` d5cbe4e: scripts and Ryan's notes. Nobody played, Studio was closed. Done 9, changed 10, dropped 5, open 5. "Done" means the script or the note says so, not that it was seen. Nothing below may be built before the owners settle who works on Floor 3.

| Item | State | Proof |
|---|---|---|
| A1 breakers in any order | done | `Level3Floor`: no order check on `BW3Breaker1` to `4`, text "Reset the four breakers" |
| A2 header needs two | dropped | `Config.Level3.Step.Header.Strokes=3`, then it stays full for any crew (Ryan, R66). The header comment of `Level3Floor` still tells the old story |
| A3 bar never lies | done | `MartyF3Client` 1568: the pool holds `late`, `earshot`, `phones` only |
| A4 five dead scares | done | `Scripted` is called by the debug line only (`Level3Floor` 881) |
| A5 words | changed | Ryan rewrote `Config.Level3.Text` (R66, R78) |
| A6 lift waits for the ending | changed | Both camera cuts are gone (R78), the lift opens .4 s into `Lift` |
| A7 key always in reach | done | `_RescueKey`, `_WatchKey` in `Level3Floor` |
| A8 Marty leaves at the end | changed | Turned round: he comes back and hunts until the crew is in the lift (R80, R81) |
| A9 PRESSURE board | done | All gauges are gone, `Level3Checks` 44 tests that |
| A10 windows on a phone | changed | Date is `4 MAR 74` (`F3WindowController` 98, 115). Button and text sizes: only Studio or a phone can tell |
| A11 HIDE only when useful | changed | Open from Samples to Lift (`HIDE_IN`, 338). The one warning line still comes once per player (`MartyF3` 692) |
| A12 1974 morning for all | done | `F3Beats/TimeSlip`: `HALL_WAIT=6` |
| D4 look of the black water | dropped | `Light.Films=false`, `Snuffs=false`: no film lies over a job now. Two films remain as scenery. Our kit is on branch `claude/floor3-integration-e57fa4` |
| B1 taps at the stair foot | open | Two of three taps are still asked for. Where they stand: only Studio can tell |
| B3 a real sample point | done | New sinks `BW5_SampleStation` (R69) |
| B4 filter stands | open | No new stand in any note. Our stand A is on our branch |
| B5 gauges on the machines | dropped | No gauges at all since R66 |
| C1 the lab gives an answer | changed | The bottle now shows a shape (R69, R81). The analyser still needs somebody within 16 studs for 12 s, and its answer `AnalyserResult` is read by no script |
| C2 lamp panel | dropped | The order board stays, with a new random order each run (R69) |
| C3 backwash | dropped | Five filters, one after the other. Our `FilterWash` is on our branch |
| D1 bypass chamber | changed | Marty behind a new window while the wheel turns (R86). Still no main, no valve, no moving water |
| D2 console and key | changed | New hand pump (R75), bigger key board (R74) |
| D3 last water | open | `ShiftChange.On=false`. Ryan: it will come, not now |
| E1 wear | done | About 830 models replaced or repainted (`F3RedoTable`) |
| E2 right decade | done | RO rack, UV skid, drive panel, UPS, analyser rack all replaced (`F3RedoTable`) |
| E3 fan and starter | changed | Ryan made both in R75. Blade shape and sharpness not checked against the bar |
| E4 small things | changed | Most done (`F3Struct`, R78). Bypass hatch and hatch lamp post: in no note |
| E5 fewer triangles | open | Every number of 23 December is out of date. Measure again |
| F1 signs, option A | open | `F3ZoneSign` got a new frame but still hangs on rods. `F3Beats/Numbers` still needs the words FILTER 4 and FILTER 6 |

**Our branch cannot be merged as it stands.** `claude/floor3-integration-e57fa4` changes `Level3Floor`, `Config.Level3`, `FiltrationController`, `BlackWaterController`, `Numbers` and `Level3Checks`, and Ryan rebuilt the floor since. Keep main's scripts and take over only single models. The score of 58 is out of date too: do not quote it without a new walk.
**Worth doing first, if the owners give it to us:** C1's missing answer (one line of text that exists and is never shown), then F1.

Round R60, 23 December 2026. Answers `R60_floor3_audit.md` (finding IDs F3-01 to F3-44). Written for a builder who has read nothing else.
**Both owners agreed on 23 December: build it.** Chinmay said yes to Q1 to Q5 and picked sign option A. Ryan approved the same day (Chinmay asked in person and passed it on). Batches go in order. Status of each batch: `R63_bar/<batch>.md`.

> **The bar: `R63_quality_bar.md`. Read it before you touch anything.** Chinmay, 23 December: "make sure the additions are true to the game and every single new model or aspect is set to a very high bar of quality". It gives a number or a test for every model, job, sound, light and word here. A piece that fails one line does not go into the game. An item is accepted when its own **Accept** line and every line of the bar that applies have passed.

## Decisions for the owners
The plan is written around the defaults. Changing an answer changes only the items named.

| # | Question | Default | Items |
|---|---|---|---|
| Q1 | May one real backwash replace the five wheels in a random order? | Yes | C2, C3 |
| Q2 | May the four breakers be reset in any order? Floor 4 keeps its ordered five. The council's chairman would keep a drawn order that can only be read by torch light, while the light calls the water | Yes, any order | A1 |
| Q3 | May the sample taps move from the chemical store and pump room to the foot of the stair? | Yes | B1, B3 |
| Q4 | May the "Go back to the lift" lie leave the objective bar? | Yes, dropped | A3 |
| Q5 | Do the later machines (reverse osmosis, UV, speed drive, UPS, digital analyser rack) leave this 1974 floor? | Yes | E2 |
| Q6 | Which sign option, A, B or C? Asked in `R59_floor3_signs.md` | **A** (Chinmay, 23 December) | F1 |

Chinmay: yes to all five defaults, 23 December. Ryan: approved, 23 December, through Chinmay.

Settled, not questions: Marty may be seen and heard here outside a chase as the supervisor (Chinmay, 21 December, replaces Ryan's 14 December rule). A teammate can revive someone he catches (Chinmay, 22 December, replaces the instant death). The booth shows ordinary Marty. Every step keeps its white outline, never on a person. Objectives are in sentence case. Do not say on this floor that the bad water reaches a town: that belongs to Floor 1.

## Read this first
- **Where things are.** Models: `Workspace.BlackwaterAuthoring.Level3`, written `L3.` below. Positions are authored coordinates. In play the whole floor is moved up, so scripts use Refs and offsets from a part, never world numbers. Floors: upper rooms y -280, hall -292.5, mezzanine -280.8, chamber about -306. +z points to the lift.
- **Scripts** (git mirror `places/game/src`). Server, in `ServerScriptService/GameServer/Floors`: `Level3Floor` (all jobs), `StepHold` (stepped holds with a gauge), `Level3Windows` (dose and scope), `BlackWaterReach` (film), `MartyF3`, `HideSpots`. Shared: `Config/Level3`, `Utilities/MartyF3Client`, `Utilities/MartyTalk`, `Utilities/F3Beats/*`, `Utilities/F3ShiftChange`. Client: `FiltrationController`, `BlackWaterController`, `F3WindowController`, `ObjectiveController`.
- **Holds.** `Config.Level3.Holds.Step` is .3 and `InteractionService` adds .5, so a step is .8 s. A new step length is written below as the total the player feels: that minus .5 is the value in the script. `stepJob` uses `Holds.Step` for every job today (`Level3Floor`, inside `stepJob`). Batch 1 gives it an optional `def.hold`, default `Holds.Step`: 1.3 s felt = `hold=.8`, 1.6 = 1.1, 3 = 2.5.
- **StepHold.** A job is `stepJob(id,refName,stage,def,can)`. `def.read` drives the gauge, `def.check` may refuse a step at `begin` or `land`, `def.kick` returns how many steps are lost, `def.done` ends the job. One target can carry one job only: `InteractionService` keeps one id per target. Progress only rises.
- **Moving parts.** `SetPieceController` turns a part when its target has `LeverRef` (with `LeverDeg`, `LeverAxis`) or `SpinRef`, and `EHWorkProgress` changes. It moves one part per target, and `SpinRef` wins over `LeverRef`. A `stepJob` publishes that number only with `spin=true` in its `def`, and only when a step lands, so the part moves after each step, not during the hold. A plain `job` sets `EHWorkProgress` to 1 on its target in `complete`. An endless job (the header pump) sets 1, then 0 after .4 s. Put each moving part in a Model of its own with the pivot at its hinge: the controller turns the whole parent Model.
- **Refs.** Scripts find parts by the attribute `Ref`. Keep every `Ref`, tag and attribute named under an item.
- **Security.** The server decides everything. A client sends nothing except through `InteractionService` and the existing `Level3Task` remote. Every `complete` checks stage, distance and `EHLifeState` Alive. After a change to a server file run the server review from `CLAUDE.md`.
- **Checks.** `Development.Level3Checks` has 19 checks. An item that changes a rule changes its check in the same commit.
- **Backup.** Before a batch copy its scripts and models to `ServerStorage.BackupR60.<Batch>`, each with `BackupOf` = its full name. Never edit `BW28_*`.
- **Models.** Blender only, one FBX per batch, 1 stud = 0.28 m. Imports arrive at 100 times scale. Local Y up, local -Z front, pivot at the base centre. Box collision. Own colour, normal and roughness maps. 256 px per stud on what a player uses, holds or reads, 128 elsewhere, with **no repeated picture** (bar line M6). Class and triangle limit of each model: the table in `R63_quality_bar.md`. Run `python art/hq/bar.py <delivery>` before any upload. Wear: chips at edges and hand height, rust under bolts, runs below flanges, dust on top. Colours: cream enamel (196,186,160), works green (86,104,92), dark steel (56,57,56), oxide red (118,38,30). Print is Arimo.
- **White after import:** a blank surface needs its colour map and its normal map uploaded fresh, on a new SurfaceAppearance (end of `tasks/R55_yard.md`).
- **Proof codes:** R1 fixed Play captures beside the reference shots. R2 gap and overlap script (`R60_floor3/geom.py`). R3 triangle and mesh count. R4 walks and runs. R5 blind critic, graded as in `R63_quality_bar.md`. R6 clean console, checks pass, Floor 2 loads.

## Build order
Each batch is one Studio turn of 45 minutes at most, leaves the floor playable, and ends with a save. Offline work comes first.

| Order | Batch | Items | Offline first | Needs | Score after |
|---|---|---|---|---|---|
| 1 | Honest and fair | A1 to A12 | All scripts, checks | - | 64 |
| 2 | The monster | D4 | Film mesh, controller | - | 67 |
| 3 | Work at hand | B1, B3, B4, B5, C1 | Models, scripts | 1 | 71 |
| 4 | The filter hall's job | C2, C3 | Panel, tables, script | 3 | 77 |
| 5a | The bypass | D1 | Main, valve, stand, wheel (about 5 sets) | 1, 2 | |
| 5b | The way out | D2, D3 | Desk, key, script (about 3 sets) | 5a | 80 |
| 6a | Tanks | E1: paints, stain sheets, six tank kinds | 6 sets | 3 to 5 | |
| 6b | Machines and walls | E1: 17 large machines, pressure vessels, dosing skid, hall walls | 5 sets | 6a | |
| 6c | Small things in the plant | E1: six kinds with own maps | 6 sets | 6a | |
| 6d | Fan and late machines | E2, E3, bottle crate, junction box | about 5 sets | 6b | |
| 6e | Rooms | E4 | about 6 sets, count before you bake | 6d | |
| 6f | Triangles, then signs | E5, F1 | 1 set | 6e | 83 |

"Sets" are new 2048 map sets, six at most a batch (bar line P4). The split is from 23 December, after the Floor 3 session found that the old batches 5 and 6 broke that line. The numbers for 5a, 5b, 6d and 6e are estimates.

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

- Delete `KeyIn`, `TapDone`, `UnderFilm`, `WrongBed` (with C3), `AnalyserResult` (with C1) tapes `T2` to `T7` and `TP`, and `ShiftChange.Lines` with `MartyF3:_ShiftTape`, after a search shows no reader. The tape names also stand in the table `tape` in `_SetStage` (`Level3Floor`): cut it down to `Dosing='T1'` in the same step. They never play today, because `RADIO_KEEP` lets only `T1` through. Ryan asked for one radio line only, at the start of the floor (13 December). Keep it so.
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

# Batch 2: the monster
Backup `BackupR60.B2_Film` (`L3.07_BlackWater`, `BlackWaterController`).

### D4. The black water looks like water
- **Lead, 23 December, after the first build:** (1) a body piece appears once the head has passed its end, not its start. (2) When the water draws back, the head keeps facing outward. (3) `FilmEdge` is 12.5 wide, so D3 needs 24 copies. They come in two different outlines, `FilmEdge` and `FilmEdgeB`, that fit each other in any order. No two neighbours look the same.
- **Solves** F3-24 (L7, M4). **Priority** 1. **Size** medium. **Script** `BlackWaterController:_Film`. **Place** `L3.07_BlackWater.Reach1` to `Reach5`.
- **Now:** each reach is a row of boxes `Seg1..SegN`, 3.2 x .1 x 4.9 studs, black `SmoothPlastic`. Whole boxes fade in, so the front is a square corner.
- **Model:** one FBX with six thin meshes (the sixth, `FilmEdge`, is for D3): `FilmA`, `FilmB`, `FilmC` (body, 4.6 long, ragged sides, 3.4 to 4.8 wide; the segments sit 4 studs apart), `FilmHead` (three thin fingers, 5.5 long, up to 5 wide), `FilmPool` (round, 6 across, for the drain). Top slightly domed, .12 high in the middle, 0 at the rim. At most 300 triangles each. Colour near black with a faint brown rim, roughness .12 in the middle and .5 at the rim, normal map with slow swells. Alpha only on the last .4 stud of the rim. Not `Glass`.
- **New behaviour (client only):**
  0. Only when the floor's `EncounterId` is `Level3`. The same controller draws the reaches of Floors 2 and 1: they keep today's drawing.
  1. Keep every `Seg` part: the client takes places and lengths from them (the server uses the folder's `Points`). Its own transparency stays 1. Hide its `Ripple` Texture and skip the ripple code on this floor, because a Texture still draws on an invisible part. Keep the crawl sound. The client puts a clone of `FilmA`, `B` or `C` (by number, turned 0 or 180 degrees) at each segment.
  2. `FilmHead` sits at `r.head` and faces the way it moves. It slides along the path. It does not fade in.
  3. A body piece shows once the head has passed its start, scaled in width from .3 to 1 in .6 s.
  4. When the head starts to move after resting, it swells to 1.15 for .4 s first.
  5. `FilmPool` lies at the first point of the path and shows while `Head` is above .2.
  6. Drying: a dull stain stays where the film was, transparency .55, gone in 20 s.
- **Phone:** no particles added. At most 24 meshes for the longest reach.
- **Edge cases:** Reduce Motion: no swell, no scaling, a plain .6 s fade. Two pieces overlap by .6: raise every second one by .01 stud so they do not flicker.
- **Accept:** in Play, five pictures at the spots of `R53_playtest_shots` (`film_left_of_skid`, `film_runs_to_lamp1`, `from_switch`, `film_from_above`, `lamp1_dead`), torch on and off: no straight edge, no square corner, no white shine. Dosing still ends on the same clock. The rule and the timing do not change. A blind viewer calls it "water", "oil" or "tar". (R1, R5)

# Batch 3: work at hand
Backup `BackupR60.B3_Stations` (`L3.04_Interactables`, `L3.07_StepGauges`, the props named below).

### B1. Sample taps at the foot of the stair
- **Solves** F3-05, F3-43, part of F3-01 (G1, G2). **Priority** 1. **Size** small. **Place and script** `Level3Floor`, `Config.Level3`.
- **New places (free wall, checked against every part):** tap 1 RAW WATER at (-66.5,-292.5,-81.5), tap 2 FILTERED WATER at (38,-292.5,-81.5), on the hall's north wall, facing the hall (-z). Move the parts with Refs `SampleTap1` and `SampleTap2` there, 3.8 studs above the floor. The trip falls from 1,024 to about 620 studs (worked out from measured legs).
- The old sinks in the chemical store and pump room stay as scenery without prompts. Their boards SAMPLE TAP 1 and 2 move with the taps. Delete `SampleTap3`, `TankValve1` to `3` and `PitPump1` to `3` from `04_Interactables` (F3-43) after a search shows no reader.
- **Text:** `Samples='The water has gone bad. Take a sample at the raw water and filtered water taps (%d/2)'`, `SamplesLab='Take the samples up to the lab'`.
- **Bottle in the hand:** when a tap is done the server sets `EHL3Samples` (1 or 2) on that player. The client shows the bottle model `F3SampleBottle` in the lower right of the view, in the way the held torch is drawn, for that player only, until the analyser takes it. The filtered one is clear. The raw one is black at the bottom, and the black leans to the torch when it is lit.
- **Edge cases:** one player takes one tap each: each sees their own bottle. A carrier leaves or goes down: samples count for the crew, as now, so nothing is lost.
- **Accept:** pathfinder trip fan, tap, tap, analyser below 680 studs. Bottle seen on a wide screen and at 375 px. (R1, R4)

### B3. A real sample point
- **Solves** F3-06 in part, `SampleSink` in the object table (L1, L3, M4). **Priority** 2. **Size** medium.
- **Model `F3SamplePoint`,** two copies: a wall board 3.6 wide, 3 high, works green. Three small brass taps in a row over a cream enamel trough at 3.2 studs above the floor. A feed pipe, .35 thick, from the ceiling side into the board, a drain pipe down to the floor. One plate over the middle tap: `RAW WATER` or `FILTERED WATER`, black on cream, letters .22 high. A wire crate for six bottles below. At most 4,000 triangles.
- The middle tap has a lever, Ref `TapLever1` and `TapLever2`, which turns 90 degrees when the sample is taken (`LeverRef` on the target). A thin stream shows for the hold: clear, or brown at RAW.
- **Hold** stays 1.7 s.
- **Accept:** pipes meet wall and floor (R2). Reads as a tap in a picture without its sign (R5).

### B4. Filter stands that face the player
- **Solves** F3-31 (G3, M1). **Priority** 1. **Size** medium. **Place** `L3.06_Props.Hall.BedStand1` to `6`, `BedWheel1` to `6`, targets `BedStand1` to `6` and `F4Wheel`.
- **Model `F3FilterPedestal`:** cast pedestal 3.4 high with a square foot and four bolts, a gearbox on top, a rising brass spindle, a scale from OPEN to SHUT with a pointer, one plate `FILTER 1` to `6`. Wheel 1.65 across on the side towards the player, oxide red, worn bright at the grip. Separate Models inside it: `Body`, `Wheel`, `Pointer` (Ref `BedPointer<i>`). **Keep the Refs that scripts and checks use:** the wheels are `BedWheelProp1`, `2`, `3`, `5`, `6` and `F4WheelProp`, and each target's `SpinRef` names its wheel. Repoint the outline link of each target to the new wheel (`tools/studio/r59/outlines.lua` shows how they were set). `FiltrationController` moves `BedPointer<i>` from the target's `EHWorkProgress`, because the controller turns only one part per target. At most 3,500 triangles.
- **Place it** at the old post's spot, turned so the wheel points to the middle aisle: wheel centre at |x| 66.6, y -289.1, z unchanged. Move targets and `F4Wheel` by the same step. The gauge of Filter 4 goes with B5.
- **Filter 4:** the film `Reach4` must still cover the wheel. Its path ends at (66.4,-110.6), 2.2 studs from the wheel now and .6 from the new place, inside `Config.Light.Cover` (3). No change to the reach.
- **Bypass stand:** see D1.
- **Accept:** from 5 studs in the aisle all six wheels are in full view and the prompt shows on the wheel. The wheel turns as each step lands, the pointer moves to SHUT. Filter 4's film and lamp job still completes. (R1, R2, R4)

### B5. Gauges that belong to the machines
- **Solves** F3-34, F3-36 (L1, L2). **Priority** 2. **Size** medium. **Place** `L3.07_StepGauges`.
- **Rule for all:** keep the Ref'd part and its SurfaceGui named `Gauge` with the children `Title`, `State`, `Track`, `Green`, `Red`, `Needle`, because `StepHold` writes to them. Change the part's size and place and put a real case round it. Text cream on black, at least .16 studs high. The brackets and posts go.

| Ref | Case | Place |
|---|---|---|
| `GaugeDosing` | Round-cornered cast case 1.6 x 1.1 on the pump's own pipe | On the front of feed pipe B, centre (-91,-277.1,-64.1), facing +z to the player at the valve. (Lead, 23 December: the first place, x -97.6, hung 1.7 studs off the end of the skid with nothing to hold it. This one is clear, and 0.6 studs from Marty's tag on feed pipe A) |
| `GaugeFan` | Part of the new starter (E3) | Upper third of its door |
| `GaugeF4` | Case 1.6 x 1.1 on the pedestal's shoulder | Above Filter 4's wheel, y -287.6 |
| `GaugeBreaker1` to `4` | Label strip 1.8 x .5 above the handle, not over the windows | On each cabinet's own door |
| `GaugeHeader` | Part of the new console (D2) | Its sloping desk |
| `GaugeWheel` | Case 1.6 x 1.1 on the main (D1) | Left of the wheel at eye height |

- **Breaker handles:** a new part `BreakerHandle<i>`, a black grip .9 long on a steel plate, Ref'd, driven through `LeverRef` with `spin=true`, from down to up. It stays up when reset, and the cabinet's lamps go from red to green.
- **Accept:** no black board stands free on the floor. Each reads at 8 studs on a 375 px wide screen. (R1, R2)

### C1. The lab gives an answer
- **Solves** F3-05, F3-06 (G1). **Priority** 1. **Size** medium. **Scripts** `Level3Floor`, `Level3Windows`, `F3WindowController`. **Place** `L3.06_Props.Lab.F3Analyser`.
- **Model `F3Comparator`** replaces the kiosk at (90,-280,-31.6), Ref `Analyser` kept: a 1974 bench unit on a steel cabinet, two test tubes in front of a lit milk glass, two round dials, a paper chart recorder on the right. No flat screen, no keypad. At most 6,000 triangles.
- **New flow:** hold E, the two bottles stand in the unit. The window stays (match two values), with the A10 sizes. Then the recorder draws for 5 s (`Analyse.Seconds=5`); the player may walk away. The black in the raw tube leans towards the nearest torch.
- **The answer:** the chart ends with a printed strip, readable in the room, and the bar shows it for 4 s before the next stage: `Same water as 4 March 1974. The filters need washing`. Never name the town or a cause.
- **Script, server:** keep `_analyse` set until the stage changes, or the prompt comes back during the answer. At 100% stamp `AnalysedAt` on the floor model. `_Step` calls `_Next` 4 s later. Remove the `Analyse.Range` test. Text: `Analysing='The analyser is running (%d%%)'` and a new `Text.Analysed` for the answer. On the first RUN SAMPLES clear `EHL3Samples` on every player and set `SamplesInUnit` on the floor model.
- **Script, client:** `FiltrationController` draws the tubes, the chart and the strip from `SamplesInUnit`, `AnalyseProgress` and `AnalysedAt`. `F3WindowController` draws only the pop-up window.
- **Check:** `Level3Checks` expects Beds right at 100%: move its clock 4 s.
- **Edge cases:** the player who opened the window leaves: `_Release` frees it, as now.
- **Accept:** a reader who sees only the room can say what was found. No step needs standing still. New check: progress runs without a player near. (R1, R4, R5)

# Batch 4: the filter hall's job
Backup `BackupR60.B4_Wash`.

### C2. A lamp panel instead of the order board
- **Solves** F3-02, F3-10 (G2). **Priority** 1. **Size** medium. **Place** `L3.06_Props.Hall.BedBoard`, Ref `BedBoard`, at (-25,-286.8,-80.7).
- **Model `F3FilterPanel`:** cream steel panel 6 x 3.6 with a line drawing of the six filters in two rows, as they lie in the hall. Each has a plate with its number and three small lamps: green `IN SERVICE`, red `WASH`, amber `WASHING`. One title plate `FILTERS`. Separate lamp parts named `Lamp_<n>_<Service|Wash|Washing>`.
- **Script:** the client sets the lamps from the attributes `Wash<n>` (`Service`, `Due`, `Washing`, `Black`). Filter 4 shows amber and red together until its stage, then blinks at 1 Hz (steady with Reduce Motion).
- **Remove** the attribute `BedOrder`, the board code in `FiltrationController` (line 195) and variant c of `F3Beats/Numbers`, which adds a line to the old board.
- **Accept:** from the stair foot a player can say which filters need washing. (R1, R5)

### C3. The backwash
- **Solves** F3-01, F3-02, F3-07, F3-09, F3-10, F3-14 (G1, H1, H2). **Priority** 1. **Size** large. **Scripts** `Level3Floor` (stage Beds), `Config.Level3`, `FiltrationController`, `Level3Checks`. **Place** five new tables.
- **What it is:** the one job every filter plant has. Shut the filter, blow air through the sand, wash it until the water runs clear, put it back.
- **Build it rough first.** Plain grey tables, the script, no art. Play it alone and with two people. Only then model the tables.
- **How many:** `Config.Level3.Wash.Count={2,2,3,4}`, indexed by the number of Alive players when the stage starts, clamped to 1 to 4. Filters are drawn from {1,2,3,5,6}: the first two always one on each side of the hall, then any. No order. Several players work at different filters at the same time. Two, not one, because a player must see a wash go right before one goes wrong.
- **Model `F3WashTable`,** five copies, one beside each stand except Filter 4: a waist-high cast desk 2.6 wide, 1.4 deep, 3.2 high, works green. On top two levers, `AIR` and `WASH`, a round pressure gauge, and an upright sight glass 1.6 high and .4 across with a pale enamel plate behind it. **No lamp in it:** it is read by torch, which is the floor's own rule. Two pipes go down into the floor and one into the basin wall. At most 5,000 triangles. Places: x -66 for filters 1 to 3 and +66 for 5 and 6, y -292.5, z = the stand's z + 6. All five spots are clear. Filter 4 is not washed, it is the one that floods.
- **Targets, one job each:** `BedStand<n>` (the wheel), `WashAir<n>`, `WashLever<n>`. Each is a plain `job` with its own `holdDuration`. All three read `self._wash[n].step` in `canUse` and move it on in `complete`. They set their own label and publish `EHWorkProgress` themselves: wheel 1 = shut and 0 = open, levers 1 = down and 0 = up. Do not use `stepJob` here: one target would need two jobs, and its progress cannot go back.

| `step` | Target, prompt | Felt hold | What the player sees and hears |
|---|---|---|---|
| 1 | Wheel, `SHUT FILTER 2` | 2.5 s | Pointer goes to SHUT, amber lamp |
| 2 | AIR, `BLOW AIR` | 3 s | A roar, spray jumps 2 studs over the basin wall, the glass turns brown |
| 3 | WASH, `START WASH` | .8 s | Water rushes. The glass goes from brown to clear in 5 to 8 s, drawn per filter |
| 4 | WASH, `STOP WASH` | .8 s | Press while the glass is clear. Too early: `Still dirty. Wash it again`, back to step 3 |
| 5 | Wheel, `OPEN FILTER 2` | 2.5 s | Pointer to OPEN, green lamp |

- **Server attributes on the floor model:** `Wash<n>` = `Due`, `Washing`, `Service` or `Black`. `WashStep<n>` = 1 to 5. `WashClearAt<n>` = server time when the glass is clear. Step 4 compares `self:_Now()` with it, .25 s of grace. The client draws lamps, glass and pointer from these three, so a late joiner sees the same.
- **The last one goes wrong:** one filter turns black, chosen once: at the first START WASH of a filter, when every other drawn filter has already had its first START WASH (or is back in `Service`). Store it in `self._blackFilter`. It never changes, also not when a wash is repeated. Its glass begins to clear, then black rises from below and leans towards the nearest lit torch, at the moment `WashClearAt` is reached. The prompt becomes `SHUT IT`. When it is stopped: `Wash<n>='Black'`, no step 5. If others are still in work, the bar says `Finish the other filter`. The stage ends when that one is black and every other drawn filter is back in `Service`. Then Filter 4 overflows as it does now. So the crew's own work causes the overflow.
- **Text:** `Beds='The filters are clogged. Wash the ones with a red lamp (%d/%d)'`. With one filter in work the bar adds the step: `Filter 2: blow air through the sand`, `Filter 2: light the glass, stop the wash when it runs clear`, `Filter 2: open the wheel again`. With two or more in work it shows only the count.
- **Prompts:** in `_Publish` enable a wheel, AIR or WASH only on stage Beds and only when `_wash[n].step` belongs to it. This replaces `_beds` there and in the debug command `Stage`. The client offers every enabled target, so a prompt that is only refused is not enough.
- **Outlines:** for every drawn filter only the next thing to touch. At the start also the panel.
- **What replaces the old order code:** `self._order` becomes `self._washSet` (drawn filters) and `_bedIdx-1` becomes the number done. It is read in `_Publish` (the Beds text and `BedsShut`), and in the debug commands `Stage`, `Order` and `State`: change all five places. `Bed<n>ShutAt` drives the water level and the bubbles in `FiltrationController:_Beds`: set it at step 1, clear it at step 5.
- **Edge cases:** no hunt can start here, Marty hunts only in Filter 4 and Power. A player leaves or goes down in the middle: the filter keeps its step and anyone can go on. Two players on one target: the first to land wins. The crew shrinks: filters still `Due` drop back to `Service` until the count fits, but never the last `Due` one while none has turned black. Colour-blind or no torch left: a white float in the glass sinks to a marked line as the water clears, and lamps differ by place.
- **Remove** the shuffle, `_WrongBed`, `Text.WrongBed`, the beat `BedWrong`.
- **Expected:** solo about 30 s of work and 250 studs of walking, against 4 s and 630 now.
- **Accept:** solo from panel to Filter 4 in 45 to 65 s. Two stand-ins work in parallel and finish in 65% of that or less. Both start the wash in the same second: one turns black, the other ends in `Service`, the stage ends. Stopping early costs one wash, never more. Leaving at every step leaves no dead state. Checks: count by crew (also with no player), parallel progress, early stop, last filter turns black. (R1, R4, R6)

# Batch 5: the bypass and the way out
Backup `BackupR60.B5_Bypass`.

### D1. The bypass chamber earns the ending
- **Solves** F3-04, F3-30, F3-31 (L1, L3, L4, L8). **Priority** 1. **Size** large. **Place** `L3.01_Shell.Chamber`, `L3.06_Props.Chamber`, `L3.15_R45.Booth`. **Script** `Level3Floor`, `Config.Level3`.
- **The room** is 24 wide (x -12 to 12), 44 long (z -126 to -170), 13 high, floor y -306.5. The ladder is at (0,-126.5), the booth in the corner x 4 to 12, z -134 to -126.
- **Model `F3BypassMain`:** a riveted main 5 studs across, along x from wall to wall at (0,-303.5,-155), with a wall collar at each end and two saddles. In the middle a large gate valve, 7 high, whose spindle runs to the wheel stand. A glass inspection port, 1.4 across, on the left at x -5, lit from behind. Rust runs below every flange. At most 14,000 triangles.
- **Behind the main** (z -158 to -170): a dark sump, floor 3 studs lower, a rail, one dripping pipe. It is seen, not walked: a collider closes it.
- **Stand and wheel:** the B4 pedestal at twice the width with a wheel 2.4 across. Post at (0,-306.5,-151), wheel towards the ladder at z -149.4, y -302.5. Refs `BypassStand` and `BypassWheel` move with it. The new wheel keeps the Ref `BypassWheelProp`, which a check needs, and the target's `SpinRef` names it. Repoint its outline link.
- **Walls:** keep the board-marked concrete, but turn its pattern so the boards run upright and use 4 studs per tile, so it no longer reads as a plank floor. The floor becomes `BW4_EpoxyConcrete` with a drain channel. A tide line of black at 1.5 studs.
- **The work:** 3 turns become 5 turns of 1.6 s each (`def.hold=1.1`), 8 s in all. The number stands in two places, set both to 5: `Step.Wheel.Turns` and `Work.BypassWheel`. After turn 2 and turn 4 the header drops by 15% (`_SetPressure`), once each, unless it is latched: the second player has to answer. The main groans louder each turn. The port goes from dry to rushing black at turn 5, the room shakes at amplitude .15, dust falls. Text `Wheel='Turn the bypass wheel (%d/5)'`.
- **Then** Marty behind the glass, unchanged: same line, no sting, no extra line. The bar stays empty and the ladder has no outline until `GreyFaceAt` + 5.5 s, when he has gone. Then show `Text.BypassOpen` and the ladder until the stage becomes Lift: call `_Publish` at that moment, because nothing else does.
- **The cue to turn round:** the booth is behind a player who stands at the wheel, and he stays 4 s. One second before `GreyFaceAt` the booth lamp comes on with a soft electric buzz from the booth. It is bright and warm enough to light the main in front of the player, with their own shadow in it. No other sound.
- **Edge cases:** solo, the header is latched and does not drop. The wheel turner goes down: turns are kept.
- **Accept:** from the ladder's foot the wheel, the valve and the main are in one view. The water's way can be explained from the room. Five turns with a stand-in at the pump finish with one answer to each drop. Marty is on screen when he speaks in 8 of 10 blind plays. (R1, R2, R4, R5)

### D2. The header console and the key
- **Solves** F3-40 (L1, G2). **Priority** 2. **Size** medium. **Place** `L3.06_Props.Mezzanine.HeaderConsole` (20,-279), `KeyHook` (-20,-280), Refs `HeaderPump`, `GaugeHeader`, `KeyHook`, `BypassKey`.
- **Model `F3HeaderConsole`:** a green works desk 4 wide, centred at x 19.8 (the hiding closet beside it begins at x 22.1), with a sloping top, one large pressure dial (`GaugeHeader`), a long pump handle at the right (Ref `HeaderLever`, one swing for each stroke), two pipes into the wall. The dead screen goes. No screen replaces it.
- **Model `F3KeyCabinet`:** a red steel cabinet 2 x 2.4 with an open door, five hooks, four empty with paper tags, the T key on the fifth, plate `BYPASS KEY`. A caged lamp above it, warm, range 12, no shadow.
- **Free the space:** move the machines within 6 studs of the desk. The closet `Closet_Mezz` stays.
- **Accept:** from the top of the stair a player finds both without the outline. (R1, R5)

### D3. The last water comes close enough to be seen
- **Solves** F3-19, part of F3-28 (G1). **Priority** 2. **Size** medium. **Scripts** `Level3Floor`, `F3ShiftChange` (client), `Config.Level3.ShiftChange`. Needs A6, D4.
- **Now:** after the cut the hall lamps die from the back, and each client draws a black sheet from the back wall (z -276) to z -124 in 18 s. The crew climbs out at z -126.5, two seconds from the stair, so nobody meets it. It hurts nothing and touches no torch.
- **New, server:** when `Beat_LightsDie` is stamped, `_ShiftStep` runs from `_Step` in both branches (Active and Completed). It keeps one number, the authored z of the front, and publishes it as `ShiftFront` 5 times a second. It starts at z -190, two seconds after the stamp, and stops at z -112, short of the stair foot, where it stamps `ShiftStoppedAt`. Speed 8 studs a second. While a standing player in the hall within 45 studs of the front has a lit torch it is 12. A lit torch behind the front, or within 3 studs of it, goes out through `self._water:Snuff(player)`. This counts only for players in the hall whose root is 0 to 7 studs above the hall floor: the chamber lies under the same place and must stay safe. `_water:Step` gives a torch back after 6 s without a reach near it, and it does not know this front. So each tick set `self._water:_State(player).clear=0` for everyone standing behind it.
- **The film code must stay alive:** in the Completed branch of `_Step` remove the early `_water:Stop()` (`_waterStopped`) and call `_water:Step(dt)` instead, or slowdown and haze freeze on a player who stands on film. `Stop` then runs only in `Floor:Stop()`, which clears every torch block before the next floor.
- **New, client:** the number `u`, which today comes from the client's own clock, comes from `ShiftFront`, eased. It also narrows the glow path, as now. The three knocks and the end of the effect use `ShiftStoppedAt` instead of `at+DELAY+RUN`.
- **Look:** the sheet stays one flat part, 292 wide, but in `SmoothPlastic` with the variant `BW3_BlackWater`, not `Glass`, which shines like the sky. Its front edge is a sixth mesh in the D4 kit, `FilmEdge`, 12.5 wide and 5 deep with a ragged front, 24 copies side by side in two outlines (`FilmEdge`, `FilmEdgeB`). Three `FilmHead` fingers run 4 studs ahead of it towards the nearest lit torch.
- **What it asks of the player:** linger with the torch on and it is there about 7 s after it starts, with it off about 8 to 10. Walk and it never arrives. Nobody is hurt.
- **Words:** none. Marty's line on the landing is the warning. No radio line.
- **Edge cases:** nobody in the hall: it runs at 8 and stops. A late joiner reads `ShiftFront`. Reduce Motion: no change, it is slow.
- **Accept:** from the hatch, looking back, the water is in view within 4 s of the end of the cut. A stand-in who waits there with a lit torch loses it 4 to 8 s after the front starts. It does not come back while they stand in the water. One who walks at once never loses it. The torch works on the next floor. (R1, R4)

# Batch 6: surfaces and rooms
Backup `BackupR60.B6_Art`. Each item can be its own turn.

### E1. Wear where it belongs
- **Solves** F3-32, F3-39 (M3, M4). **Priority** 2. **Size** large, offline. The 33 kinds marked `fix`, `E1` in the audit's table, and the hall walls.
- **How:** two ways, by size. The list of kinds, limits and tests is in `R63_quality_bar.md`, "Repainted, not rebuilt".
  - **Up to 141 square studs (10 kinds):** bake one colour, normal, roughness and metal set per kind from its own shape: rust runs below flanges and bands, chips on edges, a clean ring at hand height, dust on top, one or two stains that occur once. Four copies or more: a second set.
  - **Larger (23 kinds):** a plain tiling paint, and stains on thin patches from two shared sheets. One 2048 map gives 24 px per stud on a whole bulk tank and 69 on a chemical tank, where the bar asks 128. No new shape is needed: remove the old `SurfaceAppearance` and set the new MaterialVariant.
  - Base paint keeps today's colours. Make one bulk tank first and look at it in Play.
- **Hall walls:** three bands: green gloss to 6 studs, a dark line, dirty cream above, then bare concrete from 24 studs. Downpipes every 50 studs. Texture tile of at least 16 studs.
- **Order:** first what stands within 15 studs of a job: bulk tanks, treatment vessels, day tanks, pressure vessels.
- **Accept:** in `hall_W`, `tanks` and `R59_shots/06` no mark appears twice on one object. (R1, R5)

### E2. Machines from the right decade
- **Solves** F3-38 (L1). **Priority** 3. **Size** small. Chinmay said yes to Q5.
- **Remove** `F3RORack`, `F3UVSkid`, `F3VFDPanel`, `F3UPSCabinet`, `F3AnalyserRack`, `F3Turbidimeter`.
- **Fill the gaps** with models that stand on the floor already: `F3Chlorinator`, `BackwashPump`, `F3ControlCab`, `R45_CandleTurbidimeter`. Leave a gap where nothing is needed.
- **Accept:** no flat screen on the floor. No loose pipe end. (R2)

### E3. The fan and its starter
- **Solves** F3-35 (L2, M1). **Priority** 2. **Size** medium. `L3.00_Kept.Fan`, Ref `FanStarter` at (-199.1,-275.5,-50).
- **Starter:** a cast floor cabinet 2.4 x 4.6 x 1.4 with a door, `GaugeFan` in its upper third, a primer pump handle at the left (`LeverRef`), a green START knob and one red pilot lamp in a brass ring. Stands on the floor beside the fan with its back 0.1 from the west wall (x -199.7), centre at (-198.9,-280,-50), front to the room (+x).
- **Fan:** six blades with a real twist, a cast hub, a wire guard, housing at 256 px per stud. Keep the names `FanRotor` and `FanHousing` and the axis.
- **Accept:** from the door the starter is found before the scenery machines. Handle moves with each stroke. (R1)

### E4. Small things
- **Solves** F3-33, F3-37 and the rows marked `E4`. **Priority** 3. **Size** medium.

| Object | Change |
|---|---|
| Hiding closets (8) | One look of their own: a tall green locker, louvred door ajar, a coat hook inside. No other cabinet on the floor looks like it |
| `F3WallPhone` | The Room 1 wall phone (`ServerStorage.R51_Kits`, 3,388 triangles) with a black paint map. Do not model a new one |
| `F3GaugeBoard` | Three faces with scale and needle, needles tremble by 1 degree |
| `F3EyewashWall` | A bowl with two nozzles, a green plate |
| `F3HoseReel` | A hose on the drum with a brass nozzle |
| Ducts | Folded steel with standing seams, no diamond pattern |
| Bypass hatch | A raised kerb .5 high, a hinged steel lid standing open, a yellow edge, one caged lamp. Hole and ladder unchanged |
| Hatch lamp post, bulb poles | A steel channel post with a base plate and cable |
| Site office | A desk with a chair, coat, mug, a shift board and one lamp, inside a glazed partition 24 x 18 at the door side. The rest stays as store |
| Lab | A second bench row across the middle, with the R45 instruments spread over both |

- **Accept:** gap script clean, no walk path narrower than 5 studs. (R2, R4)

### E5. Fewer triangles
- **Solves** F3-42. **Priority** 2. **Size** small. `ScrubberDuct.Flange` (253 copies, 1,008 triangles): 160. `HangerClamp` 692: 120. `HangerPlate` 448: 80. Carboys 6,000 to 8,000 a rack: 1,800. `F3WallPhone`: replaced in E4, so no cut here. Extinguisher cradle 2,442: 400.
- **Accept:** below 2.1 million drawn. No visible change at 6 studs. Frame rate before and after from the standing test of `R61_frame_rate_and_room_light.md`. (R1, R3)

### F1. Signs
- **Solves** F3-37 in part (G2). **Priority** 2. Option A (Chinmay, 23 December): build the table in `R59_floor3_signs.md`.
- **Do it after B4, C2 and E4.** Those give each place its own plate and light, so the big boards can go without losing anyone.
- `F3Beats/Numbers` finds its boards by their exact words. Keep `FILTER 4` and `FILTER 6` word for word, or change its lookup to Refs in the same commit.
- **Accept:** a first-time player finds each place with signs and outlines. No sign says what to do. (R1, R5)

# Not planned, on purpose
- **The wait before the first outline in dosing (F3-11).** It is the lesson. A5 gives the bar a line for it. Watch it in the first playtest.
- **No new room and no new monster.** The floor has enough space.
- **The dosing lesson, the landing talk and the booth stay as they are.** The council named each of them as the thing not to touch.
- **A job for a fourth player at Filter 4 and the breakers.** Two sides at the breakers and up to four filters in the wash already share most of the work.
- **Light and shader changes.** They belong to `R61_frame_rate_and_room_light.md`.
- **Hats.** Ryan has a rail of his own waiting.

# Known gaps in this plan
- A builder who had read nothing else checked eight items against the scripts: A2, A6, B4, C1, C3, D1, D3, D4. A2 passed at once, A6 and B4 passed after a fix. For C1, C3, D1, D3 and D4 every fault found was fixed, but nobody checked them a third time. The other items had only the author's own check. Read each item's scripts before you build it.
- Every new position for B1, B4, B5, C2, C3, D1, D2 and E3 was tested against all parts of the floor on 23 December, in Studio and in the exported part list. All are clear once the old object they replace is gone. Test again before placing: the floor may have changed.
- The lead checked the plan against the scripts on 23 December: the names and current values in A1 to A8, A10 to A12, C2, D1 and D3, and the places of B1, C3 and D1. Three lines were corrected (number of checks, the tape table in A5, the dosing gauge in B5). This was reading and measuring, not building.
- The lead checked the map sizes against the measured surfaces on 23 December and changed E1, E4 and E5 where they missed the bar. The triangle limits in the bar for C2, E3 and E4 are the lead's estimates.
- Nobody has watched the floor in Play since v1861. Before batch 1, walk it once and time it.
- The numbers in C3, D1 and D3 are worked out, not played. Each has a test that decides.
- The bottle in the hand (B1) is the first held object of its kind on this floor. If it fights with the torch, show it only while the torch is off.
