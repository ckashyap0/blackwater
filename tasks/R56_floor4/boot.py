"""R56: starts a playtest and repairs TemporaryFloor's stray print() in the RUNNING copy only (gone on stop). The place is not changed."""
import os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools", "studio"))
from studio_bridge import Bridge
b = Bridge(timeout=100); sid = b.studio_id("Game")
print(b.tool("get_studio_state", {"studio_id": sid})[1][:150])
if "--fix" not in sys.argv: print(b.tool("start_stop_play", {"is_start": True, "studio_id": sid})[1][:100], flush=True)
if '--fix' not in sys.argv: time.sleep(15)
run = lambda dm, c: b.tool("execute_luau", {"code": c, "datamodel_type": dm, "studio_id": sid})[1]
print("debug before", run("Server", "return tostring(game.ServerScriptService:FindFirstChild('ElevatorDebug',true))"))
FIX = """
local G=game.ServerScriptService.GameServer
if G:FindFirstChild('ElevatorDebug',true) then return 'server is up, no repair' end
local m=G.Floors.TemporaryFloor local src=m.Source local cut=src:gsub('(return table%.freeze%(Floor%))%s*print%(%)%s*$','%1\\n')
if cut==src and not G:GetAttribute('BootstrapState') then return 'nothing to repair' end
local c=G:Clone() for k in c:GetAttributes() do if k:find('^Bootstrap') then c:SetAttribute(k,nil) end end c.Floors.TemporaryFloor.Source=cut G:Destroy() c.Parent=game.ServerScriptService
return 'repaired the running copy'"""
print(run("Server", FIX)); time.sleep(12)
print("debug after", run("Server", "return tostring(game.ServerScriptService:FindFirstChild('ElevatorDebug',true))..' chars '..tostring(game.Players:GetPlayers()[1].Character)"))
b.close()
