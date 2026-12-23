# R57 Floor 4 teammate revive (22 Dec)

Chinmay played Floor 4, could not revive a teammate, and asked for the revive back on that floor. This replaces Ryan's Dec 4 instant death there. Floor 3 is unchanged.

**State: installed in Studio, saved as Game v1809 (22 Dec, 7:15 PM). NOT published. Codex has not reviewed it.** Scripts match git 79431d7. Backup `ServerStorage.BackupR57`, note `AgentNotes.2026-12-22_R57_Floor4Revive`.

## Change (`Floors/MartyFloor4.luau` only)
- The catch sends `bypassDowned = false`: the victim is Downed for 30 s. Solo, nobody else standing, or a second catch on the floor is still death (`SurvivalService.Damage`, `RevivesPerFloor` 1).
- After a catch that leaves someone Downed, Marty glitches out for 7 s (`DOWN_AWAY`) and comes back out of sight, 18 studs or more from anyone standing. Without this he turned on the rescuer at once and nobody could finish the 4 s hold. Differs from Ryan's Nov 22 "straight back to chasing"; a death still does that. Told to the lead as a design choice.
- He does not catch anyone who is still protected after a revive. The scene is 4.5 s and the protection 3 s, so the hit used to land.

## Worked out by reading, still to prove in Studio
- Lift: a Downed player holds it with the doors open for 30 s at most, then they are Dead and it can leave. Marty never enters the lift, so the crew inside is safe. Each player can be revived once per floor, so it cannot repeat for ever. Doors already closing reopen (`Closing` rechecks `CanDepart`). No lift code changed.
- Paid revive: `EHDeadAt` is only set on Dead, and both the screen and the pass need it, so a Downed player is not offered or charged. Nothing in git calls `SetExtraLife`. Confirm in Studio.
- Client: `MartyDeathCut` gives the camera back at 4.9 s and was written for Downed; the downed text comes from `SurvivalController`.
- Last player standing caught: they die, and `SurvivalService._Step` turns anyone Downed into Dead. Core back mid-catch: he is put away, the victim stays Downed.

## Tested (22 Dec)
**Two real players: NOT tested.** `StudioTestService:ExecuteMultiplayerTestAsync(2)` works and both clients joined one run on Floor 5, but this PC ran the server at about 1/16 speed (Blender and a Java program were also running) and no character ever loaded. Worth another try with the PC idle.

**Scripted second player** (real `MartyFloor4`, `SurvivalService`, `InteractionService`; stand-in players), all pass:
- Downed, teammate holds 4.0 s, revived; Marty back after 8.0 s; goes for the unprotected player first; second catch on the floor is death.
- Solo is death. Both caught: both die. Timer (30 s) runs out: death. Victim leaves while held. Core back mid-catch: he goes, the victim can still be revived.
- Protected and still: closest he came was 7.9 studs, his position stays a number, he catches them once it ends.
- Token payments (stand-in token store): leaving in the wait gives one counted refund and no revive; closing during payment is refunded; already closing is not charged; a payment error charges nothing.

**Live, solo, real character:** Marty caught the player in a Floor 4 room, held 4.6 s, Dead, Extra Life pass revived 3 s later, body released, no game script errors. The running copy had a test handle and the `TemporaryFloor` repair below, both gone when the test stopped.

**Not tested:** the lift held by a Downed player and then released, a catch at the lift line, the look of the downed scene, phones. No live script calls `SetExtraLife` (checked in Studio).

## BLOCKER found on the way, not ours
`Floors.TemporaryFloor` in Studio ends with a stray `print()` after `return table.freeze(Floor)`. The server then fails to start: no game at all. It appeared between about 6:20 and 6:45 PM on 22 Dec, while another person was in the Team Create session. Not removed: it is someone else's edit. v1809 contains it. **Do not publish the Game until that line is gone.** Git has the clean script.

## Next
1. Delete the stray line (Chinmay's or Ryan's yes).
2. A round with a friend: catch, revive, lift.
3. Codex review of 45caa13 + 82a1f36 + R57 after 27 Dec.
