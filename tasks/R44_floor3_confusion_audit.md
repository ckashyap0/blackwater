# R44 Floor 3 confusion audit (Phase 1)

Played 2026-12-05 in Studio (Game place), solo, from the Floor 5 and 4 skips to the lift at the end of Floor 3. Every job went through the real `ClientAction` remote (Begin/Continue/End interaction, request ids from 600000), so the server ran its own checks. I teleported between jobs instead of walking, so walking time and getting lost on foot are estimates from the layout. Screenshots showed the HUD only (the Game window is not visible to the capture), so visual notes come from geometry and earlier screenshots in `R42_floor3_triage.md`. A server logger recorded every objective, Marty line, intercom line, beat and toast. The full timestamped transcript is in `tasks/R44_playthrough_packet.md`.

Run order this time: board order 1, 2, 6, 5, 3. Ferric valve V3. I made one mistake on purpose at each puzzle (V1 first, Filter 3 first).

Columns: **Stage**, **What the player sees and hears**, **What the game expects**, **The gap**. Severity: S1 = a first-timer stalls or quits here. S2 = they get through, confused or by luck. S3 = a rough edge.

## A. Arrival and the intercom

| # | Sev | Stage | Sees and hears | Expects | Gap |
|---|---|---|---|---|---|
| A1 | S1 | Arrival, 0-9 s | A 5 s letterbox cut over the hall ("LEVEL 3 FILTRATION"). Then the intercom box pops up: a call lamp, static, a "NO VIDEO" picture, the name MARTY: "You took your time getting to Level Three." | That players know Marty is speaking over a wall intercom and should listen to the box. | Nothing on the floor introduces the box. On Floors 5 and 4 Marty talks face to face through the MartyTalk panel, with his face. Here a new panel with a different look talks with no face. The player meets a new device and a voice in the same second. The line itself is a jab, not a reason to listen. |
| A2 | S1 | Arrival, 9 s | Intercom: "Dosing room's first on the left, start there." Objective since the doors opened: "Shut the valve on the leaking drum". | Go into the dosing room. | The objective names a leaking drum that has not leaked yet (the drum splits only when you step into the room). The player reads "leaking drum", looks around the landing, and sees nothing leaking. Marty says "start there" without saying what is wrong or why it matters. |
| A3 | S2 | Arrival | Marty is not on the landing. The story rule is "he is always already there when the doors open". He stands far off on the hall cross walk, which you cannot see from the lift. | (none) | Floors 5 and 4 open with Marty in person. Floor 3 breaks the pattern, so the voice on the box feels like someone else. Players who never look at the cross walk never see him on this floor until the key hook. |
| A4 | S2 | Arrival | Hall view in the cut, then the player is back in the lift with no light ahead. | Walk down the passage. | The cut shows the filter hall (straight ahead) but the first job is in a side room on the left. The cut points players the wrong way. |
| A5 | S3 | Arrival | Intercom "A1" plays 6 s after Activate, while the arrival cut is still ending, so the box can fade in under the letterbox. | (none) | The first line can be missed (RadioLine hides during `EHCinematic`). |

## B. Dosing room (Leak stage)

| # | Sev | Stage | Sees and hears | Expects | Gap |
|---|---|---|---|---|---|
| B1 | S1 | Before entry | The passage has a paper "Dosing room notice": "Drum 9 split in the bund. Run the fan before you go in." A sign: "EXTRACT FAN MUST RUN BEFORE ENTRY". | The opposite: walk in, which bursts the drum, then crank the valve, then pull the fan. | The paper says the drum has already split and the fan comes first. The game splits the drum on entry and locks the fan until the valve is shut ("Shut the drum valve first."). The floor teaches a rule and then punishes following it. |
| B2 | S1 | Entry | Drum burst: hiss, spray, gas haze, amber beacons, alarm, shake. Stamina drains in the fumes. 2 s later: "That's drum nine gone, shut its valve before you breathe much of it." | Find the bund valve, low by the split drum, and crank it (2 turns). | The haze hides the room (R42 3.7: one flat ochre wall). "Drum nine" means nothing: the drums carry no visible numbers from the door. The valve sits low in the bund, under the haze. The crank is a new verb the floor never shows: the player has to discover that circling the mouse turns it. |
| B3 | S2 | Entry | Stuck hint at 88 s, before I had entered: "The drum valve's in the bund, down low by the split drum." | (none) | The hint fires on a 90 s timer from arrival, so a slow crew hears about a split drum that has not split. Same root as A2. |
| B4 | S2 | Valve shut | "Now the fan, the lever's on the back wall." Objective: "Pull the extract fan lever". | Pull the lever on the back wall, in the haze. | Fine once you find it, but players don't know why the fan matters. Nobody says the fan clears the gas. If the fumes clear on their own later, the lever reads as a chore. |
| B5 | S2 | Room dressing | Labels "DOSING PUMP 1" and "DOSING PUMP 2" on consoles (left from R41). | Ignore them. | Two labelled consoles that do nothing pull players away from the real jobs. They look more like jobs than the valve does. |
| B6 | S1 | Isolate | "Close off the ferric line, the tags tell you which valve." Objective: "Close the ferric line valve". Three valves V1-V3 with coloured tags. | Read the placard (ferric chloride = ORANGE tag), then crank the orange valve. | A 13-year-old does not know what "ferric" is. The placard that decodes it hangs at (-48, 26, -78), about 16-28 studs from the valves, behind the player when they face the valves. Nothing points at it. The valve tags show V1-V3, not chemical names. |
| B7 | S2 | Isolate, wrong valve | Toast "Wrong line. Check the tag colours against the placard." A short gas burst and shake. | Try again. | **Bug:** the wrong valve sets `FumesActive=true`, but the fumes were still on from the fan delay, and that delay turned them off 0.6 s later (log 165.1 -> 165.7). The 9 s gas surge does not happen. The mistake costs nothing, so players learn to guess. |
| B8 | S2 | The whole room | Three jobs: crank, lever, crank. | (none) | Why are we doing this? The floor never says how shutting the dosing line serves the bypass or the plan. The player works through a list. |

## C. Filter beds (Beds stage)

| # | Sev | Stage | Sees and hears | Expects | Gap |
|---|---|---|---|---|---|
| C1 | S2 | Beds start | "The board by the hall door says which filters to shut, and in what order." Objective: "Close the filters in the order on the board (0/5)". | Read the whiteboard, then hold E on five consoles in that order. | This works. The board is the one clear puzzle on the floor. Two problems: the order is random, so it carries no meaning (why this order?), and the player must walk back to the board to check it. |
| C2 | S2 | Beds | Flashlight snuffed in the hall. "You don't need a light to turn a handle." | Keep going in the dark. | The first snuff explains nothing. The black water is hard to see in the dark hall (R42 3.1), so players see their light die and don't know why. The light rule is never taught before it bites. The lamp tag ("LAMPS OFF BELOW THIS POINT") sits at the far end by the key, too late. |
| C3 | S3 | Wrong bed | Bed surge, roar, shake, toast "Not that one. Check the board." | Close the right one. | Reads well. The surge lifts the black water, but the player can't see that. |
| C4 | S3 | Beds | "Two more." after three. | (none) | Fine. |

## D. Filter 4 (flood)

| # | Sev | Stage | Sees and hears | Expects | Gap |
|---|---|---|---|---|---|
| D1 | S2 | Filter 4 cut | 4.5 s cut: Filter 4 lifts over its weir, lamps drown, alarm. 6 s later: "Four's console is dead, there's a hand wheel for it down in the gallery." Objective: "Close Filter 4 by hand in the pipe gallery". | Find the gallery stairs at the far end of the deck, go down, crank the hand wheel (4 turns) before the flood forces a push-back. | Nobody has shown where the gallery is. The board said "F4 OUT OF SERVICE. DO NOT TOUCH" a minute ago, and now the job is to touch it. The objective doesn't say where the stairs are. |
| D2 | S1 | Filter 4 wheel | I cranked it shut in about 10 s. No stall. | The R43 design: black water sits on the valve, and a second player (or a thrown light) draws it off so the wheel can turn. | **The bait puzzle did not happen.** My light was out (snuffed earlier), the reach stayed away, and the wheel turned at once. The floor's only use of the light rule as a tool can be skipped by accident, and in solo the player may never learn it exists. When it does trigger, the only clue is a toast "Something's sitting on the valve" and a hint. |
| D3 | S3 | Push-back | Not triggered (I was fast). | (none) | Not tested this run. |

## E. Bypass (key, hatch, header, wheel)

| # | Sev | Stage | Sees and hears | Expects | Gap |
|---|---|---|---|---|---|
| E1 | S1 | Bypass start | Intercom: "Meet me by the gallery stairs at the far end." Objective: "Take the bypass key off the hook". | Go to the key hook (far end, right side), talk to Marty or not, take the key. | Two different instructions at once: Marty says "meet me", the objective says "take the key". Neither says where the hook is. |
| E2 | S1 | Key hook | Marty stands facing the hook (no turn, no portrait). TALK gives the L31 talk. | Take the key off the hook. | **Bug, blocks the floor:** Marty stands between the player and the key. His `Collider` (CanCollide) occludes it, and the server rejects TAKE KEY with `Occluded` from every angle I tried (front and both sides). He only leaves once the key is carried or installed, so the crew deadlocks. It plays as "the key doesn't work". I could only finish by turning his collider off. |
| E3 | ~~S2~~ withdrawn | Key hook | L31: "The wheel's down the hatch, end of the pipe gallery." / "Hatch only fits one, so pick who goes." | (none) | The hatch is not at the end of the gallery. It sits at the hall entrance (z -98), 100 studs back the way you came. The line sends players the wrong way. |
| E4 | S1 | Solo header | Solo, carrying the key, the objective switches to `TaskTextSent`: "Take the key down the gallery hatch". | Pump the header console to 60% first (it latches in solo), then go down. | The solo player is the "sent" player, so the objective skips the pump. Down at the wheel it won't turn ("The wheel won't move without pressure."), and the hint says "Somebody has to keep pumping the header", but solo there is nobody. A solo player has to work out alone that they must climb back up and pump. |
| E5 | S2 | Header console | "Keep pumping the header (5%)..." in steps of 5%. | Tap in rhythm. | The pump verb is new and never shown. Solo latches at 60% and jumps to 100%. Fine once found. |
| E6 | S2 | Chamber | "Three turns, and it won't budge unless they keep the pressure up." Then, in my own name: "Put your light on, I can't see you." | Crank three turns. | Solo, the first imitation line comes in the player's own name and face. That is the scare, but nothing on this floor has set up "the box lies" yet, so it reads as a bug ("why is my name on it?"). |
| E7 | S3 | Wheel | Turn 1 took about 10 s of cranking, then turns 2 and 3 landed within 1.2 s. | (none) | [UNCLEAR] It looks like effort stored while the pressure check held the wheel was credited in a burst once it could turn. The tension of three slow turns collapses into one. Check the Crank cap in InteractionService. |
| E8 | S2 | Grey face | Okafor "Voss, is that you on the wheel?" (499.7), Lind "He's not answering, pull him out of there." (504.0), Marty "It's open, get back up to the lift." (508.9, not at GreyFaceAt + 3 = 501.6). | The face at the glass with Marty's line at 3 s. | The intercom queue pushes F1 back 7 s, so Marty's line lands after the face is gone, and two intercom boxes cover the bottom of the screen during the face (same as R42 3.5). |

## F. Payoff and lift

| # | Sev | Stage | Sees and hears | Expects | Gap |
|---|---|---|---|---|---|
| F1 | S2 | Payoff cut | Solo: the cut plays 20 s after the face even though I was still down in the chamber. | Climb up, then the cut. | The cut has no context from inside the chamber. |
| F2 | S3 | Lift | "Nothing goes through the filters anymore, get in the lift." Lights die from the far end. Reveal "I'm still down here at the wheel, where did everyone go?" in my own name. "See you on Level Two, I'm already there." | Walk back to the lift. | Works. The reveal lands for solo only if the player waits; it fired 24 s after I climbed up. |

## G. Across the floor

| # | Sev | Gap |
|---|---|---|
| G1 | S1 | **No reason to care.** The floor never says, in plain words, what the crew is doing and why: "the filters clean the water; we're switching them off so raw water goes round them". The wheel sign ("RAW WATER TO TOWN MAIN") and the mimic panel say it at the very end. Every job before that is a list item. |
| G2 | S1 | **Three new verbs (crank, lever, pump) and two new UIs (intercom box, fumes HUD) arrive in the first five minutes with no teaching moment.** Floors 5 and 4 use the same verbs now, so players may know crank and lever. The intercom is new to Floor 3 and never set up. |
| G3 | S1 | **The light rule is the floor's signature and it is never taught before it bites.** Players lose their light, don't see why, and the one job built to use it (the Filter 4 bait) can be skipped. |
| G4 | ~~S2~~ S3 (corrected) | **Walking back and forth.** Lift -> dosing room (left) -> hall board (entrance) -> beds (all along the hall) -> gallery stairs (far end) -> Filter 4 wheel (middle, below) -> key hook (far end) -> header console (far third) -> hatch (entrance) -> lift. The hatch at the entrance and the key at the far end make the crew cross the whole hall twice. |
| G5 | S2 | **Marty's voice and the "fake" voices share one box.** In solo the box shows MARTY (no video), then the player's own name, then T. OKAFOR and R. LIND. Without a set-up, players can't tell which voices are "real". |
| G6 | S2 | **Six stages, 12-15 jobs.** My run took 9.6 min with teleports. With walking, reading and dying lights, a first crew likely spends 15-20 min. Leak + Isolate is a long opening for a floor whose payoff is the bypass. |
| G7 | S3 | Signage contradictions: "EXTRACT FAN MUST RUN BEFORE ENTRY" vs the fan being inside and locked; "F4 DO NOT TOUCH" vs "close Filter 4 by hand"; "NO LONE WORKING BELOW DECK" vs one person down the hatch (this one is on purpose; keep it). |

## What works (keep)
- The service board order puzzle (C1) is clear and makes players read.
- The Filter 4 cut and the flood are a strong mid-floor beat.
- The key carrier split, the grey face set-up (Okafor's statement at the hatch) and the solo reveal at the end land when they play in order.
- The payoff cut (clear water turning black, mimic panel to the town main) states the stakes, just too late.

## Not covered
Multiplayer (the K lines, the crew-side monitor, the header handoff), phones, real mouse/keyboard input (all jobs through the remote), the push-back, the true walking time, and anything visual beyond geometry (the Game window was not visible to screen capture).

## Correction (Dec 5, after the build)
- **E3 was wrong.** The hatch (z -98) sits at the end of the pipe gallery, one level down. The gallery runs from the stairs at the far end (z -198) back under the hall to the hatch. Marty's old line was right. I read the hatch's z and called it "the hall entrance" without checking which level it is on.
- **G4 shrinks to S3.** The key hook (z -200) sits at the top of the gallery stairs, so the carrier takes the key, goes down the stairs and walks the gallery to the hatch. There is no second crossing of the hall. The key hook was not moved; the new D1 line says "Key's by the gallery stairs".

## Rerun after the R44 build (Dec 5, solo, Studio, jobs through the remote)
| Old # | Now |
|---|---|
| A1-A4 (no greeting, no reason, box never set up) | Marty waits at the landing. "Talk to Marty" is the objective, and a barrier holds the passage until the 28 s L3A1 talk ends. The talk gives the reason (beds fouled, take the filters out of the line), the first goal (dosing room, drum valve) and names the box ("The intercom. On the walls. You'll hear me."). M1 comes over the box 2 s after the passage opens. He left the landing unseen 95 s later and was at stand A. |
| B1-B5 (fan, gas, isolation tags) | Cut. The dosing room teaches the light rule: walking in wakes the film, it puts out the kerb lamp and sits on the drum valve ("Get the black water off the drum valve"). The work lamp switch draws it off; the valve frees and the objective goes back. With the torch on, the film came back for the torch in 7.6 s, reached the player at the valve, put the light out and Marty said "You don't need a light to turn a handle." With the torch out, relighting the lamp freed the valve and it shut. |
| C1 | Unchanged, passed (board order 5,1,2,6,3). |
| D1-D4 | Filter 4 starts with the film on the valve; the sump lamp at the stairs draws it off, then the wheel shuts (E1, E3 lines in place). |
| E1-E6 | Solo: "Pump the header to 60%, then take the key down" with a live percentage, then key, hatch, stand, three turns. The chamber film creeps in at turn 2. |
| E7 | Turns landed 1.8 s and 1.5 s apart at the capped rate. Not a burst; left as is. |
| E8 | Okafor's line came before the face; Marty's F1 lands 3 s into the face (urgent). Other lines wait until the face has gone, then queue one after another (fixed after this run: they used to release together). |
| F1-F2 | Payoff cut, G1, lights die, Lift stage, reveal line: all played. |
| New | Solo heard the crew version of D8 ("unless they keep the pressure up"): fixed to D8s. |
| G1-G3 | Addressed by the talk, the dosing lesson and the D/E lines. G5 still open (the box looks the same for Marty and the 1996 voices). G6: four stages before the bypass instead of five. G7: the fan and isolation dressing remain as inert props. |

Not covered in the rerun: multiplayer, phones, real mouse/keyboard input, the push-back, walking time, and visuals (Game window not visible).
