# R60: audit Floor 3, council playthrough, action plan (session `floor3-audit`)

Chinmay, 22 December: "queue floor 3 audit agent with the same instructions I gave for floor 4". Those instructions were: audit thoroughly for bad playthrough mechanics, imperfect models, confusion and inconsistency with other floors; a low bar for replacing things; a council playthrough with `llm-council:llm-council`; a comprehensive action plan with every specification for another session; judged against the quality bar; then a markdown file posted in Jetpost, with Ryan's agent asked to confer with him.

**Method: `tasks/R56_floor4_brief.md`.** Follow all of it for Floor 3 (parts 1 to 5, how to work, finish), with the changes below. It is a read-only audit: no change to the floor, scripts, place or assets, no uploads, no saves, no publishing.

## When to start
Start the real work when both are true, or when the lead says go:
1. `tasks/R56_floor4_action_plan.md` is on main (the Floor 4 audit is finished). Reuse its test drivers in `tasks/R56_floor4/` and its consistency table.
2. `floor3` has saved its teammate revive, sentence-case objectives and outlines, so you audit the current floor.

Woken by the usage watchdog before that? Do only the document reading and code trace, then stop and put yourself back on the resume list. Join the Studio line only when you can use the turn.

## Replace in the Floor 4 brief
| Floor 4 brief | Use for Floor 3 |
|---|---|
| Files `tasks/R56_*`, folder `R56_floor4/` | `tasks/R60_floor3_audit.md`, `R60_floor3_action_plan.md`, `R60_floor3_evidence.md`, `R60_floor3_council.md`, folder `R60_floor3/` |
| Backup `ServerStorage.BackupR56` | `ServerStorage.BackupR60` |
| Scripts | `Floors/Level3Floor.luau`, `Level3Windows.luau`, `MartyF3.luau`, `BlackWaterReach.luau`, `HideSpots.luau`; `Config/Level3.luau`, `Config/Cinematics`; client `FiltrationController`, `F3WindowController`, `BlackWaterController`, `ObjectiveController`, `MartyF3Client`, `MartyGrey`; `ElevatorService`, `InteractionService`, `ReviveService` |
| Model | `Workspace.BlackwaterAuthoring.Level3` |
| Stages | `Arrival`, `Dosing`, `Vent`, `Samples`, `Beds`, `Filter4`, `Power`, `Bypass`, `Lift` |
| Jobs | landing talk, dose window, dosing valve and work lamp, extract fan, two sample taps, analyser, filters 1 2 3 5 6, filter 4 and sump lamp, breakers 1 to 4, header pump, bypass key, hatch lamp, bypass wheel, lift |
| Rooms | landing, dosing room, chemical store, fan room, lab, site office, treatment hall, mezzanine, tank farm, motor control, pump room, pump pit, store, bypass chamber, booth, stairs, roof steel, vents |
| Compare with | Floors 5 and 4, Room 1 of `Level2_R50`, the yard, the lift |
| Turn name | `floor3-audit` |

## Read as well
`tasks/R44_floor3_confusion_audit.md`, `tasks/R53_coordination.md`, `R53_integration.md`, `R53_dosing.md`, `R53_floor3.md`, `R53_vent_review.md`, `R58_floor3_revive.md`, `R59_floor3_signs.md` and `research/R59_water_works_signs.md` when they exist, vault `Floors/Floor 3.md`, `tasks/R56_floor4/bar.md` (the quality bar, worked out).

## Decided already: do not reopen, but check that the floor does it
- Marty may be seen and heard outside a chase as the shift supervisor. His work and advice turn out to be true. What unsettles is what he knows, never a jump scare. He is never in two places at once.
- Booth: ordinary Marty, never the grey face. No outline on people.
- A Marty catch with a teammate standing leaves you down for 30 seconds, revivable once per floor. Alone: the solo checkpoint.
- Objectives in sentence case. Signs small, plain and true to a real water works, never a walkthrough. The floor must stay easy to follow, and every step has a white outline on the right object. Chinmay wants it "a little bit more true to its name", not more confusing.
- The flashlight keeps its supporting role.

Give extra attention to: does it read as a real filtration and chemical plant; could a new player get lost once the big signs shrink; do the black water and the lamps explain themselves; what a third and fourth player do.

## Jetpost, last step
Follow `tasks/R56_floor4_jetpost.md` with Floor 3's files and the title `BlackWater • Floor 3 audit and action plan`, as its own note. State near the top the decisions above that replace Ryan's earlier ones: the Marty rule (his was 14 December) and the teammate revive. The message asks Ryan's Claude to agree with Ryan what to do with Floor 3. If the Floor 4 message is still unanswered, post anyway, once.

The Floor 3 rebuild waits until Ryan and Chinmay have both agreed.
