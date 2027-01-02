# R81 (2026-12-28, Ryan's agent): Floor 3 feels staged, so the scares have consequences

Game place only. Not published. Scripts: `ServerStorage.BW_ScriptBackups.BackupR81a` / `BackupR81b`. Old dose screen: `ServerStorage.BackupR81.Dose`.

- **Real ones** (`MartyF3:Real`, `C:real`, `Level3Windows:_Real`): after a scare the screen it played on may ask the server for the real Marty. At most 3 a run for the crew, 95 s apart, only from the samples to the bypass, only in the hall, never within 14 studs of anybody, and he looks at you for 1.2 s first. The longer it has been calm, the likelier.
- **Uneven gaps** (`F3Pacing.rest`): 3 to 8 s about one time in four, usually 15 to 32 s, now and then 45 to 80 s.
- **One place** (`F3Traces`): remembers where he was last seen, walks him on from there, and lets some of it be heard: steps that stop when you look, a breath, a knock, a lamp that sags, the room going quiet. Nothing comes of these. New sightings stay within 95 studs of the last one for 75 s.
- **He learns** (`_Learn`, `_Suspect`, `_CheckStep`, `_Heat`, `_Habit`): the 2nd hunt somebody uses the same hiding place he stops at it and listens; the 3rd he opens it. He also searches the part of the hall the crew walks through most.
- **After the samples** (`labAt`): it gave up for good if nobody was in the lab during 25 s. Now it is owed: he comes into the lab, or looks for the crew in the hall if everybody left. The scare at the lab door could be struck off by one false start (`F3Pacing.seen`); fixed for every scene. That also means scenes can now really play twice, which R80 said but never did.
- **Lift**: when the last player is in he goes in on himself, black (`MartyGlitchFx.Vanish`). If he was far off he first forms in front of the doors. Nobody can bring him back within 38 studs of the lift; past that he forms further out than the player and hunts after 1.15 s (`_Return`, `MF3FormAt`).
- **Torch** (`F3Fresh` Torch, `F3TorchHold`, `EquipmentController`): he takes the real torch out of the hand, holds it under his face, gives it back.
- **Twin**: no wave. You stop, he stops, then he walks on by himself.
- **Samples**: four shapes (hand, face, eye, man), three dealt per run, one per tap (`JarShape`).
- **Dose screen**: paper log, today's line boxed, a bar for the dose. Authored in `StarterGui.F3Tasks`.
- **Floor grate and lab window** come first when their place is right.

Checked: Level3Checks 35/35 (four new). In Play: he came into the lab after the samples and the door scare followed; the lift (forms, vanishes, returns past 38 studs, hunts, catches); the torch on film; 7 different scares in about 3 minutes picked by the game, two of them turned into real hunts; the three job windows open.
Not checked: real players together, phones, sound by ear, a finished turn of the two new sample shapes, and the third-time locker opening outside the automatic check.
