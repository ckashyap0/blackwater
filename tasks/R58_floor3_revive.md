# R58 | Floor 3: a teammate can revive someone Marty catches

Status: **written, code-review pass done, committed (2e526c4). In Studio since 22 Dec, 7:40 PM. Level3Checks 19 of 19. No real catch played yet.** Relayed by the lead session, 22 Dec: Chinmay answered "Yes" to bringing the revive back on Floor 3 too. Owner: session floor3, after the 5 PM reset. MartyF3 is this session's file.

**Cause:** `MartyF3:_Kill` calls `context.Damage` with `bypassDowned=true`, so the victim is Dead, never Downed.

## Wanted
1. Two or more standing: same catch, then Downed for `DownedSeconds`; a teammate can revive, once per floor.
2. Lone player rule stays: `#crew<=1` goes to `SoloCheckpoint`. `_Crew` counts only Alive, so the last one standing is pushed to the checkpoint and can go back for a Downed teammate. Test it.
3. No SoloCheckpoint and nobody else standing: death through `SurvivalService.Damage`.

## How
Pattern: 714c450 and R57_floor4_revive.md (not reviewed or playtested, check it while reusing it).
- `bypassDowned=false`.
- No catch while `EHProtectionUntil` is running (scene 3.6 s, protection 3 s).
- Room for the 4 s revive hold: he goes to Climb after a catch; check how soon he hunts again and that he does not drop onto the rescuer.

## Check
- Body reachable after a catch on a ladder, catwalk, hide spot, vent mouth or beside black water. Black water and PushBack must not move or trap a Downed player.
- `ElevatorPolicy.CanDepart` waits while anyone is Downed; clears after 30 s at most.
- The idle-landing and hunt-cancel fixes hold with someone Downed.
- Level3Checks: Downed after a catch, the revive, a second catch, last player standing.

## Finish
Own commit, `code-review` pass, add to "Codex review owed", AgentNote for Ryan's agent (Chinmay brought teammate revives back on Floors 3 and 4, and why). Say plainly if two real players were not tested.

## What was written (22 Dec, evening)
- `Floors/MartyF3.luau`: the catch sends `bypassDowned=false`. Everything else was already in `SurvivalService`: 30 s down, one revive per floor, death on the second catch or with nobody standing.
- No 7 s wait like Floor 4: after a catch he hides 60 to 90 s anyway. **One gap closed:** the Power stage cut that break to 4 s, so finishing Filter 4 with someone down put him back over the rescuer. He now stays away until the 30 s are over.
- **Second gap closed:** the `MartyF3Touch` remote never checked that the player was standing. A downed or dead player's client could start another catch and be moved to the checkpoint.
- He ignores anyone revived for 10 s (protection lasts 3 s). The checks showed this grace never started, because his scan skips downed players. Fixed in 500be8b.
- `Level3Checks`: three new tests with stand-in players on the real `_Kill` and `SurvivalModel` (down, revive, second catch; last one standing pushed, the other left where they are; floor stopped mid-catch).
- By reading: black water, the chamber zone and PushBack act on standing players only; the lift waits 30 s at most.

## Studio turn
`push.py <sha before> push` for MartyF3 and Level3Checks, run Level3Checks (expect 17 of 17), then a real catch. Bodies on a ladder, catwalk or by a vent mouth, and two real players, are still to prove.
Codex review owed (27 Dec): 2e526c4.

## HANDOFF, 22 Dec 7:40 PM (stopped at 73% usage, resumes after the 10 PM reset)
In Studio and saved as Game v1817 (not published): revive, sentence-case objectives, outline links (`tools/studio/r59/outlines.lua`), AgentNote for Ryan's agent. All 19 checks pass, with stand-in players.
**The Game server does not start** while `Floors.TemporaryFloor` ends with the stray `print()` (R57 note). For a test only: in the Server datamodel clone `GameServer`, fix the clone's TemporaryFloor, set its `BootstrapState` attribute to nil, destroy the old one, parent the clone.
Next, in one Studio turn (rejoin the line):
1. Walk every Floor 3 stage in Play. Confirm the outline on: dosing pump, valve, lamp switch, fan, taps, analyser, order board + next wheel, F4 wheel, breakers, header pump, key, stand, bypass wheel, **hatch ladder**, lift. Also at phone size.
2. A real catch (alone: checkpoint). Two real players still need Chinmay and a friend.
3. Pictures of the signs from walking height for `R59_floor3_signs.md`, then send the proposal to Chinmay.
4. Art turn: pump tag, switch v2, hat rail (one hat first, `R53_hat_wet.patch` last), then `ServerStorage.ArtTools.WarmHolders.Build()` in Edit, save.
5. Then tell the lead that `floor3-audit` can start. Codex owed: 2e526c4, 500be8b.

## Answers from the lead, 22 Dec 7:45 PM
- **Stray `print()`:** gone from the live script, and the server starts. Skip the test-copy repair above. Save once in your turn, because v1817 still has the line.
- **Booth Marty:** Chinmay left this choice to the lead: ordinary Marty stands in the booth, never the grey face. Lower him until his whole face shows in the window, but only if no player can see his feet sink into the floor, from outside or by entering. If they can, leave him off and send the lead a picture. Capture him from the chamber either way.

## Studio turn 22 Dec, 10:08 to 10:45 PM (Game v1861, not published)
- **Every step has an outline and moves on.** Read from the client at each stage: fan, both taps, analyser, order board + next filter wheel (all five), sump lamp, breakers, header pump, key, stand, bypass wheel, hatch ladder, lift box. One gap found: the **dosing pump had none**. Fixed with an `OutlineTarget` to the skid's white tank, where the prompt is, and seen on screen. Stages were jumped by script and the key's states were set by hand. Dosing valve and its lamp switch were not in this readout.
- **Solo catch works:** hunt, 4 s kill, back at the hall checkpoint alive, no script errors.
- **Booth Marty is on** (`Grey.Figure=true`, stand 1.45 studs lower, old place in attribute `R59From`). Whole face in the window from far and near. Straight down through the glass, also from jump height, his legs end behind the sill; the booth has no way in. Ordinary face. Pictures `R59_shots/30` to `33`.
- `TemporaryFloor` is clean in v1861.
- Not tested: phone size (the emulator can't be set from here), a revive between two real players.

## Art turn, prepared 22 Dec 10:50 PM, NOT placed (waiting in the Studio line)
1. `insert_asset` 119143652984712 (pump tag) and 77421148562794 (lamp switches) into the Game, Edit mode.
2. Run `tools/studio/r59/art_place.lua`. It checks sizes and axes first, keeps the old switches in `ServerStorage.BackupR59`, and hides the old boxes but keeps them as prompt targets.
3. Look at each one in Play. **Check the tag against the two small lamps on the grey box and that its back touches the face** (z -64.89 comes from an earlier measurement). Check no map draws white; the maps were uploaded again without alpha for that reason.
4. Delete the two inserted packages, run `ArtTools.WarmHolders.Build()`, Camera back to Fixed, save.
- **Hats: held for Ryan.** Ryan's rail (`17_Anomalies.B.HatRail`) has a `PendingMesh` attribute pointing at Ryan's own `BW3_HookRail.fbx`. Ours is uploaded (98409213925359) but not placed, and `R53_hat_wet.patch` is not applied. Ask Ryan which rail to use.
- **Not used:** the new lure lamp body (does not fit) and the CAM 07 pictures.

## Header pump in a crew of two (note for floor3-audit J2, 22 Dec)
Measured from the live floor: header pump to bypass wheel is about 132 studs in a straight line. The latch counts who is within 40 studs of either, so a player walking between them is near neither for roughly the middle 50 studs, and more along the real path. With 60% pressure the header then latches for good. That supports J2. **Not seen in play:** this turn had one player, and a crew of one latches by design. No fix made.

## Paused 22 Dec 11:57 PM at 87% usage (resets 3 AM)
Got the Studio turn at 11:56 PM and gave it back with **no change in Studio**. Latest confirmed save is v1866 (motion's R62). My own last save is v1861. After the reset:
1. Check usage, read `STUDIO_TURNS.md`, then `turn.py wait floor3 "pump tag and three lamp switches, WarmHolders, save"`.
2. Follow "Art turn, prepared" above. In Play, also check the outlines on the dosing valve and the dosing and hatch lamp switches, then run Level3Checks (19 expected).
3. Save, write the version here, release. Then tell the lead that `floor3-audit` can start.
Waiting on Chinmay: sign option A, B or C. Waiting on Ryan: which hat rail.

## Tag and lamp switches in, 23 Dec, 6:54 AM. Game saved v1873, NOT published
- Placed with `tools/studio/r59/art_place.lua`: Marty's tag on the dosing skid's grey box, new switch on the dosing, sump and hatch lamps. Old switches in `ServerStorage.BackupR59`. No script changed. Maps are the alpha-free uploads. Level3 texture packs: missing 0. WarmHolders rebuilt.
- Level3Checks 19 of 19. Sump lamp: the outline moves to the new switch, the job works, the objective moves on to the wheel.
- **NOT seen in the game.** Studio drew 0 frames (Play view 1x1). `tools/studio/r59/mesh_view.py` read the meshes instead: the tag text is readable and not mirrored, and tag and switch face outward.
- Still to look at when the view draws: tag against the two small lamps on the grey box and its gap to the face, how the switches look lit, and the outline on the dosing valve, dosing lamp switch and hatch lamp switch. The dosing lamp and hatch lamp jobs were not worked in this playtest.
- Outlines need drawn frames to fade, so a playtest with a 1x1 view leaves old ones in the list. That is not a bug.
- This save is on top of the yard's v1871.
- Hats: asked Ryan in AgentNote `2026-12-23_R59_Floor3Art`. Signs: waiting for Chinmay (A, B or C).
- `floor3-audit` can start.

## Fault found after the save: the pump tag in v1873 floats
`tools/studio/r59/front_map.py` (rays against the real meshes) shows the tag hangs in the air in front of the skid, half behind feed pipe A. The "grey box face" in `R53_integration.md` was only the outer bounds of the `Grey` mesh. The real control box is x -92.25 to -91.55, front z -64.60: too narrow for the 1.28 tag.
- Fix ready, NOT run: `tools/studio/r59/tag_move.lua` hangs it on the front of feed pipe A (x -93.0, y -277.1, z -64.317), between the wheel and the pump, with nothing in front. Then run `front_map.py -96 -88.5 -280.4 -275.5 -62 5 0.06 out.png` to check, save, release.
- Switches: backs sit exactly on the walls (z -30.5 and x 70); the hatch one sits on the front of its post.

**Fixed 23 Dec, 6:59 AM. Game saved v1874, NOT published.** `front_map.py` after the move: the tag rests on feed pipe A (gap 0.002 studs), nothing in front, clear of the wheel and the pump. Still not seen on screen.
Gaps, tag's real back surface against the pipe (a 0.56 round Cylinder part, so its surface is exact by formula): 0.004 at the centre line, 0.02 at 0.1 to the side, 0.09 at 0.2, 0.18 at 0.26. The tag is 1.28 wide, so each side reaches 0.36 past the pipe with nothing behind it. The earlier "0.002" came from a map that treats round parts as boxes; it is right only on the centre line, and only roughly.
