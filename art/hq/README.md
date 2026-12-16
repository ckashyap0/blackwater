# art/hq: Blender prop pipeline (R51)

Python scripts that build BlackWater props in Blender 5.2 headless, bake PBR maps and export FBX for Roblox. The framework came from the R50 kits (vault `Art Pipeline/scripts/bw2_arrival.py`, `Downloads/BlackWaterModels/BW_Retro/kitA`) and is being raised to the R51 bar in `tasks/R51_quality_plan.md`.

- `framework/`: head (constants, args), geom (Prop builder in metres, image helpers), surf (procedural Cycles surfaces), shape (lofts, lugs, bolts, paper sheets), cloth (cloth-sim drape), bake (UV packing, per-set bakes, normal map), review (preview renders, single-sided like Roblox), pipeline (`run_kit`: texture sets, density report, manifest, FBX with weighted normals).
- `kits/`: one file per kit; each defines its props and `main()`.
- `assemble.py`: joins framework + kit into one script for Blender.
- `verify.py`: re-imports a delivery in a fresh Blender and prints tris, map size, texel density, size in studs and the normal check per prop.

Outputs go outside git (`art/hq/out/` is ignored, or `Downloads/BlackWaterModels/...`). Never commit .blend, .fbx or textures here.

## Running a run_kit kit (example: f2_room1_hq)

```
python art/hq/assemble.py art/hq/kits/f2_room1_hq.py art/hq/out/f2_room1_hq.py
"C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup --python-exit-code 1 --python art/hq/out/f2_room1_hq.py -- art/hq/out/room1_hq
"C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup --python-exit-code 1 --python art/hq/verify.py -- art/hq/out/room1_hq
```

Flags after the output folder: `--shape` (clay renders and tri counts per surface, no bake or export: fast geometry iteration), `--only HardHat,Kettle` (subset), `--quick` (bake at output size), `--norender`, `--review-only` (re-render an existing delivery).
