# HallRack | 21 December 2026

Game 96605018559143, Edit lighting. Camera height −287.5, five studs above the hall slab. [Across the rack](R53_hallrack/Final.jpg) shows why the grey and blue runs read differently from the red. See [preflight](R53_hallrack_preflight.md) for sockets and alignment. No runtime sign-off.

| Evidence | Verdict | Player-visible result |
|---|---|---|
| [Grey](R53_hallrack/Grey.jpg) | Material fix | Broad pale stretches with nearly uniform highlights across both run and bend. No open joint. Check the failed normal map before changing geometry. |
| [Blue](R53_hallrack/Blue.jpg) | Keep | Dark teal, low contrast, but distinct from grey with a continuous bend highlight. Recheck contrast in Play. |
| [Red](R53_hallrack/Red.jpg) | Keep | Weathering survives from the run through the bend. No broken silhouette. |
| [Collars from below](R53_hallrack/Rim.jpg) and [elevated close-up](R53_hallrack/Lip.jpg) | Keep | Narrow dark rings at player distance. Close-up shows rust on the lip and contact with the ceiling. |

The straight runs and elbows already share Metal variants at six studs per tile. ContentProvider reported Failure twice for normal map 125483026191785 on BW5_P_PaintGrey. Its colour, roughness and metalness fetched successfully, as did all four channels for blue, red and collar steel. Five other wear variants reference that same normal. This is evidence from one Edit session. It does not establish a permanent asset problem or explain every flat highlight.

The rack has 35 grey parts (14 elbows, 21 runs). Across BlackwaterAuthoring.Level3, 261 parts use that exact variant with Transparency below 1 and no SurfaceAppearance. This count includes the rack and does not represent simultaneous visibility.

**Cost delta** is zero triangles, textures and instances. Retain geometry, colliders and 95 flanges. No replacement kit warranted. Verify the normal in a fresh session and check the source asset and access before proposing a repair. Compare the same player view once the normal loads. Avoid a global variant change without reviewing other floors.
