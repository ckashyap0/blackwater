# R84 (Dec 28, Ryan): sounds, the poof, HIDE, the lift, the table

Game place saved v2197. **Not published.** Lobby untouched. Script backups `ServerStorage.BW_ScriptBackups.BackupR84a..d`.

- **HIDE**: at most 3 a run (`MartyF3` MAX_SCENES). The lab one always comes; two more are dealt from `M.Plans`: 1-5 s after a job (`Config.Hunts.Wait`) or 11-24 s into one (`Hunts.Mid`). He starts 34-36+ studs away. `Real` and `Voice` count toward the 3.
- **Outlines**: while he is about (not on the last run) the task outlines fade out and the 4 nearest hiding places fade in: `ObjectiveController:_Shelters`.
- **Catch**: the one he has goes straight to black and the face (`CATCH_MINE`); everybody else still sees the grab (`CATCH`).
- **Lift**: all aboard = he vanishes in mid stride, wherever he is. One foot out (`_Return`) and he forms 17-60 studs off, further from the lift than you, .25-1.35 s later. No word. HE'S BACK is said once.
- **Lost interest**: `_Graced` hid everybody within 30 studs of the lift. Not on the last run any more.
- **Floating on the stairs**: he was drawn ahead of the server's position at the server's height. `follow` now takes its height from the stair; `_MoveTo` snaps to the real floor.
- **Table catch**: `F3Closet` S.low. Shoes planted, one fold down, no part of him through the table, then the grab and the roar.
- **Sounds**: `Config.MartyTakes` = 4 group audio assets (steps 130724517440996, nails 77380653864987, voice 101692877499814, fx 125742013891652), made from code by Ryan's ChatGPT, levelled by `art/r84/master_sounds.py`. Play them only through `MartyNoise`. `roarc` (catch roar) is uploaded but NOT wired: Ryan has to approve it first. Steps go from barely there at 90 studs to on top of you (`MartyRunSteps.Full`).
- **Poof**: `MartyGlitchFx` shape / after / Bleed. Floor 4 uses the same Vanish and Appear, so it changed there too.
- **Scares**: shorter rests (`F3Pacing`), more LOVED ones; `unease` in `F3Scenes` = running, nails, far screams with nobody there.
- **Railing**: `Level3.00_Kept.Stairs.StairRailTies` joins the yellow stair rail to the grey walkway rail, both sides.

Checked: Level3Checks 35/35; a 155 s live run gave 7 scares, no script errors, 6 of 8441 frames under 20 fps. Not checked: sound by ear, real multiplayer, phones, Floor 4 by eye.
