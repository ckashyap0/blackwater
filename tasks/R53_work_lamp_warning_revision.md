# Floor 3 warning | [Patch order](R53_work_lamp_warning.md)

## Warning revision | 22 Dec

**Look not verified.** Both Studio bridges were empty. No game changes. Opus accepted the cut. This revision replaces step 6 and adds an optional step 7.

Run texlua tasks/R53_lamp_test.lua with the scratch places/game/src directory. Add baseline before step 6 to reproduce the expected dip overwritten failure. Run without a mode after step 6. The test reads Lighting.Flicker.Low from Level3 (0.75). My earlier report used a hardcoded 0.35, overstating the dip. From 10, the actual dip held at 7.5 across frames. During blackout it settled at 0.375. Releasing the dip gave 0.5, restoring power gave 10.

Each shaft eases toward the strongest enabled linked light's multiplier through the existing k value used by both brightness writes. The steady and flicker shaft tests both showed intermediate levels, settled at 75% and recovered. No new scene scans.

The real breathe effect now reaches high bays. Expect three slow dips to 22%, a final hold near 20% for up to 2.2 seconds and a sudden return. Check its strength in Play. A blackout or competing event now interrupts the final fade and hold as well. Tests reached 2.2 from 10, interrupted with a warning without a stale restore, and separately cut power without leaving a dip.

**Optional step 7, R53_lamp_warning_slow.patch, is not for installation until the owner chooses it.** Apply only on top of revised step 6. Run the same harness with slow as the second argument. Only the drop warning uses a single deeper dip to 35%, recovering by 3.7 seconds. Either reduced setting retains a 75% minimum. Both options retain the four-second audio schedule and shared config.

Both variants passed full telegraph including exact restoration, both reduced settings, breathe interruptions and removal of the floor mid-warning. The harness extracts actual functions and the opening of M.Start through the floor exit. It simulates time, random choices, lights, sound, guard and occupancy, with no nearby character for drips. Check glass, blackout coverage and actual brightness in Play. No claim about rendering or streaming.

Scratch base 45caa13 passed all seven sequential patch checks, all 11 cut cases, no new Selene diagnostics and safety on 104 lobby and 264 game scripts after both step 6 and optional step 7.
