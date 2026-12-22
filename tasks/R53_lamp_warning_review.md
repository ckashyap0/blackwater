# R53 Filter 4 fade and lamp warning: lead review

**Verdict: accept the cut patch as it stands. Revise the lamp patch once before integration.**

- **Cut patch:** all four corrections from my last review are in.
- **Lamp patch:** it fixes the overwritten dips, but the shipped dip is much weaker than the handoff's test shows. It also makes one ambient scare far stronger.

I read the handoff, both patches, both harnesses and the current source. I had no way to run anything, so I ran no tests, `git apply`, Selene or Studio session.

## Against the assignment

| Asked for | Result |
|---|---|
| Hold Marty and touches 0.5 s past the cut | **Met.** `Step` and the touch handler share one test, and `InCut()` is unchanged |
| Keep spawn protection across the cut | **Met.** Only entries still active when the hold began are extended |
| Test a touch before the first resumed step | **Met.** The case would now fail if that guard were removed |
| Studio check cannot fail on equal timestamps | **Met.** Not run |
| One brightness writer for each high bay | **Met** for Marty's warnings, scare cues and `breathe` |
| Clear dips when the warning or floor ends, or the client stops | **Met by reading.** The harness covers only the two cleanup helpers |
| One slow dim with either reduced setting | **Met** |
| Test the real source | **Partly met.** The functions are real, but the dip level is not (finding 1) |
| No new lights, instances or per-frame floor scans | **Met** |
| No production edits | **Met.** The three production scripts I read do not contain the patches |

## Verified by reading

- **Overlapping cues are safe.** A newer cue takes the lamp and keeps its true base brightness. The older cue can no longer restore over it.
- **Random full-brightness steps do not end a warning.** Only an explicit `lampK(set,1)` does.
- **Shutdown order is safe.** The render connections stop before the last dips clear.
- **Blackout still applies.** Base, hall power and dip multiply together.

## Findings

### 1. The shipped dip is 25%, not 65%
**Where:** `Config/Level3.luau:93-96`, `R53_lamp_test.lua:35`.

The game sets `Flicker.Low=.75`, with a photosensitivity note to keep it at 0.7 or higher. The harness supplies its own value of 0.35.

| From base 10 | Handoff | Shipped setting |
|---|---|---|
| Dip with power on | 3.5 | **7.5** |
| Dip in the blackout | 0.175 | **0.375** |

The persistence result still holds. The strength does not: players get a mild flicker, and in the blackout the high bays only move from 5% to 3.75%.

**Fix:** read `Low` from the real config in the harness and correct the handoff. Do not lower the shared setting.

### 2. The `breathe` scare becomes much stronger
**Where:** `MartyF3Client.luau:1084-1117`.

`breathe` dims every lamp within 85 studs to 22%, three times. It then holds them near 20% for up to 2.2 s and returns to full in one step. High bays used to overwrite this, so the patch will show it at full strength for the first time. The handoff does not mention it.

This matches the scare's written intent, so I would keep it. It needs its own look in Play, including the sudden return to full light.

### 3. Dust shafts stay bright under dimmed lamps
**Where:** `FiltrationController.luau:209-214`, `:231`.

Shafts follow hall power but not the new dip. During `breathe`, a lamp at 20% would keep a full-strength beam below it.

**Fix:** ease each shaft towards its own lamp's dip. Cover both shaft writes, and reuse the lamp links already stored at bind time.

### 4. The event paths are untested
The harness does not run `telegraph`, `breathe` or the floor-change cleanup in `M.Start`. The handoff says the full lifecycle is not simulated. Add the cases listed below.

## Reported by Codex, not rerun

- The revised cut patch passed 11 cases. The earlier draft failed `spawn`, `fade` and `fadeTouch`.
- The lamp harness fails before step 6 and passes after it.
- All six patches apply in order to `45caa13`.
- Selene shows nothing new, and safety checks pass on 104 lobby and 264 game scripts.

## Limitations and dependencies

- **Look not verified.** Mocks do not show fog, exposure, streaming or how clear the warning is.
- **Blackout coverage is unknown.** It depends on lamps outside `HighBays`, such as the hall emergency lamps. The Studio count is still pending.
- **Lamp glass may stay bright.** The patch changes light output only. Check this in Play before adding work.
- **Integration order:** landing, window v2, serial, checks, cut, then the revised lamp patch.
- **Git is ahead of Studio.** The last two R54 commits are marked "NOT in Studio yet" and touch Marty's chase and catch. Compare live source again before any combined write.
- `Level3Checks` has still never run with these patches.

## Owner decisions

**Needed now:** none.

**Before installation:** approve the commit and the combined Studio write.

**At the playtest:**
1. Choose the warning style: the current mild flicker, or one deeper slow dim. I recommend the slow dim if the flicker is easy to miss.
2. Approve `breathe` at full strength, or ask for a gentler version.

## Work that can proceed locally

**Claude**
1. Fix the two open landing faults.
2. Integrate window v2, serial and the checks.
3. Integrate the cut patch. It does not need to wait for the lamp revision.

## Next Codex assignment: finish the warning, then build the lure lamp

**Goal:** one Play session can settle the warning, and the Dosing Room art keeps moving.

**A. Revise `tasks/R53_lamp_warning.patch` and its harness**
1. Make the dust shafts follow the dip smoothly.
2. Read `Flicker.Low` from the real config, and correct the handoff numbers.
3. Add cases for:
   - a full `telegraph`, ending at exact base brightness
   - `breathe` interrupted by a warning, with no late restore
   - `breathe` interrupted by the blackout
   - the floor being removed mid-warning
   - a shaft dimming and recovering with its lamp
4. If `telegraph` or `breathe` cannot load without copying their logic, report that.

**B. Draft `tasks/R53_lamp_warning_slow.patch` as an option**
- Apply it on top of A. Change only Marty's drop warning in `MartyF3Client`.
- Use one smooth dim to about 35%, back to full by 3.7 s. Leave sound and the 4 s length alone.
- Keep the gentler 75% level for players with either reduced setting.
- Mark it **not for installation** until an owner chooses it.

**C. Continue the queued lure lamp and switch kit**
Follow sections B and C of the assignment in `R53_pump_tag_review.md`. Tag v3 is already delivered, so skip section A. I found no lure lamp files yet.

**Done when:**
- A applies after the first five patches, and B applies after A
- Selene shows nothing new and `check_safety` passes
- `R53_work_lamp_warning.md` has the corrected numbers, the `breathe` change and **look not verified**
- the lure kit meets its existing done list

**Limits:** no Studio writes, uploads, commits or production edits. Do not change `Flicker.Low`, the blackout level or any sound.

**If Game is open in Edit and free, first:**
1. Take the pipe snapshot.
2. Count enabled lamps outside `HighBays` within 70 studs of several likely drop spots.
3. Record the high bays' real base brightness.
4. Take the tag, lamp and switch measurements already listed in `R53_pump_tag_review.md`.
