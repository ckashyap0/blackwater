# R68, Dec 27 (Ryan's Claude): Floor 3 scares, locker catch, key, downed crawl

Owner order: Ryan, Dec 26 16:31 and Dec 27 09:58 / 10:00. Built on top of the ChatGPT agent's Dec 26 Studio work (F3Pacing, v4 poses, BW3Stride), nothing of it undone.
In Studio, Game place saved, **not published**. Not played with real players yet.

## New / changed
- `Utilities.F3Presence`: where he is. A weak light on him, one voice at his mouth, and FearPulse edges that close in from his side (`Pulse.From`).
- `Utilities.F3Closet` + `MartyF3:OnHide/_ClosetStep/_ClosetCatch`: he saw you get in, walks to the locker, two bangs, tears the doors open, laughs, stops, grabs; then the shared `MartyCatch`. Attributes `MF3SawUserId`, `MF3ClosetId/UserId/At`. State `Closet`. Leaving before he arrives = ordinary chase. `PRE` is 3.65 s in both files.
- `HideSpots`: hold .39 (was .45), tells Marty who got in, `s.held`.
- `Utilities.F3MoreScenes` (installed by F3Scenes): Valve, Shower, Pool, Ladder, Friend, Locker. `F3Figure` got `Arm` (IK, hands on real things), `Look`, `World`, `Wrap`.
- `F3Pacing`: scenes set off by the work have their own budget (`key`), small ones share the rest.
- `F3KeySeat`: the key slides in and turns. `BypassStand` part = seat (`SeatDepth` -.6).
- `HazardController`: downed = hands and knees (`downPose`), revived = up through a crouch (`upPose`). Prone only in a duct.
- `MartyRunSteps.Crawl` max 8 contacts/s. FearPulse one sound a beat. Hunts.Max 4 (was 6).
- Models (Blender, art/r68): `BW5_KeySwitch`, brass key, `BW5_DosingValve`; red wheel moved off the drum; grand stair halves no longer overlap (`F3StairJointStrip`).
- Laugh: Pro Sound Effects 9116453058, licensed on the Creator Store. No player uploads.

## Backups
`BW_ScriptBackups.BackupR68` (scripts), `ServerStorage.BackupR68` (old stand, key, wheel, stair), kits `ServerStorage.R68_Kits`.

## Studio is newer than git for these (length:hash)
F3Scenes 32195:1486802871, MartyF3Client 94738:2024571435, F3Anomalies 19510:1406224601, MartyF3 45442:1685844475, HideSpots 7126:1681192957, Level3 14750:846555074, HazardController 113599:1639271197, FiltrationController 25149:237919607. **Pull them from Studio before editing. Never push the git copies.**

## Checked
Level3Checks 23/23. Scenes Valve, Shower, Pool, Ladder, Friend run in Edit and looked at. Locker server logic run with a stand-in (stays / leaves / not seen). Hunt drawn in the real light.
## Not checked
A real round: two players, phones, the laugh by ear, the Locker breath scene, downed crawl while moving, key turn in play.
