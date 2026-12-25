# R65 yard: ranked list, DRAFT (25 December, 12:35 AM)

**Status: draft from counts and distances, before the look in Play.** The pictures may change the order and add my own R55 models. Nothing is built. No building before the lead's go.
Order = how long and how close a player sees it on the way car, checkpoint, gate, plaza, entrance. Numbers: `near_groups.luau`, `yard_near.luau` (Edit, read only).
Classes as in `R63_quality_bar.md`: hand 256, machine 128, large 64 pixels per stud. Sizes come from the parts that are there today; M1 (real proportions) is checked per piece before the grey model.

## Batch 1: the gate (everyone stops here, 0 to 12 studs)
Today: 82 plain blocks, signal lamps are flat coloured squares. First model for Chinmay: GateSignalLamp together with GatePier.

| Prop | Class | Most triangles | Copies | Fails without |
|---|---|---|---|---|
| GatePier | machine | 1,500 | 2 | Bonded brick, stone cap with a drip edge, a chipped corner at bumper height |
| GateLeaf | machine | 4,000 | 2 | Tube frame with welds, brace, mesh or bars as geometry, mud at the foot |
| GateHinge | machine | 700 | 4 | Pin, two straps, four bolts, grease run |
| GateTrack | machine | 900 | 1 | Rail set in concrete, grit in the groove, end stop |
| GateSignalLamp | machine | 1,200 | 2 | Ribbed round lens in a deep hood, cast case, cable entry |
| GateMotorBox | machine | 1,500 | 1 | Door with hinges and a lock, conduit into the ground |
| GateNamePlate | hand | 400 | 1 | Raised letters on a cast plate, four screws |

GateLeaf moves, so M12 applies and its name, pivot and collision stay exactly as the gate script expects. Read that script before the grey model. [UNCLEAR] which of the 42 meshes there already pass: the look decides.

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
Horizon, Borderlands and pylons (190 studs and more). `15_ShaftHall.Lamps` belongs to `arrival`. Everything behind a door belongs to `inside`.

## Textures and download size (to agree with motion)
- One shared 2048 set per batch, and no part of it used twice on one model. Own sets only for what a player handles or reads.
- Open conflict: M6 of the bar wants own maps for every model, the lead's loading order wants fewer sets. **The lead decides.** Shared sheets where every model has its own area meet both.
- Every batch removes at least as much texture as it adds. motion's number for the yard download is needed before batch 1 is painted.

## Photos for batches 1 and 2
In `R63_bar/refs.md`, section "Yard gate and way in (R65)".
