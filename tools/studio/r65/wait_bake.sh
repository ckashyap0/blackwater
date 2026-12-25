# Ends when a bake may start: Studio in Edit, no other Blender, and motion (frame times) does not hold the Studio turn.
for i in $(seq 1 400); do
  if ! tasklist | grep -qi "^blender.exe" && ! python C:/Users/chinm/blackwater/tools/studio/turn.py status | head -1 | grep -q "motion since" && python tools/studio/r65/in_edit.py 2>/dev/null; then
    echo "free for a bake at $(date +%T)"; python C:/Users/chinm/blackwater/tools/studio/turn.py status | head -1; exit 0
  fi
  sleep 30
done
echo "not free in 200 minutes"; exit 4
