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

## Order on 22 December, after the 5 PM reset

Done: motion's R54 fixes (v1758), and the Floor 3 scripts, landing Marty and Dosing switch (v1761, not playtested). Yard's truck, lamps and barrier are in too (v1769). Ryan's agent saved v1802 after that.

1. **floor3**: switch the booth figure off, run `Level3Checks` and the playtest, save. Then release, and build its teammate revive (`R58_floor3_revive.md`) offline.
2. **motion**: the Floor 4 teammate revive (`R57_floor4_revive.md`).
3. **floor4-audit**: walk and captures, on motion's version.
4. **floor3** again: its teammate revive, sentence-case objectives and missing outlines.
5. **floor3-audit**: walk and captures, only after 3 and 4 are done (`R60_floor3_audit_brief.md`).
6. **yard**: when nobody above is waiting. It may go before `floor3-audit` while that one is parked.
7. **codex**: from 27 December, only what `floor3` didn't capture.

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
- Any Floor 4 change except the teammate revive above. The audit only reads.

The usage rules in `CLAUDE.md` still apply to everyone. An approval here is not a usage override.
