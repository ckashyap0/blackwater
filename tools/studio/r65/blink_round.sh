#!/bin/bash
# R65: one playtest, about 9 minutes, nothing is saved.   blink_round.sh OUT WALKDIR
# 1. chrome and trim of the parked crew car at 3 studs with the torch, levels 10 and 21 (the lead's question)
# 2. at which graphics level the street lamp at the gate goes dark
# 3. does a lamp blink when it gets its shadow (camera fixed)
# 4. Play stopped: the shape check with its debug lines, only when no other Blender runs
O=$1; H=tools/studio/r65
python $H/drive.py $O/c_drive --gate --level 10 --keep
python $H/cams.py $O/close10 parked $H/stills_close.json
python $H/lamp_blink.py levels $O/levels
python $H/lamp_blink.py blink $O/blink $2 10 21
python $H/cams.py $O/close21 parked $H/stills_close.json
python $H/graphics_auto.py
python -c "
import sys;sys.path.insert(0,'tools/studio')
import studio_bridge as sb
b=sb.Bridge(60);print(str(b.tool('start_stop_play',{'studio_id':b.studio_id('Game'),'is_start':False})[1])[:60]);b.close()"
sleep 4
python $H/final.py state
python $H/graphics_auto.py read
if tasklist | grep -qi "^blender.exe"; then echo "another Blender runs, no shape check"; else
  timeout 170 "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup --python "C:/Users/chinm/AppData/Local/Temp/claude/s/636330071870/scratchpad/shape_main.py" -- "C:/Users/chinm/Downloads/BlackWaterModels/R65_drive/car2" --debug > $O/shape.log 2>&1; echo "shape check exit $?"
fi
