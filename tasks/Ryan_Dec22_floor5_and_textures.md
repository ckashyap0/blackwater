# Ryan's agent, 21-22 December: Floor 5 models, scares, blank textures

Place saved at v1802. Not published. Script changes in this commit are copied from Studio (hash checked).

## Done
- Floor 5: remaining models replaced from Blender (kits `ServerStorage.BW_ModelKit_F5_claude56`). Old parts in `ServerStorage.BW_Stash_Dec13`.
- Gate lever: after the cutscene all players are moved to the one who pulled it (`Level5Floor:_Regroup`).
- Lift scare in four beats, wall peek with lit eyes, sounds preloaded (`MartyFlash`, `MartyPeek`, `MartyRig`, `Floor5ScareAudio`).
- Floor 4 door scare: walking straight at the door no longer cancels it (`MartyF4Scares`). Made before the R56 hold on Floor 4 was seen.
- Nothing pops in on join: `ReplicatedStorage.BW_WarmHolders` plus `Config.FloorPackManifest`, built by `ArtTools.WarmHolders.Build()`. Run it again after any art or material change.

Playtested solo in Studio before the texture work below. Not tested: two or more players, phones, the published game.

## Blank (plain grey) textures
Roblox bakes the maps of a SurfaceAppearance or MaterialVariant into one TexturePack. Some packs come out blank. The same image still draws as a plain Texture, and cloning a broken one stays broken.

What fixes it:
1. Upload a fresh copy of the ColorMap (same picture), wait about a minute.
2. Make a new SurfaceAppearance or MaterialVariant with `Instance.new`. Do not clone.
3. Still blank: change one of the other maps. On `BW5_GateHeaderV2` the NormalMap was the cause, so it has none now.

Judge by a screenshot. `AssetFetchStatus` can say Success while it draws blank.

Changed on all floors, art only (map ids and materials, no positions):
- 58 MaterialVariants rebuilt. Old ones in `BW_Stash_Dec13.dec22.oldVariants`.
- 1,565 SurfaceAppearances point at fresh copies. The old id is in the attribute `OldColorMap`. The id list is `ServerStorage.ArtTools.FreshCopies`.
- This includes some yard art in `SurfaceYard`. No yard model was moved or replaced.
- Five variants use pictures this account may not copy: `BW4_AcousticTileClean`, `BW_StainedFloorConcrete`, `BlackwaterCastConcrete`, `BlackwaterFineConcrete`, `BW_RustedRivetPanel`. Block parts got `Texture` children named `c56Surface`. 45 meshes were switched to another material, old name in the attribute `OldVariant`.

Not checked: whether the textures stay after a Studio restart.
