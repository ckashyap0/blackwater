# R86, Dec 28 (Ryan): the window, and scares that get seen

Game place only, saved as v2215. Lobby unchanged. Nothing published. `Level3Checks` 35/35.

- **Window** (`F3Slow` X.Window): while the bypass wheel is held Marty walks past behind the glass. On the second turn he runs in with glowing eyes, screams, pounds the pane and runs off. `hammer()` works the arm from its joints; don't aim the wrist straight above the shoulder with a "down" pole, because the elbow flips out sideways. `H.unit` drops height, so use `.Unit` for 3D directions. Each blow adds a tiny `SetPieceFX.Shake` (34 stud range, off with reduced motion).
- Built for it: `Level3.R86.ChamberView`; wheel and stand turned to face it (`R86From`); old `WallS` in `ServerStorage.BackupR86`.
- **Seen scares**: a scare seen under .4 s does not count and comes back (`F3Scenes`, `F3Pacing`). Waiting scares get a lamp and a knock. Sound-only ones are off.
- **Bins**: 7 permanent ones (`F3WasteCan`). He rises out of one and goes back down, no smoke.
- Disappear effect about twice as quick. Modelled eyebrows on the scare rig only. New hatch ladder frame.
- Art scripts: `art/r86`.

Not tested: 2 to 4 real players, phones, sound by ear, a full normal run start to finish.
