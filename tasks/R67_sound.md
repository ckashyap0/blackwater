# R67 part C: the sound of Floor 3

## 2 January 2027: the sound of the red button scare (Floor 4), and what is left of the Floor 3 repair

For floor4-build and marty-anim. Times are seconds after the server accepts the press, from `R67_floor4_button.md` (branch claude/r67-marty-anim-82dfcf). Scripts read from `claude/live-snapshot-2027-01-02`. **Nothing is in Studio, nothing was uploaded, and nobody has heard any of this.** Every clip is one the game already uses or already has on Roblox.

### A. What plays
All of it goes through one new SoundGroup, `F4ButtonBus`, with a limiter like the one in `MartyCatch.newBus` (ratio 20, attack .002, release .12), but **threshold -5, not -9**: at -9 it would hold everything near .35, and the clunk needs about .5. Every Sound in it is named `F4Button`, so the silence in part B can leave it alone. "Tone" is the equaliser: low / mid / high in dB.

| Time | What you hear | Clip | Start in clip | Length | Speed | Volume | Tone | Where | Who |
|---|---|---|---|---|---|---|---|---|---|
| 0.00 | The button's own click, dull: it did not go in | 9116283749 (the click every button uses, normally speed .86, volume .50) | .09 | .25, last .10 fades | .62 | .60 | +2 / -4 / -16 | on the cap, range 6 to 40 | all |
| 0.40 | Nothing new. The room goes (part B) | | | | | | | | |
| 0.80 | Cloth on cloth, close, first slide | 130724517440996, take `cloth2` | 27.28 | .52 | 1.00 | .24 | +2 / 0 / -1 | **right ear** | presser |
| 1.10 | The second slide, a little softer | same file, take `cloth3` | 28.22 | .48, fades 1.46 to 1.58 | 1.00 | .20 | +2 / 0 / -1 | **right ear** | presser |
| 1.60 | Nothing | | | | | | | | |
| 2.03 | The heavy clunk, top layer | 9116642648 (relay clunk of Floor 4's lamp scare) | **.10** | 1.0, last .3 fades | .78 | .90 | +4 / 0 / -4 | on the cap, range 10 to 120 | all |
| 2.03 | The same clunk, low layer | 9113518281 (soft body thud, pool `whomp`) | 0 | .6, last .3 fades | .50 | .40 | +6 / -4 / -20 | on the cap | all |
| 2.20 | One slow breath out through the nose | 101692877499814, take `abreath2`, **its second half** (second choice `abreath3`, second half from 31.52) | 29.52 | .75, last .10 fades | .92 | .44 | +3 / 0 / -6 | **right ear** | presser |
| 2.95 | Relay, with the blink of the screen | 9120098454 (the floor's breaker click) | 0 | .30 | 1.25 | 1.60 | 0 / 0 / 0 | on the button's screen | all |
| 2.95 | The core starts to hum | 9125446564, loop (the clip the core drum uses anyway) | anywhere from 0 to 20 | up over .9, sinks to .10 by 4.40, gone by 6.00 | .50 | 0 to .25 | 0 / -2.4 / -8 | core drum (authored 0, -122, -165), range 7 to 62 | all |

- **Right ear** = the method of `MartyFear.Ear(pool, 1)`: the sound rides on the camera, .85 studs to the right. Do not call `Ear` itself, its sounds are not in our group and the silence would shut them. Copy how it does that.
- **Two changes to the times.** The clunk sits at 2.03, not 1.95: the palm needs .10 s to push the cap down, so the hit is at the bottom. The breath starts at 2.20, not 2.05: before that the clunk still rings over it. Under his face there is only the ring, then he breathes.
- The breath breaks off under the relay click, because he is gone. It fades over .10 s and is not cut.
- Load every clip with `PreloadAsync` when the stage turns to `Reboot`, or the first one comes late. Set `TimePosition` before and again after `Play()`; a clip that is still loading forgets the first one.

**Two things marty-anim's page has to take over (the lead said yes on 2 January):** clunk at 2.03, breath at 2.20.

**How loud: measured in Studio on 2 January, in two readings (every .05 s, then every .002 s for the short clips).** Level = Volume x highest reading, before tone. Marty's normal voice beside you is .42.

| Clip | Reading | What follows |
|---|---|---|
| Press 9116283749 | strike at .098 s, highest .26, over after .04 s | Start .09, Volume .60 gives .16. A normal press today gives .13; the tone takes the bright part away |
| Cloth | each take sounds for only about **half a second**, not .8; `cloth2` reaches at least .47 | Two takes, one after the other. The first gives .11 or more |
| Clunk, top layer 9116642648 | strike at .110 s, highest .43, rings for about .6 s | Start .10, Volume .90 gives .38. The strike falls .01 s after the start |
| Clunk, low layer 9113518281 | strike at .012 s, highest .41 | Volume .40 gives .16. Both layers together at most .55: the loudest thing in the scene |
| Close breath | each of the four takes is **two breaths with a pause** of .2 to .5 s. In `abreath2` the second is the longer and stronger one: 29.55 to 30.30, at least .47 | Start at the second one. Volume .44 gives .21 or more. Its strongest point comes at 2.72, when the clunk has rung out (below .05 from about 2.6) |
| Relay 9120098454 | strike at .008 s, highest .12: a quiet clip | Volume 1.60 gives .20 |
| Core hum 9125446564 | steady, highest .20 | Volume .25 gives .05, then it sinks to the level of the core's own bed |

The clunk strikes at 2.04 to 2.05, exactly when the cap reaches the bottom. If it is too light: 9116643292 is the heavier brother (strike at .108 s, highest .62, rings longer), start .10, Volume .62 for the same level.

### B. The silence, 0.40 to 0.80 and 1.60 to 2.03
**Do not use `Fear.Duck` for the presser.** It is not tight enough here, for three reasons:
1. If an older `Duck` is still running (30 s after the fourth job, 11 s for the hammering, 2 to 6 s for the cards), a new call does not reach the three room beds. They follow the old curve and come back up in the middle of our silence.
2. It does not reach single sounds: heart, steps, radio, toasts.
3. Loops whose volume a script sets every frame can climb back (the chase rumble).

**Use the method `MartyCatch` already has (lines 398 to 440):** an equaliser at -80 dB on every sound, so no volume of anybody's script is touched, and everything that starts meanwhile is born silent. Copy it into the scene with these changes:
- Leave out sounds named `F4Button`.
- Start at 0.40. It falls over .22 s: -60 dB at 0.59, -80 dB at 0.62. That leaves .18 s of true silence before the hand.
- Also shut the step sound in every character, **even when it is not playing**: `ImmersionController` keeps one Sound per player and starts it again for each step. Also listen for new sounds under the camera (`ControlRoomController` puts its clicks and toasts there) and in PlayerGui.
- Bring it back from 2.95 over 1.2 s with the same curve: -10 dB at 3.55, full at 4.15.
- If the scene is cut short (he dies, leaves, the floor stops): our sounds fade in .15 s, the room is back in .4 s. Every equaliser must be gone afterwards.

Every loop on Floor 4, at the button:

| Loop | File | Volume there | How it goes down |
|---|---|---|---|
| Drone, hum | `AtmosphereController` | .16 and .07 before its own floor factor | Equaliser. (With `Duck` alone: -49 dB at 0.80) |
| Three room beds, `F4Bed1` to `3` | `F4Ambience` | .062, .035, .027 (blackout: 55%, then 70%) | Equaliser. These are the ones an older `Duck` would bring back |
| Core drum, two motor cabinets, leak by the filters | `F4TaskDread` | 0 before the press; up to .10 after it | They start as soon as `RebootStartedAt` is set. Today that happens **at the press**: they would rise into the silence. Set it at END (3.40), as the scene page says. Equaliser as well |
| Low layer `F4DreadLow` | `F4TaskDread` | 0, only while a job is open | Nothing to do |
| Your heart | `MartyFear`, `FearPulse` | Blackout fear is .22 and the heart starts at .25, so it is silent, except for about 10 s after a chase | Each beat is a new sound and is born silent |
| Chase rumble | `MartyFloor4` 1831 | .38 in a chase, else 0 | Equaliser |
| His breath while he is near | `MartyBreath`, `MartyFear` 530 | 0 unless he is near | Equaliser |
| Live wire buzz | `ControlRoomController` 453 | Not heard: 107 and 112 studs away, range 26 | Nothing to do |
| Desk fans | `DeskFans` | Not heard: 150 studs and more, range 28 | Nothing to do |
| Sounds placed in the map | read today in Edit, 10,881 objects | **No loop at all.** 58 lamp crackles that no script plays | Nothing to do |
| Marty's core room scares | `MartyF4Core` | Switched off (`RED_QUIET = true`) | Nothing to do |
| Random bangs, hammering, creaks | `F4Ambience` | Off in the blackout | Nothing to do |

**The other players** keep control and walk about, so their world must not go dead. Give them `Fear.Duck(2.3, .05)` at 0.40: the room thins out and returns at 2.95. They keep their own steps. They hear click, clunk, relay and hum from where the button is, no cloth and no breath.

**One risk for the effect:** in the blackout the room is already quiet (.062 at most, plus drone and hum). The drop may be too small to notice. If so, lift the beds a little during the half second of holding the button. Judge by ear first.

### C. What floor4-build has to know
1. **The button already clicks too early.** The cap `BW5_RebootCapR` has the tag `BWPressCap` with `PressMove` -.2 for `RebootButton`. So it goes all the way in, with its click, when you start to hold: half a second before 0.00. It clicks again at 0.00 when it comes out. For the first press take the tag off the floor's copy and let the scene move the cap.
2. For 3.4 s the restart has not begun, so the press needs its own lock. Otherwise a second player can press too.
3. `RebootStartedAt`, `RebootProgress` and the status line `RESTARTING...` all belong to END.
4. Do not accept the press while he hunts (`MartyState` Chase or Kill): the silence would swallow the sounds that warn the player.
5. Set `EHCinematic` on the presser. Late scare cards then stay away (`MartyF4Scares.play` checks it).
6. A screen that gets the start late skips every sound that is more than .15 s overdue.

### D. What needs Chinmay's ears (headphones first, then a phone)
1. **The breath.** It has never been played in the game. We use the second, longer half of the take. Is that the breath out? Nose or mouth? Content, or angry? If it is the breath in, use the first half (from 28.68).
2. **The clunk.** Heavy and mechanical, or a door? Loud enough to jolt, not louder than his scream?
3. **The cloth.** A sleeve beside your ear, or a foot on the floor? It was made for his steps.
4. **The silence.** Do you notice it, or is it only dark?
5. **The first click.** Do you understand that the button stuck?
6. **The hum.** Does the core start, or does a sound just switch on?
On a phone there is no right ear and no low layer; the clunk has to work from its top layer alone.

### E. Floor 3 repair, compared with the live scripts: an offer to Ryan's side
`tasks/R67_sound_repairs.patch` is new: 37 new lines instead of 73, no new script, fits the live snapshot of today, no new Selene finding. **Not applied, never run, never heard.** These are their files and their choice. All of it is still needed in the live scripts:

| # | File | What is wrong today | Change |
|---|---|---|---|
| 1 | `F3Dread` | The room bed and the wind climb back during every quiet. Calculated: 72% of the bed is back when the hit of `F3Scenes` comes, 67% in `F3Slow` 395, 87% in `F3Moves` 843, all of it in the 14 s quiet. Floor 3 now asks for quiet in about 30 places | The two loops follow the quiet: 2%, 2%, 4% and 6% |
| 2 | `F2Dread` | In the big silence on Floor 2 the drone and the hum keep running | Two lines tell them |
| 3 | `FiltrationController` | The thud of the power cut comes 2.0 s late | Start at .9 s, as `MartyF3Client` does |
| 4 | `F3Anomalies` | Four small events use the same clip and come 1.3 to 2.8 s late | The same |
| 5 | `F2Dread` | The breaker on Floor 2 thuds 1.5 s late | The same |
| 6 | `MartyRunSteps` | On all fours his rhythm limps by 13 to 33% | The same limit, but even |

If they want only one, take number 1. **Dropped since yesterday:** the new script `SoundMix` and its switch, the coughing pump on Floor 2 (it no longer uses that clip), and the line "Floor 2 has no quiet before a hit" (since R107 to R112 it has, in `F2Beats` and `F2Strange`).

**Seen on the way, not touched:** the live Game has 133 idle sounds lying in `SoundService` in Edit (42 `BW5_Scare`, 91 `TypeStroke`). They look like leftovers of `Floor5ScareAudio` and `ArrivalDrive` running in Edit. Each of his catches puts an equaliser on every one of them. Whether they are saved in the place is not known [UNCLEAR].

### F. Checked how, and what not
- Read: all loops and all `Duck` calls in the live snapshot; Level4, the button's tags and distances in the Game's Edit view (reading only, during motion's playtest).
- Calculated: fall and return of the silence, levels of cloth and breath, the quiet on Floor 3 at 60 frames a second.
- Measured twice in the Game in Edit, each time with the Studio turn and the lead's yes (2 January, 11:05 and 11:08). The first reading was too coarse for the short clips. The temporary folder was gone afterwards, `SoundService` held the same 136 objects as before, nothing was saved.
- Not checked: everything by ear, what the tone settings take away or add, the length of the first silence on a slow PC, a phone, two players.

### Next steps
1. floor4-build builds A, B and C with the values of the table.
2. Chinmay listens to D. Nothing else is open on the sound side.

---

## CATCH-UP, 1 January 2027: most of this page is done or overtaken. Read this part first

Ryan's agent reworked the sound of Floor 3 from 26 to 28 December (R68 to R88) and built Floor 2 after it (R101 to R106). I compared my page with main at 975a8b1. **Read from scripts and calculated. Nothing played, nothing measured in Studio, and nobody in our sessions has listened.** Ryan's notes say "not checked: sound by ear" for nearly every round.

### The six causes
| # | Cause of 25 December | Today | Proof |
|---|---|---|---|
| 1 | His crawl: 23 to 45 steps a second | **Done** (R68). Small rest: the limit makes the rhythm uneven, by 13% at 17 studs a second and up to 33% near 15 | `MartyRunSteps.Crawl`, the .115 s gate |
| 2 | Heart: 4 sounds a beat, volume up to 4.6 | **Done** (R68): one per half beat, volume up to 2.2 | `FearPulse`, `beat` |
| 3 | No quiet before a hit | **Done for the drone and the hum** (R68). **Still needed for two new room loops** from 28 December | `AtmosphereController` 234 to 241; `F3Dread.Step` |
| 4 | Screams outside the mixer | **No longer fits.** Hits, screams and voice have limiters of their own, and the quiet makes the room | `MartyNoise`: `MartyHitBus`, `MartyScreamBus`, `MartyThroatBus` |
| 5 | Late thuds | **Done in `MartyFear` and `MartyF3Client`. Still needed** for the power cut (2.0 s late) and four small events (1.3 to 2.8 s late; a fifth, `Climber`, is switched off) | `FiltrationController` 362; `ctx.sound` in `F3Anomalies` 143 (clank, far door, `Hush`, `Climber`, `Recede`) |
| 6 | No silence after a hit | **Mostly done**: no giggle any more, 28 to 90 s of rest after a loud scare. A gurgle and a string sound still follow each hit: taste, for the owners' ears | `F3Pacing.rest`, `MartyNoise.Hit` |

### How many sounds start in one second
| Moment | 25 December | Now |
|---|---|---|
| Worst second | 58 (gas) | about 22 (scare with a scream in your face: 8 + 8, and the heart) |
| Floor 3, hunt on two legs, 16.2 studs a second | not in the game | 17 (3.3 steps, five layers each), 20 on steel; heart up to 5.5 |
| Floor 3, hunt on all fours, 17 studs a second | 23 | about 20 (4.9 landings heard, four layers each); heart up to 5.5 |
| Floor 2, hunt on all fours, 17 studs a second | no such floor | about 26 (13 landings, two layers each), no limit in the script |

### Pile-ups and dead stretches of section 3
| Moment of 25 December | Today |
|---|---|
| Gas: he rushes and hits, 58 in the worst second | **Gone**, the scene no longer exists |
| Hunt starts near you, 39 | **Better**, about 26: 17 steps, heart 5.5, shriek 3, voice 1 |
| Ceiling, then his face, 35 | **Gone**, the ceiling scene is off the list |
| New: he beats on the booth window (R86) | about 17 in the worst second: scream 8, blows 4, heart about 5 |
| Two strange moments at once | **Done.** `F3Scenes`, `F3Anomalies` and the old director in `MartyF3Client` share `F3Pacing` |
| Long gaps between scares, 38 to 70 s | **Still there, on purpose**: 10 to 80 s, and 28 to 90 s after a loud one. Bed and wind change slowly over 80 s, with one lull. At most one small filler a run |
| Nothing left after 5 minutes | **Done.** Scenes have fixed places in the shift (`PLAN` in `F3Scenes`) |
| Hiding is silent | **Done**: nails on the door, his voice, and a second breath once a run. That scene asks for 14 s of quiet at 6%, and the bed of `F3Dread` plays on through it |
| Vent is empty | **Still open.** No scene may play while you crawl (`stopped`, `EHInVent`) |
| Lab is empty before the first glass scene | **Done**: he hits the window when the machine is 30% through, then the door scare |

### What is still wrong, biggest first
1. **The quiet on Floor 3 leaks.** `F3Dread` sets its bed (volume .34) and its wind (up to .46) every frame and pulls them back up during the quiet. Calculated: a hit asks for 1.2 s at 5%, and both are back at 85% by the end. A scene asks for 6 s at 6%, and they are back at 100%. How loud these two are beside the rest is not measured. `F3Dread` is on main and R87's `F3Scenes` needs it, so it is probably live: look in Studio.
2. **The big silence on Floor 2 leaks the same way.** At the third pump every machine should stop for 4.7 s. `F2Dread.hush` sets each loop to 0 once, and `AtmosphereController` turns the drone and the hum back up on the next frame. Fix: `hush` also sets `FearDuckUntil` and `FearDuckLevel`, as `MartyFear.Duck` does.
3. **(No longer true since R107 to R112.) Floor 2 has no quiet before a hit at all.** `MartyF2Client`, `F2Dread` and `ClearwellController` never call `Fear.Duck`. Taste or oversight: ask Ryan's side.
4. **Late thuds**: the power cut and four small events on Floor 3; on Floor 2 the breaker that throws itself out (1.5 s) and the coughing pump (1.3 s).
5. **The players' own steps** still use the clip Ryan's agent found very quiet and made of wood (`ImmersionController` 56).
6. **Made and uploaded, never played:** wet steps (`swet`), short shrieks (`bark`), close breath (`abreath`). The catch roar (`roarc`) waits for Ryan's ear. Floor 2 is full of water and uses no wet step of his.

### My twelve new sounds
| Sound | Today |
|---|---|
| 2 his boots, 3 all fours, 4 the hit, 6 the bed, 7 the hum (scene `Back`), 9 one step too many (`MartyF3Client`, `X.late`), 12 inside the locker (`X.Locker`, nails on the door) | **Done by Ryan's side** in their own way |
| 8 the pipe knock | **No longer fits Floor 3.** Written, then switched off with the other sound-only moments (`F3Scenes`: `uneaseAt = math.huge`, `free = false`), because Ryan said "half the time I just hear sounds but can't find it" (R86). It plays on Floor 2 |
| 11 the approach | **Done another way**: his steps grow as he comes (`MartyRunSteps.Full`) |
| 10 your own steps | **Still needed** |
| 1 his keys, 5 the pumps run down when he is near | **Still open.** Both are questions in `research/R67_ryan_sound_research.md` (S-Q1, S-Q2), and I found no answer |

**No longer fits:** the big mix of section 4 (nine groups, 12 voices). Ryan's side has limiters, levels and pacing built on Ryan's own feedback. A second system over it would undo that work.

### What I would do first
**Overtaken on 2 January, see part E above: the patch is smaller now and has no switch.** Points 1 and 4 on Floor 3 and the uneven crawl are written as a draft: `tasks/R67_sound_repairs.patch`. I wrote it tonight before I saw the rule "read only", so it is **not applied anywhere**. It fits main at d5cbe4e, adds no new Selene finding, and was never run in the game. It brings a switch for the ear, in Studio only: workspace attribute `BWSoundMix` = `old` plays everything as before.
- After the repair the two loops stay at 5% for the whole 1.2 s, and the crawl is 3 to 5% uneven at every speed tried (calculated).
- Needs: the lead's word, and Ryan's side, because Floors 3 and 2 are theirs now. They may prefer to make these small changes themselves.
- Before it goes in: compare the live `F3Dread`, `F3Anomalies`, `MartyRunSteps` and `FiltrationController` with git.

### What I could not check
- Loudness of the placed room tones, drone, hum, `F3Bed`, `F3Wind` and heart: `tools/studio/r67/measure_sound.luau`, needs Studio in Edit. No Studio was open tonight.
- Anything by ear, a phone, two players, and whether the live scripts equal git.

Everything below is the page of 25 December, kept as it was.

---

Step 1, 25 December 2026, evening. Session: sound. Read from git at 08aede3. **Nothing changed in Studio, nothing uploaded, nobody has listened to anything for this page.** The live scripts can differ from git: compare them before step 2.

## The short version

Chinmay said it: sometimes a thousand sounds at once, sometimes two. The code agrees. In the worst second of the gas scene the game **starts 58 sounds**, and about 39 are audible together. In a calm minute the scripts play **two quiet loops** (plus the room tones placed in Studio, not measured yet).

Six causes, biggest first:

| # | Cause | Number | Where |
|---|---|---|---|
| 1 | **His crawl fires like a machine gun.** One stride covers 2.65 studs and makes 4 contacts, whatever his speed | hunt 15.5 studs/s = 23 steps a second; ceiling 15 = 23; hatch 26 = 39; gas 30 = 45. A person on all fours makes about 8 to 12 (my estimate) | `MartyF3Client` 229, `F3Scenes` 192 and 267, `MartyRunSteps` |
| 2 | **The heart is 4 sounds a beat and very loud** | at 8 studs: 164 beats a minute, 11 new sounds a second, 15 alive, volume up to 4.6 | `FearPulse` 34 to 47 |
| 3 | **The quiet before a hit does not happen.** `Fear.Duck` turns the drone and hum down, then `AtmosphereController` writes their full volume again on the next frame. Only the muffling filter stays. The room tones in `Level3.07_Audio` are not in its list at all. And `Fear.Scare` calls it in the same moment as the scream, not before | quiet lasts about 1 frame | `MartyFear` 190 to 222 and 476, `AtmosphereController` 234 |
| 4 | **The screams are outside the mixer.** The group `BW_Marty` pushes the room tone down, says the code. The old creaks and clunks play in it. The screams, steps and heart do not. So a creak makes room and a scream does not | 0 of the `MartyNoise` sounds are in a group | `MartyNoise` 58, `MartyF3Client` 49 |
| 5 | **Many thuds come late and thin.** Our most used thud (`clunk`, 9114533169) opens with .9 s of silence and needs 3 times the volume, says the table in `MartyFear`. Everyone else plays it from 0 at normal volume | his landing from the roof: 1.5 s late. The power cut: 2.0 s late. His knees on the roof: 1.8 s late, then deleted at 2.0 s | `MartyF3Client` 123, 215, 433 and more, `FiltrationController` 221 |
| 6 | **No silence after a hit either.** Each hit leaves a gurgle that runs up to 8 s, then a giggle follows | gurgle 4.4 s played at .55 speed | `MartyNoise` 112, `F3Scenes` 166 and 176 |

Causes 1 to 5 are faults, not taste. Fixing them comes before any new sound.

## 1. What scares people, and what games do

I read search summaries of these sources, not the full papers. Lines marked "ours" are my conclusions.

| Finding | Source | What it means here (ours) |
|---|---|---|
| Screams and alarms share fast loudness changes, 30 to 150 a second ("roughness"). They raise activity in the amygdala | [Arnal and others, 2015](https://pmc.ncbi.nlm.nih.gov/articles/PMC4562283), [Scientific American](https://www.scientificamerican.com/article/why-screams-are-so-upsetting/) | One rough human scream beats six layered monsters. Keep roughness for hits only |
| The worst range is about 40 to 80 a second | [BPS digest](https://www.bps.org.uk/research-digest/harsh-sounds-screams-hijack-brain-areas-involved-pain-and-aversion) | We can build this by code and measure it |
| Sounds that grow louder, as if they come closer, trigger the amygdala. The effect comes from felt movement toward you, not from loudness alone | [Bach and others](https://edoc-vmtest.ub.unibas.ch/30439/1/bhm040.pdf), [Baumgartner and others, 2017](https://www.cmu.edu/dietrich/psychology/shinn/publications/pdfs/2017/2017pnas_baumgartner.pdf) | His approach must really travel and change tone, not only get louder |
| Alien: Isolation mixes live from two values: how hidden you are, how close the threat is. Layers come and go. The designers keep sounds ambiguous | [Sound Architect](https://www.thesoundarchitect.co.uk/alienisolation/), [MCV](https://mcvuk.com/development-news/how-alien-isolation-is-using-audio-to-manipulate-player-emotions), [PC Gamer](https://pcgamer.com/the-audio-of-alien-isolation) | One value, "how close is he", drives the whole mix |
| A critic found the same game too full of sound, with too little silence | [AV Club](https://avclub.com/alien-isolation-fills-up-the-quiet-space-that-keeps-re-1798273762) | Our fault too |
| Dead Space puts invisible "fear emitters" on enemies and places, up to four layers by distance. The composer left room for effects | [Game Informer](https://gameinformer.com/b/features/archive/2009/12/11/feature-noises-in-the-dark-exploring-the-sounds-of-dead-space), [Game Developer](https://www.gamedeveloper.com/production/dead-space-composer-jason-graves-shares-lessons-from-a-career-in-game-audio) | Layers swap, they do not pile up |
| Dead Space recorded a San Francisco train for one of its worst sounds | [PC Gamer](https://www.pcgamer.com/one-of-dead-spaces-scariest-sounds-is-san-franciscos-public-transportation) | Real machines from the place itself |
| In Lethal Company the jack-in-the-box scares when the song **stops** | [PC Gamer](https://pcgamer.com/lethal-companys-co-op-horror-comedy-is-like-phasmophobia-but-immediately-more-chaotic-and-deadly) | A sound the player knows, that ends, is a warning they learn |
| Doors gives every monster one sound of its own | [Endsights](https://endsights.com/horror-game-design) | Marty needs one sound that is only his |
| Roblox's own horror guide mixes real and abstract sounds | [Roblox docs](https://create.roblox.com/docs/resources/the-mystery-of-duvall-drive/design-dark-soundscapes) | Bed from real machines, strange things on top |

Not found: a study on silence right before a loud sound, a study on sounds behind the listener, and mixing details for Phasmophobia, Amnesia, Pressure or The Mimic. Silence before the hit stays craft knowledge, not proof.

## 2. Every sound on Floor 3

Volume is the number in the code. "Peak" is what comes out for `MartyNoise` clips, because those are levelled to the clip's own loudness (1.0 is the ceiling). Other clips differ up to 40 times in loudness, so their volume says little until the measuring script has run (section 6). Range is full loudness to silence, in studs.

### His voice and body (`MartyNoise`, `MartyRunSteps`)
Range 13 to 120. No limit on how many. No group.

| Sound | What sets it off | Peak | Length |
|---|---|---|---|
| Clicks | before Ceiling, Gas, Glass 1 and 2; the old shift | .28 to .65, 9 sounds in 1.7 s | about 4 s with echo |
| Joints | end of Ceiling, Glass 1, old shift, Hatch | .43 to .67, 2 sounds | 1 to 2.4 s |
| Gurgle | Ceiling, Glass 2, Pool | .34 to .6 | up to 7 s |
| Breath, Inhale | Gas (3 in a row), Behind, Glass 3 | .38 to .5 | 3.8 to 4.2 s |
| Giggle | after every face or vanish | .24 to .27 | 2.4 to 4.2 s |
| Hiss | start of a rush, .9 s after a hunt starts | .49 to .6 | 2.6 to 3 s |
| Hit: scream | every `Fear.Scare`: hunt start, Ceiling, Behind, Glass 2, Pool, Breaker, Gas, old shift | .97 at full strength, less in Ceiling, Glass 2, Pool, Breaker | 1.8 to 2.2 s |
| Hit: gurgle under it | the same | .46 | up to 8 s |
| Hit: body blow, in your head | the same | .63 | .7 s |
| Step, palm (crawl) | each contact in a hunt, Ceiling, Gas, Hatch | .09 to .32 each | .5 s |
| Step (walking) | Behind, Breaker | .12 to .37 | .5 s |

The three parts of a hit add up to 2.06 when they peak together, twice the ceiling, before the bass boost of 4 to 7 dB.

### Your heart
| Sound | What sets it off | Volume | Notes |
|---|---|---|---|
| `FearPulse` heart | he is closer than 68 studs, or a scare just landed | 1.5 to 4.6, plus a second layer up to 1.9 | 68 beats a minute at 60 studs, 81 at 50, 116 at 30, 164 at 8. In your head |
| `MartyFear` heart, breath, panting | silent on this floor: `F3Scenes` calls `Fear.Quiet` every frame | 0 | the chase thump (`Fear.Music`) has no caller in the Floor 3 files I read |

### Scenes (`F3Scenes`, `F3OldShift`)
| Scene | Extra sounds | Volume | Range |
|---|---|---|---|
| Every dip of the light | electric crackle | .32 | in your head |
| Vanish | rush of air | .53 to .84 | 12 to 90 |
| Gas | metal hit | about 1.3 | 20 to 120 |
| Glass 3 | 3 knocks, .42 s apart | 1.28 | 18 to 120 |
| Pool | 4 drips, then water | .56, .66 | 14 to 120 |
| Hatch | 4 climbing clunks, then more in the crawl | .24 to 2.9 (set per clip, so the three takes match) | 16 to 120 |
| Old shift, first 4 s | hum loop, drip | .7, .8 | in your head, 160 |

### Hunt and roof (`MartyF3Client`)
Range 8 to 120, in the group `BW_Marty`.

| Sound | What sets it off | Volume |
|---|---|---|
| Roof crawl: creak for hands, clunk for knees, a wet scrape now and then | he moves on the roof | .05 to .27 |
| Long creak, settle | he starts or stops | .2, .1 |
| Warning before the drop: creak, drips | telegraph | .9 and .6 |
| Landing | drop | .9, **1.5 s late** |
| Hunt start | the hit (scream, gurgle, blow), hiss | see above |
| Search creaks | he looks for you | .18 to .48 |
| Older beats (breathe, late, knock, phones, bed, closet, mimic, reflect, sweep) | own timer, 35 to 55 s of quiet after each, at most 8 a run | creak .3 to .5, clunk .25 to 1, static .3 to .6, gasp .35 to 1, wet scrape .4 to .9, hum .22 |

"Crawl" in `Config.Level3.Sounds` is a recording of water under a dock. It stands in for his body in about ten places.

### Strange moments (`F3Anomalies`, `F3Beats`)
Range 10 to 160. Own timer: 45 to 65 s alone, 45 to 70 s in a crew.

| Beat | Sounds | Volume |
|---|---|---|
| Fillers (4 a run) | clank .9, door .35 and .3, chime .55 over static .05, drips .45 for 16 s | range up to 220 |
| Climber | clunk and creak per step, clunk 1 | up to 1 |
| Clocks | tick loop | set per clock, range from 4 |
| GasMan | hum .1 for 10 s, gasp .5 | |
| Hats | drip .22, creak .3 | |
| Hush | hum .12, creak .55, gasp .22, clunk 1.1, scrape .9, drip .9, 4 clunks | never plays today (known fault, line 30) |
| PlantRemembers | motor loop .45, clicks .18, creak .2 | up to 30 s |
| Recede | creak .35, clunk .3 | range up to 220 |
| RoomTone1974 | plant .5 + motor .28 + fan .25 for 26 s, or rain .55 + fan .12 for 15 s, stroke .3 every 2.4 s | the only beat that turns the room tone down properly |
| Swimmer | water .5, .16 per stroke, .7, drip .5 | |
| TimeSlip | hum .16, motor .09, crackle .15; turns every loop down | up to 40 s |
| WaterWrong | water loop .32, drips .22 | up to 12 s |
| LogPages, LookBack, Loop, Numbers, Roster, Shadow, MartyVoice | my search found no direct sound call. MartyVoice speaks through `Utilities.MartyVoice` (range 1.2 to 16) | |

### Place, machines, work
| Sound | What sets it off | Volume | Range |
|---|---|---|---|
| Drone, hum (`AtmosphereController`) | always on a floor | .16, .07 | in your head |
| Room tones `Level3.07_Audio` | always, placed in Studio | **not measured** | **not measured** |
| Extract fan | after the fan starts | up to .55 | 10 to 110 |
| Black water crawl | while a film moves | .55 | 6 to 50 |
| Coughs | in the gas | .32 to .5 | in your head |
| Power cut | hall goes dark | 1, **2.0 s late** | in your head |
| Lure lamp pops | lamp goes out | .6 | up to 70 |
| Job cues (valve, fan, wheel, pump, breaker) | `Config.Level3.Beats` | .6 to 1 | 8 to 90 |
| Job window beeps and clicks | lab and dosing windows | .1 to .55 | in your head |
| Lift gate, doors, motor | lift | .2 to 1 | 8 to 140 |
| Ceiling drips | every 1 to 4 s near drips | .2 to .32 | 3 to 45 |
| Payoff: gurgle | the clean water turns | .7 | 8 to 90 |

### You
| Sound | Volume | Notes |
|---|---|---|
| Your steps | .22, times .45 when you crouch, 1.25 when you sprint | Ryan's note: the concrete clip is really "Wood Grab Muted Thuds 17" and very quiet. A filter takes 8 dB off the top as well |
| Landing, sprint breath, torch click | .12 to .42, .04 to .25, .45 to .55 | |

## 3. Pile-ups and dead stretches

Calculated from the timings in the code at 60 frames a second. Assumed: he starts 35 studs away in the gas scene, one heart sound is audible for .7 s. The two loops from the code are counted, the room tones are not.

| Moment | Started in the worst second | Audible at once | What it is made of |
|---|---|---|---|
| **Gas: he rushes and hits** | **58** | **39** | 25 steps, 8 heart, 3 voice, 1 metal, 2 loops |
| **Hunt starts near you** | **39** | **26** | 13 steps, 8 heart, 3 hit, 2 loops |
| **Ceiling, then his face** | **35** | **24** | 13 steps, 8 heart, 1 voice, 2 loops |
| Calm | 0 | 2 | drone and hum |

Two timers can also collide. `F3Anomalies` and the older director in `MartyF3Client` do not look at each other (as far as I read), so two strange moments can overlap. `F3Scenes` does stop both, but their single sounds ring on for up to 6 s under the new scene.

Dead stretches:
- **Between beats:** 38 to 70 s with drone .16, hum .07 and your own nearly silent steps.
- **After about 5 minutes:** the bag of surprise scenes holds five. Then only scenes tied to work are left.
- **Hiding:** no scene may play. You hear your heart if he is closer than 68 studs, else almost nothing. This should be the best sound moment on the floor.
- **Vent, and the lab before the first glass scene:** the surprise scenes are switched off there.

## 4. The mix I propose

One rule: **you hear at most three things clearly, and one of them is the water works.**

### Groups
All under one SoundGroup `F3Mix`. Level is the target peak of the finished sound beside you, in dB under the ceiling. Every clip is levelled to it with the measured loudness, as `MartyNoise` does today.

| Group | What | Level | At once | Extra limit |
|---|---|---|---|---|
| Bed | pumps, water, lamp hum | -26 | 3 | loops only, never stops by accident |
| Room | far creaks, drips, pipe knocks, strange moments | -20 | 2 | 4 s between two starts |
| You | steps, torch, cough, breath | -18 | 2 | |
| Work | valves, levers, breakers, windows | -12 | 3 | |
| Heart | one low sound per beat, half of a double beat | -14 | 2 | never louder than his steps |
| His body | steps, palms, joints, keys | -10 | 3 | **8 contacts a second at most** |
| His voice | clicks (one burst counts as one), breath, hum | -9 | 1 | the new one replaces the old one |
| Hit | scream, body blow, low end | -3 | 3 | all over within 1.6 s |
| Talk | Marty's lines, radio | -10 | 1 | |

Ceiling for everything together: **12** sounds, against 39 today. When a group is full, the oldest or farthest sound fades in .08 s. Nothing gets cut hard.

### Who makes room
| When | Bed | Room | You | Work | Heart | His body and voice |
|---|---|---|---|---|---|---|
| Calm | full | full | full | full | off | off |
| He is near, unseen | -4 | off | full | -3 | slow | full |
| Hunt | -8 | off | -3 | -6 | on | full |
| Quiet before a hit | **-20 in .8 s** | off | full | -12 | **stops** | off |
| Hit, 1.6 s | -20 | off | off | -12 | off | only the hit |
| After, 2.5 s | -20 | off | full | -6 | off | off, then **one** small sound |
| Coming back, 5 s | rises | on | full | full | slow | off |
| Hiding | -10 | off | your breath | off | low | full, through the metal door |

- The fades move the **groups**, not the single sounds, so no other script can undo them.
- **The silence must not become a tell.** Two of three hits get the quiet. One of three comes out of a normal bed. And once in a while the quiet comes and nothing follows.
- **The plant makes the silence.** The pumps run down when he is close. The player learns: pumps stop, he is here. That fits a water works better than a volume knob.
- This follows what Ryan asked for in chases on 25 December: too many noises at once, quiet, just his steps.

### The bed that ties the floor together
One pump sound for the whole floor, heard through different walls: open and wide in the hall, dull behind the lab glass, low and boxy in the vent, close and hard in the dosing room. Three loops with odd lengths (37, 43 and 53 s) so nobody hears the repeat. Work changes it for good: each shut filter takes one voice away, the power cut takes the pumps, each breaker brings one back, the bypass brings the big water. So the bed also tells you how far you are.

## 5. New sounds worth making

Marty is a shift supervisor in a water works. Boots, keys, pipes, a wet chest.

| # | Sound | Purpose | How | Who makes it |
|---|---|---|---|---|
| 1 | **His keys.** A small ring that swings with each step | The one sound that is only his. You hear keys before you see him. Then they stop | short metal and key clips, one per second step | licensed clips in Roblox; I must find the clips first |
| 2 | **His boots**: heel, sole, grit. Concrete, grating, wet | You know where he is and what he stands on | 6 takes for each floor type from the Foot Stomp clips plus grating and water | licensed clips |
| 3 | **All fours, slower**: palm, palm, knee drag | Replaces the machine gun. Weight, not speed | today's palm clips, one per real landing | licensed clips |
| 4 | **The hit**: one human scream, rough at 60 a second, on a tank blow, 1.4 s | One sound to remember, not a pile | built by code, because Roblox's own tremolo effect is too slow for this as far as I know (check the docs) | Astra, upload |
| 5 | **Pumps run down, pumps come back** | The quiet before and the relief after, with a reason | built by code from a motor model that slows | Astra, upload |
| 6 | **Pump hall bed**, three loops | Ties the floor together, tells progress | built by code, seams checked by numbers | Astra, upload |
| 7 | **He hums at work**, a plain tune, a little too slow, one note wrong | A human voice that is slightly off. Heard through a pipe, never close | best: Chinmay or Ryan hums 15 s into a phone, code does the rest | owner's voice + Astra, upload |
| 8 | **He knocks on the pipe**, three, a pause, three. Later the answer comes from the other side | Makes you listen and think | `KnockSignal` and its clip exist | licensed clip |
| 9 | **One step too many**: you stop, one more step falls behind you | Fear without a figure. Twice a run at most | your own step clip, 8 studs behind you | licensed clip |
| 10 | **Steps you can hear**: concrete, grating, wet | You need your own sound to notice a foreign one | other clips than today, levelled | licensed clips |
| 11 | **The approach**: a pipe tone that rises with his real distance | A sound that comes at you | creak and metal clips, pitch and filter by distance | licensed clips |
| 12 | **Inside the locker**: your breath in the metal, his keys outside | Turns the dead stretch into the best one | breath clip, filter, keys | licensed clips |

Ready without an upload once the clips are chosen: 1, 2, 3, 8, 9, 10, 11, 12. Needs Astra (from Sunday 27 December, 8:19 AM) **and the lead's word for uploads**: 4, 5, 6, 7. Searching the Creator Store for clip ids is a lookup. Downloading a clip needs the lead's word too.

Order for step 2: repair causes 1 to 6, then 3, 2, 10, then 1 and the groups, then the rest.

## 6. What I can measure, and what needs ears

I can measure: loudness and length of every clip, where a clip starts, how many sounds overlap, steps a second, whether the quiet happens, whether a loop has a seam, how rough a scream is.

I **cannot** say whether anything sounds good, scary or real. Chinmay or Ryan listens, with headphones and once on phone speakers:
1. Old and new steps in a hunt: do they sound like a man, and does the speed match his legs?
2. Is the heart too loud next to his steps?
3. The hit: rough scream alone, or today's version?
4. Can you tell where he is with your eyes closed?
5. Does the calm bed get annoying after five minutes?
6. The hum: creepy or silly?

**The switch.** `workspace` attribute `BWSoundMix` = `old` or `new`, Studio only. The same scene plays twice in a row, first old, then new, from the same spot.

**Not measured yet:** `tools/studio/r67/measure_sound.luau` reads all placed sounds and groups on Floor 3 and measures every clip. It changes nothing. Studio was in the lead's playtest all evening, so **it has never run**. It is the first step after the reset, and the loudness gaps in section 2 get filled from it.

## 7. Whose files this touches

| File | Owner | What I need |
|---|---|---|
| `MartyNoise`, `MartyRunSteps`, sounds in `MartyFear` | C | nothing |
| `F3Scenes`, `MartyF3Client` calls, `Config.Level3` sounds | lead | OK for: start the clunk at .9 s, call the quiet before the hit, one shared lock for the three timers |
| `FearPulse` | Ryan's side built it | OK for: one sound per half beat, lower level. The picture stays as it is |
| `AtmosphereController`, `FiltrationController` | nobody named | OK for: drone and hum into the Bed group, start of the power cut thud |
| His stride | B (marty-anim) | At 2.65 studs a stride his legs cycle 6 to 11 times a second in a hunt or rush. A longer stride repairs sound **and** picture. Until then I cap the steps |
