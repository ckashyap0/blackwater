# Floor 4 (Main Control Room): action plan

## Checked against main on 1 January 2027 (R107, `b36473f`)
Read only: code and notes on `origin/main`. Studio was closed, nobody played. Studio can be ahead of git. **40 items: 0 done, 33 open, 7 changed, 0 dropped.** "Changed" = still wanted, but the text below no longer fits as written; read the row first. **Studio** = only Studio (or the ears) can confirm the present state; the word then rests on scripts and notes.
Short names: `L4F` = server `Level4Floor`, `M4` = server `MartyFloor4`, `OC` = `ObjectiveController`, `CRC` = `ControlRoomController`. "Branch" = `claude/floor4-build-284879`, not merged; session floor4-build checks it.

| Item | Word | Proof and what to know |
|---|---|---|
| F1 surfaces | **changed**, Studio | Ryan's side wrote on 25 December that four packs outside Floor 3 are not built, among them `BW4N_SheetPanel` (27 on this floor on 23 December). R89 draws every surface before the doors open (`AssetWarmupController:_ShowQuietly`). Count again with `pack_built.py` first; repair only what is left, then run `WarmHolders.Build()` |
| A1 chase start | open | `M4:FinalChase` still calls `_ChaseSpawn`. No `StageFinal`, no `CamCoreD`, `CoreRestart` has 3 shots, `CoreCutSeconds` is 8.1. Ryan has not answered who edits `M4` |
| A2 "..." only | open | `L4F:_RebootDone` calls `CompleteObjective` without `_taskHidden=true`. New since 25 December: the bar says CLOSE THE ELEVATOR during `LiftScene` (Ryan's words). The accept test must allow that line |
| A3 job free when down | open | The lock loop in `L4F:_Step` tests leaving, 20 studs and 120 s, not `EHLifeState` |
| A4 idle player | open | RESTART still refuses with `RebootWaitCrew`; no idle rule |
| A5 outlines | **changed** | Half solved: the five levers share one outline (`OC` `LEVERS`), so five show instead of nine. No room rule, and `OUTLINE_ALWAYS=true` is Ryan's wish. Only the room rule is left: ask Ryan |
| A6 words | open | `Config.Level4` has every old text. `CRC:277` still counts JOBS DONE, `CRC:610` says "Stay close to the core" |
| A7 restart button | open, Studio | No `RebootLampSource` in scripts. `OC:147` outlines `BW28_RebootConsole__05`, not `RebootCap`. The cap now moves when pressed (25 December) |
| A8 breaker marks | open | `_OrderScreen` draws colour blocks only. `Mark` in each cell is the "next" bar, not a symbol: use another name. Ryan asked for no words on the blocks; symbols are not words |
| A9 right side only | open, Studio | `canUse` of the dials has no side test. Easier now: set `EHPromptFace` on `DialDesk` (`InteractAim`, server and client obey it). Fan place: Studio |
| A10 clear the way | open, Studio | No script or note names these colliders. Ryan's side changed walls here on 24 and 25 December: measure again before removing |
| A11 checks | open | No `Level4Checks` on main. Written on the branch |
| A12 lift and revive words | open | `RescueRequired` has no reader on the client. No `PaidReviveHere`, `NotForSaleHere`, `EHNoPurchase`. `ReviveOfferController` changed on 29 December (coins, scare token): read it first |
| A13 working hands | open | No `EHL4Working` on main. Readers of `EHL4Task` today: `F4Ambience:132`, `F4TaskDread:335`, `MartyF4Scares:803, 1294, 1301, 1321, 1371`, client `MartyFloor4:1137, 1145`, `F4ScareSync:530, 556`, and new `InteractionController:136`. The line numbers below are old |
| A14 old settings | open | `Work.Breaker` has no reader: delete. `RebootRadius` has three (`L4F` twice, `MartyF4Core:77`): keep or change those first. `CRC:430` stops every radio call, so `ShowRadioSubtitles` does nothing. Dead `if false and` branches: `M4:2622`, client `MartyFloor4:837, 876`, `OC:577` |
| B1 lamp board | open | No `PermissiveBoard` in code or kits on main |
| B2 Marty gives the work | **changed** | Ryan set L42 on 28 December: "Look for the keycard. Go on." Leave it. Put the new lines (lamps, core, keycard room) into L41 only, which is unchanged |
| B3 plan and signs | **changed**, Studio | R89 took the 16 side signs off the walls (`BackupR89`), by Ryan's order. Chinmay wants signs small and real, never a walkthrough. Propose the floor plan alone first and ask Ryan about the three safety signs |
| B4 facts on the walls | open, Studio | No `ShiftBoard`; 3:12 shows on screens only |
| C1 dials | open | Still a window (`L4F:_OnTask`). Model and script on the branch |
| C2 radio | open | No `RadioStop`. `CrewLine` holds crew lines only (`MartyAtLift`), none by Marty. Model and script on the branch |
| C3 wires | open | Still a window. With the new box change `WirePanel={'BW5_WireBox'}` in `OC` to `BW5_WireBoxV2` |
| C4 terminal | open | `UploadSeconds=6`, no `BW5_LogTerminal`. With the new model change `UploadTerminal` in `OC:147` |
| C5 phone and pad | open | No `EHAimAssist` in `L4F`. Window sizes: Studio |
| C6 a mistake costs | open | No `_Slip`, no `Hurry` in `F4ScareSync` |
| D1 three wheels | **changed** | `RebootSeconds=28`, no stops. New: Marty walks round the drum between 34 and 70% (`F4ScareSync` `roundStep`, 10 studs from the middle, never within 8.5 of a player). The wheels stand 13 to 14 studs out, so a player at a wheel can block his walk, and the 50 stop falls in the middle of it. Fit the two together before any model |
| D2 hand pump | open | Nothing on main. Decide after D1 |
| D3 he knocks | open | `KnockSignal` is there, Floor 4 does not use it |
| D4 first visit | **changed** | The peek at the Hall B door is retired (`F4ScareSync` `draw()`), and the walk round the drum is the core scare now, by Ryan's wish. Drop the standing figure. Left: a first visit without `fake` and `dark`; today `first` only makes the door certain |
| D5 red phase | open, Studio | `LightingTiersController` `STABLE` decides Floor 4's shadows once: on a strong PC every lamp with `Shadows` on, on a middle one only the tag `BWHeroShadow`. Give the four lamps both |
| E1 plant out | open, Studio | The five models were built new on 22 December; no note says they moved |
| E2 Marty's office | open, Studio | No `OfficePage` in scripts. `L4F:Prepare` reads `KeycardSpot1` to `8` already; only the "half of the runs" draw is new |
| E3 one vent | open | No `_OpenCover`; `Level5Floor:_PrepareVents` still serves three floors, so test Floor 3 too |
| E4 pipe ends | open, Studio | No note |
| E5 two rooms | open, Studio | No note |
| F2 light | open, Studio | No note of fewer fittings. Count again: Ryan's side worked on lights on 24 December |
| F3 small things | open, Studio | No note names these after 23 December |
| F4 17 old parts | **changed**, Studio | No `R56WasTransparency`. One of the 17, `BW28_RebootConsole__05`, is what `OC:147` outlines: point that line to `RebootCap` first, or the outline falls back to the hidden `RebootButton` |
| F5 sharpness | open, Studio | No note of a rebuild of the large machines |
| F6 listening | open, ears | Marty's sounds, his steps and the heartbeat were rebuilt between 25 and 28 December. Start the list from zero |

**The score stays 57.** No agreed item is in the game, and nobody has judged the new parts in play. Two categories have a case for one point more after one playtest: technical (the lead measured 52 to 60 fps here on 25 December, and the `Highlight` that slowed every floor sits under `PlayerGui` now) and UI (five outlines, was nine). The walk round the drum and the slow lift scene may help horror; only play can say.

**Backups:** R72 removed old backup folders from the place. Do not count on a `BackupR..` folder named below; make a new one for each batch.

**First, after the lead's word:** ask Ryan three things in one message (who edits `MartyFloor4` and the two scare files, the room rule of A5, the signs of B3). At the same time put in what touches no Marty file (check the claims first): A2, A3, A4, A6, A8, A11, A12. Then A1 with the smooth shot at the red button, because both change the same cut.

---

Round R56, 23 December 2026. Answers `R56_floor4_audit.md` (finding IDs F4-01 to F4-58). Written for a builder who has read nothing else.
**Agreed on 23 December 2026, 10:50 PM.** Chinmay answered Q1 to Q8 in the lead chat and wrote "Ryan agrees". Nothing in this plan has been built.
**Checked against the live game on 23 December 2026, 11:50 PM** (session floor4-build, R64). The table "Checked against the live game" says what changed for each item. Where an item was rewritten it says "Rewritten 23 December".

**Before the first batch:**
1. Wait for the finish note of Ryan's agent (`Ryan_Dec22_floor4_night.md`, claim "evening: Ryan's agents are in Floor 4 again"). Nothing changes in Studio on Floor 4 before that.
2. The usage was reset on 23 December, 11:15 PM, and Chinmay asked to go on. Offline work runs now (`tasks/R64_floor4_build.md`).
3. Done on 23 December, 11:50 PM: the check against the live game, below. Repeat it for the files Ryan's agent still has open, once the finish note is there.

## Decisions of the owners (23 December 2026)
In quotes: Chinmay's own words. The items below already follow these answers.

| # | Question | Answer | Items |
|---|---|---|---|
| Q1 | May the chase objective say "Run to the lift"? | **No.** "Keep ..." | A2 |
| Q2 | May three jobs leave their windows and move onto the machines? | **Yes**, "but keep a similar interface true to the setting" | C1 to C3 |
| Q3 | May Marty speak through the Monitoring radio, one line, only here? | **Yes**, "but keep it in the normal dialogue box that we use for hale and marty" | C2 |
| Q4 | May the plant equipment leave the offices? | **Yes** | E1, E2 |
| Q5 | Is one page readable on this floor? | **Yes**, "don't make it floating" | E2 |
| Q6 | Is the paid revive offer hidden on this floor until the chase passes its test? | **Yes.** Owned revives keep working | A12 |
| Q7 | Does a solo catch still end the run? | **Yes**, unchanged | none |
| Q8 | May the 17 old `BW28` parts be hidden, and the five inside the old upload terminal go into the backup with it? | **Yes** (Chinmay). Only these 17 parts, hidden and never deleted. Every other `BW28` part stays untouched | F4, C4 |

Settled, not a question: the teammate revive (Chinmay, 22 December), and plain holds for breakers (Ryan, 22 November).

## Checked against the live game (23 December 2026, 11:50 PM)
Read in Edit mode, nothing changed. 34 live scripts differ from git at that moment; Floor 4 is ahead of git in both `MartyFloor4` files, `F4ScareSync`, `MartyF4Scares`, `MartyLiftBang`, `F4TaskDread`, `F4Ambience`, `ElevatorService`, `LightingTiersController` and `AssetWarmupController`. `Level4Floor`, `Config.Level4`, `ControlRoomController`, `ObjectiveController`, `ElevatorPolicy`, `ReviveService`, `InteractionService`, `StepHold` and `MartyTalk` are the same in both. In `Cinematics` and `Cinematic` git is ahead (Floor 1 dawn sky): change single lines there, never write the whole file.

| Item | Verdict | Why |
|---|---|---|
| F1 | **Rewritten** | The colour maps are there now. What is missing is Roblox's own build of 27 of 264 packs, 14 of them walls, floors and ceilings |
| A1 | **Rewritten** | Same idea. The spot is called `ChaseSpawn_West`, the chase has its own 20 Hz clock and speeds up from standing. Waits for Ryan's agent (`MartyFloor4`) |
| A2, A3, A4, A5, A6, A8, A9, A14 | Right | Scripts, parts and places are as the plan says |
| A7 | **Rewritten** | The button now has Ref `RebootCap`, and the button you see is a new model with a press animation |
| A10 | Right | The named colliders, straps, cones, tower, barrier and clock are where the plan says. The seven `Nov26.Paper` colliders were not counted again |
| A11 | Right | Tests for the staged chase start wait for A1 |
| A12 | **Rewritten** | The purchase runs through the server answer `NeedPurchase`, so the rule belongs there |
| A13 | **Rewritten** | Two more readers of `EHL4Task`: the server's `F4ScareSync` and three more places in `MartyF4Scares`. Waits for Ryan's agent, the server half does not |
| B1, B2, B3, B4 | Right | Free places and talk sets are unchanged |
| C1, C2, C3 | **Rewritten in one point** | Ryan's new job scare plays inside an open job window. Without the windows it would only be left at the upload. See "The job scare" at the top of batch 4 |
| C4, C5 | Right | `Floor4Security` now draws pictures on idle monitors. It leaves a screen alone that has its own text, so C4 keeps its text on the screen |
| C6 | **Rewritten** | Scares are planned by the server now, with fixed gaps |
| D1, D2, D3 | Right | The core peek of `F4ScareSync` asks for a restart that runs for 6 s and stands under 80%. Both still work with stops |
| D4 | **Rewritten** | `F4ScareSync` draws the scares of a run for the whole crew, no longer each screen for itself |
| D5 | **Rewritten in one point** | Ryan's agent changes which lamps on this floor may cast shadows |
| E1 to E5 | Right | All five plant models and every named object stand where the plan says |
| F2 | Right | 171 lights and 52 with shadows today (was 175 and 52) |
| F3 | **Rewritten in one row** | `BulkheadRed` is gone. The four `EmergencyLight` models have its place |
| F4 | Right | All 17 parts are there and visible |
| F5, F6 | Right | |

**New since the plan, good to know:** the lift doors on Floor 4 wait up to 20 s until every player's textures are loaded (`FloorReadyGate`), so a new model has to be in the texture lists before a test says anything about loading. After every import run `ServerStorage.ArtTools.WarmHolders.Build()` in Edit mode. Push buttons have one shared press look (`ButtonPress`, tag `BWPressCap`): C1, C4 and D1 use it for buttons and never make their own.

## Read this first
- **Where things are.** Models: `Workspace.BlackwaterAuthoring.Level4`, written `L4.` below. Positions are authored coordinates. In play the floor stands 150 studs higher (y -130 becomes 20), so scripts use offsets from a part, never world numbers. The floor is y -130, ceilings about y -114.
- **Scripts** (git mirror `places/game/src`): `Level4Floor` and `MartyFloor4` (server) in `ServerScriptService/GameServer/Floors`; `StepHold` beside them; client `MartyFloor4`, `MartyF4Scares`, `F4TaskDread`, `WireCables`, `MartyTalk` in `ReplicatedStorage/Game/Shared/Utilities`; `Level4` and `Cinematics` in `.../Shared/Config`; `ControlRoomController`, `ObjectiveController`, `SetPieceController` in the client controllers.
- **Holds** run 0.5 s longer than their number unless the definition has `quick=true`. Every hold below is the number in the script and none uses `quick` unless it says so.
- **Refs.** Scripts find parts by the attribute `Ref`. Keep every `Ref`, tag, attribute and part name listed under an item.
- **Security rules for every item.** The server decides. A client sends no progress and no result except through `InteractionService`. Every `complete` checks stage, distance (the service does 8 studs) and `EHLifeState` Alive. Puzzle answers may replicate as attributes, as they do now. After a change to a server file run the server review from `CLAUDE.md`.
- **Backup.** Before a batch: copy the scripts and models it touches into `ServerStorage.BackupR56.<Batch>`, each with `BackupOf` = its full name. Never edit `BW28_*` parts.
- **Models.** Blender only, one FBX per batch, 1 stud = 0.28 m. Kit imports arrive at 100 times scale. Local Y up, local -Z front, pivot at the base centre unless stated. Box collision. Colour, normal and roughness maps. 256 px per stud on what a player holds or reads, 128 elsewhere. Wear: chips at edges and hand height, rust under fasteners, dust on top faces. Colours: cream enamel (196,186,160), works green (86,104,92), dark steel (56,57,56), oxide red (118,38,30). Print is Arimo.
- **White after import:** the known upload fault. A blank surface needs its colour map and its normal map uploaded fresh, on a new SurfaceAppearance (end of `tasks/R55_yard.md`). Run `ArtTools.TexturePackRetry`, then `ArtTools.DrawCheck`.
- **Proof codes:** R1 fixed Play captures beside the reference shots. R2 gap and overlap script. R3 block against mesh count. R4 walks and runs. R5 blind critic. R6 clean console, checks pass, Floor 3 loads.

## Build order
Each batch is one Studio turn of 45 minutes at most, leaves the floor playable, and ends with a save. Offline work comes first.

| Order | Batch | Items | Offline first | Needs | Score after |
|---|---|---|---|---|---|
| 1 | Surfaces draw | F1 | Re-upload maps | - | 60 |
| 2 | Fair chase and quick repairs | A1 to A14 | All scripts, checks | - | 65 |
| 3 | A reason | B1 to B4 | Board, plan, signs, texts | 1 | 68 |
| 4 | Hands on machines | C1 to C6 | Models, scripts | 2 (A13) | 73 |
| 5 | The climax | D1 to D5 | Wheels, scripts | 2 (A1), 1 | 78 |
| 6 | Rooms | E1 to E5 | Office props | 1, 3 | 80 |
| 7 | Light and leftovers | F2 to F6 | Small models | 1, 6 | 82 |

After batch 2 stop and run the escape test (A1). Build nothing else until it passes. The last three points to 85 come from a real crew, a phone and a listening pass, not from building.

**In progress, not in this plan:** the six chase and camera fixes of `R62_floor4_catch_fixes.md`, saved in v1866. A live catch, the lean and the first steps still need a test.

# Batch 1: surfaces draw

### F1. Repair the surfaces and textures that do not load
- **Rewritten 23 December.** All 1,238 SurfaceAppearances have a colour map now and one has no normal map (it was 191 without colour). `python tools/studio/r55/pack_built.py Level4` says 237 of 264 packs are built on Roblox's side. Not built: the surfaces HallFloor, PaintedSoffit, WallTile, QuarryTile, Block, OfficePaper, CastConcrete, VinylTile, FibreCeiling, LinoBrown, RaisedFloor, DadoTile, BoardPaint, SprayedSoffit, BluePanel (prefix `BW4N_`), `BW4_PaintedBlockCream`, `BW4_BoardConcrete`, `BW5_P_PaintGrey`, and the props `BW5_CorePlatformR`, `BW5_ShelvingA`, `BW5_Notebook`, `BW5_HeaderR`, `BW5_ControlDeskBody`, `BW5_S08_RustDeck`. No pack at all: `BW5_TimecardTray`, `Gantry_Hoist`, `BW5_MaintenanceCart`. Ryan's agent has the texture lists this evening, so start from its finish note. A fresh upload did not cure this in the yard: try one surface first and count again after an hour. The steps below stay for what is still blank after that.
- **Solves** F4-42 (M3, L4). **Priority** 1. **Size** medium, mostly offline. **Backup** `BackupR56.B1_Surfaces`.
- **Walls and floors:** the ten `MaterialService` variants CastConcrete, BoardPaint, DadoNavy, VinylTile, RaisedFloor, BluePanel, QuarryTile, TanPlaster, HallFloor, DadoBrown (prefix `BW4N_`). Upload each colour map and normal map again as new images. Set `ColorMapContent` and `NormalMapContent`. Keep `StudsPerTile`, `BaseMaterial` and the names, so no part changes.
- **Props:** 191 SurfaceAppearances whose colour is None and whose normal map failed. Group them by source file, upload each map once, put a new SurfaceAppearance on every user of that map.
- **Accept:** `DrawCheck` reports 0 missing. Repeat the pictures of `tasks/R56_floor4/shots2` (views in `shots.json`): every wall and floor shows its pattern, and nothing from the audit's section "White objects" is plain white. Also look once in the published game, because the fault may be Studio's alone. (R1)
- **Then** judge again the 34 kinds marked "fix (texture)" in the audit's object table. One that still looks merely acceptable goes on a replacement list for the owners.

# Batch 2: fair chase and quick repairs
Backup `BackupR56.B2_Scripts` (Level4Floor, both MartyFloor4, Config.Level4, Cinematics, ControlRoomController, ObjectiveController, ElevatorPolicy).

### A1. Marty stands in the far corner, in view, before he runs
- **Solves** F4-02, F4-41 (H1, G3). **Priority** 1. **Size** medium. **Scripts:** `Level4Floor:_RebootDone`, server `MartyFloor4:FinalChase`, `Config.Cinematics.Level4.CoreRestart`, `Config.Level4`.
- **Now:** `_ChaseSpawn` looks for an unseen spot and may choose one 139 studs away.
- **New:**
  **Rewritten 23 December:** the spot's name is `ChaseSpawn_West`. The chase now runs 20 times a second on its own clock (`MartyFloor4:Prepare`), he speeds up from standing at 15 studs a second squared, and he never stops while a route is worked out. A start time in the future still holds him. `PowerBack` sets his state to `Done` before the cut, so `StageFinal` has to start from `Done`. `MartyFloor4` belongs to Ryan's agent until its finish note.
  1. New settings: `Chase={Spawn='ChaseSpawn_West',StageAt=7.2,CutShot=1.4,Slots={{-4.5,-154.2},{-1.5,-154.2},{1.5,-154.2},{4.5,-154.2}}}`. It is `L4.MartyF4.ChaseSpawns.ChaseSpawn_West` at (-34,-130,-177). A sight test on 23 December showed it in view, head to knee, from all four slots.
  2. Two invisible parts in `L4.12_Cameras`: `CamCoreD` at (6,-124.5,-156) and `CamCoreD2` at (3,-124.8,-157.5), both looking at (-34,-125,-177), with matching `Ref`s, Anchored, CanCollide and CanQuery false.
  3. Fourth shot on `CoreRestart`: `{from='CamCoreD',to='CamCoreD2',dur=1.4,ease='Sine',fov={38,33}}`. Add the grade key `{t=8.8,sat=-.1,con=.3,bri=-.04,tint={206,218,222},bloom=.15}`. Set `CoreCutSeconds` from 8.1 to 9.5.
  4. At `Cinematic.LEAD+7.4` seconds, the moment shot 4 begins and the camera looks away from the door, the server moves every Alive player to a slot, in order of `UserId`, facing +Z (the door). Set y with a downward ray, as `SetCheckpoint` does. Slots as offsets from `RebootZone` (0,-127,-179.1): z +24.9. Downed players stay where they are.
  5. New `MartyFloor4:StageFinal(holdUntil)` at `LEAD+7.2` (`StageAt`, just before shot 4, so that his place has replicated): `_Snap`, publish him at the spawn facing the slots' centre, state `Chase`, `self.chaseAt=holdUntil`. `_ChaseStep` holds him while `os.clock()-chaseAt` is below `CHASE_HOLD`, so a time in the future keeps him still. `holdUntil` = the moment `FinalChase` fires (`LEAD+CoreCutSeconds+1.6`).
  6. `FinalChase` never calls `_ChaseSpawn`. If `StageFinal` ran it sets `finalChase=true`, `ChaseAt` and `SetCheckpoint` only. Otherwise it uses the same spot.
  7. After a revive into this chase: put the player on slot 2 and Marty back on the spawn with 2 s of hold.
- **Edge cases:** nobody Alive: skip staging, let the run end as now. A player leaves during the cut: their slot stays empty. A player in a vent when 100% lands is moved like the others and `EHInVent` is cleared.
- **Why this distance:** the gap is 37 to 45 studs. Worked out from his speeds (9.5 rising to 14.25), over 150 studs at a 39 stud gap: a player who sprints survives 3 s of hesitation, one who only walks survives 1 s, one who stands 4 s is caught. This is arithmetic from before the new start from standing, which gives the crew a little more. The test below decides.
- **Accept (20 runs at real speed with keys, collision drawn):** ten through the Control Room, five by each corridor. Sprinting at once: 20 of 20 reach the lift. Standing still: caught every time. Walking at once: 8 of 10 or better. He appears at the corner in 20 of 20. Failing on speed: change `CHASE_HOLD` first, in steps of .3, not his speed. (R4)

### A2. The chase objective shows "..." and nothing else
- **Solves** F4-03. **Size** small. `Config.Level4.Text.Chase` stays `'...'` (Q1). In `_RebootDone`, set `_taskHidden=true` before `CompleteObjective`, so "Get in the lift and go down" never flashes; `_Publish` runs again at `LEAD+CoreCutSeconds+.4` as now.
- **Accept:** a 10 Hz log of `TaskText` with `TaskActive` true shows only the restart line and then "...".

### A3. A job is free the moment its player goes down
- **Solves** F4-18 (H2). **Size** small. In `Level4Floor:_Step`, the lock loop also releases when `l.player:GetAttribute('EHLifeState')` is set and is not `Alive`. Delete the 120 s limit only for a player who is within range and pressing (no `Cancel` for 120 s stays the limit for Upload).
- **Accept:** check in A11: down a stand-in on Upload, a second player opens it within 0.5 s.

### A4. One idle player cannot hold the crew
- **Solves** F4-04 (H2, H4). **Size** medium. **New rule in `Level4Floor`:** an Alive player who has moved less than 1 stud and started no hold for 30 s is idle. Server positions only.
- When somebody presses RESTART with an idle player outside: toast to the presser "Waiting for <name>", to the idle player "Your crew is restarting the core. Moving you in 5". After 5 s, if still idle, move them to a free slot of A1. Then the restart may start. In the Lift stage the same rule moves them into the cabin when everyone else stands inside, never while Marty is within 25 studs of them.
- **Edge cases:** Downed players are not idle. A player who moves cancels it. Never in solo. At most once in 60 s per player.
- **Accept:** stand-in idle outside, restart starts 5 to 6 s after the press. A player who steps once is not moved.

### A5. Outlines: this room, or the nearest job
- **Solves** F4-19 (G2, X20). **Size** small. **Script:** `ObjectiveController`, only when `EncounterId` is Level4 and `Stage` is Jobs. Each frame group (4 times a second): show targets in the same room box as the player. If there are none, show the one target nearest by straight distance. Room boxes: the 14 rooms in the map table at the end, plus 1 stud. For Breakers count five levers as one job.
- **Accept:** from Hall A one outline shows. In the Control Room, before any job: the levers and the desk, nothing else.

### A6. Words
- **Solves** F4-05, F4-20 to F4-23. **Size** small. `Config.Level4` and labels:

| Where | Now | New |
|---|---|---|
| `Jobs[1].name`, label | Upload the security logs, UPLOAD LOGS | same |
| `Jobs[2].name`, label | Fix the wiring, FIX WIRES | Reconnect the field wiring, CONNECT WIRE |
| `Jobs[3].room`, label | Control Room walkway, FLIP | Control Room, PULL BREAKER |
| `Jobs[4].name`, label | Line up the pump dials, SET DIALS | Set the pump dials, SET DIALS |
| `Text.KeycardIn` | Find the keycard (check the %s) | Find the keycard: look in the %s |
| `KeycardSpots` Room attribute | Monitoring Room | Monitoring |
| `Text.Jobs` | Do the jobs on your list (%d/%d) | Get the core ready to restart: do the jobs on the board (%d/%d) |
| `Text.Reboot` | Restart the system: press the red button in the Core Room | Every light went out. Restart the core in the Core Room |
| `Text.Rebooting` | Stay in the core room while it restarts (%d%%) | Restart the core: turn the wheel under the lit lamp (from batch 5; until then unchanged) |
| Restart hint | Stay close to the core | Stay in the core room |
| Button | RESTART | RESTART CORE |

- The count shows in the bar only. Remove it from the job list title and the mimic screens (`JOBS DONE`), which keep `CORE OFFLINE`.
- While a player stands within 7 studs of a part with `L4Screen` or a `Gauge` and faces it within 35 degrees, fade the objective text to 100% transparent over .2 s, and back.
- **Accept:** picture from the `breaker` view: order screen readable, no text over it.

### A7. The restart button can be found
- **Solves** F4-06 (G2, L5). **Size** small. Add under `L4.Interactables.RebootConsole`: invisible part `RebootLampSource` (.4 cube, no collision) at (0,-122.6,-180.2) with a SpotLight down (Face Bottom): Brightness 2.2, Range 9, Angle 60, colour (255,244,224), Shadows off, Enabled false. The client lights it with `BlackoutAt`, 1.5 s after the red lamps, and turns it off when the restart starts. The outline goes on `RebootCap` in place of `RebootButton`. (Rewritten 23 December: `RebootConsole.Button` has that Ref already. It is hidden, and the button you see is `Dressing.CoreRoom.CoreSurrounds.BW5_RebootButtonBaseR` with the tag `BWPressCap`. Keep its tag and attributes. The outline is drawn from a stand-in, so the hidden one works: check that both sit in the same place.) The prompt stays on `RebootButton`.
- **Accept:** `dark_core_console` view: a white pool on the button, a round outline, both seen from the core door.

### A8. Breakers can be told apart without colour
- **Solves** F4-13 (H1). **Size** small. Five marks: red circle, yellow triangle, green square, blue diamond, white cross. On each of the five blank plates under the levers (already on `BW5_BreakerCabinet`, plate centres near y -127.7, read them off the mesh, z -85.1/-87.3/-89.5/-91.7/-93.9, front face x 20.45): a SurfaceGui on a new part `BreakerPlate1..5`, 1.05 by .22 by .03, cream, with the mark in dark ink .18 high and the colour's name in Arimo. On `BreakerScreen`, `_OrderScreen` draws the same mark, black, centred on each block, half the block high. Change the arm `BW5_BreakerArmYellow` tint towards (222,178,40) so it matches its block.
- **Accept:** the `breaker` picture turned to greyscale can still be solved by a person who has not seen it.

### A9. Prompts from the right side only
- **Solves** F4-16. **Size** small. `BW4Dial*` and `BW4JobDials` `canUse`: refuse with `Unavailable` when the player's z is below the desk centre in the desk's own frame (`DialDesk.CFrame:PointToObjectSpace(root).Z < 0`; the gauges face +Z). Desk fan in Monitoring (`F4DeskFan2` at (117.5,-126.2,-75.7)): move it onto the disk cabinet by the south wall, to (92.0,-125.0,-85.3), base on the cabinet top at y -125.65. That spot was free on 23 December. Its hitbox follows the model.
- **Accept:** no SET DIALS prompt from four points behind the desk. TUNE RADIO shows from everywhere in front of the set, TURN OFF never does.

### A10. Clear the way
- **Solves** F4-07, F4-50, F4-51 (G3, M7). **Size** small. `CanCollide=false` on the invisible colliders with nothing visible inside: both parts named `Collision` in `Dressing.CorridorServices.LiftingTrolley` (its models and those of `RV2_Gantry` beside it are all hidden); in `Dressing.CoreRoom.CoreSurrounds` the two `PipeCollider` at (2,-127,-157.7) and (-2,-127,-157.7) and `LadderCollider` at (6.7,-125.4,-160.8); the eleven `Dressing.MountHardware.Strap_FireExtinguisher` whose extinguisher is gone; the seven `Nov26.Paper`. Coordinates of each: lines marked GHOST in `tasks/R56_floor4/geom.txt`. Look at the ladder first: if the new core platform shows a ladder within .5 studs, move that collider onto it. Notice boards: collider depth equal to the board. Hall B: move `ScaffoldTower` from (11,-124.8,-122.1) to (46,-124.8,-122.2), a stretch of north wall without a door, free on 23 December. `RepairBarrier` goes from (11,-128.4,-130.6) to (46,-128.4,-125), and the two `HazardCone`s from (7.5,-129.2,-130.4) and (14.5,-129.2,-130.4) to (42.5,-129.2,-124.5) and (49.5,-129.2,-124.5). Do not use x 24 to 36: the Locker Room door is there. Wall clock at (10,-117.5,-72.6): to (7.6,-117.5,-72.6), the free wall between the north door and the right annunciator. The stack chair at (-36,-128.4,-99) in the Supervisor's Office enters the workstation: move it to (-37,-128.4,-99.5) (E2 later moves the desk).
- **Accept:** free width at body height is 9 studs or more every 4 studs along Hall B and 8 in Hall A, using the sweep in A11. R2 script finds no overlap above .1.

### A11. Development checks for Floor 4
- **Solves** F4-56 (R6). **Size** medium. New `ServerScriptService/GameServer/Development/Level4Checks` in the shape of `Level3Checks` (runs only with `RunDevChecks`). Tests: stages in order; wrong and right breaker; each job's finish; lock released on down, leave, 20 studs; restart needs the Alive crew; idle rule; chase start always at the corner and never between a player and the door, 50 seeds; objective text per stage; every `Ref` in this plan exists; free width sweep of both halls; wheels rules of D1 when they land.
- **Accept:** all pass twice in a row.

### A12. The lift and the revive say what is going on
- **Solves** F4-38 to F4-41. **Size** small. When `ElevatorPolicy` answers `RescueRequired`, everyone in the cabin sees "<name> is down. Help them, or wait <n> s" (n from the down timer, once a second). A player going down for the first time on this floor sees the present text plus "Next time he catches you, it is over". Down timer, revive hold and `DOWN_AWAY` (7 s) stay. Paid offer (rewritten 23 December): the server decides. On Level4, while `Config.Level4.PaidReviveHere` is false (new, default false per Q6), `ReviveService` answers `NotForSaleHere` in place of `NeedPurchase`, and marks the player with `EHNoPurchase=true` while the offer is open, so `ReviveOfferController` shows no price and no buy button to someone without a life. Owned lives, tokens and the gamepass still work. The live `ReviveOfferController` is ahead of git (shorter fades): start from the live one.
- **Accept:** two real players: one goes down in the core room, the other in the lift reads the line; the timer ends and the lift leaves. A rescue by a friend who stays within 30 studs works in 3 of 5 tries. If not, raise `DOWN_AWAY` on this floor to 10.

### A13. Scares listen to working hands, not to windows
- **Solves** F4-57. **Size** small. **Do this before batch 4.** New player attribute `EHL4Working=<job id>`, set by the server when a hold on any interaction of a Floor 4 job starts, and cleared 6 s after the last hold ends, on finish, at 20 studs, or when the player is not Alive. Upload sets it while its window is open. Replace the reads of `EHL4Task` with it (rewritten 23 December, line numbers of the live scripts): `F4Ambience:132`, `F4TaskDread:335`, `MartyF4Scares:738`, client `MartyFloor4:1110` and `:1118`. The job scare has six more readers (`MartyF4Scares:1182, 1188, 1212, 1258`, `F4ScareSync:534, 560`): see "The job scare" in batch 4. The attribute itself is written in `Level4Floor` and can go in first. `MartyWhisper.Task('L4:'..id)` moves from the window's opening to the attribute's first change to that id. `EHL4Task` stays for the Upload window only. "Never at the breakers" (Ryan, 29 November) stays: `behind` returns for `Breakers`.
- **Accept:** hold on a dial for 2 s: the room thins (`F4TaskDread.Build()` rises) and the behind-you scare can start. At the breakers it cannot.

### A14. Old settings
- **Solves** F4-58, F4-35, F4-36. **Size** small. Delete `Work.Breaker`, `ShowRadioSubtitles`, `RebootRadius` if no reader remains (search first). Ambient list: never the same line twice in a row. Delete the unreachable hunt, grab and neck branches (`if false and`, `RED_QUIET` paths) after the escape test passes, in a commit of its own.

# Batch 3: a reason
Backup `BackupR56.B3_Reason`.

### B1. The permissive board
- **Solves** F4-10, F4-22 (G2, L1). **Size** medium. **Reference:** a 1970s interlock panel, "all permissives made before start".
- **Model** `BW5_PermissiveBoard`: 8.0 wide, 4.2 high, .45 deep. Cream enamel sheet on a dark steel frame with four corner bolts, a conduit (.35) from its top edge to the ceiling. Five round lamp bezels, diameter .7, 1.45 apart, on one row 1.0 below the top; a legend plate (1.35 by .42, letters .24 high, two lines where needed) under each; one larger bezel (1.0) centred 1.0 above the bottom. Lenses are six separate meshes `PermitLamp1..5` and `PermitReady`, domed .12. 3,500 triangles at most, one 1024 set for the sheet (128 px per stud), one 256 set for the lenses.
- **Legends, Arimo capitals, dark ink:** LOGS, FIELD WIRING, MAIN BREAKERS, PUMP SETPOINTS, RADIO LINK, and CORE READY under the large one. Title strip on top: CORE RESTART PERMISSIVES.
- **Place:** west wall of the control room, above the open window to the Supervisor's Office, centre (-23.3,-118.7,-96), facing +X. The wall face is at x -23.55, so the back sits on it. It covers y -120.8 to -116.6 and leaves the window (y -126 to -121, z -102 to -90) open. The place was free on 23 December. From the middle of the room it is 24 studs away, so the letters are large. Parent `L4.Dressing.ControlRoom`. Box collision.
- **Behaviour (client, `ControlRoomController`):** lamp n lights from `Job<id>At` in the order Upload, Wires, Breakers, Dials, Radio. Off: glass (70,44,20). On: (255,176,72), EmissiveStrength 1.5, with the relay click from `F4TaskDread` (`9114212934`) at volume .4, range 40. `PermitReady` turns green (110,220,130) for 1.0 s after the fifth, then everything dies with the blackout. The blackout starts 1.2 s later than now: `task.delay(1.2, Blackout)` in `_FinishJob`.
- **Accept:** seen from both doors. A late joiner sees the right lamps. Four testers asked "why do these jobs?" answer in one sentence.

### B2. Marty gives the work
- **Solves** F4-26, F4-27, F4-37's twin. **Size** small. `MartyTalk` sets, same timing rules, about 19 s:

| Set | Who | Line |
|---|---|---|
| L41 | him | Hey. Is everything alright? |
| L41 | you | No! You weren't normal back there! |
| L41 | him | You're seeing things. Don't worry about it. |
| L41 | him | The core's down, and the lift won't go past here without it. |
| L41 | him | Five lamps on the board in the control room. Light them all, then restart it. |
| L41 | him | Keycard's in the %s. I left it there. |
| L42 | him | Five lamps, then the core. I'll be around. |

- `%s` = `KeycardRoom`. `MartyTalk.Duration` counts the filled text. The barrier logic does not change.
- **Accept:** the talk ends, the barrier drops, the bar names the same room as Marty. A second player joining mid-talk is let through by the floor clock as now.

### B3. A floor plan and three signs
- **Solves** F4-53 (G2). **Size** small. Rule: small, plain, true to a real works. Never a walkthrough.
- `FloorPlan4`: printed sheet behind a scratched plate in a steel frame, 4.0 by 3.0 by .12, on the east wall of the north spine, centre (7.7,-124.5,-50), facing -X. Line drawing of the 14 rooms with the plate numbers, a "YOU ARE HERE" dot at the spine. Arimo, dark ink on aged paper (214,206,184). 1024 map.
- Safety signs from Floor 3's kit (`Level3.15_R45.SafetySigns`, clone, 1.6 by 1.1): DANGER / HIGH VOLTAGE beside the wire box at (-119.6,-123,-114) facing +X; NOTICE / AUTHORISED STAFF ONLY beside the server door at (-86.9,-123,-73) facing +X side of the corridor; WARNING / HOT SURFACES on the core room's north wall at (18,-122,-152.5) facing -Z.
- **Accept:** a tester who has the plan finds Monitoring without the outline. No sign holds an arrow.

### B4. Facts on things players walk past
- **Solves** F4-28, F4-34. **Size** small. (a) All six wall clocks stand still at 3:12. (b) The chart recorder in the Supervisor's Office (`F4ChartCabinet`): the trace runs flat, then drops at a printed 03:12. (c) `ShiftBoard`: a painted board, 3.6 by 2.6 by .1, in Hall A at (12,-123.8,-71.6) facing +Z, columns SHIFT, NAME, IN, OUT; rows VOSS M., MERCER B., OKAFOR D.; every OUT cell is empty. (d) A locker in the Locker Room (bank at (41,-126.4,-105.6), third door) with the name strip MERCER.
- Names and dates: check against the story document before drawing. The year stays off the board.
- **Accept:** each reads from 6 studs in game light.

# Batch 4: hands on the machines
**Q2, how the lead reads "a similar interface true to the setting":** a player who knows the old windows knows the machine at once. Keep the same picture on the machine's own face: three round gauges side by side with a green mark, one frequency strip with a moving needle, wires from left to right with letters A to D, in the same order and colours. Build it from plant hardware of the time (enamel, bakelite, brass tags, lamps). No panel that hangs in the air and no modern screen. Right and wrong stay as clear as in the windows: a lamp or a sound at the machine. Take one picture of each old window before its code goes, and put it beside the new machine for Chinmay.
Backup `BackupR56.B4_Machines` with the full `L4.Interactables`. Needs A13 first. **Engine for all three:** `StepHold`, registered as on Floor 3 (`Level3Floor.luau:524`): a plain hold whose `complete` calls `sh:Land(player)`, with `sh:_Spin(); sh:Refresh()` after registration and a refresh 12 times a second while the stage is Jobs. `BW4Task` windows for Dials, Radio and Wires, their `_OnTask` branches and their client code go. Hold number .3 for every step (.8 s real). `lineOfSightModel` = the machine.

**The job scare (new, 23 December).** Ryan asked for one jump scare during the jobs: "have him jumpscare at least once while doing the tasks", not at the breakers, once, and only for the player who does the task. `F4ScareSync` draws Upload, Wires, Dials or Radio, and `MartyF4Scares` plays it when that player's window has been open for 1.2 s and is half done. C1 to C3 take three of the four windows away, so the scare has to move with the jobs. That is part of this batch, not a later repair:
- "In the middle of it" becomes: this player has landed two steps of that job, and the last hold ended less than 4 s ago or is still running. The server knows both, so `F4ScareSync` reads `EHL4Working` and a new attribute `EHL4Steps` (steps this player landed on this job).
- `PLAY.job` needs no window then. It hides the window only for Upload.
- The scare never starts during a hold on a wire end or a needle that is still moving, and the hold is not cancelled by it.
- Both files are Ryan's agent's. Ask it to make these edits, or to say we may, before the first window goes. No window goes before this works.

### C1. Pump dials: three knobs and a SET lever
- **Solves** F4-09, F4-11, F4-16. **Size** medium.
- **Model, on `L4.Interactables.MainControlDesk`** (body stays): `DialKnob1..3`, black bakelite skirted knob, diameter .75, height .4, white pointer line, 700 triangles, own mesh, pivot at its axis. On sloped cream blocks (1.1 by .35 by .9, 20 degrees towards the player) at x 3.6, 0 and -3.6, z -100.5, base on the desk top at y -126.95. Knob 1 is on the player's right, as `DialNeedle1` is. The keyboard stays at z -99.8, in front of the middle block. The invisible `NoStand_MainControlDesk` above the desk stays. `DialSetLever`: red ball lever 1.0 high on a .8 by .5 plate at (5.5,-126.95,-100.4), Refs `DialSet`, `LeverRef`, throw 60 degrees. `DialMark1..3`: green pointer, .10 by .30 by .03, on each gauge rim, moved by the client with the needle's own `PivotFrame`.
- **Rules (server):** each needle has six notches: 10, 26, 42, 58, 74, 90. At `Prepare`, targets are three notches from 2 to 6, not all equal. Needles start on notch 1. `DialTargets` keeps its format, so `n.goal=-120+value*2.4` still draws. One hold on a knob moves its needle up one notch; after 90 it returns to 10. New attribute `DialNow="10,42,26"`. The needles show it all the time. The restless movement stays as a tremble of 2 degrees.
- **SET lever**, hold 1.0, label SET DIALS: all three on their marks: `_FinishJob('Dials')`. Otherwise all needles fall to 10 in .4 s, buzzer, and the kick of C6. Labels of the knobs: TURN KNOB.
- **Crew:** two players can each turn a knob. Several hands at once are allowed, because each knob is its own interaction.
- **Accept:** solo in 12 to 25 s. A wrong SET drops the needles for everyone. Works with E, pad and a held thumb. (R4)

### C2. The radio finds Marty
- **Solves** F4-12. **Size** small. The machine keeps its body. The large knob on the front (left of the window) becomes its own mesh `RadioKnob` (.75 across, 500 triangles) if the body has it baked: cut it out in Blender and keep the hole dark.
- **Rules:** the six values of `Config.Level4.RadioFrequencies` are the stops, in order. `Prepare` picks `RadioFrequency` as now and sets the new attribute `RadioStop` three stops before it (wrapping round), so the job takes three turns. One hold on the knob (label TUNE RADIO, .3) moves to the next stop and wraps after the last. Client: `TuningWindow` shows one line, 88 92 96 100 104 108, at 20 px, clear of the edge, and a red needle bar at the stop's value, moving over .3 s. Each stop plays for 1.5 s from the set, volume .35, range 30: the existing `static` sound, with a second one on top: stop 1 the hum `9112889082`, 2 the click `9114212934` four times, 3 the arc `9116275998`, 4 the knock `9116765714` twice, 5 the breath `9113586909`, 6 static alone. The right stop finishes the job.
- **Payoff (Q3):** 1.2 s after the right stop, Marty says one line: "There you are. In Monitoring, by the radio. Stay where I can hear you." It shows in the normal talk box of Hale and Marty, with his name and picture, not as a radio subtitle and not in the creepy style. Follow `Utilities.CrewLine` (Ryan's agent, 23 December): the server starts it, `TalkPanel` draws the box, it never covers another talk box, a camera cut or a black screen. Only players within 30 studs of the set see it. His voice and the static come from the set. After the line the static stops dead for 1.5 s. The general radio calls stay off, so `ControlRoomController` needs no change for this.
- **Accept:** the line plays once per run, only near the set, and nobody else's screen shows it past 30 studs.

### C3. Four real wires
- **Solves** F4-09, F4-15, F4-44 (L2). **Size** large. **Replaces** `L4.Interactables.WirePanel` (keep its name, position (-118,-125,-119.6), facing +X, `Ref` WirePanel, tags, attribute `WiresFixed`).
- **Model** `BW5_WireBoxV2`: steel terminal cabinet, 6.0 wide, 5.6 high, 1.4 deep, door open 110 degrees at the left, door louvre and a wiring card in a pocket. Inside: cream back plate, four ceramic terminal blocks (.6 by .5) down the left at x -2.2 and four down the right at x 2.2, rows at y 1.65, .55, -.55, -1.65 from the centre, a copper earth bar, eight fuses in a row above. In these numbers x runs along the width, seen from the front, left negative; the open front faces +X of the floor. Letters A to D stamped on brass tags beside the left blocks. Beside the right blocks four blank tags, on which the client writes the letters in the order of the attribute `WireOrder`, which `Prepare` draws as it does now. Conduits from the top to the ceiling. Dark works green outside, rust along the bottom edge. 6,000 triangles, 1024 set for the box at 128 px per stud, a second 1024 for the interior at 200.
- **Wires:** `WireCables` with new constants: `XL=-1.85`, `XR=1.85`, rows as above, colours red (150,30,24), blue (34,62,120), amber (214,150,40), white (224,220,206). A coloured sleeve sits on both blocks of a pair.
- **Rules:** targets `WireLead1..4` (left, .9 cubes, invisible, `EHAimAssist=.8`) and `WirePost1..4` (right). Hold on a lead (label TAKE WIRE A) marks it as held by you: attribute `EHL4Wire` on the player, and the client draws the loose end following a point 1.5 studs ahead of the camera, never outside the box's width. Hold on a post (label CONNECT): right letter: the cable runs across and stays. Wrong: a spark at the post (`9116275998`, .5), the lead drops back, kick of C6. Four right: finish. A held lead drops when its player walks 8 studs off, goes down or leaves. Two players may hold two different leads.
- **Accept:** solvable in greyscale by the letters. Solo in 15 to 25 s. A second player can finish a half-done box.

### C4. The upload terminal becomes a 1987 machine
- **Solves** F4-29, F4-25, F4-17. **Size** medium. **Replaces** `L4.Interactables.UploadTerminal` at (-149.6,-130,-64), facing +X. Keep Refs `UploadTerminal`, `UploadScreen`, attribute `L4Screen=Upload`, `OutlineGroup`. It stays a window job: a terminal is a screen. The old terminal holds five protected `BW28` parts: they go into the backup with it, unchanged (Q8, yes).
- **Model** `BW5_LogTerminal`: steel desk 4.4 by 2.8 by 2.6 deep (one drawer stack right). On it a deep CRT terminal in one beige housing, 3.0 wide, 2.7 high, 2.6 deep, tapering at the back, curved glass 2.1 by 1.6 set .15 in, a brightness knob; a detached keyboard 2.2 by .2 by .8 with a coiled cable; a tape cartridge drive (1.4 by .5 by 1.4) with a cartridge half in. Everything stays within the desk edge. Yellowed plastic (188,176,142), grime round the keys, a paper label. 5,500 triangles, 1024 set for the terminal at 200 px per stud, 1024 for the desk.
- **World text:** `BWWA SECNET 4.2 / LOGS WAITING: 9 / READY`, green on black. No key name. The prompt already names the key for the device.
- **Window text:** file names in 8.3 capitals: ACCESS.LOG, DOORS.LOG, CAM03.REC, STAFF.LST, ROTA.TXT, ALARM.LOG, VOSS_M.REC, PUMPS.LOG, MERCER_B.TXT. "last login Tue 03:12" stays.
- **Payoff:** at the stall, `VOSS_M.REC` opens instead of failing: the bar holds, and for 3 s the window shows `PLAYING VOSS_M.REC 03:12` over the breath sound `9113586909` at .5 and one step. Then `END OF FILE` and the upload ends. `UploadSeconds` from 6 to 8.
- Leaving: at 20 studs the window closes with the toast "The upload stopped. It carries on when you come back." The server keeps the elapsed seconds and starts from there.
- **Accept:** beside Room 1 of Floor 2 it reads as the same decade range. Walk away at 50%, return, it starts near 50%.

### C5. Phone and pad
- **Solves** F4-25 (H3). **Size** small. Upload window: at least 88% of the short side on touch screens, text 18 px or more, UPLOAD and close buttons 48 by 48 or more with 8 px between, close button top right inside the safe area, B or Circle closes. All new targets under 2.5 studs carry `EHAimAssist=.8`. No text on the floor names a key.
- **Accept:** device emulation 844 by 390 and 667 by 375, then one real phone: all five jobs without a second try. (R4)

### C6. A mistake has a price
- **Solves** F4-14, X17 of `consistency.md`. **Size** small. One function `Level4Floor:_Slip(player,part)` for a wrong breaker, a wrong SET and a wrong post: the lights of that room drop out for 1.2 s (client, attribute `SlipAt` and `SlipRoom`), the machine's own bang at .6, and `_marty:Attention(player)`: the second slip of a crew brings the next planned scare forward. (Rewritten 23 December: `F4ScareSync` plans them now. It gets one function, `Hurry(player)`, that sets `nextAt` to 6 to 10 s from now. Its own rules stay: 30 s between two scares, the strong one only after three jobs, nothing between the blackout and the restart. The edit is Ryan's agent's or needs its yes.) Never a catch, never a chase, never at the breakers while a lever is held. The breaker toast becomes "Wrong breaker. They all tripped."
- **Accept:** three slips in a row cause one scare, not three. No light stays off.

# Batch 5: the climax
Backup `BackupR56.B5_Core`.

### D1. Three wheels
- **Solves** F4-01, F4-24 (G1, H1, H2). **Size** large. **Priority** 1 after the chase.
- **Model** `BW5_CoolingWheel`, three copies: a cast stand with a flanged foot (1.6 across, four bolts), a column to y 3.4, a six-spoke handwheel (diameter 1.9, rim .2, oxide red, worn bright at the grips) standing upright on a short shaft, a gauge on top (diameter 1.0) and an amber lamp in a cage (.5) above it. A feed pipe (.5) runs from the foot along the floor to the plinth, cover plate over it, no trip edge. Total 5.4 high. Wheel and lamp lens are separate meshes. 4,000 triangles each stand. One 1024 set at 128, wheel at 200 px per stud.
- **Place, `L4.Interactables.CoolingWheels.Wheel1..3`:** (-12,-130,-160), (12,-130,-160), (-11,-130,-174.5), each turned so that the player faces the drum. A 2.2 by 6.4 by 2.2 box was free of visible and solid parts at all three on 23 December. Refs `CoolWheel1..3` on invisible 2.2 cube targets round each wheel, `SpinRef` = `CoolWheelSpin<n>`, `SpinAxis` = the shaft's axis, `SpinDeg=90`. A `Gauge` SurfaceGui (Title COOLING, State, Track) on each gauge face.
- **Rules (server, `_RebootStep`):**

| Subject | Rule |
|---|---|
| Speed | `RebootSeconds` 28 becomes 20 for the running parts |
| Stops | The bar stops at 25, 50 and 75 |
| At a stop | Lamps of the called wheels light, their needles fall into the red in 1.0 s, hiss at that wheel |
| Work | Four steps of .5 (1.0 s real) per wheel; a step brings the needle up a quarter. `StepHold`, `steps=4`, label TURN WHEEL (1/4) |
| Called wheels | Crew = Alive players in the room when the stop starts. 1: one wheel, in the order 1, 2, 3. 2: two wheels (1+2, 2+3, 3+1). 3 or 4: all three |
| Loss | A player goes down, dies or leaves: wheels still untouched drop off the list until the count fits again. The count never rises within a stop |
| No failure while inside | The bar waits at the stop as long as it takes. It never falls while one Alive player is in the room |
| Room empty | As now: -2 at once and 2.5 a second, but never below the last stop passed. Marty's hunt after 3.5 s stays |
| Finish | 100 as now, `_RebootDone` |
| Idle player | Rule A4 also counts them out of the crew number |

- **Text:** bar line "Restart the core: turn the wheel under the lit lamp" at a stop, "The core is starting (n%)" between. Restart bar hint: "Turn the lit wheel", then "Stay in the core room".
- **Outline:** called wheels only.
- **Time:** 20 s of climb and three stops. Solo about 6 s each, so 38 to 45 s, with a walk of 20 to 26 studs between wheels.
- **Accept:** solo, pair, four, each three times. A pair with one leaving at a stop finishes. A crew that ignores a wheel waits for ever and loses nothing. Checks in A11 cover all rows of the table. (R4)

### D2. The hand pump
- **Solves** F4-01 (something for the third and fourth player). **Size** medium. `BW5_PrimingPump`: a lever pump on a pedestal, 3.2 high, lever 1.8, cast iron green, 2,500 triangles, 1024 set. Place (14,-130,-176), handle towards the core door, Ref `PrimePump`. A 2.4 by 3.2 by 2.4 box was free there on 23 December; (8.5,-178.5) is not, a toolbox stands there. Attributes, `LeverRef`, throw 50. Between stops each stroke (hold .3) adds 1.0% and never carries the bar past the next stop. At a stop it refuses: label WAIT, `freeBegin`. Never needed.
- **Accept:** four players finish 4 to 8 s sooner with it than without.

### D3. He knocks before he comes
- **Solves** F4-02 (warning). **Size** small. When the 75 stop starts, three slow knocks from the far corner (-34,-124,-177): `Utilities.KnockSignal`, volume .8, range 80. At 90% the lamp nearest that corner goes out. Wheel 3 stands on that side, so whoever turns it hears him close.
- **Accept:** heard at all three wheels over the hiss.

### D4. "Stay in the control room"
- **Rewritten 23 December, read this first.** The server module `F4ScareSync` now draws one set of scares for the crew, stamps the start time, and every screen plays the same one. So:
  - The first-visit set belongs in its `draw()`. The branch `first` is there already: a crew with somebody who has not seen the head in the door gets it for certain. Add for that case: `plan.open='cross'` with `openKind='walk'`, `plan.behind='turn'`, `plan.core='stand'`, and no draw of `fake` or `dark`.
  - `'stand'` is a new kind of core scare: the figure of point 2 below. It is armed at `BlackoutAt`, and not after the restart begins as `'lean'` is. The whole crew sees the same figure at the same time.
  - His own limit stays: three or four sightings a run. Door, crossing, behind you (or the job scare) and this figure make four.
  - `CORE_PEEK` and `memory()` in `MartyF4Scares` are only the way back when the server module is missing. Leave them.
  - **Ask Ryan's agent before building:** on 4 December Ryan took him out of the red halls ("make it so he doesn't stand there in the red hallways"). This item puts him in one hall, once, on a first visit. Both owners agreed to the plan, but nobody pointed at that older wish.
- **Solves** F4-30 to F4-32 (L8). **Size** medium. As planned on 22 December, in `MartyF4Scares`:
  1. `CORE_PEEK` .5 stays for a returning player. When this client's `memory()` table is empty, `peek_HallBDoor` always plays. The rule is per player and per client, as every peek is today, so no remote is needed.
  2. In that case he does not lean out. He stands in Hall B at (-9,-130,-131) facing the door, whole and still, 7.5 studs tall against the 8 stud frame, eyes lit (`MartyGlow`), shown when the player comes within 30 studs of the control room's south door. Each player sees their own copy. He holds until he has been in view for 1.2 s, then the lamp above him dips for .3 s and he is gone. Timeout 20 s after the blackout. Never closer than 8 studs to a player.
  3. First-visit set, not drawn: the head in the server doorway, the full crossing (`crossing`, walking version), the whole `behind` version, the standing figure above. The draw starts on the second visit.
- **Accept:** ten first visits (clear the memory between runs): all four seen in at least 8. A returning player still gets different draws in 3 of 3 runs.

### D5. A red phase with depth
- **Solves** F4-46, F4-08, F4-45 in part (L5). **Size** small. `L4.MartyF4.EmergencyLamps` (12): Range 34 to 20, Brightness 1.6 to 2.6, `Shadows` true only on the four nearest the route (north spine, control room south door, spine south, core door). Two new lamps of the same model at (0,-116.6,-64) and (0,-116.6,-128). (Added 23 December: `LightingTiersController` now decides for this floor which lamps may cast shadows and keeps that choice fixed. Read it after the finish note, and set these four through it, not beside it.) Every third lamp in Halls A and B is dead. Outside the lamps the floor falls to the dark level of Floor 3. The core room's white pool (A7) is the only white light.
- **Accept:** the nine `dark2` views again: each shows a lit pool, a dark gap and a second pool, and no wall of one hue across the frame. Marty at D4's spot reads as Marty, not as a teammate, to four of five people shown the picture. (R1)

# Batch 6: rooms
Backup `BackupR56.B6_Rooms`.

### E1. Plant leaves the offices
- **Solves** F4-43 (L1). **Size** small. Clone, then remove from the floor into `ServerStorage.R56_PlantKit` (for Floors 3 and 2): `Dressing.SupervisorOffice.F4SectionalTank`, `Dressing.MonitoringRoom.F4UVReactor`, `Dressing.RecordsOffice.F4Header`, `F4ChlorineRack`, `F4Analyser`. `F4SampleBench` moves to the Store Room, (-45.5,-130,-108.4), turned 90 degrees, end against the north wall. A fit test on 23 December found no spot on this floor for the large ones that keeps its door clear. The five models carry their own risers to the ceiling. Where a pipe of `RoomPipework` ended on one of them, close it with `Pipe_Cap` from `ServerStorage.R55_Kits.Pipes`.
- **Records Office then gets** clones of its own kind: six `FilingCabinet` side by side against the north wall, floor centres x 38.2, 39.9, 41.6, 43.3, 45.0 and 46.7, z -74.2, drawers facing -Z; and one `F4BinderShelf2` free-standing at (42,-130,-79), books facing -Z. Both places were free on 23 December without the rack. Keep x 28 to 36 clear: the door. **Monitoring gets** one clone of `F4DiskCabinet2` at (104,-130,-80), front to +Z (F3 later changes all of them), and one `F4SwivelChair` at (101,-130,-79).
- **Accept:** a person who sees one picture per room names the room.

### E2. Marty's office
- **Solves** F4-34, F4-28, F4-32. **Size** large. Room (-40,-88), 32 by 32, door in the north wall at x -32. The present `Workstation` at (-32.3,-96) becomes his desk: move its floor centre to (-42,-130,-90) and turn it -90 degrees about Y, so the chair stands on the far side of the desk and faces the door. You walk in on an empty chair turned towards you. The space is free once the tank is gone. The room has an open window to the control room (z -102 to -90): his lamp and coat show through it, which is wanted.
- **New small models** (1024 atlas, 256 px per stud, 6,000 triangles together): `MartyCoat` on a stand at (-52,-130,-76) (6.2 high, foreman's brown coat, big: shoulders 2.6), `MartyMug` (cream, MARTY hand-painted, dark ring inside), `MartyHat` (white hard hat, scuffed), `RotaBoard` (3.6 by 2.6, west wall, (-55.4,-123.5,-79), facing +X): seven names, all but his struck through in the same pen, `Photo` framed (1.2 by .9), west wall at (-55.4,-123,-84), facing +X: a crew before the works, one tall man in the back row, face scratched, dated 1962.
- **One page (Q5):** `OfficePage` (.7 by .9 by .02, 256 map) lies flat on the desk top and touches it: gap at most .01 stud, turned a few degrees, no hover, no bobbing, no glow. It is read in the paper reader that Floor 3 uses. Copy the way of `Floors/F3LogPages.luau`, lines 142 to 150: an interaction of type `Paper`, label READ PAPER, hold .3, whose `complete` calls the same `read(player,n)` steps (it fills the player's `EHLore...` attributes for `LoreController`). No saving, no coins. Text: "Night 3. Mercer asked to go up again. I said after the core. He keeps asking what time it is. It's 3:12. It's always 3:12. M.V."
- **Keycard:** `KeycardSpot4` on his desk, Room attribute "Supervisor's Office". The server draws this spot in half of the runs and one of the other three in the rest. The bar then says "Find the keycard: look in the Supervisor's Office".
- **Light:** the desk lamp on (B 1.2, range 14, warm), ceiling tube dead. The room is the one warm room on the floor.
- **Accept:** four of five testers say whose room it is. The page opens and closes on phone and pad.

### E3. One vent is taught
- **Solves** F4-33. **Size** small. Vent route 5, Server Room to Wiring Room, mouths at (-112,-122.4,-88) and (-112,-122.4,-104): the Server Room cover, the end whose mouth is at z -88, is open from the start. The vent code is `Level5Floor:_PrepareVents`, shared by both floors: move the body of the cover's `complete` into `Floor:_OpenCover(e)`, and let `Level4Floor` call it for that end right after `_PrepareVents`. Floor 5 behaves as before. Add an amber lamp inside (PointLight B .6, range 8, no shadow), a scrape every 25 to 40 s until someone enters. The Wiring Room end opens from inside with the normal hold.
- **Accept:** 3 of 5 first-timers going from upload to wires use it. Marty waits outside as now.

### E4. Pipes end somewhere
- **Solves** F4-47 (L3). **Size** small. `L4.RoomPipework.Monitoring`, `.SupervisorOffice`, `.StoreRoom`: every open end gets a wall sleeve (ring, outer .4 more than the pipe, .2 deep) if a wall is within 3 studs, with the pipe extended into it, else a blank flange with 6 bolts. Hangers every 8 to 12 studs. Use `Pipe_FlangeS`, `Pipe_FlangeL` and `Pipe_Cap` from `ServerStorage.R55_Kits.Pipes`; the sleeve is `Pipe_FlangeL` against the wall. Hangers: `BW5_RoomPipeHangerS`, already on the floor.
- **Accept:** R2 script variant: no pipe end further than .05 from a wall, a flange or equipment.

### E5. The Store Room and Locker Room earn their place
- **Solves** F4-34. **Size** small. Store Room: with a crew of 1 or 2 the third keycard spot (today's Records one) moves onto the plastic crate in the Store Room (`Dressing.StoreRoom.Crate_plastic`, top at y -128.65): card centre (-30.0,-128.6,-110.0), lying flat, Room "Store Room". Locker Room: the knock now comes from the MERCER locker (B4), and its door stands open 15 degrees after the blackout.
- **Accept:** each room has one reason to enter in every run.

# Batch 7: light and leftovers
Backup `BackupR56.B7_Light`.

### F2. Light that leads
- **Solves** F4-45, F4-55 (L5, M8). **Size** medium. **Rule:** one SpotLight or SurfaceLight straight down per fitting. Delete the PointLight twin inside each `CagedFluorescent` (58 fittings). Shadows only on fittings within 24 studs of a room's centre of interest: at most 2 per room, 24 on the floor. Target 95 lights, 24 with shadows (175 and 52 when this was written, 171 and 52 on 23 December).
- Brightness of the new down light, in place of the old pair: Halls A and B, tubes at x -80, -48, -16, 16, 48 and 80: 1.2; the tubes at -64, -32, 0, 32 and 64: .15, every second one of them dead. West corridor: z -80 .6, z -96 .15, z -112 .8. East corridor: z -80 .8, z -96 .15, z -112 .6. Control Room: over the desk 1.4, the rest .5. Range 20, Angle 110, colours as they are. The old PointLights read .22 to .43 and the SurfaceLights about 1.
- **Accept:** from every spot on the walk one brighter place is in view. 18 room pictures beside ref_4 and ref_5. Frame rate on the test PC not lower than before, and measured on a phone.

### F3. Small replacements
- **Solves** F4-48, F4-49, F4-50 and the "fix" rows. **Size** medium. One Blender batch, 1024 atlas at 128 px per stud:

| Object | Change |
|---|---|
| `F4Bottle` (2, on the break table) | Glass milk bottle (.9 high, a third full) and an orange squash bottle with a paper label |
| `F4DiskCabinet2` (6) | A disk pack drive as in a 1970s machine room: 3.1 by 4.3 by 3.2 stays, a smoked lid with the pack visible, a front panel with four buttons and READY lamp, a drawer line |
| `EmergencyLight` (4, in `LightingGroups.AccentLights`; they replaced `BulkheadRed` on 23 December. Take a picture first, leave them if they pass) | Domed ribbed red glass lens in a cast ring with a wire guard, bulb behind it. No flat neon disc |
| `CableReel` (2) | Spokes, a hub with a bearing, cable wound in visible turns, a lighter grey |
| Vent louvres (10 mouths) | One mesh each: frame .3 wide, five angled blades, four screws, dark behind. The route inner blocks bake into one mesh per route: 280 block parts become 15 meshes |
| `F4BunkBed` | A striped mattress, one rolled, and a grey blanket |
| `CardReader` | The inserted card sits in its slot: `SeatDepth` -.75 to the depth at which the card's front third shows, and .1 clear of the frame |
| `RadioSet` | One outline: remove the handset's own outline group |

- **Accept:** R1 and R2. Each beside its nearest reference.

### F4. Old parts inside the machines
- **Solves** F4-52. **Size** small. **Chinmay said yes on 23 December (Q8), for these 17 parts only.** Set Transparency 1 on these 17 parts, with their old value in the attribute `R56WasTransparency`, after a look from six sides. In `L4.Interactables`: `BW28_MainControlDesk__04`, `__05`; `BW28_RadioSet__01` to `__04` and `__ServiceDetail`; `BW28_UploadTerminal__01`, `__02`, `__05`, `__06` and `__ServiceDetail`; `BW28_RebootConsole__01`, `__02`, `__04`, `__05` and `__ServiceDetail`. Nothing is deleted. `BW28_RebootConsole__01` and `__02` stay if the screen loses its back.
- **Accept:** six pictures per machine, before and after, show no gap.

### F5. Sharpness of the large machines
- **Solves** F4-59 (M6). **Size** large, offline. The measured sharpness of the machines a player works at is far under the bar: core drum 16 px per stud, breaker cabinet 23, motor control centres 28, control desk 30, restart desk 34, against 128 for a standard prop and 256 for what the hands touch.
- **How:** do not raise the map. Split each model into (a) large painted faces that use a tiling set, one 1024 map per 8 studs, UVs running past the tile, and (b) a detail mesh (gauges, plates, bolts, edges) on its own 1024 atlas at 200 or more. Wear as separate decal cards on the large faces so the tile does not repeat. Same silhouettes, sizes, pivots and names. The triangle count of a model may rise by 10% at most.
- **Order:** core drum, breaker cabinet, control desk, restart desk, motor control centres, server racks (39 to 44), terminal frames (42), archive shelves (40).
- **Accept:** `tasks/R56_floor4/texel.py` reads 120 or more for each large face and 200 or more for each front. A close picture from 3 studs beside ref_3.

### F6. Listening pass
- **Solves** L6, unknown today. **Size** small. One person with headphones and one with a phone speaker walk every room for 60 s, then a full run. Write per room: too loud, too quiet, missing, repeats. Fix by the constants at the top of `F4TaskDread` (`BED_GAIN`, `EVENT_GAIN`, `SUB_VOL`).
- **Accept:** the list is empty on the second pass. Marty's steps are heard before he is seen in 5 of 5 chases.

# Everything in one place

### What can be done offline
F1 uploads, all scripts of A, B, C and D with `Level4Checks`, all models (B1, B3, B4, C1 to C4, D1, D2, E2, F3, F5).

### Uploads
F1: the ten surfaces (20 maps) and the grouped prop maps. New models, one FBX per batch: batch 3 (board, plan, shift board), batch 4 (knobs, lever, wire box, terminal, radio knob), batch 5 (wheel, pump), batch 6 (office set), batch 7 (table F3, then F5).

### Use before making new
`ServerStorage.BW_ModelKit_F5_claude56` (shelves, conduits, pipe kit, flanges), Floor 3's `15_R45.SafetySigns`, R53's shift clock and steel shelf (`tasks/R53_floor3_assets.json`), `R51_Kits.L2H_KitConsole` (`L2H_MimicBoard`, `L2H_MimicLenses`) as the pattern for the board's bezels and lenses, `R55_Kits.Pipes` for flanges and caps, `ArtTools.F4Kit`.

### Parts and triangles
| | Now | After |
|---|---|---|
| Triangles drawn on the floor, meshes only | 1.64 million (1,147 mesh parts, 400 different meshes; measured 23 December) | about 1.65 million: plant out -30,000, old terminal and wire box out -8,000, new machines and office +40,000 |
| Block parts in vents and wire box | 280 and 84 | 0 and 0, plus the drawn wires |
| Lights, with shadows | 175, 52 | about 95, 24 |

"After" is an estimate.

### Risks and way back
| Risk | Answer |
|---|---|
| Two agents work on this floor | Claim it in `WHO_IS_ON_WHAT.md`. Read the live scripts first, change only named lines |
| A new shot in the core cut breaks its timing | `CoreCutSeconds` is the only clock. Check 11 compares it with the shot sum |
| StepHold jobs lose the scares | A13 comes first, with its own test |
| Fresh uploads draw white again | Stop, run `DrawCheck`, never place a batch that is not at 0 |
| Something fails after a save | Copy the batch back from `BackupR56.<Batch>`. Never roll the place back to an old version: others save into it |

### Playtest script
**Solo, 12 minutes.** Lift opens. Talk to Marty, check the room he names. Card, door, head. Upload: walk away at half, come back. Vent to the Wiring Room. One wrong post on purpose. Breakers with one wrong lever. Dials with one wrong SET. Radio. Watch the board, the blackout, the figure. Restart: ignore the first wheel for 20 s. Leave the room once for 3 s, once for 8 s. Core cut, corner, run. Then again: stand still when he runs.
**Crew of two and of four, 15 minutes each.** Split jobs. One goes idle outside the restart. One leaves the game at the 50 stop, one joins late. One is caught in the core room, one friend tries the rescue, one waits in the lift. Second catch of the same player. The keycard holder leaves the game.
**Phone, 12 minutes.** The solo run on a real phone in landscape. Note every second try, every unread text, frame rate in the Control Room and in the chase.
**After each:** console clean, `Level4Checks` pass, Floor 3 loads and its first line fits.

### Room boxes (authored x from, to, z from, to)
Vestibule -8, 8, -24, -8. Spine north -8, 8, -56, -24. Hall A -88, 88, -72, -56. Hall B -88, 88, -136, -120. West corridor -72, -56, -120, -72. East corridor 56, 72, -120, -72. Control Room -24, 24, -120, -72. Supervisor's Office -56, -24, -104, -72. Store Room -56, -24, -120, -104. Records Office 24, 56, -104, -72. Locker Room 24, 56, -120, -104. Server Room -152, -88, -96, -40 (its wall to the Wiring Room is at -88 to -104: read it off the floor). Wiring Room -120, -88, -136, -104. Monitoring 88, 120, -88, -56. Break Room 88, 120, -136, -104. Spine south -8, 8, -152, -136. Core Room -40, 40, -184, -152.
