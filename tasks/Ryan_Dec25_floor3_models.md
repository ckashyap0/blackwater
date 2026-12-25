# Ryan's agent, 25 December: Floor 3 models and surfaces

Game saved as v2033. **Not published. Not play tested** (Studio Play did not start on Ryan's PC today).

## In the place now
- 333 old props swapped for the Floor 5/4 models (`ServerStorage.ArtTools.F3Redo`, table `A` in `F3RedoTable`). Same names, positions, attributes. Old parts: `ServerStorage.BackupF3_Ryan`. Undo: `F3Redo.Restore({'F3Drum'})`.
- Swapped kinds: Drum, IBC, PalletSacks, Lockers, Workbench, ToolChest, DrumDolly, CableDrum, StepLadder, Scaffold, DrumRack, Compressor, OfficeDesk, LouvreVent, GaugeBoard, BinShelf, SparesRack, ChemShelf, SpillKit, SpillBin, OpConsole, LabFridge, WallPhone, HoseReel, BackwashPump, BigPump, FireExtinguisher, BottleCrate, UPSCabinet, AnalyserRack, EyewashWall, SafetyShower, the 8 wall emergency lights.
- Rooms on the Floor 4 finishes (`ArtTools.F3Surface`): Concourse, Landing, Lab, Office, Dosing, FanRoom, and ceilings and dados of Store, Pumps, Hall. Thin `WallFace` sheets carry each room's side of a shared wall. Old look in attributes `F3Mat/F3Var/F3Col`. Undo: `F3Surface.Restore()` (shell only).
- Green pipes (96b0a0) are now old cream; the diamond pattern duct is plain galvanised.

## Waiting for upload (folder not shared with Studio's assistant yet)
61 new Blender models (table `B`, code `art/ryan_f3kit/props_v.py`) and 3 surfaces (`BW3N_HallConc`, `BW3N_PlantBlock`, `BW3N_BigFloor`, code `gen3.py`). Files: `Downloads/BlackWater/f3packs` on Ryan's PC. Then: import to `ServerStorage.BW_ModelKit_F3_ryan`, `F3Redo.Swap(t.B)`, make the variants, `F3Surface.Apply()`, overlap check, loading lists, Play.
Known clash to solve: SoftenerRow at (-146,-255) against ScrubberR at (-140,-239).

## Not touched
Sample taps, filter stands and wheels, order board, breakers, step gauges, analyser, filter wash, header console, bypass stand, Marty, scripts, vents (only their wall colour), beds.
