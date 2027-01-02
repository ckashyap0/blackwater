# R65 inside: the lift room first, then the other yard buildings

## 0. Catch-up, 1 January 2027: this plan against today's main (R107)

Read from `origin/main` (b36473f), nothing merged. Read only: nothing changed in Studio, nothing in Blender, nothing saved or published. Where this section and the older ones below differ, this section counts.

**In short:** Ryan's side rebuilt the big steel of the lift hall on 29 December (R91). My crane is no longer needed. Workbench, lamp, notice board and drum rack are still needed as far as git shows. The workbench still fits at its agreed place, the drum rack has to move .6 studs.

**How sure this is:** the R91 note says one line about the hall ("`SurfaceYard.22_R91`, models from `props_x.py` plus existing Floor 3/5 kits, old parts in `ServerStorage.BackupR91.Yard`"). No script that placed the models is in git, and the loading list of the yard in git is from 25 December. So git proves which models were BUILT for the hall, not which ones stand there. "Built" below is from `art/ryan_f3kit/props_x.py`, "fits" is calculated from my readings of 24 and 25 December.

### My five models
| Model | Verdict | Proof | Room |
|---|---|---|---|
| **Crane** | **Done by Ryan's side. Drop mine** | `CraneSegR`, `CraneEndR`, `CraneHoistR`, `RunwaySegR`. Six pieces of 10.25 make 61.5 long and 1.75 deep, exactly the old `SH_CraneBridge`; four of 10.375 make 41.5 long and 1.3 deep, exactly the old `SH_CraneRunway` | None, theirs takes the place |
| **Workbench** (painted, `bar.py` 13 of 13) | **Still needed**, as far as git shows | No bench in `props_x.py`. An older kit has one (`WallBenchA`, `WallBenchB`), so look whether it was put there | **Yes.** North wall, x 14.0 to 20.0. The new lift post (`PortalJambR`) ends at x 10.08 with its foot: 3.9 studs free, 3 were asked for. Marty's spot did not change (`MartyDirector` changed for Floors 4 and 5 only) |
| **High-bay lamp** x7 (grey) | **Still needed**, as far as git shows | Not in `props_x.py`. `HighBayR` of the Floor 3 kit could hang there now | Yes, if `LightAnchors` is as before. `LightingTiersController` is unchanged |
| **Notice board** (grey) | **Still needed**, as far as git shows | Not in `props_x.py`. Floor 4's `NoticeBoard` kit could hang there | Yes, wall at z -25.8 to -22.2, between the columns |
| **Drum rack** (grey) | **Still needed, but moves** | Not in `props_x.py`. Floor 4's `DrumRackQ` could stand there | At the old place (z -26.9) its foot ends at z -29.54 and the new column (`HallColumnR`, column at z -30) starts at -29.47. With the new column guard (`ColGuardR`) that is -29.02. **New middle: z -26.3**, clear of both. It stays under the notice board (top y 107.07, board from y 107.10) |

### The rest of my plan for the lift hall
| Piece | Verdict | Proof |
|---|---|---|
| Columns (batch 3) | **Done by Ryan's side** | `HallColumnR`, 23.4 high like the old column, with the bracket for the crane beam |
| Column guards (batch 2) | **Done by Ryan's side**, probably for these columns | `ColGuardR`, "round a 1.2 square column" |
| Lift opening with warning bars (yard's, not mine) | **Done by Ryan's side** | `PortalJambR`, `PortalHeadR`, `PortalHeadL` |
| Pumps in the hall (`04_PumpHouse.PumpSkid`) | **Done by Ryan's side** | `PumpHeaderR` over two `BigPumpR`. Its main ends 8.22 behind the pump middle (z -45): that is the south wall. It passes 2 studs above the tool board of the old bench |
| Pump guard rail at the old bench | **Gone or open now** | R91 note: rail colliders off (`R91Collide`). So players may be able to walk up to the old bench. The north wall stays the better place, people pass it on the way to the lift |
| Hall pipes and hangers (`SH_Pipes`, batch 3) | **Not known** | `PumpHeaderR` covers the pumps, the pipes along the walls are not named |
| Lockout board, gauge board, lockers, parts shelf, hose reel (batch 2), desk, sample bench, dosing set, cable drum, tote, pallets, floods (batch 3) | **Still needed**, as far as git shows. Floor 3/5 kits may stand there | Not in `props_x.py` |
| Trusses, purlins (batch 3, 7 pieces inside out were in the columns) | **Low need now** | Shape was good, the inside-out pieces went with the old columns |

### The other rooms
| Room | Verdict |
|---|---|
| Gatehouse stall | **Still needed, plan unchanged.** `FrontDeskNPC` and `CheckInTalk` are the same as on 25 December, so the list of names that must stay holds |
| `02_ShaftHeadHouse`, `03_FiltrationHall`, `05_ControlBooth` | **Still needed in the old order.** R91 names nothing inside them |
| `04_PumpHouse` | Only the pump set was touched, and that stands in the lift hall |

### New rules for the day something goes in
- Old bench to `ServerStorage.BackupR65`: make the folder new, R72 took the old backup folders out of the place.
- `ArtTools.WarmHolders.Build()` after the change, then `python tools/studio/r55/pack_built.py`.
- One `SurfaceAppearance` per part. New high parts with `CastShadow` off.
- **The question who owns the yard is not answered anywhere in git.** Ryan's side went on working there on 29 December. My hold of 25 December stays until the owners say so.
- This branch merges into today's main without a conflict (tested with `git merge-tree`, not merged).

### What only Studio can answer (one look in Edit, no Play, no change)
1. What stands in `22_R91`, with names and places, and which `SH_*` parts and `F4...` props of the hall are still visible.
2. Is there a bench, a high-bay lamp, a notice board or a drum rack from a Floor 3, 4 or 5 kit in the hall now?
3. Is x 10 to 20 at the north wall still free (no bollard, no column guard, no new prop), and do the warning sign and the floor lamp stand where they stood?
4. Do the columns at z -20 and -30 carry a guard? That decides the place of the drum rack.
5. Is the pump guard rail visible, and is the old bench (`SH_BenchFrame`, `SH_BenchWood`, `SH_ToolboxRed`) still there and solid?
6. `LightAnchors`: seven lamps, two floods, three fills as in section 5, point 8?
7. Does my painted bench match the paint of their new steel? By eye, in Play.

### What I would do first, after the lead's word
1. The look above, in one Studio turn.
2. Then only the workbench: it is finished and has its place. It still waits for **Chinmay's eye** (`R65_inside/bench_painted.jpg`) and for the owner question.
3. Then lamp, notice board and drum rack in one paint job. The crane falls out, so the sheet for the high things only has to carry the lamps.
4. Then the gatehouse stall, which every player sees from 5 studs.

Session `inside` (`local_3446477f-c241-4a72-9591-6e796697eb3c`), 24 December 2026. Preparation only: nothing changed in Studio, nothing saved or published. Building starts on the lead's go.

**Border with yard (lead, 24 December):** yard takes outer walls, roofs, facades, entrances, door frames and doors of 02, 03, 04, 05, 15 and the gatehouse. `inside` takes everything behind the door.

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
| Door frames: `Jamb` x8, `Head` x4, `Hazard` x16, `ShutterBox` | plain blocks | **Yard's** | Door frames, doors, roof and outer walls belong to yard since 24 December, evening. Sharp edges at eye height beside the way in |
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

**Texture packs** (`tools/studio/r65/pack_inside.py SurfaceYard/15_ShaftHall`, 4 s): 35 of 35 are built on Roblox's side, so nothing in this room should show up blank.

**Contact check** (`contact_15.txt`): 2 pieces without contact, the lockout board and the extinguisher. The other 131 findings compare bounding boxes of room-wide meshes, so they prove nothing. Crossing parts are judged by eye in the Studio turn.

**Scripts:** the hall's parts carry no prompt, sound, script or `Ref`. `Rain` looks for the folder name `15_ShaftHall`, `ElevatorService` for `EntryBarrier`. Those names stay, and so do both `LightAnchors` groups.

## 2. The other buildings

Tested with pathfinding in Edit mode (controls passed). Not walked, and jumping over things was not tried.

| Building | Can a player get in? | Seen from the road | Verdict |
|---|---|---|---|
| `02_ShaftHeadHouse` | **Yes**, straight from the lift room | Entrance frame, a little of the tower | Second: the tower inside and `ShaftSump`. The 35 blocks in `Entrance` are yard's |
| `03_FiltrationHall` | No path found | Part of the structure, catwalks, vats (about 66 of 607 pieces) | Third: only what shows through the open side. 32 lamps are plain blocks |
| `04_PumpHouse` | No path found | Shutter door, 4 of 14 inside pieces | Fourth: only what shows past the shutter |
| `05_ControlBooth` | No path found | **Nothing** (0 of 230 pieces) | Last, or not at all. 67 blocks in the console nobody sees |
| Gatehouse stall | No, but every player talks to Hale there | Yes, close up | Move it up to second: seen from 5 studs in every round. Hale, the desk and the window opening stay |

**Mesh check of 02, 03, 04, 05 and the stall** (24 December, 9 PM, Edit mode, raw output `R65_inside/m_02_04.txt`, `m_03_05.txt`, `m_stall.txt`):
- **Inside out: none.** 132 mesh kinds read. The test judges closed pieces only. It cannot judge 4 pipe kinds (`Pipe_Grey`, `Pipe_Rust`, `Pipe_FlangeS`, `Pipe_FlangeL`) and 9 stall kinds (`Stall_FloorMat`, `Stall_Bin`, `Stall_KeyCards`, `Stall_Papers`, `Prop_CRT_Screen`, `Prop_CRT_Case`, `Prop_CRT_Recess`, `Prop_KB_Keys`, `Prop_DocPaper`): look at those in Play.
- **02 to 05:** the yard kits read 25 to 55 px per stud, if the maps are 1024 (real size not read; at 2048 it is double). `Pipe_Strut`, `Pipe_Arm`, `Stair_Tread`, `Stair_Stringer` and `Booth_Panel` drop below 15 px at their worst spots. `PumpSkid` in 04 is an older kind: 8 meshes, small pictures that repeat up to 38 times.
- **Stall:** sharp, but the old way of working: 64 meshes for about 15 props, small pictures that repeat up to 49 times (`Prop_PC_Case`), 14 meshes with plain material and no texture pack. `Prop_KB_Keys` reads 0 px: look at it.
- **No texture pack missing** on 02 to 05. Whether Roblox has built those packs was not checked here.
### Gatehouse stall: second after the lift room (lead, 24 December)
Read in Edit mode on 25 December: 64 meshes, 35,274 triangles, 14 meshes without a texture pack. Players see it from about 5 studs, through the window.

**What scripts need, so it stays:**
- `Prop_KB_Keys`: Hale's fingers are fitted to the slope and height of these keys (`FrontDeskNPC`, `KEY_NORMAL`), and the key sounds sit on it. **The keyboard is not rebuilt.**
- `Prop_CRT_Screen`: his gaze and his portrait in the talk panel aim at its position (`FrontDeskNPC`, `CheckInTalk`). Same name, same place.
- `Prop_DocPaper`: he looks down at it. Same name, same place.
- `CrtStaticPanel`: tag `CrtStatic`, with its picture and light. Not touched.
- Desk top at the same height and place, because his arms rest on it. The window opening, `ServiceHatch` and Hale are not mine.

**What a player can see** (positions read in Edit, 25 December, 5:45 AM; eye about 5 studs over the road, not walked yet): from the counter, everything on the desk top at 1.5 to 3.5 studs. Behind Hale only what stands above y 105.3 at the chair and y 104.3 at the back wall. Everything lower is covered by the desk; only the side windows show it, and nobody has checked whether a player can stand there.

| Zone | Prop | Now | New limit | Note |
|---|---|---|---|---|
| A, on the counter, 1.5 to 3.5 studs | Phone with handset and cord | 14,664 | 3,400 | **First.** Heaviest and nearest. The cord alone has 8,316 today |
| A | Monitor (static panel and `Prop_CRT_Screen` stay) | 3,354 | 2,500 | 10 meshes become 2, the kept screen's 336 are in the limit |
| A | Thermos and mug | 5,968 | 1,700 | The cup alone has 3,360 today |
| A | Desk lamp | 1,280 | 1,200 | Bulb glows, own small piece |
| A | Clipboard, pen | 84 | 500 | Lies right under the window: a real clip, curled sheets |
| A | Desk top with edge and cable hole | 436 | 500 | Same height and place. Worn edge where people lean |
| A | Keyboard, `Prop_DocPaper` | 2,192 | stay | Scripts, see above |
| B, behind Hale, 5 to 8 studs | Chair | 2,032 | 2,200 | Same seat height. Triangles go into the back rest |
| B | Filing cabinet | 936 | 1,300 | Only the upper half shows from the front |
| B | Key rack with cards | 552 | 900 | |
| B | Cork board, pins, papers | 416 | 900 | Sheets as on the lift room board, none alike |
| B | Wall clock | 764 | 600 | |
| C, under the desk, side windows only | Desk body, drawers, handles | 1,116 | 1,100 | |
| C | Computer case | 512 | 500 | |
| C | Bin with paper | 684 | 300 | |
| C | Footrest, floor mat | 284 | 200 | |
| | **Together** | **35,274** | **19,992** | 9,800 A + 5,900 B + 2,100 C + 2,192 that stay |

**Sheets, two of 2048:** "Counter" for zone A at 256 px per stud (about 45 square studs, monitor's back and the desk's underside at half that), "Stall" for B and C at 128 px per stud (about 170 square studs once the faces nobody sees are small). Both are estimates from today's areas and fill the sheets to about 70%: the desk top is the largest piece, so if it does not fit, its back strip under the monitor goes down first.
**Pieces:** 64 meshes become about 20: one per prop, plus the lamp bulb and what stays. **Shadows:** on for desk, chair, monitor, lamp shade and phone, off for everything smaller.
**Years:** works of 1962, worn things from the 1980s and 1990s, nothing newer than about 2000, no printed year. **Before any shape:** three real photos each for phone, monitor, desk lamp, chair and filing cabinet.
**Order:** phone, desk top with clipboard, thermos and mug, monitor, lamp, then B, then C. Grey first, all in one picture from the counter.


## 3. Plan for the lift room

- **One mesh and one share of a texture sheet per prop**, like the new Floor 4 set. Today one drum rack is 6 meshes with 6 materials.
- Today the room's props use 21 colour pictures on 62 meshes, plus 15 tiled materials for `ShaftHallKit` and 2 sheets for the walls.
- Same place, same footprint, same collision as now. New meshes do not collide; old collidable parts stay as invisible colliders. Old parts go to `ServerStorage.BackupR65`.
- Scale 28 cm a stud. Edges bevelled, own maps, wear with a cause (bar M1 to M11).

| Prop (proposed bar row) | Class | Size in studs | Most triangles | Now | Texture sheet (2048) |
|---|---|---|---|---|---|
| HallCrane | large | 61.5 x 4 x 3.2 | 9,000 | 7,900 | High (1024) |
| HallHighBay x7, two looks | large | 1.7 wide, 2.4 high | 900 each | 1,924 each | High (1024) |
| HallBench | machine | 6 x 5.6 x 2.3 | 6,000 | 2,860 | Bench |
| HallNoticeBoard | machine | 3.6 x 2.2 x .15 | 900 | 700 | Boards |
| HallDrumRack | machine | 5 x 5.2 x 2.9 | 6,000 | 5,184 | Drums |
| HallLockout | machine | 3 x 2.4 x .3 | 2,500 | 90 blocks | Boards |
| HallGaugeBoard | machine | 5.4 x 3.8 x .5 | 4,000 | 7,524 | Boards |
| HallLockers x2 | machine | 4.9 x 6.8 x 2.1 | 2,000 each | 1,716 each | Stores |
| HallPartsShelf | machine | 5.8 x 7 x 1.4 | 6,000 | 12,548 | Stores |
| HallHoseReel | machine | 3 x 3.4 x .9 | 3,000 | 3,808 | Drums |
| HallGuard x12 | machine | .5 x 1.5 x 2 | 350 each | 4,288 in all | Steel |
| HallDesk, HallSampleBench | machine | as now | 3,000 / 3,500 | 1,584 / 3,676 | Bench |
| HallDosing, HallCableDrum, HallPallets | machine | as now | 5,000 / 4,000 / 2,500 | 5,572 / 9,180 / 2,464 | Dosing |
| HallFlood x2, HallPipes | machine / large | as now | 700 each / 5,000 | 1,168 / 5,464 | Steel |
| Columns, trusses, purlins | large | as now | 34,000 | 35,464 | plain paint plus stains |

**Six 2048 sheets for the whole room** (Bench with Desk, Boards, Drums, Stores, Steel, Dosing) and one 1024 sheet for crane and lamps (High).

## 4. Real photos (gate 1), state on 24 December, 9:30 PM
| For | Photo | Year | Use |
|---|---|---|---|
| Crane | [Claymills Pumping Station, Burton: crane](https://claymills.org.uk/tour/cd4.html), British water works, opened and looked at | Victorian crane, photo later | Crab on two rails, exposed gear, painted plate "MAX LOAD 3 TON WITH WIRE ROPE" |
| Crane | [Science Museum, model of an electric 5 ton crane](https://collection.sciencemuseumgroup.org.uk/objects/co52618/model-electric-overhead-travelling-5-ton-crane), opened and looked at | before 1935 (object 1908-35) | Two girders, end carriages with a wheel at each end, runway on posts |
| Drums | [Wikipedia, drum (container)](https://wikipedia.com/wiki/Oil_drums), size only | | 584 mm wide, 876 mm high = 2.09 x 3.13 studs |
| Lamps | [1stDibs, Thorlux grey enamel factory pendant](https://www.1stdibs.com/furniture/lighting/chandeliers-pendant-lights/x-large-vintage-industrial-thorlux-grey-enamel-factory-pendant-light-c1940/id-f_36433492/), opened and looked at, made in England | 1940s (seller's date) | Bell shade, tapering neck, ribbed metal cap, 40 cm wide = 1.43 studs. The grey lamp follows it |
| Lamps | Dealer listings of Thorlux and Simplex shades, 1950s, size from the search text, no picture opened | 1950s | 40 to 46 cm wide = 1.4 to 1.65 studs |

| Bench (vice) | [Science Museum, Samsonia No 37 engineer's vice](https://collection.sciencemuseumgroup.org.uk/objects/co46002/no-37-samsonia-model-j-perfect-engineers-vice), opened and looked at | 1929 | Rounded cast body, two thin jaw plates, long bar through a round boss. The grey vice follows it |
| Drums | [Museums Victoria, 44 gallon oil drum with a tap](https://collections.museumsvictoria.com.au/items/778612), opened and looked at | 1941 | Drum lying on a timber stand, two hoops, pale head with a big round label, tap at the bottom, oil cans under it |
| Crane | [Commons, overhead crane at Claymills](https://commons.wikimedia.org/wiki/File:Overhead_Crane_at_Claymills_Pumping_Station_-_geograph.org.uk_-_5394897.jpg), opened and looked at | photo 2017 | Riveted girder edges, handrail on top, big spur gears on the crab. The load is painted in white on the girder itself, no plate |
| Bench | [Commons, workshop of Papplewick Pumping Station](https://commons.wikimedia.org/wiki/File:Papplewick_Pumping_Station,_Workshop_-_geograph.org.uk_-_8331915.jpg), opened and looked at | photo 2026 | Thick, near black timber top, vice at the front edge, long boxes, tools and tongs hung straight on the wall |
| Bench | [Commons, workshop of Claymills](https://commons.wikimedia.org/wiki/File:Claymills_%E2%80%93_the_historic_Victorian_workshop_-_geograph.org.uk_-_7216506.jpg), opened and looked at | photo 2022 | Heavy bench with a shelf below, stool, framed notices and a clock on the wall |
| Bench (vice) | [Commons, Parkinson's Perfect fitter's vice](https://commons.wikimedia.org/wiki/File:Fitter%27s_vice_(Parkinson%27s_Perfect).jpg), print, looked at | 1912 | Same shape as the Samsonia: foot with two bolts, long slide |

**Gate 1, state on 25 December, 12:50 AM: crane, bench, lamp and notice board have their three photos, the drums have theirs since 5:45 AM, section 6.** Details: crane 3 of 3, bench 3 of 3 with the vice. Drums 1 of 3 (a DENIOS drum cradle was only seen small behind a cookie box, not counted; Geograph and the Museums Victoria search run robot checks, left alone). Lamp 3 of 3: [three round factory shades of the INDUS museum, one dated 1925](https://commons.wikimedia.org/wiki/Category:Enamel_lampshades) (V12422, V09434, V12418, looked at: black outside, white inside, rust chips along the rolled rim and small round spots over the shade, so wear goes there in the paint), the Thorlux and the enamel pendant in the [workshop office at Claymills](https://commons.wikimedia.org/wiki/File:Claymills_Victorian_Pumping_Station_-_workshop_office_-_geograph.org.uk_-_2258978.jpg), looked at, photo from before 2026. Notice board 3 of 3, looked at: [depot corridor in Usti nad Labem, 2018](https://commons.wikimedia.org/wiki/File:Inside_the_depot_-_Usti_nad_labem_(46156685835).jpg) (glazed boards, sheets in rows), [Rolls-Royce factory, 1942](https://commons.wikimedia.org/wiki/File:A_Merlin_Is_Made-_the_Production_of_Merlin_Engines_at_a_Rolls_Royce_Factory,_1942_D12108.jpg) (dark timber frame on painted brick, sheets overlap and curl off the board, two more notices in frames of their own beside it) and [Yardley Wood Bus Garage, 2013](https://commons.wikimedia.org/wiki/File:Yardley_Wood_Bus_Garage_-_Open_Day_-_1st_floor_landing_-_notice_board_(10104306916).jpg) (sheets in rows, one hangs askew from a corner). Paint waits for the rest. Not usable: Grace's Guide (its certificate is for another address) and Trove (robot check). Two Historic England records (CC007959, AA031864) turned out to have no picture online. A second search (9 PM) gave leads, none opened yet: the belt-driven workshop of the Museum of Power in Essex and the 1900 workshop of Claymills for the bench; dealer pages for Benjamin shades of 14, 18 and 19 inches for the lamp. No photo of a real water works lift hall found.

## 5. Answers from the lead (24 December, 10:15 PM)
1. Fresh models for the whole lift room, in the Floor 4 style. No reuse.
2. The plastic tote goes. Drums or glass carboys take its place.
3. The limits in section 3 are fine. The drum rack may go to 6,000. Lamp first, there are seven.
4. Gatehouse stall before the head house: yes.
5. At most six 2048 sheets for the lift room. What hangs high (crane, lamps, trusses) takes plain paint and stain patches or one 1024 sheet.
6. No paint before gate 1 has its photos.
7. `15_ShaftHall.Lamps` belongs to arrival until it reports the dark walls fixed. The hall must look the same at graphics levels 3, 10, 14 and 21.
8. **Hall light, FINAL (arrival, Game v2005; read back in Edit 25 December, about 6:10 AM):** seven LampLights at the old places, y 117.45, straight down, brightness 4, range 26, angle 95. Two FloodLights unchanged (brightness 2.2, range 34, angle 60). Three invisible `FillLight` parts in `ShaftHallKit.LightAnchors`, PointLight, no shadows, rgb 255,180,110: (-20,114,-19) b1.35 r33; (3,114,-31) b1.9 r25; (27,114,-19) b1.5 r35. The numbers of v2001 are void. Keep all of `LightAnchors`. New lamp shade: rim at y 117.5, nothing below, `CastShadow` off.
   - **Crane:** only the middle fill is still near it, about 4.4 studs from the lower flange (z -34.3, underside y 116.9) at x 3. The other two are 15 studs away. The hook hangs about 9.6 studs from the middle fill. Still look at the underside in Play.
   - **Old crane in the saved light** (arrival's picture `tasks/r65_pictures/crane_saved.jpg` on its branch, Game v2003, looked at 25 December, 6:12 AM): at level 10 the girder is bright orange and the load plate reads well. At level 21 the side facing the entrance is almost black, the plate cannot be read from the way in, and only the underside of the lower flange shows (dull rust brown, no white patches).
   - **What that means for the crane's paint:** the lower flange, its edges and the two bolted joints get the detail, the side of the girder gets plain worn paint. A muted yellow, because the present one glows at level 10. The load goes on the girder in large white letters; nothing in the game depends on reading it, so no extra light for it. In the grey test, `g11_crane` (from the way in) and `g12_joint` (from below) at both levels decide whether flange and joints look closed.
   - **Roof:** all three `Roof.Deck` parts cast shadows (read). Light leaks because `LightingTiersController` keeps shadows for a few near lamps only (4 of 7 in the hall, arrival). Only a lamp's range stops it. Do not touch `CastShadow` on the roof.
   - **Smooth metal beside the path mirrors the fills as white patches at graphics level 21** (arrival). Check every painted metal piece from several spots on the way in: drum rack, vice, crane. The grey models have no metal maps, so the grey test does not prove this. For the paint: no bare metal below about .45 roughness on large faces. Details: section 11 of `tasks/R65_arrival.md` on `claude/r65-arrival-aec296`.

**Answered:** stall 20,000 triangles, two sheets (section 2).

## 6. Where this stands and the next steps (25 December, 10:32 AM)
**Lead's answers of 1:45 AM (end of `R65_drive_loading_yard.md` on main):** grey shapes good, corrections before paint, grey test in Play at graphics level 10 and 21, then paint: workbench, lamp, notice board, crane, drum rack. Yard bakes first. Gatehouse stall: at most 20,000 triangles and two 2048 sheets, spent on what lies within reach. No new small part casts a shadow unless a player sees that shadow.

**Corrections made (grey batch 1, round 2):**
| Model | Lead's point | Now | Triangles |
|---|---|---|---|
| Crane | notch and gap at the lower flange | It was the foot of an upright rib in its own shadow. The ribs stop short of the lower flange, as on real cranes, and two bolted joints (plate under the flange, plate on the web) sit at x -10 and 10 | 8,104 of 9,000 |
| Drum rack | what does the top drum rest on | A timber saddle cut to the drum on each rail, six in all. Posts end at 4.96 so they stay under the notice board next to the rack | 5,614 of 6,000 |
| Notice board | sheets hang too evenly | Ten sheets from a wide roster to a torn-off corner, turns from 1 to 32 degrees, curls from below and from the side, one pin without a sheet | 700 of 900 |
| Lamp | bulb seen from below, where the light is | Bulb's tip .04 over the rim, .09 over the light | 828 of 900 |
| Workbench | none | as before | 5,940 of 6,000 |

Inside-out test: 534 closed pieces, 0 inside out, 195 open pieces the test cannot judge (bolt heads, sheets).

**Grey test tools:** `art/hq/kits/hall_lift_a.py` writes `hall_grey.fbx` and `.json`, uploaded to the group as asset 140230271274279. `tools/studio/r65/grey_hall.py grey|old` puts the five models into a RUNNING PLAYTEST and hides the old ones there. Nothing goes into the saved place. `shoot_hall.py OUT grey 21` takes seventeen pictures at a graphics level.

**Drum photos, gate 1 now 3 of 3:** Museums Victoria (1941, above), [Australian War Memorial 020676, Tobruk](https://commons.wikimedia.org/wiki/File:AWM_ID_020676.jpg) (1941, looked at: two 200 litre drums on their sides, rounded rolling hoops, dents along the rim, letters stencilled round the head) and [oil store of the Midland Workshops, inside](https://railheritagewa.org.au/archive_scans/displayimage.php?pid=14347) (about 1905, looked at: numbers chalked on the drum heads, dark runs down the sides, drum in a chain sling). No photo of a steel rack found; a [forum thread on steam depots](https://www.rmweb.co.uk/forums/topic/161372-oil-storage-at-steam-depots/) describes ours in words: barrels on their sides on steel racks, brass tap, sometimes a drip tray (search text only, the page runs a robot check).

**Next, in this order:**
0. **25 December, 11:30 AM: grey test in Play DONE** (10:55 to 11:14 AM, turn released, nothing changed or saved, graphics back to Automatic, both lines for Ryan's agent on main). Sheet: `tasks/R65_inside/grey_in_play.jpg` (now beside grey, levels 21 and 10). `grey_hall.py` worked on its first run: scale .03, turn 0, size and middle off by 0.
   - **Good:** crane and lamps touch nothing (tested with the engine's own overlap test, trusses included), all five have the right size, notice board and drums read from the door.
   - **Workbench, choice for the lead:** its front edge (z -50.90) stands in the pump guard rail (top rail z -51.14 to -50.86), the vice handle goes through it. The old bench had the same fault. Behind that rail nobody can stand at the bench, and from the walkway lockers, hose reel and pumps hide it. **Proposal: north wall beside the lift, x 14.0 to 20.0, front at z -12.8**, between the lift portal (ends x 10.0) and the sample bench (starts x 23.9). Free there: wall from x 10 to 20, warning sign ends x 14.1 above the board, floor lamp at x 15.2 to 16.8, z -15.2 to -16.8 stays 2.4 studs in front. The bench is solid (old colliders move with it). Fallback on the old spot: .15 back, 2.0 deep, vice at the right end.
   - **Drum rack:** the saddles of the uploaded models hung upside down (lowest point .13 under the floor). Upright since round 3, checked by numbers (y .50 to 3.47). One foot plate goes .04 into the column at z -29.6: place the rack at z -26.9 instead of -27.
   - **Lamps:** the grey bulb looks cold white, all seven glow. Paint: warm bulb, same tone as the light (255,180,110).
   - **Plain grey plastic says nothing about white patches on metal.** Look again with the first painted metal (views p1 to p5).
   - Edge check after round 3 (`shape_fbx.py`, limits 2% sharp, 6% coarse): bench 0.9 / 2.2, crane 0.1 / 2.3, board 0.2 / 2.8 pass; rack coarse 8.9, lamp 4.9 / 8.5 failed. Round 4 is written for rack and lamp, not built yet: `scratchpad/shapes.sh` waits for a free PC. Lamp needs about 1,250 triangles, limit 900: ask the lead.
   - Traps: a lone player inside the lift starts the ride and the yard goes away (`shoot_hall.py` keeps the character out now). Take the stall pictures last, the hall streams out. arrival's `graphics_auto.py` can stop without a click, because both labels always say visible: scroll to the row and click its left arrow, then read `SavedQualityLevel`.
0b. **Lead's answers, 25 December, 11:22 AM:** workbench goes to the north wall beside the lift, x 14 to 20: YES, if 3 studs stay free to the lift door post, nothing stands in front of a sign, Marty's spot (`MartyMarker_LiftLanding`) and the way of four players into the lift stay free, and its collision moves with it. The old bench goes to a backup when the painted one comes in, not before. Lamp with 1,250 triangles: YES, bulb in the colour of the hall lamps. Rack and lamp: rebuild and check, no paint yet. **Paint the workbench only, then ONE picture to the lead: painted beside old, torch and hall light. No critic run, Chinmay judges by eye.** Blender slot after floor4-build and yard, before floor3, in a window in which nobody plays.
   - **Place, checked in Edit:** middle x 16.98, z -11.65, turned 0 (vice on the lift side). Door post ends x 10.0: 4.0 studs free. Marty stands at x -12.5, z -15, the other side of the lift. Warning sign x 11.7 to 14.1, y 107.7 to 109.7: tool board made .08 narrower on each side, so it starts at x 14.13. Weather closure starts x 20.0. Floor lamp z -15.2: 2.4 studs free. Only solid old parts: `SH_BenchFrame`, `SH_BenchWood`, `SH_ToolboxRed`, no tags.
   - **Paint of the bench, 11:35 AM: written, never run in Blender yet.** `art/hq/kits/hall_bench_paint.py` (12 surfaces and a paper sheet in one 2048 sheet) on `hall_paint.py` (floor3's functions, copied unchanged). Look: oil round the vice, saw cuts, tea and paint rings, sage board with the painted outline of each tool and one empty place (pliers), green frame, red box, enamel mug, tins with runs. Next, in one Blender slot: `bash tools/studio/r65/bench_round.sh` (waits for floor4-build and yard by `blender_slot.py`, then shapes of rack and lamp, then four quick pictures `art/hq/out/inside/bench/look_*.png`). Then correct, bake (same script without `--look`), `bar.py`, upload, Studio turn, picture beside the old bench with torch and hall light.
   - **WORKBENCH PAINTED, 25 December, 3:42 PM. bar.py 13 of 13:** sharpness 129 (needs 128), 5,617 triangles (limit 6,000), 12% left out as hidden. Delivery: `Downloads/BlackWaterModels/R65_inside/bench_2026-12-25_final` (FBX, maps, manifest, bar.log). New against the lead's bake: saw with 20 teeth and a handle with a hole, on two hooks; pliers outline with jaws, bite, rivet and curved grips; 298 unseen faces gone (`unseen()` in `hall_lift_a.py`: backs to the wall, undersides, bottoms). No visible face looks the wrong way (magenta test in `show_bench`).
   - **Because backs and undersides are missing, the bench must stand with its back to the wall** (north wall beside the lift, as agreed), never free in the room.
   - **Picture for the lead and Chinmay:** `tasks/R65_inside/bench_painted.jpg`. Chinmay judges by eye. **Until then nothing else gets painted** (lamp, notice board, crane, drum rack wait for this answer).
   - **Next, only after Chinmay's yes, the owner of the yard is settled, and weekly usage is under 85% (reset Monday 28 December, 4 PM):** join the Studio line, line in the note for Ryan's agent, upload, place at x 16.98, z -11.65, old bench to `ServerStorage.BackupR65`, collision as listed in 0b, `WarmHolders.Build()`, pictures from the saved place.
   - Edge check of round 4 (rack, lamp and the rest, 12:58 PM), last lines: HallNoticeBoard__2         size [3.28 0.11 1.93] tris   280  sharp 0.00 of 9.71  coarse 0.00 of 3.30 / HallBench          sharp  1.4% (limit 2)   coarse  2.3% (limit 6) / HallCrane          sharp  0.1% (limit 2)   coarse  2.3% (limit 6) / HallDrumRack       sharp  1.7% (limit 2)   coarse  0.0% (limit 6) / HallHighBay        sharp  0.7% (limit 2)   coarse  3.0% (limit 6) / HallNoticeBoard    sharp  0.2% (limit 2)   coarse  2.8% (limit 6)
   - **HOLD (lead, 12:50 PM):** nothing new goes into the yard or the lift room in Studio and nothing is saved there until Chinmay or Ryan has settled who owns the yard. Pictures from Blender are enough.
1. **Studio turn, step by step.** The game is at v2013 now (motion: some yard shadows off, two lift door trims with one paint less), so take fresh "old" pictures too.
   - Line in `tasks/Note_for_Ryans_agent_2026-12-24.md` on main BEFORE Play: grey models live in the playtest only, do not worry about a save.
   - Start tools: `ride.py start`, `wake.luau`, `logger.luau`, `graphics_auto.py` are on `claude/r65-arrival-aec296` in `tools/studio/r65` (`git show` them into the scratchpad with `studio_bridge.py` beside, or copy).
   - `python tools/studio/r65/shoot_hall.py art/hq/out/inside/play room` (about 23 spots, two pictures each), then `shoot_hall.py art/hq/out/inside/play_old grey 21` for the old models from the same spots.
   - `python tools/studio/r65/grey_hall.py grey`: read scale, turn and the list of touching boxes before any picture. Never run yet.
   - `shoot_hall.py art/hq/out/inside/play_grey grey 21`, then the same with `10`.
   - Stop Play, graphics mode back to Automatic (`graphics_auto.py`), read `SavedQualityLevel` in Edit, second line for Ryan's agent, release.
2. **Judge the room's materials** from those pictures. The Floor 5 half of the style note is written (25 December, 10:26 AM).
3. **Sheet to the lead**, then paint the workbench (first finished model, goes to Chinmay).

**How the workbench gets painted (read, not written yet):** floor3's paint library, which has been through its critic rounds: `art/hq/kits/f3_works_paint.py` and `f3_pedestal.py` on `claude/floor3-integration-e57fa4`. Copy the functions into an own `hall_paint.py` instead of the files, so the branches do not clash: `studs`, `near`, `least`, `most`, `cells`, `field`, `broken`, `dist`, `spots`, `runs`, `coat`, `bare_steel`, `nut`, `print_on`, plus `dry`, `look_works`, `main_paint`. Missing there and needed here: a worn wood paint (planks with oil round the vice, saw cuts, grey dry grain at the back). Lessons its critic taught: chips like stickers and scratches too straight fail; rust starts under the coat; brass and rims never evenly clean. Order: `--dry` (triangles, faces), quick look, bake at 2048, `bar.py`, then the critic.

**Blender rule (lead, 5:35 AM):** one Blender at a time, previews and dry runs count, none while someone plays in Studio. Order: drive, floor4-build, yard, floor3, inside. `tools/studio/r65/pc_free.py` checks both and `grey.ps1` waits for it. My runs at 5:31 to 5:41 AM waited only for other Blenders and ran while arrival played.

**Nothing changed, saved or published in Studio.**
