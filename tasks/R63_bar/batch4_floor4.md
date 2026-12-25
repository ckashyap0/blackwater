# Floor 4 batch 4, hands on the machines (C1 to C3): grey models (24 December, 12:25 AM)

**Gate 1 (photos):** done, `refs_floor4.md`.
**Gate 2 (rough):** grey shapes at the right size are done. Picture `batch4_floor4_rough.jpg`, numbers `batch4_floor4_sizes.json`. **Not done: placed and played.** That needs the finish note of Ryan's agent and a Studio turn.
Nothing here is in Studio, painted, saved or published.

The picture with the photos beside the models is not in the repo, because the photos are not ours: `R64_floor4_grey_beside_photos.jpg` in the lead's shared notes folder.

Build again: `python art/hq/assemble.py art/hq/kits/f4_hands_on.py <out.py>`, then Blender with `-- <folder> --rough` (about 1 minute, one Blender at a time).

## Sizes (studs, wide x deep x high)
Numbers of the painted models since 25 December (the grey ones were a little different, see `batch4_paint.md` for what changed).

| Part | Size | Triangles | Limit |
|---|---|---|---|
| DialKnob (block) with DialKnob_Knob | block 1.10 x .90 x .52, knob .75 across, .38 high | 886 | 900 |
| DialSet (plate, fork) with DialSet_Arm | plate .50 x .84, 1.02 high with the lever | 862 | 900 |
| DialMark | a segment of the dial, .19 x .03 x .17, covers r .62 to .79 (middle at r .705) | 48 | 60 |
| RadioKnob | .75 across, .35 deep | 594 | 600 |
| WireBoxBody | box 6.0 x 1.4 x 5.6, conduits up to 16.0 above the floor | 3,410 | 3,430 |
| WireBoxDoor | 5.94 x 5.54, open 110 degrees | 1,014 | 1,040 |
| WireBoxTerminals | 8 blocks .60 x .34 x .50, 8 tags .50 x .36 | 1,520 | 1,530 |

The whole wire box is 5,944 of the planned 6,000.

## Checked
- **`art/hq/shape.py`:** no part is over the limits for hard edges (2%) and round sides (6%). With every face counted (25 December): WireBoxDoor 2.0% hard edges and 4.3% on round sides, lever 1.4%, WireBoxBody 1.3% and 3.2%. DialMark is over on round sides, but on .07 studs of edge in all: ignored, the lead's decision.
- **Moving parts:** the pump knob clears its block by .024 over a full turn, the lever clears its plate and fork by .024 over 60 degrees (at least .02 needed).
- **Room (read only, in Edit):** apart from the old wire box, which this one replaces, nothing stands where the box, its open door and the cable loop go. The desk top is flat and empty at y -126.94 under all three blocks and the lever.
- **`bar.py` on the painted models:** 0 failed on every set, see `batch4_paint.md`.

## Where the plan did not fit, and what I did
1. **Knob blocks:** at z -100.5 they stand .15 inside the keyboard. They go to **z -100.7**, .05 clear of it.
2. **Radio knob:** the old knob is baked into Ryan's new `BW5_RadioSetBody` (radius about .28, .27 deep, centre y -125.65, z -79.27). The new knob is a hollow cap that covers it, so nobody has to cut the model. The gap inside is about .03, read from a rough grid. Measure it again when placing.
3. **Conduits:** the left one would run across the emergency light above the box. All three now stand in the middle and on the right, 1 stud clear of it.
4. **Terminal strip:** the 14-way strip along the top comes from the Crayford photo. It stands where the plan had fuses and the earth bar.
5. **Left out, no photo:** fuses, earth bar, wiring card, door louvre. The letter tags stay, the puzzle needs them.

## Must be right before placing
Our scripts turn a part about its own middle and its own X, Y or Z.
- **Pump knob:** the painted model is upright. Tilt it back by 20 degrees in Studio (`batch4_knob.md`).
- **Radio knob:** attribute `SpinAxis='Z'`.
- **Lever arm:** put it in a model named by the Ref `DialSetArm`, with an invisible block on the hinge as `PrimaryPart`. Without it the lever swings round its waist.

## Rows for the table in `R63_quality_bar.md` (agreed by the lead, in the table since 24 December)
| Prop | Class | Most triangles | Colour test | Plan | Fails without |
|---|---|---|---|---|---|
| DialKnob | hand | 900 | no | C1 | block leaning to the player, skirt, grip with a white line, two screws |
| DialSet | hand | 900 | no | C1 | ball on a collar, fork with a pin, slot, four screws |
| DialMark | hand | 60 | no | C1 | radial sides, point towards the middle |
| RadioKnob | hand | 600 | no | C2 | finger notches, metal screw, white line, covers the old knob |
| WireBoxBody | machine | 3430 | no | C3 | folded lip, cream plate on screws, laced wires, terminal strip, conduits to the ceiling, cable loop |
| WireBoxDoor | machine | 1040 | no | C3 | two hinges, catch, stiffening ribs |
| WireBoxTerminals | hand | 1530 | no | C3 | porcelain blocks with brass screws, a tag on two screws beside each |

## Next
1. All machines are painted: `batch4_paint.md`, picture `batch4_machines_painted.jpg`. Chinmay judges by eye, the critic follows on 28 December.
2. In the Studio turn: first a picture of each old window (Dials, Radio, Wires), then the grey models placed beside them.
