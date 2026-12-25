#!/bin/bash
# when_free.sh <command...>: waits until no other Blender runs (checked twice, 20 s apart) and the Studio turn is not "$HOLD", then runs the command.
busy() { tasklist //FI "IMAGENAME eq blender.exe" 2>/dev/null | grep -qi blender.exe || python C:/Users/chinm/blackwater/tools/studio/turn.py status | head -1 | grep -Eq "TURN: (${HOLD:-none}) "; }
for i in $(seq 1 700); do if ! busy; then sleep 20; busy || { echo "free $(date +%H:%M:%S)"; exec "$@"; }; fi; sleep 10; done
echo "never free"; exit 2
