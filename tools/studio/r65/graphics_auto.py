"""Studio's graphics mode back to Automatic after pictures at fixed levels. Run it in Play, LAST, then stop Play and read it back in Edit.
  python tools/studio/r65/graphics_auto.py            in Play: opens the Esc menu, Settings, Graphics Mode, clicks to Automatic
  python tools/studio/r65/graphics_auto.py read       in Edit: prints the values, all must say Automatic
Setting settings().Rendering.QualityLevel in Play also changes the saved mode (UserGameSettings.SavedQualityLevel), and a script cannot
write that one back, only the menu can. The Settings tab is clicked at 410,39: that fits a 1106 x 764 view, look it up again for another size."""
import os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge
b = Bridge(60); sid = b.studio_id("Game")
READ = 'local r=settings().Rendering return "quality "..r.QualityLevel.Name.." | edit "..r.EditQualityLevel.Name.." | saved "..UserSettings():GetService("UserGameSettings").SavedQualityLevel.Name'
ROW = '''for _,f in game:GetService("CoreGui"):GetDescendants() do if f.Name=="Graphics ModeFrame" then local l,a for _,d in f:GetDescendants() do if d.Name=="LeftButton" and d:IsA("ImageButton") then l=d elseif d:IsA("TextLabel") and d.Text=="Automatic" then a=d end end
local p=l.AbsolutePosition+l.AbsoluteSize/2 return math.floor(p.X)..","..math.floor(p.Y)..","..tostring(a.Visible) end end return "none"'''
def lua(dm, c): return b.tool("execute_luau", {"studio_id": sid, "datamodel_type": dm, "code": c})[1]
def mouse(*a): b.tool("user_mouse_input", {"studio_id": sid, "datamodel_type": "Client", "actions": list(a)}); time.sleep(1)
def click(x, y): mouse({"action": "moveTo", "x": x, "y": y}, {"action": "mouseButtonClick", "mouse_button": "left"})
try:
    if sys.argv[1:] == ["read"]:
        print(lua("Edit", READ))
    else:
        lua("Client", "settings().Rendering.QualityLevel=Enum.QualityLevel.Automatic return 1")
        b.tool("user_keyboard_input", {"studio_id": sid, "datamodel_type": "Client", "actions": [{"action": "keyPress", "key_code": "Escape"}]}); time.sleep(1.5)
        click(410, 39)
        for _ in range(12):
            r = lua("Client", ROW)
            if r == "none" or (r.endswith("true") and "saved Automatic" in lua("Client", READ)): break   # the menu can say Automatic while the saved mode is still a level
            x, y = map(int, r.split(",")[:2])
            if 120 < y < 640: click(x, y)
            else: mouse({"action": "moveTo", "x": 550, "y": 450}, *([{"action": "scrollDown" if y > 400 else "scrollUp"}] * 3))
        print("row", r, "|", lua("Client", READ))
finally:
    b.close()
