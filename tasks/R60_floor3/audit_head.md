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

