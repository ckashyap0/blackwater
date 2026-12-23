# Floor 3 evidence pack (R60, 23 December 2026)

You are judging one floor of a horror game from this pack and its pictures. The pack holds facts only. Everything in it was read from the running code and the place (Game v1873), or measured there, unless a line says otherwise.

## The game
BlackWater is a Roblox co-op horror game for 1 to 4 players, ages 13 and up. New hires ride a lift down through a failing water treatment works, from Floor 5 to Floor 1. Marty is their shift supervisor. The tone is grounded, dim and quietly wrong.

Before this floor a player has seen the yard, where Marty greets them, then Floor 5 (close a leaking valve, fit a fuse, three breaker switches, open a gate) and Floor 4, the Main Control Room (upload logs, wires, five breakers in a shown order, dials, radio, restart the core). Floor 4 ends with Marty chasing the crew to the lift. Floor 3 is the Chemical Plant: chemical dosing and the filter hall. Floor 2 comes after it.

The player is first person, walks at 12 studs a second and sprints at 18 for about 5 seconds. A person is about 5 studs tall, Marty 7.5. One stud is about 28 cm.

## Map (from above, the lift is at the top; sizes in studs)
```
                         LIFT + LANDING (Marty stands here)
 FAN ROOM --- DOSING ROOM --- CONCOURSE --- LAB --- SITE OFFICE
  71 x 51       81 x 50        101 x 50     81 x 50    71 x 51
                                  |
                              GRAND STAIR down
 CHEM STORE ------------- TREATMENT HALL 302 x 202 --------- PUMP ROOM
  50 x 202       bed 1  tank farm | pipe rack | bed 4         50 x 202
  (tap 1)        bed 2   bypass hatch, pump pit bed 5          (tap 2)
                 bed 3                          bed 6
         breakers 1 and 2                 breakers 3 and 4 (motor control)
                 MEZZANINE 300 x 30 above the far end
                 (header pump, bypass key)
 Under the hall floor, by ladder from the hatch: BYPASS CHAMBER (wheel, booth with a window)
```
Hall ceiling 57 studs high. Side rooms about 18 high. Six crawl vents (31 to 36) link rooms.

## Step log, solo player who follows the objective bar
Walks are measured with the game's pathfinder in studs. At walking speed divide by 12.

| Step | Objective bar says | What the player does | Walk (studs) | Doing |
|---|---|---|---|---|
| 1 | Talk to Marty | Walk to him on the landing, press E. The passage opens at his last line | 12 | 33 s of talk |
| 2 | Set the dose on the dosing pump from the shift log | A window opens: a shift log with three rows (01.03, 02.03, 03.03) and a faded fourth for today, and a dial. Match the fourth number, press SET | ~102 | one window |
| 3 | Shut the valve in the dosing room, then: Black water on the valve | Black water runs from a drain over the valve toward a lamp. 11.8 s after SET the lamp dies. No outline shows until then | near | 11.8 s of waiting |
| 4 | Black water on the valve. Flip the work lamp switch on the wall | Flip the switch. The film leaves the valve and goes to the lamp, which lasts 11 s | 25 | 1 press |
| 5 | Shut the valve while the lamp holds it | Three quarter turns, each a 0.8 s hold of E. A needle jumps up after each turn and settles in 2.2 s. A turn that lands too early kicks back | 25 | 3 holds, 4.8 s |
| 6 | Start the extract fan in the fan room | Three primer strokes (0.8 s each), then START while a sweeping needle is in a green band. 3.6 s camera cut of the fan | 103 | 4 holds |
| 7 | Fill both sample taps: chemical store, pump room (0/2) | Down the stair to the store on one side of the hall, then the pump room on the other side. TAKE SAMPLE at each | 391 + 321 | 2 holds of 1.7 s |
| 8 | Take the samples to the lab analyser | Back up the stair to the lab. A window opens: match two values to a reference marked REF 04.03.74 | 312 | one window |
| 9 | Stay at the analyser (0%) | Stand within 16 studs for 14 s | none | 14 s |
| 10 | Shut filter 1 next. The order is on the board (0/5) | Five wheels in the hall, in an order drawn at random each run. The bar names the next filter and that wheel is outlined. A wrong one opens all of them again | 159 to the board, then 279 to 664 for the five (average 474) | 5 holds |
| 11 | Filter 4 is overflowing. Shut its wheel, then: Black water on the wheel. Switch on the sump lamp | Black water covers the wheel. Flip the sump lamp switch. Then four HEAVE holds; a surge every 5 s throws back a heave made during it. Camera cut 4 s | 104 to 191 | 1 press, 4 holds |
| 12 | Power is out. Reset the breakers at motor control in order (0/4) | The hall goes dark. Four breakers, numbered on boards. The order is drawn each run (one cabinet pair, then the other) and printed on the boards: RESET ORDER: 3 > 4 > 2 > 1. All four are outlined at once. A wrong one resets all | 195 + 26 + 188 + 26 | 4 holds |
| 13 | Pump the header on the mezzanine, then take the key | Three strokes to raise the pressure to 60%. Alone, it then stays up. Take the key from a hook | 282 + 39 | 3 holds, 1 press |
| 14 | Take the key down the bypass hatch | Climb down a ladder through a hatch in the hall floor | 164 | the climb |
| 15 | Turn the bypass wheel (0/3) | Put the key in the stand, three turns of the wheel | in the room | 1 press, 3 holds, 2.4 s |
| 16 | Bypass is open. Climb out | 2.7 s after the wheel, the lamps dim and Marty stands behind the booth window in the same room: "It's open. Go back up to the lift." He is gone about 5 s later | none | none |
| 17 | Get back up to the lift and go down | After the player leaves the chamber: a 6 s camera cut, the filter water turns black and the hall lamps die from the back. Then walk to the lift. Black water runs behind the player | the whole floor | none |

Whole solo floor: about 3,320 studs of walking (277 s at a walk, 184 s if sprinting had no limit), about 34 holds or presses of E, two windows. Every stepped hold is 0.8 s.

## What a crew can share
| Stage | Players who can work at once |
|---|---|
| Dosing | 2 (valve, lamp switch) |
| Fan | 1 |
| Samples | 2 (one tap each), then 1 at the analyser |
| Filters 1 to 6 | 1 at a time, because the order is fixed |
| Filter 4 | 2 (wheel, sump lamp) |
| Breakers | 1 at a time, because the order is fixed |
| Bypass | 2 (header pump on the mezzanine, wheel in the chamber, about 132 studs apart). With 3 or more, black water also comes to the hatch and a third player can draw it off with a lamp switch |

The header drains 4% a second. The wheel turns only at 60% or more. When one player at most is within 40 studs of the pump or the wheel, the header locks up and needs nobody any more. The lift leaves only with everyone in it.

## Every line of text a player can meet
- **Marty on the landing:** "There you are. Everyone get down from Four all right?" / you: "Stay back! You came at us in the dark up there!" / "Came at you? I've been down here all shift." / you: "Your arms were black. Are you even human?" / "Am I human? Listen to yourself." / you: "...Then why are your sleeves dripping?" / "Leaky pipes. Dosing room's on your left. Set the pump, then shut the valve." / "If the drains go black, it goes for light. Keep your torch off it." If you talk again: "Still here? Dosing room, on your left." He leaves once nobody can see him.
- **Objective bar:** the lines in the step log.
- **One radio line**, at the start of Dosing: SHIFT TAPE, 1974: "Fourth of March, 1974. Morning shift." No other tape plays until the end. After the bypass: "Shift change. They're putting the hall lights out, back to front. You're still down there." and "The water's coming in behind the dark. Keep to the lamps. Walk to the lift. Don't stop."
- **Prompts:** SET DOSE, TURN VALVE (1/3), WAIT FOR THE NEEDLE, PRIME (1/3), START NOW, WAIT, TAKE SAMPLE, SHUT FILTER, HEAVE (1/4), WAIT - SURGE, PUMP, WAIT - PRESSURE HIGH, TURN (1/3), HIDE, LEAVE, READ PAPER.
- **When a step is refused:** "It kicked back. Wait for the needle to drop before the next turn." / "Misfire! Start it while the needle is in the green." / "The surge threw the wheel back. Heave between surges." / "Not that one! Every filter opened again. Check the board." / "Wrong order! The breakers tripped. Follow the reset order on the panels." / "It won't move. Someone has to pump the header."
- **Three log pages** out of eight lie on the floor each run. The eight: "Clocks on this floor lose ten minutes a shift. Nobody can find out why." / "Bed water came up clean this morning. Cleaner than the tap." / "Hung my hat on the rail at six. It was wet when I came back for it." / "Marty counted seven filters on the board. There are six." / "The extract fan was turning when I got in. Nobody had started it." / "If the hall goes dark, listen. The plant keeps running." / "Walked the same corridor twice this morning. The foreman laughed." / "Shift change is at 7:40. Don't be down here for it."
- **Signs:** hanging boards 8.6 studs wide with place names (TREATMENT HALL, LAB, DOSING ROOM, FILTER 1 to 6, MOTOR CONTROL, BYPASS HATCH, TANK FARM, PUMP PIT, MEZZANINE), smaller wall boards (SAMPLE TAP 1, FILTER ORDER BOARD), warning plates by doors. The owner has already asked for smaller, plainer signs; a proposal is waiting for his choice.
- **Shift roster board:** MON 4 MAR 74, HOLLIS R, DUNN E, PRATT W, TEAGUE L, RELIEF.
- Lamp switches carry DOSING LAMP, SUMP LAMP, HATCH LAMP. Some scenery is marked OUT OF SERVICE.

## Scares and threats
| Name | When | What happens |
|---|---|---|
| Black water | Dosing, Filter 4, two pools in the blackout, the walk back | A flat black film that moves toward light. It puts out a torch that comes near and slows whoever stands in it. It never kills |
| Marty hunts | From Filter 4 and in the blackout. Two at most. Never in the first three minutes. None in the bypass stage | A 4 s warning (lamps stutter, a metal groan, a heartbeat), he drops from the roof 30 to 45 studs away, then runs on all fours. 15.5 studs a second when he sees you, 13 when he has lost you. Longest hunt 55 s |
| Being caught | | With a teammate standing: down for 30 s. Alone: back at a checkpoint in the hall, 10 s of safety, and 60 to 90 s without him |
| Hiding | Closets in eight rooms show HIDE from Filter 4 to the end. 45 s at most | |
| Overhead | Between the landing and the first hunt | He is heard on the roof now and then, never seen |
| Personal beats | Each player gets three of six, spread out, none in the first 90 s: your breath, footsteps that take one step too many, one knock above you after silence, the bar says "Go back to the lift" for 6 s, a phone rings, (one can never play) | Small, sound or text |
| The 1974 shift | About a dozen small events, once each, chosen by stage: wall clocks stop at 7:40, one hat too many on the rail and it is wet, water runs up the stair, a sign reads FILTER 7 for one look, the fan turns backward before you start it, your crew's names on the roster board, the hall in the dark sounds as if the plant is running | Most can be missed |
| Time slip | Mezzanine, bypass stage, guaranteed once per player | At the rail the hall becomes the morning of 4 March 1974 for about 11 s: every lamp lit, clear blue-green water, in one version four grey figures at the filter wheels. Then one blink and it is over |
| The booth | After the wheel | Marty, his ordinary self, behind the glass. See step 16 |
| The end | After the crew leaves the chamber | See step 17 |

## The place, measured
- 7,709 parts, 112 lights (26 with shadows), 2.79 million triangles (Floor 4: 1.64 million). Frame rate not measured.
- 228 kinds of prop. About 60 kinds of plant machine: tanks, vessels, pumps, cabinets, presses, racks. All painted surfaces on the floor share 42 colour pictures. Texture detail is sharp enough everywhere (588 of 593 textured meshes at 128 pixels per stud or more).
- Nothing floats, no invisible walls except the wanted one on the landing, no harmful overlaps found.
- Filter wheels: the post stands between the player and the wheel; the wheel is 1.65 studs from the basin wall.
- The bypass chamber holds a ladder, one wall lamp, the wheel stand, a pressure board on a post and the booth.
- The camera screen on the header console shows nothing (its part is missing).
- The sample bottles do not show in the player's hands.
- After the samples no text says what was found. The stamp on the analyser window changes from SAMPLE to 04.03.74.
- Fumes near the dosing drum add a haze and a cough until the fan runs. They cost no stamina.

## Phone facts
The two windows have a 22 by 22 pixel close button and text of 10 to 14 pixels before scaling. Gauge labels on the job boards are 8 to 12 pixels. Nobody has tested this floor on a phone.

## Playtest results (one tester, solo, Studio, 22 December)
- The dosing lesson works: the torch lives until SET, the film can be seen from the pump, the switch and valve are in one view. By script, two of three valve turns fit in one lamp. One more flip finishes the job.
- The film looks like a flat, pure black strip with square corners.
- The PRESSURE board hides the valve wheel from a player who stands right under it.
- Marty leaves the landing unseen. A solo catch works. The booth Marty stands behind the glass, seen from the waist up.
- Every step has a white outline on the right object, visible through walls. Marty never gets one.
- Not tested: two or more players, a phone, frame rate, the sound mix by ear.

## Two facts from real water works
- A filter hall repeats one identical unit in a straight row: a stand with a wheel, paired gauges, one small plate. Labels sit where the hand goes and walls stay bare.
- The one job every filter plant has is the backwash: take a filter out of service, blow air through the sand, wash it, put it back.

## Pictures
All in `C:/Users/chinm/blackwater/tasks/R60_floor3/sheets/`.
- **`real_01.jpg` and `realb_01.jpg` are the game itself**, taken in Play on 22 December with the game's own light and the torch on (single pictures in `tasks/R59_shots/` and `tasks/R53_playtest_shots/`). Judge light and mood from these only.
- `rooms_01.jpg` to `rooms_08.jpg`: every room, **rebuilt outside the game** from the real models, positions and textures under plain even light, because the game's view could not be captured this morning. Judge layout, size, props and surfaces from these. Do not judge light, fog, black water, or the pale text on signs. White lab and office ceilings are a gap in the rebuild. In three views the camera stands inside an object.
- `pr_01.jpg` to `pr_05.jpg`: every kind of prop on its own, same rebuild.

## The bar to judge against
The owner's order: "for EVERYTHING we need THIS model quality". The bar for replacing things is low.
- Reference pictures: `C:/Users/chinm/OneDrive/Documents/Blackwater Vault/Attachments/QualityBar_2026-12-15/`, ref_1 to ref_7 (.webp, ref_6 is .png).
- `tasks/Floor_quality_bar.md`: rooms, play and proof.
- `tasks/R56_floor4/bar.md`: the same bar as numbered lines. Quote the line numbers.
