# R53 hat measurement, part E: lead review

**Verdict: accept part E and close the hat probe's analysis work.** It covers every item I asked for. Before the live capture, add a few raw fields so that one visit to Studio is enough. That edit needs no further review.

I read the handoffs, both tools, both tests, `Hats.luau`, the v3 placement table, the part inventory and earlier reviews. I ran nothing and had no Studio access.

## Against the assignment

| Asked for | Result |
|---|---|
| Colour, material, variant and reflectance per part | **Met** |
| Wall rays both ways from each pin, ignoring the rail | **Met in code**, with a direction risk (finding 1) |
| Ray down from each drop start, compared with `Wet` | **Met** |
| Missed rays marked unproven | **Met** |
| `Hook1` side, facing angle, hat offsets, wall gap, count of 48 | **Met** |
| Three-part hats, reversed order, missed ray | **Met** |
| Skewed rail | **Met, but weakly tested** (finding 3) |
| Capture output passed through the analyser | **Met** for the base case, using mock objects |
| Handoff corrections | **Partial** (finding 4) |
| No production edits | **None visible under `places/`**, but the git status I was given was cut short |

**Reported by Codex, not rerun:** both tests, StyLua and Selene pass.

**My checks, by reading and hand calculation:**
- The left/right maths is correct. `Hook1` should be on the viewer's left, which matches v3's plate 01 at local X +2.48.
- The wall gap is correctly measured square to the wall, even when the ray hits at an angle.
- The mock rail has the same part split as the inventory: 15 in hats, 25 in hooks and 8 directly under the rail.

## Verified findings

1. **The wall rays depend on the rail's pivot, which is one of the things being checked.**
   - `R53_hat_measure.luau:85` and `:98-99` aim along the pivot's `LookVector`. If the live pivot runs along the wall, all ten rays could miss it.
   - The report would correctly say "unproven", but the capture would have to be repeated.
   - `Hats.luau:131` treats each pin's Z axis as the wall normal, so rays along that axis are a useful second source.

2. **An invisible part can be reported as the wall or floor.**
   - `cast` keeps the first hit and saves its path, but not its transparency or collision setting. The lure probe had the same problem and now handles it.
   - The saved path allows a manual lookup, so this is an inconvenience, not a blocker.

3. **The skew test can't tell the two skew warnings apart.** It edits the wall normals after capture and accepts any warning containing "skewed". Both the facing and pin-line warnings should fire, but only one has to. This doesn't justify another test pass.

4. **Three handoff corrections are missing from `R53_work_hat_measure.md`:**
   - It never says plainly that zero pin errors don't prove the rail is flush or correctly placed.
   - It mentions a count warning, but not that 48 is the expected count, or that a mismatch means "inspect" because the inventory may be out of date.
   - Line 19 still asks for a swing **clearance** test. It should ask for a visual check.

5. **The hat offset comparison is only a rough guide.** `offsetMinusV3` compares the centre of the old hat's bounds with the centre of v3's tilted mesh. Even a well-placed old hat can show a difference. Don't use it to move anything.

6. **The analyser needs a file that git ignores.** It reads `art/hq/out/r53_hat_v3/placements.json`. Without that file the whole report fails, although the raw capture is still usable.

## Limitations

- **Never run in Studio.** The live hierarchy, bridge and ray hits are untested.
- **Rays hit collision shapes, not visible surfaces.** Straight-on and side shots are still needed.
- **No player-visible change or game cost** comes from this work.

## Dependencies

- **Local work below:** none.
- **Capture:** Game open in Edit and free, after the pipe and lure captures.
- **Swap:** measured fit, Claude's check with Ryan, then owner approval.

## Next Codex assignment

### 1. Close the hat files in one short pass

**Capture**
1. Add rays 3 studs each way along each pin's Z axis, saved as extra raw fields.
2. Save `Transparency`, `CanCollide` and `CanQuery` for every ray hit.
3. Leave the analyser alone. Rerun the existing tests.

**Handoff**
1. Make the three corrections in finding 4.
2. Say that hits at least 95% transparent don't count as a wall or floor.
3. Say that the pin rays are read by eye if the pivot rays fail.

**Still open from `R53_hat_wet_review.md`, section 1**
- `R53_hat_wet.patch` still checks the preload with `pcall` only.
- `art/hq/kits/` still has only the original hat builder, not the v3 scripts.
- Finish that list as written.
- In `WHO_IS_ON_WHAT.md`, the hat rail line still says "Opus review pending". Update it.

**Then stop all offline hat work.**

### 2. Main job: draft Dosing Part 1 in scratch

Players will notice this one: the black water lesson plays where they can see it. No patch exists yet. Write `tasks/R53_dosing_part1.patch` to the scope, tests and limits in `R53_lure_fit_revision_review.md`, section 3. Apply it after the current stack, including the booth patch. Claude keeps integration.

I checked the spec against current git. Watch for these:

- **Dose flag:** `_hasDose` belongs to `self._windows`, not the floor (`Level3Windows.luau:108`).
- **Dose time:** `WinDoseAt` is built from the job name (`:74`), so searching for it finds nothing.
- **Missing film or first lamp:** `DosingWokeAt` is never set in that case, so a timeout based on it would never end. Release the switch directly.
- **Republishing:** `_DosingStep` publishes only when valve cover changes (`Level3Floor.luau:274-275`). Track the new "shown" state separately so the timeout also updates the prompt.
- **Existing check:** `Level3Checks.luau:77` expects the lamp switch as soon as the film covers the valve. Test the new "watch" state first, then set the lamp-out event and expect the switch.
- **Text:** keep "by the door" until the switch moves in Part 2.

**Limits for both jobs:** no Studio writes, uploads, commits or production edits.

### If Game is free in Edit first
Take the pipe, lure and pump, then hat rail captures. Add one straight-on and one side shot of the rail. If the capture edit isn't done, run the current version anyway.

## Owner decisions

**None are needed for this local work.** Chinmay and Ryan decide later:

1. Whether to approve the hat look, including white hats if the live ones are another colour.
2. Whether to approve the upload and swap, once fit is measured.
3. Whether the hat may turn wet in view. I recommend waiting until the player looks away.

Chinmay also decides whether to approve the Studio write that would include Dosing Part 1.
