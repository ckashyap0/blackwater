# R53 lure kit v2 (density): lead review

**Verdict: accept v2 as the final local candidate.** It meets both density goals and fixes the lens problem from v1. Don't build a v3 for density. Before upload, the handoff needs a few notes, mainly because the current upload tool would skip the lens.

I read the handoff, builder, logs, both manifests, fit probe, upload tools and git lamp script. I viewed the v2 state renders except the 28-stud on/off pair, plus the colour map and v1's lit close-up. I ran nothing and had no Studio access.

## Against the assignment

| Asked for | Result |
|---|---|
| Better packing towards 256 px/stud, one 1024 set | **Met against the revised goal** of 230 median and 128 minimum. 256 itself was not reached |
| Lamp median / minimum | **237.0 / 204.7**, from 202.8 / 126.5 |
| Switch median / minimum | **230.3 / 185.6**, from 200.8 / 111.6 |
| Lens separate, with no baked maps | **Met** |
| Narrow guard rings, hidden switch joint removed | **Met** in the builder |
| Rounder cable fitting on the lamp | **Met**, and visible in the close view |
| Sizes, pivots and part names kept | **Met.** Manifests match for three parts, and the lens log matches v1 |
| Triangle limits | **Met.** Lamp 2,388 with lens, switch 1,488, all seven fixtures 14,016 |
| Lit and dead distinct at 28 studs in near darkness | **Met in Blender** |
| V1 preserved | **Met.** Its output folder and source copy remain |

**Reported by Codex, not rerun:** both Blender reimports, the closed-lens check, 0.03° normal deviation and FBX file sizes. The saved logs support all but the file sizes, which I didn't check.

## Verified findings

1. **The current upload tool would miss the lens.**
   - `manifest.json` lists three meshes and leaves out the lens.
   - `kit_upload.py:59-65` uploads only `F3_Lure.fbx` and the maps unless extra files are named.
   - Don't simply add the lens to `meshes`. `gen_kit.py:60-134` gives every listed mesh a `SurfaceAppearance`, which the lens must not have.

2. **The density gain partly reflects a changed class.** V1 was graded as `hand` (target 256), and v2 as `machine` (target 128). I asked for that change. The pixel gains are still real: about 17% on the lamp and 15% on the switch.

3. **Some hidden lamp faces still use texture space.** I estimate 9-10% of the map goes to:
   - the inner cap discs behind the gaskets (`f3_lure_lamp.py:20-22`)
   - the gasket centres behind the lens
   - the backplate area under its seal (`:12-13`)

   Removing them might lift the medians to about 250 and 244. Players would be unlikely to notice, so it isn't worth another bake.

4. **The switch reads well, but its position will be wrong without script work.** The orange lever is clear at 8 studs. The current game does not animate it, so it would stay in one position whatever the lamp does.

5. **Light blocking is still a risk.** The existing light will sit inside a closed lens and a cage. The handoff says to check shadows in Play, but gives no starting setting.

## Handoff corrections

Notes only, no rebuild. Make these in `R53_work_lure_lamp.md`:

- **Lens upload:** pass `F3LureLamp_Lens.fbx` as an extra file, and build it separately from the textured parts. Record its size (0.573 × 0.880 × 0.573 studs) and pivot offset (0, 0, 0.4167).
- **Lens shadows:** suggest `CastShadow` off on the lens as the first setting to test. Judge the cage's shadows in Play.
- **Density:** state the class change from `hand` to `machine`.
- **V1 source:** the archived "Builder" link opens the v2 file. Point it to `r53_lure_v1/build.py`.
- **Duplicate page:** reduce `R53_work_lure_density.md` to a link, since it repeats the main handoff.

## Limitations

- **Fit is unconfirmed.** Mounts, label plates, conduits and light positions have not been measured.
- **Label space is tight:** 0.683 × 0.282 studs with the lever up, before margins.
- **Lit colour is not proven.** The preview glow is strong enough to turn the lens nearly white. The game's Neon may look more amber.
- **Near-dark views show contrast only.** They don't predict fog, exposure or the blackout.
- **Files exist only on this PC.** Keep both output folders until the upload is accepted.

## Dependencies

- **Swap:** Studio measurements, owner approval, then upload.
- **Dosing switch position:** Dosing Part 2, owned by Claude.
- **Lever movement:** a separate Claude script task.
- **Final look:** a Play session covering lit, dead and blackout.

## Next Codex assignment: finish the queued lamp work, then the hat rail

This is the existing queue from `R53_lamp_warning_revision_review.md`, not a new job. Skip any part already delivered.

1. **Lure notes:** make the corrections above. No bake or render.
2. **`breathe` correction (part A):** add the 1-second ease, then test a power cut and both reduced settings frame by frame.
3. **Far-lamp beat (part B):** draft the separate optional patch.
4. **Hat rail kit (part C):** reuse the existing hard hat, and build one hook and one rail. Apply two lessons from this kit:
   - Settle how the wet hat changes colour before baking.
   - List any untextured or separately exported part in the handoff, with its upload step.

**Done when:**
- the lure handoff has all five corrections
- parts A to C meet the "Done when" list in that review

**Limits:** no Studio writes, uploads, commits or production script edits.

**If Game is open in Edit and free, first:** take the pipe snapshot, then run the lure fit probe. Report these against v2:
- each label plate's size against the clear area
- each light's parent, range and shadow setting
- each lamp part's centre
- each conduit's entry point

If a plate doesn't fit, propose the smallest change and don't rebuild yet.

## Owner decisions

**None are needed for the local work.** Chinmay decides later:

1. **Look and swap:** approve the v2 lamp and switch, their upload and the swap, once fit is measured.
2. **Lever movement:** I recommend adding it with the swap or soon after. Until then, a fixed lever will be wrong in one of the two lamp states.
