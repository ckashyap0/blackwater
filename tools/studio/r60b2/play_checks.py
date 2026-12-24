"""Run git's Level3Checks inside a running playtest (Server), in memory: nothing in the place changes.
  python tools/studio/r60b2/play_checks.py      (hold the Studio turn, playtest running, Floor templates parked)"""
import pathlib, subprocess, sys, tempfile
ROOT = pathlib.Path(__file__).resolve().parents[3]; SRC = ROOT / 'places/game/src'
SH, SV = 'ReplicatedStorage/Game/Shared/', 'ServerScriptService/GameServer/'
NEW = {'Shared': [SH + 'Config/Level3.luau', SH + 'Utilities/F3WorkProps.luau', SH + 'Utilities/F3WashView.luau', SH + 'Utilities/BlackWaterFilm.luau'],
       'Server': [SV + 'Floors/FilterWash.luau', SV + 'Floors/Level3Floor.luau', SV + 'Development/Level3Checks.luau']}
code = '''local box=Instance.new('Folder') box.Name='BWMem'
local sh=game.ReplicatedStorage.Game.Shared:Clone() sh.Parent=box
local sv=Instance.new('Folder') sv.Name='GameServer' sv.Parent=box
for _,n in {'Floors','Services','Data'} do local x=game.ServerScriptService.GameServer:FindFirstChild(n) if x then x:Clone().Parent=sv end end
local dev=Instance.new('Folder') dev.Name='Development' dev.Parent=sv
local function put(root,path,src) local at=root local parts=path:split('/') for i=1,#parts-1 do at=at:FindFirstChild(parts[i]) end local m=at:FindFirstChild(parts[#parts]) if not m then m=Instance.new('ModuleScript') m.Name=parts[#parts] m.Parent=at end m.Source=src end
'''
for root, files in NEW.items():
    for f in files:
        t = (SRC / f).read_text(encoding='utf-8'); assert ']=====]' not in t
        rel = f[len(SH if root == 'Shared' else SV):-5]
        code += "put(%s,'%s',[=====[\n%s]=====])\n" % ('sh' if root == 'Shared' else 'sv', rel, t)
code += '''local n=0
for _,m in box:GetDescendants() do if m:IsA('ModuleScript') then local s,k=m.Source,0
 for _,a in {"game%.ReplicatedStorage%.Game%.Shared","game:GetService%('ReplicatedStorage'%)%.Game%.Shared",'game:GetService%("ReplicatedStorage"%)%.Game%.Shared',"ReplicatedStorage%.Game%.Shared"} do
  local c s,c=s:gsub(a,"script:FindFirstAncestor('BWMem').Shared") k+=c end
 if k>0 then m.Source=s n+=1 end end end
local ok,r=pcall(function() return require(dev.Level3Checks).Run() end)
if not ok then box:Destroy() return 'could not run: '..tostring(r) end
local o,good={},0 for _,t in r.results do if t.passed then good+=1 else o[#o+1]='FAIL '..t.name..'\\n   '..tostring(t.error):sub(1,500) end end
box:Destroy() return good..' of '..#r.results..' passed, '..n..' modules redirected\\n'..table.concat(o,'\\n')'''
p = pathlib.Path(tempfile.gettempdir()) / 'play_checks.luau'; p.write_text(code, encoding='utf-8')
sys.exit(subprocess.call([sys.executable, str(ROOT / 'tools/studio/r61/run.py'), str(p), 'Server'], cwd=ROOT))
