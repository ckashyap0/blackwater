# R65 arrival: second skip button, black shades (24 December, evening)

Session "arrival", branch `claude/r65-arrival-aec296`. State: section 7 (newest). Sections 5 and 6 are history.

## 1. Black shades when you walk in from the rain

### Cause 1, proven: an old floor overlay is drawn over the new floor
- `SurfaceYard.01_Ground.ShaftHallFloor` (old floor, top 102.168) still carries six opaque, dark `Texture` children named `c56Surface`.
- The new slabs `15_ShaftHall.ShaftHallKit.SH_SlabA`, `SH_SlabB`, `SH_SlabC` lie on it, top 102.185. That is .017 studs above.
- Roblox draws overlays (Texture, Decal) with a small depth advantage. Close up the slabs win. From about 19 studs on, the dark overlay wins.
- So a hard, straight, black edge crosses the floor about 19 studs ahead of you. It moves with the camera.
- Proof: with only this overlay hidden, the edge is gone and the floor stays lit to the lift.
- Hiding the part does NOT hide its overlay. Set the Texture itself.
- Fix, not made yet: `Transparency = 1` on the overlays of `ShaftHallFloor`, old value in an attribute, copy in `ServerStorage.BackupR65`. 01_Ground belongs to yard, 15_ShaftHall to inside: tell both and the lead.
- Still to do: look for the same fault elsewhere (a part with a Texture or Decal, another surface less than about .1 studs above it), first in the gatehouse and the other buildings you can enter.

### Cause 2, open: walls and ceiling of the hall go black near the lift
- From outside (z -74) the back wall is evenly lit. Inside (z -56 and closer) it is black with two oval pools of light. The ceiling is black too.
- In one test the walls and ceiling were fully lit up close as well, and nobody knows why yet. Lamp shadows are NOT the cause (section 5).
- `LightingTiersController` (Ryan's agent's file tonight) gives shadows to the 6 lamps nearest the camera and takes them away again. The 9 hall lamps are authored with shadows on. One hall lamp gained its shadow while the character walked in (log: 52.96 s).
- Tests that set `Light.Shadows` by hand every frame are not reliable: the controller writes the same property every .25 s. Use `workspace.BWForceTier` (3 = no lamp shadows, 1 = normal) and wait 2 to 3 s.

### Not the cause (tested in Play)
Rain streaks and splashes, haze (`Atmosphere`), sun shadow (`GlobalShadows`), mist, `FocusEdge`, `F4Dust`, camera parts, black screens in PlayerGui, colour effects. Neither rain script draws anything black.

## 2. Second skip button: what is wrong (read in the live scripts)
- The client always writes `0 / 1 voted`, also for one player.
- The crew count starts at 0 on the server and is filled a frame later, so a crew of 4 sees `0 / 1`, then `0 / 4`, with a cross-fade each time.
- Pressing it changes the words (`Skip`, `Voted to skip`), and the tally cross-fades again while the button is already fading out.
- Flash: the voted words are drawn 35% see-through, but only while the button is fully visible. The moment the fade starts they jump back to full brightness.
- `SkipDeadline` ("Skipping in 3") is dead code: the server never sets it any more.

### Design
- One label, one key chip. No tally label.
- Alone: `Skip`. One press: the button fades out once, words unchanged.
- Crew, nobody voted: `Skip`. From the first vote on: `1 of 4 want to skip`. Everyone voted: the button fades out with the last words it showed.
- Never shows 0. Changes at most once per vote, join or leave. Your own vote shows as one steady, dimmer look.
- Wording agreed by the lead (24 December, 9:06 PM).

## 3. Tools (this branch)
- `tools/studio/r65/logger.luau`: run in Play on the Client. Logs the button into `workspace.R65Skip` and everything that can darken the view into `workspace.R65Dark`.
- `tools/studio/r65/walk.py`: walks the character along a line and takes pictures.
- Get past the opening drive: set `ArrivalSkipAt` and `ArrivalForceSkipAt` on `Runtime...SurfaceYard` (Server) to `workspace:GetServerTimeNow()`. The running yard sits 82 studs lower than the one in Edit.
- The ride: `ElevatorDebug:Invoke("SkipIntro")` once.

## 4. Traps
- The live `ElevatorService` (99,624 characters) and `AtmosphereController` (57,143) are ahead of git. Edit the live text, never push the git file.
- Stand-in crew: the server writes `SkipVotes` and `SkipCrew` only when they change, so values set on the client's own copy of the cabin stay.

## 5. State at the pause (24 December, 9:10 PM, 5-hour usage 75%, resets 12:20 AM)
Nothing in Studio is changed. Game is in Edit mode, nothing saved. The Studio turn is given back.

**Log of the button before the fix** (one ride, crew of 4 played by setting the numbers on the client):
- Alone: `Skip | 0 / 1 voted` from the first moment.
- Each change of votes or crew: the tally fades out to nothing and back in, .3 s (`0 / 1` > `0 / 4` > `1 / 4` > `2 / 4` > `2 / 3` > `0 / 1`).
- Press: `Voted to skip` at .7, jumps to 1.0, then fades. In the middle of that fade the tally changes from `0 / 1` to `1 / 1`.

**Walls and ceiling (cause 2):** dark near the lift with lamp shadows off as well (`BWForceTier` 3 and 1, 2.6 s wait, wall brightness 4.2 to 5.5 each time). No lamp near the hall changes in 25 s. The two bright readings (18) are not explained. Look again after the floor fix, by walking in.

**Wording** agreed by the lead: alone `Skip`, crew `1 of 4 want to skip`.

**Selene:** the one error in `skip_patch.py`'s results (`if_same_then_else`) is already in the live scripts, so it is not ours.

### Next steps
1. Take the turn. Pull both live scripts again: `python tools/studio/r65/pull.py DIR StarterPlayer.StarterPlayerScripts.GameClient.Controllers.ArrivalController ServerScriptService.GameServer.Services.ElevatorService`
2. `python tools/studio/r65/skip_patch.py check DIR`, then `apply DIR`. It makes the backup in `ServerStorage.BackupR65` and stops if any text does not match once.
3. Floor: back up the six `c56Surface` textures of `SurfaceYard.01_Ground.ShaftHallFloor`, set Transparency 1, old value in attribute `R65Was`. Then run `ServerStorage.ArtTools.WarmHolders.Build()` in Edit (Ryan's agent asks for it after art changes), and search the other buildings for the same fault (section 1); yard has `tools/studio/r65/slab_gap.luau` on main for slabs that lie too close.
4. Play: `run.py Server=wake.luau Client=logger.luau`, walk in with `walk.py` through the front (1.5,-78 to 1.5,-30), the west and east side openings (z -34, x -24 and x 39) and the gatehouse. Then the ride alone with and without a press, crew numbers of 2 and 4, a leaver, a late vote.
5. NOT covered yet by anything: phone size, controller, late join, ten times in and out, the server side with stand-in players (test `SkipIntro` and `_SkipTally` on a clone of the module with a fake run).
6. code-review skill on the server change, then copy the live text of both scripts into git (git is behind on ElevatorService), save the place, report to the lead. Codex owes a second review from 27 December.

## 6. Lead's answer, 24 December 9:08 PM (not started: usage 77%, motion has Studio)
Both fixes are agreed. Do these on top of the steps above:
1. BEFORE hiding anything, in Edit: list every old floor or ground part whose overlays lie just under a newer surface, with the gap (gatehouse, 02 to 05, 15, car park). Same cause: hide those overlays too, same backup, names in this note. Start from yard's ground scan (`tools/studio/r65/slab_gap.luau` and `tasks/R65_yard.md` on main). That scan only knows parts named Ground, Slab or Apron and centres that lie inside the big part, so widen it for the buildings.
2. AFTER: walk in from the rain through each entrance again, also at phone screen size, to prove the edge is gone.
3. Walls and ceiling (cause 2) get ONE more playtest. Log, against distance to the lift and the roof test: Ambient, OutdoorAmbient, ExposureCompensation, ColorCorrection (AtmosphereController), and Enabled, Brightness and Range of the hall's own lamps (LightingTiersController or the arrival code may switch them). LightingTiersController is read only. No cause found: write down what is ruled out, send the lead two pictures, finish the rest.
The lead tells yard and inside about the floor.

## 7. State, 24 December 10:27 PM (Game v1992 saved, NOT published)
**Done**
- Skip button in Studio and git (v1991). Server count: 23 of 23 checks with made-up crews (`skip_server.luau`). Ride alone with a double press, and a made-up crew of 1 to 4 on the client (vote, join, leave, a late vote): one change of words per event, never a 0, one fade in, one fade out. Logs: `r65_pictures/skip_alone.txt`, `skip_crew2.txt`, `crew.jpg`.
- Second fault found on the way: `_FadeGui` kept each label's own opacity in a weak table. A memory clean-up lost it in the middle of a fade, so a label jumped (chip .7 to .4). The table is not weak any more.
- Floor (v1992): the six overlays of `ShaftHallFloor` are hidden (`floor_overlay.luau`, old value in `R65Was`, copy in `BackupR65`). Walk in through the front, 12 pictures, no edge: `r65_pictures/walk_in_after.jpg`.
- `WarmHolders.Build()` NOT run: nothing new has to load, and it rewrites the pack list motion works on.

**Dark walls and ceiling: cause found, NOT fixed**
- It is the graphics level. Same camera, same lamps, stepped through: level 4, 7, 10, 12 = lit (ceiling 33, crates 44). Level 14, 16, 18, 21 = black (ceiling 5, crates 0.1). Picture `r65_pictures/hall_graphics_level.jpg`, tool `hall_series.py`.
- On Automatic the level moves with the frame rate, so the hall can go dark in one step while you stand in it. Chinmay's own Roblox player is set to the top level, so there the hall is dark all the time.
- Ruled out: ambient, outdoor ambient, exposure, colour effects and haze (outdoor values forced inside: no change), the hall lamps' Enabled, Brightness and Shadows (no change logged between a lit and a dark picture 2 s apart).
- Likely reason [UNCLEAR]: at low levels Roblox draws lamps roughly and their light spills on walls and ceiling. At high levels only the narrow cones show.
- Proposed fix, needs an owner (inside or motion): a soft fill without shadows in the hall, judged at level 10 AND 21.

**My mistake, to undo (NOT first any more, see section 8):** the level test changed Studio's saved graphics setting on this PC from Automatic to 10 (level 21). A script may not set it back. Undo: in a playtest Esc, Settings, Graphics Mode, Automatic. Until then frame times in Studio are measured at the top level.

**Open**
1. The setting above. Then never set `Rendering.QualityLevel` in Play without a way back.
2. Wider floor scan (gatehouse, 02 to 05, 15, car park). Yard ground is done by yard: nothing else there.
3. Side openings, gatehouse, ten times in and out, phone screen size, controller, late join.
4. In the walk the rain streaks still showed at z -58, inside the front opening, and the character stood still there from 7.8 s on. Not explained. Look at `Utilities.Rain` and at what blocks the way.
5. code-review skill on the server change (not run, usage). Codex from 27 December.

## 8. Lead's order for after the reset (24 December, evening). Paused until the watchdog wakes this session
0. Studio's graphics mode stays at the top level until `drive` has recorded again AND released the turn: its "before" run was made at that level. Check `turn.py status` and drive's note first.
1. Then graphics mode back to Automatic (section 7).
2. The dark hall walls: arrival fixes them itself. Details at the end of `tasks/R65_drive_loading_yard.md` on main, read them first.
3. Side doors. 4. Phone size. 5. Code review of the server change.
Then the rest of "Open" in section 7 (wider floor scan, rain at the front opening, ten times in and out, controller, late join).

## 9. After the reset (25 December, 12:35 AM)
- Floor scan done (`overlay_scan.luau`, whole yard with buildings and gatehouse): no other old floor under a newer surface.
- Hall lamps at the top level, one group on at a time (`hall_groups.py`, level untouched): of 67 on the floor, 54 come from the two lamps of `02_ShaftHeadHouse.Lamps` outside, shining through the roof. The hall's nine lamps add little. Everything outside a cone is pure black: there is no fill light.
- To prove next: the same test at level 10. If that leak lights walls and ceiling there, stop the leak, then light the hall with its own lamps and a soft fill. The lead was asked about 02 before any change.
- Code review of the skip done. `FloorReadyGate` (used by ElevatorService, Ryan's agent) was missing in git: live text pulled.
- In the Studio line. The graphics level stays 21 until drive has released.

### Lead's answers (25 December, 12:35 AM)
- arrival goes right after drive, before motion, yard and inside. If one of them has the turn then, ask it to hand over and point to the lead's message. Never take it while they play.
- The two lamps in `02_ShaftHeadHouse.Lamps` may change (those two only, backup in `BackupR65`), once level 10 confirms the leak. Conditions:
  1. Range, angle and direction, so the light ends at the roof. Not Shadows: LightingTiersController owns that property.
  2. The front looks the same from the yard: one picture before and after from the walk, at level 21 and level 10.
  3. The hall: own lamps plus a soft fill only as strong as needed. Dim, warm, dark corners, pools fading into dark. Walls and roof readable, not bright.
  4. Same look at levels 3, 10, 14, 21, no measurable cost.
  5. Send the lead the hall at 10 and 21 side by side BEFORE saving.

### Order in the next Studio turn
1. Check drive has recorded and released. `ride.py start`, then `hall_groups.py OUT 21 10` (steps to level 10, ends at 21).
2. Design the lamps in Play on the client first (nothing in the place), all four levels, pictures to the lead.
3. After the lead's yes: Edit with backup, `ride.py`, front pictures, save.
4. Graphics mode back to Automatic at the very end of the level tests, by hand in the Play menu (Esc, Settings, Graphics Mode), then read `SavedQualityLevel` in Edit: it must say Automatic. Tell motion.
5. Side doors (z -34, x -24 and x 39), gatehouse, phone size.
- Told `inside` (12:40 AM, provisional): seven lamps stay in place, light at y 117.45 under a rim at 117.5, their new shade with CastShadow off. `inside` touches no light and waits for my final numbers (positions, count, angle, range, CastShadow): send them with the "done" report, and before saving if a lamp moves.
- From drive (12:45 AM): a CanvasGroup under a ScreenGui with ZIndexBehavior Global ignores GroupTransparency on screen. The ride's skip button is not hit by the script: `_FadeGui` fades text, background and strokes one by one and never touches GroupTransparency. Still take one picture in the middle of its fade in the next ride (`IntroHud`), because so far only the script's numbers prove the fade.

## 10. State at Game v2001 (25 December, 1:40 AM), saved, NOT published
**READ SECTION 11 FIRST: the cause given here (roof decks with CastShadow off), the three fill positions and "the white patch is gone" are WRONG or old. `hall_light_trial.jpg` was taken in a trial, not from the saved place.**
- **Hall light installed** (`hall_light_install.luau`, picture `r65_pictures/hall_light_trial.jpg`). Cause proved: the hall's roof decks have CastShadow off, so the two lamps on the head house front lit the hall through the roof (62 of 86 on the floor at level 10, 54 of 67 at level 21).
  - Head house lamps (2): range 60 to 20. Hall lamps (7): same places, brightness 1.8 to 4, range 34 to 26, angle 115 to 95. Floods unchanged.
  - Three fills without shadows, `LightAnchors.FillLight`, rgb 255,180,110: (-20,113,-34) b1.35 r31, (3,114,-32) b1.5 r30, (25,113,-34) b1.5 r31. Not at x -10 to -14: that mirrors in the lift door's metal columns (the bright patch the lead saw).
  - Mean brightness, view to the lift, levels 3/10/14/21: before 23/24/7/6, now 48/47/25/22. 3 and 10 stay about twice as bright as 14 and 21.
  - Undo: `R65Was*` attributes on each light, clones in `ServerStorage.BackupR65` (HallLightAnchors, HeadHouseLamps).
- **Rain** (`Utilities.Rain`, 9,123 chars, git = live, backup `BackupR65.Rain`): sheet and splashes stay outside the hall's roof edge. Front entrance 10 times in and out: 0 frames of rain over the hall. Picture `r65_pictures/rain_in_hall_before_after.jpg`.
- **Side doors** can never be entered: fixed walls `RoadBarriers.HallWest` and `HallEast`. `EntryBarrier` also shuts the front until the gate has closed: that stopped the character at z -58.
- **Gatehouse:** walked up to, no rain or shadow fault. **Skip fade:** seen on screen, `r65_pictures/skip_mid_fade.jpg`.
- **Studio's graphics mode is Automatic again** (saved value read back in Edit).
- NOT tested: phone size, controller, a real crew, late join, other rooms with the same lamps, a light patch on the ground outside the west door (seen faintly at level 21 with an earlier version), published game. Codex review of the vote from 27 December.

### Corrections to section 10 and next steps (1:50 AM, usage 79%, stopped)
- **The final fill strengths were never walked from the saved place.** `hall_light_trial.jpg` and the numbers 48/47/25/22 come from the same values set on the client in Play, minutes before they were written into Edit and saved. Read back in Edit before the save, not played after it.
- **Views checked with the final values:** only "to lift" and "roof" (levels 3, 10, 14, 21). West side, lift door from the side and the front from the yard were last seen with slightly stronger fills (1.6/1.8/1.8, levels 10 and 21) or with version J.
- **Lift door post:** at level 21, seen from the middle of the hall, both posts read alike. The white patch of version H is gone.
- **Level 10 is as flat as in version H:** 47 against 48 to the lift. Each fill is weaker than H's 1.8 (1.35, 1.5, 1.5), but there are three. At level 21 the hall is darker than H (22 against 29), so weaker fills would cost the roof there: left as it is, as the lead allowed.
- **Next, with a Studio turn (about 10 min):** 1. walk the saved light at 10 and 21, all five views, then graphics mode back to Automatic by hand (Esc, Settings, Graphics Mode) and read it back with `q2.luau` in Edit. 2. Second skip button at phone size. 3. Ground outside the west door at 21. 4. Other rooms with the same lamps.

## 11. Final state, Game v2005 (25 December, 6:05 AM), saved, NOT published. Replaces section 10 where they differ
### Hall light
- **Three fills now** (PointLight, no shadows, rgb 255,180,110, `15_ShaftHall.ShaftHallKit.LightAnchors.FillLight`): (-20,114,-19) b1.35 r33, (3,114,-31) b1.9 r25, (27,114,-19) b1.5 r35. Seven hall lamps (Brightness 4, Range 26, Angle 95) and the two head house lamps (Range 20) as before. Installer `hall_light_install.luau`, values `hall_light.json`.
- **Why they moved:** the white patch on the lift door posts was NOT gone in v2001. It showed at level 21 from other spots on the way in: up to 158 of 255 on the left post. The posts (x 9 and -9) are metal and mirror a light that stands to the side of the door. Now 65 at most from the two spots measured in the saved place (34 and 24 studs before the door line), and none seen in the walk.
- A first new version (v2002) put a white patch in the front entrance's posts, seen from the yard. The middle fill's range now ends before them (v2003).
- **Seen from the saved place:** walked through the front to the lift at levels 21 and 10 with the entrance barriers opened by script (they open by themselves when the gate has closed), pictures `r65_pictures/hall_saved_final.jpg`. Mean brightness at 21 / 10: to the lift 23 / 51, roof 22 / 45. Level 3 looks like 10, level 14 like 21. Frame rate not measured.
- **Price of the fix:** at level 21 the far part of the west wall (doors at x 30 and more) is darker than in v2001 (west view 20, was 23 to 28). Floor, lift wall and roof stay readable.
- **Crane underside** (asked by the lead, `r65_pictures/crane_saved.jpg`, saved place v2003): at 10 beam and underside read orange. At 21 the underside is a dull rust brown, brightest near the middle, and the side that faces the entrance is almost black, so the plate SWL 10 TONNE cannot be read when walking in. No white patch on it. For the new crane: its shape at 21 is carried by the lower flange.

### The real cause of the old dark hall and of light through the roof (read in Play with `lamp_shadows.luau`)
- The roof decks (`15_ShaftHall.Roof.Deck`) DO cast shadows. I wrote the opposite without reading it.
- `LightingTiersController` keeps shadows only for a few near lamps. In the hall: 0 of 2 head house lamps, 4 of 7 hall lamps. A lamp that lost its shadow shines through roof and walls. Only its range stops it.
- 156 of the 598 lamps in the place are saved with Shadows on, so all of them can lose their shadow this way. **For motion:** a lamp in the shadow list is not blocked by a wall unless it is among the near ones, so "a lamp cannot reach it" must come from range and direction. **For inside:** the CastShadow line in `tasks/R65_inside.md` came from me and is wrong.
- **Floor 3's nine work lamps** (`f3_worklamps.luau`, `f3_behind_walls.luau`, numbers in Edit, NOT looked at in Play): weak (b1.6, r23). Three point at the hall's north wall 10 studs away. Behind it is empty space with no floor to walk on. (-99,-286,-88) and (101,-286,-88) point down into it: nothing to fix. (-31,-286,-87) points slightly up, and the floor of the room above starts 2 studs over its beam: a faint light from below is possible there, for floor3 to look at.

### Second skip button
- Phone size with Studio's device simulator (`phone_skip.py`, iPhone 16 and Samsung Galaxy A16, picture `r65_pictures/skip_phone.jpg`, taken in Play just before the save of v2005): "Skip" and "1 of 4 want to skip" fit, no SPACE chip on touch, nothing that takes touches lies over it.
- Found and fixed (`skip_outline.luau`, copy of the screen in `BackupR65.IntroHud`): the grey text was hard to read on the pale door sill, so it has a thin dark outline; the button was 22 px tall on a phone, now 36.
- On a PC the camera locks the mouse during the ride, so a click cannot reach the button. SPACE works (vote counted, ride skipped, with the new size). That is how the camera script works; nothing changed there.
- **NOT tested: a real tap.** The test tool puts every tap at the same wrong spot, whatever place it is given.

### Studio when the turn was released (6:05 AM)
Play stopped, graphics mode Automatic (read back in Edit), device simulator off, no test parts, saved v2005. v2004 is not a save of this session. The turn took 38 minutes instead of 10.

### Still open
Controller, real tap on a phone, real crew, late join, published game. Codex review of the skip vote from 27 December.

## 12. Paused at 91% usage (25 December, 8:05 AM). One job left: the skip button on touch screens
- **NOT in Studio.** The turn came at 8:02 AM and was given back at 8:03 AM: the 5-hour limit stood at 91%, my stop line is 75%. Nothing was changed, played or saved. This session is on the resume list (reset 10:20 AM).
- **Lead's order:** touch screens only. Letters at least 16 px, the crew line too. A quiet dark, rounded, centred plate like the first skip button's key plate. Touch area at least 44 px high, clear of the lift door's edge, the jump button and the stick. Nothing changes on a PC. Picture from the saved place.
- **Written, and checked at 8:03 AM against the live script (it fits, 44,902 characters after the change):** `tools/studio/r65/skip_touch.py`. Git's `ArrivalController.luau` already has the change, so git is AHEAD of Studio in that file.

### Exact next steps
1. `python C:/Users/chinm/blackwater/tools/studio/turn.py status`, then `join` or `take` as `arrival`. Announce 15 minutes.
2. In Edit: `python tools/studio/r65/skip_touch.py check`, then `apply`.
3. Play. `python tools/studio/r65/phone_skip.py OUTDIR "iPhone 16" "Samsung Galaxy A16"`. Look at the four pictures: the capital S must be 16 px high or more (change `text` in `LOOK` if not), the plate must clear the door edge, and no line may say OVER THE BUTTON. The part of this tool that prints plate, touch area and neighbours has not run in Play yet.
4. Same Play or a new one, simulator off: on a PC the SPACE chip and "Skip" look as before, and one press of SPACE counts as a vote.
5. Stop Play, save, Play again, take the two phone pictures from the saved place, replace `tasks/r65_pictures/skip_phone.jpg` (it shows the old look).
6. Stop Play. `python tools/studio/r65/graphics_auto.py read` must say Automatic three times. Release the turn.
7. Send [drive](local_61105aaa-bb4d-46f3-9b8d-39b09deb4331) the final numbers: it puts the same plate on the first skip button after me. Until then they are 48 high, text 30, corner 6, padding 20, colour of the key plate, text 200,200,200, button 300 x 64 on touch.
