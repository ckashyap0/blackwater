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
| 1.95 | PUSH | The palm pushes the cap all the way down in 0.10 s. Clunk. His weight pushes the view 0.14 studs towards the desk, once |
| 2.05 | FACE | The screen is lit. Its light shows his face beside yours. He looks at the button |
| 2.60 | EYES | Only the eyes turn to you, in 0.03 s. Nothing else moves |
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
| From | To | Wanted |
|---|---|---|
| 0.00 | | The button's own click, but dull: it did not go in |
| 0.40 | 1.95 | Everything dies, the room tone too. Real silence until 0.80 |
| 0.80 | 1.60 | Cloth on cloth, very close, right ear. Nothing else |
| 1.60 | 1.95 | Nothing |
| 1.95 | | One heavy clunk, the loudest thing in the scene |
| 2.05 | 2.95 | A slow breath out through the nose, right ear. He is content. No scream |
| 2.95 | | Relay click with the blink, then the core starts to hum |

## Why like this
- All other Floor 4 scares are a face from the front. Here he is busy with something else, so you see him before he sees you.
- He presses with the flat palm: the cap is 2.3 studs wide. No new finger shape is needed.
- **No mirror in the dark screen** (the lead's first idea). The screen hangs 27 to 54 degrees above your eyes. The view would have to tilt up and down again, 1.5 s more, and it would give away the face. It fits better as a second version for a later run.

## The cut at 100 percent
That is where the three cuts are today (`Config.Cinematics.Level4.CoreRestart`). It is a second shot, 28 s later. Not started. My proposal: one take with no black, out of your eyes, once round the core while it catches, back into your eyes. If it keeps its length (7.4 s) and the core still catches at 2.0 s, `CoreCutSeconds`, `CoreLightsAt` and the chase start can stay as they are.
