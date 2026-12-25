# R65 crew car: bakes the lamps and trim (6 parts, 2 texture sets) and draws the glow mask of the body.
# usage: bash tools/studio/r65/bake_car.sh OUTDIR     Waits up to 9 minutes for Studio in Edit and no other Blender.
B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"
for i in $(seq 1 27); do
  tasklist | grep -qi "^blender.exe" || { python tools/studio/r65/in_edit.py && break; }
  [ $i = 27 ] && { echo "Studio plays or another Blender runs: not started"; exit 4; }
  sleep 20
done
mkdir -p "$1" && python art/hq/assemble.py art/hq/kits/yard_car.py "$1/asm.py" > /dev/null || exit 1
date +"start %T"
"$B" -b --factory-startup --python-exit-code 1 --python "$1/asm.py" -- "$1" --only Car_Chrome,Car_Trim,Car_Lights,Car_Amber,Car_Tail,Car_Plate > "$1/bake.log" 2>&1
echo "exit $?"; grep -E "Error|error|wrote|median|tris" "$1/bake.log" | cut -c1-120 | tail -30
"$B" -b --factory-startup --python-exit-code 1 --python art/hq/kits/car_body_glow.py -- C:/Users/chinm/Downloads/BlackWaterModels/YARD/body/YardBody.fbx "$1/Car_Body_Emissive.png" 2>&1 | grep -E "BODY|GLOW|rror"
date +"end %T"
