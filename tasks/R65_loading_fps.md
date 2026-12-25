# R65 loading and 60 fps (motion). Paused 24 December, 9:10 PM at 77% usage. Read only so far, nothing changed or saved

## Known
- **How the card comes up:** the yard stage in `AssetWarmupController` must finish (812 meshes, 128 texture packs) plus the lift (23 meshes, 27 packs). Then `EHWarmReady` is set. `ArrivalDrive` waits at most 3 s after the last line (or until 38 s after the start) and `LoadingScreen` shows the card after 1 s of that wait. How long the stage really takes is NOT measured yet.
- **Preload list against the place (Edit):** complete for the yard, lift, Floors 5 and 3 (1 colour map missing in the yard and on Floor 5). Floor 4: 7 meshes and 7 colour maps are not in the holders, so they load only when seen. Cure: `ServerStorage.ArtTools.WarmHolders.Build()` after the last model change.
- **Colour map sizes** (`tools/studio/r65/maps.luau`). MB = upper limit, all four maps at full size, 1 byte per pixel with mips. Not a measured memory or download figure.

| Area | 1024 px | 512 px | 256 px | MB | MB if halved while the biggest wearer keeps 60 px per stud |
|---|---|---|---|---|---|
| Yard | 72 | 35 | 1 | 407 | 278 |
| Lift | 9 | 10 | 1 | 64 | 50 |
| Floor 5 | 96 | 65 | 7 | 612 | 199 |
| Floor 4 | 113 | 67 | 39 | 711 | 376 |
| Floor 3 | 27 | 15 | 0 | 161 | 66 |

- The last column is too hopeful: a kit's one map is shared by several parts, so the true sharpness of each part is lower. Check every map with `art/hq/bar.py` before halving. Clear cases: Marty's eyes 1024 px on .4 studs (every floor), pencil, tea tin, mug and caddy 1024 px on .4 to .5 studs (Floor 5), extinguisher dial 512 px on .1 studs (Floor 3).
- **Parts:** yard 16,713 (8,565 cast shadows, 950 see-through, 191 lights), Floor 5 6,559, Floor 4 5,203, Floor 3 7,709.
- **Culling is off on every floor** until `InteractionController` line 30 is changed (R61). First gain for the frame rate. Ryan's agent has it.
- **Roblox's own guide** (18 December 2026): 60 fps is 16.67 ms per frame; its example budget for a baseline device is under 1,000 draw calls and 1,000,000 triangles. App Store: iOS and iPadOS 14 or later. Android minimum and memory need: not read from an official page.
- `[BWJoin]` and `[Warmup]` lines already exist: `[BWJoin] ready` prints in the published game too, so a real phone can report its loading time in the developer console.

## Found without Play, 25 December, 12:35 AM (read only)
- **The loading order does not fit the drive.** `WarmHolders` sorts by distance from the parked spot (`YardSpawnLocation1`), not by what the drive films. 522 of the yard's 800 meshes ever look bigger than .05 rad from the drive's camera places (walls ignored); they stand at place 402 of 812 on average, the last at 811. Only 271 meshes and 60 of 126 packs look bigger than .2 rad (`tools/studio/r65/drive_order.luau`, camera places are approximate). The lift's holders have no distance at all.
- **The start waits for everything.** `EHWarmReady` needs the whole yard AND the whole lift.
- **Same picture, several ids** (`tools/studio/r65/same_maps.luau`, colour maps compared by 16 x 16 fingerprint): 48 extra copies in the game, upper limit 168 MB. Yard 20 copies / 82 MB (a fifth of its 407), Floor 5 21 / 63, Floor 4 14 / 49, Floor 3 5 / 15. Examples: galvanised steel 6 ids, green and black paint 4 ids each, worn rust 4. Pointing all users at one id changes nothing you see, if the other three maps match too. Compared (`tools/studio/r65/same_sets.luau`): 44 whole sets are the same in all four maps and could go. CAREFUL: some were uploaded again on purpose because Roblox had not built the first pack (R55, blank white paint). Keep the id whose pack is built (`tools/studio/r55/pack_built.py`), never the other one.
- **Persistent:** the yard, lift, both shaft links and Floors 5, 4, 3. Only the yard and lift are in the world at the start, so floors nobody is near cost nothing then. 456 yard meshes, 1,258 on Floor 3 and 793 on Floor 5 (352 of them under 6 studs) use Precise, so they never get simpler with distance.

## Next, in this order
1. Studio turn. Check no Blender bake runs. Play, at once `python tools/studio/r65/runbig.py tools/studio/r65/load_watch.luau Client` (not run yet). Let the opening lines run without skipping. Read `ReplicatedStorage.BWLoadLog` and the `[Warmup]` console lines.
2. Download MB per place: `tools/studio/r65/cache.py` reads Roblox's cache on this PC. Its rows have a size and a last-used time, so sum the rows used in each stage's time window. It does not match asset ids (tried).
3. Transfer to Floors 5, 4, 3: same log, list what is not there when the doors open. A slow network can only be calculated (MB divided by speed); a truly cold cache means moving 3 GB of Roblox cache away, ask first.
4. Frame rate per area at `BWForceTier` 1, 2, 3 (`tools/studio/r61/f3_read.luau`, `f4_read`, `f5_read`, `yard_read`), once as it is and once with the Highlight taken out. Never during a bake.
5. One page to the lead: tables, plan with the largest gains first, and what only a real phone can prove.
