# Floor 2 (Level2, the Clearwell): build sheet

Scripts on branch `claude/floor2-9fb177`: `Config/Level2.luau`, `Floors/Level2Floor.luau`, `Development/Level2Checks.luau`, `Config.Cinematics.Level2`. Design: vault `Floors/Floor 2.md`.
Nothing here exists in Studio yet. Only the integrator session builds it. Refs are `Ref` attributes found by `Utilities.FloorRefs` (same as Level 3).

## 1. Root
- `Workspace.BlackwaterAuthoring.Level2` (replace the 15-part greybox; back it up first to `ServerStorage.BackupR48.Level2_Placeholder`).
- Attributes: `EncounterId=Level2`, `L2Built=true` (the dev checks and the routing guard read it), `AuthoringOffset` as the other floors.
- Anchors (FloorContract): `ElevatorDock`, `PlayerRecovery`, `ObjectiveRecovery`, `FloorBounds` (anchored; FloorBounds must contain the drained hall floor).
- `ControlBox` Ref: the lift's GO DOWN box (as Level 3).

## 2. Layout (about 150 x 110 studs, one level plus the gallery 14 studs up)
1. Lift landing opens onto the GALLERY: a steel walkway round three sides of the clearwell, 14 studs above the tank floor, rails, two ladders and one stair down.
2. CLEARWELL: pillared tank hall (concrete columns every 12 studs, a 6 x 8 grid), floor channels to a central sump. Full of still clear water at the start.
3. CHLORINE ROOM: off the tank floor, west side, behind a gas-tight door. Two cylinders on scales, the chlorinator cabinet, the isolator lever. The 1962 notice (Paper P1) beside the lever.
4. HIGH-LIFT PUMP HALL: east side, down a short corridor from the tank floor. Three big horizontal pumps on plinths, the pump card on a post in front.
5. INLET: the north wall of the tank, a big pipe mouth (`InletMouth`) above the floor.
6. OUTLET: two penstock wheels on the gallery, at the far east and far west ends (about 40 studs apart: one person cannot work both). The `OutletGauge` (TRUNK MAIN pressure dial) between them over the outlet pipe.

## 3. Refs (every one the scripts read)
| Ref | Kind | Where / notes |
|---|---|---|
| DrainValveA, DrainValveB | Part (valve handwheel target) | gallery, west and east ends; attribute `SpinRef=DrainWheelPropA/B` (the visible wheel, its own Ref). The script stamps `SpinDeg` 90 |
| DrainWheelPropA, DrainWheelPropB | Part/MeshPart | the visible handwheels the drain turns rotate |
| GaugeDrainA, GaugeDrainB | Part with SurfaceGui `Gauge` | beside each drain valve (StepHold gauge: Title, State, Track with Green, Red, Needle) |
| Clearwell | Folder, tag `BWRisingWater` | children: `Surface` (the water plane, Ref `ClearwellSurface` too), `Volume` (invisible, covers tank floor up to just under the gallery deck). Attributes `Stages="7;0;2.5;5;8"` (1 full, 2 drained, 3-5 refill), `FailRise=7.5`, `Drain=10`, `Slow=.7`. Author the surface at the drained level (rise 0 = the floor channels' lip) |
| ClearwellSurface | Part | the surface (Tint target of beat MainPrimed) |
| CylinderValve1, CylinderValve2 | small Part | cylinder heads in the chlorine room |
| ChlorLever | Part | the isolator lever target; attribute `LeverRef=ChlorLeverHandle` |
| ChlorLeverHandle | Part | the lever's moving handle |
| ChlorLamp1, ChlorLamp2 | lamp Parts with a Light | chlorine room lights (go out in beat ChlorineOff) |
| HighLift1..3 | Part | each pump's starter panel |
| GaugePump1..3 | Part with SurfaceGui `Gauge` | on each starter panel |
| PumpCard | Part | post in front of the pumps; a SurfaceGui with a TextLabel named `Order` (the script writes the start order) |
| PillarLamp1, PillarLamp2 | small Part | junction-box switches on two pillars |
| PillarLure1, PillarLure2 | lamp Part with a Light, tag `BWLure` (script adds it) | on a pillar 15-20 studs off the walkway, beside the hall reach's path |
| MirrorZone | invisible Part (no collide) | a strip along the gallery rail over the open water, 4 studs deep: standing in it 1.5 s starts THE MIRROR (20 s fallback) |
| ChlorCorner | invisible Part | the dark back corner of the chlorine room (shuffle and lap sounds in beat ChlorDark) |
| GalleryLampFar | lamp Part with a Light | the gallery lamp furthest from the checkpoint, behind the crew at the rail (gutters in THE RECKONING) |
| GalleryZone | invisible Part (no collide) | covers the whole gallery deck up to head height |
| GalleryCheckpoint | invisible Part | on the gallery by the ladder, LookVector toward the tank (PushBack target) |
| GalleryLadder | Part | top of the main ladder (objective marker in Flood) |
| InletMouth | Part | inlet pipe mouth (Spray burst, Roar loop) |
| HallBeacon1..4 | amber beacon Parts | round the tank walls (on in InletOpens). The dev check asserts all four |
| OutletWheelA, OutletWheelB | Part | the two penstock wheel targets; attribute `SpinRef=OutletWheelPropA/B`; the script stamps `SpinDeg` 120 |
| OutletWheelPropA, OutletWheelPropB | MeshPart | the visible penstock wheels |
| ReflectMarty | Model (Ref on the model) | THE MIRROR: a Marty copy mirrored upside down under the full surface, below the gallery, standing among where the crew's reflections fall. Author it visible: the script parks it out of the world at Prepare and puts it back for 2.4 s (THE MIRROR) |
| ReflectMartyClose | Model | THE RECKONING: a second mirrored Marty under the surface right behind the gallery checkpoint's reflection. Author visible; the script parks it and puts it back for 4.8 s (THE RECKONING) |
| HallLampsNorth, HallLampsSouth | Folder/Model of lamp parts (with Lights) | the column lamps of the tank's north and south halves (two waves in The Count). Tag them `BWLamp` too so the surface puts them out |
| GaugeOutletA, GaugeOutletB | Part with SurfaceGui `Gauge` | by each wheel |
| OutletGauge | Part | TRUNK MAIN pressure dial (alarm in MainPrimed) |
| CamFloodA, CamFloodB, CamMainA, CamMainB | invisible Parts in `Level2.12_Cameras` | cut markers (`Config.Cinematics.Level2`) |

## 4. Black water
- At least one reach Folder tagged `BlackWaterReach`, attribute `Zone=Hall`, `Asleep=true`, `ReachId` unique, `Points` along the floor channels (about 4 studs apart, in-game coordinates), film parts `Seg1..SegN`. Two reaches is the target: one along the walkway to the chlorine room, one toward the pump hall.
- They wake when the tank is drained (`Floors.BlackWaterReach` light rule; it still reads `Config.Level3.Light` numbers).

## 5. Marty
- `Level2.MartyMarkers.Marty`: the M6 Marty model standing between two pillars on the far side of the tank floor, about 50 studs from the gallery stair, facing the stair. No `TalkSets`, no `MartyNPC` talk. The script parks him outside the world at Prepare and puts him back for one sighting.

## 6. Papers (StarterGui.PocketRecords or wall SurfaceGuis, owner's choice)
- P1 chlorine notice (beside ChlorLever), P2 shift log 1962 (pump hall wall, by the pump card), P3 pump card text (on PumpCard), P4 Voss note (a locker in the chlorine room, door ajar; Floor 1 points back to it). Text in `Config.Level2.Paper`.

## 7. Integration (other files the integrator must touch; not done on this branch)
1. `ElevatorService` line ~388: route `encounter=="Level2" and model:GetAttribute("L2Built") and Level2Floor`, plus `require` and an `L2:` ElevatorDebug prefix like `L3:`.
2. Client Bootstrap: add `"Level2"` to the config `need` list so SetPieceController finds `Config.Level2.Beats`.
3. `ObjectiveController` line ~405: accept `EncounterId=='Level2'`.
4. `BlackWaterController` hardcodes `ENCOUNTER='Level3'`: make it accept Level2 (film drawing on the client), and `RadioLine` reads Config.Level3 only for timing (check).
5. `Development` runner: add `Level2Checks` to the checks list if it is explicit.
6. Lighting: Floor 2 has no client controller yet (fog/grade). Reuse FiltrationController's pattern or add a `ClearwellController`.

## 7b. Studio notes from the critic round
- Put the PUMP CARD where it cannot be read from the pump starters (a post by the corridor door, facing away): a third player reads the order out, which gives crews of 3-4 a job.
- Place Marty's sighting spot in the pillar gap framed by the chlorine room exit, so every crew crossing to the pumps faces it.
- Hang Paper P2 (shift log) in the pump hall, not by the chlorine room, so suspicion turns to certainty late.

## 8. Mirror figures: how to make them read
- The surface is opaque Plastic, so a real reflection does not exist. Fake it: place each mirrored Marty under the surface plane, upside down (mirrored about the surface height), and make the surface over that spot slightly transparent: a 6 x 6 `Surface*` child of the `Clearwell` folder with attribute `BWSurfaceTr=.35` (SetPieceController rewrites a surface's Transparency every frame, so a plain Transparency value is lost) so he reads as a reflection only when you look down from the gallery.
- Lighting: one dim PointLight under the surface at his chest (brightness .4, range 8), parented to the model so it comes and goes with him.
- Test in Play from the gallery rail: he must be visible for a player looking down, invisible from the lift landing.

- Floor 1 reuses this figure: Ref `PoolReflect` (branch claude/floor1-ending-cf5290, 9e87555) under the black valve pool. Build it from the same ReflectMarty model, so players recognise him.


## Owner decisions (2026-12-13)
These answer the open questions above. They win over any earlier recommendation.
1. Theme: the Clearwell, centred on one thing. Every job must be purposeful and new (no repeated holds). The whole floor is hyperdetailed, and the jobs must fit together and be fun.
2. Marty is "Control": a muffled intercom voice that does not sound flat. The owner has no paid voice plan. Voice sources, in order: a real person reads the lines, or a free local text-to-speech model with an open licence (Kokoro or Piper), tested in 2 or 3 voices for the owner to pick. Make the muffle and the tape hiss in Roblox with sound effects (Equalizer, Distortion), not in the file. Use the same route for the shift tapes and any other voice.
3. A player the refill catches fades out and wakes on the gallery unhurt (PushBack). Nobody goes down.
4. The chlorine job is forced. The crew cannot refuse, because a refuse path would need a second ending. The 1962 notice stays beside the lever.
Quality bar: no block-built props, nothing floating or sunk, no awkward movement anywhere. The floor must clearly beat the Floor 3 dosing room.


## Room targets (vivid brief, owner 2026-12-13)
Read Floors/Floor Quality Bar.md in the vault first. It holds the bar and the proof list.
- Arrival landing: a clean painted corridor that feels wrong after the floors above. Cream gloss walls to waist height, a green floor with a worn walking line, a CONTROL intercom box with a grille and a red call lamp, a framed 1962 commissioning photo, and a fire point with a dented extinguisher. Quiet except a deep water hum.
- Clearwell (centrepiece): a vast dim cathedral of concrete columns standing in still, glass-clear water. Rows of columns fade into darkness. Mirrored column bases under the surface, slow caustic light on the ceiling, depth markers painted on columns (0.5 m steps), a gallery walkway with galvanised grating and yellow handrails, condensation drips plinking into the water. After draining: wet sheen on the floor, silt in the corners, puddles, a lost torch and a 1974 glove on the floor.
- Chlorine room: tiled walls, ton cylinders on a weighing scale, cylinder valves with yokes, a gas detector reading 0.0 ppm with a green lamp, PPE lockers, an emergency shower, the 1962 DO NOT ISOLATE notice in a frame beside the lever, yellow-stained grout. Goes dark on cue.
- High-lift pump hall: three big blue pumps on plinths, motors with fan cowls, pressure gauges, priming cups, a mimic panel with lamps, cable trays overhead, an overhead crane rail, a drip tray under every gland. Vibration and a rising whine as pumps start.
- Inlet mouth and outlet: a huge penstock gate with a geared wheel, rusty guides, a staff gauge, and a flow that roars when open. The two outlet wheels are 40 studs apart and lit by one lamp each, so the crew is split between two pools of light.

## R50 Room 1 kit B (2026-12-15). Game saved v1582, not published
- Blender kit B (Downloads/BlackWaterModels/BW2/arrival_b, model 104693458795460): `MaterialService.BW2.BW2_FloorTile` on the three Room 1 floors, `BW2_Soffit` on six ceilings (old values in `R50VariantFrom`, `R50ColorFrom`); 23 parts re-meshed in place (`R50KitB`); `06_Props.Arrival.Grime` (edge grime, tide line, rust, limescale, weep, hand and frame grime, ceiling damp); `ControlRoomSet.KitB` and `Arrival.LandingKitB` props.
- Gap tile back under the landing recess; `LandingFluoro1` moved to x 0 (`R50KitBMovedFrom`). Backups `ServerStorage.BackupR50.Room1_PreKitB`. AgentNote `2026-12-15_R50_Room1KitB`.
- PropCheck: 34 props, FLOATING 0, OVERLAP 0, SUNK 1 (known pipe hanger). SnagScan: no snags. Not seen on screen: Studio viewport not rendering for screen_capture.
- Next: screenshots of the 9 critic spots, critic round 2, owner review, then Room 2.
- Later the same day (screenshots, Edit with runtime lighting): control room had one tube and read black, now ControlFluoro2/3 at z -31/-47 with bounce fills; meter needles were hidden inside the dials (faces moved 0.005 in, needles 0.0045 out); `BW2_Soffit` maps swapped to a clean version (rings and patches removed in Python from the Blender maps; old ids in `R50MapsFrom`); `BW2_GreenEnamel` colour lifted 1.5x (old id `R50ColorFrom`). Game saved v1585. Game score 59/100 in `tasks/R50_game_score.md`.
