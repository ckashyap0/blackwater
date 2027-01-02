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
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed = id, vol, speed or 1
	s.RollOffMinDistance, s.RollOffMaxDistance = 14, 180
	local a = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	a.WorldPosition = at
	s.Parent = a
	s:Play()
	game:GetService("Debris"):AddItem(a, seconds or 5)
end
------------------------------------------------------------------ the railing
local function rails(floor, off)
	local t0 = floor:GetAttribute("F2Scare") == "Rails" and floor:GetAttribute("F2ScareAt") or nil
	if t0 and S.railAt ~= t0 and now() - t0 < 1.5 then
		S.railAt = t0
		local at = floor:GetAttribute("F2ScareP")
		S.rails, S.railDir, S.railX = {}, at.Y, at.X
		for _, m in floor:GetDescendants() do
			if m.Name == "Rail" and m:IsA("Model") then
				local base = m:GetPivot()
				local d = (at.X - (base.X - off.X)) * at.Y -- how far it still has to come from here
				if d > -5 and d < 62 then
					table.insert(S.rails, { m = m, base = base, d = d, last = d < 4.1, k = 0 })
				end
			end
		end
		Noise.Play("Groan", V(at.X - at.Y * 58, 19, -62) + off, 1)
	end
	if not S.rails then
		return
	end
	local t = now() - S.railAt
	local front = 62 - 15 * t -- studs from you
	local alive = false
	for _, e in S.rails do
		local want
		if e.last then -- the piece you stand at: it goes down and stays down, and then lets go
			want = 1.5 * smooth((4 - front) / 6) * (1 - smooth((t - 6.1) / 0.18))
			alive = alive or t < 6.6
		else
			local q = e.d - front
			want = q > 0 and smooth(q / 5) * (1 - smooth((q - 9) / 12)) or 0
			alive = alive or q < 22
		end
		if want > 0.35 and not e.said then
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
		if math.abs(want - e.k) > 1e-3 then
			e.k = want
			e.m:PivotTo(e.base * CFrame.new(0, -0.2 * want, 0) * CFrame.Angles(math.rad(-8 * want), 0, math.rad(1.6 * want * S.railDir)))
		end
	end
	Fear.Near("F2", math.max(10, front), 0.4)
	if t > 6.1 and not S.railGone then
		S.railGone = true
		clip(Config.Sounds.splash, V(S.railX, 15, -66) + off, 1.3, 0.9)
		Noise.Duct(V(S.railX, 20, -62) + off, 0.9, 1.3)
	end
	if not alive then
		for _, e in S.rails do
			e.m:PivotTo(e.base)
		end
		S.rails, S.railGone = nil, nil
	end
end
------------------------------------------------------------------ the machines stop
local HUSH = 4.7
local function unmute()
	for s, v in S.muted or {} do
		if s.Parent then
			s.Volume = v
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
					s.Volume = 0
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
	if root and t >= S.stepAt and t < HUSH - 0.35 then
		S.step += 1
		S.stepAt = t + math.max(0.24, 0.52 - 0.035 * S.step)
		local k = math.clamp((t - 0.9) / (HUSH - 1.4), 0, 1)
		local p = root.Position - V(0, 3, 0) + back * (17 - 14.6 * k) + back:Cross(V(0, 1, 0)) * (S.step % 2 == 0 and 0.5 or -0.5)
		Noise.Step(p, 0.5 + 0.7 * k, 0.86)
		clip(Config.Sounds.lap, p, 0.35 + 0.4 * k, 1.7, 0.4)
		Fear.Near("F2hush", 30 - 22 * k, 0.6)
	end
	if t >= HUSH - 0.35 and not S.ear then
		S.ear = true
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
		if t > 1.9 or t < 0 then
			S.testAt = test
			for _, d in jar and jar:GetDescendants() or {} do
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = 1
				end
			end
			if t < 4 and jar then
				Noise.Play("Breath", jar:GetPivot().Position + V(0, 1, 0), 1.1)
				Fear.Kick(0.8)
			end
		elseif t > 0.9 and not S.failed then
			S.failed = true
			if jar then
				Noise.Play("Gurgle", jar:GetPivot().Position, 0.8)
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
	S = {}
end
return M
