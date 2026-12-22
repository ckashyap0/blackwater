# Filter 4 camera cut | 22 December

[Fifth patch](R53_marty_cut.patch) for Claude to review after landing, window v2, serial and Level3Checks follow-up. Only MartyF3 and Level3Checks change in the patch. All five applied in order to a fresh archive of 45caa13. Production files and the first four patches are unchanged.

The first Step that observes a cut records the clock. The first unblocked Step restores elapsed deadlines once. A pending telegraph instead restarts its four-second warning with a new MF3TeleAt, retaining the drop spot and hunt count. Touch reports are ignored during cuts, before that first resumed step, and while suspended. The scheduled Kill sequence is unchanged.

## Scratch results

The [Lua harness](R53_marty_cut_test.lua) loads the actual module, mechanically adapting compound assignments, iteration and continue for texlua. It mocks the clock, vectors, player observations, network events, navigation and kill outcome. It uses the real Step, hunt logic, state transitions and touch handler. Run `texlua tasks/R53_marty_cut_test.lua PATH_TO_SCRATCH_MartyF3.luau` after patch five. Append a case name to isolate it.

| Case | Four patches | Five patches |
|---|---|---|
| early and late warning | Both lost the warning | Both restarted once, retained the spot and dropped after four seconds |
| grace | Catch during remaining grace | Rejected during grace, accepted afterward |
| touch | Accepted during cut | Rejected during cut and suspension, accepted afterward |
| unchanged | Passed | Passed |
| hunt, search, limits | Not rerun separately on baseline | Passed, including two cuts in one hunt and the 55 and 61 second boundaries excluding held time |

Selene reported the same six warnings before and after. Safety checks passed with 104 lobby and 264 Game scripts. The window removal runner now defaults to 45caa13. Its explicit `--base 45caa13` run passed both harnesses and detected all three removed releases.

**Level3Checks not run.** Neither Studio bridge had a session. The revised fixture checks a new warning stamp and simulates elapsed times on both sides of four seconds. Verify the actual lamps, heartbeat, touch timing and full warning in a coordinated Play session. The server observes the cut at the floor step cadence, so the held interval is measured between observed transitions.
