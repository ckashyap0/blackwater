# Dec 26: sound for Floor 3, deep research

Nothing is changed in the game. Builds on the Dec 11 sound note in Ryan's vault and on the sound plan by Chinmay's agent (`R67_sound.md`, 25 December), which counted every sound on the floor. Choices for the scares: `R67_ryan_options_to_choose.md`

## The short version
1. **Fix the faults first.** New sounds on top of these would not help (list below).
2. **A better sound beats a louder one.** In one small test, making sounds louder, higher or placing them to one side made no clear difference. *Which* sound it was made a big one.
3. **The plant is the warning.** Pumps run all the time. When he is close, they run down. Silence then means something.
4. **No music while you play.** Music makes people feel safer. Keep it for the lobby, or for one safe room.
5. **Marty gets one sound that is only his.** Best idea so far: his keys.
6. **Eight new scares that are only sound,** see below.

## Fix first
Found by Chinmay's agent by reading the scripts. His numbers. Two of these are in code that Ryan's agent wrote.

| Fault | Now | Goal |
|---|---|---|
| His crawl steps | 23 to 45 a second, like a machine gun | at most 8 a second |
| Your heart | 4 sounds a beat, very loud | one low sound per beat, quieter than his steps |
| Quiet before a hit | lasts about one frame, then another script turns the hum back up | .8 s down, really quiet |
| Screams | outside the mixer, so nothing makes room for them | everything else drops |
| The thud clip we use most | starts with .9 s of nothing, so it lands late | start it at .9 s |
| Worst second (gas scene) | 58 sounds start, about 39 at once | about 12 at once |

## What the research says
**Strong or useful**
| Finding | Source | For us |
|---|---|---|
| Fear tracks how *rough* a scream is: loudness shaking 30 to 150 times a second | [Arnal and others](https://pmc.ncbi.nlm.nih.gov/articles/PMC4562283), [PBS](https://www.pbs.org/newshour/science/brains-love-hate-screams) | One rough human scream, not six monsters on top of each other |
| Around 40 to 80 a second is the most unpleasant | [BPS](https://www.bps.org.uk/research-digest/harsh-sounds-screams-hijack-brain-areas-involved-pain-and-aversion) | Keep it for the hit only |
| Scraping sounds are hated most, with their energy at about 2000 to 5000 Hz | [Smithsonian](https://www.smithsonianmag.com/science-nature/what-is-the-most-annoying-sound-in-the-world-75317235/), [NBC](https://www.nbcnews.com/healthmain/screech-sounds-which-are-worse-nails-chalkboard-1c6541925) | A short, *quiet* metal scrape is enough. Never loud: it hurts and annoys |
| Music gave the least feeling of stress and danger. Silence and nature sounds gave more | [Frontiers 2015](https://pmc.ncbi.nlm.nih.gov/articles/PMC4524892) | No music in the plant |
| In a busy sound scene people missed more than half of the changes, and sounds that *stop* are harder to notice than new ones | [Hearing Health Matters](https://hearinghealthmatters.org/?p=2634), [Scientific American](https://www.scientificamerican.com/podcast/episode/when-we-hear-a-sound-12-10-01/) | One loop stopping goes unnoticed. The *whole* bed has to stop |
| Rats freeze when the sound of another rat's movement stops | [PLOS Biology](https://pmc.ncbi.nlm.nih.gov/articles/PMC7217448) | A hint that sudden quiet reads as danger. Rats, not people |

**From people who made horror games**
- **Alien: Isolation:** each alien step has two layers, a claw tap and a heavy foot. The slower it walks, the further apart they are, and the meaner it sounds. Music is not always on, so it means more when it comes. ([AudioTechnology](https://audiotechnology.com/?p=29542))
- Far sounds are narrow and thin, near ones wide and full. When the alien is near, the station goes quieter, so your own breath stands out. ([PC Gamer](https://www.pcgamer.com/uk/the-audio-of-alien-isolation))
- **Dead Space:** one of its worst sounds is a train tunnel, played at full volume right after total silence. ([The interview](https://www.inkl.com/news/inside-the-secret-psychology-of-horror-games-and-why-we-can-t-help-pushing-play))
- **Amnesia: The Bunker** hides a tone that seems to climb forever. ([GamesRadar](https://gamesradar.com/amnesia-the-bunker-uses-a-sound-illusion-from-scary-movies-and-mario-64-to-quietly-stress-you-out)) For us: a pump that seems to speed up without end while the filter drains.
- **Alan Wake's composer** finds human bodies that make inhuman noises deeply unsettling, and ordinary sounds with something disgusting under them. ([Shortlist](https://www.shortlist.com/tech/5-of-the-most-terrifying-video-game-sounds-ever-according-to-alan-wakes-composer))

**Weak, do not lean on it**
- "Louder, higher or from the side is scarier": no clear effect with 12 players, but which sound it was mattered a lot. ([Garner and others](https://core.ac.uk/download/301020278.pdf)) Small and old.
- "Secret ghost frequency" (sound too low to hear): a new study with 36 people found more stress hormone and irritation, but not more anxiety. The makers call it preliminary. ([Nautilus](https://nautil.us/the-science-of-spooky-sounds-1280228)) It needs big speakers. **Skip it.**

**Phones**
- Most phone speakers cut everything under about 200 Hz. ([LANDR](https://blog.landr.com/make-bass-audible-phone-speakers)) A deep boom is simply gone. Every low hit needs a middle layer: metal, wood or breath.

**New in Roblox**
- Acoustic Simulation is out of beta since 22 September 2026: walls muffle sound and big rooms echo. ([DevForum](https://devforum.roblox.com/t/full-release-acoustic-simulation-emit-audio-with-presence/4307121)) It works for sounds made with the new audio objects. Our December 11 check found only old `Sound` objects in the game, and the switch is off in the Game place. Try it on Marty's steps first, and test the frame rate on a phone.

## Eight new scares that are only sound
Checked against both idea lists and the Floor 3 beats. Nothing to model, except the keys.

| # | Scare | What you hear | How it ends |
|---|---|---|---|
| S1 | **Somebody is in the way** | A pump hums beside you. It goes dull, as if a body stepped between you and it, then clear, then the next pump goes dull | The dull spot reaches the last pump and stays there |
| S2 | **Wrong room** | You are in the small lab, but your steps echo as if you stood in a giant hall | You stop. One more echo comes, and it is closer |
| S3 | **Seen, not heard** | Far away a drum lid falls over without a sound | The bang comes three seconds later, right behind you |
| S4 | **The keys stop** | His keys walk along the other side of the wall. They stop at your door | The key ring hangs on the next valve you need, still swinging |
| S5 | **He counts you** | One slow knock for each player in the crew | A bit later he counts again. One less |
| S6 | **The drip that knows** | A steady drip. It stops whenever you look at it | You turn away for good, and it starts to drip much faster |
| S7 | **The pump breathes** | Over a minute the pump's beat slides into the rhythm of someone sleeping | It breathes in, and does not breathe out |
| S8 | **Your cough** | You cough in the gas. Minutes later, your own cough comes from the dark | A second one, closer, then he clears his throat |

S2, S5, S6 and S7 are the cheapest. S1 is the most original, I think. S5 needs two or more players; alone it is one knock, then nothing.

## Sound for the scares on the pick list
| Scare | Before | The moment | After |
|---|---|---|---|
| a. Valve Lock-In | wheel squeak, wet steps only while you turn | wheel stops, and so do the steps | .8 s of real silence, one breath |
| b. Shower | tap squeaks open by itself | water splashes on *something* | the splash goes flat again, three wet steps |
| d. He was in it all along | the pump seems to climb without end | it cuts dead, water runs off a coat | two hands on the rim, nothing else |
| e. Under the grating | light ticks below, in your rhythm | one tank blow | ringing metal for 4 s, then no ticking |
| f. Behind your friend | nothing at all | nothing at all | your friend's steps sound doubled |
| h. Before you do it | far pipe knocks your rhythm | the same knocks come *first* | he waits. No sound |

## Clips that could work
All Pro Sound Effects from Roblox's own library, so allowed. All 14 I tried load in Studio (measured 26 December). **Nobody has listened to them yet.** Peak: 1.0 is full. "Starts" is when the sound really begins.

| Clip | Id | Peak | Starts | For |
|---|---|---|---|---|
| Metal Tank Impact 3 | 9116886745 | .45 | .4 s | e, the blow |
| Dumpster Bangs 1 (from inside) | 9114203990 | .37 | .2 s | e, second layer |
| Metal Tank Impact 1 (water inside) | 9116891580 | .14 | .1 s | h, S5 |
| Bathtub tap with metal squeak | 9113374356 | .54 | 2.0 s | b, the start |
| Water trickle in a tunnel | 9120607899 | .11 | .8 s | room, S6 |
| Metal Tank Scrape 3 | 9116893799 | .37 | .4 s | scrape in a pipe |
| Creaks and Squeaks 6 | 9113969124 | .48 | .3 s | a, the wheel |
| Water Jug Glugs 8 | 9117644077 | .24 | .3 s | d, filter emptying |
| Metal moving under water 9 | 9126146859 | .19 | 2.1 s | the swimmer |
| Steel locker 5 | 9126003568 | .95 | .5 s | lockers. Turn it down a lot |

Four were too quiet to use without heavy boosting: 9112750436, 9126199696, 9113585559, 9114307771. Still missing: bare wet feet, a motor running down, and keys. The search found nothing good for the first two, and I did not search for keys. Those are for Astra to make.

## Choose
**A** is what I would pick.

| | Question | A | B | C |
|---|---|---|---|---|
| S-Q1 | Marty's own sound? | Keys | Slow heavy boots, heel then sole | A hum, a bit too slow (one of you records it) |
| S-Q2 | What warns you that he is near? | The pumps run down | His own sound only | Heartbeat, as now |
| S-Q3 | The hit? | One rough human scream and one metal blow | No scream, only the blow and silence | As now |
| S-Q4 | Music? | None in the plant | Only an old radio in the safe room | A low tone in hunts |
| S-Q5 | Sound through walls (Acoustic Simulation)? | Try it on Marty's steps only | The whole floor | Not now |

## Rules that stay
- No rock sounds of any kind: no stones, no band sounds, no drums, no guitars.
- Only Roblox-licensed clips or our own. No web downloads.
- Nothing that hurts: no loud squeals, no jump in volume over the scream's limit.
- Never record or play back real players' voices.
- Listen before it goes in: headphones first, then a phone.
