# R53 Filter 4 camera cut: lead review

**Verdict: accept the design, with one small revision before integration.** The patch does what was assigned. Marty can still move and catch someone while the screen is black after the cut, and players lose spawn protection during it.

I also found an older fault: the hall lamps barely show Marty's warning flicker. That is the next Codex job.

I read the handoff, patch, harness, earlier patches and current source. I had no way to run anything, so I ran no tests, `git apply`, Selene or Studio session.

## Against the assignment

| Asked for | Result |
|---|---|
| Restart the warning once, same spot, same hunt count | **Met** |
| Slide chase and search clocks, leave `Kill` alone | **Met** |
| Reject touches during a cut or suspension | **Met** |
| Harness loads the real `MartyF3` | **Met.** Syntax changes are mechanical. Crew, sight, movement and kill outcome are stubbed |
| Required test cases | **Met**, with one gap (finding 3) |
| Cut check expects a restarted warning | **Met**, marked not run |
| Base commit option on the removal runner | **Met.** Defaults to `45caa13` |
| No production edits | **Met.** Git status shows nothing changed under `places/` |

## Verified by reading

- **Warning effects do not overlap.** The Filter 4 cut holds Marty for 5.3 s and the old effects last 4 s, so they finish first.
- **His pose resets.** The pre-drop curl is timed from `MF3TeleAt`, so the new stamp clears it.
- **Only the Filter 4 cut matters in normal play.** The fan cut comes before any hunt is armed, and he is hidden for good before the payoff cut. No more multi-cut tests are needed.

## Corrections to the fifth patch

### 1. Marty resumes while the screen is still black
**Where:** `Cinematic.luau:232-237`, `Level3Floor.luau:797`.

The server cut ends as the client returns the camera. The client then waits 0.15 s and takes 0.35 s to fade in. During a hunt he can cover about 7 studs in that time and make a catch. A restarted warning also loses up to half a second of visibility.

**Fix:** in `MartyF3`, keep holding until 0.5 s after `floor._cutUntil`. Use the same test in `Step` and the touch handler. Leave `Floor:InCut()` alone, because jobs use it too.

### 2. Spawn protection runs out during the cut
**Where:** `MartyF3.luau:227-242`.

Someone revived just before the cut loses about 5 of their 10 protected seconds. My last assignment named grace in its goal but left this timer off the list.

**Fix:** add the held time to each `_grace` entry that was still active when the hold began.

### 3. One claimed protection is untested
The handoff says touches are ignored before the first resumed step. The code does this, but the `touch` test never calls `Step` during its cut, so `_cutHeldAt` is never set. Removing that guard would still pass.

**Fix:** step during the cut, end it, send a touch before the next step, and expect a rejection.

### 4. The Studio check may fail falsely
It compares two `MF3TeleAt` stamps made in the same instant. I could not confirm that the server clock advances between them.

**Fix:** set `MF3TeleAt` to an old value before resuming, then check that it changed.

## New finding: the lamp warning is mostly invisible

**Where:** `FiltrationController.luau:208`, `:229`; `MartyF3Client.luau:285-290`. This is existing code, not a fault in the patch.

- `FiltrationController` rewrites every high-bay lamp's brightness each frame, which wipes out the warning's dip.
- The warning code then sees an unexpected brightness and drops that lamp for the rest of the warning. A high bay therefore dips for one frame at most.
- After the Filter 4 cut, the hall is also in the Power blackout, with high bays at 5%.

Lamps outside the high bays can still flicker. I don't know how many are near a typical drop spot. Sound still plays, but much of the visible warning is missing.

## Reported by Codex, not rerun

- Warning, grace and touch cases fail on four patches and pass on five. The no-cut case passes on both.
- Hunt, search and the 55 s and 61 s limits pass on five patches. They were not run on the baseline.
- All five patches apply in order to `45caa13`.
- Selene shows the same six warnings, and safety checks pass on 104 lobby and 264 game scripts.

## Limitations and dependencies

- Mocks do not prove replication, fade timing or real touch timing.
- `Level3Checks` has never run with these patches. It also needs landing Marty back in the Studio template.
- A catch that starts just before the cut still plays through it. Check how that looks in Play.
- Integration order stays landing, window v2, serial, checks, then cut. The two landing faults are still Claude's.

## Owner decisions

- **Needed now:** none.
- **Before installation:** approve the commit and the combined Studio write.
- **At the playtest:** judge whether the full warning after the cut feels right, and whether the blackout warning is clear enough.

## Work that can proceed locally

**Claude**
1. Fix the two landing faults: an old talk opening the passage, and an idle player blocking chases.
2. Integrate window v2 and serial, then write Dosing Part 1.
3. Integrate the cut patch once it is revised.

## Next Codex assignment: make Marty's warning visible

**Goal:** players can see the lamps warn them before he drops, and the cut never costs them a fair chance.

**A. Finish the cut patch.** Make corrections 1 to 4 in the existing patch and harness. Add cases for the 0.5 s hold and for spawn protection across a cut.

**B. Draft `tasks/R53_lamp_warning.patch`.** Change only `MartyF3Client` and `FiltrationController`.
1. Give each high-bay lamp one brightness writer. `FiltrationController` should multiply base, hall power and a warning dip supplied by `MartyF3Client`.
2. Leave other lamps on the current path. Check every user of `lampSet` and `lampK`, including the scare cues.
3. Clear all dips when the warning ends, the floor is removed or the client stops.
4. Keep the current dip level and the limit of three changes a second. With `EHReduceMotion` or `EHReduceFlashing` on, use one slow, steady dim.
5. Add no lights, instances or per-frame floor scans.

**C. Test the real source in scratch.** Show that:
- a high-bay dip lasts until the next change, and fails to on current code
- a blackout starting mid-warning still takes effect
- brightness returns exactly to normal afterwards

If the local functions cannot be loaded without copying their logic, report that.

**Done when:**
- both patches apply in order after the first four
- Selene shows no new problems and `check_safety` passes
- `tasks/R53_work_lamp_warning.md` records the results and marks the in-game look as **not verified**

**Limits:** no Studio writes, commits or production edits. Do not change the blackout level, warning length or sounds.

**If Studio opens in Edit mode:** take the prepared pipe snapshot first. Then count the enabled lamps outside `HighBays` within 70 studs of several likely drop spots, to show how much warning remains in the blackout.
