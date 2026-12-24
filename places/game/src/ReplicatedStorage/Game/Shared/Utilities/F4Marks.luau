--!strict
-- F4Marks (R64, item A8): the five breakers told apart by shape as well as colour, for players who do not see the
-- colours apart. Red circle, yellow triangle, green square, blue diamond, white cross. The same marks sit on the breaker
-- order screen and on the plates under the levers. Drawn from plain frames, so no font or picture is needed.
local M = {}
M.INK = Color3.fromRGB(16, 15, 14)
M.NAMES = { 'RED', 'YELLOW', 'GREEN', 'BLUE', 'WHITE' }
local ROWS = 18 -- the triangle is this many bars, widest at the bottom

local function bar(parent: Instance, position: UDim2, size: UDim2): Frame
	local frame = Instance.new('Frame')
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = position
	frame.Size = size
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = M.INK
	frame.Parent = parent
	return frame
end
local SHAPES: { (Instance) -> () } = {
	function(parent)
		local corner = Instance.new('UICorner')
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = bar(parent, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1))
	end,
	function(parent)
		for i = 1, ROWS do
			bar(parent, UDim2.fromScale(0.5, (i - 0.5) / ROWS), UDim2.new(i / ROWS, 0, 1 / ROWS, 1))
		end
	end,
	function(parent)
		bar(parent, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.88, 0.88))
	end,
	function(parent)
		bar(parent, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.74, 0.74)).Rotation = 45
	end,
	function(parent)
		bar(parent, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.3, 1))
		bar(parent, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 0.3))
	end,
}
-- a square holder with the mark of breaker <index> in it, <height> of the parent high
function M.Draw(parent: Instance, index: number, position: UDim2, height: number): Frame
	local holder = Instance.new('Frame')
	holder.Name = 'Sign'
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = position
	holder.Size = UDim2.fromScale(height, height)
	holder.SizeConstraint = Enum.SizeConstraint.RelativeYY
	holder.BackgroundTransparency = 1
	holder.ZIndex = 3
	holder:SetAttribute('Breaker', index)
	local shape = SHAPES[index]
	if shape then
		shape(holder)
	end
	for _, child in holder:GetDescendants() do
		if child:IsA('GuiObject') then
			child.ZIndex = 3
		end
	end
	holder.Parent = parent
	return holder
end
function M.Fade(holder: Instance, transparency: number)
	for _, child in holder:GetChildren() do
		if child:IsA('Frame') and child.BackgroundTransparency ~= transparency then
			child.BackgroundTransparency = transparency
		end
	end
end
-- the plate under a lever: the mark on the left, the colour's name beside it (once per plate)
function M.Plate(gui: SurfaceGui, index: number)
	if gui:FindFirstChild('Sign') then
		return
	end
	M.Draw(gui, index, UDim2.fromScale(0.16, 0.5), 0.78)
	local name = Instance.new('TextLabel')
	name.Name = 'ColourName'
	name.BackgroundTransparency = 1
	name.AnchorPoint = Vector2.new(0, 0.5)
	name.Position = UDim2.fromScale(0.32, 0.5)
	name.Size = UDim2.fromScale(0.62, 0.78)
	name.Font = Enum.Font.ArimoBold
	name.TextScaled = true
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextColor3 = M.INK
	name.Text = M.NAMES[index] or ''
	name.Parent = gui
end

return M
