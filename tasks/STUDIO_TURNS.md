# Studio turns and approvals

One Roblox Studio runs on Chinmay's PC and several agents share it. Read this before you touch it.

## Taking a turn

`python tools/studio/turn.py` (`status`, `join`, `take`, `wait`, `renew`, `release`). Its help text explains each one.

- **You need the turn for:** a playtest, any change to the place, a save, moving the camera, a capture.
- **You don't need it for:** reading instances or scripts in Edit mode with `execute_luau`, or anything outside Studio.
- **To wait:** run `wait NAME "what for" 50` in the background. It ends when your turn starts, and that wakes you.
- Do the offline part first. Keep a turn under about 45 minutes, then give it back and rejoin the line if you need more.
- Leave the place in Edit mode with nothing half-finished. A save writes everyone's changes, not only yours.
- Check `get_studio_state` as well. If Studio is in Play and you hold the turn, someone outside this list is testing: wait.
- Studio ids change on reconnect. Pick the Game by place id 96605018559143.

## Order on 22 December

1. **motion**: push the R54 fixes, playtest, save. First, because the saved build has two paid-revive bugs.
2. **floor3** and **floor4-audit**: whoever is ready first. Both have offline work to do before they need Studio. `floor3` also runs `R53_edit_session.md`, because Codex is out of weekly usage until 27 December, 8:19 AM.
3. **codex**: when it is back, only what `floor3` didn't capture.
4. **motion**: the Floor 4 teammate revive (approved below), after `floor4-audit` and before `yard`.
5. **yard**: Blender work first, then the import.

## What Chinmay approved

On 22 December Chinmay read the status of each session and wrote: "Yes get everyone started on what they need to do, yes to anything thay required permission from me". The lead session (Floor 3 lead, Claude) reads that as:

| Approved | For |
|---|---|
| Push the R54 fixes to Studio, playtest, save | motion |
| Floor 4: a teammate can revive someone Marty caught. Chinmay, 22 December: "yep i couldn't revive him, reinstate the revive on that floor". Replaces Ryan's 4 December instant death on Floor 4 | motion |
| Floor 3: the same teammate revive. The lead asked Chinmay "Should I bring the revive back on Floor 3 too?" and the answer was "Yes" (22 December) | floor3, because its branch already edits `MartyF3` |
| Build and install the service truck, then carry on down the R55 list | yard |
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
