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
