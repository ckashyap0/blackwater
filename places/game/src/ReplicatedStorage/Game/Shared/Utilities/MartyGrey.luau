--!nonstrict
-- R41: the bypass booth (Level 3). Seen by ONE player: the crew member at the bypass wheel, through the
-- wired glass of the sealed attendant's booth, 8 studs away. Nothing here is replicated.
--
-- The server publishes GreyFaceAt on the floor (a server time, 2.7 s after the last wheel turn). From it:
--    0.0   the booth's bulb ticks on. Marty is at the glass, in his ordinary work clothes. He has been
--          standing there in the dark. He does not move for four seconds. One drip falls at 1.6 s.
--    3.0   his one line comes from the intercom behind the player (server). His mouth stays shut.
--    4.0   the bulb goes out.
--    4.3   it comes back for 1.2 s: the booth is empty, a patch of clear water on the floor.
--    5.5   dark for good. A slow heartbeat, six beats, fading.
-- He appears and goes only while the bulb is off. No stinger, no lunge, no camera lock: the player keeps
-- control the whole time. The rest of the crew see it on the header console monitor (FiltrationController).
--
-- Rig: ReplicatedStorage.MartyStages.GreyRig (M4 standing, ordinary materials retained).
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
	local gl = m:FindFirstChild('GreyLooks')
	if gl then gl:Destroy() end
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

-- Both the booth and CAM 07 use one server reservation and time window.
local visible = setmetatable({}, {__mode = 'k'})
function M.Occupied(floor, at, now)
	return floor.Parent ~= nil and type(at) == 'number' and floor:GetAttribute('BoothMartyAt') == at
		and now >= at and now < at + G.Hold
end

function M.OnCamera(floor, at, now)
	return M.Occupied(floor, at, now)
		and (not Players.LocalPlayer:GetAttribute('EHL3InChamber') or visible[floor] == at)
end

local function run(floor, at)
	local player = Players.LocalPlayer
	M.Active = true
	local bulb = Refs.Find(floor, 'BoothBulb')
	-- (R43) every light in the bulb: the bulb itself and the warm fill in front of his face (BoothFill)
	local lights = {}
	if bulb then for _, d in bulb:GetDescendants() do if d:IsA('Light') then table.insert(lights, d) end end end
	local puddle = Refs.Find(floor, 'BoothPuddle')
	local reserved = floor:GetAttribute('BoothMartyAt') == at
	local function alive()
		return floor.Parent ~= nil and floor:GetAttribute('GreyFaceAt') == at
			and (not reserved or floor:GetAttribute('BoothMartyAt') == at)
	end
	local model, caption, fade
	local S = Config.Sounds
	local glassOff, glassOn = bulb and bulb.Color, Color3.fromRGB(255, 214, 150)
	local function lamp(on)
		for _, l in lights do l.Enabled = on end
		if bulb then bulb.Material = on and Enum.Material.Neon or Enum.Material.Glass; bulb.Color = on and glassOn or glassOff end
		oneShot(S.click, .5, on and 1.5 or 1.2, bulb, 2)
	end
	local function waitUntil(t)
		local d = at + t - workspace:GetServerTimeNow()
		while d > 0 and alive() do
			task.wait(math.min(.05, d))
			d = at + t - workspace:GetServerTimeNow()
		end
		return alive()
	end
	local buzz
	local look -- (R48) the head-turn connection (REALISM only)
	local ok, err = pcall(function()
		-- Load the reserved rig in darkness. Late arrivals get only the empty beat.
		local cutoff = at + G.Hold - .5
		if alive() and reserved and workspace:GetServerTimeNow() < cutoff then
			model = build(floor)
			if model then model.Parent = workspace.CurrentCamera end
		end
		if not waitUntil(0) then return end
		local entry = workspace:GetServerTimeNow()
		if entry < cutoff then
			if model then visible[floor] = at end
			lamp(true)
			if REALISM and model then
				local okG, c = pcall(gaze, model, floor, at)
				if okG then look = c end
			end
			buzz = oneShot(S.bulb ~= '' and S.bulb or S.motor, .05, 2.4, bulb, G.End + 2)
			if buzz then buzz.Looped = true end
			if entry <= at + 1.6 then
				if not waitUntil(1.6) then return end
				oneShot(S.drip, .7, .9, bulb, 3)
				local chin = model and model:FindFirstChild('ChinDrip', true)
				if chin and chin:IsA('ParticleEmitter') then chin:Emit(1) end
			end
			-- (R47) his one line: a burst of static from the booth and a bottom caption (no radio box, Ryan's Dec 6 rule).
			-- His mouth stays shut. Uses the Cinematic caption label, which sits hidden outside cuts.
			if not waitUntil(G.LineAt) then return end
			local crackle = oneShot(S.static, .35, 1.1, bulb, 3)
			if crackle then task.delay(G.Line.Seconds + .3, function() if crackle.Parent then crackle:Stop() end end) end
			local pg = player.Parent and player:FindFirstChild('PlayerGui')
			local cin = pg and pg:FindFirstChild('Cinematic')
			local cap = model and cin and cin:FindFirstChild('Caption') -- (Dec 14 martymech) no line from an empty booth
			if cap and cap:IsA('TextLabel') then
				caption = cap
				cap.Text = G.Line.Text
				fade = TweenService:Create(cap, TweenInfo.new(.35, Enum.EasingStyle.Quart), {TextTransparency = 0})
				fade:Play()
				task.delay(math.max(0, at + G.LineAt + G.Line.Seconds - workspace:GetServerTimeNow()), function()
					if alive() and cap.Text == G.Line.Text then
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
		elseif model then
			model:Destroy(); model = nil
		end
		if puddle then puddle.Transparency = .35 end
		if not waitUntil(G.Hold + G.Dark) then return end
		lamp(true)
		if buzz then buzz.Volume = .05 end
		if not waitUntil(G.Hold + G.Dark + G.Empty) then return end
		lamp(false)
		if buzz then buzz:Destroy(); buzz = nil end
		-- slow heartbeat, fading (the Floor 5 peek uses it fast)
		for i = 1, 6 do
			task.delay((i - 1) * 1.05, function() if alive() then oneShot(S.heart, .9 * (1 - (i - 1) / 6.5), .86, nil, 2) end end)
		end
		waitUntil(G.End)
	end)
	visible[floor] = nil
	if not alive() and caption and caption.Text == G.Line.Text then
		if fade then fade:Cancel() end
		caption.TextTransparency = 1
	end
	if not ok then warn('[ElevatorHorror] grey face: ' .. tostring(err)) end
	if look then look:Disconnect() end
	if model then model:Destroy() end
	if buzz then buzz:Destroy() end
	if not alive() and bulb then
		bulb.Material = Enum.Material.Glass
		bulb.Color = glassOff
	end
	for _, l in lights do l.Enabled = false end
	M.Active = false
end

-- (R78, Dec 27, Ryan: 'after you're done he quickly glitches in the little window, just like in the elevator while going down to floor 4') the
-- same body, the same half second and the same sounds as Utilities.MartyFlash. The bulb comes on over him and goes off with him: one light, once
local function glitch(floor, at)
	local Rig = require(script.Parent.MartyRig)
	local Audio = require(script.Parent.Floor5ScareAudio)
	local mk = floor:FindFirstChild('MartyMarkers')
	mk = mk and mk:FindFirstChild(Config.Stands.C)
	local stand = mk and mk:FindFirstChild('MartyStand')
	if not stand or floor:GetAttribute('BoothMartyAt') ~= at then return end
	M.Active = true
	local bulb = Refs.Find(floor, 'BoothBulb')
	local lights = {}
	if bulb then for _, d in bulb:GetDescendants() do if d:IsA('Light') then table.insert(lights, d) end end end
	local dark = bulb and bulb.Color
	local a
	local ok, err = pcall(function()
		local look = (stand.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
		local feet = Vector3.new(stand.Position.X, stand.Position.Y - stand.Size.Y / 2, stand.Position.Z)
		local sets, order, fps = Rig.GlitchSets()
		a = Rig.Build(CFrame.lookAt(feet, feet + look), sets)
		if not a then return end
		Rig.Set(a, 'G' .. order[1])
		local parts = {}
		for _, d in a.model:GetDescendants() do if d:IsA('BasePart') then d.CastShadow = false if d.Name ~= 'RootPart' then d.LocalTransparencyModifier = 1 table.insert(parts, d) end end end
		a.model.Parent = workspace.CurrentCamera
		local base = a.model:GetPivot()
		while workspace:GetServerTimeNow() < at and floor.Parent do RunService.RenderStepped:Wait() end
		pcall(function() require(script.Parent.MartyFear).Duck(1.6, .05) end)
		Audio.Play('LiftHush')
		local function lamp(on, k)
			for _, l in lights do l.Enabled = on end
			if bulb then bulb.Material = on and Enum.Material.Neon or Enum.Material.Glass bulb.Color = on and Color3.fromRGB(255, 214, 150) or dark end
		end
		-- two eyes are open in the dark in there first
		local t0 = os.clock()
		while os.clock() - t0 < .42 and floor.Parent do Rig.Halo(a, math.clamp((os.clock() - t0) / .3, 0, 1) * .8) RunService.RenderStepped:Wait() end
		for _, q in parts do q.LocalTransparencyModifier = 0 end
		visible[floor] = at
		lamp(true)
		Audio.Play('Lift')
		local crackle = oneShot('rbxassetid://9116279339', .24, 1.1, nil, 1.2)
		local there, lastF = .78, -1
		t0 = os.clock()
		while floor.Parent do
			local t = os.clock() - t0
			if t >= there then break end
			local f = t < .22 and math.floor(t * fps) or t < there - .12 and 14 or 22 + math.floor((t - (there - .12)) * fps)
			f = math.clamp(f, 0, #order - 1)
			if f ~= lastF then lastF = f Rig.Set(a, 'G' .. order[f + 1]) end
			local lean = math.clamp((t - .2) / (there - .3), 0, 1) ^ 2
			a.model:PivotTo(base + look * .7 * lean) -- (his face to the glass)
			pcall(Rig.Face, a, math.clamp((t - .1) / .32, 0, 1) * 1.05)
			Rig.Eyes(a, 1) Rig.Halo(a, 1.2)
			RunService.RenderStepped:Wait()
		end
		-- the light and he go on the same frame
		for _, q in parts do q.LocalTransparencyModifier = 1 end
		Rig.Eyes(a, 0) Rig.Halo(a, 0)
		lamp(false)
		if crackle and crackle.Parent then crackle:Stop() end
		Audio.Play('LiftOut')
	end)
	visible[floor] = nil
	if a then a.model:Destroy() end
	for _, l in lights do l.Enabled = false end
	if bulb then bulb.Material = Enum.Material.Glass bulb.Color = dark end
	M.Active = false
	if not ok then warn('[ElevatorHorror] booth glitch: ' .. tostring(err)) end
end
M.Glitch = glitch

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
						and workspace:GetServerTimeNow() - at < G.Hold + G.Dark + G.Empty then
						played[floor] = at
						task.spawn(glitch, floor, at)
					end
				end
			end
		end
	end)
end

return M
