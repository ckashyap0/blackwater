# R105: Floor 2, how he crawls, scarier, more hands-on jobs (Ryan, Dec 30)
Ryan: "make sure the animations are crisp, spider Marty looks so weird", "make everything scarier", "neat, no mistakes". Ideas picked from his ChatGPT brief.
- **Crawl** `Utilities/SpiderGait`: no baked cycle. Every hand and foot is planted on a point of the surface and stays there; joints are solved from those points. Floors, walls, roofs,
  pillars (`round`), rims (`grip`), leaps (`air`). Measured in `ServerStorage.ArtTools.SpiderSheet` (Studio only, contact sheet and numbers): planted hands move .001 a frame on flat
  surfaces (.2 at worst on a pillar), no joint flips. Used by Floor 2 only; Floor 3 keeps its own.
- **Set pieces**: new Embrace, Escort (they answer what the player does), Rails (nobody to be seen), Tug (winch), Above (breaker 3). `F2Cues.Plan` draws 7 of 11 cues a run.
- **Dread without him** `Utilities/F2Dread`: Hush (third pump), Trip, the empty samples, quiet tank noises, lamps go down near him.
- **Jobs**: Cracks are fit + tighten twice; Breaker 2 needs a fuse from the box on a pillar, Breaker 3 throws itself out once; new stage Intake (hand winch, pulls back once). `Utilities/ClearwellProps`
  moves the winch and the pumps' wheels. Kit 4: `art/r101/kit4.py`.
- **Hunt**: bursts up at the pool's rim, hands first. **Ending**: he comes along the corridor's ceiling, 7.4 a second.
- Not taken from the brief: pressure gauges that push you back (Ryan's rule), reflections of the player, draining one pool, a glass window.
- `MobileLayout` had lost its closing brace in an open Studio editor tab and the game could not start. Put back exactly as in git.
- Backups: `ServerStorage.BackupR105`. Debug: `L2:Scare=Embrace|Escort|Tug|Above|Rails`, `L2:Do=BW2Winch|BW2Fuse`.
- Checked in Play, one player, jobs by debug commands: all stages to the results, a catch and game over, drowning, 8/8 checks, 60 fps on the PC. Not checked: 2+ players, phone, controller, by ear,
  a real person's time for the floor.
