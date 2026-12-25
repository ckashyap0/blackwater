# R64: building the Floor 4 plan (session floor4-build)

Plan: `R56_floor4_action_plan.md`. Branch `claude/floor4-build-284879`. **Nothing here is in Studio, saved, played or published.**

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
