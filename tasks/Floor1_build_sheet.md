# Floor 1 build sheet (Level1, the main valve, and the ending)

Design: vault `Floors/Floor 1.md`. Scripts on branch `claude/floor1-ending-cf5290`: `Config/Level1.luau`, `Floors/Level1Floor.luau`, `Config.Cinematics.Level1`, `Development/Level1Checks.luau`, and small edits to `ElevatorService` (routing, `L1:` debug, and `Escape(player, bonus)` paying the ending bonus to exactly the crew it accepts), `BlackWaterController` (draws reaches on Level1 too) and `DebugCommands` (suite). The scripts work in any Studio as soon as the parts below exist. Nothing was built in Studio by this session.

Who builds it: the integrator session (the only one that writes to Studio). Back up the placeholder first: `ServerStorage.BackupFloor1.Level1_Placeholder`.

## 0. What is there now (read on 2026-12-11, Game place, Edit)

`Workspace.BlackwaterAuthoring.Level1`: 24 descendants, a 36x16x34 grey room at authoring pivot (410, 19.5, -24), 410 studs to +X of its in-game spot. Anchors: `ElevatorDock` (410, 20, -8), `PlayerRecovery` (410, 23, -14), `ObjectivePanel` (401, 24, -38.9), `ObjectiveRecovery` (410, 21, -20), `FloorBounds` 36x16x34. No `EncounterId`. It runs on `TemporaryFloor` today.

## 1. Model attributes

| Attribute | Value |
|---|---|
| `EncounterId` | `Level1` (this is what routes the floor to `Level1Floor`) |
| `FloorNumber` | `1` (keep) |
| `ManagedBy` | `ElevatorHorror` (keep) |
| `Sector` | `MainValve` |
| `Note` | keep the authoring-offset note |

Keep the authoring offset. Keep `ElevatorDock` on the lift door. Grow `FloorBounds` to cover everything below, the end room included (the town set and camera markers may sit outside it).

## 2. Layout

Offsets below are from `ElevatorDock`, in studs. +X is to the right as you step out of the lift, -Z is away from the lift, +Y is up. The floor level is the dock's Y minus 0.5.

| Area | Folder | Centre (x, y, z) | Size (x, y, z) | What it is |
|---|---|---|---|---|
| Landing | `01_Structure.Landing` | 0, 0, -14 | 24, 14, 20 | Flooded concrete landing out of the lift. Marty's clipboard lies face down by the door (prop, no job). |
| Sump gallery | `01_Structure.Sump` | -30, -2, -30 | 20, 12, 24 | Down 2 steps on the left. Two sump pumps on plinths. |
| Feed gallery | `01_Structure.Feed` | 30, 0, -34 | 16, 10, 40 | A narrow dark walkway on the right with grating over a drain channel. Two breaker cabinets at the far end. The black water lives here. |
| Valve hall | `01_Structure.ValveHall` | 0, 4, -80 | 60, 30, 50 | The big room. The main valve stands in the middle on a low plinth in a shallow pool. The town main leaves through the back wall as a 6-stud pipe with a sight glass. |
| Pod bay | `01_Structure.PodBay` | 0, 0, -118 | 20, 16, 18 | Through a door behind the valve. A 1990s escape pod (a lift-like capsule on rails going up a shaft). |
| Overflow shaft | `01_Structure.Shaft` | -38, 14, -96 | 12, 46, 12 | On the left wall of the valve hall: stairs only (no ladder: phones and crowds) climbing 40 studs to a grated hatch. Ending B's way out. |
| End room | `01_Structure.EndRoom` | 0, -30, 40 | 12, 10, 12 | A sealed box under the landing, never visible. The crew is set down here in the black of the last fade before the run ends. Must be inside `FloorBounds`. |
| Town set | `13_Town` | far away, e.g. 0, 260, -900 | about 600 x 120 x 600 | Sealed off from the floor: nobody can see it except through the end cuts. See section 6. |

## 3. Refs the script reads

Every entry is a part with attribute `Ref` set to the name (a `Model` is fine where noted). `Level1Checks` lists any that are missing.

### Anchors (FloorContract)
| Ref | Notes |
|---|---|
| `ElevatorDock` | keep |
| `PlayerRecovery` | on the landing floor, raycast ground |
| `ObjectiveRecovery` | on the landing floor, raycast ground |
| `FloorBounds` | grow to cover the whole floor and the end room |
| `ObjectivePanel` | MOVE into the end room, 1 stud above its floor, invisible, CanCollide false. `context.Escape` counts the living crew within 8 studs of it. |

### Jobs (plain holds, `Config.Level1.Work`)
| Ref | Where | Prop |
|---|---|---|
| `SumpPump1`, `SumpPump2` | sump gallery plinths, 6 studs apart | the pump's start handle (small: the script adds `EHAimAssist` .8) |
| `PodFeed1`, `PodFeed2` | far end of the feed gallery, one each side | breaker handles on two grey cabinets labelled `POD FEED A` / `POD FEED B` |
| `MainWheelA`, `MainWheelB` | the two handwheels on opposite sides of the main valve, 24 studs apart (interaction range is 8, so 14 would let one person reach both; the script also refuses one person on both wheels when 2+ crew) | 4-stud red handwheels; label plates `A` / `B` |
| `Isolator` | the valve hall's right wall, 20 studs from the valve, in clear view of both wheels | a big red pull handle in a yellow box `MAIN ISOLATOR` (no warning on the box: the warning lives in the 1974 tape and on the notice below) |

### Zones and marks (invisible, CanCollide false, CanQuery false)
| Ref | Size | Where |
|---|---|---|
| `ValveHallZone` | the valve hall floor area, 8 high | the reveal starts when the crew is in it |
| `PodZone` | the pod's cabin | ending A ends when the crew is in it |
| `ShaftExitZone` | 10x8x10 at the top of the overflow shaft, above the hatch | ending B ends when the crew is in it |
| `ClimbCheckpoint` | a 1-stud part on a shaft landing ABOVE flood stage 6 (11.5 studs), so a push-back never sets the crew in the water, LookVector up the stairs | where the push-back sets the crew down |
| `MainValve` | the valve body | task bar target in Valve |
| `ValveLampSwitch` | small switch on the valve hall wall 10 studs from the valve | job `L1ValveLamp` (role for players 3 and 4): lights `ValveLure` and draws the valve reaches off the wheels |
| `DawnMark` | 1-stud part on the surface road by the gate | ending B gathers the crew here inside the cut (they appear on the dam/road) |
| `PodDoor` | the pod's open door | task bar target in Pod |
| `ShaftExit` | the hatch at the top of the shaft | task bar target in Climb |

### Beat and effect refs (`Config.Level1.Beats`)
| Ref | What |
|---|---|
| `VH1`..`VH6` | six hanging lamps down the valve hall (a part holding a light), off at the start; `VH1` nearest the landing |
| `PodLamp` | the pod bay lamp, off at the start |
| `Beacon1`..`Beacon4` | red rotating beacons on the valve hall walls (ending B) |
| `MainSightGlass` | the sight glass on the town main: a clear cyan-grey part; turns black in ending A |
| `ValvePool` | the shallow pool round the valve plinth (black from the start: Marty stands in it) |
| `MartyStand` | Model: the valve-room Marty (an M6 copy posed standing, ankle deep, head slightly down; no `MartyNPC` tag: he does not talk or turn). Hidden by both endings |
| `MartyMouth` | a small invisible part at his chin (the cough drip comes out of it) |
| `MartyGrey` | Model: the grey-face copy of Marty (GreyRig look) in the same pose, hidden at start; the Cough beat swaps it in |
| `PoolReflect` | Model: an upside-down M6 Marty in normal clothes just under the `ValvePool` surface, placed so in `CamRevealE/F` he reads as standing just behind the crew's reflection (one too many). Same look as Floor 2's `ReflectMarty`. Hidden at start; shown by `Knocks` during the wide shot, hidden by `ReflectGone` when the cut ends. Only `CamRevealE/F` should see it. The water is opaque, so no real reflection of the crew exists: fake one (faint mirrored silhouettes for each crew slot plus Marty) or rely on the lone figure among their feet [UNCLEAR, look in Play] |
| `CrewBoardToday` | the crew board by the landing: a part with a SurfaceGui and a TextLabel; the script writes `NEW CREW  -  TODAY` and the crew's names. Older sheets pinned around it (1962, 1974, 1996) are static decals |
| `PipeKnock1`..`PipeKnock3` | parts on the sump gallery pipes (the knocks answer the pumps) |
| `MainKnock1`..`MainKnock3` | parts along the town main, each farther away (MainSurge runs the knocks up toward the town) |
| `DeepKnock` | a part far below the sump grating (one deep knock after the pumps) |
| `ValveLure` | the lamp of the valve lamp switch (`Lit` attribute; black water goes to it) |
| (no Ref) | a laminated notice by the isolator, plain prop: `IF THE MAIN VALVE IS OPENED WITHOUT AUTHORISATION, PULL THE ISOLATOR.` (plain text, no script) |
| `PodGlow` | Model or part: the pod's interior lights, hidden until ending A |

## 4. The flood

A `Folder` named `Flood`, tagged `BWRisingWater`, holding:
- `Surface` part(s): the water surface across the landing, sump gallery, valve hall floor and the bottom of the shaft, at the landing's floor height. Opaque Plastic, colour (38,42,41), `Ripple` texture, no Glass (vault rule).
- `Volume`: an invisible box covering the same area, from the floor up to the shaft's top landing (about 44 high). Leave the feed gallery and the end room out of it.

The script writes `Stages`, `FailRise`, `Drain` and `Slow` from `Config.Level1.Flood` when they are missing. The stage heights are 0, 1.2, 2.6, 5, 8, 11.5, 15 studs. The landing starts at stage 3 (knee deep) and drops to stage 2 after the pumps. In ending B the water climbs to stages 4 to 7. Lamps tagged `BWLamp` go out under the water, so tag the low landing lamps `BWLamp`.

## 5. Black water in the feed gallery

Two folders tagged `BlackWaterReach` (as on Floor 3, `Floors.BlackWaterReach`), attribute `Zone` = `Gallery`, `ReachId` 1 and 2, `Points` running along the drain channel toward the breaker cabinets, `RestLength` 4, `MaxLength` about 30, `Asleep` true. They wake in Power, go for lit torches and snuff them (Floor 3's light rule and tuning), and settle back after both feeds are on. They never block a job.

Two more folders with `Zone` = `Valve` (`ReachId` 3 and 4) from the valve pool toward each wheel, `RestLength` 2, `MaxLength` about 14, `Asleep` true. They wake at Choice and cover a wheel (refused with `BlackWater` while covered); lighting `ValveLure` draws them off. They settle after the choice.

## 6. Cameras (`12_Cameras`) and the town (`13_Town`)

Camera markers are invisible anchored 1-stud parts with a `Ref`. Each one's CFrame is the camera pose and its LookVector is where it looks. One shot moves from `from` to `to`.

| Cut | Shot | from -> to | Frame |
|---|---|---|---|
| Reveal | 1 | `CamRevealA` -> `CamRevealB` | from the hall entrance at head height, a slow push toward Marty at the valve, 20 -> 12 studs |
| Reveal | 2 | `CamRevealC` -> `CamRevealD` | close on his face and chin, 4 studs, slightly low; the drip starts here |
| Reveal | 3 | `CamRevealE` -> `CamRevealF` | wide from high on the back wall: the valve, the wheels, the isolator, the crew small at the door |
| ValveA | 1 | `CamMainA` -> `CamMainB` | along the town main to its sight glass, pushing in as it goes black |
| ValveA | 2 | `CamPodA` -> `CamPodB` | the pod bay as the pod lights come on |
| EndingA | 1 | `CamShaftA` -> `CamShaftB` | under the pod looking up the shaft as it rises |
| EndingA, EndingB | town | `CamTownA` -> `CamTownB` | sunrise: high over the works, panning to the town beyond it |
| EndingA, EndingB | tap | `CamTapA` -> `CamTapB` | inside a town kitchen, close on a tap running into a sink |
| EndingA | board | `CamBoardA` -> `CamBoardB` | the crew board, the TODAY sheet with their names, 2.6 s |
| EndingB | 1 | `CamDawnA` -> `CamDawnB` | the surface gate at dawn, standing open, a van pulling in |
| EndingB | 2 | `CamGateA` -> `CamGateB` | slow push on Marty behind the gate bars, under the yard lamp |

`13_Town` (a Model with `Ref` `TownSet`): a low-detail diorama seen only from the two town cameras: the works in the foreground (simple massing of the yard: clarifiers, digesters, the gate), then fields, then rows of houses and a water tower. Inside one house, a kitchen box with a sink: the tap's `TapStream` (a thin cylinder, Ref `TapStream`) and `TapBasin` (the water in the sink). The surface gate shot needs a gate, a road, `NewCrewVan` (Model, Ref) and `GateMarty` (Model, Ref: an M6 Marty copy behind the bars, dry, normal). Put `12_Cameras` and `13_Town` in a Model with `ModelStreamingMode` Persistent: a camera marker that has not streamed in makes the client skip the whole cut (Codex). Build it all as Blender meshes per the art rules (kits through Open Cloud, as R46). The underground lighting does not change during a cut: the cuts' colour grades warm it up, and the town needs its own lights (a few big warm `PointLight`s low in the east as the sun, cold fill elsewhere). [UNCLEAR: owner question 4 in the design doc covers whether the town also needs a Sky change.]

## 7. Client and UI

- No new client controller. The task bar, radio box, beats, flood, cuts, push-back and black water all run on existing controllers.
- Results screen: the run ends through `ElevatorService` `Escape` -> `Resolve` (phase `Completed`, players' `EHContext` becomes `Results`, the lift reads `SURFACE REACHED`, the existing LOBBY button returns them). Each player has `EHEnding` = `A` or `B`; the results screen should show `Config.Level1.EndingCards[EHEnding]` (title and line). That label is a small addition to the authored results screen in `StarterGui` (bind with `AuthoredGui`), not built here.
- Badges: optional. Create two badges (names in `Config.Level1.EndingCards`), then award them on the server when `EHEnding` is set. Not wired: needs the badge ids.

## 8. Test plan (integrator)

1. Pull the branch into git, push the three new scripts and the edited `ElevatorService`, `Cinematics`, `DebugCommands` to Studio (old-hash guards; `ElevatorService` has live edits from others: diff first).
2. Build sections 1 to 6. Run `Level1Checks` (all 8 should pass, the template check last).
3. Playtest: `ElevatorDebug` `SkipIntro` x2, then `SkipFloor` until Floor 1 loads. `L1:State`, `L1:Stage=Valve`, walk in, watch the reveal. `L1:A` and `L1:B` for the endings, `L1:End=A|B` for the end cuts alone.
4. Check the run ends: phase `Completed`, crew in the lift, results screen, `EHEnding` set, coins (Floor 1 35, escape 40, ending B bonus 25 paid inside `Escape` to escaped crew only; `EHEnding` set only on escaped crew).
5. 2 players: the wheels inside 8 s, one wheel alone unwinding, the isolator overruling one wheel.


## Owner decisions (2026-12-13)
These answer the open questions above. They win over any earlier recommendation.
1. Marty is gone after the choice in both endings. No third chase.
2. One player can break the valve against the crew.
3. Coins on top of the normal escape bonus: ending A (open, pod) +10, ending B (break, climb) +30.
4. Town ending, both endings: a detailed town scene at dawn with mist, held on a weathered green road sign reading BLACKWATER / CITY LIMITS / POP 2,724 / ELEV 412 (about 3 s). Then cut to a kitchen at sunrise: someone half awake fills a glass at the tap. In ending A the glass fills with black water and the shot cuts to black before they notice. In ending B the same shot fills the glass with clear water.
5. Water must look realistic: layered animated surfaces, Blender ripple and caustic textures, lighting. Roblox has no fluid simulation, and Reflectance only mirrors the sky, so fake reflections with mirrored geometry under the surface.
Voice (tape, radio mimic): same route as Floor 2: a real person reads the lines, or a free local text-to-speech model (Kokoro or Piper). Make the muffle and hiss in Roblox.


## Room targets (vivid brief, owner 2026-12-13)
Read Floors/Floor Quality Bar.md in the vault first. It holds the bar and the proof list.
- Landing: knee-deep water, oily and dark, with floating debris (a hard hat, paper, a foam cup). The crew board on a cork panel holds four sheets: 1962, 1974, 1996, and a fresh NEW CREW - TODAY sheet with the players own names. Marty clipboard lies face down on a dry crate. A flickering tube, a broken clock stopped at 3:12.
- Sump gallery: two sump pumps with discharge hoses, float switches, oily rainbow sheen on the water, rust tears down the walls. Pumping visibly lowers the water and leaves a wet tide line.
- Feed gallery: low, dark, a tangle of cable trays and old switchgear with brass labels, ozone smell implied by blue arcs. Black water moves along floor channels toward torches. Breakers are heavy throw levers that clunk.
- Valve hall (centrepiece, 60x30x50): a cathedral of iron. The main valve is huge, two storeys of flange and bolts, two great handwheels 24 studs apart, painted 1962 red now chipped to grey primer, a brass plate BLACKWATER TOWN MAIN. Lamps come up bank by bank for the reveal. Black water ankle deep around the base. An isolator lever in a caged wall box with a broken seal.
- Pod bay: a small rusted escape car on rails, a dim amber lamp, a seat for four, a lever with a worn grip.
- Overflow shaft: a tall wet concrete shaft with steel stairs bolted to the wall, rising water lit from below by sinking lamps, an alarm horn and spinning beacon, a gate at the top.
- Town (ending): a small American town at dawn in mist: wet road, power lines, porches, a water tower reading BLACKWATER. The green CITY LIMITS sign is crisp, slightly bent, with bullet dings and a sticker. Kitchen: morning light through blinds, a dish rack, a radio, a hand filling a glass at the tap; macro shot of the glass filling.
