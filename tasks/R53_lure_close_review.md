# R53 lure probe close: lead review

**Verdict: accept, and stop offline work on this probe.** All four fixes and all four tests from `R53_lure_fit_revision_review.md` section 1 are in place. The next step is the live capture. One blind spot needs a check by eye during that capture, but no code change.

I read the handoff, both tools, both tests, the full probe notes and the game's prompt code. I ran nothing and had no Studio access.

## Against the assignment

| Asked for | Result |
|---|---|
| Look past parts at least 95% transparent, with a fixed limit | **Met.** Up to eight per ray; a ninth is recorded as blocked and raises a warning |
| Record skipped parts and `CanCollide` | **Met.** Path, transparency, query, collision and ray count |
| Distances measured from the original ray start | **Met.** Every retry reuses the same start (`R53_lure_fit.luau:184-206`) |
| Keep faces with queries off, marked unproven | **Met** (`R53_lure_fit.py:84-92`) |
| Up to three separate faces per mesh on each side | **Met** (`:97-112`) |
| Always list a part whose box contains the anchor | **Met** (`:169-178`) |
| Tilt, facing and "unproven" gaps for every fixture | **Met**, including the warning in the notes |
| Tests: invisible blocker, deep mesh, 90° fixture, capture through analyser | **Present** |
| Scratch only | **Met.** The session-start git status shows nothing under `places/` |

**Reported by Codex, not rerun:** StyLua, Selene and both offline tests pass.

**My checks, by reading and hand calculation:**
- The 90° test's expected outline centre, three gaps and back distance are all correct.
- The deep-mesh distance of 4 studs is correct. That part would have been dropped before.
- The mock capture's face position (2.87654) matches its ray start and hit distance.

## Verified findings

None of these blocks the capture.

1. **Skipping an invisible part also skips anything parented under it.**
   - The filter excludes a part's descendants too (`R53_lure_fit.luau:203-206`). If visible art sits under an invisible `DosePump`, the scan misses it and doesn't say so.
   - The game's own prompt rays filter the same way, but they stop at an active target instead of skipping it.
   - The live parent layout is unknown, and the handoff doesn't mention this.
   - **Check:** in Edit, see whether any skipped part has visible parts beneath it. If so, treat that side as **unknown**, not "no free face".

2. **The three-face limit is silent.** The report doesn't say when a mesh had more than three faces. If the control box isn't listed, inspect it directly.

3. **Two test gaps remain.** Neither justifies another pass.
   - The skip-limit test returns the same blocker every time, so several different invisible layers are untested.
   - The known-gap test covers a lamp only. The switch outline, which uses a different offset, has no value check.

## Corrections to the documents

- **`R53_work_lure_fit_probe.md`:** add findings 1 and 2 to "What to inspect".
- **`R53_coordination.md`, row 3:** change "Spec ready" to "Scratch draft ready, review and Studio checks pending".
- **`R53_coordination.md`, row 6:** change "Decided, not drafted" to "Drafted, correction pending".

## Limitations

- **Never run in Studio.** Live refs, response size and real ray hits are untested.
- **Rays hit collision shapes, not visible surfaces.** Every candidate still needs a visual check.
- **Faces not square to the world axes are missed.**
- **One missing or duplicate ref stops the analyser.** The raw file is still usable.
- **No player-visible change or game cost** comes from this work. Lamp, switch and tag fit is still unconfirmed.

## Dependencies

- **Capture:** Game open in Edit and free, after the pipe snapshot and before the hat rail.
- **Dosing switch:** Part 2's final position, owned by Claude.
- **Tag:** a confirmed face, Dosing Part 3 and owner approval.

## Next Codex assignment

### 1. Correct the booth patch
This is still open. `R53_booth_marty.patch` has no `_OnLanding` check, so the landing Marty and booth Marty can still exist together. Follow `R53_booth_marty_review.md`, section 1, as written:

- leave the booth empty while the landing Marty is still there
- build the model in the dark before the light, but only if the booth is reserved
- show no figure or caption to anyone entering from 3.5 seconds on
- add the listed tests, then recheck the full stack with Dosing Part 1

**Done when** the booth and Dosing tests both pass on the full stack. Make the document corrections above in the same pass.

### 2. Main job: matching CAM 07 pictures
Follow section 2 of the same review. The rest of the crew sees booth Marty only through this monitor, and Codex describes the two local pictures as not matching each other.

- **Make:** `Lit` and `Eyes` from the current Marty model, with the same camera, light and pose. Only the head moves.
- **Cost:** same resolution and picture count.
- **Done when:** a sheet compares old and new at full and monitor size.
- **If the current model file is missing:** report it. Don't use an older Marty.

### 3. Small leftover: hat capture fields
`R53_hat_measure.luau` still lacks the extra pin-axis rays, and its ray hits don't record transparency or collision. Finish `R53_hat_measure_revision_review.md`, section 1, before the hat capture. It needs no further review.

**Limits for all three:** scratch and local files only. No Studio writes, uploads, commits or production edits.

### If Game is free in Edit first
1. Take the pipe, lure and hat rail captures, in that order. Don't wait for job 3.
2. For the lure capture, read `skipped` and `blocked` before the candidates, then do the check in finding 1.
3. Take straight-on shots of the control box, each lamp and each switch.
4. Read the three live CAM 07 image IDs. If those pictures already match and clearly show ordinary Marty, skip job 2.

## Claude's work

Review `R53_dosing_part1.patch` next. I read it here only for overlap and status, so this isn't its review. Integration waits for that review and the corrected booth patch.

## Owner decisions

**None are needed for the local work.** Later:

1. Chinmay approves the lamp, switch and tag for upload and placement, once fit is measured.
2. Chinmay decides on a smaller label or different hatch mount, only if the measurements show a conflict.
3. Chinmay and Ryan approve the booth capture and any CAM 07 replacement.
4. Chinmay approves the commit and the combined Studio write.
