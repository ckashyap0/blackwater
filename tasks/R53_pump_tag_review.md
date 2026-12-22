# R53 pump tag: lead review

**Verdict: accept the v2 model as a local candidate.** Text, look and cost meet the brief. The phone check is too generous, because it uses 2.5 studs and the pump can be used from much further away. Placement also needs three rules the handoff doesn't mention.

I read the handoff, builder, manifest, density report and live-game source in git, and viewed the v2 renders and colour map. I ran nothing and had no Studio access.

## Against the assignment

| Asked for | Result |
|---|---|
| Exact text, handwriting face | **Met.** The builder asserts the wording and the renders match |
| Worn card, slight curl, one fixing, no horror styling | **Met.** Stains and curl stay clear of the words |
| One mesh, one texture set, 1024 at most | **Met.** 1,248 triangles, four 1024 maps |
| Straight, angle and dim views | **Met** |
| Phone view at normal pump-use distance | **Partial.** Readable at 2.5 studs, but that distance is assumed |
| Size and pivot stated, fit unconfirmed | **Met.** Figures match the manifest |
| Export check | **Reported pass** |

**Reported by Codex, not rerun:** the Blender reimport, the 0.03° normal deviation and the file sizes. The saved density report supports the density figures, but I found no saved reimport log.

## Verified findings

1. **Players can use the pump from too far away to read the tag.**
   - `BW3Dose` sets no distance, so it gets the 8-stud default (`InteractionService.luau:58`). Touch adds 1.5 studs (`InteractionController.luau:112`). Both are measured from the character, not the camera.
   - The 70° field of view is correct for a standing player (`ImmersionConfig.luau:3`).
   - My estimates for small letters on a 390-pixel-high screen:

   | Camera distance | Small-letter height |
   |---|---|
   | 2.5 studs | about 8 px |
   | 4 studs | about 5 px |
   | 8 studs | under 3 px |

   The words will probably be hard to read from about 4 studs. A high-density phone screen helps sharpness, not apparent size.

2. **The dosing skid moves.** In the "pumps wake" beat, the game shakes every `F3DosingSkid` in the room (`PlantRemembers.luau:43`, `:61`). If the control box is part of that skid, a tag parented elsewhere will not move with it. The shake is tiny, so this is a tidy-up rather than a visible risk.

3. **The tag could block the pump prompt.** The prompt's line-of-sight check is given the `DosingSkid` model (`Level3Windows.luau:110`). A queryable tag outside that model may get in the way.

4. **The "off" underline is misplaced.** It starts under the "ch" of "Torch", so it looks like a slip rather than emphasis (`f3_pump_tag.py:36`).

## Corrections

**Model, one small pass**
- Move both underline strokes to sit under "off" only, roughly x 590 to 750 on the card.
- Add phone renders at 4 and 6 studs. If 4 studs is hard to read, use heavier pen strokes and the spare space on the right and between lines. Keep the card size until the box is measured.
- Save the `verify.py` output beside the manifest.

**Placement notes to add to the handoff**
- Parent the tag to the same model as the control box.
- Anchor it, and turn off `CanCollide`, `CanTouch` and `CanQuery`.
- The top of the card sits only about 0.004 studs off the panel. Check for flicker from across the room, and move it out slightly if needed.
- Check it with the **torch off**, by the first work lamp alone. A note saying "torch off" must not need a torch to read.

## Limitations

- The control box size, free face and typical standing distance are unknown.
- Blender lighting does not predict the Dosing Room. The dim view is a zoomed close-up, as the handoff says.
- Git may differ from Studio. Recheck the prompt distance and skid parenting there.

## Dependencies

- **Placement:** Dosing Part 3, a Studio measurement and owner approval.
- **Final readability:** a Play session with runtime lighting and the prompt visible.
- **Claude:** review the [lamp warning handoff](R53_work_lamp_warning.md), and fix the two open landing faults. Neither blocks the work below.

## Next Codex assignment: the lure lamp and its switch

**Goal:** make the objects that teach "it goes for light" look as good as the room around them.

The pre-swap inventory shows four lamps (`DosingLamp1`, `DosingLamp2`, `SumpLamp`, `HatchLamp`) and three switches (Dosing, Sump, Hatch) still built from basic parts. The recorded R53 swaps did not include them. One lamp and one switch design could cover all seven.

**A. Finish the tag.** Make the model corrections above in a new v3 folder, and update the existing handoff.

**B. Build `art/hq/kits/f3_lure_lamp.py`.**
1. **Lamp:** a caged industrial work lamp with a worn housing and a believable mount. Keep the bulb or lens separate so the game can show it lit or dead.
2. **Switch:** a chunky enclosed wall switch with conduit entry and a clear on/off position. Keep the moving lever separate, and leave space for the existing label plate.
3. Match the finish of the installed F3 kits, using `works_finish.py`.
4. **Budget:** about 3,000 triangles for the lamp and 1,500 for the switch, sharing one 1024 texture set.

**C. Render** each at close range and at 844 × 390 from 8 and 28 studs. Show the lamp lit and dead, and the switch on and off. At 28 studs, a player must be able to tell whether the lamp is lit.

**Done when:**
- the export checks pass, with their output saved
- `tasks/R53_work_lure_lamp.md` lists renders, costs, pivots and assumed sizes
- fit is marked **unconfirmed**

**Limits:** no Studio writes, uploads, commits or script edits. Do not change lamp timing, brightness, refs or switch positions. Claude keeps ownership of `DosingLampSwitch` in the game.

**If Game is open in Edit and free, first:**
1. Take the prepared pipe snapshot.
2. Measure the control box's free face, and check which model it belongs to.
3. Record the size, pivot, light and child parts of all four lamps and three switches.

## Owner decisions

**None are needed for the local work.** Chinmay's approval is needed later for:

1. The tag's final look, then its upload and placement.
2. The lamp and switch look, from the renders, before any swap.
3. A larger card, only if the text still fails on a phone and the box has room.
