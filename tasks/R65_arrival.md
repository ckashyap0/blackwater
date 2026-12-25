# R65 arrival: second skip button, black shades (24 December, evening)

Session "arrival", branch `claude/r65-arrival-aec296`. Nothing in Studio is changed, saved or published until this file says so.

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
- In one test the walls and ceiling were fully lit up close as well, so it depends on lamp shadows or on what happened before. Not settled.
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
- Wording must go to the lead for a yes.

## 3. Tools (this branch)
- `tools/studio/r65/logger.luau`: run in Play on the Client. Logs the button into `workspace.R65Skip` and everything that can darken the view into `workspace.R65Dark`.
- `tools/studio/r65/walk.py`: walks the character along a line and takes pictures.
- Get past the opening drive: set `ArrivalSkipAt` and `ArrivalForceSkipAt` on `Runtime...SurfaceYard` (Server) to `workspace:GetServerTimeNow()`. The running yard sits 82 studs lower than the one in Edit.
- The ride: `ElevatorDebug:Invoke("SkipIntro")` once.

## 4. Traps
- The live `ElevatorService` (99,624 characters) and `AtmosphereController` (57,143) are ahead of git. Edit the live text, never push the git file.
- Stand-in crew: the server writes `SkipVotes` and `SkipCrew` only when they change, so values set on the client's own copy of the cabin stay.
