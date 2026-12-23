"""R56: the restart and the final chase with REAL keys (Shift+W held through the input tool), the way a player runs it.
python chase_keys.py [reaction_seconds] [nosprint]. Needs all five jobs done. Saves play_chase_keys.txt."""
import sys, time
sys.argv = [sys.argv[0], "none"] + sys.argv[1:]
from play_run import *
wait = float(sys.argv[2]) if len(sys.argv) > 2 else 1.0; sprint = "nosprint" not in sys.argv
def key(*acts): return b.tool("user_keyboard_input", {"studio_id": sid, "datamodel_type": "Client", "actions": list(acts)})[1][:80]
say(S(STATE)); act("RebootButton", 1.6, "BW4Reboot"); say(S(STATE))
say(S("""local v=game.ServerStorage:FindFirstChild('R56Chase') or Instance.new('StringValue') v.Name='R56Chase' v.Value='' v.Parent=game.ServerStorage
task.spawn(function() local t0 while true do task.wait(.1) local st=L:GetAttribute('MartyState') if L:GetAttribute('Stage')=='Lift' and L:GetAttribute('TaskText')=='...' then t0=t0 or os.clock()
 local mp=L:GetAttribute('MartyPos') local r=P.Character and P.Character:FindFirstChild('HumanoidRootPart')
 v.Value=v.Value..string.format('%.1f me %s v%.1f marty %s %s gap %s life %s\\n',os.clock()-t0,r and string.format('%.0f,%.0f',r.Position.X,r.Position.Z) or '-',r and Vector3.new(r.AssemblyLinearVelocity.X,0,r.AssemblyLinearVelocity.Z).Magnitude or 0,mp and string.format('%.0f,%.0f',mp.X,mp.Z) or '-',tostring(st),(mp and r) and string.format('%.1f',(mp-r.Position).Magnitude) or '-',tostring(P:GetAttribute('EHLifeState')))
 if os.clock()-t0>30 then break end end end end) return 'server log on'"""))
S("P.Character:PivotTo(CFrame.new(8,23.7,-172)) return 1")
say(C("""P:SetAttribute('R56Go',nil) local RS=game:GetService('RunService') local wps,i
RS:BindToRenderStep('R56Steer',Enum.RenderPriority.Camera.Value-1,function()
 if not P:GetAttribute('R56Go') then return end
 local r=P.Character and P.Character:FindFirstChild('HumanoidRootPart') if not r then return end
 if not wps then local path=game:GetService('PathfindingService'):CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=false}) path:ComputeAsync(r.Position,Vector3.new(0,r.Position.Y-2,-4)) P:SetAttribute('R56Path',path.Status.Name) wps=path:GetWaypoints() i=2 end
 local w=wps[i] while w and Vector3.new(w.Position.X-r.Position.X,0,w.Position.Z-r.Position.Z).Magnitude<3 do i+=1 w=wps[i] end
 if not w then P:SetAttribute('R56Go',nil) P:SetAttribute('R56Arrived',true) return end
 local c=workspace.CurrentCamera local e=c.CFrame.Position c.CFrame=CFrame.lookAt(e,Vector3.new(w.Position.X,e.Y,w.Position.Z)) end) return 'steer ready'"""))
for _ in range(80):
    s = S(STATE)
    if "text=..." in s: break
    time.sleep(.25)
say("chase is on", s); time.sleep(wait)
C("P:SetAttribute('R56Go',true) return 1")
if sprint: key({"action": "keyDown", "key_code": "LeftShift"})
key({"action": "keyDown", "key_code": "W"}); t = time.time()
while time.time() - t < 24:
    s = C("return tostring(P:GetAttribute('R56Arrived'))..' '..tostring(P:GetAttribute('EHLifeState'))..' '..tostring(P:GetAttribute('R56Path'))..' stam '..tostring(P:GetAttribute('EHStamina'))")
    if "true" in s.split(" ")[0] or "Dead" in s: break
    time.sleep(.3)
key({"action": "keyUp", "key_code": "W"}); key({"action": "keyUp", "key_code": "LeftShift"})
say("ended", s, "%.1f s of keys" % (time.time() - t)); C("game:GetService('RunService'):UnbindFromRenderStep('R56Steer') return 1"); time.sleep(1)
say("\n" + S("return game.ServerStorage.R56Chase.Value")); say(S(STATE))
