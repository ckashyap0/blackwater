# Floor 4 (Main Control Room): audit

22 and 23 December 2026. Round R56. Read-only: nothing on the floor changed, nothing was saved or published for this audit.
The floor changed under the audit: Game v1809 to v1853 on 22 December replaced nearly every model, most wall and floor surfaces, several scares and the room sound. Every judgement below is about the floor after v1853. Pictures were taken 22:48 to 23:26 on 22 December. v1866 (saved at midnight) added six small chase and camera fixes, which are listed as in progress.

The plan that answers this audit is `R56_floor4_action_plan.md`.

## One page

**Score: 57 out of 100**, on the same nine categories as the whole-game score.

**What works.** The new models. The control room now reads as a 1974 control room: reel machines, sloped consoles, a breaker cabinet with real levers. The head that drops into the server doorway, the blackout that rolls down the halls, and the breaker puzzle all work. The floor can be finished from start to end, and all five jobs completed one after another without a fault.

**What fails.**
1. The climax is 28 seconds of standing still. The crew presses one button and watches a percentage.
2. The final chase starts in a different place each time: 25 to 30 studs away in the core room, or 139 studs away in a corridor. From the corridor he comes in through the only way out.
3. Four of the five jobs open a flat black window and hide the machine. Two of them cannot be failed. One repairs a radio that never plays.
4. Nothing on the floor says why the five jobs matter or what they have to do with the core.
5. Ten of the 20 new wall and floor surfaces do not load in Studio. The halls and the control room draw as one flat colour, and about a third of the new props draw plain white.
6. Plant equipment stands in offices. A water tank fills the Supervisor's Office. The one room that could tell Marty's story hides its desk behind the tank and holds nothing of his.
7. If a teammate goes down, the lift waits for them. A rescue in the core room is about 340 studs there and back with Marty loose, and nothing lets a friend draw him away.
8. Phone players get a 22 pixel close button, 10 pixel text and a screen that says "press E".

**The ten changes that matter most** (plan items in brackets)
1. Marty stands in the far corner in the core cut, about 37 studs behind the crew, never between them and the door (A1).
2. Three wheels round the core replace the 28 second wait (D1).
3. Dials, radio and wires are worked on the machines themselves (C1 to C3).
4. A permissive board in the control room gives all five jobs one reason (B1).
5. Marty gives the work when the crew arrives (B2).
6. The ten surfaces and the 191 failing texture sets are repaired before anyone judges the art again (F1).
7. Marty's office replaces the tank room (E2).
8. Marty waits outside the control room after the blackout, where the desk screens told you to stay (D4).
9. A downed player frees their job at once, and an idle player can no longer block the crew (A3, A4).
10. Bigger buttons and text on phones, and device-aware prompts (C5).

**Counts, 124 kinds of object:** keep 57, fix 46 (34 of these only need their textures to load), move 6 to another room, replace 3, not judged 12. Remove: 22 invisible colliders and the 17 old machine parts still drawn inside the new machines.

**Decisions for the owners** are at the top of the plan. There are seven, each with a default.

## How this was checked
- **Code:** every line of the floor's server and client scripts, Marty's scripts, the job windows and the settings file.
- **Play in Studio:** two runs by one scripted tester who moved between jobs by teleport. All five jobs, a wrong lever, leaving the restart early, the blackout, the core cut, a solo catch.
- **Pictures:** 45 room views, 27 of the job machines, 9 of the red phase, 8 of the windows, about 125 of props. All in `R56_floor4/`.
- **Texture sharpness and triangles:** 400 different meshes, 1,147 copies, 1.64 million triangles.
- **Measurements in Studio (Edit):** positions, sizes, colliders, lights, texture load state, free width of both halls.
- **Council:** five advisors played the floor from a fact pack, five reviewers marked them, one chairman decided. 19 of their claims were checked against the code. 13 held, 4 were rejected or set aside, 2 stay open. See `R56_floor4_council.md`.
- **V** after a finding means verified in code or in play. **I** means inferred.

Severity: **S1** stops, kills or loses a first-time player. **S2** confuses, bores or breaks the story. **S3** is a rough edge.

## The floor as it plays now
| Step | Bar says | What happens | Time |
|---|---|---|---|
| 1 | Talk to Marty | Five lines. An invisible wall drops when the talk ends | 17.5 to 25.7 s measured |
| 2 | Find the keycard (check the Monitoring Room) | The card lies in one of three rooms | 8 to 17 s walk |
| 3 | Put the keycard in the Server Room door | The door slides, his head drops into it | 12 to 20 s walk |
| 4 | Do the jobs on your list (0/5) | Five jobs at once, any order | about 62 s walking, 40 s working, solo |
| 5 | Restart the system: press the red button in the Core Room | Blackout, then red lamps | 12 to 25 s walk |
| 6 | Stay in the core room while it restarts (0%) | Nothing to do | 28 s measured |
| 7 | ... | 8 s cut, then he runs | about 150 studs: 9.5 s sprinting then walking, 12.5 s walking |
| 8 | Get in the lift and go down | He stops at the lift line | none |

Every hold on the floor lasts 0.5 s longer than its number in the scripts (`InteractionService`, `HoldBonus`). A job window opens after .85 s, a breaker takes 1.3 s, the restart button 1.7 s.

## Findings

### The restart and the chase
| ID | Sev | Finding | Evidence | What the player meets | |
|---|---|---|---|---|---|
| F4-01 | S1 | The restart is 28 s of standing still | `Config.Level4.RebootSeconds=28`, `Level4Floor:_RebootStep`; played twice | The best room on the floor has a loading bar and no controls | V |
| F4-02 | S1 | The start of the final chase is not fixed. `_ChaseSpawn` wants a spot nobody can see. The core lights are on by then, so all four corners are in view and it falls back to a corridor | `MartyFloor4.luau:716`. Live: twice in the room, 25 to 30 studs away; once at (-80,-64), 139 studs away, in by the only door after 14 s | Once he pops up in a corner. Another time the way out is where he comes from | V start, I meeting him head-on |
| F4-03 | S2 | The chase objective is `...`, and "Get in the lift and go down" shows for a moment first | `Config.Level4.Text.Chase`; seen live | A newcomer who does not know the way gets no instruction | V |
| F4-04 | S2 | One idle player blocks the restart, and later the lift | `Level4Floor` BW4Reboot `complete` wants inside = total | Three people wait for someone in a menu | V |
| F4-05 | S2 | "Stay close to the core" is wrong: the zone is the whole room | `Config.RebootRoom`, `ControlRoomController` hint | The crew huddles for no reason | V |
| F4-06 | S2 | The restart button is lost. The lamps are red, the button is dark red, and the outline draws round the whole desk top | `dark2/dark_core_console.jpg` | You look for a red button in a red room | V |
| F4-07 | S2 | Hall B, 12 studs east of the centre, is down to 5.5 studs of free width between the scaffold and the barrier. The rest of the hall has 9 or more | Collision sweep in Edit, 23 Dec; `dark2/dark_hallB_E.jpg` | A sprinting crew of four can jam there. The straight way out does not pass it | V width, I jam |
| F4-08 | S2 | In red light Marty reads as a teammate: dark hair, dark shirt, back turned | `dark2/dark_hallB_W.jpg` | The scare passes unnoticed | I |

### The jobs
| ID | Sev | Finding | Evidence | What the player meets | |
|---|---|---|---|---|---|
| F4-09 | S1 | Four of five jobs are flat windows over the machine | `ControlRoomController` 639 to 866; `win2/` | You leave the room to do the work. Floors 5 and 3 keep you in it | V |
| F4-10 | S2 | No job has a reason and none is linked to the core | `Config.Level4.Jobs`, Marty's lines | A checklist | V |
| F4-11 | S2 | Upload and dials cannot fail. Upload is one click and 8 s of reading. A dial locks itself | `ControlRoomController` 646 to 696, 777 to 820 | Nothing to decide | V |
| F4-12 | S2 | Tuning the radio changes nothing. Radio calls are switched off on this floor | `ControlRoomController` 419 | You repair a radio and hear silence | V |
| F4-13 | S2 | The breakers rely on colour alone. The five label plates are blank, and the yellow block on the screen faces an orange lever | `shots2/breaker.jpg` | A colour-blind player guesses | V |
| F4-14 | S2 | A wrong breaker costs a line of text and a reset | `Level4Floor:_Breaker` | Guessing is cheap | V |
| F4-15 | S2 | The four wires in the box are pink, amber, navy and red. The window shows red, blue, amber and white | `mach2/M_WirePanel_E.jpg`, `win2/win_Wires.jpg` | The window and the box disagree | V |
| F4-16 | S2 | SET DIALS shows from behind the desk. The desk fan's TURN OFF prompt sits 1 stud from the radio | `shots2/dialdesk.jpg`, live | The wrong prompt wins the key | V |
| F4-17 | S2 | Walk 25 studs off and a window closes with no message; the work is lost | Live | You do not know why it stopped | V |
| F4-18 | S2 | A player who goes down keeps their job locked for up to 120 s | `Level4Floor:_Step` never looks at `EHLifeState` | "Busy", and nobody is there | V |
| F4-19 | S2 | Every open job is outlined through walls, up to nine outlines | `_Publish`; seen in most pictures | Lines everywhere, no next step | V |
| F4-20 | S2 | The objective text lies over machine screens | `shots2/breaker.jpg`, `dark2/dark_core_console.jpg` | It covers the order you need to read | V |
| F4-21 | S2 | Names differ: "Control Room walkway" for a cabinet on the control room floor; "Monitoring Room" for a door that says MONITORING | `Config.Level4.Jobs[3]`; plate 4.08 | You look for a place that is not there | V |
| F4-22 | S3 | The job count shows in the bar, the list and the screens | `_Publish`, `ControlRoomController` | Noise | V |
| F4-23 | S3 | Prompts PULL and RESTART do not name the thing | `Level4Floor` | Other floors say CLOSE VALVE, OPEN GATE | V |
| F4-24 | S2 | A crew of four does one job each for a minute, then stands together for 28 s | Step log | Nobody needs anybody | V |
| F4-25 | S2 | Phones: close button 22 by 22, text 10 to 14 px. The upload screen says "press E" on every device | Sizes read from the windows; `mach2/M_UploadTerminal_E.jpg` | Too small for a thumb, wrong instruction | V sizes, I feel |

### Marty, the story and the scares
| ID | Sev | Finding | Evidence | What the player meets | |
|---|---|---|---|---|---|
| F4-26 | S2 | Marty meets the crew and gives no work, no reason and no warning | `MartyTalk` L41 | Your supervisor has nothing to say about the job | V |
| F4-27 | S3 | On a second talk he says "Lift's right there. Go on.", which points back to the lift you left | `MartyTalk` L42 | The wrong way | V |
| F4-28 | S2 | No fact of the story can be read or heard. Papers are props, the radio is off | `Level4Floor` note of 5 Dec | Mercer, 1962 and 3:12 never reach the player here | V |
| F4-29 | S2 | The upload terminal is a 1987 machine with a flat LCD monitor and a file called cam03_0312.mp4 | `mach2/`, `win2/win_Upload.jpg` | Breaks the period | V |
| F4-30 | S2 | The walk to the core after the blackout is close to empty. One peek beside the control room's south door, in about half of the runs, only if you look that way | `MartyFloor4` client; `dark2/`; 36 s watched | The best set-up on the floor pays little | V |
| F4-31 | S2 | After three jobs the desk screens say STAY IN THE CONTROL ROOM. Nothing follows | Evidence pack, texts | The best unused idea on the floor | V |
| F4-32 | S2 | A first visit draws two of four larger scares at random, some as weak versions (a shadow, steps) | `MartyF4Scares` | Two newcomers get different floors, one of them mild. The server door is safe: the first visit always gets the head | V |
| F4-33 | S2 | Five crawl vents, and nothing teaches or needs them | No text or job names them | Most players never open one | V |
| F4-34 | S2 | The Supervisor's Office, Store Room and Locker Room hold no job and no fact. The Locker Room has one knock | Map, scripts | Three rooms where nothing happens | V |
| F4-35 | S3 | Two effects wait for a value that is nil now (`MartyLastPos`): the footprints and the last-light reveal | `MartyFloor4` client 240, 1331, 1560 | They never run | V |
| F4-36 | S3 | About 400 lines of old hunt and grab code cannot be reached | `MartyFloor4` server | None. It misleads the next builder. The dropped torches sit parked below the map and are not a fault | V |
| F4-37 | S3 | Floor 3 opens with "Your arms were black". Nothing on Floor 4 shows black arms | `MartyTalk` L3A1 | A line about a scene nobody saw. The fix belongs on Floor 3 | V |

### Down, rescue and dying
On 22 December Chinmay brought the teammate revive back on Floor 4, replacing the instant death of 4 December. A catch leaves you down for 30 seconds if a teammate still stands. It is in Studio and saved. A script with a stand-in second player tested it. Two real players have not.

| ID | Sev | Finding | Evidence | What the player meets | |
|---|---|---|---|---|---|
| F4-38 | S1 | A downed player holds the lift for the whole crew | `ElevatorPolicy.luau:17` returns RescueRequired | You reach the lift and it will not leave. Nothing says why | V |
| F4-39 | S1 | From the lift, a rescue in the core room is about 340 studs there and back: 28 s of walking and a 4 s hold, against a 30 s timer | Map, `SurvivalConfig` | It works only when a friend is already near. Marty leaves for 7 s after a catch and will not take a rescuer within 8 studs, which helps | I |
| F4-40 | S2 | A second catch of the same player is final. No text says so | `RevivesPerFloor=1` | Surprise death | V rule |
| F4-41 | S2 | A paid or owned revive stands a player up in the core room, with him coming again from an unfixed start point | `SetCheckpoint`, `FinalChase` | Money buys a second unfair chase | V |

### Rooms, light and models
| ID | Sev | Finding | Evidence | What the player meets | |
|---|---|---|---|---|---|
| F4-42 | S1 | Ten of 20 new surfaces do not load in Studio: CastConcrete, BoardPaint, DadoNavy, VinylTile, RaisedFloor, BluePanel, QuarryTile, TanPlaster, HallFloor, DadoBrown. Of 1,238 surface sets, 191 have no colour map and a failed normal map | Load state read in Studio | Flat grey halls, white chairs. The known upload fault, separate from the models | V Studio. Published game not checked |
| F4-43 | S2 | Plant equipment stands in offices: SectionalTank in the Supervisor's Office, UVReactor in Monitoring, Header, ChlorineRack, SampleBench and Analyser in Records | `shots2/superv_b`, `monitor_a`, `records_a` | The rooms lose their meaning. Each model is good and belongs elsewhere | V |
| F4-44 | S1 | The wire box is 84 loose blocks and the upload terminal is the wrong machine | `mach2/`, part counts | The two weakest job machines | V |
| F4-45 | S2 | Light is even over most of the floor. The west corridor's north end is blown out to white, the east corridor's is black | `shots2/wcorr_N`, `ecorr_N` | No light leads anywhere | V |
| F4-46 | S2 | The red phase is one flat red wash, and the cross hall is black | `dark2/` | No depth, no shape to fear | V |
| F4-47 | S2 | Room pipes stop in mid-air with open ends in Monitoring, Supervisor and Store | `shots2/store_a`, `superv_a` | Pipes that go nowhere | V |
| F4-48 | S3 | Five vents of 56 blocks each. The louvre reads as a black rectangle | `shots2/wiring_a` | Block props at eye level | V |
| F4-49 | S3 | Two green wine bottles on the break table, in a game for 13+ | `mach2/M_Keycard_NE.jpg` | Wrong object | V |
| F4-50 | S3 | Overlaps: the inserted card hangs beside the reader and cuts the frame, the wall clock sinks into the annunciator, a stack chair enters a workstation by .29 | `mach2/`, `geom.txt` | Small clipping | V |
| F4-51 | S2 | 22 invisible colliders have nothing visible in them. Two are posts, .9 thick and 6 high, in the core room at (2,-157.7) and (-2,-157.7), six studs inside the door, where the crew runs. The largest is a gantry in Hall A at (-21,-126.1,-69.6), 6.3 by 7.8 by 3.6: every visible part of it is hidden and its two side walls still block. Notice board colliders stand .8 proud | `geom.txt` | You bump into air | V |
| F4-52 | S3 | 17 old machine parts are still drawn inside the new machines (list below) | Transparency read in Edit, 23 Dec | Drawn twice, and may show through at edges | V drawn, I visible |
| F4-53 | S2 | No floor plan, arrow or safety sign on the floor | Text list | The plates are right, and nothing leads between them | V |
| F4-54 | S3 | The handheld torch shows large facets in every frame | Every picture | A fault of all floors, not of this one | V |

### Technical
| ID | Sev | Finding | Evidence | What the player meets | |
|---|---|---|---|---|---|
| F4-55 | S2 | 175 lights, most of them point lights, 52 with shadows | `lights.csv` | The most expensive floor to light. Frame rate not measured | V |
| F4-56 | S2 | Floor 4 has no development checks. Floors 1, 2, 3 and 5 do | `GameServer/Development` | Regressions go unseen | V |
| F4-57 | S2 | The "behind you" scare, the room noises and the whisper start when a job window opens | `F4TaskDread:332`, client `MartyFloor4:1054`, `ControlRoomController` | Take the windows away and these scares stop. The plan moves the trigger | V |
| F4-59 | S2 | The large machines are blurred up close: core drum 16 px per stud, breaker cabinet 23, motor control centres 28, control desk 30, restart desk 34. The bar asks 128, and 256 where hands go. Of 217 textured meshes measured, 170 are under 128 and 71 under 64 | `texel2.csv`, measured 23 Dec | The machine you stand at is the softest thing in view | V |
| F4-58 | S3 | Stale settings: `Work.Breaker=.6`, `ShowRadioSubtitles=true`. The ambient radio list can repeat a line | `Config.Level4`, `Level4Floor:_Step` | None today | V |

### In progress, not new work
Six small fixes were saved in v1866: the Extra Life timing after a catch, no jump at the start of a catch, a free drop spot, the lean into a turn, quieter first chase steps, and the camera scare in Monitoring. The camera scare was seen in Play with the player in the second picture. A live catch, the lean and the steps are not tested. In the one live try Marty stood on his start spot for 45 s while the player was in the lift.

## Floor 4 beside the other floors
Floor 3 and Room 1 of Floor 2 were compared from pictures. Floor 5, the yard and the lift were compared from code and data only.

| Subject | Floor 4 | Others | Which is right |
|---|---|---|---|
| Working a job | A window | Hands on the prop on Floors 5 and 3 | Floors 5 and 3 |
| Prompt words | PULL, RESTART | CLOSE VALVE, OPEN GATE | Verb and thing |
| Objective text | "Do the jobs on your list (2/5)" | "Stop the leak flooding the lift shaft: close the valve" | Reason first, then the act |
| Fonts | Arimo, RobotoMono, one Inconsolata | Arimo on signs | Arimo on print, RobotoMono on computer screens |
| Room plates | Small, Arimo, number and name | Floor 3's are being cut down to this | Floor 4 |
| Walls | Good tile and block in five rooms, flat colour in the rest | Room 1: enamel, gloss, dirt at the joints | Room 1. Repair first, then judge again |
| Light | Even, with one black room | Floor 3: warm pools in the dark | Floor 3's contrast |
| Lamp type | Point lights | Spot lights down from the fitting | Spot lights |
| Room sound | 43 placed emitters that dip before an event | One tone per room on Floor 3 | Floor 4 leads. Not judged by ear |
| Marty's manner | Denies, gives no work | Floor 3: true orders | Floor 3, in his Floor 4 voice |
| Story facts | None reach the player | Tapes and log pages on Floor 3 | Floor 3 |
| Danger | None until the end | Floor 5 a timed charge, Floor 3 hunts | One job here should go wrong and bring him closer |
| Same puzzle twice | Breakers in a shown order | Floor 3's four breakers in order | Floor 4 keeps it. Floor 3's audit has the note |
| Outlines | Up to nine | One at a time | One room at a time |

## Rooms against the quality bar
P pass, F fail, ? not judged. Definitions: `R56_floor4/bar.md`. L1 purpose reads. L2 no block props in reach. L3 pipes run somewhere. L4 large, medium and small layers. L5 warm pools. L8 something moves. M3 textures draw. M7 nothing collides or floats. L6 (sound) is ? everywhere: the sounds are placed and nobody has listened.

| Room | L1 | L2 | L3 | L4 | L5 | L8 | M3 | M7 | Closest reference | Picture | In short |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Vestibule | P | P | P | P | F | ? | F | F | ref_1 | vestibule_back | Good desk. Flat walls |
| Spine north | F | P | P | F | F | ? | F | P | ref_5 | spineN | An empty corridor with papers |
| Hall A | P | P | P | P | F | P | F | F | ref_5 | hallA_E, cross_W | Best small props. Bright, flat walls. Large ghost collider |
| Hall B | P | P | P | P | F | P | F | F | ref_4 | hallB_E | Good clutter, narrow at x 12 |
| West corridor | P | P | P | P | F | ? | F | P | ref_2 | wcorr_N | North end blown out to white |
| East corridor | F | P | P | F | F | ? | F | P | ref_4 | ecorr_N | North end black, nothing to see |
| Control Room | P | F | P | P | F | P | F | F | ref_3 | control_a, control_c | The best new room. Floor and walls flat, desk in the middle of nowhere |
| Supervisor's Office | F | P | F | F | F | P | F | P | ref_2 | superv_a, superv_b | A tank |
| Store Room | P | P | F | P | P | ? | P | P | ref_2 | store_a | Reads well. Pipe ends open |
| Records Office | F | P | P | P | F | ? | P | P | ref_1 | records_a | Gas drums among the files |
| Locker Room | P | P | P | P | P | ? | P | P | ref_7 | locker_a | The nearest to the bar |
| Server Room | P | F | P | P | F | P | F | P | ref_1 | server_a | Racks half blue, half white |
| Wiring Room | P | F | P | P | F | ? | P | P | ref_4 | wiring_a | Strong frames. The box is blocks |
| Monitoring | F | F | F | P | F | P | F | F | ref_3 | monitor_a | White reactor in an office |
| Break Room | P | F | P | P | P | ? | F | P | ref_3 | break_a | Good tile and chairs. Bottles, bare bunk |
| Core Room | P | F | ? | P | ? | ? | F | ? | ref_7 | core_a | Hero drum. Lit room with the new art: see "Not checked" |

Play lines for the whole floor: G1 (a different physical action per job) **fails**, F4-09. G2 (next goal readable from the world) **fails**, F4-10, F4-19, F4-53. G3 (no snags) **fails** on the ghost colliders, F4-51. H1 solo passes to the end of the restart. H2 crew, H3 phone, H4 someone leaves: **not verified** in play.

## Score
| Category | Out of | Score | Why |
|---|---|---|---|
| Gameplay and jobs | 15 | 7 | The breakers are good. Four windows, two jobs that cannot fail, a 28 s wait |
| Content and completeness | 15 | 11 | Playable from lift to lift. Three rooms and five vents without use, no story to find |
| Horror and atmosphere | 15 | 10 | Server door and blackout land. The red walk and the start of the chase do not |
| Environment art | 15 | 8 | Strong new models. Half the surfaces do not draw, plant in offices, even light |
| Characters and animation | 10 | 6 | He runs, leans and grabs. Not seen at real speed, no hands on the machines |
| Audio | 8 | 5 | The richest sound set in the game. Nobody has listened to it for this audit, and the radio is dead |
| UI and onboarding | 7 | 3 | Windows without instructions, "...", nine outlines, phone sizes |
| Technical quality | 8 | 4 | 175 lights, load faults, no checks. Frame rate unknown |
| Co-op and replay | 7 | 3 | Scares vary per run. No job needs two people |
| **Total** | **100** | **57** | |

## White objects (texture fault, not a model fault)
Swivel chairs, desk keyboards, whiteboard, filing cabinets, binder and archive shelves, water cooler, water jugs, wall fans, wall clocks (only the ring draws), kitchen base units, break table, thermos, mugs, bunk bed, pipe risers, backflow valve, end-suction pump, pressure filter, flow meter, actuator, IBC tanks, gas cylinders, lockout board, meter cabinet, drain channel, UV reactor, annunciator, headset, clipboard, tape reels, battery rack, hanging wires B, core clamps, PA horns, the body of the core drum, about half of the server racks. The repair is in the plan, F1.

## The Codex parts (`BW28_*`): needs Codex and owner OK
Seventeen are still drawn, inside the new machines. Nobody may touch them without a yes.

| Machine | Parts | Verdict |
|---|---|---|
| `Interactables.MainControlDesk` | `BW28_MainControlDesk__04`, `__05` | Hide after a look from all sides |
| `Interactables.RadioSet` | `BW28_RadioSet__01`, `__02`, `__03`, `__04`, `__ServiceDetail` | Hide |
| `Interactables.UploadTerminal` | `BW28_UploadTerminal__01`, `__02`, `__05`, `__06`, `__ServiceDetail` | Hide; the machine gets replaced (C4) |
| `Interactables.RebootConsole` | `BW28_RebootConsole__01`, `__02`, `__04`, `__05`, `__ServiceDetail` | Look first: `__01` is a 12.4 by 12 back panel and `__02` the screen frame, which the new desk may still rely on |

## Every model
124 kinds of object. The path starts at `Workspace.BlackwaterAuthoring.Level4.` and names the first copy. Size is in studs. "New" means the model carries the swap mark of 22 December. Parts are counted on the first copy. Sharpness is texture pixels per stud, worked out from the mesh and its map. The bar asks 256 for hero props and 128 for standard ones. Sharpness did not decide a verdict by itself, because most new models are under 128 (F4-59). The Plan column names the item in the action plan. Pictures are in `R56_floor4/`.

| Object | Path | Copies | Size | Age | Parts | px/stud | Closest ref | Verdict | Why | Bar line | Plan | Picture |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `ServerDoorFrame` | `Architecture.WallModules.ServerRoom.ServerDoorFrame` | 2 | 8.0x9.1x1.2 | new | 1 block | 39 | ref_4 | **keep** | riveted red frame, two lamps, plate 4.06 | M4 |  | props2/Inte_ServerDoorFrame.jpg |
| `CeilingDrip (7)` | `CeilingDrips` | 8 |  | old | 14 block | not measured | ref_1 | **keep** | stain disc on the ceiling with a drop; edge a clean ellipse from close, fine from the floor | L8 |  | props2/Ceil_CeilingDrip_EastCorridor.jpg |
| `EmergencyLight` | `Dressing.BreakRoom.EmergencyLight` | 23 | 1.6x2.8x0.6 | new | 1 mesh, 3 block | 110 | ref_4 | **keep** | twin heads on a battery box, conduit to the ceiling | M1 |  | props2/Dres_EmergencyLight.jpg |
| `F4Bottle` | `Dressing.BreakRoom.F4Bottle` | 2 | 0.2x0.8x0.2 | new | 1 mesh | 248 | ref_3 | **replace** | two green wine bottles on a works break table, in a game for 13+. Use a milk bottle and a squash bottle | L1 | F3 | props2/Dres_F4Bottle.jpg |
| `F4BreakTable` | `Dressing.BreakRoom.F4BreakTable` | 1 | 5.0x2.8x3.0 | new | 1 mesh | 48 | ref_3 | **fix (texture)** | plain cream top and legs | M3 | F1 | props2/Dres_F4BreakTable.jpg |
| `F4BunkBed` | `Dressing.BreakRoom.F4BunkBed` | 1 | 6.8x6.2x3.0 | new | 1 mesh | 49 | ref_1 | **fix (texture)** | frame good, no mattress or blanket, plain cream. Add a rolled mattress and a grey blanket | M3 L1 | F1 | props2/Dres_F4BunkBed.jpg |
| `F4Lockers` | `Dressing.BreakRoom.F4Lockers` | 4 | 5.3x7.2x2.1 | new | 1 mesh | 55 | ref_7 | **keep** | four doors, louvres, rust at the feet, handles | M4 |  | props2/Dres_F4Lockers.jpg |
| `F4Lunchbox` | `Dressing.BreakRoom.F4Lunchbox` | 1 | 0.9x0.6x0.6 | new | 1 mesh | 113 | ref_3 | **keep** | worn blue steel, clasp | M4 |  | props2/Dres_F4Lunchbox.jpg |
| `F4PipeRiser` | `Dressing.BreakRoom.F4PipeRiser` | 1 | 3.5x16.0x2.9 | new | 1 mesh | 59 | ref_2 | **fix (texture)** | three risers with clamps, plain cream | M3 | F1 | props2/Dres_F4PipeRiser.jpg |
| `F4StackChair` | `Dressing.BreakRoom.F4StackChair` | 8 | 1.7x3.3x1.8 | new | 1 mesh | 97 | ref_3 | **keep** | red vinyl, chrome legs, rubber feet: matches the reference kitchen | M4 |  | props2/Dres_F4StackChair.jpg |
| `F4Thermos` | `Dressing.BreakRoom.F4Thermos` | 2 | 0.4x1.3x0.5 | new | 1 mesh | 149 | ref_3 | **fix (texture)** | plain cream cylinder | M3 | F1 | props2/Dres_F4Thermos.jpg |
| `F4WaterCooler` | `Dressing.BreakRoom.F4WaterCooler` | 2 | 1.5x5.6x1.9 | new | 1 mesh | 129 | ref_3 | **fix (texture)** | plain white body, grey bottle | M3 | F1 | props2/Dres_F4WaterCooler.jpg |
| `RF_BlenderKitchen` | `Dressing.BreakRoom.RF_BlenderKitchen` | 1 | 11.9x6.5x3.0 | new | 3 mesh | 52 to 96 | ref_3 | **fix (texture)** | wall units and fridge good, base units and sink plain pink-white | M3 | F1 | props2/Dres_RF_BlenderKitchen.jpg |
| `WallTelephone` | `Dressing.BreakRoom.WallTelephone` | 6 | 1.2x2.1x0.7 | new | 1 mesh | 228 | ref_3 | **keep** | dial, cord, enamel: one of the best small props | M2 M4 |  | props2/Dres_WallTelephone.jpg |
| `WasteBin` | `Dressing.BreakRoom.WasteBin` | 5 | 1.4x2.2x1.4 | new | 1 mesh | 111 | ref_1 | **keep** | dented steel, lid; dark corner | M4 |  | props2/Dres_WasteBin.jpg |
| `CableReel` | `Dressing.Circulation.CableReel` | 2 | 3.0x3.8x4.1 | new | 1 mesh | 45 | ref_4 | **fix** | drum seen as a black disc with thin lines: too dark to read, one flat plane towards the player | M4 | F3 | props2/Dres_CableReel.jpg |
| `F4Backflow` | `Dressing.Circulation.F4Backflow` | 1 | 5.9x2.4x1.2 | new | 1 mesh | 66 | ref_2 | **fix (texture)** | good shape (two gate valves, check body, stands), draws plain beige | M3 | F1 | props2/Dres_F4Backflow.jpg |
| `F4CableCoil` | `Dressing.Circulation.F4CableCoil` | 6 | 2.3x0.2x1.2 | new | 1 mesh | 183 | ref_4 | **keep** | loose coil with a tail, on the floor | L4 |  | props2/Dres_F4CableCoil.jpg |
| `F4Toolbox` | `Dressing.Circulation.F4Toolbox` | 5 | 1.9x1.2x1.0 | new | 1 mesh | 97 | ref_2 | **keep** | chipped steel, clasps, handle | M4 |  | props2/Dres_F4Toolbox.jpg |
| `F4WallClock` | `Dressing.Circulation.F4WallClock` | 6 | 1.5x1.5x0.2 | new | 1 mesh | 189 | ref_3 | **fix (texture)** | only a ring: the face, hands and numbers do not draw. After repair set every clock to 3:12 | M3 | F1 | props2/Dres_F4WallClock.jpg |
| `FireExtinguisher` | `Dressing.Circulation.FireExtinguisher` | 11 | 0.7x1.9x0.7 | new | 1 mesh | 157 | ref_6 | **keep** | hose, gauge and bracket in shape, red worn | M4 |  | props2/Dres_FireExtinguisher.jpg |
| `HazardCone` | `Dressing.Circulation.HazardCone` | 4 | 1.4x1.6x1.4 | new | 1 mesh | 150 | ref_5 | **keep** | scuffed, reflective band | M4 |  | props2/Dres_HazardCone.jpg |
| `MaintenanceCart` | `Dressing.Circulation.MaintenanceCart` | 1 | 3.4x4.0x2.0 | new | 1 mesh | 78 | ref_1 | **keep** | steel trolley with tray, boxes, bucket; casters; dark but reads | L1 |  | props2/Dres_MaintenanceCart.jpg |
| `RV2_ArchiveStack` | `Dressing.Circulation.RV2_ArchiveStack` | 7 | 3.2x2.0x2.5 | new | 1 mesh | 92 | ref_2 | **keep** | taped cartons with labels, uneven stack, edge wear, sits flat | L1 M4 |  | props2/Dres_RV2_ArchiveStack.jpg |
| `Stepladder` | `Dressing.Circulation.Stepladder` | 1 | 1.6x6.0x2.7 | new | 1 mesh | 151 | ref_2 | **keep** | real spread, braces, worn wood | M1 |  | props2/Dres_Stepladder.jpg |
| `Workstation` | `Dressing.Circulation.Workstation` | 9 | 6.0x4.4x5.7 | new | 12 mesh | 49 to 988 | ref_3 | **fix (texture)** | desk is the best office piece; its chair and keyboard are plain white | M3 | F1 | props2/Dres_Workstation.jpg |
| `F4Clipboard` | `Dressing.Circulation.Workstation.F4Clipboard` | 5 | 0.8x0.1x1.2 | new | 1 mesh | 110 | ref_3 | **fix (texture)** | plain, same colour as the desk | M3 | F1 | props2/Dres_F4Clipboard.jpg |
| `F4Mug` | `Dressing.Circulation.Workstation.F4Mug` | 13 | 0.4x0.4x0.3 | new | 1 mesh | 238 | ref_3 | **fix (texture)** | shape good, plain | M3 | F1 | props2/Dres_F4Mug.jpg |
| `F4Annunciator` | `Dressing.ControlRoom.F4Annunciator` | 2 | 10.0x16.0x0.8 | new | 1 mesh | 52 | ref_3 | **fix (texture)** | a pale outline of a panel: windows and legends do not draw. Wall clock is sunk into it | M3 M7 | F1 | props2/Dres_F4Annunciator.jpg |
| `F4OperatorConsole` | `Dressing.ControlRoom.F4OperatorConsole` | 1 | 8.2x5.0x3.3 | new | 1 mesh | 45 | ref_3 | **keep** | sloped desk, meters, buttons. Close to Room 1's console | M4 |  | props2/Dres_F4OperatorConsole.jpg |
| `F4TapeDrive` | `Dressing.ControlRoom.F4TapeDrive` | 4 | 3.2x7.2x2.5 | new | 1 mesh | 62 | ref_3 | **keep** | two reel machines, heads, lamps: best period props on the floor | M4 |  | props2/Dres_F4TapeDrive.jpg |
| `F4UPSCabinet` | `Dressing.ControlRoom.F4UPSCabinet2` | 6 | 3.6x6.8x2.8 | new | 1 mesh | 64 | ref_4 | **keep** | orange cabinet, two meters, knob | M4 |  | props2/Dres_F4UPSCabinet.jpg |
| `F4Headset` | `Dressing.ControlRoom.Workstation.F4Headset` | 5 | 0.7x0.2x0.8 | new | 1 mesh | 194 | ref_3 | **fix (texture)** | good shape, plain | M3 | F1 | props2/Dres_F4Headset.jpg |
| `BW5_CoreClampR` | `Dressing.CoreRoom.CoreSurrounds.BW5_CoreClampR` | 1 | 17.6x5.5x17.6 | new | 1 mesh | 32 | ref_7 | **fix (texture)** | white arms from the roof to the core | M3 | F1 | props2/Dres_BW5_CoreClampR.jpg |
| `BW5_CoreCoolingR` | `Dressing.CoreRoom.CoreSurrounds.BW5_CoreCoolingR` | 1 | 5.7x5.9x3.5 | new | 1 mesh | 76 | ref_7 | **keep** | elbows, red and blue valves, flanges | M2 M4 |  | props2/Dres_BW5_CoreCoolingR.jpg |
| `BW5_CoreFeedsR` | `Dressing.CoreRoom.CoreSurrounds.BW5_CoreFeedsR` | 1 | 8.8x1.4x8.9 | new | 1 mesh | 32 | ref_7 | **not judged** | too dark |  |  | none usable |
| `BW5_CorePlatformR` | `Dressing.CoreRoom.CoreSurrounds.BW5_CorePlatformR` | 1 | 14.2x11.5x5.9 | new | 1 mesh | 32 | ref_7 | **keep** | grated platform, brackets, yellow rail | M2 M4 |  | props2/Dres_BW5_CorePlatformR.jpg |
| `BW5_CoreTrenchR` | `Dressing.CoreRoom.CoreSurrounds.BW5_CoreTrenchR` | 1 | 2.4x0.2x8.3 | new | 1 mesh | 53 | ref_7 | **not judged** | too dark |  |  | none usable |
| `BW5_PAHornR` | `Dressing.CoreRoom.CoreSurrounds.BW5_PAHornR` | 1 | 1.2x1.3x1.4 | new | 1 mesh | 67 | ref_3 | **fix (texture)** | horn shape good, black | M3 | F1 | props2/Dres_BW5_PAHornR.jpg |
| `BW5_RebootButtonBaseR` | `Dressing.CoreRoom.CoreSurrounds.BW5_RebootButtonBaseR` | 1 | 2.7x0.8x2.7 | new | 1 mesh | 88 | ref_6 | **not judged** | too dark |  |  | none usable |
| `BW5_RebootCapR` | `Dressing.CoreRoom.CoreSurrounds.BW5_RebootCapR` | 1 | 2.3x0.4x2.3 | new | 1 mesh | 99 | ref_6 | **not judged** | too dark |  |  | none usable |
| `BW5_RebootDeskR` | `Dressing.CoreRoom.CoreSurrounds.BW5_RebootDeskR` | 1 | 13.2x12.1x4.1 | new | 1 mesh | 34 | ref_3 | **fix** | a post stands in the middle of the OFFLINE screen from the way in; body plain grey. Judge again when lit | G2 M3 | F1, F5 | props2/Dres_BW5_RebootDeskR.jpg |
| `F4Actuator` | `Dressing.CoreRoom.F4Actuator` | 1 | 2.4x8.4x1.9 | new | 1 mesh | 58 | ref_2 | **fix (texture)** | handwheel on a stand, plain grey, joined to nothing | M3 L3 | F1 | props2/Dres_F4Actuator.jpg |
| `F4AirReceiver` | `Dressing.CoreRoom.F4AirReceiver` | 1 | 4.6x16.0x3.0 | new | 1 mesh | 88 | ref_2 | **keep** | blue vessel, gauge, pipe up | M4 |  | props2/Dres_F4AirReceiver.jpg |
| `F4FilterUnit` | `Dressing.CoreRoom.F4FilterUnit` | 2 | 8.6x16.0x3.2 | new | 1 mesh | 49 | ref_2 | **not judged** | too dark |  |  | none usable |
| `F4FlowMeter` | `Dressing.CoreRoom.F4FlowMeter` | 1 | 1.0x2.8x3.3 | new | 1 mesh | 86 | ref_2 | **fix (texture)** | elbows and meter head, plain grey | M3 | F1 | props2/Dres_F4FlowMeter.jpg |
| `F4Hoist` | `Dressing.CoreRoom.F4Hoist` | 1 | 20.0x8.0x1.3 | new | 1 mesh | 47 | ref_2 | **keep** | runway beam and trolley | M1 |  | props2/Dres_F4Hoist.jpg |
| `F4MCC` | `Dressing.CoreRoom.F4MCC` | 2 | 10.2x16.0x2.5 | new | 1 mesh | 28 | ref_4 | **keep** | cream cubicles, two bus ducts up to the ceiling | L3 |  | props2/Dres_F4MCC.jpg |
| `F4PressureFilter` | `Dressing.CoreRoom.F4PressureFilter` | 2 | 6.9x16.0x6.6 | new | 1 mesh | 41 | ref_2 | **fix (texture)** | vessel, legs, dome, plain grey | M3 | F1 | props2/Dres_F4PressureFilter.jpg |
| `F4VerticalPump` | `Dressing.CoreRoom.F4VerticalPump` | 2 | 10.4x16.0x4.8 | new | 1 mesh | 40 | ref_2 | **not judged** | black |  |  | none usable |
| `FloorMarks` | `Dressing.CoreRoom.FloorMarks` | 1 | 17.6x0.1x17.6 | old | 32 block | not measured | ref_5 | **keep** | black and yellow ring round the core | M4 |  | props2/Dres_FloorMarks.jpg |
| `MainCore` | `Dressing.CoreRoom.MainCore` | 1 | 19.0x14.0x14.0 | new | 1 mesh, 5 block | 16 | ref_7 | **fix (texture)** | the hero of the floor: staves, bolted foot, cage ladder, clamps. Its body draws flat light grey | M3 | F1 | props2/Dres_MainCore.jpg |
| `CrateStack` | `Dressing.CorridorServices.CrateStack` | 1 | 2.8x3.7x2.4 | new | 1 mesh | 61 | ref_2 | **keep** | braced timber crates | M4 |  | props2/Dres_CrateStack.jpg |
| `DrainChannel` | `Dressing.CorridorServices.DrainChannel` | 1 | 1.2x0.1x9.0 | new | 1 mesh | 95 | ref_2 | **fix (texture)** | a thin pale strip, no grate slots seen | M3 | F1 | props2/Dres_DrainChannel.jpg |
| `F4CableDrum` | `Dressing.CorridorServices.F4CableDrum` | 1 | 6.7x5.0x2.6 | new | 1 mesh | 30 | ref_4 | **keep** | planked drum, cable end on the floor | M4 |  | props2/Dres_F4CableDrum.jpg |
| `F4Compressor` | `Dressing.CorridorServices.F4Compressor` | 1 | 5.0x4.0x1.9 | new | 1 mesh | 91 | ref_2 | **keep** | tank, motor, hose; feet on the floor | M4 |  | props2/Dres_F4Compressor.jpg |
| `F4IBC` | `Dressing.CorridorServices.F4IBC` | 2 | 3.2x4.1x2.8 | new | 1 mesh | 58 | ref_2 | **fix (texture)** | caged tanks in shape, plain beige; two in a corridor | M3 | F1 | props2/Dres_F4IBC.jpg |
| `F4Lockout` | `Dressing.CorridorServices.F4Lockout` | 1 | 3.0x2.4x0.3 | new | 1 mesh | 171 | ref_6 | **fix (texture)** | board, padlocks and tags in shape, no colour at all | M3 | F1 | props2/Dres_F4Lockout.jpg |
| `GasCylinders` | `Dressing.CorridorServices.GasCylinders` | 1 | 3.3x3.9x0.9 | new | 1 mesh | 137 | ref_2 | **fix (texture)** | three cylinders in a cage, plain grey. Colour the shoulders (oxygen black and white, nitrogen black and grey) | M3 | F1 | props2/Dres_GasCylinders.jpg |
| `InspectionBoard` | `Dressing.CorridorServices.InspectionBoard` | 3 | 3.7x2.8x0.3 | new | 3 mesh | 139 to 523 | ref_1 | **not judged** | a shelf stood in the way |  |  | none usable |
| `IsolatorSwitch` | `Dressing.CorridorServices.IsolatorSwitch` | 1 | 2.0x11.6x0.8 | new | 4 mesh, 3 block | 261 to 766 | ref_6 | **keep** | small green switch on a conduit drop, handle | L3 |  | props2/Dres_IsolatorSwitch.jpg |
| `MeterCabinet` | `Dressing.CorridorServices.MeterCabinet` | 1 | 2.3x11.2x0.9 | new | 3 mesh | 31 to 87 | ref_6 | **fix (texture)** | outline only, the wall colour shows through: no face or dials drawn | M3 | F1 | props2/Dres_MeterCabinet.jpg |
| `RepairBarrier` | `Dressing.CorridorServices.RepairBarrier` | 1 | 4.0x3.3x1.9 | new | 1 mesh | 74 | ref_5 | **keep** | KEEP OUT board, two cones | L1 |  | props2/Dres_RepairBarrier.jpg |
| `LiveWire` | `Dressing.LiveWires.LiveWire` | 8 | 1.2x6.2x1.8 | new | 1 mesh | 90 to 98 | ref_4 | **keep** | hanging pair from a ceiling box | L4 |  | props2/Dres_LiveWire.jpg |
| `F4Cans` | `Dressing.LockerRoom.F4Cans` | 1 | 2.0x2.1x1.1 | new | 1 mesh | 97 | ref_2 | **keep** | stacked tins with striped labels | L4 |  | props2/Dres_F4Cans.jpg |
| `F4Cot` | `Dressing.LockerRoom.F4Cot` | 1 | 6.2x1.9x2.0 | new | 1 mesh | 55 | ref_7 | **keep** | canvas camp bed (seen in locker_a) | L1 |  | props2/Dres_F4Cot.jpg |
| `F4Lantern` | `Dressing.LockerRoom.F4Lantern` | 1 | 0.7x1.4x0.6 | new | 2 mesh | 208 | ref_4 | **keep** | red camp lantern, lit: a good warm spot | L5 |  | props2/Dres_F4Lantern.jpg |
| `F4WaterJugs` | `Dressing.LockerRoom.F4WaterJugs` | 1 | 2.4x1.9x2.2 | new | 1 mesh | 90 | ref_2 | **fix (texture)** | good shape, plain cream | M3 | F1 | props2/Dres_F4WaterJugs.jpg |
| `F4DiskCabinet` | `Dressing.MonitoringRoom.F4DiskCabinet2` | 6 | 3.1x4.3x3.2 | new | 1 mesh | 70 | ref_1 | **fix** | a dark plain box with a dome on top: nobody can say what it is | M1 L1 | F3 | props2/Dres_F4DiskCabinet.jpg |
| `F4HoseReel` | `Dressing.MonitoringRoom.F4HoseReel` | 1 | 3.1x13.1x1.0 | new | 1 mesh | 57 | ref_7 | **keep** | red drum, pipe from the ceiling | L3 |  | props2/Dres_F4HoseReel.jpg |
| `F4UVReactor` | `Dressing.MonitoringRoom.F4UVReactor` | 1 | 8.4x16.2x3.7 | new | 1 mesh | 49 | ref_1 | **move** | good shape, plain white, wrong room: water treatment vessel in the Monitoring office. Repair its texture too | L1 M3 | E1 | props2/Dres_F4UVReactor.jpg |
| `F4DeskFan` | `Dressing.MonitoringRoom.Workstation.F4DeskFan2` | 9 | 1.0x1.3x0.6 | new | 2 mesh | 49 to 988 | ref_3 | **keep** | blue cast base, cage, blades. Its TURN OFF prompt sits 1 stud from the radio job and steals the key | M2 G2 |  | props2/Dres_F4DeskFan.jpg |
| `F4TapeReels` | `Dressing.MonitoringRoom.Workstation.F4TapeReels` | 2 | 0.8x0.4x0.8 | new | 1 mesh | 196 | ref_3 | **fix (texture)** | plain grey discs | M3 | F1 | props2/Dres_F4TapeReels.jpg |
| `F4Analyser` | `Dressing.RecordsOffice.F4Analyser` | 1 | 4.4x16.0x0.7 | new | 1 mesh | 63 | ref_3 | **move** | lab instrument in the Records Office; close view black | L1 | E1 | props2/Dres_F4Analyser.jpg |
| `F4ChlorineRack` | `Dressing.RecordsOffice.F4ChlorineRack` | 1 | 9.0x16.0x4.7 | new | 1 mesh | 42 | ref_2 | **move** | good model, gas drums in the Records Office | L1 | E1 | props2/Dres_F4ChlorineRack.jpg |
| `F4GaugeBoard` | `Dressing.RecordsOffice.F4GaugeBoard` | 1 | 5.4x3.8x0.4 | new | 1 mesh | 40 | ref_3 | **keep** | three dials on an enamel board with brass pipes | M4 |  | props2/Dres_F4GaugeBoard.jpg |
| `F4Header` | `Dressing.RecordsOffice.F4Header` | 1 | 20.7x16.0x3.1 | new | 1 mesh | 37 | ref_2 | **move** | good model, plant header with three risers in the Records Office | L1 | E1 | props2/Dres_F4Header.jpg |
| `F4SampleBench` | `Dressing.RecordsOffice.F4SampleBench` | 1 | 6.2x5.1x2.1 | new | 1 mesh | 59 | ref_1 | **move** | enamel bench (records_a): lab furniture in the Records Office | L1 | E1 | props2/Dres_F4SampleBench.jpg |
| `F4AirHandler` | `Dressing.ServerRoom.F4AirHandler` | 2 | 5.8x16.0x3.2 | new | 1 mesh | 32 | ref_4 | **keep** | louvred units, controls, ducts up | L3 |  | props2/Dres_F4AirHandler.jpg |
| `F4BatteryRack` | `Dressing.ServerRoom.F4BatteryRack` | 1 | 6.5x16.0x1.1 | new | 1 mesh | 46 | ref_4 | **fix (texture)** | thin outline, colour of the wall | M3 | F1 | props2/Dres_F4BatteryRack.jpg |
| `F4ServerRack` | `Dressing.ServerRoom.F4ServerRack` | 20 | 3.1x10.2x4.2 | new | 1 mesh | 39 to 44 | ref_4 | **fix (texture)** | fronts and backs mixed: some blue painted, some plain white. End panels bare | M3 | F1 | props2/Dres_F4ServerRack.jpg |
| `F4CableTray` | `Dressing.ServerRoom.RackTrays.F4CableTray` | 8 | 16.1x7.1x2.4 | new | 1 mesh | 34 | ref_4 | **keep** | painted, rust runs (service runs not swapped) | M4 |  | props2/Dres_F4CableTray.jpg |
| `Crate_plastic` | `Dressing.StoreRoom.Crate_plastic` | 1 | 2.4x1.3x1.6 | new | 1 mesh | 53 | ref_2 | **keep** | worn blue bin of parts | M4 |  | props2/Dres_Crate_plastic.jpg |
| `F4ChemDosing` | `Dressing.StoreRoom.F4ChemDosing` | 1 | 6.4x5.4x4.2 | new | 1 mesh | 54 | ref_2 | **keep** | two strapped tanks in a bund, pump heads; right for a store | M4 |  | props2/Dres_F4ChemDosing.jpg |
| `F4EndSuctionPump` | `Dressing.StoreRoom.F4EndSuctionPump` | 1 | 4.8x5.2x5.1 | new | 1 mesh | 69 | ref_2 | **fix (texture)** | good casting shape, plain white; stands in a store room beside the sink, joined to nothing | M3 L3 | F1 | props2/Dres_F4EndSuctionPump.jpg |
| `F4Eyewash` | `Dressing.StoreRoom.F4Eyewash` | 1 | 1.8x16.0x2.8 | new | 1 mesh | 133 | ref_7 | **not judged** | view blocked |  |  | none usable |
| `RV2_SackPallet` | `Dressing.StoreRoom.RV2_SackPallet` | 3 | 4.7x2.5x4.5 | new | 1 mesh | 77 | ref_2 | **keep** | strapped sheet over a pallet | L1 |  | props2/Dres_RV2_SackPallet.jpg |
| `F4BinderShelf` | `Dressing.SupervisorOffice.F4BinderShelf2` | 4 | 5.0x6.5x1.2 | new | 1 mesh | 40 | ref_2 | **fix (texture)** | books and shelf plain white | M3 | F1 | props2/Dres_F4BinderShelf.jpg |
| `F4ChartCabinet` | `Dressing.SupervisorOffice.F4ChartCabinet` | 1 | 3.3x16.0x2.0 | new | 1 mesh | 74 | ref_1 | **keep** | chart recorder with paper: right for this floor and a place for story | L1 |  | props2/Dres_F4ChartCabinet.jpg |
| `F4SectionalTank` | `Dressing.SupervisorOffice.F4SectionalTank` | 1 | 9.4x16.2x8.8 | new | 1 mesh | 19 | ref_2 | **move** | good model (rooms picture superv_a), wrong room: a plant tank fills the Supervisor's Office | L1 | E1 | props2/Dres_F4SectionalTank.jpg |
| `F4WallFan` | `Dressing.SupervisorOffice.F4WallFan` | 4 | 1.6x1.6x1.2 | new | 1 mesh | 78 | ref_3 | **fix (texture)** | cage and blades good, plain pink-white | M3 | F1 | props2/Dres_F4WallFan.jpg |
| `FilingCabinet` | `Dressing.SupervisorOffice.FilingCabinet` | 9 | 1.6x4.4x2.3 | new | 1 mesh | 102 | ref_1 | **fix (texture)** | four drawers, plain white | M3 | F1 | props2/Dres_FilingCabinet.jpg |
| `VentGrate` | `Dressing.SupervisorOffice.VentGrate` | 9 | 2.4x3.4x0.3 | new | 1 mesh | 82 | ref_4 | **keep** | louvres, bent slat | M2 |  | props2/Dres_VentGrate.jpg |
| `WorkOrderShelf` | `Dressing.SupervisorOffice.WorkOrderShelf` | 3 | 3.4x2.6x1.0 | new | 1 mesh | 94 | ref_2 | **keep** | binders, two clipboards on hooks | L1 |  | props2/Dres_WorkOrderShelf.jpg |
| `F4PenCup` | `Dressing.SupervisorOffice.Workstation.F4PenCup` | 8 | 0.2x0.7x0.2 | new | 1 mesh | 173 | ref_3 | **keep** | small, right | L4 |  | props2/Dres_F4PenCup.jpg |
| `F4FuelTank` | `Dressing.WiringRoom.F4FuelTank` | 1 | 9.1x16.0x3.4 | new | 1 mesh | 75 | ref_2 | **keep** | rust tank on a frame, vent pipe | M4 |  | props2/Dres_F4FuelTank.jpg |
| `F4Generator` | `Dressing.WiringRoom.F4Generator` | 1 | 8.5x16.0x2.7 | new | 1 mesh | 56 | ref_2 | **keep** | yellow set on skids | M4 |  | props2/Dres_F4Generator.jpg |
| `F4TerminalFrame` | `Dressing.WiringRoom.F4TerminalFrame` | 4 | 7.1x16.0x1.6 | new | 1 mesh | 42 | ref_4 | **keep** | rows of terminals with wire bundles up: strong | M4 |  | props2/Dres_F4TerminalFrame.jpg |
| `BW5_HangingWiresA` | `Dressing_Nov26.BW5_HangingWiresA` | 10 | 0.9x5.6x0.9 | new | 1 mesh | 90 | ref_4 | **not judged** | - |  |  | none usable |
| `BW5_HangingWiresB` | `Dressing_Nov26.BW5_HangingWiresB` | 7 | 0.9x4.9x0.9 | new | 1 mesh | 98 | ref_4 | **fix (texture)** | plain pale | M3 | F1 | props2/Dres_BW5_HangingWiresB.jpg |
| `BW5_LooseSheet` | `Dressing_Nov26.BW5_LooseSheet` | 7 | 0.9x0.1x1.1 | new | 1 mesh | 141 | ref_5 | **keep** | single form on the floor | L4 |  | props2/Dres_BW5_LooseSheet.jpg |
| `BreakerBank` | `Interactables.BreakerBank` | 1 | 13.1x16.0x4.0 | new | 6 mesh, 1 block | 23 to 90 | ref_3 | **fix** | best machine on the floor; the five order lamps are flat toy colours, the prompt says only PULL | M3 G2 | A8, F5 | props2/Inte_BreakerBank.jpg |
| `CardReader` | `Interactables.CardReader` | 1 | 1.4x1.4x2.0 | new | 1 mesh, 2 block | 121 | ref_6 | **fix** | good body and keypad; the inserted card hangs in the air beside it and cuts into the red door frame | M7 | F3 | props2/Inte_CardReader.jpg |
| `Keycard` | `Interactables.Keycard` | 1 | 0.5x0.9x0.1 | old | 1 mesh | not measured | ref_6 | **not judged** | in the reader by the time of the pictures |  |  | none usable |
| `MainControlDesk` | `Interactables.MainControlDesk` | 1 | 12.5x6.1x3.6 | new | 10 mesh, 3 block | 30 to 229 | ref_3 | **fix** | good shape and gauges; body plain grey from behind the gauges; prompt works through its back | M3 G2 | C1, F5 | props2/Inte_MainControlDesk.jpg |
| `RadioSet` | `Interactables.RadioSet` | 1 | 4.7x4.7x2.6 | new | 6 mesh, 1 block | 99 | ref_3 | **fix** | good shape; two-line frequency strip touches its edge; two outlines (radio and stand) | G2 | C2, F3 | props2/Inte_RadioSet.jpg |
| `BreakRoomRadio` | `Interactables.Radios.BreakRoomRadio` | 1 | 1.8x2.6x0.8 | new | 1 mesh, 1 block | 99 | ref_3 | **keep** | same model, seen from behind | M4 |  | props2/Inte_BreakRoomRadio.jpg |
| `ControlPA` | `Interactables.Radios.ControlPA` | 1 | 5.2x1.3x4.4 | new | 1 mesh | 107 | ref_3 | **keep** | hanging horns and cable | M2 |  | props2/Inte_ControlPA.jpg |
| `GuardDeskRadio` | `Interactables.Radios.GuardDeskRadio` | 1 | 1.8x2.7x0.8 | new | 1 mesh, 1 block | 99 | ref_3 | **keep** | brown set, two knobs, grille | M4 |  | props2/Inte_GuardDeskRadio.jpg |
| `SupervisorRadio` | `Interactables.Radios.SupervisorRadio` | 1 | 1.8x2.6x0.8 | new | 1 mesh, 1 block | 99 | ref_3 | **not judged** | same model as GuardDeskRadio |  |  | none usable |
| `WiringRadio` | `Interactables.Radios.WiringRadio` | 1 | 1.8x2.6x0.8 | new | 1 mesh, 1 block | 99 | ref_3 | **keep** | same model as GuardDeskRadio | M4 |  | props2/Inte_WiringRadio.jpg |
| `RebootConsole` | `Interactables.RebootConsole` | 1 | 12.4x12.0x4.9 | old | 5 mesh, 1 block | not measured | ref_3 | **fix** | small desk with two round caps under a big OFFLINE screen, plain grey, post in front, room black | M3 L5 | A7, F1 | props2/Inte_RebootConsole.jpg |
| `ServerDoor` | `Interactables.ServerDoor` | 1 | 0.8x9.0x8.0 | new | 1 mesh, 2 block | 41 | ref_4 | **not judged** | open and inside the wall in every picture |  |  | none usable |
| `UploadTerminal` | `Interactables.UploadTerminal` | 1 | 4.1x6.4x3.7 | new | 7 mesh, 1 block | 58 to 59 | ref_3 | **replace** | flat LCD monitor on a 1970s cabinet, overhangs the desk at the back; text tells phone players to press E | M1 G2 | C4 | props2/Inte_UploadTerminal.jpg |
| `WirePanel` | `Interactables.WirePanel` | 1 | 6.4x13.5x6.3 | new | 1 mesh, 84 block | 44 | ref_4 | **replace** | 84 blocks; the four wires do not match the colours in its window (box: pink, amber, navy, red; window: red, blue, amber, white) | L2 G2 | C3 | props2/Inte_WirePanel.jpg |
| `BulkheadRed` | `LightingGroups.AccentLights.BulkheadRed` | 4 | 1.6x1.2x0.5 | new | 1 mesh, 1 block | 150 | ref_4 | **fix** | flat glowing red disc with a black cross: neon, no lens depth | M2 | F3 | props2/Ligh_BulkheadRed.jpg |
| `WorkPendant` | `LightingGroups.MixedFixtures.WorkPendant` | 3 | 2.1x6.2x2.1 | new | 1 mesh, 1 block | 94 | ref_4 | **keep** | enamel shade on a rod | M2 |  | props2/Ligh_WorkPendant.jpg |
| `CagedFluorescent` | `LightingGroups.ServerRoom.CagedFluorescent` | 58 | 5.8x0.9x1.4 | new | 1 mesh, 1 block | 134 | ref_4 | **keep** | tube in a cage (WorkPendant picture, halls) | M2 |  | props2/Ligh_CagedFluorescent.jpg |
| `WHITE WALLS AND FLOORS (10 of 20 surfaces)` | `MaterialService, BW4N_ variants` |  |  | new | surface | not measured | ref_5 | **fix (texture)** | halls, control, monitoring, supervisor, vestibule, server floor: colour map not drawn | L4 M3 | F1 | shots2/hallA_E.jpg |
| `BW5_RoomPipe` | `RoomPipework.StoreRoom.BW5_RoomPipe16` | 51 | 16.0x0.5x0.5 | new | 1 mesh | 61 to 156 | ref_2 | **fix** | pipes in the rooms end in the air with an open ring (Monitoring, Supervisor, Store): carry each into a wall sleeve or a blank flange | L3 | E4 | props2/Room_BW5_RoomPipe.jpg |
| `BW5_RoomPipeHangerS` | `RoomPipework.StoreRoom.BW5_RoomPipeHangerS` | 24 | 0.4x3.1x0.6 | new | 1 mesh | 116 | ref_2 | **fix** | same open end over the Store Room | L3 | E4 | props2/Room_BW5_RoomPipeHangerS.jpg |
| `Services runs (HallA, HallB, SpineN, SpineS, WestC, EastC, Server, Wiring, Ctrl)` | `Services` |  |  | new | mesh runs | not measured | ref_5 | **keep** | painted duct with rust, trays, red pipes on hangers; run the whole hall | L3 M4 |  | none |
| `VentRoute (5)` | `Ventilation.VentRoute3_MonitoringToEastCorridor` | 5 | 4.0x4.4x17.3 | old | 56 block | not measured | ref_4 | **fix** | louvre reads as a flat black rectangle with no frame, 56 block parts each; prompt OPEN VENT works | M2 L2 | F3 | props2/Vent_VentRoute1_ServerRoomToWestCorridor.jpg |
| `RoomPlate (10)` | `Wayfinding_R48.RoomPlate_WIRINGROOM` | 11 | 4.6x1.3x0.1 | old | 1 block | not measured | ref_6 | **keep** | small, Arimo, number and name: the right sign style | X6 |  | shots2/ecorr_S.jpg |

## Not checked
Nobody should read this audit as proof of any of these.

| Subject | What is missing | What settles it |
|---|---|---|
| The final chase at real speed | Nobody has run it with keys. Distances and speeds come from code, and the outcome is arithmetic | Plan A1, 20 runs |
| Marty in the last live try | He stood on his start spot for 45 s while the player was in the lift. Cause unknown | The live catch test of the six v1866 fixes |
| The core room, lit, with the new models | The new pictures of this room show it before the core returns | Three pictures after a restart |
| Running through Hall B | The width comes from a collision sweep, not from a run | A run with collision drawn |
| Two real players | Revive, the lift held by a downed player, a rescue, someone leaving in the middle. A scripted stand-in tested the revive | Two people |
| A phone or a gamepad | Sizes come from the window data, not from a device | One phone, one pad |
| Frame rate | Not measured on this floor on any device | A frame rate session, then a phone |
| Sound | Placement and settings were read. Nobody listened | Plan F6 |
| The scare variants added on 22 December | Read in code. Only the server door, the blackout and the camera scare were seen live | Ten first visits |
| 12 objects without a usable picture | `F4Eyewash`, `InspectionBoard`, `F4VerticalPump`, `F4FilterUnit`, `BW5_CoreTrenchR`, `BW5_RebootButtonBaseR`, `BW5_CoreFeedsR`, `BW5_RebootCapR`, `SupervisorRadio`, `BW5_HangingWiresA`, `Keycard`, `ServerDoor` | One picture each after F1. One that is only acceptable goes on the replacement list |
| The 34 kinds with missing textures | Their shape was judged. Their surface could not be | A second look after F1 |
| Whether the 17 old `BW28_*` parts show | They are drawn. Nobody has looked from every side | Plan F4 |
| Published game | The missing surfaces were seen in Studio only | One look at a published build |
| Floor 5, the yard and the lift beside this floor | Compared from code and data, not from pictures | Pictures of those places |
