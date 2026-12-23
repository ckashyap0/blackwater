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
