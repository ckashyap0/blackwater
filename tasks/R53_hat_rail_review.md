# R53 landing hat rail v2: lead review

**Verdict: accept the rail, hook and Pin geometry as the local candidate.** The kit isn't ready to hand over for a swap. It needs one short finishing pass for hat pose, wet state, atlas size and Roblox placement.

I read the handoff, builder, logs, manifest, `Hats.luau`, the measurement tools and earlier reviews. I viewed all nine state renders, four kit previews, and the colour and roughness maps. I ran nothing and had no Studio access. I couldn't open the Room 2 `manifest.json` because permission was denied.

## Against the assignment

| Asked for | Result |
|---|---|
| Reuse the Room 2 hat | **Met.** The new FBX holds only the rail, hook and Pin |
| One hook, one rail, one set of 1024 at most | **Met**, but half the map is empty (finding 1) |
| Keep the script's structure | **Met as instructions.** Live hierarchy is unmeasured |
| Separate Pin, Z axis along the wall normal | **Met in the export.** Live axis is unmeasured |
| Solve the wet hat | **Partial.** Look proposed; wet maps and script change not made |
| Dry, wet and empty at three distances | **Met** |
| Wet hat clear at 8 studs, not a clue marker | **Met in Blender.** It is darker and has no glow |
| Reimport passes, log saved | **Met per the saved log** |
| Costs and pivots recorded, fit unconfirmed | **Partial.** The hat has no usable Roblox placement (finding 3) |
| No production edits | **None in the session's git status**, which was cut short |

**Reported by Codex, not rerun:** reimport, 0.03° normal deviation, FBX size and the hat-to-hook intersection checks. The saved logs support the reimport, deviation and hat pose. I didn't check the FBX size.

## Verified findings

1. **The top half of the 1024 atlas is unused.** All the artwork sits in the lower 512 rows. Cropping to 1024 × 512 and rescaling the UVs would halve the kit's texture memory without losing detail or rebaking.

2. **At 8 studs the dry hats look like eggs.** The crown faces straight out, so the brim and visor barely show. All the hats also hang at the same angle. This is the main visual weakness, and pose alone may fix it.

3. **The hat can't be placed from the handoff.** It gives only a Blender matrix, in metres.
   - By my conversion, the hat mesh's local **+X** points up when it hangs.
   - The mesh centre also differs from the centre of the hanging bounds by roughly 0.1 stud. Aligning the centres could push the hat into the hook.

4. **A bare hat mesh would start the drip in the wrong place.** `Hats.luau:50-51` uses the hat's local `Size.Y`, which isn't vertical in this pose. I estimate the drop would start 0.02-0.09 studs inside the hat. Wrapping each mesh in an upright `HatN` model should fix this without a script change.

5. **The wet look may need only one new map.** The preview darkens the colour evenly and uses one roughness value.
   - If `SurfaceAppearance.Color` can tint at runtime, only a roughness map is needed. Check the current Roblox documentation first.
   - Up close, the even gloss looks like varnish. Streaks and a wetter lower edge would look more like water.

6. **The wet change can happen in view.** `Hats.luau:111` switches the hat in one frame, within 18 studs, once the crew has met Marty. This is existing behaviour, but the tone change is visible in the 18-stud renders.

7. **Cost depends on crew size.** The script shows one more hat than there are players, up to five. The hats are 83% of the worst case.

| Players | Hats shown | Triangles, before wet floor parts |
|---|---|---|
| 1 | 2 | 20,832 |
| 2 | 3 | 27,716 |
| 3 | 4 | 34,600 |
| 4 or more | 5 | 41,484 |

## Handoff corrections

- **Slot order:** plate 01 is at local X **+2.48** and plate 05 at **-2.48**. From the front, 01 is on the left. Check that live `Hook1` is on the same side, because the script fills slots from 1 upwards.
- **Hat asset:** list the four uploaded texture IDs from `tools/studio/r51/upmap.json:252-255`. Mark the mesh ID as "read from Studio".
- **Hat version:** confirm that the uploaded hat has 6,884 triangles, like the local FBX. The Room 2 handoff records later work on it.
- **Import settings:** ask for `RenderFidelity` Automatic on the hats, and add the crew-size table.
- **Preview coverage:** say that no render shows hats in slots 04 or 05, or the hook swinging.

## Limitations

- Wall fit, landing light, fog, the swing and drip position all need Studio.
- The preview lights are invented, so they don't prove visibility in the game.
- I inferred that baked maps hide the script's current wet effect. It hasn't been tested in Roblox.

## Dependencies

- **Finishing pass:** none.
- **Placement:** the hat rail snapshot, after the pipe and lure captures.
- **Swap:** Claude checks with Ryan, then owner approval for the upload and Studio write.
- **Wet script:** Claude reviews it against live `Hats.luau`. Install it with the new hats, not before.

## Next Codex assignment: finish the hat rail

Finish the queued lure fit probe correction first. Then make one pass in a new `r53_hat_v3` folder and keep v2.

**A. Pose test, before anything else**
1. Render the current pose beside two alternatives that show more brim and visor.
2. Give the five hats small differences in angle.
3. Show all five hats at 8 and 18 studs, with slot 05 wet.
4. Keep the best pose that rests on the hook and clears the rail, wall and neighbouring hats. If neither alternative is clearly better, keep v2's.

**B. Atlas**
1. Crop all four maps to 1024 × 512 and rescale the UVs. Don't remodel or rebake.
2. Rerun the reimport check.

**C. Wet state**
1. Make one wet roughness map, 512 at most, with streaks and a wetter lower edge.
2. Add a wet colour map only if runtime tinting isn't available.
3. Draft `tasks/R53_hat_wet.patch` for `Hats.luau`. Swap each hat once, restore the dry look on cleanup, and leave plain parts working as they do now.
4. Include a way to load the wet map before its first use.
5. Leave the timing alone. Note finding 6 for the playtest.

**D. Placement table**
- Give each hat's position and rotation in Roblox studs, relative to the rail's rear origin.
- Specify an upright `HatN` model around each mesh.

**Done when:**
- the reimport passes and visible density matches v2
- the placement table reproduces the Blender pose within 0.005 studs
- mock tests pass for open, middle, payoff, open then payoff, and abort in each phase
- no temporary wet appearance remains after cleanup
- the patch applies in scratch, Selene shows nothing new and `check_safety` passes
- `R53_work_hat_rail.md` has the corrections above

**Limits:** no Studio writes, uploads, commits, production edits or new hat model. Stop after v3.

**If Game is open in Edit and free, first:** take the pipe snapshot, the lure and pump measurements, then the hat rail snapshot. Also record the live hats' colour and which side `Hook1` is on.

## Owner decisions

**None are needed for the local work.** Chinmay and Ryan decide later:

1. Whether to approve the look, including white hats if the live ones are another colour.
2. Whether to approve the upload and swap, once fit is measured.
3. At the playtest, whether the hat may turn wet in view or should wait until the player looks away. I recommend waiting.
