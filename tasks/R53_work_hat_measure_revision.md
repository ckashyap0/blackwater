# Hat rail measurements | Part E

## Part E | 22 December

Offline checks passed on the rotated 48-part fixture with three parts per hat. The capture records RGB, material, variant and reflectance per part. The Lua test feeds the actual capture run on mock instances to Python through JSON. Tests cover skew, reversed order, missed rays, count warning and appearance. StyLua and Selene passed. No live fit or colour claim.

From each Pin, both three-stud rays follow the pivot facing axis in opposite directions. A missed ray remains unproven. Only a single plausible near-vertical surface yields a gap. Check its identity and normal against straight-on and side views before using the room side or gap. Five consistent normals are needed for the room side. Facing or pin line skew above two degrees flags a visual check. Hook1 belongs on the viewer's left. Compare perpendicular gaps with 0.164167 studs and hat bounding centres in rail axes with the v3 mesh centres in placements.json. Differences guide inspection only.

Downward rays travel 30 studs from the scripted starts. A positive minusWetY means the first hit lies above the Wet centre. All rays exclude the rail and see queryable collision geometry. Inspect visible contact and swing independently. No further offline hat probe work planned.

See R53_work_hat_measure.md for the capture order and reproduction commands.
