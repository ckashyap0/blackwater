# Dec 26 (Ryan's agent): quicker departure, opening text on every screen

Saved, not published: Game v2081, Lobby v617. Both places must be published. Backups: `ServerStorage.BW_ScriptBackups.BackupR67R` in each.

- **Lobby `PartyService`**: the crew's server is reserved and its ticket written while the 5 s countdown runs (`_Prepare`), and the teleport starts .9 s before zero, as the screen goes black (`LAUNCH_LEAD` = `FADE_LEAD`). A cancelled countdown closes its ticket (`_DropPrepared`) and keeps the reserved server for the next try. The 4-try fallback is still there. Not testable in Studio: only the preparing logic was run, with stand-in services.
- **Game `AtmosphereController`**: the "opening lines start as soon as the car and yard are replicated" change was already in Studio but not in git. Kept as it was, now in git.
- **Game `ArrivalDrive`**: the opening lines were copied from PlayerGui, already fitted to the screen, and fitted a second time. Copied from StarterGui now. After the last line it may stay black up to 6 s (was 3) if the yard is still loading.
- **`UiScaleController`**: optional attribute `Floor` on an `AutoScale` (smallest size on small screens, default .75). Used by `ArrivalText.Line` (.5).
- **Loading card** (Lobby, Game, departure): one size rule, 1.25 x screen / 1280x720, floor .75.
- Lobby `PartyService` and `LoadingScreen` in git were older than Studio (Play Again, retries, quick reveal). Git now matches Studio.
