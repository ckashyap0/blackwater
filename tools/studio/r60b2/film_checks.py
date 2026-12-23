"""Run the black water look checks in Studio's Edit view without touching the place.

  python tools/studio/r60b2/film_checks.py

Nothing is parented into the game: the module and the checks are built in memory, run, and dropped.
"""
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[3]
SRC = ROOT / 'places/game/src'
film = (SRC / 'ReplicatedStorage/Game/Shared/Utilities/BlackWaterFilm.luau').read_text(encoding='utf-8')
checks = (SRC / 'ServerScriptService/GameServer/Development/Level3Checks.luau').read_text(encoding='utf-8')
part = checks[checks.index('-- (R60 D4) the look of the black water'):checks.index(' return {results=results}')]
part = re.sub(r'require\(game\.ReplicatedStorage[^)]*BlackWaterFilm\)', 'FILM', part)
code = '''local m=Instance.new('ModuleScript');m.Source=[==[%s]==]
local FILM=require(m);local out={}
local function template()return workspace.BlackwaterAuthoring.Level3 end
local function test(name,fn)local ok,err=xpcall(fn,debug.traceback);out[#out+1]=(ok and 'PASS ' or 'FAIL ')..name..(ok and '' or '\\n   '..tostring(err)) end
%s
m:Destroy();return table.concat(out,'\\n')''' % (film, part)
path = pathlib.Path(tempfile.gettempdir()) / 'film_checks.luau'
path.write_text(code, encoding='utf-8')
sys.exit(subprocess.call([sys.executable, str(ROOT / 'tools/studio/studio_bridge.py'), 'luau', str(path), '--place', 'Game', '--dm', 'Edit']))
