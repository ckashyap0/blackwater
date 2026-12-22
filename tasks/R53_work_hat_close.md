# Landing rail | final offline wet check

[Wet state](R53_work_hat_rail.md#wet-state) lists the fallback and test limits. Scratch only. No game changes.

## Build from source

Use Blender 5.2 in background factory mode. Use an empty work directory with separate atlas and v3 subdirectories. BW_HAT_DIR points to the Room 2 source folder with F2_Room2_Clearwell_B.fbx and its HardHat maps. The default is Downloads/BlackWaterModels/BW2/room2_b under the user profile.

1. From repo root run python art/hq/assemble.py art/hq/kits/f3_hat_rail.py WORK/build.py. Run Blender with -b --factory-startup --python-exit-code 1 --python WORK/build.py -- WORK/atlas --norender.
2. Run the same Blender command with --python art/hq/kits/f3_hat_v3_crop.py -- WORK/atlas WORK/v3. The crop script runs directly. Each of four cropped maps passed pixel comparison.
3. Assemble f3_hat_v3_crew.py from kits as in step 1. Run the assembled file with the v3 directory as output and --norender for placements and wet roughness only. Omit --norender for crew previews. For the optional three-pose comparison assemble f3_hat_v3_poses.py and run against the same v3 folder. That optional script was assembled only this pass.

4. Run Blender with -b --factory-startup --python-exit-code 1 --python WORK/v3/verify_rect.py -- WORK/v3 --norender. Inspect the reimport log before relying on the result.

A fresh 5.2.3 build reproduced placements.json and HatWet_Rough.png byte for byte. No old output files were used as inputs. All five local seats, neighbour and wall checks passed. Fit one hat first in Studio after approval.

## Client check

Apply R53_hat_wet.patch to a scratch export of 45caa13. Run texlua tasks/R53_hat_wet_test.lua with the patched Hats.luau path. Keep sibling Utilities/F3Anomalies.luau available for its guard. Nine sequences passed. Selene clean. check_safety passed for 104 lobby and 264 game scripts. No live fit or in-game lighting assessment.

## Accepted files and local dependencies

The byte comparison covers only placements and wet roughness. The crop test compared the new maps to their own input. It did not establish equivalence of the rail FBX or four maps. After approval use **art/hq/out/r53_hat_v3** as the upload source. Keep the local kits, works_finish.py and modified framework/review.py with this working tree. Git alone cannot reproduce this build. Wet-map diagnostics use Studio logging.

SHA-256 of Room 2 inputs under Downloads/BlackWaterModels/BW2/room2_b and accepted v3 files under art/hq/out/r53_hat_v3, recorded 22 December.

| Group | File | SHA-256 |
|---|---|---|
| Room 2 | F2_Room2_Clearwell_B.fbx | 7fdea7d55406fe7c6f1436c3ace703c1de55bab88f190830fa225d178d838ffc |
| Room 2 | HardHat_Color.png | ad1b4e6e6af1f049a2bc65010563cea79a53623a2fcc5e5d249189d36b572efe |
| Room 2 | HardHat_Normal.png | f51364f1a4ab331aa2ac6ca671881f065ebba53365455e5b44322a337527e530 |
| Room 2 | HardHat_Metal.png | d1f53768e506b42f31f158a7d69e263dcbf6907f5291b35e267395237b5e1f24 |
| Room 2 | HardHat_Rough.png | 461a8913efc85439fe1ad1b4e6aa1304a7243cd9e0e809cb6c09728d11db2e0f |
| v3 | F3_HatRail.fbx | 3aa5557a5806df2a1fda44755d2465e1a07c80c03b2d7613c4b8a61c83576ace |
| v3 | placements.json | 40b2069bbb5773088ffa8f1a15749881e2bffb6c7b6502947bbc20b9959fd8e4 |
| v3 | manifest.json | 3f7c6a11e872fad1cb3637042bcef05c762240a89af9506419c01398278f1fcd |
| v3 | HatWet_Rough.png | 39f738ad5621779fe82bd95e2d4e496ec81d1b9a50e15fb771b4d996790c7eef |
| v3 | F3_HatRail_Color.png | f8d248e6b28f4db6f455540cb0000a63b61ad95fe5dadf140323dbdf599fc352 |
| v3 | F3_HatRail_Normal.png | e62b3902082599f11b109ab0db06495347b9ed2a85034b9084cbc31c6c6fa1a4 |
| v3 | F3_HatRail_Metal.png | 60f098385d9f6ddb26e93875095e912542c5f0dd749512f301918983195e3421 |
| v3 | F3_HatRail_Rough.png | 1db12acdbfab96521a74a4a627cc84950f9a52dac5bd7e27cfe3aab81817783b |
