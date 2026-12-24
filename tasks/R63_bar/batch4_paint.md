# Batch 4, paint of the Floor 4 machines (C1 to C3)

24 December 2026, 5:30 PM. Chinmay said yes to the grey machines and the pump knob ("Good for the decided ones", "Please finish the rest"). Blender only: nothing in Studio, saved or published.

Paint: `art/hq/kits/f4_hands_paint.py` (shapes stay in `f4_hands_on.py`, unchanged). The first pump knob keeps the paint Chinmay approved.

| Set | Models | Map | State |
|---|---|---|---|
| lever | DialSet, DialMark | 1024 | baked again 5:50 PM, 23 of 23 checks |
| knob2, knob3 | DialKnob, other seed, chips, nick, rusty screw | 1024 each | baked, 15 of 16 (previews missing) |
| radio | RadioKnob | 1024 | baked, shape.py stops, see below |
| box | WireBoxBody | 2048 | paint written, not baked |
| door | WireBoxDoor, WireBoxTerminals | 2048 | paint written, not baked |

First look at the lever: `batch4_lever_first.jpg`. No picture critic yet (no agents above 65% usage).

## Rules used in this paint
- No pale even line round a chip, rust water below it, scratches short and straight, starting at a screw.
- Colours: the works' own. One new shade: the dial mark is the works' green, lighter and cleaner (74, 142, 90), because the lead asked for a mark you see at once.
- The brass tags stay blank, the script writes the letters. The bundled wires are grey and tan, so the four puzzle wires stand out.

## State at 5:55 PM (stopped at 90% usage, wakes after the 7:20 PM reset)
- Dial mark: now on the white face, lighter green (74, 142, 90), and `F4Hands.luau` puts it there too (06dc6be). Lever set baked again with previews: 23 of 23 checks.
- knob2, knob3: 15 of 16. Missing previews only, bake again without `--norender` (`f4/bake_full.sh knob2`).
- radio: numbers fine, but shape.py stops with an error: `ValueError: need at least one array to concatenate Error: script failed, file: 'art/hq/shape.py', exiting.`. Find out why first, then bake again without `--norender`.
- box and door: baking by script since 5:54 PM, log `f4/bake_box.txt`, `f4/bake_door.txt`.
- Pictures not looked at yet: `f4/done/look/sheet_small.png` (mark at 6 studs by torch, knobs, radio).

## Next steps
1. Read the results of knob2, knob3 and radio (scratch folder `f4/done/<set>`, logs `f4/bake_<set>.txt`), look at the pictures in `f4/done/look/previews`.
2. Tell floor3 the small bakes are done: it wants a Blender slot before the two long ones.
3. Bake box and door: `bash f4/gate.sh; bash f4/bake.sh box`, then `door`. The gate waits until Studio is in Edit and no Blender runs.
4. For the final bake of each set leave out `--norender`, or verify.py fails on the missing previews.
5. Picture critic, at most three tries per model. A model that still fails goes to Chinmay with its faults named.
6. `python f4/sheet.py` makes `batch4_machines_painted.jpg` (old window beside new). Send it to the lead and Chinmay.
7. Copy the deliveries to `Downloads/BlackWaterModels/F4_R64/`, update `R64_floor4_build.md`, commit, push.

Not tested: anything in the game, two players, phone, frame rate.
