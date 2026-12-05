# R44 council (Phase 2)

Status 2026-12-05: all five advisors answered, five reviewers judged the anonymized answers (A = Executor, B = Outsider, C = Contrarian, D = Expansionist, E = First Principles), and the chairman wrote the verdict below. Each reviewer got an extra lens: none, multiplayer, story, phones and buildability, horror craft.

Packet: `tasks/R44_playthrough_packet.md`, audit: `tasks/R44_floor3_confusion_audit.md`. The Outsider got the transcript only (pasted inline, no files).

## Chairman verdict

### Where the council agrees
- **Rework, not rebuild.** Every serious confusion comes from stage order, missing lines, bugs, or no teaching moment. None of it comes from the rooms. Crank, lever, pump, cuts, flood, push-back, reach and grey face all work.
- **Cut Isolate.** The ferric valve causes three audit failures and teaches nothing that matters.
- **The dosing room should teach the light rule, not chemistry.** All five advisors want players to see the black water move toward light before it can hurt them.
- **The greeting fixes the intercom problem**, but only if Marty names the box out loud. Show his portrait this one time, so its absence on L31 reads as a change.
- **Put the key and the hatch together.** Rewrite the solo text to "Pump the header to 60, then take the key down." Get Marty away from the key hook.
- **Players can't read the black water today, so it isn't scary.** A torch going out plays like a bug or a power cut. Fixes: a visible creep, a sheen in the beam, a wet sound.

### Where the council clashes
- **Gas and fan.** The Executor and Expansionist keep the drum burst and fan lever. The Contrarian and First Principles cut them as a fake threat that competes with the real one. **The cut wins.** Two threats on one floor split attention, and the gas never pays off.
- **Moving the hatch or the hook.** The Expansionist and First Principles move the hatch to the far end, which means moving the chamber and booth under it. The Executor and Contrarian move the hook. **Move the hook to z -98.** The header console at z -168 stays a short walk away.
- **What Marty says about the radio.** The Contrarian points out that "I'll be on the box" answers the Floor 4 warning "don't answer the radio." "It's only me" and "it's me on there" defuse that warning even more. **He names the box as routine and never vouches for it.** The warning keeps its bite.
- **Naming the town.** "The town never notices" gives the secret away in minute one. **Cut it.**

### Blind spots the council caught
- Today BlackWaterReach chases only flashlights, and fixed lamps mean nothing to it. Every lamp-based lesson needs a code change first.
- With four torches, nobody has decided which one the film chases. Nearest wins today, and that rule can become the co-op mechanic.
- Late joiners and stragglers miss the greeting.
- The topside crew pumps the header for about 4 minutes with nothing frightening happening.
- On phones it's hard to crank while aiming a torch, and MobilePerf halves the particles, so sheen and haze may vanish. Muted players need a visual cue to go with every sound.
- The box can say different things to different players. That is the strongest scare available.
- The crew does the contaminating themselves, and nothing gives them a moment to notice it.
- Nobody proposed a timed test.

### The recommendation
**Rework.** Keep the geometry and systems. Rebuild the flow.

Stages, one goal each (about 13 minutes):
1. **Arrival (1 min):** Hear Marty out.
2. **Dosing (2-3 min):** Shut the drum valve under the film.
3. **Beds (3 min):** Clear the fouled beds in board order.
4. **Filter 4 (3 min):** Turn the gallery hand wheel while the flood rises.
5. **Bypass (4 min):** Hold the header at 60 while the key carrier goes down the hatch and turns the wheel.
6. **Lift (1 min):** Ride out after the mimic-panel payoff.

The hook moves beside the hatch, and Marty stays off it. Filter 4 and Bypass must not feel like the same wheel twice: Filter 4 is a race against water, Bypass a split-up under a voice.

Marty's L30 greeting (shared talk, Hale's pattern):
- "There you are. Beds are fouled. Black stuff came up through the drains."
- "We take the filters out of the line and let the water go round."
- "Dosing room first, on your left. Drum valve wants shutting."
- "I'll be on the box from the booth. Listen for it."

His first box line repeats "on your left". The grey face later appears at the booth he named. He leaves unsaid: the town, where "round" sends the water, where the booth is, anything about light, why he got down first, the radio warning, and any "trust me". Normal and a little too cheerful.

The dosing room teaches the light rule:
1. A work lamp on a cable stands inside the door, and a black film covers the bund around the valve.
2. As players enter, the film slides to the lamp and snuffs it in plain view, with a wet drag sound and a ripple.
3. The valve comes free, but the film drifts back toward any torch.
4. Solo: point the torch away and the film follows the beam off the valve.
5. Crew: one player holds a light at the far wall as bait while another cranks.

Filter 4 becomes the exam, with the reach spawned on the hand wheel at stage start.

Making the black water readable:
1. A lure tag in BlackWaterReach, so tagged lamps attract it as well as torches.
2. A wet sheen in the torch beam, plus a crawl sound and ripple decals (the ripples cover muted players).
3. A visible creep along the beam for about 1.5 s before a snuff.
4. The bed glow outlines the film.
5. Check sheen and ripples on phones with MobilePerf on.
6. Break the rule once, late: in the chamber the film moves on a player whose torch is off.

2-4 players:
- The greeting fires when the first player reaches the landing.
- Late joiners get a short box line: "Dosing room, on your left."
- The nearest torch draws the film, so co-op means one player baits while another works.
- During Bypass a reach comes for the header crew's torches, so someone leads it off while others pump.
- The sent player alone hears one Marty line the others never hear.
- Pump and crank keep generous touch tolerance.
- Test target: a first-time group of 3 finishes in 12-15 minutes without stalling more than 60 s anywhere.

### The one thing to do first
Add the lamp lure to BlackWaterReach and greybox the dosing room lesson. Then run a timed playtest with someone who has never seen the floor. If that room doesn't land, nothing after it will. Batch the cheap key-hook move and text fixes in the same pass.

## Advisor notes (condensed)
**Contrarian.** Aim the arrival cut at the dosing door, first objective "Go to the dosing room". Cut the fan, paper and Isolate. Three in-person Marty meetings wear him down, so take him off the key hook. Greeting: "Beds are fouled. Black stuff came up through the drains." / "Plant goes on bypass till it's cleaned. Dosing room first, on your left." / "I'll be on the box from the booth." Leave out the town and the booth's meaning.
**First Principles.** The floor has no spine. Two ideas only: the filters come out of the line, and black water goes to light. The drum is already split at arrival, with gas visible through the door glass. A lamp stays lit over the gallery stairs as the signpost. Greeting: "Filters are choking. We take them out of the line, let the water go round." / "Dosing room first, on your left. Drum's split. Shut it off at the bund." / "I'll be on the box from the booth. Whatever it says, it's me on there." His first box line repeats "on your left". In the dosing room a work lamp on a cable dies to the film in plain view, then the player swings it to free the valve.
**Expansionist.** Burst the drum at arrival (heard down the passage). Put the placard right above the valves as a pipe chart. Greeting: "There you are. Something's got into the beds, and the water's coming up black." / "We take the filters out of the line, run it round them, and the town never notices." / "Dosing room first, on your left. I'll be on the box from the booth." Optional: he says the player's name. In the chamber, when the lamp dies, the player's own torch becomes the bait.
**Outsider (player view).** The box confused them ("I kept looking around for him"). The key deadlock felt like a broken game (waited about 3 min). They didn't know what a bund or ferric is, and fled the gas without knowing there was a valve. They want a gas jet beside a glowing valve tag, and a red lamp on the fan lever that goes green. "Two more" adds nothing. The two "go down and turn a wheel" jobs feel the same. The office cut confused them, so trim it to the black-water shot. Scariest moments: the grey face and their own name on the box. "Don't explain it."
**Executor.** Rework the floor, don't rebuild it: every S1 comes from order, text, a bug or missing teaching, not geometry. Quick fixes: the collider (E2), the fan timer cancelled on a wrong valve (B7), the solo text (E4), the hatch line (E3), and a `_Line` priority so F1 skips the queue, with Okafor/Lind held until after GreyFaceAt + 4. L30: "Filters are fouled. We're taking them out of the line for a bit." / "Dosing room, first left. A drum's weeping. Shut it before it goes." / "I'll be on the box from the booth. You'll hear me." / "Whatever else comes over it, it's only me." Show his portrait. Merge Leak and Isolate, cut the ferric valve, and move the key hook next to the hatch at z -98. Teach the light rule with a film and a lamp at the dosing door. Make the Filter 4 bait certain by spawning the reach on the valve. Build order: bug fixes, text, arrival marker plus the L5 leave pattern, stage merge, Studio moves, dosing reach and Filter 4 bait, line priority, then a walking playtest.

## Peer reviews (anonymized round, condensed)
All five reviewers picked **E (First Principles)** as the strongest. Three named B (Outsider) and two named A (Executor) as the biggest blind spot.

Review 1: Strongest E (finds root cause: no spine; two ideas; minute plan; booth payoff). A most practical; C's radio-warning point sharpest. Blind spot B (no stage list/timing, reinforces chores, no water fix). All missed: stragglers/late joiners miss the greeting; four torches (which light does the film chase?); navigation in the dark if light is bait; phones (crank/pump on touch, box subtitles); no timed test.
Review 2 (multiplayer lens): Strongest E; D second (water as co-op problem). Blind spot B (single-player only, keeps fake gas threat). All missed: crew greeting (shared talk like Hale's or per player?); the topside crew pumps a meter ~4 min with nothing frightening; four torches; the box can say different things to each player, compare over voice chat, a Marty line only the sent player hears is the strongest scare available.
Review 3 (story lens): Strongest E (dosing room tied to Marty's plan; "on your left" voice lock; booth payoff). C's radio-warning point sharpest; E's "it's me on there" defuses it. Blind spot A (bug list, keeps chemistry, "it's only me" cancels the Floor 4 warning); D's "town never notices" says the town too early. All missed: the crew does the contaminating themselves, give a moment to notice or ignore where the water goes (guilt, not a cutscene); Marty must earn trust before betraying it: early box advice visibly correct, later one instruction clashes with what the room shows; per-player box lines.
Review 4 (phones/buildability): Strongest E for structure, A for build order: use E's structure and A's build order. Blind spot B (teaches controls, not the threat). All missed: touch players (crank while aiming torch is hard on a phone; MobilePerf halves particles so sheen/haze may not show); muted players need visual cues not just sound; four torches; late joiners; no test measure.
Review 5 (horror craft): Strongest E (safe lesson then dread; "every dying torch reads as it found me"). Blind spot A (bug list, keeps fake gas threat, no pacing/dread). All missed: quiet beats after the flood or grey face; break the rule once late (water moves with torch off); no cost when the water reaches a player; groups dilute fear, separation should do more work than one hatch trip.
