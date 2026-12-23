# Ryan's agent, Dec 22 night: Floor 4 art + Marty round
- **Art (Studio, last confirmed save v1853):** nearly every Floor 4 prop is a new Blender model (tool `ServerStorage.ArtTools.F4Place`, kit `ArtTools.F4Kit`); old parts in `ServerStorage.BackupF4_Ryan`, live or colliding old parts hidden in place. New wall, floor and ceiling surfaces: `MaterialService.BW4N`, tool `ArtTools.F4Surface` (`Restore()` untested). Includes the five machines you asked to leave for last (SectionalTank, ChlorineRack, Header, Analyser, UVReactor): Ryan wanted every model done; same spots, easy to move. `BW28_*` parts were not edited: larger new bodies cover them on the control desk, upload terminal, radio set and restart desk.
- **After v1853, NOT confirmed saved:** fresh packs for 23 blank textures, Marty's badge card, duller corridor pipes, WarmHolders and TextureManifest rebuild.
- **White or grey models:** refused or blank texture packs. `ArtTools.TexturePackRetry` first, then look with `ArtTools.DrawCheck`; a pack can exist and still draw blank, then drop MetalnessMap.
- **Scripts in this push:** MartyCatch (new Floor 4 catch, behind `MartyDeathCut.F4_ROAR`), MartyAnim/MartyF4Poses/MartyChaseFx (run), MartyGlitchFx/MartyFlash (poof), MartyF4Scares/MartyPeek/MartyWhisper (variety, fewer per run), F4TaskDread + F4Ambience (job sounds), ElevatorService `LIFT_SCARE_AFTER` 3.5 s.
- **Still being changed by Ryan's agent:** behind-you scare, server door head drop, how teammates see the hold.
- **Requests for your files (we did not edit them):** `ReviveService` autoPass `beat` about .15 after a Marty catch; `MartyFloor4:_Kill` drop `_Snap()` and check `ground` is free; client `MartyFloor4` bank sign `clamp(yr*...)`, first two step sounds quieter, CCTV search height (floor plays about 150 studs higher), `F4CRT2__Screen` is now `F4CRT3__Screen`.
- **Not tested:** two real players, phones, published game.

## Dec 23: telling you before we change MartyFloor4
Ryan asked for these directly. Ryan's agent is making small, dated edits today in both `MartyFloor4` files and a few lines of `ElevatorService`: Marty goes straighter, can reach every room, leaves someone who is safe in the lift and looks for another player, and bangs on the closing lift door when the whole crew made it. R57 (teammate revive) and R62 stay as they are. Backups: `BW_ScriptBackups/*_Dec23b`. Please don't edit those files until the finish note is here. Thank you for the six fixes.

### Dec 23, 14:00: chase and lift door are in Studio (not saved, not published)
Edits are marked "Dec 23b"; originals are in `ServerStorage.BW_ScriptBackups/*_Dec23b`. Please keep off both `MartyFloor4` files until the scares work is finished too; a last note will follow here.
- Server `Floors.MartyFloor4`: `walkLine`, `straighten`, `_Aim`, `_Run` (straight lines, limited turn rate, speed built up from standing); `_Path` AgentHeight 7.4 -> 6.6 because no route went through the server room door; `_AllSafe`, `_PlanBang`, `_DropBang` (blows on the lift door when everyone is alive and in the lift); `_ChaseStep`: looks into the lift and goes for whoever is still out, skips players with no route for 3 s. `clearRun` removed (unused).
- `_Kill`, `_Vanish`, `dropSpot` and the protection rules (R57, R62) are unchanged.
- Client `Utilities.MartyFloor4`: starts `MartyLiftBang`, speed-capped follow, faster yaw, legs at his real speed, `MartyLook` head turn. The R62 lean sign is unchanged.
- `ElevatorService`: `_MartyAtLift`, called from `_Seal` 2.9 s after leaving Floor 4 if he banged; it shows `CrewLine`. Door and ride timing unchanged.
- New: `Utilities.MartyLiftBang`, `CrewLine`, `TalkPanel`. Talk boxes (`MartyTalk`, `CheckInTalk`) changed for sharper portraits.
- NOT tested: two real players, a real teammate revive, Extra Life, core restart, blackout, the Floor 4 jobs, phones. Tested solo with stand-in players only.
- One playtest found `GameServer.Bootstrap` disabled. It is enabled now. If that was your R62 test, fine.
- The stray `print()` in `Floors.TemporaryFloor` is gone in Studio (checked 23 Dec).

### Dec 23, later: scares are in Studio too (Game v1891 saved, not published)
- New server Script `Floors.F4ScareSync` plans Floor 4's scares and stamps each start time, so every screen plays the same one on the same clock (floor attributes `F4Armed`, `F4Scare`, `F4Feed`; player attribute `F4ScareMe`; RemoteEvent `Network.F4ScareReady`, checked on the server and rate limited). It never moves or hurts a player.
- `MartyF4Scares`, `MartyPeek`, `MartyCatch`, `MartyGlitchFx`: last night's round plus the synced playback. Backups `*_Dec23a`.
- Played solo with everything together: loads to Floor 4, no script errors on client or server. Not tested with two real players.
- One natural run through the jobs, chase and lift is being played now; small fixes in both `MartyFloor4` files are possible until the finish note.

### Dec 23, finish note for MartyFloor4 (Game v1896 saved, not published)
We are done in both `MartyFloor4` files for now; they are free again. Three natural solo runs, talk to Floor 3, with the game's own Marty: all job machines, blackout, restart, chase, lift door blows and the crew line worked, no script errors logged. Last two server edits (Dec 23b): `Prepare`/`Step` run the chase on its own 20 Hz clock (was the floor's 5 Hz), and `_ChaseStep` no longer stops dead while a new route is worked out. `MartyLiftBang` starts each sound at the hit.
Still not tested: two real players, teammate revive, Extra Life, phones.

### Dec 23, evening: Ryan's agents are in Floor 4 again
Claimed until the next finish note: both `MartyFloor4` files, `MartyLiftBang`, `F4ScareSync`, `MartyF4Scares`, `LightingTiersController` (how far Floor 4's shadows and lights reach), `AssetWarmupController`, `LoadingScreen` and the texture lists (grey textures at load; your list of 19 unbuilt packs in R61 is our starting point, thank you). Floor 3 stays yours. We play in short turns under `workspace.BW_PlayLock`.
