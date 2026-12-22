# R53 pump tag v3: lead review

**Verdict: accept v3 as the final local candidate.** All three model corrections from review A are done, and the placement notes are in the handoff. Don't build a v4 before the control box is measured. The remaining corrections are to notes only.

I read both handoffs, the builder, logs, manifest and relevant git source. I viewed all six v3 panel renders and compared the straight view with v2. I ran nothing and had no Studio access.

## Against review A

| Asked for | Result |
|---|---|
| Underline "off" only | **Met.** Both strokes sit under the word (`f3_pump_tag.py:40`) |
| Phone views at 4 and 6 studs | **Met.** The camera distances and 70° view are correct in the builder |
| Heavier pen, better use of space, same card | **Met.** Lines 2 to 4 are wider, and the card is still 1.28 × 1.20 studs |
| Save the reimport output | **Met.** `verify.log` is beside the manifest |
| Placement notes | **Met.** Parent, anchoring, collision flags, flicker and torch-off test are all listed |
| Update the existing handoff | **Met.** The separate v3 page repeats the same text |

**Reported by Codex, not rerun:** the Blender reimport, 0.03° normal deviation and file sizes. The saved logs and manifest support the triangle count, density, size and normal figures.

## Verified findings

1. **The readability claim is honest.** The note is clear at 2.5 studs, takes effort at 4 and is unreliable at 6. From the straight render, I estimate small letters at about 10, 6 and 4 pixels high. At 8 studs they would be about 3.
2. **The tag can't replace Marty's briefing.** Players can use the pump from beyond reading distance. A crew member who missed the talk must step closer to read it.
3. **The "Dim" view has the torch on.** The builder adds a torch only for that render (`f3_pump_tag.py:99`). No saved view shows the note in dim light with the torch off, which is the case that matters.
4. **The phone views are brightly lit.** They show letter size, not Dosing Room visibility.

## Corrections

Notes only, no rebuild:

- In both handoffs, relabel "Dim" as "Dim, torch on".
- On the coordination board, the older Part 3 entry still says "Use the second build". Change it to v3.
- Keep `R53_work_pump_tag.md` as the main handoff, and reduce the v3 page to a link.

## Limitations

- The control box size, free face, parent model and typical reading distance are unknown.
- Blender lighting does not predict the room.
- Renders, maps and the FBX are in `art/hq/out/`, which git ignores. They exist only on this PC, so keep the v3 folder until upload.

## Dependencies

- **Placement:** a Studio measurement, Dosing Part 3 and owner approval.
- **Final readability:** a Play session with the first work lamp alone, torch off and the prompt visible.

## Next Codex assignment: lure lamp and switch v2

The v1 shapes are strong: the cage, housing and orange lever read well. One finding affects how the lamp works in game, so fix it before polishing density.

**The lens must work with the existing lamp script.** `SetLure` changes the material and colour of the lamp part itself (`BlackWaterReach.luau:68-73`):

| State | Material | Colour |
|---|---|---|
| Lit | Neon | `LitColor` if set, otherwise 255, 206, 140 |
| Dead | Glass | 70, 64, 54 |

A baked `SurfaceAppearance` on the lens would be expected to hide those changes. The v1 dead lens also renders pale, not "dark grey" as its handoff says.

**Do this in a new `r53_lure_v2` folder:**

1. **Lens:** keep it a separate mesh with no baked maps, and take it out of the shared texture set. Note in the handoff that it must become the part carrying the existing `Ref`, `Lit` state and light.
2. **State renders:** use the two game colours above. Repeat lit and dead at close range, 8 and 28 studs. Add a pair at 28 studs with the test lights almost off, because the current bright spot on the wall hides the contrast.
3. **Density:** give the freed texture space to the housing, cage and switch face.
   - V1 fills 74% of its pack area. Even perfect packing would raise the median only from about 200 to 235, so 256 is not reachable by packing alone.
   - Use the `machine` class (target 128), as the installed vent does. Aim for a visible minimum of 128 and no drop in the 200 median.
   - Do not add a second texture set or go above 1024.
4. **Close-up finish:** smooth the visibly eight-sided cable fitting on top of the lamp. Stay within 3,000 triangles for the lamp and 1,500 for the switch.
5. **Leave alone:** overall sizes, pivots, lever travel and the clear upper face for the label.

**Done when:**
- the reimport passes and its log is saved
- the visible minimum is at least 128 on both props
- lit and dead are distinct at 28 studs in near darkness
- `tasks/R53_work_lure_lamp.md` is updated, with fit still marked **unconfirmed**

**Limits:** no Studio writes, uploads, commits or script edits. Claude keeps the live switches and any lever animation.

**If Game is open in Edit and free, first:** take the queued pipe snapshot. Then measure the control box's free face and parent, and record the size, pivot, light and child parts of all four lamps and three switches.

## Owner decisions

**None are needed for the local work.** Chinmay's approval is needed later for:

1. The tag's final look, upload and placement.
2. The lamp and switch look, from the v2 renders, before any swap.
3. A larger card, only if the text fails in the Play test and the box has room.
