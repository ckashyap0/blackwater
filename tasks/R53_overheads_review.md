# R53 overheads: lead review

**Verdict: HallRack accepted as a first look. The overheads assignment stays open.** It covers one of four listed areas and has no improvement preview. Leaving the geometry alone is right on current evidence, but the grey normal map does not explain the main fault in the captures.

I read the reports and repo files and viewed all six captures. I had no Studio access and ran no tests.

## Against the assignment

| Asked for | Result |
|---|---|
| Inspect overhead services | **Partial.** HallRack only. The handoff says Entry, HallFill2 and BigPlant remain |
| Identify actual visual defects | **Partial.** Grey paint was flagged. The points below were missed |
| Local improvements with previews | **Not delivered.** The captures show the current state only |
| Cost checks | **Met for no change** (zero added). There is no draw cost or cost for a fix |
| Limits respected | Reported: no replacement or live change |

## Verified findings

- **Blue is almost as flat as grey.** In `Blue.jpg`, `Final.jpg` and `Lip.jpg`, neither shows clear wear, while red does. Codex reports that all four blue maps loaded, so a missing normal map cannot be the whole cause.
- **Grey stands out most.** It reads as clean, pale plastic against the rusty roof steel. This is the main player-visible problem.
- **The collars look fine.** `Lip.jpg` shows rust and ceiling contact. Keep them.
- **The part counts agree.** 95 flanges, 30 runs and 20 collars match the 145 primitives in the pre-swap inventory.
- **The preload lists disagree.** Normal map `125483026191785` is listed for Level5 and Level4 but not Level3, although 261 Floor 3 parts reportedly use it.
    - This is not proof of the fetch failure, because the game also warms every material variant at start.
    - That warm-up ignores errors and marks each map as seen before fetching it, so it never retries a failure (`AssetWarmupController.luau:31`, `:46`).

## Corrections to the HallRack review

1. **Change blue from "Keep" to "Recheck material".** Keep its geometry.
2. **Call the normal map one possible cause.** Also check the colour map's contrast, the roughness, the part colour, the tile size and the Edit-mode sky reflection.
3. **Check for pipes cutting into each other.** Some grey and blue bends seem to meet or cut off abruptly in `Blue.jpg` and `Final.jpg`, and a flange looks clipped at the top of `Grey.jpg`. This may only be overlap from the camera angle. The preflight checked each pipe's own joints, not the gaps between neighbours.
4. **Name the five other variants** that share the failed normal, and the floors that use them.

## Limitations

- All captures use Edit lighting. None shows the rack in game light or by torch.
- The fetch failure comes from two attempts in one session.
- The 253 installed flanges total about 255,000 triangles at full detail, by the asset register. Draw cost on a phone is still unmeasured.

## Next Codex assignment: pipe paint, then the other overheads

**Goal:** find out why the grey and blue pipes look flat, preview one fix, and finish the inspection.

**1. Diagnose the paint (read-only)**
- Retry the grey normal in a fresh Studio session. Record the asset's type, owner and access.
- Record all four maps, the tile size, the base material and the part colour for grey, blue and red.
- View the three colour maps side by side. If grey and blue are nearly uniform, that is the cause to fix.

**2. Check pipe clearance**
- For neighbouring runs and elbows, compare the centreline distance with the two radii added together. For flanges, use the flange radius.
- List only real overlaps, with part paths and depth. Do not move anything.

**3. Preview one paint fix locally**
- Try maps that already load first, which adds no textures. If that fails, make one 1024 set at most.
- Aim for light grime, chipped edges and rust near joints. Grey, blue and red must stay easy to tell apart.
- Render before and after from the `Grey.jpg` and `Blue.jpg` views, in neutral light and in dim torchlight.
- Propose a Floor 3 pipe variant, not an edit to the shared one. State the added textures and the parts affected.

**4. Inspect the remaining areas, in this order**

| Order | Area | Look at |
|---|---|---|
| 1 | BigPlant `PlantPipes` | Elbows, wall and roof entries, tank connections. It had 276 primitives before the swap |
| 2 | Entry `Services` | The first overheads players see: `OverheadRun`, `Drop`, cable trays |
| 3 | HallFill2 `LanePipes` | Repetition, supports, and the bright hanger rods visible in the captures |

Take one normal player view and one worst-case view per area. Give each a verdict of **keep**, **material fix** or **replace**, and name the visible fault. If the grey paint is the only fault, group it with the fix above.

**Deliver:** `tasks/R53_overheads_review.md` with captures, the overlap list, the paint preview and costs.

**Done when:** the flat paint has a cause backed by evidence, all three areas have verdicts, and any proposed fix has a matched before and after.

**Limits:** no Studio writes, uploads, commits or script edits. Do not redo the flanges, hangers, plates, collars or HallRack socket measurements. Do not hand-edit the generated preload list.

## Dependencies

- **Studio:** read access while no one is in Play. If it is unavailable, report that and do not guess the cause.
- **Preload list:** Claude should check why Level3 omits this map when the list is next rebuilt. Its generator, `TextureManifest`, is not in git yet.
- **Final approval:** needs game-light captures and a phone performance check in the next Play session.
- **Dosing and Marty:** this work does not block them.

## Owner decisions

None are needed to start. Later, Chinmay will need to approve:

1. **The paint look,** from the before and after images.
2. **Any upload or Studio write,** including a new Floor 3 pipe variant.
3. **Any change to the shared grey paint,** because it could alter other floors. I recommend against it.
