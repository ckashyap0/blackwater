# Landing hat rail v3 | 22 December

**Fit unconfirmed.** No Studio session. This is the final local art pass. Claude checks with Ryan before any swap. No upload, live change or production script edit.

[Three poses](../art/hq/out/r53_hat_v3/pose_comparison.png) · [All five at 8 studs](../art/hq/out/r53_hat_v3/crew_8.png) · [18 studs](../art/hq/out/r53_hat_v3/crew_18.png) · [Close](../art/hq/out/r53_hat_v3/crew_detail.png)

The central comparison is v2. I chose the left alternative for its visible visor and varied the angle slightly across five slots. Slot 05 is wet. At 8 studs it looks darker with a brighter reflection. At 18 the difference is subtle under the simulated lights. V2 showed only the first three slots. Neither pass shows the hook swinging. Check the change in view at the opening beat, the swing, the landing light, the drip and the wet trail in Play. Timing remains unchanged.

## Placement

[Full table](../art/hq/out/r53_hat_v3/placements.json) · [Checks](../art/hq/out/r53_hat_v3/crew.log)

Centres in Roblox studs relative to the rail rear origin. Rotation is the nine row-major CFrame entries for each centred MeshPart. Internally consistent, import axes unconfirmed. Trial-fit one hat first and compare its size and direction in Studio with the full precision JSON before fitting the other four. Reprojection of the local mesh vertices from those values differed by less than 0.000001 stud. All five cleared the test wall, fixture and neighbouring hats. Lowering each by 0.002 m touched its hook in the local test.

| Slot | X, Y, Z | Rotation rows |
|---|---|---|
| 01 | 2.477984, -0.514340, -0.558644 | -0.025241, 0.998415, -0.050309 / 0.996239, 0.029295, 0.081546 / 0.082890, -0.048061, -0.995399 |
| 02 | 1.226222, -0.509603, -0.601130 | 0.125547, 0.982482, -0.137719 / 0.983907, -0.105516, 0.144199 / 0.127141, -0.153607, -0.979918 |
| 03 | -0.004971, -0.518455, -0.584747 | -0.030313, 0.992135, -0.121445 / 0.994831, 0.041727, 0.092578 / 0.096917, -0.118011, -0.988271 |
| 04 | -1.244262, -0.503015, -0.543470 | 0.071410, 0.997415, -0.008032 / 0.995191, -0.070704, 0.067797 / 0.067054, -0.012835, -0.997667 |
| 05 | -2.487296, -0.517508, -0.608911 | -0.050618, 0.979734, -0.193802 / 0.992693, 0.070639, 0.097828 / 0.109535, -0.187434, -0.976151 |

Plate 01 is on the viewer's left at local X +2.48, plate 05 at -2.48. Confirm Hook1 in Studio before fitting. Hook origins lie at local Y 0 and Z -0.13, pitch 1.24. The Pin mesh centre is 0.164167 studs from the wall. Preserve the existing HatRail pivot position and rotation for proximity and trail direction. Keep separate Hook1 through Hook5 with a child Pin on the wall normal. Put each tilted mesh inside its own upright Hat1 through Hat5 model with upright bounds so the drip uses vertical height. Leave PrimaryPart unset or use an upright invisible root. A tilted mesh as PrimaryPart can put the drip inside the hat. Preserve Wet1 through Wet5.

## Delivery and cost

[FBX](../art/hq/out/r53_hat_v3/F3_HatRail.fbx) · [Atlas](../art/hq/out/r53_hat_v3/manifest.json) · [Reimport](../art/hq/out/r53_hat_v3/verify.log) · [Wet roughness](../art/hq/out/r53_hat_v3/HatWet_Rough.png)

After approval, upload the v3 rail, hook and Pin together with their four 1024 x 512 maps. The rectangular atlas doubles UV V and retains the lower half pixel for pixel. No rebake. Use height_px 512 alongside output_px 1024. A local copy of verify.py adjusted for rectangular dimensions and pixel area passed reimport, preserving visible densities of 175.6/157.9 and 460.9/347.2 median/minimum. No separate bare mesh. Upload the 512 x 512 wet roughness as an extra texture only. It follows the reused hat UVs with streaks and a wetter visor.

Reuse the Room 2 HardHat with RenderFidelity Automatic. Mesh ID **read from Studio**. The local Room 2 FBX has 6,884 triangles. Verify the uploaded revision and colour in Studio before approval. R51 upmap IDs are colour 87023804178301, metal 103824291613173, normal 88225514512240 and roughness 89019219194264.

| Players | Visible hats | Visible triangles before wet patches |
|---|---|---|
| 1 | 2 | 20,832 |
| 2 | 3 | 27,716 |
| 3 | 4 | 34,600 |
| 4+ | 5 | 41,484 |

Slot 05 mixes a wet finish with cooler lighting. The render alone cannot isolate wetness.

## Wet state

[Draft](R53_hat_wet.patch) · [Harness](R53_hat_wet_test.lua). The [Roblox SurfaceAppearance reference](https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance#Color) exposes Color independently of the restricted map setters. No second colour map. Prepare a SurfaceAppearance named F3HatWet in ReplicatedStorage with the original colour, metal and normal plus new roughness. Put the wet roughness content URI in its WetRoughnessUri attribute for async preload at beat start. Preload is best effort. The client clones the template once per affected mesh, tints it RGB 166/166/166 and restores the dry appearance on cleanup. Compare tint with Blender's 0.38 linear multiplier in Play. Plain parts retain the original fallback.

If the wet template is missing or cannot clone, the baked surface itself is tinted and restored. The beat logs that condition once. A failed preload status now logs the asset and status. It may still pop on the first swap. Check in Play.

Applied in scratch at 45caa13. All nine mock sequences passed, including dry detachment, tint, restoration, a failed preload callback and a swing interrupted through the real F3Anomalies guard, finish and abort functions. The mock skips the drip and footprint trail, simulates camera visibility, transforms and elapsed time, and does not run the full scheduler, real loading or streaming. See [rebuild and verification](R53_work_hat_close.md). Install only after live comparison and approval.

## Archived v2

# Landing hat rail | 22 December

**Fit unconfirmed.** Both Studio bridges were empty. Local preview only. Claude checks with Ryan before an anomalies swap. No uploads, production edits or changes to the Room 2 files.

[Builder](../art/hq/kits/f3_hat_rail.py) · [FBX](../art/hq/out/r53_hat_v2/F3_HatRail.fbx) · [Manifest](../art/hq/out/r53_hat_v2/manifest.json) · [Saved reimport](../art/hq/out/r53_hat_v2/verify.log) · [Pose and render log](../art/hq/out/r53_hat_v2/build.log)

| Slot 03 | Close | 8 studs | 18 studs |
|---|---|---|---|
| dry | [View](../art/hq/out/r53_hat_v2/previews/dry_0.png) | [View](../art/hq/out/r53_hat_v2/previews/dry_8.png) | [View](../art/hq/out/r53_hat_v2/previews/dry_18.png) |
| wet | [View](../art/hq/out/r53_hat_v2/previews/wet_0.png) | [View](../art/hq/out/r53_hat_v2/previews/wet_8.png) | [View](../art/hq/out/r53_hat_v2/previews/wet_18.png) |
| empty | [View](../art/hq/out/r53_hat_v2/previews/empty_0.png) | [View](../art/hq/out/r53_hat_v2/previews/empty_8.png) | [View](../art/hq/out/r53_hat_v2/previews/empty_18.png) |

The third hat is visibly darker at 8 studs with two small highlights. At 18 the tonal difference remains but the highlights are hard to read. No added glow. Check all five positions under the landing work light, particularly slot 05. The middle still shows the empty hook at rest. Drips, footprints, wet floor patches and swinging are game effects outside these renders.

## Geometry and mounting

- Reused HardHat from Downloads/BlackWaterModels/BW2/room2_b/F2_Room2_Clearwell_B.fbx and its four maps in previews. The new FBX contains only the rail, hook and separate pin. All three have the same 1024 atlas. After approval, import those three with the four maps together. No extra bare mesh. Reuse the existing hat asset and Wet1 through Wet5 parts.
- Rail 2,044 triangles, hook 804, Pin 200. One rail plus five hooks with pins is 7,064 triangles. Five existing hats at 6,884 each bring this to 41,484 before the wet floor parts. Check performance and visibility in Play. FBX 201,116 bytes. V1 failed hook density. V2 hook visible median/minimum 460.9/347.2, rail 175.6/157.9 pixels per stud. Fresh verify.py reimport passed with 0.03 degree FBX deviation.
- Use the existing 17_Anomalies/B/HatRail pivot for distance checks. Under that model keep five direct Hook1 through Hook5 models, each containing the hook and a separate Pin. Keep Hat1 through Hat5 and Wet1 through Wet5 as direct siblings. The part named Pin must have its local Z along the wall normal. No merging the five moving hooks into the rail.
- Roblox studs, facing local -Z. Rail size 6.20 x 0.687 x 0.147. Rear origin offset (0,-0.04333,0.07333). Place hook origins 1.24 apart on the line (x,0,-0.13) relative to the rear origin. Offsets to each hook origin from mesh centres are (0,0.12667,0.21196) for the hook and (0,0,0.03417) for Pin. Keep numbering consistent with the viewed plate order.
- The existing Room 2 hat is stored on its side. The preview rotates the visor down. The saved Blender transform is in build.log. Hat bounds in hanging orientation are 0.802 wide, 1.050 tall and 0.535 deep. Top 0.093 above pin line, back 0.23 from wall. Triangle intersection checks found no overlap at this pose and hook contact within a 0.002 m downward step. Validate against the actual hat asset, drip origin and wall.

## Wet-state proposal

The preview multiplies the original linear base colour by 0.38 and sets roughness to 0.13. Preserve normal and metal maps. Prepare a second SurfaceAppearance template using the darkened colour and low roughness. Those two additional wet maps remain to be made and would require approval before upload. No additional hat mesh.

In Hats.luau wetHat, swap the local hat appearance once per hat, retaining its dry appearance for the existing cleanup guard. Keep the current Color and Reflectance path for plain parts. Keep the Wet slot transparency, drop origin and hide logic. Do not attach the wet appearance to the floor patch. At payoff, skip the missing hat as today. Restore each original appearance and release its temporary copy on abort or reset. This needs a separately reviewed script change. No runtime wet state was installed or tested.
