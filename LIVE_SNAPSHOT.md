# Live script snapshot, 2 January 2027, about 10:50 AM

**Do not merge this branch and do not sync it with Rojo.** It is a safety copy: main as of `6add5bd`, plus 80 scripts copied from the Game place (version 2359) because Studio is ahead of git. Every copy has the same length and checksum as the live script. Nothing in Studio was changed.

- 62 scripts differ from main, 18 exist only in Studio (`BW3Stride`, `BW3Motion`, `BlackWaterFilm`, `DarkClose`, `F2Beats`, `F2Sound`, `F2Strange`, `GrabCut`, `HorrorFx`, `LeakFX`, `MartyBody`, `MartyBreath`, `MartyExit`, `HandProp`, `FreeRevive`, `Floor4Security` with `Feed`, `SinkEffects`).
- Most of it is Ryan's side's rounds R107 to R112 (Floors 2 and 3, grabs, effects, revive), not pushed yet. Ryan's agent pushes them to main, not we.
- `HazardController.SinkEffects` is a child of `HazardController` in Studio. It lies in `places/game/live_only/`.
- The main Floor 4 scripts (`Level4Floor`, both `MartyFloor4`, `MartyF4Core`, `MartyF4Scares`, `F4ScareSync`, `Config.Level4`, `InteractionService`) are the same in Studio and on main.
- Compare: `git diff origin/main origin/claude/live-snapshot-2027-01-02 -- places/game`.
