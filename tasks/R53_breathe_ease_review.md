# Breathe ease and far lamp: lead review

**Verdict: do not install step 6 yet.** The new ease works in the test, but the game cancels it in the cases it was written for: warnings and the Filter 4 power cut. The reduced-settings fix for a full, uninterrupted `breathe` is good. Keep the far-lamp patch as an optional draft with two corrections.

I read the handoff, three patches, the test, the current git source and the specs. I had no way to run anything, so I ran no tests, `git apply`, Selene or Studio session.

## Against the assignment

| Asked for | Result |
|---|---|
| A1. Ease back over 1 s when `breathe` ends early | **Not met in game.** `X.Abort` runs first (finding 1) |
| A2. Never brighter after a power cut | **Met only without a camera cut.** Normal play always starts one (finding 1) |
| A3. No jump with either reduced setting | **Met for a full `breathe`.** Not met when a warning interrupts (finding 2) |
| A4. Warning with changing random values | **Met.** It uses a fixed alternating pattern |
| A5. Step 7 still applies on top | **Reported met** |
| B. Far lamp through the managed dip | **Met for a full fade.** Interruptions can still snap (finding 3) |
| No production edits | **Met.** Git status shows nothing changed under `places/` |

## Verified findings

### 1. The game aborts `breathe` before the ease can run
**Where:** `MartyF3Client.luau:1296`, `:710-714`, `:748-751`.

Every frame, a running scare is aborted if `busy(floor)` is true. That covers warnings, hunts, camera cuts and downed players. `breathe` always has a restore registered, so the abort calls `lampK(set,1)`. Lamps it still owns return to full at once, `over()` becomes true, and the ease is skipped.

**This includes the real power cut.** `Level3Floor.luau:590` starts the Filter 4 camera cut, then the next stage sets `HallPower` to 0 in the same server call. The cut sets `EHCinematic`, which triggers the abort.

By my calculation at 60 fps, a lamp at 22% jumps to about 90%, then takes about 0.28 s to fall back below 22%. The cut's 0.35 s fade to black hides only part of that.

**Why the test passes:**
- It stops copying `M.Start` just before `frame`, so line 1296 is never included.
- Its power-cut case does not set `EHCinematic`.
- Its explicit abort case expects an instant return to 10.

My last review asked for this ease and missed the abort line, so the gap began in my spec.

### 2. A warning that takes over also snaps the lamps
The new cue starts from its own level, not the lamp's current one:

- **Normal flicker:** a lamp at 22% goes straight to 75% or 100%.
- **Reduced settings, and step 7:** the slow dip starts at 100%, so the lamp jumps from 22% to 100% in one frame.

The second case breaks the reduced-flashing goal. The test interrupts `breathe` with a warning but never checks the size of that change.

### 3. The far lamp has the same problem, plus one wasted use
- `F3Anomalies.luau:326` aborts a running filler when the floor is busy. The restore snaps the lamp from as low as 25% to its normal level. This is newly visible, because high bays used to overwrite the beat.
- The test uses Marty's `guard`, not the filler runner's own guard and abort.
- `FarLamp` is called after `ctx.claim()`. If another cue already holds the lamp, the beat is spent with nothing to see. This should be rare.

### 4. What holds up
- The ease maths is sound. The 1/30 s cap lets hall power lead at low frame rates.
- The reported largest change of 0.200 matches my own calculation for a 1 s ease at 60 fps.
- A full `breathe` with normal settings keeps its sudden return, as intended.
- Loading `MartyF3Client` from the filler should be safe, because the module has already returned by then.

## Reported by Codex, not rerun

- All four patch combinations pass on `45caa13`, and so do the 11 cut cases.
- Selene shows nothing new.
- Safety checks pass on 104 lobby and 264 game scripts.

## Handoff corrections

- `R53_work_breathe_ease.md` and `R53_work_lamp_warning.md` say step 6 "eases back over one second on interruption". Limit that to a full `breathe` with a reduced setting until finding 1 is fixed.
- State that the power-cut result excludes the camera cut and the abort.
- `R53_work_lamp_warning.md` still says "all six" patches in its lamp section or board entry where applicable. Check the count against the current order.

## Limitations and dependencies

- **Look not verified.** Glass, fog, blackout coverage, unlinked shafts and TimeSlip still need Play.
- **Only step 6 is held.** Landing, window v2, serial, checks and cut do not wait for it.
- **Steps 7 and the far lamp depend on step 6.** Recheck both after the correction.
- **Git is ahead of Studio.** The last two R54 commits are marked "NOT in Studio yet". Compare live source before any combined write.

## Owner decisions

**Needed now:** none.

**Before installation:** approve the commit and the combined Studio write.

**At the playtest:**
1. Choose the mild flicker (step 6) or the single slow dim (step 7). I still recommend step 7.
2. Approve `breathe` at full strength, or ask for a gentler one.
3. Decide whether the far-lamp beat is worth keeping. It is optional and subtle.

## Next Codex assignment: make every lamp hand-off smooth

**Goal:** no cue hands a lamp over, or back, with a visible jump. The one exception is the normal end of a full `breathe`.

**A. Correct `tasks/R53_lamp_warning.patch`**
1. **Move the ease out of the `breathe` thread.** When a cue is aborted, put its lamps in a small release list. Step that list from the existing `RenderStepped` callback in `M.Start`.
2. **Keep `X.Abort` immediate for everything else.** Figures and sounds must still clear at once. Do not change `busy()` or line 1296.
3. **Blend takeovers.** A new cue starts from the lamp's current level and reaches its own pattern over about 1 s.
4. **Keep the 1/30 s cap** while hall power is off.
5. **Clear instantly on floor removal and `Destroy`,** including any lamp still easing.

**B. Correct `tasks/R53_filler_lamp.patch`**
1. Get the lamp before `ctx.claim()`, and return false if another cue holds it.
2. Use the same release path when the filler runner aborts.

**C. Close the test gaps in `tasks/R53_lamp_test.lua`**
1. Include the real line 1296, `busy` and `X.running`. First show that the current patch fails.
2. Set `EHCinematic` and `HallPower=0` in the same frame at the bottom of a breath. Test 15, 30, 60 and 120 fps.
3. Interrupt `breathe` with a warning in normal, both reduced and step 7 modes. Record the largest single-frame change at the takeover.
4. Include lamps inside and outside the warning's 70-stud radius.
5. Run the far lamp with the real `F3Anomalies` guard and abort.

**Done when:**
- after a power cut, no high bay rises above its level at the cut
- at 60 fps, no hand-off with a reduced setting changes a lamp by more than 0.21 from a base of 10
- a full `breathe` with normal settings still returns suddenly
- warning length, sound and final brightness are unchanged
- all four patch combinations and the 11 cut cases pass, Selene shows nothing new, and `check_safety` passes

**Limits:** scratch only. No Studio writes, uploads, commits or production edits. Do not change `Flicker.Low`, the blackout level or any sound.

The hat rail is already delivered and needs its own review, so do not rebuild it here. If Game is open in Edit and free, take the queued measurements in `R53_lamp_warning_revision_review.md` first.
