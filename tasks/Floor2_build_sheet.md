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
6. OUTLET: two penstock wheels on the gallery, at the far east and far west ends (about 40 studs apart: one person cannot work both). The `OutletGauge` (TO CITY flow dial) between them over the outlet pipe.

## 3. Refs (every one the scripts read)
| Ref | Kind | Where / notes |
|---|---|---|
| DrainValveA, DrainValveB | Part (valve handwheel) | gallery, west and east ends; `SpinRef` to the wheel prop |
| GaugeDrainA, GaugeDrainB | Part with SurfaceGui `Gauge` | beside each drain valve (StepHold gauge: Title, State, Track with Green, Red, Needle) |
| Clearwell | Folder, tag `BWRisingWater` | children: `Surface` (the water plane, Ref `ClearwellSurface` too), `Volume` (invisible, covers tank floor up to just under the gallery deck). Attributes `Stages="7;0;2.5;5;8"` (1 full, 2 drained, 3-5 refill), `FailRise=7.5`, `Drain=10`, `Slow=.7`. Author the surface at the drained level (rise 0 = the floor channels' lip) |
| ClearwellSurface | Part | the surface (Tint target of beat CityOn) |
| CylinderValve1, CylinderValve2 | small Part | cylinder heads in the chlorine room |
| ChlorLever | Part | the isolator lever (`LeverRef` to the handle) |
| ChlorLamp1, ChlorLamp2 | lamp Parts with a Light | chlorine room lights (go out in beat ChlorineOff) |
| HighLift1..3 | Part | each pump's starter panel |
| GaugePump1..3 | Part with SurfaceGui `Gauge` | on each starter panel |
| PumpCard | Part | post in front of the pumps; a SurfaceGui with a TextLabel named `Order` (the script writes the start order) |
| PillarLamp1, PillarLamp2 | small Part | junction-box switches on two pillars |
| PillarLure1, PillarLure2 | lamp Part with a Light, tag `BWLure` (script adds it) | on a pillar 15-20 studs off the walkway, beside the hall reach's path |
| GalleryZone | invisible Part (no collide) | covers the whole gallery deck up to head height |
| GalleryCheckpoint | invisible Part | on the gallery by the ladder, LookVector toward the tank (PushBack target) |
| GalleryLadder | Part | top of the main ladder (objective marker in Flood) |
| InletMouth | Part | inlet pipe mouth (Spray burst, Roar loop) |
| HallBeacon1..4 | amber beacon Parts | round the tank walls (on in InletOpens) |
| OutletWheelA, OutletWheelB | Part | the two penstock wheels |
| GaugeOutletA, GaugeOutletB | Part with SurfaceGui `Gauge` | by each wheel |
| OutletGauge | Part | TO CITY dial (alarm in CityOn) |
| CamFloodA, CamFloodB, CamCityA, CamCityB | invisible Parts in `Level2.12_Cameras` | cut markers (`Config.Cinematics.Level2`) |

## 4. Black water
- At least one reach Folder tagged `BlackWaterReach`, attribute `Zone=Hall`, `Asleep=true`, `ReachId` unique, `Points` along the floor channels (about 4 studs apart, in-game coordinates), film parts `Seg1..SegN`. Two reaches is the target: one along the walkway to the chlorine room, one toward the pump hall.
- They wake when the tank is drained (`Floors.BlackWaterReach` light rule; it still reads `Config.Level3.Light` numbers).

## 5. Marty
- `Level2.MartyMarkers.Marty`: the M6 Marty model standing between two pillars on the far side of the tank floor, about 50 studs from the gallery stair, facing the stair. No `TalkSets`, no `MartyNPC` talk. The script parks him outside the world at Prepare and puts him back for one sighting.

## 6. Papers (StarterGui.PocketRecords or wall SurfaceGuis, owner's choice)
- P1 chlorine notice (beside ChlorLever), P2 shift log 1962 (gallery desk by the outlet), P3 pump card text (on PumpCard). Text in `Config.Level2.Paper`.

## 7. Integration (other files the integrator must touch; not done on this branch)
1. `ElevatorService` line ~388: route `encounter=="Level2" and model:GetAttribute("L2Built") and Level2Floor`, plus `require` and an `L2:` ElevatorDebug prefix like `L3:`.
2. Client Bootstrap: add `"Level2"` to the config `need` list so SetPieceController finds `Config.Level2.Beats`.
3. `ObjectiveController` line ~405: accept `EncounterId=='Level2'`.
4. `BlackWaterController` hardcodes `ENCOUNTER='Level3'`: make it accept Level2 (film drawing on the client), and `RadioLine` reads Config.Level3 only for timing (check).
5. `Development` runner: add `Level2Checks` to the checks list if it is explicit.
6. Lighting: Floor 2 has no client controller yet (fog/grade). Reuse FiltrationController's pattern or add a `ClearwellController`.
