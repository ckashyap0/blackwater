# R51 research: realistic props for BlackWater (web research, 2026-12-15)

Scope: Roblox texture and mesh limits, how quality props get built, CC0 sources, official guides. Facts first with sources, then a pipeline with numbers. Items marked [UNCONFIRMED] are community claims or things I could not verify. Nothing in the project or Studio was changed.

## 0. Key findings

1. **The 1024 cap is gone.** Since 30 Jan 2026, published games render textures up to 4096x4096 on MeshPart, SurfaceAppearance (Color/Normal/Roughness/Metalness), Texture, Decal and MaterialVariant, through texture streaming. Our 2048 atlases are not being cut to 1024 any more. Studio needs Texture Streaming on to show 4K.
2. **Roblox now advises against shared atlases for props.** A higher mip on one part of an atlas streams the whole atlas. Use unique textures unless the parts are seen together and batch. Keep texel density close to uniform so streaming can pick the right mip.
3. **Our atlases give each prop very little texture.** 3 x 2048² shared by about 190 props is about 66k px per prop (about 257² each, before padding). On a 2x2x3-stud cabinet that works out to about 45 px/stud. Roblox's built-in materials run at 128 px/stud, so the props look softer than the walls around them. This is my own arithmetic.
4. **Different meshes never share a draw call.** Instancing needs the same MeshContent plus an identical SurfaceAppearance. Atlases therefore save memory, not draw calls, across different props.
5. **Roblox has no contact shadows and no custom LODs.** SSAO appears only at high quality levels [UNCONFIRMED: community says level 10 only], and below quality level 4 shadows are off. Contact darkening has to be baked into the props.

## 1. Textures, memory, materials

| Fact | Source |
|---|---|
| 4K is live in published experiences (30 Jan 2026). Covers MeshPart, SurfaceAppearance (all 4 PBR maps), Texture, Decal, MaterialVariant. Uploads can be up to 8K, are stored at original size and transcoded down to 4K. Built-in base materials are not 4K yet (a separate beta was promised). | https://devforum.roblox.com/t/4k-texture-rendering/4316229 |
| Studio beta (12 Dec 2025): older images uploaded above 1K are transcoded again and can stream up to 4K. The engine uses more than 1K only when an object's importance and the device's memory justify it, so you often have to get close to see 4K. | https://devforum.roblox.com/t/studio-beta-4k-texture-rendering/4144950 |
| Texture streaming (12 Dec 2025, mobile rollout the same day). Each frame, "Harmony" sets a texture budget. Under pressure the engine first trims mips above the ideal level on less important objects, then trims below ideal. Importance comes from camera distance and screen size. It covers MeshPart, SurfaceAppearance, Texture, Decal, MaterialVariant and base materials, plus Beam and ParticleEmitter since 23 Mar 2026. It does not yet cover UI, SurfaceGui, Terrain or Sky. | https://devforum.roblox.com/t/introducing-texture-streaming/4144855 |
| Streaming guidance from the same post: "use individual, unique textures" unless the parts are seen together and batch well, because an atlas streams as a whole at the highest mip any part of it needs. Keep texel density near uniform. Measured on the Modern City template: texture memory fell from 280 to 155 MB and total download from 236 to 110 MB. | same post; also https://create.roblox.com/docs/building-and-visuals/studio-modeling/textures-and-decals |
| Phones: Android devices under 3.5 GB of memory stream textures but get no 4K (23 Mar 2026 update). | https://devforum.roblox.com/t/introducing-texture-streaming/4144855?page=5 |
| Bug reports since the mobile rollout say SurfaceAppearance textures sometimes stay at low mips on phones, even an iPhone 16 Pro Max. Staff said "The team is taking a look". There is no documented minimum mip and no way to pin a texture at full resolution. | https://devforum.roblox.com/t/surface-appearance-loads-inconsistently-on-mobile-and-often-displays-at-very-low-quality-even-if-the-phone-allows-it/4530853 |
| Texture spec page: "up to 4096x4096 (4K)". Recommended sizes: 256 for 5x5-stud objects, 512 for 10x10, 1024 for 20x20 (about 51 px/stud). Base materials show 1024 across 8x8 studs (128 px/stud). Terrain shows 512 across 8x8 (64 px/stud). The same page's UV section still says 1024 max, which is stale. | https://create.roblox.com/docs/art/modeling/texture-specifications |
| Normal maps: OpenGL, tangent-space only. World-space and object-space maps are not supported. Imported meshes must carry tangent information. Metalness workflow only. Make all maps the same size as the color map, because every map is sampled on the color map's pixel grid. Don't use diffuse maps with lighting baked in. | https://create.roblox.com/docs/art/modeling/surface-appearance ; https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance.md |
| Metalness has no effect when `Lighting.EnvironmentSpecularScale` is 0. Most SurfaceAppearance properties can't be changed at runtime. | https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance.md |
| AlphaMode: Overlay (default; alpha shows `MeshPart.Color` underneath), Transparency (cutouts; keep `MeshPart.Transparency` at 0 for hard cutouts so depth occlusion works, 0.02 or more for soft blends), TintMask. An Opaque mode that ignores alpha is in Studio beta. | https://create.roblox.com/docs/art/modeling/surface-appearance ; https://create.roblox.com/docs/reference/engine/enums/AlphaMode.md |
| Memory depends on pixel count, not file size. A 1024 texture uses 4x the memory of a 512. Removing alpha or compressing the file saves nothing, because uploads are transcoded to a fixed format. Uploading the same image twice loads it into memory twice. To recolour, tint one texture with `SurfaceAppearance.Color` instead of uploading copies. | https://create.roblox.com/docs/projects/performance-optimization/memory |
| The same docs still say textures "usually need at most 512x512" and minor images under 256. That advice predates 4K and streaming; treat it as a memory guideline, not a cap. | same |
| Emissive masks (one grayscale channel, `EmissiveMaskContent`) are live on SurfaceAppearance, MaterialVariant and TerrainDetail. | https://devforum.roblox.com/t/emissive-masks-are-now-live-for-published-experiences/4357705 |
| Roadmap: material layering (PBR layers with masks for weathering and damage) and finer specular control, both Mid 2027. Minimum draw distance rises from 200 to 500 studs in Late 2026. | https://devforum.roblox.com/t/rdc26-what-we-announced/4865880 |
| MaterialVariant: a tileable PBR material in MaterialService, set with StudsPerTile and Pattern. A part stores the variant's name, not the instance. Overrides apply per base material. Docs give no count limit. Terrain can only override its 22 built-in materials. | https://create.roblox.com/docs/parts/materials ; https://create.roblox.com/docs/resources/the-mystery-of-duvall-drive/materialize-the-world |
| No official count of unique textures for phones. Docs say there are no hard values, so watch GraphicsTexture in the dev console. [UNCONFIRMED] A community post claims an internal limit of about 100 unique SurfaceAppearance maps. | https://create.roblox.com/docs/projects/performance-optimization/memory ; https://devforum.roblox.com/t/maximum-amount-of-surface-appearances-in-general/4420654 |
| Open Cloud image uploads: must be under 8000x8000 px and 20 MB per file. No monthly quota for images or models (quotas apply to audio and video only). | https://create.roblox.com/docs/cloud/guides/usage-assets |
| [UNCONFIRMED] `SurfaceAppearance.TexturePackContent` exists but is engine-managed and not settable. There is no documented way for creators to pack roughness and metalness into one image; upload them as separate grayscale maps. | https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance.md |

## 2. Meshes, LOD, collision, shadows

| Fact | Source |
|---|---|
| Hard cap of 20,000 triangles per mesh. Meshes must be watertight with no zero-thickness faces. Quads are preferred over n-gons. Studio decimates anything over the cap. [UNCONFIRMED] One community post says the 3D Importer allows about 21k and Asset Manager 10k, and that FBX files hold at most 200 objects. | https://create.roblox.com/docs/art/modeling/specifications ; https://devforum.roblox.com/t/optimization-for-roblox-environments/3844846 |
| One material per mesh. One UV set, all UVs inside 0-1, overlapping UVs allowed. | https://create.roblox.com/docs/art/modeling/texture-specifications |
| RenderFidelity: Automatic is full detail under 250 studs, medium from 250 to 500, lowest beyond 500. Each lower LOD has about half the triangles. Precise is always full detail. Performance simplifies aggressively. Custom LODs and custom switch distances are not supported. | https://create.roblox.com/docs/reference/engine/enums/RenderFidelity.md ; https://devforum.roblox.com/t/levels-of-detail-for-mesh-parts/280769 |
| Performance mode can distort UVs on lower LODs, worst with atlases. Staff (Jun 2025) said a better algorithm was in progress; the workaround is Automatic. | https://devforum.roblox.com/t/uv-mapping-issue-with-lod-levels-in-renderfidelity-performance-mode/3394789 |
| Mesh streaming with cloud-generated LODs is opt-in (`Workspace.MeshStreamingAndImprovedLoDs`, "opt-in phase" on the May 2026 roadmap). In Aug 2026 meshes got stuck at low LOD; staff rolled back the experiment on 4 Sep 2026. [UNCONFIRMED: current status] | https://devforum.roblox.com/t/creator-roadmap-2026-spring-update/4625473 ; https://devforum.roblox.com/t/meshes-intermittently-stuck-at-low-lod-in-live-sessions-with-meshstreamingandimprovedlods-enabled/4818992 |
| SLIM (cloud composite LOD for models) needs StreamingEnabled, Team Create and a published place, and excludes models with a Humanoid, ParticleEmitters or runtime changes. It suits large static shells, not small interior props. Its v1 is listed as shipped (May 2026), but the beta thread gave no full-release date. | https://create.roblox.com/docs/workspace/streaming/slim ; https://devforum.roblox.com/t/client-beta-introducing-scalable-lightweight-interactive-models-slim/4034709 |
| CollisionFidelity options: Box (cheapest; fine for "any small anchored part"), Hull, Default, PreciseConvexDecomposition (most expensive), and a new Tunable option with a `CollisionPrecision` slider. Collision geometry stays in memory even with CanCollide off, so use Box or Hull there too. | https://create.roblox.com/docs/parts/meshes.md ; https://create.roblox.com/docs/performance-optimization/improve |
| For décor that needs no physics, set CanCollide, CanTouch and CanQuery to false. Turn CastShadow off on small parts where shadows won't be seen, and on moving parts. Shadows turn off entirely below quality level 4. Stacked semi-transparent parts cause overdraw. | https://create.roblox.com/docs/performance-optimization/improve |
| Draw calls: identical meshes batch only with the same MeshContent and an identical SurfaceAppearance (or identical TextureID). The Importer does not de-duplicate, so upload once and copy in Studio or use packages. Example budget from one game: under 1,000 draw calls and 1M triangles on a baseline device. [UNCONFIRMED] Community figure for low-end devices: about 500 draw calls. | https://create.roblox.com/docs/performance-optimization/improve ; https://create.roblox.com/docs/en-us/performance-optimization/design.md ; https://devforum.roblox.com/t/optimization-for-roblox-environments/3844846 |
| No contact shadows or shadow upgrade is announced; a 2026 feature request is still open. | https://devforum.roblox.com/t/higher-resolution-and-improved-shadows/4563863 |

## 3. How quality props get built

**Roblox-specific (official and community)**
- **Beyond the Dark:** whole station on a 16-stud grid. 90% of the architecture uses "a handful of swappable trim sheet sets". Keep surface treatments in one sheet so each mesh stays whole, which cuts draw calls. Name SurfaceAppearances with an `_SA` suffix. Use packages so one edit updates every copy. Docs give 1 stud = 28 cm. https://create.roblox.com/docs/resources/beyond-the-dark/building-architecture ; https://create.roblox.com/docs/physics/units
- **Duvall Drive:** use a unique 1:1 map when an asset needs heavy staining, wear or dirt. Keep trim maps clean, because grime on a trim map shows as an obvious repeat. Colour, roughness and metalness maps can often drop 1 or 2 sizes; their example used normal 1024, colour 512, roughness 256, no metalness. Note that this conflicts with the newer "same size as the colour map" rule in section 1. Delete the embedded TextureID that an import creates, or the same texture loads twice. https://create.roblox.com/docs/resources/the-mystery-of-duvall-drive/materialize-the-world
- **Environmental art curriculum:** trim sheets tile on one axis, tileable textures on both. Keep details generic. Props pivot where they mount: base for floor props, back for wall props. "Enough geometry to read the silhouette, and no more." https://create.roblox.com/docs/tutorials/curriculums/environmental-art/develop-polished-assets
- **Realism 101 (DevForum, Nov 2025):** bevel sharp edges, then inner edges, then corners. Use about 4 segments and a small width for realism, 1 segment for low triangle counts. Apply scale before bevelling. Merge by distance and recalculate normals before export. Bake high-poly detail to the low poly. https://devforum.roblox.com/t/realism-101-building-in-roblox-using-blender/4081400
- **Creator interviews (Roblox newsroom, Jul 2026):** Fluorlite called reworking a scene with 4K textures "one of the biggest upgrades". He builds assets in Blender and dresses scenes in Studio. https://about.roblox.com/newsroom/2026/07/roblox-studio-fidelity-creator-interviews-twin-atlas-fluorlite-maximillian-ecos
- **Lighting check (staff reply, older):** PBR looks different in Roblox than in Substance or Blender because the lighting and tonemapping differ. Judge props in-game; Ambient and OutdoorAmbient at 0 with both Environment scales at 1 is closest to reference PBR. https://devforum.roblox.com/t/blender-pbr-looks-different-than-in-studios/2061183
- **Material values (official):** worn metal is roughness 0.2-0.4 at metalness 1. Painted metal counts as a non-metal: roughness about 0.3, metalness 0. Keep metalness at 0 or 1 except for special cases. https://create.roblox.com/docs/art/modeling/material-reference.md

**Blender side (industry practice)**
- **Mid-poly workflow:** bevel with weighted normals carries silhouette edges on mid-poly props and suits big pieces with tiling textures. High-to-low baking still wins for small detail such as bolts, welds, embossed text and seams. https://polycount.com/discussion/238054/weighted-normals-mid-poly-workflow-clarification ; https://80.lv/articles/creating-assets-within-the-mid-poly-workflow-in-ue5/
- **FBX normals:** export Smoothing as "Normals Only" and apply the Weighted Normal modifier before export. Bug reports say modifier normals don't always reach the FBX. The exporter's own triangulate option has corrupted custom normals; triangulate with a modifier first. https://projects.blender.org/blender/blender-addons/issues/64743 ; https://developer.blender.org/T100334
- **[UNCONFIRMED] Roblox and custom normals:** no official doc says Roblox imports weighted or custom normals as authored, and community reports disagree. Test one prop in the importer preview before committing. https://devforum.roblox.com/t/layered-clothing-is-messing-up-custom-vertex-normals-in-a-skinned-ugc-mesh/3035624
- **Texel density norms:** about 512 px/m for third-person or environment art, about 1024 px/m for first-person hero props, and 256-512 px/m on mobile. These are industry conventions, not Roblox rules. https://polycount.com/discussion/comment/2755333 ; https://www.strayspark.studio/blog/texture-resolution-guide-games-512-1k-2k-4k
- **Blender FBX settings per the Roblox docs:** Unit System None. Apply Scalings set to "FBX Unit Scale", or Transform Scale 0.01. Forward Z, Up Y. In the Studio importer: World Forward Front, World Up Top, Scale Unit Stud. Glb needs no scale fix. https://create.roblox.com/docs/art/blender ; https://create.roblox.com/docs/art/modeling/export-requirements

**Common mistakes that make Roblox props look cheap**
- Sharp edges with no bevel, so no highlight catches.
- Low or uneven texel density from shared atlases. Props look blurrier than the walls around them.
- Flat roughness, which reads as plastic.
- Lighting or heavy AO painted into the albedo.
- DirectX normal maps (green channel inverted). Weak normal maps.
- Mirrored UVs under normal maps. Our Hale v5 seam came from this.
- No darkening where a prop meets the floor, and props that float or sink into it.
- Duplicate uploads of the same mesh or texture, which break batching and double memory.
- Embedded FBX textures loading alongside the SurfaceAppearance.
- Precise RenderFidelity and PreciseConvexDecomposition collision everywhere.
- Metal maps with EnvironmentSpecularScale at 0, so they do nothing.

## 4. CC0 sources

| Source | Licence | Sizes and formats | Notes |
|---|---|---|---|
| Poly Haven | CC0 (textures, HDRIs, models). No attribution needed; resale allowed. The ToS bans scraping without permission. | 1K-8K (4K default). EXR/JPG/PNG. Maps include Normal GL and DX plus a packed AO/Rough/Metal. Example: wood_table_worn full ZIP 73.82 MB. | API terms conflict: one page says commercial use needs a licence, another says it is free [UNCONFIRMED]. Download by hand. https://polyhaven.com/license ; https://polyhaven.com/our-api ; https://polyhaven.com/corporate |
| ambientCG | CC0 1.0. No restrictions listed. Raw files may ship inside a game. | 1K-8K JPG/PNG ZIPs. Example Metal032: 1K JPG 3 MB, 2K 12 MB, 4K 70 MB, 8K 409 MB. Pages mark each asset as scanned or procedural. | [UNCONFIRMED] Whether every set includes NormalGL. https://docs.ambientcg.com/license/ ; https://ambientcg.com/view?id=Metal032 |
| ShareTextures | "Custom CC0" with conditions: valid only if downloaded from their site; no redistribution as-is; no automated downloads or add-on embedding. | Up to 4K. | Fine inside a game; never script its downloads. https://www.sharetextures.com/p/license |
| cgbookcase, 3dtextures.me | Described as CC0 by third parties. | 1K-8K. | [UNCONFIRMED] Their own licence pages did not load. https://www.blendernation.com/2018/09/14/250-free-cc0-high-quality-pbr-textures-from-cgbookcase-com/ |
| Smithsonian Open Access | CC0 only on items marked CC0. | OBJ and glTF scans. | Possible source of period tools and instruments, but the scans are dense and need retopology. https://www.si.edu/openaccess |
| Not CC0 | FreePBR is non-commercial. Fab/Megascans uses the Fab Standard License: "any engine" per Epic's launch post, while legacy Bridge downloads are Unreal-only. | | [UNCONFIRMED] Roblox use of Fab assets. https://www.unrealengine.com/en-US/blog/fab-epics-new-unified-content-marketplace-launches-today |

Roblox developers commonly use ambientCG and Poly Haven, usually the 2K JPG packs, as MaterialVariants. Source: https://devforum.roblox.com/t/where-to-find-your-materials-for-free/2866442 (Mar 2024).

Our project rule says "textures come from Blender only". To keep it, use CC0 scans only as input layers inside the Blender bake, never as raw uploads.

## 5. Official guides worth reading

- Beyond the Dark: https://create.roblox.com/docs/resources/beyond-the-dark (Building architecture: .../building-architecture). The page warns that some of its workflows are dated.
- The Mystery of Duvall Drive, "Materialize the world": https://create.roblox.com/docs/resources/the-mystery-of-duvall-drive/materialize-the-world
- Environmental art curriculum. Develop polished assets: https://create.roblox.com/docs/tutorials/curriculums/environmental-art/develop-polished-assets. Optimize your experience: https://create.roblox.com/docs/tutorials/curriculums/environmental-art/optimize-your-experience
- Art docs: Blender (https://create.roblox.com/docs/art/blender), Export requirements, Mesh specifications, Texture specifications, PBR textures (https://create.roblox.com/docs/art/modeling/surface-appearance), Material reference.
- Performance docs: https://create.roblox.com/docs/performance-optimization/improve ; https://create.roblox.com/docs/projects/performance-optimization/memory

## 6. Recommended pipeline for BlackWater

These are my recommendations built from the facts above, not Roblox rules. Scale assumes Roblox's 1 stud = 28 cm. If our avatar scale differs, keep the px/stud targets and re-check real-world sizes against a reference character.

**Texel density (px per stud)**

| Class | Examples | Target | ~px/m |
|---|---|---|---|
| Hero / inspected | Valves, gauges, tapes, lore papers, control panels, door hardware | 256 | ~915 |
| Standard | Desks, cabinets, pumps, pipe runs at eye level, shelves | 128 (matches base materials) | ~457 |
| Background | Ceiling plant, large tank shells, yard pieces | 64, via trim sheet or MaterialVariant | ~229 |

Check density per prop in Blender: UV area times texture pixels, divided by surface area. Keep neighbouring props within a 2x density band.

**Texture size per prop**
- Always unique per prop, all maps the same size. Leave out the metalness map on fully non-metal props.
- **Small (largest side 1.5 studs or less):** 512. Hero small props: 1024.
- **Medium (1.5 to 5 studs):** 1024. Hero medium props: 2048.
- **Large (5 to 12 studs):** 2048 unique. Alternatively, a shared trim sheet plus a 1024 unique "dressing" mesh for grime and labels.
- **Architecture and very large pieces:** trim sheets at 2048-4096, and MaterialVariants with StudsPerTile set for 128 px/stud (1024 map at 8 studs per tile, 2048 at 16).
- Keep atlases only for prop groups that always appear together, such as one control desk and its fittings.
- Upload at the target size. 4K is worth it only on hero pieces seen up close; low-memory Android never gets it.
- Watch GraphicsTexture per floor on a phone. [UNCONFIRMED budget] Aim for about 150-250 MB at steady state, by analogy with the 155 MB Modern City figure.

**Triangle budgets per mesh** (my targets; the Roblox hard cap is 20k)
- Small props: 200-1,500.
- Medium props: 1,500-6,000.
- Large machinery and hero set pieces: 6,000-15,000. Split anything above about 15k.
- Whole floor in view: under 500k triangles and about 500 draw calls for phones (Roblox's own example: 1,000 draw calls and 1M triangles).
- Copy identical props in Studio from one mesh asset ID so they batch.

**Modelling and baking (Blender 5.2 scripts)**
- Model at real dimensions and apply scale.
- Bevel silhouette edges with 2 segments (3 on large rounded castings) and Harden Normals on. Width: 0.01-0.02 studs on small props, 0.02-0.04 medium, 0.04-0.08 large (about 3-20 mm).
- Add Weighted Normal (Face Area, Keep Sharp), then a Triangulate modifier, and apply the whole stack before baking and export.
- Bake bolts, welds, seams and stamped text from a high-poly copy (Selected to Active with a cage) into an OpenGL tangent-space normal map.
- Give normal-mapped props no mirrored UV shells.
- Bake AO, a curvature or edge mask (edge-angle attribute or Bevel-node difference) and a bottom-up gradient. Build wear from them:
  - Edge wear shows primer or bare steel: metalness 1 and roughness about 0.3 on bare steel only.
  - Grime collects in cavities and low areas, adding roughness.
  - Roughness noise of ±0.1-0.2 over the base value.
  - AO multiplied into the albedo at 20-30% at most.
  - A dark band in the bottom few cm of the albedo, as a fake contact shadow.
- UV padding: 4 px at 512, 8 px at 1024, 16 px at 2048 (Adjacent Faces margin).
- Keep albedo between about 30 and 240 sRGB.

**FBX export**
- Settings: Apply Modifiers on, Smoothing "Normals Only", Tangent Space on, one material and one UV map per mesh, no embedded textures (we upload maps separately, which also avoids duplicate TextureIDs).
- Keep the current kit convention (imports at 100x, pre-turned 180 degrees about Y) so existing scripts still work. The documented alternative is FBX Unit Scale with Forward Z / Up Y and Scale Unit Stud in the importer. Test it on one prop before switching.

**Studio settings per prop**
- RenderFidelity Automatic. Indoor views rarely reach 250 studs, and Performance mode has a UV-distortion bug.
- CollisionFidelity Box for small and medium props, Hull for convex shapes the crew walks against, invisible Box parts for large complex props. Use Tunable only where gameplay needs it.
- Décor: CanCollide, CanTouch and CanQuery false. **Keep CanQuery true** on anything that should block Marty's line-of-sight raycasts (MartyDirector, MartyPeek) or be hit by interaction raycasts. Turning it off changes gameplay.
- CastShadow on for props over about 1 stud near practical lights. Off for shelf clutter and small or high-mounted items.
- AlphaMode Overlay with a fully opaque colour map. Transparency only for grates and wire mesh, with `MeshPart.Transparency` at 0. DoubleSided off.
- Confirm that RuntimeLighting keeps EnvironmentSpecularScale above 0, or metal maps do nothing.

## 7. To verify in Studio before committing
- Whether the importer keeps weighted and custom normals as authored. Compare one bevelled prop with and without the Weighted Normal modifier.
- That a 2048 colour map shows above 1K close up in a Play test with Texture Streaming on, and how it looks on a phone (low-mip reports).
- GraphicsTexture before and after converting one room (for example Room 1) from atlas to unique maps.
- Whether an old atlas uploaded at 2048 already streams at full 2048. The 4K post says images uploaded above 1K were transcoded again.
