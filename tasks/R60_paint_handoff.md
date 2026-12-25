# R60: painting batches 3 and 4, where it stands (24 December, 5:05 PM)

## State 25 Dec, 12:55 PM: the one bake is done, STOPPED until Monday 28 December, 4 PM
- All eight kits baked and photographed. Sheet: `tasks/R63_bar/batch34_painted_last.jpg`. Nothing in Studio, nothing uploaded.
- bar.py: stand 75, gauge 25, handle 30, bottles 32 checks, 0 failed. Seven lines fail elsewhere:
  - six say "left out as hidden" is above 30%: tap board 36%, RAW WATER plate 47%, milk glass 54%, the two table needles 31%, panel back 38%. With EVERY face counted these kits pass (sharp at most 1.8%, coarse at most 4.8%), so nothing is being missed. The lead decides whether they become named exceptions.
  - one is real: lamp panel front, sharpness 214 at its lowest spot (middle 254), needs 256. It passed before only because those faces were skipped.
- Seen on the pictures, not fixed: raw water is murky grey, not near black (the game colour is set in `r60b3/paint_kit.py`, no bake needed); small black scrap under number plate 3 on the lamp panel; thin dark line inside the right gauge case's rim; hard rust patch at the bolt of the right lever plate; ragged small letters on the scale; loose rust patch on the stand's foot.
- Monday: critic try 3 (the last, pictures only, all parts), then the lead's word. No repaint without it. After the go: upload, `paint_kit.py build`, `wash.py in` (see below).

## State 25 Dec, 10:45 AM: ready for ONE bake, last in the Blender line
- Lead's order today: floor4-build, yard, inside, then this. After the bake: bar.py, one critic run on all parts (try 3, the last), one sheet with each remaining fault in one line, then stop. No repaint after that and nothing in Studio without the lead's word.
- Checked against the critic's second list: every fault of a failing part is in the scripts. The last one, the nick at the breaker plate's top right corner, was a bevel that stopped at the corner; it runs round now.
- New since the last bake: RAW WATER and FILTERED WATER plates on the tap board (`SamplePointBoard_PlateRaw`, `_PlateFiltered`, the second drawn .8 studs higher), picture `point_plates`. Not measured or looked at.
- Left on purpose (named on the sheet if the critic sees them): ragged edges on the scale's letters, corners on the FILTER plate's frame, rust patch on the stand's foot flange, faint stain on the cabinet door, conduit kinks and rail bolts on the panel's back.
- Lead, 25 Dec, midday (weekly usage 77%): today only the handle check, the one bake, bar.py, one sheet. Critic try 3 and everything after it from Monday 28 December, 4 PM. If the bake has not started by 3 PM on the 25th, it waits for Monday too.
- `bash art/hq/kits/f3_paint_all.sh` does it unattended: measures all sets and stops at the first fault (handle limit: coarse 6%, 700 triangles), then bake, bar, show; last line ALLDONE. Main's fix for the hidden faces (3a4417d) is merged.
- Placing after the go: upload each folder with `kit_upload.py`, `r60b3/paint_kit.py build`, then `wash.py in`. Parse-checked only, never run in Studio.

## State 25 Dec, 5:50 AM
- Critic try 2 (16 pictures, handle included): column, cabinet and panel back pass; the other 11 parts miss their grade. All its larger points are worked in, dry checks inside every limit, nothing baked or looked at since.
- Real fault found on the way: the gauge case's front rim was missing in every bake (its faces pointed the wrong way, so `cull` threw them out before bar.py could see them). Fixed, and the dry run now prints `TURNED <piece> <surface> <square studs>` when a thrown-out face looks out into the room. Proven with the wrong rim on purpose; no other kit in f3_works_paint reports one.
- The raw water piece `_Water` is meant nearly solid: Transparency about .1 in the game (clear bottle about .55). The stopper now belongs to `_Glass`.
- Blender order from the lead: drive, floor4-build, yard, floor3, inside; one at a time, none while someone plays. Next here: quick previews (`%TEMP%/look.sh Sets --quick`, `f3_stand_check.sh --look`), look, then `f3_paint_run.sh` bake, bar, show for all eight, then critic try 3 (the last), then one sheet to the lead with the remaining faults named.

## State 25 Dec, 2:45 AM
- Critic try 1 (pictures only): only the lamp panel's back passed. Its faults are worked into the kits in 023c176: trough front, black raw water, spoke ends, scale words and pointer, maker's plate, table pipes, needles, white crust, door handles. Shapes checked dry, previews looked at.
- 2:42 AM: all eight kits baked again, bar.py 0 failed on each (point 27, lab 27, stand 67, table 61, panel 41, gauge 23, handle 26, bottles 25). 16 new pictures in BW3/f3_show/previews, NOT looked at yet. Stopped there at 87% usage.
- Next: look at the 16 pictures, critic try 2 with a fresh agent (pictures only, usage under 65%, handle and stand scale included), at most one more try after that, one sheet to the lead. Nothing in Studio before the lead's go.

Rules from the lead (Chinmay: "Good for the decided ones and your pick for 1. Please finish the rest"): paint taps with trough and plates, bottles, lab unit, breaker handle, Filter 4 gauge, then wash table and lamp panel. `bar.py` with M14 on each, at most three critic tries per model, a model that still fails goes into the picture for Chinmay with its faults. **Tell the lead with pictures before anything is placed for good.** Black water stays old. No batch 5.


## State at 9:05 PM, 24 December (70% usage): read this first
- **Shapes:** all fourteen models pass sharp, coarse, inside out, triangles and gaps. Stand A included (sharp 1.5%, coarse 4.8%). The wash lever test in the kit turned the wrong way, that is fixed.
- **Paint:** every model looked at in a quick preview and corrected (trough back, brass, verdigris, words beside the breaker handle so the grip never covers OFF from the front, panel back covers the frame, stand spokes and maker's plate).
- **Baked** into `Downloads/BlackWaterModels/BW3/f3_paint_<name>`: gauge, handle, bottles, point (board and taps), lab, stand, table, panel. The last bakes, the bar checks and the pictures run by themselves (`art/hq/kits/f3_paint_run.sh`). Result lines: `BW3/f3_paint_run.txt` (last line ALLDONE), bar text in each folder's `bar.txt`, pictures in `BW3/f3_show/previews`.
- Bar results seen so far: gauge 23 of 23, bottles 25 of 25, stand 67 of 67 (before its last small change). Handle, point and lab had one or two faults each, fixed in the shape and baked again, NOT re-read yet.
- **No critic has run yet** (usage above 65%). Nothing is in Studio, nothing is placed.

**Next:** 1. read `f3_paint_run.txt` and the `bar.txt` files, look at the pictures; 2. fix, bake again what fails; 3. critic (fresh agent, pictures only, at most three tries per model, below 65% usage); 4. one sheet of pictures to the lead, wait for the go; 5. adapt the placing scripts (step 5 of the list below). Then the Studio round with the checks from the lead's answers.
- **10:45 PM: ALL eight baked kits pass bar.py, 0 failed** (gauge 23, handle 26, bottles 25, stand 67, point 27, lab 27, table 61, panel 41). Stand A baked: `R63_bar/stand_a_round2.jpg`; panel, handle, table: `R63_bar/batch34_round2.jpg`. **Next: critics after 12:20 AM**, nothing to bake first. Points I saw myself: rust run touches ON on one breaker handle; round boss of the handle looks slightly cornered close up.
- **10:45 PM, round 2:** the lead sent stand A back for four things (hard kinks in the spokes, stub ends, rust like stickers, a hard edge on the green). Shape and paint are changed, quick picture `R63_bar/stand_a_round2.jpg` (taken before the last fix at the hub). Also fixed for the bar: breaker handle (triangle without texture), wash table's glass cap (sharp edge), lamp panel (sharpness 200, needs 256: hidden backs removed, the green frame moved to `FilterPanelBack`).
- The bakes of stand, panel, handle and table wait until nobody holds the Studio turn: `$TEMP/r2.sh`, results `$TEMP/r2.txt`, last line ALLDONE. If it died, run `art/hq/kits/f3_paint_run.sh bake|bar|show` for these four again.
- Passed on the baked files: gauge 23, bottles 25, point 27, lab 27 checks, 0 failed.
- Critics for all models after the reset at 12:20 AM.
- Stand A's first baked picture: `R63_bar/stand_a_painted.jpg` (Blender light, before the last change: softer bend at the spoke ends, less dust on the maker's plate). The lead compares it with `stand_abc.jpg`.
- **Ryan's agent owns InteractionService, the client interaction controller and prompt points until their finish note.** Our scripts change none of those files, but `r60b3/stations.py in` and `r60b4/wash.py in` add job targets in a copy of `04_Interactables`: read their finish note before the Studio round, and write in the note on main before models go in and after they are out.
- floor4-build's fix in `art/hq/shape.py` (7c73309: skip a moving part with an empty `against`) is not needed by our kits.
The older lists below are history except step 5 and the lead's answers.

## Done
- Breaker lamps in the blackout: all 12 dark, seen in Play (`R63_bar/breakers_dark.jpg`). Everything taken out, Game v1973, not published.
- Stand shapes A, B, C: `R63_bar/stand_abc.jpg`, sent. My pick is A. The picked shape still fails M2 and M3 (sharp and coarse edges) and needs that first, then paint.
- Grey faults fixed: bottle half as big and low in the corner (seen in Play), lab strip moved up, outline without the crate, panel back closed. Strip, outline and panel back are NOT seen in Play yet.
- Paint kit `art/hq/kits/f3_works_paint.py`: all surfaces build. All twelve models are under their triangle limits after rounder parts and small bevels.

## Next, in this order
1. Blender: floor4-build (`local_816a5ccc-0b58-4d51-ad74-8da2c364e1a7`) was told it is free for its four small bakes. Ask before starting. Never while Studio plays.
2. Shape checks still open (`BW_PAINT=... --dry`, then `inside_out.py` and `shape.py`; bar line in brackets): run the whole set once more. Gaps of the wash table: needle .004 and levers .015 (at least .02). Grip of the breaker handle and the panel back: read the percent in `bar.py`.
3. Preview without a bake: `--dry --look --quick`, about 2 minutes a picture before I cut the samples. Only one picture seen so far (tap board, front): good base; brass too clean, verdigris too weak, limescale in the trough not checked.
4. Bake: same call without `--dry`, one set or two at a time, 1024 to 2048. Then `bar.py`, then a fresh critic that sees pictures only.
5. Placing (after the lead's go): `tools/studio/r60b3/stations.luau` and `r60b4/wash.luau` still expect the grey kit. For the painted kit: bottle in pieces (`_Glass`, `_Water`, `_Black` named `Black`), no `PlateFilter`, baked words replace the SurfaceGui words, no texture on lenses, milk, water and the black (scripts colour them), twins `...B` alternate.

How to run: `python art/hq/assemble.py art/hq/kits/f3_works_paint.py <out.py>`, then `BW_NOMAIN=1 BW_PAINT=Board,Taps blender -b --factory-startup --python <out.py> -- <folder> [--dry] [--look] [--quick]`.

## Answers from the lead (24 December, after 5 PM)
- `FilterPanelBack` is in the bar table (900, legs counted there). Look along the edge at 3 studs by torch: no gap, no flicker.
- Black water at the breakers stays as it is. No work on the stain before Chinmay answers.
- The dark lamps picture is taken before the first reset (0/4), as asked.
- Next Studio round: whole lab strip sentence with "washing" readable; outline without grate and crate; bottles never cover the prompt; panel edge; P3 again, three readings each, Studio quiet and no bake running.
- floor4-build's bakes start by themselves about 5 minutes after Play stops and wait while another Blender runs. Look for `blender.exe` first; take it when free.

## Stand A is picked (Chinmay, 24 December, told by the lead)
- It goes in with the other paint of batch 3, no longer last. First fix its sharp and coarse edges (M2, M3). Kit: `art/hq/kits/f3_stands_abc.py`.
- OPEN, SHUT, the scale marks and the FILTER number plate: at least as large as on the old stand.
- Keep: fluted column, curved red spokes with the steel rim, brass arch, dark green. Wear must not hide the fluting.
- Limits: body 3,000, wheel 1,600, scale 400.
- Next Studio round: does the dark green read against the dark hall at 8 studs by torch? If not, lighten the green a little, no extra lamp.
- `breakers_dark.jpg` is accepted, that point is closed.

### Stand A, state at 5:45 PM (88% usage, stopped)
Kit `art/hq/kits/f3_stand.py` (shape, words, paint, two versions). Measure with `bash art/hq/kits/f3_stand_check.sh` (writes to a scratch folder: change `SP` if it is gone; `--look --quick` for pictures). Never rendered yet: the paint has not been looked at.
- Triangles: body 2,916 of 3,000, wheel 1,464 of 1,600, scale 208 of 400. Nothing inside out. Pointer gap .09, wheel free. Wheel passes M2 and M3.
- Body still fails: sharp 9.9 of 197 = 5% (at most 2%), coarse 34 of 158 = 22% (at most 6%).
  - Coarse comes from the flute edges: the flat land has to be more than 1.5 times as wide as the flute's wall. Land .42, wall .16, depth .038 passed on coarse but was sharp (65 degrees); land .40, wall .185, depth .034 is not sharp but coarse. Try land .44, wall .175, depth .034.
  - Sharp: inner edge of the arch frame (64 degrees, 5.2 studs: raise the inner lip a little less), underside of the capital (77 degrees at z 2.5: add a point), foot nuts, gland start.
- Words: capitals .1 (old .082), FILTER number size .15 (old .13) on a larger oval plate. The pointer points only at the marks, so it never covers OPEN or SHUT.
- The maker's name is not in the paint yet (its oval is there, blank).
- Green is (.032, .068, .05): lighter than in the picture Chinmay saw, so it reads in the dark hall.
- NOT started: the other open shape checks, and no bake runs.

## Good to know
- `stations.py` now knows motion's changed line in the live FiltrationController, so "out" gives it back.
- `wash.py in` writes scripts from HEAD: don't commit between "in" and "out".
- Owed from 27 December: Codex review of the wash server code.

## For the next Studio turn: work lamp at (-31,-286,-87) (from arrival, 25 Dec)
- `06_Props.HighBays.WorkLamps`, SpotLight `LampLight`, brightness 1.6, range 23, tilted slightly up at `01_Shell.Hall.WallN_Low` 10 studs away. Without its shadow (LightingTiersController keeps only a few near ones) it may light the room above from below; that floor starts about 2 studs over the beam.
- Look in Play at graphics level 21, in the room above. Read from numbers in Edit by arrival, not seen. If it shows: shorten the range or turn it down, don't rely on Shadows. Details: section 11 of tasks/R65_arrival.md on claude/r65-arrival-aec296. The other eight lamps look harmless by the same numbers.
