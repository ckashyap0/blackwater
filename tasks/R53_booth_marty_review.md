# Bypass booth Marty: lead review

**Verdict: accept the approach, but hold `R53_booth_marty.patch` for one short correction pass.** The chase, wheel noise, CAM 07 and removal logic is sound. Two problems need fixing first: Marty can still be in two places at once, and his model now loads at the moment he is revealed.

I read the handoff, patch, test, landing, cut, lamp and Dosing patches, the specs and the current git source. I ran nothing: no tests, `git apply`, Selene or Studio session.

## Against the assignment

| Asked for | Result |
|---|---|
| Show Marty without `GreyLooks`; keep timing, head turn and empty beat | **Mostly met.** Timing of the model build changed (finding 2) |
| Correct line, only when he is there | **Met.** The config text is right and the caption needs a built figure |
| Roof Marty retired before `GreyFaceAt` | **Met in code** |
| Chase running: empty booth, no caption | **Met** |
| Last wheel noise can't start a chase | **Met.** The noise and the booth opening run without a yield, then the roof Marty is stopped |
| CAM 07 agrees with the booth | **Met in code.** Pictures unverified |
| Never active in two places | **Not met** (finding 1) |
| Late entry and floor removal | **Partial.** One late window is untested (finding 3) |
| `Level3Checks` for normal and chase cases | **Written, not run.** The normal case misses finding 1 |
| Shot list | **Met**, with additions below |
| Lamp closeout | **Met in code.** Unmanaged lamps now share the release path and recover when disabled |
| No production changes | **None visible under `places/`**, but the git status I was given was cut short |

**Reported by Codex, not rerun:** the booth test, 11 cut tests, four lamp combinations, Selene, and the safety check (104 lobby and 264 game scripts).

## Verified findings

### 1. The landing Marty can still be standing there when booth Marty appears
**This blocks integration.**

- The landing Marty leaves only when no living crew member is within 25 studs or can see him (`Level3Floor.luau:363-370`). One idle teammate near the lift can keep him there all floor.
- The landing patch keeps the roof Marty `Hidden` during that time. The booth patch treats `Hidden` as clear and reserves the booth, so both Martys exist.
- **The new normal-case check doesn't catch it.** The landing patch leaves Marty in the test fixture, and the check never removes him or tests for him. It should therefore pass in exactly the state we want to forbid.

**Fix:** also require that `_OnLanding()` is false. If he is still on the landing, leave the booth empty for that run. Don't remove him in front of a player.

### 2. The model is now built on the same frame the light comes on
- Today's code builds and places the model as soon as the sequence starts, up to 2.7 seconds before the light (`MartyGrey.luau:147` and `:163`).
- The patch waits for the reveal, then builds, places and lights him. That removes the hidden loading time, so untextured or missing parts are more likely to show.

**Fix:** build and place him in the dark during the lead time, but only if the booth is reserved. Mark him visible to CAM 07 at the reveal. Destroy him if the reservation or floor has gone.

### 3. A very late entrant can see him flash
- The old code ignored anyone entering after 3.5 seconds. The patch builds the figure for entry at any point before 4.0.
- Someone entering at 3.9 would see him for about 0.1 seconds, then read his line over a dark booth. That plays like a jump scare.
- The test covers 3.3 and 4.5 seconds, but not this window.

**Fix:** from 3.5 seconds on, skip the figure and caption, and keep the booth dark until the empty beat at 4.3.

### 4. The test skips two changed parts
- It replaces `build` with a stub, so it can't show that `GreyLooks` is dropped or when the model is built.
- It stops before `M.Start`, so the new entry cutoff is never run.

### 5. No competing Marty voice found
The roof creak stops once he is retired. The laugh, hum and whisper all hold off after the bypass opens, for longer than he is visible. No change is needed.

## Corrections to the documents

- **Handoff:** the claim that a stopped roof Marty makes the booth safe covers the **roof** actor only. Add the landing rule.
- **Handoff:** say that the test uses a stub model and skips the entry loop.
- **Coordination board, row 6:** it still says "Decided, not drafted". Change it to "Drafted, correction pending".

## Limitations

- **Look unverified:** outline, glass, model loading and caption need Play.
- **CAM 07 pictures:** I couldn't open the local source files. The descriptions are Codex's, and the live image IDs are unknown.
- **Network timing is simulated.** The patch publishes the reservation first, but only a multiplayer run can confirm how it arrives.
- **Dosing Part 1:** I read this patch only for overlap. This is not its review.

## Dependencies

- **Local work below:** none.
- **Patch order:** Dosing Part 1 applies after the booth patch, and both edit `Level3Floor` and `Level3Checks`. Recheck that it still applies.
- **Installation:** live source comparison, the landing Marty playtest, then owner approval for the commit and Studio write.
- **CAM 07 swap:** live image check, then owner approval to upload.

## Next Codex assignment

### 1. Correct the booth patch, one short pass
1. Fix findings 1, 2 and 3 in `tasks/R53_booth_marty.patch`.
2. Extend `R53_booth_test.lua`:
   - landing Marty present: empty booth, no caption, CAM 07 shows `Empty`
   - model exists before the light, and CAM 07 shows him only from the reveal
   - entry at 3.49, 3.5 and 3.9 seconds, through the real `M.Start` loop
   - floor removed during the lead time leaves no model behind
   - the real `build` drops `GreyLooks` and keeps the original textures
3. In `Level3Checks`, clear the landing Marty in the normal case. Add a case where he is still there.
4. Recheck the full patch stack, including Dosing Part 1. Rerun both the booth and Dosing tests.
5. Make the document corrections above.

**Then stop offline booth script work.**

### 2. Main job: a local pair of CAM 07 pictures
The rest of the crew sees Marty only through this monitor. The board already calls for replacing any grey pictures. By Codex's description, the two local pictures don't match each other: one face is barely visible and the other is raised and much clearer.

Prepare candidates from the current Marty model (`BW_Marty_M6.blend`, listed in `CLAUDE.md`):

- **`Lit`:** ordinary clothes and colours, standing still behind the glass.
- **`Eyes`:** same camera, light and pose. Change only the head: a slight turn and the 2° tilt used in the booth.
- **`Empty`:** compare framing with the existing picture. Render a match only if the camera can't be reproduced.
- **Style:** keep the green camera look, but let his face and work clothes read. No grey skin, pale outline, glowing eyes or lunge.
- **Cost:** keep the existing resolution and picture count. No new geometry or lights in the game.

**Done when:** a comparison sheet shows old and new pictures at full size and at monitor size, flipping from `Lit` to `Eyes` moves only his head, and the sources and settings are saved. If the model file is missing, report that and don't substitute an older Marty.

**Limits for both jobs:** scratch and local files only. No Studio writes, uploads, commits or production edits.

### If Game is free in Edit first
Take the queued pipe, lure and pump, then hat rail captures. Then read the three CAM 07 image IDs and photograph the booth glass. If the live pictures already show ordinary Marty clearly and match each other, skip job 2.

**Add to the Play shot list:**
- the dark booth one second before the light, to check that he isn't visible early
- the first lit frame, on a fresh client
- two players, with one idle on the landing: the booth must stay empty

## Owner decisions

**None are needed for the local work.** Later:

1. Chinmay and Ryan approve the booth capture before it is saved.
2. They approve any CAM 07 replacement before upload.
3. Chinmay approves the commit and the combined Studio write.
