# Window lifecycle | 22 December

The [new harness](R53_window_lifecycle_test.lua) ran against the v2 Level3Windows module and the repository's CleanupScope. Connections stop dispatching on Disconnect. The Lua adapter supplies Roblox stand-ins, adapts iteration and +=, and treats table.freeze as identity. The earlier harness is unchanged.

## Results

- Fresh archive of 45caa13. Applied R53_marty_landing.patch, R53_window_release.patch and [R53_level3checks_followup.patch](R53_level3checks_followup.patch) in order. Each passed git apply --check first.
- Original tests passed 15 cases per job. Dose and Scope each also passed disconnect with late messages, double teardown with late events, remote reuse on a new floor with a mismatched serial, and stage change followed by the old answer. The remote had exactly one live callback on reuse and zero after teardown.
- Removed each release separately in scratch. Each altered copy failed its corresponding assertion for leaving, teardown or stage change. The test process discarded these copies.
- Selene on Level3Windows and Level3Checks matched the pre-follow-up output byte for byte. Zero errors, four pre-existing unused parameter warnings. check_safety passed for 104 lobby and 264 game scripts.

To rerun from the repository, pass the patched scratch tree's places/game/src directory to `texlua tasks/R53_window_lifecycle_test.lua`. The old harness expects the full Level3Windows.luau path.

**Studio checks not run.** Both bridges were empty. The third patch changes only Level3Checks. It asserts a real Telegraph position before checking a cut, jumps from Dosing to Samples with a planted lock, and watches the roof spawn call before and after detaching landing Marty in a cloned fixture. Runtime signal ordering, the new checks and multiplayer behaviour still need Studio.

**Boundary for Opus.** Window serials start over in each new instance. The stale-message test uses a different serial as requested. It does not establish rejection when the same player, job and serial recur. No production code or window patch changes.
