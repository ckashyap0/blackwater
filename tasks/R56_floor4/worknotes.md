# R56 worknotes (raw, evidence first; not a deliverable)

Paths: L4F = places/game/src/ServerScriptService/GameServer/Floors/Level4Floor.luau, MF4 = Floors/MartyFloor4.luau (server),
CF4 = ReplicatedStorage/Game/Shared/Utilities/MartyFloor4.luau (client), CORE = Utilities/MartyF4Core.luau, SCARES = Utilities/MartyF4Scares.luau, CFG = Shared/Config/Level4.luau, CRC = Controllers/ControlRoomController.luau

## From code (verified by reading, 2026-12-22, git f23c372)
- Stage list Keycard, Jobs, Reboot, Lift. Marty talk first: objective 'Talk to Marty' (L4F:60-63), wall at Anchors.MartyTalkBarrier.
- Keycard: one of up to 8 KeycardSpotN, objective names the room (L4F:69). hold .58 s. Outline target = Keycard itself, so room + outline give it away.
- Jobs: ALL five prompts live at once (L4F:88-91). Four are 2D windows (Upload, Wires, Dials, Radio), hold .35 s to open. Breakers: 5 plain holds .8 s 'PULL' (L4F:366). Config.Work.Breaker=.6 is unused by the breaker registration (stale); CLAUDE.md and vault say Lever job: stale.
- Upload = wait: server only checks 6 s x .8 elapsed (L4F:193). No input during it?
- Dials tolerance 7 (of 100), radio tolerance .25 of 6 fixed frequencies.
- Job lock: distance 20, 120 s; not life state (downed holder blocks job up to 120 s) (L4F:463-468).
- Wrong breaker: whole bank resets, toast (L4F:169-176). No other cost.
- Blackout at 5/5 jobs. Red phase: NOTHING appears. MF4 'Dark': beat 2 is `if false and` (dead, MF4 Step). Core hall stand removed (CORE:516-517). Remaining: PA line at 16 s with player's name, one lamp dip at 24 s.
- Hunt, Grab, Neck, Lean, Walking states: unreachable (only entered from Away, Away only from Grab/Hunt). ~400 lines dead + WakeSpots, DroppedTorches wired for nothing.
- Restart: 28 s stand-in-room bar (RebootSeconds), leave = -2% then -2.5%/s. All standing crew must be inside to START (idle player blocks). Core hunt after 3.5 s outside. Room box 79 x 32 studs.
- During the 28 s the player does nothing: no job, no choice.
- 100%: cut 8.1 s, then chase 1.6 s later. Objective text '...' and target ControlBox (outline on lift control).
- Catch = instant kill, bypassDowned (MF4 _Kill Damage lethal), so teammates cannot revive; checkpoint revive is core room. Solo: one catch ends the run or costs an Extra Life / token.
- Chase speeds 9.5 -> 14.25 over 4 s; player 12 / 18 for 5 s. Lift cabin is the only safe place; vent = he waits outside.
- Papers: prompt removed Dec 5 (L4F:389), so Mercer log, 1962 record etc cannot be read. The floor's lore now is radio subtitles only.
- Radio ambient: 5 lines, every 70-120 s, no repeat guard (L4F:476-478): same line can play twice in a row.
- SCARES header claims four scares; live ones: ServerDoor head drop only + 'behind you' (CF4)?, core ones dormant (CORE RED_QUIET).
- MP audit still open for F4: idle veto, paid revive wrong floor, lock held by downed player.
- RADIO IS OFF: CRC:419-420 only stores RadioAt ("Dec 13, Ryan: no radio outside floor 3"); _RadioCall never runs. So Arrival, DoorOpen, Tuned, RebootHalf, "...{name}. I can see your light", RebootDone and all 5 ambient lines are never seen or heard. Tune-the-radio job has no payoff. CFG.ShowRadioSubtitles=true is stale. Server still stamps them.
- Papers off too (L4F:389): the floor tells no story at all except Marty's lobby talk, VOSS_M.rec line in the upload terminal, and the 'STAY IN THE CONTROL ROOM' CRT line.
- Marty L4 talk (MartyTalk L41): "Hey. Is everything alright? / No! You weren't normal back there! / ... / Was that you?? / I think you're seeing things. Don't worry about it." then L42 "Lift's right there. Go on." The code comment says it was written for AFTER the power is back; it now plays on ARRIVAL. L42 at arrival points to the lift the crew just left.
- L3A1 on Floor 3 says "Your arms were black": the black-arm grab on F4 is dead code, crew never sees it (check MartyDeathCut).
- Upload (CRC:646-696): press RUN (or Enter), then wait ~6 s + 1.1 s stall. Dials (777-820): hold + or - per bar until it locks itself, band +-11; no failure. Radio (822-866): hold one button 3.2 s; no tuning. Wires: only job with a choice (drag/tap by colour, 4 pairs). Breakers: order on screen, colour swatches.
- Effective verbs: hold E x6, press+wait, hold, hold, match colours, stand still 28 s.
- CCTV beat (CF4 feedBuild ~1353): finds the CRT within 6 studs of WORLD (99,-126,-66) and copies parts in world box y -131..-113, but the floor plays 150 studs higher (y about 20). Expect nil every time: scare never appears. VERIFY LIVE. Same check: inHallB uses no y (ok), lineStep uses x/z only (ok), knockStep/chairStep x/z only (ok).
- Footprints and 'last light' reveal need MartyLastPos; with the red beat removed MartyPos is nil unless a core hunt ran, so both usually do nothing.
- Live scares left on F4: server-door head drop (SCARES), behind-you breathing once, hall crossing once (50 s into jobs, needs hall sightline), locker knock + badge, break room chair turns, CCTV (broken?), STAY line at 3 jobs, core-drum peek (MartyPeek Stage=Reboot, check marker), echo steps in the dark, core hunt if you leave, final chase + death cut, bang on lift door.
- Hud: objective 'Do the jobs on your list (n/5)' + JobList panel + restart bar + objective % = same number twice.
- Restart hint 'Stay close to the core' but the zone is the whole room; reads as a circle.
- Live vs git (22 Dec 15:10): all Floor 4 scripts identical (Level4Floor, MartyFloor4 server+client, Core, Scares, ControlRoomController, Config.Level4, MartyTalk, DeathCut, F4Ambience, JobWindow, ReviveService, ClientMotion). MartyPeek (28420 live vs 28005 git) and Cinematics (6766 vs 7075) differ.
- MAP (authoring x,z; floor y -130; plays +150): lift (0,-8) doors to -z; vestibule/spine N z -16..-57; Hall A z -64 (x -88..88); control room x -26..26?, z -72..-120 with doors on Hall A (0,-71) and Hall B (0,-121); Hall B z -128; spine S; core room z -151..-185, x +-39. Rooms: Server Room west of x -88 at z -64, UploadTerminal at x -149; Wiring Room x -88.., z -128 (panel -118,-120); Monitoring x 88.., z -64 (radio 118,-78); Break Room x 88.., z -128. Inner rooms: Supervisor's Office (-32..-57,-71..), Store Room (-32,-121), Records Office (32,-71), Locker Room (32,-121). Corridors W/E x +-80 join the halls. The vault Floor 4 map is the OLD layout: stale.
- Keycard spots: only 3: Break Room (104,-118), Monitoring (96,-66), Records (38,-98). Reader at (-87,-70).
- Breaker bank (22,-90) and dial desk (0,-101) both in the control room; job text says 'Control Room walkway', no walkway there now (check).
- Final-chase spawns all in the core room corners (x +-34, z -158/-177).
- 342 model kinds; full list tasks/R56_floor4/inventory.csv. Models with 0 visible parts (dead shells): F4Fridge, F4Kitchenette, RF_Kitchen, PalletLoad, F4ArchiveBoxes, LiftingTrolley, VentGrate, HoseDrops_Dec5 (some replaced by bake meshes).
- Interactables plain-part counts: MainControlDesk 109 plain of 110 (+BW28), Radios 108 plain/188 parts, UploadTerminal 63 plain (+5 BW28), CardReader 16/24, BreakerBank 78 parts, WirePanel 84 parts, DroppedTorches 18 parts each (dead feature).
## Cross-floor facts (Edit datamodel, 22 Dec)
| | F5 | F4 | F3 | L2_R50 |
|---|---|---|---|---|
| parts/meshes | 5110/1477 | 3454/2766 | 3078/4615 | 602/714 |
| lights (shadowed) | 109 (31) | 175 (52, all PointLight types seen) | 112 (28, mostly SpotLight) | 87 (7) |
| main lamp colour | 255,214,160 / 215,172,91 amber | 181,194,162 green tube + 255,150,96 | 215,172,91 / 255,206,150 | 236,238,214 / 255,214,170 |
| world fonts | Arimo 28, Inconsolata 8, RobotoMono 7 | Arimo 22, RobotoMono 14, Inconsolata 1 | Arimo 133 | Arimo 170 |
| labels | CLOSE VALVE 3 s, OPEN GATE lever, START COMPRESSOR 1, LOCK .55, SWITCH ON | TAKE KEYCARD .58, USE KEYCARD, UPLOAD LOGS/FIX WIRES/SET DIALS/TUNE RADIO .35, PULL .8, RESTART 1.2 | StepHold jobs: TURN VALVE (n/n), PRIME, START NOW, HEAVE, PUMP, TURN (n/n), WAIT FOR THE NEEDLE | - |
| objective style | full sentence, reason first: 'Stop the leak flooding the lift shaft: close the valve' | generic: 'Do the jobs on your list (2/5)', '...' in the chase | place in CAPS + how: 'Shut the valve in the DOSING ROOM' | - |
| job UI | world objects | 4 of 5 in 2D windows, RobotoMono, stroke 92,88,80 | world objects + F3Tasks | - |
Talk panels BuilderSans; objective bar GothamSSm; F4 job windows and HUD RobotoMono; lore reader mixed.
## UI facts (StarterGui, Edit)
- ControlRoomTasks Window 620x360 px (JobWindow scales it). Close X 22x22 px; Upload RUN 170x32 "[ ENTER ]  UPLOAD"; dial +/- 84x44; wire plugs 76x52; radio HOLD 320x56; text 10-14 px (tick labels 10, SIGNAL 10). Done card "JOB COMPLETE / Logged to the control room".
- JobList 268 px wide, rows 34 px, title 16; RestartBar 440x62 "CORE RESTART / Stay close to the core", text 12-13; Toast 460 wide, 14; MartyF4Line "SCADA L4 JOBS / > [NOW] STAY IN THE CONTROL ROOM".
- UploadTerminal world screen: "DATA UPLOAD / SECURITY LOGS: 3 / > PRESS E_" (wrong on phone and pad). Breaker display "MAIN BREAKERS - FLIP IN THIS ORDER / STEP 1 / 5" + 5 swatches. Reader "SWIPE / CARD". RebootScreen "OFFLINE_". Radio window 88..108.
- Room plates (Arimo): 4.01 CONTROL ROOM x2, 4.02 SUPERVISOR'S OFFICE, 4.03 RECORDS OFFICE, 4.04 STORE ROOM, 4.05 LOCKER ROOM, 4.06 SERVER ROOM, 4.07 WIRING ROOM, 4.08 MONITORING, 4.09 BREAK ROOM, 4.10 CORE ROOM. No directional signs or floor map found in the text dump. No safety signs (F3 has 15_R45.SafetySigns).
- MartyWhisper: 45% chance per job key, 40-90 s gap, once per key; MartyVoice.StartAmbience quiet laugh. Only voice on the floor.
- Death cut: his black stretched MOUTH, not black arms. So F3 line "Your arms were black" matches nothing on F4 (floor3 session owns L3A text; landing patch may change it: check tasks/R53_marty_landing.patch).
- L51 on F5: "The lift just dropped! It slammed into the bottom!" F5->F4 has a lift scare, so L41 "You weren't normal back there!" refers to that lift scare; reads fine only if the crew connects the two.

## STATE / NEXT STEPS (update this block)
- Done: rules, earlier audits, vault notes, all F4 server + client code, Config, UI dump, inventory.csv, cross-floor counts.
- Studio turn: background task `turn.py wait floor4-audit "walk and captures" 50` running since ~15:15; line was motion (holding), floor3, floor4-audit. Studio id b64f902a-15b4-43f6-bfb5-5790b2bdf33d (Game). Edit reads allowed without a turn.
- In my turn: (1) start_stop_play, ElevatorDebug:Invoke('SkipIntro') x2 6 s apart, SkipFloor until EncounterId Level4; (2) check runtime floor offset (+150 y) and CCTV gui Adornee; (3) teleport with raycast, capture with `python tools/studio/studio_bridge.py shots tasks/R56_floor4/shots.json <out> --place Game` (check it uses Client in Play) or tools/studio/r51/cap.py (torch option); convert to JPG; (4) time paths with PathfindingService; (5) walk stages; (6) stop play, release turn.
- Then: verdict table per model, consistency table, evidence pack, council (llm-council:llm-council, start only < 65% of 5 h), audit, plan, builder check of 5 random items, commit own files by name, push, vault Round Log + Floors/Floor 4.md note, wrap_up, final report (score, ten changes, counts, owner choices, not verified).
- Rules: read-only; no uploads/saves; coin tools never; usage stop at 75% 5 h (add session id to ~/.claude/blackwater_resume.txt).
- System note mid-session: make slow commands finish sooner, run independent checks in parallel, still run every check.
- Capture driver: python tasks/R56_floor4/capture.py tasks/R56_floor4/shots.json tasks/R56_floor4/shots (teleports the test character + Client capture, JPG). Untested until my turn.
- Routes (Edit pathfinder, 12 studs/s walk): lift>talk 24; break room card>reader 236 (20 s); monitoring card>reader 183 (15 s); records card>reader 142 (12 s); wires>dials 129 (11 s); dials>breakers 25 (2 s); breakers>radio 144 (12 s); radio>core 222 (18 s). Blocked by the talk wall / server door in Edit, so estimated from the map: talk>card 90/130/200, reader>upload 65, upload>wires 165, core>lift 170. About 1,400 studs = 115 s of walking solo; hands-on job time about 40 s; restart wait 28 s.
- tasks/R56_floor4_evidence.md drafted (council pack). Two sections marked TO FILL FROM THE WALK: playtest results, pictures. No conclusions of mine go in it.

- 15:25: dumped lights.csv (every light), interactable_parts.txt (every part of the ten interactables), kit_sizes.txt (all reusable kits: R45, R50, R51, R53, BW_ModelKitF4). Usage 53% of 5 h; council must start under 65% or after the 17:00 reset.
- 15:15 LEAD NOTE: Studio viewport is 1x1 (0 frames), captures would be blank. No computer use for Studio (Chinmay declined): do not request it or work around it. At turn start check workspace.CurrentCamera.ViewportSize FIRST. If 1,1: do only the no-picture parts (stage timing, chase, CCTV scare, soft locks), release the turn, report. No "keep" verdicts and NO council until captures exist.
- Close-ups: run prop_views.lua on Client in Play -> views.json, then sheets.py, then tile.py. Shared machine clock; earlier note "15:25" was wrong (15:11).
- Motion saved v1758: Floor 4 scripts + ReviveService live = git (rechecked), MF4 line refs still valid.
- No-picture test driver ready (untested): play_run.py setup, jobs, restart_run, log, stop; then setup, jobs, restart_stand (caught), log, stop. Setup starts a playtest: only while holding the turn and Studio is in Edit.

- LEAD NOTE 2 (from Chinmay): judge everything against the quality bar. All three parts read, 7 refs viewed: see bar.md. Object table, room scores, council pack and plan must carry it. Final chase DECIDED: teammate revive returns (motion building), not an owner choice any more. Rescue and lift hold assessed in findings_draft.md R1-R5.
- Usage 70% of 5 h (resets 17:00). When the turn starts: under 75% = no-picture run; 75% or more = release the turn, add own session id to ~/.claude/blackwater_resume.txt, end. Council only after captures and under 65%.

## HANDOFF 15:28 (usage 77% of 5 h; turn released unused; viewport still 1x1; Studio in Edit, untouched)
On wake ("Usage window has reset"):
1. get_usage. Then `python tools/studio/turn.py wait floor4-audit "walk and captures" 50` in the background.
2. On the turn: check mode is Edit and ViewportSize (scratchpad chk.lua, or read workspace.CurrentCamera.ViewportSize).
3. Always: play_run.py setup, jobs, restart_run, log, stop. First run, so read play_setup.txt before going on. If motion's revive is in, re-read MartyFloor4 first, then also do setup, jobs, restart_stand, log, stop.
4. Only if the view draws: capture.py with shots.json (rooms), prop_views.lua on Client to a views.json, sheets.py, tile.py. All unrun so far.
5. Release the turn. Then object table and room scores (bar.md columns), fill the two TO FILL sections of the evidence pack, consistency table, council (< 65%, captures required), audit, plan, builder check, commit by name, push, vault, primer, report.
Nothing committed yet: every tasks/R56_* file is local only.

## STATE 22 Dec 17:20 (replaces the 15:28 handoff and LEAD NOTE 1; the view draws again, 1106x804)
- Order in line: floor3, motion, floor4-audit. Waiting in the background (turn.py wait). Game v1769.
- LAST STEP, only after council + audit + plan + builder check: follow tasks/R56_floor4_jetpost.md (Jetpost note to Ryan, mention Ryan's agent). The lead relays this as Chinmay's words; it is outside posting, so state it plainly to Chinmay when done. No build before Ryan answers.
- texel.lua/texel.py: px/stud, triangles, texture size per distinct mesh, writes texel.csv. No turn needed.
- Extra facts: F4 has no placed room sound (F4Ambience = 3 flat 2D loops + one-shots at random points; F3 has 8 RoomTone emitters). Wrong-room kit: F4SectionalTank in SupervisorOffice, F4ChlorineRack/F4Header/F4Analyser in RecordsOffice, F4UVReactor/F4HoseReel in MonitoringRoom, F4ChemDosing/F4Eyewash/F4EndSuctionPump in StoreRoom.
- Reusable engine for world jobs: Floors/StepHold.luau (short holds + in-world Gauge), used by Level3Floor stepJob (line 523 on).
- 18:06: motion holds the turn since 17:43; I am next (wait restarted, 58 min). texel_summary.txt written; design_draft.md holds the redesign ideas. Then: play_run.py setup, jobs, restart_run, log, stop; capture.py; prop_views.lua; sheets.py; tile.py.

## 22 Dec 18:45, from the lead: Ryan's agent is swapping Floor 4 models now (tasks/Ryan_floor4_model_list.md)
- Sections A (copies from F5) and B (new Blender models) are his. Give verdicts + what to preserve + how to check, no full spec. Say with a capture where I disagree.
- Full specs from me: his section C (MainControlDesk, BreakerBank, WirePanel, UploadTerminal, RadioSet, CardReader, RebootConsole, ServerDoor+frame), visible things he misses, all gameplay, script, text, light, sound.
- Captures: note time + place version, mark old/new (new = MeshId not in texel.csv, which lists the old floor at 17:10-17:25). Reshoot rooms that change before judging. Same bar for new models.
- He LISTS the wrong-room equipment for rebuilding in place (F4SectionalTank Supervisor's Office, F4ChlorineRack/F4Header/F4Analyser Records, F4UVReactor Monitoring). My point: those need removing or moving, not remodelling. Tell him early in the Jetpost note.
- He leaves alone: vents, papers, plates, services overhead (SpineN..HallB, 122 px/stud, up to 54k tris each). Judge those myself.
- Signs decision on F3 (R60 brief): small, plain, true to a real works, never a walkthrough; follow it on F4.
- Jetpost question for Ryan = job machines, gameplay, points where we differ.

## MY TURN, started 19:12, v1809 (22 Dec). Playtest via boot.py (repairs TemporaryFloor's stray print() in the running copy only; the place is untouched)
- Marty's F4 revive (R57) is in Studio and matches git (MF4 hash). Tested solo + scripted partner by motion, not with 2 real players.
- jobs run OK (play_jobs.txt): talk gate 17.5 s; upload closes when you walk 25 studs away; wrong breaker = toast + full reset; all 5 finish through the real remotes; blackout: MartyState Hidden for all 36 s watched = EMPTY, confirmed live. Keycard text says 'Monitoring Room', the plate says MONITORING.
- CCTV gui never enabled standing at the desk (adornee nil, feedParts 0). Trigger still to check.
- Red phase captures: dark/ (9, 19:17). Halls flat bright red end to end; control room and core room near black, only the torch disc shows (L5 fail). READY screen sits above the red button, legible.
- Console: Studio gets 429 on TexturePack uploads: plain grey textures in captures may be a Studio fault, not the art. Check before blaming a model.
- restart_run (play_restart_run.txt): start 1.6%/tick; left at ~14%: bar fell 12.5 > 0 in 5 s, he spawned (-34,-158) 3.5-4 s after I left and was 17 studs from the console door side when I went back in, then Gone. From 0 it took 28 s standing. '...' shows 8.2 s after 100%. Final chase: spawn (33,20,-177), 30 studs from the console; reached a player standing at it in ~4.2 s at 10 > 13.9 studs/s; solo = Dead, stage Lift, text '...'. 
- TEST ARTEFACT: my character stood ON the reboot console (y 27), so the scripted run to the lift had no path: run time to the lift NOT measured. Redo from the floor at (0,20,-172).
- Note: a player can stand on top of the reboot console (blocked=0, y 27): check collision.
- 19:22 second playtest: all_shots.sh = setup, open (talk+keycard+door), capture.py rooms -> shots/, prop_views.lua -> views.json (with mesh ids), sheets.py -> props/. Lights on, Jobs stage, v1809. Then: sprint run from the core floor to the lift (time it), CCTV trigger check, stop the playtest, RELEASE THE TURN (floor3 next). Then look at the pictures (tile.py). Usage 67% at 19:21: stop at 75%, council after the 22:00 reset.
- H1 VERIFIED LIVE (19:20): CCTV scare never plays. feedStep runs every frame in Jobs with no trigger; feedBuild (CF4:1353) compares CRT positions with Vector3(99,-126,-66) and box y -131..-113, the floor runs at y +20, so bd>6 and it returns nil. In Jobs, beside the desk: gui.Enabled=false, Adornee=nil, feed parts 0; the CRT is really at (99.2,23.8,-66.4). Fix = offset both by the floor's height (+150). What is lost: CAM 01 Hall B with him in it, clock 03:12:ss, then CAM 02: you at the desk with him right behind your chair, NO SIGNAL when you turn.
### Seen by eye, rooms (shots/, 19:24, v1809, lights on, Jobs stage; contact sheets via tile.py)
- White outlines of far job targets draw through walls from every room (dial desk slab, breaker bank as a tangle of slot outlines, racks): in halls you see 3-5 floating white shapes. Clutter; not the clean outline of ref_6.
- Control room: the main desk seen from behind is a large blank slab in the middle of the room; three white meters face north only. Walls read well. Breaker colour strip is saturated flat colour blocks (yellow, green, red, blue, white), glows; levers sit under it with no colour label you can match at a glance except lever paint.
- Core room: near black in the Jobs stage AND the red stage. Only torch disc visible. Core drum, pumps unseen. L5 fail.
- Locker + break room floors: bright white, blown out under the lamps, hard black shadow grid lines from ceiling pipes. Check whether the tile texture is blank (texture pack) before judging.
- Halls: strong perspective, dark dado band, overhead services good; long straight runs with one prop every 20-30 studs. Wall plaster has oversized blotch noise close up (ecorr shots).
- lift_out: best looking view (warm floodlit walls, blue dado); the far end shows a wall console with 3 meters and an office chair: a control desk visible straight through.
- wcorr/ecorr shots hit a wall: the corridor is not at x=+-80 there; find the right spot and reshoot.
- Records Office (records_a/b): two big yellow gas cylinders on a yellow frame lie mid-floor; reads as a chlorine store, not an office. CONFIRMED wrong room.
- Supervisor's Office (superv_a/b): a room-height blue panelled water tank with a ladder fills it; no desk seen, only a chair and a white cabinet. CONFIRMED wrong room.
- Store: two white IBC/barrel tanks, orange dosing tank, shelves. Plausible as a store. Very dark.
- Monitoring: CRT bank with cyan/green graphs (saturated), dark; radio is a flat box with a yellow glowing dial, printed scale '88 92 96 100 / 104 108' wraps onto two lines; a second small speaker outlined.
- Server room: strong silhouette, rack aisle; rack side panels plain pale slabs at the aisle ends; tiny LEDs. Terminal: flat-topped black box desk, CRT on it, text 'SECNET v4.2 / logs waiting: 9 / node4:~$ press E_' (live text differs from the authored 'SECURITY LOGS: 3'), blue floodlight, modern shell prompt in a 1970s works.
- Server door: hazard-striped frame with red striped lamp and cyan lamp: arcade look; reader is a small dark box right of the door.
- Wire panel: a white box with four rubbery saturated cables (pink, yellow, blue, orange/red), floating look, light glare on the back plate.
- Wiring room: generator, fuel tank, switchgear, terminal frames: reads as a plant room, good props, too dark.
- SpineS: core drum fills the core room doorway like a barred gate: reads as a closed gate, not a room to enter.
- Vestibule: desk with a yellow bread-bin shaped terminal, chair, clock on the side wall, lift with red light behind. Objective text fine.
- Torch model: copper/orange banded, the same everywhere (not F4).
- 19:31 last.sh running in the background (corridor reshoots x=+-64, jobs2, restart_run from the FLOOR of the core room, lit core shots lit_core_*, then stop). Output of the chase: /tmp/rr2.txt and play_restart_run.txt. AFTER IT: check Studio is in Edit, reset the Edit camera if touched, `python tools/studio/turn.py release floor4-audit "..."`. 153+ prop sheets are in props/ (221 views, views.json has mesh ids). NOT YET LOOKED AT. Usage 68%.
- 19:36 TURN RELEASED. Studio in Edit, camera Fixed, TemporaryFloor untouched (1664 chars, still broken).
- Second restart run (play_restart_run.txt): leaving the core at 11 % gave a chase spawn at (-40,-110) 4 s later, 47 studs off; bar to 0 in 5 s; 28 s to refill. Final spawn again (33,20,-177), 25 studs from me: SAME spot twice.
- INVALID: my scripted run moved at 5.4 studs/s (game walk 12, sprint 18: MovementConfig.luau:4) and died in 4.6 s. It says nothing about fairness. Chase timing at real speed = NOT VERIFIED; needs one more short turn with real key input (Shift+W) or a person. Same turn: CCTV after a fix, phone preset, reshoot of rooms Ryan changes.
- Pictures on disk: shots/ 45 rooms + 3 lit_core (after restart), dark/ 9 (red phase), props/ 220 of 221 views (views.json). Old/new model marks: compare views.json mesh ids with texel.csv.
### Props by eye, sheets p01-p02 (tile.py props 6 6 256). FAILED VIEWS (camera in the ceiling void or in a wall, no verdict from them): Architecture, BreakRoom, BreakRoom_air/_water, CagedFluorescent, CoinStash, Conduit, ControlPA, DanglingWires, DoorHeader, DroppedTorch, EastCorridor, EmergencyLamp, EmergencyLight, F4Annunciator, F4Bottle, CableReel(partly), BreakRoomRadio, CardReader(edge)
- BW30Visual/ConsoleVisual/MainControlDesk: three big white dials on a plain dark front, bare back slab. Front good silhouette, back blank. Dial close (ConsoleKeyboard view): red needle, plain face, '[E] SET DIALS' text drawn over the dial.
- BreakerBank/CabinetVisual: cabinet with louvred base good; slot row reads as black shapes; Display = 5 saturated squares + red lamp: toy look.
- F4CRTBank/Brackets: 6 CRTs, bright cyan/green bar charts, one static checker, one lines; bars read as a stock chart; captions 'PRESSURE NO DATA', 'FLOW L/s NO DATA'. Good casing.
- CoreRoom view: riveted drum with bands + rust: strong model, unlit. DistributionCubicle: 2 meters, hazard labels: good. F4Actuator (handwheel + stem on wall): good. F4Backflow red/yellow: good. F4BinderShelf: good, saturated red/green binders. F4AirHandler, F4BatteryRack, F4AirReceiver, F4Analyser: good models, wrong rooms for Analyser. F4BreakTable + cups ok. F4BunkBed flat black mattress. CrateStack wood crate ok; Crate_steel flat red-brown lid. EndA/EndB = vent grates with OPEN prompt: plain grille.
- Break/locker floor = blank white floor in every view: washed out.
- Bay_* = wall bays (blotchy plaster, one blotch texture repeated), DoorFrame plain dark frame, no door leaf.
### Props by eye, sheets p03-p04. FAILED VIEWS: F4CableTray, F4Generator(inside), F4Hoist, F4ChlorineRack(blocked), F4DeskFan(edge), F4Eyewash(partly), F4FuelTank(blocked by pipe), F4HoseReel, F4FlowMeter(partly), F4Lockout ok, F4Thermos, F4Toolbox, F4WallClock, F4WallFan, F4TapeReels, F4MeterBox(edge), F4SwivelChair ok, FireExtinguisher, FloorMarks, F4Stapler/F4Notebook/F4KeyRing/F4Folder/F4Headset/F4PenCup (only their desk seen)
- Good models, close to bar: F4CableDrum, F4Compressor, F4DrumRack, F4IBC, F4MCC, F4Lockout board, F4VerticalPump, F4PressureFilter, F4SampleBench, F4PartsShelf, F4Workbench, F4TapeDrive (black empty glass front: no reels visible), F4GaugeBoard, F4TerminalFrame, F4NoticeBoard, F4OfficeDesk+CRT, F4OperatorConsole (yellow, 40 little lamps), F4UPSCabinet, F4WaterCooler.
- Weak: F4DiskCabinet (plain white box), F4ServerRack side (plain pale slab), F4ChartCabinet ok, F4ChemDosing two plain white barrels, F4Cot black mattress, F4PaperSheets/F4PaperBalls (flat unmarked paper), F4SectionalTank (repeated X-panel cube), F4StackChair (thin).
- Wrong room seen: F4Header + F4ChlorineRack + F4Analyser in Records; F4UVReactor + hose reel in Monitoring; F4PipeRiser + clean pipes in Break Room; SectionalTank in Supervisor.
- CONTROL ROOM CRTs read 'CAM 01 LIFT LOBBY 03:12:38', 'CAM 02 CROSS HALL', 'CAM 03 LIFT SHAFT', 'CAM 04 WEST CORR', 'CAM 05 EAST CORR' (static check tile on the 6th): the camera wall sits in the Control Room, not in Monitoring. In the CCTV scare 'CAM 01' = Hall B and 'CAM 02' = the Monitoring Room: numbers clash with this wall.
### Props by eye, sheets p05-p07. FAILED VIEWS: Keycard, LiveWire, all RoomPipework *_air/_water, Monitoring*, MonitoringRoom, SupervisorOffice, SupervisorRadio, Visual_Nov, Strap_FireExtinguisher, WorkPendant, Services, VentBay(edge), ReaderVisual(edge), IsolatorSwitch(far), WasteBin(far)
- Good: GasCylinders, InspectionBoard, MotorOnStand, ScaffoldTower, Stepladder (wood), RepairBarrier 'KEEP OUT', StoresShelving, MaintenanceCart, WorkOrderShelf, Workstation (green top desk, CRT, phone, keyboard), RV2_Gantry (yellow A-frame + chain hoist), MainCore drum.
- Weak: RV2_SackPallet, RV2_ArchiveStack (plain cardboard), HazardCone ok, RebootConsole (black box, amber OFFLINE screen on a stand, one red mushroom button: no gauges, no pipes; the floor's most important object looks like a prop table), RadioSet box, LeverPanel (order strip toy colours), ServerDoorFrame (hazard blocks + cyan lamp), UploadTerminal (blue-lit black pedestal).
- CableReel and Service_MechanicalBench draw plain white: check texture fault. Break room walls flat beige, floors white.
- T3 TEXTURES: LogService lists 129 ids 'No asset content representation found' (many are the v1802 rebuilt ColorMaps: BW4_CheckerLino, BW4_VCTTile, BW4_PaintedPlaster, BW5_P_PaintGrey, F4*__Grey ...). Some still draw (VCT tile, office desk), some draw blank: break + locker room floor (BW4_CheckerLino) plain white, CableReel (SA 95897836161993) and Service_MechanicalBench (SA 71006154486982) white, though neither of those two is in the failed list I matched. So: cause NOT PROVEN (Studio also gets 429 on TexturePack uploads). Must be checked in a published test server before publishing. No colour verdict for those objects until they load.
- Marty in the lit core room during the final chase caught by accident: shots/lit_core_b (between filter vessel and pump, front lit): reads well, but his run pose and the lit room are not scary.
- RebootConsole close: block table + thin sign on two posts + one flat red disc. REPLACE. ONLINE/OFFLINE/READY text on it is good.
- lit core: after the restart the drum glows cyan-white slots, walls warm: best room on the floor, seen only for the last seconds.

## STATE 19:50, 22 Dec: PAUSED for usage (73 %), resume after the 22:00 reset
Done: playtest (2 runs), room captures, prop captures, objects.md (keep 33, fix 37, replace 29, remove 9, NOT JUDGED 112), evidence pack filled.
Next, in this order:
1. Read this file's part 'MY TURN' onwards, then objects.md, findings_draft.md, design_draft.md, bar.md.
2. Offline: rewrite prop_views.lua's camera pick (start inside the room at floor + 5, ray must be clear to the prop, never above the ceiling, distance = 1.4 x size) for the 112 'not judged' ids in objects.md. Add duct, pipework and vent views from below.
3. Check whether the build person's model swap has started (MeshIds against views.json). Join the Studio line: `python tools/studio/turn.py` (floor3 and yard are ahead). That turn: boot.py, the 112 views, rooms that changed, one chase run with REAL keys (user_keyboard_input Shift+W) from the core room to the lift, phone preset, reset the camera, release.
4. Council (only below 65 % and pictures exist: they do) with skill llm-council:llm-council on R56_floor4_evidence.md. Save R56_floor4_council.md. Check each claim.
5. BW28 list, room score table, consistency table, R56_floor4_audit.md, R56_floor4_action_plan.md, builder check, vault, primer.md, Jetpost (re-read R56_floor4_jetpost.md).

## From the lead, 22 Dec 8:12 PM (read before the next Studio turn)
- Ryan's swap has started: `ServerStorage.BackupF4_Ryan` holds 442 items. Your captures up to 19:36 are the old models. Check what changed before you shoot the 112 missing props, and judge the new model where there is one.
- Don't mark a model down for drawing plain white. The yard found that to be a texture fault (needs a fresh ColorMap and a fresh NormalMap, see the end of `tasks/R55_yard.md`). List white objects separately.
- The server starts without the `boot.py` repair now. Current version v1826.

## STATE 22:45, 22 Dec, usage 5 % at 22:08 (new window). THE FLOOR CHANGED: read this before the older notes
- Ryan's agent replaced nearly every Floor 4 prop, wall, floor and ceiling surface (tasks/Ryan_Dec22_floor4_night.md, v1853). ALL verdicts in objects.md and all pictures from 19:24 show the OLD floor: void except overhead Services, vents, room plates, ceiling drips. Re-judge from new pictures.
- His Marty round is in git (738b2b9, 2f7bcd4). Changes to findings: hall crossing never fired before, now fixed by him (MartyF4Scares hush() corrects To.Y); scares now draw a small deck per run with variants (4 door, 3 behind, 4 cross, 3 knock, 3 chair, 4 peek), 2 of 4 deck cards + 1 detail a run; F4TaskDread = room beds (43 placed emitters) + events while a job is open, so 'no placed room sound' (L6) is ANSWERED in code; MartyCatch = new 4.5 s roar cut in a black box; run body layer and footfalls; F5 to F4 ride 3.5 s longer.
- Still open from his note: CCTV search height (he asks motion to fix it), screen renamed F4CRT3__Screen; two players, phone, published game not tested; saves after v1853 not confirmed.
- New tools: prop_views2.lua/.py (Edit, reads only; 219 kinds, 202 with a clear view, the other 17 have no visible part) -> views2.json; machine_views.lua -> shots_machines.json (59 sides of the 9 machines); geom.lua -> geom.txt (floating, sunk, overlaps, ghost colliders); chase_keys.py (final chase with real Shift+W).
- geom.txt result: no floating floor props; Control Room wall clock sits inside an annunciator (1.25 x 1.5 x .19 overlap); hidden old parts left in place: 1,490; notice boards carry colliders 1.5 studs wider than the board (harmless, on the wall).
- STUDIO TURN PLAN: play_run.py setup > open > capture.py shots.json + shots_machines.json + shots_corr.json to shots2/ > sheets.py views2.json props2 > job windows > jobs2 > dark shots > chase_keys.py 1.0 > stop > camera Fixed > release. floor3 holds the turn since 22:08; I am next; motion behind me.
- 22 Dec, lead: Chinmay approved six small Floor 4 fixes, motion makes them after my turn: tasks/R62_floor4_catch_fixes.md (b804adc), CCTV scare included. In the action plan list them as "in progress, motion", never as new work.
- 22:36 MY STUDIO TURN STARTED (turn2.sh = setup, open, rooms > shots2/, machines > mach2/, props > props2/; log /tmp-free: turn2.log). After: windows, jobs2, dark, chase_keys.py, stop, camera Fixed, release.
- 22:47 door open (Jobs stage), PC at 100% CPU, calls slow; client connection drops now and then. turn2b.sh running in the background, log turn2b.log (rooms shots2/, machines mach2/, props props2/).
- 22:55 PC slow cause: blender-mcp.exe python PID 36460 (started 21 Dec 16:07, about 13 h CPU time) spins; not mine, NOT stopped, report it. Free memory .28 GB.

## NEW FLOOR, FIRST LOOK (shots2/, v after 1853, Play, Jobs stage, 22 Dec 22:48-22:56). Seen by eye
- Big step up: consoles, breaker bank, server racks, tiled Break Room, hanging lamps, emergency twin lamps, conduits, brick Wiring Room and Stores all read as modelled props.
- PLAIN WHITE / GREY (texture fault, not a design fault; list separately): server rack end panels and some rack fronts (server_a, server_b left), whiteboard, office chairs, filing cabinets, book shelves, the header/pump machine and pipe stand in Monitoring (monitor_a/b), Hall A wall junction box and its conduits (hallA_W), CRT/PC cases, wall clocks/round wall discs, keyboards.
- WALLS: halls, Control Room, Monitoring, Supervisor, vestibule are ONE FLAT PAINT COLOUR above a thin navy line: no texture, stain or panel joint seen at 1280 px (hallA_E/W, cross_E/W, monitor, superv). Break Room tile, Wiring/Stores brick, ceilings are good. Same for floors: flat grey vinyl. = the largest remaining art gap. Check BW4N variant is really drawing on walls (may be a texture fault too).
- cross hall corner column (cross_E) is a faceted drum with big flat vertical bands: reads as blocks.
- supervisor's office: SectionalTank (blue panel tank, ladder) fills the room, header machine beside it: a plant tank in an office. Walls pure white there.
- monitoring: two large plant machines stand in an office.
- far job outlines still show through walls (hallA_W: desk + levers + radio; lift_out; spineN; server room).
- DialDesk: the SET DIALS prompt shows from BEHIND the desk (dialdesk.jpg: camera behind the back panel, prompt visible) so a player can open the dials without seeing them.
- lift_out: first view out of the lift has black side walls and black floor edge; only the far end is lit.
- control_a: the three gauge desk is centred and reads well; breaker colour screen over the bank is readable and big.
- wire_panel: four loose wires (pink, amber, navy, red) good; still 84 blocks up close but reads.
- torch (first-person) is a bright orange low-poly tube with visible facets, in every frame: worst model on screen. Shared, not Floor 4 only: list as cross-floor note.
- key legend bottom left (E/SHIFT/CTRL/F/X) stays on screen all the time.
- PLAY SCRIPT ORDER LEFT: rooms (running) > mach2 (27) > props2 (202) > windows > jobs2 > dark shots > chase_keys. turn2b.log says ROOMSDONE / ALLDONE.
- WHY THE WALLS ARE FLAT (fetch.txt, Client, 22:58): 10 of 20 BW4N variants have NormalMap fetch = Failure and ColorMap never drawn: CastConcrete, BoardPaint, DadoNavy, VinylTile, RaisedFloor, BluePanel, QuarryTile, TanPlaster, HallFloor, DadoBrown (OfficePaper = None/None). OK: PaintedSoffit, LinoBrown, DadoGrey, PlantFloor, SprayedSoffit, DadoTile, FibreCeiling, WallTile, Block. SurfaceAppearance: 1,238 total, 471 fine, 191 colour None + normal Failure (= the white/grey list), 555 colour None + normal Success (some of these simply not streamed/seen yet; do NOT call them broken without a picture), 21 none. Full names in fetch.txt. Same cure as the yard: fresh ColorMap AND fresh NormalMap on a new variant / SurfaceAppearance (end of tasks/R55_yard.md). Unknown whether the published game shows it: must be checked in a published test server.
- Variants run 16 studs per tile: 1024 px map = 64 px/stud, 2048 = 128; bar is 256. Verify map size before writing the item.
- 23:02 rest of the rooms + machines (shots2/, mach2/). By eye:
  - core room in Jobs stage: near black except the core's own amber work light (core_b, core_c, core_console: nothing readable but OFFLINE_ text). The core drum (core_a) is the best model on the floor: platform, brackets, elbows, flanges. Its cream bands are flat (texture fault: CoreBaseR/ClampR in fetch.txt).
  - wcorr_N: north end of the west corridor is blown out pure white (white walls + white lamps); other corridors fine. Same corridor facing S is normal. Light colour/brightness there = fix.
  - ecorr_N ends in black: no lamp in the north end (may be wanted; a dead end with nothing in it).
  - hallB_W: drum rack plain white. hallB_E: scaffold tower + cone + barrier read well. All halls: same flat grey-white wall + thin line, 60+ studs with 3 to 5 props.
  - records: chlorine cylinders on cradles, a header with three valve risers, analyser bench stand in an archive with no archive in it (records_a/b): wrong-room confirmed with new models. Two tape machines fine.
  - locker: good (tile, lockers, camp bed). break room: table and cups plain cream (white fault). Beer/wine bottles on the table: 13+ audience, ask or swap for tea.
  - upload terminal: outline box and model good; monitor is a FLAT LCD-style panel on a 1974-ish cabinet with "SECNET v4.2 / node4:~$ press E": wrong era (story 1962/1974/present?) check against lore; the monitor overhangs the desk edge at the back (M_UploadTerminal_S).
  - BreakerBank: strongest job machine. Lamps on the order board are flat saturated squares (toy colours).
  - RebootConsole: cannot be judged, black in Jobs. Need lit shot after restart. "OFFLINE_" is cut by a post from straight S (M_RebootConsole_S): an upright stands in front of the screen from the approach.
  - WirePanel: door blocks the view from NE; from the front good.
  - RadioSet: display text "88 92 96 100 / 104 108" wraps on two lines and touches the edge; the desk fan touches the radio. Prompt shows from the side and behind.
  - ServerDoor: red riveted frame with NO door leaf seen after opening; the leaf slides 8.3 into the wall. Fine.
  - CardReader E/S/NE and some views came out black though server_door.jpg was lit a few minutes before: light culling, a dread event or streaming. NOT VERIFIED which; do not report as a fault without a second look.
- 23:14 SHEETS FIX: props2_high/ (97 pictures) were taken 3 studs too high: the first-person camera overrides the position, only the look direction holds. sheets.py now stands the character so the HEAD is at the wanted spot. props2/ is running again from views3.json (159 kinds; dropped: conduits, clutter copies, brackets, small desk items; stop after about 118, one RoomPlate is enough). The OLD floor's "failed views" had the same cause.
- JOB WINDOWS (win2/, 1106x804): Upload = "BWWA SECNET v4.2 (c) 1987 Blackwater Water Authority", last login Tue 03:12, files access_log_0412.dat door_events.csv cam03_0312.mp4 staff_list.csv shift_rota.txt alarm_history.log VOSS_M.rec pump_trend_week.csv mercer_b_notes.txt. .mp4 did not exist in 1987: use .vid or tape number. The world screen shows a flat LCD shape: wrong for 1987 too. World text "logs waiting: 9". So the terminal is 1987, NOT 1974: correct X16 (Floor 3's tapes are 1974, terminal later is fine; the flat panel and .mp4 are what is wrong).
  Wires = four plugs a side, no words, window colours red/blue/amber/white but the real wires in the box are pink/amber/navy/red: they do not match the thing in front of you.
  Radio = "95.7 FM", wave bars, tick labels too small to read at 1106 px wide, one HOLD button.
  Windows cover about a quarter of the screen, near black, no title and no instruction in Wires and Radio.
  Dials window not captured: the test character was put ON the desk (test fault, not a finding). Retake from in front.
- White list grows: swivel chairs, whiteboard, water cooler, UV reactor, wall fan, IBC tanks, drum rack, gas cylinders, binder shelf, filing cabinet, kitchen base units, bunk bed, end-suction pump, backflow valve, pipe risers, break table, thermos, mugs.

## TURN 1 ENDED 23:31, 22 Dec (Studio in Edit, nothing saved). Back in line for a 15 min second turn: lit core pictures + chase with working keys.
- Jobs on the NEW floor: all five complete through the real remotes; wrong lever resets with toast; CCTV scare still never shows (gui disabled, before and after the radio job).
- CHASE RUN 1 (play_none.txt): keys did NOT reach the game (speed 0 the whole time), so speed fairness is STILL NOT VERIFIED. What it does show: chase text "..." on, 1.2 s later Marty spawns at (-80,-64), the NW corner of the west corridor, 139 studs away, holds 2.3 s, runs W corridor > Hall B > spine S (12 to 24 studs per s between samples, about 13 on average) and reaches the core room at 14 s, touches at 16.7 s. Kill 4.5 s, then life=Dead (solo). Yesterday both spawns were IN the core room (33,-177). So the start point is not constant: 25 studs or 139 studs. When far, he comes TOWARDS the crew up the only way out (spine S), or misses them if they are already in the control room. Cause: _ChaseSpawn wants a spot nobody can see; the lit core room makes every corner visible, so it falls back to _NearSpawn.
- "Get in the lift and go down" shows for a moment before "...".
- windows: Dials captured this time (win2/win_Dials.jpg).
- restart: 28 s stood at (8,-172): nothing to do, confirmed again.
- NEXT WITHOUT STUDIO: look at dark2/ and win_Dials, finish verdicts2.txt, texel numbers (Edit read, no turn needed when nobody plays), update evidence pack, council, audit, plan.
- 23:40 dark2/ by eye: red phase = one flat red wash (walls, floor, props all one hue, no warm or cold contrast), cross hall black. MARTY IS SEEN: dark_hallB_W, he stands right beside the control room's south door, about 10 studs away, full body, black hair, dark shirt (the "peek" by the south door in the Restart stage); also at the edge of dark_spineS. So P3 is WRONG as written: the walk to the core has one peek. New wording: one peek, only if you look that way; no other event for 12 to 25 s; no reason to hurry.
- core screen now says READY_ (not OFFLINE_) once the jobs are done, and the restart button outline is a flat trapezoid. A post does not block it from straight ahead at 6 studs; it does from 13 studs.
- Dials window: three bars, white marker, green band, + and -, no title, no names, tiny. The room behind is hidden by nothing: the desk gauges do not move with the window as far as seen (gauge needles DO differ between pictures: they idle).
- Vent louvre with [E] OPEN VENT in the Break Room.
- verdict list so far: verdicts2.txt (name|verdict|why|bar line). NEXT: evidence pack, council (usage 52 % at 23:33, must start below 65 %).

## COUNCIL DONE 23:58, 22 Dec -> ../R56_floor4_council.md (19 claims checked, 4 rejected). NEXT: audit, then plan.
Design decisions to take into the plan (council + my draft, settled):
- Chase start: Marty stands in the far corner (east end x +-34) as the 4th shot of the core cut, crew placed on the door side; never between player and door; text "Run to the lift". Owner choice only on the text.
- Restart: three wheels round the drum (Crank mode or StepHold), bar holds at 25, 50, 75; never falls while the crew is in; solo one wheel per stop, pair two, 3+ three; hand pump only speeds it. Counts recalculated on down, death, leave. No forced trip out.
- Windows: Dials, Radio, Wires become hands on the real machine; Upload stays a screen (deep CRT, VOSS_M.rec plays some seconds). My tape reel idea DROPPED. Move the trigger of "behind you" and F4TaskDread from "window open" to "player is working a job".
- "STAY IN THE CONTROL ROOM" pays off: Marty at the control room south door after the blackout, facing the crew, always on a first visit.
- Marty's office instead of the tank; first-visit keycard there. Permissive board = my idea, keep (gives jobs a reason).
- First visit door scare is ALREADY fixed to 'drop' (FIRST in MartyF4Scares).
- Vents: teach one (Server to Wiring).

## PAUSED 00:00, 23 Dec at 73 % usage (reset 3:00 AM). On the resume list. Studio: left the line, nothing held.
Next steps, in order:
1. `python tools/studio/turn.py join floor4-audit "15 min: lit core pictures, one chase run at real speed"` and wait in the background. In that turn: boot.py, play_run.py to the Lift stage, lit core pictures (shots_lit.json into lit2), then chase_keys.py. The keys reached nothing last time: test ONE key press (W for 1 s, read the speed) before the restart. If keys still fail, move the character with Humanoid:Move at WalkSpeed 18 for 5 s, then 12, and say so in the audit. Also record collision along Hall B.
2. Texel numbers for the new meshes (texel.py, Edit, no turn; n = count of meshes now).
3. Write R56_floor4_audit.md: findings_draft.md with new IDs (F4-01 on), corrections: P3 (one peek exists), P10 (revive is in), H1 (in progress, motion), N2 (second talk only), H4 (start point is not constant), plus the turn 1 notes above, verdicts2.txt as the object table (old/new, closest reference, px/stud), white objects on their own list, BW28 list, room score per bar line, rubric score, not checked.
4. Write R56_floor4_action_plan.md from design_draft.md and the settled decisions above. Builder check on five random items.
5. Vault, primer, claim line, Jetpost (re-read R56_floor4_jetpost.md first).
