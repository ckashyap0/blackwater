# R44 Floor 3 redesign (Phase 3)

Sources:
- `tasks/R44_floor3_confusion_audit.md` (audit ids such as A2 and E2 below)
- `tasks/R44_playthrough_packet.md`
- `tasks/R44_council.md` (the chairman verdict and five advisors)

Status: design only. Nothing is built. The owner questions at the end decide four forks. Recommended answers are marked, and the design below assumes them.

## The idea in one line
Floor 3 runs on two ideas and cuts every job that serves neither:
1. **The filters come out of the line.** Marty says it at the door.
2. **The black water goes to light.** The dosing room shows it once, safely. Filter 4 tests it under pressure. The chamber breaks it.

**Rework, not rebuild.** Every serious confusion in the audit comes from stage order, a missing line, a bug or no teaching moment. None of it comes from the rooms. The geometry, the job modes, the cuts, the flood, the push-back, the reaches and the grey face all work. We keep them and rebuild the flow.

## Marty arrival script

**Where.** A new marker `Level3.MartyMarkers.MartyMarker_L3Arrival` on the landing, just right of the lift doors, facing the cabin. He uses the same single Level 3 Marty (M6 model and maps, unchanged). `Level3Floor:Prepare` puts him there instead of stand A.

**Talk set.** `TalkSets='L3A'`, so MartyTalk plays `L3A1` the first time and `L3A2` after that. The set is shared like Hale's: whoever starts it starts it for everyone within 160 studs (ElevatorService `_OnMartyTalk` already does this). `NoTurn` is off here, so he turns to the talker like on Floors 5 and 4.

**Portrait: shown.** This is the last time players see his face on Floor 3. From the bypass onward, every word from him comes through the box with NO VIDEO. Losing the face then reads as a change.

**When TALK opens.** At once, like Level 5. The objective reads "Talk to Marty" (owner question 1).

`L3A1`, each line under 90 characters:

| who | line |
|---|---|
| him | There you are. Beds are fouled. Black stuff came up through the drains. |
| him | We take the filters out of the line and let the water go round them. |
| him | Dosing room first, on your left. Shut the valve on the drum. |
| him | I'll be on the box from the booth. |
| you | The box? |
| him | The intercom. On the walls. You'll hear me. |

`L3A2`: him: "Dosing room. On your left."

**What he leaves unsaid:**
- the town, and where "round them" sends the water
- where the booth is
- anything about light
- why he got down here first
- the Floor 4 radio warning
- any "trust me" or "it's only me"

He names the box as routine and never vouches for it, so Okafor's "don't answer the radio" keeps its bite. Normal, a little too cheerful.

**His first box line**, after he has gone, repeats his own phrase so the ear links the box to the man: "Dosing room, on your left. That drum valve." The speaker name reads MARTY with NO VIDEO, which is the panel players will see for every later line.

**How he leaves.** The Level 5 pattern. Once someone has finished the talk (`EHMartyTalkedL3A`) and nobody can see him (the same check as MartyDirector's `seen`, plus nobody within 25 studs), the floor removes him from the landing. He then works his stands as now: stand A, the cross walk, silent and seen from the hall. **He no longer stands at the key hook** (owner question 3). At the end he waits at stand D, the passage end, for the walk out.

**Late joiners and stragglers.** A player who arrives after the talk has finished gets one box line on their own screen: "Dosing room, on your left." The objective still says where to go.

**Does it tell one story?**
- The greeting says he will be on the box from the booth.
- The box speaks in his voice, then in other voices.
- Okafor's statement at the hatch says "He was behind the booth glass".
- The grey face appears at that booth.
- His "booth" line pays off in the one place he said he would be. His mouth stays shut, and the box keeps talking.

## New stage list

Target: about 13 minutes for a first-time crew of 3, with no stall over 60 s.

| # | Stage | Single goal | How the player learns it | Fail state | Payoff |
|---|---|---|---|---|---|
| 0 | Arrival (1 min) | Talk to Marty. | Marty in person, face shown. Objective "Talk to Marty". | None. A late joiner gets a box line. | The plan stated in plain words, and the box introduced by its owner. |
| 1 | Dosing (2-3 min) | Shut the drum valve. | **Sight:** on entry a work lamp at the far end of the bund is on; a black film slides across the floor to it, ripples, and the lamp dies (a wet drag sound and visible ripple rings, for muted players). The film now lies over the drum valve. A second lamp switch ("WORK LAMP 2") on the far wall. Switch it on: the film crawls toward it and off the valve. Crank the valve (2 turns) before the film reaches the lamp and snuffs it. Then it slides back. **Box (40 s stall only):** "It goes where the light is." | Too slow: the lamp dies, the film returns, and you switch the lamp on again. Stamina drains if you stand on the film. Nobody is hurt. | The valve is shut, and players have seen the rule with their own eyes before it can cost them anything. |
| 2 | Beds (3 min) | Close the five running filters in the board's order. | The board at the hall door (kept; it is the clearest puzzle on the floor). Box: "Board by the hall door. Shut them in that order." | Wrong bed: every bed surges, and the film climbs toward any lit torch. | Each bed boils white and drains. |
| 3 | Filter 4 (3 min) | Shut Filter 4's hand wheel in the gallery while the hall floods. | The cut (kept). One lamp stays lit over the gallery stairs as a signpost. Down there the film already lies on the hand wheel (spawned there at stage start, every time). A lure lamp switch sits at the far drain. Solo: switch it on, then run back and crank in the dark. Crew: one stays by the lamp, or holds a torch at the far drain, while another cranks. | Too slow: the flood rises, push-back to the passage, the water drops a stage (kept). | The flood drains. The rule players learned now saved them. |
| 4 | Bypass (4 min) | Turn the bypass wheel three times while the header holds pressure. | The key now hangs **beside the hatch** at the hall entrance. Box (Marty, NO VIDEO): "Key's by the hatch. One goes down. The rest keep the header up." Objectives: crew "Pump the header (n%)", carrier "Take the key down the hatch". **Solo:** "Pump the header to 60%" first, then "Take the key down the hatch". Okafor's statement at the hatch. | The header drains if nobody pumps, and the wheel stalls. A reach creeps up the console drain toward the crew's torches, so someone leads it off (2+ players). Imitation lines (kept). | The grey face at the booth glass, on its own: no intercom box over it. Marty's F1 line plays at GreyFaceAt + 3 as designed. Okafor and Lind wait until after the face. |
| 5 | Lift (1 min) | Get back to the lift. | Payoff cut, trimmed to the clear water going black plus one panel shot. Lights die from the far end. | The darkness snuffs torches. | Back in the lift: "See you on Level Two, I'm already there." Three knocks on the roof. |

**Cut:**
- **Isolate (the ferric valve).** It caused B6, B7 and B8 and teaches nothing the floor uses.
- **The extract fan job.** The fumes clear on their own (owner question 2).
- **The dosing notice text** that said the opposite of what the game does. It becomes "Lamps off in the bund. Report any black water."
- **Marty's key hook talk (L31/L32).** He moves off the hook, which removes the E2 deadlock and the wrong directions in E3.
- **"Two more."** The objective counts already.

**Moved:** the key hook, from z -200 to beside the hatch at z -98 (a wall prop and a plate). The header console stays at z -168, so the split-up still puts 70 studs and a floor between the carrier and the crew.

## Making the black water readable and scary
1. **Lamps lure it.** BlackWaterReach today chases only flashlights. Add parts tagged `BWLure` (a work lamp with a Light) as targets beside lit torches, with the same sense and creep rules. The film snuffs a lure lamp the same way it snuffs a torch: the light dies and comes back after `ClearSeconds` with nothing near. This one change powers the dosing lesson, the Filter 4 exam and the solo bait.
2. **See it move.**
   - A wet sheen: the film's ripple texture goes brighter and faster on segments inside the local player's torch cone.
   - Ripple rings at the moving head.
   - A crawl sound at the head while it advances.
   - Bed glow already back-lights the hall films.
   - Check all of it with MobilePerf on (touch), where particles halve.
3. **A visible warning before a snuff.** The head advances at walking pace, so with the sheen the player sees it coming up the beam for about 1.5 s before the light dies. "TORCH OUT" moves up to the centre-bottom and gets bigger (R42 3.10).
4. **Break the rule once, late.** In the bypass chamber, at wheel turn 2 when the chamber lamp dies, the chamber reach R8 advances toward the sent player whether their torch is on or not. It stops 6 studs short. Nothing is hurt. It only proves the rule no longer protects them.
5. **What it costs.** Losing your light, plus a stamina drain and a slow walk on the film, as now. No damage (owner rule: no catching, light gore).

## 2-4 players
- **One shared greeting.** The first player to hold TALK starts it for everyone nearby. Late joiners get the box line.
- **The nearest torch draws the film**, so co-op means one player baits while another works: dosing room, Filter 4, and the reach at the header console during the bypass.
- **One line only the sent player hears.** At the wheel, right after the key goes in, Marty on the chamber box (NO VIDEO): "Don't tell them what you see." The others never hear it, and voice chat does the rest. It replaces D8 for the sent player. The crew still gets the pressure line.
- Pump and crank keep their current touch tolerances. Crank on a phone while a torch is needed: the lure lamp switch lets a phone player bait without aiming.

## Bugs fixed on the way
- E2: Marty's collider blocks the key. Moot once he leaves the hook. His `Collider` also gets CanQuery off so no future stand can block a job.
- B7: the wrong-valve gas timer. Moot once Isolate is cut.
- E4: the solo header text.
- E8: `_Line` gets a priority flag. F1 skips the queue at GreyFaceAt + 3. Okafor and Lind (solo S2/S3) are held until GreyFaceAt + 5.5.
- A2/B3: the stuck-hint timer starts at stage start, and no hint names something that has not happened yet.
- E7 [UNCLEAR]: wheel turns 2 and 3 landing 1.2 s after turn 1. Check InteractionService's Crank cap during the build. If stored effort is credited in a burst, cap credit per report.

## Text (all player text, checked against the writing rules: short, plain, no "X, so Y")

| key | where | line |
|---|---|---|
| Obj Arrival | bar | Talk to Marty |
| Obj Dosing | bar | Shut the drum valve |
| Obj Dosing (film on valve) | bar | Get the black water off the valve |
| Obj Beds | bar | Close the filters in the board's order (%d/5) |
| Obj F4 | bar | Shut Filter 4 by hand, gallery stairs at the far end |
| Obj Key | bar | Take the key by the hatch |
| Obj Header | bar | Pump the header (%d%%) |
| Obj Solo header | bar | Pump the header to 60%, then take the key down |
| Obj Sent | bar | Take the key down the hatch / Put the key in the stand / Turn the wheel (%d/3) |
| Obj Lift | bar | Get back to the lift |
| M1 | box, after he leaves | Dosing room, on your left. That drum valve. |
| M2 | box, valve shut | Good. Hall door, there's a board. Shut them in that order. |
| M3 | box, first snuff in the hall | You don't need a light to turn a handle. |
| M4 | box, after the F4 cut | Four's console is dead. Hand wheel, down in the gallery. |
| M5 | box, push-back | Back up. Try it again. |
| M6 | box, F4 shut | That's four. It'll drain. |
| M7 | box, bypass start | Key's by the hatch. One goes down. The rest keep the header up. |
| M8 | box, crew, key in | Keep that header up. |
| M8s | box, sent player only | Don't tell them what you see. |
| F1 | chamber box, during the face | It's open. Come back up. |
| G1 | box, lift stage | Nothing goes through the filters now. Get in the lift. |
| G2 | box, in the lift | See you on Level Two. I'm already there. |
| Hint Dosing | box, 40 s stuck | It goes where the light is. |
| Hint F4 | box, 40 s stuck on the wheel | Put a light at the far drain. |

The imitation lines (S1-S4, K1-K3, R1, solo Okafor/Lind) stay as written.

## What the council said that I rejected, and why
- **Keep the drum burst, gas and fan (Executor, Expansionist).** Rejected in my recommendation. The gas is a second threat that competes with the black water and never pays off. Owner question 2 lets the owner keep the burst as a one-off spectacle with no job.
- **Move the hatch to the far end (First Principles, Expansionist).** Rejected. The chamber and booth sit under the hatch. Moving the key hook beside the hatch fixes the same hall crossing for a fraction of the work.
- **"Whatever else comes over it, it's only me" / "Whatever it says, it's me on there" (Executor, First Principles).** Rejected. Both defuse the Floor 4 warning the floor depends on.
- **"The town never notices" (Expansionist).** Rejected. It names the town in minute one, and the owner wants the town reveal saved for Floor 1.
- **Marty says the player's name before anyone told him (Expansionist).** Rejected for now. He already knows names from the gate talk ("{name}"), so it would not read as wrong.
- **A choice about contaminating the town (story reviewer).** Rejected. The owner's ending choice belongs to Floor 1. The wheel sign ("RAW WATER TO TOWN MAIN") stays as the quiet notice.
- **Separate the crew more (horror reviewer).** Partly taken. The key split stays, and the lure job splits the crew at Filter 4. No forced teleports.
- **Quiet beats.** Taken. After the Filter 4 drain and after the grey face there are 20-30 s with no line, no objective change, only ambience.

## Build plan (Phase 4, after the owner answers)
1. Commit. Back up `Level3` to `ServerStorage.BackupR44`.
2. Studio:
   - arrival marker
   - key hook moved beside the hatch
   - two lure lamps in the dosing room and one at the gallery's far drain, with their switches
   - one lamp over the gallery stairs
   - dosing reach re-pathed over the drum valve
   - Filter 4 reach rest on the hand wheel
   - console-drain reach for the bypass
   - dosing notice text
   - fan lever and ferric valves left in place as dressing with their jobs off
3. Code:
   - `Config.Level3`: stages, text, lines
   - `Level3Floor`: Arrival and Dosing stages, Isolate and fan removed, arrival Marty plus the leave-unseen step, lure switches, F4 spawn, solo text, `_Line` priority, quiet beats, sent-only line
   - `BlackWaterReach`: `BWLure` targets and the late rule break
   - `FiltrationController`: sheen, ripples at the head, crawl sound
   - `MartyTalk`: `L3A1`/`L3A2`
   - `Level3Checks` updated
4. Selene and StyLua on touched files only. Push with hash guards. Playtest solo start to finish, rerun the Phase 1 audit, run the dev checks, check that Floor 2 loads. Save, do not publish.

## Owner questions (answer before Phase 4)
1. **Marty's greeting at the lift.** (a) **A required "Talk to Marty" objective, with the passage blocked until the talk ends, like Floor 4 (recommended).** (b) It plays by itself when the first player walks up to him. (c) Optional, like Floor 5.
2. **The drum burst and the yellow gas in the dosing room.** (a) **Cut the gas and the fan job, and teach the black water instead (recommended).** (b) Keep the burst as a short spectacle when you walk in, gas clearing by itself, with no fan job. (c) Keep the burst, gas and fan job as they are.
3. **Marty at the bypass key.** (a) **He stays off the hook and gives the split-up briefing over the intercom; his face is never seen again on Floor 3 (recommended).** (b) He stands beside the hook in person, with the cold no-portrait talk.
4. **Scope.** (a) **Rework the floor in its current rooms as above (recommended).** (b) A full rebuild with new rooms and layout.

## Build notes (Dec 5)
- The key hook did **not** move. The audit's E3/G4 were wrong: the hatch is at the end of the pipe gallery, one level down, reached from the stairs beside the key hook. M7 became D1: "Key's by the gallery stairs, one takes it down the hatch and the rest pump."
- Every Marty line is one sentence (a check enforces it). Solo hears D8s at the stand.
- The fan, the isolation valves, the placard and the beacons stay in the room as dressing with no job.
