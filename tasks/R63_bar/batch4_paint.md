# Batch 4, paint of the Floor 4 machines (C1 to C3)

24 December 2026, 5:30 PM. Chinmay said yes to the grey machines and the pump knob ("Good for the decided ones", "Please finish the rest"). Blender only: nothing in Studio, saved or published.

Paint: `art/hq/kits/f4_hands_paint.py` (shapes stay in `f4_hands_on.py`, unchanged). The first pump knob keeps the paint Chinmay approved.

| Set | Models | Map | State |
|---|---|---|---|
| lever | DialSet, DialMark | 1024 | baked 5:20 PM, 22 of 23 checks. The one failure: no preview pictures, because of `--norender` |
| knob2, knob3 | DialKnob, other seed, chips, nick, rusty screw | 1024 each | bake queued |
| radio | RadioKnob | 1024 | bake queued |
| box | WireBoxBody | 2048 | paint written, not baked |
| door | WireBoxDoor, WireBoxTerminals | 2048 | paint written, not baked |

First look at the lever: `batch4_lever_first.jpg`. No picture critic yet (no agents above 65% usage).

## Rules used in this paint
- No pale even line round a chip, rust water below it, scratches short and straight, starting at a screw.
- Colours: the works' own. One new shade: the dial mark is a deeper green (46, 96, 60), after the green zone in the old window. The lead may still say no.
- The brass tags stay blank, the script writes the letters. The bundled wires are grey and tan, so the four puzzle wires stand out.

## Next steps
0. **Dial mark, from the lead (24 December, 5:35 PM):** too dark, and half of it lies on the black rim, so it is hard to find. Put it on the white face, in the works' own green (86, 104, 92) or lighter. Test: seen at once from 6 studs by torch. Two places change: `MARK` in `f4_hands_paint.py`, and where the mark stands (stand-in `dress()` there, the real place in the machine script). Then bake the lever set again, without `--norender`.
1. Read the results of knob2, knob3 and radio (scratch folder `f4/done/<set>`, logs `f4/bake_<set>.txt`), look at the pictures in `f4/done/look/previews`.
2. Tell floor3 the small bakes are done: it wants a Blender slot before the two long ones.
3. Bake box and door: `bash f4/gate.sh; bash f4/bake.sh box`, then `door`. The gate waits until Studio is in Edit and no Blender runs.
4. For the final bake of each set leave out `--norender`, or verify.py fails on the missing previews.
5. Picture critic, at most three tries per model. A model that still fails goes to Chinmay with its faults named.
6. `python f4/sheet.py` makes `batch4_machines_painted.jpg` (old window beside new). Send it to the lead and Chinmay.
7. Copy the deliveries to `Downloads/BlackWaterModels/F4_R64/`, update `R64_floor4_build.md`, commit, push.

Not tested: anything in the game, two players, phone, frame rate.
