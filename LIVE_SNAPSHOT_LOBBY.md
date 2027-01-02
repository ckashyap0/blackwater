# Live script snapshot of the Lobby, 2 January 2027, about 10:46 AM

**Safety copy: do not merge, do not sync with Rojo.** It is main as of `60e0446`, plus 19 scripts copied from the Lobby place "[NEW RELEASE] BlackWater" (place version 659), because Studio is ahead of git. Every copy has the same length and checksum as the live script, line endings included. Nothing in Studio was changed.

- 15 scripts differ from main: `CosmeticsConfig`, `MysteryBoxConfig`, `ResponsiveScale`, `MemoryProfileStore`, `SessionDirectory`, `AdminService`, `LobbyFeatureService`, client `Bootstrap`, `CameraController`, `FocusController`, `GroupController`, `PartyController`, `ShopController`, `LobbyBoards`, `LobbyPolish`.
- 4 scripts exist only in Studio: `Config.CaseCosmetics`, `Data.SessionStore`, `SkinFX`, `LobbyWallTime`. Their `.meta.json` files are added here, they are not from Studio.
- Not copied: backups and art tools in the Lobby's `ServerStorage` (34 scripts that are not in git).
- On main, not in the place: the three scripts of `ServerStorage.BackupR32`.
- These scripts are Ryan's side's. Ryan's agent pushes them to main, not we.
- Compare: `git diff origin/main origin/claude/live-snapshot-lobby-2027-01-02 -- places/lobby`.
- The Game place has its own copy: `claude/live-snapshot-2027-01-02`.
