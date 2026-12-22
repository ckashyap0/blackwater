# Marty's dosing pump tag | 22 December

“Torch off near the drains. It goes for the light. Marty”

The note gives crew members who missed the briefing the same advice at the pump. Blue-black pen on lightly ruled, worn cream card. A teal pot magnet holds the top against a grey metal face. The lower edge curls away from the panel. No glow.

## V3 for Opus review

[Straight](../art/hq/out/r53_tag_v3/previews/panel_straight.png) | [Angle](../art/hq/out/r53_tag_v3/previews/panel_angle.png) | [Dim](../art/hq/out/r53_tag_v3/previews/panel_dim.png) | [2.5 studs](../art/hq/out/r53_tag_v3/previews/panel_phone.png) | [4 studs](../art/hq/out/r53_tag_v3/previews/panel_phone4.png) | [6 studs](../art/hq/out/r53_tag_v3/previews/panel_phone6.png)

Both strokes now underline only "off". The pen is heavier and the middle lines fill more of the same card. At 844 x 390 and 70 degrees vertical, I could read the whole note at 2.5 studs. At 4 it takes effort, and at 6 the small letters blur together. These are camera distances under a neutral task light, with the torch off. The pump can be used at 8 studs plus touch allowance from the character. Treat this as a close inspection clue and keep the briefing.

**Fit unconfirmed.** Neither Studio connection had a session. Measure the free magnetic face and confirm the parent. Anchor the tag under the control box's model so it follows the skid. Disable CanCollide, CanQuery and CanTouch. Leave the prompt and controls clear. Check for flicker across the room at the top edge (about 0.004 studs clearance), shifting outward slightly if necessary. Test with the first work lamp alone, torch off and prompt visible. No upload or live change.

[FBX](../art/hq/out/r53_tag_v3/F3PumpTag.fbx) | [Manifest](../art/hq/out/r53_tag_v3/manifest.json) | [Reimport log](../art/hq/out/r53_tag_v3/verify.log)

Blender 5.2.3 reimport passed. Same size and pivot as v2. One mesh, 1,248 triangles, 83,628 FBX bytes. Four 1024 maps total 1,740,728 bytes. Visible density median 317.1 and minimum 292.4 pixels per stud. FBX normal deviation 0.03 degrees.

## Archived second build

[Straight](../art/hq/out/r53_tag_v2/previews/panel_straight.png) · [Angle](../art/hq/out/r53_tag_v2/previews/panel_angle.png) · [Dim torch](../art/hq/out/r53_tag_v2/previews/panel_dim.png) · [Phone](../art/hq/out/r53_tag_v2/previews/panel_phone.png)

The first build showed squares around the signature where the curled faces crossed. A finer grid, thicker stock and gentler curl removed them. I inspected all four final Blender views. The complete note is readable in the 844 × 390 phone render at an assumed 2.5 studs and 70° vertical field of view. The phone render uses neutral light. The dim view is a close-up. Verify phone readability in actual game lighting with prompts visible before sign-off.

**Fit unconfirmed.** Both Studio bridges were empty. Allow 1.28 × 1.20 studs plus clearance for the controls. Depth is 0.044936 studs. The pivot sits at the card centre on the rear mounting plane, local −Z toward the reader, bounding-box pivot offset (0, 0, 0.022635). Check for a magnetic surface, unoccupied panel area, actual eye distance, and prompt overlap. Leave the control box and lamp switch untouched.

## Local delivery

[Builder](../art/hq/kits/f3_pump_tag.py) · [FBX](../art/hq/out/r53_tag_v2/F3PumpTag.fbx) · [Manifest](../art/hq/out/r53_tag_v2/manifest.json)

One mesh, 1,248 triangles, 83,516-byte FBX. One 1024 × 1024 set with colour, normal, roughness and metalness maps, 1,739,935 PNG bytes combined. Visible density 317.1 median and 292.4 minimum pixels per stud against a target of 256. Blender 5.2.3 background assembly, bake and fresh verify.py reimport passed. FBX normal deviation 0.03°. V3 supersedes this build. No upload or placement.
