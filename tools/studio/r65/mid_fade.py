"""R65: real pictures of the ride's skip button while it fades (the script's numbers alone do not prove what is drawn).
  python tools/studio/r65/mid_fade.py OUTDIR      in Play, before the ride; starts the ride, presses Space at 12 s"""
import io, json, os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge
from PIL import Image, ImageDraw
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
b = Bridge(60); sid = b.studio_id("Game")
def lua(dm, code):
    t = b.tool("execute_luau", {"studio_id": sid, "datamodel_type": dm, "code": code})[1]
    try: return json.loads('"' + t + '"')
    except ValueError: return t
NOW = """local h=game.Players.LocalPlayer.PlayerGui:FindFirstChild('IntroHud') if not h then return 'none' end local s=h.Root.Skip local a=s.Action local c=workspace.Runtime.DescentEnvironment:FindFirstChild('Elevator')
return string.format('%.1f s  shown %s  text %s  see-through %.2f  %s',c and c:GetAttribute('IntroElapsed') or -1,tostring(h.Enabled and s.Visible),a.Text,a.TextTransparency,h.ZIndexBehavior.Name)"""
print(lua("Client", "local h=game.Players.LocalPlayer.PlayerGui:FindFirstChild('IntroHud') local n=0 if h then for _,d in h:GetDescendants() do if d:IsA('CanvasGroup') then n+=1 end end end return 'CanvasGroups in IntroHud: '..n"))
print("ride", lua("Server", "return tostring(game.ServerScriptService:FindFirstChild('ElevatorDebug',true):Invoke('SkipIntro'))"))
t0, rows, pressed = time.time(), [], False
while time.time() - t0 < 32:
    a = lua("Client", NOW)
    try: el = float(a.split(" s")[0])
    except ValueError: el = -1
    if "shown true" in a or rows and len(rows) < 60:
        im = Image.open(io.BytesIO(b.tool("screen_capture", {"studio_id": sid, "datamodel_type": "Client", "capture_id": "R65m%d" % len(rows)})[2][0][1])).convert("RGB")
        w, h = im.size
        rows.append((a, im.crop((int(w * .3), int(h * .8), int(w * .95), h))))
    if el >= 12 and not pressed:
        pressed = True
        print("press", b.tool("user_keyboard_input", {"studio_id": sid, "datamodel_type": "Client", "actions": [{"action": "keyPress", "key_code": "Space"}]})[1][:50])
    if pressed and rows and "shown true" not in a and len(rows) > 4: break
b.close()
seen = []
for a, im in rows:
    print(a)
    if not seen or a.split("text")[1] != seen[-1][0].split("text")[1]: seen.append((a, im))
if seen:
    seen = seen[:16]; W, H = 520, 170; S = Image.new("RGB", (W * 2, H * ((len(seen) + 1) // 2)))
    for i, (a, im) in enumerate(seen):
        s = im.resize((W, H)); ImageDraw.Draw(s).text((4, 4), a, fill=(255, 255, 0)); S.paste(s, ((i % 2) * W, (i // 2) * H))
    S.save(os.path.join(out, "mid_fade.jpg"), quality=90)
