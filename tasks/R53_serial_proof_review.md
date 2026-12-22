# R53 serial proof: lead review

**Verdict: accept.** The serial patch, repeated-serial tests, removal runner and revised development checks all meet the assignment. Window v2 plus serial is ready to integrate.

Two follow-ups:
- The new cut check must change when the warning timer is fixed.
- My earlier advice for that timer fix was incomplete.

I read the handoff, harnesses, patches and current source. I had no way to run anything, so I ran no tests, `git apply`, Selene or Studio session.

## Against the assignment

| Asked for | Result |
|---|---|
| Serial patch with only the serial line | **Met** |
| Same player, same job, new floor, for Dose and Scope | **Met.** Old `Cancel` and `Done` are both sent with the correct answer and valid timing |
| New serial finishes the job once | **Met.** The harness counts `_Finish` calls across two sends |
| One command for all removal tests | **Met.** It uses a temporary copy, requires one match per edit and looks for the expected assertion |
| Cut check that can fail | **Met.** Without the cut guard, the overdue drop would happen and fail the check |
| Roof check uses the real departure | **Met.** It calls `_NpcStep` and checks `MartyLeftAt` |
| Studio checks marked not run | **Met** |
| No production edits | **Met.** The starting git status shows nothing changed under `places/` |

## Verified by reading

- **The serial fix is sound.** Only the server code writes `EHL3TaskSerial`, and nothing clears it. The client copies it when a window opens (`JobWindow.luau:39`).
- **The windows can go in first.** Window v2 and serial touch only `Level3Windows`, which the landing patch does not change.
- **The v2 failure proof covers `Cancel` only.** That assertion stops the run before the old `Done` is sent. The handoff says this accurately, and no extra test is needed.

## Findings and corrections

### 1. The new cut check locks in the shortened warning
**Where:** `R53_level3checks_followup.patch`, last hunk.

It expects Marty to drop on the first step after the cut. That matches today's code and my instruction. It will fail once the warning restarts properly (finding 2), so change both together.

### 2. Sliding `stateAt` alone will not restore the warning
**Where:** `MartyF3.luau:279-283`. This corrects my previous review.

- Clients play the lamp stutter and heartbeat once, when `MF3TeleAt` changes (`MartyF3Client.luau:1274`).
- His pre-drop curl is also timed from `MF3TeleAt` (`:188-190`).
- If only the server timer slides, players return to a curled Marty and miss the warning effects.

**Fix:** on the first step after a cut, restart the telegraph. Reset `stateAt` and stamp a new `MF3TeleAt`, so players get the full 4 seconds.

### 3. A catch can land during a camera cut
**Where:** `MartyF3.luau:84-93`.

The `MartyF3Touch` handler never checks `InCut()`. The cut locks player movement, and Marty stays in `Hunt`. If he stops just outside his 4-stud reach, a client can still report a touch at up to 4.5 studs, and the server accepts it.

The distance window is narrow. The timing is plausible, because hunt 1 is armed during Filter 4 and shutting Filter 4 starts the cut.

**Fix:** reject touches while `InCut()` or `IsSuspended()` is true.

### 4. Chase clocks also run during the cut
`huntStart` does not slide, so a cut can use up the 2-second landing grace. The lost-sight, search and chase-length timers run down too.

### 5. The removal runner stops working after integration
It always archives `HEAD` and applies all four patches. Once any of them is committed, `git apply --check` will fail.

**Fix:** add an optional base commit, defaulting to `45caa13`. After integration, run the two Lua harnesses directly on the checkout.

## Reported by Codex, not rerun

- v2 fails on the stale `Cancel` for each job, and the serial patch fixes both.
- The 30 release cases and eight lifecycle cases pass. All three removals are caught.
- All four patches apply in order to `45caa13`, which is still the tip of `main`.
- Selene output matches the pre-serial baseline, with four existing warnings. Safety checks pass on 104 lobby and 264 game scripts.

## Limitations and dependencies

- Lua mocks do not prove Roblox signal order, replication or two-player behaviour.
- The revised `Level3Checks` have never run. They need the landing patch, and landing Marty must be back in the Studio template.
- Two landing patch faults remain open: an old talk can open the passage, and one idle player can block every chase. See findings 2 and 3 of the [scratch checks review](R53_dosing_scratch_checks_review.md).

## Owner decisions

- **Needed now:** none for local work.
- **Before installation:** approve the commit and the combined Studio write.
- **At the playtest:** confirm that a full warning after the Filter 4 cut feels right.

## Work that can proceed locally

**Claude**
1. Integrate window v2 and serial into the local files.
2. Fix the two open landing faults, and fold the `Level3Checks` changes into that patch.
3. Write Dosing Part 1.
4. Leave the cut timers to Codex, then review and integrate that patch.

## Next Codex assignment: make the Filter 4 cut fair

**Goal:** a camera cut never shortens Marty's warning, uses up a player's grace or allows a catch.

This moves the scratch draft from Claude to Codex. Claude still owns `MartyF3` in production.

1. **Draft `tasks/R53_marty_cut.patch`** on top of the four existing patches. Change only `MartyF3` and `Level3Checks`:
   - **Telegraph:** restart it once after the cut, with a new `stateAt` and `MF3TeleAt`. Keep the same drop spot and do not increase `hunts`.
   - **Other states:** slide `stateAt`, `huntStart` and the active chase and search deadlines by the time held. Skip unset values, and leave `Kill` alone.
   - **Touch:** reject it during a cut or suspension.
2. **Update the cut check.** After the cut he must still be in `Telegraph` with a new `MF3TeleAt`. He drops only after another 4 seconds.
3. **Add `tasks/R53_marty_cut_test.lua`,** which loads the real `MartyF3` source. Cover:
   - a cut starting early and late in the telegraph
   - a cut just after the drop, with the 2-second grace preserved
   - a cut during `Hunt` and during `Search`
   - a touch during the cut (rejected) and a valid touch afterwards (accepted)
   - two cuts in one hunt
   - no cut, with timing unchanged
4. **Add the base commit option** to the removal runner.

If `MartyF3` needs more than mechanical syntax changes to load, report that. Do not test a hand-copied version of its logic.

**Done when:**
- the early-warning, grace and touch cases fail before the patch and pass after it
- the no-cut case passes both before and after
- the 55 s chase and 61 s search limits still hold, not counting time spent in a cut
- all five patches apply in order to `45caa13`
- Selene shows no new problems and `check_safety` passes
- the `Level3Checks` changes are still marked **not run**

**Limits:** no Studio writes, commits or production edits. Do not change `MartyF3Client`, `Level3Floor` or the four existing patches. Do not add more window cases.

**If Studio opens in Edit mode:** take the prepared [pipe snapshot](R53_work_pipe_probe_v2.md) first, then give BigPlant, Entry and HallFill2 their verdicts. That is the next visible improvement on this floor and depends only on Studio access.
