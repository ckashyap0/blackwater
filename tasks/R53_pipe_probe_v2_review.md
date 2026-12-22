# R53 pipe probe v2: lead review

**Verdict: accept the probe, manifest comparison and shot plan. Return the clearance tool for one correction.** It can miss a pipe whose flat end cuts into the side of another pipe. Until that is fixed, "no hit" does not mean clear. The snapshot can still be taken, because the fix only changes offline code.

I read the handoff, all four tools, the shot plan, earlier reviews, asset records and two captures. I ran nothing, and the clearance findings come from working through the code by hand.

## Against the assignment

| Asked for | Result |
|---|---|
| Group parts by variant, material and colour | **Met in code** for all four areas |
| Flag mismatched, missing and duplicate variants | **Met in code** |
| Name the variants sharing the grey normal | **Met.** Five historical suffixes are listed, and the probe records the current ones |
| Record place, version and lighting | **Met,** with the version caveat below |
| Add Level2 and mock tests | **Met.** Tests cover `None`, `Failure`, a changed ID and a missing variant. The mismatch test only checks that a prewritten label prints |
| Offline clearance check | **Partial.** See corrections 1 to 3 |
| Shot plan | **Met.** Two known views and six marked placeholders |
| No Studio or shared edits | **Reported as met.** The probe contains no writes or preload calls |

**Reported by Codex, not rerun:** Selene is clean, nine geometry cases pass and the mock snapshot test passes.

## Verified findings

- **Level2 blue:** the manifest lists its colour and normal maps but not roughness `103662150891136`.
- **Elbow model:** its sockets and curve match the preflight measurements.
- **Flange size:** the probe's thin-axis rule matches the registered flange, 0.18 × 1.32 × 1.32.
- **Pipe cuts remain a fair question:** in `Final.jpg`, a grey bend seems to stop bluntly against a blue one. The image cannot show whether they intersect.

## Corrections

1. **Fix the missed overlap (required).** `witnesses` tests too few points inside the pipes.
   - **Example:** add `part("tee",4.5,0,0,axis=(0,0,1))` to the existing test run. The point `(3.75,0,0)` is 0.25 studs inside both pipes, but every candidate point falls on or outside a boundary, so the tool returns no hit.
   - **Fix:** for two straight parts, maximise the smaller of the two `margin` values. That function is concave, so a local search can find the true maximum. For bends, sample through the volume as well as along the centreline.
   - **Handoff:** its limitation mentions only shallow misses on bends. This miss affects straight pipes and can be deeper.

2. **Separate fittings from faults.** The concentric exclusion covers only a flange on a straight pipe.
   - A flange across an elbow socket will be reported as a hit.
   - Any of the 20 roof collars that are cylinder parts will be classed as `run` and reported against their own pipe. Their shape is not recorded.
   - Label these `expected joint` instead of hiding them. Also label coaxial run and elbow connections.

3. **List what was not tested.** The baseline inventory has a second elbow mesh, `RailMitre90__Galv` (`115899548844975`), in BigPlant `TankFill`. The probe classes it as `other`, so clearance skips it. Print skipped counts by area, and name this mesh.

4. **Clarify depth.** `axis_overlap_studs` compares centrelines and radii, so it can look large at a harmless joint. Sort by `interior_margin_studs`, and do not present either value as the distance to move a pipe.

5. **Guard the snapshot.** Four areas of full-precision coordinates could make a large response, and the bridge's size limit is unknown. Round coordinates to five decimals and add expected row counts. Both Python tools should stop on a count mismatch, and clearance should also stop on an area value of `-1`.

6. **Treat the version as the session's opening version.** `R53_floor3.md` records Studio still showing v1687 after v1702 was saved. Note the capture time and latest known save too.

## Limitations

- The probe has never run in Studio. Real geometry, fetch status and response size are unknown.
- The cause of the pale paint is still unproven.
- No area has a new verdict, and no capture shows game light or torchlight.
- Phone draw cost is unmeasured. These tools add no game cost.

## Next Codex assignment: correct clearance, then inspect

**1. Now, without Studio**
- Make corrections 1 to 5 in the existing `tasks/R53_pipe_*` files, and correction 6 in the handoff.
- Add tests for:
  - the tee above, plus a rotated copy
  - a run end just short of a pipe
  - a run end entering an elbow
  - a flange on an elbow socket
  - a collar on its pipe
  - a truncated snapshot and a missing area
- Compare straight-pipe results with a dense point sample over a fixed set of random pairs. Every overlap found by sampling must also be found by the tool.
- Update `R53_work_pipe_probe_v2.md`. Do not start another report.

**Done when:** all tests pass, the tee is detected, joints are labelled separately and skipped shapes are counted. **Then stop offline pipe work.**

**2. Next Studio session, Edit mode, read-only**
- Run the probe once and check that it is complete.
- Check material matches first, then unexpected overlaps.
- Fill the six camera positions from walkable views and take the captures.
- Give BigPlant, Entry and HallFill2, in that order, a verdict of **keep**, **material fix** or **replace**. Name the visible fault.

**3. Next coordinated Play session**
- Repeat the Grey and Blue views in game light and by torch.
- Prepare a paint preview only if the pipes still look flat.

**Limits:** no Studio writes, uploads, commits, paint previews or manifest edits. Do not repeat the preload trace or HallRack socket measurements.

## Dependencies

- **Part 1:** none.
- **Part 2:** Game open in Edit, with no other inspection running.
- **Part 3:** a shared Play session, ideally with the vent and Dosing checks.
- **Other work:** this does not block Dosing or Marty.

## Owner decisions

**None are needed for parts 1 or 2.** Chinmay's approval is needed later for:

1. Any Studio write or upload, including material fixes or moved pipes.
2. The final paint look, using matched game-light images.
3. Any change to the shared grey variant. I still recommend against it, because Floors 4 and 5 also list its maps.
