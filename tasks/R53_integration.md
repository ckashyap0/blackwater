# R53 | Floor 3 integration log | session floor3

Branch `claude/floor3-integration-e57fa4`, base f23c372. Usage rules apply, no override.

## 22 December
- [x] Nine patches applied in order, no hand edits needed: marty_landing, window_release, window_serial, level3checks_followup, marty_cut, lamp_warning, filler_lamp, booth_marty, dosing_part1. Left out: lamp_warning_slow (not chosen), source_sync (already in git), hat_wet (goes in with the hats).
- [x] Part 2 text: "Flip the WORK LAMP on the wall". The Dosing test expects the new text.
- [x] Old Marty rule comments updated in Level3 config, MartyF3Client, MartyWhisper, F3Beats/MartyVoice, MartyTalk, MartyF3, Level3Floor.
- [x] Offline: dosing, booth, lamp (normal filler), Marty cut and wet hat tests pass (wet hat in a scratch copy). Selene 0 errors, 28 old warnings. check_safety OK.
- [ ] Codex server review: **could not run**, Codex account limit until 27 Dec 8:19 AM. It read nothing. Claude (author session) reviewed Level3Windows, Level3Floor, MartyF3 and the clients by hand instead: no blocking finding. Not independent, so run it when Codex is back (prompt: review e7df1a8, server files, races / client trust / stuck states).
  - Known and accepted: a correct dose sent within 0.6 s of opening is dropped and the window must be reopened. A teammate who stays on the landing keeps the landing Marty there, so the roof Marty waits and the booth stays empty.
  - Spec correction: ElevatorService:_OnMartyTalk starts the talk for everyone within 160 studs, so the whole crew hears the briefing.
- [x] Live compare (read-only, 22 Dec ~3:20 PM): all 13 scripts equal base f23c372, MartyF3 with motion's R54 fix included. Tool: tools/studio/r53/push.py BASE check|push.
- [x] Switch spot measured: x -87.2, not -88. At -88 the label plate runs into the junction box at x -89.2. Wheel and both lamps are clear by raycast from there. Script: tools/studio/r53/place_part2.lua.
- [ ] Studio turn 1: compare, back up to ServerStorage.BackupR53b, push, Marty, switch, AgentNote, checks, playtest, save
- [ ] Merge to main, push
- [ ] Studio turn 2: tag v3, lure v2, CAM 07, hats v3
- [ ] Vault, board, report

## Review
- **Codex review owed** on this branch's server commits (e7df1a8 and the fix after it). Codex has no quota until 27 Dec 8:19 AM.
- `code-review` skill at high, 22 Dec, by the author session. Fixed: an idle player on the landing kept the landing Marty there and so cancelled the roof Marty, the hunts and the booth (he now leaves unseen after 60 s even with someone near); the roof laugh, hum and whispers could play while he stood on the landing.

## Art fit, measured read-only at v1754 (raw files in tasks/R53_session_floor3)
- **Lure lamp v2: does not fit.** It is a wall fixture. All four lamps (Dosing 1 and 2, Sump, Hatch) stand on a 1.5-stud pole and a base in open floor, about 1.8 studs high. Not placed. It needs a pole-top version, or lamps moved to walls (which changes the film paths).
- **Switch v2: fits** the Dosing and Sump walls and the Hatch post. The lever stays still, like today's Toggle.
- **Pump tag v3 (1.28 x 1.20):** the grey box face is about x -93.4 to -91.4, y -279.2 to -276.9, z -64.89, facing the player (+Z). Room for the tag; check what is drawn on the face by eye first.
- **Hats v3:** pins 1.6 studs apart, wall behind them at 0.21 studs, floor clear.
- **CAM 07:** no ChamberMonitor under the live Level3 (see below).

## Studio turn, 22 Dec 15:15
- 14 scripts pushed, backups in `ServerStorage.BackupR53b`.
- **Mistake, undone:** the push also wrote motion's R57 `Floors.MartyFloor4` (714c450, not playtested), which had reached main while this branch was merging. Restored within minutes to the v1758 text, hash 33d9af3f checked. `push.py` now uses a fixed file list. R57 is still NOT in Studio.
