# Batch 2, D4: the black water film. Offline part (23 December 2026)

Nothing is in Studio. Waiting for Chinmay to look at [batch2_first_look.jpg](batch2_first_look.jpg). Until then: no upload, no merge of the film scripts to main.

| What | Result |
|---|---|
| `bar.py` on the delivery | 47 checks, 0 failed |
| Film checks (`tools/studio/r60b2/film_checks.py`, in memory in Edit, plain parts in place of the meshes) | 5 of 5 pass, all five real paths, bends to 12.8 degrees |
| Picture | Blender light, not the game's light |
| Film in Play, two players, a phone, frame rate | Not tested |
| Photo of black liquid entering a works floor drain | None found, see refs.md |

Seven pieces: three body pieces, head with threads, pool, two edge pieces.

To look at: where two dried stains overlap, the picture shows a faint band. The front carries brown silt on the edge pieces only.

After a yes:
1. Bake again with `art/hq/kits/f3_black_water.py` if `art/hq/out/F3BlackWater` is gone (git does not keep it).
2. Take a Studio turn, read the Floor 3 frame rate in a fresh Studio, upload the kit to `ReplicatedStorage.Game.Assets.BlackWaterFilm` (FilmA, FilmB, FilmC, FilmHead, FilmPool, StainLook).
3. Put in `BlackWaterFilm`, `BlackWaterController` and `Level3Checks`. Without the kit the controller keeps today's drawing.
4. Run all five reaches in Play, look at the bends and the stain, read the frame rate again.
