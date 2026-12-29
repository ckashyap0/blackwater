# R91 (Ryan, Dec 29): teeth, yard and lift hall, ladder climb
Saved in Game v2242. Not published. Lobby not changed (name tags were already on there).
- Mouth: `MartyStages.PeekRig.Teeth` is a new skinned mesh with 1K maps (gums, tongue, second row). Source `art/r91`. `PeekRig.Face` has the upper lip's bone weights smoothed (EditableMesh); the roar lifts the lip less.
- Climb (`F3Abstract.LadderPose`, used by `F3Down` too): each hand and foot holds a real rung, fists mesh, forearm turns with the hand (`F3Figure:Arm(..., roll)`). Server `DOWN_T` 2.05.
- Yard: `SurfaceYard.22_R91`. Models from `art/ryan_f3kit/props_x.py` plus existing Floor 3/5 kits. Old parts: `ServerStorage.BackupR91.Yard`.
- Pump rail colliders and old pipe colliders in `04_PumpHouse.PumpSkid` are off (`R91Collide`).
- Tested: Level3Checks 35/35, climb and leap played in Studio solo. Not tested: 4 players, phone, published game.
- R92: on the hatch ladder his arms and legs crossed over (left/right mirrored); fixed, knees out to the sides. Checked in Edit, not in a playtest.
