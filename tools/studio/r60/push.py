"""Guarded push of the R60 batch 1 scripts: checks every live Source against BASE, backs up, then writes.
python tools/studio/r60/push.py BASE check|push [HEADREF]   (hold the Studio turn for push)
FiltrationController is left out: git carries the R61 light hook, which is not in Studio (see toast.luau)."""
import json, os, subprocess, sys, tempfile
base, mode = sys.argv[1], sys.argv[2]
head = sys.argv[3] if len(sys.argv) > 3 else "HEAD"
SH, SV = "places/game/src/ReplicatedStorage/Game/Shared/", "places/game/src/ServerScriptService/GameServer/"
CL = "places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/"
# Fixed list on purpose: a diff against HEAD once picked up another session's script after a merge.
files = [SH + "Config/Level3.luau", SH + "Utilities/F3Beats/TimeSlip.luau", SH + "Utilities/F3ShiftChange.luau",
         SH + "Utilities/MartyF3Client.luau", SH + "Utilities/MartyTalk.luau", SV + "Development/Level3Checks.luau",
         SV + "Floors/Level3Floor.luau", SV + "Floors/MartyF3.luau",
         CL + "F3WindowController.luau"]
ROOT = "places/game/src/"
def inst(f): return f[len(ROOT):].replace(".luau", "").split("/")
def txt(ref, f): return subprocess.check_output(["git", "show", ref + ":" + f]).decode("utf-8").replace("\r\n", "\n")
def h(s):
    v = 5381
    for c in s.encode("utf-8"): v = (v * 33 + c) % 4294967296
    return "%08x" % v
HEAD = """local function hash(s) local h=5381 for i=1,#s do h=(h*33+s:byte(i))%4294967296 end return string.format('%08x',h) end
local s=game for _,n in {PATH} do s=s:FindFirstChild(n) assert(s,'missing '..n) end
local cur=(s.Source:gsub('\\r\\n','\\n'))
"""
out = os.path.join(tempfile.gettempdir(), "r60_push"); os.makedirs(out, exist_ok=True)
bridge = os.path.join(os.path.dirname(__file__), "..", "studio_bridge.py")
def run(name, code):
    p = os.path.join(out, name + ".lua"); open(p, "w", encoding="utf-8", newline="\n").write(code)
    r = subprocess.run([sys.executable, bridge, "luau", p, "--place", "Game", "--dm", "Edit"], capture_output=True, text=True, encoding="utf-8")
    return (r.stdout + r.stderr).strip()
bad = 0
for step in (["check"] if mode == "check" else ["check", "push"]):
    for f in files:
        p = inst(f); old, new = txt(base, f), txt(head, f)
        code = HEAD.replace("PATH", ",".join(json.dumps(x) for x in p))
        ok = "local o,n=hash((cur:gsub('\\n+$',''))),%s\n" % json.dumps(h(old.rstrip("\n")))
        if step == "check":
            code += ok + "if o==n then return 'MATCH' end if o==%s then return 'ALREADY NEW' end return 'DIFFERS '..#cur" % json.dumps(h(new.rstrip("\n")))
        else:
            assert "]=======]" not in new
            code += ok + "local new=[=======[\n" + new + "]=======]\nif cur==new then return 'ALREADY NEW' end\nif o~=n then return 'MISMATCH not pushed' end\n" + \
                "local SS=game.ServerStorage local r=SS:FindFirstChild('BackupR60') or Instance.new('Folder') r.Name='BackupR60' r.Parent=SS\n" + \
                "local b=r:FindFirstChild('B1_Scripts') or Instance.new('Folder') b.Name='B1_Scripts' b.Parent=r\n" + \
                "if not b:FindFirstChild(s.Name) then local v=s:Clone() v:SetAttribute('BackupOf',s:GetFullName()) v.Parent=b end\n" + \
                "game:GetService('ScriptEditorService'):UpdateSourceAsync(s,function() return new end)\nreturn (s.Source:gsub('\\r\\n','\\n'))==new and 'PUSHED' or 'FAILED'"
        r = run("_".join(p[-2:]) + "_" + step, code); print(step, p[-1], r[-200:])
        if not any(k in r for k in ("MATCH", "ALREADY NEW", "PUSHED")) or "MISMATCH" in r: bad += 1
    if bad: sys.exit("STOPPED: %d problem(s)" % bad)
