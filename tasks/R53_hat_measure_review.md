# R53 hat rail measurement check: lead review

**Verdict: accept the capture for its raw data, and make one small addition. It can't confirm fit yet.** It is read-only and matches how `Hats.luau` finds and moves things. But it never measures the wall or floor, and it leaves out two items I asked for.

I read the handoff, both tools, both tests, `Hats.luau`, the bridge, the v2 kit and earlier reviews. I ran nothing and had no Studio access.

## Against the assignment

| Asked for | Result |
|---|---|
| Read-only, Edit only, correct place | **Met in code.** It creates, moves and sets nothing |
| Rail and hooks | **Met for raw capture.** Position, size and pivot |
| Swing axes | **Met.** Uses each `Pin`'s Z axis, as `Hats.luau:131-132` does |
| Hats | **Partial.** Raw data is captured, but not compared with the hook or the new hat |
| `Wet` drop markers | **Partial.** The drop start matches `Hats.luau:50-51`. Floor contact isn't checked |
| Hat colour and `Hook1` side (added in the hat rail review) | **Not met** (findings 1 and 2) |
| Offline test | **Reported by Codex, not rerun:** both tests, StyLua and Selene pass |

## Verified findings

1. **Colour and material aren't recorded.** `describe` (`R53_hat_measure.luau:28-53`) saves transparency and shadows, but not `Color`, `Material`, `MaterialVariant` or `Reflectance`. The owners need the current hat colour to judge white replacements.

2. **The report doesn't say which side `Hook1` is on.** The raw positions are there, but nothing states left or right as seen from the room. The script fills slots from 1 upwards, so a reversed rail would show hats at the wrong end.

3. **Good numbers can hide a badly placed rail.**
   - The wall direction is worked out from the pins themselves (`R53_hat_measure.py:46-52`). If the whole rail is skewed from the wall, `pinAxisErrorDeg` can still read 0.
   - `pinMinusPreview` is centred on the average pin position. It checks spacing and straightness, not position on the wall.
   - Only a separate wall measurement can settle this.

4. **The rail's facing direction matters too.** The handoff says to keep the pivot for distance triggers. `Hats.luau:63-64` also starts the wet footprints 2.2 studs along the pivot's `LookVector`. A replacement with the same position but a different rotation would start the trail in the wrong place.

5. **The part count check is too loose.** The analyser accepts 15 parts or more. The pre-swap inventory lists 48 under this rail: 15 in hats, 25 in hooks and 8 directly under it. A stripped or partly replaced rail could pass.

6. **The tests don't match the live structure.**
   - The mock hats are single parts. The inventory shows three parts under each live hat.
   - Every mock object has the same position and no rotation.
   - The capture's output is never fed into the analyser. The field names match by reading, but no test proves it.

7. **Swing clearance is a small risk.** Only the hook swings, because the hat is already hidden. The decay limits the first swing to about 13.6°, not 16°. By my estimate, the v2 hook tip moves under 0.1 stud sideways, and hooks are 1.24 studs apart. In Play, check how the swing looks and whether it is seen.

## Handoff corrections

- Say that zero pin errors **don't** prove the rail is flush with the wall or correctly placed.
- Say to preserve the pivot's **position and rotation**, and why.
- Add the expected count of 48. Treat a different count as "inspect", since the inventory may be out of date.
- Replace the swing clearance test with a visual check.
- The example command reuses one filename and would overwrite an earlier capture. Add a date or time to it.

## Limitations

- **Never run in Studio.** The live hierarchy, bridge transport and response size are untested.
- **The landing light, fog and drip visibility** still need Play.
- **No player-visible change or game cost** comes from this work.
- The git status I was given was cut short, so I can't fully confirm that no other files changed.

## Dependencies

- **Offline additions:** none.
- **Capture:** Game open in Edit and free, after the pipe, lure and pump captures.
- **Swap:** measured fit, Claude's check with Ryan, then owner approval.

## Next Codex assignment: hat rail v3, with one probe addition

**First, do the queued v3 pass** exactly as written in `R53_hat_rail_review.md`, parts A to D: pose, atlas, wet state and placement table. It is the work players will see. I found no `r53_hat_v3` output yet.

**Then add part E, in the existing `tasks/R53_hat_measure*` files:**

1. Record colour, material, material variant and reflectance for every part.
2. Cast rays both ways along the wall direction from each pin, ignoring the rail. Record the part hit, distance and surface normal.
3. Cast a ray down from each drop start, ignoring the rail. Record the first surface hit and its height difference from the `Wet` marker.
4. Mark any missed ray as **unproven**. Rays hit collision shapes, not the visible mesh.
5. In the report, add:
   - the side `Hook1` is on, as seen from the room
   - the angle between the rail's `LookVector` and the direction out from the wall
   - each hat's offset from its pin, in the rail's own axes
   - the gap from the pins to the wall, compared with v3's placement table
   - a warning if the part count isn't 48
6. Test with:
   - three-part hats on a rotated rail
   - a rail skewed from the wall
   - reversed hook order
   - a missed ray
   - the real capture output passed through the analyser

**Done when:**
- v3 meets its existing criteria
- the skewed and reversed rails are both flagged
- all tests pass and Selene is clean
- `R53_work_hat_measure.md` has the corrections above

**Then stop offline probe work on the hat rail.**

**Limits:** no Studio writes, uploads, commits or production edits.

**If Game is free in Edit before part E is done:** run the current capture in its queued order. Its raw data is still useful. Also take one straight-on shot and one side shot of the rail, to show hat colour, `Hook1` side and wall contact.

## Owner decisions

**None are needed for this work.** The look, the upload and swap, and whether the hat may turn wet in view stay with Chinmay and Ryan, as listed in `R53_hat_rail_review.md`.
