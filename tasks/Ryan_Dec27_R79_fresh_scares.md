# R79 Floor 3: nine new scares, his ears, coins, fixes (Dec 27, Ryan's agent)

Game place only. Lobby untouched. Saved in Studio, NOT published.

## New
- `Utilities.F3Fresh`: nine scares that answer what the player does, each once a run: Drum (creeps up while you are not looking, he is in it), Chair (rolls past
  turning, his face never leaves you), Rewind (backwards, to and fro like a tape), Torch (a second hand on your torch), Echo (one step too many each time you stop),
  Over (upside down where you work, learns to smile after you look, goes back up), Twin (does what you do down the hall, then waves),
  Plank (comes out from behind a corner lying in the air, then his head turns the right way up), Under (walks at you and on down a stair that is not there).
- Voice: `Utilities.F3Voice` reads only the loudness of the player's own microphone (AudioAnalyzer.RmsLevel) and sends 1 (loud) or 2 (shouting) on `Level3Task`.
  Server: `Level3Windows:_Voice` (rate limit), `MartyF3:Voice`. Hunting: he goes to it; shout twice in a locker near him and he opens it. Away: enough of it brings him.
  Tuning `Config.Level3.Voice`. Needs voice chat; everybody else is unaffected. Nothing is recorded or sent but the number.
- Coins: `Level3.CoinSpots` (31 places); `CoinStashes` puts 9-10 piles of 25 on Floor 3 like Floors 5 and 4. (The 2 piles by the anomaly beats are extra.)

## Changed
- Out: Peek and Beside (stuck to the side of the screen), Drift, Lanes and Spill, and the anomaly beats climber and swimmer (`Config.F3Anomalies.Never`). One crawl a run is
  left, Wrap (round the tank), and it ends hidden behind the tank. The transparency fade is gone: a see-through body drew its own inside and looked like two flickering men.
- Looking round in a search: quick snaps with holds (was 1.1 rad/s, constant).
- Splash of the dive: crown, column, mist, foam sheet, falling drops.
- Dosing pipes FeedA/FeedB ended 1.3 studs over the floor: they stand on the floor on flanges beside the skid now. Originals `ServerStorage.BackupR79.DosingPipes`.
- Task outlines on Floor 3 stay firm at a distance (from the lift the first one was 60 % see-through, now 22 %).

- **The flicker, found:** `F3Gone.Out` took the waypoints of his way out, which lie a little over the floor, for being in the air. Every other frame he was in the
  landing pose facing the way he had come. That was "two of him, flickering", in every scene he walks, runs or crawls out of. He now lands once and follows the floor.
  Measured on Pass: about 100 head jumps before, 1 after (that one was `Gone.Run` starting without the old pose; it blends now).
- Pass: he looks back over one shoulder and stays with it. Under the table: both palms on the floor, then both hands stop in front of your eyes (`F3Closet`).
- Out: Bolt and Steam.
- Hatch ladder: clamped to the stand at the top and to the wall all the way down (`R78_Fixes.HatchLadderMounts`, `HatchLadderStand`; original stand in `BackupR79`).

## What makes a smile wrong (used in Over, Twin, Chair)
A normal face doing it at the wrong moment: it starts after you have seen him, it is too slow, it goes past where a smile stops, the eyes take no part.

## Tested
Level3Checks 29/29. Filmed: all but Echo (counted: one extra step after every stop). The live director picked Drum, Rewind, Torch, Echo and Plunge by itself.
Two shouts sent by hand brought him. Not tested: a real voice through a real microphone, two players, phones.

Ryan watched all scares in Studio (a test-session script, not in the place) and approved the direction: scares that answer the player, objects and wrong physics, no clips that run past.
