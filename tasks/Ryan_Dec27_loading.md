# Ryan's agent, 27 December (R70): shorter loading, one card size

Saved in both places, **not published**, **not timed in a real join** (Studio can't teleport).

- **One size rule** in both `ReplicatedFirst.LoadingScreen` and the lobby `PartyController`: `cardScale(camera ViewportSize)`. No words until the real screen size is known. The Game's teleport card follows the screen size.
- **Lobby**: shown as soon as the room is here, from behind the spawn; the camera goes to your character when it lands. The avatar no longer holds it up.
- **Game**: `ElevatorService.Start` puts the yard copy out at server start (`_earlyYard`, taken over by `_BeginBoarding`). `ArrivalCarAt` is stamped when boarding begins; the drive (`ArrivalDriveAt`) waits for everyone's character instead (15 s limit). `AtmosphereController` starts the opening lines without your character. Client retries its hello every .4 s at first. The card fades in .3 s (was .7).
- A crew still waits for all its members to arrive (45 s limit), on purpose.
- Script backups: `BW_ScriptBackups.BackupR70` in both places. ElevatorChecks and PartySessionChecks give the same results before and after.
- Studio's `GameClient.Bootstrap` is newer than git: same one-line change made in both.
