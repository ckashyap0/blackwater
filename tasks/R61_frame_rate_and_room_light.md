# R61: frame rate on every floor, then new light in one Floor 3 room

Owner's order (22 December, 10:10 PM): Chinmay answered "Yes it just reset" to "Should motion start on that after the 10 PM reset?". "That" was: measure the frame rate first, then relight one Floor 3 room so he can judge the look before it spreads. Session: motion. These are rows 6 and 7 of `R54_motion.md`; the research is `research/R52_summary.md`, `R52_performance.md` and `R52_shaders.md`.

## Part 1: frame rate
1. Floors 5, 4 and 3, the yard and the lift ride. Use fixed spots: the busiest view, a normal view, and the darkest or wettest room. Floor 4 is new since Ryan's swap tonight (`Ryan_Dec22_floor4_night.md`), so old numbers don't count.
2. This PC often sits at 100% CPU with several sessions open. Write the CPU load and free memory next to every reading. Take each reading twice. If the two differ by more than about 15%, mark it as not reliable.
3. FPS alone misleads here, so also record what the load can't change: draw calls, triangles, shadow draw calls and lights with shadows in view, and memory.
4. Keep each reading to about a minute.
5. Write a table and the three worst causes in `R61_frame_rate.md`. List the shadow and light-range cuts you would make. Don't make them yet: Floor 3 belongs to floor3, Floor 4 to Ryan and the audit.
6. A weak phone can't be measured here. Say so in the report.

## Part 2: one room
**Room:** the filter bed hall (stage `Beds`). It has water, wet floor and long views, so contrast, shine and lit air all show. If the measurements say it is already too heavy, take the lab (`Samples`) and write down why.

**Try:** warm lamp pools against cooler, darker surroundings; one main pool; exposure .35 to .5; specular .4 to .6; bloom size 28 to 36 with threshold near 1.5; dust in the lamp light; light film grain and vignette. The live values are .18, .24, 17 and 1.85.

**Limits**
- `Config.RuntimeLighting` drives every floor. Don't change its values. Blend the new look in on each player's own screen while they are in this room, and back out when they leave. Build on `AtmosphereController` and `LightingTiersController`; don't add a second script that writes the same settings.
- Put it behind one switch that is **off** by default. Chinmay turns it on to look. No player sees it before he says yes.
- Ryan asked for more light on 18 October ("too dark"). Darker surroundings must not hide a job, a sign, an exit or Marty. Check every step of this room from where a player stands, and with the flashlight off.
- The flashlight stays a helper. Lamps carry the room. Practical lights only.
- Phones and weak PCs get less: follow the existing tiers.
- Marty, the black water and the blackout must look the same or better. Test the room in all three.
- Water stays as it is (opaque, murky). No glass.
- Textures come from Blender only. Don't move or replace models: floor3 is still working on this floor.
- Measure the frame rate again with the switch on. If it costs more than about 1 ms a frame, trim it.

**Show Chinmay:** the same three camera spots, before and after, at the game's real light, in one picture. Then stop and wait for his answer. Don't start a second room.

## Studio
Join the line. The order is in `STUDIO_TURNS.md`. Part 1 needs a quiet PC: take your turn, then check that no Blender bake is running (the yard bakes between turns) and wait for it if one is. Before Part 2, check that floor3 has released and saved, and pull its Floor 3 changes from Studio first.

Not part of this: the walk, run and crouch animations, Marty's idle movement and the lobby menus. Those still wait for Chinmay.

## Where it stopped (motion, 23 December, 12 AM)
- Part 1 not started: no frame rate reading was taken. The scripts are ready in `tools/studio/r61/` (`measure_server.luau`, `measure_client.luau`, `load.ps1`) but have never run.
- Do not measure while the yard's Blender bake or Lunar Client is running: both skew the readings. Check first.
- Part 2 not started: `F3HallLook.luau` is a draft in git, not in Studio, and `FiltrationController` does not call it yet.
- Order after the 3 AM reset: the live Floor 4 catch (end of `R62_floor4_catch_fixes.md`), then Part 1, then Part 2.


# Baseline, 23 December 2026, 1:06 to 1:38 PM (motion)
**Lead, 2:40 PM: repeat this before batch 2.** Studio had been open for about 23 hours. At 1:54 PM the yard session restarted it, because it drew every textured surface blank by then. Nobody knows whether it already did so during these readings. Triangles and draw calls should hold. Do not trust milliseconds and texture memory until the 8 Floor 3 spots are read again in a fresh Studio, with no Blender running (about 4 minutes, see "Repeat this test").

Place: Game v1876 as it was open in Studio (whether anyone had unsaved edits was not checked), not published. Studio playtest on Chinmay's PC, 3D view 1106 x 804, graphics quality **Automatic**, one player. Nothing was changed or saved. No Blender bake was running. Average CPU load during the readings: Floor 3 81%, Floor 5 81%, Floor 4 75%, yard 86% (peaks 100%), 1.5 to 2.5 GB free.

## Floor 3 (the baseline for batch 2)
Measured at the start of the floor, stage `Arrival`. Positions are play positions (authored height plus 300).

| Spot | Eye, look | Middle ms (1st / 2nd) | Slowest 1% ms | CPU / GPU ms (2nd) | Triangles seen / shadow (M) | Draw calls seen / shadow | Lights in reach / with shadows | GraphicsTexture MB |
|---|---|---|---|---|---|---|---|---|
| Hall, from mezzanine | (0,24,-272) to (0.00,0.00,1.00) | 18.3 / 17.4 | 32 / 23 | 13.0 / 9.0 | 0.87 / 1.27 | 438 / 661 | 38 / 6 | 570 |
| Hall, mezzanine west corner | (-100,24,-272) to (0.71,0.00,0.71) | 18.1 / 18.1 | 30 / 27 | 13.5 / 9.2 | 1.10 / 1.12 | 524 / 583 | 24 / 5 | 570 |
| Hall floor, south end | (0,13,-230) to (0.00,0.00,1.00) | 19.1 / 17.2 | 35 / 43 | 13.4 / 8.7 | 0.53 / 1.25 | 294 / 655 | 39 / 5 | 570 |
| Hall, just inside door | (0,18,-92) to (0.00,0.00,-1.00) | 20.9 / 18.4 | 33 / 28 | 14.0 / 7.7 | 1.00 / 0.02 | 474 / 13 | 40 / 5 | 570 |
| Dosing room | (-90,25,-50) to (-0.71,0.00,-0.71) | 24.1 / 20.7 (over 15% apart, not reliable) | 52 / 34 | 16.4 / 12.2 | 0.17 / 2.25 | 135 / 923 | 36 / 4 | 570 |
| Lab | (90,25,-45) to (0.00,0.00,-1.00) | 18.7 / 18.4 | 27 / 25 | 13.8 / 7.4 | 0.39 / 0.03 | 252 / 15 | 37 / 6 | 570 |
| Landing | (0,25,-20) to (0.00,0.00,-1.00) | 21.2 / 21.1 | 30 / 30 | 16.6 / 12.9 | 0.41 / 1.60 | 374 / 923 | 48 / 6 | 570 |
| Bypass chamber | (0,3,-142) to (0.71,0.00,0.71) | 16.6 / 16.6 | 26 / 21 | 11.0 / 7.4 | 0.03 / 1.10 | 27 / 606 | 51 / 5 | 570 |

**The busiest spot in the hall is "Hall, from mezzanine"**: 2.90 M triangles while the camera turns (0.87 seen, 2.03 shadow), 2.14 M standing still. The heaviest room on the floor is the **dosing room**: 0.17 M triangles seen, 2.25 M drawn for shadows.

## Repeat this test
1. Take the turn, no Blender or Lunar Client running, view 1106 x 804. Start a playtest.
2. `python tools/studio/r61/run.py <file> Client|Server` runs a file. To reach a floor: in the Client send `/floor transfer 3` in chat (`transfer5.luau` and `transfer4.luau` do it for 5 and 4). Wait until `TaskActive` is true.
3. `bash tools/studio/r61/go.sh tools/studio/r61/f3_read.luau` takes all 8 Floor 3 spots twice, 12 s each after 2 s to settle, and prints the numbers above. `load.ps1` logs the CPU. `f3_scan.luau` looks round 16 places in 8 directions, to find a new busiest view.
4. Compare the second reading with the second reading.

## What these numbers can and can't prove
- **Milliseconds are too noisy for the .3 ms line (P2).** The same spot differed by up to 3.4 ms between two readings a few minutes apart. Triangles, draw calls and texture memory repeat almost exactly, so judge a batch by those. To see .3 ms, old and new must be switched back and forth in the same playtest.
- **"Never under 60" already fails here.** The middle frame on Floor 3 is 16.6 to 21.1 ms (47 to 60 fps) in the second reading, in Studio, with this PC busy. Studio runs the server and the client together, so the published game may be faster. Not measured.
- Frames stop at about 60 a second, so a spot near 16.7 ms may have room to spare that this doesn't show.
- Shadow triangles are lower when the camera stands still than when it turns. Likely the engine reuses shadows that did not change; not confirmed. Automatic quality could also move the numbers.
- P3 says "today's 2.79 million". I don't know how that was counted. The highest view found in the hall here is 2.90 M (turning), and 3.70 M from a vent (`VentCover36B`).
- **Not measured:** a phone, two or more players, the published game, later stages (blackout, flood, Marty's chase on Floor 3), and the full ride down (the transfer cuts it short).

## Floor 4
| Spot | Eye, look | Middle ms (1st / 2nd) | Slowest 1% ms | CPU / GPU ms (2nd) | Triangles seen / shadow (M) | Draw calls seen / shadow | Lights in reach / with shadows | GraphicsTexture MB |
|---|---|---|---|---|---|---|---|---|
| Core | (0,25,-145) to (0.00,0.00,1.00) | 17.9 / 17.8 | 29 / 26 | 13.9 / 7.9 | 0.22 / 4.63 | 143 / 1677 | 148 / 6 | 701 |
| Upload room | (-143,25,-64) to (1.00,0.00,0.00) | 17.0 / 16.8 | 25 / 24 | 13.0 / 8.5 | 0.41 / 4.28 | 199 / 1180 | 91 / 6 | 701 |
| Landing | (0,25,-20) to (0.00,0.00,-1.00) | 18.2 / 18.1 | 36 / 47 | 14.3 / 7.9 | 0.21 / 4.24 | 157 / 1530 | 149 / 6 | 701 |
| Breakers | (15,25,-90) to (-0.71,0.00,-0.71) | 18.1 / 18.1 | 36 / 35 | 14.1 / 9.6 | 0.22 / 3.96 | 165 / 1305 | 99 / 6 | 700 |
| Hall B | (60,25,-128) to (-1.00,0.00,0.00) | 18.1 / 18.2 | 39 / 37 | 14.4 / 8.1 | 0.23 / 4.65 | 153 / 1731 | 116 / 6 | 701 |
| Monitoring | (96,25,-71) to (0.00,0.00,-1.00) | 17.4 / 17.4 | 37 / 39 | 13.6 / 7.9 | 0.04 / 3.54 | 40 / 1355 | 99 / 6 | 701 |

## Floor 5
| Spot | Eye, look | Middle ms (1st / 2nd) | Slowest 1% ms | CPU / GPU ms (2nd) | Triangles seen / shadow (M) | Draw calls seen / shadow | Lights in reach / with shadows | GraphicsTexture MB |
|---|---|---|---|---|---|---|---|---|
| Puddle by the switches | (5,25,-180) to (-1.00,0.00,0.00) | 16.5 / 16.6 | 29 / 23 | 10.2 / 6.5 | 0.17 / 0.00 | 120 / 0 | 37 / 0 | 646 |
| Hose link | (-100,25,-185) to (0.71,0.00,0.71) | 16.6 / 16.7 | 19 / 32 | 11.2 / 6.7 | 0.24 / 0.00 | 170 / 0 | 30 / 0 | 647 |
| Landing | (0,25,-20) to (0.00,0.00,-1.00) | 16.6 / 17.2 | 20 / 48 | 15.4 / 6.4 | 0.10 / 0.07 | 113 / 70 | 33 / 0 | 647 |
| Valve | (-105,25,-102) to (0.71,0.00,-0.71) | 16.7 / 16.5 | 19 / 51 | 12.9 / 5.2 | 0.16 / 0.00 | 122 / 0 | 41 / 2 | 647 |
| Gate | (185,25,-134) to (0.00,0.00,1.00) | 16.7 / 16.7 | 19 / 18 | 9.1 / 6.6 | 0.11 / 0.00 | 66 / 0 | 10 / 0 | 647 |

## Yard
| Spot | Eye, look | Middle ms (1st / 2nd) | Slowest 1% ms | CPU / GPU ms (2nd) | Triangles seen / shadow (M) | Draw calls seen / shadow | Lights in reach / with shadows | GraphicsTexture MB |
|---|---|---|---|---|---|---|---|---|
| Lift landing | (-8,26,-18) to (0.00,0.00,-1.00) | 17.9 / 17.5 | 27 / 28 | 15.9 / 10.7 | 1.30 / 3.89 | 485 / 1023 | 51 / 5 | 465 |
| Shaft hall | (-15,26,-60) to (0.71,0.00,-0.71) | 16.5 / 16.5 | 24 / 24 | 13.9 / 9.2 | 1.59 / 3.22 | 535 / 872 | 44 / 6 | 465 |
| Gate plaza | (-13,26,-235) to (0.00,0.00,1.00) | 16.4 / 16.5 | 24 / 25 | 14.9 / 10.0 | 1.15 / 3.54 | 450 / 806 | 54 / 6 | 465 |
| Middle of the yard | (-13,26,-150) to (0.00,0.00,1.00) | 16.5 / 16.4 | 22 / 27 | 14.6 / 9.6 | 0.67 / 2.38 | 317 / 682 | 56 / 5 | 465 |

## Lift, yard to Floor 4 (cut short by the transfer, player's own view, 5 s a row)
```
0 s: n207 med18.42 p99 110.27 tri1.15M sh4.12M dc391 sdc1010 cpu17.05 gpu8.88 y26 floors 2
5 s: n146 med16.71 p99 664.79 tri0.02M sh0.02M dc17 sdc30 cpu13.52 gpu5.16 y24 floors 3
10 s: n74 med33.97 p99 378.91 tri0.11M sh1.47M dc97 sdc612 cpu34.12 gpu26.61 y26 floors 3
15 s: n86 med17.99 p99 906.45 tri0.24M sh0.03M dc172 sdc25 cpu36.23 gpu6.13 y26 floors 3
20 s: n293 med16.29 p99 42.56 tri0.24M sh0.00M dc174 sdc0 cpu11.24 gpu4.77 y26 floors 3
```
Single frames of .4 to .9 s while the floor loads. This is one run.

## Three heaviest things
1. **Shadows.** Floor 4 sees .04 to .41 M triangles and draws 3.5 to 4.8 M for shadows, in 1,200 to 1,750 draw calls. Floor 3's dosing room and landing have the same pattern.
2. **Number of lamps.** Up to 149 lamps in reach on Floor 4 and 51 on Floor 3, though at most 6 cast shadows at these spots.
3. **The CPU side of drawing.** It takes longer than the GPU side at every spot. Fewer draw calls should help more than smaller textures; not tested.

Cuts to try, none made: small parts and clutter on Floor 4 stop casting shadows; the same in the dosing room and on the landing on Floor 3; shorter range on the shadow lamps there. Each needs a before and after in one playtest, and an owner's yes.

## Textures that failed to load
The console repeated "No asset content representation found" for these ids: 90768218700477, 71920344165348, 82924509463226, 110044653069733, 86386503007109, 138148779571755, 132708530293258, 136601859694124, 71297164417291, 80985761782760. Six are saved texture packs (lead, 2:40 PM): Floor 3 `F3LureSwitch_Lever` 80985761782760 and `F3PumpTag` 71297164417291; Floor 4 `BW5_UPSCabinet` 90768218700477, `BW5_PAHorn` 138148779571755, `BW5_PenCup` 82924509463226, `BW5_CorePlatformR` 136601859694124. No prop on Floors 2 to 5, the lift or the yard uses the other four as a map or a pack. It looks like the fault the yard has on 17 paint sets (`tasks/R55_yard.md`, end), but a fresh upload did not cure it there (yard, 2:42 PM). Packs read from the saved format: 168 of 238 MaterialVariants have none, and one lift paint set (`DoorL_Trim`). Their memory is missing from the totals, so texture memory may rise once they are fixed.

Part 2 (hall light) is not started. Its scripts are in git (f85a43c), not in Studio.

## Texture packs Roblox has not built (lead, 23 December, 2:50 PM, read only)
`python tools/studio/r55/pack_built.py Level3 Level4 Level5 Elevator` asks Roblox about every paint set and used material of those floors. Without names it does the yard (102 of 127 built there).
- **Not built, 19:** `BW4N_Block`, `BW4N_HallFloor`, `BW4N_LinoBrown`, `BW4N_PaintedSoffit`, `BW4N_QuarryTile`, `BW4N_WallTile`, `BW5_ControlDeskBody`, `BW5_CorePlatformR`, `BW5_HeaderR`, `BW5_Notebook`, `BW5_PAHorn`, `BW5_P_PaintGrey`, `BW5_PenCup`, `BW5_ShelvingA`, `BW5_SteelDesk`, `BW5_UPSCabinet`, `BW5_Wear_BW5_P_PaintGrey_204`, `F3LureSwitch_Lever`, `F3PumpTag`.
- **No saved pack, 62 materials**, most of them older: `BW2_ChlorTile`, `BW3_BedWater`, `BW3_BundYellow`, `BW3_FerricStain`, `BW3_TankTile`, `BW3_TideConcrete`, `BW4N_BluePanel`, `BW4N_BoardPaint`, `BW4N_CastConcrete`, `BW4N_DadoNavy`, `BW4N_DadoTile`, `BW4N_FibreCeiling`, `BW4N_OfficePaper`, `BW4N_RaisedFloor`, `BW4N_SprayedSoffit`, `BW4N_TanPlaster`, `BW4N_VinylTile`, `BW4_BoardConcrete`, `BW4_CheckerLino`, `BW4_EpoxyConcrete`, `BW4_PaintedBlock`, `BW4_PaintedBlockCream`, `BW4_PaintedPlaster`, `BW4_RaisedFloor`, `BW4_VCTTile`, `BW5H_BoardConcrete`, `BW5H_CeilingConcrete`, `BW5H_FloorConcrete`, `BW5H_FloorTile`, `BW5_MaintenanceCart`, `BW5_P_Brass`, `BW5_P_Cardboard`, `BW5_P_HeavyRust`, `BW5_P_PaintCream`, `BW5_P_PaintGreen`, `BW5_P_PaintRed`, `BW5_P_PaintYellow`, `BW5_P_Plastic`, `BW5_P_Rubber`, `BW5_P_WoodWorn`, `BW5_S01b_PeelPlasterCream`, `BW5_S03_BrickMildew`, `BW5_S04_ConcreteRebar`, `BW5_S04b_CeilingConcrete`, `BW5_S05_CinderMildew`, `BW5_S06_GrimyGrate`, `BW5_S07_OilConcrete`, `BW5_S08_RustDeck`, `BW5_TimecardTray`, `BW5_Wear_BW5_P_Brass_168`, `BW5_Wear_BW5_P_PaintRed_168`, `BW5_Wear_BW5_P_Rubber_79`, `BW5_Wear_BW_GalvanizedSheet_105`, `BW5_Wear_BW_RustWorn_112`, `BW5_Wear_BW_RustWorn_158`, `BW5_Wear_BW_ScratchedSteel_82`, `BW_FloorMaze`, `BW_Galvanised`, `BW_SteelPanelWorn`, `DoorL_Trim`, `Gantry_Hoist`, `Term4_Steel`.
- One lift door (`DoorL_Leaf`) gave no clear answer.
- [UNCLEAR] what a player sees for either group. Studio draws both from the source pictures.
- A plain copy of the Game does not start outside Studio: `PlaceConfig.Resolve` accepts only our two place ids, and `SessionService` wants a teleport from the Lobby. The cheap test is a small private place with one of each of these props and materials and no game scripts, opened on a PC and a phone. A full private copy (Lobby and Game with their own ids) can come later, for the phone and two players. Both need Chinmay's yes, because they publish something.

## Repeat of the Floor 3 baseline: NOT DONE (motion, 23 December, 5:46 PM)
- Studio was restarted at 1:54 PM. No Blender was running and nobody was in a playtest. Floor 3 loaded, but the view does not draw: 0 frames in 3 s, `ViewportSize` 1 x 1 in Play, and the picture failed. Nothing was measured, so there are no new numbers beside the old ones. Playtest stopped, turn released, nothing changed.
- **The 1:06 to 1:38 PM numbers are in doubt until this is repeated.** Studio had been open about 23 hours and drew textured surfaces blank by 1:40 PM (found by the lead). That hits milliseconds and texture memory. Triangles and draw calls are probably less affected, but were not checked again.
- To repeat once the view draws: `transfer3.luau` (Client), `arrived3.luau` (Server), a picture to check the colours, then `go.sh f3_read.luau`.

## Part 2: stopped at the script comparison (same time)
- **Ryan's agent is changing `LightingTiersController`.** The live file has 22,219 characters, git 18,762. Its new lines are dated "Dec 23 e5, Ryan": on Floor 4 each lamp's shadow is decided once, not by distance. The lead's order was to stop if Ryan changes one of these files.
- The hall look does not edit that file. It needs only the new `F3HallLook` and hooks in `FiltrationController`. It does change bloom, which the tiers script switches on and off.
- `AtmosphereController`, `RuntimeLighting` and `MobilePerf` are the same in Studio and git. `FiltrationController` in git is the live text (with floor3's longer toast line) plus the hall hooks. Nothing of the hall look is in Studio.

## Paused until Monday 28 December, 4 PM (weekly usage reset; the lead restarts motion)
Next, in this order:
1. Repeat the 8 Floor 3 spots once the view draws and no Blender bake runs (steps above), old and new side by side.
2. The lead's answer on the hall look while Ryan's lighting work is open. If yes: compare the live scripts again, put `F3HallLook` and `FiltrationController` in Studio, take the three before and after pictures with the blackout and black water cases, measure with the switch on, then stop for Chinmay.

## Hall look: offline part finished (motion, 23 December, evening)
The lead said yes to going on, without editing `LightingTiersController`, `AssetWarmupController` or `LoadingScreen`.
- Compared with live Studio (reads only): `AtmosphereController` is identical. `FiltrationController` in git is the live text plus the hall hooks, 8 places, nothing else.
- **No change to `LightingTiersController` is needed.** It writes only lamp shadows, the bloom's on/off, the moon and particle rates. The look writes the bloom's strength, size and threshold, and never its on/off. Particle rates go through `MobilePerf`, as before. `AtmosphereController` writes these settings only at the surface and on the way down.
- Switch `BWHallLook` is off by default and works in Studio only. Selene 0 errors, StyLua clean. The code has **never run**: not in Studio, no picture, no cost measured. Film grain and dark edges are not in it.
- Next, when the view draws: check `workspace.BW_PlayLock`, repeat the 8 spots, then push `F3HallLook` (new) and `FiltrationController` (live must still be 19,525 characters), backup in `ServerStorage.BackupR61`, pictures from three spots in normal light, blackout and black water, measure on and off in the same playtest, save.

## Floor 3 repeated in a fresh Studio (motion, 23 December, 7:31 to 7:35 PM)
No Blender, surfaces with their colours (checked on a picture), view 1106 x 804, stage Arrival, hall light off. Middle ms / slowest 1 % ms of the second reading. Triangles are what you see + shadows, in millions.

| Spot | Old ms | New ms | New triangles | New draw calls (seen + shadow) |
|---|---|---|---|---|
| Hall from the mezzanine | 17.4 / 23 | 19.3 / 26 | .87 + 1.33 | 439 + 671 |
| Mezzanine, west corner | 18.1 / 27 | 17.8 / 21 | 1.10 + 1.12 | 524 + 583 |
| Hall floor, south end | 17.2 / 43 | 19.5 / 26 | .53 + 1.30 | 295 + 662 |
| Just inside the door | 18.4 / 28 | 18.2 / 25 | 1.00 + .02 | 474 + 12 |
| Dosing room | 20.7 / 34 | 19.5 / 28 | .18 + 2.27 | 138 + 925 |
| Lab | 18.4 / 25 | 18.2 / 25 | .39 + .03 | 251 + 15 |
| Landing | 21.1 / 30 | 18.8 / 23 | .41 + 1.47 | 373 + 898 |
| Bypass chamber | 16.6 / 21 | 16.8 / 20 | .03 + 1.01 | 27 + 567 |

- Triangles and draw calls repeat closely, so the old ones stand. Texture memory was 348 MB, not 570: use the new figure.
- Milliseconds still move by about 2 ms between readings of the same spot. This PC's processor was at or near 100 % for part of the run (`tasks/r61_load_f3b.csv`). They cannot settle a .3 ms limit.

## Hall look in Studio: waiting for Chinmay (motion, 23 December, 8:13 PM). Game v1915, not published
- **Picture:** `tasks/r61_pictures/hall_before_after.jpg` (entrance with Marty, south end, mezzanine, black water, blackout). More: `sheet_normal.jpg`, `sheet_cases.jpg`. All with the torch off and the HUD hidden.
- **Cost, final version, on and off in turns four times each in the same playtest (middle ms):** mezzanine 16.71 off, 16.62 on; south end 16.61 off, 16.60 on; door 17.14 off, 17.33 on. At most .2 ms, which is inside the noise. Two spots sit at the 60 fps cap; there the processor and graphics times did not rise either. Same triangles and draw calls.
- **An earlier on/off reading (7:36 PM) was worthless:** the light never came on. The script compared the player with the authored height, but floors play 300 studs higher. Fixed. The first version was also far too weak: the hall lamps hang 41 studs up and were set to reach 46.
- **What it does now:** hall lamps x3.2 with reach 75 (middle lamp x5, reach 85), cone 100 degrees on lamps without shadows, stand lamps x1.45, a cooler and slightly brighter base light, a little more glow. All values are at the top of `F3HallLook`.
- **Looked at:** every sign and job seen before is still seen, most of them more clearly. Marty is easy to see where he was almost invisible (a copy placed for the picture, not a real chase). Black water by the wheel is easier to see. The blackout is as dark as before, with the job outlines.
- **For Chinmay to weigh:** the hall is much brighter, so less frightening. One number per lamp group turns it down. The big tank shows its repeated paint more (already on the quality bar's list).
- **Not tested:** a real chase, two players, a phone (weak devices keep the old lamp reach and cone), the published game. Film grain and dark edges are not in it.
- Switch: workspace attribute `BWHallLook` = true, Studio only, off in the saved place. Undo: `ServerStorage.BackupR61`, and delete `F3HallLook`. No second room before Chinmay's yes.
- Trap: jumping to a floor right after boot leaves `EHCinematic` on (the wake-up scene) and the look then waits. Run `clear_cut.luau` twice, a few seconds apart.

## Chinmay's pick, 23 December, 10:35 PM: darker and less yellow (written by the lead)
Chinmay answered "Your pick" to "about a third dimmer and less yellow (my pick), keep it as it is, or drop it?". **Not started:** weekly usage is 90%, and the usage override of tonight covers the black water only.

Steps for motion:
1. In `F3HallLook`, turn the hall lamps, the middle lamp and the stand lamps down by about a third, and pull their colour from yellow-orange toward a plain warm white. Keep the reach, so the floor stays lit.
2. Bring the south end tank and the entrance stairs down the most. They look flooded with light, and the tank's paint repeats.
3. Keep as they are: the blackout, readable signs, Marty visible at the far end.
4. Take the same views again as `hall_before_after.jpg` (old, first version, new version), send the picture to the lead, and stop. Players still don't get the light until Chinmay has seen that picture.
5. When Chinmay approves it: on for players, not only in Studio, then a real chase on Floor 3 with it on. No second room without a new yes.

## Darker, less yellow: written, NOT SEEN (motion, 23 December, late evening). Game v1919, light off, not published
- Steps 1 and 2 are in `F3HallLook` (git and Studio, 8,910 characters). **Step 4 is open: Studio's 3D view draws 0 frames (1 x 1), also after a fresh Play, so there is no picture.** Nobody can say yet if it looks right.
- Values, times the saved lamp: hall lamps 1.55 (was 3.2), middle lamp 2.4 (was 5), stand lamps .9 (was 1.45), entrance stairs and south tank lamps .95 (was 3.2). Colour from 215, 172, 91 to 232, 212, 180; stand lamps 255, 226, 190. Reach and cone unchanged. The factors fall by more than a third because the whiter colour is itself brighter; the "about a third" must be judged on the picture.
- **Mistake in the first version, fixed:** two narrow 12 degree beams (at least one by the south tank) were opened to 100 degrees as if they were hall lamps. They now stay as they are.
- Checked by numbers in Play (`tools/studio/r61/step_check.luau`): 42 lamps change as listed, all go back when the light is off.
- **Next, once someone has clicked into Studio's 3D view (about 3 minutes):** take the turn, start Play, `bash tools/studio/r61/round.sh v2`. It stops at once if nothing draws, otherwise it makes `tasks/r61_pictures/hall_three.jpg` (old, first version, new) and prints the average colour of each. Check signs, Marty and the blackout, tune if needed, send it to the lead.

## Darker version SEEN in Play (motion, 24 December, 3:55 PM). Game v1963, light off, not published
- **Picture for Chinmay:** `tasks/r61_pictures/hall_three.jpg` (old, first version, new; torch off, HUD hidden).
- Two rounds. After the first, the stairs were still the brightest thing in view and the mezzanine had lost about 80 % of its light. Changed: hall lamps 1.8 (was 1.55), stairs .6 and south tank 1.4 (both were .95). `F3HallLook` is 8,931 characters in git and Studio.
- Average picture brightness (red channel), first version to new: entrance 45 to 23, south end 78 to 33, mezzanine 14 to 4, black water 9 to 4. **So it is about half as bright or less, more than the third that was asked for;** part of that is the yellow being gone. To the eye the hall still reads.
- Looked at: BYPASS HATCH and FILTER 4 signs as readable as in the first version, Marty (still copy) clear at the far end, black water wall clear, blackout as dark as before, yellow gone.
- Weak spots: the mezzanine deck under your feet is almost black without the torch, and the south tank's repeated paint still shows a little.
- Not tested: frame cost of this version (same lamps, reach and cone as the measured one), a real chase, two players, a phone, the published game.
- The save jumped from v1929 to v1963: the versions between are not from motion.
- Next: Chinmay's yes or no on the picture. Then step 5.

## ON for players, real chase played (motion, 24 December, 4:45 PM). Game v1968, not published
- **Approved** by Chinmay in the lead chat ("your pick for 1"). `F3HallLook` (8,805 characters) is on for everybody in the filter bed hall. **Off switch:** workspace attribute `BWHallLook` = false. Scripts from before: `ServerStorage.BackupR61.BeforeOn`.
- `FiltrationController` in Studio (20,391) also has floor3's breaker panel lamps (two lines, not on main yet). Only a comment line was changed there. **Never write main's copy over it** until floor3's branch is merged.
- **Real hunts, one player, torch on** (`tasks/r61_pictures/chase_torch.jpg`: hall floor, mezzanine, blackout). Hunts were started with the debug command; everything after that was his own code.
  - Marty is easy to see from the drop on, from the floor and the mezzanine. Drop to catch took about 3 to 4 seconds against a player who stands still.
  - Five catches: death scene, back to the checkpoint alive, the hall light unchanged through all of it.
  - Hiding in the west hall closet with a real E press: he searched 23 s, did not find the player, climbed away. That closet is outside the lit area. The mezzanine closet is inside it and looks the same from inside with the light on or off.
  - Blackout: exposure .19 as with the old light. After the fourth breaker the light comes back over about 5 s.
  - Black water ran to the sump lamp (19.7 studs to 0 in 7.5 s). No script errors.
- **Trap: the tier.** Studio ran slowly and `LightingTiersController` dropped this PC to tier 2 by itself. There the hall lamps keep the old reach (42) and cone, as agreed for weak devices, so the hall floor is much darker. **Slow PCs count as weak devices too.** For pictures or timing set `BWForceTier` = 1 in the playtest first. The hiding, blackout and black water checks ran before I noticed, so probably on tier 2; the floor and mezzanine chases and the timing were repeated on tier 1.
- **Frame time on tier 1, four pairs per spot, average of the middle ms:** mezzanine 18.8 off, 19.5 on; south 19.0 off, 19.3 on; door 20.6 off, 20.6 on. Graphics time at most .3 ms more. Single readings differ by up to 2 ms, so the .7 is not proven real. Triangles seen are the same on and off: 1.64 M, 1.34 M, 1.22 M.
- Those are far more triangles than on 23 December (.87 M at the mezzanine). Not from the light, cause not looked into. The view directions and the stage differ, so compare the same spot before drawing a conclusion.
- Not tested: two players, a phone, the published game, a player who runs away from him.
- Tools: `chase.py`, `eyes.luau`, `power.luau`, `water.luau`, `contact.py`.

## Why Floor 3 shows twice the triangles of 23 December (motion, 24 December, 5:16 PM). Read only, nothing saved
**Short answer:** Studio is drawing what walls hide. That fits every number below. What switched the hiding off is NOT found.

Same eight spots, directions, stage Arrival, `BWForceTier` 1, hall light off, same Studio process as the 23 December evening reading (started 23 December 1:54 PM). Millions of triangles, seen + shadow, then draw calls seen.

| Spot | 23 Dec, 7:31 PM | 24 Dec, about 5:03 PM |
|---|---|---|
| Hall from the mezzanine | .87 + 1.33, 439 | 1.66 + 1.45, 1343 |
| Mezzanine, west corner | 1.10 + 1.12, 524 | 1.82 + 1.06, 1516 |
| Hall floor, south end | .53 + 1.30, 295 | 1.36 + 1.18, 1181 |
| Just inside the door | 1.00 + .02, 474 | 1.23 + .05, 692 |
| Dosing room | .18 + 2.27, 138 | .76 + 2.14, 597 |
| Lab | .39 + .03, 251 | 1.39 + .05, 883 |
| Landing | .41 + 1.47, 373 | 1.76 + 1.49, 1059 |
| Bypass chamber | .03 + 1.01, 27 | .62 + 1.04, 837 |

- **Wall test** (`wall_test.luau`, Floor 5 landing): a solid 300 x 300 stud wall 6 studs in front of the camera changed nothing: 1.35 M before, 1.35 M behind it. So hidden things are drawn. There is no such test from 23 December, so that hiding worked then is an inference: the closed bypass chamber showed only .03 M and 27 draw calls, now .62 M and 837.
- Closed rooms grew most, shadows hardly changed. That also points at hidden things, not at new or heavier models.
- **Ruled out:** the hall light (off here), the graphics tier (forced), an old floor or the yard still loaded (only Level3, the lift and the preload copies were there). The preload copies (`BW_Warm_*`) cost nothing in the lab and the bypass chamber. Their reading at the mezzanine is not usable: the floor was still loading.
- Floor 5 is up as well (landing .10 to 1.32 M), but Ryan's agents changed that floor since, so it proves little.
- Not known: whether players' own Roblox does this too, and whether a Studio restart cures it. Studio had been open 27 hours. Its log shows no graphics reset in the lines searched.
- **Bar line P3 cannot be judged in this state.** Do not compare today's absolute numbers with 23 December. Old and new models can still be compared with each other in one playtest, for what they add with nothing hidden.
- **Next check, about 10 minutes:** restart Studio, run `wall_test.luau`, read the eight spots again. Numbers back near 23 December: it was this Studio run. Still high: something in the place changed, look there next.
- A first test that took groups of Floor 3 out and put them back broke the floor on that playtest's screen; its numbers were thrown away and the script deleted.

### After a Studio restart: still double (motion, 24 December, 5:44 PM). Read only, nothing saved
Studio closed and started again at 5:34 PM (same version, 0.751.0.7511598). Same spots, directions, stage and tier, hall light off. **It was not that Studio run.**

| Spot | Seen + shadow (M), draw calls seen |
|---|---|
| Hall from the mezzanine | 1.69 + 1.27, 1012 |
| Mezzanine, west corner | 1.88 + 1.10, 1175 |
| Hall floor, south end | 1.37 + 1.27, 870 |
| Just inside the door | 1.22 + .07, 624 |
| Dosing room | .77 + 2.26, 493 |
| Lab | 1.40 + .06, 768 |
| Landing | 1.78 + 1.59, 874 |
| Bypass chamber | .62 + 1.12, 684 |

- **Wall test on Floor 3:** mezzanine 1.73 M open, 1.70 M behind the wall; landing 1.78 and 1.77 M. The wall hides next to nothing.
- What the restart did change: fewer draw calls (mezzanine 1343 to 1012) and less texture memory (about 350 to 225 MB). Why was not looked into.
- **Cause still not found.** Left over: something in the place changed after 7:35 PM on 23 December, or Roblox changed a setting on its side without a new Studio version.
- **Check next, in this order:** (1) `wall_test.luau` in a Play of an empty baseplate with a few hundred meshes behind the wall. Wall hides nothing there either: it is Roblox or this PC, not our game. (2) If the wall does hide things there: compare the place with a separate copy of v1917 (never roll the Game back), first the `Lighting` and `Workspace` settings, then the client scripts changed since (`LightingTiersController`, `AssetWarmupController`, `LoadingScreen`). (3) The same count in the published game, to know whether players are affected.
- **P3 stays open.** 23 December's numbers are no fair limit until this is settled. Standing still at the mezzanine is 2.96 M now against 2.20 M then.

### CAUSE FOUND: one Highlight directly under Workspace (motion, 24 December, evening). Read only, nothing saved
**A `Highlight` whose parent is `Workspace` itself switches off occlusion culling for the whole screen, even with `Enabled` false and no `Adornee`.** Ours is `Workspace.FocusEdge`, the white outline of the interact prompt. The live client script `InteractionController`, lines 29 to 30, puts it there at start-up: `self._edge=self._focus.FocusEdge:Clone()`, `self._edge.Parent=workspace`.

Same playtest, tier 1, hall light off, everything else untouched. Seen triangles in M, middle frame time in ms (average of 4 readings out, 3 or 4 in):

| Spot | 23 Dec | Highlight in Workspace | Highlight moved out | ms in | ms out |
|---|---|---|---|---|---|
| Hall from the mezzanine | .87 | 1.73 | .87 | 21.5 | 19.0 |
| Mezzanine, west corner | 1.10 | 1.90 | 1.10 | 21.5 | 19.3 |
| Hall floor, south end | .53 | 1.40 | .53 | 19.9 | 17.3 |
| Just inside the door | 1.00 | 1.22 | 1.00 | 20.1 | 18.2 |
| Dosing room | .18 | .78 | .17 | 21.7 | 20.1 |
| Lab | .39 | 1.40 | .39 | 20.2 | 18.0 |
| Landing | .41 | 1.78 | .41 | 23.8 | 20.8 |
| Bypass chamber | .03 | .62 | .03 | 18.3 | 16.9 |

- Switched back and forth on one screen, it follows every time (`tools/studio/r61/highlight_test.luau`). So the empty baseplate and the v1917 copy were not needed and not run.
- It is one script for the whole game, so every floor pays, not only Floor 3. Only Floor 3 was measured with the Highlight out.
- **Proposed fix, one line, NOT made:** line 30 to `self._edge.Parent=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")`. A Folder in Workspace, the camera, the outlined part and ReplicatedStorage work as well: culling stays on in all five, idle and while outlining. Seen in Play: the outline looks the same from Workspace, a Folder, the part, PlayerGui and ReplicatedStorage.
- **Owner of the fix: Ryan's agent.** They claimed the client interaction controller tonight. `ReplicatedStorage.BW_TMP_OldInteract` (a leftover copy) has the same line.
- Rule for everybody: never parent a `Highlight` straight to `Workspace`. The outlines in `ObjectiveController` sit inside their own models, that is fine.
- **P3 can be judged again**, with 23 December's numbers, once the line is changed. Until then take the Highlight out in the playtest first.
- NOT tested: the changed script itself with a real prompt, a phone, two players, the published game.
- The published build is probably not affected (inferred): it is from about 10 December, and `FocusEdge` is in no git version of our scripts. When exactly it came in is not known, some time after 7:35 PM on 23 December by the numbers.
- **Check by a person after the next publish:** join in the Roblox app, stand on the Floor 3 landing with the back to the lift, press Shift+Ctrl+F2 (graphics overlay) and read the triangle count of the scene. Do the same facing a wall from close by: it must drop clearly. If it hardly drops, culling is off.
- Source: a developer forum report of 10 June 2026 (thread 3561186, "Occlusion culling only working in certain experiences"); not confirmed by Roblox staff there, confirmed here by measuring.
- **The ms columns are rough:** a Blender bake was running and the processor stood at 100% when the readings began. Out was faster at all eight spots, but measure the gain again on a quiet PC. The triangle counts do not depend on that.
