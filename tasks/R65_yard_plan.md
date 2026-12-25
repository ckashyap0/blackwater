# R65 yard: ranked list, DRAFT (25 December, 12:35 AM)

**Status: the lead agreed to the order and limits as a draft (25 December). Written from counts, before the look in Play.** The pictures may change the order and add my own R55 models. Nothing is built. No building before the lead's go.
Order = how long and how close a player sees it on the way car, checkpoint, gate, plaza, entrance. Numbers: `near_groups.luau`, `yard_near.luau` (Edit, read only).
Classes as in `R63_quality_bar.md`: hand 256, machine 128, large 64 pixels per stud. Sizes come from the parts that are there today; M1 (real proportions) is checked per piece before the grey model.

## Batch 1: the gate (everyone stops here, 0 to 12 studs)
Read part by part on 25 December (Edit): the two leaves are already meshes with their own surfaces (`LeafW_*`, `LeafE_*`, eight meshes). Plain blocks: both piers and caps, four signal heads with three lamps each (12 lenses, 36 hood parts), hinges, track, hazard stripes, the sign board. First model for Chinmay: GateSignalHead together with GatePier.

| Prop | Class | Most triangles | Copies | Today | Fails without |
|---|---|---|---|---|---|
| GatePier | machine | 1,500 | 2 | block 2 x 18 x 2 and a cap | Bonded brick or cast concrete (after the look), cap with a drip edge, a chipped corner at bumper height |
| GateSignalHead | machine | 2,500, aim 1,800 | 4 | 13 blocks each, flat coloured squares | Three ribbed round lenses in deep hoods, cast case, bracket, cable entry |
| GateHingeSet | machine | 900 | 6 | bracket, knuckle, strap as blocks | Pin, strap, four bolts, grease run |
| GateTrack | machine | 900 | 1 | one block 16.8 long | Rail set in concrete, grit in the groove, end stop |
| GateSignBoard | hand | 500 | 1 | board, plate and triangle | Pressed plate, two posts or clips, small print |
| GateReader | hand | 2,000 | 1 | seven small meshes, one with a surface | One body on a post, wear at the slot. Keeps its keypad and a small dull display |
| GateLeaf | machine | keep | 2 | eight meshes | Only if the look in Play says so. The moving parts, their names and `LeafCollision`, `NoClimbLeaf`, `GateCheckpoint` stay untouched |

The lamps change colour by script: read which parts it switches before the lenses become one mesh, and keep each lens a part of its own.

## Batch 2: the way in (straight ahead during the whole walk)
Today: 02 Entrance 39 plain blocks, Facade 18, ShaftHall Shell 52.
EntranceDoorLeaf (machine, 2,000, 2 copies, moves if it does today), EntranceFrame (machine, 1,200), EntranceCanopy (machine, 1,800), EntranceSteps (machine, 1,000), BulkheadLamp (machine, 900), HallWindow (machine, 1,200), WallPierBrick (large, 600), RainPipe (machine, 900).

## Batch 3: signs and wall (25 studs, and 8 studs at the gate)
Today: SafetySignage 139 plain blocks, PerimeterWall 230.
SignPlateSmall (hand, 120), SignPlateLarge (hand, 200), SignPost (machine, 300), WallPlinth (machine, 400), WallCoping (machine, 400), WireArm (machine, 250). Signs stay few, small and real, sentence case (Chinmay's rule of 22 December).

## Batch 4: brick hut beside the walk (13 to 28 studs)
Today: 27 plain blocks. HutWalls (machine, 1,500), HutRoofSlab (large, 500), HutDoor (machine, 1,500), HutVent (machine, 400), HutLamp (use BulkheadLamp).

## Batch 5: ground under the feet
Today: 01 and 18 ground slabs and road lines. KerbDrain (machine, 600), GullyGrate (machine, 700), SlabJointStrip (machine, 200), VergeEdge (machine, 400), PuddleEdge (machine, 200). First Studio change of the whole job: lift `WalkLine`, `Line_Long`, `Patch_A` and `Patch_B` to .05 studs or more.

## Batch 6: along the drive (8 to 30 studs, seen from a moving car)
Hedge (large, 1,800, three shapes), ScrubClump (large, 500, three shapes), RoadRock (large, 300, three shapes). Parked cars: no new shape, only drive's black glass on all eight, after the lead approves it.

## Batch 7: other fronts
Booth outside (3 plain blocks at the steps, 25 in the structure), pump house front (14), filtration hall front (71). Props named after the look.

## Not on the list
Horizon, Borderlands and pylons (190 studs and more). `15_ShaftHall.Lamps` and, until it reports done, the two lamps in `02_ShaftHeadHouse.Lamps` belong to `arrival`; pictures of that front come after it. Everything behind a door belongs to `inside`.

## Textures and download size (to agree with motion)
- One shared 2048 set per batch, and no part of it used twice on one model. Own sets only for what a player handles or reads.
- Open conflict: M6 of the bar wants own maps for every model, the lead's loading order wants fewer sets. **The lead decides.** Shared sheets where every model has its own area meet both.
- Every batch removes at least as much texture as it adds. motion's number for the yard download is needed before batch 1 is painted.

## Photos for batches 1 and 2
In `R63_bar/refs.md`, section "Yard gate and way in (R65)".

## Answers of the lead, 25 December
- **Textures:** one 2048 sheet per batch, every model with its own area, nothing used twice. Pixels per stud of each class still count.
- **Year of the yard:** today, about 30 years after 1996, never named. Works from 1962, mended ever since, a few worn later things from the 1980s and 1990s. Nothing that looks newer than about 2000, no touch screen, no LED strip, no printed year.
- **Batch 1:** grey shapes may start. No paint before the lead's go and motion's number for the yard download.
- **Batch 5:** the four lines and patches may be lifted in the first Studio change, with a backup.

## Grey shapes, round 1 (`art/hq/kits/yard_gate.py`, picture `R65_yard/gate_grey_round1.jpg`)
- GatePier: concrete, because the wall beside it is concrete. Broken corner at bumper height with the bar showing, day joint, cap with drip groove, cable pipe with box. Same outline as the old block above 1.5 studs, foot 2.4 wide.
- GateSignalHead: 200 mm lenses (.71 stud, real size). The glowing `Lamp*` parts stay parts of their own with their `GateStatus` attribute: `MechanismController` line 112 only sets their transparency. They become round and move with the lens spacing (.95 instead of .85).
- Not measured by `bar.py` yet (needs an export), not placed in Studio.
