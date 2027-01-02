# R64: building the Floor 4 plan (session floor4-build)

Plan: `R56_floor4_action_plan.md`. Branch `claude/floor4-build-284879`. **In Studio since 2 January 2027, played, NOT saved by us, NOT published.**

## Installed and played (R113, 2 January 2027, 11:14 to 11:50 AM). Read this first

**State of Studio:** all 19 scripts and the parts are in the Game place (19 of 19 the same as this branch, read back after the last Play). Not saved by us, not published. All machines are off. The place is open in Team Create, so somebody else's save takes this batch along.

**Backup:** `ServerStorage.BackupR113_F4` (12 scripts, yellow arm, KeycardSpot2). **Way back:** run `tools/studio/r113/f4_undo.luau` in Edit: 12 old scripts back, 7 new ones out, parts out. Never run; checked only that all 12 backups hold the old text and find their place.

**What went in**
- 7 new scripts, 12 changed ones. Every old text was checked before the first write, every new one read back.
- A7: `RebootLampSource` over the restart button. A8: `BreakerPlate1` to `5`, they lie on the cabinet's own blank label frames (x 21.81, y -127.85), because the plan's numbers put them in the air in front. Yellow arm: tint (1, 1, .8) on its one SurfaceAppearance. `KeycardSpot2` room = Monitoring.
- Fix 1, from the lead: an answer that arrives after the player went down no longer counts.
- Fix 2, found in Play: the objective read "look in the Monitoring". Now "in the Monitoring Room".

**Results**
| Check | Result |
|---|---|
| `Level4Checks` on the real server, twice | 18 of 19, both times the same. The one miss is Hall B, 6 studs wide at x 10 (scaffold, A10, own job) |
| Solo run, lift to lift | passed: keycard, door, five jobs, blackout, restart, chase, lift, GO DOWN, Floor 3 loads |
| Chase | 190 studs from the button to the lift in 12 s with Shift held, he did not get me. Standing still: the death screen came after about 18 s |
| Death, offer not used | run ends, PLAY AGAIN and LOBBY stay |
| Death, free revive clicked | back in the core room after about 2 s, the free one is used up, he hunts again |
| Death with no life and no free revive | straight to PLAY AGAIN and LOBBY, no sale |
| In the lift, GO DOWN not pressed | dead within about 40 s (once, by accident; I did not see how he got there) |
| Wrong breaker | trips and starts over (read from the floor's values, lamps not looked at) |
| Console | no error and no warning from our scripts |

How it was played: real E, W and Shift presses and a real click on FREE REVIVE. The player was set down in front of each machine, only the chase was run on foot. The answers of the four window jobs were sent by the script, the windows were not clicked through. Marty's talk was skipped.

**Found, not changed**
1. The objective says "on your list", but no list is on screen: `StarterGui.ControlRoomHud` is switched off in the live place, before our batch too. The list itself works (picture, switched on only for it). Either switch it on or say "do the five jobs". Somebody must say which: who switched it off, and why, is not known.
2. A pulled arm hangs over its own plate (blue: one half of the word). Small, the job is done by then.
3. In two runs my script did not get the keycard in the first seconds after arriving, later it did at once. That can be the script itself. Cause not looked for.

**Write down, before any machine is switched on:** `_FinishJob` clears `EHL4Task` even when it belongs to another job whose window is still open (Upload then stays Busy until the sweep). Clear it only when it matches the finished job.

**Not tested:** two players, a phone, an extra life from the shop, the reading fade, the idle player, machines switched on, the published game, frame rate.

**Pictures:** `tasks/r113_pictures/` (plates, restart lamp, job list, free revive).

**Next:** the lead decides about the save and about the list (1). Then A10 (scaffold).

---

## Before the install (R113, same day, 11:04 AM)

All machines are off (`Config.Level4.Machines`).

**Done on the branch**
- Main (60e0446) merged, three conflicts solved: Ryan's half second on the restart button stays, his guarded whisper stays for windows, both outline blocks stay.
- Live Studio versions taken in from the snapshot (ce3d344): `ObjectiveController`, `ReviveOfferController`, `ReviveService`, and also `SurvivalController`, which was not on the order but differs in Studio and holds our lift line. Checked: every live line is in ours, except seven we change on purpose.
- `Cinematic` NOT taken from Studio: its copy there is older than git (it lacks the sky code for the Floor 1 endings, 14f704a). We do not change that script.
- Clock tick: it only runs while an offer to come back is on screen. The free revive (R111) counts as an offer on Floor 4, it is not a purchase.
- Points 1 to 5 of the list below:
  1. and 2. Wire sockets: `canUse` is silent, CONNECT always shows, the hint comes when you press with empty hands.
  3. Knobs say TURN (2/6), the radio TUNE (3/6), so the prompt stays between notches.
  4. Titles on all new parts (`EHObjectName`: PUMP 1, SET LEVER, RADIO, WIRE A, SOCKET). The breaker prompt is BREAKER / PULL.
  5. One outline per machine, knobs and wires included (`OUTLINE_AS`). The restart outline is back on `RebootButton`.
- The whisper at a machine only comes while that machine is on, so no job whispers twice.
- Objective: "do the jobs on your list", not "on the board": the lamp board (B1) does not exist yet.

**Plan items in this batch**
| Item | State |
|---|---|
| A2 "..." only | in, `_RebootDone` hides the bar before the objective completes |
| A3 job free when its player goes down | in |
| A4 idle player | in, restart and lift |
| A6 words, reading fade | in |
| A8 breaker marks | screen in. The five plates and the yellow arm's tint are Studio work |
| A11 checks | in, 19 tests |
| A12 lift line, last warning, no sale | in |
| Also in the branch, not on today's order | A5 outlines by room, A7 lamp code (does nothing without its part), A9 no dial prompt from behind the desk, A13 the work mark, A14 clean-up, C6 slips |

**Checked, 2 January, 11:04 AM**
- Selene on all 19 scripts: no new errors (the two in `ObjectiveController` are on main too). All 19 compile in Studio.
- `Level4Checks` on a copy in memory: 16 of 19 pass. The three that fail wait for model work: the A7 lamp and A8 plates are not made, `KeycardSpot2` says "Monitoring Room" where the room is called Monitoring, Hall B is 6 studs wide at x 10 (the scaffold, A10).
- Live scripts read again at the same time: all 12 that exist in Studio are still the same as the snapshot, the other seven are new. The bodies named in `OUTLINE_AS` all stand on the live floor.
- **Not tested:** anything in Play. The free revive and the clock on the dead screen, the two new lift lines, the outlines, the prompts on real knobs, two players, a phone.

**Next, after the lead's go and a Studio turn**
1. Compare the live scripts with the snapshot once more, then a backup.
2. Write the six new modules first (`F4Rooms`, `F4Index`, `F4Marks`, `F4Hands`, `F4Crew`, `F4Machines`) and `Level4Checks`, then `Config.Level4`, then the other scripts.
3. Parts: A7 lamp, A8 plates and the yellow arm's tint. `KeycardSpot2` attribute `Room` = Monitoring. A10 (the scaffold) is its own job.
4. `Level4Checks` twice in Play, one solo run, one death on Floor 4 with and without a life. Then a save, only with the lead's word.

**Traps for the install**
- `ReviveService` needs `Services/FreeRevive`. It exists only in Studio. Do not merge this branch into main before Ryan's side has pushed R107 to R112, or main's server script has a missing module.
- The machine parts (knobs, lever, wires, sockets) must sit in the same Model as their body, or the outline does not find it.
- "TURN (2/6)" counts notches, not progress. Look at it in Studio: if it reads as "turn six times", use the needle's number instead.
- Job scare (point 6 below) is still open, it is in Ryan's side's scripts.

---

## Check against today's main (R107, 1 January 2027).

Read from `origin/main` d5cbe4e. Code only: nothing played, Studio not opened, main not merged into the branch.

**Short answer:** the batch 2 scripts do NOT go in as they are. The three painted machines are still needed and nobody has built them, but they stay switched off until six things are fixed. `Level4Floor` and `MartyFloor4` are older than they look here: this branch last took main at 3a4417d, before Ryan's two Floor 4 rounds of 25 December (3e94f9f, 628bbc5).

### What a merge does today (tried in memory)
| File | Result | What to do |
|---|---|---|
| `Level4Floor` | conflict, one line | Keep Ryan's hold of .5 s on the restart button, keep our label. His `_liftSlow` lines merge by themselves |
| `ControlRoomController` | conflict, one block | Ours takes the whisper out of the window (F4Hands starts it). Keep Ryan's for jobs that still have a window, else a job can whisper twice |
| `ObjectiveController` | conflict, two new blocks at one spot | Keep both (`_Shelters` and our `_JobsHere`, `_Reading`) |
| `ReviveOfferController` | merges, but wrong | Ryan's new clock tick (`_Tick`) runs before our `offered` check: the clock ticks with no clock on screen. Move the tick behind the check |
| `MartyTalk`, `SurvivalController`, `F4Ambience`, `F4TaskDread` | merge clean | Nothing. Ryan's sound numbers are the same as ours |
| `ReviveService`, `Config/Level4`, `WireCables` and our new files | main did not touch them | Nothing |

### Must change before the machines are switched on
1. **Bug on today's code.** `InteractionService:_PublishUsable` now asks every job's `canUse` ten times a second for every living player. Our wire posts show a message inside `canUse` (`F4Machines`, CONNECT), so everybody without a wire reads "Take a wire on the left first" every 2 s during the whole job stage. `canUse` must stay silent.
2. The same service hides a prompt nobody can use, so the posts show nothing until someone holds a wire. The hint has to come from somewhere else, for example the objective line.
3. After every finished hold the prompt goes away for .6 s, unless its label holds a count like `3/6` (`InteractionController:_Used`). Knobs and radio need such a label, or the prompt blinks at every notch.
4. The prompt now has a title and an action. New parts need `EHObjectName`, or they have no title. "BREAKER / PULL BREAKER" says it twice: use PULL.
5. Outlines: one line goes round the whole machine (`OUTLINE_AS`). Our box needs `BW5_WireBoxV2` there beside `BW5_WireBox`, and the knobs should point at `BW5_ControlDeskBody`. Our A7 target `RebootCap` is not in the list and goes against Ryan's order of 25 December (one line round the console): owners decide, until then keep `RebootButton`.
6. **Job scare, still open.** It only works with a window: `F4ScareSync` 530 and 556, `MartyF4Scares` 803, 1294, 1301, 1321, 1371 (plus `jobWin` and `_jobMid`), `MartyFloor4` client 1137 and 1145. All read `EHL4Task`. With the machines on, three of the four windows are gone and the scare nearly dies. These are Ryan's side's files.

Smaller: his radio answer (`R4`) would show his face; since R88 a radio voice shows the radio icon. Being behind the desk can use the new `EHPromptFace` in place of our `_BehindDesk`.

### Piece by piece
| Piece | State |
|---|---|
| A2, A3, A4, A12, A13, A14, the revive sale lock | Still needed, not on main. The bigger `InCabin` box fits our lift spots |
| A5 outlines by room | Still needed, works with the new one-line rule |
| A6 texts and reading fade | Still needed. The side signs are gone (R89), so the keycard text leans on the plates over the doors. [UNCLEAR] whether those are enough |
| A7 lamp over the button | Still needed, the part must be made in Studio |
| A8 breaker marks | Still needed |
| A1 chase start, C6 | Not written here, wait for Ryan's side |
| C1 to C3 painted machines | Still needed. Not judged by Chinmay or a critic yet |
| "CLOSE THE ELEVATOR" in capitals (Ryan, 25 December) | Against Chinmay's sentence case rule: owners decide |

### Order to install
1. Lead's word and a Studio turn. Compare the live scripts with main first, because Studio can be ahead.
2. On the branch: merge main, solve the three conflicts, fix the tick and points 1 to 5, lint, run `Level4Checks` on a copy.
3. Batch 2 scripts with all machines off, plus the A7 and A8 parts. Checks twice, one solo run.
4. Chinmay's yes to the painted picture, then the models into storage, one machine at a time: dials, radio, wires.
5. After every art change: `ArtTools.WarmHolders.Build()`, or the new surfaces load late. Pull `FloorPackManifest` from Studio, never push git over it.
6. Switch a machine on for players only when point 6 works.

### The red button
Nothing of it exists. Two ideas are on paper and they differ: the research page puts the hand at the END of the restart, marty-anim ("He helps you") and the lead's joined version at the PRESS. **Advice: the press.** Then the player stands at the button and looks at it; 28 s later they can be anywhere in the core room.

| Needed | On today's code |
|---|---|
| Time for the scare at the press | `BW4Reboot` starts the restart at once. It needs a short state before `_StartReboot` (our function), about 3 s, with a server time all screens read |
| The dark screen as a mirror | `MartyF3Client` 785 to 850 already does it on a Floor 3 screen (a ViewportFrame with Marty, aimed from where your mirror image stands). Can be reused; it shows only him, not you |
| Arm, chest, head, eyes | Not made. Part B, waits for Chinmay's yes and an FBX of today's rig |
| Silence before the hand | `Fear.Duck` exists |
| No other scare on top | `F4ScareSync:roundStep` lets him walk round the core at 34 to 70 %, and the radio speaks as Marty at 50 %. Both come later than the press, so they fit, but not a mirror that runs the whole 28 s |
| One smooth shot | `Cinematic` knows only marker, anchor and orbit shots, with black before and after. It needs a shot that starts and ends in the player's own eyes, and a cut without the black. `Cinematic` is used by every floor: add it as an option |
| Times | `CoreCutSeconds` 8.1 and `CoreLightsAt` 2.35 must follow the new cut, the chase start hangs on them |
| Handprint | New decal, from Blender |

First step after the yes: the state at the press with a plain stand-in arm, filmed for Chinmay.

**Added 2 January 2027 (R113), for later. Nothing of this is built.** Shot and times: `tasks/R67_floor4_button.md` on `claude/r67-marty-anim-82dfcf`. Sound: `tasks/R67_sound.md` parts A to C on `claude/r67-sound-431d7f` (df3bf95). The scene is 3.40 s long, from the accepted press (0.00) to END. It has no mirror, so the mirror row above is out.

From sound, checked against the code:
1. **The button clicks too early.** `BW5_RebootCapR` carries the tag `BWPressCap`, so `ButtonPress` moves it all the way in, with its click, during the half second hold. Take the tag off the floor's copy in `Prepare` and let the scene move the cap. There is only one press, so it need not come back.
2. **`RebootStartedAt` is set at END, not at the press.** `F4TaskDread` 368 starts the core's sounds from it, and they would rise into the silence. `RebootProgress`, `RESTARTING...` and the bar belong to END too.
3. **The press needs its own lock for 3.4 s**, or a second player can press as well.
4. **The press is refused while he hunts.**

From reading our own code (not in either note):
5. `_StartReboot` has two callers: the press, and `_IdleStep` when an idle player was fetched (A4). The scene has to start in both, and the second one must hand over who pressed (`mv.presser`).
6. `_IdleStep` stops watching for idle players only once `_reboot` exists. The 3.4 s need the same pause, or the player held still at the button starts to count as idle.
7. Our lamp over the button (A7, `F4Hands`) goes out at `RebootStartedAt`. In the scene it has to go out at LAMPS (0.40), or it lights the dark part.
8. `SetCheckpoint` runs in `_StartReboot`. Keep it at END, so a revive never lands in the middle of the scene.
9. If the one who pressed goes down, leaves, or the floor stops: jump to END. The lock must never outlive them.

### Only Studio can answer
Whether live scripts match main. Whether `BW5_ControlDeskBody`, `BW5_RadioSetBody` and `BW5_WireBox` still stand where our sizes were taken. Whether the camera screens still carry `L4Screen`. Whether `MartyWhisper.Task` is newer there: `ControlRoomController` sends it a second value that git's version ignores. What `BW28_RebootConsole__04` and `__05` look like outlined. Any playtest, two players, phone, frame rate.

**Not checked here for lack of usage:** `SetPieceController` with our SET lever, and `MartyFloor4` line by line (floor4-audit has the plan).

---

## Where it stands (24 December, 12:25 AM)
| Step | State |
|---|---|
| 1. Plan checked against the live game | Done, on `main` (`db96d1f`). Nine items rewritten |
| 2. Scripts of batch 2 and the code of C1 to C3 | Written, linted, reviewed (`e1036d4`, `f2f4bb3`), on the branch only |
| 3. Reference photos and sizes for C1 to C3 | Done: `R63_bar/refs_floor4.md` |
| 4. Note for Ryan's agent with the three edits it is asked for | On `main` (`ba1b787`): `Note_for_Ryans_agent_2026-12-24.md`. No answer yet |
| 5. Grey models for C1 to C3 | Done: `R63_bar/batch4_floor4.md`. Not placed, not played |
| 6. Pump knob painted | `R63_bar/batch4_knob.md`: numbers pass with M14, picture critic gives B+ in the fourth and last round (needs A-). Chinmay judges by eye |

## Ready
- **Batch 2 scripts:** A2 to A9 and A11 to A14, as far as no file of Ryan's agent is needed.
- **The three machines:** `F4Machines` (server rules) and `F4Hands` (client). All off in `Config.Level4.Machines`, so players keep the old windows. In Studio the attribute `workspace.BWMachines=true` turns all three on.
- **New files:** `Floors/F4Crew`, `Floors/F4Machines`, `Development/Level4Checks` (server), `Utilities/F4Rooms`, `F4Index`, `F4Marks`, `F4Hands` (shared).
- **One change from the plan (A3):** the 120 s limit stays for every window.

## Waits for Ryan's agent
1. **A1**, Marty's new chase start: `MartyFloor4`. Only `Chase.Slots` is in the config so far.
2. **The job scare and A13.** Its files must read `EHL4Working`, `EHL4Steps` and `EHL4StepAt` on the player, in place of the open window: server `MartyF4Scares` lines 738, 1182, 1188, 1212, 1258 and `F4ScareSync` 534, 560, client `MartyFloor4` 1110, 1118 (line numbers of 23 December). **No machine is switched on before this works.**
3. **C6:** every second slip sets `HurryScareAt` and `HurryScareBy` on the floor, for `F4ScareSync`.
4. Its finish note in `Ryan_Dec22_floor4_night.md`, then a Studio turn from the lead.

## Parts to make in Studio
| For | Part |
|---|---|
| A7 | `RebootLampSource`: SpotLight, off. It must sit under `Interactables.RebootConsole`, because the blackout puts out every other light |
| A8 | `BreakerPlate1..5`, each with a SurfaceGui |
| A9 | Move the desk fan |
| A10 | Clear the way. Hall B is only 6.0 studs wide at x 10, beside the scaffold tower |
| C1 | `DialKnob1..3` (attribute `SpinAxis` if it does not turn about Y), `DialSet` (attributes `LeverRef='DialSetArm'`, `LeverDeg=60`), `DialSetArm`, `DialMark1..3` |
| C2 | `RadioKnob` |
| C3 | `WireLead1..4`, `WirePost1..4`, `WireTag1..4` (SurfaceGui with a TextLabel `Letter`) |

The old desk parts (`F4DialConsole2`, `DialFace`) are see-through because Ryan's new `BW5_ControlDeskBody` stands in their place. How the knobs and the lever must be set up so they turn on their shafts: `R63_bar/batch4_floor4.md`.

## Rules for whoever pushes this to Studio
- Base of all 12 edited scripts: git `34b8aba`. All 12 live scripts matched it on 23 December, 11:55 PM. Compare again before pushing. If one changed, merge by hand. Never write the whole tree.
- `Cinematics` and `Cinematic`: git holds Floor 1 lines that the live game does not have. Change single lines there.
- StyLua only on the new files and `ReviveService`. The other edited files are old and dense, so they were left unformatted to keep the change readable.

## Next steps, in order
1. After the finish note and the Studio turn: back up, make the A7 and A8 parts, push batch 2, run `Level4Checks` twice in Play, then a solo run.
2. Take one picture of each old window (Dials, Radio, Wires) before its code goes, for Chinmay to compare.
3. Batch 4: all machines C1 to C3 are painted and pass every number check (25 December, `R63_bar/batch4_paint.md`). Chinmay judges the picture `R63_bar/batch4_machines_painted.jpg`, one critic run follows on 28 December. In the Studio turn: compare the batch 2 scripts with Ryan's new interaction files first, then place the painted models.

## Checked
- On a copy of the floor in memory, 23 December: 16 of 19 checks in `Level4Checks` pass. The other three fail for known reasons: the A7 and A8 parts are missing, the second keycard spot carries a room name that is not in the room list, and Hall B is too narrow (A10).
- These checks used a stand-in for Marty, no vents and no remote.
- Selene: no errors or warnings on the files of the last fix. The client scripts load.

## NOT tested by anyone
- Any playtest, solo or not. `Level4Checks` in Play. Two real players. Phone and gamepad. Pictures. Frame rate.
- Ryan's scares with the new attributes. The machines on real models.

## Owed
- Codex review from 27 December: `Level4Floor`, `F4Crew`, `F4Machines`, `ReviveService`, commits `e1036d4` and `f2f4bb3`.
