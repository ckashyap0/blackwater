# R53 lifecycle proof: lead review

**Verdict: accept the lifecycle harness. Revise the Level3Checks patch before using it.** One of its three checks still can't fail, because my earlier fix instructions were incomplete. Serial reuse across floors is a real but low-risk gap with a one-line fix.

I read the handoff, harness, all three patches and the current source. I ran no tests, `git apply`, Selene or Studio session.

## Against the assignment

| Asked for | Result |
|---|---|
| Harness using the real `CleanupScope`, with connections that stop firing | **Met** |
| Disconnect, teardown, next floor and stage change, for Dose and Scope | **Met** (8 cases) |
| Three removal tests | **Reported as met.** The assertions would catch each removal, but no rerunnable script was kept |
| Separate `Level3Checks` patch | **Partial.** The scope is right, but one check proves nothing (finding 1) |
| Studio checks marked as not run | **Met** |
| No production changes | **Met.** The starting git status shows no changes under `places/` |

## Verified by reading

- **Late messages:** the harness sends old `Done` and `Cancel` messages after a disconnect and on the next floor. After teardown, no listeners remain.
- **Cleanup errors:** these fail the test, because the harness turns `warn` into an error.
- **Stage-jump check:** it uses the real `Debug`, `_SetStage`, `_Publish` and `Enable` route. That release is already in `HEAD`, so this guards existing behaviour rather than proving window v2.
- **Roof Marty check:** it would fail if the `_OnLanding` gate were removed.
- **Patch position:** the hunk's line numbers and context fit on top of the landing patch.

## Findings and corrections

### 1. The "holds still during a cut" check still can't fail

**Where:** `R53_level3checks_followup.patch`, last hunk. **Owner:** Codex.

Marty now has a real position, but `Telegraph` never moves him. It only waits 4 s and then drops (`MartyF3.luau:305`). One step straight after `Force('Hunt')` leaves him in place even without the cut guard. Codex implemented what I asked for; my instruction missed this.

**Fix:** make the drop overdue, then test both sides of the cut:

```lua
mm.stateAt=os.clock()-5
f._cutUntil=os.clock()+5
local pos=mm.pos;mm:Step(.2)
assert(mm.state=='Telegraph' and mm.pos==pos,'Marty acted during a cut')
f._cutUntil=0;mm:Step(.2)
assert(mm.state=='Drop','Marty did not resume after the cut')
```

### 2. A camera cut can use up Marty's 4-second warning

**Where:** `MartyF3.luau:279-283`. **Owner:** Claude.

The cut guard says deadlines slide, but it moves only `until_` and `huntArmed`, not `stateAt` or `huntStart`. If a telegraph is running when Filter 4 is shut, its 4 s can run out during the cut. Marty then drops as soon as players regain their view.

This is a narrow case in existing code, not a fault in Codex's patch.

**Suggested fix:** also add `dt` to `stateAt`, and to `huntStart` when it is set. Test it with an almost-expired telegraph.

### 3. Serial reuse: fix it, but it does not block integration

**Where:** `Level3Windows.luau:49`. This answers Codex's boundary question.

- **Cause:** each floor instance starts at serial 1, so the same player's first window can repeat an old serial.
- **Likelihood:** very low. The old message would have to arrive after the player has loaded the next floor and opened the same job.
- **Effect:** a late `Cancel` closes the new window. A late `Done` closes it too, and passes only if the old answer also matches and the time and range checks succeed.

**Fix:** continue from the player's last serial. The server sets this attribute, and I found no code that clears it.

```lua
self._serial=math.max(self._serial,player:GetAttribute('EHL3TaskSerial') or 0)+1
```

### 4. The roof Marty check skips his real departure

It sets `npc.Parent=nil` directly, so it tests the gate but not `_NpcStep`. With the fixture's empty crew, move `f._metAt` back past `Config.Arrival.LeaveAfter` and call `f:_NpcStep()`. Assert that he has left and `MartyLeftAt` is set. Nearby or watching players still need a playtest.

## Reported by Codex, not rerun

- The original 15 cases per job and the 8 new cases pass.
- Each of the three removals fails its matching assertion.
- All three patches apply in order to `45caa13`.
- Selene output is unchanged, with four existing warnings. `check_safety` passes on 104 lobby and 264 game scripts.

## Limitations and dependencies

- Lua mocks do not prove Roblox signal order, attribute replication or two-player behaviour.
- The new checks need window v2 and the landing patch. The roof check also needs landing Marty back in the Studio template.
- Changes to `Level3Checks` in the landing patch may stop the follow-up from applying. Fold the two together at integration.
- Findings 2 and 3 of the [previous review](R53_dosing_scratch_checks_review.md) are still open in the landing patch: an old talk opening the passage, and an idle player blocking chases.

## Owner decisions

- **Needed now:** none for local work.
- **Before installation:** approve the combined Studio write already described in the previous review.

## Work that can proceed locally

**Claude**
1. Integrate window v2 now, then add the serial fix when its test is ready.
2. Fix the cut timers (finding 2) and the two open landing findings.
3. Write Dosing Part 1.

## Next Codex assignment: close the two test gaps

**Goal:** make every new check able to fail, and prove the serial fix.

1. **Revise `tasks/R53_level3checks_followup.patch`** with findings 1 and 4. Leave the stage-jump check as it is.
2. **Draft `tasks/R53_window_serial.patch`** on top of window v2, containing only the serial line.
3. **Add a repeated-serial case** to `R53_window_lifecycle_test.lua` for Dose and Scope:
   - Open a window, destroy the floor, then open the same job as the same player on a new instance.
   - Send the old `Cancel`, then the old `Done` with a correct answer and valid timing.
   - Neither may change the new window. The new serial must still finish the job once.
4. **Save the removal tests** as `tasks/R53_window_removal_test.py`. It should work only on temporary copies, confirm that each edit matched exactly once, and check for the expected assertion message.

**Done when:**
- the repeated-serial case fails on v2 and passes with the serial patch
- both harnesses pass with the serial patch
- all three removals fail for the expected reason from one command
- all four patches apply in order to a fresh copy of `HEAD`: landing, window v2, serial, checks
- Selene shows no new problems and `check_safety` passes
- the `Level3Checks` changes are still marked **not run**

**Limits:** no Studio writes, commits or production edits. Do not change `MartyF3`, `Level3Floor`, `JobWindow` or the landing patch. Do not repeat the existing 23 cases as new work.

**Then:** if Studio is open in Edit mode, run the prepared [pipe snapshot](R53_work_pipe_probe_v2.md) and continue with the BigPlant, Entry and HallFill2 verdicts. If it is closed, stop after this assignment.
