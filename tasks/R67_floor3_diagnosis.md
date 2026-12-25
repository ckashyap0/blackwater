# R67: what is wrong with Floor 3's scares (played 25 December, 5:45 to 6:05 PM)

Lead. Two playtests in Studio of the live place (v2060 per Ryan's agent), one player, jobs set off by the debug switch. Nothing changed, nothing saved. No script errors in the console. Picture: `tasks/r67_pictures/floor3_scares_diagnosis.jpg`.

## Works
- The dark copy of yourself after the gas: you turn, it stands there lit, then it lies at your feet.
- The lab hunt starts, finds you and catches you (about 7 seconds when you stand still). The roof hunt warns, drops, hunts, searches and climbs away.
- The first second of the catch: his whole face, eyes on you.
- One steady objective line per part.

## Wrong, seen in play
| # | What | Why | Part |
|---|---|---|---|
| 1 | You often cannot see him in the hall. In the last hunt half of the pictures were almost black (mean under 20 of 255), and he was 41 to 64 studs away | No light behind him or on his edge, the torch does not reach | lead (light), B |
| 2 | Text gives the scare away: "Something is on the roof. Get into a locker or out of its sight", "He is in the room. Run or hide" | Shown at the start of each hunt | lead |
| 3 | The catch loses his eyes: after a second only mouth and neck are in the picture | The camera flies at his mouth (`MartyDeathCut`, about line 451), by Ryan's wish that he never stops coming. Keep the push, end it on eyes and teeth | B, ask Ryan's agent |
| 4 | The crawl in the lab looks like a toy: legs spread flat, body level, no weight | Joints turned by script | B |
| 5 | The scare on the ladder hatch did not play | It waits at most 6 seconds; the bypass cutscene starts at that moment and blocks scares for longer, then the last run starts. A solo player will hardly ever see it | lead |
| 6 | A ceiling scare broke off after 1.7 seconds, nobody saw him, and it was used up | `F3Scenes` takes it off the list before it knows whether it worked | lead |
| 7 | The sand in the filter bed is a blank white plane under the torch | Texture missing or far too bright, to be checked | D |

## Wrong, read in the scripts
- 9 job scenes, 5 random ones, up to 6 hunts and the last run fit into one run. Far too many for a shock to stay a shock.
- Almost every scare ends in the same function: face, scream, body blow.
- The scream of the catch starts more than ten sounds within the same second (`MartyDeathCut`, from about line 469). That is the "thousand sounds" moment.
- How long you must look before he reacts is counted in frames. At 30 frames a second it takes twice as long, so phones get slower scares.
- Being caught in the last run costs nothing: you wake up at the stairs.

## Not judged
- The three scares in the lab glass, the breaker scares, the man under the water and the one behind you ran, but my camera did not face him. I cannot say how they look.
- Sound (nobody listened), two players, phone, controller, the published game.

## What we do, from Monday 28 December, 4 PM
1. Scare budget and new kinds from `tasks/research/R67_games_and_fear.md`: at most 3 loud hits, 3 hunts and the last run, 4 to 6 quiet wrong things.
2. Light so he can be read: at the key moment he stands against something brighter, or a lamp catches his edge. Measured in pictures before and after.
3. No text that names him. The sign of a hunt is a sound and a lamp.
4. Faults 5 and 6 and the frame counting fixed in the same change.
5. The last run gets a price, without a bar and without instant death. Chinmay and Ryan see the idea first.
6. Animations (B) and sound (C) go in after their own reviews. Then a full walk by hand, two players, a phone.
