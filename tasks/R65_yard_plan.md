# R65 yard: ranked list, DRAFT (25 December, 12:35 AM)

## R113, 2 January 2027: live gate read, pillar and top baked

**Live gate** (Game version 2359, Edit, read only; two pictures taken, camera put back; nothing changed or saved)
- Old pillar unchanged: 2 `GatePier` (Concrete block 2 x 18 x 2, colour 80 80 75) at x 9.40 and -9.40, y 110.50, z -250.40, and 2 `PierCap` (2.4 x .5 x 2.4) at y 119.75. They collide and have no surface of their own.
- Signals: 4 `TrafficHeadR` and 12 `SignalGlass` in `22_R91.Signals`. Road side x 9.40 and -9.40, inner side x 9.15 and -9.15, middle y 112.50. Our pillar keeps both faces where they were, and our cable pipe ends .03 under the heads (by numbers, not seen together).
- Hinges: 6 `HingeBracket`, 2 `HingePin` visible. Also there: `GateTrack`, reader (5 visible parts), `SafetyNotice.Board`, 24 R55 `Render_Panel`.
- No part in the yard has two SurfaceAppearances. `BackupR55` and `BackupR65` are gone from the place. `BackupR91.Yard` holds the old signal parts (4 BackPlate, 12 Lens, 36 Hood, 4 LampRed, 4 LampGreen), lamps and bollards, no pillar.

**Baked:** GatePier and GatePierTop, one 2048 sheet (`GateConcrete`). The second sheet was for the signal heads and is not needed. Delivery: `Downloads/BlackWaterModels/BW3/yard_gate_paint`. bar.py: 22 of 22. GatePier 1,386 triangles, 140 px per stud (needs 128). GatePierTop 370 triangles, 77 px per stud (needs 64).
Picture: `R65_yard/pier_old_new.jpg`. The old block in the Blender pictures is a stand-in with the right size and colour; the Studio picture shows the real one.

**Weak points, in my eye:** the broken corner is made of flat facets and its pebbles are all round and alike, visible from 4 studs. A small dark nick with a pale triangle under it on the road face reads like a mistake. The white paint up to 4.3 studs is brighter than the wall beside it.

**Next, after the lead has seen the picture:** if wanted, one paint round for those three points (about 2 minutes of bake). Nothing goes into the yard before Ryan answers. Then: upload, place at the two old spots, old parts to a new backup folder, keep the old blocks as invisible colliders, turn the east one so the two do not look alike, check with the gate leaves moving.
**Not checked:** in the game, with Ryan's signal heads, hinges and moving leaves; phone; two players.

## R107 catch-up, 1 and 2 January 2027: what still stands of this plan

Read from git only. Studio was opened on 1 January but the place never loaded, and after that the lead said no Studio. So the live yard of today has NOT been seen. Every "done" below is from Ryan's notes and the code on main. Nothing was built, changed in Studio, saved or published.

**What Ryan's side did in the yard**
- **R91** (29 December, Game v2242): new models in `SurfaceYard.22_R91`: street lamp, signal head, signal lens, bollard, and for the lift hall a crane and a portal round the lift opening (`art/ryan_f3kit/props_x.py`), plus Floor 3 and 5 kits. Old parts are in `ServerStorage.BackupR91.Yard`. Colliders of the pump rail and the old pipes are off (`R91Collide`).
- **R91**, signal lamps: an unlit lens now goes to .97 see-through (`MechanismController` line 112; it was .85).
- **R89**: the crew car gets one outline round all of it (`OutlineWhole`). The wheel in that note is the valve wheel on Floor 5, not a car wheel.
- **R100** is the yard outside the LOBBY windows. It is not this yard.
- **R72** took most old backups out of the place. Do not count on `BackupR55` or `BackupR65` before a look in Studio.

| Batch | Today |
|---|---|
| 1 gate: GateSignalHead, lenses, my .85 to 1 lamp fix | **Dropped**, R91 covers both (agreed with the lead) |
| 1 gate: GatePier, GatePierTop | **Still needed** as far as git shows. Shape ready, NOT baked |
| 1 gate: hinges, track, sign board, reader | Still needed as far as git shows, nothing built |
| 2 way in | Still needed for doors, frame, canopy, steps, windows. Check against the R91 lift hall first, and with `inside` |
| 3 signs and wall, 4 brick hut, 5 ground, 6 hedges, 7 other fronts | In none of the notes, so open. Count again in Studio before any work |
| R55 street lamps | Replaced by R91's lamp. The glow map fix of 25 December went with them |
| Counts and triangle numbers in this plan | From before R91: too old to build from |

**Does our gate still make sense?** The pillar and its top: yes. Signals and lamps: no.
- Broken corner finished in the kit: `CRUMB = 118`, picked from 300 tries. Grey check of 1 January: pier 1,386 triangles (limit 1,500), top 370 (limit 700), sharp edges 1.2 % (limit 2), coarse 2.4 % (limit 6), 0.8 % of the pier left out of the count. Passed.
- Not done: full paint, `bar.py` on the paint, a picture beside the old pillar, anything in the game.
- The kit file still holds the signal head code. Leave it out of the bake.

**Waits for:** Chinmay or Ryan to settle who owns the yard, then the lead's word. No bake before both.

**First steps then**
1. One look in Edit, read only: `22_R91`, the two gate pillars, where the new signal heads hang, hedges, bollards, which backups are left. If the new heads are fixed to the old pillar, the new one needs the same face there.
2. Bake pillar and top only, then `bar.py`, then a picture old beside new to the lead.
3. Count batches 2 to 7 again and rank them again.

**Not checked:** today's yard by eye, phone, two players, published game.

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

## Grey shapes, round 2 (picture `R65_yard/gate_grey_round2.jpg`, 25 December, 5:30 AM)
One of each: 6,710 triangles. Whole gate as placed (2 piers, 4 heads, 6 hinges, sill, board, reader): 16,672. Blender only, not in Studio, not measured by `bar.py`.
- **Hinges** (`GateHingeE`, `GateHingeW`, 692 each, three copies a side): the leaves already carry real knuckles (`LeafE_Steel`), only the fixed half was blocks on one 13.6 stud rod. Now a bolted plate, two lugs and a short pin at each knuckle. Heights read from the leaf mesh: 1.20, 6.90, 13.10 above the ground.
- **GateTrack** (718): the leaves swing, so a rail made no sense. Same name, now a cast sill with steel edges, wheel ruts, and a centre stop with the drop bolt socket.
- **GateSignBoard** (314): 2.9 x 1.1 (was 4.2 x 1.4), pressed plate on two rails, one bolt gone and that corner bent out. Text in sentence case comes with the paint.
- **GateReader** (944): sits on the pier face; the old post is already invisible. `Reader_Screen` and `ReaderLED` stay live parts.
- **GatePier** changed (1,428): the foot was so high it cut through the lowest hinge, now .44 high; the inside cable pipe runs up the middle, clear of the hinge plates.
- To take out when these go in: `R55_Props/Render_Panel` on both piers (24 meshes), `GatePier`, `PierCap`, `HingeBracket`, `HingePin`, `GateTrack`, `SafetyNotice.Board`, the reader's body, keypad and slot.

## The look and the grey gate in Play (25 December, 6:35 to 6:44 AM)
Studio on Automatic graphics. Nothing in the place changed, saved or published: the grey gate only existed inside the playtest.
Pictures: `R65_yard/three_worst.jpg` (gate head and pier, brick hut, hedge), `R65_yard/gate_grey_in_play.jpg` (old left, grey right, all with the torch).
- **Gate:** 17 pieces in, 97 old parts hidden, 12 lamps round and in their lenses. Leaves opened to 90 degrees and closed again. No cut seen from three places; not measured. Size reads right at 5, 15 and 40 studs.
- The 40 stud pair is not a fair comparison: the street lamp was dark in the old picture and lit in the new one. Cause not looked for [UNCLEAR]. Take that pair again with the painted gate.
- **What the interiors do that the yard does not** (Floor 4 props at 3 studs, Floor 5 locker and bench): parts made of real pieces with gaps between them, worn edges, small things on and beside them. Our weak ones are one big shape with one paint.
- Three Floor 5 pictures (motor stand, gas cylinders, pump skid) did not frame their prop well.

### Final order
1. Gate (batch 1). 2. Hedge, three shapes, 1,800 triangles (18 hedges at 11,500 today, motion's count). 3. Brick hut (batch 4): a bare brick box beside the walk. 4. The way in (batch 2): the hall front holds up better than expected, so after the hut. 5. Signs and wall (batch 3). 6. Ground (batch 5). 7. Rest of the drive (batch 6). 8. Other fronts (batch 7): almost black at night, last.

### Gate textures: two 2048 sheets (lead, 25 December), exception for this batch only
- `GateSteel` passes: heads 132, hinges 139 and 148, board 283, reader 282 px per stud.
- `GateConcrete` does NOT pass: GatePier 107 and GateTrack 114 (need 128), GatePierTop 52 (needs 64). Only 53% of the sheet is used, so the packing is the fault, not the size. Splitting the sill did not change it. GatePier also has 0.068% stacked texture (limit 0.05%).
- Signal heads: road left A, road right B, inside left B, inside right A.
- The gate frees no old texture set: the pier panels' set is used by 884 pieces, the reader post's by 404. The painted gate goes into the saved place only after motion has taken the 20 doubled yard sets out.

### Correction, 25 December, 10:40 AM: the checks skipped most of the surface
- `bake.py` marked 62 to 92% of each gate part as hidden, and `shape.py`, `bar.py` and `verify.py` leave hidden faces out. Fixed in 3a4417d. Other kits were NOT re-checked; the lead was told and decides.
- Full surface, before the new shapes: sharpness passes on all nine (GatePier 128, GatePierTop 65, GateTrack 143). Failed: GatePier sharp edges 3.1% and coarse rounds 10.2%, GatePierTop coarse 50.3%, GateTrack sharp 79.1%, GateReader sharp 2.3%.
- **12:10 PM, full surface, new shapes:** sharp edges, round parts, stacked texture and triangles pass on all nine parts (GatePier 1,464, GatePierTop 432, GateTrack 874, GateReader 1,242). `bar.py` prints the skipped share per mesh and failed a test model that hid 96%.
- **Still short with all parts on the concrete sheet:** GateTrack 118 and GatePier 127.65, need 128. Cause: `p.weight = .92` of GateTrack; try 1.0. It does not concern the first bake (only pier, top and heads are on the sheets then).
- **First paint, test size 512:** picture `R65_yard/gate_paint_draft.jpg`, Blender light. After it only the full bake is missing. NOT measured by `bar.py`, NOT seen in the game.
- **25 Dec, 3:35 PM, crumbled corner written, NEVER CHECKED (stopped 3:52 PM at 85% weekly usage, go on Monday 28 Dec after 4 PM; the search script had started the bake instead of the search, repaired, not run since):** `crumbled()` in `yard_gate.py` (uneven outline, two bites on the corner, one on the road face, bar end bent out). Blender order: drive, inside, then yard after inside's message. First `bash art/hq/out/yard/seeds.sh 300` (picks `CRUMB`, the lump pattern with the fewest hard edges; open edges must be 0), then the grey check `gate_shape.sh --shapeonly` (GatePier at most 1,500 triangles), a `--draft`, then the steps below.
- **Go on here:** 1. `bash art/hq/when_free.sh bash art/hq/out/yard/gate_paint_only.sh ""` (HOLD='motion|drive|arrival|inside'; about 10 min, 2048, ends with bar.py). 2. Put it into a playtest beside the old gate (`tools/studio/r65/gate_test.py`), torch and lamp light, one picture to the lead. 3. Grey hedge: today 18 pieces, two meshes, 2.3 x 2.9 x 10.1 to 12.6 studs at x +-11.8, material LeafyGrass, no own paint. 4. Saved place only after Chinmay's yes, with the lamp fix.

### Next steps
1. Fix the concrete packing (look at the islands first: `art/hq/out/yard/gate_shape.sh`, started through `HOLD=motion bash art/hq/when_free.sh`). 2. bar.py clean except roughness. 3. Paint GatePier, GatePierTop and GateSignalHead first, picture to Chinmay, after drive's and floor4-build's bakes. 4. Hedge.

### Signal lamps: one number in MechanismController (lead's yes, 25 December). NOT done yet, goes in WITH the painted gate
- `l.p.Transparency=on and 0 or .85` becomes `on and 0 or 1`. Nothing else in the file. Cause: the lenses are Neon, so at .85 an unlit one still glows.
- Order: read the LIVE source, bring git up to date if it differs, line in the note for Ryan's agent BEFORE the change, backup of the live script in `ServerStorage.BackupR65`, change the number in the live source (never push git's copy over it).
- Check in Play, each also by torch: shut = only red, moving = amber blinking, open = only green, coloured light goes with the lit lens.
- Paint the lens behind each lamp as dark, slightly coloured glass, nearly black by torch.
- Street lamp at the gate (x -7, z -270): dark at 06:38:46 (old gate) and 06:38:58 (grey gate), lit at 06:39:11. Not caused by the gate; drive looks into it.

## Open: my delivered yard models were passed by the old checker (lead, 25 December: not now)
Truck, tanks, props, light towers, walls, lamps, pipes and parked cars from R55 were checked while `bar.py` skipped surfaces it wrongly took for hidden. Sharp edges, round parts and sharpness are unproven for them, not proven wrong. Re-check with `shape.py` on each delivery folder after the gate.
