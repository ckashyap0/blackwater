# R101 (Dec 29): Floor 2 from zero, THE CLEARWELL (Ryan's agent)
Ryan: "it needs to get redone fully", "make a theme around it and stick with it", "visibly have the elevators connected", "roughly the same size as floor 3 maybe slightly bigger". No key hunt here: Floor 1 is his 3-keys idea.

**Theme:** the underground tank where the town's clean water waits. HE IS IN THE WATER: you only see him in reflections.

**Size:** 89,360 sq studs of floor you can stand on (Floor 3: 87,376). Tank 304 x 264, 120 columns, two baffle walls = three lanes, chlorine room off lane 3 (east), pump hall at the far end of lane 2, one stair at the west end of the gallery.

| Part | Job | Scare |
|---|---|---|
| Arrival | Answer the intercom (the rule: see somebody in the water, stand still) | none, too clean |
| Drain | Two valves on the gallery | he walks past under the full tank, stops, turns his face up |
| Pillars | Four lamp switches, any order | he walks the reflection. Moving over him for .55 s = caught. Still = he waits 3 s and leaves |
| Chlorine | Find the leaking cylinder of five (hiss, vapour), shut it, pull the lever | 9 s of dark, the shower runs, he stands in it by the only door |
| Pumps | Four pumps in the card's order. A wrong one only coughs | none |
| Climb | The tank fills: 64 s to chest height. Caught by it = wake on the gallery, unhurt | he stands under the surface looking up |
| Outlet | Two wheels held together (alone: one after the other) | |
| Lift | Get back | water goes black, he climbs up the gallery and over the rail, lamps die as he walks you to the lift. Safe inside it |

**How it works:** the pans in the floor are windows into a mirrored tank under it (columns and lamps built upside down), so he is a real figure standing upside down below. Server `Floors.MartyF2` publishes F2From/F2To/F2At/F2Dur/F2Mode; `Utilities.MartyF2Client` draws him. He only waits or takes somebody where he can be seen (`inPan`).
**Pay:** floor 75 coins, hidden piles on (31 spots).
**Joined to the lift:** same doorway pieces as Floor 3; `ShaftLink2` is the shaft from Floor 3 down to it (Studio only, like the others).
**Backups:** `ServerStorage.BackupR101`: old `Level2`, `Level2_R50` (Chinmay's), old scripts, the kit, the old shaft pit.

**Tested (Studio, one player):** rode down from Floor 3, every job, the leak, a wrong valve, washed up, caught on the tank floor, caught on the last walk, safe in the lift, 60 fps on Ryan's PC, no script errors, 4/4 Level2Checks. Jobs were finished with ElevatorDebug, not by holding E.
**Not tested:** two or more players (the wheels need two), phone, controller, sound by ear, a hand-played run. Escape time is worked out from the walk speed (about 42 s), not timed by hand.
**Known:** there is no Level1 in the Game place, so after Floor 2 the run ends on the results screen. It was like that before this round too.
Not published.
