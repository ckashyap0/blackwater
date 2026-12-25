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

## State at 8:50 PM, second try written, NOT baked
Words of the first critics: `batch4_critics.md`. Grades of try 1: lever B+, dial mark FAIL, box FAIL, door B+, blocks FAIL, knob 2 FAIL, knob 3 B+, radio knob B+.
Changed after that (commit of 8:45 PM and later, all in `f4_hands_on.py` and `f4_hands_paint.py`):
- **Chips everywhere:** `worn_masks` makes round bites that overlap, with a sloping lip and the darkest rust in the middle. Flat test picture without Blender: `python f4/chipmask.py f4/chips.png` (40 s).
- **Lever:** real slot in the plate, a tongue of the arm runs in it, fork on riveted feet, low round screws, two broken chips on the ball. **Mark:** segment of the dial with radial sides, r .62 to .79. The stand-in gauge has the scale of the real desk now (`BW5_DialFaceV2`, read from `R56_floor4/mach2/M_MainControlDesk_S.jpg`).
- **Knobs 2 and 3:** no skirt nick, white line ends at the grip, more gloss, deeper ticks, chip on the right edge of knob 3 moved. **Radio:** 18-sided screw, 36-sided skirt, no skirt nick, white line is a painted groove (surface `White` is gone).
- **Box:** bundles get thinner and end in the last block (`rope`), flanged gland, junction box for the cable at (3.4, 3.66), number strip painted on the terminal strip, box floor greener. **Door:** ten raised rivets, no lone rust blob. **Blocks:** 12-sided sunk screws, socket with a real hole, burn centred on it, white chips, painted tag screws, brighter tags.

Triangles: the plan gives the wire box 6,000 in all. The split over its three rows in the bar table is mine: move it to the new counts, the sum must stay at 6,000 or less. DialSet with its arm must stay under 900, RadioKnob under 600.

## Next steps
1. `f4/tri.py` (made from `f4/tritail.py`) counts triangles and lists surfaces without paint: result in the log of that run. Cut where a limit is passed, set the `mesh(...)` limits and the bar rows.
2. Bake lever, knob2, knob3, radio, box, door: `bash f4/gate2.sh; bash f4/bake_full.sh <set>`, about 3 to 8 minutes each, one at a time, floor3 takes turns with us. bar.py must say 0 failed. Box sharpness: ten splits of the map gave 121 to 127 of 128 with the OLD shapes (weak spots are tiny bevel corners against the wall). Measure again, then drop those bevels.
3. Pictures: `bash f4/look.sh <views> 700 18`. New views: `mark_1stud`, `mark_3studs`, `mark_8studs`.
4. Second critic, only under 65% of the 5-hour limit. Brief: `f4/critic.txt`. Ask for the same grades. Third and last try after that.
5. Whatever still fails goes into the picture with its faults named. `python f4/sheet.py` makes `batch4_machines_painted.jpg` (old window beside each machine).
6. Copy deliveries to `Downloads/BlackWaterModels/F4_R64/`, update `batch4_floor4.md` (size of DialMark, new counts), `R64_floor4_build.md`, primer, report to the lead with the critic's words.
