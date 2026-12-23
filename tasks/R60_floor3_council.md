# Floor 3: council playthrough

Round R60, 23 December 2026. Five advisors played Floor 3 on paper, from `R60_floor3_evidence.md` and its pictures. Five reviewers read the answers without names. A chairman wrote the verdict. None of them saw the audit's own findings. They are language models reading a pack, not players.

**One fact in the pack was wrong.** It said a last tape, "Keep to the lamps", plays at the end. That tape is switched off. The Outsider and the Contrarian built a point on it. The pack was corrected after they answered, and the reviewers and the chairman were told to drop it.

## Claims checked against the game

| # | Claim | Check | Result |
|---|---|---|---|
| 1 | The filter order answers itself: bar and outline name the next wheel | `Level3Floor:_Publish` | ACCEPTED |
| 2 | Breakers: all four outlined, the order counts, it stands only on small boards | `_Publish`, `Prepare`. The label on the big sign is hidden | ACCEPTED |
| 3 | The header locks for good when one of two players walks away | `_HeaderAlone`, one or fewer within 40 studs | ACCEPTED from code, not seen with two players |
| 4 | Samples: 1,024 studs, nothing in the hand, 14 s of waiting, no answer | Measured walk, `Analyse.Seconds`, `AnalyserResult` never shown | ACCEPTED |
| 5 | The black water looks like a flat black card | Pictures of 22 December | ACCEPTED |
| 6 | The last tape contradicts the light rule | `MartyF3:_ShiftTape` returns at once since 13 December | REJECTED. The tape never plays |
| 7 | The objective bar lies for 6 s and copies the true last order | `X.lie` in `MartyF3Client`, about half of players get it | ACCEPTED |
| 8 | The 1974 morning misses whoever goes straight to the wheel | `TimeSlip.canRun` needs the mezzanine in the bypass stage | ACCEPTED |
| 9 | One solo catch can end the threat | 60 to 90 s without him, hunts only in Filter 4 and Power, two at most | PARTLY. Right by the numbers, not timed |
| 10 | Breakers have no visible handle | `rooms/motor_W1` | ACCEPTED |
| 11 | Blower, wash pump and jar tester are on the floor already | Part list | ACCEPTED |
| 12 | Many will miss Marty at the glass, because the bar says "Climb out" | The way out is outlined from the moment the bypass opens | ACCEPTED as a risk, not observed |
| 13 | HIDE appears without a word of explanation | No text about hiding in `Config.Level3` | ACCEPTED |
| 14 | "04.03.74" reads as April to Americans | `F3WindowController`, lines 95 and 112 | ACCEPTED |
| 15 | The walk out asks nothing of the player | The water starts 150 studs behind them, the stair is 22 studs away | ACCEPTED |
| 16 | A hunt can cut off a wash | Hunts are allowed only in Filter 4 and Power, the wash comes before both | REJECTED |

## What the plan takes, and what it does not
- **Taken:** the backwash, visible bottles, a short trip with an answer, water that looks like water, the header lock, the true objective bar, the hide line, the date, the hunt-free wash with steps that stay done, a test with two players, a phone and a frame rate number before the big job.
- **Two filters for a small crew, not one.** The chairman says one. The plan keeps two, because the player must see a wash go right before one goes wrong. Each filter has its own table, so it does not become a tour again.
- **Breakers in any order.** The chairman wants a drawn order that needs light to read. The plan's default is any order: Floor 4 has just used an ordered row, the two pools already come for a torch at motor control, and two players can split it. The owners choose (Q2).
- **The false order does not move to a sign.** Signs on this floor stay true and few (R59).

# Verdict

## Where the Council Agrees

- **The light rule is the floor's one original idea.** Dosing teaches it well: the water goes for light. Marty on the landing and Marty in the booth also work. Protect all three.
- **The black water looks broken.** It is a flat black strip with square corners.
- **The sample run is dull.** It takes 1,024 studs of walking, the bottles don't show, and a 14-second wait ends with no answer.
- **The filter order is not a puzzle.** The bar names the filter and the outline marks its wheel. All five advisors want a backwash instead.
- **The breakers mislead.** All four are outlined, and one wrong pull resets everything.
- **Crews stand idle.** Filters and breakers use one worker at a time.

## Where the Council Clashes

**One big job or separate stages?** First Principles merges the filters, Filter 4 and the breakers. Contrarian merges the filters and breakers. Executor washes one filter and leaves Filter 4 alone. Executor is right. Filter 4 already works, and hunts and hiding start there. A wash placed before it keeps those triggers and never gets cut off by a hunt.

**One bed or three?** Expansionist wants three. One is right, because three brings back the wheel tour.

**Delete the breaker order or give it meaning?** Executor deletes it, which leaves four plain holds in the dark. Expansionist makes reading the board need light, and light calls the water. Expansionist is right.

**Is the walk out strong?** Executor says yes. First Principles says the player only walks. First Principles is right: the step log lists nothing to do.

**Does the ending break the light rule?** Contrarian and Outsider say so, but their case rests on a tape nobody hears. Drop it.

**Should standing in black water bring Marty?** Contrarian says yes. No: that puts a hunt threat into the dosing lesson.

## Blind Spots the Council Caught

- **Hiding.** HIDE appears at Filter 4 and no line explains it. During the first hunt warning, the bar should say "Something is on the roof. Hide."
- **Interruption.** Nobody said what happens to a half-done wash. Every finished step must stay finished.
- **Teaching.** A stranger does not know what a backwash is. The bar must say why: "Filter 5 is clogged. Shut its wheel."
- **Replay.** Cutting the filter order cuts variety. Draw the washed bed from 5 or 6 each run, and keep the drawn breaker order.
- **Dates.** "04.03.74" reads as April 3 to Americans. Write "4 MAR 74".
- **Proof.** Crews, phones and frame rate are untested, and the floor has 2.79 million triangles.

## The Recommendation

Keep the floor's route. Judge every job by First Principles' test: does it make players decide where the light goes?

**Filter order:** Replace it with one backwash. Shut the wheel, run the air blower, run the wash pump, reopen. Use the blower and pump already modelled. A lamp at the bed shows when the water runs clear, but it also draws the black water. A crew splits the stations. A solo player does them in turn. Filter 4 then overflows because of the wash. Turn the wheels to face the player.

**Breakers:** Keep four, in a drawn order. Outline the order board first, then only the next breaker. Reading the board needs light, and light calls the two pools already there. One player draws the water off while another reads and resets. A wrong pull trips only that cabinet's pair.

**Sample run:** Leave tap 1 in the chemical store and move tap 2 to the foot of the stair. Show the bottle in the hand. Replace the wait with the jar tester already modelled: switch on its lamp and the sample leans toward the light. End on one line: "Both samples match 4 March 1974."

**Black water:** Give it ragged edges, a wet sheen and thin fingers that reach before it moves. Keep its rules, and keep the dosing order and timing. Move the PRESSURE board off the valve.

**Header lock:** Count the players standing on the floor, not those nearby. One player: it locks as now. Two or more: someone must pump while someone turns. After two minutes it locks anyway, so an idle friend can't trap the crew.

**Walk out:** Make it the exam. Torch on, you see and the water gains. Torch off, it loses you. It slows and never kills. The lift outline stays on, so nobody gets lost.

**Also:** Take "Go back to the lift" off the objective bar and put that scare on a sign. This floor needs a bar players can trust.

**Order of work:**
1. Small fixes: header lock, PRESSURE board, breaker outlines, the false bar line, hide line, larger close buttons and gauge labels.
2. Measure frame rate, then test with two real players and a phone.
3. Reshape the dosing film only. Check it in Play, then use it everywhere.
4. Rebuild the sample run.
5. Build a rough backwash from existing models. Test it with a crew before finishing the art.
6. Rebuild the breakers, then the walk out.

## The One Thing to Do First

Change the header lock to count players standing on the floor. The pack's rule lets the floor's main two-person job cancel itself when one friend walks away, and a solo tester will never see it.

# Transcript

## The question

# Council question: play Floor 3

BlackWater is a Roblox co-op horror game for 1 to 4 players, 13 and up. New hires ride a lift down through a failing water works. Floor 3 is the Chemical Plant: dosing and the filter hall. The owner tests by hand, finds holes that reports missed, and wants a low bar for replacing things: if something is only acceptable, it gets replaced. The whole game scored 61 of 100 and must reach 85.

**The question:** play Floor 3 from the moment the lift opens to the moment it takes you down. Where does it fail a player, and what must change so that the floor earns its place in the game?

What is at stake: another builder will change this floor from the plan that follows. A wrong call wastes weeks. A missed hole reaches players.

### Read first, in this order
1. `C:/Users/chinm/blackwater/tasks/R60_floor3_evidence.md` (all of it: layout, clock, jobs, scares, text, co-op facts, test results)
2. `C:/Users/chinm/blackwater/tasks/Floor_quality_bar.md`
3. Contact sheets in `C:/Users/chinm/blackwater/tasks/R60_floor3/sheets/`: first `real_01.jpg` and `realb_01.jpg` (the game itself), then `rooms_01` to `rooms_08` (.jpg, rebuilt outside the game, see the pack), then `pr_01`, `pr_02` and `pr_03`. Open a single picture only where a sheet is too small to settle a point.
4. Two reference pictures from the folder the pack names: `ref_1.webp` and `ref_6.png`.

Read nothing else: no other audit notes, no scripts. Do not use Roblox Studio. Change no file.

### Write
Play it minute by minute, as a real player would: alone on your first visit, then say what changes for a crew of two, a crew of four, and a phone player. For each stretch give the clock time and say where you were confused, bored, unconvinced, scared or stuck. Point at the evidence each time (a line of the pack or a picture name). If you infer something, say "I infer".

Then:
- the three things you would replace first, and with what
- the one thing on this floor that must not be touched
- one risk nobody else is likely to mention

Rules from the owner that stand: signs stay small, plain and real, never a walkthrough; objectives in sentence case; a teammate can revive someone Marty catches; outside a chase Marty may be seen and heard here as the crew's supervisor, with true advice and no jump scare; the white outline on the next object stays; the floor stays easy to follow; do not reveal here that the dirty water reaches a town (that belongs to Floor 1); light gore only; no bright cartoon look.

Lean into your thinking style. Do not hedge and do not balance. Plain English, 450 to 650 words, no preamble.

## Advisor A: Executor

**Alone, first visit** (I infer the clock from the pack's walks and holds)

**0:00 to 0:35, landing.** Convinced. Marty denies the chase, gives me real work and looks ordinary (`landing`). Keep it.

**0:45 to 1:45, dosing.** The best minute here. Black water takes the valve, I flip a lamp, it leaves, I turn the wheel. Two faults: the water is a black rectangle with square corners (`film_left_of_skid`), and the PRESSURE board hides the wheel (`board_hides_valve`). Move that board first; it is the cheapest fix.

**1:45 to 2:10, fan.** Fine. The starter is a plain box (`00_FanStarter`).

**2:10 to 4:00, samples.** Bored. I walk 1,024 studs for two taps and a lab window (steps 7 and 8). No bottle shows in my hands. Then I stand still for 14 seconds and nobody tells me what I found.

**4:00 to 5:00, filters.** Bored, then unconvinced. The bar names the next filter and the outline points at it (step 10), so the order board does no work. I cross a hall too dark to read (`05_hall`, `07_filters_right`). Each wheel sits behind its own post (`bed1`).

**5:00 to 5:45, Filter 4.** Awake again. Lamp, surge and heave work together, and Marty can now hunt.

**5:45 to 6:30, breakers.** Scared by the dark, then stuck. The order is random and printed on small cabinet boards, but all four breakers are outlined (step 12, `20_power`). I trust the outline, pull the wrong one and everything resets. It is also a second order puzzle in a row, after Floor 4's five breakers. On Monday, delete the order check and the RESET ORDER boards: any breaker, any order. Two players can then split the pairs.

**6:30 to 7:45, header, key, chamber.** The time slip pays for the climb. The chamber is a bare box with a wheel (`cham_in`). Then Marty stands behind the glass (`30_booth_far`). That unsettled me.

**7:45 to 9:00, walk out.** Strong. Lamps die behind me and I know where to go.

**Crew of two:** Dosing, samples, Filter 4 and the bypass split well. Filters and breakers leave one player watching.

**Crew of four:** Three people watch one person turn wheels, then watch again at the breakers. The third player's first real job is the hatch lamp, about seven minutes in.

**Phone:** The windows have a 22-pixel close button and 10-pixel text. I infer missed taps at the dose dial. Enlarge both before any phone test.

**Replace first**

1. **The five-filter order, with one backwash.** Every filter plant has this job. Wash Filter 5 only: shut its wheel, start the air blower, run the wash pump in the pump room while someone calls the gauge at the bed, then reopen. The blower, pump and gauge board models exist (`pr_01`, `pr_02`). Filter 4 next door then overflows because of what you did. Three players work at once, and most of the 474-stud wheel tour goes. First step: switch off the random order, keep Filter 5's outline, and turn its wheel to face the player.

2. **The sample run, with a shorter one that ends in an answer.** Move tap 2 into the lab, which cuts about 320 studs. Put the existing bottle model in the player's hand. Cut the wait to 5 seconds and end on one result: "Both samples match 4 March 1974." First step: move one sink.

3. **The black rectangle, with a shaped film.** Build one Blender mesh with a ragged, creeping edge and a slow ripple. First step: swap the dosing strip only, look at it in Play, then reuse it at every pool.

I would not start by rebuilding the hall's 60 kinds of machine. That has no clear first step and fixes no boring minute.

**Do not touch:** the dosing lesson's logic and layout. Pump, switch and valve sit close together, and the torch survives until SET. It teaches the floor's one rule without a sign.

**The risk nobody will mention:** the header rewards desertion. It drains while two players stand at pump and wheel, but locks once no more than one is within 40 studs of either. A struggling crew learns that the pumper should walk away. Lock it by crew size instead, and test that with two real players.

## Advisor B: Outsider

**Alone, first visit.** Clock times are inferred from the step log's walks and holds.

**0:00 to 0:45, landing.** Hooked. The man who just chased me says "Leaky pipes." It's funny and wrong. Then he sends me to work and I go, because the bar says so.

**0:45 to 2:00, dosing.** I copy a number without knowing what a dose is. Then a black rectangle slides over the floor. `film_runs_to_lamp1` looks like a missing texture, not water. I wait 11.8 seconds with no outline and assume it broke. Luring it with a lamp is clever, and I feel smart. Then the PRESSURE board blocks the wheel (`board_hides_valve`).

**2:00 to 2:30, fan.** Fine. The starter is a plain box with a glowing cube (`00_FanStarter`, `00_FanPilot`).

**2:30 to 4:30, samples.** Bored. I walk 1,024 studs for two taps and a lab. My hands look empty (pack: bottles do not show). I match numbers, then stand still for 14 seconds. Nobody tells me what I found. I did homework and never got the grade.

**4:30 to 5:30, five filters.** The worst minute. The bar names the filter and the outline shows it, so the board is pointless. I hold E five times. The post stands in front of the wheel (`bed1`). Why am I shutting them? Why is 4 missing from the list?

The hall is already nearly black (`05_hall`, `07_filters_right`). I see floating signs and pieces of tank.

**5:30 to 6:15, filter 4.** Awake again. Surges fight back, and I already know the lamp trick. If Marty drops now, I'm scared.

**6:15 to 7:00, blackout.** "Power is out." It was already dark. Now I'm stuck. The filters taught me to follow the outline and ignore the board. Here all four breakers glow at once, and the real order is on a small board, in the dark. I hold E on the nearest one and everything resets. That feels like a trick, not a puzzle. The cabinets have no visible handle either (`motor_W1`).

**7:00 to 8:00, mezzanine and bypass.** The 1974 vision sounds like the best thing here, but nothing before it tells me why 1974 matters. The chamber is an empty box (`cham_in`). Marty behind glass is great (`31_booth_near`). But the bar says "Climb out", the ladder glows, and he is gone in about five seconds. I infer many players will be looking at the ladder.

**8:00 to the lift.** Marty taught me the water goes for light. Now the tape says "Keep to the lamps." Do lamps save me or kill me? The game contradicts its only rule during the finale.

**Two players:** better at dosing, taps and the bypass. At filters, one works and one watches. At breakers, one can at least read the order aloud.

**Four players:** most of the crew follows one person holding E. They will goof around and talk over the tape. The lift waits for everyone, so one lost friend holds up the ending.

**Phone:** a 22-pixel close button and 8-pixel gauge labels, in a black hall. I infer I quit at the first window.

**Replace first**
1. **The five filter wheels.** Use one real backwash: shut a filter, blow air, watch filth boil up through the sand, rinse, reopen. Give each player a station. Put the wheel in front of its post. Light the filter row in warm pools, so the blackout takes something away.
2. **The sample errand.** Put a visible bottle in my hand, with one sample turning black as I carry it. Cut the 14-second wait. End with a plain result: "Matches 4 March 1974." That also sets up the vision.
3. **The black rectangle.** Make it water, with ragged edges, a wet shine, and thin fingers reaching for the lamp. It is this floor's monster and looks like a bug.

**Do not touch:** Marty's landing talk. "Am I human? Listen to yourself" is the line I would repeat at school.

**The risk nobody will mention:** the objective bar lies. One personal scare makes it say "Go back to the lift" for six seconds. The real ending says "Get back up to the lift and go down." A new player cannot tell scare from instruction. They walk back, find nothing, and think the game broke. This floor survives on that bar being trusted. Put the lie on a sign or the radio.

## Advisor C: Expansionist

**Alone, first visit** (clock times are inferred from the step log at walking speed)

**0:00 to 0:35.** Marty's landing talk grips me. "Then why are your sleeves dripping?" is the best line here, and his torch warning is true.

**0:35 to 1:30.** Dosing scares me. Water that hunts light is this game's one original monster. But it looks like black card with square corners (film_runs_to_lamp1), and the PRESSURE board hides the valve (board_hides_valve).

**1:30 to 1:50.** The fan is fine: a sweeping needle, a payoff, clean air.

**1:50 to 3:50.** Bored. I walk 1,024 studs for two taps and a lab trip, carrying bottles I cannot see (pack, "measured"). Then I stand still for 14 seconds and nobody tells me what I found.

**3:50 to 4:50.** Five identical wheels, one hold each, about 633 studs. The bar names each filter, so the board is decoration. This huge hall (stair_top) deserves its signature job and gets errands.

**4:50 to 5:25.** Filter 4 wakes me up: black water, surges and possibly Marty dropping from the roof.

**5:25 to 6:05.** Blackout. Great mood (20_power), then confusion. All four breakers are outlined at once, the drawn order sits on small cabinet boards, and one wrong guess resets everything. Floor 4 already used breakers in a shown order.

**6:05 to 6:35.** At the mezzanine rail the hall becomes 4 March 1974, lit and clean. These are the most valuable 11 seconds in the game, spent as a side event.

**6:35 to 7:05.** The chamber is a bare box (cham_in), but Marty behind the glass is superb (31_booth_near).

**7:05 to 7:40.** Lamps die behind me and I walk out. I infer the run ends near seven minutes forty. The clocks stop at 7:40 and a log page says "Shift change is at 7:40." The ending is already written.

**Crew of two:** Dosing and the header are real teamwork. The rest is mostly one worker and one spectator.

**Crew of four:** Filters and breakers each use one player (crew table), so three stand around in the biggest room on the floor.

**Phone:** A 22-pixel close button and 8 to 12 pixel gauge labels. I infer the needle jobs fail on small screens.

**Replace first**

1. **The five filter wheels become a backwash.** Every filter plant does it (pack, "real water works"), and the blower and backwash pump are already modelled (pr_01, pr_02). Shut the bed, blow air until the sand boils, wash it, watch the water clear. Do three beds, not five. One player works the wheel, one the blower, and a crew of four runs two beds at once. Alone, the blower latches as the header does now. Filter 4 is the bed that comes up black, so the overflow becomes a consequence. Turn the wheels to face the player (bed1).

2. **The sample run becomes evidence.** Put the bottle in the player's hand. Use the jar tester already modelled (pr_02). In the lab, one sample leans toward your torch inside the glass. Fourteen seconds of waiting becomes the floor's quietest scare. Move one tap beside the stair.

3. **The black film gets a real body, then the blackout.** Give it ragged edges, a wet sheen, fingers that reach first, and a sound. Then build the breaker job around it. Keep the drawn order, but make reading it cost something: you need light to read the board, and light calls the water. One player draws it off with a lamp while another reads and resets. Outline only the board until it is read, then the next breaker. The switches, lures and pools exist.

Also promote the 1974 slip: show the whole crew, and let the four grey figures perform the backwash the players just did.

**Do not touch:** Marty in the booth. Ordinary face, true advice, gone in five seconds. No sting, no glitch, no extra line.

**A risk nobody else will mention:** good teamwork hides the best scene. The slip needs a player at the mezzanine rail during the bypass stage. I infer that in a split crew, whoever goes straight to the wheel never stands there, so the "guaranteed" moment misses them. The better a crew plays, the less of Floor 3 it sees.

## Advisor D: Contrarian

**Alone, first visit** (clock times are inferred from walking speed plus job times)

**0:00-0:35, landing.** Marty is the best thing so far. After he chased me upstairs, "Leaky pipes" is unsettling. But I stand still for 33 seconds.

**0:35-2:00, dosing and fan.** Dosing teaches one good rule: the water wants light. Then I see the water. `film_left_of_skid` and `from_switch` show a black rectangle with square corners. I am unconvinced, and it never kills. The PRESSURE board blocks the valve (`board_hides_valve`).

**2:00-3:55, samples.** Boredom. I walk 1,024 studs for two taps and one window (steps 7-8). The bottles never show in my hands. Then I stand for 14 seconds, and no text tells me what I found.

**3:55-4:55, filters.** The fatal flaw. The board sets a random order, but the bar names the next filter and the outline marks its wheel (step 10). The puzzle solves itself. I walk about 630 studs to obey a white line through a near-black hall (`05_hall`). The wheel sits behind its own post (`bed1`).

**4:55-6:10, Filter 4 and blackout.** Fear arrives, briefly. Hunts run only in these two stages, about 75 seconds for a quick player. A solo catch buys 60 to 90 seconds without Marty, so I infer one catch can end the threat for good. The breakers do make me read: the order changes each run, and all four are outlined. But Floor 4 already had five breakers in a shown order. Here I read small boards in the dark, and one mistake resets everything.

**6:10-7:10, header, key, bypass.** More holds. The chamber is almost empty (`cham_in`). Then Marty stands behind the glass, and I stop breathing.

**7:10-7:50, exit.** The tape says "Keep to the lamps." Marty taught me the water goes for light. The finale contradicts the floor's only rule.

About 277 of roughly 470 seconds is walking. This is an errand list with a monster in the middle.

**Crew of two.** The header needs two people, and it breaks. It locks when one player at most is within 40 studs of the pump or the wheel. I infer my partner can pump, stroll away, and leave me a locked header. Abandoning your friend is the best strategy.

**Crew of four.** Filters and breakers each allow one worker. Three people follow a fourth.

**Phone.** Close buttons are 22 pixels and gauge labels 8 to 12. I infer the breaker boards are unreadable in the blackout. Nobody has tested it.

**Replace first**

1. **The filter order and the four breakers.** Build one real backwash: isolate a filter, blow air through the sand, wash it, return it. Split it across air valve, wash valve and gauge. Valves stay put for a solo player. Black water boils up through the sand and causes the Filter 4 overflow. Keep the blackout, with one main switch to end it.
2. **The black water.** Give it a ragged creeping edge, thickness, a wet sheen and a stain where it has been. Give it a cost: standing in it brings Marty. Rewrite the last tape to obey the light rule.
3. **The sample trip.** Put both taps on one side of the hall and the bottles in my hands. Replace the 14-second wait with the jar tester already modelled (`F3JarTester`, `pr_02`): switch on its lamp and watch the sample lean toward the light. That is a finding, and it says nothing about the town.

**Do not touch:** Marty in the booth (`30_booth_far`, `31_booth_near`). He is calm, helpful and in the wrong place. Add no sting, glitch or extra line.

**The risk nobody will mention:** the objective bar lies. One personal beat makes it say "Go back to the lift" for 6 seconds. The real final order is "Get back up to the lift and go down." On a floor this dark, the bar is the player's map. A new player who believes the lie walks off the job. One who learns to distrust it may ignore the true order, and the lift leaves only with everyone aboard. Move that lie to a sign or a radio.

## Advisor E: FirstPrinciples

**The wrong question is being asked.** Polishing seventeen steps assumes the floor needs seventeen. It has one original idea: "it goes for light". Light helps you see and betrays you. The floor teaches that by 1:40, then mostly sends you on errands.

**Alone** (I infer clock times from the step log)

- **0:00 to 0:35, landing.** Unsettled. "Leaky pipes" is good, and Marty's torch warning is the most important line here.
- **0:35 to 1:40, dosing.** The best minute: I must spend light to win time. But the monster is a black rectangle with square corners (`film_runs_to_lamp1`), so I was unconvinced. The PRESSURE board hides the wheel (`board_hides_valve`).
- **1:40 to 2:05, fan.** Fine, forgettable.
- **2:05 to 4:05, samples.** Bored. I walk 1,024 studs for two holds, carry bottles I cannot see, then stand still for 14 seconds. No text says what I found.
- **4:05 to 5:05, filters.** Bored. The bar names the next filter and its wheel is outlined, so the board (`08_board`) decides nothing. The post stands between me and the wheel (`bed1`).
- **5:05 to 5:45, Filter 4.** Awake. The light rule returns, a surge fights me, and Marty can hunt.
- **5:45 to 6:25, breakers.** Scared by the dark, then confused. The order is random and printed on small cabinet boards, yet all four breakers are outlined at once (step 12, corrected). The filters just taught me to trust the outline. Here it invites a wrong pull that resets everything.
- **6:25 to 7:30, header, key, chamber.** The slip into 1974 is the loveliest idea here. The chamber is nearly empty and looks planked (`cham_in`). Marty behind glass works (`31_booth_near`).
- **7:30 to 8:15, walk out.** The finest setup on the floor, and step 17 lists "none" under doing. Black water follows light, lamps die behind me, and I just walk.

**Crew of two.** Dosing and Filter 4 improve. Filters and breakers leave one person watching.

**Crew of four.** Worse. The fan, analyser, filters and breakers each take one worker. Three people follow a friend around a 302-stud hall.

**Phone.** I infer the hall is close to unreadable (`05_hall`, `09_hatch`), and so are the small reset boards. The 22-pixel close button and 8-pixel gauge labels will stop people.

**What the floor is for:** making players decide where the light goes, and who stands in the dark because of it. Any job that never asks that should shrink or go.

**Replace first**

1. **The filter order, Filter 4 and the breakers, with one backwash.** Every filter plant does this job. Take one filter out of service, blow air through the sand, wash it, put it back: a wheel, a lever, a held pump. Black water rises at each stage, and lamps around the bed pull it off whoever is working. Alone, you set a lamp and hurry. With four, two work, one runs lamps, one watches for Marty. The blackout hits mid-wash and takes the lamps. Outline only the next object, always.
2. **The sample errand, with one tap and one visible bottle.** Put the tap in the hall. In your hand, the black in the bottle leans toward your torch. The analyser prints one plain result: identical to 4 March 1974. Cut the 14-second wait.
3. **The black film, with something that looks alive.** Ragged wet edges, thin fingers feeling toward a lamp, a slow swell before it moves. Then make the walk out its exam: torch on, you see and it gains; torch off, it loses you.

**Do not touch:** the dosing lesson's sequence. Lamp dies, switch, film leaves, valve. It teaches the whole floor without a sign. Change how the film looks, never the order or timing.

**The risk nobody will mention:** the main two-person job can cancel itself. The header locks for good when one player at most is within 40 studs of the pump or wheel. I infer that if one friend pumps while the other is still crossing the hall, it locks before the second arrives. The teamwork vanishes silently, and a solo tester will never see it. Base that lock on how many players are standing on the floor, not on who is close.

## Peer review 1

1. **Strongest: E.** It alone gives the floor a test: does this job make players decide where the light goes? That test justifies its cuts and turns the passive walk out into an exam. It also catches the header locking before a partner arrives. Its weakness is scope: it merges three stages with no first step. "Outline only the next object, always" also revives the obedience it criticises. Borrow A's small first steps and C's breaker idea, where reading the board needs light and light calls the water.

2. **Biggest blind spot: B.** It calls the breakers "a trick, not a puzzle", yet none of its three replacements fixes them. It misses the header lock entirely. Its finale criticism rests on the dead tape, so it offers nothing valid on the ending. D's gap is narrower: it never mentions the 1974 slip.

3. **All five missed:**
   - **Hiding.** Closets in eight rooms, and nobody asks whether players find, need or trust them.
   - **Failure during the backwash.** All five want it, but none says what happens when Marty downs a station holder for 30 seconds. Does progress hold, drain or reset?
   - **Replay.** Removing the random orders removes most of the listed job variation. Nobody replaces it.
   - **Proof.** Crew play, phones and frame rate are untested. Nobody demands a two-player baseline before rebuilding the floor's centre.

## Peer review 2

1. **Strongest: E.** It alone asks what the floor is for: "making players decide where the light goes, and who stands in the dark because of it." That gives a test for every job. Its backwash, bottle and walk out all use the light rule, where most rivals mainly improve chores. It also spots that the finale asks nothing of the player. Its weakness is scope: it merges three stages with no first step. C is close behind, with the best breaker redesign (reading the order needs light, and light calls the water).

2. **Biggest blind spot: A.** It gives practical first steps but treats boredom as walking distance and idle hands. Its backwash never uses light. Its breaker fix deletes the only decision, leaving four holds in the dark. The floor gets shorter, not scarier.

3. **All five missed:**
- **Interruption.** Everyone wants a multi-station backwash, but nobody says what happens when Marty hunts mid-wash, a worker is down for 30 seconds, or a solo player hides. Does progress hold, drain or reset? That decides whether it creates fear or frustration.
- **Proof.** The playtest evidence is one solo tester. Crew play, sound and frame rate are untested, yet all five prescribe a major rebuild. First run a real crew through a rough backwash built from existing models, and measure frame rate before adding animated water to 2.79 million triangles.

## Peer review 3

1. **Strongest: E.** It names what the floor is for: "who decides where the light goes, and who stands in the dark because of it". It then uses that to cut or rebuild jobs. It also spots the largest unused asset: step 17 has black water, dying lamps and nothing to do. Making the walk out the exam pays off the dosing lesson. Its weakness is scope: it merges three stages and gives no first step. Borrow A's staged first steps and C's breaker board, where reading the order needs light and light calls the water.

2. **Biggest blind spot: B.** It calls the breakers "a trick, not a puzzle", then leaves them out of its replacements. It says two players do better at the bypass and misses the header lock that can cancel their teamwork, which A, D and E caught. Its water fix is only visual and adds no new decision.

3. **All five missed:**
   - **The crew's own story.** Their names can appear on the 1974 roster, and one time slip shows four grey figures. Together these could suggest the crew *is* that shift. The pieces exist, but most are missable.
   - **Hiding.** Closets in eight rooms go unmentioned, though a multi-station backwash forces a choice: hide or hold your post.
   - **Replay.** Several cut the random orders without replacing that variety.
   - **Frame rate.** It is unmeasured at 2.79 million triangles, yet all want richer water.

## Peer review 4

1. **Strongest: E.** It gives the floor one purpose a newcomer can repeat: decide where the light goes, and who stands in the dark. Its backwash, bottle and walk-out all test that rule. It also catches that the finale gives players nothing to do, and that the filters teach players to trust an outline which the breakers then turn against them. Its weakness is size: merging three stages needs a small first version.

2. **Biggest blind spot: A.** It repairs errands without asking what they mean. Removing the breaker order leaves four plain holds in the dark. It calls the walk-out "strong" though the player only walks. "Both samples match 4 March 1974" is offered as an answer, but a newcomer still won't know why that date matters. Its header fix and small first steps are good.

3. **All five missed:**
   - **Teaching the backwash.** All five prescribe it, but none says how a stranger learns it. "Header", "bypass", "sump" and "dose" already go unexplained. Marty needs one plain sentence saying what the crew is fixing and why.
   - **Hiding.** HIDE appears at Filter 4, just as hunts begin. No listed line explains when to hide or whether it works. None of the five mentions it.
   - **The date.** Americans may read "04.03.74" as April 3. Write "4 MAR 74", as the roster does.

## Peer review 5

**1. Strongest: A.** It is the only response that gives each replacement a first step: switch off the random order, move one sink, swap only the dosing film. Its cheap fixes (move the PRESSURE board, drop the breaker order) could ship before any new system. Its backwash reuses the modelled blower and pump, and leaves the working Filter 4 fight intact. It also catches the header lock flaw and asks for a two-player test. C has the better breaker idea, but it costs more.

**2. Biggest blind spot: E.** Its purpose statement is the sharpest, but its first replacement merges the filter order, Filter 4 and the breakers into one new job. That discards Filter 4, which E itself calls "Awake", and gives no first step or fallback. Its blackout also takes the lamps mid-wash, the crew's only tool against the water. E never says how a solo player finishes after that.

**3. All five missed:**
- **Performance.** The floor has 2.79 million triangles against Floor 4's 1.64 million, and its frame rate is unmeasured. All five add moving water without asking for a measurement first.
- **Stage dependencies.** Hunts and hiding start at Filter 4, and the time slip needs the bypass stage. Nobody says how a backwash keeps those triggers.
- **Order of work.** Run a two-player and a phone baseline after the cheap fixes, before building the backwash. All current play evidence comes from one solo tester.
