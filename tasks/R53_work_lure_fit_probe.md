# Lure fixtures and pump note | revised 22 December

**Fit unconfirmed. Neither Studio bridge had Game open.** This completes the offline correction pass. No measurements or placements were made. The previous box-based panel suggestions are unusable for placement. The old nearby list also excluded long parts by centre distance and name. Discard those reports.

## Next free Game Edit session

Take the pipe snapshot first. Run the following from the repo using a fresh filename. Record the latest confirmed save alongside the opening version returned by the session. The board references Game v1754 in R55_yard.md. Check for a newer save.

```powershell
$stamp = [DateTime]::UtcNow.ToString("yyyyMMddTHHmmssfffZ")
$out = "tasks/R53_lure_snapshot_$stamp.json"
python tools/studio/studio_bridge.py luau tasks/R53_lure_fit.luau --place Game --dm Edit | Out-File -Encoding utf8 -NoClobber $out
if ($LASTEXITCODE) { throw 'Capture failed' }
python tasks/R53_lure_fit.py $out
```

The capture requires Game Edit. The analyser checks list counts, references, four ray grids and sample totals. Missing or duplicate refs block fitting. Keep the complete raw file. All part links use indices inside this capture, including lights, surface labels and attachments. Part names and paths may repeat. Positions and axes use five decimals.

## What to inspect

- Read skipped and blocked before candidates. Excluding a transparent parent also excludes its descendants. If a skipped part contains visible parts, treat that view as unknown. Only three regions per mesh per side are shown, with no overflow flag. Inspect the control box directly if it is missing from the list.

- Check the four lure centres, LitColor and child lights. Preserve each original lens centre. Check the three current switch positions and the proposed Dosing bay at (-88, -275.6, -30.9). All fixture gaps remain **unproven** until each wall direction is confirmed. Check tilt from world up and facing (local -Z). Confirm whether the planned bay point is wall contact or switch centre.
- The nearby list reports all names within three studs of the anchor by nearest oriented box surface. Boxes enclosing the anchor remain listed at any depth and require visual inspection. A ten-stud conduit ending there counts. For meshes this is an approximation. Compare axisGaps and backToNearFace for wall, post and conduit. Positive axis gaps mean separation. Negative on all axes flags possible overlap, including intended mount contact and old parts being replaced. These are projections onto the proposed fixture axes. Check SwitchPost backing width and entry point against the actual mount. Label spare width and height use the GUI face and compare its whole supporting face to 0.683 by 0.282 studs. A zero margin needs visual review.
- A separate ray pass samples 33 by 33 points every 0.125 studs from each horizontal side of DosePump. Runs store length, part index, distance and normal. Zero means miss and -1 means unindexed hit. Row-major hit position is origin + right times column offset + world up times row offset minus outward normal times distance. Offsets start at -2 studs. Right is world up crossed with outward normal.
- Candidates require 12 by 11 contiguous non-skipped hits on one indexed part spanning 1.375 by 1.25 studs, horizontal normals aligned with the view, depth variation at most 0.001 and at least 0.055 studs of approach. A tilted or split surface fails. All candidates are **unproven**, especially simplified collision, query-disabled surfaces and features between rays. The grid can miss off-axis panels. Confirm the grey control box and its model in Edit. For each candidate use the straight and angled camera positions aimed at center. Check magnetic surface, torch-off readability under the work lamp, prompt line of sight and flicker. No automatic camera moves or placement.

## Saved checks

StyLua check and Selene passed. texlua tasks/R53_lure_fit_test.lua ran the actual capture with mocked services, a rotated part, 4,356 initial rays plus retries, compact runs and Edit guards. python -B tasks/R53_lure_fit_test.py passed merged mesh gaps, tilted faces, insufficient clearance, query-off and simplified mesh cases, a long conduit, same-path owner separation, three label margins, proposed bay and truncated captures. Live ray behaviour and bridge size remain untested. Resume only with live evidence.

## Final offline checks | 22 December

Each ray starts at its original grid point on every retry. At 95 percent transparency (rounded to five decimals), skip up to eight parts. Per view, skipped lists paths, indices, transparency, query and collision flags and ray counts. A ninth transparent hit gives index -2 and increments blocked. Treat blocked coverage as unknown. Inspect candidates behind invisible colliders for actual prompt access.

Up to three disconnected regions per part per side are listed, nearest first. Neighbouring valid windows form one region. A hit with queries off remains unproven. Geometry absent from the ray results cannot yield a measured face. All fixture gaps remain **unproven** until the wall direction is confirmed.

StyLua check and Selene clean. The Lua and Python tests passed, including mock capture JSON through the analyser, a blocker over 1,089 samples, skip limit, separate regions, deep enclosing mesh bounds and a 90 degree fixture with known offsets and signed gaps. No live measurements. Both Studio lists were empty. Next capture after the pipe snapshot, before hat rail. Check all fixture faces and control box visually.
