# R53 lure fit revision: lead review

**Verdict: accept the capture and the lamp, switch and label data. Make one last four-item fix before trusting the pump note result or the nearby-parts list.** The revision fixes most of the last review. However, an invisible part can still block the pump scan, and a large mesh around a fixture can still disappear from the report.

I read the handoff, both tools, both tests, the bridge, the lure kit and the relevant game source. I ran nothing and had no Studio access.

## Against the assignment

| Asked for | Result |
|---|---|
| A. Dosing bay, part indices, rounding, counts, collision data | **Met in code** |
| B. Pump face ray scan, size and clearance limits | **Partial** (findings 1 and 2) |
| B. Straight-on and angled shots | **Met as printed camera positions**, only when a candidate is found |
| C. Nearest-surface distance, all names listed | **Partial** (finding 3) |
| C. Label width, height and spare margin | **Met** |
| C. New outlines against nearby parts | **Partial.** Calculated, but orientation is assumed (finding 4) |
| D. Seven test cases | **Present.** The outline figures aren't checked (finding 5) |
| Handoff corrections | **Met** |
| No production edits | **Met.** The git status I was given shows nothing under `places/` |

**Reported by Codex, not rerun:** StyLua, Selene and both offline tests pass.

**My checks, by reading and hand calculation:**
- The lamp and switch outline offsets match the v2 kit's recorded pivots.
- The scan directions match between the capture and the analyser.
- The rotated Luau part would be left out if rotation were ignored, so that test is meaningful.
- All nine refs can be handled. The seven lamps and switches and `DosePump` must be single parts for the game code to work, and `DosingSkid` may be a model.

## Verified findings

1. **An invisible part can hide the control box.**
   - The scan keeps only the first hit (`R53_lure_fit.luau:180`). The analyser then rejects transparent parts (`R53_lure_fit.py:76`).
   - The game's own prompt rays skip most parts that are at least 95% transparent (`InteractionService.luau:245`, `InteractionController.luau:133`). This scan doesn't.
   - If `DosePump` is an invisible prompt block, the report could say "no candidates" when a good face sits behind it. My last review didn't ask for this case.

2. **Parts with queries off are dropped instead of marked unproven.**
   - `:76` rejects them silently, and the test expects that. I asked for "unproven".
   - The game source notes that Roblox ignores `CanQuery=false` on parts that collide (`InteractionService.luau:242`). A ray can therefore hit a good face that the analyser throws away. `CanCollide` isn't recorded.

3. **A large mesh around a fixture can still disappear.**
   - When the anchor is inside a part's box, `surface` measures out to the nearest side (`:23-25`).
   - If that side is over 3 studs away, `:143` drops the part. A merged wall or room shell could be lost this way, although the raw capture keeps it.

4. **Every fixture's orientation is assumed, not only the new bay's.**
   - The outlines use each existing part's own axes. If a current bulb is a cylinder on its side, the new lamp outline is turned too, and its gaps are wrong.
   - The handoff gives this warning only for the bay. The bay's assumed direction does agree with `R53_dosing.md`, which has the player standing at Z -34, facing the wall near -30.9.
   - The bay point is treated as the wall surface. The spec doesn't say whether it is the wall or the switch centre.

5. **The fit figures have no test.** The Python test checks that `possibleOverlap` exists, not its value. It never checks `axisGaps`, `backToNearFace` or the outline centre, and it has no rotated fixture. Real capture output is never passed through the analyser.

6. **Only one candidate per mesh is shown on each side.** The skid's meshes are grouped by material, so one mesh can hold several faces. The one nearest `DosePump` may not be the control box.

## Limitations

- **Never run in Studio.** Live refs, response size and real ray hits are untested.
- **One missing or duplicate ref stops the whole report.** The raw file is still useful.
- **Faces not square to the world axes are missed.** The handoff says so.
- **Fit is still unconfirmed** for the lamps, switches and tag. This work has no player-visible change or game cost.

## Dependencies

- **Fixes below:** none.
- **Measurements:** Game open in Edit and free, after the pipe snapshot.
- **Dosing switch:** Part 2's final position, owned by Claude.
- **Tag:** a confirmed face, Dosing Part 3 and owner approval.

## Next Codex assignment

### 1. Close the probe
Make these changes in the existing `tasks/R53_lure_fit*` files:

1. **Scan:** continue past parts that are at least 95% transparent, with a fixed limit on skips. Record which parts were skipped and each part's `CanCollide`. Keep distances measured from the original ray start.
2. **Candidates:** keep faces with queries off and mark them unproven. List up to three separate faces per mesh on each side.
3. **Nearby list:** always include a part whose box contains the anchor, marked "inside bounds, check by eye".
4. **Orientation:** print each fixture's tilt from upright and its facing direction. Mark the gaps **unproven** until the wall direction is confirmed. Add this warning to the handoff for all fixtures.

**Tests:**
- an invisible block in front of a good face
- an anchor deep inside a large mesh
- a fixture turned 90°, with known gap values
- mock capture output passed through the analyser

**Then stop offline work on this probe.** It doesn't need another review before the live capture.

### 2. Finish hat measurement part E
This is already queued in `R53_hat_measure_review.md`. The current capture still has no colour, material or wall rays. Follow that list as written.

### 3. Draft Dosing Part 1 in scratch
This is the next change players will notice: the black water lesson plays where they can see it. I found no draft of it. Codex may write `tasks/R53_dosing_part1.patch`; Claude keeps integration.

- **Base:** apply it after the current patch stack, including the booth patch. Follow Part 1 of `R53_dosing.md`.
- **Wake:** start the film 1 second after the dose is set. Keep the doorway trigger when there is no dose job.
- **Lamp switch:** enable it once the first lamp dies, or after 15 seconds. If the room has no film or first lamp, don't hold the switch back.
- **Text:** keep "by the door" until the switch moves.
- **Checks:** update `Level3Checks` for script checks 1 to 6 in the spec.

**Done when:**
- mock tests pass for the normal order, the timeout, no dose job, a missing film or lamp, two players and floor removal
- a test shows whether a fast player can finish the valve before the film arrives; report the result and don't retune
- the objective never flickers, and the prompts match it
- the patch applies in order, Selene shows nothing new and `check_safety` passes

**Limits:** no Studio writes, uploads, commits, production edits or lamp timing changes.

### If Game is free in Edit first
Take the pipe snapshot, then run the current lure capture. If the pump scan mostly hits one invisible part, treat it as **blocked**, not as "no free face". Take straight-on shots of the control box, each lamp and each switch.

## Owner decisions

**None are needed for this work.** Chinmay decides later:

1. Whether to approve the lamp, switch and tag for upload and placement, once fit is measured.
2. Whether to accept a smaller label or a different hatch mount, only if the measurements show a conflict.
3. Whether to approve the combined Studio write that would include Dosing Part 1.
