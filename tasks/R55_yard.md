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

## Status 2026-12-21, evening

**Done**
- Hale's typing: live in Game v1741, git 0733496.
- Saloon, estate, nine number plates: modelled. Kit source `art/hq/kits/yard_car.py`. Nothing in the yard is swapped yet.
- Shared wheel: 5.3k triangles. Whole car about 41k with four wheels.

**Upload unblocked, 2026-12-21 8:50 PM.** The Open Cloud token was too long because too many permissions were on. On the owner's request, these MCP Permissions groups were set to Deny and saved for BlackWater: Players & social, Save & load data, Connect to the internet, Money & monetization, Player consequences, Security & credentials, Other (except `studio.plugin:apis` and `studio:write`). A test read of asset 121372153715925 returned 200. No file is uploaded yet. If "x-api-key too long" comes back, permissions were switched on again.

The estate is baked and verified (`YARD/wagon`). `smcplib.py` now finds StudioMCP.exe by itself; not run since that edit.

**Before step 3:** another playtest was running in Game at 8:50 PM (not this session's). Wait for Edit mode.

**Next steps**
1. `python -u tools/studio/kit_upload.py C:/Users/chinm/Downloads/BlackWaterModels/YARD/<body|sedan|cabin|plates|wagon> <prefix>`. For `plates` add `Plate1.png` to `Plate8.png`. The sedan folder lacks the body and cabin maps on purpose: they come from `body` and `cabin`. Use the body and cabin meshes from those folders too, not from `YardCar.fbx`.
2. Insert the FBX files, clone the parts out of the package, scale .01, check against `size_studs` in each manifest.
3. Build `ServerStorage.R55_Kits`. Car_Body: SurfaceAppearance ColorMap = `CarBody_Overlay` with AlphaMode Overlay, part Color = that car's old Car_Body colour. Car_Glass keeps the old Glass settings and gets no maps.
4. Swap: keep the model, `CarRoot`, `Collision` and `LightRig`. New part CFrame = `CarRoot.CFrame * CFrame.new(bbox_centre_from_origin_roblox_studs)`; set the same offset as `CarLocal` on the arrival car. Wheels: one mesh at (+-2.9, 1.2, -5.4 / 5.6); left ones turned 180 degrees about Y. Names stay `Car_TyreFL` and so on.
5. Parked cars: `EmissiveStrength` 0 on lights and tail, CastShadow on. Arrival car: CastShadow off as before. Give each parked car its own plate map. Parked estates have `Model=Wagon`.
6. Old cars to `ServerStorage.BackupR55` with `BackupOf`. Play the arrival cutscene, check the seats, wheels turning, lamp positions (headlamp lens is at y 2.13, the light attachment at 2.05).
7. Then the rest of the build order: truck, street lamp, barrier, railings and pipes, building kits, tanks, walls, ground.

**Bake traps found:** a mesh cut with booleans must go through `Car.take`, which cleans slivers (verify.py fails otherwise). An extruded outline must use `extrude_x`, or its faces can point inward and vanish in game.
