# R83 (Dec 28): the gripping hand, smooth movement, and scares that may not stop

Ryan: "have one of his hands look like it's gripping to the wall"; "when he looks upside down and smiles don't have his arms out, also fix his shoulders"; "fix glitched frames, unsmooth movement, and make sure every scare is on the player's feet: frightened".

- **Closed hand**: the rig has no finger bones, so `art/r83/grip_hands.py` bends the fingers in his own body mesh (left and right). In game: `ReplicatedStorage.MartyStages.GripHands`, asset 83449193528853. Use `MeshPart:ApplyMesh` on his Skin part. A part swapped in its place is not joined to his bones and its arms do not move.
- **Plank**: he waits hidden behind the corner, side on; the hand comes round first and shuts; needs a flat face turned towards you (normal dot > .3).
- **Grip** (new): only the hand. It goes when you have looked at it.
- **Over**: arms straight down his sides, shoulders level.
- **C:rush** (F3Scenes): a breath of silence, then he is at your face, smiling, both hands up; black; one breath behind you. `C:hot(p)` decides: never the first scare, at most once in 75 s. Used by Chair .45, Swing .45, Plank .45, Turn .4, Echo .4, Over .35, Twin .5. `F3Scenes.Hot = true/false` forces it in tests.
- **Smoothness**: his head, hands, hips and feet were measured every frame in each scene. Swing jumped 3+ studs at each hand change (now one unbroken line, shoulders turning); the dive jumped under water; the chair snapped round; Turn started at full speed; the crawl keys were joined by straight lines (now a curve). Wrap stops half way and finds you.

Checked: Level3Checks 35/35, no script errors, scenes measured and most filmed, a live run. Not checked: sound by ear, more than one player, phones.
Backups: `ServerStorage.BW_ScriptBackups.BackupR83a-e`. Saved, NOT published.
