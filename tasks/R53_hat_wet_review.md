# Hat rail v3 and wet state: lead review

**Verdict: accept the v3 art as the local candidate and stop art work on the rail. The wet patch needs one short correction before Claude integrates it.** The remaining questions about the hats need Studio.

I read the handoff, patch, test, v3 scripts, logs, manifest, placement table and current `Hats.luau`. I viewed all four renders, the colour atlas and the wet roughness map. I ran nothing and had no Studio access.

## Against the assignment

| Asked for | Result |
|---|---|
| A. Compare poses, vary the angles, show five hats at 8 and 18 studs | **Met** |
| B. Crop the atlas to 1024 × 512, keep density, reimport | **Met per the saved logs.** Visible density matches v2 |
| C. One wet roughness map, 512 at most | **Met.** Streaks, with a wetter visor |
| C. Swap once, restore the dry look, keep the plain-part path | **Met in code** |
| C. Load the wet map before first use | **Partial** (finding 2) |
| D. Placement table and upright `HatN` models | **Mostly met.** Needs an axis check and a `PrimaryPart` rule (findings 3 and 4) |
| Mock tests for each phase and abort | **Present.** Coverage gaps are in finding 5 |
| Handoff corrections | **Met** |
| No production changes | **Met at session start.** The git status shows no changes under `places/` |

**Reported by Codex, not rerun:** scratch apply at 45caa13, Selene, the safety check (104 lobby and 264 game scripts), and seven mock sequences.

**My checks, by reading and hand calculation:**
- The patch context and line counts match the current git `Hats.luau`.
- The 166/166/166 tint matches Blender's 0.38 linear darkening.
- Cleanup destroys each wet copy and puts the dry one back. A hat already gone at payoff stays gone.

## Verified findings

1. **If the wet template is missing, a new hat won't look wet.** The fallback changes the part's `Color` and `Reflectance`, which I expect the baked maps to hide. Nothing is logged.
   - **Fix:** when the hat has a `SurfaceAppearance` but there is no template, save and tint that appearance's own `Color`. The existing cleanup already restores saved properties.
   - Log the missing template once.

2. **The preload warning won't catch a failed map.** `PreloadAsync` reports failed assets through its callback and doesn't raise an error. The `pcall` therefore misses a bad or unapproved ID.
   - **Fix:** use the callback status and log anything other than success.
   - Preloading the raw image may not prevent a visible pop on the first swap. Check that in Play.

3. **The 0.000001 stud placement check doesn't prove the Roblox axes.** `crew.py:167-170` uses the same axis conversion on both sides of the comparison. It proves the arithmetic, not how the uploaded mesh is oriented.
   - Before placing all five, fit one hat in Studio and compare its size and direction with the table.

4. **The upright model needs an explicit rule.** Leave `PrimaryPart` unset on each `HatN`, or use an upright invisible root. If the tilted mesh is the `PrimaryPart`, `GetBoundingBox` follows its axes and the drip starts inside the hat.
   - With upright bounds, I estimate the drip starts 0.07-0.11 studs below the visor, including the script's own 0.05. That is acceptable.

5. **The mock test skips several visible parts.**
   - It doesn't run the drip, footprint trail or hook swing.
   - It calls cleanup directly, not through the `F3Anomalies` guard.
   - It doesn't check the tint, or that the dry appearance is detached while the wet one is on.

6. **v3 can't be rebuilt from git.** `art/hq/.gitignore` excludes `out/`, FBX and PNG files. The v3 pose, crop and placement scripts exist only in `out/r53_hat_v3`, and they depend on v2's `build.py`. The builder in `kits/` still produces the v2 pose and square atlas.

## Visual quality and cost

- **Close up, v3 is better.** The visor, brim and pins now show, and the slots look less copied. All five hats still turn the same way.
- **At 8 studs they still read mostly as pale ovals.** More pose work is unlikely to pay off. Judge them in the real landing light.
- **The wet comparison isn't conclusive.** Slot 05 also sits under the cooler light, and there is no dry slot 05 render to compare. At 18 studs the difference is slight.
- **Texture memory for the rail kit is half of v2's.** The wet state adds one 512 map.
- **Triangles are unchanged:** 20,832 solo and 41,484 with four or more players, before the wet floor parts.

## Handoff corrections

- Describe the placement check as "internally consistent, import axes unconfirmed".
- Add the `PrimaryPart` rule and the one-hat trial fit.
- List what the mock test leaves out.
- Say that the slot 05 render mixes wetness with a lighting difference.
- Point `R53_work_hat_wet.md` to the **Wet state** section. It currently links only to the whole hat rail page.

## Limitations

- Wall fit, uploaded hat version and colour, `Hook1` side, streaming and the wet look in game light are all unmeasured.
- The `PreloadAsync` and `GetBoundingBox` points come from my knowledge of Roblox. I didn't look them up in this session.
- `art/hq/framework/review.py` is also modified in the working tree. I can't tell which job changed it.

## Dependencies

- **Correction below:** none.
- **Live fit:** Game open in Edit and free, after the pipe and lure captures.
- **Swap:** measured fit, Claude's check with Ryan, then owner approval. Install the patch with the new hats, not before.

## Next Codex assignment

### 1. Close the hat rail, one short pass
1. Fix findings 1 and 2 in `tasks/R53_hat_wet.patch`.
2. Extend the test:
   - missing template with baked hats, and a failed preload status
   - tint applied, dry appearance detached, then restored
   - abort during the hook swing, through the real guard
3. Copy the v3 pose, crop and placement scripts into `art/hq/kits/`, without the dependency on `out/`. Confirm they reproduce `placements.json`. Don't commit.
4. Make the handoff corrections above.

**Then stop offline hat work.** It doesn't need another review before the live fit.

### 2. Close the lure probe
The four fixes in `R53_lure_fit_revision_review.md` are still open. The pump scan still stops at the first hit (`R53_lure_fit.luau:180`), and `CanCollide` isn't recorded. Follow that list as written.

### 3. Draft Dosing Part 1 in scratch
This is the main job, and the next change players will notice. I found no draft of it. Write `tasks/R53_dosing_part1.patch` to the scope, tests and limits already in `R53_lure_fit_revision_review.md`, section 3. Claude keeps integration.

**Limits for all three:** no Studio writes, uploads, commits or production edits.

**If Game is free in Edit first:** take the pipe, lure and hat rail captures, in that order. Add one straight-on shot and one side shot of the hat rail.

## Owner decisions

**None are needed for the local work.** Chinmay and Ryan decide later:

1. Whether to approve the hat look, including white hats if the live ones are another colour.
2. Whether to approve the upload and swap, once fit is measured.
3. Whether the hat may turn wet in view, or should wait until the player looks away. I recommend waiting.
