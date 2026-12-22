# R58 | Floor 3: a teammate can revive someone Marty catches

Status: **not started.** Relayed by the lead session, 22 Dec: Chinmay answered "Yes" to bringing the revive back on Floor 3 too. Owner: session floor3, after the 5 PM reset. MartyF3 is this session's file.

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
