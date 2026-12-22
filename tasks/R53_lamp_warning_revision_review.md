# R53 lamp warning revision: lead review

**Verdict: accept both patches in design. Make one small correction to `breathe` before step 6 is installed.** The slow variant is a sound option and stays uninstalled until an owner chooses it.

I read the handoff, both patches, the harness, my earlier review and the current git source. I had no way to run anything, so I ran no tests, `git apply`, Selene or Studio session.

## Against the assignment

| Asked for | Result |
|---|---|
| Dust shafts follow the dip smoothly | **Met for shafts linked to a lamp.** See finding 3 |
| Read `Flicker.Low` from the real config | **Met.** The harness parses `Level3.luau` and gets 0.75 |
| Correct the handoff numbers | **Met.** 7.5 with power on, 0.375 in the blackout |
| Full `telegraph`, ending at exact base brightness | **Met** |
| `breathe` interrupted by a warning, no late restore | **Met** |
| `breathe` interrupted by the blackout | **Partly met.** Only the settled level is checked (finding 2) |
| Floor removed mid-warning | **Met** |
| Shaft dims and recovers with its lamp | **Met** |
| Optional slow patch, drop warning only | **Met.** 35%, back to full at 3.7 s, sound and length unchanged |
| 75% minimum with either reduced setting | **Met for Marty's warnings and scare cues.** `breathe` ignores both settings (finding 1) |
| No production edits | **Met.** Git status shows nothing changed under `places/` |

## Verified findings

### 1. `breathe` ignores the reduced motion and flashing settings
**Where:** `MartyF3Client.luau:1084-1117`, and the same function in step 6.

Every full `breathe` ends by jumping from 20% to 100% in one frame. High bays used to overwrite this, so step 6 makes it hall-wide for the first time. The function never checks `EHReduceMotion` or `EHReduceFlashing`. I missed this in my last review.

The floor already has a precedent: `TimeSlip.luau:112` swaps its blink for a 1.5 s fade with either setting on.

### 2. A power cut during `breathe` brightens the hall first
Hall power falls over several frames, but the dip clears at once. By my calculation at 60 fps, a lamp at 22% jumps to about 80%, then takes about a quarter of a second to fall back below 22%.

It should be rare, and the Filter 4 cut's fade to black will hide part of it. It is still the opposite of a power cut. The harness passes because it checks only after 400 frames.

**One fix covers both.** Ease the lamps back over about 1 s when `breathe` ends early, or when either reduced setting is on. Send the ease through `lampK`, so a newer warning still takes over. Keep the sudden return for a normal, full-length `breathe`.

### 3. Some flickering lamps' shafts may not follow the dip
A shaft follows only if it hangs within 2 studs of an `HBLight` part. Shafts matched only by `BWShaft` have no lamp link, so they stay bright. The harness gives its test shaft both links, so it cannot show this. Git does not say whether any such shafts exist, so count them in Studio before adding code.

### 4. The harness never tests the random flicker
Its random value is fixed at 0.99 (`R53_lamp_test.lua:63`), so lamps stay dipped for the whole normal warning. `X.Abort` is also bypassed, because `guard` is a stub. The code reads correctly in both cases, but the handoff should state these limits.

### 5. Neither variant makes the blackout warning clear
In the blackout, high bays go from 5% to 3.75% with step 6, or to 1.75% with step 7. Visibility there depends on lamps outside `HighBays`, which are still uncounted.

### 6. The same overwrite hides another scare (existing fault)
**Where:** `F3Beats/Fillers.luau:91-110`.

The "one far lamp dims" beat should fade a lamp to 25% over 3 s. If it picks a high bay, `FiltrationController` overwrites it within a frame and the beat gives up. Its one use per run is spent with nothing to see.

`TimeSlip` also writes high-bay brightness. Its colour and on/off changes should still work, so only check it in Play.

## Reported by Codex, not rerun

- The harness fails before step 6 and passes on both variants.
- All seven patches apply in order to `45caa13`, and all 11 cut cases pass.
- Selene shows nothing new, and safety checks pass on 104 lobby and 264 game scripts.

## Handoff corrections

- Add findings 1, 2 and 4 to `R53_work_lamp_warning.md`.
- Its last paragraph still says "all six" patches. Update or remove it.
- The coordination board's Dosing Part 3 entry still says "Use the second build". Change it to v3.

## Limitations and dependencies

- **Look not verified.** Glass, fog, exposure and real lamp brightness need Play.
- **Integration order:** landing, window v2, serial, checks, cut, then corrected step 6. Step 7 goes on top only if chosen.
- **Git is ahead of Studio.** The last two R54 commits touch Marty's chase and catch and are marked "NOT in Studio yet". Compare live source before any combined write.
- `Level3Checks` has still never run with these patches.

## Owner decisions

**Needed now:** none.

**Before installation:** approve the commit and the combined Studio write.

**At the playtest:**
1. Choose the mild flicker (step 6) or the single slow dim (step 7). I recommend step 7, because one deeper dim is easier to notice than brief 25% dips.
2. Approve `breathe` at full strength, or ask for a gentler one.

## Work that can proceed locally

**Claude**
1. Fix the two open landing faults.
2. Integrate window v2, serial, checks and cut. None of them waits for the lamp correction.
3. Review lure kit v2, which is already delivered.

## Next Codex assignment: close the lamp work, then the landing hat rail

**A. Correct `breathe` in `R53_lamp_warning.patch`**
1. Add the 1 s ease described above.
2. Test a power cut at the bottom of a breath. Check every frame: brightness must never rise above its level at the cut.
3. Test both reduced settings to the end of a full `breathe`. No single-frame jump is allowed.
4. Add one normal warning with changing random values.
5. Confirm step 7 still applies on top.

**B. Draft `tasks/R53_filler_lamp.patch`, separate and optional**
- Make the far-lamp beat use the same dip system for high bays. Leave other lamps, timing and depth alone.
- Test a full fade, a warning interrupting it, and a power cut.

**C. Build a local hat rail kit**

The rail is on the landing wall, near the start of the floor. It is still about 43 simple parts, and it carries a three-part story beat.

1. **Reuse the hard hat** from the Floor 2 Room 2 kit (`f2_room2_clearwell_b.py:1107`). It is already built and uploaded. Do not model a new one.
2. **Build one hook and one rail** in `art/hq/kits/f3_hat_rail.py`, sharing one texture set of 1024 at most.
3. **Keep the script's structure** (`F3Beats/Hats.luau:26-37`, `:127-132`): `Hook1-5`, `Hat1-5`, `Wet1-5`, and a separate `Pin` in each hook with its Z axis along the wall normal.
4. **Solve the wet hat.** The script darkens the part's colour and raises its reflectance. A baked `SurfaceAppearance` would be expected to hide both, as with the lure lens. Propose a wet look and state any script change it needs.
5. **Render** dry and wet at close range, 8 and 18 studs, plus an empty hook. The wet hat must stand out at 8 studs without looking like a clue marker.

**Done when:**
- A and B apply in order, Selene shows nothing new and `check_safety` passes
- the hat rail reimport passes with its log saved
- `tasks/R53_work_hat_rail.md` records triangles, textures, pivots and wet-state needs, with fit marked **unconfirmed**

**Limits:** no Studio writes, uploads, commits or production edits. Do not change `Flicker.Low`, the blackout level or any sound. The hat rail sits in the anomalies set, so Claude checks with Ryan before any swap.

**If Game is open in Edit and free, first:**
1. Take the queued pipe snapshot and the tag, lamp and switch measurements.
2. Count enabled lamps outside `HighBays` within 70 studs of several likely drop spots.
3. Record the high bays' real base brightness.
4. List any shaft with `BWShaft` but no `HBLight` within 2 studs.
5. Measure the hat rail, hooks, pins and hats.
