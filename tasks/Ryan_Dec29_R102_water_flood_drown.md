# R102 (Dec 29): Floor 2 real water, the flood, drowning, Marty's movement (Ryan's agent)
Ryan: "PERFECT water physics", "at the end it floods FAST and you can drown in the black water", "vignette closing our screen when we drown", "fix any weird looking animations", and of the pools "I don't know what it is, make it much more realistic".

- **Water:** `Utilities.ClearwellWater`. Terrain water, written per client in 4-stud cells with part-full cells (level is exact, .6 ms a write). `Level`/`At` are shared: the server wades and drowns people with the very heights the clients draw. Swimming is off on this floor: your feet stay down. The old flat sheet and pan sheets are gone. Edit has water in the tank too (at the authoring offset; cells are kept in the place).
- **New stage `Door`** (between Outlet and Lift): wheels done -> water black, flood door drops (1.2 s), tank over the deck at 5 s, over your head at about 17 s. Four turns of the FLOOD DOOR wheel open it; the flood then runs down the corridor at 15 studs/s, thin by the lift. Nobody left on the wheel's side: the door gives way after 3 s.
- **Drowning:** 7.5 s of breath (`EHAir` 1..0), back 2.5x faster in air. Then `Damage` sourceId BlackWater, Attack, lethal. Extra Life or Downed: carried to `DrownCheckpoint` by the lift.
- **Screen:** `StarterGui.DrownView` (authored rings), driven by `Utilities.DrownView`. Under water: short fog, UnderWater reverb, low rumble.
- **Marty (`MartyF2Client`):** one mover (heading and legs from the studs he really covers, turn speed capped), every pose blends from the last, head turns at neck speed, fades instead of popping. Walk 7.4 -> 5.2 (his feet skated). The climb over the rail is gone: he rises out of the black water, nearer with every turn, then wades after you at 5.6.
- Tuning: `Config.Level2.Flood` and `.Rise`. Backup `ServerStorage.BackupR102` (scripts before this round).
- **Tested:** 5/5 Level2Checks, one player: flood, drown to death, back by the lift, the door giving way alone, corridor flood, lift safe, water cleaned up after the floor, no drift, no script errors. Jobs finished with ElevatorDebug.
- **Not tested:** two or more players, phone, sound by ear, turning the wheel by hand, his movement on video.
Not published.

# R103 (same evening): the drowning screen and swimming
Ryan: "make the vignette effect better", "add a swimming animation".
- **Screen:** `StarterGui.DrownView.Root` has two authored layers, `InkA` / `InkB` (our own pictures, art/r103, images 128018099505468 and 83552565265725), ragged black water that turns slowly both ways and tightens with the heart (at most 2.3 a second). Colour drains, slight blur, a gasp when you come back up. `Utilities.DrownView`.
- **Swimming:** `Utilities.SwimPose`. Water to your chest lifts you up to 2 studs off the floor (`EHFloat` on the Humanoid, added in `CrouchPoseController`), plays the avatar's own swim animations, and every swimmer leans into the stroke. `EHSwimming` swaps the walk bob for a slow stroke (`WalkEffect`). The water still closes over you, about 5 s later than before.
- Backup `ServerStorage.BackupR103`. Tested with one player: swim, drown screen, corridor, lift, all put back after. Not tested: seeing a friend swim, phone.
