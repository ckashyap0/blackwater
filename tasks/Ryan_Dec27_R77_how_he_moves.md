# R77 (Dec 27, Ryan): Floor 3, how he moves, never vanishing, the locker hand

Saved in Studio (Game place). NOT published. Lobby untouched.

**New module `Utilities.F3Moves`** (one move each, once a run): Slam (hits the lab window from outside), Wrap (round a bulk tank on all fours), Plunge (head first into a filter bed that still has water), Swing (hand over hand along the concourse pipe), Flip (throws a trench grate open), Spill (out of a crawl duct), Lanes (wall, ceiling, wall through three dips of the lamps), Drift (slides round a corner), Barrel (a drum rolls out), Turn (you look back, he goes straight up).
Removed: Cross, Tilt, Edge, Nearer, Walkoff, Hole and the unused old scenes (Ceiling, Behind, Gas, Glass, Pool, Breaker, Hatch). He now runs in two scenes only (Pass, Runner) and in the hunts.

**He is never taken away while you can see him** (`F3Gone.Unseen`, `F3Gone.Out`, `F3Gone.Leave`; `c:gone(him)` uses them). He goes on by himself, by a path if he has to, until nothing of him is on your screen. `c:gone(him, true)` only for black, under water or up in the dark.
Server: a hunt on two legs ends with him walking off (`MartyF3:_WayOut`, `_Watched`, `d.leaving`), hidden players count as eyes. Step out too soon in front of him and he comes back, once. Only the crawler still climbs to the roof.

**Lab**: he also comes if everybody is already in a locker when the machine stops.
**Locker** (`F3Closet`): his palms are on the real door edges, he lets go before he is past them, then reaches for you. Nothing is raised while the doors are shut. Under a table he drops onto his hands and crawls in at you.

**Studio changes**: `LabWindowGlass` transparency .35 to .78 (`R77Was`), one `F3BottleCrate` moved 6.2 studs from under `Table_BreakersE`. Originals in `ServerStorage.BackupR77`; scripts in `BW_ScriptBackups.BackupR77` to `BackupR77g`.

**Checked**: Level3Checks 26/26, no script errors. Live director: 9 different scenes in about 190 s, no repeat. Filmed: all ten new moves (the last Lanes and Barrel tuning was not filmed again), locker and table catch in slow motion, prowl and exit, lab start to finish. **Not tested**: two real players, phones, sound by ear.
