# Lamp transitions: lead review

**Verdict: accept step 6 as the local candidate and lift the hold on it.** All three parts of the assignment are met in the code. The far-lamp patch needs one small correction for lamps the hall controller doesn't manage, and that correction should be installed together with step 6.

I read the handoff, the three patches, the test, the current git source and the specs. I ran nothing: no tests, `git apply`, Selene or Studio session.

## Against the assignment

| Asked for | Result |
|---|---|
| A1. Release runs from `RenderStepped` | **Met.** `stepLamps` runs in the `M.Start` callback |
| A2. Figures and sounds still clear at once | **Met.** `X.Abort`, `busy` and the abort line are unchanged |
| A3. Takeovers blend from the current level | **Met.** Limited to one full brightness range per second |
| A4. 1/30 s cap during a blackout | **Met** |
| A5. Instant clear on floor removal and shutdown | **Met** |
| B1. Lamp checked before the beat is spent | **Met.** `FarLamp` runs before `ctx.claim()` |
| B2. Filler abort uses the release path | **Partial.** Managed lamps only (finding 1) |
| C. Real abort path, four frame rates, both event orders | **Met in the test code**, with one gap (finding 1) |
| Scratch only | **No `places/` changes in the git status I was given**, which was cut short |

**Reported by Codex, not rerun:**
- All four patch combinations and the 11 cut cases pass.
- Selene shows nothing new, and the safety check passes on 104 lobby and 264 game scripts.
- The old step 6 fails on frame 1 with the real abort path.

## Verified findings

### 1. An unmanaged far lamp can stay dim for the rest of the floor
**Where:** `Fillers.luau:96-106`, and `FarLamp` in `R53_filler_lamp.patch`.

The beat's comment says "high-bay lamp", but the code picks any lit lamp 40-120 studs away. For a lamp outside the managed list, `FarLamp` returns `nil` and the old code runs. That code never registers the lamp as in use. If a warning starts while the lamp is held at 25%:

1. The warning records 25% as the lamp's normal brightness.
2. The warning changes the lamp, so the filler sees an outside write and gives up its restore.
3. The warning ends and "restores" the lamp to 25%.

- **Likelihood:** rare. The beat plays at most once a run, and the clearest window is its 1.2 s hold.
- **Already in git:** yes, but the slow dip makes it more likely. That dip changes the lamp on the next frame, before the filler can clean up. It runs with either reduced setting, or for everyone with step 7.
- **Why the test misses it:** the warning takeover and runner abort cases use only the managed lamp (`pick=h`). The unmanaged lamp is tested only for a full fade.

### 2. A lamp switched off mid-dip keeps its dimmed level
If an unmanaged lamp is disabled during a cue, `writeLamp` drops it without restoring its brightness. The old `breathe` did restore it. I found no Floor 3 script that triggers this on these lamps, so treat it as a low-priority safeguard.

### 3. What holds up
- **The maths matches the reported peaks.** At 60 fps from a base of 10, I calculate 0.167 for the takeover limit, 0.195 for a release from 22%, and 0.200 for one from 20%.
- **Power cut:** hall power falls faster than the lamp recovers at all four tested frame rates, so no brightening is expected.
- **Old cues can't overwrite new ones.** The previous owner is marked as skipped at takeover.
- **Cost is small.** Only lamps in transition are stepped, with no new floor scans.

## Handoff corrections

- Say that the far-lamp takeover and abort results cover **managed lamps only**.
- Change the filler patch from "optional" to "**install with step 6**, unless the owners cut the beat". If they cut it, remove the beat itself.
- In `R53_work_lamp_warning.md` and `R53_work_breathe_ease.md`, delete the superseded abort and takeover text. A note at the top isn't enough for whoever installs this.

## Limitations

- **Look not verified.** Glass, unmatched shafts, blackout readability and `breathe` at full strength need Play.
- **TimeSlip still conflicts with the high bays.** It writes their brightness directly, and `FiltrationController` overwrites it every frame. This predates the patch. Check whether its 1974 hall looks right.
- **Event timing is simulated.** The test delivers the camera cut and power loss in the same frame. In a live game they could arrive slightly apart.

## Dependencies

- **Correction below:** none.
- **Installing step 6:** the five earlier patches, a comparison with live source, and owner approval. The last two R54 commits are marked "NOT in Studio yet".
- **Booth draft below:** none for scratch work. Installation waits for the landing Marty playtest.

## Next Codex assignment: Marty in the bypass booth, scratch draft

This is the next change players will see. Row 6 on the board is decided but not drafted. I keep integration, and Codex may draft it.

**First, close the lamp work in one short pass**
1. Make `FarLamp` handle unmanaged lamps through the same ownership and release path. `writeLamp` already protects them from outside writes.
2. Restore the base brightness when an unmanaged lamp is dropped because it was disabled.
3. Test an unmanaged lamp with a warning during the fade and the hold, and with a runner abort. Cover normal, both reduced settings and step 7. It must end at its original brightness.
4. Rerun the four combinations, then stop lamp work.

**Then draft `tasks/R53_booth_marty.patch`**
1. **`MartyGrey.luau`:** show the figure and remove `GreyLooks` without applying it. Keep the timing, head turn and empty-booth beat.
2. **His line:** "It's open. Go back up to the lift." Turning the figure on also turns the caption back on (`:183`), so check the text in `Config.Grey.Line`.
3. **`Level3Floor:_OpenBypass`:** send the roof Marty away before `GreyFaceAt` is published. If a chase is running, leave the booth empty, with no caption.
4. **Check the wheel noise.** `Level3Floor.luau:688` makes a full-strength noise just before `_OpenBypass`. Prove it can't start a chase while he is in the booth.
5. **CAM 07** (`BlackWaterController.luau:180-199`): it must show an empty booth whenever the booth is empty. List the `Lit` and `Eyes` image IDs for a visual check. Don't make replacements yet.
6. **`Level3Checks`:** cover both the normal and chase cases.

**Done when:**
- mock tests pass for no chase, a chase already running, noise on the last wheel turn, a player entering late, and floor removal mid-sequence
- Marty is never active in two places
- CAM 07 and the booth always agree
- the patch applies after the landing patch and the rest of the stack, Selene shows nothing new and `check_safety` passes
- `tasks/R53_work_booth_marty.md` lists the shots needed in runtime light, through the glass

**Limits:** scratch only. No Studio writes, uploads, commits or production edits. No lunge, stinger or new sound.

Keep hat measurement part E queued after this. If Game is free in Edit, take the pipe, lure and pump, then hat rail captures first. Add close shots of the booth glass and both CAM 07 pictures.

## Owner decisions

**Needed now:** none.

**Before installation:** approve the commit and the combined Studio write.

**At the playtest:**
1. Choose the mild flicker (step 6) or the single slow dim (step 7). I still recommend step 7.
2. Approve `breathe` at full strength, or ask for a gentler one.
3. Keep or cut the far-lamp beat.
4. Chinmay and Ryan approve the booth capture before it is saved.
