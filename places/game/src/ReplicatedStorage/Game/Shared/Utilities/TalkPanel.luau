--!strict
-- TalkPanel (Dec 23, Ryan: 'make their image more crisp, it's a bit pixelated'): what every talk box shares
-- (CheckInTalk = Hale, MartyTalk, CrewLine). The look itself is authored in StarterGui.
-- Why the faces were pixelated: a ViewportFrame draws at its size on screen (about 104 px) with no edge smoothing,
-- and the box was a CanvasGroup, which Roblox draws at low resolution on low graphics levels (phones).
--   * Fade(box, b)            fades the box (a plain Frame now); multiply the words' and portrait's own fade by the result
--   * NpcPicture(label)       a drawn portrait (ImageLabel NpcFace). Until its Image is set and has loaded the
--                             talk keeps using the live viewport, so nothing is ever blank
--   * Headshot(userId, label) a player's picture at 420x420 (was 150x150), fetched once
--   * Place(box, basePos)     touch screens: as wide as fits left of the thumb buttons; on an upright phone, nearly
--                             full width and above them. Everywhere else the authored size and place
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local ContentProvider = game:GetService('ContentProvider')
local MobileLayout = require(script.Parent.MobileLayout)

local M = {}
M.MinWidth = 340 -- (px) narrower than this beside the buttons: go above them instead
M.UprightWidth = .94

local baseBg: {[Instance]: number} = setmetatable({}, {__mode = 'k'}) :: any
function M.Fade(box: GuiObject, b: number): number
	if box:IsA('CanvasGroup') then
		box.GroupTransparency = 1 - b
		return 1
	end
	local base = baseBg[box]
	if not base then
		base = box.BackgroundTransparency
		baseBg[box] = base
	end
	box.BackgroundTransparency = 1 - (1 - base) * b
	return b
end

function M.NpcPicture(label: Instance?): () -> boolean
	local ready = false
	if label and label:IsA('ImageLabel') and label.Image ~= '' then
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync({label}, function(_, status)
					if status == Enum.AssetFetchStatus.Success then ready = true end
				end)
			end)
		end)
	end
	return function() return ready end
end

local shots: {[number]: string} = {}
local fetching: {[number]: boolean} = {}
-- the picture if it is already here, or nil (and it starts to fetch it)
function M.Shot(userId: number): string?
	if shots[userId] then return shots[userId] end
	if not fetching[userId] and userId > 0 then
		fetching[userId] = true
		task.spawn(function()
			for try = 1, 3 do
				local ok, img, final = pcall(function()
					return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
				end)
				if ok and final and img ~= '' then
					local loaded = false
					pcall(function()
						ContentProvider:PreloadAsync({img}, function(_, status)
							loaded = status == Enum.AssetFetchStatus.Success
						end)
					end)
					if loaded then shots[userId] = img; break end
				end
				task.wait(2 * try)
			end
			fetching[userId] = nil
		end)
	end
	return nil
end
function M.Headshot(userId: number, label: ImageLabel)
	task.spawn(function()
		for _ = 1, 40 do
			local img = M.Shot(userId)
			if img then label.Image = img; return end
			if userId <= 0 or not label.Parent then return end
			task.wait(.5)
		end
	end)
end

-- the box's width (screen px) and place on a touch screen of this size
function M.TouchLayout(size: Vector2, basePos: UDim2): (number, UDim2)
	local l = MobileLayout.Get(size.X, size.Y)
	local free = 2 * (l.Crouch.X - l.diameter / 2 - 10 - size.X / 2)
	if free >= M.MinWidth or size.X > size.Y then return math.max(free, 280), basePos end
	local y = math.floor(l.Flashlight.Y - l.diameter / 2 - 10)
	return size.X * M.UprightWidth, UDim2.new(basePos.X.Scale, basePos.X.Offset, 0, y)
end
function M.Place(box: GuiObject, basePos: UDim2)
	local pos = basePos
	if UIS.PreferredInput == Enum.PreferredInput.Touch then
		local gui = box:FindFirstAncestorWhichIsA('LayerCollector')
		local size = gui and gui.AbsoluteSize or Vector2.zero
		local us = box:FindFirstChildOfClass('UIScale')
		if size.X > 10 and size.Y > 10 then
			local w, p = M.TouchLayout(size, basePos)
			pos = p
			box.Size = UDim2.new(0, math.floor(w / (us and math.max(us.Scale, .05) or 1)), box.Size.Y.Scale, box.Size.Y.Offset)
		end
	end
	if box.Position ~= pos then box.Position = pos end
end

return M
