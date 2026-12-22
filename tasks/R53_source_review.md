# R53 source reconciliation: lead review

**Verdict: accepted.** The patch covers the right scripts and is already in git ("R53: bring git up to Studio", `d88e3dd`). Do not apply it again. Four corrections to the report are below. None of them blocks Floor 3 work.

I had file reading and search only. I ran no `git apply`, Selene, safety check or Studio comparison.

## Acceptance criteria

| Criterion | Result | Basis |
|---|---|---|
| One row per script, with a reason and a decision | Met, except the "both changed" rows (correction 1) | I counted 89 rows: 72 keep Studio, 16 held, 1 keep git |
| Patch covers only the "keep Studio" rows | Met | I listed the patch targets: 72 scripts and 23 metadata files. No held script and no deletion is included |
| Metadata for new scripts | Met | 22 new scripts have 22 metadata files, plus one for the `F2Tools` folder |
| Git-only changes flagged and left unresolved | Met | The four Floor 1 scripts and `ZZ_MT` are still in git |
| `git apply --check` | Reported pass | Not rerun |
| Exact match with live Studio | Reported pass | I could not check Studio |
| No new Selene errors | **Not met as written** | 2 new errors reported (correction 2) |
| `check_safety.py` | Reported pass | Not rerun |

## Verified findings

- **The dose job is in git.** `Level3Windows`, `F3WindowController`, `JobWindow` and the `Level3Floor` hooks are all present. The server checks the player, serial, stage, distance and answer.
- **Dec 14 Marty behaviour is preserved**, as the board asked. The landing Marty is still parked at `Level3Floor.luau:452`.
- **The installed Floor 3 kits are in the preload list.** All 36 texture IDs in `R53_floor3_assets.json` appear in the new `Level3` manifest.
- **The Marty landing patch should still fit.** The lines it replaces that I checked in `Level3`, `MartyTalk`, `Level3Checks`, `Level3Floor` and `MartyF3` are unchanged. This still needs a real `git apply --check`.
- **Two faults from the later server review are visible in the synced code:**
  - **Endless chase:** after the 55 s limit, seeing a player restarts the hunt and renews the 6 s give-up (`MartyF3.luau:542-545`).
  - **Window lock:** `Level3Windows` releases a job on cancel, finish, stage change or player exit, but not when its holder goes down. The report's "keep Studio" means the source matches, not that it is free of bugs.

## Corrections

1. **"Both changed" is not shown for the four Floor 1 scripts.** The report lists only what git has and Studio lacks. Add the Studio-side change for `Cinematics`, `Level1`, `Cinematic` and `SetPieceController`. If there is none, reclassify them as "git newer".
2. **Record the Selene result as an exception, not a pass.** Both errors are `CFrame.identity:Lerp` in `MartyAnim`. That is valid Luau, and the same pattern is already used in `MartyFloor4`, `MartyRig` and `HazardController`. Fix the Selene definition later and leave the script alone.
3. **"No Studio guard" is a weak reason to hold the 12 art tools.** They sit in ServerStorage, and git already tracks unguarded tools there, such as `BakeTool` and `F4Placer`. `TextureManifest` matters most: it generates the tracked `FloorTextureManifest`, yet is not in git itself.
4. **Two "Studio only" dates are weak.** `F3Place` has no explicit date, and `LogPages` is dated from related work. Mark both as inferred.

**Cost to watch:** the `Level5` preload list is much longer than before, and it starts loading about 2 s after joining. Include phone memory and join time in the planned FPS pass. This is not a reason to revert it.

## Owner decisions

| Decision | Recommendation | Holds up |
|---|---|---|
| Four Floor 1 scripts | Keep the git additions. Merge any Studio-only edits once correction 1 is done | Motion part 2 (`Cinematic`) and Floor 1. **Not Floor 3** |
| 12 art tools | Track them unchanged, `TextureManifest` first | Repeatable manifest builds |
| `ZZ_MT` | Archive or delete. I found no reference to its name in the Game source | Nothing |
| Studio writes for Dosing and Marty | Approve after the scratch checks pass | Installation and playtest |

## Work that can proceed locally

1. **Claude:** check the Marty landing patch in scratch **before** Dosing Part 1. Part 1 rewrites `DosingFilm`, which is context in that patch, so the reverse order may stop it applying.
2. **Claude:** then write Dosing Part 1. Keep the no-dose fallback and the 15 s timeout. Keep "by the door" in the text until the switch moves.
3. **Claude:** on the board, close work order row 2 and set row 3 to ready. Row 1 already records the patch as applied.

`Level3Checks` will need `MartyArrival` once the Marty patch is in, so that check cannot pass until he is restored in Studio. The film's visibility under the pump skid also needs a Play session.

## Next Codex assignment: HallRack elbows and roof collars

**Goal:** decide whether the 20 pipe elbows and 20 roof collars look wrong to a player, and build one replacement only if they do.

1. Start from `R53_hallrack_preflight.md`. Do not re-measure, and skip the 95 finished flanges.
2. Capture one grey, one blue and one red elbow at player height, plus one collar rim. Use read-only views and label the lighting. Edit-mode views do not count as runtime approval.
3. Give each a verdict: **keep**, **material fix** or **replace**. Name the visible fault. If both are fine, stop and record that.
4. If an elbow fails, build one shared worn cast elbow locally:
   - Keep the recorded sockets and the 2 × 2 × 1 diameter envelope.
   - Aim for 1,500 triangles or fewer, which is at most 30,000 across all 20.
   - Use one 1024 texture set at most.
   - Prove that grey, blue and red all survive, because a SurfaceAppearance can hide the part colour.
5. If a collar fails, propose the smallest rim fix. Do not move it, since all 20 are already centred.

**Deliver:** `tasks/R53_hallrack_review.md` with captures, verdicts, and added triangle and texture cost. Include the kit source and a side-by-side render only if something is replaced.

**Limits:** no Studio writes, uploads, commits or script edits. Leave collision, pipe runs and the R55 yard work alone.

**Depends on:** read-only Studio access while no one is in Play. If captures are unavailable, report that and do not build on a guess.

**Queued after this:** a local patch for the two server faults above. Coordinate it with Claude's `MartyF3` claim and base it on the landing patch.
