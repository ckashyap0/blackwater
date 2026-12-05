# R44 playthrough packet (Floor 3, solo run 2026-12-05)

For the LLM council. Section 1 is what a player experiences: what they see, hear and read, with timestamps from the server log. Sections 2-5 are for the advisors who see design and code.

## 1. Transcript of a solo run (seconds since the floor became active)

Notation: OBJ = the objective bar at the top of the screen. BOX = the wall intercom panel (bottom of screen: call lamp, static hiss, a speaker name, a picture or "NO VIDEO", the line typing out). TALK = the face-to-face talk panel used with Marty on earlier floors (his face, then yours). TOAST = a short line at the bottom. CUT = the camera takes over, letterbox bars, no control.

Before this floor the player has met Marty in person three times: at the works gate ("Martin Voss, maintenance. Everyone calls me Marty."), on Level 5 beside the lift ("Oh, hello there! Made it down alright?") and on Level 4 in the lift lobby after the power came back ("I think you're seeing things. Don't worry about it."). On Level 4 a supervisor's note said: "Whatever you hear on the radio, don't answer it." Marty's last Level 4 line: "I'm always one floor down."

```
 -1  The lift doors open. CUT (5 s): the camera pushes out over a long hall of six square
     filter beds, pale green glow, one bed black and still. Caption "LEVEL 3   FILTRATION".
  0  Control returns. Dark tiled landing, a passage ahead. Nobody there.
     OBJ: "Shut the valve on the leaking drum"
  4  BOX  MARTY (no video): "You took your time getting to Level Three."
  9  BOX  MARTY: "Dosing room's first on the left, start there."
     On the passage wall: paper "Dosing room notice": "Drum 9 split in the bund. Run the fan
     before you go in."  Sign: "EXTRACT FAN MUST RUN BEFORE ENTRY". Sign: "COAGULANT STORE".
 88  (if still outside) BOX MARTY: "The drum valve's in the bund, down low by the split drum."
108  The player steps into the dosing room. A drum bursts: bang, spray, a hissing yellow gas
     cloud fills the room, two amber beacons spin, an alarm, the screen shakes. Breathing in the
     gas drains stamina and the screen goes hazy.
110  BOX  MARTY: "That's drum nine gone, shut its valve before you breathe much of it."
     (In the room: drums, a low walled bund, consoles labelled DOSING PUMP 1 and 2, a placard on
     the far wall, three valves with coloured tags labelled V1 V2 V3, a fan on the back wall.)
     The bund valve is low by the split drum. It is a CRANK: hold E and circle the mouse.
128  Valve shut. OBJ: "Pull the extract fan lever"
     BOX  MARTY: "Now the fan, the lever's on the back wall."
155  Lever pulled (LEVER: hold E and pull down). The fan spins up and the gas thins over ~10 s.
     OBJ: "Close the ferric line valve"
     BOX  MARTY: "Close off the ferric line, the tags tell you which valve."
     The placard (far wall, ~20 studs from the valves): "DOSING LINE ISOLATION / Ferric
     chloride: ORANGE tag / Aluminium sulphate: ..." The valve tags are orange, blue, green,
     shuffled each run.
165  Wrong valve cranked: TOAST "Wrong line. Check the tag colours against the placard."
     A puff of gas, a shake. (Bug: the gas clears 0.6 s later.)
180  Right valve. OBJ: "Close the filters in the order on the board (0/5)"
     BOX  MARTY: "The board by the hall door says which filters to shut, and in what order."
     The whiteboard at the hall door: "FILTERS - SHUTDOWN ORDER / 1st Filter 1 / 2nd Filter 2 /
     3rd Filter 6 / 4th Filter 5 / 5th Filter 3 / F4 OUT OF SERVICE. DO NOT TOUCH."
     The hall: six beds, each with an inlet console on the centre deck. Black water lies in
     thin films along the drains. It is very dark.
200  The flashlight goes out by itself (the black water crept to it). A red "TORCH OUT" note.
     BOX  MARTY: "You don't need a light to turn a handle."
202  Wrong console held: every bed roars and boils, shake. TOAST "Not that one. Check the board."
210-225  Consoles held in order (hold E 2.5 s each). Each bed churns white and drains.
220  BOX  MARTY: "Two more."
230  Fifth bed shut. CUT (4.5 s): Filter 4 lifts over its edge in a black sheet; lamps on that
     side go out one by one; alarm. Water starts rising across the hall floor.
     OBJ: "Close Filter 4 by hand in the pipe gallery"
236  BOX  MARTY: "Four's console is dead, there's a hand wheel for it down in the gallery."
     (Stairs to the gallery under the deck are at the far end. The hand wheel is under Filter 4,
     labelled "FILTER 4 INLET / HAND". If black water sits on the valve the wheel won't turn:
     TOAST "It won't turn. Something's sitting on the valve." and a hint "Get the water off that
     valve, it goes where the light is." This did not happen in this run.)
     (If the water rises too far, the screen fades and the crew wakes up back in the passage,
     the water a little lower, and Marty says: "Back up, then try it again.")
257  Wheel turned 4 times. BOX  MARTY: "That's four shut, it'll drain off."
261  OBJ: "Take the bypass key off the hook"
     BOX  MARTY: "Meet me by the gallery stairs at the far end."
     At the far end, by a hook labelled BYPASS KEY: Marty, in person, facing the wall. He does
     not turn round. A lock-out tag nearby: "LAMPS OFF BELOW THIS POINT."
279  TALK (his face is NOT shown, only his name):
       Marty: "The wheel's down the hatch, end of the pipe gallery."
       Marty: "Hatch only fits one, so pick who goes."
       You:   "What about the rest of us?"
       Marty: "You stay on the header console, or that wheel won't turn."
     (Bug: his body blocks the key; the game refuses TAKE KEY while he stands there.)
351  BOX  MARTY: "One of you takes the key, just one."
446  Key taken. BOX MARTY: "You'll do."  Marty is gone next time you look.
     OBJ for the key carrier: "Take the key down the gallery hatch"
     OBJ for everyone else: "Pump the header up at the console"
     (Solo: the carrier must ALSO pump; the header console is a PUMP: tap E in rhythm. It holds
     once it reaches 60%. Solo, the objective never says so.)
449-455  "Keep pumping the header (5%)" ... "(55%)" ... "(100%)"
     Above the console: a monitor "CAM 07  BYPASS BOOTH  03:12:00" and a paper "Incident report,
     November 1996": "At 03:12 the pumps restarted. Nobody was at the panel."
481  At the hall entrance, the hatch (sign "HATCH: ONE PERSON AT A TIME"). A clipboard:
     "Statement of T. Okafor": "He was behind the booth glass, grey like wet cement."
     CLIMB DOWN (screen goes black for the climb). A small concrete chamber, a big wheel, a key
     stand, a booth window 8 studs away, dark behind the glass.
     OBJ: "Put the key in the wheel stand"
486  Key in. OBJ: "Turn the bypass wheel (0/3)"
     BOX  MARTY: "Three turns, and it won't budge unless they keep the pressure up."
     Sign by the wheel: "BYPASS: RAW WATER TO TOWN MAIN / KEY HOLDERS ONLY"
492  BOX  {your own name, your own avatar headshot}: "Put your light on, I can't see you."
498  Wheel turned 3 times (CRANK). The chamber lamp dies at turn 2. The bypass roars.
     OBJ: "Turn the bypass wheel (3/3)"
500  BOX  T. OKAFOR (no video, older static): "Voss, is that you on the wheel?"
501  The ambience drops to nothing. A bulb in the booth flickers on: Marty is behind the glass,
     grey all over like wet cement, wet at the mouth, staring at you. He does not move.
     His mouth stays shut.
504  BOX  R. LIND (no video): "He's not answering, pull him out of there."
505  The bulb goes out. It flickers back: the booth is empty, a wet patch on the floor.
     Bulb off. A slow heartbeat.
509  BOX  MARTY: "It's open, get back up to the lift."  OBJ: "Get back to the lift"
513  BOX  {your own name}: "Who were you talking to?"
529  (still in the chamber, solo) CUT (6 s): an office near the landing. A channel of clear
     blue water darkens to black. A wall panel lights up: FILTERS 1-6 (red) -> BYPASS (amber) ->
     CLEAR WATER TANK -> TOWN MAIN, "MAIN VALVE: LEVEL 1 / SHUT".
537  BOX  MARTY: "Nothing goes through the filters anymore, get in the lift."
542  The hall lights die one by one from the far end toward the lift.
549  CLIMB UP.
573  BOX  {your own name, your face}: "I'm still down here at the wheel, where did everyone go?"
     Then three knocks from under the floor, a pause, three more.
576  Back in the lift: BOX MARTY: "See you on Level Two, I'm already there."
```

Total: 9.6 minutes with no walking (teleports between jobs). A first-time crew walking and reading would take longer.

## 2. Stage list (as built, R43)

| # | Stage | Jobs | Verb | Fail / pressure |
|---|---|---|---|---|
| 1 | Leak | bund valve (2 turns), extract fan lever | Crank, Lever | gas drains stamina |
| 2 | Isolate | 1 of 3 valves by tag colour vs placard | Crank | wrong valve = gas puff |
| 3 | Beds | 5 consoles in the board's random order | Hold 2.5 s | wrong one = beds surge, black water rises |
| 4 | Filter4 | hand wheel in the gallery (4 turns) | Crank, plus bait the black water off it with a light | flood rises, push-back to the passage |
| 5 | Bypass | key, hatch (one player), header pump (crew), wheel 3 turns (sent player), grey face | Hold, Pump, Crank | pressure drains if crew stops; intercom imitation |
| 6 | Lift | payoff cut, lights die, walk to lift | Move | darkness snuffs flashlights |

Layout (in-game coordinates, Z runs from the lift at 0 to the far end at -200): lift landing z 0 to -33, passage to -64 (dosing room off to the west at x -37..-64), hall door and service board at z -80, hatch at z -98 (centre), beds 1/2 at -102, 3/4 at -140, 5/6 at -178, header console -168, key hook -200 (east), gallery stairs at the far end, Filter 4 hand wheel under bed 4 (x 11, z -140). Mimic panel office near the landing (x 31, z -38).

## 3. Planned Marty arrival (fixed owner decision)

Marty stands in person by the Floor 3 lift landing when the doors open (new marker, like Level 5's `MartyMarker_Level5Arrival`), with the current M6 model. A talk (new set `L30`) in a few short lines: says what is wrong on this floor, points the crew at the first goal, and hands off the intercom ("I'll be on the box from the booth" or similar). The first intercom line should then sound like him. After the talk he leaves while nobody is looking, like the Level 5 Marty, then later appears at the cross walk and the key hook as now. Open: does this talk show his portrait (L31/L32 hide it)?

How the earlier floors do it: Level 5, Marty waits beside the lift (TalkSets L5), TALK is on at once, talking is optional, he leaves once the shaft gate opens and nobody can see him. Level 4, Marty waits in the lift lobby (TalkSets L4); talking to him is the floor's first objective ("Talk to Marty") and a barrier holds the crew until the talk ends; he leaves once nobody is within 25 studs and nobody can see him.

## 4. Story constraints
- Owner arc: Marty seems trustworthy, turns weird, misleads the crew. His goal: get the crew to contaminate the town's water and turn it black. He abandons them on Floor 1. Psychological horror, no chases, no catching.
- Floor 3's story job: take the filters out of the line so raw water bypasses them toward the town.
- In 1996 an engineer, Voss, went down the same hatch alone; the crew "was still talking to him on the radio" after they lost sight of him. Marty calls himself Martin Voss.
- Floor 2 is the lab; Floor 1 is the town main valve.
- Rules: no new monsters, light gore, short plain objectives, darker lore. Owner wants 12-15 minutes for the floor.

## 5. Code (relevant parts)

Full files: `places/game/src/ReplicatedStorage/Game/Shared/Config/Level3.luau` (lines, timings, beats), `ServerScriptService/GameServer/Floors/Level3Floor.luau` (stages; `_Line` queues intercom lines per player so they never overlap; `_Marty` plays a Config.Marty line once; hints after 90 s with no progress; Marty moves between stands only when unseen), `ReplicatedStorage/Game/Shared/Utilities/RadioLine.luau` (the intercom panel: call lamp, meter, speaker name upper-cased, crew lines show the named player's headshot, others "NO VIDEO"), `ReplicatedStorage/Game/Shared/Utilities/MartyTalk.luau` (face-to-face talk sets; `NoPortrait` hides his face for L31/L32).
