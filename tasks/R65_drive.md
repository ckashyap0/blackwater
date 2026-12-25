# R65 drive: the crew car and the first skip button

Session "drive", branch `claude/r65-drive-046d65`. Order: `tasks/R65_drive_loading_yard.md`.

## Round 2, order from the lead (25 December, after 1 AM). Lamps in the yard, skip button and seats are closed
In line for Studio behind arrival, motion, inside, yard. Model part offline meanwhile (`art/hq/kits/yard_car.py`; Blender: ask floor3 and floor4-build before a bake). Normal usage stop at 75 %.
1. Glass: nearly black everywhere, no light areas between the runs (in the gate drive the right third shows brown stripes like curtains). Drops at real size, many small ones, a few thin runs, only a narrow soft highlight. Check under a street lamp, at the barrier, by torch from 3 studs.
2. Headlamps: dark recess, ring, ribbed lens with bright middle and darker edge, weak glow on grille, wing and bumper. Tail lamps the same; the red patch on the boot lid beside the plate has no visible source.
3. Loose looking parts: eight sides at 3 to 5 studs by torch, front and rear low. Plates and rear lamp cells onto the body. The two stubs under the front bumper joined or removed. No gap over .02 studs.
4. Light on the road (`roadPools`, read its comments): soft edges, brighter near the car, fading out, warmer.
5. Skip button at least 36 px high on touch screens (`StarterGui.ArrivalText`, the lead says it is mine).
Where it stands, 1:35 AM: written, pushed, NOT baked, NOT in Studio, nothing saved since v1998.
- Model (`yard_car.py`): lens .09 behind its ring in a dark bowl, rear cells in housings, both plates on the body, bumper guards end at the bumper, stays at the bumper ends. `--gaps` counts loose pieces: 2 groups before (both plates), 0 of 180 pieces now. `--front` renders six close-ups.
- Glow on ring, grille, wing and bumper is an emissive mask (moves with the car, no glint without a source). The red patch on the boot lid came from the tail PointLight hanging behind the car: it moves into the lamp.
- Glass 4 and `BW_LightPool` are uploaded (`carglass_ids.json`; round 1 ids in Downloads R65_drive/carglass_ids_v3.json). One tile is 4 studs now.
- Script: soft beam, warm colour, button 48 authored px on touch (36 on the smallest phone). Selene 0 errors.
Next steps, in this order:
1. `bash tools/studio/r65/bake_car.sh C:/Users/chinm/Downloads/BlackWaterModels/R65_drive/car2` (floor3 and floor4-build said yes, arrival has no objection). It waits by itself while Studio plays, another Blender runs or motion holds the turn. First try stopped at 1:36 AM after two minutes, because motion took the turn at 1:34; nothing of it is usable, start again from zero.
2. `python tools/studio/kit_upload.py <that folder> R65 Car_Body_Emissive.png`, then `python tools/studio/r65/apply_lamps.py <that folder> --dry`.
3. With the Studio turn: `apply_drive.py script 1e330b2`, `apply_lamps.py <folder>`, WarmHolders, then `drive.py` with stills, eight sides by torch at 3 to 5 studs, glass under a street lamp, at the barrier and by torch from 3 studs. Tune beam and glow strength there.
4. Glass on the eight ParkedCars, save, notes, release the turn.
Then to the lead: drive shot, barrier, one sheet of the eight sides by torch. After that the glass goes on the eight ParkedCars.

## Where it stands (25 December)
DONE. In Studio, played alone and SAVED as Game v1998 (Team Create). NOT published. The branch is pushed, NOT merged to main.
Script in Studio = git: 46,550 characters, hash 556225418. Frame times below are at graphics level 21; arrival puts the level back to Automatic.

## What was wrong, what proves it, what changed
| Asked | Cause, seen in the recordings | Now |
|---|---|---|
| Lights jump when the car stops | 57 lamps switched on or off while the picture was up. The parked original also kept its 20 headlight beams on at the barrier while its copy drove into them | 0 lamps switched on or off in view. They are chosen once per shot, at the cut, while the screen is black, and it stays black .3 s after each cut. The original's beams hide with it |
| Parts not attached | The body parts never drifted: at most .004 stud in 3,852 frames. Only `CarRoot` with the engine sound stayed behind, up to 404 studs. In the dark shots only lamp discs, plates and trim catch light on a black body, so they look loose | `CarRoot` drives along (0.00 studs), all parts move in one call, the car always draws its full detail |
| Inside visible | Glass 42 % see-through, red seats lit through the windscreen at the barrier | Solid black wet glass, seats out, lining plain black |
| Skip button fade-out | It never faded. A CanvasGroup under a ScreenGui with ZIndexBehavior Global (the default of `Instance.new`) is drawn at full strength whatever GroupTransparency says. The script counted a smooth fade, the film showed the button gone in one frame | The key plate and the texts are faded themselves: in .3 s, out .55 s, once |

The first explanation for the button (it "changes screens") was WRONG and stood in the code for an hour. It fell when the game clock was written into the film (`R65Clock` in `drive.py`): film time and game time do not agree by themselves, so never compare them by hand.

Which car each shot shows: both drives show the driving copy of `ArrivalCar` (the original is hidden), on foot it is `ArrivalCar` itself. `BW_CrewCarTemplate` never appeared.

## Numbers
| | before | after |
|---|---|---|
| Lamps switched on or off in view | 57 | 0 |
| Shadow switches in view (`LightingTiersController`, not mine) | 22 | 5, all in the highway shot |
| Largest offset of a car part | .0041 stud | .0041 stud |
| `CarRoot` left behind by | 403.94 studs | 0.00 |
| Middle frame in the drives | 17.1 ms | 17.1 ms |
| Slowest 1 in 100 | 34.8 ms | 29.5 ms |
| Worst frame | 51.0 ms | 53.7 ms |
| Script errors | none seen, but that log was cut short | 0 in four runs |

"Before" is the folder `before`, "after" is `quiet`: both never pressed, with the gate drive.
The run `final` had two long frames in the gate drive (583 and 1,253 ms) while a film was being decoded on this PC. They did not come back in `quiet`.
At the very start, still behind the loading screen, one frame takes about .5 s, before and after alike.
Skip button on film: never pressed, out in .55 s; pressed after 2 s, out in .5 s; pressed at once, it never shows.

## Pictures and films
`Downloads/BlackWaterModels/R65_drive/`: `before`, `before_skip` (old), `quiet`, `final`, `final_skip0`, `final_skip2` (new), `pairs.jpg` (every shot, old beside new), `fadetest.jpg` (the button's fault in seven versions).
`after`, `skip0` and `clock` are steps in between; the skip film in `after` is cut off by Studio (23 of 125 frames).

## Tools
- `tools/studio/r65/drive.py OUT [--words | --skip N] [--gate] [--stills FILE] [--keep]` plays and records the arrival.
- `compare.py`, `pairs.py`, `glass_looks.py` read the recordings. `apply_drive.py backup|script [REV]|car|check` installs.
- Undo: `ServerStorage.BackupR65` holds `Script_ArrivalDrive`, `Replaced_ArrivalCar`, `Replaced_BW_CrewCarTemplate`.

## NOT tested
- A real phone, and Studio's phone emulator (it cannot be set from here). Only worked out with `HudScale`: the button stays inside the screen at 844x390, 667x375 and 390x844.
- Two or more players, a controller, the published game, a slow PC.
- The walk from the parking place to the lift. The recorder starts the gate drive without Hale's talk, so there was no way through. `SkipIntro` afterwards started the lift ride without errors.
- "Late loading" as an end of the skip button was not forced; the fade is capped per frame for it.
- At the parking place it is so dark that the windows are plain black with a few glints. The wet look shows at the barrier and under lamps.

## Not mine, for the lead
- The eight `ParkedCars` in 16_Approach have the same 42 % see-through glass (yard). `MaterialService.R65.BW_CarGlassWet` can go straight on them.
- `LightingTiersController` turns on the shadows of a few lamps during the highway shot, about 105 studs from the camera.
- `StarterGui.ArrivalText`, `InteractionHint` (PaperCard) and `PlayerControls` (icons) are Global with CanvasGroups inside: any GroupTransparency fade there does nothing. arrival knows.
- The skip button is 22 px tall on an 844 x 390 phone (authored size 30 px, scale .75). That is a small target for a thumb.
- Headlamps draw as flat white discs.
