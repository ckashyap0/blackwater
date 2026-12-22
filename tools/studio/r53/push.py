"""Guarded push of the R53 scripts: checks every live Source against BASE first, backs up, then writes.
python tools/studio/r53/push.py BASE check|push   (hold the Studio turn for push)"""
import json, os, subprocess, sys, tempfile
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from studio_bridge import Bridge  # noqa
base, mode = sys.argv[1], sys.argv[2]
# Fixed list on purpose: a diff against HEAD once picked up another session's Floor 4 script after a merge.
files = [
    "places/game/src/ReplicatedStorage/Game/Shared/Config/Level3.luau",
    "places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/Fillers.luau",
    "places/game/src/ReplicatedStorage/Game/Shared/Utilities/F3Beats/MartyVoice.luau",
    "places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyF3Client.luau",
    "places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyGrey.luau",
    "places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyTalk.luau",
    "places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyVoice.luau",
    "places/game/src/ReplicatedStorage/Game/Shared/Utilities/MartyWhisper.luau",
    "places/game/src/ServerScriptService/GameServer/Development/Level3Checks.luau",
    "places/game/src/ServerScriptService/GameServer/Floors/Level3Floor.luau",
    "places/game/src/ServerScriptService/GameServer/Floors/Level3Windows.luau",
    "places/game/src/ServerScriptService/GameServer/Floors/MartyF3.luau",
    "places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/BlackWaterController.luau",
    "places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/FiltrationController.luau",
]
ROOT = "places/game/src/"
def inst(f):
    return f[len(ROOT):].replace(".server.luau", "").replace(".client.luau", "").replace(".luau", "").split("/")
def txt(ref, f):
    return subprocess.check_output(["git", "show", ref + ":" + f]).decode("utf-8").replace("\r\n", "\n")
def h(s):
    v = 5381
    for c in s.encode("utf-8"): v = (v * 33 + c) % 4294967296
    return "%08x" % v
HEAD = """local function hash(s) local h=5381 for i=1,#s do h=(h*33+s:byte(i))%4294967296 end return string.format('%08x',h) end
local s=game for _,n in {PATH} do s=s:FindFirstChild(n) assert(s,'missing '..n) end
local cur=(s.Source:gsub('\\r\\n','\\n'))
"""
out = os.path.join(tempfile.gettempdir(), "r53_push"); os.makedirs(out, exist_ok=True)
bridge = os.path.join(os.path.dirname(__file__), "..", "studio_bridge.py")
def run(name, code):
    p = os.path.join(out, name + ".lua"); open(p, "w", encoding="utf-8", newline="\n").write(code)
    r = subprocess.run([sys.executable, bridge, "luau", p, "--place", "Game", "--dm", "Edit"], capture_output=True, text=True, encoding="utf-8")
    return (r.stdout + r.stderr).strip()
bad = 0
for step in (["check"] if mode == "check" else ["check", "push"]):
    for f in files:
        p = inst(f); old, new = txt(base, f), txt("HEAD", f)
        code = HEAD.replace("PATH", ",".join(json.dumps(x) for x in p))
        ok = "local o,n=hash((cur:gsub('\\n+$',''))),%s\n" % json.dumps(h(old.rstrip("\n")))
        if step == "check":
            code += ok + "if o==n then return 'MATCH' end if o==%s then return 'ALREADY NEW' end return 'DIFFERS '..#cur" % json.dumps(h(new.rstrip("\n")))
        else:
            assert "]=======]" not in new
            code += ok + "local new=[=======[\n" + new + "]=======]\nif cur==new then return 'ALREADY NEW' end\nif o~=n then return 'MISMATCH not pushed' end\n" + \
                "local SS=game.ServerStorage local b=SS:FindFirstChild('BackupR53b') or Instance.new('Folder') b.Name='BackupR53b' b.Parent=SS\n" + \
                "if not b:FindFirstChild(s.Parent.Name..'_'..s.Name..'_src') then local v=Instance.new('StringValue') v.Name=s.Parent.Name..'_'..s.Name..'_src' pcall(function() v.Value=cur end) v:SetAttribute('BackupOf',s:GetFullName()) v.Parent=b end\n" + \
                "game:GetService('ScriptEditorService'):UpdateSourceAsync(s,function() return new end)\nreturn (s.Source:gsub('\\r\\n','\\n'))==new and 'PUSHED' or 'FAILED'"
        r = run("_".join(p[-2:]) + "_" + step, code); print(step, p[-1], r[-200:]); 
        if not any(k in r for k in ("MATCH", "ALREADY NEW", "PUSHED")) or "MISMATCH" in r: bad += 1
    if bad: sys.exit("STOPPED: %d problem(s)" % bad)
