# Filter 4 fade and hall warning | 22 Dec

Updated 22 Dec. [Latest step 6 and filler tests](R53_work_lamp_handoff.md) supersede the abort and takeover results below. Awaiting Opus review.

Ready for Opus review. In-game look **not verified**. Neither Studio connection reported an open session. Pipe snapshot and blackout lamp counts remain pending. No production changes.

Apply drafts in scratch on 45caa13 in this order, using tasks/R53_*.patch with these suffixes.

1. marty_landing
2. window_release
3. window_serial
4. level3checks_followup
5. marty_cut (revised in place)
6. lamp_warning

Step 5 holds Marty and touches through the final 0.5 seconds and extends unexpired spawn grace by the held time. The development check moves the old warning timestamp back to distinguish a real restart. The earlier draft failed spawn, fade and fadeTouch. The revised draft passed all 11 cases with texlua tasks/R53_marty_cut_test.lua pointing at the patched MartyF3.luau.

Step 6 gives FiltrationController the final brightness write for powered lamps. Marty supplies a multiplier. Other lights retain the external-change guard. New cues supersede earlier cues. Either reduced setting gives one slow dip and recovery. Warning length, sound schedule and blackout target remain unchanged.

## Warning revision | 22 Dec

**Look not verified.** Both Studio bridges were empty. No game changes. Opus accepted the cut. This revision replaces step 6 and adds an optional step 7.

Run texlua tasks/R53_lamp_test.lua with the scratch places/game/src directory. Add baseline before step 6 to reproduce the expected dip overwritten failure. Run without a mode after step 6. The test reads Lighting.Flicker.Low from Level3 (0.75). My earlier report used a hardcoded 0.35, overstating the dip. From 10, the actual dip held at 7.5 across frames. During blackout it settled at 0.375. Releasing the dip gave 0.5, restoring power gave 10.

Each shaft eases toward the strongest enabled linked light's multiplier through the existing k value used by both brightness writes. The steady and flicker shaft tests both showed intermediate levels, settled at 75% and recovered. No new scene scans.

The real breathe effect now reaches high bays. Expect three slow dips to 22%, a final hold near 20% for up to 2.2 seconds and a sudden return. Check its strength in Play. A blackout or competing event now interrupts the final fade and hold as well. Tests reached 2.2 from 10, interrupted with a warning without a stale restore, and separately cut power without leaving a dip.

**Optional step 7, R53_lamp_warning_slow.patch, is not for installation until the owner chooses it.** Apply only on top of revised step 6. Run the same harness with slow as the second argument. Only the drop warning uses a single deeper dip to 35%, recovering by 3.7 seconds. Either reduced setting retains a 75% minimum. Both options retain the four-second audio schedule and shared config.

Both variants passed full telegraph including exact restoration, both reduced settings, breathe interruptions and removal of the floor mid-warning. The harness extracts actual functions and the opening of M.Start through the floor exit. It simulates time, random choices, lights, sound and occupancy, with no nearby character for drips. Check glass, blackout coverage and actual brightness in Play. No claim about rendering or streaming.

Scratch base 45caa13 passed all seven sequential patch checks, all 11 cut cases, no new Selene diagnostics and safety on 104 lobby and 264 game scripts after both step 6 and optional step 7.

## Breathing lights and optional far lamp | 22 Dec

The old step 6 jumped brighter on the first frame after a power cut at the bottom of a breath. It also snapped from 20% to 100% even with reduced motion or reduced flashing. Revised step 6 eases back over one second on interruption or with either setting. During a power cut it advances by at most 1/30 second per frame to keep pace with frame-based hall power. At 15 fps this takes about two seconds. Normal full-length breathing still snaps back. A warning can take ownership during the ease.

At 15, 30, 60 and 120 simulated fps neither high bay exceeded its brightness at cutoff (2.2 from base 10) on any sampled frame. Both reduced modes passed full 60 fps sequences. Largest single-frame change was 0.200 brightness units versus 8.0 for the intended normal return. The test now exercises a changing deterministic random sequence as well as the fixed one. It loads the real guard and X.Abort, checks explicit abort and honours scheduled wait delays. Sound, occupancy, character position and render scheduling remain simulated.

Optional R53_filler_lamp.patch applies after revised step 6 with or without step 7. It uses the managed lamp path for high bays and retains the existing path for other lamps. The actual F4 filler and config passed a full 3 s fade to 25%, 1.2 s hold and 3 s return, warning takeover and power cut. The test uses a mock require and a single eligible lamp. Integration still needs a Play check of module loading and actual contrast.

Run texlua tasks/R53_lamp_test.lua with scratch places/game/src followed by normal or slow, then filler only if that optional patch is applied. All four combinations passed on 45caa13 with the five prerequisites. The 11 cut cases passed. Selene reported no new diagnostics and tools/check_safety.py passed for all four combinations (104 lobby, 264 game). No Studio session or live edits. Check shafts without spatial lamp links, glass, blackout coverage and TimeSlip in Play. Claude retains integration.
