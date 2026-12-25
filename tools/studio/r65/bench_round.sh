# one Blender slot: shapes of rack and lamp, then the bench paint as a dry run and as quick pictures (no bake). bash tools/studio/r65/bench_round.sh [minutes to wait]
set -u; B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; O=art/hq/out/inside
python tools/studio/r65/blender_slot.py ${1:-200} || { echo "no slot"; exit 4; }
for k in hall_lift_a hall_bench_paint; do python art/hq/assemble.py art/hq/kits/$k.py art/hq/out/$k.py > /dev/null; done
BW_SHAPES=1 "$B" -b --factory-startup --python-exit-code 1 --python art/hq/out/hall_lift_a.py -- $O --clay > $O/shapes.log 2>&1; echo "shapes $?"
grep "TRIS\|Error" $O/shapes.log; python tools/studio/r65/shape_fbx.py $O/hall_grey.fbx | tail -5
mkdir -p $O/bench/_work; BW_NOMAIN=1 "$B" -b --factory-startup --python-exit-code 1 --python art/hq/out/hall_bench_paint.py -- $O/bench --look > $O/bench/look.log 2>&1; echo "look $?"
grep "TRIS\|SURFACES\|PICTURE\|Error\|line " $O/bench/look.log | tail -12
