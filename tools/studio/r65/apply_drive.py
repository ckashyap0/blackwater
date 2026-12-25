"""Put the R65 car work into Studio (Edit mode, needs the Studio turn). Every step checks first and can run twice.

  python tools/studio/r65/apply_drive.py backup         copies of the script, ArrivalCar and BW_CrewCarTemplate to ServerStorage.BackupR65
  python tools/studio/r65/apply_drive.py script [REV]   ArrivalDrive from this folder; Studio must still hold the text of git REV (default dee05d9)
  python tools/studio/r65/apply_drive.py car            black glass, seats out, a plain black lining behind the glass
  python tools/studio/r65/apply_drive.py check          read only: what is in Studio now
"""
import subprocess
import sys

sys.path.insert(0, "tools/studio")
import studio_bridge as sb

PATH = "places/game/src/ReplicatedStorage/Game/Shared/Utilities/ArrivalDrive.luau"
HEAD = """
local mod=game.ReplicatedStorage.Game.Shared.Utilities.ArrivalDrive
local yard=workspace.BlackwaterAuthoring.SurfaceYard
local car=yard['12_Props'].ArrivalCar
local SS=game:GetService('ServerStorage')
local function hash(s)local h=5381 for i=1,#s do h=(h*33+s:byte(i))%4294967296 end return h end
"""

BACKUP = HEAD + """
local f=SS:FindFirstChild('BackupR65') or Instance.new('Folder');f.Name='BackupR65';f.Parent=SS
local out={}
local function keep(name,o)
 if not o then table.insert(out,name..': missing') return end
 if f:FindFirstChild(name) then table.insert(out,name..': already kept') return end
 local c=o:Clone();c.Name=name;c:SetAttribute('BackupOf',o:GetFullName())
 if c:IsA('LuaSourceContainer') then local v=Instance.new('StringValue');v.Name=name;v.Value=o.Source;v:SetAttribute('BackupOf',o:GetFullName());c=v end
 c.Parent=f;table.insert(out,name..': kept')
end
keep('Script_ArrivalDrive',mod);keep('Replaced_ArrivalCar',car);keep('Replaced_BW_CrewCarTemplate',SS:FindFirstChild('BW_CrewCarTemplate',true))
return table.concat(out,'\\n')
"""

CAR = HEAD + """
assert(SS:FindFirstChild('BackupR65') and SS.BackupR65:FindFirstChild('Replaced_ArrivalCar'),'back up first')
local n=0
local seats=car:FindFirstChild('Car_Seats',true);if seats then seats:Destroy();n+=1 end
local inside=car:FindFirstChild('Car_Interior',true)
if inside then
 for _,d in inside:GetChildren()do if d:IsA('SurfaceAppearance') or d:IsA('Decal') then d:Destroy();n+=1 end end
 inside.Material=Enum.Material.SmoothPlastic;inside.MaterialVariant='';inside.Color=Color3.new(0,0,0);inside.Reflectance=0;inside.Transparency=0
 inside:SetAttribute('R65Black',true)
end
local glass=car:FindFirstChild('Car_Glass',true)
glass.Material=Enum.Material.Glass;glass.Color=Color3.fromRGB(5,6,8);glass.Transparency=0;glass.Reflectance=.06
glass:SetAttribute('R65Black',true)
return 'car done, removed '..n
"""

CHECK = HEAD + """
local out={'script '..#mod.Source..' '..hash(mod.Source)}
for _,d in car:GetDescendants()do if d:IsA('BasePart') then
 table.insert(out,('%s %s T%.2f R%.2f rgb(%d,%d,%d) sa=%s shadow=%s'):format(d.Name,d.Material.Name,d.Transparency,d.Reflectance,d.Color.R*255,d.Color.G*255,d.Color.B*255,tostring(d:FindFirstChildOfClass('SurfaceAppearance')~=nil),tostring(d.CastShadow))) end end
return table.concat(out,'\\n')
"""


def git_text(rev):
    raw = subprocess.run(["git", "show", rev + ":" + PATH], capture_output=True, check=True).stdout
    return raw.decode("utf-8").replace("\r\n", "\n")


def lua_str(t):
    eq = "=" * 7
    assert "]" + eq + "]" not in t
    return "[" + eq + "[\n" + t + "]" + eq + "]"


def script(rev):
    new = open(PATH, encoding="utf-8", newline="").read().replace("\r\n", "\n")
    return HEAD + "local old=" + lua_str(git_text(rev)) + "\nlocal new=" + lua_str(new) + """
if mod.Source==new then return 'already current '..hash(new) end
if mod.Source~=old then return 'MISMATCH, not pushed: Studio has '..#mod.Source..' '..hash(mod.Source)..', expected '..#old..' '..hash(old) end
if not pcall(function()mod.Source=new end) or mod.Source~=new then game:GetService('ScriptEditorService'):UpdateSourceAsync(mod,function()return new end) end
return (mod.Source==new and 'pushed ' or 'FAILED ')..#new..' '..hash(new)
"""


if __name__ == "__main__":
    what = sys.argv[1]
    code = {"backup": BACKUP, "car": CAR, "check": CHECK}.get(what) or script(sys.argv[2] if len(sys.argv) > 2 else "dee05d9")
    b = sb.Bridge(120)
    ok, text = b.tool("execute_luau", dict(studio_id=b.studio_id("Game"), code=code, datamodel_type="Edit", timeout=50))[:2]
    print(ok, text)
