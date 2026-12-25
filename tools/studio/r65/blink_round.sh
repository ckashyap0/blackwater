#!/bin/bash
# R65: one playtest, about 8 minutes. Does a lamp blink when it gets its shadow (camera fixed), and at which graphics level does
# the street lamp at the gate go dark. Run time only, nothing is saved.   blink_round.sh OUT WALKDIR
O=$1; H=tools/studio/r65
python $H/drive.py $O/c_drive --gate --level 10 --keep
python $H/lamp_blink.py levels $O/levels
python $H/lamp_blink.py blink $O/blink $2 10 21
python $H/graphics_auto.py
python -c "
import sys;sys.path.insert(0,'tools/studio')
import studio_bridge as sb
b=sb.Bridge(60);print(str(b.tool('start_stop_play',{'studio_id':b.studio_id('Game'),'is_start':False})[1])[:60]);b.close()"
sleep 4
python $H/final.py state
python $H/graphics_auto.py read
