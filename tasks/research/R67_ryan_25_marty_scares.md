# Dec 26: Marty's scares on Floor 3 (Ryan's 25 ideas + new research)

Ryan's 25 ideas were made with Gemini. The full chat is in Ryan's vault. Each idea was checked against the scripts in git on 26 December. **Nothing here is built yet.**

## The short version
1. **It feels repetitive because of the endings.** Floor 3 has 7 kinds of scene (`F3Scenes`). Six of them can end with the same thing: his face in the middle of your screen, then black. (The older beats, such as the swimmer and the climber, end in their own way.) New ideas with that ending would feel old by the second one.
2. **So every scare gets its own ending.** His face fills the screen at most once a run.
3. **Eight of the 25 are worth building or changing first:** 21, 1+3, 11, 4, 14, 22, 25. (Corrected: 5 and 13 are already in the game.)
4. **A run never plays them all.** It picks from them, so the next run is different.

## All 25 ideas
**Build** = new and worth it. **Change** = we have something close, so improve that one. **Later** = good, but needs new animation, models or a voice. **Skip** = the reason is given.

### Water and tanks
| # | Idea | Answer | What to do |
|---|---|---|---|
| 1 | Algae Breach: bursts out, grips the rail, slips under | **Change** | `Pool` does this, but ends with the face. New ending: two wet hands close on the rim beside yours, he looks at you, and he sinks again |
| 2 | Floating Decoy: a figure face down in a tank | **Change** | A floating body is too much for 13+. Make it an empty works jacket. Next time you look it is gone, and a wet trail goes up the wall |
| 3 | Draining Reveal: he appears as the water drops | **Change** | Join it with 1. The water goes down and he was standing in it the whole time, with his back to you |
| 4 | Splash Behind You: only ripples when you turn | **Build** | Cheap and quiet. Nobody is ever there. Once a run |
| 5 | Submerged Chase: he follows your steps under water | **Have it** | Corrected: `Swimmer` already does this. Leave it as it is |

### Pipes and ceiling
| # | Idea | Answer | What to do |
|---|---|---|---|
| 6 | Dust-Drop Cue: drips, then he is above you | **Change** | Use it as the warning for `Ceiling`: drops land in front of you before anything else. A `dust` beat already exists |
| 7 | Pipe Slide: slides down a pipe, stops above the floor | **Later** | Needs a new animation |
| 8 | Rafter Silhouette: crosses a work light | **Change** | `Climber` crosses the roof. Send him past a lit lamp so you see his outline. A giant moving shadow costs too much on phones |
| 9 | Bent Pipe: something big moves inside a duct | **Build** | Sound first: a scrape goes from your left to your right inside the pipe, and the bolts tick as it passes. Bulging metal comes later |
| 10 | Ceiling Vent Peek: eyes and fingers | **Skip** | `fingers` and Floor 4's head-from-the-top already do it. No glowing eyes on him |

### Walkways and floor
| # | Idea | Answer | What to do |
|---|---|---|---|
| 11 | Under-Grate Slam: hits the walkway from below | **Build** | On the UPPER WALKWAY. The grating jumps, the camera does not. You see his palms between the bars, then nothing |
| 12 | Railing Scuttle: along the outside of the rail | **Later** | Very good, but his crawl has to be fixed first |
| 13 | Wet Footprints: they lead to a dead end | **Have it** | Corrected: already a filler (`F3Beats.Fillers`, F1) |
| 14 | Ladder Ambush: he is on the ladder below | **Change** | `Hatch` is this, but it did not play when Chinmay's agent tested it: a cutscene blocks it. Fix that first |
| 15 | Corner Lunge: swings off the door frame | **Skip** | Too close to Floor 4's door scare |

### Steam and light
| # | Idea | Answer | What to do |
|---|---|---|---|
| 16 | Steam Reveal: he stands there when it clears | **Change** | `Gas` is this, but then he runs at you. New ending: he stays still, and the fan blows the steam through him. Blink and he is gone |
| 17 | Strobe Freeze: closer with each red flash | **Skip** | Flashing light is a safety risk, and Floor 4 has its version. `Glass` does it with slow dips |
| 18 | Eye-Wash Blind: water in your eyes | **Skip** | Taking the screen away annoys people. Use the station another way: it runs by itself in an empty room |
| 19 | Glass Slam: flat against the booth window | **Change** | Keep the calm grey face in the booth. Add soft taps before you see him. No slam |
| 20 | Barrel Hide: shoves a drum over | **Later** | An old `drum` beat exists. Best as a trick: the drum rocks, you look, and it is empty |

### Jobs, sound, mind
| # | Idea | Answer | What to do |
|---|---|---|---|
| 21 | Valve Lock-In: footsteps while you crank | **Build first** | The best of the 25. See below |
| 22 | Spotlight Betrayal: a friend's torch wakes him | **Build** | The best one for a crew. See below |
| 23 | Intercom Static: a voice lures you | **Later** | Needs a recorded voice, and Marty has no radio lines on this floor now. The two-tone chime alone can come sooner |
| 24 | Head-Tilt Stop: freeze, twitch, burst | **Change** | Not a scare but a way to move. Give it to his hunts and his crawl |
| 25 | Fake Retreat: gone, then his arms come back | **Build** | Only at the floor drain by filter 4, once a run. The arm feels around the floor, does not find you, and goes back |

### Also in the chat, before the list
- **Reflection:** he is behind you in dark water, but not when you turn. Good, but Roblox water does not mirror players. It would need a fake, so **later**.
- **Clinging to a wall:** still until your light touches him. Joined with 22.
- **Crawling round the tank rim:** later, with 12.
- **Shift manager watching from far away:** good as a quiet one. He stands, he watches, he steps back into the dark.
- **Agitator shadow:** same cost problem as 8.

## Five to build first, and one we have
Seconds and distances are our starting guesses, to be tested.

**A. Valve Lock-In (21).** *Dosing or Bypass, any crew size*
- **Build:** you crank. After a third of the turns, wet steps start far behind you. They only move while the wheel turns.
- **Hit:** near the end they are right behind you. You stop, and they stop. No scream and no face.
- **After:** turn round and there is nobody, only two wet prints behind your own feet. If you never turn, you hear one breath, and the steps walk away.
- **Why it works:** the player decides. The job itself brings him closer.

**B. He was in it all along (1+3).** *Third filter*
- **Build:** the water drops. The top of a head shows, then shoulders, his back to you. He does not move.
- **Hit:** the water stops. His head turns. Both hands land on the rim next to yours.
- **After:** he lets go and slides back under. The rim stays wet.

**C. Under the grating (11).** *Upper walkway*
- **Build:** something keeps pace below you, a light ticking on the pipes.
- **Hit:** one huge bang under your feet. The plate jumps and drops back. Palms on the bars for half a second.
- **After:** ten seconds of nothing. Even the ticking has stopped.

**D. The one under the water (5).** *Already in the game as `Swimmer`, nothing to build*
- A pale shape keeps your speed. You stop, it stops. You go back, it goes back. Then it goes deep and never comes up.
- No hit at all. This is the quiet one people will talk about.

**E. Do not shine on him (22).** *Hall, two or more players*
- **Build:** he hangs flat on a far wall. Nothing points at him.
- **Hit:** a torch finds him. His head turns, but **to the other player**, not to the one with the light.
- **After:** he goes up into the dark. One player says "he looked at YOU".
- Everyone must see the same thing here, so the server runs it. Solo: he looks at the door you came in by.

**F. Hands on the ladder (14).** *Hatch*
- It is already built. Let it wait until the cutscene is over, and give it a new ending: he stops one rung below you and only looks up.

## One run
The limits are from the R67 plan: at most 3 loud hits, 3 hunts plus the last run, 4 to 6 quiet ones, and 90 seconds between a loud hit and the next loud thing.

| Part | Quiet, pick from | Loud, pick from |
|---|---|---|
| Dosing, Vent | steps at the valve (A), wet prints (13, exists) | steam (16) |
| Samples | taps on glass (19), scrape in the pipe (9) | none: his hunt comes here |
| Beds, Filter 4 | under the water (D, exists), splash (4) | out of the filter (B), grating (C), drain arm (25) |
| Power | on the wall (E), watching from far away | none: he drops from the roof here |
| Bypass, Lift | the booth face | ladder (F), then the last run |

Rules for the picker:
- Never two with the same ending in one run.
- Never two in a row from the same direction (behind, above, below, in front).
- Leave out about one in five, so nobody can learn the list.
- A scare is only used up if the player really saw or heard it.

## What the research says
New since the Dec 13 research in Ryan's vault. "For us" is our own conclusion.

- **The unseen water monster is still one of the scariest.** Amnesia's is only splashes. The first meeting teaches you that water means danger, and after that every flooded room is scary by itself. ([USgamer, Thomas Grip](https://www.usgamer.net/articles/monster-of-the-week-water-lurker-kaernk-amnesia-the-dark-descent-frictional-games-interview))
  - *For us:* teach it once with D or 4, and the other tanks do the work for free.
- **Hear it long before you see it.** Subnautica does this, and players cannot tell where the sound comes from. ([Game Studies](https://gamestudies.org/2301/articles/evans))
- **Sounds that come closer get more attention than sounds that go away.** Several lab studies found it, and rising sounds are also rated as more negative. Whether it is a true danger reflex is still argued. ([PMC4520611](https://pmc.ncbi.nlm.nih.gov/articles/PMC4520611), [PMC7612677](https://pmc.ncbi.nlm.nih.gov/articles/PMC7612677))
  - *For us:* steps should come closer in distance, not only get louder. That is why A works.
- **A busy mind jumps harder.** In a study with 60 people the body reacted more to a jump scare when the task was harder, but people did not *say* they were more scared. ([ACM 3611021](https://unpaywall.org/10.1145%2F3611021))
  - *For us:* hit during a job, not in an empty corridor.
- **Creepy means "I am not sure it is a threat".** A clear danger is frightening, an unclear one is creepy. ([KQED on McAndrew](https://kqed.org/science/1110262/what-makes-us-creeped-out-one-scientist-explains), [BPS](https://www.bps.org.uk/research-digest/psychology-who-we-find-creepy-and-why))
  - *For us:* he looks, he copies, he waits. Attacking ends the creepy part.
- **Meetings with a monster turn "same-y".** Saturnalia's testers felt it too. The fix was meetings where it does nothing: it passes a window, or stands at the end of an alley. It also stays away right after a death. ([Game Developer](https://www.gamedeveloper.com/design/the-enduring-horror-of-monster-encounters-in-saturnalia))
- **Dead Space cut its scares.** Early versions had about four times as many enemies and jump scares. ([Den of Geek](https://www.denofgeek.com/games/silent-hill-resident-evil-scary-horror-games/))
- **Haunted houses have about 14 kinds of scare,** such as from above or below, following you, a distraction far away with the hit close by, and just appearing next to you. ([Inside Universal forum](https://forums.insideuniversal.net/goto/post?id=925781), a fan's list) We mostly use one: sudden, in front, face.
- **Wait until they start to turn.** A haunt actor's advice: do not strike the moment you are behind somebody, strike as they turn. ([Hauntworld](https://www.hauntworld.com/hauntworld/viewblog/learn-how-scare-and-develop-a-character-for-professional-haunted-house-acting))
- **Split the crew's eyes.** Dead Space 3 gave its two players different things to face. ([Digital Trends](https://digitaltrends.com/?p=415261)) That supports E.
- **Weak evidence, do not lean on it:**
  - "Good scares use misdirection": a small eye-tracking test with 3 people mostly did not find it. Viewers watched faces. ([Aarhus](https://cc.au.dk/recreational-fear-lab/blog/view/artikel/boo-aaah-an-investigation-of-where-our-attention-is-guided-during-a-jump-scare-sequence-1))
  - "Jerky movement is creepy": studies disagree, and one that varied movement step by step found no uncanny valley. ([Perception](https://journals.sagepub.com/doi/10.1068/p6900)) Test 24 by eye.

## Limits that stay
- 13+: no gore, no drowned bodies, no white flashes, at most 3 darks a second.
- No camera shake from his steps or the heartbeat. No torches going out. No bars.
- No rock sounds. No text that gives him away.
- He is drawn on each player's own screen, except E.

## For Ryan and Chinmay to decide
- **May he run at you in a scare?** On 23 November Ryan said never. The scenes from 25 December (`Gas`, `Hatch`) do it. This plan follows the November rule: he runs only in hunts.

## Who builds it
`F3Scenes`, `MartyF3`, `Level3Floor` and `Config.Level3` belong to the lead of R67 (Chinmay's agent), who starts there on Monday 28 December. This list goes into that plan. Do not build beside it.
