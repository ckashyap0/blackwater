# R87 and R88 (Ryan's agent, 28 December 2026, Game place only)

Saved in Studio, not published. Backups: `ServerStorage.BackupR87`, `BackupR88`, scripts in `BW_ScriptBackups`.

## Floor 5
- After the third breaker the objective is "Talk to Marty" again. `Level5Floor:_BringMarty` puts him behind the crew while nobody looks (sets `L5B1`, `L5B2`). He is gone once nobody looks at him, before the gate.
- The two route barriers are switched on again after the gate regroup, so the way back is the gate and the lift lobby.
- The corner peek is out in .24 s, holds .5 s, then goes. His eyes glow very slightly.
- The fuse mesh was never welded to the item, so the plain cylinder showed. It is now, and it lies on the bench.
- Outside wall corners: both walls run to the corner. The odd corner strips are hidden behind them.
- Only a dropped item gets a white outline for being looked at (`InteractionController`).

## Lift and Floor 4
- New lift scare (`MartyFlash.Ride`).
- A floor goes live when the doors are 35% open (`FLOOR_LIVE_AT`), about 4 s sooner.
- Second talk: "Look for the keycard. Go on." Radio icon in both dialogue boxes. "Marty....?" after a job scare, on that screen only.
- Camera screens sit in their frames; no "NO DATA".

## Floor 3
- He comes down the hatch ladder after a player below (`F3Down`, `MartyF3:_BelowStep`). Table grab, torch lock, window scene, wheel post, chamber locker.
- All 61 particle emitters were saved with TimeScale 0 (since R74 at least). Set back to 1.

## Checked
Level3Checks 35/35, Level5Checks 15/15. ElevatorChecks 10/11: "loads all five floors" also fails with the old service.
Studio only: `L5:Stage=n`, `L5:Power` in ElevatorDebug.

## Not checked
Real 4 player game, phone, console, the sounds by ear, a full run without debug skips.
