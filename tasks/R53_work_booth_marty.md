# Bypass booth | 22 December

[Scratch patch](R53_booth_marty.patch) and [test](R53_booth_test.lua). Claude owns integration. No Studio edits. Hold for live source comparison, landing test and visual review with Ryan and Chinmay.

## Sequence

The final wheel noise records a target but cannot start a chase by itself. The completion calls Noise then _OpenBypass without a yield. If Marty is still on the landing, the booth stays empty for the run. Nobody removes him in view. Only when the landing is clear, hidden or overhead Marty has his pending noise and hunt timer cleared and is stopped before BoothMartyAt and GreyFaceAt are published. Step returns immediately once stopped. A committed warning, drop, hunt, search, kill or climb reserves no figure for this run. Existing empty light timing continues with no caption.

The reserved rig is built in the dark and marked visible at the reveal. Entry from 3.5 seconds onward skips the figure and caption and waits for the empty beat at 4.3 seconds. The rig clone discards GreyLooks without applying it. The original textures, restrained head turn, drip, light cycle and existing sound cues remain. Config already reads "It's open. Go back up to the lift." Caption requires a built figure. Entrants join by server time, skipping an expired drip or figure. CAM 07 follows the reservation, with a local visibility check for the chamber player. Floor removal cancels the waits and clears the caption and rig. The mock cannot establish streaming or replication timing.

## Scratch results

Applied after landing, window release, serial, checks follow-up, cut, corrected step 6, slow and filler on 45caa13. Selene found no new diagnostics. Safety passed for 104 lobby and 264 game scripts. All 11 cut tests passed. Run texlua tasks/R53_booth_test.lua with the scratch places/game/src and tasks/R53_marty_cut_test.lua as arguments.

The original test stubbed the rig and skipped entry polling. The revised test runs build and M.Start with mock instances, simulated timing, gaze, GUI and audio. See [booth correction](R53_work_booth_fix.md) for results. Level3Checks needs Studio execution.

## CAM 07 images and shots

**Lit and Eyes IDs unverified.** Both Studio connections were empty. Neither the git scripts nor local R41-R49 sync models contain these authored image properties. Local BW3_Cam07_Lit.png shows a barely visible face under striped green camera noise. BW3_Cam07_Eyes.png shows a raised, much clearer face. These local source images cannot establish the current uploaded IDs or texture version. No replacements made.

In Edit after the queued captures read ChamberMonitor's SurfaceGui children Lit.Image, Eyes.Image and Empty.Image and compare with the local BW3 files. Capture the glass straight on and obliquely. In Play include the dark booth one second before light, the first lit frame on a fresh client and a two-player run with one person idle on the landing. In that run check for an empty booth and no caption. Also record through the glass from the last wheel and chamber entrance at light-on, 1.6, 3.2, 4.1 and 4.5 seconds relative to GreyFaceAt. Include the caption, handoff from roof, wired glass edges and ordinary clothing. Match these views with CAM 07 from the console in the same run. Repeat with a chase, late entry and removal. Check for a pale outline, duplicate actor, missing material, stale camera frame or lingering caption before approval.

## Lamp closeout

The optional far lamp now uses the same ownership and abort path for ordinary lights. A disabled light gets its original brightness back unless another writer changed it. Repeated all four local combinations with the actual filler guard and runner abort. Ordinary light interruption during fade and hold passed with warnings and aborts in default, reduced motion, reduced flashing and optional slow modes. Selene and safety passed. Offline lamp work closed.
