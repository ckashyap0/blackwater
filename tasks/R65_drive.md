# R65 drive: the crew car and the first skip button

Session "drive", branch `claude/r65-drive-046d65`. Order: `tasks/R65_drive_loading_yard.md`.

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
