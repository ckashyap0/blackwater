# R53 lure lamp and switch v1: lead review

**Verdict: accept v1 as proof of the design, but don't upload it.** The shapes, cost and exports meet the brief. The queued v2 should go ahead with the additions below, which cover lamp state, wasted texture space and label room.

I read the handoff, builder, bake code, logs, manifest and git source. I also viewed all 12 state renders and the colour map. I ran nothing and had no Studio access.

## Against the assignment

| Asked for | Result |
|---|---|
| Caged lamp, worn housing, believable mount, separate lens | **Met** |
| Enclosed switch, conduit entry, separate lever | **Met** |
| Space for the existing label plate | **Unproven.** The clear area is small (finding 3) |
| About 3,000 and 1,500 triangles, one 1024 set | **Met.** 2,156 and 1,496 |
| Lit, dead, on and off at close range, 8 and 28 studs | **Met.** Lit and dead differ at 28 studs under the test lights |
| Saved export check, fit marked unconfirmed | **Met** |

**Reported by Codex, not rerun:** the Blender reimport, 0.03° normal deviation and file sizes. The sizes, pivots, triangle counts and density in the handoff match the saved manifest and logs.

## Verified findings

1. **Three of the four lamps never receive their "dead" look at floor start.**
   - Only `DosingLure1` starts lit. The others are set to `Lit=false` (`Level3Floor.luau:442-447`).
   - `SetLure` exits early when the state hasn't changed (`BlackWaterReach.luau:69`), so it doesn't paint them.
   - Each new lens must therefore be **installed already dead**: Glass, colour 70, 64, 54, light off.

2. **The lens position affects gameplay.** The film measures its distance to the lamp part's position (`BlackWaterReach.luau:157-178`). Moving that part during a swap could change when the film reaches the lamp. The light must also sit inside the lens part, or `SetLure` won't switch it.

3. **Label space is about 0.27 studs high when the lever is up.** I calculated this from the top of the raised handle to the bottom of the upper screws. The real plate size is unknown.

4. **Hidden faces waste about 15% of the texture.** These are my estimates from the colour map:
   - **Lamp, about 10%:** four full discs belong to the two guard rings (`f3_lure_lamp.py:23`). Each ring sticks out 1 mm past the cap, so the bake keeps the whole disc.
   - **Switch, about 5%:** two hollow rectangles match the hidden joint between the body and cover (`:42-44`).

   The lens uses roughly another 9%. Removing all of this could bring the median close to 240. My earlier "about 235 at best" assumed the v1 faces stayed.

5. **The lever has no game animation.** The existing lever code only handles parts with a `SwitchLever…` ref and circuit timing (`MechanismController.luau:222-226`). Without new script work, the new lever would stay in one position.

## Handoff corrections

- The dead lens renders **pale grey**, not "dark grey".
- State the lever direction for Roblox: **+38° about local X is up (on), −38° is down (off)**. The builder's note uses Blender's opposite sign.
- Add findings 1 and 2 as installation rules.

## Limitations

- The bright patch in the test scene hides true contrast. No near-dark view exists yet.
- The lens is only about 9 pixels tall at 28 studs on a 390-pixel-high view.
- Mount, plate, conduit and light positions are unknown. The hatch switch has four parts and the other two have two, so one design may not fit all three.
- Git may differ from Studio.
- The outputs are in `art/hq/out/`, on this PC only. Keep the v1 folder until v2 is accepted.

## Dependencies

- **Swap:** Studio measurements, accepted v2 renders and owner approval.
- **Switch position:** Dosing Part 2, owned by Claude.
- **Lever motion:** a separate Claude script task, if wanted.
- **Final contrast:** a Play session, including the blackout. Also check whether the cage or lens blocks the light.

## Next Codex assignment: lure kit v2

This is the already queued `lure_density` job, not a second one. Follow the v2 section of `R53_pump_tag_v3_review.md`, building in `r53_lure_v2`, with these additions:

1. **Lens:** no baked maps and outside the shared texture set. Its default state is dead.
2. **Guard rings:** replace the two solid discs with narrow rings that keep the same visible lip.
3. **Switch joint:** remove the hidden body front, cover back and gasket faces, using the builder's `cull` option. The switch is 4 triangles under its limit, so don't add detail without removing some first.
4. **Density:** aim for a visible median of at least 230 and a minimum of 128. If it falls short, report the figure and don't add a second texture set.
5. **Label check:** add a straight-on close view with the lever up. State the clear width and height in studs.
6. **State renders:** use the game's lit and dead colours, plus the near-dark pair at 28 studs.
7. **Cable fitting:** smooth the eight-sided one on the lamp, as already queued.

**Done when:**
- the reimport passes and its log is saved
- lit and dead are distinct at 28 studs in near darkness
- overall sizes, pivots and lever travel are unchanged
- `R53_work_lure_lamp.md` has the corrections above, with fit still **unconfirmed**

**Limits:** no Studio writes, uploads, commits or script edits.

**If Game is open in Edit and free, first:** take the queued pipe snapshot. Then record these for all four lamps and three switches:
- the position and size of each part carrying a `Ref`
- light type, range, shadows and parent
- label plate size
- conduit entry point

## Owner decisions

**None are needed for v2.** Chinmay decides later:

1. Whether to approve the v2 look, upload and swap.
2. Whether the lever should move. I recommend yes, because it confirms the player's action. It can follow the art swap.
