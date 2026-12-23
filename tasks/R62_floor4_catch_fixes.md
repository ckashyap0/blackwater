# R62: small Floor 4 fixes that Ryan's agent asked for

Owner's order (22 December, 10:25 PM): Chinmay answered "Make the fixes" to "Should motion make those fixes?". Session: motion, in the same Studio turn as R61 Part 1. The requests come from `Ryan_Dec22_floor4_night.md`. Line numbers are git f76cee3. Only the changes below are approved.

| # | File | Now | Change |
|---|---|---|---|
| 1 | server `Services/ReviveService`, `autoPass`, about line 408 | After a Marty catch, Extra Life waits at least `AUTO_BEAT` (1.6 s). By then the 4.5 s catch is over, so the 3.8 s part never matters | About .15 s after a Marty catch. Every other death keeps 1.6 s. The new catch holds the black until the right screen is ready, so check that Extra Life lifts into its own card with no flash of the room |
| 2 | server `Floors/MartyFloor4`, `_Kill`, line 918 | `_Snap()` makes him jump on every screen at the start of the catch | Remove that one call. Keep the other `_Snap()` calls. Check from a teammate's screen that he does not slide through the victim |
| 3 | same function, `ground`, about line 926 | The drop spot is taken from his hand, with no check that it is free | Check that a body fits there (leave out characters). If not, use the spot where the player stood when caught, then the nearest free spot. It must work for a downed player a teammate has to reach. `MartyCatch.clearSpot` already does this on the player's screen; the server should get it right first |
| 4 | client `Utilities/MartyFloor4`, line 697 | `clamp(-yr*...)` | `clamp(yr*...)`. Look at him in a left and a right turn: he must lean into the turn |
| 5 | same file, about line 720 | The first steps of a chase are as loud as the rest | Make the first two quieter, then normal. Keep "the closer, the louder" (Ryan, 1 December) |
| 6 | same file, line 129 and from line 1354 | The camera scare never shows, for two reasons. It looks for a part named `F4CRT2__Screen`, which is now `F4CRT3__Screen`. It also uses fixed world positions: the screen near (99,-126,-66), the hall box Y -131 to -113, and the `Camera2` room box in the second picture. The floor plays about 150 studs higher | Accept the new name and keep the old one as a fallback. Turn all three fixed positions into offsets from a part of the floor, so they follow it. Check that Ryan's new props are in the folders the picture copies |

## Rules
- **Ryan's agent is still working near here** (the behind-you scare, the server door, how teammates see the hold). Read the live scripts from Studio first, compare them with git, and change only these lines in the live text. If one of its edits is in the same lines, stop and tell the lead.
- Back up the three live scripts in `ServerStorage.BackupR62`. Leave a note in `ServerStorage.AgentNotes` that says which of its requests are done.
- The teammate revive (R57) and the token refunds stay as they are. Run their checks again after 1, 2 and 3.
- Codex is out until 27 December. Use the `code-review` skill for the two server files and add them to the list of owed reviews in `R54_motion.md`.

## Done when
- A solo catch with Extra Life and one without both end on the right screen.
- A catch with the stand-in second player, beside a wall and in the open: the victim lands on free floor and the teammate can revive them.
- The camera scare shows Hall B on the Monitoring Room screen, then the second picture. Send a capture of each.
- Lean and steps checked in a real chase.
- Saved, committed and pushed, with the version number here. Not published.

## Progress (motion, 22 December, 11:55 PM)
- Written and reviewed: 9abe70e, 6edad18, 830582b. All three scripts are **in Studio, NOT saved yet**. Old text: `ServerStorage.BackupR62`.
- Stand-in checks (`tools/studio/r61/catch_checks.luau`, run in the Server of a playtest with `studio_bridge.py`; the text is the SECOND returned value): 14 pass: revive, second catch, timer, leaving, blocked drop spot, landing above him, four token cases. A 15th expected the body to move on open floor; that expectation was wrong (his hand comes to where you stand) and is corrected, not re-run.
- Camera scare seen in Play: CAM 07 HALL B on (100 parts), then CAM 02 MONITORING with the player in it (picture taken). Hall B picture still to take.
- Floor 4 reached with SkipIntro/SkipFloor (about 4 minutes on this PC). For the feed: `Stage` = Jobs on the floor model, player at (96.4, 23.2, -71.2).
- **Still to do:** live catch with and without Extra Life (right screen, no flash), lean and steps in a real chase, teammate view of the grab, AgentNote, save. Then R61 Part 1 and Part 2 (`F3HallLook` draft is untracked in the working tree; hooks into `FiltrationController` not written).
- Owed to Codex after 27 December: add 9abe70e, 6edad18, 830582b.

## Handoff (motion, 23 December, 12:00 AM). Game saved v1866, NOT published.
- The three scripts are in Studio and saved. Sizes match git. Backup `ServerStorage.BackupR62`, note `2026-12-22_R62_Floor4CatchFixes`. Studio turn released.
- **Live catch NOT tested.** One try: Marty started his chase at (33, 20, -158) but the player still stood in the lift (0, 23.6, 1). He never left the start spot in 45 s and nobody was caught. Likely the lift protects the player; not confirmed. If he also stays put with the player out in a hall, that is a real bug.
- No footstep was recorded in that try, so the soft first steps and the lean are not tested either.
- Next, in a new Studio turn (`python tools/studio/r61/run.py <file> Server|Client`):
  1. In Edit set `GameServer.Bootstrap.Enabled = false`, start Play, set it back to true in Edit at once.
  2. `catch_hook.luau` (Server), `go_floor4.luau` (Server, 4 min), `catch_record_client.luau` (Client).
  3. Move the player out of the lift into a hall (Hall B is near (60, 23.2, -128)), then `catch_chase_server.luau` (Server).
  4. Read `ReplicatedStorage.R62Rec` on the Client: Extra Life card, black screen, steps and lean. Repeat with `BWDebugOwnLifePass` off.
  5. Teammate's view of the grab, and a picture of the Hall B camera screen.
- Then R61: frame rate per floor, then the filter bed hall. Nothing of it has run. `F3HallLook.luau` is a draft, not used by any script.


## Live catch, 23 December, 1:36 PM: PASS (motion, one real player in Hall B)
- Marty left his start point at once and caught the player after 9.9 s. In the earlier try he never moved, with the player standing in the lift. The lift protecting the player is still only the likely reason.
- With Extra Life (test pass): catch, black, Extra Life card, back alive. The screen was covered the whole way, no flash of the room in the log.
- Without it: catch, black, then YOU DIED with PLAY AGAIN and LOBBY (picture taken).
- Lean: he rolls into the turn, up to 10 degrees right and 11 left. First steps: .67, 1.09, then 1.45, and louder as he gets close.
- The live server `MartyFloor4` is 73,546 characters. Git had 63,417 at v1866, so someone changed it since. This test ran on the live one. Pull it into git before anyone edits it.
- Still open: a teammate's view of the grab, two real players, the Hall B camera picture. Repeat: `catch_hook.luau`, `catch_record_client.luau`, `catch_hall_server.luau`.
