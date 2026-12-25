# R65 crew car: bakes the lamps and trim (6 parts, 2 texture sets) and draws the glow mask of the body.
# usage: bash tools/studio/r65/bake_car.sh OUTDIR     Waits until the PC is free (wait_bake.sh).
B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"
bash tools/studio/r65/wait_bake.sh || exit 4     # Studio in Edit, no other Blender, motion does not hold the turn
mkdir -p "$1" && python art/hq/assemble.py art/hq/kits/yard_car.py "$1/asm.py" > /dev/null || exit 1
date +"start %T"
"$B" -b --factory-startup --python-exit-code 1 --python "$1/asm.py" -- "$1" --only Car_Chrome,Car_Trim,Car_Lights,Car_Amber,Car_Tail,Car_Plate > "$1/bake.log" 2>&1 & P=$!
# motion measures frame times: give way as soon as it holds the turn (its loading times count from the first second of Play)
while kill -0 $P 2>/dev/null; do
  sleep 10
  if python C:/Users/chinm/blackwater/tools/studio/turn.py status | head -1 | grep -q "motion since"; then kill $P; echo "stopped for motion, start again later"; exit 3; fi
done
wait $P; echo "exit $?"; grep -E "Error|error|wrote|median|tris" "$1/bake.log" | cut -c1-120 | tail -30
"$B" -b --factory-startup --python-exit-code 1 --python art/hq/kits/car_body_glow.py -- C:/Users/chinm/Downloads/BlackWaterModels/YARD/body/YardBody.fbx "$1/Car_Body_Emissive2.png" 2>&1 | grep -E "BODY|GLOW|rror"
date +"end %T"
