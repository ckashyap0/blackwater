cd /c/Users/chinm/blackwater/tasks/R56_floor4
ONLY=Dials python windows.py | cut -c1-200
python play_run.py jobs2 | cut -c1-260
echo JOBSDONE; date
python capture.py shots_dark.json dark2 | grep -v saved
echo DARKDONE; date
python chase_keys.py 1.0 | cut -c1-6000
echo CHASEDONE; date
