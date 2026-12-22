# Window serial regression | 22 December

Both Dose and Scope reproduced the stale Cancel bug on window v2. When a player opened the same job on another floor instance, the new window reused serial 1. [The single-line serial patch](R53_window_serial.patch) advances past both the floor counter and the player's last server-assigned serial.

Run `python tasks/R53_window_removal_test.py` from the repository. The runner archives HEAD into a temporary directory. At 45caa13 it applied landing, window v2, serial and checks in order. It verified the expected failure on v2 separately for each job before applying the fix.

- The [lifecycle harness](R53_window_lifecycle_test.lua) now checks the same player reopening the same job across instances. Old Cancel and correctly answered Done messages left both new jobs open. Sending the current answer twice produced exactly one completion per job.
- The earlier 30 release and eight lifecycle cases still passed. Removing the disconnect, teardown or stage release individually tripped the expected assertion each time.
- Selene output matched the pre-serial baseline, including the four existing unused parameter warnings. Safety checks passed on 104 lobby and 264 game scripts.

**Studio tests not run.** The [development checks](R53_level3checks_followup.patch) now make a drop overdue and require it to stay paused during the cut and resume afterward. They exercise actual landing departure through _NpcStep and verify MartyLeftAt before allowing the roof spawn. The stage-jump check is unchanged. These tests do not establish that the entire warning interval survives a cut. Claude retains the timing question.

Studio was closed. No production source, landing patch, window v2 patch or live place changed.
