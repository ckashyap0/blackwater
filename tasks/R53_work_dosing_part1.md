# Dosing lesson | 22 December

[Scratch patch](R53_dosing_part1.patch) and [offline test](R53_dosing_part1_test.lua). Claude retains integration. No production edits or live measurements.

## Experience

The employee gets one second after setting the pump before the black water moves. Without a dose job the 24 stud doorway trigger remains. Once the valve is covered, the objective says "Black water on the valve" with no target. The first lamp going out or 15 seconds since wake releases the switch. "By the door" stays until Part 2. Missing film or first lamp bypasses the delay after the dose. No lamp duration changed.

After SET the valve is usable whenever clear, even if the second lamp is off. The objective still names the lamp after coverage until it is lit. The valve prompt can appear alongside that objective. The film blocks the valve regardless of lamp state.

## Fast valve

At default interaction speed, even a teammate already at the valve cannot finish before the estimated 2.8 second cover time in the walkthrough. Three 0.3 second holds plus 0.5 each, less full 0.2 release grace on each, plus two 1.21 second pressure waits give **4.22 seconds**. The test drives the actual valve gate against simulated coverage. It does not measure live movement, hold scaling or the actual film path. No retuning. The 2.8 seconds is a test input from the walkthrough. Check two players and the view under the skid in Play.

## Reproduction

On a clean scratch export of 45caa13 apply the R53 patches in order, marty_landing, window_release, window_serial, level3checks_followup, marty_cut, lamp_warning, lamp_warning_slow, filler_lamp, booth_marty, dosing_part1. The optional lamp choices here are for compatibility testing only. Fresh reapplication passed with the revised booth and Dosing patches.

Run texlua tasks/R53_dosing_part1_test.lua with the patched places/game/src path. The extracted publish, window, dosing and server gate functions passed with mock objects, a synthetic clock and simulated lamp activation. Tested delayed wake, repeated cover changes, lamp event, timeout without event, absent job, missing film or lamp, two crew pressing in sequence and stopped floor before and after wake. Booth regression passed. Selene matched baseline at 19 existing warnings and zero errors. check_safety passed with 104 lobby and 264 game scripts.

Level3Checks adds the six requested checks, including a simulated employee at the pump with a lit torch for 30 seconds and a template clone without DosePump. These Studio checks have not run. Both Studio lists were empty. Verify the live source, torch, prompts, visibility and real multiplayer timing before approval.
