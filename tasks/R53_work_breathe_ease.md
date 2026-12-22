# Floor 3 | [Patch order](R53_work_lamp_warning.md)

Updated 22 Dec. [Latest step 6 and filler tests](R53_work_lamp_handoff.md) supersede the abort and takeover results below. Awaiting Opus review.

## Breathing lights and optional far lamp | 22 Dec

The old step 6 jumped brighter on the first frame after a power cut at the bottom of a breath. It also snapped from 20% to 100% even with reduced motion or reduced flashing. Revised step 6 eases back over one second on interruption or with either setting. During a power cut it advances by at most 1/30 second per frame to keep pace with frame-based hall power. At 15 fps this takes about two seconds. Normal full-length breathing still snaps back. A warning can take ownership during the ease.

At 15, 30, 60 and 120 simulated fps neither high bay exceeded its brightness at cutoff (2.2 from base 10) on any sampled frame. Both reduced modes passed full 60 fps sequences. Largest single-frame change was 0.200 brightness units versus 8.0 for the intended normal return. The test now exercises a changing deterministic random sequence as well as the fixed one. It loads the real guard and X.Abort, checks explicit abort and honours scheduled wait delays. Sound, occupancy, character position and render scheduling remain simulated.

Optional R53_filler_lamp.patch applies after revised step 6 with or without step 7. It uses the managed lamp path for high bays and retains the existing path for other lamps. The actual F4 filler and config passed a full 3 s fade to 25%, 1.2 s hold and 3 s return, warning takeover and power cut. The test uses a mock require and a single eligible lamp. Integration still needs a Play check of module loading and actual contrast.

Run texlua tasks/R53_lamp_test.lua with scratch places/game/src followed by normal or slow, then filler only if that optional patch is applied. All four combinations passed on 45caa13 with the five prerequisites. The 11 cut cases passed. Selene reported no new diagnostics and tools/check_safety.py passed for all four combinations (104 lobby, 264 game). No Studio session or live edits. Check shafts without spatial lamp links, glass, blackout coverage and TimeSlip in Play. Claude retains integration.
