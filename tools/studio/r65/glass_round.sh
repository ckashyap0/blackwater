#!/bin/bash
# R65: one playtest for the lead's last order, nothing is saved.   glass_round.sh OUT [STRENGTH...]     no strength: pictures of the saved place only
O=$1; shift; H=tools/studio/r65
python $H/drive.py $O/c_drive --gate --level 10 --keep
if [ -n "$1" ]; then python $H/lamp_glass.py try $O/glass "$@"; else python $H/lamp_glass.py look $O/glass_saved; fi
python $H/graphics_auto.py
python -c "
import sys;sys.path.insert(0,'tools/studio')
import studio_bridge as sb
b=sb.Bridge(60);print(str(b.tool('start_stop_play',{'studio_id':b.studio_id('Game'),'is_start':False})[1])[:60]);b.close()"
sleep 4
python $H/final.py state
python $H/graphics_auto.py read
