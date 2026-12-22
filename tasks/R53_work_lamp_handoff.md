# Lamp transitions | 22 December

**Scratch only. In-game look unverified.** This supersedes the earlier abort results. The old step 6 failed on frame 1 when the real busy check saw a cinematic and power cut together. The earlier harness missed that path.

## Changes

- R53_lamp_warning.patch keeps the original busy function and render abort condition. A running scare still clears its figures and sounds immediately. Its lamp release now runs from the existing render callback after the scare exits. Only lamps blending or releasing are stepped. A normal, uninterrupted full breath still snaps back. Reduced settings and interruptions ease over one second with the 1/30 second cap during blackout.
- A new owner inherits the outgoing multiplier and moves toward its own pattern at up to one full brightness range per second during takeover. Older cues cannot overwrite it. Leaving the floor and scope cleanup clear the active list immediately.
- Optional R53_filler_lamp.patch checks for ownership before spending the beat and uses the release list when a managed far lamp is aborted. Ordinary lamps retain the existing external-write guard. The optional slow warning remains a separate choice. Neither option is approved for installation.

## Verification

On 45caa13, apply landing, window release, window serial, checks follow-up and cut in the order in R53_work_lamp_warning.md. Apply revised step 6. Test both with and without step 7, each with and without the optional filler last. Run texlua tasks/R53_lamp_test.lua with the scratch places/game/src directory, then normal or slow, then filler only when included.

All four combinations passed git apply checks, Selene comparison and tools/check_safety.py (104 lobby and 264 game scripts). All 11 cut cases passed. No production changes.

- At 15, 30, 60 and 120 simulated fps, setting EHCinematic and HallPower zero at the bottom of a breath never raised either high bay above 2.2 from base 10. Final blackout level was 0.5.
- At 60 fps the largest change during takeover was 0.167 inside the warning and 0.195 on the lamp at 80 studs. Both event orders passed in normal, reduced motion and reduced flashing modes for both warning styles. Full reduced breaths peaked at 0.200 per frame. Normal full return retained the 8.0 jump. Floor removal and shutdown during release restored base brightness.
- The test now extracts the scare dispatch after admission, X.running, busy, the render abort condition, and the actual F3Anomalies guard, finish and abort. A busy lamp consumed no claim. Full far fade, interruption, power loss and runner abort passed.
- This is an isolated timing simulation with synthetic lamps, deterministic random values, mock services, admission, ledger and scheduler. The full render loop and Roblox lighting are outside the test. Verify actual timing, blackout readability, unmatched shafts and glass in Play before integration.
