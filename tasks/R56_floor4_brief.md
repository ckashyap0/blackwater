Audit Floor 4 (Main Control Room) of BlackWater from arrival to the lift out, hold a council playthrough, and write an action plan complete enough that another session can build it without asking anything.

**This is a read-only audit.** Do not change Floor 4, its scripts, the place, or any asset. No uploads, saves or publishing. You write only `tasks/R56_*` files, your own claim line, and notes in the vault.

## Before you start
1. Load `roblox-collaboration-mode`, then `roblox-studio-mcp`. Load `roblox-game-design`, `roblox-player-psychology`, `roblox-gui`, `roblox-lighting`, `roblox-audio`, `roblox-npc-ai`, `roblox-performance` and `roblox-building` when you reach that part.
2. Read `CLAUDE.md`, `tasks/lessons.md`, `tasks/STUDIO_TURNS.md`, `tasks/WHO_IS_ON_WHAT.md` (your claim line is already there: R56).
3. Read the earlier audits so you extend them instead of repeating them: `tasks/R38_floor_audit.md`, `tasks/R50_retro_audit.md`, `tasks/R50_game_score.md` (rubric), `tasks/Floor_quality_bar.md`, `tasks/R44_floor3_confusion_audit.md` (a good model for method), `tasks/R51_quality_plan.md`, `tasks/research/R51_props.md`, `R51_lighting.md`, `R51_animation.md`, `R52_summary.md`, `horror_level_design.md`.
4. Vault, `C:\Users\chinm\OneDrive\Documents\Blackwater Vault`: `Floors/Floor 4.md`, `Floors/Floor Quality Bar.md`, `Project/Owner Taste.md`, `Project/Open Issues.md`, `Project/Story and Lore.md`, `Project/Monster - The Normal Man.md`, `Project/MP and Phone Audit 2026-12.md`.

Treat every number in old notes as a lead to check. Example: "382 plain grey block parts" is from 15 December.

## Source to trace
- Server: `Floors/Level4Floor.luau`, `Floors/MartyFloor4.luau` (1,684 lines), `ElevatorService`, `InteractionService`, `ReviveService`.
- Client: `Controllers/ControlRoomController.luau`, `Utilities/MartyFloor4.luau`, `MartyF4Core.luau`, `MartyF4Scares.luau`, `MartyPeek`, `Cinematic`, `SetPieceFX`, the objective bar.
- Config: `Level4.luau`, `MartyF4Poses.luau`, `Cinematics.Level4`, `RuntimeLighting`, `FX`.
- UI: `StarterGui` `ControlRoomHud`, `ControlRoomTasks`, `MaintenanceTasks`, `PocketRecords`, `MartyTalk`.
- Model: `Workspace.BlackwaterAuthoring.Level4` (about 19,000 descendants), read live.
Compare the live scripts with git before you trust line numbers.

## Part 1: playthrough
Trace the whole floor in code first, then walk it in Play. Follow each of these through every stage (`Keycard`, `Jobs`, `Reboot`, `Lift`, plus the Marty talk at arrival):
- a first-time solo player who reads nothing
- a crew of 2 and a crew of 4, including who has nothing to do and when
- a phone player (target size, reach, text size, touch input for each job)
- a returning player who knows the answers
- things going wrong: wrong keycard spot, leaving a job halfway, two players on one job, dying mid-job, revive, late join, someone leaving with the keycard, chase during a job, chase during the restart, camera cut during a chase

For each job (keycard, upload, wires, breakers 1 to 5, dials, radio, core restart) record: how the player learns what to do, where the information is, the verb and whether it feels physical, walking distance and time, dead time, how it can fail, how it can be skipped or broken, and what is scary about it. Record all Floor 4 scares and the chase: trigger, warning, fairness, escape, repeat behaviour, what happens to the job in progress.

Look for: unclear objectives, backtracking, jobs that repeat the same action, guessing, soft locks, prompts that show when they shouldn't, information shown too early or too late, a map that is hard to learn, places where nothing happens.

## Part 2: every model
Walk every room and corridor at player eye height, in runtime lighting, and also close up: lift landing, cross hall, vestibule, server room, wiring room, control room, monitoring room, break room, records, south hall, core room, corridors, passages, vents, ceilings. Capture each room from at least two player-height views and every distinct prop once. Send images to `tasks/R56_floor4/` as JPG, at a sensible size.

List every distinct visible object with its full instance path and give each a verdict: **keep, fix, replace or remove**. "Keep" needs a reason and a capture. When unsure, choose replace. Check: built from blocks, silhouette, missing bevels, texture density against 256 px per stud, stretched or repeating textures, mirrored text, flat colour, wrong material, neon lamps, milky glass, floating, sinking, clipping, z-fighting, open pipe ends, holes and gaps, wrong scale against a 5-stud player, collision that doesn't match the shape, triangle and part counts, moving parts that don't move.

`BW28_*` props are Codex's work. Inspect them and judge them, but put them in their own list marked "needs Codex and owner OK". Never touch them.

## Part 3: consistency with the other floors
Compare Floor 4 with Floors 5 and 3, Room 1 of `Level2_R50`, the yard and the lift. Build a table: job verbs and hold times, prompt wording, objective wording and length, screen frames and fonts (in-world text is Arimo), sign style, door and handle style, light colour and brightness, wall and floor finish, prop finish and wear, sound level and room tone, camera cuts, how Marty speaks and behaves, dates and facts in the lore (1962, 1974, 3:12, Marty Voss, Mercer, Okafor), and difficulty. For each mismatch say which side is right.

## Part 4: council playthrough
Invoke the skill `llm-council:llm-council`. Chinmay asked for this by name, so its subagents are approved. Use its method in full: five advisors with their set thinking styles, anonymous peer review, then a chairman's verdict. Adapt the question: each advisor plays through Floor 4 from arrival to lift using the same evidence pack and says, minute by minute, where they were confused, bored, unconvinced, scared or stuck, and what they would replace.
- First write the evidence pack `tasks/R56_floor4_evidence.md`: the timed step log, the map, every line of player text, job facts, the scare list and paths to the captures. The advisors judge from that and the images, so it must stand alone. Leave your own conclusions out of it so they don't copy you.
- Save the full transcript and verdict to `tasks/R56_floor4_council.md`.
- The council launches about 11 subagents. Start it only below 65% of the 5-hour limit. If you are above, do other parts first or stop safely and use the resume list as `CLAUDE.md` says.
- Check each council claim against the code or a capture before it enters the plan. List the ones you rejected and why.

## Part 5: the two deliverables
**`tasks/R56_floor4_audit.md`**: one-page summary first, then all findings with an ID, severity, evidence (file and line, or capture), what the player experiences, and verified or inferred. Score Floor 4 on the nine-category rubric. End with what you did not check.

**`tasks/R56_floor4_action_plan.md`**: written for a session that has never seen this one. Give every item:
- ID, finding it solves, room, full instance path or script and function
- exact change. For a model: size in studs, pivot and facing, parts that must stay separate or move, silhouette and detail notes, materials and colours, wear, real-world reference, triangle budget, texture set size and density, states (on, off, broken), lights, collision shape, and the names, `Ref`s, tags and attributes to preserve
- for a script: current behaviour, new behaviour, config names and values, edge cases, network and security checks, migration of existing checks
- for text, UI, sound or light: the final wording, position, size, colour, sound key, volume, brightness and range
- dependencies, backup location (`ServerStorage.BackupR56`), acceptance test, size of the job, and priority

Then add: build order in batches that each leave the floor playable, one Studio turn per batch, what can be done offline, the upload list, reuse of existing kits before new ones (`tasks/R53_floor3_assets.json`, `ServerStorage.R51_Kits`, `ServerStorage.R55_Kits`), expected part and triangle count before and after, risks, rollback, the full playtest script for solo, crew and phone, and the expected score after each batch.

No "TBD" and no "improve this". If a choice belongs to the owners, put it in one short list with your recommended default, and write the plan around that default so building can start.

## How to work
- Do code tracing and document reading first. Take a Studio turn (`python tools/studio/turn.py wait floor4-audit "walk and captures" 50`, in the background) only for playtests, camera moves and captures. Keep each turn under about 45 minutes. `motion` goes first and changes `MartyFloor4`, so do the chase walk after it has saved.
- Write findings to the files as you go, one room or job at a time, so a usage stop or a long conversation loses nothing.
- Testing facts: `ElevatorDebug` (`SkipIntro`, `SkipFloor`) exists only in Play. Leave 6 seconds between `SkipIntro` calls, or the player can fall out of the world. Raycast for the floor before any teleport. Never use the coin tools. Edit lighting is far brighter than the game, so judge colour in Play.
- Check the level (y) as well as x and z before you claim something is in the wrong place.
- Follow the usage rules in `CLAUDE.md`. No override applies to you.
- Before you call it finished, re-read the plan as the builder: pick five items at random and check that each could be built from its text alone. Fix the gaps you find in all items of that kind.

## Finish
Commit only your own `tasks/R56_*` files and your claim line (`git add` by name, other sessions share this checkout), push, add a Round Log entry and a Floor 4 note in the vault. Your last message: the score, the ten changes that matter most, counts of keep, fix, replace and remove, the owner choices, and what you did not verify. Don't start building. I check the plan and hand it to the build session.
