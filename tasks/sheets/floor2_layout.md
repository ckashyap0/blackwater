# Floor 2 (R50 rebuild): authoring coordinates

The new floor is built as `Workspace.BlackwaterAuthoring.Level2_R50` with `AuthoringOffset` (0, -800, 0), beside the old `Level2` (offset 0, -500, 0), so the game stays playable until the swap. At the swap the old model goes to `ServerStorage.BackupR50.Level2_R49` and the new one is renamed `Level2` (same attributes: EncounterId Level2, FloorNumber 2, ManagedBy ElevatorHorror, Sector Clearwell, MonsterEnabled false).

The lift faces -Z. Plan x (west to east, sheet `floor2_rooms.md`) runs along authoring -Z: `z = -8 - planX`. Plan z (south to north) runs along authoring +X: `x = planZ - 115`. So Cell 1 (north) is x > 0, Cell 2 (south, the mirror) is x < 0.

## Heights (authoring y)
| Level | y |
|---|---|
| Gallery deck / corridor floor top (G) | -780 (in game +20, same as the lift) |
| Tank floor | -804 |
| Full water | -784 |
| Division-wall walk top | -778 |
| Roof slab soffit | -770 |
| Roof void / manhole tops | -758 |
| Pump hall floor | -810 |
| Pump hall gallery | -798 |
| Chlorine room floor | -777 (6 steps up from the north gallery) |

## Rooms
| Room | x | z | floor y | ceiling y |
|---|---|---|---|---|
| Lift landing | -12..12 | -8..-22 | -780 | -766 |
| Arrival corridor | -6..6 | -22..-70 | -780 | -768 |
| Control room (locked, seen through a window at z -33..-45, door z -46.5..-50.5) | 7..23 | -28..-50 | -780 | -769 |
| Corridor end doors (double, 8 wide) | -4..4 | -70..-72 | -780 | -772 |
| Clearwell interior | -115..115 | -72..-312 | -804 | -770 |
| West gallery (cantilever, solid checker plate) | -115..115 | -72..-80 | -780 | |
| North gallery | 107..115 | -72..-312 | -780 | |
| East gallery | -115..115 | -304..-312 | -780 | |
| Division wall walk | -2..2 | -80..-304 | -778 | |
| Baffle walls in Cell 1 | x 38 and x 76, 1.5 thick | openings at alternate ends + one mid doorway | -804 | -784 |
| Chlorine room | 115..131 | -150..-190 | -777 | -759 |
| Pump hall | 10..54 | -314..-414 | -810 | -768 |
| Outlet sump | -8..8 | -296..-312 | -812 | |

Columns: 2.5 square with mushroom capitals, 18-stud grid from x = ±9 and z = -90, skipping the division wall line, the baffles and the gallery footprints.

`FloorBounds`: centre (8, -783, -212), size 250 x 56 x 412.

Anchors (copied from the old floor, moved by -300 in y): `ElevatorDock` (0, -780, -8), `PlayerRecovery` (0, -777, -14), `ObjectiveRecovery` (0, -779, -20).

Rooms after Room 1 are provisional: each gets its own check when it is built.
