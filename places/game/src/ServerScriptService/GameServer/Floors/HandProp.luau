--!nonstrict
-- SOMETHING IN YOUR LEFT HAND (R108, Ryan: 'whenever you have to carry something it swipes up onto your hand, and when you use it it swipes down, like on Floor 5').
-- For things that belong to a job and are never dropped (a clamp, a wheel, a bottle). Things that can be dropped go through InventoryService, as before; both are
-- drawn by the same code (EquipmentController), so they move the same.
--   HandProp.Give(player, "Clamp")   the name of a model in ReplicatedStorage.HandProps. Giving another one lowers the first
--   HandProp.Clear(player)           it goes down
local HeldMotion = require(game.ReplicatedStorage.Game.Shared.Utilities.HeldItemMotion)
local M = {}
local function world(player, name)
	local c = player.Character
	local old = c and c:FindFirstChild("HeldHandProp")
	if old then
		old:Destroy()
	end
	local src = name and game.ReplicatedStorage.HandProps:FindFirstChild(name)
	local hand = c and (c:FindFirstChild("LeftHand") or c:FindFirstChild("Left Arm"))
	if not src or not hand then
		return
	end
	-- what the others see
	local m = src:Clone()
	m.Name = "HeldHandProp"
	local size = m:GetExtentsSize()
	m:ScaleTo(math.min(1, 1.5 / math.max(size.X, size.Y, size.Z)))
	local grip = hand:FindFirstChild("LeftGripAttachment", true)
	m:PivotTo((grip and grip.WorldCFrame or hand.CFrame) * CFrame.new(0, -0.35, 0))
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.Massless = false, true
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = hand, p, p
		end
	end
	m.Parent = c
end
function M.Give(player, name)
	if typeof(player) ~= "Instance" or player:GetAttribute("EHHandProp") == name then
		return
	end
	player:SetAttribute("EHHandProp", name)
	world(player, name)
end
function M.Clear(player)
	if typeof(player) ~= "Instance" or player:GetAttribute("EHHandProp") == nil then
		return
	end
	player:SetAttribute("EHHandProp", nil)
	world(player, nil)
end
-- the thing was used by somebody: it leaves his hand, or the hand of whoever had it
function M.Use(player, name)
	if typeof(player) == "Instance" and player:GetAttribute("EHHandProp") == name then
		M.Clear(player)
		return
	end
	for _, p in game:GetService("Players"):GetPlayers() do
		if p:GetAttribute("EHHandProp") == name then
			M.Clear(p)
			return
		end
	end
end
function M.ClearAll()
	for _, p in game:GetService("Players"):GetPlayers() do
		M.Clear(p)
	end
end
return M
