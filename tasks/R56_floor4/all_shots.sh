cd /c/Users/chinm/blackwater/tasks/R56_floor4
python play_run.py setup | tail -3 | cut -c1-200
python play_run.py open | tail -2 | cut -c1-200
python capture.py shots.json shots | grep -v saved; ls shots | wc -l
python ../../tools/studio/studio_bridge.py luau prop_views.lua --dm Client > views_raw.txt
python - <<'P'
import json
t=open('views_raw.txt',encoding='utf-8').read().strip()
v=json.loads(t); v=json.loads(v) if isinstance(v,str) else v
json.dump(v,open('views.json','w'),indent=0); print('views',len(v),'none',sum(1 for x in v if x.get('none')))
P
python sheets.py views.json props | grep -v " ok"; ls props | wc -l; date; echo ALLDONE
