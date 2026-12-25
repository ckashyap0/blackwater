#!/bin/bash
# R65: level 21 twice. First the hood test and the walk as saved, then the walk with hoods that cast no shadow (run time only).
O=$1; H=tools/studio/r65
stop() { python -c "
import sys;sys.path.insert(0,'tools/studio')
import studio_bridge as sb
b=sb.Bridge(60);print(str(b.tool('start_stop_play',{'studio_id':b.studio_id('Game'),'is_start':False})[1])[:60]);b.close()"; sleep 4; }
python $H/drive.py $O/a_drive --gate --level 21 --keep
python $H/lamp_try.py views $O/try
python $H/walk_lamps.py walk $O/level21_walk2
stop
python $H/drive.py $O/b_drive --gate --level 21 --keep
python $H/lamp_try.py hoods off
python $H/walk_lamps.py walk $O/level21_walk_hoodfree
python $H/graphics_auto.py
stop
python $H/final.py state
python $H/graphics_auto.py read
