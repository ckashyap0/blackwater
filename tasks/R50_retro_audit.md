# R50 retro audit: Floors 5, 4 and 3 (2026-12-14)

Owner item A (quality pass) and item B (one-building check), done without screenshots: the Studio viewport was not rendering (screen_capture times out), so everything below comes from PropCheck, Walker.SnagScan and property scans. The screenshot critic still has to run.

## Tools
- `tools/studio/PropCheck.luau`: new options `structure` (extra folder names counted as walls and floors; Floors 5 and 4 use `Architecture`), `structureAttrs` (parts with these attributes count as structure: `R46Built`, `R46Collider`) and `bytes` (report size cap; a StringValue holds at most 200,000 characters, so store long reports in chunks).
- `tools/studio/Walker.luau`: `SnagScan(root, area, step, structureNames)`. Start rays about 6 studs above the deck: rays started at ceiling height land on wall tops and report false holes.
- Ignore lists used: `MartyMarkers`, `12_Cameras`, `Anchors`/`05_Anchors`, `Audio`/`07_Audio`, `Checkpoints`, `CoinSpots`, `NoStandBlockers`, `CeilingDrips`, `Records`, `MartyF4`, `07_BlackWater`.

## Numbers
| Floor | Props (parts) | Visible blocks within reach of a floor | Floating | Sunk / overlap (confirmed) | Parts / meshes | Lights (shadows) |
|---|---|---|---|---|---|---|
| F5 | 362 (3,813) | 828 | 0 | 44 | 6,235 / 1,247 | 117 (31) |
| F4 | 253 (3,744) | 637 | 3 | 48 | 6,201 / 2,766 | 174 (51) |
| F3 | 1,580 (6,040) | 610 | 25 | 53 | 7,991 / 3,963 | 104 (28) |

Most sunk/overlap hits are "obb?" (mesh boxes), not real contact.

## Fixed (Game place saved v1558)
- F3 `07_StepGauges`: 18 labels GothamSSm -> Arimo (attribute `R50Font`).
- F3: 6 `F3Drum` were 0.1 above the floor; moved down (`R50MovedFrom`).
- F4 `Dressing.CorridorServices`: 2 `WallTelephone` and 1 `InspectionBoard` were 0.09 off the wall; moved onto it (`R50MovedFrom`).
- F3 `15_R45.HatchLampSwitch`: the label plate floated 0.175 above the switch box with nothing behind it; `SwitchPost` now runs up behind the plate (`R50From`, `R50SizeFrom`).

## Checked, no change
- F3 lab bench props flagged floating by 1.7: false positive. They sit on the bench top (-275.10); the bench mesh's collision misses the ray and the real support is an invisible collider.
- F3 `FanRotor` clearance is intended (it spins).
- F3 vent `Bulkhead.Front` boxes run through walls into the next room (intended). F4 `F4AirHandler` only meets a 0.06 paint trim.
- Walk scans: F3 lower deck, upper decks, F4 and F5 show only the lift shafts, stair step edges, the gallery stair top, the pump pit stair and 0.4-stud skirting colliders at wall bases. F3 grand stair parapets are solid, 3.4 studs above each step.

## One-building check (against tasks/sheets/00_shared_look.md)
- Fonts: everything is Arimo except screens: F5 `DiagnosticTerminal` (Inconsolata), F4 `BreakerBank`/`RebootConsole`/`UploadTerminal` displays and `CardReader` (RobotoMono), F4 radio `TuningWindow`, F5 `StaffBoard` (RobotoMono). Monospace on a screen reads as a display; owner call.
- Light colour: F5 and F4 fluorescents are 176,192,160 (green-tinted old tubes); F3 is mostly warm 208,168,88. Floor 2 Room 1 tubes are 236,238,214 (near white, matching the sheet's 4100 K). Owner call, best made on screenshots: tint Floor 2 toward the F5/F4 green, or lift F5/F4 toward the sheet.
- Water: no Glass water surfaces. F5 drips and wet-spill drops are tiny Glass spheres (0.14 studs, reflectance 0), harmless.
- Plain grey blocks: F4 has 382 SmoothPlastic/Plastic block parts with no material variant (control desk keyboard 103, upload terminal 63, 4 radios 27 each, card reader 16, lockout 12). F5 has 38, F3 none.

## Open: needs the screenshot critic first
Blocks near the floor by group. Many are mesh bodies with small block fixings (screws, saddles, labels), so judge each one by screenshot before rebuilding:
- F4 interactables: `MainControlDesk` keyboard, `UploadTerminal.BW30Visual`, `Radios` x4 (`L4Radio` part and `Lamp` must stay: ControlRoomController), `CardReader.ReaderVisual` (KeycardSwipe), `BreakerBank.LeverPanel`.
- F5: `HeavyFusePanel` x8, `PipeManifold` x6, `Transformer` x2, `DiagnosticTerminal` x8, wall louvre vents x10, `EyewashStation` x4, `BreakerPanel` x5.
- F3: `MartysRadio`, clocks (`Clock_Landing/Office/Lab`, anomaly clocks), `FireExtinguisher` mounts, `Chemicals`, eyewash stations.
- Vent ends on all three floors (16 parts each): scripted covers and screws (Level5Floor `_PrepareVents`), so any rebuild keeps those parts.
- Part layouts of 23 of these designs are exported to `Downloads/BlackWaterModels/BW_Retro/kitA/parts_export.json`. `render_parts.py` renders them in background Blender; magenta boxes stand for existing MeshParts.

## Screenshot critic (12 shots, runtime lighting applied in Edit, temporary torch where the room is unlit)
Verdicts: F5 fuse panel, breaker, manifold, terminal: polish. F5 transformer: rebuild. F4 control room: polish. F4 breaker bank: rebuild (black front, flat display, sticker beacon). F4 upload terminal: rebuild, but it holds `BW28_*` meshes, so it stays untouched. F3 radio: rebuild, but it lies face down on purpose (a dropped radio); owner call. F3 clocks: rebuild (one hand, no numerals). F4 main desk and F3 eyewash: too dark to judge. Across floors: neon indicator lamps, coarse plaster tiling on F5/F3 walls, sacks that read as pillows.

## Fixed after the critic (Game place saved v1572)
- F5 `DiagnosticTerminal` x8: the screen text wrapped mid-line. TextScaled off, fixed size 19-20, PixelsPerStud 60 -> 200 (old values in `R50TextFrom`, `R50PpsuFrom`). Font left Inconsolata.
- F4 `F4CRTBank` x3 (control room left and right, Monitoring Room): the Nov 26 Blender bank had no screens, so all 18 monitors were blank glass. Each bank now has `R50Screens` (6 `Screen` parts with a SurfaceGui, `L4Screen` Cam/Static/Graph, `CamName` from the old Nov 6 CCTV wall), drawn by `ControlRoomController` at runtime. Fitted by screenshot to the bezel openings. Seen running in a playtest (feeds with clock, graphs, static); order now reads CAM 01 at the left; the static screen is dimmed to SurfaceGui Brightness .55. `MartyFloor4` picks its CCTV screen by the name `F4CRT2__Screen`, so it does not take these.

- F4 `BreakerBank`: the lever recess rendered black even under the real flashlight (2.6 + .8 core): the Blender shell maps are almost fully metallic and Ryan's `LeverPanel` is dark steel. Added `R50PanelLamp` (invisible strip under the header, SurfaceLight 255,214,168, brightness 2.8, range 6.5, angle 45, tilted 38 degrees into the cabinet so no pool lands on the floor). All five lever colours read; blue is the weakest. Ryan's levers and panel are unchanged. Not checked: whether the blackout turns it off (owner call whether it should).

## Checked, no change
- F5 manifold "floating black strip": it is Ryan's `RF_NaturalWires` (three dark cables hanging tight from a ceiling box), seen edge-on in torchlight. Attached, not floating. Restoring the pre-bake cable parts looked identical, so the bake stays.

## Retro kit A (Blender, Dec 15). Game saved v1576
- Kit: vault `Art Pipeline/scripts/bw_retro_kitA.py`, output `Downloads/BlackWaterModels/BW_Retro/kitA/out` (manifest, previews, `asset_ids.json`). FBX model 126083274651537 sits in `ServerStorage.R50_Kits.RetroKitA` at import scale (100x). Atlas: Color 92593593918943, Normal 101615463848562, Rough 97436003890832, Metal 125225057930271 (about 90% non-metal, so the paint does not go black underground). Clock glass 140345152778867.
- F5 `Transformer` x2 (`Level5.Machinery.Electrical`) swapped: `TransformerPlinth` at the old pivot, `TransformerTank` at plinth + 0.4 up (18.9k tris, 1962 oil-filled 500 kVA type: radiator banks, conservator, three porcelain HV bushings, LV cable box, breather jar, dial, rating plate). The 47 old meshes and `RV_Detail` parts are removed. Ryan's three `HVCable` parts stay, and their bottoms land on the new bushing tops (7.455 vs 7.45 studs above the plinth). The tall `Collision` box now fits the tank (9.3 x 6 x 7.5; old values in `R50SizeFrom`/`R50MovedFrom`). Backups `ServerStorage.BackupR50.F5Transformer_x-8` / `_x24` (`BackupOf`).
- Checked by reading the mesh vertices: bushing tops at x -2/0/2, z -1.2; the cable box is the front-most low geometry (local -Z, facing the distribution cubicles), and the breather jar sits on the viewer's right. PropCheck on Level5: the only new item is a bounding-box contact with the ceiling-level bake mesh `Bake_P6_PropColl_0`; no original part lies inside the tank.
- NOT seen yet: no screenshot (the viewport was not rendering, and the computer-use card timed out). Colour, the rating plate and how the tank reads in torchlight still need a look.
- F3 slave clock: a ready-scaled template in `ServerStorage.R50_Kits.RetroSlaveClock` (clock, three hands, glass with an alpha-transparency SurfaceAppearance). Ryan's F3 anomaly clocks are unchanged: they are part of his "Two Shifts" system (`F3Anomalies`, `F3Beats.Clocks` sets the hands). Swapping them is the owner's call.
- Not rebuilt: F4 `MainControlDesk` gauges (the model holds `BW28_MainControlDesk__*` meshes, so it is off-limits like `UploadTerminal`); owner call.
