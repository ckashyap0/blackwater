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
