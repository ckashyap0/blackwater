# Batch 4, paint of the Floor 4 machines (C1 to C3)

24 December 2026, 5:30 PM. Chinmay said yes to the grey machines and the pump knob ("Good for the decided ones", "Please finish the rest"). Blender only: nothing in Studio, saved or published.

Paint: `art/hq/kits/f4_hands_paint.py` (shapes stay in `f4_hands_on.py`, unchanged). The first pump knob keeps the paint Chinmay approved.

| Set | Models | Map | State |
|---|---|---|---|
| lever | DialSet, DialMark | 1024 | baked 25 Dec 7:40 AM with the darker chip edge, 23 of 23 |
| knob2, knob3 | DialKnob, other seed, chips, nick, rusty screw | 1024 each | baked 24 Dec, 16 of 16 each, still the old bright line round chips: bake again |
| radio | RadioKnob | 1024 | baked 25 Dec 1:36 AM, 14 of 14 |
| box | WireBoxBody | 2048 | baked 25 Dec 7:39 AM, 13 of 13 |
| door | WireBoxDoor, WireBoxTerminals | 2048 | baked 25 Dec 1:42 AM, 20 of 20 |

First look at the lever: `batch4_lever_first.jpg` (old mark). No picture critic yet.

## Rules used in this paint
- No pale even line round a chip, rust water below it, scratches short and straight, starting at a screw.
- Colours: the works' own. One new shade: the dial mark is the works' green, lighter and cleaner (88, 160, 104), because the lead asked for a mark you see at once.
- The brass tags stay blank, the script writes the letters. The bundled wires are grey and tan, so the four puzzle wires stand out.

## State at 8:50 PM, second try written, NOT baked
Words of the first critics: `batch4_critics.md`. Grades of try 1: lever B+, dial mark FAIL, box FAIL, door B+, blocks FAIL, knob 2 FAIL, knob 3 B+, radio knob B+.
Changed after that (commit of 8:45 PM and later, all in `f4_hands_on.py` and `f4_hands_paint.py`):
- **Chips everywhere:** `worn_masks` makes round bites that overlap, with a sloping lip and the darkest rust in the middle. Flat test picture without Blender: `python f4/chipmask.py f4/chips.png` (40 s).
- **Lever:** real slot in the plate, a tongue of the arm runs in it, fork on riveted feet, low round screws, two broken chips on the ball. **Mark:** segment of the dial with radial sides, r .62 to .79. The stand-in gauge has the scale of the real desk now (`BW5_DialFaceV2`, read from `R56_floor4/mach2/M_MainControlDesk_S.jpg`).
- **Knobs 2 and 3:** no skirt nick, white line ends at the grip, more gloss, deeper ticks, chip on the right edge of knob 3 moved. **Radio:** 18-sided screw, 36-sided skirt, no skirt nick, white line is a painted groove (surface `White` is gone).
- **Box:** bundles get thinner and end in the last block (`rope`), flanged gland, junction box for the cable at (3.4, 3.66), number strip painted on the terminal strip, box floor greener. **Door:** ten raised rivets, no lone rust blob. **Blocks:** 12-sided sunk screws, socket with a real hole, burn centred on it, white chips, painted tag screws, brighter tags.

Triangles, counted at 9:08 PM: DialSet 830 of 900 (with its arm), DialMark 33 of 60, DialKnob 886 of 900, RadioKnob 594 of 600, wire box 5,958 of 6,000 (body 3,424, door 1,014, blocks 1,520; the split over the three rows in the bar table is mine). No surface without paint.
Box sharpness 131 of 128 in the trial without a bake, split `Pipe` and `Black` 1.04, set in `build('box')`. The hidden bevels were the weak spots.

**Paused at 9:15 PM, usage 80%.** The five queued bakes ended at 9:30 PM. bar.py on them:
- knob2 16 of 16, knob3 16 of 16.
- lever 20 of 23. `DialMark`: sharp edges 13.5% (at most 2%). `DialSet_Arm`: moving gap .016 studs at 0 degrees (at least .02). `DialSet`: 16 of 398 faces in one piece inside out, near (.05, .05, -.09).
- radio 13 of 14. `RadioKnob`: sharp edges 78.9%. The first try passed, so it comes from the new skirt (three rings) or the 18-sided screw without an edge. Only 6 triangles are free.
- door 19 of 20. `WireBoxTerminals`: the brass socket has 10 sides and needs 12. Eight blocks times 14 triangles = 112 more, 42 are free, so about 70 must go elsewhere in the wire box.
**25 December, 12:35 AM: all of these are fixed** (commit 81d42d0), seen without a bake by `bash f4/shapecheck.sh lever,radio,door` (runs shape.py and inside_out.py on the raw shapes):
- Lever tongue is .008 shorter, gap .021 over the whole swing. The slot lining starts at the desk, so it is a closed cup.
- Dial mark: even sloped edge, corners and point a little blunt, 48 triangles.
- Radio skirt: lower edge is .026 high and counts as thin. Still 594 triangles.
- Porcelain blocks lost the 14 triangles against the plate each, the sockets got 12 sides. Still 1,520.

**25 December, 2:20 AM, paused at 85% of the 5-hour limit** (reset 5:20 AM). Third bakes, bar.py:
- radio 14 of 14, door with blocks 20 of 20, knob2 and knob3 16 of 16 (evening). Ready for the critic.
- lever 22 of 23: the arm comes within .018 of the fork at -15 degrees (needs .02). By calculation it is the round hub on the arm against the fork cheeks, so the hub is .138 wide now, was .15. NOT baked or checked yet.
- box NOT baked in its new shape: the paint of the terminal strip stopped with an error (a width that is itself a texture went into `near`). Line rewritten, NOT run yet. The strip is the first surface in the row, so another one may still stop. The 13 checks printed for the box belong to the FIRST try, ignore them.

**25 December, 7:45 AM, paused at 83% of the 5-hour limit** (reset 10:20 AM). All six sets pass bar.py:
- The two open points above are done. Lever: arm gap .022. Box: the terminal strip paint runs; its first bake (6:05 AM) failed on sharp edges 2.8% and coarse round parts 26.9%, so bundle, cable and single wires are thinner now: 1.3% and 5.3%, sharpness 131, 3,424 triangles.
- Chips: the broken edge of the enamel is darker than the paint, no pale line. In the lever and box bakes. Knobs 2 and 3 do not have it yet, the door (1:42 AM) neither. The approved knob 1 keeps its old chips.
- Looked at so far: only the small previews of lever and box. No critic in round 2, no big picture.
- Copies: `Downloads/BlackWaterModels/F4_R64/not_judged_yet/<set>`, scripts of the scratch folder `f4/` in `F4_R64/_tools`.
- Blender is free. Order from the lead: yard batch 1 next, then knobs 2 and 3.

## Next steps
1. After yard's batch: `bash f4/gate3.sh; bash f4/bake_full.sh knob2`, the same for `knob3`. Both must say 0 failed. gate3 waits until Studio is in Edit and no Blender runs.
2. Pictures: `bash f4/look.sh <views> 700 18`, gate3 before each call. Views 1: `lever_1stud,lever_3studs,lever_8studs,lever_side,mark_1stud,mark_3studs,mark_8studs,mark_6studs,knob2_1stud,knob2_3studs,knob2_8studs,knob3_1stud,knob3_3studs,knob3_8studs,desk_all,desk_knobs`. Views 2: `radio_1stud,radio_3studs,radio_8studs,radio_side,radio_stand,wires_stand,wires_8studs,wires_3studs,wires_right,wires_1stud,wires_left1,wires_door`.
3. Second critic, only under 65% of the 5-hour limit, three critics: lever and mark, knobs and radio, box with door and blocks. Brief: `f4/critic.txt`. Third and last try after that.
4. Whatever still fails goes into the picture with its faults named. `python f4/sheet.py` makes `batch4_machines_painted.jpg` (old window beside each machine). Send it to the lead with the critic's words, say that knob 1 keeps the old chips.
5. Copy the judged deliveries to `Downloads/BlackWaterModels/F4_R64/`, update `batch4_floor4.md` (size of DialMark, new counts), `R64_floor4_build.md`, primer.
