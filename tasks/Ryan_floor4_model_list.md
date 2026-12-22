# Floor 4 model redo: the list (Ryan, 22 December)

Ryan's order: redo every model on Floor 4 in the Floor 5 style. Where Floor 5 already has the object, copy it. Everything else gets a new Blender model. Vents and other finished assets stay.

Counts come from `R56_floor4/inventory.csv` (22 December). Floor 5 models are in `ServerStorage.BW_ModelKit_F5_claude56`, `_place2` and `_astra`.

**Status:** Ryan says Chinmay has OK'd starting (22 December, evening). Sections A and B are being placed. Section C waits for the R56 plan.

Style: worn 1974 works. Varied old colours, very little green, minimal text, soft bevels, nothing floating, clipping or overlapping. Each swap keeps the old name, position, attributes, tags and collision, and the old model goes to a backup.

## A. Copy from Floor 5 (no new model)
| On Floor 4 | Count | Floor 5 model |
|---|---|---|
| CagedFluorescent | 58 | CagedFluorescent |
| EmergencyLight (dressing, lights, Marty's lamps) | 35 | EmergencyLight |
| WorkPendant | 3 | WorkPendant |
| FireExtinguisher and straps | 11 | FireExtinguisher |
| FilingCabinet | 9 | FilingCabinet |
| WallTelephone | 6 | WallTelephone |
| F4NoticeBoard2, InspectionBoard | 5, 3 | NoticeBoard |
| F4Toolbox | 4 | Toolbox |
| WasteBin | 4 | WasteBin |
| HazardCone | 4 | HazardCone |
| F4BinderShelf2 | 4 | BinderShelf |
| StoresShelving, F4PartsShelf | 3, 1 | ShelvingA, B, C and StorageRack |
| WorkOrderShelf | 3 | WallShelf |
| PalletLoad, RV2_SackPallet | 3 spots | PalletLoad |
| CrateStack, Crate_plastic, Crate_steel | 1 each | TimberCrate, SteelCrate, PartsBin |
| DistributionCubicle | 3 | BW5_DistributionCubicle |
| MainDisconnect, IsolatorSwitch | 2, 1 | BW5_DisconnectSwitch_V4 |
| F4HoseReel, F4Eyewash, GasCylinders | 1 each | HoseReelV2, EyewashStation, GasCylinders |
| F4AirReceiver | 1 | AirReceiver |
| LiftingTrolley and RV2_Gantry | 1 spot | LiftingTrolley |
| CableReel, MaintenanceCart, Stepladder, RepairBarrier, ScaffoldTower | 1 each | same names |
| F4Workbench2, Service_MechanicalBench | 1 each | WorkbenchLong, WorkbenchShort |
| F4OfficeDesk | 1 | SteelDesk |
| MotorOnStand | 1 | BW5_MotorRepairStand |
| F4Lockers, locker room bank | 1, 1 | LockerBank |
| DrainChannel | 1 | BW5_DrainChannel |
| Room pipework in 6 rooms, F4PipeRiser | 205 parts | Floor 5 pipe kit |
| Conduits in MountHardware | 38 runs | BW5_ConduitKit |
| DanglingWires | 5 | HangingWiresA, B |

## B. New Blender models
**Control Room:** Workstation (9), F4CRTBank (3), F4OperatorConsole, F4Annunciator (2), F4TapeDrive (4), F4TapeReels, F4DiskCabinet2 (6), F4UPSCabinet2 (5), F4WaterCooler (2), F4WallFan (3), F4WallClock (6, or reuse R53 ShiftClock)

**Server Room:** F4ServerRack (20, three versions so they don't repeat), RackTrays (8), F4AirHandler (2), F4BatteryRack

**Core Room:** MainCore drum, F4VerticalPump (2), F4PressureFilter (2), F4FilterUnit (2), F4MCC (2), F4Hoist, F4Actuator, F4FlowMeter, FloorMarks

**Break Room:** kitchen, fridge, F4BreakTable, F4StackChair (7), F4BunkBed, mugs (5), bottles (2), thermos (2), lunchbox

**Offices, records, monitoring:** F4SwivelChair, F4ChartCabinet, F4Analyser, F4SampleBench, F4GaugeBoard, F4UVReactor, archive boxes (7), headset, clipboard, notebook, pen cup, key ring, desk fan

**Stores and halls:** F4EndSuctionPump, F4ChemDosing, F4ChlorineRack, F4SectionalTank, F4Header, F4Backflow, F4Compressor, F4IBC (2), F4DrumRack, F4CableDrum, F4CableCoil (4), F4Lockout board, MeterCabinet, wiring room terminal frames

## C. Job machines, last
MainControlDesk, BreakerBank, WirePanel, UploadTerminal, RadioSet, CardReader, RebootConsole, ServerDoor and frame.

The R56 plan may change how these jobs work, so they wait for it. Several carry `BW28_*` parts, which need an owner's OK.

## D. Stays
Vents and vent grates, keycard, papers, room plates, coins, ceiling drips, Marty and his markers, walls, floors, ceilings, services overhead.

## Order
1. Section A, one room at a time.
2. Section B: Control Room, Server Room, Core Room, Break Room, offices, stores.
3. Section C after the plan is agreed.
4. Playtest every job, the scares, the chase and the lift. Then recheck Floor 5.
