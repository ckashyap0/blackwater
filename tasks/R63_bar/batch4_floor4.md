# Floor 4 batch 4, hands on the machines (C1 to C3): grey models (24 December, 12:25 AM)

**Gate 1 (photos):** done, `refs_floor4.md`.
**Gate 2 (rough):** grey shapes at the right size are done. Picture `batch4_floor4_rough.jpg`, numbers `batch4_floor4_sizes.json`. **Not done: placed and played.** That needs the finish note of Ryan's agent and a Studio turn.
Nothing here is in Studio, painted, saved or published.

The picture with the photos beside the models is not in the repo, because the photos are not ours: `R64_floor4_grey_beside_photos.jpg` in the lead's shared notes folder.

Build again: `python art/hq/assemble.py art/hq/kits/f4_hands_on.py <out.py>`, then Blender with `-- <folder> --rough` (about 1 minute, one Blender at a time).

## Sizes (studs, wide x deep x high)
| Part | Size | Triangles | Limit |
|---|---|---|---|
| DialKnob (block) with DialKnob_Knob | block 1.10 x .90 x .51, knob .75 across, .39 high | 518 | 900 (block 200, knob 700 as planned) |
| DialSet (plate, fork) with DialSet_Arm | plate .50 x .84, 1.02 high with the lever | 864 | 900 |
| DialMark | .10 x .03 x .30 | 16 | 60 |
| RadioKnob | .75 across, .34 deep | 464 | 500 |
| WireBoxBody | box 6.0 x 1.4 x 5.6, conduits up to 16.0 above the floor | 3732 | 3735 |
| WireBoxDoor | 5.94 x 5.54, open 110 degrees | 918 | 920 |
| WireBoxTerminals | 8 blocks .60 x .34 x .50, 8 tags .50 x .36 | 1344 | 1345 |

The whole wire box is 5,994 of the planned 6,000.

## Checked
- **`art/hq/shape.py`:** no part is over the limits for hard edges (2%) and round sides (6%). Closest to the limit: DialMark with 1.96% hard edges, WireBoxBody with 4.6% on round sides.
- **Moving parts:** the pump knob clears its block by .024 over a full turn, the lever clears its plate and fork by .026 over 60 degrees (at least .02 needed).
- **Room (read only, in Edit):** apart from the old wire box, which this one replaces, nothing stands where the box, its open door and the cable loop go. The desk top is flat and empty at y -126.94 under all three blocks and the lever.
- **Not run:** the rest of `bar.py`. It measures paint and maps, and there are none yet.

## Where the plan did not fit, and what I did
1. **Knob blocks:** at z -100.5 they stand .15 inside the keyboard. They go to **z -100.7**, .05 clear of it.
2. **Radio knob:** the old knob is baked into Ryan's new `BW5_RadioSetBody` (radius about .28, .27 deep, centre y -125.65, z -79.27). The new knob is a hollow cap that covers it, so nobody has to cut the model. The gap inside is about .03, read from a rough grid. Measure it again when placing.
3. **Conduits:** the left one would run across the emergency light above the box. All three now stand in the middle and on the right, 1 stud clear of it.
4. **Terminal strip:** the 14-way strip along the top comes from the Crayford photo. It stands where the plan had fuses and the earth bar.
5. **Left out, no photo:** fuses, earth bar, wiring card, door louvre. The letter tags stay, the puzzle needs them.

## Must be right before placing
Our scripts turn a part about its own middle and its own X, Y or Z.
- **Pump knob:** export it upright and tilt it 20 degrees in Studio. Baked at a slant, as in the grey file, it would wobble.
- **Radio knob:** attribute `SpinAxis='Z'`.
- **Lever arm:** put it in a model named by the Ref `DialSetArm`, with an invisible block on the hinge as `PrimaryPart`. Without it the lever swings round its waist.

## Rows for the table in `R63_quality_bar.md` (for the lead to agree)
| Prop | Class | Most triangles | Colour test | Plan | Fails without |
|---|---|---|---|---|---|
| DialKnob | hand | 900 | no | C1 | block leaning to the player, skirt, grip with a white line, two screws |
| DialSet | hand | 900 | no | C1 | ball on a collar, fork with a pin, slot, four screws |
| DialMark | hand | 60 | no | C1 | point towards the scale |
| RadioKnob | hand | 500 | no | C2 | finger notches, metal screw, white line, covers the old knob |
| WireBoxBody | machine | 3735 | no | C3 | folded lip, cream plate on screws, laced wires, terminal strip, conduits to the ceiling, cable loop |
| WireBoxDoor | machine | 920 | no | C3 | two hinges, catch, stiffening ribs |
| WireBoxTerminals | hand | 1345 | no | C3 | porcelain blocks with brass screws, a tag on two screws beside each |

## Next
1. The lead looks at the picture.
2. Paint one model and run `bar.py` and the picture critic. My proposal: the pump knob with its block, because it is small and shows black plastic, cream paint and screws at once. Then one picture to Chinmay, before the rest.
3. Place and play the grey models in the Studio turn.
