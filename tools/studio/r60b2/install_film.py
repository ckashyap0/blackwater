"""Black water film (R60 D4) in Studio, Edit mode only. Hold the Studio turn.

  python tools/studio/r60b2/install_film.py scripts   guarded push of the four scripts, backup in ServerStorage.BackupR60.D4_Scripts
  python tools/studio/r60b2/install_film.py kit       build the kit from the inserted package Workspace.R60_BlackWater into BackupR60.D4_Kit
  python tools/studio/r60b2/install_film.py on|off    move the kit into / out of ReplicatedStorage.Game.Assets
Without the kit in Assets, BlackWaterController draws the old boxes, so "off" is the old look.
"""
import json
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve()
ROOT = HERE.parents[3]
sys.path.insert(0, str(HERE.parents[1]))
import studio_bridge as sb

BASE = 'origin/main'  # what Studio must hold before the push ...
PREV = '1abdcf6'  # ... or our own first push
G = 'places/game/src/'
CL = 'StarterPlayer/StarterPlayerScripts/GameClient/Controllers/'
FILES = [
    'ReplicatedStorage/Game/Shared/Utilities/BlackWaterFilm.luau',  # new
    CL + 'BlackWaterController.luau',
    CL + 'FiltrationController.luau',
    'ServerScriptService/GameServer/Development/Level3Checks.luau',
]
KIT = pathlib.Path(r'C:\Users\chinm\Downloads\BlackWaterModels\BW3\f3_black_water')
GUARD = '''assert(not game:GetService('RunService'):IsRunning(),'edit only')
local SS=game:GetService('ServerStorage')
local root=SS:FindFirstChild('BackupR60') or Instance.new('Folder') root.Name='BackupR60' root.Parent=SS
local assets=game.ReplicatedStorage.Game.Assets
local function H(s) local h=5381 for i=1,#s do h=(h*33+s:byte(i))%4294967296 end return h end
'''


def text(ref, f):
    r = subprocess.run(['git', 'show', ref + ':' + G + f], capture_output=True, cwd=ROOT)
    return r.stdout.decode('utf-8').replace('\r\n', '\n') if r.returncode == 0 else None


def h(s):
    x = 5381
    for c in s.encode('utf-8'):
        x = (x * 33 + c) % 4294967296
    return x


def run(code):
    b = sb.Bridge(120)
    print(str(b.tool('execute_luau', {'code': GUARD + code, 'datamodel_type': 'Edit', 'studio_id': b.studio_id('Game'), 'timeout': 60})[1])[:2500])
    b.close()


def scripts():
    code = '''local plan={}
local store=root:FindFirstChild('D4_Scripts') or Instance.new('Folder') store.Name='D4_Scripts' store.Parent=root
local out={}
'''
    for f in FILES:
        old, new = text(BASE, f), text('HEAD', f)
        assert new and ']====]' not in new
        path = f[:-len('.luau')].split('/')
        code += "do local at=game for _,n in {%s} do at=assert(at:FindFirstChild(n),n) end\n" % ','.join(map(json.dumps, path[:-1]))
        code += "local cur=at:FindFirstChild('%s') local src=[====[\n%s]====]\n" % (path[-1], new)
        code += "assert(H(src)==%d,'text changed on the way') " % h(new)
        if old is None:
            code += "assert(not cur or cur.Source==src or H(cur.Source)==%d,'exists already: %s')\n" % (h(text(PREV, f)), path[-1])
        else:
            code += "assert(cur and (H(cur.Source)==%d or H(cur.Source)==%d or cur.Source==src),'live differs: %s')\n" % (h(old), h(text(PREV, f)), path[-1])
        code += "plan[#plan+1]={at=at,cur=cur,src=src,name='%s'} end\n" % path[-1]
    code += '''for _,p in plan do -- nothing is written before every guard has passed
 local s=p.cur
 if not s then s=Instance.new('ModuleScript') s.Name=p.name s.Source=p.src s.Parent=p.at
 elseif s.Source~=p.src then
  if not store:FindFirstChild(p.name) then local v=s:Clone() v:SetAttribute('BackupOf',s:GetFullName()) v.Parent=store end
  s.Source=p.src
 end
 out[#out+1]=p.name..' '..#s.Source..' '..tostring(s.Source==p.src)
end
return table.concat(out,'\\n')'''
    run(code)


def kit():
    man, up = json.load(open(KIT / 'manifest.json')), json.load(open(KIT / 'upmap.json'))
    a = lambda n: 'BLACK' if up[n] == 'BLACK' else 'rbxassetid://' + up[n]
    want = [m for m in man['meshes'] if m['name'] in ('FilmA', 'FilmB', 'FilmC', 'FilmHead', 'FilmPool')]
    assert len(want) == 5
    rows = ','.join("{'%s',Vector3.new(%s)}" % (m['name'], ','.join(map(str, m['size_studs']))) for m in want)
    n = man['kit']
    run('''assert(not root:FindFirstChild('D4_Kit') and not assets:FindFirstChild('BlackWaterFilm'),'kit exists')
local raw,out=assert(workspace:FindFirstChild('R60_BlackWater'),'package missing'),{}
local function look(name,color,rough,metal,normal)
 local s=Instance.new('SurfaceAppearance') s.Name=name s.AlphaMode=Enum.AlphaMode.Transparency
 s.ColorMap,s.RoughnessMap=color,rough if metal~='BLACK' then s.MetalnessMap=metal end if normal then s.NormalMap=normal end return s
end
local kit=Instance.new('Folder') kit.Name='BlackWaterFilm'
for _,r in {%s} do
 local mp=assert(raw:FindFirstChild(r[1],true),'mesh missing '..r[1]):Clone() -- never edit the package itself
 local k=mp.Size/r[2]
 assert(math.abs(k.X/k.Z-1)<.02 and math.abs(k.Y/k.Z-1)<.03,r[1]..' scale is not even '..tostring(mp.Size))
 for _,c in mp:GetChildren() do c:Destroy() end
 mp.Size,mp.PivotOffset,mp.CFrame=r[2],CFrame.identity,CFrame.identity
 mp.Anchored,mp.CanCollide,mp.CanTouch,mp.CanQuery,mp.CastShadow=true,false,false,false,false
 mp.CollisionFidelity=Enum.CollisionFidelity.Box
 mp.TextureID,mp.Material,mp.Color='',Enum.Material.Plastic,Color3.new(1,1,1)
 look('WetLook','%s','%s','%s','%s').Parent=mp
 mp.Parent=kit out[#out+1]=mp.Name..' '..tostring(mp.Size)..' x'..string.format('%%.3f',k.X)
end
look('StainLook','%s','%s','BLACK').Parent=kit
local hold=Instance.new('Folder') hold.Name='D4_Kit' hold:SetAttribute('Note','R60 black water film, try 4. Goes to ReplicatedStorage.Game.Assets once Chinmay has approved the look')
kit.Parent=hold hold.Parent=root raw:Destroy()
return table.concat(out,'\\n')''' % (rows, a(n + '_Overlay.png'), a(n + '_Rough.png'), a(n + '_Metal.png'), a(n + '_Normal.png'),
                                     a(n + '_StainOverlay.png'), a(n + '_StainRough.png')))


def move(on):
    src, dst = ('root.D4_Kit', 'assets') if on else ('assets', 'root.D4_Kit')
    run("local k=assert(%s:FindFirstChild('BlackWaterFilm'),'kit is not there') k.Parent=%s return k:GetFullName()..' '..#k:GetChildren()" % (src, dst))


{'scripts': scripts, 'kit': kit, 'on': lambda: move(True), 'off': lambda: move(False)}[sys.argv[1]]()
