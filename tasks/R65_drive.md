# R65 drive: the crew car and the first skip button

Session "drive", branch `claude/r65-drive-046d65`. Order: `tasks/R65_drive_loading_yard.md`.

## Where it stands (24 December, 10:28 PM): PAUSED at 95 % of the 5-hour limit, on the resume list
- Studio: NOTHING changed. Game is v1992 (arrival's save). The turn is released.
- The "before" recording is done and NOT read yet: `Downloads/BlackWaterModels/R65_drive/before` (videos of both drives, 16 stills, `car.txt`, `events.txt`, `ui.txt`, `frames.txt`, `console.txt`). Studio drew at graphics level 21 during it (arrival's test left it there), so the "after" run needs the same level or the frame times do not compare.
- After the reset: read the recording first (offline, no turn needed), correct the causes below if it says otherwise, then steps 0, 2, 3, 4, 5.
- Wet black glass is made (`art/hq/kits/wet_glass.py`, seen as a flat picture only) and uploaded, ids in `tools/studio/r65/carglass_ids.json`. `apply_drive.py car` puts it on as a tiling surface.
- Chinmay lifted the usage limit for this job (his message in the lead chat, 10:08 PM). The lead wants one picture of the parked car and one from the drive before this is called done.
- Git: the script changes below are written and lint clean, NOT in Studio and NOT played.

## Found by reading (to be proven by the recording)
| What | Cause | Change on the branch |
|---|---|---|
| Lights jump as the car stops | The parked original keeps its 20 headlight beams on at the barrier, so the moving car drives into a second set of its own light. `cullFar` also switched lamps every .3 s in plain view | Beams hide with the original. Lamps are chosen once per shot, at the cut, when the screen is black |
| A part of the car that stays behind | `CarRoot` had no place of its own, so it and the engine sound stayed at the stop | It moves with the car, and all parts move in one call |
| Skip button vanishes | The fade ran on the clock (.45 s). A slow frame while the yard loads eats it. It also moved to a second screen | Its own screen from the start, .6 s, never more than 1/12 s of fade in one frame, one way only |
| Inside of the car | Glass 42 % see-through, seats and lining drawn, up to four invisible crew copies posed every frame | Black glass, seats out, lining plain black (`apply_drive.py car`), crew copies out of the script |

Small gaps found in Blender: front and rear plates sit .04 stud off the body, rear lamp cells .12 stud in front of their recess. The car casts no shadow (it did not before R55 either).

## Next steps
0. `git fetch`, merge main, `apply_drive.py check`: the script in Studio must still be 51889 characters, hash 64509709 (arrival may have worked in between).
1. Studio turn (`python C:/Users/chinm/blackwater/tools/studio/turn.py wait drive "R65 crew car" 50`), then the "before" recording:
   `python tools/studio/r65/drive.py <out>/before --gate --stills tools/studio/r65/stills.json`
2. `python tools/studio/r65/apply_drive.py backup`, then `script`, then `car`, then `check`.
3. The same recording as "after", then once with `--skip 1`, once at phone size. Numbers to compare: `car.txt` (offset of every part), `events.txt` (lamp switches), `ui.txt` (the prompt frame by frame).
4. Judge the glass in Play. If it reads as holes: raise the reflectance, or a small wet normal map from Blender.
5. `ServerStorage.ArtTools.WarmHolders.Build()` in Edit, save, commit, push, release the turn.

## Not mine, for the lead
- The eight `ParkedCars` in 16_Approach have the same 42 % see-through glass: yard owns them.
