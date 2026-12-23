cd /c/Users/chinm/blackwater/tasks/R56_floor4
python boot.py | cut -c1-200
python play_run.py setup | tail -3 | cut -c1-220
python play_run.py open | tail -2 | cut -c1-220
echo OPENED
python capture.py shots.json shots2 | grep -v saved; python capture.py shots_corr.json shots2 | grep -v saved; ls shots2 | wc -l
python capture.py shots_machines.json mach2 | grep -v saved; ls mach2 | wc -l
echo ROOMSDONE
python sheets.py views2.json props2 | grep -v " ok"; ls props2 | wc -l
date; echo ALLDONE
