# R78 Floor 3: Ryan's 17:07 list (Dec 27, Ryan's agent)

Game place only. Lobby untouched. Saved in Studio, NOT published.

## What changed
- Outlines: filter and bypass wheels use the per-pixel Highlight; the first job (dosing pump) has an outline; lift panel shows its border only.
- Objectives (`Config.Level3.Text`, `Level3Floor:_Line2`): one next thing to do per line, nothing until the shift scene is over.
- Prompts go away when a job is used up (header pump, bypass wheel).
- Wrong filter: the message stands where HIDE stands, and the outlines no longer jump back to the board.
- Marty: walk / jog / run gaits (`F3Figure.GaitPose`); on all fours in one scene a run, then the dark takes him; never the roof crawl in a hunt (`MartyF3.crawled=true`);
  grin rebuilt on the lip bones (LipCorner bones drag the cheeks, do not use them); no arm through a shut locker; hidden and not seen = he leaves.
- Under a table: he bends down, finds you, then grabs (`F3Closet`). No auto exit from lockers or tables (`HideSpots`).
- Door scare: layered scream (`MartyNoise.Scream`). Dive: a real diver's line (`F3Moves.Plunge`).
- Hatch: slower corner-free ladder (`GlideMove`), he comes down the ladder at you (`F3Abstract.Ladder`), glitches in the booth window (`MartyGrey`).
- Ending: both cuts (Payoff, Filter 4) are gone. Lift opens .4 s into stage Lift. No black water (`ShiftChange.On=false`). `MartyF3:Final()` = angry search until the
  crew leaves; caught = the normal catch. The lift cabin is safe (`LIFT_IN`).
- Fillers: only the ids in `Config.F3Anomalies.Fillers.Ids` run now (one taken off the list was silently added again). Footprint boxes are out.
- Place: `Level3.R78_Fixes` (bund corners, ladder stand, pipe shoes, out of service signs). Drum racks and chlorine cylinders have repaired meshes; supports of several
  kits are RenderFidelity Precise, because the low detail mesh dropped their feet. Originals in `ServerStorage.BackupR78`; scripts in `BW_ScriptBackups` BackupR78a-i.

## Tested
Level3Checks 27/27. On film: ladder, booth, table catch, locker hide, dive, door scare, wrong filter, pump prompt, HE'S BACK. Lift leaves to Floor 2.
Not tested: two real players, phones, sound by ear.
