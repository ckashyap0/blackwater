# R55 | Surface yard models | 2026-12-21

Owner order (Chinmay, 2026-12-21): the yard and cars look flat next to the interiors. Go through every visible model, decide exactly how to improve it, build it in Blender, replace it. Bar: the seven reference shots (vault `Attachments/QualityBar_2026-12-15/`) and the Floor 5 models. Then research and fix Hale's typing animation.

Audited in Edit mode, Game place, 18 camera positions plus a part count of every group. Edit lighting is brighter than play, so colour gets a second check in Play.

## Why it looks flat

| Cause | Where |
|---|---|
| One flat colour per part, no maps | Car body, chrome, trim, interior and glass; every building; tanks; pipe bridges. 38 of 2,089 visible Works parts carry PBR maps |
| No secondary shapes: panel gaps, frames, gutters, flanges, fixings | Cars, truck, buildings, tanks, yard lamps |
| Neon stands in for lamps | Car lights, yard floodlights, pod light strips |
| Saturated or pure white colour | Tanks, silos, pipes, railings, truck, hubcaps |
| No contact dirt, stains or wear where things meet the ground | Everything |

## Rules for every swap

- Keep names, pivots, `CarLocal`, attributes, tags, lights, prompts and colliders. New meshes have no collision. Old parts go to `ServerStorage.BackupR55` with `BackupOf`.
- Same footprint as the old model unless the row says otherwise.
- Density: 128 px/stud within reach of the player, 64 for buildings and tanks. Repeated models share one mesh and one map set.
- Triangles: parked car 14k, arrival car 20k (the camera rides in it), truck 18k, lamp 1.5k, building detail kits 6k each. RenderFidelity Automatic.
- Colour from paint and dirt, never pure white or a saturated primary.
- Each kit passes `verify.py`, a render beside the reference shots, then a Play capture in game light.

## Model by model

### A. Vehicles (first: the arrival cutscene sits inside one)

| Model | Now | Build |
|---|---|---|
| ArrivalCar, 4 parked sedans | Rounded box, beam pillars, dinner-plate hubs, bar bumpers, neon lamp faces | 1970s three-box saloon. Body lofted from real sections with a shoulder crease, crowned bonnet and boot. Shut lines for bonnet, boot and four doors. Rolled arch lips. Cowl vent and wipers. Drip rails, bright window frames with rubber seals. Quad-bar grille in a recess, headlamps with bowl, bulb and fluted lens in chrome bezels. Bumpers with overriders, brackets and rubber strip. Tail lamps split into red, amber and clear cells. Number plate with dents and bolts. Door handles, locks, mirrors on stalks, fuel flap, exhaust, sills and floor pan |
| Wheels (all) | Smooth drum, flat disc | Tyre with bulged sidewall, shoulder blocks, four tread grooves and raised lettering band. Steel wheel with vent slots, chrome trim ring, small hubcap, five nuts, valve |
| Car interior | Brown slabs | Bench seats with pleats, piping and sag. Dash with binnacle, three dials, radio, glovebox. Two-spoke wheel, column stalk, gear lever, pedals, door cards with armrest, winder and handle, headlining, rear shelf. Seat height, wheel position and head clearance unchanged |
| 4 parked wagons | Same body with a box on the back | Same front half and doors. New rear half: long roof, D pillar, tailgate with its own frame, handle and hinges, roof rack rails |
| Paint | SmoothPlastic, one colour | One neutral map with an alpha mask, so each car keeps its own `Color`. Dirt, road spray below the crease, chips on edges, rust at arches and sills, water marks. Three dirt levels so neighbours differ |
| ServiceTruck | White box, dark holes for windows | 1970s forward-control box truck. Pressed cab with door shuts, steps, grab rails, wipers, mirrors on arms, quarter lights. Box body in ribbed aluminium with corner castings, rivet rows, roller rear door, tail lift, marker lamps. Chassis rails, fuel tank, battery box, mudguards, dual rear wheels. Water authority stripe and fleet number, faded |

### B. Approach and checkpoint

| Model | Now | Build |
|---|---|---|
| StreetLamp_R12, ArrivalLamps, RoadLamps (15) | Smooth tube with a glowing pebble | Tapered octagonal column, access door with lock, base plate with grout and four bolts, swan-neck bracket with collar, sodium lantern with ribbed housing, hinged bowl, photocell. Lamp glows by emissive mask, not neon |
| Checkpoint barrier | Yellow box, striped rod | Cabinet with door, lock, louvres, cap overhang, base bolts. Tapered boom with aluminium edges, reflectors, counterweight and catch post. Boom part name and hinge unchanged |
| Gatehouse shell | White box, black strips | Render and tile plinth, pressed window frames with seals and sill drips, fascia with gutter and downpipe, door with closer and kick plate, conduit, lamp, flashing. Hale, his desk and window opening untouched |
| Main gate and piers | Flat bars, grey block piers | Gate leaves keep their mesh IDs if maps suffice. Hinges, latch, wheel and track. Piers with chamfers, coping, formwork lines and rust runs. Signal heads with hoods and lenses |
| Wheel stops, bay lines | Grey blocks, hard white strips | Precast stop with chamfers, pins and chips. Worn paint decals, broken where tyres cross |
| Hedges, trees, rocks | Meshes with maps, read well | Keep. Hedge top is tiled: vary rotation only |
| Fence | Mapped, thin posts | Keep the fabric. Add post caps, clamps and tension bars in the next pass |

### C. Yard, near the walking route

| Model | Now | Build |
|---|---|---|
| YardLighting (29 posts, 232 parts) | Black stick, two yellow neon squares | Steel column with base plate and gusset, crossarm, two finned floodlights with glass, stirrup, cable gland and junction box. Emissive lens |
| Pipe bridges | Flat green and yellow tubes on square legs | Rolled H-section trestles with gussets and base plates, pipe shoes, flanged joints, valves and drip stains. Colours pulled to weathered green and ochre, content bands |
| Railings (basins, clarifiers, filter beds, hall) | Square yellow bars | Round tube with ball stanchions, base flanges, kick plate, chipped paint. One 8-stud module |
| Chemical silos | White cylinders with hoops | Welded strakes, manway, dished head, level gauge, ladder with cage, fill pipe with coupling, legs or skirt with bolts, stains under fittings |
| Treatment pods | Grey drums, cyan strip | Same strakes and manways, stiffener rings, cladding seams. Cyan strip becomes a sight glass with a guard |
| Basin and clarifier walls | Bare concrete boxes | Formwork lift lines, tie holes, coping, expansion joints, tide marks, algae at the water line, pipe penetrations with puddle flanges |
| Perimeter wall | Clean grey panels | Precast posts and planks, joints, coping, stains under the wire, moss at the foot. One 4-panel strip |

### D. Buildings

| Model | Now | Build |
|---|---|---|
| Shaft head house and tower | Leaning profile sheet walls, flat top box | Overlapping sheets with fixings, corner and eaves flashings, gutters, downpipes, louvres, window frames, canopy brackets, pipe saddles. Headframe: gusset plates, sheave wheels, ladder |
| Pump house | Render over bright brick, flat windows | Brick at true size with a weathered tone, soldier course, steel windows with sills and lintels, roller shutter box and guides, gutter, vent, wall lamp |
| Filtration hall | Grey slabs on square posts | H-section frame, purlins, sheeting with laps, glazed upper band, gutter, base plates |
| Control booth | Box on posts | Panel seams, window frames, door furniture, bracing plates, stair treads and stringers |
| Workshop, chem dosing building, sheds | Brick or block boxes | Reuse the pump house window, door, gutter and vent kit |
| Substation, generator, storage | Block parts | Transformer from Floor 5 where it fits. Container with corrugation, castings and door bars |

### E. Ground

Asphalt with patches, cracks, oil stains and tyre polish. Kerbs with joints. Drain gullies and manholes. Puddle decals (dark, low reflectance).

### F. Far scenery (horizon, borderlands, skyline)

Keep the shapes. At this distance the fault is flat grey, so adjust colour and window lights in Play. No new meshes unless a Play capture shows one failing.

## Order

1. Sedan, wheels, interior. 2. Wagon. 3. Truck. 4. Street lamp, floodlight, barrier. 5. Railing and pipe kit. 6. Building kits. 7. Tanks, walls, ground.

Not to touch: `Hale` and his desk art, Marty and his markers, `BW28_*`, triggers, spawns, blockers, collision parts.

## Log

- 2026-12-21: audit and spec. `studio_bridge.py shots` fixed (screen_capture now needs `datamodel_type`).

## Status 2026-12-21, 9:20 PM

**Done and saved (Game v1754, not published)**
- Hale's typing (v1741, git 0733496).
- All nine cars: the arrival saloon, and four saloons and four estates in the car park. Builder `tools/studio/r55/gen_cars.py`, kit `ServerStorage.R55_Kits`, old cars `ServerStorage.BackupR55.Replaced_*`.
- Checked in Play: arrival drive, wheels turning, headlights, car park, 0 script errors. Frame rate with the cars shown 30 to 32, hidden 30 to 31 (PC at 100% CPU).
- Not checked: phone, two players, a camera inside the car during Play.

**Next steps:** service truck, then street lamp / floodlight / barrier, railings and pipes, building kits, tanks, walls, ground.

**Upload and texture traps**
- "x-api-key too long": too many Open Cloud permissions are on. Groups denied on the owner's request: Players & social, Save & load data, Connect to the internet, Money & monetization, Player consequences, Security & credentials, Other (except `studio.plugin:apis`, `studio:write`).
- Metal looks like flat paint: Studio's TexturePack upload was rate limited (429, reset time in the output). After the reset, clear and re-set RoughnessMap on each unique set, 2.5 s apart.
- Reflections are scaled to .45 in this place, so bare metal shows its base colour. Tint chrome with `SurfaceAppearance.Color` (122,126,134).
- Judge metal and frame rate in Play or night lighting. Edit's noon light turns all metal white.

**Bake traps found:** a mesh cut with booleans must go through `Car.take`, which cleans slivers (verify.py fails otherwise). An extruded outline must use `extrude_x`, or its faces can point inward and vanish in game.

## Status 2026-12-22, 4:05 PM

**Done and saved (Game v1769, not published)**
- Service truck. Kit `art/hq/kits/yard_truck.py`, builder `tools/studio/r55/gen_truck.py`, old one `BackupR55.Replaced_ServiceTruck`. About 35k triangles assembled, over the 18k in the rule above: one truck in the yard, frame cost not measured yet.
- 33 street lamps (26 was a miscount), 29 flood poles, the checkpoint barrier. Kit `art/hq/kits/yard_lamps.py`, builder `gen_lamps.py`, old ones `BackupR55.YardLamps`. 79 lights before and after, all pointing down. Lenses glow by emissive mask, so scripts that look for Neon do not see them; none of the yard scripts do.
- 48 parts in the lift and on Floor 5 had no saved TexturePack. All sent again and read back with a real asset id.
- Playtest: truck, lamps and barrier present in the run copy, 0 client errors.

**Not checked**
- How any of it looks in the game. Studio's viewport was 1x1 at the time. It draws again since 5:03 PM on 22 December, so take these captures in the next yard turn.
- The barrier swinging up in a real drive (the skip unloads the yard first), frame rate, phone, two players.

**Texture packs: how to know for sure**
- Serialize the SurfaceAppearance (`SerializationService:SerializeInstancesAsync`) and look for an asset id after `TexturePackContent`. No id means the live game may show flat paint. A normal map on its own never gets a pack.
- `tools/studio/r55/texpack_repair.luau` scans the whole game in slices, `texpack_slow.luau` repairs under the upload limit. Detach the SurfaceAppearance before resetting a map: resetting in place costs two uploads and trips the limit.

**Next:** railings and pipes, building kits, tanks, walls, ground.

### Handoff for railings and pipes (read in Edit, v1769)

- One rail system, three colours of yellow, all blocks and cylinders: posts .2 x 3.5 x .2, `RailTop` .3 round, `RailMid` .2 round, `PostFlange` .5 to .6 square, `PostFlangeCollar`. Posts: Catwalks 69, pod TopDeck 32, aeration AccessPlatform 15 + stair 8, booth Access 10 + stair 10, catwalk stair 10, headframe 8. Stair rails are named `HandRail` / `KneeRail`.
- Plan: one post mesh (round tube, two ball sockets, flange, four bolts) swapped at each `RailPost`, and one rail tube mesh stretched only along its length. Remove `PostFlange` and `PostFlangeCollar` under a swapped post. Keep the old posts and rails as invisible colliders.
- `52x 18_Outskirts.HighwayFurniture / PostFlange` belongs to road signs, not railings.
- Already meshes with one flat colour (need maps, not new shapes): `PodRail`, `BasinRail`, `Bake_PB_*` pipe bridges.
- Block pipes: Filtration hall Pipework (7 pipes, 24 flanges, 21 wall brackets, 4 valves), Enclosure rack (3 pipes of 75 studs, 13 flanges 4.1 wide, 4 columns), pods, aeration, pump house interior.
- When Studio's window is up: capture the truck, one lamp, one flood pole and the barrier in Play before starting the next swap. Also watch one real drive through the barrier and compare frame rate with the truck shown and hidden.

## Status 2026-12-22, 6:55 PM: rail and pipe kit ready, NOT in Studio

> **Steel fixed and uploaded again at 7:05 PM.** `Rack_Beam`, `Pipe_Saddle`, `Pipe_Arm` and `Pipe_Strut` had turned profiles in the first upload. `upmap.json` now points at the good FBX and YardSteel maps. The kit is safe to install.
> Cause: `Car.strip` profiles are (sideways, minus along ref). `verify.py` does not catch a turned profile, so read the part's size against its spec.

- Next kit started: `art/hq/kits/yard_walls.py`, 15 building parts (cladding, brick, render, plinth, coping, flashings, window, gutter, downpipe, louvre, shutter, ladder). Measurements of every building: `art/hq/out/yard/buildings_survey.txt`.
- Kit `art/hq/kits/yard_pipes.py`: 20 meshes, 3 texture sheets (`YardRails`, `YardPipes`, `YardSteel`). Verified, no stacked texture islands. Delivered and uploaded: `Downloads/BlackWaterModels/YARD/pipes` (`upmap.json` has the ids).
- Dry run repeated on the place after Ryan's v1802: same counts as before (1,410 new parts, 446 removed to backup, 403 ghosts, the script's word for old parts left as invisible colliders).
- Pipes are 86 px per stud, rails about 300. Pipes sit under the 128 rule because most are overhead; check the low ones in Play.
- Ryan's agent repointed 369 of 611 yard SurfaceAppearances (cars, truck, lamps, barrier included). The copies in `ServerStorage.R55_Kits` still use the old ids, so do not rebuild those models from the kit without copying the new ids over.

**In my Studio turn, in this order**
1. Captures in Play: truck, one lamp, one flood pole, barrier. One real drive through the barrier. Frame rate with the truck shown and hidden.
2. `python tools/studio/r55/gen_pipes.py art/hq/out/yard --insert`, then run `art/hq/out/yard/pipes_build.luau`, then delete the `R55_pipes` package.
3. `pipes_swap.luau` with `DRY = true`, compare the counts, then `DRY = false`.
4. Texture packs: `texpack_repair.luau`, then look at a capture (a pack can say Success and still draw blank, see `Ryan_Dec22_floor5_and_textures.md`).
5. `ServerStorage.ArtTools.WarmHolders`: run a fresh clone's `Build()` in Edit mode (usage in its header).
6. Playtest, walk the rails, save, release the turn with the version.

## Status 2026-12-22, 7:30 PM: building parts ready, NOT in Studio

- Kit `art/hq/kits/yard_walls.py`: 16 meshes, 2 texture sheets, verified and uploaded (`Downloads/BlackWaterModels/YARD/walls`).
- `walls_swap.luau` dry run: 676 new parts, 189k triangles, on the shaft head house and tower, pump house, filtration hall, shaft hall and booth roof edge. Old wall boxes stay behind the sheets as backing and colliders. Wall signs move out by the rib depth (old place in `R55From`).
- Install after the pipes: `gen_walls.py art/hq/out/yard --insert`, run `walls_build.luau`, delete the `R55_walls` package, `walls_swap.luau` with `DRY = true`, then `false`. Then texture packs, `WarmHolders.Build()`, playtest.
- Look at in Play: window glass against the new frames, corner flashings, the downpipe step at the gutter, the caged ladder on the head house's west side.
- Not covered: hall and booth columns, booth wall panels, workshop, dosing building, sheds, substation, generator, storage. `Louvre` is in the kit but not placed.

## Status 2026-12-22, 8:15 PM: rails, pipes and buildings IN STUDIO (Game v1826, not published)

- Seen in Play: truck, lamps, flood poles, barrier, railings, pipe bridges, catwalks, head house, pump house, filtration hall, shaft hall inside and out. Real drive through the barrier works (arm to 80 degrees before the car moves). SkipIntro still loads Floor 5. No script errors.
- Frame rate 60 at four spots, GPU 9 to 10 ms, up to 1.37 million triangles. The truck costs about .7 ms: no trimming needed. Not measured on a phone.
- **Blank paint, cause and fix:** truck cab, tyres, lamps, barrier and others drew plain white. The colour came back only when BOTH ColorMap and NormalMap were fresh uploads. `rgb_maps.py` drops the unused alpha channel, `kit_upload.py` sends the maps, `gen_rgb_swap.py` repoints. [UNCLEAR] whether the alpha channel or the fresh pair did it: BW_CladdingSheet had no alpha and was blank too.
- `texpack_yard.luau`: run after every art change until it says "missing 0". 12 sets had no saved pack after this install (429 limit).
- `BW_CladdingSheet` rebuilt (old one in `BackupR55`), hall inside dressed (`hall_inside.luau`, backup `YardHallInside`).
- Still blank, not mine: pump skid pipe, steel and plinth, `F4GaugeBoard`, `F4OfficeDesk`, gatehouse `Stall_*` and `Kiosk_*`. No source pictures found yet for the pump skid.
- Restore point before the install: v1821.
- Next: tanks (treatment pods, silos, digesters), perimeter wall, ground; then booth walls, workshop, dosing building, sheds, substation, generator, storage.

## Status 22 Dec, 11:05 PM: three kits written, none in Studio yet
Studio still holds v1826 of my work (others have saved since). Nothing below is installed or published.

| Kit | Blender file | Bake folder (Downloads/BlackWaterModels/YARD) | Install script | State |
|---|---|---|---|---|
| Tanks, basins, perimeter wall | `art/hq/kits/yard_tanks.py` | `tanks` | `tools/studio/r55/tanks_swap.luau` | clay checked, full bake running |
| Ground, kerbs, drains, stairs | `art/hq/kits/yard_ground.py` | `ground` | same script | clay checked, bake queued behind tanks |
| Containers, totes, transformers, crates, booth panel | `art/hq/kits/yard_props.py` | `props` | `tools/studio/r55/props_swap.luau` | clay checked (skip wall fix and cable drum not yet rendered), bake not started |

Both scripts have only run with `DRY = true` (counts match the yard: 2,428 and 1,002 pieces).

Steps for each kit:
1. Check the pictures, `verify.py`, `uv_overlap.py`. Large pod plates bake at about 38 px/stud (target 64): look at them up close in Play, give them their own sheet if soft.
2. `rgb_maps.py <folder>`, then `kit_upload.py "<folder>" <prefix>`, then `gen_kit.py <Tanks|Ground|Props> <out> --insert` and run the `_build.luau` it writes.
3. Ground only: `ground_tiles.py` makes `BW_YardAsphalt`, `BW_YardSlab`, `BW_YardGravel`; upload them and make three MaterialVariants (16 studs per tile, base Asphalt, Concrete, Ground). The install script stops if they are missing.
4. On my Studio turn: dry run, `DRY = false`, `texpack_yard.luau` until "missing 0", WarmHolders, Play with captures and frame rate, save.
Order: Tanks and Ground first (one script needs both), then Props. Backups go to `BackupR55.YardTanks` and `BackupR55.YardProps`.

Trap: `BackupR46.YardBake2` stores containers, totes, transformers, pipe stacks and the filter bed stair twice, alone and inside their group. Read the groups only.

**12:40 AM, 23 Dec:** tank bake finished and checked (0 overlap), uploaded, kit `Tanks` (23 meshes) is in `ServerStorage.R55_Kits`. NOT saved yet, nothing placed. Ground bake running, props bake queued behind it (`art/hq/out/yard/propsfull.sh`). yard holds the Studio turn since 12:35.
`tools/studio/r55/inside_out.py` checks closed pieces for faces pointing inward (Roblox hides those). All yard kits pass; open sheets cannot be tested that way.

## Status 23 Dec, 6:50 AM: tanks, perimeter wall and ground are placed. Game saved v1871. NOT published, NOT yet seen on screen
- Placed by `tanks_swap.luau`: 2,492 pieces (2,428 kit, 64 kept originals), 34 repainted surfaces, 3 new MaterialVariants (`BW_YardAsphalt`, `BW_YardSlab`, `BW_YardGravel`). Texture packs 0 missing, WarmHolders rebuilt.
- Checked in Play without pictures: server and client start, no script errors, both clarifier bridges turn, no new piece is solid or blocks rays, no hole along the drive and walk line (x -6 to 6, z -420 to 90).
- NOT checked: how any of it looks in the game, frame rate, the full drive, stairs on foot, phone, two players. Studio drew 0 frames (Play view 1x1, Edit view stuck too); its monitor was probably asleep. A background picture of the window did not wake it this time, and Chinmay was away for the full control request.
- Props kit (25 meshes) is uploaded and in `ServerStorage.R55_Kits.Props`. `props_swap.luau` dry run is clean (1,002 pieces). NOT placed: look at tanks and ground first.
- Undo tanks and ground: delete every folder named `R55_Tanks` in SurfaceYard, put back `BackupR55.YardTanks` (attribute `BackupOf`), restore parts from their `R55Old*`, `R55Transparency` and `R55From` attributes.

**Next, in order:** 1. Wake Studio (click into its window). 2. Play, run `tools/studio/r55/play_cam.luau` on the client, then `python tools/studio/r55/play_shots.py tools/studio/r55/shots_tanks_ground.json <out>`. Look for blank white paint, soft pod plates, seams, z-fighting on the ground. 3. Frame rate at four spots. 4. `props_swap.luau` with DRY = false, `texpack_yard.luau` until missing 0, WarmHolders, Play, save.

## Status 23 Dec, 2:30 PM: props placed, whole yard SEEN in Play. Game saved v1897. NOT published
- **White yard, cause:** the Studio program itself. After 23 hours open it drew every PBR surface blank, also a brand new one with only a colour map, while the same picture as a plain texture drew fine. Reopening the place did not help. Closing and restarting Studio did. Restart Studio before judging or rebuilding "blank" art.
- `open_place` needs `universe_id` 10767297004, without it the call is refused.
- Props and small buildings placed: 1,135 pieces, none solid, 126 old items in `BackupR55.YardProps`. Undo: delete the folders named `R55_Props`, put the backup back by `BackupOf`.
- Fixed after looking: `dosing_corners.luau` (four corner piers over bare old brick), `light_tower_move.luau` (laydown light tower stood inside digester A before R55; moved 26 studs south, old place in `R55From`).
- Lamps only light near the player: move the character with the camera when taking Play pictures. Spots: `shots_night.json`; daylight Edit spots: `shots_props_edit.json`.
- Material packs: Studio sends about 180 material packs at every open and Play and is refused (429). `BW_YardAsphalt`, `BW_YardSlab`, `BW_YardGravel` have a saved pack now. Send one, wait a minute, send the next.
- Ask Roblox if a pack is really built: `open_cloud_invoke` GET `/asset-delivery-api/v1/assetId/<pack>?contentRepresentationPriorityList=<base64 of [{"format":"ktx2","majorVersion":"8","fidelity":"AEA="}]>&doNotFallbackToBaselineRepresentation=true`. A `location` means built, 406 means not yet.
- Checked in Play: arrival drive, booth stair on foot, ride to Floor 5, no script errors. Six spots 31 to 49 fps while another session rendered in Blender; new pieces hidden or shown: 43 / 41 and 58 / 58 fps.
- NOT checked: phone, two players, the published game.
- Left: three light tower trailers are still plain boxes; two or three small materials have no saved pack (`BW5_P_PaintYellow`, `BW5_P_PaintRed`, `BW5_P_WoodWorn`, `BW5_P_Plastic`).
- **Open: 17 paint sets are not built on Roblox's side** (pods, silos, digester roof, basin walls, perimeter wall, lying tanks, racks, containers, totes, pallets, grating, some number plates). They draw in Studio; players may see them blank [UNCLEAR]. 15 of them have a colour picture Roblox never built. Sending the pack again returns the same id. Next: fresh upload of those pictures, check they get built, then point the surfaces at them in one short Studio turn.
- Usage: the override for this task ended on 23 Dec at 2:15 PM (relayed by the lead). Normal limits apply: at 75% of the 5-hour limit or 85% weekly, start nothing new. Fresh test copies of the steel set (`YARD/pipes/YardSteel_*`): Color 116007165667934, Normal 98941288540187, Rough 126636803881525, Metal 85814432164858. Not used in Studio yet.

## Status 23 Dec, 2:45 PM: texture test done, nothing changed in Studio (still v1897, NOT published)
- Fresh uploads do NOT cure the stuck packs: a new pack from four new pictures was not built after 5 minutes either. The pictures are Approved, Active, right format, and download fine. Do not re-upload the other sets. The R55d steel copies are unused.
- Run `python tools/studio/r55/pack_built.py` (12 s, no turn needed). 23 Dec 2:42 PM: 102 of 127 built, 20 not yet (asphalt, slab, gravel among them), 5 with no saved pack or an unreadable id.
- [UNCLEAR] what a player sees for a pack that is not built. Studio draws it from the source pictures. Only a published or private test copy can tell.
- **Next:** 1. Run `pack_built.py` again later. 2. If still stuck, ask Chinmay for one look in a private test copy before publishing. 3. Frame rate when no Blender render runs. 4. After 28 Dec: three light tower trailers (`Trailer` in Laydown and YardProps), four small materials without a pack.

## Status 23 Dec, 6:10 PM: light tower trailer built offline, NOT in Studio
- **Stuck packs do clear by waiting, slowly.** Yard: 102 of 127 built at 2:42 PM, 108 at 5:45 PM (Pipe_Blue, one Car_Plate and the four BW5_P small materials). 18 still not built, Basin_Wall unreadable. Level3, Level4, Level5, Elevator at 5:46 PM: 389 of 425 built. Same command, run it again before publishing.
- Kit `art/hq/kits/yard_tower.py`, delivery `art/hq/out/yard/tower`, photos `tasks/R63_bar/refs.md`. Four meshes per tower in one frame: origin on the ground under the old Trailer box (its centre is 1.9 up), front is -Z. They replace Trailer, both Wheels, Mast, Bar and the four Heads. **Keep the Neon Lens parts and any light in them:** the new cases are open at the front.
- The bar rows and triangle limits for them (`tasks/R63_quality_bar.md`, "Yard (R55)") are my proposal, the lead has to agree.
- The new trailer is larger than the old box (tow ring at z -5.6, wheels at x 2.1). Check the ground around all three towers before placing, and add one invisible box over the tow bar.
- One full bake at a time: check for `blender.exe` first. At 5:52 PM my bake overlapped floor3's by mistake.
- **Paused 6:10 PM on the lead's word (weekly usage 83%), goes on after Monday 28 December, 4 PM.** The queued bake was cancelled before it started.
- The files in `art/hq/out/yard/tower` are from the bake at 5:52 PM and are OLDER than the script: mudguards stand up like fins, two parts lack a preview. Do not upload them. That bake: sharpness 143 to 168 px per stud, brightness and roughness pass. Failed: Body 9,010 and Frame 11,096 triangles, Frame sharp edges 12.6% and coarse 23.9%, stacked texture Mast .448% and Head .226%, verify.py (missing preview).
- Changed in the script since, NOT run yet: mudguards turned over the wheels, new tyre profile, braces cut into single rods, third view for Mast and Head, one cable loop fewer. My proposed Body limit went from 7,000 to 9,000 triangles, the lead decides.
- **Next:** 1. `bash tools/studio/r55/bake_tower.sh art/hq/out/yard/tower --shape`, look at the mudguards. 2. The same without `--shape` (8 min, it refuses to start beside another Blender job and stops if motion takes the Studio turn). 3. `python art/hq/bar.py art/hq/out/yard/tower`. 4. The same script with `--assembled`: old tower beside the new one. 5. Picture to the lead, then `kit_upload.py`, one Studio turn, Play.

## Status 23 Dec, 8:50 PM: light tower trailer baked, passes the bar, NOT in Studio
- Chinmay lifted the usage limit for this job (own message in the lead's chat, checked). It ends when the trailers are placed and seen in Play: then take the yard's line out of `~/.claude/blackwater_override.txt`.
- `art/hq/out/yard/tower` is the good bake (8:33 PM): `bar.py` 34 checks, 0 failed. Body 8,626, Frame 10,944, Mast 2,544, Head 5,136 triangles; sharpness 152 to 164. The "OLDER than the script" warning above no longer holds.
- Left: comparison picture to the lead (`previews/asm_pair.png`, `asm_whole.png`), then upload, check the ground round all three towers, one Studio turn, Play. Look at `workspace.BW_PlayLock` before a playtest or save.

## Yard closed, 23 Dec, 9 PM. Game v1917 saved, NOT published
- **Done:** the three light towers are placed (`tools/studio/r55/tower_swap.luau`), picture `tasks/R63_bar/light_tower_play.jpg`. That was the last model on the R55 list. Kit `R55_Kits.Tower`, old parts `BackupR55.YardTowers` (30). Bar 34 of 34.
- Seen in Play at all three: on the ground, no neighbour touched, colours drawn, lit lenses inside the cases. The light on the ground reads the same with the cases' shadows on and off (laydown 3.6 and 3.5, west 3.0 and 3.0). It was not measured against the old heads. No script errors.
- The tower at (186, -232) never had lamps. It got dark glass and stays unlit.
- **Fixed on the way:** `light_tower_move.luau` had left the laydown tower's three invisible NoClimb walls at the old place, so the tower could be climbed. They stand round it now. Each tower has one more NoClimb wall over its tow bar.
- From the drive the towers cannot be made out: a few spots have a clear line to the lamp heads, but they are lost in the dark.
- `WarmHolders.Build()` was run. `FloorPackManifest` in git was days old and is now the live text.
- **Texture packs 8:56 PM:** yard 108 of 130 built. The three new tower packs are not built yet (they still draw in Studio), nothing else was built since 5:45 PM. Run `pack_built.py` before publishing.
- **Not tested:** the new NoClimb walls by walking into them, phone, two players, the published game, frame rate on a quiet PC, what players see for an unbuilt pack [UNCLEAR].

## Service truck: inside-out faces, DONE 24 Dec. Game v1971 saved, NOT published
- Turned in `Truck_HubFront`, `Truck_HubRear` and `Truck_Chassis` (`tools/studio/r55/truck_turn.py`): the axle housing, the outer lip of the rims, the flat back plates of the hubs. The edge of the back plates also moved .075 studs out to the rim: turned but too small, they left a slit with the street in it. Every other triangle is as before, checked against the old file.
- Upload 126804740798531, files in `YARD/truck_turn` (the FBX in `YARD/truck` is the old one). Placed with `truck_turn.luau` on the yard truck, in `R55_Kits.Truck` and in the preload copies (`BW_WarmHolders`). Originals: `BackupR55.TruckTurn` (8 parts).
- Seen in Play, same six spots before and after: `tasks/R63_bar/truck_wheels_before_after.jpg` (with a test lamp, narrow view). Front and rear wheel on the right side, straight on and from the side, under the truck through the front wheel, and the axle housing. No hole, no script errors. The left wheels are the same two meshes and were not looked at.
- **Leave these alone:**
  - **84 faces on each hub that `inside_out.py` still marks.** They are the rim barrel, one open sheet seen from the inside of the wheel. Turning them opens a hole in the wheel. The tyre covers their other side.
  - **The two brake discs behind the rear wheels** (in `Truck_Chassis`, x -1.6 to -1.48 and 1.48 to 1.6, z 4.03 to 5.55). They are one-sided and can look open from a few narrow angles under the truck. Both sides show, so turning them only moves the gap.
- `art/hq/kits/yard_truck.py` still builds the old faces. After any new truck bake, run `truck_turn.py` again.
- NOT tested: phone, two players, published game.
