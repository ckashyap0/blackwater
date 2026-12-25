# Batch 4, paint of the Floor 4 machines (C1 to C3)

24 December 2026, 5:30 PM. Chinmay said yes to the grey machines and the pump knob ("Good for the decided ones", "Please finish the rest"). Blender only: nothing in Studio, saved or published.

Paint: `art/hq/kits/f4_hands_paint.py` (shapes stay in `f4_hands_on.py`, unchanged). The first pump knob keeps the paint Chinmay approved.

| Set | Models | Map | State |
|---|---|---|---|
| lever | DialSet, DialMark | 1024 | baked 25 Dec 11:54 AM, 23 of 23 |
| knob2, knob3 | DialKnob, other seed, chips, nick, rusty screw | 1024 each | baked 25 Dec 11:48 AM, 16 of 16 each |
| radio | RadioKnob | 1024 | baked 25 Dec 1:36 AM, 14 of 14 |
| box | WireBoxBody | 2048 | baked 25 Dec 11:52 AM, 13 of 13 |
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

**25 December, 7:45 AM:** wire box 13 of 13 and lever 23 of 23, but with the old checker, which skipped most visible faces.

**25 December, 12:15 PM: DONE except the critic. Nothing in Studio, saved or published.**
- **Checker fixed on main (3a4417d), merged here.** With every face counted: knobs, radio knob and blocks pass, door 2.0% sharp (at the line, back counted, the lead says fine). Wire box had 8.7% and the lever 3.3%, limit 2%.
- **Shapes changed (c8f575b):** front edge of the cream back plate sloped, no hidden back; pipe clips and cable clip are flat steel; tongue of the lever sloped. Every face counted: box 1.3% sharp and 3.2% coarse, 3,410 triangles; lever 1.4% and 2.1%, 862 triangles, gap .024. DialMark reads 61% coarse on .07 studs of edge in all: ignored, the lead's decision.
- **Last bakes (11:45 to 11:54 AM), bar.py with the fixed checker:** knob2 16 of 16, knob3 16 of 16, box 13 of 13, lever 23 of 23. All with the darker chip edge.
- **Not baked again:** radio (1:36 AM) and door with blocks (1:42 AM). They passed the old bar.py and the lead's count of every face.
- **Big picture:** `batch4_machines_painted.jpg`, each machine beside its old window, parts named. The lead shows it to Chinmay.
- **My own doubts, no critic has seen this:** the scraped patch inside the door looks like brush strokes; the two top letter tags (A and C) stand in the shadow of the terminal strip; knob 1 keeps its older chips beside knobs 2 and 3.
- Copies: `Downloads/BlackWaterModels/F4_R64/not_judged_yet/<set>`, scripts of the scratch folder `f4/` in `F4_R64/_tools`.

## Next steps
1. Chinmay judges the big picture by eye.
2. Monday 28 December after 4 PM (weekly reset): ONE critic run over all sets, brief `f4/critic_all.txt`. It needs 24 lamp and torch pictures first, `bash f4/look.sh <views> 700 18`: `lever_1stud,lever_3studs,lever_8studs,lever_side,mark_1stud,mark_3studs,mark_8studs,mark_6studs,knob2_1stud,knob2_3studs,knob2_8studs,knob3_1stud,knob3_3studs,knob3_8studs,radio_1stud,radio_3studs,radio_8studs,radio_side,wires_8studs,wires_3studs,wires_right,wires_1stud,wires_left1,wires_door`. The nine torch pictures (`<view>_t`) are there. Fix only clear faults.
3. Move the sets Chinmay accepts from `not_judged_yet` to `F4_R64/`.
4. Studio only after the finish note of Ryan's agent and the lead's go: `R64_floor4_build.md`.
