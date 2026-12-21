--!nonstrict
-- R41: the grey face (Level 3). Seen by ONE player: the crew member at the bypass wheel, through the
-- wired glass of the sealed attendant's booth, 8 studs away. Nothing here is replicated.
--
-- The server publishes GreyFaceAt on the floor (a server time, 2.7 s after the last wheel turn). From it:
--    0.0   the booth's bulb ticks on. Marty is at the glass, grey all over, wet at the mouth. He has been
--          standing there in the dark. He does not move for four seconds. One drip falls at 1.6 s.
--    3.0   his one line comes from the intercom behind the player (server). His mouth stays shut.
--    4.0   the bulb goes out.
--    4.3   it comes back for 1.2 s: the booth is empty, a patch of clear water on the floor.
--    5.5   dark for good. A slow heartbeat, six beats, fading.
-- He appears and goes only while the bulb is off. No stinger, no lunge, no camera lock: the player keeps
-- control the whole time. The rest of the crew see it on the header console monitor (FiltrationController).
--
-- Rig: ReplicatedStorage.MartyStages.GreyRig (M4 standing, GreyLooks SurfaceAppearances swapped in for good).
-- Marker: Level3.MartyMarkers.MartyMarker_L3Booth.MartyStand (his feet, LookVector = the way he faces).
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local SoundService = game:GetService('SoundService')
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local TweenService = game:GetService('TweenService')
local Config = require(ReplicatedStorage.Game.Shared.Config.Level3)
local Refs = require(script.Parent.FloorRefs)

-- (R48) REALISM: his head (and only his head) finds you. A late, slow, clamped turn toward the watcher's eyes, then
-- one tiny settle-tilt at G.EyesAt. No breathing on purpose: alive enough to watch you, dead enough not to breathe.
-- false = the R47 mannequin exactly as before.
local REALISM = true
-- (Dec 13, Ryan: 'on floor 3 there is a VERY VERY weird gray outline of marty - remove that') the grey Marty at the
-- booth glass is gone: the bulb, drip, line, empty booth, puddle and heartbeat still play, with nobody standing there.
-- (Also Ryan's Floor 3 rule: no Marty sightings except chases.) true = the old grey figure.
local SHOW_FIGURE = false
local GAZE = {Delay = .35, Force = 1.2, Move = 1, Yaw = math.rad(14), Pitch = math.rad(6), Rate = 2.2, Tilt = math.rad(2), TiltTime = .25}

local M = {}
M.Active = false -- true while the sequence runs on this screen (other effects duck their sound)
local G = Config.Grey
local started = false
local played = setmetatable({}, {__mode = 'k'})

local function oneShot(id, vol, speed, parent, life)
	if not id or id == '' then return end
	local s = Instance.new('Sound')
	s.SoundId = id; s.Volume = vol; s.PlaybackSpeed = speed or 1
	if parent then s.RollOffMinDistance = 6; s.RollOffMaxDistance = 40 end
	s.Parent = parent or SoundService; s:Play()
	task.delay(life or 5, function() s:Destroy() end)
	return s
end

local function build(floor)
	if not SHOW_FIGURE then return nil end -- (Dec 13) see SHOW_FIGURE
	local stages = ReplicatedStorage:FindFirstChild('MartyStages')
	local tpl = stages and stages:FindFirstChild('GreyRig')
	local markers = floor:FindFirstChild('MartyMarkers')
	local mk = markers and markers:FindFirstChild(Config.Stands.C)
	local stand = mk and mk:FindFirstChild('MartyStand')
	if not (tpl and tpl.PrimaryPart and stand) then return nil end
	local m = tpl:Clone()
	for _, d in m:GetDescendants() do
		if d:IsA('BasePart') then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false
		elseif d:IsA('LuaSourceContainer') or d:IsA('Sound') then d:Destroy() end
	end
	-- grey for good (one SurfaceAppearance per part)
	local gl = m:FindFirstChild('GreyLooks')
	if gl then
		for _, g in gl:GetChildren() do
			local part = m:FindFirstChild(g.Name)
			if part then
				local sa = part:FindFirstChildOfClass('SurfaceAppearance'); if sa then sa:Destroy() end
				g.Parent = part
			end
		end
		gl:Destroy()
	end
	local clip = m:FindFirstChild('Clipboard'); if clip then clip:Destroy() end
	local look = stand.CFrame.LookVector * Vector3.new(1, 0, 1)
	local feet = Vector3.new(stand.Position.X, stand.Position.Y - stand.Size.Y / 2, stand.Position.Z)
	-- stand him on the floor: his lowest point on the stand's base
	local f = CFrame.lookAt(feet, feet + look.Unit)
	m:PivotTo(f * m.PrimaryPart.CFrame:ToObjectSpace(m:GetPivot()))
	local cf, size = m:GetBoundingBox()
	m:PivotTo(m:GetPivot() + Vector3.new(0, feet.Y - (cf.Position.Y - size.Y / 2), 0))
	return m
end

-- (R48) the head turn: one RenderStepped connection, built in world space around the Head bone's rest pose so it
-- does not depend on the bone's own axes. Returns the connection (or nil when there is no Head bone).
local function gaze(model, floor, at)
	if not model then return nil end
	local head
	for _, d in model:GetDescendants() do if d:IsA('Bone') and d.Name == 'Head' then head = d; break end end
	local markers = floor:FindFirstChild('MartyMarkers')
	local mk = markers and markers:FindFirstChild(Config.Stands.C)
	local stand = mk and mk:FindFirstChild('MartyStand')
	if not (head and stand) then return nil end
	local flat = stand.CFrame.LookVector * Vector3.new(1, 0, 1)
	if flat.Magnitude < .01 then return nil end
	local fwd = flat.Unit
	local up = Vector3.yAxis
	local right = fwd:Cross(up)
	local h0 = head.TransformedWorldCFrame
	local pos, rot0 = h0.Position, h0 - h0.Position
	local cam = workspace.CurrentCamera
	local start = cam and cam.CFrame.Position
	local t0 = os.clock()
	local engaged = false
	local yaw, pitch = 0, 0
	local ease = function(u) u = math.clamp(u, 0, 1); return 1 - (1 - u) ^ 4 end
	return RunService.RenderStepped:Connect(function(dt)
		dt = math.min(dt, 1 / 30)
		if not head.Parent then return end
		cam = workspace.CurrentCamera
		local eye = cam and cam.CFrame.Position
		if not eye then return end
		local age = os.clock() - t0
		-- he has been staring already: he only starts to follow once you move (or after a beat if you hold still)
		if not engaged and age >= GAZE.Delay and (age >= GAZE.Force or (start and (eye - start).Magnitude >= GAZE.Move)) then engaged = true end
		local wy, wp = 0, 0
		if engaged then
			local d = eye - pos
			local dh = d * Vector3.new(1, 0, 1)
			if dh.Magnitude > .05 then
				wy = math.clamp(math.atan2(fwd:Cross(dh.Unit).Y, fwd:Dot(dh.Unit)), -GAZE.Yaw, GAZE.Yaw)
				wp = math.clamp(math.atan2(d.Y, dh.Magnitude), -GAZE.Pitch, GAZE.Pitch)
			end
		end
		local k = 1 - math.exp(-GAZE.Rate * dt)
		yaw += (wy - yaw) * k; pitch += (wp - pitch) * k
		-- the one non-tracking motion: a small settle of the head to one side, like weight shifting
		local roll = GAZE.Tilt * ease((workspace:GetServerTimeNow() - at - (G.EyesAt or 3.2)) / GAZE.TiltTime)
		local want = CFrame.new(pos) * CFrame.fromAxisAngle(up, yaw) * CFrame.fromAxisAngle(right, pitch) * CFrame.fromAxisAngle(fwd, roll) * rot0
		local par = head.Parent
		local pw = par:IsA('Bone') and par.TransformedWorldCFrame or par.CFrame
		head.Transform = (pw * head.CFrame):Inverse() * want
	end)
end

local function run(floor, at)
	local player = Players.LocalPlayer
	M.Active = true
	local bulb = Refs.Find(floor, 'BoothBulb')
	-- (R43) every light in the bulb: the bulb itself and the warm fill in front of his face (BoothFill)
	local lights = {}
	if bulb then for _, d in bulb:GetDescendants() do if d:IsA('Light') then table.insert(lights, d) end end end
	local puddle = Refs.Find(floor, 'BoothPuddle')
	local model = build(floor)
	local S = Config.Sounds
	local glassOff, glassOn = bulb and bulb.Color, Color3.fromRGB(255, 214, 150)
	local function lamp(on)
		for _, l in lights do l.Enabled = on end
		if bulb then bulb.Material = on and Enum.Material.Neon or Enum.Material.Glass; bulb.Color = on and glassOn or glassOff end
		oneShot(S.click, .5, on and 1.5 or 1.2, bulb, 2)
	end
	local function waitUntil(t)
		local d = at + t - workspace:GetServerTimeNow()
		if d > 0 then task.wait(d) end
		return floor.Parent ~= nil
	end
	local buzz
	local look -- (R48) the head-turn connection (REALISM only)
	local ok, err = pcall(function()
		if model then model.Parent = workspace.CurrentCamera end
		if not waitUntil(0) then return end
		lamp(true)
		if REALISM and model then
			local okG, c = pcall(gaze, model, floor, at)
			if okG then look = c end
		end
		buzz = oneShot(S.bulb ~= '' and S.bulb or S.motor, .05, 2.4, bulb, G.End + 2)
		if buzz then buzz.Looped = true end
		if not waitUntil(1.6) then return end
		oneShot(S.drip, .7, .9, bulb, 3)
		local chin = model and model:FindFirstChild('ChinDrip', true)
		if chin and chin:IsA('ParticleEmitter') then chin:Emit(1) end
		-- (R47) his one line: a burst of static from the booth and a bottom caption (no radio box, Ryan's Dec 6 rule).
		-- His mouth stays shut. Uses the Cinematic caption label, which sits hidden outside cuts.
		if not waitUntil(G.LineAt) then return end
		local crackle = oneShot(S.static, .35, 1.1, bulb, 3)
		if crackle then task.delay(G.Line.Seconds + .3, function() if crackle.Parent then crackle:Stop() end end) end
		local pg = player.Parent and player:FindFirstChild('PlayerGui')
		local cin = pg and pg:FindFirstChild('Cinematic')
		local cap = SHOW_FIGURE and cin and cin:FindFirstChild('Caption') -- (Dec 14 martymech) no line from an empty booth
		if cap and cap:IsA('TextLabel') then
			cap.Text = G.Line.Text
			TweenService:Create(cap, TweenInfo.new(.35, Enum.EasingStyle.Quart), {TextTransparency = 0}):Play()
			task.delay(G.Line.Seconds, function()
				if cap.Text == G.Line.Text then
					TweenService:Create(cap, TweenInfo.new(.6, Enum.EasingStyle.Quart), {TextTransparency = 1}):Play()
				end
			end)
		end
		if not waitUntil(G.Hold) then return end
		lamp(false)
		if buzz then buzz.Volume = 0 end
		task.wait(.06)
		if look then look:Disconnect(); look = nil end
		if model then model:Destroy(); model = nil end
		if puddle then puddle.Transparency = .35 end
		if not waitUntil(G.Hold + G.Dark) then return end
		lamp(true)
		if buzz then buzz.Volume = .05 end
		if not waitUntil(G.Hold + G.Dark + G.Empty) then return end
		lamp(false)
		if buzz then buzz:Destroy(); buzz = nil end
		-- slow heartbeat, fading (the Floor 5 peek uses it fast)
		for i = 1, 6 do
			task.delay((i - 1) * 1.05, function() oneShot(S.heart, .9 * (1 - (i - 1) / 6.5), .86, nil, 2) end)
		end
		waitUntil(G.End)
	end)
	if not ok then warn('[ElevatorHorror] grey face: ' .. tostring(err)) end
	if look then look:Disconnect() end
	if model then model:Destroy() end
	if buzz then buzz:Destroy() end
	for _, l in lights do l.Enabled = false end
	M.Active = false
end

function M.Start()
	if started or not RunService:IsClient() then return end
	started = true
	local player = Players.LocalPlayer
	task.spawn(function()
		while true do
			task.wait(.2)
			local runtime = workspace:FindFirstChild('Runtime')
			local env = runtime and runtime:FindFirstChild('DescentEnvironment')
			if env then
				for _, floor in env:GetChildren() do
					local at = floor:GetAttribute('EncounterId') == 'Level3' and floor:GetAttribute('GreyFaceAt')
					-- only the crew member in the chamber sees him, and only if they are there in time
					-- (R45: someone who steps in during the lead time still gets it; marked played only once run)
					if type(at) == 'number' and played[floor] ~= at and player:GetAttribute('EHL3InChamber')
						and workspace:GetServerTimeNow() - at < G.Hold - .5 then
						played[floor] = at
						task.spawn(run, floor, at)
					end
				end
			end
		end
	end)
end

return M
