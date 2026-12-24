# Batch 4, the filter wash: where it stands (24 December)

**Gate 1 (photos):** done, `refs.md`, part "Batch 4". No photo backs: a table with only two levers, the white float with its line, the enamel plate behind the glass, the drip edge, the works green, and three worded lamps per filter with the filters drawn as basins. No British operating table was found.
**Gate 2 (rough):** grey models done, picture `batch4_rough.jpg`, sizes `batch4_sizes.json`. No paint.
**Scripts:** on the branch only. 39 of 39 floor checks pass in memory, 8 of them for the wash. The wash is NOT placed in Studio.

## Sizes (studs, wide x deep x high)
| Part | Size | Triangles of the limit |
|---|---|---|
| WashTableBody (with 1.65 of wall pipe) | 2.60 x 3.05 x 3.20 | 2348 of 2400 |
| WashTableTop (needle, two levers, float, glass move or are apart) | 2.43 x 1.18 x 1.63 | 2424 of 2600 |
| FilterPanel (18 lenses and the legs are apart) | 6.00 x .24 x 3.60 | 4672 of 5000 |

Sharp edges .8, .6 and .3 percent (limit 2), coarse round parts at most .2 percent (limit 6), 0 of 27 meshes inside out.
`bar.py` refuses a grey export (no manifest), so its two shape checkers were run directly.

Build: `python art/hq/assemble.py art/hq/kits/f3_wash.py <out.py>`, then Blender with `-- <folder> --rough`. `--round` builds the rounder table top.

## Decisions for the lead, before paint
1. **Where the panel stands.** At the plan's spot (-25, -286.8, -80.7) it cannot be seen from the stair foot: the stair itself is in the way, and it is behind you as you come down. Advice: on its legs in front of the stair, x 0, z -114 to -122, facing the stair. Sight lines are clear there and the drawing matches the room (1 to 3 left, 4 to 6 right). z -126 hits the hatch.
2. **Triangles.** A rounder table top (24-sided glass, 36-sided gauge, 12-sided levers) measured 3,096. Asking for 3,200 instead of 2,600. The table is then over the plan's 5,000 in all.

## Where the plan does not fit
- Tables at x +-66 leave a 3.3 stud pipe to trip over. Built for x +-67.65, in line with the pedestals; all six spots are clear there.
- From the stair foot only tables 1 and 2 are in view. 3 is behind a drum rack, 5 behind the pit rail.
- Three attributes per filter were too few for the screens: `WashAirAt<n>` and `WashTurned<n>` were added.
- "First to land wins" would let a second player's START land as STOP. A hold that lands too soon after a change is now refused.

## Scripts
- New: `Floors/FilterWash`, `Shared/Utilities/F3WashView`. Changed: `Level3Floor`, `Config/Level3`, `FiltrationController`, `F3WorkProps`, `F3Beats/Numbers` (variant c needed the old board), `Level3Checks`.
- **Scripts and models must go in together.** Without the Refs `WashAir<n>` and `WashLever<n>` (1, 2, 3, 5, 6) the floor does not load. The checks use stand-in parts.
- The screens look for Refs `FilterPanel` (lenses `Lamp_<n>_<Service|Wash|Washing>`) and `WashTable<n>` with parts named `Air`, `Wash`, `Needle`, `Float`, `Water`, `Black` and a ParticleEmitter. The kit has no `Water`, `Black` or spray yet, and its parts carry the `WashTableTop_` prefix: the placing script must add and rename them.
- `tools/studio/r60b3/stations.py` is pinned to 9fe62fa, so placing batch 3 does not bring the wash scripts along.

## Not tested
The screens' script (only its lamp and water rules were checked; no lever, needle, float, spray or sound has run), nothing seen in the game, two real players, a phone, frame rate. "Two players need at most 65 percent of one player's time" was checked for hands and water only, without walking. Codex review of the server code is owed from 27 December.

## Studio, 24 December
- The inside-out grey meshes of batch 3 in `ServerStorage.BackupR60` (B3_GreyKit and B3_Stations) are replaced: 14 swapped, none of the old left. Upload 127858766691817. Game saved as v1925, NOT published.
- `workspace.BW_PlayLock` was 2 (set 23 December, 4 PM) during this playtest and save. Nobody was playing and only this PC was in Studio. The lock was not changed.
