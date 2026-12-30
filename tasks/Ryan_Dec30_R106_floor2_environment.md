# R106 (Dec 30, Ryan): Floor 2 environment rebuilt to the Floor 3-5 standard

Ryan: "at least have the environment good, then we will go into Marty". Every model on Floor 2 is now either one we already owned or a new baked Blender one.

## How the floor is made
- `art/r101/builder_body.luau` + `mkbuilder.py` make `Floor2Builder.luau` (the script `ServerStorage.ArtTools.Floor2Builder`). Edit the body, not the built file. `K` = geometry kits (`kit*.py`, colour from MaterialVariants, dirt on the vertices), `B` = numbers of the baked kit.
- `ServerStorage.ArtTools.F2Lib` = models we already owned (Floors 5, 4, 3 and the R50 clearwell), foot at 0, front +Z. Made by `art/r101/F2LibMake.luau`.
- `ServerStorage.ArtTools.F2Bake` = the baked kit, `art/ryan_f3kit/props_y.py` (`run.py <names> <out>`; 1K-2K colour, normal, roughness/metal).
- Kit 6 (`kit6.py`, `build6.py`): brick vaults, arcades, piers, concrete piers with flared heads, pool rims, the roof fall. Folder `ClearwellKit.Kit6_R106`.
- MaterialVariants `BW6_ResBrick`, `BW6_LimeBrick` are copies of our own bricks at a smaller scale.
- Old floor and scripts: `ServerStorage.BackupR106`.

## The tank has three parts now
- West (lane 1): the old brick reservoir, five aisles of barrel vaults on arcades. Two arches are broken, one vault is open to the shaft.
- Middle (lane 2): square concrete columns, a line of pools straight to the pump hall door.
- East (lane 3): flared concrete pillars, the big main overhead, the overflow tower, the roof fall under the third shaft.
- `Config.Level2.Filled` = pools that were filled in. `NoPool` = pools Marty cannot come out of. `Stands` = what he runs round.

## Jobs
- Several steps each: drains (unlock, turn), pillar lamps (unlock, switch), clamps (fetch one from the rack per pair of hands, fit, tighten twice), samples (fetch bottles, fill, take, then three steps at the bench).
- The fuse job is gone (Ryan: Floor 5 has it). Now three sluice gates in the end wall: pull the pin, wind down three times. Gate 2 has no wheel: the spare is on the trolley. Gate 3 is thrown up again once. The stage is still called `Breakers` inside.
- White outlines are at full strength at any distance on Floor 2.

## Signs
- Same three kinds as Floor 3: framed box with plain black print, safety plate with a DANGER / WARNING / NOTICE band, small number plates.

## Marty
- His neck snaps from side to side while he crawls; his eyes catch the light from far off; knees come up beside the ribs so the backs of his legs do not crease.
