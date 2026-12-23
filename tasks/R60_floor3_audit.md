# Floor 3 (Chemical Plant): audit

Round R60, 23 December 2026, Game v1873. Read-only: nothing on the floor, in the scripts or in the place was changed, saved or published. The plan that answers this audit is `R60_floor3_action_plan.md`.

## One page

**Score: 58 of 100.** (Floor 4 scored 57 the same week. The game must reach 85.)

**What works**
- The dosing room teaches the floor's one original rule, "black water goes for light", without a sign: lamp dies, switch, film leaves, valve.
- Marty on the landing and Marty behind the booth glass. Calm, helpful and in the wrong place.
- Filter 4: lamp, surge and heave work together, and he can hunt by then.
- The 1974 morning seen from the mezzanine, and the lamps dying behind the crew at the end.
- The build is clean: nothing floats, no invisible blockers, textures are sharp, props have good shapes. The pump pit is the best room.

**What fails**
1. The middle of the floor is errands. About 277 s of walking against 27 s of work with the hands on a solo run.
2. The filter order solves itself: the bar names the filter and the outline marks it. Then the breakers punish the same habit.
3. The sample trip is 1,024 studs with nothing visible in the hands, a 14 s wait, and no answer.
4. The climax is three holds, 2.4 s, on a wheel that is connected to nothing in an almost empty room.
5. The black water, the floor's monster, is a flat black strip with square corners.
6. Most of a crew watches one person. The only job that needs two people switches itself off when one walks away.
7. One stain picture repeats in a grid on every tank, vessel and cabinet.

**The ten changes that matter most**

| # | Change | Plan |
|---|---|---|
| 1 | One real backwash, at two or three filters at once, replaces five wheels in a random order | C3 |
| 2 | Breakers in any order, so the outline is true again and a crew can split | A1 |
| 3 | Sample taps near the stair, bottles in the hand, a short run, a plain answer | B1, B3, C1 |
| 4 | The bypass chamber gets a main, a valve and moving water, and the wheel takes real effort | D1 |
| 5 | The black water looks like water | D4 |
| 6 | The header needs two people for as long as two are standing | A2 |
| 7 | The objective bar never lies, and the last water comes close enough to be seen | A3, D3 |
| 8 | Filter wheels face the player, on real operating stands | B4 |
| 9 | Needles and lamps on the machines replace the black boards on sticks | B5, C2 |
| 10 | Wear where hands and water have been, not one stain in a grid | E1 |

**Models:** 228 kinds of object judged. Keep 111, fix 51, replace 60, remove 6.

**Waiting for the owners:** the six questions at the top of the plan, and the sign choice A, B or C (`R59_floor3_signs.md`).

## How this was checked
- **Code:** every Floor 3 script read. The live scripts match git, except three shared files that do not change these findings.
- **Measured in Studio, Edit mode:** all 7,709 parts, 689 meshes, 112 lights, 133 labels, overlaps and gaps, walking distances by the game's pathfinder.
- **Pictures:** 23 real game pictures from 22 December (`R59_shots/`, `R53_playtest_shots/`), and 50 room views plus 263 object pictures **rebuilt in Blender** from the real models, positions and textures (`R60_floor3/rooms`, `props`). Studio drew no frames on 23 December, so this audit has no new game captures.
- **Played before:** two solo playtests on 22 December by the `floor3` session (`R53_playtest.md`, `R58_floor3_revive.md`). This audit did not play the floor itself.
- **Council:** five independent playthroughs from an evidence pack (`R60_floor3_council.md`). Every claim was checked before it was used.

**V** = verified in code or by measurement. **P** = seen in a picture. **I** = inferred.
Severity: **S1** stops a player or loses a first-timer. **S2** confuses or bores. **S3** rough edge.

## The floor as it plays now
Solo, following the bar. Clock worked out from measured walks at walking speed.

| Step | The bar says | What happens | About |
|---|---|---|---|
| Landing | Talk to Marty | Five replies, then the way opens | 0:00 to 0:35 |
| Dosing | Set the dose on the dosing pump from the shift log; Shut the valve | One window, then the film, the lamp and three turns | 0:35 to 1:30 |
| Fan | Start the extract fan in the fan room | Three strokes and one timed press | 1:30 to 1:50 |
| Samples | Fill both sample taps: chemical store, pump room | Far west, far east, back up to the lab, one window, 14 s of standing | 1:50 to 3:55 |
| Filters | Shut filter 1 next. The order is on the board | Five holds, about 630 studs | 3:55 to 4:55 |
| Filter 4 | Filter 4 is overflowing | Lamp switch, four heaves between surges | 4:55 to 5:30 |
| Power | Reset the breakers at motor control in order | Four holds in the dark, order on small boards | 5:30 to 6:10 |
| Bypass | Pump the header, take the key, turn the wheel | Mezzanine, hatch, three holds of .8 s | 6:10 to 7:05 |
| Out | Get back up to the lift and go down | Marty at the glass, the cut, the lamps die, walk out | 7:05 to 8:00 |

## Findings

### Pace and jobs
| ID | Sev | Finding | Evidence | What the player meets | |
|---|---|---|---|---|---|
| F3-01 | S1 | The floor is mostly walking | 3,320 studs = 277 s, against 34 holds = 27 s | Long empty walks, then a second of work | V |
| F3-02 | S1 | The filter order has no decision in it | `Level3Floor:_Publish` names the next filter and outlines its stand | The board is decoration. Five identical holds | V |
| F3-03 | S1 | Breakers punish what the filters just taught | All four are outlined, but a drawn order counts. The order is only on the four small boards; the label on the big sign is hidden | Pull the nearest glowing one, everything resets, in the dark | V |
| F3-04 | S1 | The climax takes 2.4 s | `Step.Wheel` 3 turns, `Holds.Step` .3 + .5 | The point of the whole floor is shorter than the fan | V |
| F3-05 | S2 | The sample trip | 391 + 321 + 312 studs, 14 s of waiting (`Analyse.Seconds`) | The dullest two minutes | V |
| F3-06 | S2 | The samples give no answer | `AnalyserResult` is written and never shown. Bottles do not appear in the hands | "I did the homework and never got the grade" | V |
| F3-07 | S2 | One verb | Valve, fan, stands, heave, breakers, pump and wheel are one .8 s hold | G1 fails at filters, Filter 4 and power | V |
| F3-08 | S2 | Two floors running end in ordered breakers | Floor 4 five, Floor 3 four | The same puzzle again | V |
| F3-09 | S2 | The shuffle decides the walk | Five filters cost 279 to 664 studs | Two crews get very different floors | V |
| F3-10 | S2 | No filter plant job on a filter plant | No backwash, although blower and wash pumps stand on the floor | The floor is not true to its name | V |
| F3-11 | S3 | 11.8 s without an outline in dosing | Film must first reach the lamp | Some will think it broke. It is also the lesson: keep it, watch it in a test | V |
| F3-12 | S3 | The fan has no stated reason | The bar never says why; fumes cost nothing because `FumeZone` is missing | One more errand | V |

### Crew
| ID | Sev | Finding | Evidence | What the player meets | |
|---|---|---|---|---|---|
| F3-13 | S1 | The two-player job rewards walking away | `_HeaderAlone` latches for good when one player at most is within 40 studs of pump or wheel, 132 studs apart | A pair pumps once, one walks, done | V in code, not seen with two players |
| F3-14 | S2 | Three of four players watch | One worker at the fan, analyser, filters and breakers | Joking around while one works | V |
| F3-15 | S3 | The best scene misses good crews | `TimeSlip.canRun` needs a player on the mezzanine in the bypass stage | Whoever goes straight to the wheel never sees 1974 | V |
| F3-16 | S2 | The lift can leave before the payoff | The floor completes 10.7 s after the wheel, before the cut | The ending is lost | V in code |
| F3-17 | S2 | The key can drop out of reach in the hatch | Multiplayer audit, still open | The floor stops for a crew | V in code |

### Words
| ID | Sev | Finding | Evidence | |
|---|---|---|---|---|
| F3-18 | S1 | The objective bar lies | Beat `lie`: "Go back to the lift" for 6 s. The true last order is almost the same sentence. About half of players get it | V |
| F3-19 | S2 | The last scare plays behind the crew | The hatch is 22 studs from the stair, about 2 s of walking. The black water starts 150 studs behind them and needs 20 s | V |
| F3-20 | S3 | "Fill both sample taps" | Bottles are filled, at taps | V |
| F3-21 | S3 | "Get back up to the lift and go down" | Two directions in one line | V |
| F3-22 | S3 | "Your arms were black" | Nothing on Floor 4 shows it any more | V |
| F3-23 | S3 | Written lines that never play | KeyIn, TapDone, UnderFilm, the analyser result, tapes T2 to T7, both Shift Change lines (`_ShiftTape` returns at once since 13 December, Ryan: one radio line only) | V |

### Scares
| ID | Sev | Finding | Evidence | |
|---|---|---|---|---|
| F3-24 | S1 | The black water looks like a fault | Flat, pure black, square corners (`film_left_of_skid.jpg`) | P |
| F3-25 | S2 | Five scares are sent and always dropped | sweep, window, crawl, scream, reflect sit in the client's cut list | V |
| F3-26 | S3 | One of six personal beats can never play | `bed` is capped at 0, so half of the players lose a slot | V |
| F3-27 | S3 | HIDE is offered when nobody can hunt | Closets open from Filter 4 to the end; hunts only in Filter 4 and Power | V |
| F3-44 | S2 | Nobody says what HIDE is for | The prompt appears at Filter 4, no line on the floor mentions hiding or the roof (council) | V |
| F3-28 | S3 | After a solo catch the threat may be over | 60 to 90 s without him, and hunts live in two short stages | V numbers, I effect |
| F3-29 | S3 | He can stay on the roof ladder for good | `OnStage` skips a catch already running, and nothing steps him once the floor is complete | V in code, unlikely |

### Rooms and models
| ID | Sev | Finding | Evidence | Bar | |
|---|---|---|---|---|---|
| F3-30 | S1 | The bypass chamber is empty | No pipe, no valve, no water. A wheel on a post | L1 L3 L8 | V |
| F3-31 | S2 | All six filter wheels face the wall | Wheel 1.65 studs from the basin, post towards the player. The bypass wheel too | G3 | V |
| F3-32 | S2 | One stain in a grid | 42 colour pictures for the whole floor (`hall_W`, `tanks`, `R59_shots/06`) | M4 | P |
| F3-33 | S2 | Side rooms are halls with bare centres | Lab 81 x 50 with one bench island, office 71 x 51 without a desk | L4 | P |
| F3-34 | S2 | Job gauges are black boards on sticks | 16 plain blocks. PRESSURE hides its own valve | L1 L2 | P |
| F3-35 | S2 | The fan starter is a grey block with a pink cube | `props/00_FanStarter.jpg` | L2 M1 | P |
| F3-36 | S2 | Breakers have nothing to grip | Flat cabinet fronts (`motor_W1`) | M1 | P |
| F3-37 | S3 | The bypass hatch is a small dark hole | No kerb, cover or lamp. The big hanging sign carries it, and that sign is due to shrink | G2 | P |
| F3-38 | S3 | Machines from the wrong decade | Reverse osmosis, UV, variable speed drive, UPS, on a floor dated 1974 | L1 | P |
| F3-39 | S3 | Hall walls are one dark streak 50 studs high | `hall_W` | L4 | P |
| F3-40 | S3 | The header console is one grey cabinet among many, its screen is blank | `ChamberMonitor` missing | L1 | V |

### Screens and technique
| ID | Sev | Finding | Evidence | |
|---|---|---|---|---|
| F3-41 | S2 | Windows are too small for a phone | Close button 22 px, text 10 to 14 px, gauge labels 8 to 12 px | V |
| F3-42 | S2 | 2.79 million triangles | Floor 4 has 1.64 million. 253 duct flanges alone are 255,000 | V |
| F3-43 | S3 | Leftover job parts | `TankValve1-3`, `PitPump1-3`, `SampleTap3` still in the interactables folder | V |

## Floor 3 beside the other floors
The full table is in `R56_floor4_audit.md` (X1 to X22). What it asks of Floor 3:

| Subject | Floor 3 | Others | Which side is right |
|---|---|---|---|
| Working on the prop | 10 of 12 jobs in the room | Floor 4: windows | Floor 3 |
| Breakers in order | Four | Floor 4: five | Floor 4 keeps them, Floor 3 drops the order |
| Outlines | One step at a time, except the breakers | Floor 5: one | One rule: what is outlined may be used now |
| Objective text | Sentence case, most give no reason | Floor 5 gives the reason first | Floor 5 |
| Room signs | Boards 8.6 studs wide | Floors 4 and 2: small plates | Small plates (R59) |
| Light | Warm pools in the dark | Floor 4: even | Floor 3 |
| Marty | A supervisor with true advice | Floor 4: no work to give | Floor 3 |
| Props | Repeated stain | Floor 2, room 1: own wear | Floor 2 |
| Dates | 1974 everywhere, some 1990s machines | Floor 4: 1987 | 1974 here, remove the late machines |

## Rooms against the bar
P pass, F fail, ? not judged. Lines from `R56_floor4/bar.md`. Light, sound and movement (L5, L6, L8) need the game itself.

| Room | L1 purpose | L2 no blocks | L3 pipes | L4 layers | M4 wear | M7 fit | G2 goal | G3 no snags |
|---|---|---|---|---|---|---|---|---|
| Landing | P | P | P | P | P | P | P | P |
| Concourse | P | P | P | F | F | P | P | P |
| Dosing room | P | F gauge | P | F | F | P | P | F board |
| Fan room | P | F starter | P | F | F | P | F | P |
| Lab | P | P | P | F | P | P | P | P |
| Site office | F | P | P | F | F | P | P | P |
| Treatment hall | P | F gauges | P | P | F | P | F | F wheels |
| Chemical store | P | P | P | F | F | P | P | P |
| Pump room | P | P | P | F | F | P | P | P |
| Pump pit | P | P | P | P | P | P | P | P |
| Mezzanine | F | F gauge | P | F | F | P | F | P |
| Bypass chamber | F | F booth | F | F | F | P | P | F wheel |

## Score
| Category | Out of | Score | Why |
|---|---|---|---|
| Gameplay and jobs | 15 | 7 | Dosing and Filter 4 are good. The middle is errands, the climax is 2.4 s |
| Content and completeness | 15 | 10 | Playable from lift to lift. The samples and the chamber lead nowhere |
| Horror and atmosphere | 15 | 11 | A monster of its own, the booth, 1974. The water looks like a fault |
| Environment art | 15 | 8 | Sharp, clean, well shaped. One stain everywhere, bare centres |
| Characters and animation | 10 | 6 | Landing and booth are strong. The hunt was not seen in this audit |
| Audio | 8 | 4 | One tone per room. Nobody has judged the mix. Several stand-in sounds |
| UI and onboarding | 7 | 4 | Clear bar and outlines, one lie, one trap, phone sizes |
| Technical quality | 8 | 5 | Checks exist and pass, 14 of 14. Heavy geometry, frame rate unknown |
| Co-op and replay | 7 | 3 | Beats differ per run. One pair job, and it can switch itself off |
| **Total** | **100** | **58** | |

## Every model

Paths start at `Workspace.BlackwaterAuthoring.Level3`. Judged on 23 December (Game v1873) from the Blender rebuild, not in game light. Sharpness is texture pixels per stud, lowest to highest. Copies are counted by part name and are approximate. The Plan column names the item in the action plan.

Kinds: keep 111, replace 60, fix 51, remove 6. Total 228.

| Verdict | Object | Copies | First path | Built from | px/stud | Why | Bar line | Plan | Picture |
|---|---|---|---|---|---|---|---|---|---|
| **replace** | `SampleSink` | 3 | `06_Props.Pumps.SampleSink3` | mesh | 240 to 492 | Laboratory sink on legs, no pipe in, no drain out. A works sample point is a row of labelled taps over a trough | L1 L3 | B3 | R60_floor3/props/06_SampleSink.jpg |
| **replace** | `BedStand` | 6 | `06_Props.Hall.BedStand4` | mesh | 977 to 1024 | Plain post with a cap. A filter operating pedestal has a gearbox, a rising spindle, a position scale and a name plate | M1 M4 | B4 | R60_floor3/props/06_BedStand.jpg |
| **replace** | `BypassStandModel` | 1 | `06_Props.Chamber.BypassStandModel` | mesh | 981 to 1024 | Plain post with a cap. A filter operating pedestal has a gearbox, a rising spindle, a position scale and a name plate | M1 M4 | B4 | R60_floor3/props/06_BypassStandModel.jpg |
| **replace** | `Gauge` | 1 | `07_StepGauges.GaugeF4` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_Gauge.jpg |
| **replace** | `GaugeBreaker` | 1 | `07_StepGauges.GaugeBreaker1` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeBreaker.jpg |
| **replace** | `GaugeDosing` | 1 | `07_StepGauges.GaugeDosing` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeDosing.jpg |
| **replace** | `GaugeDosingBracket` | 1 | `07_StepGauges.GaugeDosingBracket` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeDosingBracket.jpg |
| **replace** | `GaugeDosingPost` | 1 | `07_StepGauges.GaugeDosingPost` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeDosingPost.jpg |
| **replace** | `GaugeF4Bracket` | 1 | `07_StepGauges.GaugeF4Bracket` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeF4Bracket.jpg |
| **replace** | `GaugeFan` | 1 | `07_StepGauges.GaugeFan` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeFan.jpg |
| **replace** | `GaugeFanBracket` | 1 | `07_StepGauges.GaugeFanBracket` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeFanBracket.jpg |
| **replace** | `GaugeHeader` | 1 | `07_StepGauges.GaugeHeader` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeHeader.jpg |
| **replace** | `GaugeHeaderBracket` | 1 | `07_StepGauges.GaugeHeaderBracket` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeHeaderBracket.jpg |
| **replace** | `GaugeWheel` | 1 | `07_StepGauges.GaugeWheel` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeWheel.jpg |
| **replace** | `GaugeWheelBracket` | 1 | `07_StepGauges.GaugeWheelBracket` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeWheelBracket.jpg |
| **replace** | `GaugeWheelPost` | 1 | `07_StepGauges.GaugeWheelPost` | blocks | tiled material | Flat black board on a stick or bracket. Nothing else in the plant looks like it, and the breaker boards cover the cabinet's own windows | L1 L2 | B5 | R60_floor3/props/07_GaugeWheelPost.jpg |
| **replace** | `F3Analyser` | 1 | `06_Props.Lab.F3Analyser` | mesh | 487 to 1023 | Kiosk with a flat screen and a keypad, for a job dated 1974 | L1 | C1 | R60_floor3/props/06_F3Analyser.jpg |
| **replace** | `BedBoard` | 1 | `06_Props.Hall.BedBoard` | mesh | 1022 to 1024 | White panel with five typed lines. The period answer is a lamp panel that shows each filter's state | L1 | C2 | R60_floor3/props/06_BedBoard.jpg |
| **replace** | `BoothBulb` | 1 | `15_R45.Booth.BoothBulb` | blocks | tiled material | Booth of seven slabs, concrete that reads as planks | L2 M4 | D1 | R60_floor3/props/15_BoothBulb.jpg |
| **replace** | `BoothWallS_High` | 1 | `15_R45.Booth.BoothWallS_High` | blocks | tiled material | Booth of seven slabs, concrete that reads as planks | L2 M4 | D1 | R60_floor3/props/15_BoothWallS_High.jpg |
| **replace** | `BoothWallS_L` | 1 | `15_R45.Booth.BoothWallS_L` | blocks | tiled material | Booth of seven slabs, concrete that reads as planks | L2 M4 | D1 | R60_floor3/props/15_BoothWallS_L.jpg |
| **replace** | `BoothWallS_Low` | 1 | `15_R45.Booth.BoothWallS_Low` | blocks | tiled material | Booth of seven slabs, concrete that reads as planks | L2 M4 | D1 | R60_floor3/props/15_BoothWallS_Low.jpg |
| **replace** | `BoothWallS_R` | 1 | `15_R45.Booth.BoothWallS_R` | blocks | tiled material | Booth of seven slabs, concrete that reads as planks | L2 M4 | D1 | R60_floor3/props/15_BoothWallS_R.jpg |
| **replace** | `BoothWallW` | 1 | `15_R45.Booth.BoothWallW` | blocks | tiled material | Booth of seven slabs, concrete that reads as planks | L2 M4 | D1 | R60_floor3/props/15_BoothWallW.jpg |
| **replace** | `BoothWindow` | 1 | `15_R45.Booth.BoothWindow` | blocks | tiled material | Booth of seven slabs, concrete that reads as planks | L2 M4 | D1 | R60_floor3/props/15_BoothWindow.jpg |
| **replace** | `BoothWindowFrame` | 4 | `15_R45.Booth.BoothWindowFrame` | blocks | tiled material | Booth of seven slabs, concrete that reads as planks | L2 M4 | D1 | R60_floor3/props/15_BoothWindowFrame.jpg |
| **replace** | `F3KeyHook` | 4 | `06_Props.OfficeFill.F3KeyHook` | mesh | 490 to 992 | Board of 1.6 studs with one white peg, for the key the whole floor waits on | G2 | D2 | R60_floor3/props/06_F3KeyHook.jpg |
| **replace** | `HeaderConsole` | 1 | `06_Props.Mezzanine.HeaderConsole` | mesh | 427 to 511 | Grey box with one black disc. This is the pump half of the final job | L1 M4 | D2 | R60_floor3/props/06_HeaderConsole.jpg |
| **replace** | `HeaderMonitor` | 1 | `06_Props.Mezzanine.HeaderMonitor` | blocks | tiled material | Grey box with one black disc. This is the pump half of the final job | L1 M4 | D2 | R60_floor3/props/06_HeaderMonitor.jpg |
| **replace** | `KeyHook` | 1 | `06_Props.Mezzanine.KeyHook` | mesh | tiled material | Board of 1.6 studs with one white peg, for the key the whole floor waits on | G2 | D2 | R60_floor3/props/06_KeyHook.jpg |
| **replace** | `PumpLever` | 1 | `06_Props.Mezzanine.PumpLever` | mesh | 485 to 1009 | Grey box with one black disc. This is the pump half of the final job | L1 M4 | D2 | R60_floor3/props/06_PumpLever.jpg |
| **replace** | `FanPilot` | 1 | `00_Kept.Fan.FanPilot` | blocks | tiled material | Plain grey block with a pink cube on top: the machine the player starts | L2 M1 | E3 | R60_floor3/props/00_FanPilot.jpg |
| **replace** | `FanStarter` | 1 | `00_Kept.Fan.FanStarter` | blocks | tiled material | Plain grey block with a pink cube on top: the machine the player starts | L2 M1 | E3 | R60_floor3/props/00_FanStarter.jpg |
| **replace** | `Base` | 4 | `15_R45.SumpLamp.Base` | blocks | tiled material | Bare rod with a block foot for a work lamp | L2 | E4 | R60_floor3/props/15_Base.jpg |
| **replace** | `Bulb` | 5 | `15_R45.SumpLamp.Bulb` | blocks | tiled material | Bare rod with a block foot for a work lamp | L2 | E4 | R60_floor3/props/15_Bulb.jpg |
| **replace** | `Duct` | 4 | `Ventilation.VentRoute31_FanRoomToDosing.Duct` | blocks | tiled material | Plain blocks with a spangle pattern far too large | L2 M4 | E4 | R60_floor3/props/Ve_Duct.jpg |
| **replace** | `Duct` | 4 | `06_Props.Entry.Services.Duct` | blocks | tiled material | Plain blocks with a spangle pattern far too large | L2 M4 | E4 | R60_floor3/props/06_Duct.jpg |
| **replace** | `DuctBand` | 17 | `06_Props.Entry.Services.DuctBand` | blocks | tiled material | Plain blocks with a spangle pattern far too large | L2 M4 | E4 | R60_floor3/props/06_DuctBand.jpg |
| **replace** | `DuctCollar` | 1 | `06_Props.FanRoomFill.DuctCollar` | blocks | tiled material | Plain blocks with a spangle pattern far too large | L2 M4 | E4 | R60_floor3/props/06_DuctCollar.jpg |
| **replace** | `DuctGrille` | 3 | `06_Props.Entry.Services.DuctGrille_R53` | mesh | 183 to 183 | Plain blocks with a spangle pattern far too large | L2 M4 | E4 | R60_floor3/props/06_DuctGrille.jpg |
| **replace** | `DuctRiser` | 1 | `06_Props.FanRoomFill.DuctRiser` | blocks | tiled material | Plain blocks with a spangle pattern far too large | L2 M4 | E4 | R60_floor3/props/06_DuctRiser.jpg |
| **replace** | `DuctRun` | 1 | `06_Props.FanRoomPlant.DuctRun` | blocks | tiled material | Plain blocks with a spangle pattern far too large | L2 M4 | E4 | R60_floor3/props/06_DuctRun.jpg |
| **replace** | `F3EyewashWall` | 16 | `06_Props.Entry.F3EyewashWall` | mesh | 483 to 511 | Yellow post with an unclear head, blank plate above | M1 M4 | E4 | R60_floor3/props/06_F3EyewashWall.jpg |
| **replace** | `F3GaugeBoard` | 38 | `06_Props.Entry.F3GaugeBoard` | mesh | 493 to 1004 | Three dials without faces | M4 L8 | E4 | R60_floor3/props/06_F3GaugeBoard.jpg |
| **replace** | `F3WallPhone` | 2 | `06_Props.Entry.F3WallPhone` | mesh | 245 to 510 | Meant as a telephone, reads as a black screen on a pole. No handset | M1 | E4 | R60_floor3/props/06_F3WallPhone.jpg |
| **replace** | `Pole` | 4 | `15_R45.SumpLamp.Pole` | blocks | tiled material | Bare rod with a block foot for a work lamp | L2 | E4 | R60_floor3/props/15_Pole.jpg |
| **replace** | `SwitchFoot` | 1 | `15_R45.HatchLampSwitch.SwitchFoot` | blocks | tiled material | Bare rod with a block foot for a work lamp | L2 | E4 | R60_floor3/props/15_SwitchFoot.jpg |
| **replace** | `SwitchPost` | 1 | `15_R45.HatchLampSwitch.SwitchPost` | blocks | tiled material | Bare rod with a block foot for a work lamp | L2 | E4 | R60_floor3/props/15_SwitchPost.jpg |
| **replace** | `F3WallSign` | 7 | `06_Props.Entry.Services.F3WallSign` | mesh | 511 to 512 | Rusted sheet with large text. The sign proposal R59 already covers it | L1 | F1 | R60_floor3/props/06_F3WallSign.jpg |
| **replace** | `F3ZoneSign` | 15 | `06_Props.Entry.Services.F3ZoneSign` | mixed | 510 to 512 | Rusted sheet with large text. The sign proposal R59 already covers it | L1 | F1 | R60_floor3/props/06_F3ZoneSign.jpg |
| **replace** | `IdPlate` | 10 | `06_Props.Wayfinding.IdPlate` | blocks | tiled material | Rusted sheet with large text. The sign proposal R59 already covers it | L1 | F1 | R60_floor3/props/06_IdPlate.jpg |
| **replace** | `LabelPlate` | 3 | `15_R45.HatchLampSwitch.LabelPlate` | blocks | tiled material | Rusted sheet with large text. The sign proposal R59 already covers it | L1 | F1 | R60_floor3/props/15_LabelPlate.jpg |
| **replace** | `Plaque_Level` | 1 | `15_R45.SafetySigns.Plaque_Level3` | blocks | tiled material | Rusted sheet with large text. The sign proposal R59 already covers it | L1 | F1 | R60_floor3/props/15_Plaque_Level.jpg |
| **replace** | `Sign_Dosing` | 1 | `15_R45.SafetySigns.Sign_Dosing` | blocks | tiled material | Rusted sheet with large text. The sign proposal R59 already covers it | L1 | F1 | R60_floor3/props/15_Sign_Dosing.jpg |
| **replace** | `Sign_FanRoom` | 1 | `15_R45.SafetySigns.Sign_FanRoom` | blocks | tiled material | Rusted sheet with large text. The sign proposal R59 already covers it | L1 | F1 | R60_floor3/props/15_Sign_FanRoom.jpg |
| **replace** | `Sign_Lab` | 1 | `15_R45.SafetySigns.Sign_Lab` | blocks | tiled material | Rusted sheet with large text. The sign proposal R59 already covers it | L1 | F1 | R60_floor3/props/15_Sign_Lab.jpg |
| **replace** | `Sign_Office` | 1 | `15_R45.SafetySigns.Sign_Office` | blocks | tiled material | Rusted sheet with large text. The sign proposal R59 already covers it | L1 | F1 | R60_floor3/props/15_Sign_Office.jpg |
| **replace** | `Sign_PumpRoom` | 1 | `15_R45.SafetySigns.Sign_PumpRoom` | blocks | tiled material | Rusted sheet with large text. The sign proposal R59 already covers it | L1 | F1 | R60_floor3/props/15_Sign_PumpRoom.jpg |
| **replace** | `Sign_Store` | 1 | `15_R45.SafetySigns.Sign_Store` | blocks | tiled material | Rusted sheet with large text. The sign proposal R59 already covers it | L1 | F1 | R60_floor3/props/15_Sign_Store.jpg |
| **replace** | `HatRail` | 1 | `17_Anomalies.B.HatRail` | blocks | tiled material | Hats built from blocks. Held: Ryan has a rail of his own waiting | L2 | none | R60_floor3/props/17_HatRail.jpg |
| **remove** | `F3AnalyserRack` | 1 | `06_Props.MezzPlant.F3AnalyserRack` | mesh | 250 to 512 | Later technology than the story day of 4 March 1974 and the works of 1962 | L1 | E2 | R60_floor3/props/06_F3AnalyserRack.jpg |
| **remove** | `F3RORack` | 4 | `06_Props.SideFill.F3RORack` | mesh | 237 to 512 | Later technology than the story day of 4 March 1974 and the works of 1962 | L1 | E2 | R60_floor3/props/06_F3RORack.jpg |
| **remove** | `F3Turbidimeter` | 1 | `06_Props.LabFill.F3Turbidimeter` | mesh | 765 to 765 | Later technology than the story day of 4 March 1974 and the works of 1962 | L1 | E2 | R60_floor3/props/06_F3Turbidimeter.jpg |
| **remove** | `F3UPSCabinet` | 1 | `06_Props.MezzPlant.F3UPSCabinet` | mesh | 256 to 511 | Later technology than the story day of 4 March 1974 and the works of 1962 | L1 | E2 | R60_floor3/props/06_F3UPSCabinet.jpg |
| **remove** | `F3UVSkid` | 5 | `06_Props.HallFill2.F3UVSkid` | mesh | 245 to 507 | Later technology than the story day of 4 March 1974 and the works of 1962 | L1 | E2 | R60_floor3/props/06_F3UVSkid.jpg |
| **remove** | `F3VFDPanel` | 1 | `06_Props.FanRoomPlant.F3VFDPanel` | mesh | 250 to 509 | Later technology than the story day of 4 March 1974 and the works of 1962 | L1 | E2 | R60_floor3/props/06_F3VFDPanel.jpg |
| **fix** | `BedWheel` | 6 | `06_Props.Hall.BedWheel3` | mesh | 481 to 481 | Right wheel, wrong side: it faces the basin wall behind its own post | G2 G3 | B4 | R60_floor3/props/06_BedWheel.jpg |
| **fix** | `BypassWheelModel` | 1 | `06_Props.Chamber.BypassWheelModel` | mesh | 481 to 481 | Right wheel, wrong side: it faces the basin wall behind its own post | G2 G3 | B4 | R60_floor3/props/06_BypassWheelModel.jpg |
| **fix** | `DosingWheel` | 1 | `06_Props.Dosing.DosingWheel` | mixed | tiled material | Right wheel, wrong side: it faces the basin wall behind its own post | G2 G3 | B4 | R60_floor3/props/06_DosingWheel.jpg |
| **fix** | `F3AirHandler` | 1 | `06_Props.FanRoomFill.F3AirHandler` | mesh | 256 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3AirHandler.jpg |
| **fix** | `F3BeltPress` | 1 | `06_Props.PumpRoomFill.F3BeltPress` | mesh | 235 to 511 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3BeltPress.jpg |
| **fix** | `F3Blower` | 3 | `06_Props.Entry.F3Blower` | mesh | 235 to 511 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3Blower.jpg |
| **fix** | `F3BottleCrate` | 12 | `06_Props.LabFill.F3BottleCrate` | mesh | 256 to 493 | Rust blotches on a plastic crate | M4 | E1 | R60_floor3/props/06_F3BottleCrate.jpg |
| **fix** | `F3BulkTank` | 3 | `06_Props.BigPlant.TankFarm.F3BulkTank` | mesh | 241 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3BulkTank.jpg |
| **fix** | `F3CentrifugalFan` | 1 | `06_Props.FanRoomPlant.F3CentrifugalFan` | mesh | 251 to 511 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3CentrifugalFan.jpg |
| **fix** | `F3ChemTank` | 3 | `06_Props.BigPlant.Dressing.F3ChemTank` | mesh | 484 to 1002 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3ChemTank.jpg |
| **fix** | `F3Compressor` | 3 | `06_Props.Entry.F3Compressor` | mesh | 246 to 511 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3Compressor.jpg |
| **fix** | `F3CoolingCoil` | 1 | `06_Props.FanRoomPlant.F3CoolingCoil` | mesh | 244 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3CoolingCoil.jpg |
| **fix** | `F3DamperSection` | 1 | `06_Props.FanRoomPlant.F3DamperSection` | mesh | 487 to 511 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3DamperSection.jpg |
| **fix** | `F3DayTank` | 11 | `06_Props.Entry.F3DayTank` | mesh | 245 to 505 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3DayTank.jpg |
| **fix** | `F3DosingPumpSkid` | 1 | `06_Props.MezzPlant.F3DosingPumpSkid` | mesh | 247 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3DosingPumpSkid.jpg |
| **fix** | `F3DuctSilencer` | 1 | `06_Props.FanRoomPlant.F3DuctSilencer` | mesh | 510 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3DuctSilencer.jpg |
| **fix** | `F3Evaporator` | 1 | `06_Props.Entry.F3Evaporator` | mesh | 244 to 511 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3Evaporator.jpg |
| **fix** | `F3FilterBank` | 1 | `06_Props.FanRoomPlant.F3FilterBank` | mesh | 440 to 511 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3FilterBank.jpg |
| **fix** | `F3FumeHood` | 2 | `06_Props.LabFill.F3FumeHood` | mesh | 492 to 1023 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3FumeHood.jpg |
| **fix** | `F3HorizTank` | 4 | `06_Props.CentreFill.F3HorizTank` | mesh | 242 to 511 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3HorizTank.jpg |
| **fix** | `F3IBC` | 1 | `06_Props.Entry.F3IBC` | mesh | 200 to 1020 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3IBC.jpg |
| **fix** | `F3JunctionBox` | 59 | `06_Props.WallDress.F3JunctionBox` | mesh | 495 to 1024 | Louvre wears rust in a grid | M4 | E1 | R60_floor3/props/06_F3JunctionBox.jpg |
| **fix** | `F3LabFridge` | 6 | `06_Props.Entry.F3LabFridge` | mesh | 501 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3LabFridge.jpg |
| **fix** | `F3LouvreVent` | 13 | `06_Props.WallDress.F3LouvreVent` | mesh | 512 to 1024 | Louvre wears rust in a grid | M4 | E1 | R60_floor3/props/06_F3LouvreVent.jpg |
| **fix** | `F3MixTank` | 2 | `06_Props.HallFill.F3MixTank` | mesh | 245 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3MixTank.jpg |
| **fix** | `F3PartsWasher` | 1 | `06_Props.MezzPlant.F3PartsWasher` | mesh | 244 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3PartsWasher.jpg |
| **fix** | `F3PolymerUnit` | 4 | `06_Props.Entry.F3PolymerUnit` | mesh | 249 to 511 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3PolymerUnit.jpg |
| **fix** | `F3PressureVessel` | 14 | `06_Props.MezzFill.F3PressureVessel` | mesh | 492 to 1005 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3PressureVessel.jpg |
| **fix** | `F3Scrubber` | 1 | `06_Props.BigPlant.SouthStrip.F3Scrubber` | mesh | 255 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3Scrubber.jpg |
| **fix** | `F3Silo` | 1 | `06_Props.StoreFill.F3Silo` | mesh | 246 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3Silo.jpg |
| **fix** | `F3Skip` | 2 | `06_Props.PumpRoomFill.F3Skip` | mesh | 499 to 511 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3Skip.jpg |
| **fix** | `F3SludgeScrew` | 1 | `06_Props.PumpRoomFill.F3SludgeScrew` | mesh | 238 to 507 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3SludgeScrew.jpg |
| **fix** | `F3SpillBin` | 9 | `06_Props.Entry.F3SpillBin` | mesh | 1019 to 1019 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3SpillBin.jpg |
| **fix** | `F3SpillKit` | 1 | `06_Props.MezzPlant.F3SpillKit` | mesh | 246 to 511 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3SpillKit.jpg |
| **fix** | `F3Transformer` | 7 | `06_Props.MezzFill.F3Transformer` | mesh | 255 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3Transformer.jpg |
| **fix** | `F3TreatVessel` | 8 | `06_Props.HallFill2.F3TreatVessel` | mesh | 242 to 512 | Good shape. One brown blot repeats in a grid over the whole body; no wear where wear belongs | M4 | E1 | R60_floor3/props/06_F3TreatVessel.jpg |
| **fix** | `FanHousing` | 1 | `00_Kept.Fan.FanHousing` | mesh | 81 to 81 | Flat bar blades without twist, 81 px per stud: the hero of the fan room | M2 M6 | E3 | R60_floor3/props/00_FanHousing.jpg |
| **fix** | `FanRotor` | 1 | `00_Kept.Fan.FanRotor` | mesh | tiled material | Flat bar blades without twist, 81 px per stud: the hero of the fan room | M2 M6 | E3 | R60_floor3/props/00_FanRotor.jpg |
| **fix** | `Closet_Concourse` | 1 | `06_Props.HideSpots.Closet_Concourse` | mesh | 492 to 512 | Eight copies of one grey electrical cabinet. Nothing says a person fits in, and it matches the UPS and control cabinets beside it | G2 | E4 | R60_floor3/props/06_Closet_Concourse.jpg |
| **fix** | `Closet_FanRoom` | 1 | `06_Props.HideSpots.Closet_FanRoom` | mesh | tiled material | Eight copies of one grey electrical cabinet. Nothing says a person fits in, and it matches the UPS and control cabinets beside it | G2 | E4 | R60_floor3/props/06_Closet_FanRoom.jpg |
| **fix** | `Closet_HallW` | 1 | `06_Props.HideSpots.Closet_HallW` | mesh | tiled material | Eight copies of one grey electrical cabinet. Nothing says a person fits in, and it matches the UPS and control cabinets beside it | G2 | E4 | R60_floor3/props/06_Closet_HallW.jpg |
| **fix** | `Closet_Lab` | 1 | `06_Props.HideSpots.Closet_Lab` | mesh | tiled material | Eight copies of one grey electrical cabinet. Nothing says a person fits in, and it matches the UPS and control cabinets beside it | G2 | E4 | R60_floor3/props/06_Closet_Lab.jpg |
| **fix** | `Closet_Mezz` | 2 | `06_Props.HideSpots.Closet_Mezz2` | mesh | tiled material | Eight copies of one grey electrical cabinet. Nothing says a person fits in, and it matches the UPS and control cabinets beside it | G2 | E4 | R60_floor3/props/06_Closet_Mezz.jpg |
| **fix** | `Closet_Office` | 1 | `06_Props.HideSpots.Closet_Office` | mesh | tiled material | Eight copies of one grey electrical cabinet. Nothing says a person fits in, and it matches the UPS and control cabinets beside it | G2 | E4 | R60_floor3/props/06_Closet_Office.jpg |
| **fix** | `Closet_Pumps` | 1 | `06_Props.HideSpots.Closet_Pumps` | mesh | tiled material | Eight copies of one grey electrical cabinet. Nothing says a person fits in, and it matches the UPS and control cabinets beside it | G2 | E4 | R60_floor3/props/06_Closet_Pumps.jpg |
| **fix** | `Closet_Store` | 1 | `06_Props.HideSpots.Closet_Store` | mesh | tiled material | Eight copies of one grey electrical cabinet. Nothing says a person fits in, and it matches the UPS and control cabinets beside it | G2 | E4 | R60_floor3/props/06_Closet_Store.jpg |
| **fix** | `F3HoseReel` | 20 | `06_Props.Entry.F3HoseReel` | mesh | 495 to 507 | Drum with no hose on it | M1 | E4 | R60_floor3/props/06_F3HoseReel.jpg |
| **fix** | `F3CarboyRack` | 9 | `06_Props.MezzFill.F3CarboyRack` | mesh | 253 to 511 | Good shape, far too many triangles for a repeated small part | R3 | E5 | R60_floor3/props/06_F3CarboyRack.jpg |
| **fix** | `HangerClamp` | 166 | `06_Props.Entry.Services.HangerClamp` | mesh | 186 to 186 | Good shape, far too many triangles for a repeated small part | R3 | E5 | R60_floor3/props/06_HangerClamp.jpg |
| **fix** | `HangerPlate` | 197 | `06_Props.Entry.Services.HangerPlate` | mesh | 281 to 281 | Good shape, far too many triangles for a repeated small part | R3 | E5 | R60_floor3/props/06_HangerPlate.jpg |
| **fix** | `ScrubberDuct` | 1 | `06_Props.BigPlant.PlantPipes.ScrubberDuct` | mixed | 118 to 118 | Good shape, far too many triangles for a repeated small part | R3 | E5 | R60_floor3/props/06_ScrubberDuct.jpg |
| **keep** | `BW3_BulbCage` | 5 | `15_R45.SumpLamp.BW3_BulbCage` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/15_BW3_BulbCage.jpg |
| **keep** | `BackwashPump` | 3 | `06_Props.Pumps.BackwashPump3` | mesh | 495 to 1022 | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_BackwashPump.jpg |
| **keep** | `BoothBulbCage` | 1 | `15_R45.Booth.BoothBulbCage` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/15_BoothBulbCage.jpg |
| **keep** | `Bulkhead` | 2 | `Ventilation.VentRoute35_LabToOffice.Bulkhead` | blocks | tiled material | Works as the crawl entrance: louvre, frame, screws |  |  | R60_floor3/props/Ve_Bulkhead.jpg |
| **keep** | `Bund` | 4 | `06_Props.BigPlant.Chemicals.Bund` | blocks | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_Bund.jpg |
| **keep** | `BypassKey` | 1 | `04_Interactables.BypassKey` | mesh | 983 to 983 | Story prop with its own map |  |  | R60_floor3/props/04_BypassKey.jpg |
| **keep** | `C` | 7 | `06_Props.ConcourseLamps.CB1` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_C.jpg |
| **keep** | `CableTrays` | 90 | `06_Props.BigPlant.Dressing.CableTrays` | mixed | 239 to 249 | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_CableTrays.jpg |
| **keep** | `Clocks` | 4 | `17_Anomalies.B.Clocks` | mesh | 165 to 220 | Story prop with its own map |  |  | R60_floor3/props/17_Clocks.jpg |
| **keep** | `Drop` | 2 | `06_Props.Entry.Services.Drop` | mixed | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_Drop.jpg |
| **keep** | `EmergencyLamp` | 10 | `06_Props.HallLamps.EmergencyLamp` | mesh | 1011 to 1011 | Good light or safety fitting |  |  | R60_floor3/props/06_EmergencyLamp.jpg |
| **keep** | `EmergencyLight_ConcN` | 1 | `06_Props.WallLightsF5.EmergencyLight_ConcN` | mesh | 249 to 507 | Good light or safety fitting |  |  | R60_floor3/props/06_EmergencyLight_ConcN.jpg |
| **keep** | `EmergencyLight_DosN` | 1 | `06_Props.WallLightsF5.EmergencyLight_DosN` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_EmergencyLight_DosN.jpg |
| **keep** | `EmergencyLight_FanN` | 1 | `06_Props.WallLightsF5.EmergencyLight_FanN` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_EmergencyLight_FanN.jpg |
| **keep** | `EmergencyLight_LabN` | 1 | `06_Props.WallLightsF5.EmergencyLight_LabN` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_EmergencyLight_LabN.jpg |
| **keep** | `EmergencyLight_OffS` | 1 | `06_Props.WallLightsF5.EmergencyLight_OffS` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_EmergencyLight_OffS.jpg |
| **keep** | `EmergencyLight_Pump` | 2 | `06_Props.WallLightsF5.EmergencyLight_PumpE1` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_EmergencyLight_Pump.jpg |
| **keep** | `EmergencyLight_Store` | 1 | `06_Props.WallLightsF5.EmergencyLight_StoreW1` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_EmergencyLight_Store.jpg |
| **keep** | `EndA` | 6 | `Ventilation.VentRoute31_FanRoomToDosing.EndA` | mixed | 128 to 128 | Works as the crawl entrance: louvre, frame, screws |  |  | R60_floor3/props/Ve_EndA.jpg |
| **keep** | `EndB` | 6 | `Ventilation.VentRoute31_FanRoomToDosing.EndB` | mixed | tiled material | Works as the crawl entrance: louvre, frame, screws |  |  | R60_floor3/props/Ve_EndB.jpg |
| **keep** | `EyewashStation_Dosing` | 1 | `06_Props.Eyewash.EyewashStation_Dosing` | blocks | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_EyewashStation_Dosing.jpg |
| **keep** | `EyewashStation_Lab` | 1 | `06_Props.Eyewash.EyewashStation_Lab` | blocks | 98 to 283 | Good light or safety fitting |  |  | R60_floor3/props/06_EyewashStation_Lab.jpg |
| **keep** | `F` | 2 | `06_Props.FanRoomLamps.FB2` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_F.jpg |
| **keep** | `F3ActValve` | 1 | `06_Props.Entry.F3ActValve` | mesh | 242 to 509 | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_F3ActValve.jpg |
| **keep** | `F3BackwashPump` | 1 | `06_Props.BigPlant.Dressing.F3BackwashPump` | mesh | tiled material | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_F3BackwashPump.jpg |
| **keep** | `F3BatteryRack` | 1 | `06_Props.MezzPlant.F3BatteryRack` | mesh | 248 to 512 | Good working prop, right scale |  |  | R60_floor3/props/06_F3BatteryRack.jpg |
| **keep** | `F3BigPump` | 5 | `06_Props.BigPlant.PumpsBig.F3BigPump` | mesh | 251 to 512 | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_F3BigPump.jpg |
| **keep** | `F3BinShelf` | 1 | `06_Props.MezzPlant.F3BinShelf` | mesh | 255 to 512 | Good working prop, right scale |  |  | R60_floor3/props/06_F3BinShelf.jpg |
| **keep** | `F3Bollard` | 2 | `06_Props.Entry.F3Bollard` | mesh | 241 to 241 | Good working prop, right scale |  |  | R60_floor3/props/06_F3Bollard.jpg |
| **keep** | `F3BundTray` | 9 | `06_Props.DosingFill.F3BundTray` | mesh | 511 to 512 | Good working prop, right scale |  |  | R60_floor3/props/06_F3BundTray.jpg |
| **keep** | `F3CableDrum` | 5 | `06_Props.PumpRoomFill.F3CableDrum` | mesh | 242 to 510 | Good working prop, right scale |  |  | R60_floor3/props/06_F3CableDrum.jpg |
| **keep** | `F3CableTray` | 116 | `06_Props.Entry.Services.F3CableTray` | mesh | 239 to 249 | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_F3CableTray.jpg |
| **keep** | `F3ChemShelf` | 3 | `06_Props.Entry.F3ChemShelf` | mesh | 291 to 1015 | Good working prop, right scale |  |  | R60_floor3/props/06_F3ChemShelf.jpg |
| **keep** | `F3Chlorinator` | 2 | `06_Props.Entry.F3Chlorinator` | mesh | 165 to 512 | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_F3Chlorinator.jpg |
| **keep** | `F3ControlCab` | 1 | `06_Props.Entry.F3ControlCab` | mesh | 154 to 1024 | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_F3ControlCab.jpg |
| **keep** | `F3DosingSkid` | 1 | `06_Props.Entry.F3DosingSkid` | mesh | 484 to 1023 | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_F3DosingSkid.jpg |
| **keep** | `F3Drum` | 34 | `06_Props.MezzFill.F3Drum` | mesh | 488 to 1005 | Good working prop, right scale |  |  | R60_floor3/props/06_F3Drum.jpg |
| **keep** | `F3DrumDolly` | 1 | `06_Props.Entry.F3DrumDolly` | mesh | 222 to 494 | Good working prop, right scale |  |  | R60_floor3/props/06_F3DrumDolly.jpg |
| **keep** | `F3DrumRack` | 9 | `06_Props.MezzFill.F3DrumRack` | mesh | 479 to 1021 | Good working prop, right scale |  |  | R60_floor3/props/06_F3DrumRack.jpg |
| **keep** | `F3FloorScale` | 1 | `06_Props.Entry.F3FloorScale` | mesh | 245 to 512 | Good working prop, right scale |  |  | R60_floor3/props/06_F3FloorScale.jpg |
| **keep** | `F3Gantry` | 1 | `06_Props.PumpRoomFill.F3Gantry` | mesh | 244 to 502 | Good working prop, right scale |  |  | R60_floor3/props/06_F3Gantry.jpg |
| **keep** | `F3GlassCabinet` | 3 | `06_Props.Entry.F3GlassCabinet` | mesh | 199 to 512 | Good working prop, right scale |  |  | R60_floor3/props/06_F3GlassCabinet.jpg |
| **keep** | `F3HideTable` | 6 | `06_Props.HideTables.F3HideTable` | mesh | 255 to 512 | Good working prop, right scale |  |  | R60_floor3/props/06_F3HideTable.jpg |
| **keep** | `F3HighBay` | 3 | `06_Props.StoreLamps.F3HighBay` | mesh | 955 to 987 | Good light or safety fitting |  |  | R60_floor3/props/06_F3HighBay.jpg |
| **keep** | `F3JarTester` | 4 | `06_Props.LabFill.F3JarTester` | mesh | 571 to 571 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_F3JarTester.jpg |
| **keep** | `F3JibCrane` | 1 | `06_Props.MezzPlant.F3JibCrane` | mesh | 256 to 511 | Good working prop, right scale |  |  | R60_floor3/props/06_F3JibCrane.jpg |
| **keep** | `F3LabBench` | 10 | `06_Props.LabFill.F3LabBench` | mesh | 1014 to 1023 | Good working prop, right scale |  |  | R60_floor3/props/06_F3LabBench.jpg |
| **keep** | `F3Lockers` | 2 | `06_Props.Entry.F3Lockers` | mesh | 139 to 512 | Good working prop, right scale |  |  | R60_floor3/props/06_F3Lockers.jpg |
| **keep** | `F3LureSwitchModel` | 3 | `15_R45.HatchLampSwitch.F3LureSwitchModel` | mesh | 207 to 243 | Good light or safety fitting |  |  | R60_floor3/props/15_F3LureSwitchModel.jpg |
| **keep** | `F3MCC` | 15 | `06_Props.MezzFill.F3MCC` | mesh | 256 to 512 | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_F3MCC.jpg |
| **keep** | `F3OfficeDesk` | 2 | `06_Props.Entry.F3OfficeDesk` | mesh | 192 to 192 | Good working prop, right scale |  |  | R60_floor3/props/06_F3OfficeDesk.jpg |
| **keep** | `F3OpConsole` | 1 | `06_Props.Entry.F3OpConsole` | mesh | 168 to 512 | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_F3OpConsole.jpg |
| **keep** | `F3PalletJack` | 3 | `06_Props.Entry.F3PalletJack` | mesh | 247 to 508 | Good working prop, right scale |  |  | R60_floor3/props/06_F3PalletJack.jpg |
| **keep** | `F3PalletSacks` | 15 | `06_Props.Entry.F3PalletSacks` | mesh | 511 to 998 | Good working prop, right scale |  |  | R60_floor3/props/06_F3PalletSacks.jpg |
| **keep** | `F3PipeRack` | 5 | `06_Props.HallRack.F3PipeRack` | mesh | 256 to 509 | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_F3PipeRack.jpg |
| **keep** | `F3PlatePress` | 1 | `06_Props.PumpRoomFill.F3PlatePress` | mesh | 255 to 511 | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_F3PlatePress.jpg |
| **keep** | `F3RailBed` | 1 | `06_Props.Railings.F3RailBed6` | mesh | 487 to 498 | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_F3RailBed.jpg |
| **keep** | `F3RailMezzE` | 1 | `06_Props.Railings.F3RailMezzE` | mesh | 244 to 511 | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_F3RailMezzE.jpg |
| **keep** | `F3RailMezzW` | 1 | `06_Props.Railings.F3RailMezzW` | mesh | 244 to 511 | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_F3RailMezzW.jpg |
| **keep** | `F3RailPit` | 1 | `06_Props.Railings.F3RailPit` | mesh | 244 to 498 | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_F3RailPit.jpg |
| **keep** | `F3SafetyShower` | 3 | `06_Props.Hall.F3SafetyShower` | mesh | 246 to 511 | Good light or safety fitting |  |  | R60_floor3/props/06_F3SafetyShower.jpg |
| **keep** | `F3SampleBottle` | 8 | `06_Props.LabFill.F3SampleBottle` | mesh | 977 to 986 | Good working prop, right scale |  |  | R60_floor3/props/06_F3SampleBottle.jpg |
| **keep** | `F3SampleSink` | 1 | `06_Props.Lab.F3SampleSink` | mesh | 508 to 508 | Good working prop, right scale |  |  | R60_floor3/props/06_F3SampleSink.jpg |
| **keep** | `F3Scaffold` | 3 | `06_Props.StoreFill.F3Scaffold` | mesh | 244 to 511 | Good working prop, right scale |  |  | R60_floor3/props/06_F3Scaffold.jpg |
| **keep** | `F3SparesRack` | 1 | `06_Props.FanRoomPlant.F3SparesRack` | mesh | 237 to 512 | Good working prop, right scale |  |  | R60_floor3/props/06_F3SparesRack.jpg |
| **keep** | `F3StepLadder` | 1 | `06_Props.Entry.F3StepLadder` | mesh | 167 to 508 | Good working prop, right scale |  |  | R60_floor3/props/06_F3StepLadder.jpg |
| **keep** | `F3TonCylinders` | 4 | `06_Props.DosingFill.F3TonCylinders` | mesh | 229 to 510 | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_F3TonCylinders.jpg |
| **keep** | `F3ToolChest` | 1 | `06_Props.Entry.F3ToolChest` | mesh | 208 to 511 | Good working prop, right scale |  |  | R60_floor3/props/06_F3ToolChest.jpg |
| **keep** | `F3TrenchGrate` | 6 | `06_Props.Entry.Services.F3TrenchGrate` | mesh | 256 to 512 | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_F3TrenchGrate.jpg |
| **keep** | `F3ValveTree` | 2 | `06_Props.HallFill.F3ValveTree` | mesh | 242 to 509 | Clear machine, right for a treatment works |  |  | R60_floor3/props/06_F3ValveTree.jpg |
| **keep** | `F3WallLamp` | 23 | `06_Props.BigPlant.Dressing.F3WallLamp` | mesh | 1005 to 1005 | Good light or safety fitting |  |  | R60_floor3/props/06_F3WallLamp.jpg |
| **keep** | `F3WorkLamp` | 10 | `06_Props.PumpRoomFill.F3WorkLamp` | mesh | 230 to 479 | Good light or safety fitting |  |  | R60_floor3/props/06_F3WorkLamp.jpg |
| **keep** | `F3Workbench` | 1 | `06_Props.Entry.F3Workbench` | mesh | 127 to 512 | Good working prop, right scale |  |  | R60_floor3/props/06_F3Workbench.jpg |
| **keep** | `FanWorkLamp` | 1 | `06_Props.FanRoomLamps.FanWorkLamp` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_FanWorkLamp.jpg |
| **keep** | `FireExtinguisher` | 32 | `06_Props.Extinguishers.FireExtinguisher` | mesh | 482 to 978 | Good light or safety fitting |  |  | R60_floor3/props/06_FireExtinguisher.jpg |
| **keep** | `H` | 24 | `06_Props.HighBays.HB24` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_H.jpg |
| **keep** | `HB` | 6 | `06_Props.HighBays.HBX3` | mixed | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_HB.jpg |
| **keep** | `Hangers` | 12 | `Ventilation.VentRoute31_FanRoomToDosing.Hangers` | blocks | tiled material | Works as the crawl entrance: louvre, frame, screws |  |  | R60_floor3/props/Ve_Hangers.jpg |
| **keep** | `LanePipes` | 4 | `06_Props.HallFill2.LanePipes` | mixed | 281 to 281 | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_LanePipes.jpg |
| **keep** | `Links` | 2 | `06_Props.CentreFill.Links` | mixed | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_Links.jpg |
| **keep** | `MartysRadio` | 1 | `06_Props.MartysThings.MartysRadio` | mixed | 183 to 226 | Story prop with its own map |  |  | R60_floor3/props/06_MartysRadio.jpg |
| **keep** | `MartysTorch` | 1 | `06_Props.MartysThings.MartysTorch` | mixed | 409 to 409 | Story prop with its own map |  |  | R60_floor3/props/06_MartysTorch.jpg |
| **keep** | `Outlet` | 1 | `06_Props.DayTankOutlets.Outlet` | mixed | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_Outlet.jpg |
| **keep** | `OverheadRun` | 5 | `06_Props.Entry.Services.OverheadRun` | mesh | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_OverheadRun.jpg |
| **keep** | `Pipes` | 2 | `06_Props.DosingFill.Pipes` | mixed | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_Pipes.jpg |
| **keep** | `PlantRemembers` | 3 | `17_Anomalies.B.PlantRemembers` | blocks | tiled material | Story prop with its own map |  |  | R60_floor3/props/17_PlantRemembers.jpg |
| **keep** | `PumpDischarge` | 3 | `06_Props.BigPlant.PlantPipes.PumpDischarge` | mixed | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_PumpDischarge.jpg |
| **keep** | `PumpSuction` | 3 | `06_Props.BigPlant.PlantPipes.PumpSuction` | blocks | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_PumpSuction.jpg |
| **keep** | `R45_Balance` | 1 | `06_Props.LabFill.R45_Balance` | mesh | 606 to 606 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_Balance.jpg |
| **keep** | `R45_BuretteStand` | 1 | `06_Props.LabFill.R45_BuretteStand` | mesh | 1102 to 1102 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_BuretteStand.jpg |
| **keep** | `R45_CandleTurbidimeter` | 1 | `06_Props.LabFill.R45_CandleTurbidimeter` | mesh | 661 to 661 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_CandleTurbidimeter.jpg |
| **keep** | `R45_ChartRecorder` | 1 | `06_Props.LabFill.R45_ChartRecorder` | mesh | 464 to 464 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_ChartRecorder.jpg |
| **keep** | `R45_ColonyCounter` | 1 | `06_Props.LabFill.R45_ColonyCounter` | mesh | 844 to 844 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_ColonyCounter.jpg |
| **keep** | `R45_Comparator` | 1 | `06_Props.LabFill.R45_Comparator` | mesh | 1642 to 1642 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_Comparator.jpg |
| **keep** | `R45_Incubator` | 1 | `06_Props.LabFill.R45_Incubator` | mesh | 337 to 337 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_Incubator.jpg |
| **keep** | `R45_Ledger` | 1 | `06_Props.LabFill.R45_Ledger` | mesh | 342 to 342 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_Ledger.jpg |
| **keep** | `R45_Microscope` | 1 | `06_Props.LabFill.R45_Microscope` | mesh | 1384 to 1384 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_Microscope.jpg |
| **keep** | `R45_NesslerRack` | 1 | `06_Props.LabFill.R45_NesslerRack` | mesh | 780 to 780 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_NesslerRack.jpg |
| **keep** | `R45_ReagentShelf` | 1 | `06_Props.LabFill.R45_ReagentShelf` | mesh | 468 to 468 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_ReagentShelf.jpg |
| **keep** | `R45_Sterilizer` | 1 | `06_Props.LabFill.R45_Sterilizer` | mesh | 561 to 561 | Period lab instrument, own baked map, reads at once |  |  | R60_floor3/props/06_R45_Sterilizer.jpg |
| **keep** | `RackRun` | 10 | `06_Props.HallRack.RackRun` | mixed | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_RackRun.jpg |
| **keep** | `RosterBoard` | 1 | `17_Anomalies.E.RosterBoard` | blocks | tiled material | Story prop with its own map |  |  | R60_floor3/props/17_RosterBoard.jpg |
| **keep** | `StoreTankTop` | 1 | `06_Props.BigPlant.PlantPipes.StoreTankTop` | blocks | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_StoreTankTop.jpg |
| **keep** | `StoreVesselTop` | 1 | `06_Props.BigPlant.PlantPipes.StoreVesselTop` | blocks | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_StoreVesselTop.jpg |
| **keep** | `TankFill` | 1 | `06_Props.BigPlant.PlantPipes.TankFill` | mixed | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_TankFill.jpg |
| **keep** | `TankVent` | 2 | `06_Props.BigPlant.PlantPipes.TankVent` | mixed | 186 to 186 | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_TankVent.jpg |
| **keep** | `Trays` | 17 | `06_Props.LabFill.Trays` | mixed | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_Trays.jpg |
| **keep** | `ValveTreeRiser` | 2 | `06_Props.HallFill.ValveTreeRiser` | mixed | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_ValveTreeRiser.jpg |
| **keep** | `VesselTop` | 6 | `06_Props.BigPlant.PlantPipes.VesselTop` | mixed | tiled material | Pipes and steel join up, with flanges and hangers |  |  | R60_floor3/props/06_VesselTop.jpg |
| **keep** | `WallSleeve` | 2 | `Ventilation.VentRoute31_FanRoomToDosing.WallSleeve` | blocks | tiled material | Works as the crawl entrance: louvre, frame, screws |  |  | R60_floor3/props/Ve_WallSleeve.jpg |
| **keep** | `WorkLamps` | 9 | `06_Props.HighBays.WorkLamps` | mesh | tiled material | Good light or safety fitting |  |  | R60_floor3/props/06_WorkLamps.jpg |

Not in the table: walls, floors, ceilings and stairs (judged by room above), Marty's own body (kept), and small fixings such as hanger rods, wall collars and floor lines (kept with the run they belong to).

## What was not checked
- **The floor was not played for this audit.** Studio drew no picture on 23 December. The clock comes from measured walks, not from a stopwatch.
- **No new pictures in the game's own light.** Light, fog, the film in motion, the hunt and the payoff cut are judged only from the 22 December pictures and reports.
- **Two or more real players.** The header fault (F3-13), the lift leaving early (F3-16) and the lost key (F3-17) come from the code.
- **A phone.** Sizes were measured, nobody held one.
- **Frame rate.** The triangle count is a warning, not a measurement.
- **Sound.** Nobody listened to the mix.
- **A person who has never seen the game.** The council read a pack. It is not a player.
- Two ceiling textures and one normal map could not be read by the tools, so the white lab and office ceilings in the rebuilt pictures are not a finding.
