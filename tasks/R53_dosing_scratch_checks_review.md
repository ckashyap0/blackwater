# R53 window and landing patches: lead review

**Verdict: the window patch is accepted for integration. The assignment is only partly met.** I found no conflict between the two patches, R54 and the production code. However, the landing patch quietly disables one existing Level3Check, and the handoff missed it. The disconnect, stage-change and teardown tests are also thin.

I had file reading and search only. I ran no tests, `git apply`, Selene or Studio session.

## Against the assignment

| Asked for | Result |
|---|---|
| Check both patches together against R54 | **Partial.** Codex reports that they apply in order to `45caa13`. No combined behaviour was tested |
| Check against existing Level3Checks | **Partial.** The window calls are compatible, but "no changes needed" is wrong once the landing patch is in (finding 1) |
| Add complementary disconnect, stage and teardown tests | **Partial.** Each has one short case per job in the basic harness |
| Leave production files alone | **Met.** `Level3Windows` is still unpatched in the checkout |

## Verified by reading

- **Earlier corrections are in.** A matching `Done` now always frees the job. An idle holder can be replaced after 120 s or beyond 20 studs. Only a wrong answer shows the wrong-answer message.
- **No file overlap.** The window patch changes only `Level3Windows`, which the landing patch does not touch.
- **R54's chase limit survives.** The landing patch does not change the 55 s and 61 s limits in `MartyF3.luau:540` and `:556`.
- **The existing window checks still fit.** Their stand-in player still gets `NeedWindow`, and a `Done` with no lock is still ignored.
- **Teardown order is safe.** `CleanupScope` runs last-in, first-out. Attributes clear first, then locks, then connections.
- **Stage-change release is a safety net.** In normal play, neither stage can advance until its window job has passed. Only the debug stage jump reaches this path, so disconnect and teardown matter more.

## Findings and corrections

### 1. The landing patch makes the "holds still during a cut" check meaningless

**Where:** `Level3Checks.luau:178-182`. **Owner:** Claude.

- **Today:** the first step opens the passage, so `Force('Hunt')` gives Marty a position to compare.
- **With the patch:** the floor stays in Arrival. `_StartTelegraph` returns early (`MartyF3.luau:359`), so his position stays `nil`. The check compares `nil` with `nil` and always passes.

**Fix:** after the 20 arrival steps, call `f:_OpenPassage()`, then `Force('Hunt')`. Assert that the state is `Telegraph` and the position is not `nil` before testing the cut.

### 2. An old Floor 3 talk can open the passage immediately

**Where:** `Level3Floor.luau:343-353`, `:806`. **Owner:** Claude.

`Stop` clears `EHMartyTalkedL3A` but not `EHMartyTalkAt` or `EHMartyTalkSet`. I found no code that clears those two. If a player's last talk was `L3A`, the next Floor 3 in that server treats it as finished and skips the briefing.

This will most likely affect repeated debug visits during playtests. A normal new run probably replaces the old talk at the gate, but I did not confirm that.

**Fix:** ignore any talk that started before this floor's `ActivatedAt`.

### 3. One idle player can cancel every chase

**Where:** `Level3Floor.luau:363-370` and the new `_OnLanding` check. **Owner:** Claude.

Landing Marty stays while any living player is within 25 studs or can see him. The patch keeps roof Marty away for that whole time. One idle teammate at the landing could therefore remove both hunts.

**Suggested fix:** if he is still there, remove him during the FanStart camera cut, before the first hunt stage. First confirm that the cut takes over every player's view.

### 4. The briefing reaches more than one player

`R53_dosing.md` says only the player who talks to Marty hears him. In fact, `ElevatorService.luau:946-960` starts the talk for everyone within 160 studs who is not already in one.

Correct the spec and playtest item 11. Keep the pump tag for late or distant players.

### 5. The lifecycle tests have gaps

The harness checks that the lock, task and listener clear. It does not cover:

- a teammate taking over after a disconnect
- late `Done` or `Cancel` messages after a disconnect, stage change or teardown
- the real `CleanupScope`; the mock drops connections, so disconnection is never tested
- a second floor reusing the same `Level3Task` remote
- the real `Level3Floor:_Publish` route into `Enable`

These are test gaps, not known faults in the patch.

## Reported by Codex, not rerun

- The first draft fails on an early `Done`. Version 2 passes 15 scenarios for each job, and the harness does list 15.
- Selene is clean on `Level3Windows`, and `check_safety` passes on 104 lobby and 264 game scripts.

## Limitations and dependencies

- Lua mocks cannot prove Roblox signal timing, replication or prompt behaviour. The two-player session is still required.
- **Studio is behind git on R54.** `R54_motion.md` lists `ClientMotion`, `ReviveService`, `MartyF3` and `MartyFloor4` as not installed. Compare Studio with `10c1e1b` before pushing them.
- **`MartyF3` carries two changes.** It holds both the R54 chase fix and the landing gate, so install one combined version.
- **The landing scripts and the Marty model go in together.** Without the model, the passage opens at once and the updated checks fail.
- **The coordination board is out of date.** Row 2 still says "Waiting", but the source sync is in git.

## Owner decisions

- **Needed now:** none for local work.
- **Before installation:** approve one Studio write covering the R54 files, both patches, the landing Marty and the pump tag.
- **Only if the FanStart fix fails:** decide whether an idle player at the landing may suppress the chases.

## Work that can proceed locally

**Claude**
1. Integrate window version 2 without waiting for the new tests.
2. Correct findings 1 to 4 in the landing patch and spec.
3. Write Dosing Part 1 on top.

## Next Codex assignment: window lifecycle tests

**Goal:** prove that no Floor 3 window job survives a disconnect or teardown, and that old messages do nothing.

1. Create `tasks/R53_window_lifecycle_test.lua`. Leave the existing harness unchanged and do not repeat its cases.
2. Load the patched `Level3Windows` and the real `CleanupScope`. Mock connections must stop firing once disconnected.
3. Test Dose and Scope for:
   - **Disconnect:** A leaves, B opens and finishes, and A's late `Done` and `Cancel` change nothing.
   - **Teardown:** destroy the real scope with a window open. The task, lock and all listeners clear. Late remote, life-state and leaving events do nothing, and a second destroy is safe.
   - **Next floor:** a new instance reuses the remote. A message with an old, non-matching serial does nothing, and each new message is handled once.
   - **Stage change:** move the stage with a window open, then send the old correct answer. It earns no progress.
4. Prove that the tests catch faults. In scratch copies, separately remove the leaving release, the teardown release and the stage release. At least one test must fail each time.
5. Draft `tasks/R53_level3checks_followup.patch` on top of the landing patch, changing only `Level3Checks`:
   - the finding 1 fix
   - one check that a debug stage jump clears a planted window lock through the real `_Publish`
   - one check that roof Marty does not spawn while landing Marty is present, then can once he has gone; use a stubbed crew and a spy on `_SpawnOverhead`

**Done when:**
- the new and existing harnesses pass on version 2
- all three removal tests fail as expected
- all three patches apply in order to a fresh copy of `HEAD`
- Selene shows no new problems and `check_safety` passes
- the report marks the Level3Checks additions as **not run** until Studio is available

**Limits:** no Studio writes, commits or production edits. Do not change `Level3Floor`, `MartyF3`, `JobWindow` or the window patch. Report any fault found instead of fixing it.

**Then:** when Studio is available, resume the open pipe paint and overheads assignment in `R53_overheads_review.md`. Do not repeat the HallRack measurements.
