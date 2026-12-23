# Batch 2: the monster
Backup `BackupR60.B2_Film` (`L3.07_BlackWater`, `BlackWaterController`).

### D4. The black water looks like water
- **Solves** F3-24 (L7, M4). **Priority** 1. **Size** medium. **Script** `BlackWaterController:_Film`. **Place** `L3.07_BlackWater.Reach1` to `Reach5`.
- **Now:** each reach is a row of boxes `Seg1..SegN`, 3.2 x .1 x 4.9 studs, black `SmoothPlastic`. Whole boxes fade in, so the front is a square corner.
- **Model:** one FBX with six thin meshes (the sixth, `FilmEdge`, is for D3): `FilmA`, `FilmB`, `FilmC` (body, 4.6 long, ragged sides, 3.4 to 4.8 wide; the segments sit 4 studs apart), `FilmHead` (three thin fingers, 5.5 long, up to 5 wide), `FilmPool` (round, 6 across, for the drain). Top slightly domed, .12 high in the middle, 0 at the rim. At most 300 triangles each. Colour near black with a faint brown rim, roughness .12 in the middle and .5 at the rim, normal map with slow swells. Alpha only on the last .4 stud of the rim. Not `Glass`.
- **New behaviour (client only):**
  0. Only when the floor's `EncounterId` is `Level3`. The same controller draws the reaches of Floors 2 and 1: they keep today's drawing.
  1. Keep every `Seg` part: the client takes places and lengths from them (the server uses the folder's `Points`). Its own transparency stays 1. Hide its `Ripple` Texture and skip the ripple code on this floor, because a Texture still draws on an invisible part. Keep the crawl sound. The client puts a clone of `FilmA`, `B` or `C` (by number, turned 0 or 180 degrees) at each segment.
  2. `FilmHead` sits at `r.head` and faces the way it moves. It slides along the path. It does not fade in.
  3. A body piece shows once the head has passed its start, scaled in width from .3 to 1 in .6 s.
  4. When the head starts to move after resting, it swells to 1.15 for .4 s first.
  5. `FilmPool` lies at the first point of the path and shows while `Head` is above .2.
  6. Drying: a dull stain stays where the film was, transparency .55, gone in 20 s.
- **Phone:** no particles added. At most 24 meshes for the longest reach.
- **Edge cases:** Reduce Motion: no swell, no scaling, a plain .6 s fade. Two pieces overlap by .6: raise every second one by .01 stud so they do not flicker.
- **Accept:** in Play, five pictures at the spots of `R53_playtest_shots` (`film_left_of_skid`, `film_runs_to_lamp1`, `from_switch`, `film_from_above`, `lamp1_dead`), torch on and off: no straight edge, no square corner, no white shine. Dosing still ends on the same clock. The rule and the timing do not change. A blind viewer calls it "water", "oil" or "tar". (R1, R5)

# Batch 3: work at hand
Backup `BackupR60.B3_Stations` (`L3.04_Interactables`, `L3.07_StepGauges`, the props named below).

### B1. Sample taps at the foot of the stair
- **Solves** F3-05, F3-43, part of F3-01 (G1, G2). **Priority** 1. **Size** small. **Place and script** `Level3Floor`, `Config.Level3`.
- **New places (free wall, checked against every part):** tap 1 RAW WATER at (-66.5,-292.5,-81.5), tap 2 FILTERED WATER at (38,-292.5,-81.5), on the hall's north wall, facing the hall (-z). Move the parts with Refs `SampleTap1` and `SampleTap2` there, 3.8 studs above the floor. The trip falls from 1,024 to about 620 studs (worked out from measured legs).
- The old sinks in the chemical store and pump room stay as scenery without prompts. Their boards SAMPLE TAP 1 and 2 move with the taps. Delete `SampleTap3`, `TankValve1` to `3` and `PitPump1` to `3` from `04_Interactables` (F3-43) after a search shows no reader.
- **Text:** `Samples='The water has gone bad. Take a sample at the raw water and filtered water taps (%d/2)'`, `SamplesLab='Take the samples up to the lab'`.
- **Bottle in the hand:** when a tap is done the server sets `EHL3Samples` (1 or 2) on that player. The client shows the bottle model `F3SampleBottle` in the lower right of the view, in the way the held torch is drawn, for that player only, until the analyser takes it. The filtered one is clear. The raw one is black at the bottom, and the black leans to the torch when it is lit.
- **Edge cases:** one player takes one tap each: each sees their own bottle. A carrier leaves or goes down: samples count for the crew, as now, so nothing is lost.
- **Accept:** pathfinder trip fan, tap, tap, analyser below 680 studs. Bottle seen on a wide screen and at 375 px. (R1, R4)

### B3. A real sample point
- **Solves** F3-06 in part, `SampleSink` in the object table (L1, L3, M4). **Priority** 2. **Size** medium.
- **Model `F3SamplePoint`,** two copies: a wall board 3.6 wide, 3 high, works green. Three small brass taps in a row over a cream enamel trough at 3.2 studs above the floor. A feed pipe, .35 thick, from the ceiling side into the board, a drain pipe down to the floor. One plate over the middle tap: `RAW WATER` or `FILTERED WATER`, black on cream, letters .22 high. A wire crate for six bottles below. At most 4,000 triangles.
- The middle tap has a lever, Ref `TapLever1` and `TapLever2`, which turns 90 degrees when the sample is taken (`LeverRef` on the target). A thin stream shows for the hold: clear, or brown at RAW.
- **Hold** stays 1.7 s.
- **Accept:** pipes meet wall and floor (R2). Reads as a tap in a picture without its sign (R5).

### B4. Filter stands that face the player
- **Solves** F3-31 (G3, M1). **Priority** 1. **Size** medium. **Place** `L3.06_Props.Hall.BedStand1` to `6`, `BedWheel1` to `6`, targets `BedStand1` to `6` and `F4Wheel`.
- **Model `F3FilterPedestal`:** cast pedestal 3.4 high with a square foot and four bolts, a gearbox on top, a rising brass spindle, a scale from OPEN to SHUT with a pointer, one plate `FILTER 1` to `6`. Wheel 1.65 across on the side towards the player, oxide red, worn bright at the grip. Separate Models inside it: `Body`, `Wheel`, `Pointer` (Ref `BedPointer<i>`). **Keep the Refs that scripts and checks use:** the wheels are `BedWheelProp1`, `2`, `3`, `5`, `6` and `F4WheelProp`, and each target's `SpinRef` names its wheel. Repoint the outline link of each target to the new wheel (`tools/studio/r59/outlines.lua` shows how they were set). `FiltrationController` moves `BedPointer<i>` from the target's `EHWorkProgress`, because the controller turns only one part per target. At most 3,500 triangles.
- **Place it** at the old post's spot, turned so the wheel points to the middle aisle: wheel centre at |x| 66.6, y -289.1, z unchanged. Move targets and `F4Wheel` by the same step. The gauge of Filter 4 goes with B5.
- **Filter 4:** the film `Reach4` must still cover the wheel. Its path ends at (66.4,-110.6), 2.2 studs from the wheel now and .6 from the new place, inside `Config.Light.Cover` (3). No change to the reach.
- **Bypass stand:** see D1.
- **Accept:** from 5 studs in the aisle all six wheels are in full view and the prompt shows on the wheel. The wheel turns as each step lands, the pointer moves to SHUT. Filter 4's film and lamp job still completes. (R1, R2, R4)

### B5. Gauges that belong to the machines
- **Solves** F3-34, F3-36 (L1, L2). **Priority** 2. **Size** medium. **Place** `L3.07_StepGauges`.
- **Rule for all:** keep the Ref'd part and its SurfaceGui named `Gauge` with the children `Title`, `State`, `Track`, `Green`, `Red`, `Needle`, because `StepHold` writes to them. Change the part's size and place and put a real case round it. Text cream on black, at least .16 studs high. The brackets and posts go.

| Ref | Case | Place |
|---|---|---|
| `GaugeDosing` | Round-cornered cast case 1.6 x 1.1 on the pump's own pipe | On the skid beside the wheel, at (-97.6,-277.4,-65.4), facing the player at the valve |
| `GaugeFan` | Part of the new starter (E3) | Upper third of its door |
| `GaugeF4` | Case 1.6 x 1.1 on the pedestal's shoulder | Above Filter 4's wheel, y -287.6 |
| `GaugeBreaker1` to `4` | Label strip 1.8 x .5 above the handle, not over the windows | On each cabinet's own door |
| `GaugeHeader` | Part of the new console (D2) | Its sloping desk |
| `GaugeWheel` | Case 1.6 x 1.1 on the main (D1) | Left of the wheel at eye height |

- **Breaker handles:** a new part `BreakerHandle<i>`, a black grip .9 long on a steel plate, Ref'd, driven through `LeverRef` with `spin=true`, from down to up. It stays up when reset, and the cabinet's lamps go from red to green.
- **Accept:** no black board stands free on the floor. Each reads at 8 studs on a 375 px wide screen. (R1, R2)

### C1. The lab gives an answer
- **Solves** F3-05, F3-06 (G1). **Priority** 1. **Size** medium. **Scripts** `Level3Floor`, `Level3Windows`, `F3WindowController`. **Place** `L3.06_Props.Lab.F3Analyser`.
- **Model `F3Comparator`** replaces the kiosk at (90,-280,-31.6), Ref `Analyser` kept: a 1974 bench unit on a steel cabinet, two test tubes in front of a lit milk glass, two round dials, a paper chart recorder on the right. No flat screen, no keypad. At most 6,000 triangles.
- **New flow:** hold E, the two bottles stand in the unit. The window stays (match two values), with the A10 sizes. Then the recorder draws for 5 s (`Analyse.Seconds=5`); the player may walk away. The black in the raw tube leans towards the nearest torch.
- **The answer:** the chart ends with a printed strip, readable in the room, and the bar shows it for 4 s before the next stage: `Same water as 4 March 1974. The filters need washing`. Never name the town or a cause.
- **Script, server:** keep `_analyse` set until the stage changes, or the prompt comes back during the answer. At 100% stamp `AnalysedAt` on the floor model. `_Step` calls `_Next` 4 s later. Remove the `Analyse.Range` test. Text: `Analysing='The analyser is running (%d%%)'` and a new `Text.Analysed` for the answer. On the first RUN SAMPLES clear `EHL3Samples` on every player and set `SamplesInUnit` on the floor model.
- **Script, client:** `FiltrationController` draws the tubes, the chart and the strip from `SamplesInUnit`, `AnalyseProgress` and `AnalysedAt`. `F3WindowController` draws only the pop-up window.
- **Check:** `Level3Checks` expects Beds right at 100%: move its clock 4 s.
- **Edge cases:** the player who opened the window leaves: `_Release` frees it, as now.
- **Accept:** a reader who sees only the room can say what was found. No step needs standing still. New check: progress runs without a player near. (R1, R4, R5)

# Batch 4: the filter hall's job
Backup `BackupR60.B4_Wash`.

### C2. A lamp panel instead of the order board
- **Solves** F3-02, F3-10 (G2). **Priority** 1. **Size** medium. **Place** `L3.06_Props.Hall.BedBoard`, Ref `BedBoard`, at (-25,-286.8,-80.7).
- **Model `F3FilterPanel`:** cream steel panel 6 x 3.6 with a line drawing of the six filters in two rows, as they lie in the hall. Each has a plate with its number and three small lamps: green `IN SERVICE`, red `WASH`, amber `WASHING`. One title plate `FILTERS`. Separate lamp parts named `Lamp_<n>_<Service|Wash|Washing>`.
- **Script:** the client sets the lamps from the attributes `Wash<n>` (`Service`, `Due`, `Washing`, `Black`). Filter 4 shows amber and red together until its stage, then blinks at 1 Hz (steady with Reduce Motion).
- **Remove** the attribute `BedOrder`, the board code in `FiltrationController` (line 195) and variant c of `F3Beats/Numbers`, which adds a line to the old board.
- **Accept:** from the stair foot a player can say which filters need washing. (R1, R5)

### C3. The backwash
- **Solves** F3-01, F3-02, F3-07, F3-09, F3-10, F3-14 (G1, H1, H2). **Priority** 1. **Size** large. **Scripts** `Level3Floor` (stage Beds), `Config.Level3`, `FiltrationController`, `Level3Checks`. **Place** five new tables.
- **What it is:** the one job every filter plant has. Shut the filter, blow air through the sand, wash it until the water runs clear, put it back.
- **Build it rough first.** Plain grey tables, the script, no art. Play it alone and with two people. Only then model the tables.
- **How many:** `Config.Level3.Wash.Count={2,2,3,4}`, indexed by the number of Alive players when the stage starts, clamped to 1 to 4. Filters are drawn from {1,2,3,5,6}: the first two always one on each side of the hall, then any. No order. Several players work at different filters at the same time. Two, not one, because a player must see a wash go right before one goes wrong.
- **Model `F3WashTable`,** five copies, one beside each stand except Filter 4: a waist-high cast desk 2.6 wide, 1.4 deep, 3.2 high, works green. On top two levers, `AIR` and `WASH`, a round pressure gauge, and an upright sight glass 1.6 high and .4 across with a pale enamel plate behind it. **No lamp in it:** it is read by torch, which is the floor's own rule. Two pipes go down into the floor and one into the basin wall. At most 5,000 triangles. Places: x -66 for filters 1 to 3 and +66 for 5 and 6, y -292.5, z = the stand's z + 6. All five spots are clear. Filter 4 is not washed, it is the one that floods.
- **Targets, one job each:** `BedStand<n>` (the wheel), `WashAir<n>`, `WashLever<n>`. Each is a plain `job` with its own `holdDuration`. All three read `self._wash[n].step` in `canUse` and move it on in `complete`. They set their own label and publish `EHWorkProgress` themselves: wheel 1 = shut and 0 = open, levers 1 = down and 0 = up. Do not use `stepJob` here: one target would need two jobs, and its progress cannot go back.

| `step` | Target, prompt | Felt hold | What the player sees and hears |
|---|---|---|---|
| 1 | Wheel, `SHUT FILTER 2` | 2.5 s | Pointer goes to SHUT, amber lamp |
| 2 | AIR, `BLOW AIR` | 3 s | A roar, spray jumps 2 studs over the basin wall, the glass turns brown |
| 3 | WASH, `START WASH` | .8 s | Water rushes. The glass goes from brown to clear in 5 to 8 s, drawn per filter |
| 4 | WASH, `STOP WASH` | .8 s | Press while the glass is clear. Too early: `Still dirty. Wash it again`, back to step 3 |
| 5 | Wheel, `OPEN FILTER 2` | 2.5 s | Pointer to OPEN, green lamp |

- **Server attributes on the floor model:** `Wash<n>` = `Due`, `Washing`, `Service` or `Black`. `WashStep<n>` = 1 to 5. `WashClearAt<n>` = server time when the glass is clear. Step 4 compares `self:_Now()` with it, .25 s of grace. The client draws lamps, glass and pointer from these three, so a late joiner sees the same.
- **The last one goes wrong:** one filter turns black, chosen once: at the first START WASH of a filter, when every other drawn filter has already had its first START WASH (or is back in `Service`). Store it in `self._blackFilter`. It never changes, also not when a wash is repeated. Its glass begins to clear, then black rises from below and leans towards the nearest lit torch, at the moment `WashClearAt` is reached. The prompt becomes `SHUT IT`. When it is stopped: `Wash<n>='Black'`, no step 5. If others are still in work, the bar says `Finish the other filter`. The stage ends when that one is black and every other drawn filter is back in `Service`. Then Filter 4 overflows as it does now. So the crew's own work causes the overflow.
- **Text:** `Beds='The filters are clogged. Wash the ones with a red lamp (%d/%d)'`. With one filter in work the bar adds the step: `Filter 2: blow air through the sand`, `Filter 2: light the glass, stop the wash when it runs clear`, `Filter 2: open the wheel again`. With two or more in work it shows only the count.
- **Prompts:** in `_Publish` enable a wheel, AIR or WASH only on stage Beds and only when `_wash[n].step` belongs to it. This replaces `_beds` there and in the debug command `Stage`. The client offers every enabled target, so a prompt that is only refused is not enough.
- **Outlines:** for every drawn filter only the next thing to touch. At the start also the panel.
- **What replaces the old order code:** `self._order` becomes `self._washSet` (drawn filters) and `_bedIdx-1` becomes the number done. It is read in `_Publish` (the Beds text and `BedsShut`), and in the debug commands `Stage`, `Order` and `State`: change all five places. `Bed<n>ShutAt` drives the water level and the bubbles in `FiltrationController:_Beds`: set it at step 1, clear it at step 5.
- **Edge cases:** no hunt can start here, Marty hunts only in Filter 4 and Power. A player leaves or goes down in the middle: the filter keeps its step and anyone can go on. Two players on one target: the first to land wins. The crew shrinks: filters still `Due` drop back to `Service` until the count fits, but never the last `Due` one while none has turned black. Colour-blind or no torch left: a white float in the glass sinks to a marked line as the water clears, and lamps differ by place.
- **Remove** the shuffle, `_WrongBed`, `Text.WrongBed`, the beat `BedWrong`.
- **Expected:** solo about 30 s of work and 250 studs of walking, against 4 s and 630 now.
- **Accept:** solo from panel to Filter 4 in 45 to 65 s. Two stand-ins work in parallel and finish in 65% of that or less. Both start the wash in the same second: one turns black, the other ends in `Service`, the stage ends. Stopping early costs one wash, never more. Leaving at every step leaves no dead state. Checks: count by crew (also with no player), parallel progress, early stop, last filter turns black. (R1, R4, R6)

# Batch 5: the bypass and the way out
Backup `BackupR60.B5_Bypass`.

### D1. The bypass chamber earns the ending
- **Solves** F3-04, F3-30, F3-31 (L1, L3, L4, L8). **Priority** 1. **Size** large. **Place** `L3.01_Shell.Chamber`, `L3.06_Props.Chamber`, `L3.15_R45.Booth`. **Script** `Level3Floor`, `Config.Level3`.
- **The room** is 24 wide (x -12 to 12), 44 long (z -126 to -170), 13 high, floor y -306.5. The ladder is at (0,-126.5), the booth in the corner x 4 to 12, z -134 to -126.
- **Model `F3BypassMain`:** a riveted main 5 studs across, along x from wall to wall at (0,-303.5,-155), with a wall collar at each end and two saddles. In the middle a large gate valve, 7 high, whose spindle runs to the wheel stand. A glass inspection port, 1.4 across, on the left at x -5, lit from behind. Rust runs below every flange. At most 14,000 triangles.
- **Behind the main** (z -158 to -170): a dark sump, floor 3 studs lower, a rail, one dripping pipe. It is seen, not walked: a collider closes it.
- **Stand and wheel:** the B4 pedestal at twice the width with a wheel 2.4 across. Post at (0,-306.5,-151), wheel towards the ladder at z -149.4, y -302.5. Refs `BypassStand` and `BypassWheel` move with it. The new wheel keeps the Ref `BypassWheelProp`, which a check needs, and the target's `SpinRef` names it. Repoint its outline link.
- **Walls:** keep the board-marked concrete, but turn its pattern so the boards run upright and use 4 studs per tile, so it no longer reads as a plank floor. The floor becomes `BW4_EpoxyConcrete` with a drain channel. A tide line of black at 1.5 studs.
- **The work:** 3 turns become 5 turns of 1.6 s each (`def.hold=1.1`), 8 s in all. The number stands in two places, set both to 5: `Step.Wheel.Turns` and `Work.BypassWheel`. After turn 2 and turn 4 the header drops by 15% (`_SetPressure`), once each, unless it is latched: the second player has to answer. The main groans louder each turn. The port goes from dry to rushing black at turn 5, the room shakes at amplitude .15, dust falls. Text `Wheel='Turn the bypass wheel (%d/5)'`.
- **Then** Marty behind the glass, unchanged: same line, no sting, no extra line. The bar stays empty and the ladder has no outline until `GreyFaceAt` + 5.5 s, when he has gone. Then show `Text.BypassOpen` and the ladder until the stage becomes Lift: call `_Publish` at that moment, because nothing else does.
- **The cue to turn round:** the booth is behind a player who stands at the wheel, and he stays 4 s. One second before `GreyFaceAt` the booth lamp comes on with a soft electric buzz from the booth. It is bright and warm enough to light the main in front of the player, with their own shadow in it. No other sound.
- **Edge cases:** solo, the header is latched and does not drop. The wheel turner goes down: turns are kept.
- **Accept:** from the ladder's foot the wheel, the valve and the main are in one view. The water's way can be explained from the room. Five turns with a stand-in at the pump finish with one answer to each drop. Marty is on screen when he speaks in 8 of 10 blind plays. (R1, R2, R4, R5)

### D2. The header console and the key
- **Solves** F3-40 (L1, G2). **Priority** 2. **Size** medium. **Place** `L3.06_Props.Mezzanine.HeaderConsole` (20,-279), `KeyHook` (-20,-280), Refs `HeaderPump`, `GaugeHeader`, `KeyHook`, `BypassKey`.
- **Model `F3HeaderConsole`:** a green works desk 4 wide, centred at x 19.8 (the hiding closet beside it begins at x 22.1), with a sloping top, one large pressure dial (`GaugeHeader`), a long pump handle at the right (Ref `HeaderLever`, one swing for each stroke), two pipes into the wall. The dead screen goes. No screen replaces it.
- **Model `F3KeyCabinet`:** a red steel cabinet 2 x 2.4 with an open door, five hooks, four empty with paper tags, the T key on the fifth, plate `BYPASS KEY`. A caged lamp above it, warm, range 12, no shadow.
- **Free the space:** move the machines within 6 studs of the desk. The closet `Closet_Mezz` stays.
- **Accept:** from the top of the stair a player finds both without the outline. (R1, R5)

### D3. The last water comes close enough to be seen
- **Solves** F3-19, part of F3-28 (G1). **Priority** 2. **Size** medium. **Scripts** `Level3Floor`, `F3ShiftChange` (client), `Config.Level3.ShiftChange`. Needs A6, D4.
- **Now:** after the cut the hall lamps die from the back, and each client draws a black sheet from the back wall (z -276) to z -124 in 18 s. The crew climbs out at z -126.5, two seconds from the stair, so nobody meets it. It hurts nothing and touches no torch.
- **New, server:** when `Beat_LightsDie` is stamped, `_ShiftStep` runs from `_Step` in both branches (Active and Completed). It keeps one number, the authored z of the front, and publishes it as `ShiftFront` 5 times a second. It starts at z -190, two seconds after the stamp, and stops at z -112, short of the stair foot, where it stamps `ShiftStoppedAt`. Speed 8 studs a second. While a standing player in the hall within 45 studs of the front has a lit torch it is 12. A lit torch behind the front, or within 3 studs of it, goes out through `self._water:Snuff(player)`. This counts only for players in the hall whose root is 0 to 7 studs above the hall floor: the chamber lies under the same place and must stay safe. `_water:Step` gives a torch back after 6 s without a reach near it, and it does not know this front. So each tick set `self._water:_State(player).clear=0` for everyone standing behind it.
- **The film code must stay alive:** in the Completed branch of `_Step` remove the early `_water:Stop()` (`_waterStopped`) and call `_water:Step(dt)` instead, or slowdown and haze freeze on a player who stands on film. `Stop` then runs only in `Floor:Stop()`, which clears every torch block before the next floor.
- **New, client:** the number `u`, which today comes from the client's own clock, comes from `ShiftFront`, eased. It also narrows the glow path, as now. The three knocks and the end of the effect use `ShiftStoppedAt` instead of `at+DELAY+RUN`.
- **Look:** the sheet stays one flat part, 292 wide, but in `SmoothPlastic` with the variant `BW3_BlackWater`, not `Glass`, which shines like the sky. Its front edge is a sixth mesh in the D4 kit, `FilmEdge`, 25 wide and 5 deep with a ragged front, 12 copies side by side. Three `FilmHead` fingers run 4 studs ahead of it towards the nearest lit torch.
- **What it asks of the player:** linger with the torch on and it is there about 7 s after it starts, with it off about 8 to 10. Walk and it never arrives. Nobody is hurt.
- **Words:** none. Marty's line on the landing is the warning. No radio line.
- **Edge cases:** nobody in the hall: it runs at 8 and stops. A late joiner reads `ShiftFront`. Reduce Motion: no change, it is slow.
- **Accept:** from the hatch, looking back, the water is in view within 4 s of the end of the cut. A stand-in who waits there with a lit torch loses it 4 to 8 s after the front starts. It does not come back while they stand in the water. One who walks at once never loses it. The torch works on the next floor. (R1, R4)

# Batch 6: surfaces and rooms
Backup `BackupR60.B6_Art`. Each item can be its own turn.

### E1. Wear where it belongs
- **Solves** F3-32, F3-39 (M3, M4). **Priority** 2. **Size** large, offline. The 34 kinds marked `fix`, `E1` in the audit's table.
- **How:** in Blender bake one colour, normal and roughness set per kind from its own shape: rain and rust runs below flanges and bands, chips on edges, a clean ring at hand height, dust on top, one or two stains that occur once. Base paint keeps today's colours. 1024 px, 2048 px for `F3BulkTank`, `F3Silo` and `F3TreatVessel`. Kinds with four copies or more get a second set.
- **Hall walls:** three bands: green gloss to 6 studs, a dark line, dirty cream above, then bare concrete from 24 studs. Downpipes every 50 studs. Texture tile of at least 16 studs.
- **Order:** first what stands within 15 studs of a job: bulk tanks, treatment vessels, day tanks, pressure vessels.
- **Accept:** in `hall_W`, `tanks` and `R59_shots/06` no mark appears twice on one object. (R1, R5)

### E2. Machines from the right decade
- **Solves** F3-38 (L1). **Priority** 3. **Size** small. Waits for Q5.
- **Remove** `F3RORack`, `F3UVSkid`, `F3VFDPanel`, `F3UPSCabinet`, `F3AnalyserRack`, `F3Turbidimeter`.
- **Fill the gaps** with models that stand on the floor already: `F3Chlorinator`, `BackwashPump`, `F3ControlCab`, `R45_CandleTurbidimeter`. Leave a gap where nothing is needed.
- **Accept:** no flat screen on the floor. No loose pipe end. (R2)

### E3. The fan and its starter
- **Solves** F3-35 (L2, M1). **Priority** 2. **Size** medium. `L3.00_Kept.Fan`, Ref `FanStarter` at (-199.1,-275.5,-50).
- **Starter:** a cast floor cabinet 2.4 x 4.6 x 1.4 with a door, `GaugeFan` in its upper third, a primer pump handle at the left (`LeverRef`), a green START knob and one red pilot lamp in a brass ring. Stands on the floor beside the fan with its back 0.1 from the west wall (x -199.7), centre at (-198.9,-280,-50), front to the room (+x).
- **Fan:** six blades with a real twist, a cast hub, a wire guard, housing at 256 px per stud. Keep the names `FanRotor` and `FanHousing` and the axis.
- **Accept:** from the door the starter is found before the scenery machines. Handle moves with each stroke. (R1)

### E4. Small things
- **Solves** F3-33, F3-37 and the rows marked `E4`. **Priority** 3. **Size** medium.

| Object | Change |
|---|---|
| Hiding closets (8) | One look of their own: a tall green locker, louvred door ajar, a coat hook inside. No other cabinet on the floor looks like it |
| `F3WallPhone` | A black wall telephone with a handset on a hook and a cord |
| `F3GaugeBoard` | Three faces with scale and needle, needles tremble by 1 degree |
| `F3EyewashWall` | A bowl with two nozzles, a green plate |
| `F3HoseReel` | A hose on the drum with a brass nozzle |
| Ducts | Folded steel with standing seams, no diamond pattern |
| Bypass hatch | A raised kerb .5 high, a hinged steel lid standing open, a yellow edge, one caged lamp. Hole and ladder unchanged |
| Hatch lamp post, bulb poles | A steel channel post with a base plate and cable |
| Site office | A desk with a chair, coat, mug, a shift board and one lamp, inside a glazed partition 24 x 18 at the door side. The rest stays as store |
| Lab | A second bench row across the middle, with the R45 instruments spread over both |

- **Accept:** gap script clean, no walk path narrower than 5 studs. (R2, R4)

### E5. Fewer triangles
- **Solves** F3-42. **Priority** 2. **Size** small. `ScrubberDuct.Flange` (253 copies, 1,008 triangles): 160. `HangerClamp` 692: 120. `HangerPlate` 448: 80. Carboys 6,000 to 8,000 a rack: 1,800. `F3WallPhone` 4,968: 900. Extinguisher cradle 2,442: 400.
- **Accept:** below 2.1 million drawn. No visible change at 6 studs. Frame rate before and after from the standing test of `R61_frame_rate_and_room_light.md`. (R1, R3)

### F1. Signs
- **Solves** F3-37 in part (G2). **Priority** 2. Waits for Q6. Follow `R59_floor3_signs.md` for the option Chinmay picks.
- **Do it after B4, C2 and E4.** Those give each place its own plate and light, so the big boards can go without losing anyone.
- `F3Beats/Numbers` finds its boards by their exact words. Keep `FILTER 4` and `FILTER 6` word for word, or change its lookup to Refs in the same commit.
- **Accept:** a first-time player finds each place with signs and outlines. No sign says what to do. (R1, R5)

# Not planned, on purpose
- **The wait before the first outline in dosing (F3-11).** It is the lesson. A5 gives the bar a line for it. Watch it in the first playtest.
- **No new room and no new monster.** The floor has enough space.
- **The dosing lesson, the landing talk and the booth stay as they are.** The council named each of them as the thing not to touch.
- **A job for a fourth player at Filter 4 and the breakers.** Two sides at the breakers and up to four filters in the wash already share most of the work.
- **Light and shader changes.** They belong to `R61_frame_rate_and_room_light.md`.
- **Hats.** Ryan has a rail of his own waiting.

# Known gaps in this plan
- A builder who had read nothing else checked eight items against the scripts: A2, A6, B4, C1, C3, D1, D3, D4. A2 passed at once, A6 and B4 passed after a fix. For C1, C3, D1, D3 and D4 every fault found was fixed, but nobody checked them a third time. The other items had only the author's own check. Read each item's scripts before you build it.
- Every new position for B1, B4, B5, C2, C3, D1, D2 and E3 was tested against all parts of the floor on 23 December, in Studio and in the exported part list. All are clear once the old object they replace is gone. Test again before placing: the floor may have changed.
- Nobody has watched the floor in Play since v1861. Before batch 1, walk it once and time it.
- The numbers in C3, D1 and D3 are worked out, not played. Each has a test that decides.
- The bottle in the hand (B1) is the first held object of its kind on this floor. If it fights with the torch, show it only while the torch is off.
