# R53 lure fit probe: lead review

**Verdict: accept the Studio capture script with small additions. Return the offline analyser for one correction pass.** The capture is read-only and covers the main raw data. The analyser's tag panel search can't find the control box reliably, and its fixture report can leave out conduits.

I read the handoff, both tools, both tests, the bridge, earlier reviews, the pre-swap inventory and the relevant git source. I ran nothing and had no Studio access.

## Against the assignment

| Asked for | Result |
|---|---|
| Read-only, Edit only, correct place | **Met in code.** No writes, and it stops in Play or another place |
| Four lamps and three switches | **Met for raw capture.** Records position, size, pivot, colour, lit state and nearby parts |
| Light type, range, shadows and parent | **Met** |
| Label clearance | **Partial.** Raw sizes are captured, but nothing compares them with the clear area |
| Conduit entry points | **Partial.** Usually in the raw file, but the report can omit them (finding 2) |
| Free face for the pump note | **Not met** (finding 1) |
| Real refs and positions preserved | **Met.** Duplicate and missing refs are reported, not guessed |

**Reported by Codex, not rerun:** StyLua, Selene and both offline tests pass.

## Verified findings

1. **The panel search measures boxes around whole meshes, not the control box.**
   - The inventory lists the Dosing skid as 10 meshes. The mesh list names them by material, such as `__Grey` and `__PaintGrey`.
   - A mesh's bounding box covers everything it contains, including gaps. `free_tag` treats each side of that box as a flat panel (`R53_lure_fit.py:18-58`).
   - It can therefore suggest a spot in mid-air, or reject a good face. The handoff's warning that a box "cannot prove mesh contact" understates this.

2. **Long conduits and posts can disappear from the report.**
   - `inspect` drops any part whose **centre** is over 4 studs away (`:81`). A 10-stud conduit ending at a lamp has its centre about 5 studs away.
   - It then keeps only certain names or parts with a label (`:84`). `SwitchPost`, recorded on the hatch switch in `R50_retro_audit.md:23`, matches none of the names.
   - The capture script uses part bounds, so the raw file should still contain these parts.

3. **The new Dosing switch position isn't measured.** Dosing Part 2 moves that switch from beside the door to about (-88, -275.6, -30.9). The probe looks only around existing refs, so it checks the wall the switch is leaving.

4. **The hatch switch may not suit a wall-mounted model.** It has four visible parts, including that post. Compare the post and its backing with the new switch, which is 0.743 studs wide.

5. **The "vertical faces" claim isn't enforced.** The code uses each part's own Y axis and never compares it with world up. A rotated mesh could offer a floor or a sideways face.

6. **Lights and labels are matched by path name.** Roblox paths aren't unique, so two parts with the same path could be confused. Use the part's index in the capture instead.

7. **The tests miss these cases.**
   - The Luau mock ignores rotation and tests distance only along X.
   - The Python test checks that eight fixtures return, but not their lights, labels or nearby parts.
   - No test has a merged mesh, long conduit or tilted part.

## Handoff corrections

- Say the panel search is **not usable for placement** until finding 1 is fixed.
- Say the nearby list is filtered by centre distance and name.
- Describe `version` as the session's opening version. Record the latest known save beside it.
- Add the planned Dosing switch bay to the capture list.

## Limitations

- **Never run in Studio.** Live refs, response size and bridge transport are untested. Coordinates aren't rounded, unlike in the pipe snapshot.
- **`DosePump` is unknown.** I couldn't confirm its size, visibility or parent from local files.
- **The inventory predates the first R53 swaps.** Recheck the skid's structure live.
- **No player-visible change or game cost.** Fit is still **unconfirmed** for the lamps, switches and tag.

## Dependencies

- **Corrections below:** none.
- **Measurements:** Game open in Edit and free, after the pipe snapshot.
- **Dosing switch fit:** Part 2's final position, owned by Claude.
- **Tag placement:** a measured face, Dosing Part 3 and owner approval.

## Next Codex assignment: correct the fit probe

Finish the queued `lamp_handoff` correction first. Then make this one pass in the existing `tasks/R53_lure_fit*` files.

**A. Capture script**
1. Add the planned Dosing switch bay as a position-only target. Report the wall and any parts within 3 studs.
2. Give each part an index, and use it for lights, labels and attachments.
3. Round coordinates to five decimals. Export expected counts for every list.
4. Record `CanQuery` and `CollisionFidelity` for the skid meshes.

**B. Pump note face**
1. Replace the bounding-box search with a separate read-only ray grid around `DosePump`, cast inward from each horizontal side.
2. Record the part hit, position and surface normal. Keep the output compact.
3. Accept only a flat, upright area of at least 1.28 × 1.20 studs plus margin, with 0.055 studs clear in front.
4. Rays hit collision shapes, not the visible mesh. If a mesh uses a simplified shape or has queries off, mark the result **unproven**.
5. Prepare straight-on and angled camera shots to confirm the face by eye.

**C. Fixture report**
1. Measure to each part's nearest surface, not its centre. List unmatched names too.
2. For each label, use the face it is on to get its width and height. Compare them with 0.683 × 0.282 studs and print the spare margin.
3. Compare the new lamp and switch outlines with nearby parts and the mounting surface, including `SwitchPost`.

**D. Tests**
- two separate boxes merged into one mesh, with empty space between them: no tag position in the gap
- a 10-stud conduit ending at a lamp: listed
- a tilted part: rejected as a panel
- two parts with the same path: lights and labels stay with the right one
- labels that fit, just fit and don't fit
- a rotated fixture in the Luau mock
- a truncated capture: rejected

**Done when:** all tests pass, Selene is clean and `R53_work_lure_fit_probe.md` has the corrections above. **Then stop offline probe work.**

**Limits:** no Studio writes, uploads, commits, model rebuilds or production edits.

**If Game is free in Edit before this is finished:** take the pipe snapshot, then run the current capture script. Its raw data is still useful. Ignore `panelCandidates`, and take straight-on shots of the control box.

## Owner decisions

**None are needed for this work.** Chinmay decides later:

1. Whether to approve the lamp, switch and tag for upload and placement, once fit is measured.
2. Whether to accept a smaller label or a different hatch mount, only if the measurements show a conflict.
