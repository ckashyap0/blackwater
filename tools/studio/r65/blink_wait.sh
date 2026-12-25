#!/bin/bash
# Waits for the Studio turn, runs blink_round.sh, gives the turn back. Runs NOTHING without the turn (exit code of turn.py).
O=$1; T=C:/Users/chinm/blackwater/tools/studio/turn.py
if python $T wait drive "R65: lamp blink test with a fixed camera and the gate lamp from level 10 to 21, about 8 min, no save" 60 > $O/wait.log 2>&1; then
  bash tools/studio/r65/blink_round.sh $O $O/level10_walk > $O/blink.log 2>&1
  python $T release drive "lamp test over, Play stopped, graphics Automatic, nothing changed or saved"
else
  echo "no turn in 60 minutes, nothing run"
fi
tail -4 $O/blink.log
