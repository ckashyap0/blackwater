--!nonstrict
-- HE SAW YOU GET IN (Dec 27, Ryan: 'if he sees you and you stay in it, make a custom animation where he bangs open the door and grabs
-- you. have him laugh like a very realistic laugh, then have him scream at you'). Client only: every screen plays it at the locker, and
-- the one inside sees it through their own eyes. The server (Floors.MartyF3:_ClosetCatch) stamps MF3ClosetAt / MF3ClosetId /
-- MF3ClosetUserId, keeps the player still for PRE seconds, then the shared catch (Utilities.MartyCatch: his face, the crack, the ROAR)
-- takes over exactly where the grab ends. Every value is a function of the time alone, so it is the same on every screen.
--   0.00  he stands up outside. The line of light between the doors goes out
--   0.62  one fist on the door      1.00  the other, harder
--   1.14  his hands find the gap    1.36  both doors torn open, his hands still on them
--   1.36  dead still. He looks at you, his head slowly going over
--   1.78  he laughs. A man's real laugh: chest, shoulders, head and jaw go on every 'ha'
--   3.42  it stops half way. Nothing
--   3.50  both hands come past your eyes and you are pulled out        3.65  = PRE, the catch
-- No blood, no wounds, no flashing (one dark-to-light change when the doors go).
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local CollectionService = game:GetService('CollectionService')
local U = script.Parent
local F = require(U.F3Figure)
local Fear = require(U.MartyFear)
local Noise = require(U.MartyNoise)
local Pulse = require(U.FearPulse)
local player = Players.LocalPlayer
local V = Vector3.new
local M = { Pre = 3.65 }
local BANG1, BANG2, FIND, RIP, LAUGH, HUSH, GRAB = .62, 1, 1.14, 1.36, 1.78, 3.42, 3.5
-- 'Male Laughs, Long Semi Demented Laughs 3' (Pro Sound Effects): where each 'ha' is in the recording, and how loud it is
local LAUGH_ID, LAUGH_FROM, LAUGH_RATE = 'rbxassetid://9116453058', .3, .86
local HA = { { .45, 1 }, { .69, .85 }, { .94, .8 }, { 1.18, .9 }, { 1.43, .75 }, { 1.67, .55 }, { 1.93, .4 } }
local smooth, smoother = F.Smooth, F.Smoother
local function sat(u) return math.clamp(u, 0, 1) end

-- the two doors: swung about their outer edges, a = degrees open
local function leaves(m)
	local L = {}
	local P = m:GetPivot()
	for _, n in { 'HideLeaf1', 'HideLeaf2' } do
		local p = m:FindFirstChild(n)
		if p then
			local q = P:PointToObjectSpace(p.Position)
			local s = q.X < 0 and -1 or 1
			table.insert(L, { p = p, base = p.CFrame, side = s, hinge = P * CFrame.new(q.X + s * p.Size.X / 2, q.Y, q.Z), wide = p.Size.X, face = -p.Size.Z / 2 })
		end
	end
	return L
end
local function swingTo(L, a)
	for _, l in L do l.p.CFrame = l.hinge * CFrame.Angles(0, math.rad(-l.side * a), 0) * l.hinge:Inverse() * l.base end
end
-- the free edge of a door at height y (world), for the hand that holds it
local function edge(l, a, y)
	local h = l.hinge * CFrame.Angles(0, math.rad(-l.side * a), 0)
	local p = h * V(-l.side * (l.wide - .1), 0, l.face - .05)
	return V(p.X, y, p.Z)
end
local function laugh(at)
	local s = Instance.new('Sound')
	s.Name = 'F3Laugh' s:SetAttribute('Fear', true) s.SoundId = LAUGH_ID s.PlaybackSpeed = LAUGH_RATE s.Volume = 5
	s.RollOffMode = Enum.RollOffMode.InverseTapered s.RollOffMinDistance = 9 s.RollOffMaxDistance = 90
	local q = Instance.new('EqualizerSoundEffect') q.LowGain = 4 q.MidGain = 1 q.HighGain = -2 q.Parent = s
	s.Parent = at s.TimePosition = LAUGH_FROM s:Play() s.TimePosition = LAUGH_FROM
	return s
end
local function metal(at, vol, speed) Fear.Cue('metal', { id = 'rbxassetid://9126003568', at = at, vol = vol, speed = speed, near = 14, life = 2.4, muffle = false, exact = true }) end

local now -- the scene that is playing
local function finish(S, quick)
	if S.done then return end
	S.done = true
	if S.conn then S.conn:Disconnect() end
	if S.him then S.him:Destroy() end
	if S.light then S.light:Destroy() end
	if S.laugh then S.laugh:Destroy() end
	if S.mouth then S.mouth:Destroy() end
	for p, v in S.hid do if p.Parent then p.LocalTransparencyModifier = v end end
	if S.cam and not player:GetAttribute('EHMartyKillAt') then
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Custom cam.FieldOfView = S.fov
		player:SetAttribute('EHCinematic', nil)
	end
	-- the doors: left hanging open, pushed to later
	local L = S.leaves
	if quick then for _, l in L do l.p.CFrame = l.base end
	else
		task.delay(6, function()
			local t0 = os.clock()
			while os.clock() - t0 < 1.1 and not (now and now.m == S.m) do swingTo(L, S.open * (1 - smoother((os.clock() - t0) / 1.1))) RunService.RenderStepped:Wait() end
			for _, l in L do if not (now and now.m == S.m) then l.p.CFrame = l.base end end
		end)
	end
	if now == S then now = nil end
end
M.Stop = function() if now then finish(now, true) end end
function M.Busy() return now ~= nil end

-- m = the locker, clock() = seconds since it began, mine = you are the one inside
function M.Play(m, clock, mine)
	if now then finish(now, true) end
	local P = m:GetPivot()
	local out, right = P.LookVector, P.RightVector
	local door = m:FindFirstChild('HideDoor')
	if not door then return false end
	local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { m } for _, p in Players:GetPlayers() do if p.Character then table.insert(ex, p.Character) end end
	rp.FilterDescendantsInstances = ex rp.RespectCanCollide = true
	local spot = door.Position + out * 2.7
	local hit = workspace:Raycast(spot + V(0, 1, 0), V(0, -12, 0), rp)
	local fy = hit and hit.Position.Y or P.Position.Y
	local feet0 = V(spot.X, fy, spot.Z)
	local him = F.New('Land')
	if not him then return false end
	local S = { m = m, him = him, leaves = leaves(m), hid = {}, open = 0, fired = {} }
	now = S
	local cam = workspace.CurrentCamera
	local eye0 = cam.CFrame
	if mine then
		S.cam = true S.fov = cam.FieldOfView
		cam.CameraType = Enum.CameraType.Scriptable
		player:SetAttribute('EHCinematic', true)
		Fear.Duck(1.2, .06)
		for _, x in player.Character and player.Character:GetDescendants() or {} do if x:IsA('BasePart') or x:IsA('Decal') then S.hid[x] = x.LocalTransparencyModifier end end
	end
	local lp = Instance.new('Part')
	lp.Name = 'F3SceneLight' lp.Anchored = true lp.CanCollide = false lp.CanQuery = false lp.CanTouch = false lp.Transparency = 1 lp.Size = V(.1, .1, .1)
	local l = Instance.new('PointLight') l.Color = Color3.fromRGB(196, 208, 210) l.Range = 10 l.Brightness = 0 l.Shadows = false l.Parent = lp
	lp.Parent = workspace S.light = lp
	local mouth = Instance.new('Attachment') mouth.Name = 'F3ClosetMouth' mouth.Parent = workspace.Terrain S.mouth = mouth
	him:Show()
	local function once(k, at, t, fn) if t >= at and not S.fired[k] then S.fired[k] = true if t < at + .5 then fn() end end end
	local doorAt = door.Position
	-- a fist: back, through, and off again. 0 = not there, 1 = on the door
	local function fist(t, h) local x = t - h if x < -.2 then return 0 elseif x < 0 then return smooth((x + .2) / .2) ^ 2 end return 1 - smooth((x - .05) / .22) end
	S.conn = RunService.RenderStepped:Connect(function()
		local t = clock()
		if not m.Parent or t > M.Pre + .3 then finish(S) return end
		local ok, err = pcall(function()
			-- the doors
			local x = t - RIP
			local a = 0
			for _, h in { { BANG1, 2.2 }, { BANG2, 4.5 } } do local y = t - h[1] if y > 0 then a += h[2] * math.exp(-y * 9) * math.abs(math.cos(y * 26)) end end
			if x > 0 then a = 112 * (1 - (1 - sat(x / .17)) ^ 2.4) + 7 * math.exp(-math.max(x - .17, 0) * 8) * math.sin(math.max(x - .17, 0) * 30) * sat((x - .17) / .02) end
			S.open = a
			swingTo(S.leaves, a)
			-- 'ha' (0..1, a quick rise and a softer fall for each)
			local ha = 0
			if t > LAUGH and t < HUSH then
				for _, h in HA do local y = t - LAUGH - (h[1] - LAUGH_FROM) / LAUGH_RATE + .03 if y > 0 then ha = math.max(ha, h[2] * smooth(y / .05) * math.exp(-math.max(y - .05, 0) * 9)) end end
			end
			local laughing = smooth((t - LAUGH) / .2) * (1 - smooth((t - HUSH) / .06))
			-- his body
			local up = smoother(t / .52)
			local grab = smooth((t - GRAB) / .15)
			local at = feet0 + out * (.35 * (1 - smooth((t - 1.05) / .2)) - .2 * smooth(x / .2)) - out * .75 * grab
			local eye = mine and cam.CFrame.Position or P * V(0, 5.2, -.3)
			him:Mix('Land', 'S2', up):Place(CFrame.lookAlong(at, -out))
			local bow = -9 * up - 6 * smooth(x / .5) - 12 * grab
			him:Turn('LowerTorso', 'X', bow * .35)
			him:Turn('UpperTorso', 'X', bow * .65 + 6.5 * ha + 2 * laughing + .7 * math.sin(t * 2.1))
			for _, s in { 'Left', 'Right' } do him:Turn(s .. 'UpperArm', 'Z', (s == 'Left' and 1 or -1) * 7 * ha) end
			-- his head: level with you, going slowly over; it is thrown back a little on the laugh and comes up straight for the grab
			local tilt = 24 * smoother((t - RIP - .08) / .55) * (1 - .55 * laughing) * (1 - grab)
			him:Turn('Head', 'X', -10 * up + 9 * laughing + 8 * ha + 16 * grab):Turn('Head', 'Z', tilt)
			-- his hands: a fist on the door, another, then both in the gap, on the doors as they go, and at last on you
			local y1, y2 = fy + 5.7, fy + 5.2
			local f1, f2 = fist(t, BANG1), fist(t, BANG2)
			local find = smooth((t - FIND) / .16) * (1 - smooth((t - RIP - .3) / .3))
			for _, s in { 1, -1 } do -- s = his right / left
				local name = s == 1 and 'Right' or 'Left'
				local leaf for _, q in S.leaves do if q.side == -s then leaf = q end end -- (he faces the locker: his right hand has the door on YOUR right)
				local k, goal, fingers, palm = 0, nil, -out, V(0, -1, 0)
				local f = s == 1 and f1 or f2
				if f > 0 then k = 1 goal = doorAt - right * (.55 * s) + V(0, (s == 1 and y1 or y2) - doorAt.Y, 0) + out * (.45 + 1.5 * (1 - f)) + V(0, .5 * (1 - f), 0) k = sat(f * 2.2) end
				if find > .001 and leaf then goal = edge(leaf, a, fy + 4.7 + .2 * s) + right * (.36 * s) k = math.max(k, find) fingers = V(0, 1, 0) - out * .2 + right * (.12 * s) palm = right * -s end
				if grab > 0 then goal = eye - right * (.8 * s) + V(0, -.25, 0) + out * (1.5 - 1.45 * grab) k = sat(grab * 2.4) fingers = -out end
				if goal and k > .001 then him:Arm(name, goal, (V(0, -1, 0) - right * (.9 * s) + out * .3).Unit, fingers, k, palm) end
			end
			him:Face({ grin = 1, stare = .5 }, smooth((t - .9) / .4) * (1 - grab))
			if ha > 0 or grab > 0 then him:Face({ grin = 1 - grab, stare = .4, roar = math.max(.34 * ha, .75 * grab) }, 1) end
			local head = him:Head()
			mouth.WorldPosition = head.Position
			local side = right * -1.5
			lp.CFrame = CFrame.new(head.Position - out * 1.7 + side + V(0, -.7, 0))
			l.Brightness = 1.7 * smooth(x / .1) + .5 * grab
			-- your eyes
			if mine then
				for p in S.hid do if p.Parent then p.LocalTransparencyModifier = 1 end end
				if not player:GetAttribute('EHMartyKillAt') or t < M.Pre then
					local jolt = 0
					for _, h in { { BANG1, .035 }, { BANG2, .07 }, { RIP, .09 } } do local y = t - h[1] if y > 0 then jolt += h[2] * math.exp(-y * 10) end end
					local home = P * V(0, 0, .35)
					local base = V(home.X, eye0.Position.Y, home.Z)
					local look = head.Position:Lerp(doorAt + V(0, 1.2, 0), 1 - smooth((t - 1.2) / .3))
					local p = base:Lerp(head.Position - out * 1.15 - V(0, .15, 0), grab * .75) - out * jolt * 2
					local w = smoother(t / .45)
					cam.CFrame = eye0:Lerp(CFrame.lookAt(p, look), w) * CFrame.Angles(math.rad(-22) * jolt, 0, math.rad(14) * jolt)
					cam.FieldOfView = S.fov + (62 - S.fov) * smooth((t - RIP) / .9) + 10 * grab
				end
			end
		end)
		if not ok then warn('[ElevatorHorror] F3 closet: ' .. tostring(err)) finish(S, true) return end
		once('stand', .05, t, function() Noise.Play('Joints', mouth, 1.3) end)
		once('b1', BANG1, t, function() metal(doorAt, 1.5, .8) if mine then Pulse.Kick(.8) end end)
		once('b2', BANG2, t, function() metal(doorAt, 2.2, .68) if mine then Pulse.Kick(1) end end)
		once('rip', RIP, t, function()
			metal(doorAt, 2.6, .58)
			Fear.Cue('metal', { id = 'rbxassetid://9114203990', at = doorAt, vol = 2.6, speed = .9, near = 16, life = 2.2, startAt = .2, muffle = false, exact = true })
		end)
		once('laugh', LAUGH, t, function() S.laugh = laugh(mouth) end)
		once('hush', HUSH, t, function() if S.laugh then S.laugh:Destroy() S.laugh = nil end if mine then Pulse.Kick(1) end end)
		once('grab', GRAB, t, function() Noise.Play('Inhale', mouth, 1.6) Fear.Cue('whoosh', { at = mouth, vol = 1.8, near = 12, life = 1.2, muffle = false }) end)
	end)
	return true
end
-- once a frame from the floor's client
local seen
function M.Step(floor)
	local at = floor:GetAttribute('MF3ClosetAt')
	if at == seen then return end
	seen = at
	if type(at) ~= 'number' then
		if now and now.floor and not player:GetAttribute('EHMartyKillAt') and workspace:GetServerTimeNow() - now.at < M.Pre - .1 then finish(now, true) end
		return
	end
	if workspace:GetServerTimeNow() - at > 1.2 then return end
	local id = floor:GetAttribute('MF3ClosetId')
	for _, m in CollectionService:GetTagged('BWHideSpot') do
		if m:IsDescendantOf(floor) and m:GetAttribute('HideId') == id then
			if M.Play(m, function() return workspace:GetServerTimeNow() - at end, floor:GetAttribute('MF3ClosetUserId') == player.UserId) and now then now.floor = floor now.at = at end
			return
		end
	end
end
return M
