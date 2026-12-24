# Batch 4, the filter wash: where it stands (24 December)

**Gate 1 (photos):** done, `refs.md`, part "Batch 4". No photo backs: a table with only two levers, the white float with its line, the enamel plate behind the glass, the drip edge, the works green, and three worded lamps per filter with the filters drawn as basins. No British operating table was found.
**Gate 2 (rough):** grey models done, picture `batch4_rough.jpg`, sizes `batch4_sizes.json`. No paint.
**Scripts:** on the branch only. 39 of 39 floor checks pass, 8 of them for the wash.
**Placed and played once** with batch 3 on 24 December, alone and by numbers, then taken out again. The game shows the old hall.

## Sizes (studs, wide x deep x high)
| Part | Size | Triangles of the limit |
|---|---|---|
| WashTableBody (with 1.65 of wall pipe) | 2.60 x 3.05 x 3.20 | 2348 of 2400 |
| WashTableTop (needle, two levers, float, glass move or are apart) | 2.43 x 1.18 x 1.63 | 3096 of 3200 |
| FilterPanel (18 lenses and the legs are apart) | 6.00 x .24 x 3.60 | 4672 of 5000 |

Sharp edges at most .6 percent (limit 2), coarse round parts at most .2 percent (limit 6), 0 of 27 meshes inside out.
`bar.py` refuses a grey export (no manifest), so its two shape checkers were run directly.

Build: `python art/hq/assemble.py art/hq/kits/f3_wash.py <out.py>`, then Blender with `-- <folder> --rough`.

## Decided on 24 December
- **Table top 3,200 triangles** (was 2,600), the whole table 5,600. Lead's yes, in the bar table.
- **Panel on its legs, at (18, -286.8, -115), turned 25 degrees to the stair.** The lead asked for x 0, z -114 to -122, with conditions that spot does not meet. Reasons and numbers are in plan item C2. **Confirmed by the lead on 24 December.**

## Where the plan does not fit
- Tables at x +-66 leave a 3.3 stud pipe to trip over. Built for x +-67.65, in line with the pedestals; all six spots are clear there.
- From the stair foot only tables 1 and 2 are in view. 3 is behind a drum rack, 5 behind the pit rail.
- Three attributes per filter were too few for the screens: `WashAirAt<n>` and `WashTurned<n>` were added.
- "First to land wins" would let a second player's START land as STOP. A hold that lands too soon after a change is now refused.

## Scripts
- New: `Floors/FilterWash`, `Shared/Utilities/F3WashView`. Changed: `Level3Floor`, `Config/Level3`, `FiltrationController`, `F3WorkProps`, `F3Beats/Numbers` (variant c needed the old board), `Level3Checks`.
- **Scripts and models must go in together.** Without the Refs `WashAir<n>` and `WashLever<n>` (1, 2, 3, 5, 6) the floor does not load. The checks use stand-in parts.
- The screens look for Refs `FilterPanel` (lenses `Lamp_<n>_<Service|Wash|Washing>`) and `WashTable<n>` with parts named `Air`, `Wash`, `Needle`, `Float`, `Water`, `Black` and a ParticleEmitter. `tools/studio/r60b4/wash.luau` renames the kit's parts and adds water, black, spray, words, colliders and lever targets.
- `tools/studio/r60b3/stations.py` is pinned to 9fe62fa, so placing batch 3 does not bring the wash scripts along.

## Placed and played, 24 December, 8:03 to 8:25 AM
In or out again (Edit, Studio turn): `python tools/studio/r60b4/wash.py in` / `out`, both batches together. Play: `r60b3/play_steps.luau` (stage Samples), `r60b4/play_guard.luau` on the server, `r60b4/play_wash.luau`, `r60b3/play_steps2.luau`.
A script pressed every job through the server's own checks from about 3.4 studs away and stepped the client modules by hand. **Nobody has seen it.** Aim and prompt on screen are not tested.

| Step | Result |
|---|---|
| Start, alone | Two filters, one on each side (3 and 6). Bar, outlines and lamps agree. Filter 4 amber and red |
| Wheel, AIR | AIR lever 75 degrees towards the player and back, needle swings, spray on and off, glass brown |
| WASH | Lever down, water runs from brown to clear, float sinks .70 to the line |
| Stopped early | Back to START, costs one wash |
| A second player's START lands .3 s into ours | Our hold is refused, the water keeps running. The second player was a stand-in on the server |
| Last filter | Black fills the glass from its foot, prompt SHUT IT, its lamps go out, stage Filter 4 starts |
| Filter 4 | Lamps blink. Refused under the black water, works after the sump lamp, four heaves |
| Samples, lab, four breakers | As in batch 3 |
| Time at the two filters | 51 s, with the extra early stop and the script's own waits, WITHOUT the walk |
| Draw, 600 times | All six pairs come up, 87 to 114 times each |
| `Level3Checks` on the placed models | 39 of 39, no errors in the server log |

Found and fixed: the needle turned the wrong way, and the WASH lever stayed down after the black filter was shut.

## Not tested
Anything seen in the game, sound, two real players, a phone, frame rate, the scene limit P3 (measure it when the 3D view draws), the black leaning to a torch. The plan's 45 to 65 s for one player with the walk, and 65 percent for two, were not played: the second was checked for hands and water only. Codex review of the server code is owed from 27 December.

## Studio, 24 December
- The inside-out grey meshes of batch 3 in `ServerStorage.BackupR60` (B3_GreyKit and B3_Stations) are replaced: 14 swapped, none of the old left. Upload 127858766691817. Game saved as v1925, NOT published.
- `workspace.BW_PlayLock` was 2 (set 23 December, 4 PM) during this playtest and save. Nobody was playing and only this PC was in Studio. The lock was not changed.
- After the play: saved as **v1929**, NOT published. v1926 to v1928 were not saved by this session's scripts; they may be automatic saves from while the grey models stood on the floor, so do not go back to them. The original floor is back (checked: board, checkpoint, old targets). In storage: `B4_GreyKit`, `B4_Wash.New`, `B3_Stations.NewStations`.
