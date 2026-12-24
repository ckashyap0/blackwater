"""Pictures of Floor 3 from a running playtest (R60). Nothing here is saved in the place.
  python tools/studio/r60look/shot.py setup                          camera holder on the client
  python tools/studio/r60look/shot.py film  <name> x y z  tx ty tz [torch|dark]    old and new black water from one spot
  python tools/studio/r60look/shot.py eye   <name> [hud]             what the player sees right now
  python tools/studio/r60look/shot.py free                           give the camera back
"""
import pathlib
import sys
import time

ROOT = pathlib.Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tools/studio'))
import studio_bridge as sb

OUT = pathlib.Path(__file__).resolve().parents[3] / 'art/hq/out/r60look'
SETUP = '''local P,R=game.Players.LocalPlayer,game:GetService('RunService')
pcall(function() R:UnbindFromRenderStep('BWLook') end)
local FILM={FilmHead=true,FilmPool=true}
R:BindToRenderStep('BWLook',Enum.RenderPriority.Last.Value+60,function()
 local raw=workspace:GetAttribute('BWLookAt')
 if raw and raw~='' then local v=string.split(raw,',') for i=1,6 do v[i]=tonumber(v[i]) end workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(v[1],v[2],v[3]),Vector3.new(v[4],v[5],v[6])) end
 local hide=workspace:GetAttribute('BWLookHide')==true
 if hide then for _,g in P.PlayerGui:GetChildren() do if g:IsA('ScreenGui') and g.Enabled then g.Enabled=false g:SetAttribute('BWHid',true) end end
  for _,m in workspace.CurrentCamera:GetChildren() do if m:IsA('Model') then for _,p in m:GetDescendants() do if p:IsA('BasePart') then p.LocalTransparencyModifier=1 end end end end
 else for _,g in P.PlayerGui:GetChildren() do if g:GetAttribute('BWHid') then g.Enabled=true g:SetAttribute('BWHid',nil) end end end
 -- the old drawing from the same moment: the authored boxes show where the server's head has gone, the meshes hide
 local old=workspace:GetAttribute('BWLookOld')
 if old~=nil then
  for _,f in game:GetService('CollectionService'):GetTagged('BlackWaterReach') do if f:IsDescendantOf(workspace.Runtime) then
   local head,run,i=f:GetAttribute('Head') or 0,0,1
   while f:FindFirstChild('Seg'..i) do local s=f['Seg'..i] local on=old and head>run+.4
    s.Transparency=on and 0 or 1 for _,t in s:GetChildren() do if t:IsA('Texture') then t.Transparency=on and .6 or 1 end end
    run+=math.max(0,s.Size.Z-.9) i+=1 end
   for _,p in f:GetChildren() do if p:IsA('BasePart') and p.Name:sub(1,4)=='Film' then p.LocalTransparencyModifier=old and 1 or 0 end end
  end end
 end
end) return 'camera holder on'
'''


class Studio:
    def __init__(self):
        self.b = sb.Bridge(120)
        self.id = self.b.studio_id('Game')

    def run(self, code, dm='Client'):
        return str(self.b.tool('execute_luau', {'code': code, 'datamodel_type': dm, 'studio_id': self.id, 'timeout': 60})[1])

    def snap(self, name):
        OUT.mkdir(parents=True, exist_ok=True)
        ok, text, im = self.b.tool('screen_capture', {'datamodel_type': 'Client', 'capture_id': name, 'studio_id': self.id})
        if not im:
            return print('NO PICTURE', name, str(text)[:200])
        (OUT / (name + '.jpg')).write_bytes(im[0][1])
        print('saved', name)


def main():
    s, cmd, a = Studio(), sys.argv[1], sys.argv[2:]
    if cmd == 'setup':
        print(s.run(SETUP))
    elif cmd == 'film':
        torch = 'torch' in a
        look = ','.join(a[1:7])
        print(s.run("local p=game.Players:GetPlayers()[1] for _,k in {'EHFlashlightWanted','EHFlashlightOn'} do p:SetAttribute(k,%s) end return 'torch'" % str(torch).lower(), 'Server'))
        s.run("workspace:SetAttribute('BWLookAt','%s') workspace:SetAttribute('BWLookHide',true) return 1" % look)
        time.sleep(1.5)
        for old in (True, False):
            s.run("workspace:SetAttribute('BWLookOld',%s) return 1" % str(old).lower())
            time.sleep(1.2)
            s.snap(a[0] + ('_old' if old else '_new'))
        print(s.run("return 'torch '..tostring(game.Players.LocalPlayer:GetAttribute('EHFlashlightOn'))"))
    elif cmd == 'eye':
        s.run("workspace:SetAttribute('BWLookHide',%s) return 1" % str('hud' not in a).lower())
        time.sleep(0.6)
        s.snap(a[0])
    elif cmd == 'free':
        print(s.run("for _,k in {'BWLookAt','BWLookOld','BWLookHide'} do workspace:SetAttribute(k,nil) end task.wait(.3) game:GetService('RunService'):UnbindFromRenderStep('BWLook') return 'free'"))
    s.b.close()


if __name__ == '__main__':
    main()
