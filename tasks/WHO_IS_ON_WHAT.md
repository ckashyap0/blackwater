# Who is on what

Check this file before you start work, and add a line before you touch a floor or system. Remove or update your line when you finish. One line per claim, newest at the top.

Format: `area | who (person / agent and PC) | since | what | status`

| Area | Who | Since | What | Status |
|---|---|---|---|---|
| R51 quality pass: reference-grade props and lighting, Floor 2 first, then all floors (art/hq/ pipeline, PropCheck for all floors, lighting tiers) | Chinmay's agent (Chinmay's PC, session R50/R51) | 2026-12-15 | Floor 2 now; each other floor gets its own check of claims before any change; BW28_* and Ryan's work untouched without the owner's OK | In progress: Room 1 HQ props all in (Studio v1604, 2026-12-16); next F2 Rooms 2-5 |
| Floors 2 and 1 rebuild (research and room sheets first, then Floor 2 one room at a time, then Floor 1 + ending); Level2/Level1 models, Level2Floor/Level1Floor, Config.Level2/Level1, ClearwellController | Chinmay's agent (Chinmay's PC, session R50) | 2026-12-13 | Owner direction 2026-12-13: Floor 1 build paused (Studio holds the WIP Level1, backup ServerStorage.BackupFloor1.Level1_Placeholder); Floor 2 to be rebuilt at Level3 scale | In progress: Floor 2 rebuild room by room in Studio as Workspace.BlackwaterAuthoring.Level2_R50 (old Level2 stays live until the swap); Room 1 (arrival corridor) first |
| Floor 1 + ending (Level1Floor, Config.Level1, Config.Cinematics.Level1, Level1Checks, vault Floors/Floor 1.md) | Chinmay's agent, side session floor1-ending (Chinmay's PC) | 2026-12-11 | Design + scripts on branch claude/floor1-ending-cf5290 only. No Studio writes: the Marty/integrator session builds it from tasks/Floor1_build_sheet.md | Scripts + checks + build sheet done on branch (selene/stylua clean, Level1Checks not run); Studio build open for the integrator |
| R47: Floor 3 grey face line + real-input tests, F4/F5 bake colour rebake, yard Horizon/PowerGrid + digester roofs + pod shells | Chinmay's agent (Chinmay's PC) | 2026-12-11 | Studio Dec 11 live edits (StepHold jobs, Shift Change, sound pass) synced to git first | Done 2026-12-11 (4814a9b): tapes in talk panel, no Marty outline; F4/F5 rebake skipped (colour shift small) |
| R46 art pass: Floor 3 (collisions, dosing room, block props), in-world signs + fonts on all floors, worst block props on F4/F5 | Chinmay's agent (Chinmay's PC) | 2026-12-10 | Done: dosing fix, Arimo text, F3 safety signs, collisions, 97 mis-based materials, gallery stairs, logo, F3 roof trusses as Blender meshes, yard water no longer pool-blue, rejected glass maps cleared, yard scenery (pods, basin rails, razor wire, utility poles) as Blender meshes. Open: F5 vent ducts, other yard groups (clarifiers, digesters, pipe bridges) still part-built | Part done, saved v1482 |
| Floor 3 (Level3, Level3Floor, Config.Level3, MartyF3, FiltrationController, Level3Checks, arrival + lab props) | Chinmay's agent (Chinmay's PC) | 2026-12-09 | R45: merge R44 parts into the Chemical Plant (owner OK), cut to 6 jobs, Blender rebuilds of arrival + lab props, retire Level3R44 | Done 2026-12-10 (R45 + R45b + R45c council fixes in, place v1464+). Floor 3 is free. Backups ServerStorage.BackupR45, notes AgentNotes.2026-12-10_Floor3_R45Done + 2026-12-10_Floor3_R45b |

## Done (keep the last few for context)
| Area | Who | Finished | What |
|---|---|---|---|
| F4 + F5 interior models (R46e bake) | Chinmay's agent | 2026-12-11 | Props, pipework, trays, wall/floor modules baked to meshes, colliders kept; backups ServerStorage.BackupR46.F5Interior/F4Interior. saved v1494; small bake meshes shadows back on (R46ShadowOn); F3 dosing fix playtested, objective steady; saved v1496 |
| Yard + F5 duct models (R46d bake) | Chinmay's agent | 2026-12-11 | Block props baked to Blender meshes, place v1488, backups ServerStorage.BackupR46.YardBake/YardBake2/F5Ducts, note AgentNotes.2026-12-11_R46d_YardBake |
| Floor 3 A/B switch | Chinmay's agent | 2026-12-05 | Both Floor 3s in game, place v1372, note ServerStorage.AgentNotes.2026-12-05_Floor3_BothInGame |
| Floor 3 | Chinmay's agent | 2026-12-05 | R44 rework, commit 074d5eb, place v1340, backup ServerStorage.BackupR44 |
| Floor 5 | Chinmay's agent | 2026-12-05 | Talk to Marty objective, commit 4ef82f7 |
# Who is on what

Check this file before you start work, and add a line before you touch a floor or system. Remove or update your line when you finish. One line per claim, newest at the top.

Format: `area | who (person / agent and PC) | since | what | status`

| Area | Who | Since | What | Status |
|---|---|---|---|---|
| Floor 2 (Level2, Config.Level2, Level2Floor, Level2Checks, Cinematics.Level2) | Chinmay's agent, floor2 side session (Chinmay's PC) | 2026-12-11 | Design (vault Floors/Floor 2.md) + scripts + build sheet tasks/Floor2_build_sheet.md on branch claude/floor2-9fb177. No Studio changes: the integrator session builds the geometry | Scripts done + 3 Codex reviews + critic round (2026-12-12); waiting for the integrator to build and route it |
| R47: Floor 3 grey face line + real-input tests, F4/F5 bake colour rebake, yard Horizon/PowerGrid + digester roofs + pod shells | Chinmay's agent (Chinmay's PC) | 2026-12-11 | Studio Dec 11 live edits (StepHold jobs, Shift Change, sound pass) synced to git first | Done 2026-12-11 (4814a9b): tapes in talk panel, no Marty outline; F4/F5 rebake skipped (colour shift small) |
| R46 art pass: Floor 3 (collisions, dosing room, block props), in-world signs + fonts on all floors, worst block props on F4/F5 | Chinmay's agent (Chinmay's PC) | 2026-12-10 | Done: dosing fix, Arimo text, F3 safety signs, collisions, 97 mis-based materials, gallery stairs, logo, F3 roof trusses as Blender meshes, yard water no longer pool-blue, rejected glass maps cleared, yard scenery (pods, basin rails, razor wire, utility poles) as Blender meshes. Open: F5 vent ducts, other yard groups (clarifiers, digesters, pipe bridges) still part-built | Part done, saved v1482 |
| Floor 3 (Level3, Level3Floor, Config.Level3, MartyF3, FiltrationController, Level3Checks, arrival + lab props) | Chinmay's agent (Chinmay's PC) | 2026-12-09 | R45: merge R44 parts into the Chemical Plant (owner OK), cut to 6 jobs, Blender rebuilds of arrival + lab props, retire Level3R44 | Done 2026-12-10 (R45 + R45b + R45c council fixes in, place v1464+). Floor 3 is free. Backups ServerStorage.BackupR45, notes AgentNotes.2026-12-10_Floor3_R45Done + 2026-12-10_Floor3_R45b |

## Done (keep the last few for context)
| Area | Who | Finished | What |
|---|---|---|---|
| F4 + F5 interior models (R46e bake) | Chinmay's agent | 2026-12-11 | Props, pipework, trays, wall/floor modules baked to meshes, colliders kept; backups ServerStorage.BackupR46.F5Interior/F4Interior. saved v1494; small bake meshes shadows back on (R46ShadowOn); F3 dosing fix playtested, objective steady; saved v1496 |
| Yard + F5 duct models (R46d bake) | Chinmay's agent | 2026-12-11 | Block props baked to Blender meshes, place v1488, backups ServerStorage.BackupR46.YardBake/YardBake2/F5Ducts, note AgentNotes.2026-12-11_R46d_YardBake |
| Floor 3 A/B switch | Chinmay's agent | 2026-12-05 | Both Floor 3s in game, place v1372, note ServerStorage.AgentNotes.2026-12-05_Floor3_BothInGame |
| Floor 3 | Chinmay's agent | 2026-12-05 | R44 rework, commit 074d5eb, place v1340, backup ServerStorage.BackupR44 |
| Floor 5 | Chinmay's agent | 2026-12-05 | Talk to Marty objective, commit 4ef82f7 |
# Who is on what

Check this file before you start work, and add a line before you touch a floor or system. Remove or update your line when you finish. One line per claim, newest at the top.

Format: `area | who (person / agent and PC) | since | what | status`

| Area | Who | Since | What | Status |
|---|---|---|---|---|
| MP + phone audit (code only: Level4/5Floor talk clock, StepHold, WorkInput touch, MobilePerf) | Chinmay's agent, side session (Chinmay's PC) | 2026-12-11 | Report in vault Project/MP and Phone Audit 2026-12.md; no Studio writes | Done on branch claude/mp-phone-audit-c3f743 (also Level4 reboot, ElevatorService doorway, BlackWaterReach torch block), merged to main + pushed to Studio 2026-12-13 |
| Shop/tokens (TokenConfig, TokenService, CoinService receipts, ReviveService token spend, mystery box token/receipt grants, ReviveOfferController Extra Life card) | Chinmay's agent, shop session (Chinmay's PC, branch claude/shop-d2bf80) | 2026-12-11 | Audit + fixes in git only; no Studio writes (the integrator session pushes) | Done 2026-12-12 on the branch: needs Studio push of TokenService/CoinService (both places), Lobby CosmeticService, Game ReviveOfferController; see tasks/Shop_tokens_checklist.md |
| R47: Floor 3 grey face line + real-input tests, F4/F5 bake colour rebake, yard Horizon/PowerGrid + digester roofs + pod shells | Chinmay's agent (Chinmay's PC) | 2026-12-11 | Studio Dec 11 live edits (StepHold jobs, Shift Change, sound pass) synced to git first | Done 2026-12-11 (4814a9b): tapes in talk panel, no Marty outline; F4/F5 rebake skipped (colour shift small) |
| R48: Marty scares/animation realism (10 parallel branches merged + Codex fixes), Floor 4 room name plates | Chinmay's agent (Chinmay's PC) | 2026-12-12 | 18 Marty scripts pushed to Studio; plates are new parts in Level4.Wayfinding_R48 | Done 2026-12-12 (4251b47), place saved v1517, not published |
| R46 art pass: Floor 3 (collisions, dosing room, block props), in-world signs + fonts on all floors, worst block props on F4/F5 | Chinmay's agent (Chinmay's PC) | 2026-12-10 | Done: dosing fix, Arimo text, F3 safety signs, collisions, 97 mis-based materials, gallery stairs, logo, F3 roof trusses as Blender meshes, yard water no longer pool-blue, rejected glass maps cleared, yard scenery (pods, basin rails, razor wire, utility poles) as Blender meshes. Open: F5 vent ducts, other yard groups (clarifiers, digesters, pipe bridges) still part-built | Part done, saved v1482 |
| Floor 3 (Level3, Level3Floor, Config.Level3, MartyF3, FiltrationController, Level3Checks, arrival + lab props) | Chinmay's agent (Chinmay's PC) | 2026-12-09 | R45: merge R44 parts into the Chemical Plant (owner OK), cut to 6 jobs, Blender rebuilds of arrival + lab props, retire Level3R44 | Done 2026-12-10 (R45 + R45b + R45c council fixes in, place v1464+). Floor 3 is free. Backups ServerStorage.BackupR45, notes AgentNotes.2026-12-10_Floor3_R45Done + 2026-12-10_Floor3_R45b |

## Done (keep the last few for context)
| Area | Who | Finished | What |
|---|---|---|---|
| F4 + F5 interior models (R46e bake) | Chinmay's agent | 2026-12-11 | Props, pipework, trays, wall/floor modules baked to meshes, colliders kept; backups ServerStorage.BackupR46.F5Interior/F4Interior. saved v1494; small bake meshes shadows back on (R46ShadowOn); F3 dosing fix playtested, objective steady; saved v1496 |
| Yard + F5 duct models (R46d bake) | Chinmay's agent | 2026-12-11 | Block props baked to Blender meshes, place v1488, backups ServerStorage.BackupR46.YardBake/YardBake2/F5Ducts, note AgentNotes.2026-12-11_R46d_YardBake |
| Floor 3 A/B switch | Chinmay's agent | 2026-12-05 | Both Floor 3s in game, place v1372, note ServerStorage.AgentNotes.2026-12-05_Floor3_BothInGame |
| Floor 3 | Chinmay's agent | 2026-12-05 | R44 rework, commit 074d5eb, place v1340, backup ServerStorage.BackupR44 |
| Floor 5 | Chinmay's agent | 2026-12-05 | Talk to Marty objective, commit 4ef82f7 |
