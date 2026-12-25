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
GEO = '''local h=game.Players.LocalPlayer.PlayerGui.IntroHud local s=h.Root.Skip local v=workspace.CurrentCamera.ViewportSize local k=s:FindFirstChild("Key")
local a=s:FindFirstChild("Touch") if not (a and a.Visible) then a=s.Action end
local inset=game.GuiService:GetGuiInset().Y local c=workspace.Runtime.DescentEnvironment:FindFirstChild("Elevator")
local function box(g) local p,z=g.AbsolutePosition,g.AbsoluteSize return p.X,p.Y+inset,p.X+z.X,p.Y+z.Y+inset end
local function hit(g) local x0,y0,x1,y1=box(s) local a0,b0,a1,b1=box(g) return x0<a1 and a0<x1 and y0<b1 and b0<y1 end
local near={} local T=game.Players.LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
if T then for _,g in T:GetDescendants() do if g:IsA("GuiObject") and g.Visible and (g:IsA("ImageButton") or g:IsA("ImageLabel")) and g.AbsoluteSize.X>5 then near[#near+1]=string.format("%s %d,%d..%d,%d",g.Name,box(g)) if hit(g) then near[#near]..=" OVER THE BUTTON" end end end end
local edge="?" if c then local low for _,d in c:GetDescendants() do if d:IsA("BasePart") and d.Name:find("^Door") and d.Transparency<1 then local q=(d.CFrame*CFrame.new(0,0,0)).Position-Vector3.new(0,d.Size.Y/2,0) local w,on=workspace.CurrentCamera:WorldToViewportPoint(q) if on and w.Z>0 and (not low or w.Y>low) then low=w.Y end end end if low then edge=math.floor(low) end end
local x0,y0,x1,y1=box(s) local a0,b0,a1,b1=box(a)
return string.format("%.1f s | shown %s | %s '%s' text %d px, fits %s | plate %d,%d..%d,%d (%dx%d) see-through %.2f | touch area %d,%d..%d,%d (%dx%d) | screen %dx%d | door edge y %s | key chip %s | input %s | %s",c and c:GetAttribute("IntroElapsed") or -1,tostring(h.Enabled and s.Visible),a.Name,a.Text,a.TextBounds.Y,tostring(a.TextFits),a0,b0,a1,b1,a1-a0,b1-b0,a.BackgroundTransparency,x0,y0,x1,y1,x1-x0,y1-y0,v.X,v.Y,tostring(edge),tostring(k and k.Visible),game.UserInputService.PreferredInput.Name,table.concat(near," ; "))'''
def shot(name):
    im = Image.open(io.BytesIO(b.tool("screen_capture", {"studio_id": sid, "datamodel_type": "Client", "capture_id": "R65p" + name})[2][0][1])).convert("RGB")
    im.save(os.path.join(out, name + ".jpg"), quality=92)
try:
    for i, p in enumerate(phones[:1]): print(lua("Client", DEV % p))
    print("ride", lua("Server", "return tostring(game.ServerScriptService:FindFirstChild('ElevatorDebug',true):Invoke('SkipIntro'))"))
    for _ in range(60):
        if "shown true" in lua("Client", GEO): break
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
