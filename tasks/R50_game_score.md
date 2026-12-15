# BlackWater game score (R50, 2026-12-15)

Fixed rubric for every later score: same nine categories, same weights. Score the whole game a player gets from the Lobby to the escape, not one floor.

## Rubric (100)

| # | Category | Pts | Full marks means |
|---|---|---|---|
| 1 | Gameplay and jobs | 15 | Varied jobs that feel physical, clear objectives, no dead time, each floor plays differently |
| 2 | Content and completeness | 15 | Lobby, yard, five floors and an ending, all playable end to end and live |
| 3 | Horror and atmosphere | 15 | Dread builds floor to floor; scares land and are earned; story is felt in the world |
| 4 | Environment art and props | 15 | Every room reads as a real place; no block-built props, no floating or repeating textures |
| 5 | Characters and animation | 10 | NPCs and the threat move and act believably; player hands and actions are animated |
| 6 | Audio | 8 | Room ambience, job sounds, scares and voice support each moment |
| 7 | UI and onboarding | 7 | Clean HUD, readable on phones, new players know what to do |
| 8 | Technical quality | 8 | Stable, clean console, tested on phones and with full crews, good frame rate |
| 9 | Co-op and replay | 7 | Crews have to work together; reasons to come back (variety, rewards) |

## Score: 61 / 100 (corrected same day from 59: the owner says crews have playtested earlier builds)

| # | Category | Score | Why |
|---|---|---|---|
| 1 | Gameplay and jobs | 9/15 | Real job verbs exist (Crank, Lever, Pump, Sync, StepHold), the light rule on Floor 3 is a strong mechanic, objectives are short and clear. Against: on Floor 3 Ryan's Dec 6 change turns Crank/Lever/Pump into plain holds, so most jobs still feel like "hold E". Floors 5 and 4 are shorter and simpler than Floor 3. |
| 2 | Content and completeness | 8/15 | Lobby, yard, intro ride, Floors 5, 4 and 3 are built and run in Studio. Floor 2 is the R49 version (reused F3/F4 kit props, simple columns) while the R50 rebuild has only Room 1. Floor 1 is a WIP in Studio (1,337 parts, only 199 of them meshes) and the ending has never been run end to end. The live game is the Dec 10 build (R45c); nothing since is published. |
| 3 | Horror and atmosphere | 10/15 | Best part of the game: a grounded 1962 works, black water that runs to your light, Marty's normal-man arc, the grey face, the mirror figure, camera cuts, practical-light pools. Against: many scares are only checked by script or alone, Floor 2's mirror beat sits in the old build, and the arc has no finished ending yet. |
| 4 | Environment art and props | 9/15 | Floors 5 and 4 are baked to meshes, Floor 3 has Blender props, the F5 transformers and Floor 2 Room 1 are now Blender kits (seen today). Against: Floor 4 still has 382 plain grey block parts (keyboard, terminals, radios, card reader), coarse plaster tiling on F5/F3 walls, neon indicator lamps, sack props that read as pillows, Floor 1 mostly blocks, old Floor 2 plain. |
| 5 | Characters and animation | 5/10 | Marty M6 and Hale are detailed models with good textures, Hale has a typing pose. Against: Marty has one sampled idle and static peek poses, never walks on screen; no first-person hands, so cranks and levers move by themselves; no player action animations. |
| 6 | Audio | 5/8 | Pro Sound Effects set wired to beats (hiss, burst, alarm, roar, flood loops), hums and drips. Against: no voice (Control and radio are text only), little per-room ambience, some sounds still fall back to shared ids. |
| 7 | UI and onboarding | 5/7 | All UI authored and consistent with the Lobby style, objective bar, talk panels with typewriter text, aim assist on small targets. Against: never checked on a real phone; first-time players get no explanation of the light rule beyond objectives. |
| 8 | Technical quality | 6/8 | Dev checks pass, Studio console clean on the tested runs, Codex reviews on server code, Studio data kept apart from live data, big part-count cuts from baking, and crews have playtested earlier builds (owner, 2026-12-15). Against: the updated Floor 3, Floor 2 and Floor 1 have never run with a crew; never profiled on a phone. |
| 9 | Co-op and replay | 4/7 | Co-op is designed in (Sync jobs, a third-player side job, revives, shared key), coins per floor, cosmetics shop, Extra Life, and crews have played the earlier floors together. Against: Floor 3's crew features (bypass side job, shared key, hatch, torches) are untested with a crew; little run-to-run variety (bed order and tags only). |

## What set the score
- Strongest: atmosphere and setting, Floor 3's systems, the newer Blender rooms (Room 1, the F5 transformers).
- Held down most: no finished ending a player can reach, no crew test of the updated Floor 3 (or of Floors 2 and 1, which are not finished), thin animation, and a live build from Dec 10.
- Evidence: Room 1 and five other spots captured today in Edit with the runtime lighting applied; the Dec 14 screenshot critic of F5/F4/F3 (`tasks/R50_retro_audit.md`); test records in the vault Round Log; the owner's word that crews have playtested earlier builds (not the updated Floor 3, Floor 2 or Floor 1). Not seen today: the Lobby, the yard, any playtest. Nothing was played end to end for this score.

## Open items (biggest gain first)
1. Crew playtest of the updated Floor 3 (bypass side job, shared key, hatch, torches, revives, the payoff cut), then Floors 2 and 1 once built. Use the plan in vault `Project/MP and Phone Audit 2026-12.md` section 5. (Categories 8, 9; about +2)
2. Finish Floor 1 and the ending, then do one full run from the Lobby to the escape, then publish both places. (2, 3; about +5)
3. Rebuild Floor 2 Rooms 2-5 (clearwell centrepiece, chlorine room, pump hall, inlet/outlet) and swap it in for the R49 version. (2, 3, 4; about +4)
4. First-person hands for jobs (grip and turn the crank, pull the lever) and a few more Marty animations (idle variety, a turn, a step back out of sight). (5; about +3)
5. Give Floor 3's Crank/Lever/Pump jobs their own input back, or agree with Ryan which floors keep plain holds. (1; about +2)
6. Voice for Control and the radio (recorded or TTS), plus a room ambience bed per area. (6; about +2)
7. Phone pass on a real device: frame rate per floor, tap targets, text size. (7, 8; about +2)
8. Rebuild the Floor 4 grey-block props that are not BW28 (keyboard, radios, card reader, breaker bank), fix plaster tiling, neon lamps and sacks. (4; about +2)
9. Run variety: shuffle more job orders, rotate scare placements, a rare anomaly per floor. (9; about +1)
10. Room 1 leftovers: work jacket (grey, see-through shoulder), kettle reads as a percolator, hard hat reads as an egg, blank clipboard, white chips on the dado too loud, landing tubes no longer symmetric. (4; small)
11. Owner calls still open: F3 radio face-down, monospace screen fonts, light tint across floors.
