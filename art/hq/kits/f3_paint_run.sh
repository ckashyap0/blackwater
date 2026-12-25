# Bakes, bar checks and pictures of the painted Floor 3 kits, one after another, no agent needed.
#   bash art/hq/kits/f3_paint_run.sh bake point:Board,Taps lab:Cabinet,Unit stand:x table:Table,Top panel:Panel,PanelBack gauge:Gauge handle:Handle bottles:Bottles
#   bash art/hq/kits/f3_paint_run.sh bar  point lab ...        writes f3_paint_<name>/bar.txt
#   bash art/hq/kits/f3_paint_run.sh show point lab ...        pictures of the baked files in BW3/f3_show/previews
# Waits while another Blender works or somebody holds the Studio turn.
BW="C:/Users/chinm/Downloads/BlackWaterModels/BW3"; B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"; T=$(cygpath -m "$TEMP"); job=$1; shift
quiet() { while tasklist | grep -q "^blender.exe" || ! python C:/Users/chinm/blackwater/tools/studio/turn.py status | grep -q "^TURN: free"; do sleep 7; done; }
for j in "$@"; do n=${j%%:*}; s=${j#*:}; D=$BW/f3_paint_$n; K=f3_works_paint; unset BW_STAND BW_PAINT BW_SHOW; [ $n = stand ] && { K=f3_stand; export BW_STAND=1; }
 quiet; a=$(date +%s)
 if [ $job = bar ]; then python art/hq/bar.py $D > $D/bar.txt 2>&1; echo "bar $n: $(tail -1 $D/bar.txt)"; continue; fi
 python art/hq/assemble.py art/hq/kits/$K.py "$T/f3_$job.py" >/dev/null || exit 1
 if [ $job = bake ]; then mkdir -p $D/_work $D/previews; [ $n = stand ] || export BW_PAINT=$s; O=$D; else O=$BW/f3_show; mkdir -p $O/_work $O/previews; export BW_SHOW=$D; fi
 BW_NOMAIN=1 "$B" -b --factory-startup --python "$T/f3_$job.py" -- $O > "$TEMP/f3_${job}_$n.log" 2>&1
 echo "$job $n $(( $(date +%s)-a )) s, faults $(grep -c 'OVER\|Error' "$TEMP/f3_${job}_$n.log")"
done
