# R65 inside: the lift room first, then the other yard buildings

Session `inside` (`local_3446477f-c241-4a72-9591-6e796697eb3c`), 24 December 2026. Preparation only: nothing changed in Studio, nothing saved or published. Building starts on the lead's go.

Data read in Edit mode with `tools/studio/r65/mesh_read.py` and `contact.py`; raw output in `tasks/R65_inside/`.

## 1. The lift room, piece by piece (`SurfaceYard.15_ShaftHall`)

Two generations stand in this room, and neither is what Floors 4 and 5 look like today:
- **`ShaftHallKit`** (36 meshes, 20 November): shapes from Blender, but only a plain tiled material on them. No wear, no own texture. These are 36 of the 41 meshes without a texture pack. The other 5 are glass panes and need none.
- **13 props named `F4...`**: copies of the FIRST Floor 4 set. Ryan's agent replaced that set on Floor 4 on 22 December, so not one mesh is shared with Floor 4 now. One small picture repeats up to 28 times over a prop. Picture: `R65_inside/f4_first_second.jpg` (first set = what stands in the lift room).
- **The 149 plain blocks:** 90 are the lockout board, 52 door frames, hazard strips and wall backing in `Shell`, 5 roof, 1 crane plate, 1 shutter box.

| Piece | Now | Verdict | Why |
|---|---|---|---|
| Crane: bridge, end carriages, runway (`SH_Crane*`), `CraneCapacity` | 7,900 triangles, flat yellow | **New, batch 1** | The largest thing in view from the door. No hoist detail, no wear, the load plate is a block |
| High-bay lamps x7 (`SH_HighBay*`) | 13,468 triangles | **New, batch 1** | Plain grey shades, a glowing disc for a bulb. Keep `LightAnchors` |
| Workbench corner (9 `SH_` meshes: bench, vice, pegboard, toolbox, papers, mug) | 2,860 | **New, batch 1**, one prop | Wood and paint tile, pegboard is one flat board |
| Notice board (4 `SH_Notice*`, `SH_Pins`) | 700 | **New, batch 1**, one prop | Blank papers |
| `F4DrumRack` | 5,184, 6 meshes | **New, batch 1** | Old set, bright red, green and blue |
| `F4Lockout` | 90 blocks | **New, batch 2**, one mesh | The only prop still made of blocks. Behind its lower half the wall steps back about .25 stud |
| `F4GaugeBoard` | 7,524, 8 meshes | **New, batch 2** | Dial faces blur: 113 px per stud at the worst spot (bar: 128) |
| `F4Lockers` x2 | 1,716 each | **New, batch 2**, two door sets | Two identical copies side by side |
| `F4PartsShelf` | 12,548, 7 meshes | **New, batch 2** | Old set, heaviest prop in the room |
| `F4HoseReel` | 3,808 | **New, batch 2** | Old set |
| Door frames: `Jamb` x8, `Head` x4, `Hazard` x16, `ShutterBox` | plain blocks | **New, batch 2** | Sharp edges at eye height beside the way in. Blocks stay as invisible colliders |
| Column guards (`SH_Guards`, `SH_GuardBlack`) | 4,288 | **New, batch 2** | Flat yellow and black |
| `F4OfficeDesk`, `F4SampleBench`, `F4ChemDosing`, `F4CableDrum`, `F4IBC`, `SH_Pallets`, `SH_Sacks` | 1,584 / 3,676 / 5,572 / 9,180 / 2,200 / 2,288 / 176 | **New, batch 3** | Old set. The caged tote (`F4IBC`) looks too young for these works: see question 2 |
| Floor floods x2 (`SH_Floods`, `SH_FloodGlass`) | 1,168 | **New, batch 3** | Keep `LightAnchors` |
| Pipes and hangers (`SH_Pipes`, `SH_PipeHangers`) | 5,464 | **New, batch 3** | No flanges, plain paint |
| Columns (`SH_Columns`) | 11,232 | **Repair, batch 3** | 7 pieces inside out. Shape is good, needs base bolts and paint |
| Trusses x4, purlins | 24,232 | **Repair, batch 3** | Shape is good. Plain paint plus stain patches (bar, method E1), not own maps |
| `FireExtinguisher` | 3,228 | **Keep**, move | Same as Floor 3's 32 copies, sharp. Hangs .11 stud off its support |
| `SafetyNotice` | 2 meshes and lettering | **Keep** for now | Sign rules are the lead's |
| Wall sheets, plinths, flashing (`R55_Walls`) | 176 meshes | **Keep** | New since 22 December |
| Floor slabs A to C, roof deck, skylights | | **Keep** | Structure. Roof is over 20 studs up |
| `F4ArchiveBoxes` | empty model | Nothing to see | Leave it, a script may look for the name [UNCLEAR] |

**Contact check** (`contact_15.txt`): 2 pieces without contact, the lockout board and the extinguisher. The other 131 findings compare bounding boxes of room-wide meshes, so they prove nothing. Crossing parts are judged by eye in the Studio turn.

**Scripts:** the hall's parts carry no prompt, sound, script or `Ref`. `Rain` looks for the folder name `15_ShaftHall`, `ElevatorService` for `EntryBarrier`. Those names stay, and so do both `LightAnchors` groups.

## 2. The other buildings

Tested with pathfinding in Edit mode (controls passed). Not walked, and jumping over things was not tried.

| Building | Can a player get in? | Seen from the road | Verdict |
|---|---|---|---|
| `02_ShaftHeadHouse` | **Yes**, straight from the lift room | Entrance frame, a little of the tower | Second. 35 blocks in `Entrance` first (beside the lift), then the tower inside and `ShaftSump` |
| `03_FiltrationHall` | No path found | Part of the structure, catwalks, vats (about 66 of 607 pieces) | Third: only what shows through the open side. 32 lamps are plain blocks |
| `04_PumpHouse` | No path found | Shutter door, 4 of 14 inside pieces | Fourth: only what shows past the shutter |
| `05_ControlBooth` | No path found | **Nothing** (0 of 230 pieces) | Last, or not at all. 67 blocks in the console nobody sees |
| Gatehouse stall | No, but every player talks to Hale there | Yes, close up | Move it up to second: seen from 5 studs in every round. Hale, the desk and the window opening stay |

## 3. Plan for the lift room

- **One mesh and one share of a texture sheet per prop**, like the new Floor 4 set. Today one drum rack is 6 meshes with 6 materials.
- Today the room's props use 21 colour pictures on 62 meshes, plus 15 tiled materials for `ShaftHallKit` and 2 sheets for the walls.
- Same place, same footprint, same collision as now. New meshes do not collide; old collidable parts stay as invisible colliders. Old parts go to `ServerStorage.BackupR65`.
- Scale 28 cm a stud. Edges bevelled, own maps, wear with a cause (bar M1 to M11).

| Prop (proposed bar row) | Class | Size in studs | Most triangles | Now | Texture sheet (2048) |
|---|---|---|---|---|---|
| HallCrane | large | 61.5 x 4 x 3.2 | 9,000 | 7,900 | Crane |
| HallHighBay x7, two looks | large | 1.7 wide, 2.4 high | 900 each | 1,924 each | Boards |
| HallBench | machine | 6 x 5.6 x 2.3 | 6,000 | 2,860 | Bench |
| HallNoticeBoard | machine | 3.6 x 2.2 x .15 | 900 | 700 | Boards |
| HallDrumRack | machine | 5 x 5.2 x 2.9 | 5,000 | 5,184 | Drums |
| HallLockout | machine | 3 x 2.4 x .3 | 2,500 | 90 blocks | Boards |
| HallGaugeBoard | machine | 5.4 x 3.8 x .5 | 4,000 | 7,524 | Boards |
| HallLockers x2 | machine | 4.9 x 6.8 x 2.1 | 2,000 each | 1,716 each | Stores |
| HallPartsShelf | machine | 5.8 x 7 x 1.4 | 6,000 | 12,548 | Stores |
| HallHoseReel | machine | 3 x 3.4 x .9 | 3,000 | 3,808 | Drums |
| HallDoorFrame | machine | 12 high | 1,500 each | blocks | Steel |
| HallGuard x12 | machine | .5 x 1.5 x 2 | 350 each | 4,288 in all | Steel |
| HallDesk, HallSampleBench | machine | as now | 3,000 / 3,500 | 1,584 / 3,676 | Desk |
| HallDosing, HallCableDrum, HallPallets | machine | as now | 5,000 / 4,000 / 2,500 | 5,572 / 9,180 / 2,464 | Dosing |
| HallFlood x2, HallPipes | machine / large | as now | 700 each / 5,000 | 1,168 / 5,464 | Steel |
| Columns, trusses, purlins | large | as now | 34,000 | 35,464 | plain paint plus stains |

**Eight 2048 sheets for the whole room**, at most three in one batch (bar P4 allows six).

## 4. Real photos (gate 1), state on 24 December, 9:30 PM
| For | Photo | Year | Use |
|---|---|---|---|
| Crane | [Claymills Pumping Station, Burton: crane](https://claymills.org.uk/tour/cd4.html), British water works, opened and looked at | Victorian crane, photo later | Crab on two rails, exposed gear, painted plate "MAX LOAD 3 TON WITH WIRE ROPE" |
| Crane | [Science Museum, model of an electric 5 ton crane](https://collection.sciencemuseumgroup.org.uk/objects/co52618/model-electric-overhead-travelling-5-ton-crane), opened and looked at | before 1935 (object 1908-35) | Two girders, end carriages with a wheel at each end, runway on posts |
| Drums | [Wikipedia, drum (container)](https://wikipedia.com/wiki/Oil_drums), size only | | 584 mm wide, 876 mm high = 2.09 x 3.13 studs |
| Lamps | Dealer listings of Thorlux and Simplex shades, 1950s, size from the search text, no picture opened | 1950s | 40 to 46 cm wide = 1.4 to 1.65 studs |

**Gate 1 is NOT complete.** The crane has two of three photos. Lamps, bench, notice board and drum rack still need theirs before paint. Two Historic England records (CC007959, AA031864) turned out to have no picture online.

## 5. Questions for the lead
1. **Fresh models for all, or reuse?** Floor 4 now has good single-mesh versions of the drum rack, cable drum, tote, parts shelf and lockout board. Reusing them costs no new texture. Chinmay asked for "a fresh blender model", so my advice is fresh models here, in the same style.
2. **The caged plastic tote:** drop it from the lift room and put two more drums or glass carboys there? My advice: yes.
3. **Triangle limits** in section 3: OK as proposed?
4. **Gatehouse stall before the head house?** My advice: yes.

## 6. Where this stands and the next steps (24 December, about 9 PM)
- **Done:** lists, plan, Floor 4 half of the style note (`R65_inside/style_floors_5_4.md`), measurements, script for the grey batch (`art/hq/kits/hall_lift_a.py`: crane, lamp, bench, notice board, drum rack).
- **Grey picture:** `tools/studio/r65/grey.ps1 hall_lift_a inside` waits for the Blender slot, then renders to `art/hq/out/inside`. NOT run yet, so the shapes are unseen and the triangle counts unknown.
- **Studio turn:** in the line as `inside`. Start Play, wait until the yard stands, run `python tools/studio/r65/shoot_hall.py art/hq/out/inside/play`, stop Play, release the turn. The script has NOT been run yet. The other buildings still need pictures.
- **Missing for "done":** pictures in both lists, Floor 5 in the style note (yard shares its pictures), photos for lamp, bench, notice board and drum rack.