# Floor 2, the Clearwell: read-through (R107, 1 January 2027)

Read from `origin/main` d5cbe4e: notes R101 to R106, `Level2Floor`, `MartyF2`, `F2Cues`, `Config.Level2`, `Level2Checks`, the map builder, and the parts of `MartyF2Client`, `ClearwellController`, `F2Dread` that matter here. Nobody on our side has played it. Studio was closed. Ryan's floor: nothing here is a claim to it.

**In one line:** the crew drains an underground tank, works its way through nine jobs on the bottom while Marty comes up out of the pools, then the tank fills again and washes them back to the lift.

## The stages, in order
| # | Stage | What the crew does | Marty |
|---|---|---|---|
| 1 | Arrival | Answer the intercom. Control: drain it, work the list. Then: "If it comes out, run" | no |
| 2 | Drain | Two valves on the gallery, 3 holds each | walks past under the full tank. Scenes only |
| 3 | Pillars | Wait about 11 s, open the stair gate, go down, four lamp switches in any order, 2 holds each | hunts from here |
| 4 | Cracks | Carry a clamp from the rack to each of three split pillars, 3 holds each. One clamp per living player at a time | hunts |
| 5 | Chlorine | Find the one leaking cylinder of five, shut it, pull the lever. 9 s of dark | hunts outside the room, stands in the shower |
| 6 | Breakers (now sluice gates) | Three gates, 4 holds each. Gate 2 needs the spare wheel from the trolley. Gate 3 is thrown up again once | hunts |
| 7 | Intake | Winch, 4 turns. It pulls back once | hunts |
| 8 | Samples | Take the bottles, three samples, then three steps at the bench in the pump hall | hunts |
| 9 | Pumps | Four pumps in the order on the card. A wrong one costs nothing, the running ones stay on | no hunt. Third pump: everything stops, steps behind you |
| 10 | Climb | Get up the stairs. 64 s to chest height, then fast. Too slow: you wake on the gallery, unhurt | looks up from under the water |
| 11 | Outlet | Two wheels, 44 studs apart, 3 s, held together | scenes only |
| 12 | Door | The flood door drops, the water turns black. Four turns open it. Water over your head after about 17 s, then 7.5 s of breath | his head comes up, nearer with each turn |
| 13 | Lift | The water carries you to the lift | follows at 7.4 studs a second, stops at the sill |

## When he hunts
- Only in stages 3 to 8, only while somebody stands on the tank floor. At most 4 times, 42 s apart, never in the first 12 s down there.
- Work calls him: pillar lamps 2 and 4, sluice gate 2, sample 2.
- He bursts up three times, each time nearer (74, 52, 33 studs), then runs at 17 for 8.5 s. Walking is 12, sprinting 18 for 5 s.
- Safe: the stairs, the chlorine room, the pump hall. If everybody gets there before the third burst, the hunt is over and counts as used.
- Worked out, not played: with full stamina you get away in the open. With none you are caught after about 6 s.
- 8 scenes without danger are drawn per run.

## How it ends
The floor counts as finished the moment the flood door is open. The lift leaves when every living player is inside and nobody is down.
**After that the run breaks off.** The lift asks for Floor 1, there is none in the Game place (Ryan's note R101), `FloorRegistry` fails twice, and `ElevatorService:_Failure` ends the run as `Failed`: "LIFT BROKEN", back to the lobby after 5 s. So a crew that beats the last floor we have is told it failed.

## One player alone
- **Can** do every job. The two outlet wheels then work one after the other, and the text says so.
- **Cannot** be picked up. One catch or one drowning ends the run, unless an Extra Life or a revive is used.
- Has the same hunts and the same clock as four players. Ryan worked out about 42 s for the way up, against 64.

## Where a crew can get stuck
1. **The last outlet wheel can lock for good. Certain from the code.** A player alone finishes wheel A (`Level2Floor` 851: needs as many people as are alive, at most 2). Then a dead teammate comes back with a revive, which stays possible as long as somebody lives (`ReviveService:_Open`). Now wheel B asks for two people, A is used up, and only one person can hold B. Only when one of them leaves or is no longer alive does it go on. Fix: ask for no more people than wheels are left. One line, plus a check in `Level2Checks`, which has no test with two players.
2. **Two players, one of them idle.** The outlet wheels wait for the second one, with no way round.
3. **Somebody stops on the upper half of the stairs in Climb.** Feet between about 11.6 and 18: too high to be washed up, too low to count as up (`_ClimbStep`, 995). The stage waits for them.
4. **Somebody stands in a corner of the lift hall at the end.** The water there stays under the chin and he only reaches 4 studs round the sill. The lift waits.
5. **A friend who drowns** lies at `DrownCheckpoint`, .5 studs from where he ends his walk. The lift does not leave while somebody is down (30 s). The helper should stand inside the lift; whether the prompt reaches that far, only Studio can tell.

Not traps, checked: wrong pump, wrong cylinder, a clamp carried by somebody who leaves, the winch, gate 3, nobody left at the flood door (it gives way after 3 s).

**Also seen:** the revive spot looks for `MartyPos` and `MartyState` (`ReviveSpot` 121), but this floor publishes `F2Pos` and `F2Mode`. So on Floor 2 a revive does not wait for him to be far away.

## Only Studio or real players can answer
- Is the live place the same as git? Is `Level2` there with `L2Built`, and really no `Level1`?
- What the screen shows after the lift leaves Floor 2.
- Point 1 with two players, point 5 with the prompt.
- Do people find the clamp rack, the spare wheel and the bottles without help? How long does the floor take by hand?
- Phone: terrain water, frame rate, sprinting away from him. Controller. Sound by ear. Two to four players.
- 8 checks pass by Ryan's note R105. R106 changed the floor after that and names no number.

## What I would do first
Tell Ryan about point 1 and about the end after Floor 2. Both are small, both are theirs to fix or to hand over.
