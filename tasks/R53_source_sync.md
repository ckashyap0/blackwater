# R53 Game source reconciliation

| Path | Classification | Dated reason | Decision |
| --- | --- | --- | --- |
| `places/game/src/ReplicatedStorage/Game/Shared/Config/Level5.luau` | Studio newer | After Dec 13 baseline `39e1be2`, Studio shortens the optional spill job text to match the Floor 5 task list. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Config/RuntimeLighting.luau` | Studio newer | Dec 20 shaders retunes runtime fog and grading and disables underground sky stars and moon. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Config/Level3.luau` | Studio newer | Dec 20 shift-sheet wording and fog retune supersede older prompts. The arrival prompt matches the Dec 14 removal of the landing talk. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Config/Cinematics.luau` | both changed | Dec 13 `14f704a` adds dawn shot definitions and shot bindings that are absent in Studio. | Hold for owner |
| `places/game/src/ReplicatedStorage/Game/Shared/Config/FloorTextureManifest.luau` | Studio newer | After Dec 10 `b1572c0`, Studio refreshes preload asset lists. Both rejected yard metalness IDs remain absent. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Config/Level1.luau` | both changed | Dec 13 `14f704a` adds the quiet initial valve-hall blackout before power-up. Studio lacks the beat. | Hold for owner |
| `places/game/src/ReplicatedStorage/Game/Shared/Config/MartyScreamCurves` | Studio only | Dec 12 baked Marty scream curves used by the Studio animation changes. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/HudScale.luau` | Studio newer | Dec 13 proportional scaling uses the same viewport basis across input devices. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/KeycardSwipe.luau` | Studio newer | Dec 20 caches the yard reader and restricts runtime reader searches to Floor 4. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/CheckInTalk.luau` | Studio newer | Dec 20 insets the dialogue on touch so it clears the crouch button. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyTalk.luau` | Studio newer | Dec 20 applies the touch dialogue inset and preserves the Dec 11 tape UI changes. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyPeek.luau` | Studio newer | Dec 20 explicitly restores the legacy Floor 5 peek while retaining R48 realism on other floors and replacing the stinger. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyFlash.luau` | Studio newer | Dec 20 explicitly restores the legacy lift glitch, removes fast blink-outs, and uses vetted audio. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyRig.luau` | Studio newer | Dec 20 adds head-led tracking for hunt and search without removing the existing living-body layer. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyGrey.luau` | Studio newer | Dec 13 hides the Floor 3 grey figure. Dec 14 suppresses the line from the empty booth. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/Cinematic.luau` | both changed | Dec 13 `14f704a` adds per-shot sky settings and restoration that are absent in Studio. | Hold for owner |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/WorkInput.luau` | Studio newer | Dec 13 fixes the lever fallback to accept downward screen-space drag. The Dec 11 `5734996` first-touch gating remains present. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyFloor4.luau` | Studio newer | Dec 16 moderates flashing. Dec 20 changes the roar/stinger and removes the already-unused run-at-you branch while preserving Dec 15 AnimationConstraint support. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyF4Core.luau` | Studio newer | Dec 16 caps the door-scare flash contrast and drops the unused glitch helper. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyFear.luau` | Studio newer | Dec 17 rate-limits static bursts and Dec 20 swaps the stinger. The Dec 12 review changes remain. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyDeathCut.luau` | Studio newer | Dec 12 scream curves and reduced-motion handling extend the R48 catch cut. Dec 20 removes the unused maw model code. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyF4Scares.luau` | Studio newer | Dec 17 avoids blinking out and keeps eyes steady. The Dec 12 review fail-safe remains. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/ScareLedger.luau` | Studio newer | Dec 14 registers the Floor 3 laugh and hum with the scare ledger. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyRoar.luau` | Studio newer | Dec 12 adds baked scream face and pose blending while retaining the Dec 11 stagger-relative audio releases. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyAnim.luau` | Studio newer | Dec 12 adds baked scream curves and a reusable face-only animation. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyWhisper.luau` | Studio newer | Dec 14 adds Floor 3 eligibility and authored whisper takes with the old exhale fallback. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyF3Client.luau` | Studio newer | Dec 12–20 adds controlled lamp dips, overhead audio, and Hunt/Search head tracking. Chase cleanup and the Dec 15 joint support remain. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3ShiftChange.luau` | Studio newer | Dec 16 spaces shift-change light transitions at least 0.34 seconds apart. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Anomalies.luau` | Studio newer | After Dec 13 `39e1be2`, separates ledger and hook times and prevents forced Studio debug runs from consuming a beat. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyVoice` | Studio only | Dec 14 authored Marty voice selection and calm-window gate. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/JobWindow` | Studio only | Dec 14 shared input and lifecycle for the Floor 3/4 job window. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/_README.luau` | Studio newer | After Dec 13 `39e1be2`, Studio updates the beat documentation to match the new modules. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/WaterWrong` | Studio only | Dec 13 Floor 3 water anomaly, documented in the beat map and implemented in the Studio export. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/TimeSlip` | Studio only | Dec 13 Floor 3 time-slip beat, documented in the beat map and implemented in the Studio export. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/Clocks` | Studio only | Dec 13 Floor 3 clock anomaly, documented in the beat map and implemented in the Studio export. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/Loop` | Studio only | Dec 13 Floor 3 loop beat, documented in the beat map and implemented in the Studio export. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/LogPages` | Studio only | Floor 3 log-page adapter for the Dec 13 `39e1be2` log-page work. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/RoomTone1974` | Studio only | Dec 13 Floor 3 1974 room-tone beat, documented in the beat map and implemented in the Studio export. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/Hats` | Studio only | Dec 13 Floor 3 hats beat, documented in the beat map and implemented in the Studio export. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/Numbers` | Studio only | Dec 13 Floor 3 wrong numbers beat, documented in the beat map and implemented in the Studio export. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/PlantRemembers` | Studio only | Dec 13 Floor 3 plant-memory beat, documented in the beat map and implemented in the Studio export. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/MartyVoice` | Studio only | Dec 14 floor beat for Marty's laugh and hum. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/Shadow` | Studio only | Dec 20 Floor 3 shadow anomaly. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/Recede` | Studio only | Dec 20 Floor 3 receding corridor anomaly. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/Roster` | Studio only | Dec 20 Floor 3 roster board anomaly. | Keep Studio |
| `places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/LookBack` | Studio only | Dec 20 Floor 3 look-back prop swap anomaly. | Keep Studio |
| `places/game/src/ServerScriptService/GameServer/Services/InteractionService.luau` | Studio newer | Dec 13 retries full sync holds after the eligible crew shrinks. Diff is additive, preserving server validation and the existing visibility changes. | Keep Studio |
| `places/game/src/ServerScriptService/GameServer/Services/SessionService.luau` | Studio newer | Dec 13 adds join quiet time and disconnect handling in the existing Studio test branch. Production session logic is identical. | Keep Studio |
| `places/game/src/ServerScriptService/GameServer/Services/ReviveService.luau` | Studio newer | Dec 13 relocates dead crew to cabin slots on floor change. Diff is additive and retains the R49 purchase and refund handling, including `777361e`. | Keep Studio |
| `places/game/src/ServerScriptService/GameServer/Floors/Level5Floor.luau` | Studio newer | Dec 20 simplifies gate and breaker interaction and fixes valve self-occlusion. Dec 21 caps completed board entries. Earlier listener timeout remains. | Keep Studio |
| `places/game/src/ServerScriptService/GameServer/Floors/Level3Floor.luau` | Studio newer | Dec 13 latches hatch-lamp access across crew shrink. Dec 14 adds job windows and explicitly bypasses the retired arrival talk. | Keep Studio |
| `places/game/src/ServerScriptService/GameServer/Floors/MartyFloor4.luau` | Studio newer | Dec 14 prevents catches through collidable walls and recovers stalled chases while out of sight. | Keep Studio |
| `places/game/src/ServerScriptService/GameServer/Floors/MartyF3.luau` | Studio newer | Dec 14 replaces the overhead and chase logic with visibility and route checks. Dec 20 adds spawn grace. | Keep Studio |
| `places/game/src/ServerScriptService/GameServer/Floors/StepHold.luau` | Studio newer | Dec 12 suppresses repeat dosing penalties on refused Begin. The Dec 11 UserId cooldown key remains. | Keep Studio |
| `places/game/src/ServerScriptService/GameServer/Floors/Level3Windows` | Studio only | Dec 14 server implementation of Dose and Scope job windows. | Keep Studio |
| `places/game/src/ServerScriptService/GameServer/Development/Level3Checks.luau` | Studio newer | Dec 14 tests job-window round trips. Dec 17 checks automatic arrival passage after removal of the talk. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Bootstrap.client.luau` | Studio newer | Dec 14 wires the Floor 3 window controller into startup, preserving Dec 15 device-tier and existing Floor 1/2 wiring. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/InteractionController.luau` | Studio newer | Dec 13 scales margins. Dec 20 expands touch targets and suppresses the bar for one-press work. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/PartyController.luau` | Studio newer | Dec 13 updates the party HUD palette. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/FixtureController.luau` | Studio newer | Dec 21 reduces fixture update work and replaces frequent flicker writes with a scheduled dip. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/ObjectiveController.luau` | Studio newer | Dec 21 uses registered interaction tags and streamlines objective visuals. Dec 13 Floor 1/2 support remains. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/LoreController.luau` | Studio newer | Dec 13 applies the shared proportional HUD scale to lore. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/MechanismController.luau` | Studio newer | Dec 20 stops rescanning the yard once both gate leaves are tracked. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/HazardController.luau` | Studio newer | Dec 21 bounds Floor 5 scans and throttles duct air updates. Removed `stroke` and `_DrainSwirl` were uncalled in Git and date to the Nov 5 Studio export. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/AtmosphereController.luau` | Studio newer | Dec 21 caches per-frame circuit fade values. The existing Dec 15 tier integration remains. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/ControlRoomController.luau` | Studio newer | Dec 14 moves the Floor 4 window lifecycle to JobWindow. Dec 16 smooths the spark flash and Dec 13 scales the margin. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/UiScaleController.luau` | Studio newer | Dec 13 applies proportional margin and panel-fit rules to the HUD. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/FiltrationController.luau` | Studio newer | Dec 20 ties dust shaft brightness to individual lamps while preserving device-tier integration. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/SetPieceController.luau` | both changed | Dec 13 `14f704a` adds quiet light beats and chronological late-join replay, both absent in Studio. | Hold for owner |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/CoinPopController.luau` | Studio newer | Dec 13 and 21 update the coin card, including total count, reduced motion and a stationary fade. The original coin event remains and the file only displays the server-replicated balance. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/SpookController.luau` | Studio newer | Dec 20 swaps the stinger for the vetted asset. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/LightingTiersController.luau` | Studio newer | Dec 21 keeps visible light shadows stable and suppresses the moon on sealed floors, extending the Dec 16 camera fallback. | Keep Studio |
| `places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/F3WindowController` | Studio only | Dec 14 client wiring for the Floor 3 pop-up jobs. | Keep Studio |
| `places/game/src/ServerStorage/ArtTools/F3Shell` | Studio only | Dec 5 shell builder runs against authoring geometry and has no Studio guard. | Hold for owner |
| `places/game/src/ServerStorage/ArtTools/F3Place` | Studio only | Floor 3 placement helper from the Dec 5 authoring pass. The source has no explicit date or Studio guard. | Hold for owner |
| `places/game/src/ServerStorage/ArtTools/F3Fill` | Studio only | Dec 5 machinery placement tool has no Studio guard. | Hold for owner |
| `places/game/src/ServerStorage/ArtTools/RailFit` | Studio only | Dec 5 railing authoring helper has no Studio guard. | Hold for owner |
| `places/game/src/ServerStorage/ArtTools/F3Dress` | Studio only | Dec 5 dressing placement helper has no Studio guard. | Hold for owner |
| `places/game/src/ServerStorage/ArtTools/F3Audit3` | Studio only | Dec 6 placement QA helper has no Studio guard. | Hold for owner |
| `places/game/src/ServerStorage/ArtTools/F3Swap` | Studio only | Dec 6 kit swap utility has no Studio guard. | Hold for owner |
| `places/game/src/ServerStorage/ArtTools/HiddenVent` | Studio only | Dec 6 hidden vent builder has no Studio guard. | Hold for owner |
| `places/game/src/ServerStorage/ArtTools/TextureManifest` | Studio only | Dec 6 edit-time texture manifest generator has no Studio guard. | Hold for owner |
| `places/game/src/ServerStorage/ArtTools/F3BoxScan` | Studio only | Dec 11 oriented-box placement scanner has no Studio guard. | Hold for owner |
| `places/game/src/ServerStorage/ArtTools/ZFightScan` | Studio only | Dec 13 z-fighting scanner has no Studio guard. | Hold for owner |
| `places/game/src/ServerStorage/ArtTools/F2Tools/PropCheck` | Studio only | R50 Floor 2 placement checker (Dec 13 project baseline). Entry point requires Studio Edit mode. | Keep Studio |
| `places/game/src/ServerStorage/ArtTools/F2Tools/Walker` | Studio only | R50 Floor 2 traversal checker (Dec 13 project baseline). Entry points guard Studio Edit or Studio Play server as appropriate. | Keep Studio |
| `places/game/src/ServerStorage/ArtTools/F2Tools/PropCheck_R50` | Studio only | R50 Floor 2 placement checker (Dec 13 project baseline). Entry point requires Studio Edit mode. | Keep Studio |
| `places/game/src/ServerStorage/ArtTools/F5Swap` | Studio only | Dec 21 edit-mode Floor 5 prop swap helper has no Studio guard. | Hold for owner |
| `places/game/src/ServerScriptService/GameServer/Floors/ZZ_MT.luau` | git only | Dec 3 `3ba86f1` holds an earlier Floor 4 Marty server module. Studio export omits it and the sync does not delete Git-only scripts. | Keep git |

## Git changes absent from Studio

- **Cinematics, Level1, Cinematic and SetPieceController** — Dec 13 `14f704a` is an explicitly unpublished Floor 1 change. Config `Cinematics` supplies the `DAWN` lighting preset to the town, tap, and other dawn shots. The cinematic playback's `applySky` applies and restores the saved Lighting settings per shot. Config `Level1` adds the opening quiet blackout for the valve hall and pod lamp. The set-piece Lights dispatch honors `quiet`, and the floor bind replays old beats in timestamp order. Together they preserve the dawn look, avoid unintended flicker and pops, and give late joiners the correct lighting state.
- **ZZ_MT** — Dec 3 `3ba86f1` contains a Git-only older Floor 4 Marty implementation, including `Blackout` and `PowerBack` for blackout state, `Step` for torch-gated movement and `_Grab` for catch and relocation. Kept in Git because the live manifest does not establish whether deletion is intended.

The high-risk service diffs were checked directly. Studio retains Git's existing interaction and revive validation, the prepaid-token rollback and single-refund handling, and the production session flow. The StepHold UserId throttle and the WorkInput first-touch gate from the December multiplayer audits remain present. Matching exports for the other Game scripts were checked against Git after newline normalization.

Studio exports retain their original type directives, including scripts newly tracked in Git. No Luau source was authored. Existing Git line-ending styles were retained. Unguarded Studio authoring and QA helpers are held for the owner because adding a guard would alter their exported source. The guarded Floor 2 helpers are server-only under ServerStorage.

## Verification

- Reviewed 89 rows. The patch changes 72 scripts (50 replacements and 22 exports) and adds 23 metadata files.
- `git apply --check R53_source_sync.patch` passed from the worktree root.
- All 72 patched scripts matched the export after CRLF and final-newline normalization. Scratch files also matched the generated replacement bytes. The scratch copy was removed.
- Selene 0.33.0 new errors compared with Git: 2.
  - `places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyAnim.luau` [incorrect_standard_library_use] standard library global `CFrame.identity` does not contain the field `Lerp` (2).
- `python tools/check_safety.py` on the patched copy: exit 0, lobby: 104 scripts, game: 263 scripts, OK.
