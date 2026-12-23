"""R56: each on-screen job window as the player sees it (no camera override). python windows.py -> win2/"""
import sys, os, io, time
sys.argv = [sys.argv[0], "none"]
from play_run import *
from PIL import Image
os.makedirs("win2", exist_ok=True)
CANCEL = "local N=game.ReplicatedStorage.Game.Network local id=P:GetAttribute('EHL4Task') if id then N.Level4Task:FireServer('Cancel',id,P:GetAttribute('EHL4TaskSerial')) end return tostring(id)"
def shot(name):
    ok, t, im = b.tool("screen_capture", {"studio_id": sid, "capture_id": name, "datamodel_type": "Client"}, 90)
    if im:
        g = Image.open(io.BytesIO(im[0][1])).convert("RGB"); g.thumbnail((1280, 1280)); g.save("win2/%s.jpg" % name, quality=82)
    say(name, "saved" if im else t[:100])
S("local r=R r.Anchored=false return 1")
ONLY = os.environ.get("ONLY")
for ref, job in (("UploadTerminal", "Upload"), ("WirePanel", "Wires"), ("DialDesk", "Dials"), ("RadioSet", "Radio")):
    if ONLY and job != ONLY: continue
    act(ref, .8, "BW4Job" + job); time.sleep(1.2); say(S("return tostring(P:GetAttribute('EHL4Task'))"))
    shot("win_" + job); say("cancel", C(CANCEL)); time.sleep(1); shot("after_" + job)
b.close()
