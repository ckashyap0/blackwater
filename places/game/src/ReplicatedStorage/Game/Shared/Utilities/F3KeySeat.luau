--!nonstrict
-- THE BYPASS KEY GOES IN (Dec 27, Ryan: 'a realistic looking key module which can be cleanly inserted'). Client only. The server seats the
-- key in the switch in one step (InventoryService:Install); every screen shows it as a hand would do it: up to the keyhole, in, a
-- quarter turn, and it stays turned. BypassStand's part is the seat: the key ends at part.CFrame * (0, 0, -SeatDepth).
local RunService = game:GetService('RunService')
local Refs = require(script.Parent.FloorRefs)
local M = {}
local AXIS = Vector3.new(0, -.108, 0) -- the key's barrel, from the middle of its mesh
local function smooth(u) u = math.clamp(u, 0, 1) return u * u * (3 - 2 * u) end
local function click(at, vol, speed)
	local s = Instance.new('Sound')
	s.SoundId = 'rbxassetid://9126003568' s.Volume = vol s.PlaybackSpeed = speed s.RollOffMaxDistance = 45 s.RollOffMinDistance = 6 s.Parent = at s.TimePosition = .46 s:Play()
	game:GetService('Debris'):AddItem(s, 2)
end
function M.Pose(seat, t)
	local out = .82 * (1 - smooth(t / .42))
	local turn = math.rad(-90) * smooth((t - .56) / .24)
	return seat * CFrame.new(0, 0, out) * CFrame.new(AXIS) * CFrame.Angles(0, 0, turn) * CFrame.new(-AXIS)
end
function M.Start(getFloor, scope)
	local floor, stand, key, had
	local acc = 0
	scope:Add(RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < .1 then return end
		acc = 0
		local f = getFloor()
		if f ~= floor then
			floor = f
			stand, key = f and Refs.Find(f, 'BypassStand'), f and Refs.Find(f, 'BypassKey')
			had = stand and stand:GetAttribute('EHInstalledItem') -- (already in when you arrived: no show)
			if had and key then task.delay(.5, function() if key.Parent and stand.Parent then key.CFrame = M.Pose(stand.CFrame * CFrame.new(0, 0, -(stand:GetAttribute('SeatDepth') or 1)), 9) end end) end
		end
		if not (stand and key) then return end
		local now = stand:GetAttribute('EHInstalledItem')
		if now == had then return end
		had = now
		if not now then return end
		task.spawn(function()
			local seat = stand.CFrame * CFrame.new(0, 0, -(stand:GetAttribute('SeatDepth') or 1))
			local t0, a, b = os.clock(), false, false
			while os.clock() - t0 < 1.6 and key.Parent and stand:GetAttribute('EHInstalledItem') do
				local t = os.clock() - t0
				key.CFrame = M.Pose(seat, t)
				if t > .38 and not a then a = true click(stand, .5, 2.3) end
				if t > .76 and not b then b = true click(stand, .9, 1.7) end
				RunService.RenderStepped:Wait()
			end
		end)
	end))
end
return M
