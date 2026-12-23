# Floor 4 objects: one row per distinct prop

Paths start at `Workspace.BlackwaterAuthoring.Level4`. Captures: `props/<object>.jpg`, taken 22 December 19:24 to 19:31, Game v1809, before the model swap. px/stud = lowest to highest over the prop's meshes. Every prop here is the old model.

not judged: 112, fix: 37, replace: 29, keep: 33, remove: 9

| Verdict | Object | Room | Copies | Why | Ref | px/stud | Built from | Bar line failed | Path |
|---|---|---|---|---|---|---|---|---|---|
| fix | F4BunkBed | BreakRoom | 1 | Good frame, flat black mattress: cloth folds, stains, a blanket | ref_1 | 252 to 501 | mesh | M4 | `Dressing.BreakRoom.F4BunkBed` |
| fix | F4Lockers | BreakRoom | 4 | Texture 120 to 140 px/stud next to 240+ neighbours: rebake | ref_2 | 127 to 256 | mesh | M6 | `Dressing.BreakRoom.F4Lockers` |
| fix | RF_BlenderKitchen | BreakRoom | 1 | Good layout, no own map, 19,756 triangles | ref_3 | not measured | mesh | M3 M6 | `Dressing.BreakRoom.RF_BlenderKitchen` |
| fix | F4OperatorConsole | ControlRoom | 1 | Yellow desk with 40 lamps that never change: a few lit, tied to the jobs | ref_3 | 124 to 255 | mesh | L8 | `Dressing.ControlRoom.F4OperatorConsole` |
| fix | MainCore | CoreRoom | 1 | Strong drum, unlit until the last seconds of the floor: light it from arrival | ref_7 | not measured | block | L5 | `Dressing.CoreRoom.MainCore` |
| fix | CrateStack | CorridorServices | 1 | Texture 120 to 140 px/stud next to 240+ neighbours: rebake | ref_2 | 169 to 169 | mesh | M6 | `Dressing.CorridorServices.CrateStack` |
| fix | Crate_steel | CorridorServices | 1 | Texture 120 to 140 px/stud next to 240+ neighbours: rebake | ref_2 | 126 to 480 | mesh | M6 | `Dressing.CorridorServices.Crate_steel` |
| fix | MotorOnStand | CorridorServices | 1 | Texture 120 to 140 px/stud next to 240+ neighbours: rebake | ref_2 | 123 to 489 | mesh | M6 | `Dressing.CorridorServices.MotorOnStand` |
| fix | RV2_Gantry | CorridorServices | 1 | Good shape, no own map | ref_5 | not measured | mesh | M3 | `Dressing.CorridorServices.RV2_Gantry` |
| fix | RepairBarrier | CorridorServices | 1 | Barrier stands free in the hall with nothing broken behind it: put a real fault there | ref_5 | 835 to 847 | mesh | L1 | `Dressing.CorridorServices.RepairBarrier` |
| fix | StoresShelving | CorridorServices | 3 | Texture 120 to 140 px/stud next to 240+ neighbours: rebake | ref_2 | 118 to 202 | mesh | M6 | `Dressing.CorridorServices.StoresShelving` |
| fix | VentGrate | CorridorServices | 1 | Plain grille, same as every other vent: the escape route needs a used look (scratches, one missing screw) | ref_6 | not measured | block | M4 G2 | `Dressing.CorridorServices.VentGrate` |
| fix | Bay_0 | FloorCeilingModules | 11 | Cream and mildew plaster repeats one blotch, coarse close up | ref_1 | not measured | block | M4 L6 | `Architecture.FloorCeilingModules.Vestibule.Bay_0_0` |
| fix | Bay_4 | FloorCeilingModules | 5 | Cream and mildew plaster repeats one blotch, coarse close up | ref_1 | not measured | block | M4 L6 | `Architecture.FloorCeilingModules.EastCorridor.Bay_4_4` |
| fix | FloorCeilingModules | FloorCeilingModules | 1 | Reads well; strip and baskets repeat every bay at one brightness | ref_4 | not measured | block | L5 L6 | `Architecture.FloorCeilingModules` |
| fix | SpineNorth | FloorCeilingModules | 1 | Long runs at 122 px/stud, 54,456 triangles in each hall | ref_5 | not measured | block | M6 | `Architecture.FloorCeilingModules.SpineNorth` |
| fix | SpineSouth | FloorCeilingModules | 1 | Long runs at 122 px/stud, 54,456 triangles in each hall | ref_5 | not measured | block | M6 | `Architecture.FloorCeilingModules.SpineSouth` |
| fix | WestCorridor | FloorCeilingModules | 1 | Long runs at 122 px/stud, 54,456 triangles in each hall | ref_5 | not measured | block | M6 | `Architecture.FloorCeilingModules.WestCorridor` |
| fix | F4Cot | LockerRoom | 1 | Good frame, flat black mattress: cloth folds, stains, a blanket | ref_1 | 479 to 989 | mesh | M4 | `Dressing.LockerRoom.F4Cot` |
| fix | F4BinderShelf | MonitoringRoom | 4 | Good. Red and green binders too saturated for a 1962 works | ref_2 | 128 to 256 | mesh | L6 | `Dressing.MonitoringRoom.F4BinderShelf2` |
| fix | F4CRTBank | MonitoringRoom | 3 | Good casings. Bars are bright cyan and green stock charts: dim to one phosphor colour, name real meters | ref_3 | 118 to 255 | mesh | L5 | `Dressing.MonitoringRoom.F4CRTBank` |
| fix | Brackets_F4CRTBank | MountHardware | 3 | Good casings. Bars are bright cyan and green stock charts: dim to one phosphor colour, name real meters | ref_3 | not measured | block | L5 | `Dressing.MountHardware.Brackets_F4CRTBank` |
| fix | F4TapeDrive | RecordsOffice | 4 | Tape cabinet with an empty black window: put reels in it and let them turn | ref_1 | 125 to 256 | mesh | M4 L8 | `Dressing.RecordsOffice.F4TapeDrive` |
| fix | FilingCabinet | RecordsOffice | 9 | Texture 120 to 140 px/stud next to 240+ neighbours: rebake | ref_2 | 120 to 443 | mesh | M6 | `Dressing.RecordsOffice.FilingCabinet` |
| fix | F4ChemDosing | StoreRoom | 1 | Two plain white barrels: add fill lines, hose, bund and a printed label | ref_1 | 252 to 511 | mesh | M4 L1 | `Dressing.StoreRoom.F4ChemDosing` |
| fix | F4EndSuctionPump | StoreRoom | 1 | Good model. Move it next to the dosing equipment, or give the Store a reason for a pump | ref_7 | 234 to 509 | mesh | L1 | `Dressing.StoreRoom.F4EndSuctionPump` |
| fix | F4Eyewash | StoreRoom | 1 | Good model. Move it next to the dosing equipment, or give the Store a reason for a pump | ref_7 | 243 to 503 | mesh | L1 | `Dressing.StoreRoom.F4Eyewash` |
| fix | F4StackChair | SupervisorOffice | 8 | Texture 120 to 140 px/stud next to 240+ neighbours: rebake | ref_2 | 123 to 126 | mesh | M6 | `Dressing.SupervisorOffice.F4StackChair` |
| fix | EndA | VentRoute3_MonitoringToEastCorridor | 5 | Plain grille, same as every other vent: the escape route needs a used look (scratches, one missing screw) | ref_6 | not measured | block | M4 G2 | `Ventilation.VentRoute3_MonitoringToEastCorridor.EndA` |
| fix | EndB | VentRoute3_MonitoringToEastCorridor | 5 | Plain grille, same as every other vent: the escape route needs a used look (scratches, one missing screw) | ref_6 | not measured | block | M4 G2 | `Ventilation.VentRoute3_MonitoringToEastCorridor.EndB` |
| fix | VentCover | VentRoute3_MonitoringToEastCorridor | 10 | Plain grille, same as every other vent: the escape route needs a used look (scratches, one missing screw) | ref_6 | not measured | block | M4 G2 | `Ventilation.VentRoute3_MonitoringToEastCorridor.EndB.VentCover` |
| fix | ConcreteBay | WallModules | 98 | Cream and mildew plaster repeats one blotch, coarse close up | ref_1 | not measured | block | M4 L6 | `Architecture.WallModules.ControlRoom.ConcreteBay16` |
| fix | CoreRoom | WallModules | 3 | Strong drum, unlit until the last seconds of the floor: light it from arrival | ref_7 | not measured | block | L5 | `Architecture.WallModules.CoreRoom` |
| fix | CornerFill | WallModules | 1 | Reads well; strip and baskets repeat every bay at one brightness | ref_4 | not measured | block | L5 L6 | `Architecture.WallModules.CornerFill` |
| fix | DoorFrame | WallModules | 10 | Bare opening with no leaf, closer or kick plate | ref_6 | not measured | block | M4 | `Architecture.WallModules.ControlRoom.DoorFrame` |
| fix | ServerRoom | WallModules | 3 | Long runs at 122 px/stud, 54,456 triangles in each hall | ref_5 | not measured | block | M6 | `Architecture.WallModules.ServerRoom` |
| fix | WallModules | WallModules | 1 | Cream and mildew plaster repeats one blotch, coarse close up | ref_1 | not measured | block | M4 L6 | `Architecture.WallModules` |
| keep | F4BreakTable | BreakRoom | 1 | Fits the room, good detail | ref_2 | 122 to 256 | mesh |  | `Dressing.BreakRoom.F4BreakTable` |
| keep | F4WaterCooler | BreakRoom | 2 | Fits the room, good detail | ref_2 | 125 to 256 | mesh |  | `Dressing.BreakRoom.F4WaterCooler` |
| keep | F4Backflow | Circulation | 1 | Reads as real plant at 2 to 6 studs | ref_1 | 245 to 508 | mesh |  | `Dressing.Circulation.F4Backflow` |
| keep | F4NoticeBoard | Circulation | 6 | Fits the room, good detail | ref_2 | 171 to 1190 | mesh |  | `Dressing.Circulation.F4NoticeBoard2` |
| keep | MaintenanceCart | Circulation | 1 | Clear silhouette, bevels, wear, right place | ref_5 | 127 to 235 | mesh |  | `Dressing.Circulation.MaintenanceCart` |
| keep | Stepladder | Circulation | 1 | Clear silhouette, bevels, wear, right place | ref_5 | 249 to 506 | mesh |  | `Dressing.Circulation.Stepladder` |
| keep | Workstation | Circulation | 9 | Fits the room, good detail | ref_2 | 502 to 767 | mesh |  | `Dressing.Circulation.Workstation` |
| keep | F4SwivelChair | ControlRoom | 10 | Fits the room, good detail | ref_2 | 122 to 251 | mesh |  | `Dressing.ControlRoom.Workstation.F4SwivelChair` |
| keep | F4UPSCabinet | ControlRoom | 6 | Reads as real plant at 2 to 6 studs | ref_1 | 170 to 341 | mesh |  | `Dressing.ControlRoom.F4UPSCabinet2` |
| keep | DistributionCubicle | CoreRoom | 3 | Clear silhouette, bevels, wear, right place | ref_5 | not measured | mesh |  | `Dressing.CoreRoom.DistributionCubicle_4` |
| keep | F4Actuator | CoreRoom | 1 | Reads as real plant at 2 to 6 studs | ref_1 | 241 to 510 | mesh |  | `Dressing.CoreRoom.F4Actuator` |
| keep | F4AirReceiver | CoreRoom | 1 | Reads as real plant at 2 to 6 studs | ref_1 | 241 to 511 | mesh |  | `Dressing.CoreRoom.F4AirReceiver` |
| keep | F4FilterUnit | CoreRoom | 2 | Reads as real plant at 2 to 6 studs | ref_1 | 237 to 503 | mesh |  | `Dressing.CoreRoom.F4FilterUnit` |
| keep | F4MCC | CoreRoom | 2 | Clear silhouette, bevels, wear, right place | ref_5 | 464 to 511 | mesh |  | `Dressing.CoreRoom.F4MCC` |
| keep | F4PressureFilter | CoreRoom | 2 | Clear silhouette, bevels, wear, right place | ref_5 | 242 to 508 | mesh |  | `Dressing.CoreRoom.F4PressureFilter` |
| keep | F4VerticalPump | CoreRoom | 2 | Clear silhouette, bevels, wear, right place | ref_5 | 238 to 509 | mesh |  | `Dressing.CoreRoom.F4VerticalPump` |
| keep | F4CableDrum | CorridorServices | 1 | Clear silhouette, bevels, wear, right place | ref_5 | 242 to 492 | mesh |  | `Dressing.CorridorServices.F4CableDrum` |
| keep | F4Compressor | CorridorServices | 1 | Clear silhouette, bevels, wear, right place | ref_5 | 233 to 509 | mesh |  | `Dressing.CorridorServices.F4Compressor` |
| keep | F4DrumRack | CorridorServices | 1 | Clear silhouette, bevels, wear, right place | ref_5 | 241 to 511 | mesh |  | `Dressing.CorridorServices.F4DrumRack` |
| keep | F4IBC | CorridorServices | 2 | Clear silhouette, bevels, wear, right place | ref_5 | 244 to 498 | mesh |  | `Dressing.CorridorServices.F4IBC` |
| keep | F4Lockout | CorridorServices | 1 | Reads as real plant at 2 to 6 studs | ref_1 | not measured | block |  | `Dressing.CorridorServices.F4Lockout` |
| keep | F4PartsShelf | CorridorServices | 1 | Fits the room, good detail | ref_2 | 242 to 509 | mesh |  | `Dressing.CorridorServices.F4PartsShelf` |
| keep | F4Workbench | CorridorServices | 1 | Fits the room, good detail | ref_2 | 254 to 511 | mesh |  | `Dressing.CorridorServices.F4Workbench2` |
| keep | GasCylinders | CorridorServices | 1 | Clear silhouette, bevels, wear, right place | ref_5 | 162 to 433 | mesh |  | `Dressing.CorridorServices.GasCylinders` |
| keep | InspectionBoard | CorridorServices | 3 | Fits the room, good detail | ref_2 | 232 to 523 | mesh |  | `Dressing.CorridorServices.InspectionBoard` |
| keep | ScaffoldTower | CorridorServices | 1 | Clear silhouette, bevels, wear, right place | ref_5 | not measured | mesh |  | `Dressing.CorridorServices.ScaffoldTower` |
| keep | F4WaterJugs | LockerRoom | 1 | Fits the room, good detail | ref_2 | 497 to 497 | mesh |  | `Dressing.LockerRoom.F4WaterJugs` |
| keep | WorkOrderShelf | MonitoringRoom | 3 | Fits the room, good detail | ref_2 | not measured | mesh |  | `Dressing.MonitoringRoom.WorkOrderShelf` |
| keep | F4OfficeDesk | RecordsOffice | 10 | Fits the room, good detail | ref_2 | 124 to 256 | mesh |  | `Dressing.RecordsOffice.Workstation.F4OfficeDesk` |
| keep | F4AirHandler | ServerRoom | 2 | Reads as real plant at 2 to 6 studs | ref_1 | 128 to 256 | mesh |  | `Dressing.ServerRoom.F4AirHandler` |
| keep | F4BatteryRack | ServerRoom | 1 | Reads as real plant at 2 to 6 studs | ref_1 | 240 to 510 | mesh |  | `Dressing.ServerRoom.F4BatteryRack` |
| keep | F4ChartCabinet | SupervisorOffice | 1 | Reads as real plant at 2 to 6 studs | ref_1 | 174 to 511 | mesh |  | `Dressing.SupervisorOffice.F4ChartCabinet` |
| keep | F4TerminalFrame | WiringRoom | 4 | Reads as real plant at 2 to 6 studs | ref_1 | 246 to 512 | mesh |  | `Dressing.WiringRoom.F4TerminalFrame` |
| not judged | BulkheadRed | AccentLights | 4 | View missed the object or shows it too small: reshoot |  | 949 to 1005 | mesh |  | `LightingGroups.AccentLights.BulkheadRed` |
| not judged | EmergencyLight | AccentLights | 23 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `LightingGroups.AccentLights.EmergencyLight` |
| not judged | Architecture | Architecture | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `Architecture` |
| not judged | BreakRoom_air | BreakRoom | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.BreakRoom.BreakRoom_air` |
| not judged | BreakRoom_water | BreakRoom | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.BreakRoom.BreakRoom_water` |
| not judged | F4Bottle | BreakRoom | 2 | View missed the object or shows it too small: reshoot |  | 493 to 493 | mesh |  | `Dressing.BreakRoom.F4Bottle` |
| not judged | F4Lunchbox | BreakRoom | 1 | View missed the object or shows it too small: reshoot |  | 507 to 992 | mesh |  | `Dressing.BreakRoom.F4Lunchbox` |
| not judged | F4Mug | BreakRoom | 13 | View missed the object or shows it too small: reshoot |  | 978 to 1020 | mesh |  | `Dressing.BreakRoom.F4Mug` |
| not judged | CableReel | Circulation | 2 | Drew plain white in Studio though a map is assigned: check that it loads, then judge | ref_2 | 240 to 509 | mesh | M3 | `Dressing.Circulation.CableReel` |
| not judged | F4CRT | Circulation | 9 | View missed the object or shows it too small: reshoot |  | 506 to 512 | mesh |  | `Dressing.Circulation.Workstation.F4CRT3` |
| not judged | F4DeskPhone | Circulation | 6 | View missed the object or shows it too small: reshoot |  | 249 to 252 | mesh |  | `Dressing.Circulation.Workstation.F4DeskPhone` |
| not judged | F4Stapler | Circulation | 1 | View missed the object or shows it too small: reshoot |  | 502 to 1012 | mesh |  | `Dressing.Circulation.Workstation.F4Stapler` |
| not judged | F4Toolbox | Circulation | 5 | View missed the object or shows it too small: reshoot |  | 127 to 253 | mesh |  | `Dressing.Circulation.F4Toolbox` |
| not judged | F4WallClock | Circulation | 6 | View missed the object or shows it too small: reshoot |  | 252 to 252 | mesh |  | `Dressing.Circulation.F4WallClock` |
| not judged | FireExtinguisher | Circulation | 11 | View missed the object or shows it too small: reshoot |  | 482 to 977 | mesh |  | `Dressing.Circulation.FireExtinguisher` |
| not judged | HazardCone | Circulation | 4 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `Dressing.Circulation.HazardCone` |
| not judged | ReuseKeyboard | Circulation | 10 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `Dressing.Circulation.Workstation.ReuseKeyboard` |
| not judged | CoinStash | CoinStash2 | 9 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `CoinStashes.CoinStash2` |
| not judged | F4Annunciator | ControlRoom | 2 | View missed the object or shows it too small: reshoot |  | 120 to 256 | mesh |  | `Dressing.ControlRoom.F4Annunciator` |
| not judged | F4Clipboard | ControlRoom | 5 | View missed the object or shows it too small: reshoot |  | 812 to 984 | mesh |  | `Dressing.ControlRoom.Workstation.F4Clipboard` |
| not judged | F4Headset | ControlRoom | 5 | View missed the object or shows it too small: reshoot |  | 502 to 986 | mesh |  | `Dressing.ControlRoom.Workstation.F4Headset` |
| not judged | F4PenCup | ControlRoom | 8 | View missed the object or shows it too small: reshoot |  | 470 to 983 | mesh |  | `Dressing.ControlRoom.Workstation.F4PenCup` |
| not judged | F4FlowMeter | CoreRoom | 1 | View missed the object or shows it too small: reshoot |  | 246 to 508 | mesh |  | `Dressing.CoreRoom.F4FlowMeter` |
| not judged | F4Hoist | CoreRoom | 1 | View missed the object or shows it too small: reshoot |  | 244 to 510 | mesh |  | `Dressing.CoreRoom.F4Hoist` |
| not judged | FloorMarks | CoreRoom | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Dressing.CoreRoom.FloorMarks` |
| not judged | BreakerPanel | CorridorServices | 2 | View missed the object or shows it too small: reshoot |  | 658 to 682 | mesh |  | `Dressing.CorridorServices.MainDisconnect.BreakerPanel` |
| not judged | DrainChannel | CorridorServices | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Dressing.CorridorServices.DrainChannel` |
| not judged | F4MeterBox | CorridorServices | 1 | View missed the object or shows it too small: reshoot |  | 247 to 511 | mesh |  | `Dressing.CorridorServices.MeterCabinet.F4MeterBox` |
| not judged | IsolatorSwitch | CorridorServices | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `Dressing.CorridorServices.IsolatorSwitch` |
| not judged | MainDisconnect | CorridorServices | 2 | View missed the object or shows it too small: reshoot |  | 559 to 682 | mesh |  | `Dressing.CorridorServices.MainDisconnect` |
| not judged | MeterCabinet | CorridorServices | 1 | View missed the object or shows it too small: reshoot |  | 247 to 511 | mesh |  | `Dressing.CorridorServices.MeterCabinet` |
| not judged | Service_MechanicalBench | CorridorServices | 1 | Drew plain white in Studio though a map is assigned: check that it loads, then judge | ref_2 | not measured | mesh | M3 | `Dressing.CorridorServices.Service_MechanicalBench` |
| not judged | DroppedTorch | DroppedTorches | 4 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `MartyF4.DroppedTorches.DroppedTorch1` |
| not judged | EmergencyLamp | EmergencyLamps | 12 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `MartyF4.EmergencyLamps.EmergencyLamp` |
| not judged | Bay_-1 | FloorCeilingModules | 7 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.ControlRoom.Bay_-1_4` |
| not judged | Bay_-2 | FloorCeilingModules | 7 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.HallB.Bay_-2_7` |
| not judged | Bay_-3 | FloorCeilingModules | 5 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.SupervisorOffice.Bay_-3_5` |
| not judged | Bay_-4 | FloorCeilingModules | 5 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.HallA.Bay_-4_3` |
| not judged | Bay_-5 | FloorCeilingModules | 2 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.HallA.Bay_-5_3` |
| not judged | Bay_-6 | FloorCeilingModules | 5 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.WiringRoom.Bay_-6_7` |
| not judged | Bay_-7 | FloorCeilingModules | 5 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.WiringRoom.Bay_-7_6` |
| not judged | Bay_-8 | FloorCeilingModules | 3 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.ServerRoom.Bay_-8_2` |
| not judged | Bay_-9 | FloorCeilingModules | 3 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.ServerRoom.Bay_-9_3` |
| not judged | Bay_1 | FloorCeilingModules | 7 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.ControlRoom.Bay_1_6` |
| not judged | Bay_2 | FloorCeilingModules | 7 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.RecordsOffice.Bay_2_5` |
| not judged | Bay_3 | FloorCeilingModules | 5 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.RecordsOffice.Bay_3_4` |
| not judged | Bay_5 | FloorCeilingModules | 2 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.HallA.Bay_5_3` |
| not judged | Bay_6 | FloorCeilingModules | 4 | Floor drew plain white (BW4_CheckerLino): check that the map loads, then judge | ref_3 | not measured | block | M3 L6 | `Architecture.FloorCeilingModules.BreakRoom.Bay_6_6` |
| not judged | Bay_7 | FloorCeilingModules | 4 | Floor drew plain white (BW4_CheckerLino): check that the map loads, then judge | ref_3 | not measured | block | M3 L6 | `Architecture.FloorCeilingModules.BreakRoom.Bay_7_7` |
| not judged | EastCorridor | FloorCeilingModules | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.EastCorridor` |
| not judged | Vestibule | FloorCeilingModules | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.FloorCeilingModules.Vestibule` |
| not judged | DanglingWires | HangingWires | 5 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `Dressing.HangingWires.Clutter_DanglingWires` |
| not judged | Keycard | Keycard | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `Interactables.Keycard` |
| not judged | LiftLanding | LiftLanding | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.LiftLanding` |
| not judged | LiveWire | LiveWires | 2 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `Dressing.LiveWires.LiveWire` |
| not judged | F4Cans | LockerRoom | 1 | View missed the object or shows it too small: reshoot |  | 493 to 991 | mesh |  | `Dressing.LockerRoom.F4Cans` |
| not judged | F4Lantern | LockerRoom | 1 | View missed the object or shows it too small: reshoot |  | 955 to 982 | mesh |  | `Dressing.LockerRoom.F4Lantern` |
| not judged | LockerRoom_air | LockerRoom | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.LockerRoom.LockerRoom_air` |
| not judged | LockerRoom_water | LockerRoom | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.LockerRoom.LockerRoom_water` |
| not judged | RF_KBCable | MainControlDesk | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Interactables.MainControlDesk.ConsoleKeyboard.RF_KBCable` |
| not judged | WorkPendant | MixedFixtures | 3 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `LightingGroups.MixedFixtures.WorkPendant` |
| not judged | Monitoring_air | Monitoring | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.Monitoring.Monitoring_air` |
| not judged | Monitoring_water | Monitoring | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.Monitoring.Monitoring_water` |
| not judged | F4DeskFan | MonitoringRoom | 3 | View missed the object or shows it too small: reshoot |  | 322 to 988 | mesh |  | `Dressing.MonitoringRoom.F4DeskFan2` |
| not judged | F4Flashlight | MonitoringRoom | 1 | View missed the object or shows it too small: reshoot |  | 502 to 1016 | mesh |  | `Dressing.MonitoringRoom.Workstation.F4Flashlight` |
| not judged | F4Notebook | MonitoringRoom | 1 | View missed the object or shows it too small: reshoot |  | 361 to 965 | mesh |  | `Dressing.MonitoringRoom.F4Notebook` |
| not judged | F4WallFan | MonitoringRoom | 4 | View missed the object or shows it too small: reshoot |  | 127 to 247 | mesh |  | `Dressing.MonitoringRoom.F4WallFan` |
| not judged | PipeJoin_Nov | MonitoringRoom | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Dressing.MonitoringRoom.F4UVReactor.PipeJoin_Nov30` |
| not judged | WasteBin | MonitoringRoom | 5 | View missed the object or shows it too small: reshoot |  | 121 to 122 | mesh |  | `Dressing.MonitoringRoom.WasteBin` |
| not judged | Conduit | MountHardware | 45 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Dressing.MountHardware.Conduit_EmergencyLight_RV2` |
| not judged | Strap_FireExtinguisher | MountHardware | 11 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Dressing.MountHardware.Strap_FireExtinguisher` |
| not judged | BreakRoomRadio | Radios | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Interactables.Radios.BreakRoomRadio` |
| not judged | ControlPA | Radios | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Interactables.Radios.ControlPA` |
| not judged | GuardDeskRadio | Radios | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Interactables.Radios.GuardDeskRadio` |
| not judged | SupervisorRadio | Radios | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Interactables.Radios.SupervisorRadio` |
| not judged | Visual_Nov | Radios | 4 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Interactables.Radios.SupervisorRadio.Visual_Nov30` |
| not judged | WiringRadio | Radios | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Interactables.Radios.WiringRadio` |
| not judged | F4Folder | RecordsOffice | 2 | View missed the object or shows it too small: reshoot |  | 487 to 967 | mesh |  | `Dressing.RecordsOffice.Workstation.F4Folder` |
| not judged | F4KeyRing | RecordsOffice | 3 | View missed the object or shows it too small: reshoot |  | 505 to 1006 | mesh |  | `Dressing.RecordsOffice.Workstation.F4KeyRing` |
| not judged | F4TapeReels | RecordsOffice | 2 | View missed the object or shows it too small: reshoot |  | 1003 to 1021 | mesh |  | `Dressing.RecordsOffice.F4TapeReels` |
| not judged | F4Thermos | RecordsOffice | 2 | View missed the object or shows it too small: reshoot |  | 488 to 996 | mesh |  | `Dressing.RecordsOffice.F4Thermos` |
| not judged | RecordsOffice_air | RecordsOffice | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.RecordsOffice.RecordsOffice_air` |
| not judged | RecordsOffice_water | RecordsOffice | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.RecordsOffice.RecordsOffice_water` |
| not judged | WallTelephone | RecordsOffice | 6 | View missed the object or shows it too small: reshoot |  | 1015 to 1015 | mesh |  | `Dressing.RecordsOffice.WallTelephone` |
| not judged | CagedFluorescent | ServerRoom | 58 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `LightingGroups.ServerRoom.CagedFluorescent` |
| not judged | F4CableTray | ServerRoom | 8 | View missed the object or shows it too small: reshoot |  | 109 to 128 | mesh |  | `Dressing.ServerRoom.RackTrays.F4CableTray` |
| not judged | Services | Services | 1 | View missed the object or shows it too small: reshoot |  | 123 to 123 | mesh |  | `Services` |
| not judged | Crate_plastic | StoreRoom | 1 | View missed the object or shows it too small: reshoot |  | 127 to 202 | mesh |  | `Dressing.StoreRoom.Crate_plastic` |
| not judged | StoreRoom_air | StoreRoom | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.StoreRoom.StoreRoom_air` |
| not judged | StoreRoom_water | StoreRoom | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.StoreRoom.StoreRoom_water` |
| not judged | F4DeskLamp | SupervisorOffice | 4 | View missed the object or shows it too small: reshoot |  | 231 to 252 | mesh |  | `Dressing.SupervisorOffice.Workstation.F4DeskLamp` |
| not judged | F4PaperStack | SupervisorOffice | 3 | View missed the object or shows it too small: reshoot |  | 1024 to 1024 | mesh |  | `Dressing.SupervisorOffice.Workstation.F4PaperStack` |
| not judged | SupervisorOffice_air | SupervisorOffice | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.SupervisorOffice.SupervisorOffice_air` |
| not judged | SupervisorOffice_water | SupervisorOffice | 1 | View missed the object or shows it too small: reshoot |  | not measured | mesh |  | `RoomPipework.SupervisorOffice.SupervisorOffice_water` |
| not judged | Duct | VentRoute3_MonitoringToEastCorridor | 5 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Ventilation.VentRoute3_MonitoringToEastCorridor.Duct` |
| not judged | VentRoute | VentRoute3_MonitoringToEastCorridor | 5 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Ventilation.VentRoute3_MonitoringToEastCorridor` |
| not judged | BreakRoom | WallModules | 3 | Floor drew plain white (BW4_CheckerLino): check that the map loads, then judge | ref_3 | not measured | block | M3 L6 | `Architecture.WallModules.BreakRoom` |
| not judged | Circulation | WallModules | 2 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.WallModules.Circulation` |
| not judged | ControlRoom | WallModules | 3 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.WallModules.ControlRoom` |
| not judged | DoorHeader | WallModules | 2 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.WallModules.RecordsOffice.DoorHeader` |
| not judged | DoorJambBay | WallModules | 22 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.WallModules.ControlRoom.DoorJambBay` |
| not judged | MonitoringRoom | WallModules | 3 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.WallModules.MonitoringRoom` |
| not judged | RecordsOffice | WallModules | 3 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.WallModules.RecordsOffice` |
| not judged | StoreRoom | WallModules | 3 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.WallModules.StoreRoom` |
| not judged | SupervisorOffice | WallModules | 3 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.WallModules.SupervisorOffice` |
| not judged | VentBay | WallModules | 10 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.WallModules.BreakRoom.VentBay` |
| not judged | WindowBay_Low | WallModules | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Architecture.WallModules.ControlRoom.WindowBay_Low` |
| not judged | F4CableCoil | WiringRoom | 6 | View missed the object or shows it too small: reshoot |  | 480 to 480 | mesh |  | `Dressing.WiringRoom.F4CableCoil` |
| not judged | F4FuelTank | WiringRoom | 1 | View missed the object or shows it too small: reshoot |  | 240 to 509 | mesh |  | `Dressing.WiringRoom.F4FuelTank` |
| not judged | F4Generator | WiringRoom | 1 | View missed the object or shows it too small: reshoot |  | 237 to 504 | mesh |  | `Dressing.WiringRoom.F4Generator` |
| not judged | PanelFix_Nov | WiringRoom | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Dressing.WiringRoom.F4Generator.PanelFix_Nov30` |
| not judged | SilencerSupports | WiringRoom | 1 | View missed the object or shows it too small: reshoot |  | not measured | block |  | `Dressing.WiringRoom.F4Generator.SilencerSupports` |
| remove | F4PipeRiser | BreakRoom | 1 | Rust-red riser and clean pipes stand in front of the Break Room wall | ref_7 | 244 to 507 | mesh | L1 | `Dressing.BreakRoom.F4PipeRiser` |
| remove | F4HoseReel | MonitoringRoom | 1 | Process equipment in the Monitoring Room | ref_7 | 244 to 508 | mesh | L1 | `Dressing.MonitoringRoom.F4HoseReel` |
| remove | F4UVReactor | MonitoringRoom | 1 | Process equipment in the Monitoring Room | ref_7 | 254 to 510 | mesh | L1 | `Dressing.MonitoringRoom.F4UVReactor` |
| remove | F4Analyser | RecordsOffice | 1 | Process equipment in the Records Office. Reuse the model in the Core Room or Store | ref_7 | 246 to 510 | mesh | L1 | `Dressing.RecordsOffice.F4Analyser` |
| remove | F4ChlorineRack | RecordsOffice | 1 | Process equipment in the Records Office. Reuse the model in the Core Room or Store | ref_7 | 231 to 508 | mesh | L1 | `Dressing.RecordsOffice.F4ChlorineRack` |
| remove | F4GaugeBoard | RecordsOffice | 1 | Process equipment in the Records Office. Reuse the model in the Core Room or Store | ref_7 | 241 to 511 | mesh | L1 | `Dressing.RecordsOffice.F4GaugeBoard` |
| remove | F4Header | RecordsOffice | 1 | Process equipment in the Records Office. Reuse the model in the Core Room or Store | ref_7 | 242 to 502 | mesh | L1 | `Dressing.RecordsOffice.F4Header` |
| remove | F4SampleBench | RecordsOffice | 1 | Process equipment in the Records Office. Reuse the model in the Core Room or Store | ref_7 | 249 to 511 | mesh | L1 | `Dressing.RecordsOffice.F4SampleBench` |
| remove | F4SectionalTank | SupervisorOffice | 1 | Good tank, but it fills the Supervisor's Office. An office needs a desk, files and a window | ref_7 | 244 to 511 | mesh | L1 | `Dressing.SupervisorOffice.F4SectionalTank` |
| replace | F4PaperBalls | BreakRoom | 2 | Blank flat sheets with no print: no paper on the floor can be read | ref_1 | not measured | mesh | M3 M4 | `Dressing.BreakRoom.F4PaperBalls3` |
| replace | BreakerBank | BreakerBank | 1 | Order strip is five saturated flat squares, slots read as black tangles, no numbers on the levers | ref_6 | 127 to 256 | mesh | M4 G2 | `Interactables.BreakerBank` |
| replace | CabinetVisual | BreakerBank | 1 | Order strip is five saturated flat squares, slots read as black tangles, no numbers on the levers | ref_6 | 127 to 256 | mesh | M4 G2 | `Interactables.BreakerBank.CabinetVisual` |
| replace | Display | BreakerBank | 3 | Order strip is five saturated flat squares, slots read as black tangles, no numbers on the levers | ref_6 | not measured | block | M4 G2 | `Interactables.BreakerBank.Display` |
| replace | Lever1_Red | BreakerBank | 1 | Order strip is five saturated flat squares, slots read as black tangles, no numbers on the levers | ref_6 | not measured | block | M4 G2 | `Interactables.BreakerBank.LeverPanel.Lever1_Red` |
| replace | Lever2_Yellow | BreakerBank | 1 | Order strip is five saturated flat squares, slots read as black tangles, no numbers on the levers | ref_6 | not measured | block | M4 G2 | `Interactables.BreakerBank.LeverPanel.Lever2_Yellow` |
| replace | Lever3_Green | BreakerBank | 1 | Order strip is five saturated flat squares, slots read as black tangles, no numbers on the levers | ref_6 | not measured | block | M4 G2 | `Interactables.BreakerBank.LeverPanel.Lever3_Green` |
| replace | Lever4_Blue | BreakerBank | 1 | Order strip is five saturated flat squares, slots read as black tangles, no numbers on the levers | ref_6 | not measured | block | M4 G2 | `Interactables.BreakerBank.LeverPanel.Lever4_Blue` |
| replace | Lever5_White | BreakerBank | 1 | Order strip is five saturated flat squares, slots read as black tangles, no numbers on the levers | ref_6 | not measured | block | M4 G2 | `Interactables.BreakerBank.LeverPanel.Lever5_White` |
| replace | LeverPanel | BreakerBank | 1 | Order strip is five saturated flat squares, slots read as black tangles, no numbers on the levers | ref_6 | not measured | block | M4 G2 | `Interactables.BreakerBank.LeverPanel` |
| replace | CardReader | CardReader | 1 | Small dark box in shadow beside the door, hard to find | ref_6 | not measured | block | G2 M4 | `Interactables.CardReader` |
| replace | ReaderVisual | CardReader | 1 | Small dark box in shadow beside the door, hard to find | ref_6 | not measured | block | G2 M4 | `Interactables.CardReader.ReaderVisual` |
| replace | F4PaperSheets | Circulation | 16 | Blank flat sheets with no print: no paper on the floor can be read | ref_1 | not measured | mesh | M3 M4 | `Dressing.Circulation.F4PaperSheets3` |
| replace | RV2_ArchiveStack | Circulation | 7 | Plain cardboard blocks, no own map | ref_2 | not measured | mesh | M3 M4 | `Dressing.Circulation.RV2_ArchiveStack` |
| replace | RV2_SackPallet | CorridorServices | 3 | Plain cardboard blocks, no own map | ref_2 | not measured | mesh | M3 M4 | `Dressing.CorridorServices.RV2_SackPallet` |
| replace | BW30Visual | MainControlDesk | 4 | Front reads (three big dials); the back is one blank slab seen from the south door, the dials face one way, prompt text covers a dial | ref_3 | not measured | mesh | L2 M4 | `Interactables.MainControlDesk.BW30Visual` |
| replace | ConsoleKeyboard | MainControlDesk | 1 | Front reads (three big dials); the back is one blank slab seen from the south door, the dials face one way, prompt text covers a dial | ref_3 | not measured | mesh | L2 M4 | `Interactables.MainControlDesk.ConsoleKeyboard` |
| replace | ConsoleVisual | MainControlDesk | 1 | Front reads (three big dials); the back is one blank slab seen from the south door, the dials face one way, prompt text covers a dial | ref_3 | 474 to 511 | mesh | L2 M4 | `Interactables.MainControlDesk.ConsoleVisual` |
| replace | F4DialConsole | MainControlDesk | 1 | Front reads (three big dials); the back is one blank slab seen from the south door, the dials face one way, prompt text covers a dial | ref_3 | 474 to 511 | mesh | L2 M4 | `Interactables.MainControlDesk.ConsoleVisual.F4DialConsole2` |
| replace | MainControlDesk | MainControlDesk | 1 | Front reads (three big dials); the back is one blank slab seen from the south door, the dials face one way, prompt text covers a dial | ref_3 | 474 to 511 | mesh | L2 M4 | `Interactables.MainControlDesk` |
| replace | F4DiskCabinet | MonitoringRoom | 6 | Plain white box | ref_1 | 155 to 341 | mesh | M4 | `Dressing.MonitoringRoom.F4DiskCabinet2` |
| replace | RadioSet | RadioSet | 1 | Plain box, printed scale wraps onto two lines, flat yellow glow | ref_3 | not measured | mesh | M2 M4 | `Interactables.RadioSet` |
| replace | RebootConsole | RebootConsole | 1 | Block table, thin sign on two posts, one flat red disc: the weakest model on the most important spot. Keep the READY / ONLINE / OFFLINE words | ref_3 | not measured | mesh | L2 M2 M4 | `Interactables.RebootConsole` |
| replace | ServerDoor | ServerDoor | 1 | Orange hazard blocks and a cyan lamp read as an arcade door | ref_6 | not measured | block | L5 M4 | `Interactables.ServerDoor` |
| replace | F4ServerRack | ServerRoom | 20 | Plain pale slab closes the aisle end, no vents, badge or cable entry | ref_1 | 116 to 256 | mesh | M4 L4 | `Dressing.ServerRoom.F4ServerRack` |
| replace | UploadTerminal | UploadTerminal | 1 | Flat black pedestal, modern shell text (node4:~$) in a 1970s works, blue flood light | ref_1 | not measured | mesh | L1 L5 M4 | `Interactables.UploadTerminal` |
| replace | ServerDoorFrame | WallModules | 2 | Orange hazard blocks and a cyan lamp read as an arcade door | ref_6 | not measured | block | L5 M4 | `Architecture.WallModules.ServerRoom.ServerDoorFrame` |
| replace | BW32Visual | WirePanel | 1 | White box with four rubbery saturated cables, no terminals or labels, glare on the back plate, no own map | ref_6 | not measured | mesh | M3 M4 | `Interactables.WirePanel.BW32Visual` |
| replace | WirePanel | WirePanel | 1 | White box with four rubbery saturated cables, no terminals or labels, glare on the back plate, no own map | ref_6 | not measured | mesh | M3 M4 | `Interactables.WirePanel` |
