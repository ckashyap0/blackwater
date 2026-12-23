"""R59 pictures from a player's height, in a playtest you started (hold the Studio turn). python tools/studio/r59/walk.py <set> [suffix]
Each shot: stage command(s), stand the test player there facing the target, capture the Client view."""
import io, os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from studio_bridge import Bridge
from PIL import Image
G = """local p=game.Players:GetPlayers()[1] local c=p.Character local h=c.HumanoidRootPart local f=game.ServerScriptService:FindFirstChild('ElevatorDebug',true)
for _,q in string.split(%r,';') do if q~='' then f:Invoke('L3:'..q) end end
h.Anchored=true h.AssemblyLinearVelocity=Vector3.zero h.CFrame=CFrame.lookAt(Vector3.new(%f,%f,%f),Vector3.new(%f,%f,%f)) return p:GetAttribute('EHLifeState')"""
CAM = """local v=Vector3.new local RS=game:GetService('RunService') pcall(function() RS:UnbindFromRenderStep('R59Cam') end)
local cf=CFrame.lookAt(v(%f,%f,%f),v(%f,%f,%f)) RS:BindToRenderStep('R59Cam',5000,function() local c=workspace.CurrentCamera c.CFrame=cf c.Focus=cf end) task.wait(%f) return 'cam'"""
U, D = 24.0, 12.0
SETS = {
 "signs": [
  ("01_corridor", "Stage=Dosing;Marty=Hidden", (0, U, -44), (0, 28, -76)),
  ("02_dosing_door", "", (-25, U, -53), (-43, 28, -53)),
  ("03_lab_door", "", (25, U, -53), (43, 28, -53)),
  ("04_pump_outline", "", (-84, U, -54), (-91, 22, -66)),
  ("05_hall", "Stage=Beds;Marty=Hidden", (0, D, -92), (0, 16, -160)),
  ("06_filters_left", "", (-36, D, -120), (-62, 15, -160)),
  ("07_filters_right", "", (36, D, -120), (63, 15, -160)),
  ("08_board", "", (-25, D, -100), (-25, 15, -80)),
  ("09_hatch", "", (-6, D, -108), (-10, 16, -124)),
  ("10_mezzanine", "", (6, D, -205), (12, 18, -240)),
  ("11_motor", "", (-90, D, -112), (-98, 15, -92)),
  ("12_store_tap", "Stage=Samples;Marty=Hidden", (-128, D, -160), (-150, 15, -165)),
 ],
 "missed": [
  ("01_corridor", "Stage=Dosing;Marty=Hidden", (0, U, -44), (0, 28, -76)),
  ("03_lab_door", "", (25, U, -53), (43, 28, -53)),
  ("12_store_tap", "", (-128, D, -150), (-150, 14, -146)),
  ("13_next_filter", "Stage=Beds;Marty=Hidden", (-50, D, -128), (-68, 12, -110)),
 ],
 "late": [
  ("20_power", "Stage=Power;Marty=Hidden", (-70, D, -110), (-98, 14, -84)),
  ("21_ladder", "Stage=Bypass;Marty=Hidden;Open", (0, -3, -142), (0, 0, -126)),
 ],
 "booth": [
  ("30_booth_far", "", (6, -3, -146), (8.5, -1.5, -131)),
  ("31_booth_near", "", (8.5, -3.9, -137.5), (8.5, -1.6, -131)),
  ("32_booth_down", "", (8.5, -3.4, -135.4), (8.5, -6.5, -131)),
  ("33_booth_jump", "", (8.5, -2.2, -135.2), (8.5, -6.5, -131)),
 ],
}
b = Bridge(timeout=90); sid = b.studio_id("Game"); suf = sys.argv[2] if len(sys.argv) > 2 else ""
for name, cmd, pos, at in SETS[sys.argv[1]]:
    code = (G % (cmd, *pos, *at)).replace("\\'", "'")
    ok, t, _ = b.tool("execute_luau", {"code": code, "datamodel_type": "Server", "studio_id": sid})
    e = (pos[0], pos[1] + 1.9, pos[2])
    b.tool("execute_luau", {"code": CAM % (*e, *at, 3.2 if cmd else 1.6), "datamodel_type": "Client", "studio_id": sid})
    if sys.argv[1] == "booth":
        b.tool("execute_luau", {"code": "local L=workspace.Runtime.DescentEnvironment.Level3 local t=workspace:GetServerTimeNow()+.4 L:SetAttribute('GreyFaceAt',nil) L:SetAttribute('BoothMartyAt',nil) task.wait(.2) L:SetAttribute('BoothMartyAt',t) L:SetAttribute('GreyFaceAt',t) task.wait(1.6)", "datamodel_type": "Server", "studio_id": sid})
    ok, t2, im = b.tool("screen_capture", {"studio_id": sid, "capture_id": name, "datamodel_type": "Client"}, 90)
    if im:
        g = Image.open(io.BytesIO(im[0][1])).convert("RGB"); g.save(f"tasks/R59_shots/{name}{suf}.jpg", quality=82)
    print(name, t.strip()[:60], "saved" if im else "NO IMAGE " + t2[:100], flush=True)
b.tool("execute_luau", {"code": "game:GetService('RunService'):UnbindFromRenderStep('R59Cam')", "datamodel_type": "Client", "studio_id": sid})
b.close()
