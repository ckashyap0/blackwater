# Batch 3, work at hand: where it stands (23 December, late)

**Gate 1 (photos):** done, `refs.md`. No direct photo of a tap board or an OPEN/SHUT pedestal exists that I could find, both are built from documented parts (lead's decision).
**Gate 2 (rough):** grey shapes at the right size are done, picture `batch3_rough.jpg`, numbers `batch3_sizes.json`. **Placed and played once** on 24 December, by numbers only (results at the end), then taken out again.
The game shows the old props, nothing is painted.

Build again: `python art/hq/assemble.py art/hq/kits/f3_work_at_hand.py <out.py>`, then Blender with `-- <folder> --rough` (about 3 minutes, one Blender at a time).

## Sizes (studs, wide x deep x high)
| Part | Size | Triangles of the limit |
|---|---|---|
| SamplePointBoard | 3.60 x 1.29 x 7.92 | 1824 of 2400 |
| SamplePointTaps | 2.16 x 0.94 x 0.83 | 1560 of 1600 |
| SamplePointTaps_Lever | 0.16 x 0.68 x 0.23 | part of the row above, moves: Z |
| PlateRaw | 1.90 x 0.05 x 0.36 | 44 of 60 |
| SampleBottleClear | 0.34 x 0.35 x 0.81 | 728 of 900 |
| SampleBottleRaw | 0.34 x 0.35 x 0.81 | 824 of 900 |
| PedestalBody | 1.50 x 1.95 x 5.24 | 1586 of 2000 |
| PedestalWheel | 1.65 x 0.33 x 1.64 | 824 of 1100 |
| PedestalScale | 0.62 x 0.07 x 1.06 | 388 of 400 |
| PedestalScale_Pointer | 0.43 x 0.20 x 1.10 | part of the row above, moves: slide Z, 4.36 (shut) to 4.96 (open) |
| PlateFilter | 0.66 x 0.05 x 0.30 | 44 of 60 |
| GaugeCase | 1.92 x 0.41 x 1.43 | 648 of 900 |
| BreakerHandle | 0.72 x 0.15 x 1.50 | 622 of 700 |
| BreakerHandle_Grip | 0.29 x 0.30 x 1.03 | part of the row above, moves: Y |
| ComparatorCabinet | 3.10 x 1.89 x 3.00 | 1052 of 1500 |
| ComparatorUnit | 2.91 x 1.38 x 1.75 | 2102 of 4500 |
| ComparatorUnit_Milk | 0.80 x 0.03 x 0.80 | part of the row above, moves: no |
| ComparatorUnit_Tubes | 0.60 x 0.20 x 0.66 | part of the row above, moves: no |
| ComparatorUnit_Pen | 0.10 x 0.14 x 0.13 | part of the row above, moves: no |
| ComparatorUnit_Chart | 0.72 x 0.72 x 0.57 | part of the row above, moves: no |

The grey figure in the pictures is 5.2 studs tall. Fronts face -Y in Blender (-Z in Roblox). Floor pieces start at z 0, wall pieces have the wall at y 0.

## Checked against the real floor (read only)
- Both new tap places are empty: 3.8 wide, 7.6 high, 1.35 deep, on the wall at z -80.5, floor at y -292.5.
- Filters 1 and 4: only the old stand and the invisible job parts are in the way. The other four stands are not measured yet.
- Lab: only the old analyser and its job part are in the way, and the back of the measured box touches the north wall. Take the wall's exact place when placing. The hiding closet beside it stays clear.

## Scripts (24 December, on this branch, NOT in Studio)
Put them in together with the models: without the new taps the objective line would name taps that are not there yet.
- `F3WorkProps` (new, client): tap levers and water, the bottle in the hand, tubes, pen, chart and strip of the lab unit, filter pointers, lamps on the four breaker cabinets. Every part is optional, an old template still loads.
- `Level3Floor`: the analyser runs alone for 5 s, the answer stays on the bar for 4 s, then the filters start. Bottles leave the hand at RUN SAMPLES and when the floor stops.
- `Config.Level3`: the new sample lines. `FiltrationController`: calls `F3WorkProps`, which takes over the breaker lamp rule. New: each cabinet's green lamp lights as its breaker is reset, also in the dark, red and amber go out.
- Checked in a playtest, in memory only (`python tools/studio/r60b2/play_checks.py`): `Level3Checks` 31 of 31. `F3WorkProps` on stand-in parts: 7 of 8. The eighth asked for an empty camera, but the game keeps its rain and its audio listener there: a fault in the test, no bottle was showing.
- **Not tested:** the real models, how the bottle sits in the view, two players, phone.

### What the scripts expect when the models are placed
| Ref or name | What |
|---|---|
| `TapLever1`, `TapLever2` | the middle lever, turns about its own Y. `TapStream1`, `TapStream2`: thin water part under the spout |
| `UnitTubes`, `UnitBlack`, `UnitMilk`, `UnitPen` | tubes, the black in the raw tube, milk glass, pen (slides along its own X) |
| `UnitChart` | flat part with SurfaceGui `Chart`: Frame `Trace` with dots named 1, 2, 3 ..., and `Strip` with the printed answer |
| `BedPointer1` to `6` | pointer, starts at OPEN, slides .6 down |
| `ReplicatedStorage.Game.Assets.F3SampleBottle` | Model with two Models `Raw` and `Clear`, each with a PrimaryPart. In `Raw` a part `Black` |
| `Breaker1` to `4` | attributes `LeverRef=BreakerHandle<i>`, `LeverAxis`, `LeverDeg=180`. The handle needs its own small Model |
| `SampleTap3`, `TankValve1-3`, `PitPump1-3` | only `Level3Checks` names `SampleTap3`: take it out of that list when the part goes |

The bottle attribute `EHL3Samples` is 1 for raw, 2 for filtered, 3 for both (the plan had no value for a player who carries both).

## Two places where the plan does not fit the model
1. `GaugeF4` is planned at y -287.6 above Filter 4's wheel. The OPEN/SHUT scale stands there now. Lead agreed on 24 December, the plan is changed: the gauge goes beside the scale, 1.4 studs to the side, on its own short arm from the gearbox.
2. The plan's pedestal is 3.4 high with the wheel's centre also at 3.4. So 3.4 is the wheel's height here, and the scale stands above it, up to 5.2 studs.

## Placed and played, 24 December, 4:20 to 4:45 AM
Studio's 3D view drew 0 frames, so **nobody has seen this in the game**. Everything below is measured. Models and scripts were taken out again before the save, as the lead decided.

Put it in again or take it out (Edit, Studio turn): `python tools/studio/r60b3/stations.py in` / `out`. `out` puts the original folders and props back, not copies. Play it again: `play_steps.luau` (stage Samples), then `play_steps2.luau` (stage Filter4), both with `tools/studio/r61/run.py ... Client`.

**How it was played:** a script pressed every job through the server's own checks (range, line of sight, hold time) from 3 to 3.5 studs away. The client modules normally run once per drawn frame, so the script stepped them by hand. The aim and prompt on screen are therefore NOT tested.

| Step | Result |
|---|---|
| Standing | All feet at y -292.5, lab at -280. Nothing cuts into other props. Comparator .2 studs from the hiding closet |
| Taps | Both work. Lever turns 90 degrees about its stem and goes back, water shows during the hold, bottle appears (raw, then both) |
| Walk fan, tap, tap, lab | 303 + 121 + 165 = 588 studs (limit 680) |
| Lab | Window opens, bottles leave the hand. Player 40 studs away: answer after 4.3 s, filters start after 8.5 s. Chart complete, strip shows |
| Filters 1, 2, 3, 5, 6 | In board order. Wheel turns 180 degrees in place, pointer slides .60 to SHUT |
| Filter 4 | Refused under the black water, works after the sump lamp, refused in a surge, four heaves, pointer .60, gauge text changes |
| Breakers | All four in the dark. Handle turns 180 degrees, down to up. Lamps dark before, then only green |
| `Level3Checks` on the new template | 31 of 31 |

**Not tested:** any picture, the prompt on screen, a wrong filter with the new models, two players, phone, frame rate.

**Changed from the plan**
- A breaker cabinet has six doors, and its middle (x -112 and so on) is the seam between two. Handle and label sit on the door right of the seam, 1.05 to 1.17 studs over. The handle's centre is 2.5 studs above the floor, because lamps and name plate take the room above. Low, worth a look in the first picture.
- The breaker outline is now the handle, not the 14 stud wide cabinet.
- Tap target 4.3 studs up instead of 3.8, so it sits on the lever. The SAMPLE TAP boards hang at y -283.7, above the feed pipe.
- `F3WorkProps` turns parts about their pivot, not their middle.

## Filter pedestal, last paint round, 24 December, 12:30 PM
Picture: `batch3_pedestal.jpg`, old above, new below (Blender light, floor and wall are stand-ins). **Numbers: 67 of 67 pass, M14 included. Picture critic, one look: wheel and scale B+ (was FAIL), stand FAIL.** This was the last round. Chinmay judges by eye. Not in Studio.

Delivery: `Downloads/BlackWaterModels/BW3/f3_pedestal/try5`, not uploaded. Triangles as before: stand 2,384 of 2,400, wheel 1,566 of 1,600, scale 364 of 400.

| Asked | Done | Critic now |
|---|---|---|
| Hard edge of the rim wear | It fades through dark red and small worn grains, and is less shiny by torch | Edge gone, but "soft airbrushed band", chalky by torch (3 studs) |
| Ribs look stuck on | New shape: taller, wider at the root, running into the column and the plate | Still "stuck onto the column", with slits (3 studs and 1 stud) |
| Base rust like a decal | The big patch is gone. Thin dark chips on the edge, brown stain round them | "like stickers", but only from 1 stud (was 3) |
| No grease on thread and hub | Dark grease in the thread, on the hub and along the spoke roots | Sees old grease on the stem, calls the gold between it "random" (1 stud) |

**The critic's answer, word for word** (it saw seven pictures and the same questions as last time, nothing about what was changed)

> **Object:** a manual valve pedestal (handwheel floor stand with a rising stem and position scale) for a filter gate or valve.
> **Building:** a water treatment works, in the filter gallery.
> **Year:** about 1950s (a design used from the 1920s to 1970s).
>
> **Grades**
> - **Wheel and scale: B+**
> - **Stand: FAIL**
>
> **Faults, worst first**
> 1. **Foot ribs** (foot, centre; also side and 3studs, bottom): thin, flat, knife-pointed blades stuck onto the column, not thick cast webs. Seen at 3 studs.
> 2. **Rib joints** (foot, centre): dark slits and hard overlaps where the ribs pass through the flared collar, with no fillet. 1 stud.
> 3. **Stand surface** (side and 3studs, whole column): even, mottled green with almost no edge wear, drips or grease below the gearbox. It reads like textured plastic. 3 studs.
> 4. **Repeated wear** (8studs, both units): matching bolt rust and wheel dark patches make them look like copies. 8 studs, mildly.
> 5. **Wheel rim outline** (wheel_1stud, right and left edges): straight segments and corners on a round rim. 1 stud.
> 6. **Rim wear** (wheel_1stud, top and right; torch, left): a soft airbrushed band, grey-brown in lamp light and chalky in torchlight. It doesn't read clearly as polished metal. 3 studs.
> 7. **Spoke ends** (wheel_1stud, lower left, bottom and right): spokes poke into the rim with bright slivers at the seams. 1 stud.
> 8. **Foot chips** (foot, front edge): flat brown blotches with no paint step, like stickers. 1 stud.
> 9. **Scale marks** (scale_1stud, centre): ragged, fuzzy tick lines and a modern computer-style font. 1 stud.
> 10. **Top screw halo** (scale_1stud, top of plate): a scalloped brown ring that looks pasted on. 1 stud.
> 11. **Stem thread** (scale_1stud, left): soft ridges with painted gold streaks, not a cut thread. 1 stud.
> 12. **Name plate lug** (side, centre): a plain box pushed into the round column. 3 studs.
>
> **Wear causes**
> - **Rim:** hands.
> - **Stem:** the nut running on it, plus old grease, though the gold streaks are random.
> - **Foot edge chips:** boots and mop buckets.
> - **Base and bolt rust:** floor water.
> - **Plate edge browning:** age and damp.
>
> **No clear cause**
> - **One bright orange bolt** beside grey and green ones. Water would not pick out one so sharply.
> - **Halo round the top screw only:** the bottom screw has almost none.

## Filter pedestal, first painting, 24 December, 7:30 AM (replaced by the round above)
**Numbers: 67 of 67 pass (ten new ones for M14). Picture critic: FAIL, three tries used.** Not in Studio.

Files: `art/hq/kits/f3_pedestal.py`, delivery `Downloads/BlackWaterModels/BW3/f3_pedestal/try4` (the same export the critic saw). Triangles: stand 2,384, wheel 1,566, scale 364. The lead raised the limits to 2,400 and 1,600 on 24 December.

| Look | Wheel and scale | Stand | Worst faults |
|---|---|---|---|
| 1 | FAIL | FAIL | 13: screw over the N in OPEN, rim wear like lichen, wear without a cause |
| 2 | FAIL | FAIL | 13: rim wear looks applied, pale ring and straight line on the column, corners on round parts |
| 3 | FAIL | FAIL | 9, below |

**Open faults from look 3, worst first** (studs = how far away a player notices)
1. Worn part of the rim is one long band with a hard edge; it should fade in and out around the grip. By torch it looks like chrome. (3, faintly 8)
2. Foot ribs still look stuck on, with dark slits beside them. (3)
3. Rust on the front edge of the base looks like a decal. (3)
4. Corners on the rim, the spoke ends and the collars under the stem. (1 to 3)
5. Stem thread too even and too shiny, no grease in it. (1 to 3)
6. Scale plate: modern lettering, no numbers on the marks, looks like card. (1)
7. The pad for the number plate is a plain block on a round column. (3)
8. The top cap stops just above the stem and does not guide it. (3)
9. The same fine grain on every casting. (1 to 3)
Missing: grease at the stem and shaft, hand dirt on the hub and spokes. Lettering: the project uses Arimo for in-world text, so another face needs a yes.

**Found on the way:** the wheel's spokes were inside out in every version before this one. Blender draws both sides, Roblox draws one, so they would have looked hollow. `bar.py` now tests for it (M14). The list of all our exports is in `inside_out.md`. The grey wheel, breaker handle and comparator had the same fault: fixed in the kit, new export `BW3/f3_work_at_hand_rough2`, old one still in Studio storage.

**Breaker handle:** left at 2.5 studs. Nothing is free at 3 to 3.5: the cabinet's own name plate sits at 3.5 and is not ours, the lamps at 5.2. A shorter handle plate (about 1.1) could go to about 2.8. Judge it in the first picture from the game.

**Scripts compared:** 17 Floor 3 scripts in Studio match commit c81dd50 exactly, so saves v1922 and v1923 changed none of ours.

**When it is placed:** the number plate is now part of `PedestalScale` (mesh `PlateFilter` is gone, `stations.luau` must follow), and there is a second paint, the `B` meshes: three pedestals of each. Then measure P3 at the mezzanine spot (2.90 million, shadows included); if over, shadows off on small parts first.

## Next
1. Chinmay looks at `batch3_pedestal.jpg` and decides. Nothing else of batch 3 gets paint before that.
2. When the 3D view draws: `stations.py in`, pictures of this and of the black water (`batch2.md`) in one turn.

## Batches 3 and 4 seen in the game, 24 December (Game v1966, all out again)

Played from the samples to the breakers alone, with the real key (E) and the real client scripts, one picture per job:
[batch3_in_game.jpg](batch3_in_game.jpg), [batch4_in_game.jpg](batch4_in_game.jpg). Player was put in place by script, not walked.
Lab puzzle answered by script. Every step finished; no errors from our scripts.

Good: breaker handle height (2.5 studs), gauge beside the scale on Filter 4, lamp panel at x 18 (front and side), glass going brown to clear, black glass on Filter 5, prompts and labels.

To fix before paint:
1. Bottles in the hand are far too big: one is as tall as the whole lab unit at 7 studs. About half the size, lower in the corner. The bottle bottom shows a jagged black edge.
2. Lab strip cuts its last word: "Same water as 4 March 1974. The filters need" (washing is missing).
3. Tap board outline also draws every bar of the floor grate.
4. Breakers: the black water in front of them puts the torch out, so the handle is only an outline there. That is the old design too; the lead decides.
5. The back of the lamp panel is one blank white sheet.

P3, at the mezzanine looking +Z (0,24,-272), million triangles, two readings each:
| | seen | shadows | frame |
|---|---|---|---|
| old floor | 1.65 to 1.66 | .60 to 2.46 | 18.4 to 21.7 ms |
| with batches 3 and 4 | 1.69 to 1.74 | 1.72 to 1.98 | 19.0 to 20.3 ms |
Seen triangles go up by .03 to .09 million. Shadow counts jump by more than the 2.90 limit leaves, with and without our models, so this reading neither passes nor fails P3.
