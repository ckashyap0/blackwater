# R65: outdoor yard to the level of Floors 5 and 4

Owner: session yard. Order and split: `R65_drive_loading_yard.md`. Nothing built, nothing changed in Studio.

## Counted 24 December, Edit mode, read only
Tools: `tools/studio/r65/yard_count.luau` (every group), `yard_near.luau` (plain parts within 90 studs of the walked line, and every colour map). Distances are from the drive and walk line, except the first table row (from Marty's three spots).

| Plain blocks | Where | What it needs |
|---|---|---|
| 20_Horizon 851, 21_Borderlands about 1268 (788 are Topography), 11 Pylons 244 | nearly all 190 studs or more from the player | a clean outline only, no detail, no maps of their own |
| 14 Gate 82 + hinges | 0 to 12 studs, everyone stops here | real models: signal lamps, piers, hinges, track |
| 17 PerimeterWall 230 | 8 studs at the gate | wire arms and plinths |
| 17 SafetySignage 139 | 25 studs | bent plate signs on real posts |
| 17 AerationBasins hut 27 | 13 to 28 studs, beside the walk | a small brick building |
| 16 Hedges 18, Verges 3, 11 Scrub, Rocks | 8 to 30 studs, along the drive | plants and ground edge |
| 01 and 18 ground slabs, road lines | under the player's feet | edges, joints, drains |
| 02 Entrance 39, tower front, cladding | straight ahead for the whole walk | owner to be settled with the lead: outside faces of 02, 03, 04, 05, 15 |

**Textures:** 110 different colour maps outdoors (with the characters). The 2048 sets in the yard kits: about 29. Nine separate number plate pictures (512).

## Next
1. In the Studio line. Play, then `play_cam.luau` and `play_shots.py tools/studio/r65/shots_walk.json <out>` (24 spots at eye height), then the same eye test on Floors 5 and 4.
2. List in order of what the player sees longest, batches of at most 8, with triangle limits. Three worst pictures to the lead. No building before the lead's go.

## Settled with the lead, 24 December
- **Mine:** the area in the table, plus outer walls, roofs, facades, entrances, door frames and doors of 02, 03, 04, 05, 15 and the gatehouse. "inside" has everything behind the door. Far scenery keeps its shapes: only name what looks wrong from the path.
- **Ground slabs:** hide what lies under a new slab, or leave at least .05 studs. `arrival` hides the old overlays under the lift hall slabs (the "black shades", `R65_arrival.md`).
- **Checked with `slab_gap.luau` (read only):** no other yard ground part with overlays lies under a slab. Too close, but without overlays, to lift in my first Studio change: `WalkLine` .007 above the hall slabs, `Line_Long` on ServiceRoad .025, `Patch_A` and `Patch_B` .029 (15 places). They may flicker from afar [UNCLEAR], look at them in Play.
- **Pictures:** `look.py` with `shots_walk`, `shots_facade`, `shots_f5`, `shots_f4`, by lamp and by torch. Copies for "inside" as floor5_*.jpg and floor4_*.jpg.

## Paused 24 December, 9:10 PM: usage 77% (limit 75%). No playtest run, nothing changed in Studio, nothing built
My turn came at 9:08 PM and went back unused, `drive` was next. On the resume list, reset 12:20 AM. **When woken:**
1. `git pull`, read this file, the shared `style_floors_5_4.md` and `R65_arrival.md`. Usage check.
2. `python C:/Users/chinm/blackwater/tools/studio/turn.py wait yard "R65: look, pictures only, 25 min" 150` in the background. "inside" waits for the Floor 5 and 4 pictures.
3. In my turn: start Play, wait for the arrival to end, then `python tools/studio/r65/look.py shots tools/studio/r65/shots_walk.json tasks/R65_yard/walk`, the same with `--torch`, then `shots_facade.json`. `look.py` has not run yet: check the first picture (character, torch, `EHFlashlightAllowed`) before the rest.
4. Floor 5: `tools/studio/r61/transfer5.luau` on the Client (chat command), `shots_f5.json`, then `look.py props Level5 <out> BW5_PumpSkid,BW5_LockerBank,BW5_MotorStand,BW5_SteelDesk,BW5_GasCylinders@3`. Floor 4: `transfer4.luau`, `shots_f4.json`, `look.py props Level4 <out> F4DrumRack@3,F4DrumRack@8,F4CableDrum@3,F4CableDrum@8,F4IBC@3,F4IBC@8,F4PartsShelf@3,F4PartsShelf@8,F4Workbench2@3,F4Workbench2@8,F4Lockout@3,F4Lockout@8`. Each also with `--torch`.
5. Stop Play, set the Edit camera to Fixed, release. Copy to the shared notes folder as floor5_*.jpg and floor4_*.jpg, tell "inside" (local_3446477f-c241-4a72-9591-6e796697eb3c).
6. List with batches of at most 8, triangle limits, three worst pictures to the lead. Texture plan to propose: one shared set per batch, no part of it used twice on one model, own sets only for what a player handles or reads. Agree the download size with motion (`R65_loading_fps.md`).

## Paused 25 December, 2:16 AM (usage 85%, reset 5:20 AM)
- The Studio turn came at 2:14 AM and went back unused: nothing started, changed or saved. No pictures yet.
- Next: read the end of `R65_drive_loading_yard.md` (line: motion, arrival, drive, yard, inside), then `turn.py wait yard`. In the turn: Floors 5 and 4 first ("inside" waits for them), then walk and facades, graphics level noted. `tools/studio/r65/look.py` has never run: check its first picture before the rest.
- Head house front: pictures only of the state after arrival's lamp change.
- Without Studio: grey shapes of GateHingeSet, GateTrack, GateSignBoard, GateReader in `art/hq/kits/yard_gate.py`. No Blender while motion measures, no paint before the lead's go.
