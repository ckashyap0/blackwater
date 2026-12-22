# Dosing Part 1: lead review

**Verdict: accept the design, but hold `R53_dosing_part1.patch` for one small correction.** The delayed film, lamp hint, timeout and fallbacks are right. The added valve latch isn't: it can refuse the valve while it is visibly dry, and it shortens the player's working time.

I read the handoff, patch, test, specs, patch stack and current git source. I ran nothing: no tests, `git apply`, Selene or Studio session.

## Against the assignment

| Asked for | Result |
|---|---|
| Film wakes 1 second after SET; doorway trigger kept without a dose job | **Met** |
| Switch opens on first lamp out or after 15 seconds | **Met.** The timeout also updates the prompt |
| Missing film or first lamp never holds the switch | **Met** |
| "By the door" kept; lamp timings unchanged | **Met** |
| Objective steady, prompts match it | **Objective met.** The valve latch goes too far (finding 1) |
| Six `Level3Checks` cases | **Written, not run.** Check 1 covers one position only (finding 3) |
| Mock tests | **Present**, with gaps (finding 2) |
| Fast valve result reported, no retuning | **Met** |
| Applies after the booth patch | **Consistent by reading.** Line offsets match the revised booth patch |
| No production edits | **None visible under `places/`**, but the git status I was given was cut short |

**Reported by Codex, not rerun:** clean reapplication, the Dosing and booth tests, Selene (19 existing warnings, no errors) and the safety check (104 lobby, 264 game scripts).

**My checks, by reading and hand calculation:**
- **4.22 seconds is correct** for the fastest valve finish. The needle waits alone take 2.42 seconds.
- **No fast-hold modifier affects this valve in git.** Only the Floor 5 vent code and slip hazards change hold times.
- **An empty target list is safe.** `ObjectiveController.luau:409-412` simply shows no outline.
- **The no-pump check is sound.** `FloorRefs` looks again after the pump is destroyed.

## Verified findings

### 1. The valve can lock while it is dry
**This blocks integration.**

Once the film has covered the valve, `_DosingValveReady` requires the second lamp to be lit, even if the film has moved away. This causes two problems:

- **The valve locks when the lamp goes out, not when the film returns.** Publishing then disables the prompt, which cancels a turn in progress (`InteractionService.luau:101-114`). The game gives the reason as black water before any has arrived.
- **Drawing the film off with a torch no longer frees the valve.** That is the rule this room teaches. The comment at `Level3Floor.luau:175` confirms torches can pull the film across the valve.

**Estimated cost to a solo player**, worked out from the spec's timings and the 11-second lamp cutoff:

| | Dry valve time | Spare after the walk and three clean turns |
|---|---|---|
| Before, torch on | 9.8 s | about 4.5 s |
| Before, torch off | 14.8 s | about 9.5 s |
| With this patch | about 7.8 s | about 2.5 s |

The spec says lamp timing and valve interaction are not the problem, so this patch shouldn't tighten either.

**The latch isn't needed for the lesson.** While the first lamp is lit, the film ignores torches and only moves towards that lamp. It shouldn't uncover the valve during that stage.

**Fix:**
```lua
function Floor:_DosingValveReady()
 if self._windows and not self._windows:Passed('Dose') then return false end
 return not self:_DosingCovered()
end
```
Keep the objective latch. The valve prompt may appear while the objective names the lamp. That is how it works today, and it helps the player.

### 2. The tests miss the second half of the room
- Nothing tests the second lamp going out, or a torch drawing the film away.
- The handoff says coverage still blocks turning while the lamp is lit. The code does this, but the test's film is already clear at that point.
- The flicker loop expects the dry valve to stay locked, so it must change with the fix.
- The fast valve test sets coverage by hand at 2.81 seconds. It proves the gate works, not when the film arrives.

### 3. A sleeping film can still kill a torch
- The torch check includes sleeping films (`BlackWaterReach.luau:203-211`). A torch within 6 studs of the film's resting stretch can die before SET.
- `Level3Checks` places the employee at the pump part's centre, not where a player stands or walks.
- This is existing behaviour. I don't have the live path, so I can't say whether it happens here.
- **Check in Edit:** read `Reach1`'s `Points` and `RestLength`, then compare them with the walk to the pump. Don't change the shared rule before that.

### 4. A long reconnect pause can use up the timeout
The 15 seconds use server time, which keeps running while the floor is suspended. The hint could then appear early. Nothing gets stuck, so no change is needed now.

## Corrections to the documents

- **`R53_work_dosing_part1.md`:**
  - replace the latch paragraph with the corrected rule
  - remove the fast-hold check, or name the modifier it means
  - say that the 2.8-second arrival is an input to the test
- **`Level3Floor.luau:8`, in the patch:** the header still says the film wakes when the crew comes in. Change it to "after the dose is set".
- **`R53_coordination.md`, row 3:** change to "Reviewed, valve correction pending".

## Limitations

- **Film visibility is unknown.** Its path runs under the pump skid. If the player can't see it there, this patch won't teach the lesson.
- **My timing figures are estimates** built on the spec's own offline model.
- **Not tested in Studio:** real prompts, torch behaviour, phone reach and two-player timing.

## Dependencies

- **Correction below:** none.
- **Integration (Claude):** the corrected patch, then a comparison with live source. Git now also holds R54 fixes that its commits mark as not yet in Studio.
- **Lesson approval:** Part 2's switch move, Part 3's briefing and one Play session.

## Next Codex assignment

### 1. Close Dosing Part 1, one short pass
1. Apply the finding 1 fix and correct the header comment.
2. Extend `R53_dosing_part1_test.lua`:
   - second lamp out, film still away: valve usable, objective names the lamp
   - film returns: valve locks
   - film drawn off with no lamp lit: valve usable, objective steady
   - second lamp lit, film still on the valve: valve locked
3. In `Level3Checks`, add the "second lamp out, film away" case.
4. Reapply the full stack. Rerun the Dosing and booth tests, Selene and the safety check.
5. Make the document corrections.

**Then stop offline Dosing work.** I only need to check the changed lines before integration.

### 2. Main job: matching CAM 07 pictures
I found no handoff for this in `tasks/`. If it is already under way, finish that version. Follow `R53_booth_marty_review.md`, "Next Codex assignment", section 2.

- **Why:** this monitor is the rest of the crew's only view of booth Marty.
- **Make:** `Lit` and `Eyes` from `BW_Marty_M6.blend`, with the same camera, light and pose. Only the head moves.
- **Look:** ordinary face and work clothes, with no grey skin or pale outline.
- **Cost:** same resolution and picture count.
- **Done when:** a sheet compares old and new at full and monitor size, with sources saved.
- **If the model file is missing:** report it. Don't use an older Marty.

**Limits for both:** scratch and local files only. No Studio writes, uploads, commits or production edits.

### If Game is free in Edit first
1. Take the pipe, lure and hat rail captures, in that order.
2. Read `Reach1`'s path and resting length, and photograph the film's route from the pump at eye height.
3. Read the three CAM 07 image IDs. If the live pictures already match and clearly show ordinary Marty, skip job 2.

## Owner decisions

**None are needed for the local work.** Later:

1. Chinmay approves the commit and the combined Studio write.
2. Chinmay and Ryan approve the booth capture and any CAM 07 replacement before upload.
3. Chinmay decides whether to move the film's path, only if Play shows it is hidden under the skid.
