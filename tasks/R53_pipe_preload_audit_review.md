# R53 pipe preload audit: lead review

**Verdict: accept the coverage table and code trace. Correct one inference, and extend the probe before using it in Studio.** The audit narrows the preload question but does not explain the pale pipes. Preload is now the weaker lead: Edit lighting and base material should be checked first.

I read the audit, both diagnostic files, the current git source, earlier R53 reviews, and the Grey, Blue and Final captures. I ran nothing and had no Studio access.

## Against the assignment

| Asked for | Result |
|---|---|
| Trace paint preload coverage | **Met.** The table matches the current manifest |
| Trace failure handling | **Met.** It matches `AssetWarmupController.luau` |
| Compare with Level4 and Level5 | **Met** for nine IDs. The three metalness IDs were never recorded |
| Reproducible local diagnostic | **Partial.** The comparison script is reported as working, but the Studio probe is untested and misses key inputs |
| No production edits or duplicate fetches | **Reported as met.** The probe requests no assets |

## Verified findings

- **Coverage:** Level3 lists none of the grey or blue maps and all three red ones. Level4 and Level5 list all three grey maps.
- **Extra finding:** Level2 lists blue colour `114753993522269` and normal `118720299070582`, but not blue roughness `103662150891136`. That ID is nowhere in the manifest, so the generator may skip individual maps as well as whole variants.
- **Low likely impact in play:** the client warms all of `MaterialService` at start (`AssetWarmupController.luau:76`), before any floor list. The Level3 gap probably costs players little if the variants have replicated by then.
- **No deliberate retry:** IDs are marked as seen before fetching (`:31`, `:61`), and per-asset results are not checked (`:46`, `:65`).

## Corrections to the audit

1. **Replace the blue argument.** Blue loading in Edit says nothing about the manifest, because this controller does not run in Edit. The stronger point is that grey also failed in Edit, so the manifest did not cause that failure. The "pipe preload" entry in `R53_coordination.md` needs the same correction.
2. **Define the fetch states.** In a fresh session, `None` can simply mean the map has not been requested. Only `Failure` counts as a failure.
3. **Give a safe save command.** Windows PowerShell's `>` can write UTF-16, which the Python script cannot read. From the repository root, use:

   ```powershell
   python tools/studio/studio_bridge.py luau tasks/R53_pipe_snapshot.luau --place Game --dm Edit | Out-File -Encoding utf8 tasks/R53_pipe_snapshot.json
   ```

   Check that the file holds only the JSON object, since the bridge's output format is untested here.

## Better leads for the pale pipes

| Lead | Evidence | Check |
|---|---|---|
| **Edit lighting** | `R55_yard.md:106` says Edit's noon light turns all metal white. Floor 3 sets specular to 0.18 in play (`Level3.luau:91`) | Capture the same view in game light first |
| **Wrong base material** | `CLAUDE.md:103` records 97 parts that rendered as plain blocks because their base did not match the variant | Compare each part's `Material` with the variant's `BaseMaterial` |
| **Low-contrast maps or part tint** | Grey and blue both look nearly featureless, while red shows wear | View the colour maps side by side and record part colours |
| **Failed grey normal** | Two failures in one session | Recheck once in a fresh session |

`R55_yard.md:104` also links flat metal to a rate-limited TexturePack upload. That note concerns model map sets, so whether it applies to these variants is **unconfirmed**. Do not reset any maps on that basis.

## Limitations

- The cause of the pale look is still unproven.
- `TextureManifest` is not in git, so the reason for the omissions cannot be traced locally.
- No capture shows the rack in game light or by torch.
- Draw cost on a phone is unmeasured. This audit adds no game cost.

## Next Codex assignment: finish the probe, then inspect the other overheads

This replaces the paint diagnosis steps in `R53_overheads_review.md`. The clearance check and area verdicts there still stand.

**1. Now, without Studio**
- Extend `R53_pipe_snapshot.luau`, still read-only and without requesting assets:
  - For HallRack, BigPlant `PlantPipes`, Entry `Services` and HallFill2 `LanePipes`, group visible pipe parts by variant, `Material` and `Color`, with counts.
  - Flag base material mismatches, missing variants and duplicate variant names.
  - List every variant that uses normal `125483026191785`. Five others are reported but unnamed.
  - Record place ID, place version and current Lighting values.
- Update `R53_pipe_manifest.py` to include Level2 and accept the new fields. Test it with a mock JSON file covering `None`, `Failure`, a base mismatch and a changed ID.
- Extend the probe to export pipe centrelines and radii. Write an offline clearance check that lists real overlaps, using the flange radius at flanges.
- Prepare one `shots.json` with a normal and a worst-case player view for BigPlant, Entry and HallFill2, plus the existing Grey and Blue views. Mark any camera position that still needs Studio coordinates.

**2. Next Studio session, Edit mode, read-only**
- Run the probe once, then take the captures. Do not refetch maps that already loaded.
- Give BigPlant, Entry and HallFill2 each a verdict: **keep**, **material fix** or **replace**. Work in that order and name the visible fault.

**3. Next coordinated Play session**
- Repeat the Grey and Blue views in game light and by torch.
- Prepare a paint preview only if they still look flat. Try maps that already load first, and add one 1024 set at most.

**Done when:** mock tests pass, every pipe group has a material match result, overlaps are listed with paths and depth, and the three areas have verdicts. If Studio stays closed, deliver part 1 and stop there.

**Limits:** no Studio writes, uploads, commits, script fixes or manifest edits. Do not redo HallRack sockets, flanges, collars or this coverage table.

## Dependencies

- **Studio Edit access:** needed for part 2.
- **Play session:** needed for the final paint verdict. Combine it with the open vent and Dosing checks.
- **Claude:** owns any warm-up retry change. I would not make one until a client session shows a failure that a retry would fix. The manifest should be rebuilt with its generator, never by hand.

This work does not block Dosing or Marty.

## Owner decisions

**None are needed for part 1.** Later, Chinmay's approval is needed for:

1. Tracking `TextureManifest` in git, which is already on hold for the owner. I recommend tracking it unchanged.
2. Any Studio write or upload, including base material fixes or a Floor 3 pipe variant.
3. The final paint look, from matched before and after images in game light.

I recommend against changing the shared grey variant, because Floors 4 and 5 also list its maps.
