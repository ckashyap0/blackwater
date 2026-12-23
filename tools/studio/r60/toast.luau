-- R60 batch 1: the one changed line of FiltrationController, on the LIVE text (git also carries the R61 light hook,
-- which is not in Studio). Edit mode, Studio turn held. Safe to run twice.
local s = game.StarterPlayer.StarterPlayerScripts.GameClient.Controllers.FiltrationController
local old = ' task.delay(2.6,function()if self._toastSerial==serial'
local new = ' -- (R60) a long line stays long enough to read\n task.delay(math.max(2.6,1+#text*.05),function()if self._toastSerial==serial'
local src = s.Source
if src:find(new, 1, true) then return 'ALREADY NEW' end
local i, j = src:find(old, 1, true)
assert(i and not src:find(old, j, true), 'line not found once')
local b = game.ServerStorage.BackupR60.B1_Scripts
if not b:FindFirstChild(s.Name) then
	local c = s:Clone()
	c:SetAttribute('BackupOf', s:GetFullName())
	c.Parent = b
end
local out = src:sub(1, i - 1) .. new .. src:sub(j + 1)
game:GetService('ScriptEditorService'):UpdateSourceAsync(s, function() return out end)
return s.Source == out and 'PUSHED' or 'FAILED'
