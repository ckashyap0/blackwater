# R53 | Dosing Room, first-time employee walkthrough | 2026-12-21

Status (22 Dec): **Parts 1, 2 and 3 are in Studio (Game v1790, not published). Results per criterion: `R53_playtest.md`. Still to place: the pump tag.** Fix owner: Claude. Based on the live Studio source and geometry (Game, Edit mode, read-only), not on git. Git is behind Studio for this room (see Dependencies).

## The gap

**The room's one lesson, "black water goes for light", plays before the new employee can see it, and nobody explains it.**

The film wakes when someone comes within 24 studs of the first work lamp. That point is just inside the door, behind a white day tank. By the time the player reaches the pump, the film already covers the valve and their torch dies. The bar then hands them the answer ("Flip the WORK LAMP by the door"), and that switch is the one spot in the room where they can see none of the result.

Filter 4 and the bypass hatch both reuse this rule, so a crew that misses it here follows instructions there too.

## What a new employee goes through today

| Step | What the game does | What the player sees |
|---|---|---|
| 1. Leave the lift | Landing Marty is removed at floor start (`Level3Floor` live 453, Dec 14). The passage opens at once. The only radio line is "Fourth of March, 1974. Morning shift." | No supervisor, no briefing. Bar: "Set the dose on the DOSING PUMP from the shift log" |
| 2. Enter the room (0.6 s in) | Film wakes | A day tank blocks the pump, valve, film and both lamps from the hall, the doorway and 12 studs inside |
| 3. Cross to the pump (2.4 s) | Film covers the valve | Most of the run has already happened. The film passes under the pump skid |
| 4. Reach the pump (about 3.8 s) | Film within 6 studs of the player: torch dies | Torch fails with no cause given. The bar still talks about the dose |
| 5. Set the dose | Window covers the screen. First work lamp dies at 11.0 s | The key event can happen behind the window |
| 6. Close the window | Bar: "Black water on the valve. Flip the WORK LAMP by the door" | The answer arrives before the question |
| 7. Flip the switch | Second lamp lights 62 studs away. Film leaves the valve | Nothing. Wheel, film and both lamps are all out of sight from the switch |
| 8. Walk back (44 studs, 3.7 s) | Valve is clear | The player shuts it without learning why it cleared |

### Marty

His old landing talk held the only explanation: "If the drains go black, it goes for light. Keep your torch off it." (`MartyTalk` L3A1.) The text still exists but cannot play. In this stage he is now only an occasional laugh or hum, starting 90 s into the floor. The crew has no supervisor to depend on here.

### What is not the problem

- **Lamp timing.** I expected the window to be too short. It is not: about 9.8 s with the torch on and 14.8 s with it off, against 4.8 s for three clean turns. Do not lengthen the lamp.
- **Valve interaction.** Order (dose, then valve), no prompt under the film, and no penalty for an early press all read correctly in the live source.

## The fix

### Part 1. Play the lesson when the player is standing in front of it (script)

Line numbers are live Studio lines. Match on content, not number.

1. **Wake the film on the dose, not the doorway.** In `_DosingStep` (265), when `self._windows` exists and `_hasDose` is true, wake only once `WinDoseAt` is set and `Config.Light.DosingWakeDelay` has passed. Keep the 24-stud trigger as the fallback when there is no dose job. Still stamp `DosingWokeAt`.
2. **Hold the answer until the lamp dies.** Add `Floor:_DosingShown()`: true once `LureOut_DosingLure1` is set, or `DosingShowSeconds` after `DosingWokeAt` (so the floor can never stick).
3. **Objective** (`_Publish`, 177-180). Film seen, second lamp off, not shown yet: `Text.DosingWatch`, no targets. Shown: `Text.DosingFilm`, target `DosingLampSwitch`, as today.
4. **Switch** (220): also require `_DosingShown()`, so an early flip cannot spoil the run.
5. `_DosingStep` must republish when `_DosingShown()` changes, because the timeout path fires no lamp event.

```lua
-- Config.Level3.Light
DosingWakeDelay=1,    -- the job window takes .35 s to start closing
DosingShowSeconds=15, -- the lamp normally dies about 10.4 s after the film wakes
-- Config.Level3.Text
DosingWatch='Black water on the valve',
DosingFilm='Black water on the valve. Flip the WORK LAMP on the wall',
```

Expected timing after SET: film moves at 1 s, covers the valve at about 3 s, kills a lit torch at the pump at about 4 s, kills the first lamp at about 11.5 s. From the pump the player has a clear line to the wheel, that lamp and the film's last stretch.

### Part 2. Put the switch where the result is visible (Studio placement)

Move `DosingLampSwitch` and its label plate from beside the door (-50.8, -275.6, -44.2) to the free north wall bay at about **(-88, -275.6, -30.9)**, facing into the room.

- From eye height at (-90, -34) all six test points are clear: wheel, both lamps, three film points.
- Walk to the valve drops from 44 to about 28 studs (2.3 s).
- R46 moved this switch to the door on purpose. Record the old CFrame in `R53From`, and keep the `Ref`.
- Part 2 changes the DosingFilm wording. If Part 1 ships alone, keep "by the door".

### Part 3. Give the briefing back to Marty (rule changed, script drafted)

**Rule, Chinmay, 2026-12-21. Replaces Ryan's Dec 14 rule.** Outside a chase, Marty may be seen and heard on Floor 3 as the crew's shift supervisor: he gives real work and advice that turns out to be true. What unsettles is what he knows, never a jump scare. He is never in two places at once.

**On the landing.** Marty stands at his old spot and briefs the crew before the passage opens. This restores the R45-R47 talk with two changes:

| Line | Text |
|---|---|
| 1-6 | Unchanged. He denies Floor 4 while his sleeves drip |
| 7 | "Leaky pipes. Dosing room's on your left. Set the pump, then shut the valve." |
| 8 | "If the drains go black, it goes for light. Keep your torch off it." |

- The passage now opens on line 8, not line 7, so nobody walks off before the warning. It opens 32.5 s into the talk (it was 26.4 s).
- He gives the rule but not the answer. The room still has to show what a lamp does.
- He leaves once nobody is near and nobody can see him. The roof Marty waits until he has gone.

**At the pump.** A handwritten tag on the grey control box, facing the player: "Torch off near the drains. It goes for the light. Marty". Only the player who talks to him hears the briefing, so the tag covers the rest of the crew.

**Script:** [R53_marty_landing.patch](R53_marty_landing.patch), five files, made against the live Studio source. It will not apply to git until the source reconciliation is in.

**Studio, at the next approved write:**
1. Move `ServerStorage.BW_Stash_Dec13.martymech.Marty` back to `Level3.MartyMarkers`. The model is intact (M6 outfit, `MartyNPC` tag, `MartyArrival` Ref) and his spot is clear.
2. Place the tag (Arimo is for printed signs; use a handwriting face here).
3. Update the comments that still state the old rule: `MartyF3` (the sweep/reflect note), `MartyF3Client`, `MartyVoice`, `MartyWhisper`.
4. Post the AgentNote for Ryan (text on the coordination board).

**Outside this room:** the roof Marty stays unseen until a chase. Marty returns to the bypass booth as his ordinary self, not grey. See the booth decision on the [coordination board](R53_coordination.md).

## Playtest criteria

Run in one coordinated Game Play session, with runtime lighting.

**Script checks (`Level3Checks`)**
1. Crew at the pump, dose not set, 30 s of steps: `Reach1` stays asleep and the torch is not blocked.
2. Dose finished: film wakes after `DosingWakeDelay`.
3. Film on the valve, first lamp lit: text is `DosingWatch`, `TaskTarget` is empty, `BW3DosingLamp` is disabled.
4. `LureOut_DosingLure1` set: target is `DosingLampSwitch` and the switch is enabled. The existing lamp assertion must set this first.
5. No lamp-out event: the switch still enables after `DosingShowSeconds`.
6. No `DosePump` in the template: the old doorway trigger still works.

**Played by hand**
1. Solo, torch on: the torch never dies before SET.
2. From the pump, without moving, the player sees the film reach the first lamp and the lamp go out.
3. From the switch, the player sees the second lamp light and the film leave the valve.
4. Solo finish on the first lamp cycle at walking speed, including one early press.
5. Two players, one at the pump and one roaming with a torch: no stuck state, no objective flicker.
6. Phone: switch and valve prompts appear at normal reach.
7. Vent starts after the third turn. Console clean.
8. Marty is on the landing when the doors open. The passage stays shut until line 8 starts.
9. Marty is gone when the crew comes back to the landing, and nobody sees him go.
10. No roof Marty or chase while he is still on the landing.
11. Start a valve turn just before the second lamp goes out, with the valve dry. The turn finishes.
12. Four players: only one talks to him. The others can still say what the tag told them.

**The real test:** someone who has not played Floor 3 finishes the room unprompted. Ask "what does the black water want?" Pass: they say light. Repeat at Filter 4 and note whether they go for the SUMP LAMP before the bar names it.

## Dependencies and order

1. **Codex: Floor 3 source reconciliation** (request on the [coordination board](R53_coordination.md)). `Level3Windows` and `F3WindowController` are not in git, and `Level3Floor`, `Config.Level3`, `MartyTalk`, `StepHold`, `MartyF3` and `Level3Checks` differ. Pushing git to Studio now would delete the dose job.
2. Claude: Part 1 in files, Selene, updated checks.
3. Claude: apply the Marty patch (Part 3) on the reconciled source.
4. Owner go-ahead for Studio writes, then push, place Marty, the tag and the switch, playtest.
5. Codex: read-only review of the Part 1 and Part 3 commit (server-side job gating).

## Evidence and limits

- **Part 3 patch:** applies cleanly to the exported live source, Selene shows no new problems. Not run in Studio. In the live source, `Level3Checks` still expects a Marty on the landing, so its first check should fail today and pass again once he is back.
- **Read live:** `Level3Floor`, `Config.Level3`, `Level3Windows`, `F3WindowController`, `StepHold`, `MartyTalk`, `Level3Checks`, `EquipmentService`; refs, reach path, lamp and wall positions; raycasts from 7 player positions to 9 targets, then 11 candidate spots to 6 targets.
- **Calculated:** timings come from an offline port of the live film rules at 12 studs/s, one player, straight-line walks, 9 s assumed at the pump window. Treat them as estimates.
- **Not done:** no playtest and no runtime-light capture. Sightlines treat glass and thin parts simply.
- [UNCLEAR] How well the film reads in game light. Its path runs under the pump skid (film 3.2 studs wide, skid 3 deep), so the stretch over the valve may be mostly hidden. Check this first in Play. If it is hidden, move the film's path to the front of the skid before tuning anything else.
