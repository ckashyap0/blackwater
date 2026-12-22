# Landing rail measurement check | 22 December

Offline tests passed. **Fit unconfirmed.** Neither Studio connection had an Edit session. No measurements of the live landing are claimed.

## Capture order

Once Game is available in Edit and free, capture the pipe snapshot first, then the lure and pump measurements. For the existing 17_Anomalies/B/HatRail use fresh filenames from the repository root.

```powershell
$stamp = [DateTime]::UtcNow.ToString("yyyyMMddTHHmmssfffZ")
$out = "tasks/R53_hat_snapshot_$stamp.json"
python tools/studio/studio_bridge.py luau tasks/R53_hat_measure.luau --place Game --dm Edit | Out-File -Encoding utf8 -NoClobber $out
if ($LASTEXITCODE) { throw "Capture failed" }
python tasks/R53_hat_measure.py $out
```

The read-only capture checks the place and running state, requires one of each named direct child, finds each nested Pin and rejects duplicates. It records full poses, bounding boxes, the existing rail pivot, physical parts, wet transparency overrides and surface appearance presence. Preserve the original pivot for distance triggers. Confirm the current Team Create save separately from the opening version.

The offline report compares pin positions with the 1.24 stud pitch centred on the measured pin mean. Only the legacy pin-axis comparison uses the end pins and world up. Wall checks use separate rays. Axis errors use each Pin's CFrame Z axis as in Hats.luau, allowing either sign. Keep pivot rotation for the 2.2 stud footprint direction. The script's 16 degree decaying swing still needs a visual check in Play. Watch the hook and hat through the whole motion.

Drop height reproduces the script's hat Y minus half local height minus 0.05, relative to the Wet centre. A negative dropBelowWorldBox means the drop starts inside the hat's vertical extent. Check false dripInsideHorizontalBounds results and off-centre drops by eye. The bounding box test cannot prove contact or visibility. Numbers from test fixtures are synthetic. Coordinate with Ryan through Claude before any change.

## Reading the raw rays

Zero pin errors do not prove the rail is flush or correctly placed. Expect 48 parts before the swap. Inspect any mismatch because the inventory may be out of date. The old bounding centre and new mesh centre can differ even when seated correctly. Do not move hats based on offsetMinusV3 alone.

Check every hit's transparency, collide and query values in the raw file. Hits at least 95% transparent do not count as a wall or floor. The analyser does not filter these hits. Disregard any derived gap, facing or side based on them. If the pivot rays fail, inspect pinPositiveZ and pinNegativeZ by eye. These travel three studs either way along each Pin's own Z axis. Check visible geometry from the front and side. If no valid surface is visible, leave the fit unproven.

## Reproduce checks

- texlua tasks/R53_hat_measure_test.lua ran the actual capture with type annotations stripped against mock instances. Five slots, nested pins, wet properties, missing or duplicate children, wrong place and Play rejection passed.
- python -B tasks/R53_hat_measure_test.py passed rotated-wall alignment, a 90 degree pin error, pitch, tilted hat, displaced wet marker and invalid capture cases.
- StyLua check and Selene passed for the capture. The Studio bridge and actual Roblox instances remain untested.

## Part E | 22 December

Offline checks passed on the rotated 48-part fixture with three parts per hat. The capture records RGB, material, variant and reflectance per part. The Lua test feeds the actual capture run on mock instances to Python through JSON. Tests cover skew, reversed order, missed rays, count warning and appearance. StyLua and Selene passed. No live fit or colour claim.

From each Pin, both three-stud rays follow the pivot facing axis in opposite directions. A missed ray remains unproven. Only a single plausible near-vertical surface yields a gap. Check its identity and normal against straight-on and side views before using the room side or gap. Five consistent normals are needed for the room side. Facing or pin line skew above two degrees flags a visual check. Hook1 belongs on the viewer's left. Compare perpendicular gaps with 0.164167 studs and hat bounding centres in rail axes with the v3 mesh centres in placements.json. Differences guide inspection only.

Downward rays travel 30 studs from the scripted starts. A positive minusWetY means the first hit lies above the Wet centre. All rays exclude the rail and see queryable collision geometry. Inspect visible contact and swing independently. No further offline hat probe work planned.
