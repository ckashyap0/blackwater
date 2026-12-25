# Batch 4, paint of the Floor 4 machines (C1 to C3)

24 December 2026, 5:30 PM. Chinmay said yes to the grey machines and the pump knob ("Good for the decided ones", "Please finish the rest"). Blender only: nothing in Studio, saved or published.

Paint: `art/hq/kits/f4_hands_paint.py` (shapes stay in `f4_hands_on.py`, unchanged). The first pump knob keeps the paint Chinmay approved.

| Set | Models | Map | State |
|---|---|---|---|
| lever | DialSet, DialMark | 1024 | baked again 5:50 PM, 23 of 23 checks |
| knob2, knob3 | DialKnob, other seed, chips, nick, rusty screw | 1024 each | baked, 16 of 16 each |
| radio | RadioKnob | 1024 | baked, 14 of 14 |
| box | WireBoxBody | 2048 | baked, 12 of 13 (sharpness 126 of 128) |
| door | WireBoxDoor, WireBoxTerminals | 2048 | baked, 20 of 20 |

First look at the lever: `batch4_lever_first.jpg` (old mark). No picture critic yet.

## Rules used in this paint
- No pale even line round a chip, rust water below it, scratches short and straight, starting at a screw.
- Colours: the works' own. One new shade: the dial mark is the works' green, lighter and cleaner (88, 160, 104), because the lead asked for a mark you see at once.
- The brass tags stay blank, the script writes the letters. The bundled wires are grey and tan, so the four puzzle wires stand out.

## State at 8 PM
- lever (23 of 23), knob2 (16 of 16), knob3 (16 of 16), radio (14 of 14): baked with previews, all checks pass. Dial mark wider (.17) and lighter (88, 160, 104), on the white face: seen at once from 6 studs by torch.
- door: 20 of 20, pictures good (`f4/wires_first.png`, `f4/done/look/sheet_wires2.png`). box: 122 of 128 px per stud with `SURF_W['Cream'] = .88`, 126 without; that line is taken out again. The number hangs on how the pieces pack: `f4/pack.py` (tail in `f4/packtail.py`) tries ten splits in one run without baking, prints `TRY {split} sharpness`. Put the first split of 129 or more into `build('box')`, then `bash f4/gate2.sh; bash f4/bake_full.sh box`.
- shape.py: a part that turns alone (`against: []`) no longer stops the script. floor3 knows.
- Bakes may run beside motion's triangle test (lead, 7:30 PM). Always ask `python C:/Users/chinm/blackwater/tools/studio/turn.py status`, the copy in a worktree has its own list.
- Before any Floor 4 script of ours goes into Studio: compare it with the new versions of Ryan's agent (InteractionService, client interaction controller, prompt points are theirs until the finish note).

## Next steps
4. Pictures for the critic: `f4/done/look/previews`, brief in `f4/critic.txt`. Four critics: lever with mark, knobs 2 and 3, radio knob, wire box with door and blocks.
5. Picture critic, at most three tries per model. A model that still fails goes to Chinmay with its faults named.
6. `python f4/sheet.py` makes `batch4_machines_painted.jpg` (old window beside new). Send it to the lead and Chinmay.
7. Copy the deliveries to `Downloads/BlackWaterModels/F4_R64/`, update `R64_floor4_build.md`, commit, push.

Not tested: anything in the game, two players, phone, frame rate.
