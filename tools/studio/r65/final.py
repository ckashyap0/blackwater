"""R65 drive, the last block of the Studio turn in one go (turn held, Studio in Edit):

  python tools/studio/r65/final.py install       touch label + ArrivalDrive (Studio must hold the text of v2009), then save
  python tools/studio/r65/final.py play OUT      whole drive, gate drive and the walk to the lift from the saved place at level 21, then level 10
  python tools/studio/r65/final.py phone OUT "Samsung Galaxy A16" "iPhone 16"    first skip button on a phone (device simulator)
  python tools/studio/r65/final.py state         read only: version of the script, graphics mode, simulator, leftovers
"""
import os
import subprocess
import sys
import time

sys.path.insert(0, "tools/studio")
import studio_bridge as sb

HERE = "tools/studio/r65/"
BEFORE = "8cdafec"  # ArrivalDrive as saved in v2009
SVC = 'local s=game:GetService("StudioDeviceSimulatorService") '
STATE = """local o={} local m=game.ReplicatedStorage.Game.Shared.Utilities.ArrivalDrive local h=5381 for i=1,#m.Source do h=(h*33+m.Source:byte(i))%4294967296 end
o[1]='ArrivalDrive '..#m.Source..' '..h
o[2]='saved level '..tostring(UserSettings():GetService('UserGameSettings').SavedQualityLevel)..', Studio level '..tostring(settings().Rendering.QualityLevel)
local ok,d=pcall(function() return game:GetService('StudioDeviceSimulatorService'):GetDeviceAsync() end) o[3]='device '..tostring(d)
o[4]='touch label '..tostring(game.StarterGui.ArrivalText.SkipPrompt.Button:FindFirstChild('Touch')~=nil)
for _,n in {'R65Torch','R65_CarFront','R65BeamTest'}do if workspace:FindFirstChild(n) then table.insert(o,'LEFT '..n) end end
return table.concat(o,' | ')"""
PROMPT = """local pg=game.Players.LocalPlayer.PlayerGui for i=1,900 do local g=pg:FindFirstChild('ArrivalSkip') local t=g and g:FindFirstChild('Touch',true)
 if t and t.Visible and t.TextTransparency<.3 then local b=t.Parent local v=workspace.CurrentCamera.ViewportSize
 return string.format('plate %dx%d at %d,%d | text %.0f px, fits %s | button %dx%d | screen %dx%d | input %s',t.AbsoluteSize.X,t.AbsoluteSize.Y,t.AbsolutePosition.X,t.AbsolutePosition.Y,t.TextBounds.Y,tostring(t.TextFits),b.AbsoluteSize.X,b.AbsoluteSize.Y,v.X,v.Y,tostring(game.UserInputService.PreferredInput)) end
 task.wait(.05) end local g=pg:FindFirstChild('ArrivalSkip') return 'no touch button, screen there: '..tostring(g~=nil)..' input '..tostring(game.UserInputService.PreferredInput)"""


class Studio:
    def __init__(self):
        self.b = sb.Bridge(180)
        self.sid = self.b.studio_id("Game")

    def tool(self, name, **k):
        return self.b.tool(name, dict(k, studio_id=self.sid))

    def lu(self, code, dm="Edit"):
        return str(self.tool("execute_luau", code=code, datamodel_type=dm, timeout=50)[1])


def drive(*a):
    print("== drive.py", *a, flush=True)
    subprocess.run([sys.executable, HERE + "drive.py", *a], check=True)


def main():
    what = sys.argv[1]
    if what == "install":
        s = Studio()
        print(s.lu(open(HERE + "skip_first_touch.luau", encoding="utf-8").read()))
        s.b.close()
        subprocess.run([sys.executable, HERE + "apply_drive.py", "script", BEFORE], check=True)
        s = Studio()
        print(s.lu(STATE))
        print(s.tool("save_place")[1][:300])
        s.b.close()
    elif what == "play":
        out = sys.argv[2]
        try:
            for lv in ("21", "10"):
                d = os.path.join(out, "level" + lv)
                drive(d, "--gate", "--stills", HERE + "stills_final.json", "--level", lv, "--keep")
                subprocess.run([sys.executable, HERE + "walk_lamps.py", "walk", d + "_walk"], check=False)
                if lv != "10":
                    subprocess.run([sys.executable, HERE + "walk_lamps.py", "spot", d + "_spot"], check=False)
                    s = Studio()
                    print(str(s.tool("start_stop_play", is_start=False)[1])[:80])
                    s.b.close()
                    time.sleep(4)
        finally:
            # the saved graphics mode only comes back through the Esc menu, while Play still runs (arrival's tool)
            subprocess.run([sys.executable, HERE + "graphics_auto.py"], check=False)
            s = Studio()
            print(str(s.tool("start_stop_play", is_start=False)[1])[:80])
            time.sleep(3)
            print(s.lu(STATE))
            s.b.close()
            subprocess.run([sys.executable, HERE + "graphics_auto.py", "read"], check=False)
    elif what == "phone":
        out, phones = sys.argv[2], sys.argv[3:]
        os.makedirs(out, exist_ok=True)
        s = Studio()
        try:
            for p in phones:
                print(p, s.lu(SVC + 'for _,id in s:GetDeviceListAsync() do if s:GetDeviceInfoAsync(id).Name=="%s" then s:SetDeviceAsync(id) task.wait(.6) return s:GetDeviceAsync() end end return "not in the list"' % p))
                print(str(s.tool("start_stop_play", is_start=True)[1])[:80])
                r = "timeout"
                for _ in range(3):
                    r = s.lu(PROMPT, "Client")
                    if "plate" in r or "no touch" in r:
                        break
                print(r)
                im = s.tool("screen_capture", datamodel_type="Client", capture_id="R65first")[2]
                if im:
                    open(os.path.join(out, "first_skip_" + p.replace(" ", "") + ".jpg"), "wb").write(im[0][1])
                print(str(s.tool("start_stop_play", is_start=False)[1])[:80])
                time.sleep(3)
        finally:
            print("simulator off:", s.lu(SVC + "local ok,e=pcall(function() s:StopSimulationAsync() end) task.wait(.6) return tostring(ok)..' '..tostring(e)..' '..s:GetDeviceAsync()"))
            print(s.lu(STATE))
            s.b.close()
    else:
        s = Studio()
        print(s.lu(STATE))
        s.b.close()


main()
