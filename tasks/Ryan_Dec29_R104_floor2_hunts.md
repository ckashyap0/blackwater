# R104: Floor 2, a Marty who is a threat, set pieces, three new jobs, the reservoir (Ryan, Dec 29)
Ryan: "his scares are kinda stupid, I can just freely do it" and "make it look like an underground reservoir even more".
- **Hunt** (`Floors.MartyF2`, `Config.Level2.Hunt`): the walker in the reflection is gone. He bursts up out of three pools, each closer, leaps out and chases on
  all fours (17 a second, 8.5 s, wide on corners, jumps the baffle walls). Walking or standing = caught. Sprinting, the stairs or a side room = safe. Max 4, 42 s apart,
  asked for by `WantHunt` (after 2 and 4 pillar lamps, 2 breakers, 2 samples).
- **Set pieces** (`Floors.F2Cues` = when, `Utilities.F2Scares` = the paths, `Utilities.MartyF2Client` = draws): Ring, Hop, Cork, Shadow, Arches, Under, Lamps, Wheel.
  Once a run each, never two at once. `F2Freeze` (attribute on the floor, Studio only) holds one moment to look at.
- **New stages**: Cracks (after Pillars), Breakers and Samples (after Chlorine). Control lines C2 changed, C3 new. "RUN" is `StarterGui.ClearwellWord`.
- **Art**: kit 3 (`art/r101/kit3.py`, `build3.py`; meshes in `ServerStorage.BackupR101.ClearwellKit.Kit3_R104`): arches round three walls, tide marks, open grating, access
  shafts with cold light, roots, lime, chains, a punt, silt, rubble, sample posts, test bench, clamps. Change `Floor2Builder`, build, swap.
- Backups: `ServerStorage.BackupR104` (old Level2 and scripts).
- Debug: `L2:Hunt`, `L2:Scare=<name>`, `L2:Do=BW2Crack1` and so on.
- Checked in Play with one player: all 12 stages, all 8 set pieces by their own cues, hunts (catch, escape by the stairs, wall jump), 7/7 checks. Not checked: 2+ players, phone, controller,
  by ear, a real person sprinting.
