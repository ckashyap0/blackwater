# Floor 4, the red restart button: "He helps you"

Order: `tasks/R113_orders_2027-01-02.md`, row marty-anim. Owner's words: `tasks/R67_order.md`. Made by marty-anim, 2 January 2027. **Nothing here is in Studio.**

You press RESTART and nothing happens. A hand comes over your shoulder and presses it for you. The screen lights up, and his face is beside yours, pleased with the work. Then his eyes move to you.

## The times (they stand, build on these)

Seconds after the server accepts the press. One server time for every screen.

| Time | Name | What happens |
|---|---|---|
| 0.00 | PRESS | The cap sinks half way and sticks. The view starts to glide from your own eyes to the button |
| 0.40 | LAMPS | Room lamps and the READY screen go out in 0.25 s. The torch stays on, the button keeps a red glow. Silence |
| 0.80 | HAND | The first fingertip comes into view from the right, at the height of your cheek. Slow and even |
| 1.60 | STOP | The hand stands dead still over the cap |
| 1.95 | PUSH | The palm starts to push the cap down. His weight pushes the view 0.14 studs towards the desk, once |
| 2.04 | BOTTOM | The cap hits the bottom (between 2.03 and 2.05). This is the clunk |
| 2.05 | FACE | The screen is lit. Its light shows his face beside yours. He looks at the button |
| 2.20 to 2.95 | BREATH | He breathes out: chest and shoulders sink, slowly. It goes on under EYES |
| 2.60 | EYES | Only the eyes turn to you, in 0.03 s. The head stays still |
| 2.95 | RELEASE | The screen blinks dark for 0.12 s. When it is back, he is gone |
| 3.40 | END | The view is back in your own eyes, control returns, the restart bar starts |

**The one touch:** PUSH. You feel his weight once. The view does not shake at any other time.

**Darks:** lamps, then the blink at RELEASE. Two in 3.4 s, so the limit of three in one second holds. No white flash.

## The shot (only for the player who pressed)

Place = studs from the middle of the cap's top (0, -126.0, -181.1 in the authored floor): right, up, back towards the player. Eye height is 4.95 above the floor, the same as in play.

| Time | Place | Look | View angle |
|---|---|---|---|
| 0.00 | your own eyes | where you look | yours (70) |
| 0.60 | 0, 0.95, 2.95 | at the cap, 15 degrees down | 66 |
| 1.95 | 0, 0.95, 2.85 | same | 66 |
| 2.05 | 0, 0.90, 2.71 | same | 66 |
| 2.60 | same | 12 degrees to the right, 9 down: you begin to turn to him | 66 |
| 2.95 | same | holds | 66 |
| 3.40 | your own eyes | straight at the desk. Your own view goes on from this look, it does not swing back | 70 |

No black before or after, no cut, no letterbox. Hide the HUD and the torch model, leave the torch's light on.

**Everybody else** keeps their own view. They see the real thing from outside: a tall man bent over the one at the desk, in the light of the screen, from 2.05 to 2.95. So the movement is for his whole body, feet on the floor.

## For floor4-build
- A state before `_StartReboot` / the `_reboot` table, 3.4 s long, with one server time. `RebootStartedAt` is set at END, so leaving the room during the scare costs nothing.
- The presser stands still for 3.4 s and nobody can be caught.
- The screen: dark at LAMPS, `RESTARTING` at FACE, the blink at RELEASE.
- If the presser dies, leaves or the floor stops: skip to END.
- Reduced motion: no glide and no push, the view turns only. Reduced flashing: no blink, he fades in 0.12 s.

## For sound
Agreed with the lead on 2 January: clunk at 2.03, breath at 2.20. Sound's own table: `tasks/R67_sound.md` on `claude/r67-sound-431d7f`.

| From | To | Wanted |
|---|---|---|
| 0.00 | | The button's own click, but dull: it did not go in |
| 0.40 | 2.03 | Everything dies, the room tone too. Real silence until 0.80 |
| 0.80 | 1.60 | Cloth on cloth, very close, right ear. Nothing else |
| 1.60 | 2.03 | Nothing |
| 2.03 | | One heavy clunk, the loudest thing in the scene. The cap is at the bottom |
| 2.20 | 2.95 | A slow breath out through the nose, right ear. He is content. No scream. It starts after the clunk has rung out |
| 2.95 | | Relay click with the blink, then the core starts to hum |

## Why like this
- All other Floor 4 scares are a face from the front. Here he is busy with something else, so you see him before he sees you.
- He presses with the flat palm: the cap is 2.3 studs wide. No new finger shape is needed.
- **No mirror in the dark screen** (the lead's first idea). The screen hangs 27 to 54 degrees above your eyes. The view would have to tilt up and down again, 1.5 s more, and it would give away the face. It fits better as a second version for a later run.

## The cut at 100 percent: once round the core

Replaces the three cuts in `Config.Cinematics.Level4.CoreRestart`. One take, no black, no bars. Everybody flies from their own eyes. The lead said yes on 2 January.

**Nothing that hangs on it moves:** `CoreCutSeconds` 8.1 and `CoreLightsAt` 2.35 stay. The two fades of 0.35 s fall away and the movement takes their time. So the clock below starts at the start stamp and runs 8.1 s, and the chase starts when it did before.

| Time | Name | What happens |
|---|---|---|
| 0.00 | START | Your own eyes, your own look. The colours start to drain, slowly |
| 0.10 to 2.65 | TURN | You lift off to the right, and your view turns round to the core, the short way |
| 2.35 | CATCH | The core catches. You are low beside it and look up. The view opens by 9 degrees in 0.5 s: that is the kick |
| 3.00 to 5.20 | TOP | High along the back wall, over the platform, looking down. The room comes up behind the core |
| 6.00 | DOWN | Down on the other side, under the hoist |
| 8.10 | END | Your own eyes again. You look at the core and the door behind it |

Where the eye is for somebody at the desk (authored floor; yaw 0 = towards the desk, plus = to the right; free air in studs):

| Time | x | y | z | Yaw | Pitch | View angle | Free air |
|---|---|---|---|---|---|---|---|
| 0.00 | 0.0 | -125.0 | -177.6 | 0 | -20 | 70 | 1.8 |
| 0.50 | 0.1 | -125.0 | -177.6 | -11 | -18 | 70 | 1.8 |
| 1.00 | 1.7 | -125.0 | -177.6 | -48 | -10 | 69 | 1.8 |
| 1.50 | 5.4 | -125.0 | -176.9 | -90 | 1 | 66 | 2.5 |
| 2.00 | 10.7 | -124.6 | -173.8 | -110 | 10 | 64 | 5.4 |
| 2.35 | 13.5 | -123.1 | -169.5 | -105 | 9 | 64 | 4.7 |
| 3.00 | 12.6 | -118.2 | -160.4 | -70 | -7 | 73 | 4.2 |
| 4.00 | 1.9 | -116.5 | -154.6 | -10 | -16 | 73 | 1.8 |
| 5.00 | -9.3 | -116.8 | -156.9 | 49 | -12 | 73 | 2.8 |
| 6.00 | -13.5 | -123.1 | -169.5 | 109 | 10 | 73 | 1.2 |
| 7.00 | -4.1 | -125.0 | -177.1 | 161 | 12 | 71 | 2.3 |
| 7.60 | -0.7 | -125.0 | -177.6 | 177 | 1 | 70 | 1.8 |
| 8.10 | -0.0 | -125.0 | -177.6 | 180 | -2 | 70 | 1.8 |

The exact path for every start is `pos` and `aim` in `tools/blender_r113/core_shot.py` (plain maths, easy to copy into Luau).

**Checked against the room:** every visible part of the core room, read in Edit on 2 January. From the desk there are at least 1.2 studs of air, under the hoist. Everybody who stands between the desk and the core (z -178 to -168, x -17 to 17) can fly; the tightest of those 637 places has half a stud, past the far end of the desk.

**Who stands somewhere else** (beside the desk, behind the core) does not fly. Only the view turns to the core, in their own eyes, same times, same colours. Reduced motion gets this version too.

### For floor4-build, the core cut
- `Cinematic` needs a new kind of shot: it starts and ends in the player's own eyes, takes its path from a function, no black, no bars. Optional, so the other floors stay as they are. Start from the live `Cinematic` on `claude/live-snapshot-2027-01-02`, not from main.
- Do not give the old look back at the end (`Lock.returnRot`). The player keeps the look the shot ends with.
- The colours now start and end in plain sight, so the first and the last key must be neutral. The key at 2.02 is close to a white flash (brightness .28, bloom 1.6): please no more than .08 and .8.
- No jolt.
- Hide a crew mate's body when the eye comes within 2.5 studs of it.
- Not checked: what your own body looks like once the eye has left it. [UNCLEAR]

### For sound, the core cut
The catch at 2.35 is the only hit. A rising hum before it, the running core after it.
