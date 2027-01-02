--!nonstrict
-- HE SAW YOU GET IN (Dec 27, Ryan: 'if he sees you and you stay in it, he bangs open the door and grabs you'). Client only: every
-- screen plays it at the locker, the one inside sees it through their own eyes. The server (Floors.MartyF3:_ClosetCatch) stamps
-- MF3ClosetAt / MF3ClosetId / MF3ClosetUserId and keeps the player still for PRE seconds, then the shared catch (Utilities.MartyCatch)
-- takes over exactly where the grab ends. Every value is a function of the time alone: the same on every screen, at any frame rate.
-- (Dec 27, second pass, Ryan: 'very glitchy, not smooth, so unrealistic when he laughs ... dark white gray black ... insanely quick')
--   0.00  the light between the doors goes out: somebody is standing there. The colour goes with it
--   0.34  ONE blow, and both doors are gone (.13 s). Everything is black round him; only he is lit
--   0.34  he does not move at all. His face is a grin that does not change
--   0.62  he laughs, and the face still does not move: no bobbing, no jaw. Only his head goes over, slowly, and he comes nearer
--   1.70  the laugh is cut off in the middle. Nothing
--   1.80  both hands. 2.05 = PRE, the catch
-- No blood, no wounds, no flashing (one light-to-dark change).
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
local Mono = require(U.F3Mono)
local Fx = require(U.HorrorFx) -- (R110) the grab runs on into the scream: smear, dark, and he is heard first
local M = { Pre = 2.05 }
local RIP, LAUGH, HUSH, GRAB = .34, .62, 1.7, 1.8
-- (R87, Ryan: 'when I was under the table he looked insanely weird, make him look natural and then have him grab me') under a table: he goes down on one
-- knee like anybody who looks under a table, a hand on its edge; he sees you; that hand shoots in, shuts on the front of you, and drags you out
local DOWN, FOLD, REACH, HELD = .22, .82, 1.5, 1.66 -- starts to go down, for how long; the hand comes; it has you (then .39 s of being dragged)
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
	local p = h * V(-l.side * (l.wide + .12), 0, 0) -- (R77: the flat of his hand against the edge itself, never in the steel)
	return V(p.X, y, p.Z)
end
local function metal(at, vol, speed) Fear.Cue('metal', { id = 'rbxassetid://9126003568', at = at, vol = vol, speed = speed, near = 14, life = 2.4, muffle = false, exact = true }) end

local now -- the scene that is playing
local function finish(S, quick)
	if S.done then return end
	S.done = true
	if S.conn then S.conn:Disconnect() end
	if S.him then S.him:Destroy() end
	if S.light then S.light:Destroy() end
	if S.laugh then S.laugh() end
	if S.cam and not S.handed then Mono.Off(player:GetAttribute('EHMartyKillAt') and .12 or .5) end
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
-- (R112) the one it has is taken over by the scream (MartyCatch FLOW): the man he is copied from, and the letting go of it. Gives back the lamp, still lit
function M.Mine() return now and now.cam and now.him and now.him.model or nil end
function M.Hand()
	local S = now
	if not (S and S.cam) then return nil end
	local lamp = S.light
	S.light = nil S.handed = true
	finish(S)
	return lamp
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
	local him = F.New('S2')
	if not him then return false end
	local L = leaves(m)
	local S = { m = m, him = him, leaves = L, low = #L == 0, hid = {}, open = 0, fired = {} }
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
	S.conn = RunService.RenderStepped:Connect(function()
		local t = clock()
		if not m.Parent or t > M.Pre + (mine and .9 or .3) then finish(S) return end
		local ok, err = pcall(function()
			-- the doors: gone in .13 s, one soft rebound off the end of their hinges
			local x = t - RIP
			local a = 0
			if x > 0 then
				a = 86 * (1 - (1 - sat(x / .13)) ^ 3) -- (R77: 86, so the edges end up where his arms reach)
				if x > .13 then a -= 7 * math.sin(math.min((x - .13) / .5, 1) * math.pi) * (1 - sat((x - .13) / .5)) end
			end
			S.open = a
			swingTo(S.leaves, a)
			-- him: standing there before you know it, and then nearer. One slow line in, no steps, no bob
			local near = smoother((t - LAUGH) / (HUSH - LAUGH))
			local grab = S.low and smooth((t - HELD) / .3) or smooth((t - GRAB) / .17)
			local eye = mine and cam.CFrame.Position or P * V(0, 5.2, -.3)
			if S.low then eye = V(P.Position.X, fy + 3.05, P.Position.Z) end -- (R84: where the eyes under it are, not where the lens has got to)
			local at = feet0 + out * (.55 - 1.25 * near) - out * .55 * grab
			if S.low then
				-- one knee: his left foot stays where it is, the right one slides back, his hips come down between them, and his back and then his
				-- head follow. Feet, knees and hands are where things are; nothing slides and nothing is bent that does not bend
				local duck = sat((t - DOWN) / FOLD)
				local k = smoother(duck / .82)
				local bend = smoother((duck - .14) / .86)
				local drag = smooth(grab)
				local ground = V(P.Position.X, fy, P.Position.Z)
				him:Pose('S1') him.lift = -2.05 * k -- (after the pose: a pose starts from the ground again)
				him:Place(CFrame.lookAlong(ground + out * (5.35 + .35 * drag), -out))
				him:Turn('LowerTorso', 'X', -16 * bend):Turn('UpperTorso', 'X', -40 * bend + 9 * drag):Turn('UpperTorso', 'Z', 5 * bend)
				local stand = CFrame.lookAlong(Vector3.zero, -out)
				if not S.soles then S.soles = { Left = him:World('LeftFoot').Rotation, Right = him:World('RightFoot').Rotation } end
				local ankle = .37
				him:Leg('Left', ground + right * .74 + out * (5.35 - .95 * k) + V(0, ankle, 0), -out + V(0, .55, 0), S.soles.Left, 1)
				him:Leg('Right', ground - right * .7 + out * (5.35 + 1.72 * k) + V(0, ankle + .16 * k + .22 * math.sin(math.pi * k), 0), -out - V(0, .9 * k, 0) + V(0, .2, 0), (stand * CFrame.Angles(math.rad(-52 * k), 0, 0) * stand:Inverse()) * S.soles.Right, 1)
			else him:Pose('S2'):Place(CFrame.lookAlong(at, -out)) end
			local bow = -7 - 9 * near - 10 * grab
			if not S.low then him:Turn('LowerTorso', 'X', bow * .35):Turn('UpperTorso', 'X', bow * .65) end
			-- his head: straight at first. While he laughs it goes over, further than it should; it comes up straight for the grab
			local tilt = 38 * smoother((t - LAUGH + .06) / (HUSH - LAUGH)) * (1 - grab)
			him:Look(eye, S.low and smoother((t - DOWN - .3) / .55) or smooth(t / .2), S.low and 78 or 60, S.low and 13 * smoother((t - DOWN - FOLD * .6) / .5) * (1 - grab) or tilt)
			if S.low then
				-- his right hand has the edge of the table; the left one lies on his knee until it comes for you
				local ground = V(P.Position.X, fy, P.Position.Z)
				local hold = smoother((t - DOWN - .2) / .5)
				him:Arm('Right', ground + out * 2.35 - right * 1.35 + V(0, 4.62, 0), V(0, -.8, 0) - right * .7 + out * .3, (-out + V(0, .25, 0)).Unit, hold, V(0, -1, 0))
				local knee = him:World('LeftLowerLeg').Position + V(0, .34, 0) + out * .15
				local reach = smooth((t - REACH) / (HELD - REACH))
				local wrist = him:World('LeftHand').Position
				if reach <= 0 then him:Arm('Left', knee, V(0, -.3, 0) + right * 1 + out * .3, (-out - V(0, .45, 0)).Unit, smoother((t - DOWN - .3) / .5), V(0, -1, 0))
				else
					-- (on the front of your overalls, just under your chin; the other screens see it on your chest)
					local mineAt = mine and cam.CFrame * V(-.12, -.62, -1.02) or eye + out * .75 - V(0, .75, 0)
					local to = knee:Lerp(mineAt, reach) + V(0, .25 * math.sin(math.pi * reach), 0)
					him:Arm('Left', to, V(0, -1, 0) + right * .5, (mineAt - him:World('LeftUpperArm').Position).Unit, 1, V(0, -1, 0))
				end
			end
			for _, s in { 1, -1 } do -- s = his right / left
				local name = s == 1 and 'Right' or 'Left'
				local leaf for _, q in S.leaves do if q.side == -s then leaf = q end end -- (he faces the locker: his right hand has the door on YOUR right)
				-- (R77, Ryan: 'his hand went through the thing when I was in the locker') his palms are on the edges of the two doors from the moment
				-- they move, wherever the doors are, and he pulls himself in between them. Nothing of him is raised while they are shut
				local hold = smooth((x - .015) / .05) * (1 - smooth((near - .12) / .25)) -- (he lets go before he is past them)
				if hold > .001 and leaf then him:Arm(name, edge(leaf, a, fy + 4.6 + .25 * s), (V(0, -1, 0) - right * (.9 * s) + out * .3).Unit, (V(0, 1, 0) - right * (.25 * s)).Unit, hold, -out) end
				-- and then they are on their way to you, slowly, inside the opening, one a little ahead of the other
				local slow = S.low and 0 or smooth((near - (s == 1 and .2 or .38)) / .5) * (1 - grab)
				if slow > .001 and grab < 1 then him:Arm(name, eye - right * (.95 * s) + V(0, -.9 + .25 * s, 0) + out * (3.3 - 1 * near), (V(0, -1, 0) - right * (.6 * s)).Unit, (V(0, .55, 0) - out).Unit, slow, V(0, -1, 0)) end
				if grab > 0 and not S.low then him:Arm(name, eye - right * (.75 * s) + V(0, -.3, 0) + out * (1.4 - 1.35 * grab), (V(0, -1, 0) - right * (.9 * s) + out * .3).Unit, -out, sat(grab * 2), V(0, -1, 0)) end
			end
			if S.low then S.duck = sat((t - DOWN) / FOLD) end
			him:Face(S.low and { grin = .95 * smooth((t - DOWN - FOLD) / .35) * (1 - grab), stare = 1, roar = .85 * grab } or { grin = 1 - grab, stare = 1 - .5 * grab, roar = .8 * grab }, 1)
			local head = him:Head()
			mouth.WorldPosition = head.Position
			-- one lamp, low and to one side: half his face is white and the other half is gone
			lp.CFrame = CFrame.new(head.Position - out * (S.low and 1.9 or 1.5) + right * -1.2 + V(0, S.low and .9 or -.6, 0))
			l.Range = S.low and 9 or 7 l.Brightness = 2.6 * smooth(x / .06)
			-- your eyes
			if mine then
				for p in S.hid do if p.Parent then p.LocalTransparencyModifier = 1 end end
				if not player:GetAttribute('EHMartyKillAt') or t < M.Pre then
					Mono.Set(smooth(t / .2), .1 * smooth(t / .2)) -- (R112: it does not go dark any more: the scream grows out of this very picture)
					local jolt = x > 0 and .055 * math.exp(-x * 11) or 0
					local home = S.low and eye0.Position or P * V(0, 0, .35) -- (under a table your eyes stay at the edge of the sheet)
					local base = V(home.X, eye0.Position.Y, home.Z)
					local look = (S.low and V(P.Position.X, fy + 1.9, P.Position.Z) + out * 5 or doorAt + V(0, 1.2, 0)):Lerp(head.Position, S.low and smoother((t - DOWN - .25) / .6) or smooth((t - RIP + .06) / .16))
					local p = base:Lerp(head.Position - out * 1.2 - V(0, .15, 0), grab * .7) - out * jolt
					if S.low then
						-- a tug as it shuts, and then you are pulled out to him along the floor, down on your back
						local tug = .16 * math.sin(math.pi * sat((t - HELD) / .12))
						p = base + out * (1.75 * grab * grab + tug) - V(0, .55 * grab, 0)
					end
					cam.CFrame = eye0:Lerp(CFrame.lookAt(p, look), smoother(t / .3)) * CFrame.Angles(math.rad(-16) * jolt * 4, 0, S.low and math.rad(-9 * grab) or math.rad(8 * grab))
					if grab > 0 and player:GetAttribute('EHReduceMotion') ~= true then local n = t * 17 cam.CFrame *= CFrame.Angles(math.rad(1.6 * grab * math.noise(n, 3)), math.rad(1.6 * grab * math.noise(n, 9)), math.rad(2.4 * grab * math.noise(n, 15))) end
					cam.FieldOfView = S.fov + (52 - S.fov) * smoother((t - RIP) / (GRAB - RIP)) + (S.low and 9 or 20) * grab
				end
			end
		end)
		if not ok then warn('[ElevatorHorror] F3 closet: ' .. tostring(err)) finish(S, true) return end
		once('stand', .02, t, function() Noise.Play('Breath', mouth, 1.7, .8) end)
		once('rip', RIP, t, function()
			if S.low then if mine then Pulse.Kick(1) end return end
			metal(doorAt, 2.8, .55)
			Noise.Play('Slam', doorAt, 2.2)
			Fear.Cue('metal', { id = 'rbxassetid://9114203990', at = doorAt, vol = 2.6, speed = .9, near = 16, life = 2.2, startAt = .2, muffle = false, exact = true })
			if mine then Pulse.Kick(1) end
		end)
		if S.low then once('knee', DOWN + FOLD * .72, t, function() Noise.Limb(doorAt, 1.2, false) end) once('hand', DOWN + .45, t, function() Noise.Palm(doorAt + V(0, 2.4, 0), 1.2) end) once('has', HELD, t, function() Noise.Cloth(eye0.Position, 1.3, 1.1) Noise.Drag(eye0.Position - V(0, 2, 0), 1.2, 1.25) if mine then Pulse.Kick(1) end end) end
		if S.low then
			once('shoe', .2, t, function() Noise.Step(doorAt - V(0, 2, 0), 1.3, .9) end)
			once('joints', DOWN + .1, t, function() Noise.Play('Joints', mouth, 1.5) end)
			once('air', DOWN + FOLD + .1, t, function() Noise.Play('Breath', mouth, 2) end)
		else once('laugh', LAUGH, t, function() S.laugh = Noise.Laugh(mouth, 1, 3) end) end
		once('hush', HUSH, t, function() if S.laugh then S.laugh() S.laugh = nil end end)
		if mine then
			once('fx', S.low and HELD or GRAB, t, function() Fx.Grab() Fx.Dust(feet0, .6) end)
		end
		once('grab', S.low and REACH or GRAB, t, function() Noise.Play(S.low and 'Shriek' or 'Inhale', mouth, 1.8) Fear.Cue('whoosh', { at = mouth, vol = 1.8, near = 12, life = 1.2, muffle = false }) end)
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
	if workspace:GetServerTimeNow() - at > .9 then return end
	local id = floor:GetAttribute('MF3ClosetId')
	for _, m in CollectionService:GetTagged('BWHideSpot') do
		if m:IsDescendantOf(floor) and m:GetAttribute('HideId') == id then
			if M.Play(m, function() return workspace:GetServerTimeNow() - at end, floor:GetAttribute('MF3ClosetUserId') == player.UserId) and now then now.floor = floor now.at = at end
			return
		end
	end
end
return M
