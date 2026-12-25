"""R65: the ride's skip button on touch screens: larger words on a dark plate, clear of the lift door's edge. A PC keeps its button.
  python tools/studio/r65/skip_touch.py check|apply      Edit mode, with a Studio turn for apply
check: tries the text changes on the live script and writes git's copy. apply: also writes the script and the authored label.
The look lives in StarterGui.IntroHud.Root.Skip.Touch and in the attributes TouchSize and TouchPosition of Skip (change it there)."""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from studio_bridge import Bridge
PATH = "game.StarterPlayer.StarterPlayerScripts.GameClient.Controllers.ArrivalController"
GIT = "places/game/src/StarterPlayer/StarterPlayerScripts/GameClient/Controllers/ArrivalController.luau"
EDITS = [
    (" ui.SkipAction=ui.Skip:WaitForChild('Action');ui.SkipTally=ui.Skip:WaitForChild('Tally')\n",
     " ui.SkipAction=ui.Skip:WaitForChild('Action');ui.SkipTally=ui.Skip:WaitForChild('Tally')\n"
     " ui.SkipTouch=ui.Skip:FindFirstChild('Touch') -- (Dec 25, R65) the words on a phone or tablet, on their own dark plate\n"),
    ("  if chip then chip.Text='SPACE';chip.Visible=pc end\n",
     "  if chip then chip.Text='SPACE';chip.Visible=pc end\n"
     "  self:_SkipLayout(input==Enum.PreferredInput.Touch)\n"),
    ("function Controller:_Advance()\n",
     "-- (Dec 25, R65) the skip button has two authored looks: 'Action' (keyboard, controller) and 'Touch' (larger words on a dark\n"
     "-- plate). On touch the button also takes the size and place in its attributes TouchSize and TouchPosition.\n"
     "function Controller:_SkipLayout(touch)\n"
     " local ui,skip=self._ui,self._skip\n"
     " if not ui.SkipTouch then return end\n"
     " self._skipHome=self._skipHome or {size=skip.Size,pos=skip.Position}\n"
     " ui.SkipTouch.Visible=touch;ui.SkipAction.Visible=not touch\n"
     " self._skipKey=touch and ui.SkipTouch or ui.SkipAction\n"
     " skip.Size=touch and skip:GetAttribute('TouchSize') or self._skipHome.size\n"
     " skip.Position=touch and skip:GetAttribute('TouchPosition') or self._skipHome.pos\n"
     "end\n"
     "function Controller:_Advance()\n"),
]
LABEL = """
local gui=game.StarterGui.IntroHud local skip=gui.Root.Skip local bk=game.ServerStorage.BackupR65
if not bk:FindFirstChild("IntroHud") then local c=gui:Clone() c.Enabled=false c:SetAttribute("BackupOf",gui:GetFullName()) c.Parent=bk end
skip:SetAttribute("TouchSize",UDim2.fromOffset(300,64)) skip:SetAttribute("TouchPosition",UDim2.fromScale(.5,.925))
local old=skip:FindFirstChild("Touch") if old then old:Destroy() end
local t=skip.Action:Clone() t.Name="Touch" t.Visible=false t.Text="Skip"
for _,c in t:GetChildren() do c:Destroy() end
-- the plate: the look of the SPACE key plate (141416, .2, corner 3 on 26 px), larger
local key=skip.Key
t.BackgroundColor3=key.BackgroundColor3 t.BackgroundTransparency=key.BackgroundTransparency
t.AutomaticSize=Enum.AutomaticSize.X t.Size=UDim2.fromOffset(0,%(plate)d) t.TextSize=%(text)d t.LayoutOrder=skip.Action.LayoutOrder
t.TextXAlignment=Enum.TextXAlignment.Center t.TextYAlignment=Enum.TextYAlignment.Center t.TextStrokeTransparency=1
local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,%(corner)d) c.Parent=t
local p=Instance.new("UIPadding") p.PaddingLeft=UDim.new(0,%(pad)d) p.PaddingRight=UDim.new(0,%(pad)d) p.Parent=t
t.Parent=skip
"""
LOOK = {"plate": 48, "text": 30, "corner": 6, "pad": 20}


def main():
    b = Bridge(60)
    try:
        sid = b.studio_id("Game")
        q = lambda s: "[====[\n" + s + "]====]"
        code = f"local s={PATH} local src=s.Source local n=0\n"
        code += """local function rep(o,w) if src:find(w,1,true) then n+=1 return end local i,j=src:find(o,1,true) assert(i and not src:find(o,j+1,true),"no single match: "..o:sub(1,60)) src=src:sub(1,i-1)..w..src:sub(j+1) end
"""
        for o, n in EDITS:
            code += f"rep({q(o)},{q(n)})\n"
        if sys.argv[1] == "apply":
            code += "s.Source=src\n" + LABEL % LOOK
        code += 'return #src.." chars, already in "..n'
        print(sys.argv[1], b.tool("execute_luau", {"studio_id": sid, "datamodel_type": "Edit", "code": code})[1])
    finally:
        b.close()
    t = open(GIT, encoding="utf-8", newline="").read()
    for o, n in EDITS:
        if n not in t:
            assert t.count(o) == 1, o[:60]
            t = t.replace(o, n)
    open(GIT, "w", encoding="utf-8", newline="").write(t)
    print("git copy", len(t), "chars", len(t.encode()), "bytes")


if __name__ == "__main__":
    main()
