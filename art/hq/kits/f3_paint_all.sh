# The one bake of batches 3 and 4: measures first, stops at the first fault, then bakes, checks and takes pictures. Run it from the repo root when Blender is ours.
#   bash art/hq/kits/f3_paint_all.sh      needs %TEMP%/dry2.sh (dry export of all sets with inside_out.py and shape.py)
T=$(cygpath -u "$TEMP"); L=$T/f3_all_dry.txt
{ bash $T/dry2.sh; bash art/hq/kits/f3_stand_check.sh; } > $L 2>&1
SL=$(sed -n "s/^SP=//p" art/hq/kits/f3_stand_check.sh)/stand.log; grep -h "TURNED" $T/dry.log $SL > $L.turned
bad=$(python - "$L" <<'P'
import re, sys
t = open(sys.argv[1], errors='replace').read(); n = 0
for k, s, c in re.findall(r'^(\S+)\s+sharp ([\d.]+)%.*?coarse ([\d.]+)%', t, re.M):
    n += 1
    if float(s) > 2 or float(c) > 6: print('EDGES', k, s, c)
for l in t.splitlines():
    if 'OVER' in l or 'Error' in l and 'HIP' not in l or 'no export' in l or 'no new export' in l or l.startswith('INS') and 'bad 0 ' not in l: print(l[:160])
P = {}
for k, a, b, c, d in re.findall(r'^SHP (Pedestal\w+?)(?:_\w+)? sharp ([\d.]+) of ([\d.]+) coarse ([\d.]+) of ([\d.]+)', t, re.M):
    v = P.setdefault(k, [0, 0, 0, 0]); v[:] = [x + float(y) for x, y in zip(v, (a, b, c, d))]
for k, v in P.items():
    if v[0] > .02 * v[1] or v[2] > .06 * v[3]: print('EDGES', k, v)
if len(P) < 3: print('stand not measured')
if n < 10: print('only', n, 'models measured')
P
)
[ -s $L.turned ] && bad="$bad $(cat $L.turned)"; rm -f $L.turned
[ -n "$bad" ] && { echo "STOPPED before the bake:"; echo "$bad"; exit 1; }
N="point lab stand table panel gauge handle bottles"
bash art/hq/kits/f3_paint_run.sh bake point:Board,Taps lab:Cabinet,Unit stand:x table:Table,Top panel:Panel,PanelBack gauge:Gauge handle:Handle bottles:Bottles
bash art/hq/kits/f3_paint_run.sh bar $N; bash art/hq/kits/f3_paint_run.sh show $N; echo ALLDONE
