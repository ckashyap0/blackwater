"""R65: one lift ride in Play with the logger on.
  ride.py start                 start Play, get past the opening, logger on
  ride.py alone|crew OUT.txt    start the ride, press or play a made-up crew, save the button's log
  ride.py stop"""
import json, os, sys, time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge

here = os.path.dirname(os.path.abspath(__file__))
mode = sys.argv[1]
b = Bridge(100)
sid = b.studio_id("Game")


def lua(dm, code):
    r = b.tool("execute_luau", {"studio_id": sid, "datamodel_type": dm, "code": code})
    t = r[1] if isinstance(r, tuple) else r
    try:
        return json.loads('"' + t + '"')
    except ValueError:
        return t


def f(name):
    return open(os.path.join(here, name), encoding="utf-8").read()


def space():
    act = [{"action": "keyPress", "key_code": "Space"}]
    return b.tool("user_keyboard_input", {"studio_id": sid, "datamodel_type": "Client", "actions": act})[1][:60]


EL = "local c=workspace.Runtime.DescentEnvironment:FindFirstChild('Elevator') return tostring(c and c:GetAttribute('IntroStarted') and c:GetAttribute('IntroElapsed'))"


def until(t, limit=45):
    end, v = time.time() + limit, ""
    while time.time() < end:
        v = lua("Client", EL)
        try:
            if float(v) >= t:
                return v
        except ValueError:
            pass
        time.sleep(.15)
    return "timeout " + str(v)


try:
    if mode == "start":
        print(b.tool("start_stop_play", {"studio_id": sid, "is_start": True})[1])
        for _ in range(40):
            r = lua("Server", f("wake.luau"))
            if "boot" in r:
                break
            time.sleep(1)
        print(r)
        print(lua("Client", f("logger.luau")))
    elif mode == "stop":
        print(b.tool("start_stop_play", {"studio_id": sid, "is_start": False})[1])
    else:
        if mode == "crew":
            print(lua("Client", f("skip_crew.luau")))
        print("ride", lua("Server", "return tostring(game.ServerScriptService:FindFirstChild('ElevatorDebug',true):Invoke('SkipIntro'))"))
        if mode == "alone":
            print("at", until(12), "press", space(), "again", space())
        else:
            print("at", until(24.5), "late press", space())
        print("end", until(27))
        log = lua("Client", "return workspace.R65Skip.Value")
        open(sys.argv[2], "w", encoding="utf-8").write(log)
        print(log[-6000:])
finally:
    b.close()
