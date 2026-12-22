# R53 clearance fix: lead review

**Verdict: accept. Corrections 1 to 6 are done, so offline pipe work is closed.** The missed tee is fixed in the code. Nothing needs to change before the first Studio snapshot, but that run needs the triage notes below.

I read the pointer, the updated handoff, all five pipe tools, the shot plan and the earlier reviews. I ran nothing.

## Against the assignment

| Correction | Result |
|---|---|
| 1. Missed overlap | **Met.** The tool now searches for the deepest point inside both pipes and rechecks it. Bends are also sampled through their volume |
| 2. Joints separate from faults | **Met.** Flanges, collars and coaxial connections are listed under `joints` |
| 3. Untested shapes | **Met.** Skipped counts are given by area, and `RailMitre90__Galv` has its own count |
| 4. Depth | **Met.** Results sort by interior margin, and the handoff says neither figure is a distance to move a pipe |
| 5. Snapshot guard | **Met.** Coordinates are rounded, and both Python tools reject count mismatches and missing areas |
| 6. Version | **Met.** Capture time is exported, and v1754 matches the latest save in `R55_yard.md:94` |
| Requested tests | **Met.** All the listed cases are present, plus the dense comparison |
| One report, with a pointer | **Met** |

**Reported by Codex, not rerun:**
- All 16 geometry cases pass, and the tee and its rotated copy both give 0.25 studs.
- All 30 overlaps found by sampling 80 random pairs were detected.
- The snapshot rejection tests pass, and Selene is clean.

## Verified by reading

- **The early exit is safe for straight pipes.** Two that overlap cannot have centrelines further apart than their combined radii, so none are discarded wrongly.
- **The mismatch test now works.** The manifest tool calculates the result from the part and variant materials. This closes a gap from my last review.
- **The save format is handled.** The bridge prints the returned text directly, and both tools accept the UTF-8 marker PowerShell adds.

## Notes for the first real run

These are not rework.

1. **Joint matching is strict** (`R53_pipe_clearance.py:45`, `:53`). A fitting more than 0.001 studs off-centre is listed under `intersections`. The preflight only places collars within 0.001 studs, so some harmless joints may appear there. Check alignment before calling one a fault, and don't widen the tolerance without real data.
2. **Any cylinder that isn't a collar counts as a pipe** (`R53_pipe_snapshot.luau:66`). If the hanger rods are cylinders, they may add many hits. Sort out thin parts by radius and path first.
3. **"No hit" covers only the supported shapes.** Hangers, trays, ducts and the mitre elbow are skipped. Walls and tanks outside the four folders are never exported.

## Limitations

- The random test uses short, thick cylinders, so long, thin pipes are less proven. Bends have only hand-picked cases, and shallow bend contacts can still be missed.
- The probe has never run in Studio. Real geometry, response size and fetch status are unknown.
- The cause of the pale paint is unproven, and BigPlant, Entry and HallFill2 still have no verdicts.
- These tools change nothing players see and add no game cost.

## Next Codex assignment: Marty's pump tag

**Goal:** a local, review-ready model of the handwritten tag on the dosing pump's control box. It gives the light rule to players who miss Marty's briefing. Chinmay has approved the tag, and I found no model of it in the repo.

**If Game is open in Edit and free, do the pipe inspection first** (next section).

**Build**
- Add `art/hq/kits/f3_pump_tag.py`, using the existing `paper_sheet` helper and the normal assemble and verify steps.
- Use this exact text, in a handwriting face: "Torch off near the drains. It goes for the light. Marty"
- Make it a worn paper or card tag with slight curl, light grime and one believable fixing. Avoid blood, scary lettering or glow: this is ordinary, useful advice from a supervisor.
- Keep the words clear of stains and folds.
- Use one mesh and one texture set, 1024 at most. Report triangles and texture sizes.

**Check**
- Render it straight on, at an angle and in dim torchlight, against a plain grey panel.
- Include one view at normal pump-use distance, scaled to a phone screen.
- State the assumed size and pivot. Mark the fit as **unconfirmed** until the control box is measured in Studio.

**Done when:**
- the text is exact and readable in the phone-size view
- the export check passes
- `tasks/R53_work_pump_tag.md` records the renders, cost and placement assumptions

**Limits:** no Studio writes, uploads, commits or script edits. Do not change the landing patch, the control box or the lamp switch. Do not extend the pipe tools.

## When Studio is available

**Edit mode, read-only**
1. Run the snapshot once and confirm it is complete.
2. Check material matches, then unexpected overlaps using the notes above.
3. Fill in the six camera positions and take the captures.
4. Give BigPlant, Entry and HallFill2, in that order, a verdict of **keep**, **material fix** or **replace**, naming the visible fault.
5. Measure the free face of the control box for the tag.

**Shared Play session**
- Repeat the Grey and Blue views in game light and by torch, alongside the vent and Dosing checks.
- Prepare a paint preview only if the pipes still look flat.

## Dependencies

- **Tag model:** none for the local build. Placement waits for Dosing Part 3.
- **Pipe verdicts:** Studio Edit access. The final paint verdict also needs Play.
- **Claude:** review the [Filter 4 cut patch](R53_work_marty_cut.md) and fix the two open landing faults. Neither blocks the tag.

## Owner decisions

**None are needed for the local work.** Chinmay's approval is needed later for:

1. The tag's final look, then its upload and placement.
2. Any pipe material fix, moved pipe or other Studio write.
3. Any change to the shared grey variant. I still recommend against it, because Floors 4 and 5 also list its maps.
