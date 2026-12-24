# R60: painting batches 3 and 4, where it stands (24 December, 5:05 PM)

Rules from the lead (Chinmay: "Good for the decided ones and your pick for 1. Please finish the rest"): paint taps with trough and plates, bottles, lab unit, breaker handle, Filter 4 gauge, then wash table and lamp panel. `bar.py` with M14 on each, at most three critic tries per model, a model that still fails goes into the picture for Chinmay with its faults. **Tell the lead with pictures before anything is placed for good.** Black water stays old. No batch 5.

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

## Good to know
- `stations.py` now knows motion's changed line in the live FiltrationController, so "out" gives it back.
- `wash.py in` writes scripts from HEAD: don't commit between "in" and "out".
- Owed from 27 December: Codex review of the wash server code.
