# Studio turns and approvals

One Roblox Studio runs on Chinmay's PC and several agents share it. Read this before you touch it.

## Taking a turn

`python tools/studio/turn.py` (`status`, `join`, `take`, `wait`, `renew`, `release`). Its help text explains each one.

- **Always run the copy in the main folder:** `python C:/Users/chinm/blackwater/tools/studio/turn.py status`. The tool keeps its list beside itself, so the copy in a worktree has its own list and says "free" while someone plays (found 24 December).
- **You need the turn for:** a playtest, any change to the place, a save, moving the camera, a capture.
- **You don't need it for:** reading instances or scripts in Edit mode with `execute_luau`, or anything outside Studio.
- **To wait:** run `wait NAME "what for" 50` in the background. It ends when your turn starts, and that wakes you.
- Do the offline part first. Keep a turn under about 45 minutes, then give it back and rejoin the line if you need more.
- Leave the place in Edit mode with nothing half-finished. A save writes everyone's changes, not only yours.
- After your last `screen_capture` in Edit mode, set `workspace.CurrentCamera.CameraType = Enum.CameraType.Fixed`. Captures leave it on Scriptable, and that locks Chinmay's right-click look (found by the "Roblox Studio camera controls" session, 22 December).
- Check `get_studio_state` as well. If Studio is in Play and you hold the turn, someone outside this list is testing: wait.
- Studio ids change on reconnect. Pick the Game by place id 96605018559143.

## If the 3D view goes blank

Check `workspace.CurrentCamera.ViewportSize`. At `1, 1` Studio draws nothing and `screen_capture` fails.

- The lead can wake it. Chinmay gave the lead session screen control of Roblox Studio on 22 December (5:03 PM), for that session only. It lapses after two hours without use.
- Message the lead (`local_7d27e349-ca1c-40be-9913-c6f60337869a`) and carry on with work that needs no picture. Say whether you hold the turn.
- What worked on 22 December: one background `app_screenshot` of the Studio window, no click.
- **Cause of the blank view on 23 and 24 December: Windows switched the monitor off** (system log, 23 December, 9:13:51 PM; the setting is 15 minutes without mouse or keys). Studio stops drawing with it and does not start again by itself. A background screenshot did not help this time. One real click inside the 3D view did (24 December, 3:34 PM): view 1106x804, 134 to 170 frames in 3 seconds.
- Before a long picture round, keep the monitor on. The lead runs a small script that holds it for two hours and then lets go. No Windows setting was changed.

## Ryan's agent is in the same place (22 December, evening)

Ryan's agent works from Ryan's PC, so it is not in this line. It saved v1802 and is now replacing Floor 4 models, art only. Read `tasks/Ryan_floor4_model_list.md` and `tasks/Ryan_Dec22_floor5_and_textures.md` before your turn.

- **Leave Floor 4 models alone** while that claim is open. Floor 4 scripts stay with `motion`.
- **Never roll the place back**, and never restore a whole floor from a backup. Undo only your own scripts or parts.
- **Your save includes Ryan's half-finished work.** That is normal in Team Create. Write down the version you saved.
- **Scripts and texture ids changed on Floor 5, the lift and the yard.** Pull git first, and compare a live script with git before you write it.
- **After any art or material change**, run `ServerStorage.ArtTools.WarmHolders.Build()` in Edit mode. Ryan's agent asks for this, so new models don't pop in when players join.

## Now (24 December, 4:05 PM)

- **Chinmay's answers, 24 December, about 3:58 PM**, after seeing all pictures in the lead chat: "Good for the decided ones and your pick for 1. Please finish the rest".
  - Hall light: **done**, the new, darker version is on for players since v1968, real solo chase played. Off switch: workspace attribute `BWHallLook` = false. Never write main's `FiltrationController` over the live one before floor3's branch is merged.
  - Floor 4 machines C1 to C3 and the pump knob: approved, paint them (floor4-build, offline).
  - Floor 3 batches 3 and 4: paint them after the game pictures (floor3). The lead gives the go before they stay on the live floor.
  - Filter stand: **Chinmay picked shape A** (24 December, about 5:10 PM; `R63_bar/stand_abc.jpg` on floor3's branch). floor3 finishes and paints it with batch 3. OPEN, SHUT and the number plate at least as large as on the old stand.
  - Black water: old look stays until Chinmay has seen the game pictures.
  - Yard truck: **done**, v1971, seen in Play (`R63_bar/truck_wheels_before_after.jpg`).
- **Studio line:** floor3 (one blackout picture), motion (after the reset: Studio restart and the triangle count again). **Blender:** one bake at a time, floor3 and floor4-build take turns, none while frame times are read.
- **Usage, 24 December, 5:55 PM: 90% reached, everything paused until 7:20 PM.** Chinmay had allowed 90% ("Until 90"). The override list is empty, the normal rule applies after the reset. lead, floor3 and floor4-build are on the resume list. Work order after the reset:
  1. motion (the lead wakes it): the Studio restart at 5:34 PM did not help, Floor 3 still shows twice the triangles. Next: `wall_test.luau` in an empty baseplate with a few hundred meshes, then a separate copy of v1917, then the published game (end of `R61_frame_rate_and_room_light.md`). Settle this before publishing.
  2. floor4-build: the SET lever and the new, lighter dial mark are baked. Look at the mark by torch from 6 studs, radio knob check, then the critic and the picture beside the old windows.
  3. floor3: paints batch 3 with stand A, then batch 4. One bake at a time with floor4-build.
- **Ryan's agent, 24 December, 6 PM** (8d153bd, in the note on main): works on Floor 4 tonight (lift scene, scares, lights, new walls and signs) and on the interact system. **Do not touch `InteractionService`, the client interaction controller or prompt points until their finish note.** `BW_PlayLock` counts only for the agents on Ryan's PC, so our Studio may play. They may save this evening: before grey or painted test models go into the place, write it in that note first, and write it again when they are out.
- **New order from Chinmay, 24 December, 8:30 PM: `R65_drive_loading_yard.md`** (car and first skip, second skip and black shades, loading and 60 fps, yard, inside of the yard buildings). Studio line: short script jobs first (arrival, drive), then motion, then art. Bakes: floor3 and floor4-build first.
- **Last save by us: v1973** (floor3, 4:57 PM: hall light on, truck repaired, old Floor 3, not published). v1930 to v1962 are not from our sessions.
- **Black water seen in the game** (`R63_bar/batch2_in_game.jpg` on floor3's branch). The lead asked Chinmay: should players get the new look? Old look until the answer.
- The normal usage rule applies. 24 December, 4 PM: 5-hour 21%, weekly 22%.
- **Our Studio may play today.** Chinmay said yes on 24 December, about 3:40 PM, while Ryan's agents hold `workspace.BW_PlayLock` (3 since 2:00 PM). Leave that lock as it is. Order: motion (hall light picture), then floor3 (black water old and new, grey batches 3 and 4 in, played, out again).
- **Game saved v1929** (floor3, old floor in place, checked by the lead), not published. **Never roll back to v1926, v1927 or v1928:** they may be automatic saves with unfinished grey models on Floor 3. v1922 and v1923 are not from our sessions, nobody left a note about them. Floor 3 batch 3 was placed, played by numbers and taken out again (`tools/studio/r60b3/stations.py in|out`). Black water scripts are in, their models wait in `ServerStorage.BackupR60.D4_Kit`, so players see the old look. Hall light darker and less yellow, off. Nobody has seen either in the game.
- `Jay4980_p` in the place is the Studio on this PC, not Ryan's.
- `Workspace.BWLiftTest` was a test lift of Ryan's agent. It is gone (checked 3:35 PM).
- **Studio's 3D view draws again** since 3:34 PM.
- **floor3:** filter pedestal had its last paint round (7408ecd: 67 of 67 numbers, critic wheel B+, stand FAIL). **Chinmay wants the stand "more visually appealing" (24 December):** new design, three shapes A, B, C in one picture first, Chinmay picks, then paint. Batch 4 (filter wash) is ready offline: grey models, scripts, 39 of 39 checks in memory. Batches 3 and 4 were played together by numbers and taken out again (results: `R63_bar/batch4.md` on its branch).  No batch 5 before Chinmay has seen something in the game.
- **floor4-build** (`local_816a5ccc-0b58-4d51-ad74-8da2c364e1a7`): pump knob had its last paint round (e56960a: 16 of 16 numbers, critic B+). Chinmay saw it and asked for a change on the stand only, so the knob stays as it is. Nothing on Floor 4 in Studio before the finish note of Ryan's agent.
- **Blender:** one bake at a time. Look for a running `blender` process first.
- **Publishing: Chinmay wants it once everything is done** (lead chat, 23 December). The lead does it with Chinmay, no other session publishes. Still open before it:
  1. Black water decided by Chinmay, and in the saved place. (Hall light: done, on since v1968.)
  2. Ryan's evening round on Floor 4 finished (finish note), and Ryan agrees to the release.
  3. A round with two real players: revive on Floors 3 and 4, a revive while the lift moves, Extra Life. Also a phone.
  4. Unbuilt texture packs: yard 108 of 130, Level3+4+5+Elevator 389 of 425 at 10:35 PM. The floor number has not moved since 5:45 PM, so waiting does not seem to cure these.
  5. The paid revive (`ReviveService`) has not had its Codex review. Codex is back on 27 December.
  6. Done, v1971: the yard truck's three inside-out meshes are repaired. Floor 2's 17 wait with that floor, and its hard hat must not be placed as it is.

## Earlier today (23 December, 2:40 PM)

- **Restart Studio when it has been open for a day.** After 23 hours it drew every textured surface blank. Reopening the place did not help, restarting the program did (yard, 1:54 PM). Pictures from before 1:54 PM on 23 December do not prove a surface is white.
- **Game saved v1897** by the yard, not published: yard tanks, wall, ground and props. It also holds Floor 3 batch 1 (v1876) and Ryan's Floor 4 work of today (v1891, v1896).
- **Line:** empty. Nothing new starts: weekly usage is 78% and the rule stops new work at 85%.
- **Before publishing:** 20 texture packs in the yard and 19 on Floors 3 to 5 are not built on Roblox's side, and a fresh upload does not cure it. Players may see them blank. List and test idea: end of `tasks/R61_frame_rate_and_room_light.md`.
- **floor4-audit is finished** (`R56_floor4_audit.md`, `R56_floor4_action_plan.md`). Nobody builds from it before Ryan and Chinmay have both answered. It still wants a chase run at real speed; motion's live catch covers part of that.
- **floor3-audit is finished** (`R60_floor3_audit.md`, 58/100, and `R60_floor3_action_plan.md`). **Chinmay said yes to all of it on 23 December, with sign option A. Ryan approved the same day, so the build runs.** Batch 1 is in, batch 2 is being prepared offline. Everything new on Floor 3 has to pass `R63_quality_bar.md`.
- **Ryan** (through Ryan's Claude, 3:55 AM): Ryan reads the Floor 4 audit in person and answers with decisions. Ryan's Claude leaves the job machines, scripts and layout alone until then. Floor 3 is approved (Chinmay asked Ryan, 23 December). Floor 4 is still open.

## Order after the 10 PM reset on 22 December

Done: Floor 4 teammate revive (v1809), Floor 3 revive, objectives and outlines (v1817), the first half of the Floor 4 audit. The yard's rails, pipes and buildings are in (v1826, saved after the server fix below).

**The Game server starts again.** The stray `print()` at the end of `Floors.TemporaryFloor` was gone from the live script at 7:42 PM (not removed by the lead). The server reached `Running`, and all 247 game scripts compile. The saved versions v1809 and v1817 still have the line, so don't go back to them. No repair of the running copy is needed any more.

**White surfaces are a texture fault, not a model fault.** On two yard parts, a fresh ColorMap alone stayed white. A fresh ColorMap and a fresh NormalMap on a new `SurfaceAppearance` drew correctly. Only the yard was tested. Details at the end of `R55_yard.md`.

**Ryan's Floor 4 swap has started:** `ServerStorage.BackupF4_Ryan` held 442 items at 8:10 PM. Audit captures from before that show the old models.

1. **floor3**: walk every stage, a real catch, sign pictures, then the art turn. `R58_floor3_revive.md` has the steps.
2. **floor4-audit**: the missing pictures and a proper chase run. Council, plan and Jetpost note after that, offline.
3. **motion**: frame rate on every floor, then new light in one Floor 3 room, switched off by default (`R61_frame_rate_and_room_light.md`). Chinmay said yes at 10:10 PM.
4. **floor3-audit**: when 1 is done and the Floor 4 plan is on main (`R60_floor3_audit_brief.md`).
   **11:50 PM, usage 75%:** motion finishes R62, saves and stops; its frame rate work waits for the 3 AM reset. Then floor3 (20 minutes). floor4-audit and floor3-audit wake after the reset. The lead moved yard behind floor3, because its textures are still baking.
5. **yard**: when nobody above is waiting. No Blender bakes while motion measures the frame rate.
6. **codex**: from 27 December, only what `floor3` didn't capture.

**Ryan's agent changed Floor 4 again tonight** (`Ryan_Dec22_floor4_night.md`): nearly every prop is new, including the five machines the lead had asked to leave for last, and Marty has a new catch. Its last confirmed save is v1853; later texture and Marty badge work may not be saved. Never roll back past it. It asks for small changes in `ReviveService` and `MartyFloor4`. Chinmay said "Make the fixes" at 10:25 PM: motion does them in its next turn (`R62_floor4_catch_fixes.md`). Nobody else edits those files until then.

If the session ahead of you is not ready, ask the lead or let it `leave` the line. Never take the turn out of order.

## What Chinmay approved

On 22 December Chinmay read the status of each session and wrote: "Yes get everyone started on what they need to do, yes to anything thay required permission from me". The lead session (Floor 3 lead, Claude) reads that as:

| Approved | For |
|---|---|
| Push the R54 fixes to Studio, playtest, save | motion |
| Floor 4: a teammate can revive someone Marty caught. Chinmay, 22 December: "yep i couldn't revive him, reinstate the revive on that floor". Replaces Ryan's 4 December instant death on Floor 4 | motion |
| Floor 3: the same teammate revive. The lead asked Chinmay "Should I bring the revive back on Floor 3 too?" and the answer was "Yes" (22 December) | floor3, because its branch already edits `MartyF3` |
| Floor 3 objectives in sentence case, like the other floors. One research agent on real water works signs. The signs themselves wait for Chinmay to see a proposal (`R59_floor3_signs.md`) | floor3 |
| Missing white outlines on Floor 3 (filter wheels, climbing out) | floor3 |
| The six small Floor 4 fixes Ryan's agent asked for (`R62_floor4_catch_fixes.md`). Chinmay, 22 December, 10:25 PM: "Make the fixes" | motion |
| Measure the frame rate on every floor, then relight one Floor 3 room as a sample behind a switch that is off by default. Chinmay, 22 December, 10:10 PM: "Yes" | motion |
| Floor 3 audit like Floor 4's: read-only, council, plan, Jetpost for Ryan | floor3-audit |
| Build and install the service truck, then carry on down the R55 list | yard |
| After the audit: post it in Jetpost, share it with Ryan and ask Ryan's Claude to agree the next steps with him (`R56_floor4_jetpost.md`). The Floor 4 job, script and layout changes wait for that answer. Ryan's agent has already started the model swaps | floor4-audit |
| Commit the Floor 3 drafts, install them in Studio, upload the reviewed local art, playtest, save | floor3 |
| Post the Marty rule note for Ryan's agent in `ServerStorage.AgentNotes` | floor3 |
| `filler_lamp`, because its review says to install it together with the lamp warning | floor3 |

**Still not approved, because nobody asked for it or it needs a choice:**

- Publishing either place. Chinmay publishes.
- The slow 35% lamp warning. Use the normal one.
- The 4 Floor 1 scripts and 12 art tools held in `R53_source_sync.md`.
- Moving the Dosing film's path. Bring evidence first.
- Placing the new gauges. Show the sample first.
- Any Floor 4 change except the teammate revive and the six R62 fixes above. The audit only reads.

The usage rules in `CLAUDE.md` still apply to everyone. An approval here is not a usage override. On 23 December, 2:20 PM, Chinmay ended every override (lead and yard): all sessions stop at 75% of the 5-hour limit or 85% weekly.
