# R53 server follow-up: lead review

**Verdict: accepted as a scratch draft. Make one correction before it is installed.** The chase needs no second patch. The window patch fixes the downed-holder lock, but a job can still get stuck when the server rejects a finished answer.

I had file reading and search only. I read the patch, handoff and current source, but ran no tests, `git apply` or Studio session. I could not open the local test harness.

## Against the assignment

| Asked for | Result |
|---|---|
| Check for existing fixes first | **Met.** The chase fix was found and not duplicated |
| Clear ownership | **Met.** The claim is scratch only. `R54_motion.md:54` assigns the open window faults to the Dosing work, so Claude integrates |
| Separate scratch patch on top of the landing changes | **Met.** It changes only `Level3Windows`, which the landing patch does not touch |
| No live edits | Reported. The checkout's `Level3Windows` is still unpatched |

## Verified by reading

- **The chase is bounded.** After 55 s, seeing a player no longer restarts the hunt (`MartyF3.luau:540`). Any search ends by 61 s from the hunt start (`:556`).
    - The landing patch does not touch these lines.
    - Marty can still catch someone during those last 6 s.
- **Alive is set before both jobs.** `InteractionService` allows only `Alive` by default and checks it before `canUse` (`:69`, `:197`). Neither job overrides this.
- **Reopening after a normal close works.** Close sends `Cancel` with the window's own serial, which the patch accepts. The server then clears `EHL3Task`, so the next open reaches the client.
- **An old response cannot affect the next holder.** `Done` and `Cancel` both check player and serial.
- **Teardown is safe.** Stage changes, leaving and floor cleanup all release the lock and its listener.
- **Existing `Level3Checks` calls should still pass.** Their stand-in player returns before the new life check.

## Corrections

### 1. Release the job when a `Done` is rejected

This fault predates the patch and is already noted at `R54_motion.md:34`. The patch does not fix it.

- **Cause:** the client closes its window after sending `Done`, whatever the server decides, and sends no `Cancel` (`JobWindow.luau:88-95`). If the server rejects the answer, the lock and `EHL3Task` both stay.
- **Player sees:** the success sound plays, but the job is not done. Pressing the prompt again sets `EHL3Task` to the same value, so no window opens. Teammates get "Busy".
- **Impact:** it is rare, but it can block a solo run at the dosing pump. Triggers are an answer within 0.6 s, being out of range, or a suspended run.

**Fix in `_OnTask`:**
1. Check lock, player and serial first, and ignore any mismatch.
2. After that, every rejection must call `_Release(id)`.
3. Show the "That's not right" message only for a wrong answer.

Keep this on the server. `JobWindow` is shared with Floor 4.

### 2. Free a job held by an idle player

Floor 4 releases a job after 120 s, or when the holder is more than 20 studs away (`Level4Floor.luau:466-468`). Floor 3 has no such limit, so one idle player can block the crew.

**Fix in `_CanOpen`:** when another player tries the job, release the old lock if it passes either limit. This needs no edit to `Level3Floor`, which Claude has claimed.

### 3. Correct the record

- **Downed holder:** my earlier review overstated this. The client normally cancels when its player goes down (`F3WindowController.luau:157`). The patch is still worthwhile when that message is late or lost.
- **Studio status:** the handoff calls chase delivery "unverified". `R54_motion.md:53` and the latest commits say the final chase fix is **not in Studio yet**.

## Reported by Codex, not rerun

- Both patches apply in order to a copy of `45caa13`.
- Selene is clean on `Level3Windows`, and `check_safety` passes on the combined copy.
- The mock-player harness passes for both jobs. Its listed cases do not include a rejected `Done` followed by a reopen.

Mock players cannot prove Roblox signal timing or replication. That needs the two-player session.

## Dependencies

| Work | Waits on |
|---|---|
| Revised window patch | Nothing |
| Integration (Claude) | Revised patch. Can go in beside the landing patch and Dosing Part 1 |
| Studio install | Owner approval, and a check that Studio has not moved on |
| Final sign-off | Two-player Play session |

**Add to the two-player session:** a rejected `Done` followed by a reopen, and a teammate taking over from an idle holder.

## Owner decisions

- **Needed now:** none.
- **Later:** approve the Studio write for the window patch and the pending R54 fixes. I recommend installing them before the shared playtest, so one session covers both.

## Next Codex assignment: window release, version 2

**Goal:** no Floor 3 window job can stay locked after its window closes or its holder goes idle.

1. Revise `tasks/R53_window_release.patch` with corrections 1 and 2. Change only `Level3Windows`.
2. Make the mock client match the real one: it opens a window only when `EHL3Task` **changes**, and it closes after `Done` without sending `Cancel`.
3. Test both jobs for:
    - a `Done` that is too early, out of range, wrong, or sent while suspended, each followed by a reopen and a correct finish
    - a takeover after 120 s, and one after the holder moves beyond 20 studs
    - no takeover from an active, nearby holder
    - the old holder's late `Done` and `Cancel` having no effect
    - all the original cases
4. Save the harness as `tasks/R53_window_release_test.lua` so Claude can review and rerun it.
5. Update `R53_work_server_followup.md` with the results and the Studio status.

**Done when:** the rejected-`Done` test fails on the current patch and passes on the new one. Both patches must apply in order to a fresh copy of `HEAD`, with Selene and `check_safety` clean.

**Limits:** no Studio writes, commits or production source edits. Leave `MartyF3`, `Level3Floor`, `JobWindow` and Floor 4 alone.

**Then:** resume the open pipe paint and overheads assignment in `R53_overheads_review.md`. Do not restart the HallRack measurements.

**Claude, meanwhile:** check the landing patch in scratch, then write Dosing Part 1. Close row 2 on the coordination board, since the source sync is already in git.
