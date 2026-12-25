# waits for a free PC, builds the grey models without pictures, checks them
python tools/studio/r65/pc_free.py ${1:-100} || exit 4
python art/hq/assemble.py art/hq/kits/hall_lift_a.py art/hq/out/hall_lift_a.py >/dev/null
BW_SHAPES=1 "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup --python-exit-code 1 --python art/hq/out/hall_lift_a.py -- art/hq/out/inside --clay > art/hq/out/inside/shapes.log 2>&1; echo "blender $?"
grep "TRIS\|Error\|error" art/hq/out/inside/shapes.log; python tools/studio/r65/shape_fbx.py art/hq/out/inside/hall_grey.fbx
