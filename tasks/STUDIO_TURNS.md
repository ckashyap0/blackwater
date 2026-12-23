# Studio turns and approvals

One Roblox Studio runs on Chinmay's PC and several agents share it. Read this before you touch it.

## Taking a turn

`python tools/studio/turn.py` (`status`, `join`, `take`, `wait`, `renew`, `release`). Its help text explains each one.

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
- What worked: one background `app_screenshot` of the Studio window. No click was needed. View 1106x804, about 31 frames a second.

## Ryan's agent is in the same place (22 December, evening)

Ryan's agent works from Ryan's PC, so it is not in this line. It saved v1802 and is now replacing Floor 4 models, art only. Read `tasks/Ryan_floor4_model_list.md` and `tasks/Ryan_Dec22_floor5_and_textures.md` before your turn.

- **Leave Floor 4 models alone** while that claim is open. Floor 4 scripts stay with `motion`.
- **Never roll the place back**, and never restore a whole floor from a backup. Undo only your own scripts or parts.
- **Your save includes Ryan's half-finished work.** That is normal in Team Create. Write down the version you saved.
- **Scripts and texture ids changed on Floor 5, the lift and the yard.** Pull git first, and compare a live script with git before you write it.
- **After any art or material change**, run `ServerStorage.ArtTools.WarmHolders.Build()` in Edit mode. Ryan's agent asks for this, so new models don't pop in when players join.

## Now (23 December, 12:30 PM)

- **Studio draws no frames.** The view size is normal (1106x804) but 0 frames in 3 seconds. A background `app_screenshot` did not wake it this time. Chinmay has to click inside the 3D view. Count `RenderStepped` for 3 seconds at the start of a turn: at 0, do only work that needs no picture, play feel or frame rate, then release.
- **Game saved v1874** by floor3, not published. The pump tag and three lamp switches are in; the tag floated in v1873 and rests on feed pipe A now (lead checked against the real meshes). It also holds the yard's 2,492 new pieces (tanks, perimeter wall, ground). Nobody has seen them on screen. The old 389 are in `BackupR55.YardTanks`.
- **Line:** the turn is free. yard (look at tanks and ground, then place the props kit), then motion (live Floor 4 catch, then frame rate). Both wait for the 3D view to draw.
- **floor4-audit is finished** (`R56_floor4_audit.md`, `R56_floor4_action_plan.md`). Nobody builds from it before Ryan and Chinmay have both answered. It still wants a chase run at real speed; motion's live catch covers part of that.
- **floor3-audit is finished** (`R60_floor3_audit.md`, 58/100, and `R60_floor3_action_plan.md`). **Chinmay said yes to all of it on 23 December, with sign option A. Ryan approved the same day, so the build runs.** floor3 has batch 1 (scripts, needs no picture) and goes before yard and motion in the line. Everything new on Floor 3 has to pass `R63_quality_bar.md`.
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

The usage rules in `CLAUDE.md` still apply to everyone. An approval here is not a usage override.
