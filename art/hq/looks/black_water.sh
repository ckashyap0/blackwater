# go.sh <delivery name> <flags>
B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; D=art/hq/out/$1; shift
export BW_SEGS='[[-102.00,-67.80,0.995,0.100,4.92],[-98.00,-67.40,0.995,0.100,4.92],[-94.00,-66.90,0.989,0.148,4.94],[-90.00,-66.10,0.970,0.243,5.02],[-86.00,-64.90,0.944,0.330,5.14],[-82.25,-63.35,0.900,0.437,4.79]]'
python art/hq/assemble.py art/hq/kits/f3_black_water.py art/hq/out/f3_black_water.py
"$B" -b --factory-startup --python-exit-code 1 --python art/hq/out/f3_black_water.py -- $D "$@" > "$TEMP/bake.log" 2>&1 || { grep Error "$TEMP/bake.log"; exit 1; }
"$B" -b --factory-startup --python-exit-code 1 --python art/hq/looks/black_water_look.py -- $D ${D}_look "$@" > "$TEMP/look.log" 2>&1 || { grep -B4 Error "$TEMP/look.log"; exit 1; }
python art/hq/looks/black_water_look.py ${D}_look tasks/R53_playtest_shots/film_left_of_skid.jpg ${D}_look/sheet.jpg && echo sheet ok
