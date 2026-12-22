# CAM 07 pictures: lead review

**Verdict: accept the pair as local candidates, and don't render again yet.** Both frames show ordinary Marty, matched except for the head. Before replacing anything, we need the live image IDs, the screen size and a capture from the console.

I read the handoff, both scripts, the source hashes, the booth patch and the current controller, and viewed the two new images at full size. I ran nothing. I couldn't view the old pictures: access to their folder was denied, and I didn't view the comparison page as rendered.

## Against the assignment

| Asked for | Result |
|---|---|
| Built from `BW_Marty_M6.blend`, no older model | **Met in script.** The file name is checked and its hash saved |
| Same camera, light and pose; only the head moves | **Met.** I see no shift in the shirt, badge or background |
| Ordinary face and clothes, no grey skin, outline or glowing eyes | **Met** |
| Green camera look | **Partly met.** The tint is mild, and his shirt still looks blue |
| 2° tilt used in the booth | **Size met, direction reversed** (finding 1) |
| Same resolution and picture count | **Met.** Two 512 × 420 replacements, `Empty` reused |
| Old and new at full and monitor size | **Built.** Monitor size is a guess (192 px) |
| Sources and settings saved | **Mostly.** Texture hashes are missing |
| No upload or production edits | **None reported.** The starting git status shows nothing under `places/`, but it was cut short |

**Reported by Codex, not rerun:** the 16,794 changed pixels and their bounds, the checker pass and the JavaScript parse. Codex says the preview controls were not tested in a browser.

## Verified findings

None of these blocks acceptance as candidates.

1. **The head tilts the opposite way from the booth.** The booth rolls +2° around his forward direction (`MartyGrey.luau:132`). The render rolls +2° around Blender's +Y, which points away from the camera (`f3_cam07.py:117`, `:134`). It is barely visible, so fix it only if we render again.
2. **`Lit` matters most.** With the current timing it shows for 3.2 seconds and `Eyes` for only 0.8 (`Level3.luau:150`). `Lit` must identify him by itself. His face, shirt and name patch do that at full size.
3. **His eyes are the weak point.** They sit in dark sockets in both frames. The turn may read at monitor size, but his gaze may not.
4. **A wire runs just above his mouth.** It sits at y 205, and his mouth is at about y 211. At small size the two may merge into one dark line.
5. **Fine scan lines may shimmer or blur.** They repeat every 3 pixels, or about every 1.1 pixels at 192 wide. The game also adds its own static layer.
6. **The Edit probe can't settle the size question.** `R53_edit_cam.luau` records only the monitor path and three image IDs. It omits screen size, image layout, timestamp position and static.

## Player-visible quality and cost

- **Quality:** the crew at the console should see the man who briefed them. The turn towards the lens unsettles without a jump scare.
- **Cost:** two images replace two of the same size. There is no new geometry, light or extra picture.

## Corrections

**`R53_work_cam07.md`:**
- Record the reversed tilt.
- State the 3.2 and 0.8 second display times.
- Say that texture hashes are not saved.

**Scripts, with no new render:**
- **`R53_cam07_check.py`:** add hashes for the `marty_m6` textures used.
- **`f3_cam07.py`:** refuse a folder that already contains output. It currently accepts one and would overwrite the pictures (`:10`).

## Limitations

- The claim that the old `Lit` loses his face is Codex's.
- Live IDs, monitor size, timestamp overlap and real viewing distance are unknown.
- The full-size images don't prove that he reads from the console.

## Dependencies

- **Showing him on CAM 07:** the booth patch, which itself needs the landing patch. Without a reservation, the monitor correctly shows `Empty`.
- **Any swap:** live IDs, a console capture, then owner approval.
- **If the live pair already shows ordinary Marty clearly and matches:** keep it and archive this one.

## Next Codex assignment

### 1. Finish the CAM 07 probe, one short pass
This extends the probe work already assigned in `R53_booth_fix_review.md`, section 1. Do both together.

Also record, read-only:
- monitor part size and `SurfaceGui` face, canvas size, pixels per stud, brightness and light influence
- `Lit`, `Eyes` and `Empty`: position, size, scale type, crop, tint and transparency
- `Stamp` and `Static`: position, size and layer order

Report missing items instead of stopping. Update the mock test and row 5 of `R53_edit_session.md`. Make the corrections above in the same pass.

**Done when** the mock test covers a complete monitor, a missing image and duplicate monitors.

### 2. Main job: the job gauges
I found no gauge kit, probe or output yet. Follow `R53_hat_axes_review.md`, "Next Codex assignment", sections 1 and 2:
- a tested read-only gauge probe, added as row 6 of the Edit session
- one worn 1970s housing that leaves the live display uncovered
- at most 1,500 triangles, one 1024 texture set and no new lights

**Done when** the title, state and needle stay readable at 3 and 8 studs, in dim light and by torch. Mark the size as assumed, and make no variants yet.

### If Game is free in Edit first
Run the existing session in order. For CAM 07, photograph the console straight on and from normal standing distance.

### Only if a preview at the measured size fails
Do **one** final render pass:
- move him up about 20 pixels, so the wire falls below his mouth
- lift the fill light slightly, until his eyes read
- correct the tilt direction
- soften the scan lines if they shimmer

Keep both frames matched. If the preview passes, leave the pictures alone.

**Limits:** scratch and local files only. No Studio writes, uploads, commits or production edits.

## Claude's work

1. Compare the live IDs and console capture with this pair, then recommend keep or replace.
2. Check the added Dosing tests.
3. Prepare the combined patch against live source.

## Owner decisions

**None are needed for the local work.** Later:

1. **Chinmay and Ryan:** approve the look at real monitor size before any upload.
2. **Chinmay:** approve the upload and the combined Studio write.
