# art/hq: Blender prop pipeline (R51)

Python scripts that build BlackWater props in Blender 5.2 headless, bake PBR maps and export FBX for Roblox. The framework came from the R50 kits (vault `Art Pipeline/scripts/bw2_arrival.py`, `Downloads/BlackWaterModels/BW_Retro/kitA`) and is being raised to the R51 bar in `tasks/R51_quality_plan.md`.

- `framework/`: head (constants, args), geom (Prop builder in metres, image helpers), surf (procedural Cycles surfaces), shape (lofts, lugs, bolts, paper sheets), cloth (cloth-sim drape), bake (UV packing, per-set bakes, normal map), review (preview renders, single-sided like Roblox), pipeline (`run_kit`: texture sets, density report, manifest, FBX with weighted normals).
- `kits/`: one file per kit; each defines its props and `main()`.
- `assemble.py`: joins framework + kit into one script for Blender.
- `verify.py` reimports a delivery in a fresh Blender and checks geometry, normals, one UV layer, map sizes, masks, density and previews.
- `compare.py` compares two deliveries by FBX face coordinates, dimensions, triangle counts, visible density per mesh and PBR map differences.

Outputs go outside git (`art/hq/out/` is ignored, or `Downloads/BlackWaterModels/...`). Never commit .blend, .fbx or textures here.

## Running a run_kit kit (example: f2_room1_hq)

```
python art/hq/assemble.py art/hq/kits/f2_room1_hq.py art/hq/out/f2_room1_hq.py
"C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup --python-exit-code 1 --python art/hq/out/f2_room1_hq.py -- art/hq/out/room1_hq
"C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup --python-exit-code 1 --python art/hq/verify.py -- art/hq/out/room1_hq
```

### Options after the output folder

- `--shape` renders clay and counts triangles per surface, skipping the bake and export.
- `--only HardHat,Kettle` updates the selected props. In an existing delivery it merges their mesh, texture, normal and density entries, and carries the other props through to the combined FBX. Include every prop sharing a changed atlas. A new folder starts with just the selected props. Subset previews cover the selection. Use `--review-only` without a selection to refresh the full sheet.
- `--quick` bakes at output size. Normal builds bake at twice the linear resolution. `run_kit(..., resolutions={'LargePanel': (4096, 2048)})` supports 512, 1024 and 2048 px outputs.
- `--norender` skips review renders. Pass the same switch to `verify.py` for a bake-only check.
- `--review-only` renders the exported FBX and PNGs. `--cycles-review` switches the review rig from EEVEE to CPU Cycles. Ceiling props get an additional `previews/<Prop>_below.png` and a tile at the end of the sheet, with both lamps below. Reviews show the baked materials and clear-part opacity. Evaluate emission strength in game.
- `--layout-from <previous-folder>` is for regressions on unchanged geometry. It reads the previous FBX, manifest and `_work/*_hidden.npy`. It preserves triangulation on flat caps with matching boundaries. When occlusion packing gives no meaningful gain, it matches the original UV corners by vertex position and face, avoiding Smart Project drift. All shader maps are still baked afresh. Omit this flag when changing shapes or atlas membership.

## Authoring a surface

Existing `(shader, kwargs)` entries still work. Use `surface` for Roblox settings. Remaining keywords go to the shader.

```python
specs = {
    'RedPilot': surface(lens, base=(.40, .03, .02), emissive=1.6),
    'Bulb': surface(lamp_bulb, emissive=1.0, tint=(1, .87, .70)),
    'Cover': surface(clear_coat, clear=.91),
    'Steel': (metal, dict(base=(.44, .44, .43))),
}
```

Each mesh with an emitting face gets one linear greyscale `<Mesh>_Emissive.png` at the set's output size. White marks emitting surfaces. Other materials, sibling meshes and empty space stay black, apart from the narrow edge padding and antialiasing. The four PBR maps still belong to the texture set. Read the mesh's `roblox` object in `manifest.json` for `EmissiveMaskContent` (local filename for import), `EmissiveStrength` and `EmissiveTint` (RGB in 0–1). The `_Emissive` suffix lets Studio identify the mask on reimport.

Roblox adds emission multiplied by ColorMap. Use a neutral tint for multicoloured lenses. Start near 1 for pale glass, 1.6 for the red intercom and 2 for the dark push button to keep highlights and colour separation in a dim room. Set strength to zero when off. Bake the lamp colour into ColorMap. Leave caps, bezels and fasteners unmarked.

`clear=.91` records `Transparency=0.91`, `CastShadow=false` and `DoubleSided=false`. Give a clear cover its own mesh. Put different transparency values or different emission settings on separate meshes. Those settings apply to the whole MeshPart. An emissive mesh can also have non-emitting faces.

## UVs and regression checks

The HQ packer tests triangle centres and points near corners along outward rays against the opaque parts of the same prop. Open outlines on the wall plane are capped for ray tests only. A single escaping probe protects the polygon. The packer tries a second layout with buried faces at 15% linear scale and keeps it if usable scale holds or improves. With `--layout-from`, it requires a 1% gain before moving the existing layout. Geometry stays intact. Thin openings and moving parts still warrant visual review. A converted text mesh contributes no extra UV layer.

```
"C:\Program Files\Blender Foundation\Blender 5.2\blender.exe" -b --factory-startup --python-exit-code 1 --python art/hq/compare.py -- art/hq/out/room1_hq art/hq/out/regress/room1_hq
```

`comparison.json` in the rebuilt folder reports mean absolute RGB-channel differences in 8-bit units. Atlas values compare every pixel, including padding. Repacking can move a whole island. Surface values follow 65,536 deterministic, area-weighted samples per mesh across the two UV layouts, bilinearly sampling the stored channels on faces visible in both. Normal values compare encoded tangent channels, so a rotated island can change them. Visible density is the median polygon density in px/stud after excluding each delivery's reduced faces.
