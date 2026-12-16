"""Run Luau files (or a tool call) in the Game studio through smcp.py.

python lx.py file.lua [file2.lua ...]      -> execute_luau in Edit, Game place
python lx.py --tool name '{"json":"args"}'  -> any tool, studio_id added
Env STUDIO=lobby picks the Lobby place.
"""
import json, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
IDS = {"game": "9a5d8bea-475d-4290-a100-bcd4685cd04f", "lobby": "0a59131d-a544-44a3-aaed-ebb3f39caabf"}
sid = IDS[os.environ.get("STUDIO", "game")]
dm = os.environ.get("DM", "Edit")
calls = []
args = sys.argv[1:]
if args and args[0] == "--tool":
    a = json.loads(args[2]) if len(args) > 2 else {}
    a.setdefault("studio_id", sid)
    calls.append({"name": args[1], "arguments": a})
else:
    for f in args:
        calls.append({"name": "execute_luau", "arguments": {
            "code": open(f, encoding="utf-8").read(), "datamodel_type": dm, "studio_id": sid}})
fd, path = tempfile.mkstemp(suffix=".json", dir=HERE)
with os.fdopen(fd, "w", encoding="utf-8") as fh:
    json.dump(calls, fh)
env = dict(os.environ, PYTHONIOENCODING="utf-8")
try:
    r = subprocess.run([sys.executable, os.path.join(HERE, "smcp.py"), path, os.environ.get("TMO", "120")],
                       env=env, cwd=HERE)
finally:
    os.remove(path)
sys.exit(r.returncode)
