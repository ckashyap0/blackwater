# Booth correction | 22 December

[Revised scratch patch](R53_booth_marty.patch) and [shot list](R53_work_booth_marty.md#cam-07-images-and-shots). Claude retains integration. No live changes.

The server checks the landing before reserving the booth. Landing Marty and a committed roof chase each suppress the figure, caption and occupied monitor images. The client places a reserved figure in the unlit booth before reveal. Floor removal or loss of reservation cancels it. From 3.5 seconds onward a new chamber viewer gets only the empty beat at 4.3 seconds.

Applied the complete stack in R53_work_dosing_part1.md on 45caa13, including Dosing last. Selene found no new diagnostics. Safety passed for 104 lobby and 264 game scripts. Both the booth and Dosing tests passed.

The booth harness exercised eight roof states and twelve simulated viewer runs. It executed the actual entry loop and build with mock objects, checked the original jacket texture and removal of GreyLooks, checked dark lead and monitor timing, and covered removal and revoked reservation during lead. Entry at 3.49 showed the figure. Entries at 3.5 and 3.9 skipped him and the caption. The landing case showed Empty on CAM 07 during the reveal.

The test cannot establish real lighting, replication, textures on the first frame or final camera framing. No Game Edit connection. The Studio checks and multiplayer shot list remain pending.
