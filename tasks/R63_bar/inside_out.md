# Inside-out surfaces: scan of 24 December 2026

Blender draws both sides of a surface, Roblox draws one. A part that faces the wrong way looks fine in our pictures and hollow in the game. Line M14 of the bar now tests it (`art/hq/inside_out.py`, called by `bar.py`).

**Scanned:** 67 files, 2,717 meshes: yard, BW2 rooms, BW3 (with the Floor 4 and 5 bakes, Hale, Marty), black water, batch 3 grey kit, Floor 4 grey machines and knob, old kits. **Wrong: 24 meshes in 5 files.** Each was drawn from 18 sides with the wrong side in pink, and all 24 show pink: `inside_out.jpg`. The first scan had six false alarms (pipe fittings of Room 4); the check was corrected and all files scanned again.

**Clean:** black water, Floor 4 machines and knob (nothing for floor4-build to fix), Room 1, 2, 3 and 4 kits, all bakes, the rest of the yard.

"In the game" means it stands in the place file, read in Edit on 24 December. No player has the yard truck or Floor 2 before the next publish [UNCLEAR: published version not checked]. Floor 2 (`Level2_R50`) is paused and not the floor players get.

## Players can walk up to it
| File | Mesh | Faces wrong | In the game | What shows |
|---|---|---|---|---|
| YARD/truck/YardTruck.fbx | `Truck_HubFront` | 140 of 1,504 | yes, yard, 2 | Drum of the wheel, behind the tyre |
| same | `Truck_HubRear` | 140 of 1,504 | yes, yard, 2 | same |
| same | `Truck_Chassis` | 192 of 4,982 | yes, yard, 1 | Axle housing, only from under the truck |

## Floor 2, paused (`Level2_R50`)
| File | Mesh | Faces wrong | In the game | What shows |
|---|---|---|---|---|
| BW2/arrival/L2_Arrival_Kit.fbx | `L2_WallClock` | 64 of 1,208 | yes, 1 | Back, against the wall |
| same | `L2_WallSleeve_Blue`, `_Grey`, `_Yellow` | 72 of 696, 56 of 568, 40 of 440 | yes, 2 each | Sleeve behind the plate, inside the wall |
| same | `L2_PipeHanger_Blue`, `_Grey`, `_Yellow` | 24 of 1,372 each | yes, 4 each | Ceiling plate, **seen from below** |
| same | `L2_Bin` | 48 of 1,812 | yes, 1 | Underside |
| same | `L2_ChartRecorder_Pen` | 5 of 240 | yes, 2 | Tip, tiny |
| same | `L2_Radiator` | 20 of 18,656 | yes, 1 | Spot at the valve, tiny |
| same | `L2_ControlChair`, `L2_DeskLamp`, `L2_Extinguisher`, `L2_Mug` | 24, 52, 39, 40 | no, storage only | Undersides; bulb holder of the lamp |
| BW2/arrival_b/L2B_Arrival_Kit.fbx | `L2B_SandBuckets` | 80 of 6,880 | yes, 1 | Undersides |
| same | `L2B_HardHat` | **2,063 of 2,736** | no, storage only | **The whole shell. Do not place it as it is** |
| same | `L2B_MugStained` | 40 of 1,624 | no, storage only | Underside |

`BW2/arrival_test` is a copy of `BW2/arrival` with the same 14 faults, not counted twice.

## Mine, fixed
| File | Mesh | Faces wrong | In the game |
|---|---|---|---|
| BW3/f3_work_at_hand_rough | `PedestalWheel`, `BreakerHandle_Grip`, `ComparatorUnit` | 180, 64, 60 | no, storage only (`BackupR60.B3_GreyKit` and `B3_Stations` still hold the old export) |

The new grey export is `BW3/f3_work_at_hand_rough2`: 0 of 20 wrong. The painted pedestal (`BW3/f3_pedestal/try4`) is clean too.

## Old, not used
`Marty/Marty.fbx`, `Marty_Hair`: 3 of 7,504. The game uses a later Marty.

## Not covered
- Flat sheets have no inside, so the check cannot judge them: look at those in the game.
- Models without an export on this PC, such as those Ryan's agent placed on Floor 4.
- Nobody has compared a hit with the model on screen in Studio.

## Open sheets inside another mesh (24 December)

1. The checker cannot judge an open sheet that sits inside another mesh. Judge it by a one-sided picture of the assembled model (backfaces hidden, or Play). Do not turn faces because the checker marked them.
2. Truck_HubFront and Truck_HubRear: 84 marked faces each are accepted, not open faults. They are the rim barrel, seen from the inside of the wheel; turning it opens a hole. Pictures from Play follow from the yard session.
3. To accept faces on a mesh, give its entry in manifest.json `"accepted_inside": {"faces": 84, "why": "rim barrel, seen from inside the wheel"}`. bar.py then reports them apart; more marked faces than that still fail.
