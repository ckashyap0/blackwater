# Landing hat rail, final offline pass: lead review

**Verdict: accept, and stop offline hat work.** The two patch fixes, the new tests, the source scripts and the handoff corrections are all in place. The next hat step is fitting one hat in Studio, after owner approval.

I read the handoffs, patch, test, kits, saved v3 outputs and current git source, and viewed the 8-stud render. I ran nothing: no tests, Blender, `git apply`, Selene or Studio.

## Against the assignment

| Asked for | Result |
|---|---|
| Missing wet template: tint the baked surface, restore it, log once | **Met** (`R53_hat_wet.patch:22-29`) |
| Failed preload reported through the callback status | **Met** (`:50-59`) |
| Test the fallback, failed preload, tint, dry detachment and restore | **Present** |
| Abort during the swing through the real guard | **Present.** It loads `guard`, `finish` and `abort` from `F3Anomalies.luau` |
| Pose, crop and placement scripts in `kits/`, free of `out/` | **Met by reading** |
| Rebuild reproduces `placements.json` | **Reported.** I couldn't see the rebuilt files |
| Handoff corrections | **Met.** All five are in |
| No production changes | **None visible under `places/`**, but the git status I was given was cut short |

**Reported by Codex, not rerun:** nine mock sequences, byte-identical placements and wet roughness, four crop comparisons, Selene, and the safety check (104 lobby and 264 game scripts).

**My checks, by reading and hand calculation:**
- Patch context and line counts match the current git `Hats.luau`.
- Cleanup restores the dry surface before the saved colours, so both wet paths undo correctly.
- The mid-swing angle at 0.375 seconds is about 0.235 radians, so the test's 0.2 threshold is valid.
- The placement table matches the saved JSON to its printed precision.
- The five poses and the wet roughness formula match the saved v3 script.

## Verified findings

None of these blocks the trial fit.

1. **The rebuild claim doesn't cover the rail itself.**
   - Only the placements and wet roughness were compared with accepted v3. The crop check compares each map with its own source atlas.
   - The rebuilt FBX and four rail maps are therefore not shown to match v3.
   - **Rule:** upload the accepted files in `out/r53_hat_v3`, not a fresh rebuild.

2. **The scripts still can't be rebuilt from git alone.**
   - The hat kits and `works_finish.py` are untracked. `framework/review.py`, which the crew script uses, has uncommitted changes.
   - The Room 2 hat FBX and maps sit in Downloads, with no hashes in the handoff.

3. **The rebuild steps omit the reimport check.** The crop script writes `verify_rect.py`, but the handoff never says to run it. The saved v3 log does show a pass.

4. **Wet map warnings appear only in Studio.** `ctx.log` prints nothing in a live game (`F3Anomalies.luau:30`). That suits this effect, but a clean live console proves nothing about the map.

5. **Small test gaps remain.** A template that exists but can't be cloned is untested, as are hats made of several meshes. Neither justifies another pass.

## Visual quality and cost

- **No new art this pass.** At 8 studs the hats still read as pale ovals. Judge them in the real landing light.
- **Cost is unchanged:** 20,832 triangles solo and 41,484 with four or more players, before the wet floor parts. The wet state adds one 512 map.

## Corrections to the documents

- **`R53_work_hat_close.md`:**
  - limit the rebuild claim to placements and wet roughness
  - name `out/r53_hat_v3` as the upload source
  - add the `verify_rect.py` step
  - list SHA-256 hashes for the Room 2 inputs and accepted v3 files
- **`R53_coordination.md`, row 3:** change to "Reviewed, valve correction pending".
- **`WHO_IS_ON_WHAT.md`, Dosing Part 1:** change "Scratch checks passed" to "Valve correction pending".

## Limitations

- Import axes, wall fit, `Hook1` side, live hat version and colour, and the wet look are unmeasured.
- The mock skips the drip, footprints, real loading and streaming.
- I didn't look up Roblox behaviour in this session.

## Dependencies

- **Document corrections:** none.
- **Hat capture:** Game open in Edit and free, after the pipe and lure captures.
- **Trial fit and swap:** the capture, Claude's check with Ryan, then owner approval. Install the wet patch with the new hats, not before.

## Next Codex assignment

### 1. Main job: correct the Dosing Part 1 valve
**This is still open and blocks integration.** `R53_dosing_part1.patch:130` still locks a dry valve whenever the second lamp is off. Follow `R53_dosing_part1_review.md`, "Next Codex assignment", section 1:

1. Make the valve depend only on the dose being set and the film not covering it. Keep the objective latch.
2. Correct the `Level3Floor` header comment.
3. Add the four listed test cases and the `Level3Checks` case.
4. Reapply the full stack. Rerun the Dosing and booth tests, Selene and the safety check.
5. Correct the Dosing handoff.

**Done when** a dry valve is usable with the second lamp out, a covered valve is locked, and the objective stays steady in both.

### 2. One page for the next Edit session
Several captures are waiting on the same Studio access. Write `tasks/R53_edit_session.md`, linking to existing instructions rather than repeating them. For each step give the command, output file, shots and stop condition, in this order:

1. Pipe snapshot
2. Lure lamp, switch and pump faces, including the check for visible parts under skipped ones
3. Hat rail, with one front and one side shot
4. `Reach1` path and resting length, with a view from the pump at eye height
5. The three CAM 07 image IDs and the booth glass

### 3. Hat document corrections
Make the corrections above in the same pass. No rebuild and no further hat review.

**Limits for all three:** scratch and local files only. No Studio writes, uploads, commits or production edits.

**If Game is free in Edit first:** take the captures in that order before writing the page.

## Claude's work

- Review `R53_work_cam07.md`. I found no review of it in `tasks/`.
- Check the changed Dosing lines, then prepare integration against live source.

## Owner decisions

**None are needed for the local work.** Later:

1. **Chinmay:** whether to commit the untracked kits and `review.py`. I recommend it, because the source currently exists only in this working tree.
2. **Chinmay and Ryan:** the hat look, including white hats if the live ones are another colour.
3. **Chinmay:** the upload, one-hat trial fit and full swap.
4. **Chinmay and Ryan:** whether a hat may turn wet in view. I still recommend waiting until the player looks away.
