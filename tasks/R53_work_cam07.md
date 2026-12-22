# CAM 07 | M6 booth comparison | 22 December

[Interactive comparison sheet](../art/hq/out/r53_cam07/comparison.html) with the local originals, [Lit](../art/hq/out/r53_cam07/CAM07_Lit.png), [Eyes](../art/hq/out/r53_cam07/CAM07_Eyes.png) and shared Empty. Switch between frames and vary the preview size. The 192 pixel starting width is an estimate. Actual monitor dimensions, framing in Play and live image IDs are unknown. Both Studio connections were empty.

## Visual review

The old Lit image loses the face almost entirely. The new pair keeps the dark wired glass, a muted green cast, a readable name patch and blue work shirt. Marty looks slightly to the side before turning toward the lens. His head turns 12 degrees with a two degree tilt. No glowing eyes, recoloured skin or added outline. The existing Empty image supplies the background. The recreated wires cross the face near the mouth. Check that the monitor timestamp and real viewing distance leave the eyes readable.

All five PNGs are 512 by 420. The scene uses the ordinary M6 materials and attached textures. The clipboard is hidden. Camera, lights and body remain fixed. Only the Head bone moves. A feathered compositor mask holds the first exposure outside the head and neck to suppress sampling flicker. All 16,794 changed pixels lie within x 215 through 330 and y 92 through 275 inclusive. Badge and lower shirt are identical. Two replacement candidates, no extra in-game images, lights or geometry.

## Reproduction

Use Blender 5.2.3 in background factory mode with auto-execution disabled. Open the vault Assets/Blender/BW_Marty_M6.blend read-only. Run [the render script](../art/hq/kits/f3_cam07.py) directly with the BW3 directory and a separate fresh output directory after --. The model reads the marty_m6 texture files in BW3. Use absolute paths. Run python -B tasks/R53_cam07_check.py with the output folder, BW3 directory and blend path in order. The checker validates dimensions and motion boundaries, saves source hashes and embeds all five images in the sheet. Sheet JavaScript parsed. Preview controls have not been browser tested.

No Studio edits or uploads. Check the real three IDs and compare with the existing booth from the console. Retain the installed assets if already matched. Chinmay and Ryan review before any replacement.
