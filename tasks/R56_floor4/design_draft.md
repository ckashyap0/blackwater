# R56 design draft for the action plan (ideas to test against captures and the council; not a deliverable, not in the council pack)

## The spine: one reason for every job
Core restart needs five permissives. A PERMISSIVE BOARD on the control room wall (north or behind the main desk, seen from both doors) has five lamps with Arimo legends: LOGS, FIELD WIRING, MAIN BREAKERS, PUMP SETPOINTS, CAMERAS. A job done lights its lamp (client from attr `Job<id>At`). All five lit = CORE READY lamp, then the blackout. Solves P4, G2, no reason, triple progress (drop the JobList panel's count).
Marty gives the reason in his talk (replaces L41/L42): core tripped, five lamps, keycard, lift won't take you down until it runs.

## Jobs become things in the room (engine: Floors/StepHold.luau, in-world `Gauge`, same as Floor 3; works on phone and pad with no new input)
| Job | Verb now | Verb proposed | Notes |
|---|---|---|---|
| Upload | click, wait | carry a tape reel from the server racks, slot it in a tape drive, throw the START lever | RegisterItem / RegisterSocket like the keycard (hold .4). Drive reels spin 6 s by themselves: no standing. Item drop/leave rules come from the item system |
| Wires | match colours in a window | take a loose lead, clip it on the terminal with the same letter and colour | 4 lead targets, 4 terminal targets at least 1.2 studs apart; wrong terminal sparks and drops the lead. Letters A-D as well as colour (colour-blind). WireCables.Build already draws the cables |
| Breakers | five .8 s holds, wrong = reset | same hold (Ryan 22 Nov b) but the lever moves with progress (LeverRef) and a wrong one trips the control room lights for 4 s with a bang | consequence instead of a toast |
| Dials | hold +/- in a window, self locking | turn three big knobs notch by notch (hold .35 per notch, 6 notches, wraps), needles move on real meters, then pull SET; wrong = needles drop, buzzer | a choice and a commit |
| Radio | hold a button, silent payoff | replace with CAMERAS: step through 6 CCTV channels at the monitoring desk and lock the Core Room one | the CCTV scare gets a reason to be looked at. Radio stays off (Ryan 13 Dec) |

## Restart: 28 s of work, not of standing
Three vent valves round the core. During the restart 3 surges (at 20, 45, 70 %): one station's amber beacon lights and hisses; hold 1.5 s within 9 s. Missed = -10 % and steam. 3+ crew: two stations at once. Zone stays the whole room; hint 'Watch the amber lamps'.

## Red phase
Ryan removed the figure (Dec 4 c). Default to offer: one far silhouette at the end of Hall B, 60+ studs, gone when the lamp dips (code exists behind `if false and`, MF4 Step beat 2). Owner choice.

## Final chase
- 4th shot on the cut: lights reach the far corner, he is standing there (1.2 s). Then he runs. No corner pop-in.
- Text 'Get to the lift' instead of '...'. Owner choice (Ryan's '...', Nov 22 d).
- Lift message while someone is down: '<name> is still up there. <n> s'.

## Papers and lore
Papers stay off (Ryan Dec 5). Put the facts on things you walk past: clocks stopped at 3:12, shift board with VOSS / MERCER / OKAFOR, log strip on the desk recorder. Owner choice to bring back readable papers.

## Wayfinding
Floor plan at the 4-way, arrows on corridor walls (F3 SafetySigns kit), coloured floor line lift -> control -> core, breaker text 'Control Room' not 'walkway'.

## Rooms
Move process kit out of offices (sectional tank, chlorine rack, header, analyser, UV reactor). Replace block-built interactables. One RoomTone emitter per room like F3. SpotLights with shadows for pools, PointLights off (R51_lighting).

## Owner choices so far
1 papers readable again? 2 far silhouette in the red phase? 3 chase text 2 words or '...'? 4 radio back on this floor or cameras job? 5 breakers stay a plain hold? 6 process kit out of the offices?
