# R57 Floor 4 teammate revive (22 Dec)

Chinmay played Floor 4, could not revive a teammate, and asked for the revive back on that floor. This replaces Ryan's Dec 4 instant death there. Floor 3 is unchanged.

**State: reviewed, four fixes made (see the end of `R54_motion.md`). In git only. NOT in Studio, NOT playtested.** Waiting in the Studio line behind `floor3`. `ReviveService` is part of the install now.

## Change (`Floors/MartyFloor4.luau` only)
- The catch sends `bypassDowned = false`: the victim is Downed for 30 s. Solo, nobody else standing, or a second catch on the floor is still death (`SurvivalService.Damage`, `RevivesPerFloor` 1).
- After a catch that leaves someone Downed, Marty glitches out for 7 s (`DOWN_AWAY`) and comes back out of sight, 18 studs or more from anyone standing. Without this he turned on the rescuer at once and nobody could finish the 4 s hold. Differs from Ryan's Nov 22 "straight back to chasing"; a death still does that. Told to the lead as a design choice.
- He does not catch anyone who is still protected after a revive. The scene is 4.5 s and the protection 3 s, so the hit used to land.

## Worked out by reading, still to prove in Studio
- Lift: a Downed player holds it with the doors open for 30 s at most, then they are Dead and it can leave. Marty never enters the lift, so the crew inside is safe. Each player can be revived once per floor, so it cannot repeat for ever. Doors already closing reopen (`Closing` rechecks `CanDepart`). No lift code changed.
- Paid revive: `EHDeadAt` is only set on Dead, and both the screen and the pass need it, so a Downed player is not offered or charged. Nothing in git calls `SetExtraLife`. Confirm in Studio.
- Client: `MartyDeathCut` gives the camera back at 4.9 s and was written for Downed; the downed text comes from `SurvivalController`.
- Last player standing caught: they die, and `SurvivalService._Step` turns anyone Downed into Dead. Core back mid-catch: he is put away, the victim stays Downed.

## Next steps
1. `code-review` skill at high on the R57 commit. Fix what is real.
   - **From the lead (a message that never reached you):** give the paid-revive change the same review: 45caa13 together with 82a1f36. So far it was only read through. Look for a token charged with no revive, a refund plus a revive, a body left held, and a player leaving or the server closing midway. Fix what is real, write the result in `R54_motion.md`, and tell Chinmay before any publish that Codex has not seen it.
   - The lead accepts the 7 s `DOWN_AWAY`. Chinmay has been told and can change it.
2. Rejoin the line with `turn.py wait motion`. After the reset you go after `floor3` and before `floor4-audit`, so the audit tests your version. Checked 22 Dec, 3:30 PM: Studio's MartyFloor4 is still 45caa13. Never roll back to v1759 or v1760, they may hold your untested version.
   Then: Compare Studio's MartyFloor4 with 45caa13, back up to `ServerStorage.BackupR57`, push.
3. Test with two players if a local server test can be started. If not, say so, and run the real `_Kill` and `SurvivalService` with a second scripted participant: Downed, revive, second catch, solo, both caught, leaving while Downed, core back mid-catch, lift held then released, catch at the lift line, 7 s away, protected player not caught, Extra Life pass not spent.
4. Studio draws no frames: mark visuals "not seen by eye". Do not request computer use.
5. AgentNote for Ryan's agent (Dec 4 instant death on Floor 4 reversed by Chinmay, and why), save, release the turn, claim line, commit, push. Never publish.
