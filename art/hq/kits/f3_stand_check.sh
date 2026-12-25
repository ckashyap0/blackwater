while tasklist | grep -q "^blender.exe" || ! python C:/Users/chinm/blackwater/tools/studio/turn.py status | grep -q "^TURN: free"; do sleep 7; done   # quiet
SP=C:/Users/chinm/AppData/Local/Temp/claude/s/895127657134/scratchpad
D=C:/Users/chinm/Downloads/BlackWaterModels/BW3/f3_stand_dry; mkdir -p $D/_work $D/previews; touch $SP/start
python art/hq/assemble.py art/hq/kits/f3_stand.py $SP/stand.py >/dev/null || exit 1
B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"
BW_NOMAIN=1 BW_STAND=1 "$B" -b --factory-startup --python $SP/stand.py -- $D --dry "$@" > $SP/stand.log 2>&1
grep "Error\|TRIS\|look\|, line \|TALLY.*Body " $SP/stand.log | tail -30
[ $D/F3Stand.fbx -nt $SP/start ] || { echo "no new export"; exit 1; }
"$B" -b --factory-startup --python art/hq/inside_out.py -- $D 2>&1 | grep "^INS\|Error" | grep -v "bad 0 "; "$B" -b --factory-startup --python art/hq/shape.py -- $D --debug 2>&1 | grep "^SHP\|^MOV\|Error\|   round\|   part"
