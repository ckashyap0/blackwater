# R54 | Smooth motion and script order | 2026-12-21

Chinmay, 21 Dec: drop the motion blur, put the R52 motion fixes in the game with as little lag as possible, have Codex reconcile the scripts, and set the order for all of it.

## Work order
| # | Work | Who | Waits on | State |
|---|---|---|---|---|
| 1 | Reconcile Studio and git scripts (about 90 differ) | Codex, branch codex/source-sync | nothing | Done 21 Dec |
| 2 | Motion part 1: no blur, instant sprint and crouch, speed ramps, shake and sway fixes | Claude | nothing | Done 21 Dec, saved, not published |
| 3 | Review the sync patch, apply to git, commit | Claude | 1 | Done 21 Dec: 72 scripts in git. Owner to decide 4 Floor 1 scripts and 12 art tools |
| 4 | Floor 3 Dosing parts 1 to 3 (see R53_coordination.md) | Claude lead session | 3 | Next |
| 5 | Motion part 2: Cinematic and GateCut on the smoothed clock, Level 5 levers and valve moved to the client, F4 caught body, per-frame scans in CameraController, SetPieceFX and MechanismController | Claude | 3, because these scripts differ from git | Waiting |
| 6 | Measure FPS per floor on a real client, then shadow and light-range cuts | Claude + owner | 5 | Waiting |
| 7 | Lighting pass in one Floor 3 room, phone check, then roll out | Claude | 6 | Waiting |
| 8 | Third-person walk, run and crouch animations; Marty idle easing; lobby easing | owner choice first | 5 | Waiting |

## Motion part 1
- The server still owns stamina, exhaustion, permission and slowdowns. It publishes the slowdown as `EHMoveScale` (nil = the server alone sets speed).
- `MovementController:_Speed` eases the local WalkSpeed. A WalkSpeed of 0 belongs to a lock and is never overwritten. `EHSprintLocal` is client-only and drives FOV, bob and the stamina bar.
- A sprint the server has not confirmed within 0.8 s ends.
- Not done: easing to a stop. Roblox brakes the character as soon as input ends; softening that means changing the movement input itself.
- The lift crash keeps its own scripted blur (`DescentMotionBlur`), and so do Marty's death cut, the wake-up, black water, coughing and set pieces. Those are story effects, not motion blur.
- Thunder (`StormRumble`, AtmosphereController) turned the view and never turned it back. Fixed the same way as the shake.
- Codex review: 4 findings. Fixed: downed players could keep walking speed; slowdowns now bite at once. Left: a very quick sprint tap can gain a little speed without stamina (fixing it brings the delay back); Marty's chase kick shares the shake's step.

### Tested in Studio, 21 Dec
Ramp 12 to 18 in about 0.35 s with no jump; server confirms after about 0.1 s; sprint to empty then exhausted at 12; slowdown and downed handover (attributes set by hand); aim returns to 180.000 after 10 shakes while walking and several thunderclaps. CharacterChecks 15/15 ran before the last fixes.
Not tested: phone, gamepad, high ping, more than one player, a real downed player, vents, real FPS.
