# Floor 3 window release v2 | 21 December

[Patch](R53_window_release.patch) and [harness](R53_window_release_test.lua) for Opus. Only Level3Windows changes in the draft. The production tree is untouched.

The client opens on an attribute change and closes after Done without sending Cancel. The original patch left the attribute set after early Done. The new version validates identity and serial first, then frees that job on Done whether accepted or rejected. A throttled response can release only its own matching closed window and cannot earn progress. Only incorrect answers trigger the wrong-answer toast.

Another player can take a job after 120 seconds or if its holder is farther than 20 studs from the target. The 18-stud submission limit stays intact. This is checked on demand. No timer or per-frame scan was added.

## Scratch verification

1. Archived 45caa13 and applied R53_marty_landing.patch. Applied the original window patch. The harness failed as expected with “Dose stuck after early”. Original preserved locally in work/R53/window_v2/v1.patch.
2. Reversed the first window patch in scratch. The revised patch passed git apply --check and applied over the landing changes. It also passed git apply --check in the unchanged checkout.
3. Ran the following from the repo against the patched scratch copy.

    `texlua tasks/R53_window_release_test.lua C:/Users/chinm/Documents/Codex/2026-12-20/do-yo/work/R53/window_v2/places/game/src/ServerScriptService/GameServer/Floors/Level3Windows.luau`

4. Dose and Scope each passed 15 scenarios. Four rejected submissions (early, distance, wrong answer, suspended) each reopened and completed. Takeover covered timeout, distance, downing and delayed signals, with active contention and stale responses. Cleanup covered departure, stage change, teardown, death, serial-aware cancel and throttling. Revive tested an old callback against a replacement lock.
5. Selene 0.33.0 returned zero errors and warnings on Level3Windows. check_safety passed on 104 lobby and 264 game scripts. Reviewed the existing Level3Checks stand-in player, no-lock Done and direct finish paths. No changes needed there.

The harness adapts Luau iteration and += to Lua, mocks signals, distance and time, and exercises the actual patched module. Studio was closed. Level3Checks, multiplayer replication, real prompt timing, and the landing model still require Play verification. Confirm two players can trade both jobs after rejection, movement, downing and recovery. No upload, shared script edit or commit.
