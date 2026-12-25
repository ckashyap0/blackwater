"""Exit code 0 when Studio's Game window stands in Edit, 1 when somebody plays."""
import sys

sys.path.insert(0, "tools/studio")
import studio_bridge as sb

b = sb.Bridge(30)
r = str(b.tool("get_studio_state", {"studio_id": b.studio_id("Game")})[1])
b.close()
sys.exit(0 if "Mode: Edit" in r else 1)
