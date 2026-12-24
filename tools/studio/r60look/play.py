"""Steps for a real playtest of Floor 3 with pictures (R60): stand somewhere, look at a Ref, press the real key.
from play import Play; p = Play(); p.at('BedStand1', (3.5, 0, 0)); p.pic('name'); p.press(2.2)"""
import time
from shot import SETUP, Studio

REF = ("local pl=game.Players.LocalPlayer local L=workspace.Runtime.DescentEnvironment.Level3 local ref={} "
       "for _,d in L:GetDescendants() do local r=d:GetAttribute('Ref') if r then ref[r]=d end end ")
STATE = ("local h=pl.Character.HumanoidRootPart.Position return string.format('%s | %s | %s %s | at %.1f,%.1f,%.1f',tostring(L:GetAttribute('Stage')),"
         "tostring(L:GetAttribute('TaskText')),tostring(pl:GetAttribute('EHInteractionState')),tostring(pl:GetAttribute('EHInteractionReason')),h.X,h.Y,h.Z)")


class Play(Studio):
    def __init__(self):
        super().__init__()
        self.run(SETUP)
        self.run("workspace:SetAttribute('BWLookHide',nil) return 1")

    def at(self, ref, off, aim=(0, 0, 0), wait=1.0):
        """Stand `off` studs from a Ref (world axes) and look at it plus `aim`, from the player's own eye."""
        r = self.run(REF + "local t=ref['%s'] local q=(t:IsA('Model') and t:GetPivot() or t.CFrame).Position "
                     "local root=pl.Character.HumanoidRootPart root.AssemblyLinearVelocity=Vector3.zero "
                     "local p=q+Vector3.new(%f,%f,%f) root.CFrame=CFrame.lookAt(p,Vector3.new(q.X,p.Y,q.Z)) task.wait(.6) "
                     "local h=pl.Character.Head.Position+Vector3.new(0,.35,0) local a=q+Vector3.new(%f,%f,%f) "
                     "workspace:SetAttribute('BWLookAt',table.concat({h.X,h.Y,h.Z,a.X,a.Y,a.Z},',')) return 'ok'" % ((ref,) + off + aim))
        if r != 'ok':
            print('AT', ref, r[:300])
        time.sleep(wait)

    def pic(self, name):
        self.snap(name)

    def key(self, *acts):
        return self.b.tool('user_keyboard_input', {'studio_id': self.id, 'datamodel_type': 'Client', 'actions': list(acts)})[1]

    def press(self, hold=2.5, mid=None):
        self.key({'action': 'keyDown', 'key_code': 'E'})
        if mid:
            time.sleep(.45)
            self.snap(mid)
        time.sleep(hold)
        self.key({'action': 'keyUp', 'key_code': 'E'})
        time.sleep(.3)
        s = self.state()
        print('  ', s)
        return s

    def state(self):
        return self.run(REF + STATE)

    def stage(self, name):
        print(self.run("return tostring(game.ServerScriptService:FindFirstChild('ElevatorDebug',true):Invoke('L3:Stage=%s'))" % name, 'Server'))
        time.sleep(3)
