# R51: models and lighting to the reference bar (started 2026-12-15)

Owner order (2026-12-15): every model in the game must reach the quality of the 7 reference shots (vault `Attachments/QualityBar_2026-12-15/`), lighting must get much better with real shadows and light while running smoothly on every device, and no prop may collide, float or sit in the wrong place. Floor 2 first, then every other floor.

## Why ours look soft today
- About 190 props in Floor 2 Room 1 share three 2048 atlases (128 props on one), so a cabinet gets about 45 px per stud against 128 for the walls beside it. That is the fuzz on every edge, not the screenshots. (Roblox renders maps up to 4096 since Jan 2026; see `tasks/research/R51_props.md`.)
- Props are low on geometry detail at hand distance (hard hat, jacket, clipboard, kettle).
- Lighting is flat in places and too dark in others (one tube per room, black shadows under shelves).

## The bar, in numbers (to confirm against the research reports)
| Item | Target |
|---|---|
| Hand-scale and hero props (phone, lamp, kettle, hat, tools, valves) | own 1024 set or a small shared set; about 256+ px per stud after Roblox's 1024 cap |
| Furniture and machines (console, cabinet, bench, pumps) | 1024 set per prop or per 2-4 props; about 128+ px per stud |
| Walls, floors, ceilings | tiling MaterialVariants or trim sheets at 1024, studs per tile chosen so a brick or tile shows 64+ px |
| Geometry | real-world sizes; every visible hard edge bevelled; weighted normals; round parts 24-48 sides at hand distance; no faceted silhouettes |
| Materials | Color, Normal, Roughness, Metalness per set; baked AO and edge wear from curvature; grime where water and hands go; roughness varies |
| Placement | PropCheck clean (no float, sink or overlap), props rest on real contact points |
| Lighting | a recipe per room (practicals plus bounce fill), a shadow-light budget per room, device tiers that keep phones smooth |
| Review | Play-lighting captures set next to the reference shots; blind critic (Astra with the images) until nothing major; owner review |

## Steps
0. **Research and tooling (now)**
   - Research reports: prop pipeline and limits (`R51_research_props.md`), lighting and device performance (`R51_research_lighting.md`), in the shared notes folder.
   - HQ Blender pipeline in repo `art/hq/`: per-prop or small-group texture sets, bevel plus weighted normals, AO/curvature/grime bakes, FBX export in Roblox scale, turntable review renders.
   - PropCheck for every floor (today it only understands Floor 2's folders), with a fix list.
   - A comparison sheet: our Play capture beside the matching reference shot.
1. **Floor 2 Room 1 to the bar**: remake its props in order of screen time (console, chair, desk lamp, phone, filing cabinet, kettle set, hard hat, jacket, clipboard, bench, intercom post, extinguisher, notice board, plaque, photos, pipes, light fittings); room lighting recipe; critic; owner review.
2. **Lighting quality tiers**: one shared client utility (growing out of `MobilePerf`) that sets shadows, light counts, effects and particles per device tier; measured in Studio's device emulator with the MicroProfiler.
3. **Floor 2 Rooms 2-5** built at the bar from `tasks/Floor2_build_sheet.md`, one room at a time with screenshots, critic and owner review.
4. **Swap Floor 2** in for the R49 version (old one backed up).
5. **Collision and placement sweep** of every floor with the new PropCheck; fix everything it finds.
6. **Roll the bar out** to Floor 3, Floor 4, Floor 5, the yard and the Lobby, hero props first by player screen time. `BW28_*` stays untouched; Ryan's clocks, wires and LeverPanel only with the owner's OK.
7. **Floor 1 and the ending** built at the bar.
8. **Animation pass** (research first: what makes Roblox animation feel good), then Marty, Hale, hands and job actions.

## Who does what
- Claude (this session): Studio work, integration, lighting, captures, critics, notes.
- Codex `gpt-6.3-astra`: Blender generator and bake maths, PropCheck for all floors, Luau for the lighting tiers, code reviews, image critiques. Always in a `codex/<topic>` worktree or read-only, reviewed before merge.
- Side sessions: one per prop batch once the pipeline is proven on Room 1 (Blender only, no Studio writes).

## Status
- 2026-12-15: plan written; references saved; research started; cause of the soft look found (shared atlases).
- 2026-12-15 later: lighting research in `tasks/research/R51_lighting.md`, Astra's Room 1 critique in `tasks/research/R51_room1_critique_astra.md` (overall C+; console B-; chair, jacket, hard hat, printed legends and doors are rebuilds; it says fix lighting and materials before more polygons). Room 1 lights cut from 25 shadowed to 6 (no shadowed PointLights, one shadowed SpotLight per two battens, hero lights tagged `BWHeroShadow`); the shelf shadow blob is gone and the corridor's left wall reads. Control door closed, odd floor tiles toned in, tile curls to backup. Game saved v1587.

- 2026-12-15 evening: PropCheck runs on every floor (Astra, merged; Studio copy `ServerStorage.ArtTools.F2Tools.PropCheck`, R50 copy kept). First sweep, before any triage: Floor 2 Room 1 clean (1 intended hanger-into-ceiling); Elevator FLOATING 3 / SUNK 4 / OVERLAP 4, all intended contacts (shoes on rails, stiles on cabin walls, rope through the shaft cap); Level5 4 / 26 / 44; Level4 5 / 162 / 33; Level3 17 / 236 / 377; SurfaceYard 32 / 271 / 182. Many Level5 hits are pipes meeting their own tees, flanges and clevis straps (intended); real candidates seen so far: the ReplacementLink sunk into the PumpWorkshop bench top, the return-gate HeaderStripe 0.7 into the wall. Triage per floor is step 5, after each floor's claim check. Dado chips toned down (BW2_GreenEnamel map 119807289320591), coat-hook corner fill light added. Game saved v1589.
- 2026-12-15 night: animation research in `tasks/research/R51_animation.md` (all motion is Luau today; Animation Graphs are live; job objects, Marty's calm idles and crewmate bodies are the weak spots; order of work in its section 3). Fixed now: the Floor 3 mimic neck turn and Floor 4 held pose only worked with Motor6D joints; both now also take AnimationConstraint joints (Roblox moves R15 avatars to them, date [UNCONFIRMED] Feb 2027). Studio scripts updated with git hash checks; not playtested. Owner questions for the animation pass: job feedback without hands or with dark gloves; may new Animation assets be published to the group; keep or trim the 12.8 s Level 1 Reveal cut. Codex usage ran out at ~19:08 (resets 23:35); the lighting tiers and HQ props are being finished by Claude subagents.
- 2026-12-15 night: device lighting tiers live in Studio (commit d157929, `Controllers.LightingTiersController`; `MobilePerf` now owns particle rates). Playtested: tier forcing works (Studio `BWForceTier`); particles x1 / x.5 / x.25 (Floor 5: 186 / 93 / 46.5); bloom off on T3; PC keeps the 6 nearest lamp shadows (old budget); phones fall back to the old big-lamp rule on floors with no `BWHeroShadow` lamps (seen on Floor 4: 1 shadow under a range-22 lamp). Console: Studio-only warnings list shadowed PointLights to convert (elevator emergency lamps, 5 yard tube lamps, F4 lantern, F4 emergency lamp). Not tested on a real phone. Other players' flashlights no longer cast shadows (spec).
- 2026-12-15 night: HQ pipeline merged (58f6181, `art/hq`: per-prop 1024 sets baked at 2048, weighted normals verified through FBX, `verify.py`). Room 1 props HardHat (B-), WorkJacket (B-), Clipboard (B+), Kettle (B+), WallPhone (B+) built at 335-507 px/stud visible (old atlas ~45); outputs in `Downloads/BlackWaterModels/BW2/room1_hq`. A subagent is importing them into Studio (backups to `ServerStorage.BackupR51`, PropCheck, game-lighting captures). Next props by the critique: console legends and meter faces, chair, desk lamp, mug, logbook, then the landing set.
- 2026-12-15 night: the five HQ props are in Room 1 (Studio v1596; kit `ServerStorage.R51_Kits.L2H_Kit`, placed in `06_Props.Arrival.ControlRoomSet.HQ_Props_R51`, old ones in `ServerStorage.BackupR51`; captures in `Downloads/BlackWaterModels/BW2/room1_hq/shots_r51`). PropCheck clean for them (2 uncertain box overlaps checked: hook inside the hat, tin 0.05 from the kettle). Kettle scaled .95 to fit the 0.9-stud shelf; tea tin moved behind the spout (`R51MovedFrom`). Open: jacket colour map too dark (near black in game light), wall phone low contrast on cream tiles. Batch 2 started in worktree `../bw-hq-batch2` (chair, desk lamp, mug, logbook, shelf tins, lighter jacket).
- 2026-12-16 00:15: shadowed PointLights in the yard (11) and lift (2) set Shadows off (`R51ShadowsFrom`); one hero per room got a shadowed downward SpotLight (`R51HeroSpot`, Angle 120, 0.7x; PointLight kept at 0.45x as fill, `R51BrightnessFrom`): pump house, filtration hall, gatehouse, control booth console, lift front emergency lamp (named `EmergencySupply` so ElevatorService toggles it). Phone fallback is now decided at the camera: hero-only where a lit hero lamp reaches the camera, the old Range>18 rule elsewhere (before, any hero anywhere switched the fallback off for the whole run). Playtest (yard, forced tiers): gatehouse T2 1 hero / T1 6; approach outdoors T2 2 street lamps; pump house T2 1 hero; console clean. Floor lamps (L3 wall lamps, L4 lantern, Ryan's MartyF4 emergency lamps) stay PointLights under the tier budget. Not checked visually: the Studio window was hidden and computer use is not granted this session.
- 2026-12-16: batch 2 HQ props resumed after the usage reset; Astra (gpt-6.3-astra, xhigh) is rebuilding the console and mimic board in `../bw-codex-console` (branch `codex/hq-console`).
- 2026-12-16 05:30: console and mimic board kit merged (a992ad1, `art/hq/kits/f2_room1_console_hq.py`, Astra). 15 meshes, 29.1k tris, verify passed; meter faces 629 px/stud, deck 223, ledge 266, mimic 255. Needles have their origin on the spindle (Roblox axis (0, .8846, -.4664), angle = 50 - 10*reading deg); MeterCovers need Transparency .91, CastShadow off. Outputs in `Downloads/BlackWaterModels/BW2/room1_console`. Waiting on Studio (MCP disconnected) to import.
- 2026-12-16: batch 2 kit merged (341f845, `art/hq/kits/f2_room1_hq_b.py`): OperatorChair B+, DeskLamp A- (+ `_Bulb`), OperatorMug A-, ShiftLogbook A, Pencil A-, ShelfMug A-, BiscuitTin B+, TeaCaddy B+ (MAYFIELD tea; old kit B said instant coffee), TeaTin A-, WorkJacket colour lifted to median (74,79,91). verify passed. Outputs `Downloads/BlackWaterModels/BW2/room1_hq_b`. Open: lamp flex ends in a disc (route to console back or hide), pencil map mostly empty. Waiting on Studio to import.
