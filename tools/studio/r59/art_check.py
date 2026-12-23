"""Checks the lamp switches and pump tag in a playtest you started on Floor 3 (hold the turn). No pictures needed."""
import os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from studio_bridge import Bridge
b = Bridge(); sid = b.studio_id("Game")
def lu(dm, code, t=60):
    ok, txt, _ = b.tool("execute_luau", {"studio_id": sid, "datamodel_type": dm, "code": code, "timeout": t}, t + 20)
    return txt.strip()
SRV = """local f=game.ServerScriptService:FindFirstChild('ElevatorDebug',true) for _,q in string.split('%s',';') do f:Invoke('L3:'..q) end
local L=workspace.Runtime.DescentEnvironment.Level3 local s for _,d in L:GetDescendants() do if d:GetAttribute('Ref')=='%s' or d.Name=='%s' then if d:IsA('BasePart') then s=d break end end end
if not s then return 'NO PART' end local h=game.Players:GetPlayers()[1].Character.HumanoidRootPart h.Anchored=true
local dir=s.CFrame.LookVector*Vector3.new(1,0,1) h.CFrame=CFrame.lookAt(s.Position+dir.Unit*5,s.Position) task.wait(2.5)
return s.Name..' ref='..tostring(s:GetAttribute('Ref'))..' tags='..table.concat(s:GetTags(),',')..' T='..s.Transparency..' q='..tostring(s.CanQuery)..' targets='..tostring(L:GetAttribute('TaskTargets'))"""
CLI = """local o={} local function scan(r) for _,d in r:GetDescendants() do
 if d:IsA('Highlight') then table.insert(o,'HL '..d.Name..' en='..tostring(d.Enabled)..' on '..tostring(d.Adornee and d.Adornee:GetFullName() or d.Parent:GetFullName()):sub(-70)..' at '..tostring(d.Adornee and (d.Adornee:IsA('Model') and d.Adornee:GetPivot().Position or d.Adornee:IsA('BasePart') and d.Adornee.Position) or '')) end
 if d:IsA('ProximityPrompt') and d.Enabled and (d.Parent:IsA('BasePart') and (d.Parent.Position-workspace.CurrentCamera.CFrame.Position).Magnitude<14) then table.insert(o,'PROMPT '..d.ObjectText..'/'..d.ActionText..' on '..d.Parent.Name) end end end
scan(workspace) scan(game.Players.LocalPlayer.PlayerGui) return table.concat(o,'\\n')"""
for q, ref in [("Stage=Dosing;Marty=Hidden", "DosingLampSwitch"), ("", "DosingValve"), ("Stage=Filter4;Marty=Hidden", "SumpLampSwitch"), ("Stage=Bypass;Marty=Hidden", "HatchLampSwitch")]:
    print("==", q, ref); print(lu("Server", SRV % (q, ref, ref))); time.sleep(1); print(lu("Client", CLI))
b.close()
