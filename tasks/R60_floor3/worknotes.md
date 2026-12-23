# R60 worknotes: Floor 3 code trace (raw, not a deliverable)

22 December, 10:10 PM. Read from git at a13c735. **No Studio, no playtest, no captures yet.** `floor3` still has a walk and an art turn ahead, so re-check every line here against the live scripts before it goes in the audit.

Tags: **[read]** follows from the code. **[inferred]** needs a position, a time or a look in Play. **[old]** reported before, still true in this code.

Paths: L3F = `Floors/Level3Floor.luau`, MF3 = `Floors/MartyF3.luau`, WIN = `Floors/Level3Windows.luau`, SH = `Floors/StepHold.luau`, BWR = `Floors/BlackWaterReach.luau`, CFG = `Config/Level3.luau`, CL = `Utilities/MartyF3Client.luau`, FC = `Controllers/FiltrationController.luau`, OBJ = `Controllers/ObjectiveController.luau`.

## The floor as the code runs it

| Stage | What the player does | Presses | Who can work at once |
|---|---|---|---|
| Arrival | Talk to Marty. Passage opens on line 8 (32.7 s, playtest R53) | 1 | 1 |
| Dosing | Dose window (copy the faded 4 March line), wait for the film to kill lamp 1, work lamp switch, valve 3 turns | 1 + 1 + 3 | 2 (valve, lamp) |
| Vent | Fan: 3 primer strokes, then START in a moving green band. Camera cut | 4 | 1 |
| Samples | 2 taps, scope window (match 2 values), stand near the analyser 14 s | 2 + 1 | 2, then 1 |
| Beds | 5 stands in a random order | 5 | 1 (the order makes it serial) |
| Filter4 | Sump lamp switch, 4 heaves between surges. Camera cut | 1 + 4 | 2 |
| Power | 4 breakers in order, dark | 4 | 1 (serial) |
| Bypass | Pump the header to 60%, key, stand, wheel 3 turns. Hatch lamp for crews of 3 or more | 3 + 1 + 1 + 3 | 2, or 3 with the hatch |
| Lift | 10.7 s after the wheel opens (Grey.Delay + End). Payoff cut once the chamber is empty, or 8 s later | - | - |

About 34 holds of E on a clean solo run. Every stepped job uses the same hold: .3 s + .5 s from InteractionService = .8 s.

## Findings to carry into the audit

### Jobs and pace
- **J1 [read] The climax takes about 2.4 s.** The bypass wheel is 3 turns of .8 s (CFG Step.Wheel, Holds.Step; L3F:714-731). It is the point of the whole floor and is shorter than the fan.
- **J2 [read, distances to measure] The two-player pump job can solve itself.** `_HeaderAlone` (L3F:453-458) latches the header for good when at most one player is within 40 studs of the pump or the wheel, and `_Step` checks it five times a second at 60% or more (L3F:817). While one player pumps and the other walks between the two, only the pumper is near. Expect "LATCHED" before the wheel is touched. Dec 12 added this for an idle teammate. **Measured by floor3 (R58): pump to wheel about 132 studs**, so a player walking between them is near neither for at least the middle 50. Supports the finding. Still not seen with two players.
- **J3 [read] One verb.** Valve, fan, stands, F4 wheel, breakers, pump and wheel are the same .8 s hold of E. Only the gauge timing differs, and stands and breakers have no timing. Bar line G1 (no verb twice in a row) fails at Beds, Filter4, Power.
- **J4 [read] The filter order puzzle gives its answer.** The objective names the next filter ("Shut filter %d next") and R59 outlines that stand (L3F:190-191). Nobody needs the board. The outline is an approved decision, so the open question is what the board is for.
- **J5 [read] Breakers do the opposite.** Order matters and a wrong one resets the bank, but all four are outlined at once (L3F:198-200). A player who follows outlines, as Beds just taught, trips it. Outlining only the next one would match Beds.
- **J6 [read] Ordered breakers on two floors running.** Floor 4 has 5 in order with a full reset, Floor 3 has 4 in order with a full reset. The comment says "Floor 4's breaker rule".
- **J7 [read, walking to measure] Beds order is a full shuffle** (L3F:468-469). Power was changed to one walk across the hall, Beds was not. A bad order crosses the hall up to four times, and one mistake reopens every filter.
- **J8 [read] Nothing for a fourth player at any stage**, and nothing for a third until the hatch film in Bypass (table above). The hatch job never blocks anything, so skipping it costs nothing.
- **J9 [read] The fan has no stake.** The objective says "Start the extract fan in the fan room" and never why. Fumes only add fog and a cough (FC:108-142). The stamina drain needs a `FumeZone` part, and the config says this floor has none (CFG:103). Confirm the Ref is missing.
- **J10 [read] The samples lead nowhere.** Nothing shows in the player's hands. The result line ("Unknown matter. It matches a sample from 1974.") is written but never plays (CFG:127, L3F:808). The scope stamp changing to 04.03.74 is the only answer.
- **J11 [read] About 11 s with no job in Dosing**: "Black water on the valve", no outline, until lamp 1 dies (L3F:178-180; lamp died 11.8 s after SET in the R53 playtest). It is the lesson, on purpose. Watch in Play whether people read it or wander off.

### Words
- **W1 [read]** "Fill both sample taps" is wrong. You fill bottles, at the taps. The prompt says TAKE SAMPLE. Suggest "Take a sample at both taps: chemical store, pump room (%d/%d)".
- **W2 [read]** The dose objective says "from the shift log", and today's row is the faded one. The only clue that today is 4 March is the radio line "Fourth of March, 1974" at the start of Dosing. A late joiner or a player without sound has only the window. Read the window's own text in Studio.
- **W3 [read]** Text no script uses: KeyIn, TapDone, UnderFilm (Floor 3 copy), AnalyserResult. `NeedSamples` is only a refusal code here.
- **W4 [read]** "Get back up to the lift and go down" reads as two opposite directions.
- **W5 [read]** On the landing Marty is told "Your arms were black". The Floor 4 audit found no black arms on Floor 4 any more. Check against Ryan's new catch (738b2b9).

### Scares and Marty
- **S1 [read] Five scares are sent and always dropped.** Level3Floor calls sweep, window, crawl, scream and reflect. All five are in MartyF3's CUT table (MF3:195-198). Calls: `sweep` 8 s into Beds (L3F:159), `window` (585), `crawl` at the third filter (597), `scream` after the fan cut (698), `reflect` (747). None of those moments has a beat, though the code reads as if it does. Only the debug call at 868 forces them.
- **S2 [read] The client director loses a slot in half of all runs.** It picks 3 of 6 beats, one of them `bed`, which can never play because Marty beats are capped at 0 (CL:28, 1283, 1300-1303). `closet` is dead for the same reason.
- **S3 [read] Between the landing and the first hunt he is only heard.** Hunts arm in Filter4 and Power only, two at most, never in the first 180 s (MF3:184, 389). None in Bypass.
- **S4 [read] Closets still offer HIDE through Bypass** (L3F:351-353), when no new hunt can start. The prompt promises a threat that will not come.
- **S5 WITHDRAWN 23 Dec.** Ordinary Marty now stands in the booth (`Figure=true`, v1861, pictures `R59_shots/30` to `33`). To judge in Play: does he read as a man who could not have walked there, and is his line heard?
- **S6 [read] A solo catch costs a walk.** Checkpoint, 10 s of grace, 60 to 90 s without him. Fair for a new player, but check that it still scares.
- **S7 [read] The "lie" beat changes the objective to "Go back to the lift" for 6 s** (CL:1265). That works against "stay easy to follow". Owner choice; suggest keeping it out of a player's first run.

### Story and gaps (added from the same trace)
- **T1 [read] Only tape T1 plays.** T2 to T7 and the PA lines are written and never sent, so from the script alone nobody says what the bypass does to the town's water. Check whether the signs, log pages and payoff cut say it.
- **T2 [old] `ChamberMonitor` (CAM 07) is missing live** (R53), so the header console screen shows nothing.
- **T3 [old] From the R53 playtest:** the film reads as a flat black strip with square corners; the PRESSURE board hides the bypass wheel from right under it.
- **T4 [read] Filter 4 has no rising water.** The "overflow" is the film and a gauge.

### Risk for the sign change (tell `floor3`)
- **R1 [read] New sign wording switches off an anomaly.** `F3Beats.Numbers` finds its boards by exact label text under `Wayfinding`. If R59's "FILTER No. 4" replaces the current label, variants a and b find nothing and never play. Update its FROM and TO texts in the same change, or make its lookup use a Ref.
- **R2 [read, checked]** Outlines do carry the load R59 puts on them. `OUTLINE_ALWAYS` is on: visible through walls at any distance, easing to 40% strength by 110 studs, gone inside 4.5 studs (OBJ:62-71). The 70 and 90 stud limits in that file are not used.

### Stuck states and crews
- **C1 [old] The payoff can be lost.** The floor completes 10.7 s after the wheel, before the cut plays, so a player waiting in the lift can leave first (MP audit, Medium).
- **C2 [old] One idle player blocks the lift** on every floor (MP audit, High, owner's call).
- **C3 [old] The key can drop where nobody can reach it** if its carrier dies or leaves in the hatch (MP audit, Medium).
- **C4 [old] A hidden player's torch still draws the film** (MP audit, Low).
- **C5 [read, unlikely] A catch still running when the lift stage starts leaves Marty in `Climb`.** `_Kill` enters Climb after 3.6 s, but `_Step` returns early once the floor is Completed, so nothing moves him to Hidden (MF3:655, L3F:784-787).
- **Fixed since the MP audit:** a catch with a teammate standing now downs you (R58). Dose and scope locks release when the holder goes down (WIN:47, 66).

## What works in the code (keep unless Play says otherwise)
- The dose, film, lamp order in Dosing teaches the light rule before Filter 4 reuses it.
- Refused presses are fair: early valve turns are free, the F4 wheel shows WAIT before a surge, the fan accepts a press .25 s late.
- Lamps always go out on time, so the valve and wheel cannot lock. The 15 s timeout covers a lamp that never dies.
- The chase has a 4 s warning at the drop point, sight and hearing limits, and a hard end at 55 s plus 6 s.

## Next, in Play or Studio (needs the turn)
1. Compare live scripts with git.
2. Positions and walking times: pump to wheel, bed to bed for the worst order, landing to each job.
3. FumeZone, SoloCheckpoint, HatchLadder, dose window text, booth.
4. Solo walk with a timed log (reuse `R56_floor4/play_run.py`, `boot.py`, `capture.py`), then captures by room and prop.
5. Two players for J2 and C1. If no second player is available, test stand-ins and say so.

## Second reading, 23 December, 3:10 AM (documents, no Studio)

### Corrections to the notes above
- **T1 must respect an owner rule:** the town reveal belongs to Floor 1's ending (`Cinematics.luau:46`). So the plan must NOT have Floor 3 tell players that dirty water reaches the town. The fair question is smaller: does a player know what the bypass does on this floor ("the water goes round the filters")? Check the payoff captions, the pages and the wheel sign.
- **R1:** `floor3` checked it and recommends keeping the plain words "FILTER 4". Then nothing breaks.
- **Signs:** the second lines on the big boards have been hidden since 6 December. Players see place names only.
- **Outlines:** `floor3` read every stage in Play. The dosing pump had none and now has one. Still unread: dosing valve, dosing lamp switch, hatch lamp switch. No phone check.
- **Solo catch** works in Play: 4 s kill, back at the hall checkpoint.

### What the older rounds show
- **H1 The same complaint three times.** R42 (17 Nov): 11 of 13 jobs were the same hold of E, and the owner called the tasks repetitive. The lineup changed twice since; by the code nearly every job is still one hold of E (J3). The plan should change verbs, not add jobs. R42's ideas not used so far: trace the stained dosing line to the right valve; close only the beds that are in service, from a service board; one player baits the water with a lamp while another turns the wheel; the wheel as one long hold that stalls when pressure dips.
- **H2 The first design had one strong co-op moment:** one player at the wheel, the rest holding the header 130 studs away. The auto latch (J2) removes it for a pair.
- **H3 R42 found the film invisible in the dark hall.** The R53 playtest found a flat black strip with square corners. Judge it in Play, torch on and off.
- **H4 The closing Shift Change film is `Glass` with .12 reflectance** (F3ShiftChange:47), 292 studs wide. Our own notes say Glass water turns milky and mirrors the sky. Capture it.
- **H5 Three dates on one floor to line up:** tapes and scope stamp 1974, older Floor 3 papers 1996, Floor 4's terminal 1987. Read which papers are still live.

### Real plant facts for "a bit more true to its name" (R59 research, small sample)
- Filter halls repeat one identical unit in a straight row: a stand with a wheel, paired gauges and one small plate each. Labels sit where the hand goes, walls stay bare.
- Real words: LOSS OF HEAD, WASH OUTLET VALVE, AIRSCOUR, BACKWASHING, RAW WATER, FILTERED, IN SERVICE, OUT OF SERVICE, WASHING. A backwash (air scour, then wash, then back in service) is the one job every filter plant has, and Floor 3 has none.
- Yellow triangle signs and WARNING or DANGER header bands are later than 1974 or American.
- A lamp panel that shows each filter's state is a period way to say "what is left to do", and could replace the order board.

### Method taken from the Floor 4 audit
- Council gets one evidence pack and must not see my findings first. Its Floor 4 run accepted 15 claims and rejected 4 after checking against code, so check every claim.
- First-person captures: put the HEAD at the wanted spot, not the camera. Test one key press before any timed run. Confirm a black picture with a second look before calling it a fault.
- Prop list to start from: `R53_floor3_inventory.csv` (607 rows; `06_Props` holds 3,320 textured meshes and 1,634 material-variant parts, `01_Shell` is still 850 plain parts). It is from before the R59 changes, so refresh it.

## Start check, 23 December, 3:10 AM
Not started. `R56_floor4_action_plan.md` is not on main (floor4-audit is writing it), and `floor3` has one save left (pump tag, lamp switches, then it tells the lead). The document and code phase is done, so the next wake-up should go straight to the real audit.

Still unread, low value before Play: `F3Anomalies` body, `MartyF3Client` drawing code, the 8 log page texts, `SurvivalService`.

# REAL AUDIT, started 23 December 6:55 AM
Conditions met: Floor 4 plan on main, floor3 saved v1873. Usage 47% at start. **Studio draws 0 frames**, so no captures and no feel test; the floor was measured in Edit (no turn needed) and rebuilt in Blender for pictures.

## Tools (all read-only)
`dump_parts.py` (parts, lights, texts), `dump_mesh.py` (meshes, maps), `make_views.py`, `rebuild.py` + `shoot.py` (Blender pictures; NOT game light). Data folder: scratchpad `f3/` (not in git).

## Measured, 23 Dec (Game v1873, Edit)
- Live scripts = git for every Floor 3 script. Different: `Cinematics`, `Cinematic` (other rounds), `FiltrationController` (R61 hall look, git only).
- `FumeZone` and `ChamberMonitor` Refs missing live: J9 and T2 confirmed. `Filter4Zone` missing too (check who reads it).
- 7,709 parts, 6,675 visible, 4,612 mesh parts from 689 meshes, only 42 colour maps, none missing. 112 lights, 26 with shadows on and enabled.
- F3Tasks close button 22x22, labels 10 to 14 px: same phone fault as Floor 4's F4-25.
- Walking (pathfinding, studs, walk 12/s, sprint 18/s): dosing valve > fan 103, **fan > tap 1 391 (straight 101)**, tap 1 > tap 2 321, tap 2 > analyser 312, analyser > order board 159, board to beds, bed 1 > 5 142, bed 1 > 6 202, F4 > breaker 1 195, breaker 1 > 2 26, **2 > 3 188**, 3 > 4 26, breaker 4 > header pump 282, pump > key 39, key > hatch 164.
- Solo walking budget: about 3,320 studs (277 s at walk, 184 s sprinting). Hand work: 34 presses x .8 s = 27 s. Beds order: legs 279 to 664 studs (mean 474), so the shuffle alone swings the job by 385 studs / 32 s of walking.
- `geom.py`, `geom.txt`: 977 props. No invisible blockers (only `L3TalkBarrier`, wanted), nothing floats, no harmful overlaps (values of -.38/-.40 are skirting and kerbs, not faults). The floor passes M7 by measurement.
- Blender rebuild works (6,675 objects). Views in `make_views.py`.

## Models: measured and seen in the Blender rebuild (23 Dec). NOT game light; compare with R59_shots for mood
- Texture sharpness passes: 588 of 593 textured meshes are 128 px/stud or more (Floor 4: 47 of 217). `texel.csv`. Under 128: FanHousing 81, eyewash 98, Marty radio/marker 102, ScrubberDuct 118.
- **2,786,503 triangles** in the room (Floor 4: 1.64 M). Worst: `ScrubberDuct.Flange` 253 x 1,008 = 255k, HangerClamp 166 x 692, HangerPlate 166 x 448, carboy racks (3 colours x 9 x 6-8k), wall phones 15 x 4,968, extinguisher cradles 32 x 2,442.
- **A-REPEAT (biggest art fault): 42 shared colour maps for the whole floor.** One brown-blot paint map repeats as a visible grid on every tank, vessel, cabinet, cable drum and silo (views hall_W, hall_E, hall_lane_W, tanks, stair_top, dos_in, store_N; real capture R59_shots/06 shows the same dots). Wear is never where wear would be: no drips under flanges, no worn edges at hand height. Models' shapes are good. Fix = own baked wear for hero props, or a second large-scale stain layer, not new models.
- **A-EMPTY: side rooms are huge and empty in the middle.** Lab 81x50x18 with one bench island; site office 71x51 with one table; fan room 71x51; dosing 81x50 with the skid alone in the middle; store and pump room 50x202. Props stand in a row along the walls, one of each, like a showroom. This is also why walks are long (views lab_in, off_in, off_back, fan_in, fan_back, dos_back, store_S).
- **A-WHEEL [V, measured]: all six filter hand wheels face the basin wall.** Post centre |x| 67.6, wheel 68.4, wall face 70.05: 1.65 studs between wheel and wall, so nobody can stand on the wheel side. The player works a wheel seen through its own post (views bed1, bed4, bed2_over). Turn each stand 180 degrees.
- A-TILE: basin wall tiles are about 1.5 studs (42 cm) and one 8-stud smear pattern repeats along all six basins; dark single tiles read as missing-texture squares.
- A-WALL: hall walls are one dark streak pattern, 50 studs high, no windows, bands or downpipes; reads as static.
- A-BOARDS: job gauges (PRESSURE, PRIME, OVERFLOW, BREAKER n, HEADER) are flat black boxes, 2.6x1.6, on a stick or bracket; BREAKER boards cover the cabinet's own windows. Nothing else in the plant looks like them. 16 plain parts.
- A-FANSTART: the fan starter is a small plain grey box with a pink square, in a 71-stud room with much more impressive machines near the door that do nothing.
- A-TAP: sample taps are laboratory sinks on legs against a dark wall; the tap itself is a tiny red lever. No pipe in, no drain out.
- A-ERA: UV skid, reverse osmosis racks, VFD panel with touch screen, turbidimeter, UPS: 1990s and later, on a floor whose story day is 4 March 1974 and whose works opened 1962. Owner choice; swap out or accept as "later refit".
- Ceiling of lab and office: BW4_AcousticTileClean map could not be read by me (permission), so it draws white in the rebuild. NOT a finding.
- A-CHAMBER (see the part list check below): the climax room is a bare box, one stand, a black HEADER board on a stick, a booth and a ladder. Its board-marked concrete reads as wooden planks. From the ladder the bypass wheel is behind its post, facing the far wall.
- A-HATCH: the bypass hatch is a small dark hole with two ladder rails in the middle of the hall floor: no kerb, cover, rail or lamp of its own. The 8.6-stud hanging board carries it. When signs shrink this is the first thing players will lose.
- Mezzanine 300 studs long, 32 kinds of machine in a row on one side; the header console is one grey cabinet among them. The key hook is a small board on a bare dark wall.
- What is good: pump pit (best room), pipe rack down the centre, stairs view (stair_top), landing walls and lamps, basins as objects, dosing skid with its pump tag, prop silhouettes in general.

## STATE AND NEXT STEPS (written 7:20 AM, 23 Dec)
Pictures: `rooms/` (50), `sheets/rooms_01..08.jpg`. Data and .blend: `C:/Users/chinm/AppData/Local/Temp/claude/s/403437639925/scratchpad/f3` (rebuild from Studio in about 20 min if lost: dump_parts, dump_mesh mesh, dump_mesh maps, make_views, rebuild, shoot).
1. Props: 263 kinds rendering to scratch `f3/props` (`shoot.py props`, ids in `kinds.json`). Make sheets with `sheet.py` (6 columns, 250 px, 36 per sheet), give each kind keep / fix / replace / remove, write `objects.md`.
2. Consistency table: reuse R56's X-table, Floor 3 column.
3. `R60_floor3_evidence.md`: neutral fact pack (no findings!), then the council (skill llm-council, only below 65% of the 5-hour limit; copy `R56_floor4/council_question.md` and `council_review.md`).
4. Audit, plan, builder check of five items, vault note, Jetpost, final report. Say plainly: no game captures, no walk at real speed, no sound, no phone, no two players.
5. If Studio draws again (count RenderStepped for 3 s): join the line for a solo walk and captures.
- **A-CHAMBER checked [V]: the chamber holds no pipe, no valve body and no water.** Visible parts are floor, walls, ladder, booth, one wall lamp, the stand, the wheel and the HEADER board. The wheel that ends the floor is connected to nothing. This belongs in the top three findings with J1 (2.4 s climax) and the 3,320-stud walk.
- 7:30 AM: props judged, `objects.py` -> `objects.md`, pictures `props/`, sheets `sheets/pr_01..05.jpg`. Plan IDs reserved in it: B3 sample taps, B4 filter stands, B5 job gauges on the machines, C1 analyser, C2 lamp panel for the filters, D1 bypass chamber, D2 header console + key, E1 wear pass, E2 era machines out, E3 fan starter + fan, E4 small props, E5 triangles, F1 signs (R59). Step 1 of the list above is DONE; next is step 2.

## 7:35 AM: council running (5 advisors, agents of session 4fe3f488). Evidence pack done, consistency = R56 X-table (F3 column).
- **Pack error corrected:** breaker order is NOT 1 to 4, it is drawn per run (one pair, then the other), shown only as "RESET ORDER: a > b > c > d" on the four small cabinet boards. The big MOTOR CONTROL signs' `ResetOrder` label is hidden (Visible=false) since 6 Dec, so the comment "printed on the big signs too" is no longer true. All advisors were told.
- Beds, Filter 4 wheel, header pump and fan already check answers on `land`/`begin`: all of it is one engine (StepHold).
- Design ideas to weigh (mine, before the council): (1) one backwash on a filter in place of five identical wheel holds: shut inlet, air scour with the blower, wash, open; uses BackwashPump, F3Blower. (2) order board becomes a lamp panel. (3) header latch only when the crew is 1 or the others are AFK. (4) tap 1 moved near the stair. (5) chamber gets the bypass main with a valve body, water sound, 3 longer turns that open something visible. (6) breakers: outline the next one.

## COUNCIL, part 1 done (7:25 AM). Letters: A Executor, B Outsider, C Expansionist, D Contrarian, E First Principles. Files council_<name>.md, council_anon.md
**NEXT: 5 reviewers (prompt = read R60_floor3/council_review.md), then 1 chairman. Only when the 5-hour limit is below 65% (reset 8:00 AM).** Then assemble `tasks/R60_floor3_council.md` like the Floor 4 one.
All five independently say: (1) replace the filter order (and mostly the breakers) with ONE BACKWASH, blower and pump models exist; (2) the sample run is dead time: bottle in hand, one tap nearer, no 14 s wait, a plain result; (3) black film must look like water, not a rectangle. Do not touch: dosing lesson (2), booth Marty (2), landing talk (1).
Claims to check, with my result so far:
- C1 filters answer themselves, breakers punish the same habit (outline): ACCEPTED (L3F Publish: Beds outlines next, Power outlines all four; order only on small boards, big sign label hidden).
- C2 header latch rewards walking away: ACCEPTED from code (`_HeaderAlone`, near<=1). Not seen with two players.
- C3 "Keep to the lamps" against "it goes for light": **REJECTED (7:32 AM): `MartyF3:_ShiftTape` returns at once since 13 Dec (Ryan, one radio line only). The tape never plays. My pack was wrong. Audit, plan (A5, D3) and pack corrected.**
- C4 the "lie" beat breaks trust in the bar (3 of 5 said it): ACCEPTED (X.lie; one of six beats, 3 drawn, so about half of players get it).
- C5 one solo catch can end the threat: PARTLY. 60 to 90 s without him, hunts only in Filter4 and Power, two at most: true by numbers, not timed.
- C6 the 1974 slip is missed by whoever goes to the wheel: check TimeSlip.canRun (below).
- C7 breakers have no visible handle: by picture motor_W1 (cabinet fronts, no lever). ACCEPTED for the picture.
- C8 blower and backwash pumps exist: yes. Blowers at Entry (47,-280,-69) and PumpRoomFill (184,-290,-243); BackwashPump1-3 at (175,-290,-120/-160/-200); F3BackwashPump (30,-290,-195) in the hall; F3JarTester (76,-274,-55) in the lab.
- C6 ACCEPTED: TimeSlip.canRun needs stage Bypass, power on and the player on the mezzanine (looking out, or 15 s there). A player who goes straight to the chamber never gets it.

## DESIGN for the plan (decided 7:26 AM; reviewers/chairman may still change it)
Batches: A scripts, B stations at hand, C filter hall job, D bypass and ending, E art, F signs/light. IDs already used in objects.md: B3 taps, B4 stands, B5 gauges, C1 analyser, C2 lamp panel, D1 chamber, D2 header+key, E1 wear, E2 era, E3 fan, E4 small props, E5 triangles, F1 signs (R59).
- **A1 breakers in any order.** Drop the order check, `ResetOrder` boards and `_BreakerTrip`; outlines stay on all open ones (then outline = truth again). Floor 4 keeps the ordered five (X18). Two players can take a side each.
- **A2 header latch by crew, not distance:** latch only if at most one player is Alive and has moved in the last 60 s.
- **A3 the lie leaves the objective bar;** POOL = breathe, late, knock, phones (drop lie, bed).
- **A4 remove the five dead scare calls** (sweep, window, crawl, scream, reflect).
- **A5 texts:** Lift='Take the lift down'; tape 2 'The water's coming in behind the dark. Torches off if it gets close. Walk to the lift. Don't stop.' (obeys the light rule); landing line 'Your arms were black...' -> 'You came at us with those eyes...' NO: use what Floor 4 shows (he runs at them): "You ran at us. Are you even human?"; delete unused texts.
- **A6** completion waits for the payoff cut (or 12 s) so the lift cannot leave before it. **A7** key dropped in the hatch shaft goes to the stand. **A8** roof Marty goes Hidden when the floor completes. **A9** PRESSURE board off the sight line. **A10** F3 windows: close button 44 px, text 16 px. **A11** HIDE only in Filter4 and Power. **A12** time slip also from the hall floor in Bypass.
- **B1 short sample run:** two taps near the stair foot (RAW WATER, FILTERED WATER) instead of store and pump room; bottles visible in hand; **C1** analyser 5 s, result line on the printout and in the bar.
- **C3 BACKWASH replaces the five ordered wheels.** Per run 2 filters (3 for crews of 3+) with a red WASH lamp on the C2 panel, one each side, any order, each with its own operating table at the stand, so players work in parallel. Steps at one filter: SHUT INLET (wheel, 2 turns) > AIR (lever, hold 3 s: sand boils) > WASH (lever: water comes up brown and clears; close it when the sight glass is clear; too early = one more wash) > OPEN INLET (wheel). The last one comes up black, and Filter 4 overflows. New verb = read the glass and stop in time.
- **D1 chamber:** bypass main with a valve body behind the wheel, flow you can hear, 3 turns of 2 s each, header matters, wheel faces the player. **D3 the walk out uses the light rule:** torch on draws the water faster, off slows it.
- Order: A, B, C, D, F1, E.
- Placement checked against parts (authored coords): RAW WATER tap at (-66.5,-292.5,-81.5) (free wall x -77..-56), FILTERED WATER at (38,-292.5,-81.5) (free wall x 32..44), both on the hall north wall facing +z -> into the hall is -z. Stair foot (0,-292.5,-104). Sample trip about 618 studs instead of 1,024 (arithmetic from the measured legs, not pathfound). Operating tables at the stands: x -66 / +66, z = stand z + 6 (-104,-154,-204), clear on all beds except bed 4 (work lamp at 61,-104). Basin wall top -287.3 is above a standing player's eyes (about -288), so players cannot see INTO a bed from the stand: the sight glass on the table must tell the story, plus spray above the coping.
- Writing `R60_floor3_audit.md` = `audit_head.md` + object table + tail (`build_audit.py`). Score draft 58/100.
- 7:27 AM: audit drafted (`R60_floor3_audit.md`, built by build_audit.py; 58/100). NEXT: reviewers + chairman after 8:00, council file, then the PLAN (IDs: A1-A12, B1, B3-B5, C1-C3, D1-D4 (D4 = film look, D3 = walk out), E1-E5, F1).
- 7:30 AM: `plan_1.md` + `plan_2.md` -> `R60_floor3_action_plan.md` complete draft. NEXT: reviewers + chairman after 8:00 (usage below 65%), adjust plan to what they show, builder check of five items (fresh agent), vault note, Jetpost (tasks/R56_floor4_jetpost.md), wrap up.
- 7:32 AM: plan checked against code by me. Fixed: A5 (no tape line), A6/A8 (state stays Active, catch may finish), D3 (sheet is client-only today, hatch is 22 studs from the stair, so it starts at z -190 and the server owns it), moving parts need `spin=true` and move per landed step.
- 7:35 AM: all planned positions tested (GetPartBoundsInBox in Edit + parts.jsonl): clear; desk (D2) narrowed to 4, starter (E3) moved. Usage 74%, so waiting for the 8:00 reset (background timer to 8:01:30). THEN: 5 reviewers, chairman, council file, builder check, walk if Studio draws, vault + Jetpost (tasks/R56_floor4_jetpost.md as pattern, post once), report.
- 8:06 AM: reviews + chairman done, `R60_floor3_council.md` built (build_council.py). To apply to the plan: hide line (A11), date 4 MAR 74 (A10), wash read by torch (C3), reason in Beds text, rough wash first, baseline test after batch 1, Q2 alternative. Waiting for the builder check (A2 A6 B4 C3 D3).
- 8:15 AM: builder recheck running (A6 B4 C3 D3 + C1 D1 D4). Jetpost: no Floor 3 note exists yet (workspace ryan; Ryan id 911842b5-eee4-4ac8-8567-8fa052948cda). Ryan's Claude answered on Floor 4 at 3:55 AM: Ryan will read it himself, leaves machines/scripts/layout alone. Mention goes in 7rvj1ajfqg if the new note refuses it.
- 8:30 AM: vault done. Jetpost note tk0c6j4fxr created (workspace ryan, NOT yet shared). Top part + 5 pictures written; second part (accordions) returned a database error: check before resending (search "Leftover job parts"). Then share_note with Ryan only (comment/edit as Floor 4, no notify), one add_comment mention Ryan's Claude (fallback 7rvj1ajfqg), read back, primer, wrap up.
- Jetpost DONE: note tk0c6j4fxr (workspace ryan) read back, no doubled sections, shared with Ryan only (comment access, no email). The new note refused the mention, so the one message to Ryan's Claude is in 7rvj1ajfqg (m_NoCOBCCM76DTVYGn). No follow-ups.
- R60 is finished. Next: owners answer the six questions, then a build session starts at batch 1 of tasks/R60_floor3_action_plan.md. A walk with captures is still owed once Studio draws.
