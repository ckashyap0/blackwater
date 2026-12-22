# R51 Floor 2 Room 4 (pump hall): kit review, 2026-12-21

Kit `art/hq/kits/f2_room4_pumphall.py` (built by Astra, brief `tasks/R51_astra_brief_E.md`). Delivery: `Downloads/BlackWaterModels/BW2/room4`. Floor 2 stays paused (R53). Nothing here is uploaded or in Studio. Not tested: placement, collisions, game light, phone performance.

## Fixed in review
| What | Was | Now |
|---|---|---|
| CraneGirder span | Wheels at x +-21, 43.09 overall. The hall is 42 wide inside (x 11..53), so it went into both walls and missed the runways | Wheels at +-20, which is where the runways carry them (1.0 off each wall) |
| HallBrick | Tide line, damp and soot baked by height into a 12-stud tile: a 42-stud wall showed 3.5 stripes | Even weathering with no height bands, greyer cream |
| RedDeck | Bright red, orange blobs, a painted line every 8 studs | Darker worn oxide, soft stains, no lines |
| SplitCasePump | One 2048 set for the whole pump, 64 px/stud | Three sets on one origin: `SplitCasePump` (casing), `PumpBase` (bedplate, bearings, guard), `PumpMotor`. 105 to 124 px/stud, 23,642 triangles in total. Still under the 128 target, so `verify.py` warns; accepted |
| Yellow rails | Almost clean: `paint()` chips edges, and a tube has none | `rail_paint`: flakes, rust and grime, closer to the Room 2 rails |
| MimicPanel | TRUNK MAIN sat on the arrow head | Moved up |
| Fast UV packer in `f2_room2_clearwell_a.py` (Room 3 and 4 inherit it) | With 500+ islands and one very broad part it stacked islands on top of each other: yellow patches on the blue bearing housings | Side shelves stop at the broad part's height. New check: `art/hq/uv_overlap.py` |

## Checked and fine
- Vent cock handle: full turn clears the primer body (0.02 studs at the closest). Check valve lever, starter handle and junction switch turn without hitting their bodies. The chart pen clears its glass but passes through the edge of the paper hub for about 10 degrees near its rest position: too small to notice, avoid resting it there.
- Header, valve and pump flanges are all 2.9 across with 2.0 bores, so they meet.
- Final `verify.py`: 47 meshes, 34 texture sets, 3 tilings, pass. `uv_overlap.py`: clean except PumpGauge at 0.4%, copper pipe on copper pipe, not visible.

## Found in kits already placed (Floor 2 rebuild, not live)
Two installed props also have overlapping islands, probably from the same packer (cause and visibility not checked on them; the Room 3 captures looked fine). Rebake each with `--only`, upload the new maps and FBX, and swap them when Floor 2 resumes:
- `GalleryDeckCorner` (Room 2 kit A): 2.1% overlap.
- `CylinderValve` (Room 3 kit): 3.8% overlap.

Room 1 and the installed Floor 3 parts (R53) are clean: the most is 0.45%, on WorkJacket.

## For placement (`place_r4.lua`)
- Place `PumpBase`, `SplitCasePump` and `PumpMotor` with the same CFrame, 1.5 above the plinth's floor point.
- Crane: runway wall planes at x 11 and 53, girder centre at x 32.
- Tide line and soot: darken the lowest and highest wall Parts with `Part.Color`. Offset the RedDeck texture between floor Parts.
- GalleryColumn: scale height to 0.96 under a deck at +12.
- Stairs are 3.0 wide over the stringers. Use smooth invisible ramps, and keep rail colliders off the walking width.
- Lamps marked emission 0.001 are off lenses: set EmissiveStrength to 0 on spawn.
