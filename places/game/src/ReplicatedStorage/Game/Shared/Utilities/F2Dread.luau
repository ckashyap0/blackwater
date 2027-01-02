--!nonstrict
-- FLOOR 2 WITHOUT HIM (R105, Ryan: 'make everything scarier'). What you never see is the worst of it. Client only; ClearwellController runs it.
--   Rails    (F2Scare = 'Rails') something heavy goes along under the gallery: the railing bends, piece after piece, up to you, and stops there
--   Hush     (HushAt) the third pump: every machine stops at once. Wet steps come up behind you. Then the pumps are back
--   Trip     (TripAt) the last breaker throws itself out: the tank is dark, and there is something on the roof
--   Test     (TestedAt) the lamps in the pump hall fail; when they are back, the samples are gone
--   the tank by itself: a splash far off, knocks that come along under the floor, a groan in the roof, a lamp that thinks about it
-- Dread.Dark(group, x, z) -> how much of a lamp is left (0..1); the controller asks for every lamp.
local Players = game:GetService("Players")
local Shared = game.ReplicatedStorage.Game.Shared
local Config = require(Shared.Config.Level2)
local Noise = require(Shared.Utilities.MartyNoise)
local Fear = require(Shared.Utilities.FearPulse)
local FX = require(Shared.Utilities.SetPieceFX)
local Refs = require(Shared.Utilities.FloorRefs)
local Fade = require(Shared.Utilities.F2Sound)
local player = Players.LocalPlayer
local M = {}
local S = {}
local V = Vector3.new
local function now()
	return workspace:GetServerTimeNow()
end
local function smooth(u)
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
local function myRoot()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
local function clip(id, at, vol, speed, seconds)
	Fade.One(id, at, vol, speed, { near = 14, far = 180, len = seconds })
end
------------------------------------------------------------------ the railing
local function rails(floor, off)
	local t0 = floor:GetAttribute("F2Scare") == "Rails" and floor:GetAttribute("F2ScareAt") or nil
	if t0 and S.railAt ~= t0 and now() - t0 < 1.5 then
		S.railAt = t0
		local at = floor:GetAttribute("F2ScareP")
		S.rails, S.railDir, S.railX = {}, at.Y, at.X
		for _, m in floor:GetDescendants() do
			if (m.Name == "Handrail" or m.Name == "Rail") and m:IsA("Model") then -- (R108: the pieces have been called Handrail since R106, so this never bent anything)
				local base = m:GetPivot()
				local d = (at.X - (base.X - off.X)) * at.Y -- how far it still has to come from here
				if d > -6.1 and d < 56 then
					table.insert(S.rails, { m = m, base = base, d = d, last = d < 6.05, k = 0 })
				end
			end
		end
		Noise.Play("Groan", V(at.X - at.Y * 58, 19, -62) + off, 1)
	end
	if not S.rails then
		return
	end
	local t = now() - S.railAt
	local front = 56 - 21 * t -- studs from you
	-- (R108) and while you crank: wet fingers close on the bar, one hand after the other, nearer to yours each time. There is nobody on the other side
	S.marks = S.marks or {}
	local wants = t > 1.5 and math.min(math.floor((t - 1.5) / 0.42) + 1, 5) or 0
	if #S.marks < wants then
		local i = #S.marks + 1
		local kit = Refs.Find(floor, "FingerMarks")
		local part = kit and kit:FindFirstChildWhichIsA("BasePart", true)
		if part then
			local q = part:Clone()
			q.Size *= V(0.85, 0.6, 0.6)
			q.Material, q.Color = Enum.Material.SmoothPlastic, Color3.fromRGB(58, 56, 34)
			q:SetAttribute("X", S.railX + off.X - S.railDir * (9.2 - 1.75 * i))
			q.CFrame = CFrame.new(q:GetAttribute("X"), off.Y + 23.58, off.Z - 61.9)
			q.Transparency = 0.3
			q.Parent = workspace
			table.insert(S.marks, q)
			Noise.Palm(q.Position, 1 + 0.2 * i, 0.8)
			FX.Burst(q, "Drip", 2.5, { Rate = 7 })
		else
			table.insert(S.marks, false)
		end
	end
	local let = 1 - smooth((t - 4.3) / 0.16)
	-- how far over the bar leans at a place d studs from you (radians)
	local function lean(d)
		local q = d - front
		if q <= 0 then
			return 0
		end
		return math.rad(8.5) * smooth(q / 9) * (d < 7 and 1 or 0.45 + 0.55 * (1 - smooth((q - 9) / 15))) * let
	end
	local alive = t < 4.6
	for _, e in S.rails do
		local a, b = lean(e.d + 6.05), lean(e.d - 6.05)
		local k = (a + b) / 2
		if k > 0.03 and not e.said then
			e.said = true
			Noise.Duct(e.base.Position, e.last and 1.3 or 0.8, e.last and 0.7 or 0.95)
			if math.random() < 0.5 then
				Noise.Limb(e.base.Position - V(0, 1.4, 0), 0.8, true, false)
			end
			if e.last then
				Fear.Kick(0.85)
				Noise.Play("Breath", e.base.Position - V(0, 1.5, 0), 1)
			end
		end
		if math.abs(k - e.k) + math.abs(a - b - (e.w or 0)) > 1e-4 then
			e.k, e.w = k, a - b
			-- hinged at its feet; the yaw takes the difference between its two ends
			local yaw = (a - b) * 4.2 / 12.1 * S.railDir
			e.m:PivotTo(CFrame.new(e.base.Position - V(0, 2.2, 0)) * CFrame.Angles(0, -yaw, 0) * CFrame.Angles(-k, 0, 0) * CFrame.new(0, 2.2, 0) * e.base.Rotation)
		end
	end
	for _, q in S.marks or {} do -- (the wet goes with the bar)
		if q then
			local x = q:GetAttribute("X")
			local k = lean((S.railX + off.X - x) * S.railDir)
			q.CFrame = CFrame.new(x, off.Y + 19.3 + 4.28 * math.cos(k), off.Z - 61.9 - 4.28 * math.sin(k)) * CFrame.Angles(-k, S.railDir < 0 and math.pi or 0, 0)
		end
	end
	Fear.Near("F2", math.max(10, front), 0.4)
	if t > 4.3 and not S.railGone then
		S.railGone = true
		clip(Config.Sounds.splash, V(S.railX, 15, -66) + off, 1.3, 0.9)
		Noise.Duct(V(S.railX, 20, -62) + off, 0.9, 1.3)
	end
	if not alive then
		for _, e in S.rails do
			e.m:PivotTo(e.base)
		end
		S.rails, S.railGone = nil, nil
		local left = S.marks
		S.marks = nil
		task.delay(6, function() -- (they dry)
			for _, q in left or {} do
				if q then
					game:GetService("TweenService"):Create(q, TweenInfo.new(5), { Transparency = 1 }):Play()
					game:GetService("Debris"):AddItem(q, 5.2)
				end
			end
		end)
	end
end
------------------------------------------------------------------ the machines stop
local HUSH = 4.7
local function unmute()
	for s, v in S.muted or {} do
		if s.Parent then
			Fade.To(s, v, 1.6) -- (R109: the machines come up again, they are not switched on)
		end
	end
	S.muted = nil
end
local function hush(floor)
	local at = floor:GetAttribute("HushAt")
	if not at then
		return
	end
	local t = now() - at
	if t > 0 and t < HUSH and S.hushAt ~= at and t < 1.5 then
		S.hushAt = at
		S.muted = {}
		for _, root in { workspace, game:GetService("SoundService") } do
			for _, s in root:GetDescendants() do
				if s:IsA("Sound") and s.Playing and s.Looped and not s:GetAttribute("Fear") then
					S.muted[s] = s.Volume
					Fade.To(s, 0, 0.45)
				end
			end
		end
		S.step, S.stepAt = 0, t + 0.9
	end
	if not S.muted then
		return
	end
	local cam = workspace.CurrentCamera.CFrame
	local back = V(-cam.LookVector.X, 0, -cam.LookVector.Z)
	back = back.Magnitude > 0.05 and back.Unit or V(0, 0, 1)
	local root = myRoot()
	if root and t >= S.stepAt and t < HUSH - 1.25 then
		S.step += 1
		-- (R108: he does not walk up to you. He runs, and stops inches from your neck)
		S.stepAt = t + math.max(0.15, 0.3 - 0.012 * S.step)
		local k = math.clamp((t - 0.9) / (HUSH - 2.2), 0, 1)
		local p = root.Position - V(0, 3, 0) + back * (30 - 28.6 * k * k) + back:Cross(V(0, 1, 0)) * (S.step % 2 == 0 and 0.5 or -0.5)
		Noise.Step(p, 0.5 + 0.7 * k, 0.86)
		clip(Config.Sounds.lap, p, 0.35 + 0.4 * k, 1.7, 0.4)
		Fear.Near("F2hush", 30 - 22 * k, 0.6)
	end
	if t >= HUSH - 0.95 and not S.ear then
		S.ear = true
		Noise.Play("Breath", root and root.Position + back * 1.1 + V(0, 1.7, 0), 1.6, 0.9)
	elseif t >= HUSH - 0.35 and not S.ear2 then
		S.ear2 = true
		Noise.Play("Inhale", root and root.Position + back * 1.4 + V(0, 1.6, 0), 1)
	end
	if t >= HUSH then
		unmute()
		Fear.Kick(0.7)
	end
end
------------------------------------------------------------------ the breaker, the samples
local function marks(floor)
	local trip = floor:GetAttribute("TripAt")
	if trip and S.tripAt ~= trip and now() - trip < 2 then
		S.tripAt = trip
		local b = floor:FindFirstChild("BreakerSpark", true)
		if b then
			FX.Burst(b, "Spray", 0.5, { Rate = 160 })
			clip(Config.Sounds.clunk, b.Position, 1.2, 0.6)
			clip(Config.Sounds.smash, b.Position, 0.7, 0.6)
		end
		Fear.Kick(0.6)
	end
	local test = floor:GetAttribute("TestedAt")
	if test and S.testAt ~= test then
		local t = now() - test
		local jar = floor:FindFirstChild("TesterVials", true)
		local root = myRoot()
		if t < 0 or t > 6 then
			S.testAt = test
		end
		if t > 0.7 and not S.failed then
			S.failed = true
			if jar then
				Noise.Play("Gurgle", jar:GetPivot().Position, 0.7)
			end
		end
		-- (R108) in the dark, right behind your ear
		if t > 1.35 and not S.smashed then
			S.smashed = true
			local cam = workspace.CurrentCamera.CFrame
			local ear = cam.Position - cam.LookVector * 1.6 + cam.RightVector * 0.9
			if t < 4 and root and jar and (root.Position - jar:GetPivot().Position).Magnitude < 45 then
				clip(Config.Sounds.smash, ear, 1.6, 1.25)
				Noise.Play("Breath", ear, 1.3)
				Fear.Kick(1)
				FX.Shake(0.14, 0.3)
			end
			for _, d in jar and jar:GetDescendants() or {} do
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = 1
				end
			end
			local sh = Refs.Find(floor, "VialShards")
			for _, d in sh and sh:GetDescendants() or {} do
				if d:IsA("BasePart") then
					d.Transparency = 0.4
				end
			end
		end
		-- and the wet prints of two hands and what follows them, from the bench to the pump that is third
		local pump = Refs.Find(floor, "Pump" .. tostring(floor:GetAttribute("ThirdPump") or 3))
		local print_ = Refs.Find(floor, "SkyPrint")
		print_ = print_ and print_:FindFirstChildWhichIsA("BasePart", true)
		if pump and print_ and jar then
			S.prints = S.prints or {}
			local off = Refs.Find(floor, "ElevatorDock").Position - V(0, 20, -8)
			local from, to = V(-21.9, 2.33, -322.5), V(pump.Position.X - off.X, 2.33, pump.Position.Z - off.Z + 3.4)
			local n = math.clamp(math.floor((to - from).Magnitude / 2.3), 5, 22)
			local want = t > 1.6 and math.min(math.floor((t - 1.6) / 0.15) + 1, n) or 0
			while #S.prints < want do
				local i = #S.prints + 1
				local way = (to - from).Unit
				local s = i % 2 == 0 and 1 or -1
				local p = from:Lerp(to, i / n) + way:Cross(V(0, 1, 0)) * (0.85 * s)
				local q = print_:Clone()
				q.Size = V(1.45, 0.014, 2.4)
				q.Color, q.Transparency = Color3.fromRGB(8, 10, 10), 0.08
				q.CFrame = CFrame.lookAlong(p + off, -way) * CFrame.Angles(0, 0.18 * s, 0) * CFrame.Angles(0, 0, math.pi)
				q.Parent = workspace
				table.insert(S.prints, q)
				Noise.Palm(q.Position, 1.1 - 0.4 * i / n, 0.8)
			end
		end
	end
end
------------------------------------------------------------------ the tank by itself
local function ambience(floor, off, level, quiet)
	local c = os.clock()
	S.next = S.next or c + 14
	if quiet then
		S.next = math.max(S.next, c + 9)
		return
	end
	local root = myRoot()
	if c < S.next or not root or root.Position.Z - off.Z > -50 then
		return
	end
	S.next = c + 17 + math.random() * 22
	local kinds = { "splash", "knock", "groan", "lamp", "far", "wet" }
	local pick
	repeat
		pick = kinds[math.random(1, #kinds)]
	until pick ~= S.last
	S.last = pick
	local me = root.Position - off
	local a = math.random() * math.pi * 2
	local far = V(math.clamp(me.X + math.cos(a) * 80, -140, 140), 2.2, math.clamp(me.Z + math.sin(a) * 80, -300, -70))
	if pick == "splash" then
		clip(Config.Sounds.splash, V(far.X, level - off.Y, far.Z) + off, 0.8, 0.8 + math.random() * 0.2)
	elseif pick == "knock" then
		-- along under the floor, toward you, and then not
		local from = V(me.X + math.cos(a) * 46, 1, me.Z + math.sin(a) * 46)
		for i = 0, 4 do
			task.delay(i * 0.62, function()
				if S.on then
					Noise.Play("Knock", from:Lerp(V(me.X, 1, me.Z), i / 5) + off, 0.5 + 0.12 * i, 0.85)
				end
			end)
		end
	elseif pick == "groan" then
		Noise.Play("Groan", V(far.X, 37, far.Z) + off, 0.9)
	elseif pick == "far" then
		Noise.Play("Far", far + off, 0.8)
	elseif pick == "wet" then
		-- hands on the roof, over there, quick, and then none
		for i = 0, 5 do
			task.delay(i * 0.17, function()
				if S.on then
					Noise.Limb(V(far.X * 0.5 + me.X * 0.5 + i * 2.6, 37.5, far.Z * 0.5 + me.Z * 0.5) + off, 0.9, true, true)
				end
			end)
		end
	else
		S.dim = { x = me.X, z = me.Z, at = c }
		Noise.Play("Gone", V(me.X, 14, me.Z - 10) + off, 0.35)
	end
end
------------------------------------------------------------------ the lamps ask
function M.Lamp(group, x, z, hunter)
	if S.tripAt then
		local t = now() - S.tripAt
		if t < 4.6 and group ~= "Chlor" and group ~= "Pump" then
			return 0
		end
	end
	if group == "Pump" and S.failed then
		local t = now() - (S.floor:GetAttribute("TestedAt") or 0)
		if t > 0.9 and t < 2.3 then
			return 0
		end
	end
	-- (R108) the second hunt: every lamp of the hall is dying
	if S.floor and S.floor:GetAttribute("F2Mode") == "Under" and group ~= "Chlor" and group ~= "Pump" then
		local c = os.clock()
		local k = math.noise(c * 1.9, x * 0.13, z * 0.17)
		if k > 0.18 then
			return 0.03
		end
		return hunter and (x - hunter.X) ^ 2 + (z - hunter.Z) ^ 2 < 24 * 24 and 0.05 or 0.42 + 0.2 * k
	end
	local dip = S.dips
	if dip then
		local t = os.clock() - dip.at
		if t > dip.len then
			S.dips = nil
		elseif (x - dip.x) ^ 2 + (z - dip.z) ^ 2 < dip.r * dip.r then
			return math.noise(t * 9, x) > 0.05 and 0.6 or 0.02
		end
	end
	-- it is darker where he is
	if hunter and (x - hunter.X) ^ 2 + (z - hunter.Z) ^ 2 < 26 * 26 then
		return 0.08
	end
	local d = S.dim
	if d then
		local t = os.clock() - d.at
		if t > 2.6 then
			S.dim = nil
		elseif (x - d.x) ^ 2 + (z - d.z) ^ 2 < 40 * 40 then
			return (t < 0.5 or t > 0.9 and t < 2.2) and 0.05 or 0.7
		end
	end
	return 1
end
-- (R108) the lamps round a place go down and come back in stutters
function M.Dip(x, z, r, seconds)
	S.dips = { x = x, z = z, r = r, at = os.clock(), len = seconds }
end
-- quiet = he is about (a hunt, a set piece): the tank keeps its mouth shut
function M.Step(floor, off, level, quiet)
	if S.floor ~= floor then
		M.Clear()
		S.floor = floor
		S.on = true
	end
	rails(floor, off)
	hush(floor)
	marks(floor)
	local st = floor:GetAttribute("Stage")
	if st ~= "Arrival" and st ~= "Door" and st ~= "Lift" then
		ambience(floor, off, level, quiet or S.rails ~= nil or S.muted ~= nil)
	end
end
function M.Clear()
	unmute()
	for _, e in S.rails or {} do
		if e.m.Parent then
			e.m:PivotTo(e.base)
		end
	end
	for _, list in { S.marks or {}, S.prints or {} } do
		for _, q in list do
			if q then
				q:Destroy()
			end
		end
	end
	S = {}
end
return M
