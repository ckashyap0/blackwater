-- R65, Edit: a thin dark outline round the ride's skip text, so it reads on the pale door sill (phones show the text right on it).
-- The button itself grows from 30 to 48 (36 px on a phone, 22 before) so a finger can hit it; the text stays in its middle.
-- Undo: delete StarterGui.IntroHud.Root.Skip.Action.Outline, Skip.Size Y back to 30 (whole screen before the change: ServerStorage.BackupR65.IntroHud).
local gui = game.StarterGui.IntroHud
local backup = game.ServerStorage.BackupR65
if not backup:FindFirstChild("IntroHud") then
	local c = gui:Clone()
	c.Enabled = false
	c:SetAttribute("BackupOf", gui:GetFullName())
	c.Parent = backup
end
local text = gui.Root.Skip.Action
local u = text:FindFirstChild("Outline") or Instance.new("UIStroke")
u.Name = "Outline"
u.Color = Color3.new(0, 0, 0)
u.Thickness = 1.5
u.Transparency = 0.35
u.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
u.LineJoinMode = Enum.LineJoinMode.Round
u.Parent = text
local skip = gui.Root.Skip
if not skip:GetAttribute("R65WasSize") then skip:SetAttribute("R65WasSize", skip.Size) end
skip.Size = UDim2.new(skip.Size.X, UDim.new(0, 48))
local list = skip:FindFirstChildOfClass("UIListLayout")
return "size " .. tostring(skip.Size) .. " align " .. list.VerticalAlignment.Name .. " background " .. skip.BackgroundTransparency .. ", outline on " .. text:GetFullName() .. ", backup " .. tostring(backup:FindFirstChild("IntroHud") ~= nil) .. ", live screen Enabled " .. tostring(gui.Enabled)
