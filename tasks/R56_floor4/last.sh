cd /c/Users/chinm/blackwater/tasks/R56_floor4
cat > /tmp/un.lua <<'L'
local p=game.Players:GetPlayers()[1] p.Character.HumanoidRootPart.Anchored=false return 'free'
L
python ../../tools/studio/studio_bridge.py luau "$(cygpath -w /tmp/un.lua)" --dm Server
python capture.py shots_corr.json shots
python play_run.py jobs2 | tail -3 | cut -c1-200
(python play_run.py restart_run > /tmp/rr2.txt 2>&1; echo done >> /tmp/rr2.txt) &
until grep -q "running\|nopath\|^done" /tmp/rr2.txt; do sleep .3; done
python capture.py shots_lit.json shots --stay
until grep -q "^done" /tmp/rr2.txt; do sleep 1; done
python play_run.py stop | tail -1; echo ALLDONE
