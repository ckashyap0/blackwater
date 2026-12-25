"""Play the arrival once and record it (video + numbers). Needs the Studio turn.

  python tools/studio/r65/drive.py OUT [--skip SECONDS] [--gate] [--stills FILE] [--level N] [--keep]
--skip    press Space that many seconds after the opening lines appear (default: never)
--gate    after the first drive, run the gate drive too and record it
--stills  json list of {"id", "cam", "at", "rel"?, "when"?, "fov"?, cameras (rel = car frame, default yes),
          "torch"?}: taken on foot at the barrier ("stop") and again
          when the car is parked ("parked"), see cams.py
--level   graphics level for this run (Studio keeps it afterwards: final.py puts Automatic back)
--keep    leave Play running
"""
import json
import os
import shutil
import sys
import time

sys.path.insert(0, "tools/studio")
import cams  # noqa: E402  (same folder)
import studio_bridge as sb

a = sys.argv[1:]
out = a[0]
os.makedirs(out, exist_ok=True)
T0 = time.time()


def val(f):
    return a[a.index(f) + 1] if f in a else None


b = sb.Bridge(120)
sid = b.studio_id("Game")


def tool(name, **k):
    k["studio_id"] = sid
    return b.tool(name, k)


def lu(code, dm="Client", t=50):
    return str(tool("execute_luau", code=code, datamodel_type=dm, timeout=t)[1])


def note(s):
    print("%6.1f %s" % (time.time() - T0, s), flush=True)


def video(on, name):
    ok, t, _ = tool("video_capture", is_start=on, datamodel_type="Client")
    note("video %s %s %s" % (name, on, t[:700]))
    if not on:
        open(os.path.join(out, name + "_video.json"), "w").write(t)
        try:
            src = os.path.dirname(json.loads(t[t.find("{"):])["artifacts"]["manifest"])
            shutil.copytree(src, os.path.join(out, name + "_video"), dirs_exist_ok=True)
        except (ValueError, KeyError, OSError) as e:
            note("video not copied: %s" % e)


WAIT = "local pg=game.Players.LocalPlayer.PlayerGui for i=1,%d do %s task.wait(.05) end return 'timeout'"


def wait_for(test, n=800, tries=3):
    r = "timeout"
    for _ in range(tries):
        r = lu(WAIT % (n, test))
        if "timeout" not in r:
            break
    note(r[:200])
    return r


def stills(tag):
    if val("--stills"):
        cams.take(tool, val("--stills"), tag, out, note)


note(str(tool("start_stop_play", is_start=True)[1])[:120])
if val("--level"):
    for _ in range(60):
        r = lu("settings().Rendering.QualityLevel=Enum.QualityLevel.Level%02d return 'level '..tostring(settings().Rendering.QualityLevel)" % int(val("--level")))
        if "level Enum" in r:
            break
        time.sleep(0.5)
    note(r[:120])
rec = open("tools/studio/r65/rec_client.luau", encoding="utf-8").read()
for _ in range(60):
    r = lu(rec)
    if "recording" in r:
        break
    time.sleep(0.5)
note(r[:200])
wait_for("local g=pg:FindFirstChild('ArrivalDrive') if g then return 'arrival gui' end")
if val("--skip") is not None:          # the words: from the first letter to two seconds after the press
    lu("""local g=Instance.new('ScreenGui') g.Name='R65Clock' g.IgnoreGuiInset=true g.DisplayOrder=9999 local l=Instance.new('TextLabel') l.Name='T'
l.Size=UDim2.fromOffset(620,26) l.Position=UDim2.fromOffset(6,120) l.BackgroundTransparency=1 l.TextColor3=Color3.new(1,1,0) l.TextSize=20 l.Font=Enum.Font.Code
l.TextXAlignment=Enum.TextXAlignment.Left l.Parent=g g.Parent=game.Players.LocalPlayer.PlayerGui return 'clock'""")
    video(True, "skip")
    time.sleep(float(val("--skip")))
    r = tool("user_keyboard_input", datamodel_type="Client", actions=[{"action": "keyPress", "key_code": "Space"}])[1]
    note("skip pressed " + str(r)[:160])
    time.sleep(2)
    video(False, "skip")
    lu("local c=game.Players.LocalPlayer.PlayerGui:FindFirstChild('R65Clock') if c then c:Destroy() end return 'clock gone'")
elif "--words" in sys.argv:             # nobody presses: film the words until the button's screen is gone
    lu("""local g=Instance.new('ScreenGui') g.Name='R65Clock' g.IgnoreGuiInset=true g.DisplayOrder=9999 local l=Instance.new('TextLabel') l.Name='T'
l.Size=UDim2.fromOffset(620,26) l.Position=UDim2.fromOffset(6,120) l.BackgroundTransparency=1 l.TextColor3=Color3.new(1,1,0) l.TextSize=20 l.Font=Enum.Font.Code
l.TextXAlignment=Enum.TextXAlignment.Left l.Parent=g g.Parent=game.Players.LocalPlayer.PlayerGui return 'clock'""")
    video(True, "skip")
    wait_for("if not pg:FindFirstChild('ArrivalSkip') then return 'words over' end")
    time.sleep(0.5)
    video(False, "skip")
    lu("local c=game.Players.LocalPlayer.PlayerGui:FindFirstChild('R65Clock') if c then c:Destroy() end return 'clock gone'")
# a recording stops by itself after 30 s, so the drive gets its own, from the first light on the picture
wait_for("local g=pg:FindFirstChild('ArrivalDrive') if not g or g.Black.BackgroundTransparency>.01 then return 'picture up' end")
video(True, "drive")
wait_for("if not pg:FindFirstChild('ArrivalDrive') then return 'drive over' end")
time.sleep(0.5)
video(False, "drive")
stills("stop")
if "--gate" in a:
    video(True, "gate")
    note(lu("return tostring(game.ServerScriptService:FindFirstChild('ElevatorDebug',true):Invoke('GateDrive'))", "Server"))
    time.sleep(4)
    wait_for("if not pg:FindFirstChild('ArrivalGate') and not game.Players.LocalPlayer:GetAttribute('EHInCar') then return 'gate over' end")
    time.sleep(2)
    video(False, "gate")
    time.sleep(2)
    stills("parked")
for n in ("events", "ui", "car", "frames"):
    s, i, size = "", 0, 1
    while i * 60000 < size:
        r = lu("local v=game.ReplicatedStorage.R65Rec.%s.Value return '['..#v..']'..v:sub(%d,%d)" % (n, i * 60000 + 1, i * 60000 + 60000))
        k = r.find("]")
        size = int(r[r.find("[") + 1:k])
        s += r[k + 1:]
        i += 1
    open(os.path.join(out, n + ".txt"), "w", encoding="utf-8").write(s)
open(os.path.join(out, "console.txt"), "w", encoding="utf-8").write(str(tool("get_console_output")[1]))
if "--keep" not in a:
    note(str(tool("start_stop_play", is_start=False)[1])[:120])
b.close()
