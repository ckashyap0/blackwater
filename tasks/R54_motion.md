# R54 | Smooth motion and script order | 2026-12-21

Chinmay, 21 Dec: drop the motion blur, put the R52 motion fixes in the game with as little lag as possible, have Codex reconcile the scripts, and set the order for all of it.

## Work order
| # | Work | Who | Waits on | State |
|---|---|---|---|---|
| 1 | Reconcile Studio and git scripts (about 90 differ) | Codex, branch codex/source-sync | nothing | Done 21 Dec |
| 2 | Motion part 1: no blur, instant sprint and crouch, speed ramps, shake and sway fixes | Claude | nothing | Done 21 Dec, saved, not published |
| 3 | Review the sync patch, apply to git, commit | Claude | 1 | Done 21 Dec: 72 scripts in git. Owner to decide 4 Floor 1 scripts and 12 art tools |
| 4 | Floor 3 Dosing parts 1 to 3 (see R53_coordination.md) | Claude lead session | 3 | Next |
| 5 | Motion part 2: Cinematic and GateCut on the smoothed clock, Level 5 levers and valve moved to the client, F4 caught body, per-frame scans in CameraController, SetPieceFX and MechanismController | Claude | 3 | Done 21 Dec, not published |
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

## Server review of the synced code (Codex, 21 Dec): 1 and 2 fixed the same day, 3 and 4 belong with the Dosing Room work
1. ReviveService `_Revive`: a revive waiting for a safe spot keeps the old floor's coordinates if the lift leaves meanwhile. Fix: note the floor id, choose again from the cabin slot if it changed.
2. MartyF3 `_HuntStep`: past `HUNT_MAX` (55 s), seeing a player sends him Search -> Hunt -> Search and renews the 6 s give-up each time. Fix: no new Hunt once the give-up is running.
3. Level3Windows: the lock is not released by the server when its holder goes down. The client normally cancels when the player leaves the floor context. Fix: release on life state too, and check it on Done.
4. Level3Windows `MinOpen` (0.6 s): a correct answer sent sooner is dropped while the client shows success. Rare. Fix: close on the server's answer.

## Motion part 2: done 21 Dec
Done and playtested: Cinematic and GateCut read the server clock once (Studio's clock has no steps, so the gain only shows in a live server); CameraController keeps its list of body parts instead of searching the character every frame; ReviveService and MartyF3 fixes above.
`Cinematic` in Studio still lacks git's Floor 1 sky code (held for the owner); only the clock lines were added there. `CameraController` in Studio also holds someone's unfinished vent climb-out edit (`cushion`), which is not in git: do not push git's copy over it.

Finished later the same evening (Chinmay lifted the usage limit for it):
- `Shared.Utilities.ClientMotion` (new): the server stamps an end pose, every client draws the move. Level5Floor's wheel, needle, lever, key and linkage moves use it, and so does the Floor 4 catch (lift, hold, drop).
- Crank progress needed nothing: SetPieceController already eased it. ScreenFade had no per-frame scan either. R52 was wrong or out of date on both.
- SetPieceFX.Beacons and MechanismController's gate beacons look their lights up once; SetPieceController's wheels stop writing once at rest.
- On the current Floor 5 only `ValveWheel` exists of the parts these moves target; GaugeNeedle, CompressorLever and VerifyKey are not in the model.
Tested in Studio: valve wheel, plus needle and key moves on temporary parts; the F4 catch with a stubbed damage call; all 8 Floor 3 wheels; beacon. Not tested: a second player watching, a full death through the catch, phones, real FPS.
Debug gotcha: calling SkipIntro three times 2 s apart can drop the player out of the world. Leave 6 s between calls.
Codex review of 8f13f58 and 10c1e1b (21 Dec, 11 PM): five findings, all real, all fixed in git:
1. ReviveService: a paid revive waits through Transit/PreparingFloor (90 s at most) instead of failing.
2. ReviveService: once a shutdown has taken the token back, the revive is cancelled (no refund plus revive).
3. MartyF3: any search ends 6 s after HUNT_MAX, also when he lost sight just before it.
4. MartyFloor4 `_Kill`: an interrupted catch (floor stopped, new body) lets go without the drop or the damage.
5. ClientMotion: a move whose news arrives late still ends on time, so it never pulls a part back.
6. ReviveService (45caa13, from Codex's second look at 82a1f36): the body is let go only after a revive that worked. No Codex review of this last change: Codex is out of usage until 27 Dec. Claude read it through and found nothing.

**IN STUDIO since 22 Dec, Game v1758, not published.** The four files (ClientMotion, ReviveService, MartyF3, MartyFloor4) match git 45caa13.
Playtested 22 Dec (solo), all passed:
- Live: death and Extra Life pass revive on Floor 5; Floors 5, 4 and 3 load; a full Floor 3 hunt (Telegraph, Drop, Hunt, Search, Climb, Hidden). No script errors in the console.
- Real ReviveService and ReviveSpot on the real body, with a scripted run and token: revive across a floor change (one revive, on the new floor), lift that never arrives (gives up at 90.1 s, one refund, body held), shutdown refund (cancelled), run ending mid-wait (one refund).
- Real MartyFloor4 `_Kill` with a stubbed damage call: one hit when completed; none, and let go, when the floor stops or his state changes.
- Real MartyF3 `_HuntStep` with scripted sight: climbs away at 61.0 s in sight all the time, lost just before the limit, and flickering sight. No hunt restarts past 55 s.
- ClientMotion late moves in a copy driven by Heartbeat: end on time, never slide back.
Not tested: anything drawn on screen (Studio rendered 0 frames, window hidden), a real revive across a floor change (a dead solo player ends the run in Transit, so it needs two players), a catch where the character is replaced, phones, real FPS.
Seen, not from these scripts: Studio's TexturePack uploads failed (500, then 429 rate limit), so PBR textures may be missing on some new parts until it retries.
Still open: Level3Windows findings 3 and 4 (Dosing work).

## Codex review owed (out of usage until 27 Dec)

- R62 (22 Dec): 9abe70e, 6edad18, 830582b: server `MartyFloor4` and `ReviveService`.
- 45caa13 with 82a1f36, and the R57 shutdown fixes, ReviveService: paid revive. Tell Chinmay before any publish that Codex has not seen it.
- R57 MartyFloor4: Floor 4 catch leaves the victim Downed (tasks/R57_floor4_revive.md).

## Review of 22 Dec, 5:15 PM (Claude `code-review`, high; Codex has NOT seen it)
Scope: R57 (714c450) and the paid revive (45caa13 with 82a1f36). Fixed in git, not in Studio yet, not run yet.
1. MartyFloor4: Marty could run exactly onto a just-revived player who stood still. His position became not-a-number and he was gone for the rest of the floor. He now stops 8 studs short (`PROTECT_GAP`).
2. MartyFloor4: he pinned the revived player and grabbed them as protection ended, ignoring everyone else. He now goes for unprotected players first.
3. ReviveService, token charged with no revive: a player who left during the revive wait as the last one in the server got a refund that the closing server did not wait for. `BindToClose` now waits for every payment and refund in progress (`_moving`, 25 s at most).
4. ReviveService, same loss: the server started to close while the token payment was being saved. It is now refunded and the revive refused.
Read and found sound: no refund plus revive (a shutdown clears `_heldToken`, which ends the wait, and nothing yields between that check and `Resurrect`); the body is released only after a revive that happened; a player leaving mid-wait gets one refund.

**22 Dec, 7:15 PM:** the ReviveService fixes are in Studio (Game v1809, not published). Payment cases passed with a stand-in token store, and a live pass revive worked. Details in `R57_floor4_revive.md`.
