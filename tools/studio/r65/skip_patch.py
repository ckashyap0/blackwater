"""R65: the lift ride's skip button. Exact-text edits on the LIVE scripts (each must match once), after a backup.
  python tools/studio/r65/skip_patch.py check|apply LIVE_DIR
LIVE_DIR holds ArrivalController.luau and ElevatorService.luau as pulled from Studio."""
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from studio_bridge import Bridge

A = "game.StarterPlayer.StarterPlayerScripts.GameClient.Controllers.ArrivalController"
E = "game.ServerScriptService.GameServer.Services.ElevatorService"


def cut(src, start, end):  # the live text from start up to (not including) end
    i = src.index(start)
    return src[i:src.index(end, i)]


PRESS = """ if not self._sequenceId or self._skipped or self._uiLocked or self._player:GetAttribute('EHContext')~='Intro' then return end
 -- (Dec 24, R65) one press is one vote. The server decides (everyone connected voted = skip now) and its record,
 -- EHSkippedIntro, is what counts as voted; _pressedAt only covers the moment until that record arrives.
 if self._pressedAt or self._player:GetAttribute('EHSkippedIntro')==self._sequenceId then return end
 self._pressedAt=os.clock();self._pressTries=0
 self:_SendVote()
end
function Controller:_SendVote()
 self._sentAt=os.clock();self._pressTries+=1
 self._state:SendAction('SkipIntro',{characterEpoch=self._player:GetAttribute('EHCharacterEpoch'),runId=self._sequenceId})
end
"""
RESEND = """ -- (a vote the server has not recorded yet is sent again once a second, three times at most; then you can press again)
 local voted=self._player:GetAttribute('EHSkippedIntro')==self._sequenceId
 if voted then self._pressedAt=nil
 elseif self._pressedAt and not self._skipped and not locked and os.clock()-self._sentAt>1 then
  if self._pressTries<3 then self:_SendVote() else self._pressedAt=nil end
 end
"""
SHOW = """ if voteShown or tail then
  -- (Dec 24, R65, Chinmay: 'it says 0/1 and glitches, changes a lot') one steady line. Alone it only ever says Skip.
  -- With a crew it says how many want to skip, from the first vote on: never a 0, no cross-fade, one change per vote,
  -- join or leave (the server's two numbers get .12 s to arrive together). While it fades out the words stay.
  if voteShown and not self._skipped and not locked then
   local votes,crew=cabin:GetAttribute('SkipVotes')or 0,cabin:GetAttribute('SkipCrew')or 0
   local want=(crew>1 and votes>0) and string.format('%d of %d want to skip',math.min(votes,crew),crew) or 'Skip'
   if self._skipWant~=want then self._skipWant=want;self._skipWantAt=os.clock() end
   if not self._skipText or os.clock()-self._skipWantAt>=.12 then self._skipText=want end
  end
  self._skipText=self._skipText or 'Skip'
  if self._skipKey.Text~=self._skipText then self._skipKey.Text=self._skipText end
  self._skipCount.Visible=false
  -- once you have voted the whole button rests a little dimmer; one number fades everything, so nothing can flash
  local mine=voted or self._pressedAt~=nil
  self._skipDim+=((mine and .35 or 0)-self._skipDim)*math.min(1,dt*10)
  self:_FadeGui(self._skip,skipAlpha*(1-self._skipDim))
  -- under the cursor / finger the text warms up (eased, never a jump)
  local hk=(self._skipHover and not mine) and 1 or 0
  self._skipHoverK=(self._skipHoverK or 0)+(hk-(self._skipHoverK or 0))*math.min(1,dt*14)
  self._skipKey.TextColor3=Color3.fromRGB(200,200,200):Lerp(Color3.fromRGB(255,255,255),self._skipHoverK)
 end
"""
GO = """    -- (only when EVERYONE connected has voted, and only before the shake: someone leaving later changes nothing)
    local go=voted>0 and self._elapsed<Intro.StrainAt-Intro.UiFadeSeconds and Intro.AllSkipped(s.participants,votes)
"""


def edits(arr, ele):
    return [
        (A, cut(arr, " if not self._sequenceId or self._skipped or self._voted or self._uiLocked", "function Controller:_Begin("), PRESS),
        (A, "self._voted=false;self._voteSent=false;self._skipGoneAt=nil;",
         "self._pressedAt=nil;self._skipText=nil;self._skipWant=nil;self._skipDim=0;self._skipLast=0;self._skipGoneAt=nil;"),
        (A, cut(arr, " -- (a vote that didn't reach the server is re-sent", " self._skip.Active=voteShown and not locked"), RESEND),
        (A, cut(arr, " if voteShown or tail then self:_FadeGui(self._skip,skipAlpha) end", " self:_Lids(cover)"), SHOW),
        (A, "  self._skipPrompt='Skip' -- (Nov 29) one press skips: it never asked for a hold\n", ""),
        # the weak table forgot an object's own opacity at every garbage collection and took the faded one as the new base
        (A, " self._fadeBase=self._fadeBase or setmetatable({},{__mode='k'})\n", " self._fadeBase=self._fadeBase or {} -- (Dec 24, R65) not weak: a collected entry was read again half faded, so the label jumped\n"),
        (E, cut(ele, "    local go=voted>0 and Intro.AllSkipped", "    if go then"), GO),
        (E, "        self._skipped=true;self._skipDeadline=nil;self._cabin:SetAttribute(\"SkipDeadline\",nil)\n", "        self._skipped=true\n"),
        (E, "local SKIP_GRACE=4\n", ""),
    ]


def main():
    mode, live = sys.argv[1:3]
    src = {}
    for key, name in ((A, "ArrivalController"), (E, "ElevatorService")):
        src[key] = open(f"{live}/{name}.luau", encoding="utf-8", newline="").read()
    ed = edits(src[A], src[E])
    for p, o, n in ed:
        assert src[p].count(o) == 1, (p[-20:], src[p].count(o), o[:70])
        src[p] = src[p].replace(o, n)
    os.makedirs(live + "/new", exist_ok=True)
    for key, name in ((A, "ArrivalController"), (E, "ElevatorService")):
        open(f"{live}/new/{name}.luau", "w", encoding="utf-8", newline="").write(src[key])
    print(len(ed), "edits fit")
    if mode != "apply":
        return
    q = lambda s: "[====[\n" + s + "]====]"
    code = f"local scr={{A={A},E={E}}} local src={{}} for k,s in scr do src[k]=s.Source end\n"
    code += """local bk=game.ServerStorage:FindFirstChild("BackupR65") if not bk then bk=Instance.new("Folder") bk.Name="BackupR65" bk.Parent=game.ServerStorage end
local function rep(k,o,n) local i,j=src[k]:find(o,1,true) assert(i and not src[k]:find(o,j+1,true),"no single match in "..k..": "..o:sub(1,60)) src[k]=src[k]:sub(1,i-1)..n..src[k]:sub(j+1) end
"""
    for p, o, n in ed:
        code += f'rep("{"A" if p == A else "E"}",{q(o)},{q(n)})\n'
    code += """for _,s in scr do if not bk:FindFirstChild(s.Name) then local v=Instance.new("StringValue") v.Name=s.Name v.Value=s.Source v:SetAttribute("BackupOf",s:GetFullName()) v.Parent=bk end end
local o={} for k,s in scr do s.Source=src[k] o[#o+1]=s.Name.." "..#s.Source end return table.concat(o," | ")"""
    b = Bridge(60)
    try:
        r = b.tool("execute_luau", {"studio_id": b.studio_id("Game"), "datamodel_type": "Edit", "code": code})
        print(r[1] if isinstance(r, tuple) else r)
    finally:
        b.close()


if __name__ == "__main__":
    main()
