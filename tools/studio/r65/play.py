"""play.py start|stop: one playtest in the Game place through the bridge."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge
b = Bridge(timeout=90); sid = b.studio_id("Game")
print(b.tool("start_stop_play", {"is_start": sys.argv[1] == "start", "studio_id": sid})[1][:200]); print(b.tool("get_studio_state", {"studio_id": sid})[1][:300]); b.close()
