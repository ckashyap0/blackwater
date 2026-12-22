# Dosing valve correction: lead review

**Verdict: accept, and stop offline Dosing work.** The valve now follows the film: usable when dry, locked when covered. The rest needs the Edit session, integration and Play.

I read the handoff, patch, test, specs and landing and booth patches, plus the current git source for the floor, film, windows, stepped holds and interactions. I ran nothing: no tests, `git apply`, Selene, safety check or Studio session.

## Against the assignment

| Asked for | Result |
|---|---|
| Valve gate depends only on the dose and actual coverage | **Met** (patch `:144-147`). The prompt and the server's completion check both use it |
| Objective stays on the lamp after coverage | **Met.** The objective latch is unchanged |
| Header comment corrected | **Met** (patch `:102-103`) |
| Test: second lamp out, film away | **Present.** Valve usable, objective names the lamp |
| Test: film returns | **Present.** Valve locks |
| Test: film drawn off with no lamp lit | **Present, simulated.** It flips a coverage flag; no torch is modelled |
| Test: second lamp lit, film still on the valve | **Present.** Valve locked |
| `Level3Checks`: second lamp out, film away | **Written, not run.** It also completes a turn afterwards |
| Full stack with the revised booth patch | **Reported.** All ten patches are listed in order |
| Document corrections | **Met**, with small leftovers below |
| No production edits | **None visible under `places/`**, but the git status I was given was cut short |

**Reported by Codex, not rerun:** clean application at 45caa13, both Dosing paths, the booth suite, Selene (19 existing warnings, no errors) and the safety check (104 lobby, 264 game scripts).

**My checks, by reading and hand calculation:**
- I traced the offline test and the new `Level3Checks` steps through the code. I found no wrong expectation, apart from the torch check in finding 1.
- When the second lamp expires over a dry valve, the prompt stays enabled. A turn in progress is therefore not cancelled by the lamp.
- Line counts match in the main `Level3Floor` hunk and all three `Level3Checks` hunks.
- 4.22 seconds is still the correct fastest finish.

## Verified findings

None of these blocks integration.

1. **The new torch check may fail in Studio, and that would be useful.** It puts a lit torch at the pump for 30 seconds while the film sleeps. Sleeping film can still kill a torch within 6 studs (`BlackWaterReach.luau:203-211`). If the check fails, don't loosen it. Compare `Reach1`'s resting stretch with the pump first.
2. **A pass there won't prove the walk is safe.** The check covers one point, not the approach or where a player really stands. Row 4 of the Edit session covers the approach.
3. **The hold in progress is untested.** The Studio check completes a whole turn after the lamp goes out. It doesn't start a hold before expiry and finish it after. The code supports this, so one Play check is enough.

## Player-visible quality and cost

- **Quality:** the dry valve time removed by the old latch is restored. Drawing the film off with a torch works again, which is the rule this room teaches.
- **Cost:** no new art, lights, sounds or per-frame loops.

## Corrections to the documents

Make these during the next job, without a separate pass:

- **`R53_work_dosing_part1.md`:**
  - add the second-lamp and film-return cases to the list of tests
  - change "the six requested checks" to include the added lamp-expiry case
- **`R53_dosing.md`, status line:** Part 1 is now drafted and reviewed in scratch, not "spec only".
- **`R53_coordination.md`, row 3:** change to "Reviewed and accepted in scratch, integration and Play pending".
- **Play list:** add "start a turn just before the second lamp goes out, with the valve dry; it finishes".

## Limitations

- The film's visibility under the pump skid is still unknown. If players can't see it, this patch alone won't teach the lesson.
- Film arrival, torch behaviour, phone reach and two-player timing are untested in the game.
- The mock test doesn't exercise the one-stud slack that stops prompt flicker. That code is unchanged.

## Dependencies

- **Integration (Claude):** compare the full stack with live source first. Git also holds R54 fixes marked as not yet in Studio.
- **Optional patches:** `lamp_warning_slow` and `filler_lamp` were included for compatibility only. Their presence in the tested stack is not approval.
- **Lesson approval:** Part 2's switch move, Part 3's briefing and one Play session.

## Next Codex assignment

Both jobs were already assigned. I found no gauge files, and `R53_edit_cam.luau` doesn't have the requested additions yet. If either is under way, finish that version.

### 1. Finish the Edit probe, one short pass
Extend `R53_edit_cam.luau`, read-only, using both existing lists:
- **Booth:** `R53_booth_fix_review.md`, section 1 (rig, materials, marker and glass).
- **Monitor:** `R53_cam07_review.md`, section 1 (screen size, image layout, stamp and static).

**Done when** missing items are reported instead of stopping the probe, the mock test covers complete, missing and duplicate monitors, and row 5 of the Edit session is updated.

### 2. Main job: the job gauges
Follow `R53_hat_axes_review.md`, "Next Codex assignment", sections 1 and 2.

- **Why:** players watch these gauges while working the valves, fan, breakers and header. The inventory lists them as plain parts.
- **Capture:** write and mock-test `R53_edit_gauges.luau`, then add it as row 6 of the Edit session.
- **Sample:** build one worn 1970s housing around the live display, suited to both moving-needle and text-only gauges.
- **Keep live:** never bake in the needle, coloured zones or text.
- **Budget:** one shared mesh, at most 1,500 triangles, one 1024 texture set and no new lights.

**Done when** the probe tests pass and the title, state and needle stay readable at 3 and 8 studs, in dim light and by torch. Mark the size as assumed, and make no variants before live measurements.

### If Game is free in Edit first
Run the existing session in its listed order. For Dosing, row 4 matters most: the film's resting stretch, the approach to the pump and the view under the skid.

**Limits:** scratch and local files only. No Studio writes, uploads, commits or production edits.

## Claude's work

1. Prepare the combined patch against live source, leaving out unapproved optional patches.
2. Run `Level3Checks` in Studio once writes are approved.
3. Judge the torch and film visibility evidence before changing any timing or path.

## Owner decisions

**None are needed for the local work.** Later:

1. **Chinmay:** approve the commit and the combined Studio write.
2. **Chinmay:** choose whether to include the slow lamp warning and the filler lamp change.
3. **Chinmay:** decide whether to move the film's path, only if captures or Play show it is hidden.
4. **Chinmay:** approve the gauge look before any upload or placement.
