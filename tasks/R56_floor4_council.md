# Floor 4: council playthrough

22 December 2026, about 23:35 to 23:58. Five advisors played the floor from one pack (`R56_floor4_evidence.md`, contact sheets, the quality bar), without seeing the auditor's findings. Five reviewers judged the anonymous answers. A chairman wrote the verdict. The question is in `R56_floor4/council_question.md`. Nobody in the council ran the game: they worked from recorded play and pictures.

## Claims checked before they enter the plan

| # | Claim | Check | Result |
|---|---|---|---|
| C1 | The 28 s restart is dead time | `Level4Floor:_RebootStep`: progress only rises with time while someone stands in the room. Played twice: nothing to do | ACCEPTED |
| C2 | Marty can come at a running player head-on | `MartyFloor4:_ChaseSpawn` picks a core room corner only if nobody sees it. With all four corners in sight it falls back to `_NearSpawn`, then `_FarSpawn`. Seen live: 139 studs away, in by the only door at 14 s | ACCEPTED for the start point. The head-on meeting is inferred: nobody has run it at real speed |
| C3 | Four windows cover good machines; dials and radio cannot fail | `win2/`, `ControlRoomController` | ACCEPTED |
| C4 | Wire colours differ between box and window | `mach2/`, `win_Wires` | ACCEPTED |
| C5 | Breakers rely on colour alone, label plates are blank | `shots2/breaker.jpg`: five blank plates; the yellow block faces an orange lever | ACCEPTED |
| C6 | Objective text sits on the machine screen | `shots2/breaker.jpg`, `dark2/dark_core_console.jpg` | ACCEPTED for a player who stands close and looks level |
| C7 | The red button is lost in a red room and the outline covers the whole desk | `dark2/dark_core_console.jpg` | ACCEPTED |
| C8 | One idle player blocks the restart and the lift | `Level4Floor` reboot start needs all standing crew inside | ACCEPTED |
| C9 | A first visit can open the server door on nothing | `MartyF4Scares`: `FIRST={door='drop'}`, so the first run always gets the head from above. `MAX_FAKES=1` | REJECTED. The pack did not say this. Still true: a first visit draws two of four larger scares |
| C10 | The upload window's `VOSS_M.rec` stalls | `ControlRoomController:678` "ERR 0x2F file not found - retrying" | ACCEPTED |
| C11 | "Lift's right there. Go on." sends a new player the wrong way | It plays only on a second talk | REJECTED as a first-visit fault. It stays a weak line |
| C12 | New props in Hall B can snag a sprinting player | `dark2/dark_hallB_E`, `_W` show scaffolding, a barrier, a cone and a drum rack along one wall; about half the width stays clear | NOT VERIFIED. Run it |
| C13 | Marty passes for a teammate in red light | `dark2/dark_hallB_W`: dark hair, dark shirt, back turned | ACCEPTED as a risk, inferred |
| C14 | The paid revive returns a player into the same trap | A revive on this floor stands the player up in the core room and he comes again (`SetCheckpoint` in the chase start) | ACCEPTED. What to do is the owner's choice |
| C15 | Removing the windows removes the trigger of "behind you" and the room noises | Both listen for an open job window (`F4TaskDread`, `MartyFloor4`) | ACCEPTED. The plan must move the trigger |
| C16 | "Stay in the control room" on the desk screens pays off nowhere | Pack, texts | ACCEPTED. Best unused idea on the floor |
| C17 | Nothing teaches the vents | Five vents, prompt OPEN VENT, no job or text uses them | ACCEPTED |
| C18 | Send a player out to reset a breaker during the restart | Overruled by the chairman: a lone player would walk into a hunt that ends the run | REJECTED |
| C19 | A teammate calls out Marty from the CCTV desk | The CCTV picture does not work yet (fix on its way) | REJECTED for now |

# The verdict

## Where the Council Agrees

- The 28 s wait is the low point. The climax of the floor is a loading bar.
- The jobs stretch is dull. The black job windows hide the new machines, two jobs cannot fail, and the radio answers nobody.
- The latest chase began 139 studs away and came in by the only door. All five infer that a running player meets him head-on. Alone, that ends the run.
- The server door scare, the blackout and the breakers work.
- One idle player blocks both the restart and the lift.
- The Supervisor's Office holds a giant tank and no visible desk.
- Phone players get tiny text, a 22-pixel close button and "press E".

No newcomer, real pair or phone has tested this floor. Boredom and fear here are inference.

## Where the Council Clashes

**What replaces the wait?** Valves, a crew stand and a breaker trip compete. Valves win. They use the core itself and a crank job the Executor says the game already has.

**Must someone leave?** No. The First Principles Thinker and the Expansionist are wrong. A forced trip sends a lone player into a hunt where one catch ends the run. Keep the existing penalty for leaving.

**Do all windows go?** Three go: dials first, radio second, wires third. Upload stays, because a terminal really is a screen.

**What may not be touched?** Freeze the head in the server doorway, the blackout effect and the breaker rules. The arrival talk is not frozen. Keep the lie, but add a line that gives work. "Lift's right there" plays only on a second talk, so two advisors misread it.

**First visit or random draw?** The first visit gets fixed, strong scares. The draw starts on visit two. If anyone in the crew is new, use the first-visit set.

**The paid revive?** The Contrarian is right. Selling a life into an unfair chase is indefensible. Switch the paid offer off here until the chase passes its test. Owned revives still work, with the full head start. The owner must approve this.

## Blind Spots the Council Caught

- Hall B gained scaffolding, a barrier and a drum rack. Nobody has sprinted through it.
- In red light, Marty can pass for a teammate.
- The desk order "STAY IN THE CONTROL ROOM" pays off nowhere.
- Nothing shows that players learn the vents exist.
- Nobody has judged the sound by ear.
- New restart work needs rules for downed, dead, idle and disconnected players.
- Nobody asked whether a solo death should cost the whole run. That is the owner's choice.

I add one. "Behind you" and the small room noises trigger while a job window is open. Remove the windows and those scares lose their trigger. Tie them to hands on a machine instead.

## The Recommendation

Build in this order. The numbers are my starting values.

1. **Fix the chase.**
   - During the core cut, place the crew on the door side of the drum.
   - Marty starts in the far corner, in view, 25 to 30 studs behind them, never between a player and the door.
   - The objective reads "Run to the lift" when he appears.
   - Clear both routes through Hall B.
   - In the restart hunt, he never appears between the player and the core room.

2. **Make cheap repairs.**
   - Give the restart button its own white lamp and outline.
   - Show job outlines only inside the same room.
   - Match objective names to door plates.
   - Keep objective text off machine screens.
   - Mark each breaker lever and its screen block with a matching shape.
   - Allow SET DIALS from the front only.
   - Enlarge phone buttons and text, and remove "press E" there.
   - Free a job at once when its player goes down.
   - After 30 s without input, move an idle player into the core room or lift.

3. **Rebuild the restart.** Set three wheels evenly around the drum, each with a gauge and an amber lamp. Put a hand pump by the console. The bar stops at 25, 50 and 75%. At each stop, lamps light and needles sink. About 4 s of cranking brings a needle back. The bar waits but never falls while everyone stays inside. Pumping speeds the climb and is never required. At 75%, three knocks come from the corner where Marty will appear.
   - **Alone:** one wheel lights per stop, each further round the drum. You pump between stops.
   - **Pair:** two wheels light, on different sides. One player can do both, slower.
   - **Four:** all three light. The fourth pumps and watches the door.
   - Count standing players only, and recount when someone drops or disconnects.

4. **Put hands on the machines.**
   - Dials: turn three knobs until the desk needles sit in the band.
   - Radio: turn its knob until Marty's calm voice names the room you are in.
   - Wires: plug in the real wires, in matching colours.
   - Upload: `VOSS_M.rec` plays for a few seconds.

5. **Fix the first visit.** His head drops into the doorway. He crosses a hall in full view once during the jobs. After the blackout, he always leans out at the Control Room's south door, so anyone who obeys the desk order finds him there. He faces the player, still, with his height clear against the frame.

6. **Build Marty's office.** Remove the tank. Add a desk, coat, mug, rota and one readable page. Put the first-visit keycard there.

7. **Teach a vent.** Leave the Server Room to Wiring Room vent open, with a dim lamp inside.

Repair the textures before judging any art. Then test with newcomers, a real pair, four players and a phone. Check frame rate, and listen for Marty's approach.

## The One Thing to Do First

Fix Marty's start point, then run the escape 20 times at real speed, ten by each corridor, with collision shown. It passes when a player who runs at once reaches the lift every time and one who stands still gets caught. Build nothing else until it does.

# Transcript

## Advisor answers

### The Contrarian (was D)

**The flaw: Floor 4 is about four minutes of chores that cannot hurt you, followed by a chase that can kill you unfairly.**

## Alone, first visit

**0:00 to 0:20, unconvinced.** I shout "You weren't normal back there!" Marty shrugs, then says "Lift's right there. Go on", though he needs five jobs done. An invisible wall holds me until he finishes.

**0:20 to 0:55, bored, then scared.** The bar names the room and the card is outlined, so "Find" is false. The head in the server doorway is the best scare here, but one version of that draw is "nothing".

**0:55 to 2:35, bored.** Roughly 62 s of walking and 40 s of doing. Upload is one click, the radio is one held button, and the dials cannot fail. `win_Dials` and `win_Radio` are flat grey panels that hide the new machines. `win_Wires` shows a white wire, but the box has pink and navy ones. The radio tunes to silence. Job outlines shine through walls (`hallA_W`), so I follow white shapes and never learn the building.

The rooms don't convince me either. The Supervisor's Office holds a storage tank with a ladder (`superv_a`). The Records Office holds gas cylinders (`records_a`). Missing textures do not excuse those choices.

The scares need conditions I may never meet: standing still for two minutes, looking inward from the outer half of a hall, re-entering the Break Room. The CCTV scare never fires. I infer that many first visits get the door and little else.

**2:35 to 3:00, tense, then confused.** The blackout works. Then "press the red button" sends me into a room lit red. In `dark_core_console` everything is red and the outline surrounds the whole desktop. `dark_wcorr_S` is a solid red screen. The tester waited 36 s and got one lamp dip.

**3:00 to 3:30, bored.** I stand still for 28 s. The floor's climax is a loading bar.

**3:30 to 3:55, scared, then cheated.** The latest run put Marty 139 studs away. He came through Hall B and in by the core room's only door. The tester stood still. I infer that a player who obeys and runs meets him head-on in the south spine, with nowhere to dodge. Alone, one touch ends the run. The run to the lift was never tested at real speed.

## What changes

**Crew of two.** Jobs split, so the quiet middle shrinks and so do the scares. Going down with a window open can lock that job for two minutes.

**Crew of four.** One job each, then four people watch 28 s pass. One idle player blocks both the restart and the lift, with no way round it.

**Phone.** Text is 10 to 14 pixels before scaling and the close button is 22 by 22. The terminal says "press E". Breakers rely on colour alone, and the plates under the levers are blank (`breaker`), so a colour-blind player guesses, and each wrong guess resets all five.

## Replace first

1. **The chase start.** Marty always appears inside the core room, on the far side from the door, in plain view, with a fixed head start. Prove it with 20 real-speed runs, solo and crewed, before touching any art.
2. **The 28 s wait.** Make the crew hold the core: two valves at opposite ends drift and need turning back while Marty tries the door. Solo gets slower drift. Light the button white.
3. **The radio, upload and dial windows.** Work the real machines by hand: turn the knob until a voice comes through, and turn each gauge's wheel. Let `VOSS_M.rec` play a few seconds. Each finished job should change the floor and bring Marty closer.

## Do not touch

The server door scare. It is tied to something the player does, it varies, and it lands. Only remove the "nothing" result for first-time players.

## The risk nobody will mention

The paid revive. It stands you up in the core room, and Marty comes again. If he enters by the only door, the game kills a player unfairly, sells them another life, then puts them back in the same trap. With players of 13 and up, that means refunds, bad ratings and a deserved reputation for a rigged death. Switch off the paid offer on this floor until the chase passes its test.

### The First Principles Thinker (was C)

**The wrong question is "which props and scares are weak?"** The right one is "what does this floor make a player do that no other floor does?" Today the answer is nothing. It is called the Main Control Room, and the player controls nothing. The solo run is about four minutes of errands, then a sprint.

**Alone, first visit**

- **0:00 to 0:20, unsettled.** I accuse Marty and he says "I think you're seeing things." That sets up one question: is he lying? The floor never returns to it.
- **0:20 to 0:55, led.** The bar names the card's room and the card is outlined. I search for nothing. The server door is the first real scare, unless I draw the "nothing" version.
- **0:55 to 2:40, bored.** Four of the five jobs are flat black panels floating over the new machines (`win_Dials`, `win_Radio`, `win_Wires`, `win_Upload`). Two cannot fail. The radio tunes itself, then says nothing. `VOSS_M.rec` stalls, the one interesting thing on the floor, and I cannot open it. White outlines show through walls (`hallA_E`), so I follow outlines and never learn the building.
- **Unconvinced.** The Supervisor's Office should be Marty's own room (I infer). It holds a blue tank the size of a truck and no visible desk (`superv_a`, `superv_b`). Records holds gas cylinders and a pipe manifold (`records_a`, `records_b`).
- **2:40 to 3:00, tense, then let down.** The red halls work (`dark_hallB_W`). But I repaired five things and the power died, and nobody says why. The tester watched for 36 s and saw no Marty. The lamp dip comes at 24 s, and the walk takes 12 to 25 s, so many players miss it.
- **3:00 to 3:30, dead.** I stand still for 28 s at what should be the peak.
- **3:40 to 3:55, a coin toss.** Marty started 25 to 30 studs away in two runs and 139 studs away in the latest. From there he needed 14 s to reach me, and walking to the lift takes about 14 s. I infer some players never see him and others meet him head-on. Fix one start: inside the core room, seen first, never between the player and the door.

**Crew of two.** Better, because splitting up is frightening. Then the restart herds both into one room to wait.

**Crew of four.** Worst. One job each, one left over. I infer they finish before the 50 s crossing can fire. Then four people stand still for 28 s. One idle player blocks both the restart and the lift.

**Phone.** Text of 10 to 14 pixels, a 22-pixel close button, and a terminal that says "press E". The floor's main activity is its worst phone screen.

**Replace first**

1. **The 28 s wait.** Make the restart the job this floor exists for. Partway through, a breaker trips in the Control Room. Someone must leave, reset it and come back while Marty hunts, and the others hold the core steady by hand. Alone, progress holds while you make the trip. The hunt, the breakers and the revive already exist, and this gives all three a purpose.
2. **The four job windows.** Put the hands on the machines: turn the dials and watch those needles move, seat the real wires, turn the radio's own knob. Each job must answer the opening question. The radio catches a voice. The upload shows one still from `cam03_0312`: Marty, in a room you have just walked through.
3. **The Supervisor's Office.** Remove the tank. Build Marty's room: desk, coat, mug, and a rota with his name in years it should not be. Send the player there by making it a keycard spot.

**Do not touch:** Marty's arrival talk. It is the only moment on the floor with a relationship in it, and everything above depends on that lie.

**The risk nobody will mention:** the random draw can produce an empty floor. The server door can give nothing, "behind you" only a breath, the crossing only steps, and half of runs skip the blackout peek. I infer a first-time player can reach the chase without once seeing Marty after the talk. The owner will not catch it, because returning players get a different draw. Guarantee every first run one clear sighting before the blackout, and test on a fresh account.

### The Expansionist (was E)

**The floor lasts under four minutes and hides a better one inside it.** Clock times are my sums from the step log, for a player who never gets lost.

**Alone, first visit**

- **0:00 to 0:18, Marty.** Unconvinced, then hooked. "I think you're seeing things" is the best line here. He then vanishes from the story until he attacks.
- **0:18 to 0:50, keycard and door.** The bar names the room and the card is outlined, so I search for nothing. The door scare got me. It should: `server_door` frames a long, dark aisle.
- **0:50 to 2:35, five jobs.** Bored. The machines look great (`M_MainControlDesk_S`, `radio`), then a flat black box covers them (`win_Dials`, `win_Radio`). Upload is one click. Radio is one held button. Two jobs cannot fail. I tune a radio and no voice comes out, though the server already sends radio calls that nothing plays. I was confused by SET DIALS behind the desk (`dialdesk`) and by pink and navy wires that turn red and blue in the window.
- **2:35 to 2:55, blackout.** Scared. The wave, the red lamps and the extra footstep work. Then the walk gives me at most one peek, and half of runs skip it.
- **2:55 to 3:25, restart.** The low point. I stand beside the best object on the floor (`dark_core_a`) for 28 seconds with nothing to do.
- **3:25 to 3:50, chase.** The latest test had him start 139 studs away and enter by the only door 14 seconds later. I infer a sprinting solo player meets him head-on in a corridor, and a solo catch ends the run.

**Crew of two:** Splitting jobs is the fun, because each of you gets private scares to argue about. Nothing makes you need each other.

**Crew of four:** One job each, then four people stand and watch a percentage. This should be the loudest half minute in the game.

**Phone:** A 22-pixel close button and 10-pixel text. The terminal says "press E" to someone with no E key.

**Replace first**

1. **The 28-second wait becomes a crew stand.** Put three hand jobs around the drum: a crank, a pump and a lever, using the core's own pipes and gauges. A solo player runs between them. With three or four players, one must leave to reset a breaker in the Control Room while the hunt is live. The hunt already works: he appeared 4 seconds after the tester left. Today it punishes wandering. Make it the main event, with a teammate at the CCTV desk calling out where he is.

2. **The four windows become hands on the real machines.** Lean the camera in. Turn the desk's three gauges, twist the radio knob, push the actual wires home. That removes the colour mismatch and gives phones big targets. Then pay each job off: the tuned radio plays the calls the server already sends, ending with Marty's voice, calm, naming the room you are in.

3. **The Supervisor's Office becomes Marty's office.** This is the most undervalued room on the floor. He is the shift supervisor, and his office holds a giant blue tank and no desk in either view (`superv_a`, `superv_b`). No job sends you there. Take the tank out. Give him a desk, a coat, a rota and one readable page. Let the stalled `VOSS_M.rec` play there after the upload. I infer that file is his. Players would leave with a theory, and theories bring crews back.

**Do not touch**

The blackout: the lights dying in a wave, the red lamps, the footstep that takes one step too many. `dark_hallB_W`, with Marty standing in the red hall, is the picture that sells this game. Fill the walk that follows, but leave the effect alone.

**The risk nobody will mention**

The scare draw can waste a first visit. The server door has a version where nothing happens, several others are only a shadow or a sound, and half of runs skip the peek after the blackout. I infer a new player can roll the dullest mix, and that visit decides whether they return. Fix the first visit to the strongest versions: his head in the doorway, him behind you, him in the red hall. Start the random draw on visit two.

### The Outsider (was A)

**First visit, alone.** Times are my sums from the step log and playtest table.

**0:00 to 0:20, confused.** Dark hall (`lift_out`), then a man I'm told to talk to. I shout "You weren't normal back there!" and he says no. I skip it and learn nothing about this place or why I'm here.

**0:20 to 1:00, mildly lost, then scared.** The bar says "Monitoring Room" and the plate says MONITORING. I follow the white outline, not the room. The upside-down head at the server door gets me. It's the best moment so far, but one version of that scare is nothing at all.

**1:00 to 2:45, bored.** White lever shapes and boxes float in bare walls (`hallA_E`, `records_b`). They look like a glitch, and they stop me looking at the rooms.
- **Upload:** one click, then I watch text.
- **Radio:** I hold a button and it tunes itself. Nothing answers.
- **Dials:** the desk has three handsome round gauges (`M_MainControlDesk_S`). Press E and I get three flat sliders in a black box, with the gauges out of view (`win_Dials`). I can start this job from behind the desk.
- **Wires:** the box has pink, amber, navy and red. The window has red, blue, amber and white.
- **Breakers:** the only job that feels real. But standing at the levers, the heading is off the top of my screen and the objective text sits on the colour blocks. The "yellow" lever is orange (`breaker`).

Four of five jobs are the same black box. I couldn't tell you what I fixed.

The rooms lie too. The Supervisor's Office is mostly a giant blue tank (`superv_a`). The Records Office has cylinders and pipework (`records_a`).

**2:45 to 3:10, scared, then stuck.** The blackout works. Then I'm told to press "the red button" in a room where everything is red (`dark_core_console`). I see a big round disc, small knobs and an outline around the whole desktop. READY_ is printed under my objective text.

**3:10 to 3:40, bored.** Twenty-eight seconds of standing still, at what should be the peak. I check my phone.

**3:40 to 4:05, confused, then scared.** After the cut the objective reads "..." for about 8 seconds. In one test Marty started 139 studs away and took 14 seconds to arrive. I infer I would either meet him head-on in the only doorway or stand wondering what's happening. Caught alone, the run ends, and nobody had told me to run.

**Two players:** better, because we split up and scare each other. One of us will wander out during the wait and learn the rule by being hunted.

**Four players:** one job each, and one of us gets two. I infer the jobs are over in under a minute, most of us miss most scares, then four people stand in a room. One idle friend blocks both the restart and the lift.

**Phone:** 10 to 14 pixel text before scaling, a 22 pixel close button, and a terminal telling me to "press E". I'd quit at the terminal.

**Replace first**
1. **The 28-second wait.** Give the crew work around the core: valves to hold or turn in different corners while Marty tests the door. Solo gets one at a time, four players get one each. Then the objective says "Run to the lift" the moment he appears, and he always starts where I can see him and never between me and the exit.
2. **The black windows for dials, radio and wires.** Work the real objects: turn the gauges, turn the radio knob until a voice comes through, plug in the actual wires. The voice should tell me why the core matters.
3. **The restart button.** One large button with its own white or amber lamp, outlined by itself. Move the objective text off machine screens everywhere.

**Do not touch:** the server door scare. I opened that door myself, so it feels like my fault.

**The risk nobody will mention:** Marty looks like a teammate. In `dark_hallB_W` he is a dark-haired man in a polo shirt with his back to me. In a crew, in red light, I'd assume he's a friend and walk past. The scare fails silently, and no solo test will show it. Worse, I may later run from a real friend. Give him one thing no player can have, readable as a silhouette: his height against a door frame, or a wrong stillness facing you.

### The Executor (was B)

**Alone, first visit** (clock added up from the step log; I infer about four minutes in total)

**0:00 to 0:20, unconvinced.** Marty's talk holds me for 17.5 s. He then says "Lift's right there. Go on", which points back the way I came. He gives me no work.

**0:20 to 1:00, awake, then scared.** The bar names the room and the card glows. The server door opening on Marty's head is the floor's best scare. One draw in four shows nothing, so some first visits lose it.

**1:00 to 2:45, bored.** Five outlines show through the walls at once (`hallA_E`), so I walk from marker to marker and never read the building.
- **Upload:** one click, then 8 s of reading.
- **Radio:** I hold a button and it tunes itself. No voice answers.
- **Dials:** I get a flat grey panel (`win_Dials`), although three big gauges already sit on the desk (`control_a`). SET DIALS also works from behind the desk (`dialdesk`).
- **Wires:** pink, amber, navy and red in the box; red, blue, amber and white in the window.
- **Breakers:** the only job where I read the room, use the machine and can get it wrong.

The CCTV scare never fires. The Supervisor's Office holds a huge blue tank and no supervisor's desk that I can see (`superv_a`). Marty is the supervisor, so that wastes the best story room here.

**2:45 to 3:05, scared, then let down.** The lights dying in a wave works. Then I walk to the core, and in half the runs nothing appears.

**3:05 to 3:35, bored at the worst moment.** I press RESTART and stand still for 28 s.

**3:45, possibly dead through no fault of mine.** In the latest test Marty started 139 studs away and came in by the only door 14 s later. That is my way out. Alone, a catch ends the run.

**Crew of two:** Better, because jobs split and revive exists. No two real players have tested it.

**Crew of four:** Four jobs run at once and one is left over. I infer the job stage ends in under a minute. Then four people stand in a room for 28 s. One idle player blocks both the restart and the lift.

**Phone:** The close button is 22 pixels, text is 10 to 14, and the terminal says "press E". I infer missed taps on every window.

**Replace first, in this order**

1. **The chase start.** Replace the roaming start with one fixed marker in the core room's far corner, 25 to 30 studs behind the player, as in the two early runs. The door must be clear when he moves. Monday: place the marker, then run it ten times solo at real speed. Ship when a first-time player who runs at once always makes the lift.

2. **The 28 s wait.** Replace it with work on the core: three valves around the drum, opened in turn while the bar climbs. Alone, you circle the drum with your back to the dark. With four, three turn and one watches the door. Keep the leaving penalty. Monday: put three plain stand-in wheels on the drum, using the crank job the game already has. Build art only after it plays well.

3. **The dial and radio windows.** Replace them with hands on the machines. Turn three real knobs until the desk's needles sit in the band, from the front only. Turn the radio's knob by ear until a voice comes through. Monday: do the dials, because the desk is already modelled. The radio needs a recorded line, so it goes second. Leave upload and wires as windows for now: match the wire colours, enlarge the buttons, and let `VOSS_M.rec` play a few seconds.

The office tank comes fourth: swap it for Marty's desk.

**Do not touch**

The breaker cabinet and its order screen (`breaker`). It is the pattern for every other job.

**The risk nobody will mention**

The escape route was dressed the same evening the models changed. Hall B now holds scaffolding, a barrier and a cone (`hallB_E`), plus a drum rack (`hallB_W`). The run to the lift has never been timed at real speed. I infer that a sprinting player in red light will snag on something, and Marty reaches 14.25 against a walk of 12. Once the five seconds of sprint are gone, one snag is a death. Run both routes with collision shown before anyone adds another prop.

## Peer reviews (anonymous letters)

### Review 1

**1. Strongest: B.** It puts the lethal chase start first, gives a buildable fix with a pass test, and says what to leave alone and what to defer. Its Hall B snag risk is a real gap: the run was never timed with the new props in the way. Its one slip is shared with D: "Lift's right there" plays only if you talk to Marty again.

**2. Biggest blind spot: E.** It sees the unfair spawn and names no fix for it in its top three. It then adds a breaker trip during a live hunt, which puts more weight on the hunt while a solo catch still ends the run. It also leans on a CCTV callout, and CCTV is currently broken.

**3. All five missed:**
- **Counterplay.** None mentions the five vents, hiding, line of sight or the five-second sprint as something the player learns before the chase. The vents are the floor's one distinct escape tool, and nothing in the pack shows a player is ever taught them.
- **Sound.** No one asks whether you can hear him coming. The mix is unjudged, and phones get only 8 sounds.
- **Scope and proof.** Every plan rebuilds jobs, the climax and sometimes a room at once. None ranks cheap fixes (spawn, button, wire colours, "Run!" text) ahead of those rebuilds, or demands a two-player, phone and frame-rate test.

### Review 2

**1. Strongest: B.** It fixes the unfair death first, then the dead 28 seconds. It tests with stand-in wheels before any art, gives a pass condition for the chase, and keeps the one job that already works (the breakers) as the pattern. It alone spots that the new escape-route dressing has never been sprinted through. C has the better framing: what does a player do here that no other floor asks? But C leaves the chase start out of its top three.

**2. Biggest blind spot: E.** It reports the 139-stud, head-on chase, then leaves it off the replace list. It makes the hunt "the main event" and forces players out into it, without fixing where Marty comes from or how a catch plays out solo. Its CCTV spotter also depends on a screen that currently fails, and E never says so.

**3. All five missed:**
- **"STAY IN THE CONTROL ROOM".** After three jobs the desk screens give this order. It is the floor's one in-world clue that could be true, wrong or Marty's, and nothing pays it off. It could carry the whole floor: obey it or not.
- **Vents.** Five crawl routes exist and Marty waits outside them. They could serve the chase, the hunt and co-op, yet nobody uses them, or asks whether players ever learn they exist.
- **Sound.** 44 emitters, unjudged by ear, in a horror floor.

### Review 3

**1. Strongest: E.** It finds the most value already built and unused: the unplayed radio calls, the hunt that currently only punishes wandering, the core's pipes and gauges, the empty office, and `VOSS_M.rec`. It turns these into a crew role (CCTV caller) and a reason to return. It also protects the blackout, the floor's best image. The caveat is that the CCTV desk needs its broken feed fixed, and E never says so.

**2. Biggest blind spot: D.** It treats the floor mainly as chores plus an unfair chase. Its fixes repair this, but it never asks what Marty means here, offers no payoff beyond "floor changes", and ignores the Supervisor's Office as a story room. A fairer, busier Floor 4 could still be forgettable. Its paid-revive warning is valuable.

**3. All five missed:**
- **"STAY IN THE CONTROL ROOM."** This message already appears on the desk screens after three jobs. It is the best seed on the floor: Marty giving an order. Should obeying be safe, or a trap? Pay it off in the blackout or restart.
- **Vents.** Five crawlable vents, where Marty waits outside, could give the chase and hunt a real choice beyond one door and more running speed.
- **Sound.** Nobody proposed using the 44 room sounds to warn of Marty or guide the crew, and nobody flagged that the mix is unjudged.

### Review 4

**1. Strongest: B.** It turns complaints into an ordered plan with first steps and, for the chase, a pass test. It puts first the failure that ends a solo run. Its point about new clutter on an untimed escape route is concrete and checkable. D is close, and alone catches that a paid revive could drop a player back into an unfair death.

**2. Biggest blind spot: E.** It says a solo player likely meets Marty head-on, yet none of its three fixes touches the chase start. It then makes the live hunt the "main event", building on the part that looks broken. Its CCTV caller also leans on a screen feature that does not work yet, and E never says so.

**3. All five missed:**
- **What losing costs.** "The run ends" after Floor 5 and Floor 4. Should a death restart at this floor or at the chase? This may matter more than where Marty starts.
- **Dead players.** The page never says what they see or do while friends continue, and nobody asks.
- **Sound.** The pack says nobody has judged the mix by ear, and phones play fewer sounds. No answer asks for that check, though several scares are only sound.
- **Proof with newcomers.** One tester, teleporting, no real pair or phone. Claims about boredom and fear are guesses until first-time players try it.

### Review 5

**1. Strongest: B.** It is the most shippable. It fixes the unfair death first, reuses the existing crank job with stand-in wheels before any art, orders the work, and gives a pass test. It alone asks whether the newly dressed Hall B snags a sprinting player. Its weakness is testing only solo. D's paid-revive trap should be folded in.

**2. Biggest blind spot: E.** It reports the 139-stud start and likely head-on death, then leaves it out of all three fixes. It also makes the hunt "the main event", with a teammate calling Marty's position from the CCTV desk. The pack shows no working live view there, and the hunt has no crew test.

**3. All five missed:**
- **Crew failure states.** New valve or breaker work needs rules for a downed, dead, disconnected or idle player. Can the restart still finish with three, two or one? Does the "everyone in the room" gate count a downed player? Test this with stand-ins, then real clients, before art.
- **The desk line "[NOW] STAY IN THE CONTROL ROOM".** It is an existing Marty hook that the restart can pay off or betray.
- **A baseline before judging.** Repair the known texture fault, then check frame rate and phone performance. None of these pictures or plans is proven on a target device.
