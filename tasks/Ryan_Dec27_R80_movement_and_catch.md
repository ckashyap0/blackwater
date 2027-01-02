# R80 (2026-12-27, Ryan's agent): how he moves, the catch, noticing you, the lift

Game place only. Saved, not published. Old scripts: `ServerStorage.BW_ScriptBackups.BackupR80a` to `BackupR80d`.

- **Movement** (`F3Figure.GaitPose`, `C:Run`, `MartyF3Client.runStep`, `follow`): the walk goes through its keys on a curve, all three gaits carry Floor 4's body layers (arms, hips against chest, step bob), all start on the same foot, and the walk is re-timed (`BEAT`) so the sole slides about 8 % of the way. Between server updates he keeps a speed of his own. He breathes, his head leads, and he steps when he turns on the spot. Every scene that uses `Gait` or `Run` gets this.
- **Catch**: 3.6 s, 2.8 s out of a locker. `MartyF3.KILL_SECONDS` / `KILL_CLOSET` must equal `MartyF3Client` `CATCH.len` / `CATCH_CLOSET.len`.
- **Walking off** (`MartyF3:_Notice`): in front of him he sees you at once. Behind him it adds up from being in the open, looking at him, moving and being near; leaving a locker within 48 studs starts it at .6. He stops .7 s, turns, and hunts. After he gave up on somebody he could not reach, he ignores this for 20 s (`noReach`).
- **Lift** (`_AllAboard`, `MF3VanishAt`): once every living, standing player is in the lift he stops, looks in for a second, the light dips and he is gone. He returns if someone steps out (at least 6 s later).
- **Which scares** (`F3Scenes`): `Pass` and `Runner` each in about 1 run in 3 (`RUNS`), `Pass` only after five others. The newer ones may play twice, 170 s apart with four others between. Shorter rests in `F3Pacing`.
- **Wave** (`F3Fresh` Twin): redone from the elbow.

Checked: Level3Checks 31/31 (two new, with four stand-in players); in Play he noticed, turned, hunted and caught; the lift; ten different scares in 3.5 minutes with no Pass or Runner.
Not checked: real players together, phones, sound by ear.
