--!nonstrict
-- Level 5's shaft gate opening, shown to the whole crew. When someone pulls OPEN GATE in the control room, the
-- server sets ReturnGateOpenedAt on the floor (Level5Floor) and every client lifts the gate leaf from that time
-- (MechanismController, 2.4 s). On every screen:
--   fade to black -> a camera pointed straight at the gate as it grinds open -> fade to black -> your own view.
-- R39: the fades make the move into and out of the shot smooth; the gate area is streamed in for this player
-- before the shot (StreamingEnabled: players far away in the control room had nothing there to look at); the
-- shot is timed from the server stamp, so everyone sees the same lift. No skip (it is short).
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local TweenService = game:GetService('TweenService')

local M = {}
local started = false
local FADE = .35
local SHOT_END = 4.5 -- (Nov 21, Ryan: a slower gate) the leaf now takes 3.6 s (GateLeafVisual.OpenSeconds)
local REGROUP_HOLD = 5.6 -- seconds after the stamp the black lifts (the regroup happens at 3.75 on the server) -- seconds after the stamp when the fade back to your view starts (the lift takes 2.4)
local MOTOR = 'rbxassetid://9119630180' -- the barrier motor already used in the yard, slowed down
local CREAK = 'rbxassetid://9116799448' -- (Nov 21) the metal creak already used by the yard gate and Level 3, pitched down

local function blackScreen(player)
	local gui = Instance.new('ScreenGui')
	gui.Name = 'GateCutFade'; gui.IgnoreGuiInset = true; gui.ScreenInsets = Enum.ScreenInsets.None; gui.DisplayOrder = 50; gui.ResetOnSpawn = false
	local f = Instance.new('Frame')
	f.AnchorPoint = Vector2.new(.5, .5); f.Position = UDim2.fromScale(.5, .5); f.Size = UDim2.new(1, 8, 1, 8); f.BackgroundColor3 = Color3.new(0, 0, 0); f.BackgroundTransparency = 1; f.BorderSizePixel = 0
	f.Parent = gui
	gui.Parent = player:WaitForChild('PlayerGui')
	return gui, f
end

local function fade(f, to)
	local tw = TweenService:Create(f, TweenInfo.new(FADE, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {BackgroundTransparency = to and 0 or 1})
	tw:Play(); tw.Completed:Wait()
end

local function play(floor, at)
	local player = Players.LocalPlayer
	local cam = workspace.CurrentCamera
	if not cam or player:GetAttribute('EHCinematic') then return end
	local gate
	for _, d in floor:GetDescendants() do if d:IsA('BasePart') and (d:GetAttribute('Ref') == 'ReturnGate' or d.Name == 'ReturnGate') then gate = d break end end
	if not gate then return end
	player:SetAttribute('EHCinematic', true)
	local gui, black = blackScreen(player)
	fade(black, true)
	-- make sure the gate and the hall around it are loaded on this screen
	pcall(function() player:RequestStreamAroundAsync(gate.Position, 3) end)
	-- the camera stands on the side of the gate the crew is on (away from the lift), a little above eye level
	local side = gate.CFrame.RightVector
	local root = player.Character and player.Character:FindFirstChild('HumanoidRootPart')
	if root and side:Dot(root.Position - gate.Position) < 0 then side = -side end
	local aim = gate.Position + Vector3.new(0, -1.5, 0)
	local pos0 = aim + side * 13 + Vector3.new(0, 2.2, 0)
	local pos1 = aim + side * 10 + Vector3.new(0, 1.6, 0)
	local type0, fov0 = cam.CameraType, cam.FieldOfView
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 55
	local s = Instance.new('Sound'); s.SoundId = MOTOR; s.Volume = .55; s.PlaybackSpeed = .55
	s.Parent = game:GetService('SoundService'); s:Play()
	-- (Nov 21, Ryan) the heavy leaf creaks as it starts to rise and again as it nears the top
	local creaks = {}
	for i, c in {{.25, .7, .62}, {2.1, .5, .52}} do
		task.delay(math.max(0, c[1] - (workspace:GetServerTimeNow() - at)), function()
			if not gui.Parent then return end
			local k = Instance.new('Sound'); k.SoundId = CREAK; k.Volume = c[2]; k.PlaybackSpeed = c[3]
			local eq = Instance.new('EqualizerSoundEffect'); eq.LowGain = 2; eq.MidGain = 0; eq.HighGain = -7; eq.Parent = k
			k.Parent = game:GetService('SoundService'); k:Play(); creaks[i] = k
			task.delay(6, function() k:Destroy() end)
		end)
	end
	-- (R54) the server's clock is read once: it is corrected in small steps, and those steps hitch the camera
	local clock0 = os.clock() - (workspace:GetServerTimeNow() - at)
	local conn = RunService.RenderStepped:Connect(function()
		local u = math.clamp((os.clock() - clock0) / SHOT_END, 0, 1)
		-- a slow push in towards the gate while it rises
		cam.CFrame = CFrame.lookAt(pos0:Lerp(pos1, u * u * (3 - 2 * u)), aim)
	end)
	fade(black, false)
	local left = SHOT_END - (workspace:GetServerTimeNow() - at)
	if left > 0 then task.wait(left) end
	fade(black, true)
	conn:Disconnect()
	cam.CameraType = type0 == Enum.CameraType.Scriptable and Enum.CameraType.Custom or type0
	-- (Nov 25) the standing FOV, not the one from when the cut began (no zoom after the cut)
	local okI, IC = pcall(require, game.ReplicatedStorage.Game.Shared.Config.ImmersionConfig)
	cam.FieldOfView = okI and IC.IdleFOV or fov0
	player:SetAttribute('EHCinematic', nil)
	-- (Nov 17) stay black until the server has brought the crew together beside whoever opened the gate
	-- (Level5Floor REGROUP_AT = 3.75 s), so the move is never seen
	local hold = (at + REGROUP_HOLD) - workspace:GetServerTimeNow()
	task.wait(math.max(.1, hold))
	fade(black, false)
	gui:Destroy()
	task.delay(1.5, function() s:Destroy() end)
end

function M.Start()
	if started or not RunService:IsClient() then return end
	started = true
	local seen = setmetatable({}, {__mode = 'k'})
	task.spawn(function()
		while true do
			local runtime = workspace:FindFirstChild('Runtime')
			local env = runtime and runtime:FindFirstChild('DescentEnvironment')
			if env then
				for _, m in env:GetChildren() do
					if m:GetAttribute('EncounterId') == 'Level5' and not seen[m] then
						seen[m] = true
						local function check()
							local at = m:GetAttribute('ReturnGateOpenedAt')
							if type(at) == 'number' and workspace:GetServerTimeNow() - at < 2 then task.spawn(play, m, at) end
						end
						m:GetAttributeChangedSignal('ReturnGateOpenedAt'):Connect(check)
						check() -- (the gate may have opened just before this floor was found)
					end
				end
			end
			task.wait(1)
		end
	end)
end

return M
