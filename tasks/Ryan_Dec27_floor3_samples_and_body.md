# Ryan's agent, 27 December (R69): water samples, filter order, Marty's body, ladder, loose parts

Saved in Studio (Game), **not published**. Level3Checks 23/23 in Edit. Studio Play does not start on Ryan's PC: **not played with a real player yet**.

- **Marty's body**: `MartyStages.PeekRig` Outfit 116863771983699 and Skin 98980828689012 (`art/r69/marty_body_build.py`, checked against the real crawl, rise, crouch and hang poses with `render.py`). Hips and sleeves bend as one cloth, the inside of the cloth exists. Backup `ServerStorage.BackupR69.PeekRig`.
- **Quick, not staring**: Pool grabs over the rim at you, Shower turns and runs at you as wet prints, Friend ducks behind, Ladder lets go sooner, Breaker drops into the bed (`F3MoreScenes`, `F3Scenes`). `MartyF3` Appear waits 1.1 / .8 s (was 1.7 / 1.1).
- **Water samples**: tap opens the bottle window (`Level3Windows` Jar1-3, `F3WindowController:_JobJar`, panel `F3Tasks.Window.Body.Jar`, `Config.JarShapes` from `art/r69/jar_shapes.py`). Turn it until the specks make a hand, then a face. No timing. Server checks the angle.
- **New sinks** `BW5_SampleStation` (138107686494502, `art/r69/sample_station.py`), picture 98688101536367. Old ones in `BackupR69`.
- **Filters** in board order, new order each run; wrong one is refused, nothing opens again; outline goes board -> open filters.
- **Ladder**: no turning, a tap is enough, works after the floor is done (it went dead then: that was the bug).
- **Outlines** of finished jobs fade over .9 s, also right in front of you.
- **Loose parts**: `06_Props.R69_Joints`: 12 mezzanine column heads, the sludge screw's motor mount, skip lugs, fume hood sash.
- Studio is newer than git for `F3Scenes`, `MartyF3`, `MartyF3Client`, `F3Anomalies`, `HideSpots`, `Config.Level3`, `HazardController`, `FiltrationController`: never push the git copies.
