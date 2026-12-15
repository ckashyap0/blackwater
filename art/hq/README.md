# art/hq: Blender prop pipeline (R51)

Python scripts that build BlackWater props in Blender 5.2 headless, bake PBR maps and export FBX for Roblox. The framework came from the R50 kits (vault `Art Pipeline/scripts/bw2_arrival.py`, `Downloads/BlackWaterModels/BW_Retro/kitA`) and is being raised to the R51 bar in `tasks/R51_quality_plan.md`.

- `framework/`: head (constants, args), geom (Prop builder in metres, image helpers), surf (procedural Cycles surfaces), shape (lofts, lugs, bolts), bake (UV packing, bakes, normal map).
- `kits/`: one file per kit; each defines its props and `main()`.
- `assemble.py`: joins framework + kit into one script for Blender.

Outputs go outside the repo (`Downloads/BlackWaterModels/...`). Never commit .blend, .fbx or textures here.
