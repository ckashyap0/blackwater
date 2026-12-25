"""R65: the ride's skip button on a phone, with Studio's device simulator.
  python tools/studio/r65/phone_skip.py OUTDIR "Samsung Galaxy A16" "iPhone 16"     in Play, before the ride
Starts the ride, then on each phone: alone, then a made-up crew (on this client only). At the end one tap on the button.
The simulator is switched off again at the end; graphics mode and orientation are printed before and after."""
import io, json, os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge
from PIL import Image
out, phones = sys.argv[1], sys.argv[2:]
os.makedirs(out, exist_ok=True)
b = Bridge(60); sid = b.studio_id("Game")
def lua(dm, code):
    t = b.tool("execute_luau", {"studio_id": sid, "datamodel_type": dm, "code": code})[1]
    try: return json.loads('"' + t + '"')
    except ValueError: return t
SVC = 'local s=game:GetService("StudioDeviceSimulatorService") '
DEV = SVC + '''for _,id in s:GetDeviceListAsync() do if s:GetDeviceInfoAsync(id).Name=="%s" then s:SetDeviceAsync(id) task.wait(.6) return s:GetDeviceAsync().." "..tostring(s:GetOrientationAsync()).." view "..tostring(workspace.CurrentCamera.ViewportSize) end end return "no such device"'''
CREW = "local c=workspace.Runtime.DescentEnvironment:FindFirstChild('Elevator') c:SetAttribute('SkipVotes',%d) c:SetAttribute('SkipCrew',%d) return 1"
GEO = '''local h=game.Players.LocalPlayer.PlayerGui.IntroHud local s,a=h.Root.Skip,h.Root.Skip.Action local v=workspace.CurrentCamera.ViewportSize local k=s:FindFirstChild("Key")
local c=workspace.Runtime.DescentEnvironment:FindFirstChild("Elevator")
return string.format("%.1f s | on %s | '%s' text %dx%d at %d,%d, fits %s, %.0f px tall letters | button %dx%d at %d,%d | screen %dx%d | key chip %s | input %s",c:GetAttribute("IntroElapsed") or -1,tostring(h.Enabled and s.Visible),a.Text,a.AbsoluteSize.X,a.AbsoluteSize.Y,a.AbsolutePosition.X,a.AbsolutePosition.Y,tostring(a.TextFits),a.TextBounds.Y,s.AbsoluteSize.X,s.AbsoluteSize.Y,s.AbsolutePosition.X,s.AbsolutePosition.Y,v.X,v.Y,tostring(k and k.Visible),game.UserInputService.PreferredInput.Name)'''
def shot(name):
    im = Image.open(io.BytesIO(b.tool("screen_capture", {"studio_id": sid, "datamodel_type": "Client", "capture_id": "R65p" + name})[2][0][1])).convert("RGB")
    im.save(os.path.join(out, name + ".jpg"), quality=92)
try:
    for i, p in enumerate(phones[:1]): print(lua("Client", DEV % p))
    print("ride", lua("Server", "return tostring(game.ServerScriptService:FindFirstChild('ElevatorDebug',true):Invoke('SkipIntro'))"))
    for _ in range(60):
        if "on true" in lua("Client", GEO) : break
        time.sleep(.3)
    time.sleep(1)
    for i, p in enumerate(phones):
        if i: print(lua("Client", DEV % p))
        for tag, v, n in (("alone", 0, 1), ("crew", 1, 4)):
            lua("Client", CREW % (v, n)); time.sleep(.6)
            print(p, tag, "|", lua("Client", GEO)); shot("%s_%s" % (p.replace(" ", ""), tag))
    lua("Client", CREW % (0, 1))
    r = b.tool("user_mouse_input", {"studio_id": sid, "datamodel_type": "Client", "actions": [{"action": "mouseButtonClick", "mouse_button": "left", "instance_path": "LocalPlayer.PlayerGui.IntroHud.Root.Skip"}]})[1][:80]
    time.sleep(1)
    print("tap", r, "|", lua("Server", "local p=game.Players:GetPlayers()[1] local c=workspace.Runtime.DescentEnvironment:FindFirstChild('Elevator') return 'vote on the server '..tostring(p:GetAttribute('EHSkippedIntro')~=nil)..', skip starts '..tostring(c and c:GetAttribute('IntroSkipAt'))"))
finally:
    print("off:", lua("Client", SVC + 'local ok,e=pcall(function() s:StopSimulationAsync() end) task.wait(.6) return tostring(ok).." "..s:GetDeviceAsync().." view "..tostring(workspace.CurrentCamera.ViewportSize)'))
    b.close()
