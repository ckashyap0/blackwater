# R65 loading and 60 fps (motion). Measured 25 December, 1:35 to 2:15 AM. Nothing changed or saved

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

## Measured in Play, 25 December (this PC, Studio, graphics mode Automatic, no bake during frame times)
Studio caps at 60 fps. "Without" = the FocusEdge `Highlight` taken out of Workspace for the test only. PC tier. Draw calls = scene only, shadows are extra.

| Area | Worst spot | fps now | fps without | draw calls now | without |
|---|---|---|---|---|---|
| Drive | rows of lamps, end of the drive | 31 to 45 | 51 to 56 | 2,840 to 4,135 | 831 to 939 |
| Yard | lift landing | 41 | 54 | 1,825 | 481 |
| Floor 5 | hose link | 50 | 60 | 2,320 | 173 |
| Floor 4 | core, hall B | 38 | 53 to 56 | 1,090 / 1,530 | 157 / 173 |
| Floor 3 | landing | 49 | 56 | 884 | 378 |

- All other spots: Floor 5 60, yard 58 to 60, Floor 4 52 to 59, Floor 3 54 to 60 fps without the Highlight.
- **What is left after that:** shadows. Lift landing 5.6 M shadow triangles, end of the drive 4.6 M, dosing room 2.4 M, Floor 3 landing 1.6 M. The drive also has 3.3 M seen triangles in its last view. Roblox's example budget is 1 M in all.
- **The phone tier saves very little.** Floor 5 at tiers 1, 2 and 3 has the same draw calls and triangles and the same fps. On Floor 4 tier 2 only lowers shadows (Hall B .92 M to .58 M). A tier leaves models, textures and see-through parts alone. This is the light tier forced on this PC, NOT a phone.
- **Floor 4 stutters:** 1 % of frames take 35 to 50 ms at the landing, breakers, hall B and monitoring, with and without the Highlight. Cause not found.
- Frames of 50 to 85 ms while the opening lines run and in the drive, mostly gone in the one run without the Highlight. One run each.
- Lamp test at levels 14 and up (black areas) NOT done: the mode stood on Automatic.

### Loading
- Start of the script to `ready`: 9.9 s (a bake ran) and 12.1 s (no bake) for the yard stage, on this PC with the files already stored here. The drive starts 26 to 36 s after the start, so the card does not show here.
- **About 110 MB in 1,192 files** were read from Roblox's store on this PC in the first 26 s. Rough: files Studio already held in memory are missing, a few may belong to Studio. Worked out for a first visit: 90 s at 10 Mbit/s, 18 s at 50 Mbit/s. The opening gives about 26 to 36 s. So a slow phone must see the card, whatever the order is, unless the start needs less.
- **Studio cannot show which texture sets are missing.** `GetAssetFetchStatus` says None for sets the edit view already holds (lift 27 of 27, while its walls are textured on screen). `[Warmup] ... surfaces` counts in Studio are therefore no proof either way. So: late arrivals per floor are NOT measured. That needs the published game on a fresh device.
- Floors 5 and 4 reported ready 2.4 and 2.6 s after arrival, 0 still loading (stored files).
- 4 yard files and 8 to 14 files of Floors 5 and 4 fail in the preload; ids not looked up yet.

## Plan, largest gain first
1. **Highlight out of Workspace** (`InteractionController` line 30, Ryan's agent). One line, no change in look. Nothing else comes close.
2. **Start only waits for what the drive shows.** Sort the yard list by size on the drive's camera path (271 meshes and 60 packs are large there, of 812 and 126), set ready on those, load the rest during the drive. `AssetWarmupController`: draft on a branch, waits for Ryan's agent.
3. **Fewer shadow casters** in the yard and at the end of the drive, then dosing room and Floor 3 landing. 8,565 yard parts cast shadows; start with small and hidden ones. Pictures before and after go to the lead first.
4. **Drive's last view:** 3.3 M triangles. Find the heaviest meshes, Precise to Automatic for the small ones (456 in the yard).
5. **44 doubled texture sets** to one id each, the one whose pack is built. Up to about 160 MB of texture memory.
6. **A real phone tier:** at tiers 2 and 3 hide small dressing far away and use fewer shadows. `LightingTiersController` is Ryan's agent's.
7. **Floor 4:** rebuild the preload list (7 meshes, 7 maps missing), find the 50 ms stutter.
8. **Oversized textures** on tiny things, each checked with `art/hq/bar.py`.

**Any device, honestly:** Roblox runs on iOS and iPadOS 14 or later; the Android minimum is not from an official page. 60 fps on this PC is within reach with 1, 3 and 4. For old phones nothing here proves 60. Only a real phone in the published game shows loading time (`[BWJoin] ready` in the developer console), late surfaces, memory limits and heat.

Tools: `tools/studio/r65/frames.py <f3|f4|f5|yard> <seconds> <1,1nohl,2,...>`, `tools/studio/r65/drive_frames.luau`.

## After the lead's go (25 December, from 5:20 AM). Nothing changed in Studio so far
**Point 2, start waits only for the drive: draft on branch `claude/r65-loading`, not in Studio.**
- Order: big meshes and surfaces of the drive, then the rest of the yard, then the lift, then Floor 5. "Ready" is set after the first group. If the copies carry no size (attribute `S`), all works as before.
- Tried with the real script text against a MODELLED line (`tools/studio/r65/warm_sim.py` on the branch; file sizes are a guess). Not in Play, not on a phone:

| Modelled line | Old: ready after | New: ready after |
|---|---|---|
| 50 Mbit/s | 18 s | about 8 s |
| 10 Mbit/s | not in time (gives up at 40 s) | 28 s, inside the opening of 26 to 36 s |
| 3 Mbit/s | not in time | not in time, the card stays the safety net |

- Limit changed from the .2 rad in the plan to .4 rad (193 meshes, 48 surface packs): with .2 the 10 Mbit/s line was not ready in time either. Things between .2 and .4 load during the drive and can appear late on a slow line.
- To install after a yes: the script, then `tools/studio/r65/drive_size.luau` with STAMP=true. Stamp again after every `WarmHolders.Build()`.

**Points 3 and 4, shadows and the last view: list ready, waits for the Studio turn.**
- 8,565 yard parts cast. List of 2952 to switch off: `tasks/R65_shadow_list.txt`, tool `tools/studio/r65/shadow_off.luau` (list, off, undo by attribute `R65ShadowWas`). The crew car, people, Hale's counter and the lift hall's notices keep their shadows.
- 2700 of them are out of reach of every shadow lamp, so they may bring little. The gain should come from the 113 huge backdrop and buried meshes: their boxes span the whole site, so many lamps count them (about a quarter of the shadow triangles, `tools/studio/r65/shadow_weight.luau`, an upper limit from Edit).
- Also heavy: 18 hedges of 11,500 triangles each (1.9 M over all lamps) and 538 railing bays (1.3 M). Their shadows can be seen, so they stay until pictures show otherwise.
- Precise to Automatic: 65 of 473 meshes qualify (`tasks/R65_precise_list.txt`, tool `precise_list.luau`, undo by `R65PreciseWas`), nearly all bollards. 394 are 6 studs or more, 9 belong to the crew car, 5 are seen close. Expect almost no gain.

**Point 5, doubled textures: done as a list.** `tasks/R65_texture_doubles.md`: 27 groups, 44 sets can go, every keeper has a built pack. The change waits for yard batch 1.

**Point 6, phone tier: proposal only, `LightingTiersController` is Ryan's agent's.** Today tiers 2 and 3 change lamps and shadows, nothing else.
1. Tier 3: no lamp shadows in the yard except the car's headlamps and the nearest lamp. Tier 2: the nearest three.
2. Tiers 2 and 3: small dressing (under 2 studs, no job, no collision) hidden beyond 60 studs, in cells of 32 studs, checked four times a second.
3. Not to touch: job targets, hiding places, Marty, signs, anything that collides.
Its gain is not known. It needs a real phone before and after.

## Next
1. Studio turn (motion is in line): the six worst spots before, `shadow_off.luau` off, the same spots after, pictures to the lead, undo if the lead says no. Save only after the lead's yes.
2. After an owner's yes: Highlight line and the point 2 draft, then `frames.py` on every floor.
3. Same Studio turn, after the shadow test (lead, new order): the yard's doubled textures. `pack_built.py`, then `tools/studio/r65/tex_swap.py swap` (undo: `undo`, old ids in `R65TexWas`, old surfaces in `BackupR65.YardTexDoubles`), then `WarmHolders.Build()`, else the old pictures are still loaded in advance. Look at every changed surface in Play at level 10 and 21. No save before the lead's yes.
   - Yard holds 18 copies too many that can go (all four maps equal at 64 x 64). Two more are worn as shared materials (WoodWorn, PaintRed): left. Three swaps would save the yard nothing: left.
4. Floors 5, 4 and 3: doubled textures later, one floor at a time.

## Studio turn, 25 December, from 06:44 AM (saved as v2013, see the end)
**Shadows of the 252 parts off (tested on the player's screen only, not in the place).** Calm reading at level 21 (`shadow_pass.py`), with / without / with again:

| Spot | Shadow triangles (M) | ms per frame |
|---|---|---|
| Lift landing | 4.06 / 3.49 / 4.06 | 25.2 / 25.5 / 25.8 |
| Lift front | 3.30 / 3.06 / 3.29 | 21.3 / 21.4 / 21.2 |
| Gate plaza | 4.01 / 3.71 / 3.97 | 24.1 / 23.6 / 23.4 |
| Middle | 3.44 / 3.09 / 3.41 | 23.3 / 22.6 / 23.0 |
| End of drive | 5.24 / 4.75 / 5.22 | 26.4 / 26.0 / 26.1 |
| Site fence from the road | 3.54 / 3.24 / 3.69 | 25.1 / 24.1 / 26.1 |

- 7 to 14% fewer shadow triangles. Time per frame: no gain that stands clear of the noise (spots differ by up to 1 ms between the two "with" runs). It does not bring 60 fps.
- The 2,380 "nolamp" parts alone: 2 to 5% fewer shadow triangles, no clear gain in time. Leave them.
- The first test (`shadow_ab.py`) read each state right after switching; its numbers rise with every switch, so do not use them. No calm reading was made at level 10.
- Pictures: `r65_pictures/shadow_level21.jpg`, `shadow_level10.jpg`. No difference seen, site fence included. Two pairs are spoiled by lightning (end of drive at 21, middle at 10); each spot has a clean pair at the other level.

**Yard's doubled textures: swapped, saved in v2013.** 66 parts, 18 texture sets fewer in the yard, every new surface has a built pack. 57 surfaces photographed before and after at levels 21 and 10 (`yard_textures_level21.jpg`, `yard_textures_level10.jpg`): no white surface, no change that comes from the swap. Undo: `tex_swap.py undo` (used once, 66 of 66 back).
- The larger numbers in the sheets are lightning, rain, Hale moving, and the pump railing (next point).
- In two runs the screen went black at level 10. My test character had fallen through the ground (y -502). With it held still: 3 minutes bright, with and without the swap (`light_probe.py`). That the fall was the cause is likely, not proven.

**New fault found: 25 parts carry TWO paints** (list: `R65_two_paints.txt`, tool `two_paints.luau`). Which one shows changes from playtest to playtest: the yard's pump railing was yellow in some runs and white in others, also with the swap undone (`r65_pictures/two_paints_railing.jpg`). 24 of the 25 have two different paints, the gatehouse phone has the same one twice. They sit on Floor 4 (6 wall telephones), Floor 5 (13), the lift doors (2) and the yard (4). Only the railing was seen changing. Fix: keep the right paint, remove the other, after a look at each kind. Not done.

**Graphics mode** is Automatic again (all three values read in Edit). The way: `graphics_auto.py` on arrival's branch.

### Saved: Game v2013, 25 December, about 8 AM (not published)
The lead said yes to all three. Undo for each:
- 66 yard surfaces on shared textures: `python tools/studio/r65/tex_swap.py undo`.
- 252 shadows off: `shadow_off.luau` with MODE 'undo' (attribute `R65ShadowWas`).
- Six parts with two paints now have one: `one_paint.luau` with MODE 'undo'. The other paint is in `ServerStorage.BackupR65.TwoPaints`. Kept: the yellow railing; the painted lift door trims (the second paint was empty); one of two equal paints on the monitor back and the gatehouse phone; on `Kiosk_Metal` the steel the yard already uses (both look the same there). Undo this one BEFORE `tex_swap.py undo`.

Pictures: `r65_pictures/two_paints_each_alone.jpg`, and after the fix two fresh starts side by side in `two_paints_fixed_two_starts.jpg`. Railing, kiosk, monitor and phone match. The door copies are lit warm in one start and blue in the other. That is the light over the whole leaf, both leaves are alike, and each part has one paint in the data. Why the light differs was not found (Automatic graphics level is my guess). The pictures were taken before the save, from the same open place.

Next (point 1 is closed, see below): 1. Floor 5, 13 parts (`Term4_Keys` 8, `WallUnit_Body` 2, `ToolBoard_Steel` 2, `MopSink_Hose` 1), one picture per kind with each paint alone (`paint_pick.py`, add the parts), then `one_paint.luau`. 2. Doubled textures on floors 5, 4, 3, one at a time. 3. `WarmHolders.Build` only with the start draft, after Ryan's agent's finish note. Until then the swap saves no download at the start. 4. The Highlight line waits for an owner.

## 25 December, 10:45 AM: Floor 5's double paints need no fix, and a new saving (read only, nothing changed in Studio)
- **All 19 parts left with two paints are invisible** (13 on Floor 5, the 6 telephones on Floor 4): old models kept hidden behind their newer replacement (marks `F5C_OldT` or `ShopAlpha`). No player sees either paint, and no live game script reads those marks. Closed: no pictures, no change. The yard and lift parts fixed in v2013 are not of this kind; the railing's change was seen in Play.
- **Hidden old models are still loaded in advance.** `WarmHolders.Build` copies them as visible parts into the list each player loads. Counted with a dry run of the live tool, with and without them:

| Floor | Meshes | Texture packs |
|---|---|---|
| Floor 5 | 658 -> 527 | 200 -> 175 |
| Floor 4 | 614 -> 520 | 276 -> 254 |
| Yard, lift, Floors 3 and 2 | same | same |

  Draft on branch `claude/r65-loading` (`WarmHolders.luau`, based on the live version: git main's copy is OLDER, do not push that one). Goes in with the start draft after Ryan's agent's finish note, then one `Build()`. Megabytes not measured. Not known: whether Roblox still fetches a hidden part's mesh by itself once the floor stands there.
- **Doubled textures, Floor 5:** `tex_swap.py list Level5` (the tool takes a floor now and leaves hidden old models out). 33 parts, all pictures equal to the pixel at 64 x 64: the floor holds 28 copies, 25 after the swap. Sets worn as materials stay. Five old sets leave this floor; they leave the game's download only when Floor 4 and the others are swapped too. Waits for the lead's go: `swap Level5`, look at the 33 parts in Play, save.

## 25 December, 11:25 AM: doubled textures on Floor 5, NOT swapped (nothing changed or saved)
- The list above said 33 parts. 22 of them are invisible too, without the marks the tool looks for. Only 11 are visible (`JanitorDoor` metal, wheels, a lever, gauges, ledger shelf). Swapping them saves this floor one texture set (`85535196465164` and `77290745841358` become one; the ledger shelf's set has no twin among visible parts). Not worth a round of two playtests and a save; advice to the lead: drop it, or take it along when Floors 5 and 4 get other art work. The same holds for the yard-style count of Floor 4: nearly all of its copies sit on hidden parts (0 visible parts wear a "goes" set of groups 4.1, 10.1, 20.1).
- `tex_swap.py list` therefore counts too many on Floors 5 and 4. Count visible parts first.
- One playtest ran for pictures; they came out black because the skip to Floor 5 (`go_floor5.luau`) ran while the opening drive still played on screen. Wait for the end of the drive before skipping. For the same reason `graphics_auto.py` failed there; graphics mode was put back to Automatic in a second playtest and read back.
- `WarmHolders` draft knows a fourth mark (`place2OldT`): Floor 5 now 136 meshes less instead of 131. Some hidden models carry no mark at all (ladders, gate release box, old emergency lights): still loaded, left out on purpose because a script might show them.

## Measured again, 25 December, 3:57 to 4:12 PM (lead, live place after v2043, one playtest, no bake, light tier 1, graphics Automatic, nothing saved)
Same spots and tools as in the night. Each spot twice for 5 seconds. This PC in Studio, NOT a phone and not the published game.

| Area | Worst spot in the night | fps then | fps now | draw calls then | now |
|---|---|---|---|---|---|
| Drive | rows of lamps, end of the drive | 31 to 45 | 39 (4 seconds), then 46 to 57 | 2,840 to 4,135 | 609 to 906 |
| Yard | lift landing | 41 | 57 | 1,825 | 465 |
| Floor 5 | hose link | 50 | 60 | 2,320 | 172 |
| Floor 4 | core, hall B | 38 | 57 to 59, 52 to 58 | 1,090 / 1,530 | 157 to 162 / 173 to 197 |
| Floor 3 | landing | 49 | 60 | 884 | 149 |

- All eight Floor 3 spots: 60 fps, with Ryan's agent's new models in. Yard, other spots: 55 to 60.
- **What is left:** the end of the drive (3.3 M triangles seen, up to 4.8 M in the shadows) and Floor 4's stutter (1 % of the frames take 29 to 49 ms, as in the night, cause not found). One reading each at Floor 5's gate (43) and landing (55) was lower, the repeat gave 60.
- Loading: Floor 3 got 132 of 192 texture sets ready in its 10 seconds, the rest came later or is not built on Roblox's side yet (list: note for Ryan's agent, 25 December, 4:30 PM).
