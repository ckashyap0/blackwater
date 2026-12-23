# usage: bash tools/studio/r55/bake_tower.sh art/hq/out/yard/tower [--draft|--assembled]
tasklist | grep -qi "^blender.exe" && { echo "another Blender job runs, not started"; exit 4; }
# bake unless motion measures; stop at once if motion takes the Studio turn
cd /c/Users/chinm/blackwater; if python tools/studio/turn.py status | head -1 | grep -q motion; then echo "motion measures, not started"; exit 3; fi
python art/hq/assemble.py art/hq/kits/yard_tower.py art/hq/out/yard_tower.py >/dev/null
"/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup --python-exit-code 1 --python art/hq/out/yard_tower.py -- "$1" $2 $3 > art/hq/out/tower_bake.log 2>&1 & P=$!
T=0; while kill -0 $P 2>/dev/null; do sleep 8; if python tools/studio/turn.py status | head -1 | grep -q motion; then kill $P; echo "stopped for motion"; exit 3; fi; done; wait $P; echo "blender exit $?"
