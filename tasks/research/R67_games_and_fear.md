# R67 part A: what keeps people in a horror game, what scares them, and our plan from it

Lead, 25 December 2026. Evening research from articles and papers, not from sales data. "Fact" has a source. "Our call" is the lead's judgement, to be tested with real players.

## What the games like ours do
| Game | What it does (source) | What we take (our call) |
|---|---|---|
| Lethal Company | A plain job with rising stakes (the quota); voice that fades with distance makes both tension and comedy ([gaming-st.com](https://gaming-st.com/pc-games/coop-horror-games-2026/)) | The job stays real and understandable. Fear comes from being split up during the job. |
| REPO | Failing is funny and never the same twice ([gaming-st.com](https://gaming-st.com/pc-games/coop-horror-games-2026/)) | Let the crew cause trouble for each other (noise, a slammed door), so every round makes a story. |
| Phasmophobia | Patience beats running ([gaming-st.com](https://gaming-st.com/pc-games/coop-horror-games-2026/)); its success opened the genre ([PC Gamer](https://www.pcgamer.com/games/horror/one-the-the-best-parts-of-phasmophobias-success-is-the-new-wave-of-co-op-horror-games-there-was-nothing-now-theres-obviously-quite-a-lot/)) | Reward the player who listens and looks. |
| DOORS | A sound or a picture warns before most dangers ([DOORS wiki](https://doors-game.fandom.com/wiki/List_of_Entities)); patterns you can learn | Every hunt has one honest sign you can learn. A death feels like your own mistake. |
| Alien: Isolation | A director measures how much pressure the player had and sends the hunter away at the peak; the hunter never cheats ([Game Developer](https://www.gamedeveloper.com/design/the-perfect-organism-the-ai-of-alien-isolation)) | One budget for all scares and hunts together, per crew. |

## What people and fear research say
- Enjoyment peaks at a middle amount of fear. Too little is dull, too much is unpleasant ([Andersen and others 2020, 110 visitors of a haunted house](https://pmc.ncbi.nlm.nih.gov/articles/PMC7734554)).
- A repeated shock stops working: people get used to it ([Popular Science](https://www.popsci.com/science/why-jump-scares-are-effective/)). Tension before it makes the same shock stronger, and silence is a way to build it ([Slate](https://slate.com/culture/2021/10/how-jump-scares-work-and-how-to-tolerate-them.html)).
- Films use about one jump scare in ten minutes. Close to 80% of haunted house visitors smiled or laughed right after one: the relief is part of the fun ([Popular Science](https://www.popsci.com/science/why-jump-scares-are-effective/)).
- A jump scare hits the body harder or softer depending on how hard the task in your hands is (ACM study with 60 players, [10.1145/3611021](https://unpaywall.org/10.1145%2F3611021)). So the job itself is our tool.
- No source gave a tested "best number" of scares. Ours below is a start, not a law.

## Why ours feel repetitive (read in the scripts, main of 25 December)
1. **One ending for everything.** Nearly every scare on Floors 3 and 4 goes through the same function (`Fear.Scare`): he appears, shows the face, one scream out of six, the same body blow, gone.
2. **Too many.** One Floor 3 run can hold 9 scenes tied to jobs, 5 random ones, up to 6 hunts and the last run. At that rate the shock wears off.
3. **He never wants anything.** The scares do not depend on what the crew does, so nobody can tell a story about them afterwards.

## The rule set
- **Budget for Floor 3, per run:** at most 3 loud hits, at most 3 hunts plus the last run, and 4 to 6 quiet wrong things without any scream. At least 90 seconds between a loud hit and the next loud thing.
- **Three beats for each:** a build (something is off, 4 to 20 seconds), a hit (under half a second), an after (5 to 10 seconds of real quiet, where the crew can laugh).
- **Never the same kind twice in a run, and other ones next run.** Kinds: he copies you; he stands where you just looked; he is in the reflection; he does your job for you; he hides badly; he speaks with a friend's words; the light shows him for one moment; something leaves a trace and nothing else happens.
- **Only some loud hits scream.** One is a hand. One is a dead stop of all sound. One is his voice, calm, too close.
- **He must be readable.** At the moment that counts, he stands against something brighter than he is, or a real lamp catches his edge. The dark hides where he may be, never what the player is meant to see.

## Floor 4, the big red button: "Two hands on it"
What is there now: you press RESTART, stay close while it loads, then a cutscene of three separate shots plays (screen, core, core).
- **Build:** while it loads, the room sinks to the light of the screen. The dark parts of the screen work like a mirror: you, and behind you Marty, still, head a little to one side. Turn round and nobody is there. Look back, and he is closer. No sound cue points at it.
- **Hit:** at the end the restart hangs. The hum stops dead. His hand comes past your shoulder and lands on the button, on top of yours. No scream.
- **After:** the core catches. The light shows the empty room. A wet handprint stays on the button.
- **Cutscene:** it starts from your own eyes on that hand and stays one unbroken move round the core, back into your eyes. No hard cuts.
- Each player near the screen sees it for themself. Part B makes the arm and the body, part C the silence, floor4-build builds it. A short preview goes to Chinmay before it goes in.

## Added 26 December by Ryan's agent
Ryan's 25 ideas for Marty on Floor 3, checked against the scripts, with six picked and a run plan inside this budget: `R67_ryan_25_marty_scares.md`. For the lead's scare work on Monday. One question for both owners: may he run at you in a scare (Ryan said never on 23 November)?

20 more from Ryan's agent, checked against the scripts and the props on the floor: `R67_ryan_20_more_scares.md`. In the first list, 5 (swimmer) and 13 (wet prints) turned out to exist already; corrected there.

**Owners choose first:** `R67_ryan_options_to_choose.md` has 8 directions, 6 quick choices and the first scares. Not decided yet (26 December, 4:30 PM). Do not treat Ryan's agent's picks in it as decisions.

**Sound:** `R67_ryan_sound_research.md` adds to the plan in `R67_sound.md` (branch `claude/r67-sound-431d7f`): sources, 8 sound-only scares, 10 measured clips, 5 choices for the owners. Part C stays in charge of the scripts. Not decided yet.
