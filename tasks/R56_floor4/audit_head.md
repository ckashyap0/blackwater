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

