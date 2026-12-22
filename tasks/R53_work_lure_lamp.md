# Floor 3 lure kit

## V2 | 22 Dec | Fit unconfirmed

No Game session on either Studio bridge. The sizing below is provisional. No placement, upload, animation or game edits.

[Builder](../art/hq/kits/f3_lure_lamp.py) · [Housing and switch](../art/hq/out/r53_lure_v2/F3_Lure.fbx) · [Bare lens](../art/hq/out/r53_lure_v2/F3LureLamp_Lens.fbx) · [Atlas manifest](../art/hq/out/r53_lure_v2/manifest.json) · [Reimport](../art/hq/out/r53_lure_v2/verify.log) · [Lens and pivot checks](../art/hq/out/r53_lure_v2/verify_lens.log) · [Density](../art/hq/out/r53_lure_v2/F3_Lure_report.txt)

| State | Close | 8 studs | 28 studs | Extra |
|---|---|---|---|---|
| lit | [View](../art/hq/out/r53_lure_v2/previews/lit_0.png) | [View](../art/hq/out/r53_lure_v2/previews/lit_8.png) | [View](../art/hq/out/r53_lure_v2/previews/lit_28.png) | [Near dark at 28](../art/hq/out/r53_lure_v2/previews/lit_dark.png) |
| dead | [View](../art/hq/out/r53_lure_v2/previews/dead_0.png) | [View](../art/hq/out/r53_lure_v2/previews/dead_8.png) | [View](../art/hq/out/r53_lure_v2/previews/dead_28.png) | [Near dark at 28](../art/hq/out/r53_lure_v2/previews/dead_dark.png) |
| on | [View](../art/hq/out/r53_lure_v2/previews/on_0.png) | [View](../art/hq/out/r53_lure_v2/previews/on_8.png) | [View](../art/hq/out/r53_lure_v2/previews/on_28.png) | [Straight up position](../art/hq/out/r53_lure_v2/previews/on_front.png) |
| off | [View](../art/hq/out/r53_lure_v2/previews/off_0.png) | [View](../art/hq/out/r53_lure_v2/previews/off_8.png) | [View](../art/hq/out/r53_lure_v2/previews/off_28.png) | - |

The lit lens reads as a warm point at 28 studs in near darkness. The dead fixture disappears. These are Blender approximations with preview emission and the game fallback colours. Check actual contrast and shadows in Play.

### Geometry and texture checks

| Prop | V1 visible median / min | V2 visible median / min | V2 triangles |
|---|---|---|---|
| Lamp | 202.8 / 126.5 | 237.0 / 204.7 | 2,100 housing + 288 lens |
| Switch | 200.8 / 111.6 | 230.3 / 185.6 | 1,488 including lever |

Pixels per stud exclude deliberately reduced faces and the map-free v2 lens. Both machine props clear the 230 median and 128 minimum goals. Replaced solid lip discs with narrow rings, culled hidden joint faces, rounded the gland to 20 sides and repacked one 1024 set. Four lamps and three switches total 14,016 triangles. Two FBXs total 253,400 bytes. Both reimports passed. The standalone lens is closed with no baked material or UVs. All four sizes and pivot offsets match v1 below. The atlas contact sheet shows only textured parts. Use the state views for the assembled lamp.

V1 used the hand class (256 target). V2 uses machine (128 target). The measured gains in pixels per stud are independent of that classification.

### Installation checks for Claude

- After approval, explicitly include F3LureLamp_Lens.fbx as an extra upload and assemble it separately. The standard manifest skips it. Keep it out of the textured mesh list. Size 0.573 x 0.880 x 0.573 studs, pivot offset (0, 0, 0.4167). Test CastShadow off on the lens first. Judge cage shadows in Play.

- Install the separate lens already dead (Glass, RGB 70/64/54, light disabled). SetLure skips unchanged states and only DosingLure1 starts on. Preserve the existing Ref, Lit, LitColor and child light on the lens. Keep its world centre fixed because the film measures distance to it. No SurfaceAppearance on the lens. Lit uses Neon with LitColor or RGB 255/206/140.
- Roblox local X +38 degrees is up/on and -38 is down/off. Blender signs are opposite. Travel unchanged. The current game does not animate this lever. Claude owns live switches and any future animation.
- Raised lever to bottom of upper screws leaves 0.683 wide by 0.282 high in studs on the flat cover before margins. Allow extra clearance for perspective, especially from below. Measure the real label, mount and conduit before fitting.

## Archived V1 measurements and previews

**Fit unconfirmed.** No Studio session on either bridge. Local candidates only. Claude retains the live switches. Check actual mounts, plate clearance, light location and moving parts before any swap. No edits to the game.

[Archived builder](../art/hq/out/r53_lure_v1/build.py) · [FBX](../art/hq/out/r53_lure_v1/F3_Lure.fbx) · [Manifest](../art/hq/out/r53_lure_v1/manifest.json) · [Reimport](../art/hq/out/r53_lure_v1/verify.log) · [Density](../art/hq/out/r53_lure_v1/F3_Lure_report.txt)

| State | Close | 8 studs | 28 studs |
|---|---|---|---|
| lit | [View](../art/hq/out/r53_lure_v1/previews/lit_0.png) | [View](../art/hq/out/r53_lure_v1/previews/lit_8.png) | [View](../art/hq/out/r53_lure_v1/previews/lit_28.png) |
| dead | [View](../art/hq/out/r53_lure_v1/previews/dead_0.png) | [View](../art/hq/out/r53_lure_v1/previews/dead_8.png) | [View](../art/hq/out/r53_lure_v1/previews/dead_28.png) |
| on | [View](../art/hq/out/r53_lure_v1/previews/on_0.png) | [View](../art/hq/out/r53_lure_v1/previews/on_8.png) | [View](../art/hq/out/r53_lure_v1/previews/on_28.png) |
| off | [View](../art/hq/out/r53_lure_v1/previews/off_0.png) | [View](../art/hq/out/r53_lure_v1/previews/off_8.png) | [View](../art/hq/out/r53_lure_v1/previews/off_28.png) |

At 28 studs and 70 degrees vertical, the warm diffuser is distinct from the pale grey dead lens under identical test lights. The lever position reads at 8. Do not rely on the small I/O marks at range. These Blender renders use a preview-only emissive material. Check actual contrast in Game, including blackout.

## Mounts and cost

- Lamp 0.91 × 1.598 × 0.797 studs, 2,156 triangles. Stepped cast housing, two welded hoops, seven rods and a separate lens. Rear plane pivot offsets from mesh centres in Roblox studs are (0, -0.079167, 0.398333) for the housing and (0, 0, 0.416667) for the lens.
- Switch 0.743 × 1.39 × 0.83 studs in neutral, 1,496 triangles. Upper face reserved for the existing plate. Body offset (0, -0.131667, 0.246667), neutral lever offset to wall origin (0, 0.143333, 0.6225). Rotate about the horizontal hinge at (0, -0.143333, -0.39) relative to the wall origin, or (0, 0, 0.2325) relative to the neutral lever centre. Previews use 38 degrees each side. Both fixtures face local -Z.
- Four meshes, one 1024 set using works_finish, 4,488,948 PNG bytes and 245,004 FBX bytes. Four lamps and three switches would total 13,112 triangles. Blender 5.2.3 fresh verify.py reimport passed at 0.03 degrees normal deviation on both.
- **Quality gap.** Visible median/minimum pixels per stud are 202.8/126.5 for the lamp and 200.8/111.6 for the switch. Both fall below the 256 hand-prop target. Improve packing before final approval. Check the face behind the raised handle against the real label and connect the gland to the actual conduit.
