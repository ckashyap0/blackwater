-- R65: the first skip button's look on phones and tablets, the same as the ride's (skip_touch.py): one word on a dark plate.
-- Edit mode, with a Studio turn. Safe to run again. ArrivalDrive shows this label instead of 'Label' when the input is touch.
local PLATE, TEXT, CORNER, PAD = 52, 37, 6, 20
local gui = game.StarterGui.ArrivalText
local backups = game.ServerStorage.BackupR65
if not backups:FindFirstChild('ArrivalText') then
	local copy = gui:Clone()
	copy.Enabled = false
	copy:SetAttribute('BackupOf', gui:GetFullName())
	copy.Parent = backups
end
local button = gui.SkipPrompt.Button
local old = button:FindFirstChild('Touch')
if old then
	old:Destroy()
end
local touch = button.Label:Clone()
touch.Name = 'Touch'
touch.Visible = false
touch.Text = 'Skip'
for _, child in touch:GetChildren() do
	child:Destroy()
end
touch.BackgroundColor3 = button.Key.BackgroundColor3
touch.BackgroundTransparency = button.Key.BackgroundTransparency
touch.BorderSizePixel = 0
touch.AutomaticSize = Enum.AutomaticSize.X
touch.Size = UDim2.fromOffset(0, PLATE)
touch.TextSize = TEXT
touch.TextXAlignment = Enum.TextXAlignment.Center
touch.TextYAlignment = Enum.TextYAlignment.Center
touch.TextStrokeTransparency = 1
-- the ride's button is written in this grey by its script, whatever its label says
touch.TextColor3 = Color3.fromRGB(200, 200, 200)
touch.TextTransparency = 0
local corner = Instance.new('UICorner')
corner.CornerRadius = UDim.new(0, CORNER)
corner.Parent = touch
local pad = Instance.new('UIPadding')
pad.PaddingLeft = UDim.new(0, PAD)
pad.PaddingRight = UDim.new(0, PAD)
pad.Parent = touch
touch.Parent = button
return 'touch label in, backup ' .. tostring(backups:FindFirstChild('ArrivalText') ~= nil)
