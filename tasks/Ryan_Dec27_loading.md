# Ryan's agent, 27 December (R70): shorter loading, one card size

Saved in both places, **not published**, **not timed in a real join** (Studio can't teleport).

- **One size rule** in both `ReplicatedFirst.LoadingScreen` and the lobby `PartyController`: `cardScale(camera ViewportSize)`. No words until the real screen size is known. The Game's teleport card follows the screen size.
- **Lobby**: shown as soon as the room is here, from behind the spawn; the camera goes to your character when it lands. The avatar no longer holds it up.
- **Game**: `ElevatorService.Start` puts the yard copy out at server start (`_earlyYard`, taken over by `_BeginBoarding`). `ArrivalCarAt` is stamped when boarding begins; the drive (`ArrivalDriveAt`) waits for everyone's character instead (15 s limit). `AtmosphereController` starts the opening lines without your character. Client retries its hello every .4 s at first. The card fades in .3 s (was .7).
- A crew still waits for all its members to arrive (45 s limit), on purpose.
- Script backups: `BW_ScriptBackups.BackupR70` in both places. ElevatorChecks and PartySessionChecks give the same results before and after.
- Studio's `GameClient.Bootstrap` is newer than git: same one-line change made in both.

## R71 (Dec 27, 11:27, Ryan: "in game place it kicks me", "add the loading screen back")
- Kick: `SessionService:_StartRun` ended the session 45 s after the ticket was made if nobody was admitted yet. Since Dec 26 the ticket is made at the START of the lobby countdown, so a solo player had about 35 s. Now it never ends while someone is still loading; `LOAD_GRACE` 180 s; the crew gets at least 25 s from the first arrival; `Claim` is retried (4 tries) when the call itself fails.
- Lobby `PartyService`: an unclaimed launch is cancelled after 140 s (was 45), after 90 s if a member still stands in the lobby, and almost at once when a solo teleport fails.
- Card: words are never hidden; first frame takes the size of the card that came along; the lobby hands the teleport card over long before departure; game card stays up to 180 s (was 90); lobby card at least .8 s.
- Tests: two new ones in `PartySessionChecks` (fail on old code, pass on new). 6 other failures there are the same before and after.
- Backups `BW_ScriptBackups.BackupR71` in both places. Not tested: a real teleport.

## R72 (Dec 27, 11:34, Ryan: "find the root cause ... pull it out", "changing the backup files out then yes go right ahead")
- Backups out of both places: Game ServerStorage 237,236 -> 47,249 objects (65 folders, plus a stale test copy of Level3 left in GameAssets.FloorTemplates by ArtTools.CheckRun; the tool now cleans up and always tests the current floor, 23/23), Lobby 61,599 -> 174 (28 folders). Every new server had to load them before anyone could join.
- Saved as .rbxm on Ryan's PC: `Downloads/BlackWater/Assets/Backups/Dec27 Game` and `Dec27 Lobby` (SHA-256 checked, read back from disk). Also in place versions Game v2106, Lobby v622.
- Left in the Game: BW4_Old_Nov6, BW_F4Fix_Backup_Nov15, WirePanel_BW30Visual_bak (BW28 parts), BackupR42, PeekRig_SkinCards_Nov25bak, BackupR43e_* (export skipped a few pieces), RBX_ANIMSAVES, all kits.
- `Level2_R50` is parked at run time (EnvironmentService): 2,600 unused objects were sent to players.
- Departure at 0: `LAUNCH_LEAD` 0 (was .9), fade starts at 0. Label shows 00 while launching.
- Card 20% bigger (1.5) in all three, capped to 92% of the screen width. Lobby card stays until your character stands in the room; game card fades as before R70.
- NOT measured: live load times (no BlackWater join in the PC's Roblox logs). Still heavy for players in the Game: SurfaceYard 27,000 objects, sent whole (Persistent); Lobby: ShopArt 6,900 + ShopControls 6,800.

## R73 (Dec 27, 11:48) THE ROOT CAUSE of "the game never loads" and of the kick
- `Shared.Utilities.MobileLayout` line 13 in Studio read `s local bottom=...`: a stray "s" (probably a missed Ctrl+S). The module could not compile, so InputController and TalkPanel failed, and the client Bootstrap died at line 50. The client never said it was ready: endless loading card, and before R71 the 45 s cut-off sent the player back.
- Fixed in Studio (now equal to git). Studio Play works again on Ryan's PC: client Running at 0.8 s, card gone at 1.2 s, arrival drive, yard, first objective. 198 client/shared + 70 server modules all load.
- If the game ever hangs on the card again: Play in Studio and look for `[ElevatorHorror] Client startup failed` / `[BWJoin] ... client-Failed`.
