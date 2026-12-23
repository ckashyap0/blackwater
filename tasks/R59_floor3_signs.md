# R59 | Floor 3 signs: proposal for Chinmay

Status: **Chinmay picked option A on 23 December. No sign has been changed.** It is item F1 of `R60_floor3_action_plan.md`: it comes last (batch 6f), Ryan approved it the same day, and it has to pass `R63_quality_bar.md`. Owner's rule, 22 Dec: as easy to follow as now, a bit truer to a real water works, a white outline on every step.

**Who made them:** the big boards and small wall signs were already on the floor on 9 Dec (`ServerStorage.BackupR45`), before our first round. They came with Ryan's 5 Dec Chemical Plant, so tell Ryan before changing them. We added the safety signs and lamp plates (R45, R46).

**Count:** 17 hanging boards, 8.6 x 2.2 studs (about 2.4 m wide at real scale), and 7 wall signs, 4.7 x 1.1. The "48" counted both faces of each board.

**Correction after the walk:** the second lines ("Reset order on the panels", "Stairs down...") are not on screen. Ryan hid them on 6 December. Players see place names only, so nothing has to be reworded. What is left is size and placing.

## What a player sees now
| | |
|---|---|
| ![](R59_shots/02_dosing_door.jpg) Dosing room: the board is wider than the doorway | ![](R59_shots/06_filters_left.jpg) Filter 2: a bright board hanging in mid-air, not on the filter |
| ![](R59_shots/10_mezzanine.jpg) Mezzanine: a board across the view of the railing | ![](R59_shots/08_board.jpg) A sign that names the board below it |
| ![](R59_shots/11_motor.jpg) Motor control: also a hazard and panel plates below | ![](R59_shots/01_corridor.jpg) Treatment hall, first view of the floor |

## What makes them feel wrong
1. **Size.** In the real photographs we found, indoor plates are 85 to 140 mm wide and sit on the machine. The largest indoor notice is about 400 mm. Nothing near 2.4 m. Small sample, none dated to 1974: `research/R59_water_works_signs.md`.
2. **They hang in the air** on rods, facing the player, like shop or airport signs. Real ones are fixed to a door, wall or machine.
3. **They all look the same,** so a filter, a room and a walkway get equal weight.
4. **One is a label for a label** ("Filter order board").

## Proposal: keep every name, make it smaller and fix it to the thing
Every place keeps a name you can read from the walkway. Sizes in studs, larger than real life so a phone can read them.

| Now | Proposal | New text, size | What guides the player there |
|---|---|---|---|
| Dosing room | Shrink, fix to the wall | DOSING ROOM, 4 x 1 over the door | Marty's line ("on your left"), outline |
| Treatment hall | Shrink, fix over the opening | TREATMENT HALL, 5 x 1.2 | Outline, stair lamp |
| Lab | Shrink, fix to the wall | LABORATORY, 4 x 1 | Outline on the analyser |
| Filter 1 to 6 (six boards) | Replace | FILTER 1 to 6 (same words, a script needs them), 2.4 x 0.8 on each filter's stand, both sides | **New outline on the next wheel**, order board, objective |
| Motor control (two) | Shrink | MOTOR CONTROL, 4 x 1. The order stays on each panel | Outline on the breakers |
| Bypass hatch | Shrink | BYPASS HATCH, 2.6 x 0.8 at the hatch rail (same words as the objective) | Outline on the stand; **new outline on the ladder** |
| Mezzanine | Shrink, fix to the stair post | MEZZANINE, 2.6 x 0.8 (the objective uses this word), plus a BYPASS tag under the key hook | Outline on the pump, then the key |
| Tank farm, Pump pit | Shrink | TANKS, PUMP PIT, 3 x 0.9, with the small out of service tags already there | Not on the route |
| Wall sign: Sample tap 1, 2 | Replace | SAMPLE TAP 1 and 2, 1.6 x 0.6 at the tap (the lab may use the numbers) | Outline on both taps |
| Wall sign: Filter order board | Remove | The board has its own title | Outline on the board |
| Wall sign: Store, Pump room, Level 3 | Keep, shrink | 3.2 x 0.8 | Objective names both rooms |
| Wall sign: Out of service | Keep | as is | Not on the route |
| Lamp plates (work, sump, hatch) | Keep | as is, already small | Outline |
| Breaker 1 to 4 plates | Keep | as is | The order needs the numbers |
| Safety signs | Keep for now | Their coloured WARNING and DANGER bands look later than 1974. Separate choice | None needed |

## Where a new player could get lost, stage by stage (every step played by script on 22 Dec, outlines read out each time; not walked by hand)
| Stage | Risk | Cover |
|---|---|---|
| Dosing, Vent | Low. **Gap found and fixed today:** the dosing pump had no outline. The fan room lies past the dosing room | Outline shows through walls; keep FAN ROOM on its door |
| Samples | **Medium.** Two taps on opposite sides of the hall | Both outlined; objective names both rooms |
| Beds | **Medium today:** only the order board was outlined | New outline on the next wheel, plus big enough numbers |
| Filter 4 | Low | Outline on the wheel or the lamp switch |
| Power | **Medium.** Blackout, two breaker groups | All four outlined; keep MOTOR CONTROL readable by torch |
| Bypass | **Highest.** Mezzanine, then hatch | Outline moves pump, key, stand, wheel; keep both names |
| Way out | **Gap today:** nothing was outlined | New outline on the ladder, then the lift panel |

Every outline named here was seen working in Play on 22 Dec, including through walls from across the hall (a softer line at that distance). Not tried on a phone screen.

## Choice for Chinmay
A. **The table above (recommended).** B. Only the six filter boards and the order board label change; the rest stay. C. Leave them all.

## For whoever builds it: one script depends on these boards
`F3Beats/Numbers.luau` (the "wrong numbers" anomaly) looks for `TextLabel`s **inside `Wayfinding`** whose text is **exactly** `FILTER 4` or `FILTER 6`, and swaps them to `FILTER 3` and `FILTER 7`. If the text changes or the plates leave `Wayfinding`, two of its three variants stop with no error. So in the same step as the filter plates:
- keep the plates under `Wayfinding`, even when they sit on the stands;
- change `FROM` and `TO` in line 11 to the new wording ("FILTER No. 4" and so on), or keep the plain wording `FILTER 4`, which needs no script change;
- test variants a and b: the plate is smaller and lower, and a puts itself right inside 20 studs, so it may never be noticed.

**Simplest: keep "FILTER 4".** It also matches the objective and the order board exactly.

A search of the Game scripts for the other sign texts (rooms, mezzanine, motor control, hatch, taps, tanks) and for the sign model names found no other lookup. The third variant uses the order board itself (`BedBoard`, `Row5`), which stays.
