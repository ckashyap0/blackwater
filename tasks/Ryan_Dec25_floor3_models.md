# Ryan's agent, 25 December: Floor 3 models and surfaces

Game saved as v2043. **Not published. Not play tested** (Studio Play does not start on Ryan's PC today; checked in Edit instead, see below).

## In the place
- **Props:** about 830 placed models are now Floor 5/4 models or new Blender models (`ServerStorage.ArtTools.F3Redo`, tables `A` and `B` in `F3RedoTable`; new meshes in `ServerStorage.BW_ModelKit_F3_ryan`). Same names, positions, attributes. Big pumps and backwash pumps have their own models (`BigPumpR`, `BackwashPumpR`). Undo: `F3Redo.Restore({'F3Drum'})`.
- **Structure** (`ArtTools.F3Struct`): big stair, gallery stair, pit stair, mezzanine beams, joists and columns, door frames, bed copings, bund kerb, every pipe run and 90 degree bend, flanges, collars, brackets, hangers, lab and booth window frames, dosing and sump lamp stands, dosing risers, roster board frame, ducts, landing lift surround, hatch ladder. New meshes sit in a model `F3Struct` next to the old parts and do not collide. Old parts that collide stay in place, invisible, same names (`Step`, `GalleryStep`, `Parapet`...), old transparency in attribute `F3Hid`. Undo: `F3Struct.Restore()` (all of it).
- **Surfaces** (`ArtTools.F3Surface` and by hand): rooms on the Floor 4 finishes, hall and side rooms on `BW3N_HallConc`, `BW3N_PlantBlock`, `BW3N_BigFloor`; mezzanine on `BW3N_DeckPlate`; crawl ducts on `BW3N_DuctSheet`; lab and office ceiling on `BW3N_FibreCeiling` (the old `c56Surface` pictures on them are off). Old look in `F3Mat/F3Var/F3Col`.
- The wall paint that covered the bottom of the lab window is cut round it.
- Old parts: `ServerStorage.BackupF3_Ryan`. Nothing deleted. Code: `art/ryan_f3kit`.
- Loading lists rebuilt for all floors (Level3 224 meshes, 192 packs, 0 without a pack).

## Checked in Edit
- All 61 first models side by side against their colour picture: none blank or grey. No Floor 3 surface without a texture pack.
- No Ref, tag, light, prompt, sound or script in the backup. Nothing unanchored.
- Overlap test: only pipes in their own rack and fill pipes entering their tanks.
- Walk test (body 1.6 x 4.4 over the colliders): every room, both stairs, mezzanine, pit, store and pump room reachable; every job except those in the closed bypass chamber can be stood at.

## Still to do
- Play test, with the untested Floor 4 changes of today.

## Not touched
`04_Interactables`, `07_StepGauges`, `F3Analyser`, bypass hatch and hatch lamp post, fan and fan starter, the hat rail (its pins move by script), scripts, Marty.
