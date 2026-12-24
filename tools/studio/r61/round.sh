# round.sh <tag> : in a running playtest, load Floor 3 and take the hall views (torch off, HUD hidden) + a 3-column sheet: old, first version, <tag>
R="python tools/studio/r61/run.py"; T=$1
D=$($R tools/studio/r61/draws.luau Client); echo "$D"
case "$D" in "0 frames"*|*"view 1,"*) echo "STOP: the Studio view does not draw"; exit 3;; esac
$R "$(cygpath -w /tmp/boot.luau)" Server; $R tools/studio/r61/transfer3.luau Client; $R tools/studio/r61/arrived3.luau Server | cut -c1-40; sleep 25
$R tools/studio/r61/draws.luau Client; $R tools/studio/r61/clear_cut.luau Client; sleep 3; $R tools/studio/r61/clear_cut.luau Client; $R tools/studio/r61/measure_client.luau Client
python tools/studio/r61/pics.py warm Beds south,mezz,door >/dev/null; $R tools/studio/r61/marty_standin.luau Client; sleep 4
python tools/studio/r61/pics.py $T - door | tail -1; python tools/studio/r61/run.py tools/studio/r61/marty_gone.luau Client
python tools/studio/r61/pics.py $T - south,mezz | tail -1; python tools/studio/r61/pics.py ${T}w Filter4 filter | tail -1; python tools/studio/r61/pics.py ${T}b Power filter | tail -1
python tools/studio/r61/three.py $T
