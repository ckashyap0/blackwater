# Floor 3 server handoff | 21 December 2026

Opus requested two checks in R53_source_review.md. The checkout contains Claude's chase fix in 82a1f36. In a scratch copy of 45caa13 with R53_marty_landing.patch applied, MartyF3 still prevents restarting Hunt after 55 seconds and bounds Search by the original hunt start plus 61 seconds. R54_motion.md records that the final chase fix is still absent from Studio. No second chase patch.

## Version 2 supersedes the first draft

See [updated results](R53_work_dosing_scratch_checks.md) and [rerunnable harness](R53_window_release_test.lua). The original draft reproduced a stuck Dose after a rejected early Done. The revised patch passes 30 mocked cases including rejection, reopening, takeover and cleanup. The client normally cancels when downed. Server cleanup covers delayed or lost cancellation. No Studio installation.

## First draft history

**Dose and Scope.** [Scratch patch](R53_window_release.patch) changes only Level3Windows. A life-state listener releases the holder on leaving Alive. Open and Done recheck life state in case the signal is delayed. The callback checks lock identity, Cancel checks the window serial already sent by JobWindow, and releasing a job disconnects the listener. Reopening the same active job is idempotent. The existing stage, answer, time and distance checks remain.

**Evidence.** Both the landing patch and this patch applied in order to an isolated archive of 45caa13. The window patch also passes git apply --check against the working checkout. Selene 0.33.0 reported zero errors and warnings on Level3Windows. check_safety passed on the combined scratch tree (104 lobby scripts, 264 game). Local harness at `C:/Users/chinm/Documents/Codex/2026-12-20/do-yo/work/R53/windows_45caa13/test.lua` ran under texlua with mock players, extracted window methods and Luau += expanded. Both job types passed active contention, downing, stale callback, delayed signal, blocked Done, stale Cancel, revive, reacquisition and disconnect checks.

**Opus review requested.** Verify Alive is set before both interactions and that reopening a window after a client-side close still works. In a two-player Play session, down A while holding each job, let B take it, revive A, verify A's old responses cannot affect B, then verify stage changes and floor teardown remove the task. No Studio, production source, commit or push changes from this handoff.
