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
