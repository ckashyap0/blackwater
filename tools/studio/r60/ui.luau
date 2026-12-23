-- R60 batch 1, A10 (and the text part of A11): StarterGui.F3Tasks, FiltrationHud.Toast, the step gauge boards.
-- Run in Edit with the Studio turn held. Backs up first; safe to run twice. Sizes are design px: the F3 window is
-- drawn at .514 on a 375 x 812 screen and .81 on 812 x 375 (Utilities.JobWindow), so 88 px = 45 px, 32 px = 16.4 px.
local SG = game:GetService('StarterGui')
local L3 = workspace.BlackwaterAuthoring.Level3
local SS = game:GetService('ServerStorage')
local root = SS:FindFirstChild('BackupR60') or Instance.new('Folder')
root.Name = 'BackupR60'
root.Parent = SS
local bk = root:FindFirstChild('B1_Screens') or Instance.new('Folder')
bk.Name = 'B1_Screens'
bk.Parent = root
local function backup(i)
	if bk:FindFirstChild(i.Name) then return end
	local full = i:GetFullName()
	local c = i:Clone()
	c:SetAttribute('BackupOf', full)
	if c:IsA('ScreenGui') then c.Enabled = false end
	c.Parent = bk
end
backup(SG.F3Tasks)
backup(SG.FiltrationHud)
backup(L3['07_StepGauges'])

local function set(i, p) for k, v in p do i[k] = v end end
local U, O = UDim2.new, UDim2.fromOffset
local win = SG.F3Tasks.Window
-- the close button: the press area grows, the picture stays small
local close = win.Close
local mark = close:FindFirstChild('Mark')
if not mark then
	mark = Instance.new('TextLabel')
	mark.Name = 'Mark'
	set(mark, { BackgroundColor3 = close.BackgroundColor3, BackgroundTransparency = close.BackgroundTransparency, BorderSizePixel = 0,
		TextColor3 = close.TextColor3, FontFace = close.FontFace, Text = 'X', ZIndex = close.ZIndex })
	close.UIStroke.Parent = mark
	mark.Parent = close
end
set(mark, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = O(40, 40), TextSize = 32 })
set(close, { Text = '', BackgroundTransparency = 1, Size = O(88, 88), AutoButtonColor = false })

local body = win.Body
local log, pump = body.Dose.Log, body.Dose.Pump
log.Size = U(0, 280, 1, 0)
set(log.Head, { Text = 'Shift log,\nMarch 1974', TextSize = 32, LineHeight = 1, Position = O(12, 8), Size = U(1, -24, 0, 70) })
set(log.Rule, { Position = O(12, 82), Size = U(1, -24, 0, 1) })
for i = 1, 5 do set(log['Row' .. i], { TextSize = 32, Position = O(12, 90 + (i - 1) * 43), Size = U(1, -20, 0, 38), Text = i .. ' MAR 74  4.5' }) end
pump.Size = U(0, 280, 1, 0)
set(pump.Minus, { Position = O(0, 72), Size = O(88, 88), TextSize = 40 })
set(pump.Plus, { Position = U(1, 0, 0, 72), Size = O(88, 88), TextSize = 40 })
set(pump.Display, { Position = U(.5, 0, 0, 68), Size = O(100, 56), TextSize = 44 })
set(pump.Unit, { Position = U(.5, 0, 0, 126), Size = O(100, 36), TextSize = 32 })
set(pump.Set, { Size = O(280, 88) })
pump.Set.Label.TextSize = 32

local scope = body.Scope
local scr = scope.Screen
set(scr.Tag, { Text = 'REF 4 MAR 74', TextSize = 32, Position = O(14, 4), Size = O(260, 38) })
set(scr.Stamp, { TextSize = 32, Position = U(1, -72, 0, 4), Size = O(220, 38) }) -- clear of the close button
for _, n in { 'Grid', 'Ref', 'Live' } do set(scr[n], { Position = O(14, 46), Size = U(1, -28, 1, -60) }) end
for _, n in { 'Freq', 'Gain' } do
	local g = scope[n]
	set(g.Minus, { Position = O(0, 4), Size = O(88, 88), TextSize = 40 })
	set(g.Plus, { Position = U(1, 0, 0, 4), Size = O(88, 88), TextSize = 40 })
	set(g.Label, { TextSize = 32, Position = U(.5, 0, 0, 8), Size = O(92, 38) })
	set(g.Pips, { Position = U(.5, 0, 0, 58), Size = O(92, 12) })
	g.Pips.UIListLayout.Padding = UDim.new(0, 2)
	for k = 1, 9 do g.Pips['P' .. k].Size = O(8, 12) end
end
win.Done.Sub.TextSize = 32
win.Done.Sub.Size = U(1, 0, 0, 38)

-- the warning line: never wider than the screen, two lines when it needs them
local toast = SG.FiltrationHud.Toast
toast.Size = U(.92, 0, 0, 52)
local lim = toast:FindFirstChildOfClass('UISizeConstraint') or Instance.new('UISizeConstraint')
lim.MaxSize = Vector2.new(560, 52)
lim.Parent = toast
set(toast.Label, { TextSize = 16, TextWrapped = true })

-- the step gauges: the state is the line you read from the job
for _, d in L3['07_StepGauges']:GetDescendants() do
	if d:IsA('TextLabel') and d.Name == 'State' then
		d.Position = UDim2.fromScale(.03, .65)
		d.Size = UDim2.fromScale(.94, .31)
	end
end
return 'screens done'
