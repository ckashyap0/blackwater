# R67 part B: Marty's animations on Floor 3

## Check on 1 January 2027: most of this plan is out of date. Read this first

Ryan's side rebuilt how Marty moves on Floor 3 from 26 to 30 December (rounds R68 to R92). I compared every row of the table below with the notes and the scripts on `origin/main`. Reading only: no Studio, no Blender, nothing built.

**Not checked:** I have not seen any of this in Play, and Studio may differ from git (git lacks modules the scripts load, see "Missing in git"). Step rates are worked out from the scripts.

**Count:** 19 rows. 7 done by Ryan's side, 3 still open (rows 2, 11 and 16), 9 no longer there.

| # | Row | Verdict | What proves it | Left for B |
|---|---|---|---|---|
| 1 | Lunge | Done | In one form: `C:rush` in `F3Scenes` (R83): he comes from where he stands, hands first. `F3Ahead.Maul` (R75). The old `pin` is called by nothing | Seven scenes share this one rush: Back, Shoulder, Plank, Over, Chair, Swing, Turn. Chance .3 to .45, at most once in 75 s. Two more forms would help, only if an owner asks |
| 2 | Run on all fours | **Still open** | Hunts are done: he walks, jogs, runs. One crawling scene is left. `F3Figure.GaitPose`, `MartyF3Client` `runStep` (R78, R80). `F3Moves` `X.Wrap`, the only crawl in `F3Scenes` `WILD` | **Yes, A below** |
| 3 | Turning heads at the arrival | No longer there | `F3OldShift`, "The lamps" (R74) | Nothing. Do not build it |
| 4 | Ceiling crawl (Ceiling) | No longer there | Scene out (R77) | Nothing |
| 5 | Ceiling spin (Behind) | No longer there | Scene out (R77) | Nothing |
| 6 | Catch | Done | `MartyCatch`: 3.6 s, in the locker 2.8 s (R74, R80, R84), same times on the server | Nothing. Ryan chose the roar, so the quiet catch needs both owners |
| 7 | Out of the pool | No longer there | He dives in now instead (`X.Plunge`). `X.Pool` is still in `F3MoreScenes` but nothing starts it | Nothing |
| 8 | Ladder | Done | `F3Abstract.LadderPose`, `F3Down`: each hand and foot holds a real rung (R91, R92) | Nothing. Their note says R92 was not seen in Play |
| 9 | Drop from the roof | No longer there | No hunt starts on the roof. `MartyF3.new` sets `crawled=true`; `_StartTelegraph` then calls `Appear` | Nothing |
| 10 | Search | Done | Walks at 6.5 studs a second, quick looks with holds (R79) | Nothing |
| 11 | Wall and roof climb | **Still open** | The Climber is out. The roof crawl between hunts is still drawn, see C. `climber` in `Config.F3Anomalies.Never`. `MartyF3:_SpawnOverhead` | **Ask Ryan's side** |
| 12 | Standing in the gas | No longer there | Scene out (R77). | Nothing |
| 13 | Head tilt | No longer there | All four scenes that used it are out | Nothing |
| 14 | Idle | Done | `runStep`: breath, weight, feet step when he turns (R80) | Nothing |
| 15 | Swimming | No longer there | Swimmer is out. `Config.F3Anomalies.Never` (R79) | Nothing |
| 16 | Hush | **Still open**, small | `F3Beats/Hush` can play. He swims through the air with the floor crawl `C` | Floor 2's swim stroke (`SpiderGait:Swim`) would fit better. Low |
| 17 | Walk | Done | `GaitPose` under about 8 studs a second | Nothing |
| 18 | Upright run | Done | `GaitPose`, `MartyAnim.NewRun` faded in by `gate` | Nothing. My rule "no upright run" is void |
| 19 | Small older beats | No longer there | None plays in a real run. `MartyF3.Scripted` is called only by the Studio command `L3:Scare=`. The client picks from `mimic`, `late`, `earshot`, `phones`; `mimic` shows a copy of a teammate, the rest are sound | Nothing |

**Corrections to my first version of this page (same day):** I wrote that the roof crawler is off. Only its hunt is off. I had left row 19 open; it is settled now.

### What is left, best effect first

**A. The crawl round the tank (`Wrap`).** It plays the old cycle: about 20 landings a second, 28 after he has found you, and hands and feet slide for a third of the way. Floor 2 has the answer in `Utilities.SpiderGait` (R105): hands and feet are planted and stay, one sound each, with a mode for round pillars. At the same speeds it gives about 15 and 17 landings a second with no sliding. A script change in `F3Moves`, no Blender. It is Ryan's side's script and a scene Ryan likes, so they agree first or do it themselves.

**B. Floor 4's red button ("He helps you", end of this page).** Nobody has built it: `MartyF4Core`, `Level4Floor` and `Config.Cinematics` have no commit after this plan was written (25 December, 6 PM). It waits for Chinmay's yes. It needs one body move and one more hand shape (flat hand, first finger out), made the way `art/r83/grip_hands.py` makes the gripping hand.

**C. Marty on the roof between hunts [UNCLEAR].** From the first job on, `MartyF3` puts him on the hall roof (`_SpawnOverhead`), 54 studs up, crawling at 5.5 studs a second, 12 when a torch finds him. `MartyF3Client` draws him there, because `Config.Level3.Scares.ShowMarty` is true and no scene is showing him. That goes against Ryan's words in R79: he crawls once a run, round the tank, "and nowhere else". It may be a leftover, or too dark to see. One look up in Play settles it. Question for Ryan's side, their script.

### Floor 2 (`SpiderGait`, `MartyF2Client`)

Nothing for B. He hunts at 17 studs a second with about 13 landings a second, planted. Swim, leap, pillar and pool rim are built in. His head follows you and his neck snaps to one side at uneven moments (R106). He gets upright walks from `F3Figure:Gait`. I judged this from the code only.

### Missing in git

Scripts on main load three modules without a guard, and main does not have them:

| Module | Loaded by | Where it is |
|---|---|---|
| `Config.BW3Stride` | `MartyF3Client` line 16 | On no branch. Probably only in Studio |
| `Utilities.BW3Motion` | `MartyF3Client` line 17, `MartyF3` line 25 | On no branch. Probably only in Studio |
| `Utilities.BlackWaterFilm` | `BlackWaterController` line 29 | Only on `claude/floor3-integration-e57fa4` |

A place built from git alone would have no Marty on Floor 3. Somebody with the Studio turn should copy the first two into git. I did not look in Studio.

### Smaller facts

- The baked poses are the same as on 25 December: `MartyF3Poses`, `MartyF4Poses`, `MartyScreamCurves` and `MartyDeathCut` have no change. New moves are made in script on top of them.
- The two look timers that count frames (`MartyF3Client` lines 676 and 950, on the lead's list) sit in `scareWindow` and `scareSweep`. Nothing starts those in a real run, so they need no fix.
- **Fingers:** Ryan's side bends them in the mesh (`MartyStages.GripHands`, R83; fists, R86). No finger bones needed.
- **Blender files:** not here, and no answer in their notes. For B an FBX of today's rig is enough.
- I had merged main (975a8b1) into this branch before the lead's "do not merge" came. That merge is pushed (63a13b8). I have not merged since.

**Not to do:** the old step 2 below (three lunges, run on all fours, turning heads). It would replace work Ryan ordered and watched.

Everything from here on is the plan of 25 December, kept for its targets and sources.

---

Step 1, 25 December 2026, evening. Order: `tasks/R67_order.md`. Nothing was changed in Studio, Blender or the scripts.

**How I judged:** from the scripts and from body heights measured in the baked poses. I have not watched any of this in the game. Every "wrong now" below comes from code. Where only a look in Play can settle it, it says [UNCLEAR].

## The short version

1. **Six of the seven new scenes can end the same way**, and so does the arrival. They all call one function, `pin` in `F3Scenes`: one frozen body pose, the face at arm's length for about half a second, then black. That is the repetition both owners feel.
2. **The pose in that hit is the wrong one.** It uses `S3`, which was made for leaning round a corner: one hand is up at 5.7 studs for a wall that is not there. He does not reach, push off or arrive. He appears 3.4 studs away and slows down over the last 1.4 studs.
3. **The crawl is far too fast for his arms.** One cycle covers 2.65 studs. At 30 studs a second his hands and feet land 45 times a second, so the eye sees a blur, not a man on all fours.
4. **No Floor 3 move is a real clip.** All of them are 35 baked poses (12 for the floor crawl, 12 for the ceiling crawl, 11 single poses) that a script blends, turns and slides.
5. **First three to finish:** the lunge (three different ones), the run on all fours, the turning heads at the arrival.
6. **Floor 4's red button:** a hand comes over your shoulder and presses it with you. See the end of this page.

## How he is moved today

| Part | What it does | Real clip? |
|---|---|---|
| `Config.MartyF3Poses` | 35 poses baked in Blender: `C1` to `C12` floor crawl, `K1` to `K12` ceiling crawl, `KI1`, `KI2` hanging, `Land`, `D1`, `D2` head down, `S1` to `S3`, `U1`, `H1`, `W1` | Poses only, no timing |
| `F3Figure` | A copy of him for the scenes. Blends two poses in a straight line, turns single joints, places the body | No |
| `F3Scenes`, `F3OldShift`, `F3Beats` (Climber, Swimmer, Hush) | Move that copy with script timing | No |
| `F3Beats.GasMan` | Not Marty: a black copy of your own character that follows you one second late, then lifts an arm | No |
| `MartyF3Client` | The real hunt. Adds breath, chest and head follow, looks, a landing dip (`MartyRig`) | No |
| `MartyAnim` | Smooth curves through key poses: door bang, scream, Floor 4 run layer. Floor 3 uses only the scream, through the death cut | Closest to a clip; the scream's timing comes from Blender curves |
| `Anim_Idle` in the talking Marty | The only real clip in the game. He does not stand on the Floor 3 landing any more | Yes |

**Limits of the body.** 16 body bones and 23 face bones. **No finger bones**: a hand can bend at the wrist, but it cannot grip, spread or curl.

### Crawl speed, worked out from the script

| Where | Studs a second | Cycles a second | Landings a second | Screen frames per cycle at 60 fps |
|---|---|---|---|---|
| Search | 9 | 3.4 | 14 | 18 |
| Hunt | 15.5 | 5.9 | 23 | 10 |
| Ceiling scene | 15 | 5.7 | 23 | 11 |
| Climber on the roof | 21 | 7.9 | 32 | 8 |
| Hatch rush | 26 | 9.8 | 39 | 6 |
| Gas rush | 30 | 11.3 | 45 | 5 |

Each landing also plays a step sound, so the sound is a rattle for the same reason. The target is 2 to 3.2 cycles a second at every speed, with a longer reach instead of faster hands.

## Rules for every final animation

These come from how people see movement and from what worked elsewhere. Links are in the last section.

1. **One wrong thing at a time.** The base must be a believable heavy man. Then one thing breaks: a stop, a joint, a speed. If everything is wrong he reads as a broken doll. The Alien: Isolation team found that too much sway looked human and too much tiptoe looked like Nosferatu. They wanted slow and awkward, then smooth and fast, and never rushed.
2. **Stops are dead.** No settling, no breath, for 0.2 to 1 second. Then he leaves without a wind-up. Stillness is what makes the next move a shock.
3. **The face arrives first and then holds still.** The brain reacts to a frightening face in under a tenth of a second, from big dark shapes, not detail. So eyes and mouth must be readable at once, and the face must not shake while it is being read.
4. **What comes at you must speed up, not slow down.** People judge a threat that grows in view as arriving sooner than it does. Easing out at the end throws that away.
5. **Head and body disagree.** The head locks on you while the body works under it. Or the head turns and the feet never move.
6. **Joints pass the limit once, not all the time.** A neck turns about 80 degrees. The moment it passes that is the scare.
7. **Hands touch real things.** Palm on the floor, on the rim, on the rung. A hand in the air or sliding kills it.
8. **No two endings alike** in one run. Every clip below has its own ending.

## Every Floor 3 animation

Grade now: 1 = a placeholder, 5 = finished. "Order" is the order of work.

| # | Animation | What it is for, and when | Wrong now | Works elsewhere | What it should be | Grade | Order |
|---|---|---|---|---|---|---|---|
| 1 | **Lunge into your face** | The hit. Gas, Pool, Breaker 3, Hatch, Ceiling, Behind, arrival. Feeling: too late | One pose (`S3`, a corner lean) for all of them. No approach, no hands. He slows down as he arrives. The face shakes and swings the whole time | Exorcist III: long calm, then one move | Three different lunges, 0.55 to 0.9 s | 1 | **1** |
| 2 | **Run on all fours** | The hunts, the last run to the lift, the rushes out of the gas and the hatch. Feeling: it is faster than me and it is not tired | 23 to 45 landings a second, a blur. One gait for every speed. The chest stays at 1.68 studs through the whole cycle, to the hundredth, so he has no weight | Alien: Isolation: low body, arms back, never rushed | Three gaits: creep, run, charge | 2 | **2** |
| 3 | **Head turn, back to you** | The first thing on the floor. Feeling: they all heard me | All seven turn 166 degrees in the same 0.55 s with a soft stop. Seven copies of one move | Ringu: movement that runs the wrong way | Six snap in a wave, the middle one turns late and slowly | 2 | **3** |
| 4 | Ceiling crawl | Small rooms and the lab. Feeling: it was above me all the time | Same blur (23 landings). It is the floor crawl turned over, with the same body heights: he pushes off the slab where he should hang from it | Hereditary: he is there before you notice | Rushes of 2 to 3 reaches with dead stops, body hanging off the arms | 2 | 4 |
| 5 | Ceiling spin | He stops in front of you and turns round. Feeling: it knows where I am | The whole body turns like a plate on a pin while the hands walk on the spot | An owl: the head first, then the rest | Head turns first and stays on you, hands walk the body round under it | 2 | 5 |
| 6 | The catch | He has you. Feeling: helpless | Plays Floor 4's older standing neck hold, though he was on all fours a frame before. Its timeline is 4.5 s, Floor 3 lets go after 3.6 s. In the code, crewmates get only a crouched Marty beside a frozen player [UNCLEAR how it looks] | The quiet version of Floor 4's roar, on purpose | His own catch, on the ground, without a scream, 3.4 s | 1 | 6 |
| 7 | Rising out of the pool | Third filter. Feeling: it was under the thing I was working on | The standing pose slides up 6.6 studs like a lift, arms at his sides, no hand on the rim | Ringu: the climb out is the scare | Eyes only, wait, two hands on the rim, shoulders, head last | 1 | 7 |
| 8 | Coming up the ladder | After the bypass. Feeling: trapped above it | The floor crawl stood upright. Hands miss the rungs. Speed depends on the frame rate: half as fast at 30 fps | The hand over the edge before the face | Hands on real rungs, uneven beat, head after both hands | 1 | 8 |
| 9 | Drop and landing | Start of a hunt. Feeling: it is down here now | 54 studs in 0.55 s, then a dip of only 9 degrees. No weight | A cat: twist late, land on all four, freeze | Late twist, chest almost to the floor, dead stop, head up last | 3 | 9 |
| 10 | Search | He lost you. Feeling: do not breathe | Looks are good (uneven, head first). The body still rattles at 14 landings a second and never listens | Alien: Isolation: slow, awkward, calm | Creep gait, stops with one hand in the air, ear to the floor | 3 | 10 |
| 11 | Climbing the wall | Far across the hall (Climber), and leaving after a hunt | Floor crawl turned upright. After a hunt he rises 54 studs in 1.6 s with 2.6 cycles where about 20 would be needed: he flies | A spider: three points hold, one moves | Three hold, one reaches, rushes of 3 reaches, look back over the shoulder | 2 | 11 |
| 12 | Standing in the gas | The fumes clear. Feeling: how long has it been there | One frozen pose. Head tilts on a smooth curve | Exorcist III: a still frame you have to search | Stands with his weight wrong, one shoulder low, no breath | 2 | 12 |
| 13 | Head tilt | Gas, Glass, Pool, breaker. Feeling: it is thinking about me | The same 22 to 30 degree lean in four scenes, soft in and soft out | A dog that hears a sound | Two ticks and a stop. Used at most twice a run | 2 | 12 |
| 14 | Idle, crouched and hanging | Between moves in a hunt, and on the slab | Breath, a rare twitch, a roll of the head: fair | Same | Keep. New base poses to match the new gaits | 3 | 13 |
| 15 | Swimming under the water | Beds, from the walkway. Ryan likes it: keep the idea | Floor crawl turned over. Palms press well, legs crawl where they should trail | A crocodile: the body does nothing, the tail does the work | Palms on the surface as now, legs trailing, face always toward you | 3 | 14 |
| 16 | Swimming through the air (Hush) | Time stops in the hall. Feeling: a dream you cannot leave | Floor crawl in the air with a pulse in the speed | Astronaut, diver | One slow stroke, long glide, roll over at the end | 2 | 15 |
| 17 | Walk | Steps behind you (Behind), a figure crossing far off | Floor 3 has no upright walk. You only hear steps | It Follows: one person walking straight at you | Level head, dead arms, one step a second | none | 16 |
| 18 | Upright run | Not needed here. It is Floor 4's | None on Floor 3 | | Do not build it: on Floor 3 he is on all fours | none | no |
| 19 | Small older beats | Corner, closet, bed, window, fingers, dust, stairs, beam, reflection | One held pose each, some with breath and a head turn | | Repose last, only the ones the lead's scare plan keeps | 2 | 17 |

## The targets in detail

Times are seconds from the start of the clip. "Dead" means no bone moves at all.

### 1. The lunge, three of them
**A, from the floor** (gas, hatch). 0.65 s.
- 0.00 to 0.10: chest drops, both palms flat, elbows high. The head does not move and stays on you.
- 0.10 to 0.28: he drives off. The head travels in a straight line to your eyes and keeps speeding up. The body trails behind it.
- 0.24 and 0.29: the palms come past the left and right edge of the view, not together.
- 0.28: dead. Face 2.1 studs away, level, eyes on yours.
- 0.28 to 0.42: only the jaw moves, down past where a jaw stops.
- 0.50: the head tips 20 degrees in two frames. 0.55 black.

**B, from above** (ceiling). 0.7 s. He lets go with the arms and hangs from his feet. The face comes down into the top of the view, upside down, and stops when his eyes are level with yours. His mouth is where you look for eyes. Arms arrive 0.12 s late and hang past his head. Mouth stays shut. Dead for 0.35 s, then he is pulled up out of the view in 0.08 s. No black.

**C, already there** (Behind, breaker). 0.9 s. You turn and he is bent down to your height, head lying on its side. He does not move for 0.35 s and he is not looking at you. Then only the eyes go to you, in two frames. 0.2 s later the lamp goes. No scream: a breath.

Pool gets its own ending (7). My advice to the lead: at most three lunges a run, each one once.

### 2. The run on all fours
| Gait | Speed | Studs per cycle | Cycles a second | How it looks |
|---|---|---|---|---|
| Creep | 9 | 4.5 | 2.0 | Belly low, one limb at a time, shoulder blades rise above the head |
| Run | 13 to 15.5 | 5.8 | 2.2 to 2.7 | Hands, then feet. The back bends and stretches. Head level |
| Charge | 26 to 30 | 9.4 | 2.8 to 3.2 | All four off the floor once a cycle, feet land in front of the hands |

- The head stays on you like a camera on a stand. It does not bob with the chest.
- One arm lands turned inward, always the same one. That is the one wrong thing.
- Turning: head first, then the chest, then a hand slides out to brake.
- Starting takes one push of 0.12 s, never a fade from standing.
- Landings fall to 8 to 13 a second, so each hand can be heard.

### 3. The turning heads
Ryan's length stays (4 s for the scene, first dark at 1.15).
- Every man stands a little differently: weight, shoulder height, how far the head hangs. They breathe out of step.
- 0.35: six heads snap round, 0.10 s each, in a wave of 0.18 s from left to right. Shoulders follow 0.12 s later. Hands and feet never move. Dead.
- 0.75: the middle man, who has not moved, starts to turn. Constant speed, 120 degrees a second, no soft start.
- 1.15: the dark cuts him off half way. You never see him finish. He is the one who has your face later.

### 4 and 5. Ceiling crawl and spin
- He hangs from his palms and the balls of his feet: arms nearly straight, chest sagging to about 2.4 studs from the slab (now a fixed 1.68), lower when a hand lets go, head bent back toward you.
- Rush of two or three reaches (5.8 studs a cycle, 2.6 cycles a second), dead for 0.55 s right over you, one hand half way to its next hold.
- Spin, 0.7 s: the head turns first and passes the limit of the neck (120 degrees in 0.15 s), then waits. The hands walk round in four placed steps. The feet cross over last. The face stays on you all the time.

### 6. The catch, Floor 3's own
Floor 4 roars. This one is quiet, so the two never feel alike. 3.4 s, inside Floor 3's 3.6.
- 0.00: he takes your legs. The view goes down to the floor in 0.25 s and looks up.
- 0.30: he is over you on all fours, a palm on each side of your head. Dead for 0.5 s.
- 0.80 to 2.00: the head comes down slowly, on a neck that is a little too long. It stops 1.6 studs away. He smells you: two short breaths.
- 2.00: the head tilts in two ticks. He smiles late, after the head has stopped.
- 2.70 to 3.10: he lifts one hand off the floor and lays the palm over your eyes. Black comes from the hand.
- Crewmates see the same thing from outside: you on your back, he over you. No blood, no wound.
- The floor rule "nothing moves the camera in a chase" is about the chase. The catch already owns the view on every floor, but the lead should confirm this one.

### 7. Rising out of the pool
3.2 s. 0.0 to 0.8 the top of the head comes up to the eyes. Dead for 0.9 s, only water runs. 1.7 the left palm slaps on the rim, 2.1 the right one, further along than it should be. 2.1 to 2.8 he lifts himself: elbows go higher than the shoulders, shoulder blades first, the head hangs and drips. 2.95 the head comes up in three frames. Ending: he does not lunge. He stays there, dead, until you step back, then slides under without a splash.

### 8. The ladder
1.8 s, then the charge. Hands land on real rungs: short, short, long. First one hand comes over the edge and lies flat. 0.35 s of nothing. Then the second. Then the hair, then the eyes. He looks at his own hand first, then at you. The elbows fold out over the edge and he goes straight into the charge from the same hand, no jump between clips. Rung height must be measured in Studio first.

### 9. Drop and landing
- Fall 0.55 s: he lets go with the hands first, so the head comes down first. Limbs spread. The twist happens in the last third.
- Landing: palms, then feet, two frames apart. The chest sinks from 1.5 to about 0.7 studs above the floor in 0.10 s, the head whips down.
- Dead for 0.35 s with the face down. Then the head alone comes up, 0.12 s. Then he goes.
- The server gives the drop 0.9 s now. This needs about 1.3 s.

### 10. Search
Creep for 1.5 to 3 s, then stop with one hand in the air for 0.6 to 1.2 s. Every third stop he lays the side of his head on the floor and listens for 1.5 s. A noise: the head is there in three frames, the body follows 0.3 s later. Keep today's uneven looks.

### 11. Climbing the wall
Three limbs hold while one reaches, 0.16 s a reach, rushes of three reaches, dead for 0.6 s. In one stop per climb he looks back over his shoulder past the limit of the neck. After a hunt he must go to a wall or a column first, or leave through the dark. Straight up through the air cannot be saved by a clip.

### 12 to 17, short
- **Standing in the gas.** Weight on one leg, the other knee locked, one shoulder 6 degrees low, hands turned palm back. No breath at all. When he starts to run, he falls forward onto his hands and lands in the charge.
- **Head tilt.** 12 degrees in two frames, 0.25 s dead, 14 more degrees in two frames, dead. Eyes stay level on you while the head tips.
- **Idle.** Breath only when you are further than 20 studs. Closer: nothing moves.
- **Swimming under water.** Today's palms and rings stay. Legs trail and drift. The face is turned toward you, not ahead.
- **Swimming in the air.** 2.4 s a stroke: 0.7 s pull, 1.7 s glide. He rolls over in one glide, and the hands drift past the face before it stops.
- **Walk.** One step a second, 2.4 studs a step. Head level to within 0.05 studs. Arms hang and do not swing. Heel first. He never turns his head while he walks.

## Real clips from Blender, and how they get into Roblox

**Made as full clips in Blender:** the three lunges, creep, run, charge, ceiling rush, spin, the catch, pool, ladder, drop with landing, wall climb, the listening stop, the air stroke, the walk, and the fall from standing into the charge. **Stay in script on top of the clips:** where he looks, breath, tilt, the wave through the seven heads, leaning into turns.

**Route, no upload needed.** This is how the scream's timing already gets into the game:
1. Animate on the Marty rig in Blender with the floor, wall, rim or ladder standing in, and the player's camera at the right height.
2. A script bakes every bone, keeps only the keys that are needed (error under half a degree) and always keeps the first and last frame of a stop.
3. It writes one Luau file per clip in `Config` (a new folder, `MartyF3Clips`). Same bone format as `MartyF3Poses`.
4. `F3Figure` and `MartyRig` get one new function: play clip X at time t. The scenes keep their own clock. Looks and breath go on top as today.

Why this and not Roblox animation assets: FBX clips do not come through Open Cloud. An uploaded animation needs a hand import, a publish and the right group, and it would load late. Our own files arrive with the scripts, live in git and need no permission. `KeyframeSequence` objects inside the model, like `Anim_Idle`, would work too, but they can't be reviewed in git.

**Two things to settle before the first clip:**
- **The source files are missing here.** The pose file says it was baked from `BW_MartyF4.blend` with `marty_f3_gen2.py` and `marty_f3_scare.py`. None of them is in the vault's Blender folder, in `Downloads/BlackWaterModels`, in the main folder's `art` or `tools`, or in git. They are probably on Ryan's PC, and so is the source of the new arms from 25 December. We have `BW_Marty_M6.blend`. If Ryan cannot send the files, I start from M6 and first check that its rest pose matches the rig in the game.
- **Fingers.** Lunge A, the pool, the ladder and the catch show hands from close by. My advice: three finger bones per hand (thumb and two finger groups), with a new skin import. That needs the lead's OK and a Studio turn. Without it I pose the wrists and keep the hands at the edge of the view.

**Checks before the lead sees a clip:** a planted hand or foot drifts less than 0.05 studs. A stop has zero movement. No bone turns more than 10 degrees in one frame, except in a snap that is meant. The loop has no jump. It looks the same at 30 and 60 fps. A picture strip shows old above new from the player's eyes, not from the side.

**What the lead's files have to change** (`F3Scenes`, `MartyF3`, not mine): call three different lunges instead of one `pin`. In `Hatch` the climb advances by 1/60 per frame, so it runs at half speed at 30 fps. The "you have seen him" counters also add 1/60 per frame, so on a slow phone he stays about twice as long. Longer drop (1.3 s). A wall or a dark exit after a hunt.

## Floor 4: the body for the big red button

**What Floor 4 already has:** a head from the top of a door, breath behind you, a cracking neck, flashes with a face, the slow-motion lift, the roar. Nearly all of them are a face that looks at you from the front. So this one is not.

**"He helps you."** 3.0 s, seen from your own eyes at the console. The view is never moved.
- 0.00: you press RESTART. Nothing happens. The button is only half way down.
- 0.50: the lamps drop. Only the button still glows red.
- 0.70 to 1.60: a hand comes over your right shoulder from behind, close to your face, slowly. First the fingertips, then the wrist with the watch, then the sleeve. It does not hurry and it does not look for the button.
- 1.60: it stops dead one finger above the button. 0.30 s.
- 1.90: it presses the button all the way down. Clunk. The screen lights up.
- 1.95: that light shows his face beside yours, at your shoulder, cheek to cheek. He is not looking at you. He is looking at the button, pleased with the work.
- 2.45: only the eyes move to you. Two frames. That is the hit.
- 2.65: arm and face go straight back out of the view in 0.10 s, the way they came. The core starts to hum. Behind you: nobody.

Why it should work: he is close but busy with something else, so you see him before he sees you. The hand tells you first, and the face proves it. The eyes are the smallest move in the game and the last one. It fits the story: he is the supervisor, and he checks your work.

**For session E:** one clip, right arm, chest, head and eyes, placed from the camera at the button. If the player turns round early, he leaves at once (last step). The restart cutscene plays later, when the bar is full, so the two do not touch. A second version for later runs: the hand lies on the button already when you reach for it.

## Sources

Read on the page itself:
- [Alien: Isolation, the animators on the creature](https://blog.playstation.com/archive/2014/10/07/creative-assembly-brought-iconic-monster-life-alien-isolation): sway, tiptoe, awkward when slow, never rushed.
- [Alien: Isolation 2, unused moves where the alien looks at you](https://techradar.com/gaming/alien-isolation-2s-xenomorph-has-animations-initially-designed-for-the-first-game-but-the-team-didnt-have-the-technology-at-the-time-to-use-them-but-now-the-alien-is-even-more-responsive-and-reactive).
- [Ringu: walked backwards, film reversed](https://www.denofgeek.com/movies/ringu-the-ring-best-moment/).
- [Hereditary: why people miss the figure on the ceiling](https://creepycatalog.com/why-you-can-miss-annie-on-the-ceiling-in-hereditary-according-to-a-psychologist/), also on It Follows.
- [SCP Containment Breach: fear by taking control away](https://fistfulofwits.com/2013/04/23/design-elements-in-horror-scp-containment-breach/).

Title checked, content only from a search summary, so treat as a pointer:
- [Threat modulates perception of looming visual stimuli](https://pubmed.ncbi.nlm.nih.gov/23058796/): threats seem to arrive sooner.
- [A fast pathway for fear in human amygdala](https://pubmed.ncbi.nlm.nih.gov/27294508/): reaction to fearful faces after about 74 ms.
- [Jerk and how much people like a moving hand](https://pmc.ncbi.nlm.nih.gov/articles/PMC7500322): links jerky movement with illness.
- [The Exorcist III hallway](https://www.slashfilm.com/572812/exorcist-iii-jump-scare/): long still shot, then one move.

My own judgement, no source: all lengths and key times on this page, the 80 degree neck limit as a round number, the animal comparisons. I found no study that tests horror animation directly, and nothing useful from the makers of DOORS, The Mimic or Pressure. The lead's research on games may fill that gap.

Earlier work this builds on: `tasks/research/R51_animation.md` (limits, clip routes), vault `Art Pipeline/Rig Posing and Open Cloud Import.md`.

## Go on here (step 2)

Starts Monday 28 December after 4 PM, or on Chinmay's word in this session's chat.
1. Ask the lead: Ryan's Blender files, fingers yes or no, the quiet catch yes or no.
2. Check the rig: M6 against the rig in the game (bone names, rest pose, arm length).
3. Write the bake script and the player function, test them on one old pose.
4. Lunge A, then B, C. Strip to the lead. Then run and charge, then the heads.
5. The Floor 4 button body right after these, so session E can start.
One Blender at a time on this PC. Nothing goes into Studio without the lead's word and the Studio turn.
