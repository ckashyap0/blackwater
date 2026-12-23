# Floor 4 evidence pack (R56, 2026-12-22)

You are judging one floor of a horror game from this pack and its pictures. The pack holds facts only. Everything in it was read from the running code and the place on 22 December 2026, unless a line says otherwise. Most models, wall surfaces, scares and room sounds on this floor were replaced that same evening. This pack describes the floor after that change.

## The game
BlackWater is a Roblox co-op horror game for 1 to 4 players, ages 13 and up. New hires ride a lift down through a failing water treatment works, from Floor 5 to Floor 1. Marty is their shift supervisor. He is friendly at first and slowly turns out to be the threat. The tone is grounded, dim and quietly wrong.

Before this floor a player has seen the surface yard, where Marty greets them, and Floor 5, where they close a leaking valve, fit a fuse, switch on three breakers, charge the lift brakes and open a gate. On the ride down from Floor 5 there is a scare inside the lift. Floor 4 is the Main Control Room. After it comes Floor 3, a chemical plant.

The player is first person, walks at 12 studs a second and sprints at 18 for about 5 seconds. A person is about 5 studs tall. Marty is 7.5 studs tall.

## Map (from above, north is up, the lift is at the north end)
```
                      LIFT (0,-8)
                        |  Marty stands here, on arrival
                     vestibule
                        |  invisible wall until his talk ends
 SERVER ROOM --door-- HALL A -------+------- HALL A ---- MONITORING
 (upload job, far     |   SUPERVISOR | RECORDS    |      (radio job)
  west end)        W corridor        |         E corridor
                      |   +----- CONTROL ROOM ----+      |
                      |   | dial desk, breakers   |      |
                      |   +-----------------------+      |
                      |   STORE     |     LOCKER         |
 WIRING ROOM ------ HALL B ---------+------- HALL B ---- BREAK ROOM
 (wires job)                         |                   (one keycard spot)
                                  spine south
                                     |
                                  CORE ROOM (restart button, far end)
```
Room plates over the doors: 4.01 CONTROL ROOM (both doors), 4.02 SUPERVISOR'S OFFICE, 4.03 RECORDS OFFICE, 4.04 STORE ROOM, 4.05 LOCKER ROOM, 4.06 SERVER ROOM, 4.07 WIRING ROOM, 4.08 MONITORING, 4.09 BREAK ROOM, 4.10 CORE ROOM. The text on the floor holds no arrows, no floor plan and no safety signs. Five crawlable vents: four link a side room to a corridor, one links the Server Room to the Wiring Room.

## Step log, solo player who follows the objective bar
Walking times come from the game's pathfinder at walking speed. Times marked ~ are estimated from the map. Measured results are in the playtest table at the end.

| Step | Objective bar says | What the player does | Walk | Doing |
|---|---|---|---|---|
| 1 | Talk to Marty | Walk 24 studs out of the lift, press E, read five lines | 2 s | the talk |
| 2 | Find the keycard (check the Break Room), or Monitoring Room, or Records Office | The bar names the room the card is in this run, and the card is outlined. Hold E 0.6 s | ~8 to 17 s | 0.6 s |
| 3 | Put the keycard in the Server Room door | Walk to the reader, press E. The door slides open in 1.9 s. Marty's head drops into the doorway from above | 12 to 20 s | short |
| 4 | Do the jobs on your list (0/5) | A list of five jobs opens at the side. All five are open and outlined at once. Any order | ~62 s for all five | ~40 s for all five |
| 5 | Restart the system: press the red button in the Core Room | When the fifth job is done the power dies: the lights go out in a wave, then red emergency lamps come on | ~12 to 25 s | hold E 1.2 s |
| 6 | Stay in the core room while it restarts (0%) | Stand anywhere in the room for 28 s. Nothing to operate | none | 28 s |
| 7 | ... | An 8 second camera cut of the core coming on. 1.6 s later Marty runs at the crew from a corner of the core room. Run to the lift | ~14 s walking, ~10 s sprinting | the chase |
| 8 | Get in the lift and go down | He stops at the lift line, bangs on the shut doors, then vanishes | none | none |

## The jobs
| Job | Where | What the player's hands do | How they learn it | How it can fail |
|---|---|---|---|---|
| Upload the security logs | Server Room, far west end | Hold E to open a green text terminal. Click `[ ENTER ] UPLOAD` once. Watch text for about 8 s. One file stalls: `VOSS_M.rec ERR 0x2F file not found - retrying` | The button | Cannot fail |
| Fix the wiring | Wiring Room | Hold E to open a window. Drag or tap four coloured wires to the same colour | Colours, no words | A wrong pair does not join |
| Flip the breakers in order | Control Room, a wall cabinet | Hold E 0.8 s on each of five coloured levers (prompt: PULL) | A screen above the cabinet: MAIN BREAKERS - FLIP IN THIS ORDER, five colour blocks | A wrong lever resets all five: "Wrong order! The breakers tripped. Check the screen and start again." |
| Line up the pump dials | Control Room, main desk | Hold E to open a window with three bars. Press + or - until each bar locks itself in the lit band | The lit bands, no words | Cannot fail |
| Tune the radio | Monitoring | Hold E to open a window. Hold one button (HOLD) for 3.2 s. The set tunes itself | The button | Letting go slides it back |

Each window closes with JOB COMPLETE / Logged to the control room. One player can use a job at a time. If the player walks 20 studs away, the job is released.

World effects after a job: the desk lamps light after the dials, and the wires in the box are plugged in after the wiring. No radio line plays after the radio is tuned.

## Every line of text a player can meet on the floor
- Marty, on arrival: "Hey. Is everything alright?" / you: "No! You weren't normal back there!" / "..." / you: "Was that you??" / "I think you're seeing things. Don't worry about it." If you talk again: "Lift's right there. Go on."
- Objective bar: the lines in the step log.
- Restart bar, at the bottom of the screen in step 6: CORE RESTART, a percentage, "Stay close to the core" or "Get back to the core - it stops without you".
- If somebody presses RESTART while a teammate is outside: "Everyone has to be in the core room first (1/2)".
- Wrong answer in a window: "That's not quite right. Try again."
- Server Room terminal, in the world: SECNET v4.2 / logs waiting: 9 / node4:~$ press E. Its window: "BWWA SECNET v4.2 (c) 1987 Blackwater Water Authority", last login Tue 03:12, and a file list with cam03_0312.mp4, VOSS_M.rec and mercer_b_notes.txt. None of the files opens.
- After three jobs, the desk screens in the Control Room change to: > [NOW] STAY IN THE CONTROL ROOM. The line goes after you look closely at one.
- Card reader: SWIPE CARD, then ACCESS GRANTED. Core screen: OFFLINE_, READY_ once all jobs are done, then a bar, then ONLINE.
- Papers, folders and notice boards are props. None can be read.
- Radio calls: the server sends them, but no screen or speaker plays them on this floor.

## Scares and threats
| Name | When | What happens | Repeats |
|---|---|---|---|
| The server door | The door opens on the card and you look at it | One of four versions: his head and shoulders drop upside down into the doorway, or he stands tall behind it, or he is at the back of the room, or nothing. About 2.8 s | Once per player |
| Behind you | During jobs: while a job window is open, or after two minutes if you stand still. Not at the breakers | One of three versions: he is there when you turn, only a shadow, or only a breath at one ear | Once |
| Crossing | 50 s after the door opens, if you stand in the outer half of a hall and look towards the middle | One of four: he walks across and turns his head, stands, only a shadow, only steps | Once |
| Peeks | Jobs: by the Supervisor's Office and Locker Room doors. After the blackout: beside the control room's south door | He leans out past a door frame, or a low or thin shape does, then pulls back. Half of the runs skip the one after the blackout | Once each |
| Knocking | First time in the Locker Room during the jobs | Three knocks, or knocks from inside, or a swinging badge | Once |
| The chair | You leave the Break Room and return | A chair faces the door, or faces the wall, or scrapes | Once |
| CCTV | Monitoring Room desk screen | Meant to show him standing in Hall B. It never shows (see Playtest results) | none |
| Variety | Each run | A run plays a small draw from these: the server door, two of four larger scares and one small one. A returning player gets a different draw | |
| Whisper | Starting a job | 45% chance of a whisper at one ear, at least 40 s apart | Once per job |
| Blackout | Fifth job done | The lights die in a wave, black, then red lamps. 24 s later the lamps dip once. Your footsteps have an echo that takes one step too many. Apart from the peek above, nothing happens on the walk to the core room | Once |
| Core hunt | The restart is running and somebody stays outside the core room for 3.5 s | Marty comes running at that player from out of sight, eyes lit. If everyone goes back in, he glitches away | Each time |
| Final chase | 1.6 s after the core cut | He runs, from 9.5 up to 14.25 studs a second. He sees you down a whole hall. A vent stops him, but he waits outside it. The lift is safe | Comes back after each catch |
| Being caught | He touches you | 4.5 s: silence, black, his face close, a crack, a roar, black again. Then you are down for 30 s if a teammate stands, or dead if you are alone or caught twice (see Playtest results). A paid or owned revive stands you up in the core room and he comes again | none |

## Sound
44 sounds are placed in the rooms (hums, drips, machines). The nearest 12 play, 8 on a phone. They dip before an event. While a job window is open, small noises build up in the room behind the player. Nobody has judged the mix by ear for this pack.

## Co-op facts
- 2 players: jobs can be split. The walk from one job to the next is 2 to 18 s.
- 4 players: five jobs, one player each. The keycard needs one player. The restart needs everyone standing in the room before the button works. Then nobody has anything to do for 28 s.
- One idle player stops the restart from starting and stops the lift from leaving.
- If a player goes down with a job window open, that job stays locked to them for up to two minutes.

## Phone facts
The job windows are 620 by 360 pixels before scaling. Close button 22 by 22. Upload button 170 by 32. Dial + and - 84 by 44. Wire plugs 76 by 52. Radio HOLD button 320 by 56. Text in the windows is 10 to 14 pixels. The Server Room world screen says press E on every device.

## The bar to judge against
The owner's order: "for EVERYTHING we need THIS model quality". The bar for replacing things is low. Judge every capture against the seven reference pictures and these documents. Read them in full:
- Reference pictures: `C:/Users/chinm/OneDrive/Documents/Blackwater Vault/Attachments/QualityBar_2026-12-15/`, ref_1 to ref_7 (.webp, ref_6 is .png).
- `tasks/Floor_quality_bar.md`: rooms, play and proof.
- `tasks/R56_floor4/bar.md`: the same bar as numbered lines, with what each picture shows. Quote the line numbers in your answer.

## Playtest results
One tester, Studio, 22 December, 19:13 to 19:35. Teleports between jobs, so walking times come from the map, not from this run.

| Step | Measured |
|---|---|
| Marty's talk to the first objective | 17.5 s |
| Keycard | Objective: "Find the keycard (check the Monitoring Room)". The door plate there says MONITORING |
| Upload | Walk 25 studs away and the window closes, no message. Coming back starts it again. 5 s of waiting to finish |
| Wrong breaker lever | "Wrong order! The breakers tripped. Check the screen and start again." All levers reset |
| All five jobs | Finished one after another on the new models without a fault |
| Prompts | SET DIALS also shows from behind the desk, where the gauges cannot be seen. A desk fan 1 stud from the radio has its own TURN OFF prompt |
| Wires | The four wires in the box are pink, amber, navy and red. The window shows red, blue, amber and white |
| CCTV scare | Never shows (a fix is approved and on its way). The desk screen stays on its normal picture through the whole Jobs stage, because the script looks for the screen at the wrong height |
| Blackout | Watched for 36 s from the breakers: no Marty, one lamp dip |
| Leaving the restart early | Two runs. The bar fell from about 12% to 0% in 5 s. Marty appeared 4 s after the tester left, 41 and 47 studs away, eyes lit. When the tester went back in he glitched away |
| Restart from 0% | 28 s of standing in the room |
| Final chase | The text "..." shows about 8 s after 100%. Two early runs: Marty appeared in the core room, 25 to 30 studs from the player. The latest run: he appeared in the far corner of the west corridor, 139 studs away, ran round through Hall B and came in by the only door 14 s later. The tester stood still in the latest run |
| Caught, solo | The run ends |

Not measured: the run to the lift at real speed, two real players, a phone, frame rate.

Change since the first draft of this pack: teammate revive is back on this floor. A caught player goes down for 30 s if a teammate still stands. Marty leaves for 7 s, then hunts again, and does not catch a rescuer within 8 studs of the downed player. A second catch, or a catch with nobody standing, kills. Tested with a scripted second player only.

## Pictures
All in `tasks/R56_floor4/`, taken in Play on 22 December between 22:48 and 23:26, with the game's own light and the torch on. Look at them before you write.
- `shots2/`: 45 room views in the Jobs stage. Names: `break_`, `control_`, `core_`, `cross_`, `ecorr_`, `wcorr_`, `hallA_`, `hallB_`, `lift_out`, `locker_`, `monitor_`, `records_`, `server_`, `spineN`, `spineS`, `store_`, `superv_`, `vestibule_back`, `wiring_`. Job machines: `breaker`, `dialdesk`, `radio`, `server_door`, `server_term`, `wire_panel`, `core_console`.
- `mach2/`: 27 views of the job machines from three sides.
- `win2/`: the four job windows as the player sees them (`win_`), and the same view with the window closed (`after_`).
- `dark2/`: nine views between the blackout and the restart. Marty is in `dark_hallB_W`.
- `props2/`: about 125 close views. A few are black or blocked: ignore those, they are camera mistakes.
- `shots/lit_core_a`, `_b`, `_c`: the core room after the restart, taken before the new models. Judge the light there, not the props.

**Known loading fault.** Some of the new textures do not load in Studio. The walls and floors of the halls, Control Room, Monitoring, Supervisor's Office and vestibule therefore draw as one flat colour, and many props draw plain white or grey (chairs, whiteboard, filing cabinets, shelves, some server racks, the bunk bed, the kitchen base units, tanks and pumps). The repair is known and separate. Judge their shape and place, not their colour. White outlines on far objects are the game's own job markers, and they do show through walls in play.
