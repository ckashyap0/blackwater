--!nonstrict
-- FLOOR 2, THE CLEARWELL (R101; rebuilt R106, Ryan 2026-12-30): builds the whole authored model.
-- Three sources: K = our geometry kits (art/r101 kit*.py, colour from MaterialVariants), B = the baked Blender kit (art/ryan_f3kit props_y.py),
-- L = models the game already owned (ServerStorage.ArtTools.F2Lib, made by art/r101/F2LibMake.luau from Floors 5, 4, 3 and the R50 clearwell).
-- Coordinates are IN-GAME ones (lift dock at 0,20,-8; -Z = away from the lift); OFF moves it to its authoring place. Tank floor = 2.3.
-- Build(kit) makes Workspace.BlackwaterAuthoring.Level2_New. Studio tool only (ServerStorage.ArtTools).
local M={}
local OFF=Vector3.new(0,-450,0)
M.OFF=OFF
local K={['FloodDoor__Dark']={0,5.5,-0,14.8,11,0.5},['FloodDoor__Grey']={0,5.5,-0,14.6,10.8,1.1},['FloodDoor__Steel']={0,5.5,-0,13.24,8.04,0.76},['FloodDoor__Rubber']={0,-0.03,-0,14.6,0.18,0.4},['FloodDoor__Yellow']={0,0.935,-0,14.7,0.63,0.58},['DoorGear__Grey']={0,0,0.35,2,2.4,0.7},['DoorGear__Steel']={-1.15,0,0.996,2.9,0.6,1.608},['DoorGear__Brass']={0,0.875,0.715,1,0.25,0.05},['Column__Conc']={0,18,-0,10,36,10},['Headstock__Green']={0,1.625,-0,2,3.25,2},['Headstock__Steel']={0,2.715,-0,1.728,5.07,1.749},['Headstock__Brass']={0,2.75,0.7,0.56,0.4,0.08},['Wheel__Red']={0.001,0,0,2.497,0.36,2.498},['Wheel__Steel']={0,0.26,-0,0.208,0.16,0.24},['BigWheel__Red']={0.001,0,0,3.657,0.48,3.658},['BigWheel__Steel']={1.7,0.375,-0,0.217,0.75,0.217},['LampSwitch__Grey']={0,0,0.29,1.1,1.6,0.58},['LampSwitch__Steel']={0,4.15,0.315,0.887,10.5,0.63},['LampSwitch__Dark']={0,0,0.59,0.24,0.64,0.06},['Lever__Steel']={0,0.275,-0,0.14,0.55,0.1},['Lever__Red']={0,0.67,-0,0.273,0.34,0.28},['Bulkhead__Grey']={0,0,0.15,1.24,1.24,0.3},['Bulkhead__Glow']={0,0,0.53,0.92,0.92,0.58},['Bulkhead__Dark']={-0.001,-0.001,0.606,1.168,1.168,0.698},['Batten__Grey']={0,-0.275,-0,5.2,0.55,0.68},['Batten__Glow']={0,-0.4,-0,4.8,0.198,0.517},['Intercom__Grey']={0,0,0.21,1.6,2.3,0.42},['Intercom__Dark']={0,0.475,0.43,1.24,0.85,0.06},['Intercom__Steel']={0.012,3.458,0.305,1.145,8.685,0.39},['Intercom__Red']={0.3,-0.6,0.5,0.394,0.4,0.16},['Intercom__Lamp']={-0.35,-0.6,0.51,0.234,0.24,0.18},['Rail__Yellow']={0,1.749,-0,8.197,3.499,0.198},['Rail__Steel']={0,0.04,-0,8.52,0.08,0.52},['Stair__Steel']={0,8.85,11.9,6.2,17.7,24.2},['Stair__Yellow']={0,10.84,12,6.193,20.88,24.18},['Stair__Tread']={0,8.79,12.01,5.8,16.05,22.82},['Cylinder__Tank']={0,2.35,-0,3.02,3.02,7.8},['Cylinder__Yellow']={0,2.35,-0,3.02,3.02,0.44},['Cylinder__Steel']={0,0.775,-0,3.4,1.55,5.4},['Cylinder__Brass']={0,2.95,3.89,0.44,0.44,0.78},['Cylinder__Copper']={0,4.747,4.415,0.14,3.707,0.71},['ValveKey__Red']={0.001,0,-0,0.957,0.958,0.12},['ValveKey__Brass']={0,0,0.02,0.228,0.24,0.28},['Chlorinator__Cream']={0,3.5,0.75,4.4,7,1.5},['Chlorinator__Grey']={0,4.9,1.55,3.9,3.6,0.1},['Chlorinator__Glass']={0,4.75,1.85,2.79,2.3,0.4},['Chlorinator__Brass']={0,4.75,1.85,2.926,2.8,0.54},['Chlorinator__Dark']={0,1.8,1.55,1.5,1.8,0.14},['Chlorinator__Copper']={0,10.25,0.7,3.44,6.5,0.24},['BigLever__Steel']={0,0.73,-0,0.4,1.94,0.48},['BigLever__Red']={0,1.97,-0,0.4,0.74,0.4},['Shower__Yellow']={0,5.429,1.598,1.6,10.859,2.804},['Shower__Steel']={0,3.55,1.25,1,7.1,2.7},['Shower__Conc']={0,0.175,2.3,4.8,0.35,4.6},['Pump__Conc']={0,0.55,-1.1,5.2,1.1,9},['Pump__Dark']={0,1.25,-1.1,4,0.3,8.2},['Pump__Blue']={0,3.475,1,5.52,4.25,3},['Pump__Steel']={0,3,0.05,5.68,2.283,7.1},['Pump__Yellow']={0,3.714,-1.35,1.238,0.812,1.9},['Pump__Grey']={0.166,3.265,-4.075,3.669,3.83,3.75},['Pump__Brass']={0,6,1,0.663,1,0.68},['Starter__Grey']={0,3.1,0.05,2.2,6.2,1.3},['Starter__Dark']={0,4.75,0.715,1.2,1.1,0.07},['Starter__Steel']={0.295,9.15,0.331,1.21,13.1,0.978},['Button__Lamp']={0,0,0.1,0.48,0.48,0.2},['Inlet__Rust']={0,0,0.45,12.2,12.2,2.9},['Inlet__Steel']={0,0,2.025,11.409,11.462,0.25},['Door__Dark']={0,4.75,-0,7,9.5,1.3},['Gauge__Cream']={0,6.8,0.06,1.4,13.6,0.12},['Gauge__Dark']={-0.31,6.78,0.13,0.62,13.06,0.06},['Lifebuoy__Cream']={0,0,0.3,2.421,2.421,0.524},['Lifebuoy__Red']={0,0,0.3,2.434,2.434,0.536},['Lifebuoy__Rope']={-0,-0,0.3,2.756,2.756,0.087},['Lifebuoy__Steel']={0,0.975,0.175,0.24,0.45,0.35},['Bench__Wood']={0,1.85,-0,6,0.2,1.58},['Bench__Dark']={0,0.897,-0.001,4.98,1.81,1.577},['Extinguisher__Red']={0,1.025,0.5,0.792,2.05,0.8},['Extinguisher__Dark']={0.219,1.447,0.6,0.599,1.706,0.6},['Extinguisher__Steel']={0,1.275,0.07,0.6,0.15,0.14},['WallPipe__Blue']={0,0,1.1,16.32,1.637,1.637},['WallPipe__Steel']={0,-0.2,0.92,16.48,2.2,1.84},['PipeRise__Blue']={0,4.75,-0,2.64,9.5,2.64},['PipeRise__Steel']={0,4.75,-0,2.283,9.58,2.302},
 -- (R104) kit 3
 ['Arcade__Conc']={0,17.85,1.7,24,35.7,3.4},['Arcade__Trim']={0,15.45,1.925,24,30.9,3.85},['Arcade__Tide']={0,7.821,3.43,24,12.202,0},['ColumnTide__Tide']={0,7.596,-0,3.07,12.552,3.07},['ColumnTide__Moss']={0,2.766,-0,3.12,2.872,3.12},['Grate__Steel']={0,-0.17,-0,8,0.34,10},['Grate__Dark']={0,-0.22,-0,8,0.46,10},['Hatch__Conc']={0,4.2,-0,6.2,9.6,6.2},['Hatch__Rust']={-0.45,-0.1,-0,4.3,17.8,5.2},['Hatch__Glow']={2.1,8.75,-0,0.7,0.06,4.9},['Roots__Root']={-0.158,-6.405,0.519,4.908,13.069,5.112},['Drips__Lime']={-0.658,-1.175,-0,6.043,2.39,4.8},['Boat__Boat']={-0.001,1.046,0,4.454,2.093,12.154},['Boat__BoatIn']={0,1.072,-0,4.136,1.964,12.028},['Boat__Wood']={0.342,1.6,1.04,3.217,0.44,10.121},['Boat__Rope']={1.75,0.971,6.607,3.608,1.941,2.098},['Rubble__Conc']={0.208,0.284,0.098,7.384,1.507,6.35},['Rubble__Rust']={0.384,1.257,0.239,2.861,2.147,2.689},['Silt__Silt']={0.805,0.21,0.002,9.204,0.42,5.439},['SamplePost__Dark']={0,1.8,-0,1.072,3.6,1.1},['SamplePost__Yellow']={0,3.5,-0,2.08,0.8,0.7},['SamplePost__Red']={0,2.3,0.32,1.12,1.12,0.12},['SamplePost__Steel']={0.062,2.3,0.495,0.725,0.6,0.71},['SamplePost__Rope']={0.3,0.853,1.302,0.048,2.926,2.035},['Bottles__Glass']={0,3.63,-0,1.54,0.74,0.34},['Bottles__Dark']={0,4.05,-0,1.371,0.14,0.18},['Tester__Grey']={0,1.6,-0,5.2,3.2,2.2},['Tester__Cream']={0,3.475,0.05,5,6.25,2.2},['Tester__Steel']={0,7.5,0.04,5.4,12.2,2.48},['Tester__Dark']={-0.26,4.84,-0.025,3.68,2.28,0.75},['Tester__Brass']={1.55,5.6,-0.28,1.1,1.1,0.14},['Crack__Void']={-0.307,4.056,1.276,1.794,4.911,0.568},['Clamp__Steel']={0,4,0.165,3.44,2.64,3.77},['Clamp__Rubber']={0,4,-0,3.26,2.5,3.26},['Clamp__Dark']={0,4,2.15,0.785,2.06,0.2},['Chain__Rust']={0.016,-4.54,0.002,0.748,9.098,0.313},
 -- (R105) kit 4
 ['Flywheel__Red']={0,0,-0,2.68,2.68,0.32},['Flywheel__Steel']={0,0,-0,0.68,0.68,0.48},['Flywheel__Dark']={-0,0,0.25,0.436,0.478,0.06},['FuseBox__Grey']={-0.405,0,0.996,2.51,2.1,1.993},['FuseBox__Brass']={0,0,0.19,0.96,1.14,0.22},['FuseBox__Steel']={-0.88,0.07,0.44,0.12,1.14,0.12},['Fuse__Cream']={0,0.45,0.26,0.68,0.26,0.26},['Fuse__Brass']={0,0.45,0.26,1.08,0.3,0.3},['HookStand__Yellow']={0,2.221,0.851,2.419,4.516,4.107},['HookStand__Dark']={0,0.04,-0.075,2.9,0.08,2.65},['HookStand__Steel']={0,3.279,1.406,2.2,2.355,3.609},['Winch__Rope']={0,0,-0,1.2,0.76,0.76},['Winch__Steel']={0.295,0.228,-0,2.05,1.445,1},['Winch__Red']={1.595,0.85,-0,0.55,0.28,0.28},['Winch__Dark']={1.22,0,-0,0.2,0.32,0.32},['Clog__Root']={0.035,0.005,-0.242,3.846,2.018,3.684},['Clog__Silt']={-0.022,-0.071,0.096,2.401,2.1,2.012},['Clog__Rope']={0.003,0.689,0.009,2.359,3.029,2.149},
 -- (R106) kit 6: the brick reservoir
 ['BPier__Stone']={0,8.515,0,5.56,17.03,5.56},['BPier__Brick']={0,8.575,0,4.16,13.75,4.16},['BCorner__Brick']={0,26.35,0,3.14,18.7,3.14},['BCorner__Stone']={0,31.09,0,4.48,9.22,4.48},['Split__Void']={-0.111,4.075,1.461,1.257,2.59,0.187},['BArcade__Brick']={0,22,0,24,10,3},['BArcade__Ring']={0,21.575,0,22.1,9.15,3.32},['BArcade__Stone']={0,26.825,0,24,0.65,3.9},['BArcadeOpen__Brick']={0,22.025,0,24,10.05,3},['BVault__Brick']={0,31.15,0,21,8.3,24},['BVault__Ring']={0,31.15,12,21,8.3,2.3},['BVault__Stone']={0,25.79,12,21.1,2.38,2.8},['BVaultHole__Brick']={0,31.65,0,21,9.3,24},['BVaultHole__Stone']={0,30.45,4.156,21.1,11.7,18.488},['BVaultHole__Ring']={0,31.15,12,21,8.3,2.3},['BVaultEdge__Brick']={0,31.15,0,15.1,8.3,24},['BVaultEdge__Ring']={0,31.15,12,15.1,8.3,2.3},['BVaultEdge__Stone']={0,25.79,12,15.2,2.38,2.8},['BFront__Brick']={0,26.35,0,24,18.7,3},['BFront__Ring']={0,22.275,0,22.1,10.55,3.32},['BFront__Stone']={0,33.15,1.85,24,5.1,0.7},['BFrontEdge__Brick']={0,26.35,0,20,18.7,3},['BFrontEdge__Ring']={0.93,22.075,0,17.4,10.15,3.32},['BFrontEdge__Stone']={0,33.15,1.85,20,5.1,0.7},['BBlind__Brick']={0,17.85,1.725,24,35.7,3.35},['BBlind__Ring']={0,18.275,3.48,19.1,9.55,0.16},['BBlind__Back']={0,11.1,0.06,17.2,22.2,0},['BBlind__Stone']={0,13.575,1.95,24,27.15,3.8},['CPier__Conc']={0,17.85,0,12,35.7,12},['NPier__Conc']={0,17.85,0,6.2,35.7,6.2},['CDrop__Conc']={0,31.1,0,12,9.2,12},['CJacket__Rust']={0,9.1,0,4.3,12.2,3.68},['CJacket__Bolt']={0,9.1,0,4.108,11.54,0.6},['PoolRim__Rim']={0,-0.38,0,19.4,1.04,19.4},['Fall__Earth']={0,2.675,0,17.2,5.85,15.2},['Fall__Brick']={-2.009,2.236,-0.894,8.853,4.188,11.156},['Fall__Rust']={2.609,3.629,0.61,16.236,8.727,5.11},['Fall__Conc']={1.09,2.542,0.343,15.725,7.011,12.791},['RoofEdge__Conc']={-0.219,35.086,0.034,8.273,1.268,8.308},['RoofEdge__Rust']={-0.149,33.681,2.344,5.493,3.102,1.379},['GalleryBracket__Iron']={0,-4.1,5.009,1.5,8.2,10.017},['GalleryBracket__Bolt']={0,-4.4,0.29,1.254,6.34,0.14}}
local B={BigMain={0,0,0,12,6.14,6.14},ClampFit={0,0,0,4.66,2.94,3.78},ClampHalf={0,-1.25,-1.03,4.58,2.6,2.1},ClampRack={0,3.23,0,15.9,6.48,2.6},DippingTable={-0.325,2.205,-0.175,5.05,4.41,5.55},DivingStand={0,4.225,0.055,3.6,8.45,2.71},DuckBoard={-0.005,0.165,0.515,10.01,0.33,3.79},FloatValve={0,-0.145,-3.31,2.04,2.17,6.62},FloodGate={0,5.79,0,14.7,11.82,1.24},FloodGear={0.55,2.79,-0.73,3.8,8.88,1.56},FlyWheel={0,0,-0.065,2.68,2.68,0.65},FuseLink={0,0,0,1.28,0.34,0.32},Gantry={0,4.14,0,7,8.28,3.46},GateLeaf={-2.73,1.91,-0.145,5.64,3.64,0.59},GatePostH={0,1.99,0,0.86,3.98,0.7},GatePostL={0,1.99,0,0.86,3.98,0.7},HandPump={1.725,1.225,0,6.05,2.45,4.8},LampTripod={0.56,3.37,-0.135,4.32,6.74,3.37},LanePost={0,2.6,0,1,5.2,1},LeadA={-0.17,2.665,-0.24,0.64,5.51,0.74},LeadB={0,2.665,-0.485,0.96,5.51,1.23},LeadC={0.32,2.665,-0.21,0.94,5.51,0.68},LeadD={-0.535,2.665,-0.345,1.37,5.51,0.95},LeadE={-0.075,2.665,-0.44,1.01,5.51,1.14},LifeRing={0,0,-0.35,3,3.5,0.7},MainBend={-0.365,-0.365,0,6.87,6.87,6.14},MainHanger={0,3.495,0,1.1,12.41,6.44},Pigtail={0.15,2.665,-0.39,1.22,5.51,1.04},PipeDrop={0,2.8,0,0.8,6.4,0.8},PipeStack={0.075,1.6,0,11.53,3.2,6},RakeRack={-0.175,4.965,-0.325,6.75,9.77,0.65},RopeCoil={1.405,0.56,0,5.61,1.12,2.82},RowBoat={0,1.29,-0.105,4.52,2.44,12.29},SampleStand={0,1.83,0.33,2,6.86,2.54},Sandbags={0.085,0.845,-0.405,8.47,1.71,2.21},Shore={0,6.8,-2.205,7.5,13.6,5.01},SignL={0,0,-0.22,6.6,1.9,0.44},SignM={0,0,-0.22,4.4,1.7,0.44},SignS={0,0,-0.22,1.9,1.2,0.44},SignXL={0,0,-0.22,11,2.8,0.44},SpareValve={0,3.475,0,5.2,6.95,3.9},SpillTower={0,5.5,0,15,11,15},StartBox={0,1.025,-0.275,1.36,3.95,0.55},StartKnob={0,0,-0.13,0.6,0.6,0.26},StartStand={0,3.4,-0.05,1.36,6.8,0.94},SwitchBox={0,1.04,-0.345,1.96,4.72,0.69},SwitchLever={0,0.52,-0.035,0.3,1.3,0.33},TankGate={0.095,1.88,-0.165,6.25,3.62,0.65},TankStair={0,10.175,11.74,6.6,21.85,25.28},WaderRack={0,-2.77,-0.55,6.6,6.38,1.2},WheelRed={0,0,-0.37,2.64,2.64,0.74},WinchCrank={1.875,0.49,0,0.93,1.32,0.34},WinchDrum={0.39,0,0,2.32,1.32,1.32},WinchStand={0,2.415,-0.855,2.8,4.83,4.51}}
local cm=game.ReplicatedStorage.Game.Shared.Config.Level2:Clone() cm.Name='Level2_Read' cm.Parent=game.ReplicatedStorage.Game.Shared.Config local Config=require(cm) cm:Destroy()
local C={Conc={'8d8f8a','Concrete','BW2_TankWall'},Green={'3f5a4c','Metal','BW5_P_PaintGreen'},Steel={'7d8180','Metal','BW5_P_Galv'},Brass={'8f7440','Metal','BW5_P_Brass'},Red={'8a2f28','Metal','BW5_P_PaintRed'},Grey={'6d7270','Metal','BW5_P_PaintGrey'},Dark={'2b2d2e','Metal','BW5_P_DarkSteel'},Yellow={'a98a2e','Metal','BW5_P_PaintYellow'},Glow={'fff1d6','Neon',''},Lamp={'5a2320','SmoothPlastic',''},Copper={'8a5a3c','Metal','BW5_P_CopperOx'},Cream={'bdb69f','Metal','BW5_P_PaintCream'},Glass={'b9d0cb','SmoothPlastic',''},Rust={'6d4532','CorrodedMetal','BW5_P_HeavyRust'},Rope={'9c8c68','Fabric',''},Rubber={'17181a','Rubber','BW5_P_Rubber'},Wood={'6a4f35','Wood','BW5_P_WoodWorn'},
 Trim={'7f817b','Concrete','BW2_TankWall'},Tide={'60645a','Concrete','BW3N_TideWall'},Moss={'3f4c36','Concrete','BW3N_TideWall'},Root={'4a3a2a','Wood','BW5_P_WoodWorn'},Silt={'4a4436','Concrete','BW3N_PitFloor'},Void={'050606','Fabric',''},
 Brick={'aca094','Brick','BW6_ResBrick'},Lime={'b9b39f','Concrete','BW2_TankSoffit'},LimeBrick={'a59d90','Brick','BW6_LimeBrick'},Ring={'8d8078','Brick','BW6_ResBrick'},Back={'8f857b','Brick','BW6_ResBrick'},Stone={'b0a996','Concrete','BW2_TankWall'},Bolt={'70767a','Metal','BW5_P_Galv'},Rim={'9b9c94','Concrete','BW2_TankWall'},Earth={'57483a','Ground',''},Iron={'46564e','Metal','BW5_P_PaintGreen'}}
local S={ -- plain surfaces
 TankWall={'8b9089','Concrete','BW2_TankWall'},TankFloor={'7c817b','Concrete','BW2_TankFloor'},Soffit={'7d807b','Concrete','BW2_TankSoffit'},Beam={'83857f','Concrete','BW2_TankSoffit'},Patch={'6f7069','Concrete','BW3N_PitFloor'},
 Cream={'a19c90','Concrete','BW2_CreamPaint'},Enamel={'56636b','Concrete','BW2_GreenEnamel'},HallFloor={'8f8d88','Concrete','BW4N_HallFloor'},RoomSoffit={'a9a89c','Concrete','BW2_Soffit'},
 ChlorTile={'c3c4b6','Concrete','BW2_ChlorTile'},Plant={'8a8780','Concrete','BW4N_PlantFloor'},Quarry={'77645c','SmoothPlastic','BW4N_QuarryTile'},Block={'a5a298','Brick','BW4N_Block'},
 Dark={'2b2d2e','Metal','BW5_P_DarkSteel'},Void={'050707','Fabric',''},Water={'0d1b1d','SmoothPlastic',''},Yellow={'a98a2e','Metal','BW5_P_PaintYellow'},Galv={'7d8180','Metal','BW5_P_Galv'},
}
local root,kit,lib,bake,cache
local FL=2.3 -- the tank's floor
local SW=-52.55 -- the face of the wall behind the gallery (its panels are half a stud thick)
local function folder(n,p) local f=Instance.new('Folder') f.Name=n f.Parent=p or root return f end
local function look(p,s) p.Color=Color3.fromHex(s[1]) p.Material=Enum.Material[s[2]] if s[3]~='' then p.MaterialVariant=s[3] end end
local function base(p) p.Anchored=true p.CastShadow=true if p:IsA('Part') then p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth end return p end
local function box(f,n,x0,x1,y0,y1,z0,z1,s,o)
 local p=base(Instance.new('Part')) p.Name=n p.Size=Vector3.new(math.abs(x1-x0),math.abs(y1-y0),math.abs(z1-z0)) p.CFrame=CFrame.new((x0+x1)/2,(y0+y1)/2,(z0+z1)/2)+OFF look(p,S[s])
 for k,v in o or {} do if k=='Ref' then p:SetAttribute('Ref',v) else p[k]=v end end p.Parent=f return p
end
local function ghost(f,n,x0,x1,y0,y1,z0,z1,solid,ref)
 local p=box(f,n,x0,x1,y0,y1,z0,z1,'Void',{Transparency=1,CanCollide=solid==true,CanQuery=solid==true,CanTouch=false,CastShadow=false}) if ref then p:SetAttribute('Ref',ref) end return p
end
local function mark(f,n,x,y,z,face) local p=ghost(f,n,x-.5,x+.5,y-.5,y+.5,z-.5,z+.5,false,n) p.CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,math.rad(face or 0),0)+OFF return p end
local function meshes(n)
 if cache[n] then return cache[n] end
 local t={} for _,d in kit:GetDescendants() do if d:IsA('MeshPart') then local a,b=d.Name:match('^(.-)__(%w+)') if a==n then t[b]=d end end end
 assert(next(t),'kit item missing: '..n) cache[n]=t return t
end
local R=function(d) return CFrame.Angles(0,math.rad(d),0) end
local HALF=CFrame.Angles(0,math.pi,0)
local function solid(m,cf,s) local p=ghost(m,'Solid',0,s[1],0,s[2],0,s[3],true) p.CFrame=cf*CFrame.new(s[4] or 0,s[5] or s[2]/2,s[6] or 0) return p end
local function wrap(m,cf,o) m.WorldPivot=cf if o.solid then solid(m,cf,o.solid) end if o.mref then m:SetAttribute('Ref',o.mref) end return m end
local SHELL={BCorner=true,Arcade=true,BArcade=true,BArcadeOpen=true,BVault=true,BVaultHole=true,BVaultEdge=true,BFront=true,BFrontEdge=true,BBlind=true,Hatch=true,Fall=true}
-- K: cf = where its own origin goes (front = +Z). o: sx,sy,sz scale; ref={Bucket='Ref'}; solid=box collider; tint
local function put(f,n,cf,o)
 o=o or {} cf=cf+OFF local m=Instance.new('Model') m.Name=o.name or n local sx,sy,sz=o.sx or 1,o.sy or 1,o.sz or 1
 for b,src in meshes(n) do
  local k=K[n..'__'..b] assert(k,n..'__'..b) local p=src:Clone() p.Name=b base(p) p.Size=Vector3.new(k[4]*sx,k[5]*sy,math.max(k[6]*sz,.05)) p.CFrame=cf*CFrame.new(k[1]*sx,k[2]*sy,k[3]*sz)*HALF
  look(p,C[(b=='Brick' and n:find('^BVault')) and 'LimeBrick' or b]) if o.tint and b=='Brick' then p.Color=Color3.fromHex(o.tint) end p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CollisionFidelity=Enum.CollisionFidelity.Box p.CastShadow=not (b=='Glow' or b=='Glass' or b=='Tide' or b=='Moss' or b=='Void' or n=='Grate' or n=='Drips' or n=='Silt' or n=='Roots' or n=='PoolRim') p.DoubleSided=b=='Rope' or SHELL[n]==true
  if b=='Glass' then p.Transparency=.45 end
  local r=o.ref and o.ref[b] if r then p:SetAttribute('Ref',r) p.CanQuery=true end
  p.Parent=m
 end
 m.Parent=f return wrap(m,cf,o)
end
-- B: a baked prop, one mesh. front = +Z here (it was drawn looking at -Z)
local function bk(f,n,cf,o)
 o=o or {} cf=cf+OFF local k=B[n] assert(k,'no numbers for '..n) local src=bake:FindFirstChild(n) assert(src,'baked prop missing: '..n)
 local m=Instance.new('Model') m.Name=o.name or n local sx,sy,sz=o.sx or 1,o.sy or 1,o.sz or 1
 local p=src:Clone() base(p) p.Size=Vector3.new(k[4]*sx,k[5]*sy,k[6]*sz) p.CFrame=cf*HALF*CFrame.new(k[1]*sx,k[2]*sy,k[3]*sz) if n=='ClampFit' or n=='ClampHalf' then local a=p:FindFirstChildOfClass('SurfaceAppearance') if a then a.Color=Color3.fromHex('8d8f8b') end end p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CollisionFidelity=Enum.CollisionFidelity.Box p.Name=o.part or n
 if o.ref then p:SetAttribute('Ref',o.ref) p.CanQuery=true end p.Parent=m m.Parent=f
 if o.spin then m.WorldPivot=p.CFrame p:SetAttribute('SpinAxis',o.spin) if o.mref then m:SetAttribute('Ref',o.mref) end return m,p end
 return wrap(m,cf,o),p
end
-- L: a model we already owned. cf = middle of its foot, front = +Z. ref = {part name = Ref}
local function own(f,n,cf,o)
 o=o or {} cf=cf+OFF local src=lib:FindFirstChild(n) assert(src,'library model missing: '..n) local m=src:Clone() m.Name=o.name or n for k in m:GetAttributes() do m:SetAttribute(k,nil) end
 local sx,sy,sz=o.sx or 1,o.sy or 1,o.sz or 1
 for _,p in m:GetChildren() do
  local c=p.CFrame local r=c.Rotation
  if sx~=1 or sy~=1 or sz~=1 then local s=Vector3.new(sx,sy,sz) local q=p.Size p.Size=Vector3.new(q.X*(r.RightVector*s).Magnitude,q.Y*(r.UpVector*s).Magnitude,q.Z*(r.LookVector*s).Magnitude) c=CFrame.new(c.Position*s)*r end
  p.CFrame=cf*c p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=p.Transparency<.3 and p.Size.Magnitude>.5
  local a=o.ref and o.ref[p.Name] if a then p:SetAttribute('Ref',a) p.CanQuery=true end
 end
 m.Parent=f return wrap(m,cf,o)
end
-- SIGNS, the same three kinds as Floor 3: the framed box with plain black print (rooms, valves), the safety plate with a coloured band
-- (o.band = 'DANGER' | 'WARNING' | 'NOTICE'), and small number plates. cf = the wall behind its middle, front +Z
local PLATE={S={1.62,.92,1.9,1.2},M={4.1,1.4,4.4,1.7},L={6.3,1.6,6.6,1.9},XL={10.7,2.5,11,2.8}}
local BAND={DANGER='b3261e',WARNING='e87622',NOTICE='1e5a9a'}
local function sign(f,n,cf,size,lines,o)
 o=o or {} local w=PLATE[size] local sx,sy=o.sx or 1,o.sy or 1 local m,d
 if o.bare then m=Instance.new('Model') m.Name=n m.Parent=f d=.02 elseif size=='S' or o.band or o.blue then m=bk(f,'Sign'..size,cf,{name=n,sx=sx,sy=sy,sz=.34}) d=.139 -- (close to the wall: a plate a hand off it looked as if it hung in the air)
 else m=own(f,'WallSign',cf*CFrame.new(0,-1.16*w[4]*sy/2.32,.26),{name=n,sx=w[3]*sx/7.54,sy=w[4]*sy/2.32}) d=.535 end
 local p=base(Instance.new('Part')) p.Name='Plate' p.Size=Vector3.new(w[1]*sx,w[2]*sy,.02) p.Transparency=1 p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.CFrame=cf*CFrame.new(0,0,d)+OFF p.Parent=m
 local g=Instance.new('SurfaceGui') g.Name='Face' g.Face=Enum.NormalId.Back g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=100 g.LightInfluence=1 g.Parent=p
 local top=0 if o.blue then local b=Instance.new('Frame') b.Name='Ground' b.BorderSizePixel=0 b.Size=UDim2.fromScale(1,1) b.BackgroundColor3=Color3.fromHex('1e3e76') b.BackgroundTransparency=.06 b.Parent=g end
 if o.band then top=.36 local b=Instance.new('Frame') b.Name='Band' b.BorderSizePixel=0 b.BackgroundColor3=Color3.fromHex(BAND[o.band]) b.BackgroundTransparency=.08 b.Position=UDim2.fromScale(.02,.03) b.Size=UDim2.fromScale(.96,.31) b.Parent=g
  local t=Instance.new('TextLabel') t.Name='Head' t.BackgroundTransparency=1 t.Position=UDim2.fromScale(.05,.1) t.Size=UDim2.fromScale(.9,.8) t.Text=o.band t.TextScaled=true t.FontFace=Font.new('rbxasset://fonts/families/Arimo.json',Enum.FontWeight.Bold) t.TextColor3=Color3.fromHex(o.band=='WARNING' and '141414' or 'ecece6') t.Parent=b end
 for i,l in lines do local t=Instance.new('TextLabel') t.Name=l.name or ('Line'..i) t.BackgroundTransparency=1 t.Position=UDim2.fromScale(.05,top+l.y*(1-top)) t.Size=UDim2.fromScale(.9,l.h*(1-top)) t.Text=l.text t.TextScaled=true t.FontFace=Font.new('rbxasset://fonts/families/Arimo.json',l.plain and Enum.FontWeight.Regular or Enum.FontWeight.Bold) t.TextColor3=l.c or Color3.fromHex('161616') t.Parent=g end
 return m,p
end
-- a safety plate: 3.2 x 2.4 like the ones upstairs
local function safety(f,cf,band,big,l1,l2,k) k=k or 1 return sign(f,'Safety',cf,'M',{{text=big,y=.06,h=.42},{text=l1,y=.52,h=.2,plain=true},l2 and {text=l2,y=.74,h=.2,plain=true} or nil},{band=band,sx=.76*k,sy=1.42*k}) end
local lamps
local WARM,SODIUM,COLD=Color3.fromRGB(255,232,196),Color3.fromRGB(255,206,140),Color3.fromRGB(196,220,216)
local function light(m,g,group,range,bright,shadow,face,color)
 m:SetAttribute('Group',group) m.Parent=lamps m.Name='Lamp_'..group
 local l=Instance.new('PointLight') l.Name='F2Light' l.Range=range l.Brightness=bright l.Color=color l.Shadows=false l.Parent=g
 if shadow then local q=Instance.new('SpotLight') q.Name='F2Spot' q.Face=face q.Angle=150 q.Range=60 q.Brightness=bright*1.3 q.Color=color q.Shadows=true q.Parent=g end
end
local function mirrorOf(g,group,range,bright,color)
 local k=Instance.new('Model') k.Name='LampMirror' k:SetAttribute('Group',group) k:SetAttribute('Mirror',true) local p=base(Instance.new('Part')) p.Name='Glow' p.Shape=Enum.PartType.Ball p.Size=Vector3.one*.9 p.Color=Color3.fromHex('fff1d6') p.Material=Enum.Material.Neon p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
 local at=g.Position-OFF p.CFrame=CFrame.new(at.X,4-at.Y,at.Z)+OFF local e=Instance.new('PointLight') e.Name='F2Light' e.Color=color e.Range=math.min(range,40) e.Brightness=bright*.8 e.Parent=p p.Parent=k k.Parent=lamps
end
local function lamp(cf,group,range,bright,shadow,mirror,big) -- the round bulkhead lamp
 big=big or 1 local m=put(lamps,'Bulkhead',cf,{sx=big,sy=big,sz=big}) local c=group=='Night' and COLD or WARM light(m,m.Glow,group,range,bright,shadow,Enum.NormalId.Front,c) if mirror then mirrorOf(m.Glow,group,range,bright,c) end return m
end
-- a lamp out of a library model: its glowing part is called part
local function fitting(n,part,cf,group,range,bright,shadow,face,color,mirror,o)
 local m=own(lamps,n,cf,o) local g=m:FindFirstChild(part) assert(g,n..' has no '..part) g.Name='Glow' for _,s in g:GetChildren() do s:Destroy() end g.Material=Enum.Material.Neon g.MaterialVariant='' g.Color=Color3.fromHex('fff1d6') g.Transparency=0 g.CastShadow=false
 light(m,g,group,range,bright,shadow,face,color or WARM) if mirror then mirrorOf(g,group,range,bright,color or WARM) end return m
end
-- (R106, Ryan: 'these lights look horrible': the long white battens) the same round caged lamp as in the tank, flat on the ceiling
local function tube(cf,group,range,bright,shadow) return lamp(CFrame.new(cf.Position)*CFrame.Angles(math.rad(90),0,0),group,range,bright,shadow,false,1.35) end
local function wall(f,axis,a0,a1,t0,t1,bands,hole)
 for _,b in bands do
  local function piece(p0,p1,y0,y1) if p1-p0>.01 and y1-y0>.01 then if axis=='x' then box(f,'Wall',p0,p1,y0,y1,t0,t1,b[3]) else box(f,'Wall',t0,t1,y0,y1,p0,p1,b[3]) end end end
  if hole and b[1]<hole[4] and b[2]>hole[3] then
   piece(a0,hole[1],b[1],b[2]) piece(hole[2],a1,b[1],b[2]) piece(hole[1],hole[2],b[1],math.max(b[1],hole[3])) piece(hole[1],hole[2],math.min(b[2],hole[4]),b[2])
  else piece(a0,a1,b[1],b[2]) end
 end
end
local function rod(f,n,x,y0,y1,z,r,s) local p=box(f,n,x-r,x+r,y0,y1,z-r,z+r,s,{CanCollide=false,CanQuery=false}) p.Shape=Enum.PartType.Cylinder p.Size=Vector3.new(y1-y0,r*2,r*2) p.CFrame=CFrame.new(x,(y0+y1)/2,z)*CFrame.Angles(0,0,math.pi/2)+OFF return p end
M.PANX={-120,-96,-72,-48,-24,0,24,48,72,96,120} M.PANZ={-88,-112,-136,-160,-184,-208,-232,-256,-280}
-- what stands at a place of the grid: brick west of the first wall, mushroom columns in the middle, the deep works in the east
local ROUND={['108,-220']=true,['132,-172']=true,['60,-196']=true,['84,-124']=true,['84,-244']=true,['60,-292']=true,['108,-124']=true,['132,-268']=true,['60,-100']=true}
local function kindOf(x,z) if x<=-36 then return 'brick' elseif x<36 then return 'nave' end return ROUND[x..','..z] and 'round' or ((x/12+z/4)%3<1 and 'round' or 'pier') end
local HALFW={brick=2.02,nave=1.46,round=1.47,pier=1.62}
function M.Build(kitModel)
 local A=workspace.BlackwaterAuthoring local old=A:FindFirstChild('Level2_New') if old then old:Destroy() end
 kit=kitModel cache={} lib=game.ServerStorage.ArtTools.F2Lib bake=game.ServerStorage.ArtTools.F2Bake OFF=M.OFF
 root=Instance.new('Model') root.Name='Level2_New'
 root:SetAttribute('EncounterId','Level2') root:SetAttribute('L2Built',true) root:SetAttribute('AuthoringOffset',OFF) root:SetAttribute('BuiltBy','R101 Ryan') root:SetAttribute('Round','R106')
 lamps=folder('Lamps')
 local an=folder('Anchors')
 mark(an,'ElevatorDock',0,20,-8) mark(an,'PlayerRecovery',0,23,-16) mark(an,'ObjectiveRecovery',0,21,-21) ghost(an,'FloorBounds',-162,210,-40,46,-380,-7,false,'FloorBounds')
 mark(an,'GalleryCheckpoint',-34,21,-57) mark(an,'DrownCheckpoint',0,21,-13)
 ------------------------------------------------ the landing and the corridor
 local f=folder('01_Landing')
 box(f,'Floor',-15,15,19,20,-33,-7.95,'HallFloor') for _,q in {-1,1} do box(f,'LiftFill',q*7.4,q*8.5,31.9,36.05,-8.72,-8.1,'Dark',{CanCollide=false}) end box(f,'LiftFill',-8.5,8.5,35.6,36.05,-8.72,-8.1,'Dark',{CanCollide=false}) box(f,'Ceiling',-15,15,36,37,-33,-6.5,'RoomSoffit')
 local two={{20,25,'Enamel'},{25,36,'Cream'}}
 wall(f,'z',-32,-9.65,-15,-14,two) wall(f,'z',-32,-9.65,14,15,two) wall(f,'x',-15,15,-33,-32,two,{-7,7,20,31})
 box(f,'CorridorFloor',-8,8,19,20,-51,-33,'HallFloor') box(f,'Threshold',-7,7,19,20,-52,-51,'HallFloor') box(f,'CorridorCeiling',-8,8,31,32,-49.8,-33,'RoomSoffit')
 local cor={{20,25,'Enamel'},{25,31,'Cream'}} wall(f,'z',-51,-33,-8,-7,cor) wall(f,'z',-51,-33,7,8,cor)
 for _,x in {-14,14} do local s=math.sign(x) box(f,'Skirting',x-s*.18,x,20,20.6,-32,-9.65,'Dark') box(f,'DadoRail',x-s*.14,x,24.92,25.14,-32,-9.65,'Dark',{CanCollide=false}) end
 for _,x in {-7,7} do local s=math.sign(x) box(f,'Skirting',x-s*.18,x,20,20.6,-51,-33,'Dark') box(f,'DadoRail',x-s*.14,x,24.92,25.14,-51,-33,'Dark',{CanCollide=false}) box(f,'Jamb',x-.3*s,x+.9*s,20,31.2,-32.0,-31.7,'Dark',{CanCollide=false}) end box(f,'Lintel',-7.9,7.9,31,31.9,-32,-31.7,'Dark',{CanCollide=false})
 for _,e in {{-14,-7.9},{7.9,14}} do box(f,'Skirting',e[1],e[2],20,20.6,-32,-31.82,'Dark') box(f,'DadoRail',e[1],e[2],24.92,25.14,-32,-31.86,'Dark',{CanCollide=false}) end
 local com=own(f,'Intercom',CFrame.new(10.6,20,-29.6)*R(-14),{solid={1.4,6,1.4},ref={L2H_IntercomPost='Intercom'},mref='IntercomBox'}) com.L2H_IntercomPost_Lamp.Name='Lamp' for _,s in com.Lamp:GetChildren() do s:Destroy() end com.Lamp.Color=Color3.fromHex('5a2320')
 own(f,'Bench',CFrame.new(-13.1,20,-20)*R(90),{solid={5,1.6,1.5}}) own(f,'Radiator',CFrame.new(-13.72,20,-14)*R(90)) own(f,'HoseReel',CFrame.new(13.42,23.4,-15)*R(-90)) own(f,'Extinguisher',CFrame.new(13.68,22.4,-18.6)*R(-90)) own(f,'SandBuckets',CFrame.new(13.47,21.2,-21.6)*R(-90)) own(f,'WallClock',CFrame.new(-13.9,30.2,-20)*R(90)) own(f,'NoticeBoard',CFrame.new(-10.9,25.7,-31.94)) own(f,'WallPhone',CFrame.new(13.8,24.8,-25)*R(-90)) sign(f,'Plaque_Level2',CFrame.new(-14,28.4,-27)*R(90),'M',{{text='BLACKWATER WORKS',y=.1,h=.34,c=Color3.fromHex('ecece6')},{text='Level 2   Clearwell',y=.46,h=.24,plain=true,c=Color3.fromHex('ecece6')},{text='Blackwater Water Authority',y=.72,h=.16,plain=true,c=Color3.fromHex('ecece6')}},{sx=1.2,sy=1.9,blue=true}) safety(f,CFrame.new(14,28.2,-21)*R(-90),'NOTICE','CLEAN BOOTS ONLY','beyond this point')
 for i,n in {'PhotoA','PhotoB','PhotoC'} do own(f,n,CFrame.new(-6.9,26,-34.6-4.6*i)*R(90)) end
 for i=0,1 do own(f,'PipeBlue',CFrame.new(12.2,32.6,-26.35+11.12*i)*R(90)) end own(f,'PipeBlueFlange',CFrame.new(12.2,32.15,-20.8)*R(90)) own(f,'SleeveBlue',CFrame.new(12.2,32,-31.88)*R(180)) for _,z in {-28,-17} do own(f,'PipeBlueHanger',CFrame.new(12.2,32.6,z)*R(90)) end
 sign(f,'SignClearwell',CFrame.new(0,33.75,-32),'XL',{{text='CLEARWELL',y=.08,h=.54},{text='FINISHED WATER. KEEP IT CLEAN.',y=.66,h=.24}})
 tube(CFrame.new(-7,36,-20.5)*R(90),'Landing',30,1.2) tube(CFrame.new(7,36,-20.5)*R(90),'Landing',30,1.2,true) tube(CFrame.new(-7,36,-13)*R(90),'Landing',20,.8) tube(CFrame.new(7,36,-13)*R(90),'Landing',20,.8)
 tube(CFrame.new(0,31,-38)*R(90),'CorrA',26,1.2) tube(CFrame.new(0,31,-47)*R(90),'CorrB',26,1.2,true)
 task.wait()
 ------------------------------------------------ the tank's shell: 304 x 264
 f=folder('02_Tank')
 local tw={{-34.5,2.3,'TankWall'},{2.3,38,'TankWall'}}
 wall(f,'x',-153,153,-52,-51,tw,{-7,7,19,31}) wall(f,'x',-153,153,-317,-316,tw,{-3.5,3.5,2.3,11.8})
 wall(f,'z',-316,-52,-153,-152,tw) wall(f,'z',-316,-52,152,153,tw,{-163.5,-156.5,2.3,11.8})
 local shafts={{0,-208},{-96,-112},{96,-256}}
 for x=-153,119,34 do for _,z in {-317,-184} do
  local h for _,e in shafts do if e[1]>x and e[1]<x+34 and e[2]>z and e[2]<z+133 then h=e end end
  if h then local a,b,c,d=h[1]-3,h[1]+3,h[2]-3,h[2]+3 box(f,'Ceiling',x,a,38,39,z,z+133,'Soffit') box(f,'Ceiling',b,x+34,38,39,z,z+133,'Soffit') box(f,'Ceiling',a,b,38,39,z,c,'Soffit') box(f,'Ceiling',a,b,38,39,d,z+133,'Soffit')
  else box(f,'Ceiling',x,x+34,38,39,z,z+133,'Soffit') end
 end end
 box(f,'VoidBottom',-153,153,-35.5,-34.5,-317,-51,'Void',{CastShadow=false})
 -- cast wall panels behind the gallery, floor to roof
 for i=0,5 do local w=145/6 for _,s in {-1,1} do own(f,i%2==0 and 'WallA' or 'WallB',CFrame.new(s*(7.05+w*(i+.5)),FL,-52.28)*R(180),{sx=w/23,sy=35.7/34}) end end
 -- the floor: strips between shallow pools; some pools were filled in over the years (Config.Level2.Filled), so no two parts read the same
 local colX,rowZ={},{} for x=-132,132,24 do table.insert(colX,x) end for z=-76,-292,-24 do table.insert(rowZ,z) end
 box(f,'Slab',-152,152,1.3,2.3,-73,-52,'TankFloor') box(f,'Slab',-152,152,1.3,2.3,-316,-289,'TankFloor')
 for i,z in rowZ do if i<#rowZ then box(f,'Slab',-152,152,1.3,2.3,z-3,z+3,'TankFloor') end end
 local pans=folder('Pans') local tone={'6f7069','77766d','68695f','7b7a72'}
 for _,z in M.PANZ do
  for _,x in colX do if math.abs(x)<132 then box(f,'Slab',x-3,x+3,1.3,2.3,z-9,z+9,'TankFloor') end end
  for _,q in {-1,1} do box(f,'Slab',q*129,q*152,1.3,2.3,z-9,z+9,'TankFloor') end
  for i,x in M.PANX do
   if Config.Filled[x..','..z] then local p=box(f,'FilledPool',x-9,x+9,1.3,2.26,z-9,z+9,'Patch') p.Color=Color3.fromHex(tone[(i+z/24//1)%4+1]) if (i+z/8)%2<1 then look(p,S.TankFloor) p.Color=Color3.fromHex('6e736d') end
   else ghost(pans,'PanBed',x-9,x+9,.9,1.5,z-9,z+9,true) put(pans,'PoolRim',CFrame.new(x,FL,z)) end
  end
 end
 task.wait()
 ------------------------------------------------ the pillars
 local cols=folder('Columns')
 local function round(m,at,q,h) local p=ghost(m,'Solid',0,1,0,1,0,1,true) h=h or 35 p.Shape=Enum.PartType.Cylinder p.Size=Vector3.new(h,q*2,q*2) p.CFrame=(at+OFF)*CFrame.new(0,h/2,0)*CFrame.Angles(0,0,math.pi/2) return p end
 for _,z in rowZ do for _,x in colX do
  local at,k=CFrame.new(x,FL,z),kindOf(x,z) local r=R(((x*7+z*3)/12)%4//1*90)
  if k=='brick' then local c=put(cols,'BPier',at,{name='Pier',tint=((x+z)/12)%2<1 and '9f8f82' or nil}) round(c,at,2.1) round(c,at,2.6,1.6)
  elseif k=='nave' then round(put(cols,'NPier',at,{name='Column'}),at,1.5)
  elseif k=='pier' then round(put(cols,'CPier',at),at,1.65)
  else round(put(cols,'Column',at,{sy=.9917}),at,1.5) put(cols,'ColumnTide',at*r) put(cols,'CDrop',at) end
  local mir=box(cols,'MirrorColumn',x-1.5,x+1.5,-34,1.3,z-1.5,z+1.5,'TankWall',{CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false}) mir.Shape=Enum.PartType.Cylinder mir.Size=Vector3.new(35.3,3,3) mir.CFrame=CFrame.new(x,-16.35,z)*CFrame.Angles(0,0,math.pi/2)+OFF mir.Color=Color3.fromHex(k=='brick' and '5a4338' or '4e5553')
 end task.wait() end
 for _,e in {{108,-124},{132,-268}} do put(cols,'CJacket',CFrame.new(e[1],FL,e[2])*R(e[1])) end
 -- the two walls that send the water the long way round
 for _,w in {{-36,-315.9,-100},{36,-268,-52.6}} do box(f,'Baffle',w[1]-.6,w[1]+.6,2.3,13,w[2],w[3],'TankWall') box(f,'BaffleCap',w[1]-.95,w[1]+.95,13,13.5,w[2],w[3],'Beam') end
 sign(f,'SignWay',CFrame.new(-35.4,8,-110)*R(90),'M',{{text='LANE 1',y=.14,h=.72}}) sign(f,'SignWay',CFrame.new(35.4,8,-254)*R(-90),'M',{{text='LANE 2',y=.14,h=.72}}) sign(f,'SignWay',CFrame.new(36.6,8,-254)*R(90),'M',{{text='LANE 3',y=.14,h=.72}})
 task.wait()
 ------------------------------------------------ WEST: the old brick reservoir. barrel vaults on arcades
 f=folder('07_BrickWorks')
 for j=0,9 do local z=-88-24*j
  for _,x in {-132,-108,-84,-60,-36} do local open=(x==-108 and j==4) or (x==-84 and j==7) put(f,open and 'BArcadeOpen' or 'BArcade',CFrame.new(x,FL,z)*R(90),{tint=(x/12+j)%3==0 and '9f8f82' or nil}) end
  for _,x in {-120,-96,-72,-48} do put(f,(x==-96 and j==1) and 'BVaultHole' or 'BVault',CFrame.new(x,FL,z),{tint=(x/24+j)%3==0 and '968c80' or nil}) end
  put(f,'BVaultEdge',CFrame.new(-141.05,FL,z)) local b=put(f,'BBlind',CFrame.new(-152,FL,z)*R(90)) for _,q in {-1,1} do local p=ghost(b,'PierSolid',0,3.6,0,35.7,0,3.4,true) p.CFrame=CFrame.new(-152,FL,z)*R(90)*CFrame.new(q*10.2,17.85,1.7)+OFF end
  if j%3==2 then task.wait() end
 end
 for _,x in {-120,-96,-72,-48} do put(f,'BFront',CFrame.new(x,FL,-76)) end put(f,'BFrontEdge',CFrame.new(-142,FL,-76)) put(f,'BCorner',CFrame.new(-36,FL,-76))
 for x=-144,-48,24 do local b=put(f,'BBlind',CFrame.new(x,FL,-316)) for _,q in {-1,1} do local p=ghost(b,'PierSolid',0,3.6,0,35.7,0,3.4,true) p.CFrame=CFrame.new(x,FL,-316)*CFrame.new(q*10.2,17.85,1.7)+OFF end end
 task.wait()
 ------------------------------------------------ MIDDLE and EAST: concrete arches round the walls, beams under the roof
 f=folder('07_Reservoir')
 local function bay(cf) local m=put(f,'Arcade',cf) for _,q in {-1,1} do local p=ghost(m,'Pier',0,3.5,0,35.7,0,3.4,true) p.CFrame=cf*CFrame.new(q*10.25,17.85,1.7)+OFF end end
 for x=-24,144,24 do bay(CFrame.new(x,FL,-316)) end for z=-64,-304,-24 do bay(CFrame.new(152,FL,z)*R(-90)) end task.wait()
 for _,x in {-12,12} do box(f,'RoofBeam',x-.9,x+.9,37.45,38,-312.6,-52.6,'Beam',{CanCollide=false}) end
 for z=-76,-292,-24 do box(f,'RoofBeam',z==-76 and -33.7 or -34.4,30,37.6,38,z-.7,z+.7,'Beam',{CanCollide=false}) end
 for i,e in shafts do local m=put(f,'Hatch',CFrame.new(e[1],38,e[2])*R(i*90)) local l=Instance.new('SpotLight') l.Name='ShaftLight' l.Face=Enum.NormalId.Bottom l.Angle=34 l.Range=60 l.Brightness=3.2 l.Color=Color3.fromRGB(176,206,214) l.Shadows=true l.Parent=m.Glow put(f,'Roots',CFrame.new(e[1]+3.6,38,e[2]+1)*R(i*70)) end
 for i,e in {{12,-136},{66,-112},{120,-202},{-22,-286}} do put(f,'Roots',CFrame.new(e[1]+3,38.05,e[2])*R(i*51)) end
 for i,e in {{0,-110},{22,-184},{-20,-250},{72,-90},{100,-160},{72,-230},{126,-280}} do put(f,'Drips',CFrame.new(e[1],38,e[2])*R(i*77)) end
 -- the roof came down under the third shaft
 put(f,'RoofEdge',CFrame.new(96,FL,-256)) put(f,'Fall',CFrame.new(96,FL-.05,-256)*R(20)) for _,e in {{96,-256,12,1.6,11},{95,-256.5,7.5,3.4,7}} do ghost(f,'FallSolid',e[1]-e[3]/2,e[1]+e[3]/2,FL,FL+e[4],e[2]-e[5]/2,e[2]+e[5]/2,true) end
 -- the overflow: an iron trumpet twice as tall as a man
 bk(f,'SpillTower',CFrame.new(96,1.4,-136)) for i=0,1 do local p=ghost(f,'TowerSolid',0,10.2,0,6.2,0,6.2,true) p.Shape=Enum.PartType.Cylinder p.Size=Vector3.new(i==0 and 7.5 or 2.6,i==0 and 6 or 14.6,i==0 and 6 or 14.6) p.CFrame=CFrame.new(96,i==0 and 5.1 or 10.6,-136)*CFrame.Angles(0,0,math.pi/2)+OFF end
 -- the big main: out of the end wall, over the pillars' heads, down into a pool
 for i=0,16 do local w=200.4/17 bk(f,'BigMain',CFrame.new(48,28.3,-316+w*(i+.5))*R(90),{sx=w/12}) if i%2==1 then bk(f,'MainHanger',CFrame.new(48,28.3,-316+w*(i+.5))*R(90)) end end
 bk(f,'MainBend',CFrame.new(48,28.3,-112)*R(90)) for i=0,1 do bk(f,'BigMain',CFrame.new(48,24.7-11.85*(i+.5),-112)*CFrame.Angles(0,0,math.pi/2),{sx=11.85/12}) end ghost(f,'MainSolid',45.6,50.4,1,24,-114.4,-109.6,true)
 own(f,'ScaffoldTower',CFrame.new(54.9,FL,-196),{solid={4.6,9,3}}) bk(f,'Shore',CFrame.new(108,FL,-221.5)*R(180),{sx=.78}) bk(f,'Shore',CFrame.new(132,FL,-173.5)*R(180),{sx=.78}) ghost(f,'ShoreSolid',105.2,110.8,FL,FL+6,-226,-221.6,true) ghost(f,'ShoreSolid',129.2,134.8,FL,FL+6,-178,-173.6,true)
 bk(f,'RowBoat',CFrame.new(-72.6,2.42,-124.2)*R(82)*CFrame.Angles(0,0,math.rad(-7)),{solid={3.8,1.7,11.4}})
 for _,x in {-72,72} do put(f,'Inlet',CFrame.new(x,13,-316),{ref={Rust='InletMouth'..(x<0 and '' or '2')}}) box(f,'InletBack',x-4.6,x+4.6,8.4,17.6,-315.93,-315.85,'Void',{CanCollide=false,CastShadow=false}) end
 for _,e in {{12,-76},{-60,-172},{60,-244},{-108,-268}} do own(f,'DepthGauge',CFrame.new(e[1],FL+.02,e[2]+HALFW[kindOf(e[1],e[2])]+.06),{sy=.7}) end
 for i,e in {{30,-60},{145,-104},{70,-311},{-128,-68}} do put(f,'Rubble',CFrame.new(e[1],FL,e[2])*R(i*63),{solid={4.4,1.3,3.4}}) end
 for i,e in {{-108,-124},{-60,-172},{-132,-220},{-84,-292},{-36,-76},{0,-148},{24,-196},{-12,-244},{12,-300},{60,-124},{108,-100},{132,-196},{84,-268},{48,-60},{120,-300},{-100,-66}} do put(f,'Silt',CFrame.new(e[1]+(i%2==0 and 3.6 or -3.4),2.29,e[2]+(i%3-1)*.8)*R(i*37)) end
 task.wait()
 ------------------------------------------------ jobs on the tank floor
 f=folder('08_Jobs')
 for i,e in {{108,-220,40},{132,-172,-60},{60,-196,120}} do
  local cf=CFrame.new(e[1],FL,e[2])*R(e[3]) put(f,'Split',cf,{name='Crack',ref={Void='Crack'..i}}) local g=bk(f,'ClampFit',cf*CFrame.new(0,4,0),{mref='Clamp'..i}) for _,p in g:GetChildren() do p.Transparency=1 end
  local t=mark(f,'CrackJet'..i,0,0,0) t.CFrame=cf*CFrame.new(0,4,1.62)+OFF
 end
 -- the clamps hang on a rack in the arch between the split pillars; stores beside it
 bk(f,'ClampRack',CFrame.new(150.3,FL,-208)*R(-90),{solid={15.4,6.4,2.4}}) for i=1,3 do bk(f,'ClampHalf',CFrame.new(149.75,FL+6.08,-208)*R(-90)*CFrame.new((i-2)*5,0,2.12)*HALF,{mref='ClampSpare'..i,ref='ClampTake'..i}) end
 sign(f,'SignClamps',CFrame.new(151.9,11.4,-208)*R(-90),'M',{{text='REPAIR CLAMPS',y=.14,h=.72}}) lamp(CFrame.new(151.9,15.6,-208)*R(-90),'Hall3',34,1.3,true)
 own(f,'StoresShelving',CFrame.new(150.6,FL,-187.6)*R(-90),{solid={5.6,7,2.1}}) own(f,'StoresShelving',CFrame.new(150.6,FL,-181)*R(-90),{solid={5.6,7,2.1}}) own(f,'CableReel',CFrame.new(149.6,FL,-229)*R(-60),{solid={2.5,3.6,4}}) own(f,'HazardCone',CFrame.new(144.6,FL,-214.4)) own(f,'HazardCone',CFrame.new(145.2,FL,-201.2)*R(40)) own(f,'F3StepLadder',CFrame.new(150,FL,-236)*R(-90),{solid={2.4,6,3}})
 -- three sluice gates in the arches of the end wall. They stand open; a gearbox beside each winds it down. The second has lost its wheel
 for i,x in {120,48,-24} do
  local m=own(f,'PenstockGate',CFrame.new(x,FL,-315.28),{name='SluiceFrame'..i}) local d=m.L2H_PenstockDoor local g=Instance.new('Model') g.Name='Sluice'..i g:SetAttribute('Ref','Sluice'..i) d.Parent=g d.CFrame+=Vector3.new(0,4.7,0) g.WorldPivot=d.CFrame g.Parent=f
  box(f,'SluiceMouth',x-1.75,x+1.75,FL,FL+5.1,-315.97,-315.9,'Void',{CanCollide=false,CastShadow=false}) ghost(f,'SluiceSolid',x-2.4,x+2.4,FL,FL+10,-316,-314.7,true)
  own(f,'PenstockSpindle',CFrame.new(x,FL+5.5,-315.2),{sy=.42})
  local gear=bk(f,'FloodGear',CFrame.new(x+5,6.4,-315.97),{name='SluiceGear'..i,part='Gearbox',ref='Breaker'..i,sy=1}) gear.Gearbox:SetAttribute('SpinRef','SluiceWheel'..i) gear.Gearbox:SetAttribute('SpinAxis','Z')
  bk(f,'WheelRed',CFrame.new(x+5,6.4,-314.55),{name='SluiceWheel',ref='SluiceWheel'..i,spin='Z',mref=i==2 and 'WheelFitted' or nil})
  box(f,'ChainBeam',x-.6,x+3.8,13.7,14.2,-315.97,-314.9,'Dark',{CanCollide=false}) for _,q in {0,2.95} do local c=box(f,'ChainWheel',0,.36,0,1.1,0,1.1,'Galv',{CanCollide=false}) c.Shape=Enum.PartType.Cylinder c.CFrame=CFrame.new(x+q,13.6,-315.35)*CFrame.Angles(0,math.pi/2,0)+OFF end
  safety(f,CFrame.new(x-4.7,8.2,-315.97),'WARNING','SLUICE GATE '..i,'stand clear when lowering') lamp(CFrame.new(x,18.4,-315.93),'Break'..i,46,1.8)
 end
 mark(f,'BreakerSpark',-24,4,-314.4)
 own(f,'F3ToolChest',CFrame.new(65.2,FL,-292),{solid={3.4,3.4,1.9}}) do local q,p=bk(f,'WheelRed',CFrame.new(65.3,FL+3.36,-292)*R(12)*CFrame.Angles(math.rad(-90),0,0),{name='WheelLoose',ref='WheelSpare',mref='WheelLoose'}) end
 sign(f,'SignWheel',CFrame.new(60,FL+7,-290.34),'M',{{text='SPARE WHEEL',y=.16,h=.68}},{sx=.66,sy=.8})
 -- the winch at the blocked intake
 do local cf=CFrame.new(-24,FL,-173.2)*R(180) bk(f,'WinchStand',cf,{solid={2.8,3.8,2.6}}) local m=bk(f,'WinchDrum',cf*CFrame.new(0,2.2,-.3),{mref='Winch'}) local c=bk(f,'WinchCrank',cf*CFrame.new(0,2.2,-.3),{ref='WinchCrank'}) for _,p in c:GetChildren() do p.Parent=m end c:Destroy() put(f,'Clog',CFrame.new(-24,-4,-176.0),{mref='Clog'}) mark(f,'WinchRim',-24,2.3,-175) end
 -- a trolley with clean bottles, and three points to take the water from
 own(f,'F3ToolChest',CFrame.new(16.4,FL,-172)*R(180),{name='SampleTrolley',solid={3.4,3.4,1.9}}) do local m=Instance.new('Model') m.Name='BottleSet' m:SetAttribute('Ref','BottleSet') m.Parent=f for i=1,3 do local b=own(m,'F3SampleBottle',CFrame.new(15.7+.62*i,FL+3.32,-172.1)) for _,p in b:GetChildren() do if i==2 then p:SetAttribute('Ref','BottleTake') p.CanQuery=true end p.Parent=m end b:Destroy() end m.WorldPivot=CFrame.new(16.9,FL+3.3,-172.1)+OFF end
 for i,e in {{72,-269.9},{24,-197.9},{-24,-245.9}} do local cf=CFrame.new(e[1],FL,e[2]) bk(f,'SampleStand',cf,{ref='Sample'..i,solid={1.9,5,1.1}}) local q=own(f,'F3SampleBottle',cf*CFrame.new(.45,2.66,.5),{mref='SampleBottles'..i}) for _,p in q:GetChildren() do p.Transparency=1 end sign(f,'SampleNo',cf*CFrame.new(-.52,4.72,.0),'S',{{text='S'..i,y=.1,h=.8}},{sx=.36,sy=.36}) end
 for _,e in {{1,-152,-112,90},{0,-152,-208,90},{1,-152,-280,90},{0,152,-112,-90},{3,152,-256,-90},{0,96,-316,0},{0,-48,-316,0},{0,-120,-316,0},{0,152,-280,-90}} do lamp(CFrame.new(e[2]+(math.abs(e[2])==152 and -math.sign(e[2])*.07 or 0),20.5,e[3]+(e[3]==-316 and .07 or 0))*R(e[4]),e[1]==0 and 'Night' or 'Hall'..e[1],46,e[1]==0 and 1.6 or 1.8) end
 task.wait()
 ------------------------------------------------ the gallery and its one stair
 f=folder('03_Gallery')
 -- steel decking on cast brackets; open grating between the stair and the lift's corridor, so you see the water through it
 for _,e in {{-152,-120,3},{-8,152,13}} do local w=(e[2]-e[1])/e[3] for i=0,e[3]-1 do own(f,'DeckBare',CFrame.new(e[1]+w*(i+.5),20-4.409,-57.27),{sx=w/12.333,sz=9.45/8}) end ghost(f,'DeckSolid',e[1],e[2],19.2,20,-62,-52,true) end
 for x=-116,-12,8 do put(f,'Grate',CFrame.new(x,20,-57),{sy=.5}) end ghost(f,'GrateSolid',-120,-8,19.4,20,-62,-52,true)
 for x=-120,-8,16 do put(f,'GalleryBracket',CFrame.new(x,19.79,-52.5)*R(180),{sz=.36,sy=.6}) end for x=-120,-8,8 do box(f,'CrossBeam',x-.11,x+.11,19.32,19.79,-62,-52.6,'Dark',{CanCollide=false}) end box(f,'EdgeBeam',-120,-8,18.7,19.82,-62.12,-61.86,'Dark',{CanCollide=false})
 for x=-112,144,32 do put(f,'CPier',CFrame.new(x,FL,-60.6),{sx=.3,sz=.3,sy=(19.1-FL)/35.7,name='GalleryPost'}) end
 local step=291/24 for i=0,23 do own(f,'Handrail',CFrame.new(-139+step*(i+.5),19.25,-61.9),{sx=step/12.383}) end own(f,'Handrail',CFrame.new(-148.5,19.25,-61.9),{sx=7/12.383})
 ghost(f,'RailBlock',-138.9,152,20,37.9,-62.1,-61.7,true) ghost(f,'RailBlock',-152,-145.1,20,37.9,-62.1,-61.7,true)
 bk(f,'TankStair',CFrame.new(-142,FL,-86)*R(180))
 local a,b=Vector3.new(-142,2.3,-86),Vector3.new(-142,20,-62) local cf,len=CFrame.lookAt((a+b)/2,b),(b-a).Magnitude
 for _,e in {{0,-.2,6,.4},{-3.15,3.5,.3,8},{3.15,3.5,.3,8}} do local p=ghost(f,'StairSolid',0,e[3],0,e[4],0,len,true) p.CFrame=cf*CFrame.new(e[1],e[2],0)+OFF end
 -- the gate at the head of the stairs: two posts that every rail runs into, and a leaf on its pins (Level2Floor turns it)
 bk(f,'GatePostH',CFrame.new(-145,20,-61.9),{solid={.4,3.9,.4}}) bk(f,'GatePostL',CFrame.new(-139,20,-61.9),{solid={.4,3.9,.4}})
 local gate=Instance.new('Model') gate.Name='StairGate' gate:SetAttribute('Ref','StairGate') gate.Parent=f
 bk(gate,'GateLeaf',CFrame.new(-144.7,20,-61.9),{ref='StairGateLeaf'}) sign(gate,'GateSign',CFrame.new(-142,22.45,-61.82),'M',{{text='TANK FULL',y=.08,h=.84}},{band='DANGER',sx=.66,sy=.80}) gate.WorldPivot=CFrame.new(-144.7,20,-61.9)+OFF
 ghost(f,'Block',-144.8,-139.2,20,37,-62.1,-61.6,true,'StairGateBlock')
 for _,k in {'A','B'} do local x=k=='A' and -84 or 84
  own(f,'DrainStand',CFrame.new(x,18.5,-60),{solid={1.6,4.8,1.4}}) own(f,'StandGauge',CFrame.new(x+1.7,20,-60)) local w=own(f,'DrainWheel',CFrame.new(x,23.36,-60),{name='DrainWheel'}) for _,p in w:GetChildren() do p:SetAttribute('Ref','Drain'..k) p:SetAttribute('SpinAxis','Y') p.CanQuery=true p.Size*=Vector3.new(1.2,1.2,1.2) w.WorldPivot=p.CFrame end
  sign(f,'SignDrain',CFrame.new(x,27.2,SW)*R(180),'M',{{text='DRAIN '..k,y=.12,h=.76}})
  local o=k=='A' and -22 or 22 own(f,'Penstock',CFrame.new(o,20,-60.1),{solid={2,5,2}}) local q=own(f,'OutletWheel',CFrame.new(o,21.98,-58.66)) for _,p in q:GetChildren() do p:SetAttribute('Ref','Outlet'..k) p.CanQuery=true q.WorldPivot=CFrame.new(p.Position)*CFrame.Angles(math.rad(90),0,0) end
  sign(f,'SignOutlet',CFrame.new(o,27.2,SW)*R(180),'M',{{text='OUTLET '..k,y=.12,h=.76}})
 end
 sign(f,'SignDown',CFrame.new(-142,27.2,SW)*R(180),'L',{{text='TANK FLOOR',y=.12,h=.76}})
 for _,x in {-96,-46,46,96} do bk(f,'LifeRing',CFrame.new(x,25,SW)*R(180),{name='Lifebuoy'}) end
 own(f,'LevelBoard',CFrame.new(-66,20,SW-.4)*R(180)) own(f,'F3GaugeBoard',CFrame.new(66,24.4,SW-.12)*R(180)) own(f,'PPELocker',CFrame.new(116,20,SW-1.15)*R(180),{solid={2.4,6,2}}) own(f,'PPELocker',CFrame.new(118.6,20,SW-1.15)*R(180),{solid={2.4,6,2}}) own(f,'Bench',CFrame.new(128,20,SW-.85)*R(180),{solid={5,1.6,1.5}}) own(f,'GasMask',CFrame.new(112.8,24.6,SW-.51)*R(180)) own(f,'WallPhone',CFrame.new(28.5,24.6,SW-.18)*R(180)) own(f,'Extinguisher',CFrame.new(-28.4,22.4,SW-.28)*R(180)) own(f,'F3SpillKit',CFrame.new(147,20,-55)*R(-90),{solid={2,3,2}}) own(f,'F3JunctionBox',CFrame.new(-120,25,SW-.22)*R(180)) own(f,'F3HoseReel',CFrame.new(-112,23.6,SW-.42)*R(180))
 for _,x in {-128,-104,-66,-34,34,66,104,136} do fitting('Sodium','L2H_SodiumLamp_Bowl',CFrame.new(x,31.2,SW-1.35)*R(180),'Gallery',50,1.55,math.abs(x)==34 or math.abs(x)==104,Enum.NormalId.Bottom,SODIUM,math.abs(x)==34 or math.abs(x)==104) end
 lamp(CFrame.new(-148.5,9.5,-76)*R(90),'Stair',40,1.7)
 -- the flood door: parked over the corridor's mouth, behind the tank wall
 local gd=bk(f,'FloodGate',CFrame.new(0,31.4,-50.4),{mref='FloodDoor',name='FloodDoor'}) ghost(gd,'Slab',-7.4,7.4,31.3,42.3,-50.65,-50.15,true)
 for _,x in {-7.5,7.5} do box(f,'DoorGuide',x-.35,x+.35,20,31,-51,-49.8,'Dark',{CanCollide=false}) end for _,x in {-7.3,7.3} do box(f,'MouthEdge',x-.3,x+.3,20,31.3,-52.35,-52,'Dark',{CanCollide=false}) end box(f,'MouthEdge',-7.6,7.6,31,31.6,-52.35,-52,'Dark',{CanCollide=false})
 bk(f,'FloodGear',CFrame.new(10.9,24.6,SW)*R(180)) bk(f,'WheelRed',CFrame.new(10.9,24.6,SW-1.42)*R(180),{name='FloodWheel',ref='FloodWheel',spin='Z'})
 sign(f,'SignFlood',CFrame.new(9.95,28.6,SW)*R(180),'M',{{text='FLOOD DOOR',y=.08,h=.84}},{band='DANGER',sy=1.15})
 task.wait()
 ------------------------------------------------ what the people of this place left behind
 f=folder('09_Dressing')
 bk(f,'DivingStand',CFrame.new(-150.3,FL,-112)*R(90),{solid={3.4,8,2.4}}) bk(f,'WaderRack',CFrame.new(7,26.85,-42)*R(-90)) bk(f,'WaderRack',CFrame.new(142,26.85,SW)*R(180))
 bk(f,'Sandbags',CFrame.new(11.5,FL,-310)*R(8),{solid={7.4,1.5,1.2}}) bk(f,'Sandbags',CFrame.new(143,FL,-144.6)*R(-24),{solid={7.4,1.5,1.2}}) bk(f,'Sandbags',CFrame.new(-26,FL,-56)*R(4),{solid={7.4,1.5,1.2}})
 bk(f,'PipeStack',CFrame.new(144.5,FL,-76)*R(90),{solid={11,3,5}}) bk(f,'SpareValve',CFrame.new(143,FL,-92)*R(-70),{solid={4.6,4.5,3.4}}) bk(f,'HandPump',CFrame.new(138,FL,-303)*R(180),{solid={2.6,2,4}}) bk(f,'SpareValve',CFrame.new(-143,FL,-250)*R(96),{solid={4.6,4.5,3.4}})
 bk(f,'RakeRack',CFrame.new(-104,20,SW)*R(180)) bk(f,'FloatValve',CFrame.new(151.9,16.4,-280)*R(-90)) bk(f,'FloatValve',CFrame.new(-151.9,16.4,-232)*R(90))
 for _,e in {{-120,-136,4},{-48,-232,92},{24,-160,-3},{-72,-256,88},{120,-256,5}} do bk(f,'DuckBoard',CFrame.new(e[1],2.25,e[2])*R(e[3])) end
 bk(f,'RopeCoil',CFrame.new(57,20,-56.6)*R(40)) bk(f,'RopeCoil',CFrame.new(-62,FL,-118.6)*R(-160)) bk(f,'LampTripod',CFrame.new(114,FL,-244)*R(-150)) bk(f,'LampTripod',CFrame.new(103,FL,-213)*R(60)) bk(f,'LampTripod',CFrame.new(-14,FL,-163.6)*R(200))
 bk(f,'DippingTable',CFrame.new(135.6,20,-55.2)*R(180),{solid={4.4,3,2.2}}) bk(f,'DippingTable',CFrame.new(-147.6,FL,-184)*R(90),{solid={4.4,3,2.2}})
 safety(f,CFrame.new(-76,26.4,SW)*R(180),'WARNING','DEEP WATER','No lone working on the gallery') safety(f,CFrame.new(76,26.4,SW)*R(180),'WARNING','DEEP WATER','No lone working on the gallery') safety(f,CFrame.new(-133.6,26,SW)*R(180),'WARNING','CONFINED SPACE','Two men below at all times','One man on the gallery')
 safety(f,CFrame.new(152,9.2,-167)*R(-90),'DANGER','CHLORINE GAS','Breathing apparatus must be worn') safety(f,CFrame.new(-7.6,9.2,-315.97),'NOTICE','WATCH YOUR STEP','Wet floor beyond this door')
 task.wait()
 ------------------------------------------------ pillar lamps: four switches, each wakes a part of the tank
 f=folder('04_PillarLamps')
 for i,e in {{-84,-148,{-108,-100},{-60,-220},{-108,-268}},{-12,-196,{12,-124},{12,-268},{-12,-292}},{84,-244,{60,-196},{132,-268},{108,-292}},{84,-124,{60,-100},{132,-148},{108,-196}}} do
  local h=HALFW[kindOf(e[1],e[2])]
  bk(f,'SwitchBox',CFrame.new(e[1],6,e[2]+h),{name='LampSwitch',ref='Pillar'..i,mref='PillarBox'..i})
  bk(f,'SwitchLever',CFrame.new(e[1],6.1,e[2]+h+.68)*CFrame.Angles(math.rad(150),0,0),{mref='PillarLever'..i})
  lamp(CFrame.new(e[1]-h,14,e[2])*R(-90),'Hall'..i,60,2.5,true,true) lamp(CFrame.new(e[1]+h,14,e[2])*R(90),'Hall'..i,60,2.5)
  for n=3,5 do lamp(CFrame.new(e[n][1],14,e[n][2]+HALFW[kindOf(e[n][1],e[n][2])]),'Hall'..i,60,2.4,n==3,true) end
 end
 -- dim lamps that never go off and never go under: high on the pillars, and at the crown of the old vaults
 for _,x in {-12,84} do for _,z in {-124,-196,-268} do lamp(CFrame.new(x,27,z+HALFW[kindOf(x,z)]),'Night',60,1.5,false,true) end end
 for _,e in {{-96,-160},{-48,-208},{-120,-232},{-72,-280},{-48,-112}} do lamp(CFrame.new(e[1],FL+35.25,e[2])*CFrame.Angles(math.rad(90),0,0),'Night',58,1.7,false,true) end
 task.wait()
 ------------------------------------------------ the chlorine room (east, off lane 3)
 OFF=M.OFF+Vector3.new(24,0,0) f=folder('05_Chlorine')
 box(f,'Floor',129,174,1.3,2.3,-185,-149,'Plant') box(f,'Ceiling',129,174,16,17,-185,-149,'RoomSoffit') box(f,'Sill',128,129,1.3,2.3,-163.5,-156.5,'Plant')
 local ch={{2.3,8,'ChlorTile'},{8,16,'Block'}} wall(f,'x',129,174,-150,-149,ch) wall(f,'x',129,174,-185,-184,ch) wall(f,'z',-184,-150,173,174,ch)
 for _,e in {{-184,-163.5},{-156.5,-150}} do for _,b in ch do box(f,'Lining',129,129.2,b[1],b[2],e[1],e[2],b[3]) end end box(f,'Lining',129,129.2,11.8,16,-163.5,-156.5,'Block')
 for _,e in {{129.2,173,-184,-183.86},{129.2,173,-150.14,-150}} do box(f,'TileCap',e[1],e[2],7.92,8.12,e[3],e[4],'Dark',{CanCollide=false}) box(f,'Kerb',e[1],e[2],2.3,2.9,e[3],e[4],'Dark',{CanCollide=false}) end box(f,'TileCap',172.86,173,7.92,8.12,-183.86,-150.14,'Dark',{CanCollide=false}) box(f,'Kerb',172.86,173,2.3,2.9,-183.86,-150.14,'Dark',{CanCollide=false})
 for x=132,172,8 do if x>133 then box(f,'CeilRib',x-.35,x+.35,15.2,16,-184,-150,'Beam',{CanCollide=false}) end end
 own(f,'DoorFrame4',CFrame.new(128.7,2.3,-160)*R(90))
 for i=1,5 do local x=127+8*i+1
  do local c=own(f,'Container',CFrame.new(x,2.3,-179.6),{solid={3.4,3.4,7.9}}) local q=c:FindFirstChild('L2H_ContainerScale') local a=q and q:FindFirstChildOfClass('SurfaceAppearance') if a then a.Color=Color3.fromHex('8f938a') end end own(f,'ContainerValve',CFrame.new(x+.2,4.24,-176.0)*R(0)) put(f,'ValveKey',CFrame.new(x+.2,4.86,-175.48),{ref={Red='Cylinder'..i}}) bk(f,({'LeadC','LeadA','LeadD','LeadB','LeadE'})[i],CFrame.new(x-.3,5.2,-175.95),{sy=.84})
  bk(f,'PipeDrop',CFrame.new(x+3.2,9.95,-175.95)) sign(f,'CylNo',CFrame.new(x,9.2,-184),'S',{{text=tostring(i),y=.08,h=.84}},{sx=1.1,sy=1.5}) mark(f,'Leak'..i,x,5.4,-175.4)
 end
 for i=0,3 do own(f,'Header',CFrame.new(140.0+9.6*i-.9,9.55,-175.95),{sx=.962}) end
 for i=0,4 do own(f,'F3TrenchGrate',CFrame.new(135+8*i,2.31,-171.2)*R(90)) end
 own(f,'Chlorinator',CFrame.new(171.85,2.3,-168.4)*R(-90),{solid={3,6.8,2}}) own(f,'Chlorinator',CFrame.new(171.85,2.3,-155.4)*R(-90),{solid={3,6.8,2}})
 own(f,'IsoLever',CFrame.new(172.42,5.6,-162)*R(-90),{ref={L2H_IsolatorLever='ChlorLever'},sx=1.25,sy=1.25,sz=1.1}) do local h=own(f,'IsoHandle',CFrame.new(171.7,6.5,-162)*R(-90),{sx=1.3,sy=1.25,sz=1.3,mref='ChlorLeverArm'}) h.WorldPivot=CFrame.new(171.7,6.6,-162)*R(-90)*CFrame.Angles(math.rad(20),0,0)+OFF end
 own(f,'EShower',CFrame.new(134.5,2.3,-151.5)*R(180),{mref='Shower'}).WorldPivot=CFrame.new(134.5,-1,-150.3)*R(180)+OFF mark(f,'ShowerSpot',134.5,2.4,-152.6,180)
 sign(f,'SignLever',CFrame.new(173,11.2,-162)*R(-90),'M',{{text='DO NOT ISOLATE',y=.06,h=.52},{text='while the town is supplied',y=.62,h=.3,plain=true}},{band='DANGER',sx=1.1,sy=1.5})
 sign(f,'SignChlorine',CFrame.new(128,13.2,-160)*R(-90),'L',{{text='CHLORINE',y=.12,h=.76}})
 own(f,'PPELocker',CFrame.new(144,2.3,-151.2)*R(180),{solid={2.4,6,2}}) own(f,'PPELocker',CFrame.new(146.6,2.3,-151.2)*R(180),{solid={2.4,6,2}}) own(f,'GasMask',CFrame.new(149.4,7,-150.55)*R(180)) own(f,'GasMask',CFrame.new(151,7,-150.55)*R(180)) own(f,'Bench',CFrame.new(156,2.3,-150.95)*R(180),{solid={5,1.6,1.5}}) own(f,'Extinguisher',CFrame.new(140.6,4.7,-150.32)*R(180)) own(f,'GasDetector',CFrame.new(129.55,6.2,-167)*R(90)) own(f,'WallPhone',CFrame.new(129.42,7,-154)*R(90)) own(f,'F3SpillKit',CFrame.new(131,2.3,-181.6)*R(90),{solid={2,3,2}}) own(f,'ExtractGrille',CFrame.new(162,12,-150.29)*R(180)) own(f,'NoticeFrame',CFrame.new(132,7.6,-183.88)) sign(f,'GasNotice',CFrame.new(132,8.7,-183.80),'S',{{text='GAS LEAK',y=.10,h=.17},{text='1  Mask on',y=.36,h=.12,plain=true},{text='2  Shut the valve',y=.52,h=.12,plain=true},{text='3  Pull the lever',y=.68,h=.12,plain=true}},{sx=.80,sy=1.95,bare=true}) own(f,'F3GlassCabinet',CFrame.new(165,2.3,-151.05)*R(180),{solid={4,7,1.7}})
 for i,x in {136,152,168} do tube(CFrame.new(x,16,-161),'Chlor',30,1.05,i==2) end for _,x in {144,160} do tube(CFrame.new(x,16,-179.4),'Chlor',22,.6) end
 task.wait() OFF=M.OFF
 ------------------------------------------------ the pump hall (the far end, off lane 2)
 OFF=M.OFF+Vector3.new(0,0,-48) f=folder('06_Pumps')
 box(f,'Floor',-43,43,1.3,2.3,-322,-269,'Quarry') box(f,'Ceiling',-43,43,18,19,-322,-269,'RoomSoffit') box(f,'Sill',-3.5,3.5,1.3,2.3,-269,-268,'Quarry')
 local ph={{2.3,8,'Enamel'},{8,18,'Block'}} wall(f,'z',-321,-269,-43,-42,ph) wall(f,'z',-321,-269,42,43,ph) wall(f,'x',-43,43,-322,-321,ph)
 for _,e in {{-42,-3.5},{3.5,42}} do for _,b in ph do box(f,'Lining',e[1],e[2],b[1],b[2],-269.2,-269,b[3]) end end box(f,'Lining',-3.5,3.5,11.8,18,-269.2,-269,'Block')
 for _,e in {{-42,-41.86,-321,-269.2},{41.86,42,-321,-269.2},{-41.86,41.86,-321,-320.86},{-41.86,-3.5,-269.34,-269.2},{3.5,41.86,-269.34,-269.2}} do box(f,'Kerb',e[1],e[2],2.3,2.9,e[3],e[4],'Dark',{CanCollide=false}) box(f,'DadoRail',e[1],e[2],7.92,8.12,e[3],e[4],'Dark',{CanCollide=false}) end
 own(f,'DoorFrame4',CFrame.new(0,2.3,-268.4))
 for i,x in {-30,-10,10,30} do
  local pm=own(f,'F3BigPump',CFrame.new(x,2.3,-311.6),{mref='PumpBody'..i,solid={4.2,4.6,11.4}}) for _,p in pm:GetChildren() do if p.Name~='Solid' then p.Name='Grey' end end
  bk(f,'FlyWheel',CFrame.new(x,4.98,-305.63),{mref='Flywheel'..i})
  own(f,'PipeBlue',CFrame.new(x,10.2,-315.6)*CFrame.Angles(0,0,math.pi/2)*CFrame.new(0,-.6,0),{sx=.62,sy=1.35,sz=1.35,name='PumpRiser'}) own(f,'PipeBlueFlange',CFrame.new(x,8.2,-315.6)*CFrame.Angles(0,0,math.pi/2)*CFrame.new(0,-1.05,0),{sx=.6})
  own(f,'F3ControlCab',CFrame.new(x+5.4,2.3,-303.4),{solid={3.3,7.2,1.8}}) bk(f,'StartStand',CFrame.new(x+8,2.3,-302.6),{solid={1.1,6.6,.8}}) bk(f,'StartKnob',CFrame.new(x+8,6.25,-302.1),{ref='Pump'..i})
  sign(f,'PumpNo',CFrame.new(x+8,8.3,-302.41),'S',{{text=tostring(i),y=.04,h=.92}},{sx=.72,sy=.96,bare=true})
 end
 for i=0,13 do bk(f,'BigMain',CFrame.new(-39+6*i,14.6,-315.6),{sx=.5,sy=.42,sz=.42,name='MainPipe'}) if i%3==1 then rod(f,'MainRod',-39+6*i,15.6,18,-315.6,.09,'Galv') end end
 for _,x in {-20,20} do box(f,'CraneBeam',x-.4,x+.4,16.8,18,-321,-269.2,'Dark',{CanCollide=false}) end own(f,'F4Hoist',CFrame.new(20,8.8,-290)*R(90)) 
 local card,face=sign(f,'PumpCard',CFrame.new(-10,7.4,-269.2)*R(180),'M',{{text='START ORDER',y=.04,h=.3},{name='Order',text='1  2  3  4',y=.38,h=.56}},{band='NOTICE',sx=1.05,sy=2}) face:SetAttribute('Ref','PumpCard') face.CanQuery=true
 own(f,'F3MCC',CFrame.new(-40.6,2.3,-300)*R(90),{solid={14,8.4,2.4}}) own(f,'F3MCC',CFrame.new(40.6,2.3,-300)*R(-90),{solid={14,8.4,2.4}}) own(f,'MotorOnStand',CFrame.new(38,2.3,-284)*R(-90),{solid={3,4,1.8}}) bk(f,'Gantry',CFrame.new(-39.2,2.3,-283.5)*R(90)) for _,q in {-1,1} do ghost(f,'GantryLeg',-41.1,-37.3,2.3,9.4,-283.5+q*3.05-.25,-283.5+q*3.05+.25,true) end own(f,'ToolShadowBoard',CFrame.new(41.78,6.2,-276)*R(-90)) own(f,'Bench',CFrame.new(26,2.3,-270.15)*R(180),{solid={5,1.6,1.5}}) own(f,'Bench',CFrame.new(-41.05,2.3,-274)*R(90),{solid={5,1.6,1.5}}) own(f,'Extinguisher',CFrame.new(7.4,4.7,-269.52)*R(180)) own(f,'WallTelephone',CFrame.new(12,5.6,-269.56)*R(180)) own(f,'StoresShelving',CFrame.new(34,2.3,-270.4)*R(180),{solid={5.6,7,2.1}})
 for i=0,3 do own(f,'F3TrenchGrate',CFrame.new(-28.5+19*i,2.31,-297.6)*R(90)) end
 -- the bench where the samples are tested
 own(f,'F3LabBench',CFrame.new(-24,2.3,-270.75)*R(180),{solid={8,3.4,2.8}}) local tst=own(f,'F3Turbidimeter',CFrame.new(-24,5.52,-271.3)*R(180)) for _,p in tst:GetChildren() do p:SetAttribute('Ref','Tester') p.CanQuery=true break end
 do local m=Instance.new('Model') m.Name='TesterVials' m:SetAttribute('Ref','TesterVials') m.Parent=f for i=1,3 do local b=own(m,'F3SampleBottle',CFrame.new(-23.1+.62*i,5.52,-271.4)) for _,p in b:GetChildren() do p.Transparency=1 p.Parent=m end b:Destroy() end m.WorldPivot=CFrame.new(-22,5.5,-271)+OFF end
 sign(f,'SignTester',CFrame.new(-24,10.2,-269.2)*R(180),'M',{{text='WATER TEST',y=.14,h=.72}}) sign(f,'SignPumps',CFrame.new(0,13.6,-268),'L',{{text='PUMPS',y=.12,h=.76}})
 for i,x in {-28,0,28} do fitting('F3HighBay','F3HighBay__Lamp',CFrame.new(x,14.17,-284),'Pump',34,1.1,i==2,Enum.NormalId.Bottom) end for _,x in {-13,13} do fitting('F3HighBay','F3HighBay__Lamp',CFrame.new(x,14.17,-305),'Pump',28,.9,false,Enum.NormalId.Bottom) end
 OFF=M.OFF
 ------------------------------------------------ the water itself (level: Floors.RisingWater; drawn by ClearwellController)
 local cw=folder('Clearwell') cw:SetAttribute('Ref','Clearwell') cw:SetAttribute('Stages','14;0;14') cw:SetAttribute('Drain',3) cw:SetAttribute('Slow',.84)
 local sf=box(cw,'Surface',-152,152,1.8,2,-316,-52,'Water',{Transparency=1,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false}) sf:SetAttribute('Ref','ClearwellSurface')
 ghost(cw,'Volume',-152,152,0,19.4,-316,-52.1,false)
 local cs=folder('CoinSpots')
 for i,e in {{-12.6,21.7,-23.4},{12.4,20,-11},{-12.4,20,-29.8},{-147,20,-54},{143,20,-54},{100,20,-54},{-146.6,2.3,-54},{-60,2.3,-54},{4,2.3,-53.8},{34,2.3,-54},{60,2.3,-54},{150,2.3,-60},{-140,2.3,-312},{-50,2.3,-311.6},{-45,2.3,-311.6},{20,2.3,-312},{100,2.3,-312},{147.4,2.3,-280},{137,2.3,-222},{-137,2.3,-196},{-39.8,2.3,-190},{33.6,2.3,-100},{38.4,2.3,-70},{195.4,2.3,-171.4},{192,2.3,-152.6},{163.6,2.3,-172.4},{40.4,2.3,-336.6},{37.4,2.3,-367.6},{-37.4,2.3,-367.6},{0,2.3,-367.4},{-40.9,4,-321.4}} do ghost(cs,'Spot'..i,e[1]-.2,e[1]+.2,e[2],e[2]+.4,e[3]-.2,e[3]+.2,false) end
 ------------------------------------------------ the lift's own surround: the very pieces Floor 3 has round its doors
 local L3=A.Level3 local d3=OFF-(L3:GetAttribute('AuthoringOffset')) local seal=folder('00_LiftSurround') local got=0
 for _,p in L3:GetDescendants() do if p:IsA('BasePart') and (p.Name:find('^LiftSurround') or p.Name=='ShaftSealSide') then local c=p:Clone() for k in c:GetAttributes() do c:SetAttribute(k,nil) end c.CFrame+=d3 c.Parent=seal got+=1 end end
 local face=seal:FindFirstChild('ShaftSealSide') for _,p in root['01_Landing']:GetChildren() do if p.Name=='LiftFill' and face then p.Color=face.Color p.Material=face.Material p.MaterialVariant=face.MaterialVariant end end
 local parts=0 for _,p in root:GetDescendants() do if p:IsA('BasePart') then parts+=1 end end
 root.Parent=A
 return got,parts
end
return M
