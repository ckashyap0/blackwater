# R65 drive: the crew car and the first skip button

Session "drive", branch `claude/r65-drive-046d65`. Order: `tasks/R65_drive_loading_yard.md`.

## CATCH-UP, 1 January 2027 (read from `origin/main` d839ee5, order: `R107_catch_up_2027-01-01.md`)

Read only: git, no Studio, no Blender, no merge. "In the code" is not "seen in the game": nobody on our side has played the start of the run since 25 December.

**What Ryan's side changed here**
- `ArrivalDrive` (e018be2, 1d4ba3c, a1440f4): old look of the first skip button; no loading card after a skip; opening lines copied from `StarterGui`, so they are fitted to the screen once; black after the last line up to 6 s (was 3); the camera is taken back if your character arrives during the lines. All my fixes of 24 and 25 December are still in it: main and this branch differ in those places only.
- Start of the run (R70 to R73): the yard is put out when the server starts, the opening lines no longer wait for an avatar, the drive waits for everyone's character (15 s limit) and for everyone's lines (40 s limit). First card stays up to 180 s. R73 repaired a stray letter in `MobileLayout` that kept the client from starting at all.
- R89: the crew car has the attribute `OutlineWhole` (`OutlineBody` line 87): one outline round the whole car.
- R91: new yard lights, signals, bollards in `SurfaceYard.22_R91`; old parts in `BackupR91.Yard`.

**Chinmay's complaints of 24 December**
| Complaint | Today | Proof | Open |
|---|---|---|---|
| First skip button does not fade | In the code | `ArrivalDrive` line 264, unchanged since our fix; Ryan's side only put the old look back | Not seen since |
| BlackWater card during the drive | In the code | Nothing sets `EHWarmHold` any more; only its listener is left (`LoadingScreen` lines 118 to 140, dead code) | After a skip it can stay plain black for up to 6 s, then the drive starts even if the yard is not ready. Never timed in a real join |
| Parts of the car not attached | Done in Game v2009 | No commit since names a change to the car except `OutlineWhole` | Studio: read the car once |
| Inside visible, light flickers when it stops | Done in Game v2009 | Our lamp code is unchanged in `ArrivalDrive`; black glass is a model change, git cannot show it | Studio, after the new yard lights of R91 |
| Models and shaders load late | Worked on (R70 to R72, R89), motion's area | `AssetWarmupController` line 201 runs R89's quiet drawing for every place it loads, the yard first. The car is covered only if it stands in `BW_WarmHolders.SurfaceYard`, a list in Studio | Studio: is the car in that list; real join, phone |

**My branch, piece by piece**
| Piece | Verdict |
|---|---|
| `ArrivalDrive` in this branch | No longer fits. Main has all of it plus Ryan's changes. On a merge keep main's file |
| Larger skip plate for phones | No longer fits: taken out by Ryan's order (e018be2). Do not put it back |
| Glow on 91 lamp glasses (v2019) | [UNCLEAR] R91 built new street lamps. Count first: `lamp_glass.py check` must say 33 street and 58 flood |
| Flicker of the flood pole at x -14, z -70 | Not checked, needs Play |
| `car4`: round bumper corners, clean paint edge | Still needed, still fits by the code, not installed |

**Does `car4` still fit?** By the code, yes.
- The opening lines now wait for the car's `PrimaryPart`. That is `CarRoot`, which the swap does not touch.
- `OutlineWhole` sits on the model, the swap changes parts inside it. The light patches on the road are Beams on the light rig, not parts.
- `apply_lamps.py` cannot run as it is: it needs `ServerStorage.BackupR65`, which R72 most likely removed (it is not among the folders listed as left), and it does not change the body paint yet. Make a new `BackupR107` first.
- The body picture 119692185702558 is listed in `FloorTextureManifest` and `SurfaceTones`. A new picture means: run `ArtTools.WarmHolders.Build()` and `BuildTones()` in Studio, then pull both files. Never push git over them.
- My old copies in `BackupR65` (car of v1998, parked cars, 91 lamp glasses) are then gone from the place too. Undo for the lamps needs no copy: empty `EmissiveMaskContent`.

**First steps, only after the lead's word**
1. One look in Studio, read only: car parts, `PrimaryPart`, `OutlineWhole`, black glass, lamp count, which backups are left.
2. Play the start twice, graphics levels 10 and 21: fade of the skip button, length of the black after a skip, light in the car when it stops, outline of the car.
3. Then `car4` on all five cars, pictures from the saved place.

**Owner question:** still no answer in the repo. In practice Ryan's side has changed `ArrivalDrive` three times and the car once since 25 December. No save from me before an owner says so.

**Could not check:** everything that lives only in Studio (car model, lamps, skip button layout), the length of the black, a real join, phone, controller, two players, the published game.

## OLD, was running on, 25 December, from 11:22 AM (drive holds the Studio turn): the lead's last order
1. No flicker test, no search for the exact level. Write the flicker into `tasks/Note_for_Ryans_agent_2026-12-24.md` on main: level 10, left flood pole nearest the lift hall (x -14, z -70), light gone .17 s when `LightingTiersController` gives it its shadow, seen once (picture `saved/level10_walk/look7.jpg`, 35.76 to 36.02 s).
2. Six torch pictures of chrome and trim at 3 studs: `cams.py OUT parked tools/studio/r65/stills_close.json` in a playtest after both drives. Send them to the lead, decide nothing. `bar.py` was never run on the car (say so).
3. Lamp glass glows by itself, warm, colour of its own light (255,168,88), no white disc at level 10. No extra light, no script. ONE lamp first (`StreetLamp_R12` at -7.4, z -270), pictures at 21 and 10 from the ground at 15 and 40 studs; if right, all 21 street lamps of that kind, backup in `ServerStorage.BackupR65`, save. Flood poles (58 lenses, same paint 98170229548371) only if they have the same fault.
4. A line for Ryan's agent BEFORE the save.
- 11:32 AM: graphics mode back on Automatic. Six torch pictures taken: `tasks/r65_pictures/car2_chrome_trim_3studs.jpg`.
- 11:40 AM, cause of the black lamp glass: yard's kit (`ServerStorage.R55_Kits.Lamps`) glows with strength 3, but all 91 live glasses (33 street lamps, 58 flood lenses) have NO glow map any more. What dropped it is not known: `gen_rgb_swap.py` and `tex_swap.py` both copy it. A map set while Play runs does nothing (measured), it must be set in Edit.
- **11:39 AM: Game v2019 SAVED, not published.** All 33 street lamps and 58 flood lenses have yard's own glow map again, strength 1 (the weakest that reads as lit at level 21 from 40 studs; 3 is pale, 6 is white). Old lenses: `ServerStorage.BackupR65.LampGlass` (91). Undo: empty EmissiveMaskContent. Preload list rebuilt; Roblox has built 110 of 111 yard packs.
- **Count, read only: no other live part lost a glow map** (yard 91, all lamps; lift, Floors 5, 4, 3: none). It finds parts whose kit or backup in storage has the map (same mesh) or that carry the mark `BWGlowEmissive`; a part with neither would be missed.
- Likely cause [UNCLEAR]: all 91 carry the mark of `tools/studio/r55/gen_rgb_swap.py` (`R55OldColor`). The version in git keeps glow maps, so it was probably an earlier version of 22 December, before the first commit. Only yard can confirm.
- The white map 89658675689076 (uploaded 11:27 AM) is not used by anything.
- **Lead's last car order:** (a) smooth bend on the four bumper corners: written in `art/hq/kits/yard_car.py`, `chrome()`; needs a bake of `CarTrim` (after inside, before floor3). (b) ragged blue edge round the headlamp openings: cause is a comb of single pale pixels in the body's paint mask (`YARD/body/CarBody_Overlay.png`), not the shape. `art/hq/kits/car_body_edges.py` redraws only that line, no bake. Four of the eight parked cars use the same picture (live id 119692185702558, a fresh copy of 127320371177174, which is the local file; roughness 102522328692936).
- **HOLD (lead, 25 December, about noon): no new save in car, drive, skip button and yard until Chinmay has settled with Ryan's agent who owns them.** Do NOT take step 4 below (Studio turn, upload into the place, save) before the lead says so. Offline goes on: steps 1 to 3 (bake in its place in the line, `bar.py`, paint edge). What is saved stays: my save was v2019, 11:39 AM.
- **BAKED, 25 December, 3:40 PM: the set for the game is `Downloads/BlackWaterModels/R65_drive/car4`, NOT `car3`. Not uploaded, not in the game, nothing saved. Steps 1 and 2 below are done.** Stopped at 85% weekly usage; not on the resume list, because the rest waits for the owner question.
  - Picture, old beside new, Blender, 3.1 studs: `r65_pictures/car4_bumper_headlamp.jpg` (`car_pictures.py`, `join_car_pictures.py`). Bumper corner round, paint edge clean above and below the opening. Glow in it is lower than in the game, so the paint edge can be seen.
  - `car3` had ragged teeth on the lip of both lamp rings: the lip is only about 2.5 pixels wide and the new bends moved a texture seam onto it. `CarChromeRing` gives the rings 2.5 times the pixels; at normal size the teeth are gone, a faint roughness stays at three times zoom.
  - `bar.py` with main's repaired hidden-face count: 13 of 48 lines fail (`car2`, in the game now, 19). Six: no row in the table for the car. Four: sharp edges (chrome 56.8%, trim 25.9%) and coarse round parts (48.0%, 74.6%), known exception by the lead. Two: sharpness of chrome 44 (`car2` 49) and trim 24 (25), needs 128: old fault, needs a bigger texture. One: `verify.py` wants the brightest glow pixel near white, ours is dim on purpose; the rest of `verify.py` has therefore NOT run. Lamps, amber, tail lamps, plates pass everything else.
  - Next, only after the lead's word that the hold is over: step 4 with `car4`, then step 5 from the saved place.
- **Lead's order, 25 December, 12:55 PM (replaces the line order and the question in steps 1, 3 and 5 below):** the car bake comes right after inside's workbench; yard waits and does not use Blender before 3:20 PM. Clean paint edge on **all five cars** (answered: yes). Two pictures at 3 studs (bumper corner, headlamp) are made **in Blender**, not from the saved place, and go to the lead. **No upload into the place, no Studio change, no save** until the owner of car, drive, skip button and yard is settled. So after the reset: step 1, step 2, the two Blender pictures, commit and push after each, report, stop.
- **Not started at 12:56 PM, 91% usage.** The lead passed on Chinmay's "Exceed the limit"; the rule in CLAUDE.md counts only words Chinmay types in THIS chat. Goes on after the reset at 3:20 PM (on the resume list), or at once when Chinmay types it here.
- **PAUSED 11:52 AM at 72% usage (the rest would pass 75%). Studio is free, graphics mode Automatic, nothing unsaved. Next steps, in this order:**
  1. Blender line: after inside, before floor3. `bash tools/studio/r65/bake_car.sh C:/Users/chinm/Downloads/BlackWaterModels/R65_drive/car3` (waits until the PC is free; `asm.py` there is built already). Preview old beside new: `tools/studio/r65/bumper_look.py` on `car2` and `car3`.
  2. `bar.py` on `car3`. Shape numbers of the new model, every face: chrome 6,950 triangles (was 6,070), sharp 58%, coarse 51% (was 55%); trim unchanged 28% and 76%. The bend passes (9 degrees a step); what stays coarse on the bumper is its long rounded edge, 5 sides on .10 stud. Known exception by the lead's word.
  3. Paint mask is done: `R65_drive/body_edges/CarBody_Overlay.png` and `CarBody_Rough.png` (step along the edge 40.9 to 10.1, 1% of the picture changed). Upload with `kit_upload.py`. All five cars that share it (lead, 12:55 PM). Not before the hold ends.
  4. Studio turn: backup in `ServerStorage.BackupR65`, new Chrome and Trim set (`apply_lamps.py` shows how), new Overlay and Rough on a NEW SurfaceAppearance that keeps the glow mask 107235320380765, `WarmHolders.Build`, line for Ryan's agent, save.
  5. Two torch pictures at 3 studs from the saved place (`stills_close.json`: c1, c2), whole drive once with `compare.py`, `graphics_auto.py` in Play, read it back in Edit, release the turn.
- Usage: my stop stays 75% of the 5-hour limit and 85% weekly (repo rule), not 90%: only Chinmay can raise it, in this chat.
- The lens: MeshPart, Plastic, SurfaceAppearance, no glow map. `LightTower` and `Lamps` use Neon in the light's colour.

## Last turn, 25 December, 10:33 to 10:51 AM: Game v2016 SAVED (touch plate on the first skip button), NOT published. Studio turn released
- First skip button on phones: arrival's final numbers (plate 52, text 37). Seen on two simulated phones from the saved place, picture `r65_pictures/skip_first_phone.jpg`. Graphics mode is back on Automatic (read back three times).
- Films and logs in `Downloads/BlackWaterModels/R65_drive/saved`: `level21`, `level10` (drives, stills), `level10_walk`, `level21_walk2` (as saved), `level21_walk_hoodfree` (hoods without shadow, run time only), `level21_spot` (yard's spot, six visits), `try` (hood test).
- **The dark street lamp: cause = Roblox's graphics level, not a script, not a flicker.** At level 21 it looks dead every time (six of six visits: head 0, wall behind 0), at level 10 it is lit (head 25, wall 34). With shadow, without shadow (`BWForceTier` 3) and with a hood that casts none: no difference, so my first guess (its own hood blocks it) was WRONG. yard's three pictures were taken on Automatic: two match level 21 at this lamp (hedge 10, head 0, wall 0), the third lies between 21 and 10 (hedge 23, head 8, wall 24). Roblox changed the level by itself in between.
- Why it looks dead at 21: the light goes straight down as a true cone, so nothing lights the bulb and the hood, and the bulb has no glow of its own. All street lamps look like this at 21 (`try/levels.jpg`). arrival found the same border in the lift hall: lit at 12 and below, black at 14 and above.
- STILL OPEN: at which level each lamp flips (step 10 to 21 at one spot, about 3 minutes of Studio), the light jumps on the walk (`walk_pops.py`, being finished), sheets `car2_saved_*.jpg`, `compare.py` on `level21` and `level10`, report to the lead.

## Round 2 DONE (25 December, 6:35 AM). SAVED as Game v2009, NOT published. Branch pushed, NOT merged to main
Pictures in `tasks/r65_pictures`: `car2_drive.jpg` (round 1 beside round 2), `car2_barrier.jpg`, `car2_eight_sides.jpg`, `car2_parked_cars.jpg`. Taken in Play minutes before the save, same contents. The torch in the eight-side sheet is opened to 95 degrees so a whole side shows; the last picture has the real torch.
**Lead's answer (6:35 AM): car ACCEPTED, the black glass on the parked cars STAYS.** Left for the last Studio turn (name `drive`, 4th in line, after motion, inside, arrival):
1. `python tools/studio/r65/final.py install` (touch label + script, saves). The first skip button gets the same dark plate on phones as the ride's (plate 48, text 30 in 200,200,200, corner 6, padding 20, touch area 64 high = 48 px on the smallest phone: arrival's numbers, the final ones come by message before arrival releases the turn). Written and linted, NOT in Studio.
2. `python tools/studio/r65/final.py play C:/Users/chinm/Downloads/BlackWaterModels/R65_drive/saved` (run in the background, about 6 min): whole drive and gate drive at level 21, then 10. Then `compare.py` on both folders (lamps in view must be 0) and `console.txt`.
3. `python tools/studio/r65/final.py phone OUT "Samsung Galaxy A16" "iPhone 16"`.
4. Graphics mode: a script cannot set the saved mode back, only the Esc menu can. `final.py play` runs arrival's `graphics_auto.py` as its last step in Play and reads it back: all three values must say Automatic. The Settings tab is clicked at 410,39 (view 1106 x 764). The joined tool has not run in Play before: look at its output, else by hand (Esc, Settings, Graphics Mode).
5. Release the turn, sheets `car2_saved_*.jpg`, final note, push, report.
- "Rear, low", red smear beside the right rear lamp: looked at. It is the wall of the lamp's own recess, lit by the light point behind the lens (same place in two runs, absent before the point moved inside). No loose part, left as the lead said.
- Only noted for later: real phone, two players, controller, published game.

### PAUSED 25 December, about 6:50 AM, usage 75%. On the resume list (reset 10:20 AM). Left the Studio line: join again first
Nothing of mine is in Studio since v2009. Order after the reset: ask arrival for its final plate numbers, build the walk counter (below, offline), then ONE Studio turn: steps 1 to 5 above, then the walk.

**6. New order from the lead (6:45 AM): lamps that switch on the walk.** From the parked car along the road to the gate, through it, to the lift hall, at walking speed, turning round once at the gate, levels 10 and 21. List every lamp that switches in view, with its cause (distance, light budget, flicker script), and the smallest fix. Do NOT change `LightingTiersController` (Ryan's agent's file).
The case that started it (from yard): `16_Approach.RoadLamps.StreetLamp_R12`, Lens at x -7, z -270 (authoring), SpotLight range 46, shadows on. In Play, camera (1.5, 25.4, -290.4) looking at (0, 28, -250), Automatic level: dark at 06:38:46 and 06:38:58, lit at 06:39:11. Pictures on this PC in the main folder: `art/hq/out/yard/gate_old/g40_torch.jpg`, `gate_new/g40.jpg`, `gate_new/g40_torch.jpg`.

Known so far (read in the scripts and in Edit, NOTHING measured in Play yet):
- In the two dark pictures the bulb and the wall behind are dark too, so the whole light is missing, not only its shadow.
- No script turns a yard street lamp off on foot. `ArrivalDrive.cullFor` does it only while a drive runs (lamps over 170 studs from the shot's cameras) and `lampShadows(nil,false)` turns them on again at the end. To check: that this really happened before 06:38:46.
- `LightingTiersController` writes only `Shadows`: of 76 lamps with shadows in the yard the 6 nearest within 110 studs keep them (level T1), checked every .25 s. The rule "nothing changes while you look at it" exists there, but only for Level5 (`SEAMLESS`), the yard is left out. It also drops to T2 or T3 by itself after 10 s of slow frames, and then nearly all shadows go at once.
- Not the flicker script: only six parts carry `Flicker` (three `Lamps/Tube` or `Lens` near the hall, two `Workshop/HighBay`, the flare), none on the road or at the gate. `FixtureController` dips by 12 to 16 percent at most.
- The yard is streamed as Persistent, so a late part is unlikely.
- Two guesses left, both [UNCLEAR]: Roblox itself draws only so many lamps, by graphics level and distance (Automatic level was on, about 100 lamps in the yard), or the tier changed between the pictures.

How to measure:
1. Standing at yard's spot for 40 s: every .25 s log Enabled, Shadows, Brightness of the lamp, its parent, `workspace` tier, `settings().Rendering.QualityLevel`, frame time. A picture every 2 s. Then `BWForceTier` 1, 2, 3 and levels 10, 21: which change makes it dark.
2. The walk with film. Scripts cannot see what the engine leaves out, so: a clock as black and white squares in a corner of the film, and per frame the screen place of every lamp within 250 studs with a free line of sight. Then the brightness of the patch at the lamp and on the ground under it from the film. A jump with no script change = the engine.
3. The gate opens only with the key card after `GateDriveDone` (`YardGateOpen`, `GateOpenedAt`). The hall's `EntryBarrier` opens after `GateClosedAt`. arrival's `walk.py` moves the real character along a line.
Helpers (read only, Edit): `yard_lamps.luau` (all lamps, flicker marks, lamps near the gate), `gate_lamp_parts.luau`.

| Asked | Cause | Now |
|---|---|---|
| Glass: brown stripes like curtains | Paler areas between the water runs, lit by the street lamp; surface too rough, so a lamp shone over half the screen | Near black everywhere, small drops (one tile 4 studs), few thin runs, roughness .09: a lamp is one small spot |
| Headlamps float | Flat discs in front of the ring | Lens .09 behind the ring in a dark bowl, ribs, bright middle, warm. Glow on ring, grille, wing and bumper is an emissive mask, so it moves with the car |
| Red patch on the boot lid | The rear PointLights hung behind the lid and mirrored in it | They sit inside the body (z 7.62). Red light only on the bumper top and the road |
| Loose parts | Both plates stood off the body, rear cells before their recess, guards hung below the bumper | `--gaps`: 0 of 180 pieces further than .02 stud from a neighbour (was 2 groups). Seen from eight sides and low |
| Grey triangles on the road | **The beams stood on edge**, half sunk into the road. A beam is as wide as its attachments' Y axis, so an unturned attachment gives an upright fin | Turned by 90 degrees (`FLAT`), one soft picture per lamp, warm, fading out |
| Skip button on touch | 22 px on small phones | 48 authored px, worked out as 36 px on the smallest phone. NOT seen on a touch screen |
| Parked cars | See-through glass (.42), seats visible | Same black glass on all eight, seats out |
Numbers of the last full run (`Downloads/.../R65_drive/r2c`) beside round 1: lamps switched in view 0 and 0; largest offset of a part .0041 and .0041 stud; `CarRoot` 0.00 behind; middle frame 17.1 and 17.1 ms, slowest 1 in 100 27.8 and 29.5 ms, worst 50.3 and 53.7 ms (graphics mode Automatic now, 21 then). No script errors of ours.
Script in Studio = git: 47,636 characters, hash 835999430.
Undo: `ServerStorage.BackupR65.Replaced_ArrivalCar_v1998`, `Replaced_ParkedCars`, script text of 1e330b2, glass ids of round 1 in Downloads `R65_drive/carglass_ids_v3.json`.
NOT tested: phone and touch button, two players, controller, published game, slow PC, the walk from the parked car to the lift.
Trim texture is 31 to 57 px per stud, under the bar's 128 (as before, one 1024 sheet for the whole car). It does not show at 3 studs because the trim is plain chrome and rubber.
Tools: `cams.py` (stills in a running playtest, torch, parked cars), `apply_lamps.py`, `apply_parked.py`, `bake_car.sh`, `stills2.json`. The bake stopped at 1:36 AM was complete after all: only its preview pictures were missing.

## Round 1 (25 December, 1 AM)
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
