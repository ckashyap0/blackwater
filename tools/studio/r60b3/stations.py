"""R60 batch 3 in Studio (Edit, Studio turn held). Scripts and models go in and out together.
  python tools/studio/r60b3/stations.py in|out          both
  python tools/studio/r60b3/stations.py scripts-in|scripts-out|models-in|models-out
Old scripts are git OLD; every script is hash-checked before anything is written."""
import pathlib, subprocess, sys
HERE = pathlib.Path(__file__).resolve(); ROOT = HERE.parents[3]; sys.path.insert(0, str(HERE.parents[1]))
import studio_bridge as sb
OLD, NEW, G = 'c81dd50', '9fe62fa', 'places/game/src/'  # NEW is pinned: later commits hold the batch 4 scripts, which need the wash tables
FILES = ['ReplicatedStorage/Game/Shared/Config/Level3', 'ReplicatedStorage/Game/Shared/Utilities/F3WorkProps', 'ServerScriptService/GameServer/Floors/Level3Floor',
         'StarterPlayer/StarterPlayerScripts/GameClient/Controllers/FiltrationController', 'ServerScriptService/GameServer/Development/Level3Checks']

HALL = ('-- (R61) sample light for the filter bed hall, off unless BWHallLook is set in Studio', '-- (R61) light of the filter bed hall, off when the workspace attribute BWHallLook is false')


def text(ref, f):
    r = subprocess.run(['git', 'show', '%s:%s%s.luau' % (ref, G, f)], capture_output=True, cwd=ROOT)
    s = r.stdout.decode('utf-8').replace('\r\n', '\n') if r.returncode == 0 else None
    if ref == OLD and f.endswith('FiltrationController'):  # motion changed this one line in Studio on 24 December (R61): going out must give it back
        s = s.replace(*HALL)
        assert HALL[1] in s
    return s


def h(s):
    x = 5381
    for c in s.encode('utf-8'): x = (x * 33 + c) % 4294967296
    return x


def run(code):
    b = sb.Bridge(200); r = str(b.tool('execute_luau', {'code': code, 'datamodel_type': 'Edit', 'studio_id': b.studio_id('Game'), 'timeout': 180})[1]); b.close(); print(r[:3000]); return r


def scripts(frm, to):
    code = "assert(not game:GetService('RunService'):IsRunning(),'edit only')\nlocal function H(s) local h=5381 for i=1,#s do h=(h*33+s:byte(i))%4294967296 end return h end\nlocal plan,out={},{}\n"
    for f in FILES:
        a, b = text(frm, f), text(to, f); path = f.split('/')
        assert ']====]' not in (b or '')
        code += "do local at=game for n in ('%s'):gmatch('[^/]+') do at=assert(at:FindFirstChild(n),n) end local cur=at:FindFirstChild('%s')\n" % ('/'.join(path[:-1]), path[-1])
        code += ("assert(cur and (H(cur.Source)==%d or H(cur.Source)==%s),'live differs: %s')\n" % (h(a), h(b) if b else 0, path[-1])) if a else ("assert(not cur or H(cur.Source)==%d,'exists: %s')\n" % (h(b), path[-1]))
        code += "plan[#plan+1]={at=at,cur=cur,name='%s'%s} end\n" % (path[-1], ',src=[====[\n%s]====]' % b if b else '')
    run(code + '''for _,p in plan do if not p.src then if p.cur then p.cur:Destroy() end out[#out+1]=p.name..' removed' else local s=p.cur if not s then s=Instance.new('ModuleScript') s.Name=p.name s.Parent=p.at end if s.Source~=p.src then s.Source=p.src end out[#out+1]=p.name..' '..#s.Source..' '..tostring(s.Source==p.src) end end
return table.concat(out,'\\n')''')


def models(mode): run("local MODE='%s'\n" % mode + (HERE.parent / 'stations.luau').read_text(encoding='utf-8'))


a = sys.argv[1]
if a in ('in', 'scripts-in'): scripts(OLD, NEW)
if a in ('in', 'models-in'): models('in')
if a in ('out', 'models-out'): models('out')
if a in ('out', 'scripts-out'): scripts(NEW, OLD)
