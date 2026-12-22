# R53 hat pin rays: lead review

**Verdict: accept, and close the hat probe.** All the capture and handoff items in section 1 are done. The next hat step is the live capture, with no more offline probe work.

I read the handoff, capture script, analyser, both tests, the Edit session page, `StepHold.luau` and the Studio bridge. I ran nothing and had no Studio access.

## Against the assignment

| Asked for | Result |
|---|---|
| Rays 3 studs each way along each pin's Z axis, as extra raw fields | **Met** (`R53_hat_measure.luau:103-104`) |
| Transparency, collision and query flags on every hit | **Met.** All five rays per hook share one `cast` function (`:80-82`) |
| Analyser left alone | **Consistent by reading.** It ignores the new fields. The file is untracked, so I can't compare versions |
| Existing tests rerun | **Reported** |
| Zero pin errors don't prove the fit | **Met** (`R53_work_hat_measure.md:25`) |
| 48 parts expected, inspect any mismatch | **Met** (`:25`) |
| Swing is a visual check | **Met** (`:19`) |
| Ignore hits at least 95% transparent; read pin rays by eye | **Met** (`:27`) |
| No production edits | **None visible under `places/`**, but the git status I was given was cut short |

**Reported by Codex, not rerun:** StyLua, Selene and both test suites pass.

**My checks, by reading:**
- The new test turns the fifth pin away from the rail's facing. Its rays would fail if they still followed the rail's pivot.
- That test also checks the ray length and start point, and the flags on a transparent, noncolliding hit.
- The wet patch and kits were reviewed separately in `R53_hat_close_review.md`.

## Verified findings

None of these blocks the capture.

1. **An invisible part can still hide the real wall.**
   - Each ray keeps only its first hit. If that hit is invisible, the surface behind it is not recorded.
   - The pin rays may not help, because they can follow the same line as the pivot rays.
   - **If this happens:** use a scratch copy of the capture that also excludes that one part, and save it under a new filename. First check that the part has no visible children, because excluding it hides those too.

2. **The analyser can still report a gap from an invisible hit.** The handoff says so. Read the raw flags before any derived gap, facing or side.

3. **The standalone capture command can miss a Studio error.**
   - `studio_bridge.py:119` prints `ERROR` but doesn't set a failure code, so the handoff's `$LASTEXITCODE` check passes.
   - The analyser would then fail on the bad file, so a false result is unlikely.
   - **Use `Save-R53Evidence` from `R53_edit_session.md`,** which checks the JSON straight away.

## Corrections to the documents

- **`R53_work_hat_measure.md`:** point the capture command to `Save-R53Evidence`, and add the fallback from finding 1.
- **`R53_edit_session.md`, row 4:** a missing `RestLength` is not a fault. The game uses 4 studs (`BlackWaterReach.luau:41`).

## Limitations

- **Never run in Studio.** Wall fit, `Hook1` side, floor contact and hat colour are still unmeasured.
- **Rays hit collision shapes, not visible surfaces.** The front and side shots are still required.
- **No player-visible change or game cost** comes from this work.

## Dependencies

- **Capture:** Game open in Edit and free, after the pipe and lure captures.
- **Trial fit:** the capture, Claude's check with Ryan, then owner approval.

## Next Codex assignment: the job gauges

**Why:** players watch these gauges while they work the valves, breakers, fan and header. The pre-swap inventory lists `07_StepGauges` as 16 plain parts, with no meshes or material variants. I found no kit for them in `art/hq/kits/`.

### 1. Add a read-only gauge capture
Write `tasks/R53_edit_gauges.luau` in the style of the two existing Edit probes. Record:

- **All parts in `07_StepGauges`:** path, `Ref`, size, frame, colour, material and transparency.
- **Each gauge's `SurfaceGui`:** face, canvas size, pixels per stud, light influence and brightness.
- **Its display items:** position and size of `Title`, `State`, `Track`, `Green`, `Red` and `Needle`.

Expect nine: `GaugeDosing`, `GaugeFan`, `GaugeF4`, `GaugeHeader`, `GaugeWheel` and `GaugeBreaker1` to `4`. Report missing or duplicate refs instead of stopping. Test it with mock objects, then add it as row 6 of the Edit session page. Include one straight-on and one working-distance shot per gauge type.

### 2. Build one local style sample
- **Make:** a worn 1970s instrument housing with a bezel, fixings and a cable entry. It frames the existing display.
- **Keep the display live:** don't bake in a needle, coloured zones or text. The game moves and rewrites them.
- **Cover both types:** five gauges have a moving track. The four breaker gauges show text only.
- **Cost target:** one shared mesh, at most 1,500 triangles, one 1024 texture set and no new lights.
- **Show:** before and after at 3 and 8 studs, in dim light and by torch. Label the "before" as an approximation until captured.

**Done when** the probe tests pass and the sample keeps the title, state and needle readable at both distances.

**Stop there.** Mark the size as assumed, and don't make final sizes or variants before the live measurements.

### 3. Make the two document corrections above in the same pass

**Limits:** scratch and local files only. No Studio writes, uploads, commits or production edits.

**If Game is free in Edit first:** run the existing five-step session before any of this. Add the gauge capture if it is ready.

## Claude's work

- Check the corrected Dosing and booth patches before integration. The valve fix and the landing check are both present in the drafts.
- Review the CAM 07 pair. I found no review of it in `tasks/`.

## Owner decisions

**None are needed for the local work.** Later:

1. **Chinmay and Ryan:** the hat look, including white hats if the live ones are another colour.
2. **Chinmay:** the hat upload, one-hat trial fit and full swap.
3. **Chinmay:** the gauge look, then any upload or placement.
4. **Chinmay:** whether to commit the untracked Floor 3 kits. I still recommend it.
