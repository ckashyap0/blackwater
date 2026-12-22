# R53 | Floor 3 model review | 2026-12-20

Owner priority change, 2026-12-20 (R53). Work on Floors 5, 4 and 3 before returning to Floor 2. Start now with Floor 3 (Chemical Plant), auditing existing models against the R51 reference standard and building replacements. No fixed order yet between 5 and 4. Preserve gameplay anchors, working meshes and other contributors' work.

Floor 2 is paused. Keep Level2 active and Level2_R50 separate. Rooms 1-3 are furnished in the rebuild. Resume at Room 4 Pump Hall kit review on codex/hq-room4 (6d40a6a). Keep TempDoorBlock until the landing is built. See tasks/R51_room2_handoff.md.

Floor 3 baseline at Game v1687: MartysRadio, clocks, eyewash stations and extinguisher mounts still have visible primitive assemblies. Ext2 tank meshes already have SurfaceAppearance. No model swaps made at the time of this note.

## R53 playtest and save | 2026-12-21

**Game saved to Roblox as Team Create v1702.** Studio's open session still reported its opening version v1687. The save receipt confirmed v1702. No publishing or Lobby edits. Resume at the remaining Floor 3 rooms before authoring more of the existing kits. See `tasks/R53_floor3_assets.json` for the group IDs, mesh IDs, template dimensions, pivots and installed counts.

- Studio Play loaded all 655 instances. The radio dial and extinguisher labels face the player. The torch rests on its ring and grip. The desaturated beam picks out the joints and worn edges. The Lab station and some vents are very dark outside the beam. No change to runtime lighting. The inspection camera used both 70° views and narrower close-ups.
- Verified the four clock rigs at the 7:40 stop and in reverse via the existing Studio debug phases. The hour and minute pivots stayed within 0.00003 studs of their hubs. Both ends of all six vent routes moved, stayed welded and settled with collision and queries off when the server drop routine ran. This checks the falling covers. A full player crawl and low-end device test are still pending.
- Resolved duct bands cutting through all three grilles by centring them in the next clear bay. Reduced the opacity of the retained torch lens. The saved editor uses bright lighting again. The originals are in `ServerStorage.R53_PreSwap` and templates in `ServerStorage.R53_Kits`.

### Installed geometry

The 43 approved group uploads comprise 7 FBX models and 36 images. Each instance is a locally sized MeshPart clone with its own SurfaceAppearance, using shared IDs. No auto-updating packages. Reuse the [asset register](R53_floor3_assets.json). The revision 02 exports for the Studio upload were built directly in `Downloads/BlackWaterModels/BW3/R53_Revision02`.

The installed batch covers 4 clocks (16 pieces), radio and aerial, torch, 32 lower cradles, two sets of drench and eyewash hardware (4 pieces), 12 covers, 3 ceiling grilles, 253 through flanges, 166 split hangers and 166 ceiling plates. The seven existing Ext2 meshes per unit remain. The other pipe ends, rectangular duct trim and gameplay anchors remain in place. Visible parts dropped from 7,151 to 6,669. At full resolution these instances represent 615,784 triangles across 15 unique meshes. Draw cost is still unmeasured. RenderFidelity is Automatic. Profile the pipe-heavy hall on a lower-end device.

Use `R53_Parent` on each backup root to locate its original parent. Restore only the affected original assembly if needed. Do not overwrite unrelated changes. The inventory and mesh CSVs below describe the pre-swap baseline.

## What was already in Studio

The old "Floors 2 and 1 first" plan is paused. The Chemical Plant is a mix of generations. Keep the installed work until each new asset passes a side-by-side review in game light.

[Visible geometry inventory](R53_floor3_inventory.csv) covers all of Workspace.BlackwaterAuthoring.Level3 in Game, Edit mode, version 1687. It counts every BasePart with Transparency < 1, grouped by relative parent path. Duplicate paths aggregate repeated instances. Of 7,151 visible parts, 3,325 are MeshParts with a SurfaceAppearance child, 620 other MeshParts, 3,201 ordinary Parts without a SpecialMesh and 5 other pieces. MaterialVariantSubset overlaps the other counts. These are geometry counts, not quality scores. Cylinders and trim are included. Hidden prompts and collision parts are excluded.

[Mesh reuse list](R53_floor3_meshes.csv) groups 3,945 visible MeshParts by 664 distinct mesh IDs. None matched a MeshId currently in ServerStorage.R51_Kits. That comparison identifies asset reuse only. It cannot grade custom Floor 3 meshes. The tray assembly alone reuses three PBR meshes 116 times each. Inspect one installed instance of a repeated asset before scheduling a rebuild.

## Material revision 02

Use **art/hq/out/pass2/f3_*/** for the current eleven models. The original exports directly under art/hq/out are for comparison. Pair the updated FBX with its own maps because repacking changed UVs. Scale, triangle counts and mounting offsets match the original batch. See the installation and test record above.

All seven kits use art/hq/kits/works_finish.py via the assembler. Bake the assembled script in a new output directory using Blender 5.2 with factory settings. The optional `--cuda` switch uses a CUDA device in that process. Run art/hq/verify.py with `--norender` on each kit to check the FBX round trip. Keep both parts of the safety station in the export.

The torch and ceiling grille now use 2048-square maps. The pipe fittings share a 1024 set, and the cradle retains its own 1024 set. The other five sets use 2048. Gameplay distance was checked in Studio. Mobile profiling is still outstanding. The desk scene is for presentation only. The in-game clock hands must still rotate independently.

## First replacement kits (pre-installation notes)

Use art/hq/assemble.py and the normal art/hq/verify.py round trip. Build from art/hq/kits/f3_*.py. Place by the manifest datum and pivot offsets, never the import bounding centre alone. Treat outputs as candidates until fit, lighting and interaction checks pass.

| Kit | Existing geometry and fit checks |
| --- | --- |
| radio | 06_Props.MartysThings.MartysRadio.Visual_Nov30 has 45 visible Parts. Keep the Lamp, antenna binding, invisible anchors and prompt. Align case centre to Body. Check the knob and lamp clearances. |
| torch | 13 visible parts. Use the whole torch centre and keep Lens, light and triggers. Check its resting angle and contact. |
| clock | 17_Anomalies.B.Clocks has four clocks, 21 visible parts each. Keep Hub as datum, HandHour and HandMinute as independent moving groups. Coordinate with Ryan before touching his originals. Test the anomaly through a full cycle. |
| extinguisher | 32 units, 224 existing PBR meshes plus 192 primitive mount parts. Keep Ext2 including its built-in steel upper hardware. Test one lower cradle against the wall and hose first. Some original upper brackets face away from the wall. |
| eyewash | Dosing and Lab have 65 visible Parts each. Leave the supply above the connection, sign, drench zone and floor markings in place. Align at floor flange. Keep the separate F3EyewashWall mesh assets elsewhere. |
| pipe | Reuse flange, two-piece hanger and plate on compatible round pipes. Keep rods. 340 parts called Flange include rectangular duct trim. Filter by shape, pipe bore and dimensions before placing. |
| vent | Six routes with twelve access covers, plus ceiling grilles. Keep the route, collision, cover pivot, open state, prompts, sound and occlusion. Test both directions. |

## Outstanding floor review

- Entry, HallRack, HallFill2 and BigPlant have repeated overhead services. Review the large duct seams, elbow joints, cable trays, supports, flanges and wall collars together. Check render cost before multiplying fasteners throughout the hall.
- Chemicals.Bund contains eight curb/cap pieces. Spills has 18 puddles and stains. Inspect at grazing angles before deciding whether to replace. The chemical shelves and tanks elsewhere already include meshes.
- Review stairs, stair lamps, hazard stripes, skirting, tank edges, wayfinding, step gauges, PlantRemembers risers, vents, room shells and previously baked geometry in context. Check UV scale, seams and silhouettes on the installed mesh sets. Preserve intentional simple collision, gameplay surfaces and structural geometry.
- Follow the room sign-off and playtest requirements in AGENTS.md. No model swaps, script edits, publishing or playtests are implied by this inventory. Floor 2 Room 4 is still on hold.

