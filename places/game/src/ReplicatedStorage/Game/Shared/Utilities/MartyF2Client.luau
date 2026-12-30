--!nonstrict
-- MARTY ON FLOOR 2, drawn on this player's screen (R101; R102: every movement again, Ryan: 'fix any weird looking animations').
-- The server only says where he is (Floors.MartyF2).
--   Mole / Hunt   (R104) up out of one pool after another, each one closer; then he runs you down on all fours
--                 (R105) on all fours he is Utilities.SpiderGait: real hands and feet on real points, nothing slides
--   the scares    (R104) the set pieces of Utilities.F2Scares: off the walls, the pillars, the roof
--   the passer-by after the first drain valve, somebody walks past under the full tank and turns his head
--   the shower    the chlorine room goes dark; the shower is running, and he stands in it with his back to you
--   the watcher   the tank fills; from the stairs you see him stand under the surface, looking up
--   Rise / Come   his head comes up out of the black water, nearer with every turn of the door's wheel; then he wades after you
-- HOW HE MOVES: he is never put anywhere, he goes there. One mover (go) follows the server's point, his heading is the way he
-- really moves and his legs turn by the studs he really covered, so his feet do not skate and corners are round. Every change of
-- pose starts from the pose he is in (pose), his head turns at a speed a neck has (look), and he comes and goes in a short fade.
-- His mouth stays shut on this floor except in the catch itself (Utilities.MartyCatch).
local Players = game:GetService("Players")
local Shared = game.ReplicatedStorage.Game.Shared
local Config = require(Shared.Config.Level2)
local Figure = require(Shared.Utilities.F3Figure)
local Fear = require(Shared.Utilities.FearPulse)
local Noise = require(Shared.Utilities.MartyNoise)
local Steps = require(Shared.Utilities.MartyRunSteps)
local Scares = require(Shared.Utilities.F2Scares)
local Gait = require(Shared.Utilities.SpiderGait)
local FX = require(Shared.Utilities.SetPieceFX)
local player = Players.LocalPlayer
local M = {}
local STUDIO = game:GetService("RunService"):IsStudio()
local DOWN, UP, NORTH = Vector3.new(0, -1, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)
local fig, lampPart, light, skin, gait = nil, nil, nil, nil, nil
local S = {}
local floorNow = nil

local function now()
	return workspace:GetServerTimeNow()
end
local function smooth(u)
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
local function toward(a, b, rate, dt)
	return a + (b - a) * (1 - math.exp(-dt * rate))
end
local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end
local function myRoot()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
local function frame(at, up, look)
	look = (look - up * look:Dot(up)).Unit
	return CFrame.fromMatrix(at, look:Cross(up), up, -look)
end
local eyes -- (two points of light: glints)
local EYE = Vector3.new(0.135, 0.476, -0.545) -- from the head's joint to an eye
local function get()
	if not fig then
		fig = Figure.New("S1")
		if not fig then
			return nil
		end
		gait = Gait.New(fig)
		skin = {}
		for _, d in fig.model:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				table.insert(skin, d)
			end
		end
		lampPart = Instance.new("Part")
		lampPart.Name = "MartyF2Light"
		lampPart.Size = Vector3.one * 0.2
		lampPart.Transparency = 1
		lampPart.Anchored = true
		lampPart.CanCollide = false
		lampPart.CanQuery = false
		lampPart.CanTouch = false
		light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(176, 208, 204)
		light.Shadows = false
		light.Parent = lampPart
	end
	return fig
end
-- how much of him is there (0..1). A rig that has just arrived is drawn once in its rest pose, so the first frames stay unseen
local function alpha(k)
	S.frames = (S.frames or 0) + 1
	if S.frames < 5 then
		k = 0
	end
	if k ~= S.drawn or S.frames < 8 then
		S.drawn = k
		for _, d in skin do
			d.LocalTransparencyModifier = 1 - k
		end
	end
	light.Brightness = (S.bright or 0) * k
end
local function hide()
	if fig and fig.shown then
		fig:Show(false)
	end
	if lampPart then
		lampPart.Parent = nil
	end
	for _, p in eyes or {} do
		p.Parent = nil
	end
	if gait then
		gait:Reset()
	end
	S.a, S.frames, S.drawn = 0, 0, nil
	M.At = nil
	S.p, S.dir, S.vel, S.y, S.kind, S.from, S.lk = nil, nil, nil, nil, nil, nil, nil
end
-- stand him in frame cf, a little light on his front so he can be read against the dark
local function show(cf, bright, range, placed)
	S.cf = cf
	if not placed then
		fig:Place(cf)
	end
	S.bright = (bright or 0.9) * (S.lit or 1)
	light.Range = range or 11
	lampPart.CFrame = CFrame.new(cf.Position + cf.UpVector * 4.6 + cf.LookVector * 3.2)
	lampPart.Parent = workspace
	fig:Show(true)
end
-- a new kind of movement starts from the pose he is in
local function pose(kind, dt, seconds, apply)
	if S.kind ~= kind then
		S.from = S.kind and fig:Keep() or nil
		S.kind, S.fk = kind, 0
	end
	apply()
	if S.from then
		S.fk += dt / seconds
		if S.fk >= 1 then
			S.from = nil
		else
			fig:From(S.from, smooth(S.fk))
		end
	end
end
-- go to where he should be; returns where he is, the way he faces, and true on the frame a foot lands
local function go(want, dt, face)
	want = flat(want)
	local was = S.p or want
	local p = was:Lerp(want, 1 - math.exp(-dt * 5))
	S.p = p
	local moved = p - was
	S.vel = toward(S.vel or 0, moved.Magnitude / math.max(dt, 1e-3), 8, dt)
	local walking = S.vel > 0.9
	local dir = face or (S.vel > 0.6 and moved.Magnitude > 1e-4 and moved.Unit) or S.dir or Vector3.new(0, 0, 1)
	if S.dir then
		-- (a turn has a top speed, and never goes through his own back in one frame)
		local a = math.atan2(S.dir:Cross(dir).Y, S.dir:Dot(dir))
		local step = math.clamp(a * (1 - math.exp(-dt * 6)), -dt * 4.2, dt * 4.2)
		dir = CFrame.fromAxisAngle(UP, step):VectorToWorldSpace(S.dir).Unit
	end
	S.dir = dir
	local foot = false
	if walking then
		local before = S.phase or 0
		S.phase = before + moved.Magnitude / math.max(Figure.GaitStride(S.vel), 1)
		foot = Steps.Contact(before, S.phase)
		pose("walk", dt, 0.4, function()
			fig:Gait(S.phase, S.vel)
		end)
	else
		pose("stand", dt, 0.55, function()
			fig:Pose("S1")
		end)
	end
	return p, dir, foot
end
-- (R106) his eyes catch what light there is: from far off, two dull points in the dark, and nothing else of him. They go out as he comes near
-- enough to be seen, and when he looks away from you
local function glints(at)
	local head = fig:Head()
	local to = at - head.Position
	local d = to.Magnitude
	local facing = head.LookVector:Dot(to.Unit)
	local k = math.clamp((d - 15) / 12, 0, 1) * math.clamp((facing - 0.35) / 0.3, 0, 1) * (S.drawn or 0)
	if not eyes then
		eyes = {}
		for i = 1, 2 do
			local p = Instance.new("Part")
			p.Name, p.Shape, p.Material = "MartyF2Eye", Enum.PartType.Ball, Enum.Material.Neon
			p.Color = Color3.fromRGB(196, 206, 190)
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			eyes[i] = p
		end
	end
	-- (a blink now and then; never both the same as last time)
	local c = os.clock()
	if c > (S.blinkAt or 0) then
		S.blinkAt = c + 2.2 + math.random() * 5
		S.blink = c + 0.13
	end
	if c < (S.blink or 0) then
		k = 0
	end
	for i, p in eyes do
		local s = i == 1 and -1 or 1
		p.Size = Vector3.one * math.clamp(d * 0.0032, 0.09, 0.3)
		p.CFrame = CFrame.new((head * CFrame.new(EYE.X * s, EYE.Y, EYE.Z)).Position)
		p.Transparency = 1 - 0.85 * k
		p.Parent = k > 0.02 and workspace or nil
	end
end
local function look(at, k, dt)
	S.lk = toward(S.lk or 0, k, 3.2, dt)
	if S.lk > 0.01 then
		fig:Look(at, S.lk, 62, S.kind == "spider" and S.twist or 0)
	end
	glints(at)
	fig:Face({ stare = 0.7, smirk = 0.8 }, 1)
end
-- where he is while he hunts: the lamps near him go down (ClearwellController)
M.At = nil
-- light and foam where his body goes through the surface (ClearwellController draws the foam at M.Wade)
M.Wade = nil

local function leg(floor, off)
	local a, b = floor:GetAttribute("F2From"), floor:GetAttribute("F2To")
	if typeof(a) ~= "Vector3" or typeof(b) ~= "Vector3" then
		return nil
	end
	local dur = math.max(floor:GetAttribute("F2Dur") or 1, 0.05)
	local u = math.clamp((now() - (floor:GetAttribute("F2At") or 0)) / dur, 0, 1)
	return a:Lerp(b, u) + off, u
end

------------------------------------------------------------------ (R104) the hunt
local SPLASH = Config.Sounds.splash
local function splash(at, big)
	local a = Instance.new("Attachment")
	a.Name = "ClearwellSplash"
	a.Parent = workspace.Terrain
	a.WorldPosition = at
	FX.Burst(a, "Spray", big and 0.35 or 0.16, { Rate = big and 150 or 70, Speed = NumberRange.new(big and 14 or 8, big and 24 or 13), SpreadAngle = Vector2.new(38, 38), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -48, 0) })
	local q = Instance.new("Sound")
	q.SoundId = SPLASH
	q.Volume = big and 1.5 or 0.55
	q.PlaybackSpeed = (big and 0.95 or 1.45) * (0.94 + math.random() * 0.12)
	q.RollOffMinDistance, q.RollOffMaxDistance = big and 26 or 12, big and 260 or 90
	q.Parent = a
	q:Play()
	game:GetService("Debris"):AddItem(a, 5)
end
M.Splash = splash
local function inPool(x, z)
	local Pools = require(script.Parent.Parent.Config.Level2).NoPool
	if Pools[(math.floor(x / 24 + 0.5) * 24) .. "," .. (math.floor((z + 88) / 24 + 0.5) * 24 - 88)] then
		return false
	end
	return math.abs(x) < 129 and z < -79 and z > -289 and math.abs((x + 12) % 24 - 12) < 9 and math.abs((z + 100) % 24 - 12) < 9
end
-- a big word, once: what to do now (StarterGui.ClearwellWord)
local function word(text)
	local pg = player:FindFirstChild("PlayerGui")
	local g = pg and pg:FindFirstChild("ClearwellWord")
	local l = g and g:FindFirstChild("Word")
	if not l then
		return
	end
	g.Enabled = true
	l.Text = text
	l.TextTransparency, l.TextStrokeTransparency = 0, 0.35
	game:GetService("TweenService"):Create(l, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 1.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Noise.Play("Alarm", nil, 0.8)
end
-- his body on all fours. at = under his chest, on the surface; up = out of the surface; vel = how he really moves. One sound for each hand and foot
-- that lands. o: air, round, grip, low (Utilities.SpiderGait)
local function spider(dt, at, up, look, vel, o)
	o = o or {}
	if S.kind ~= "spider" then
		S.from = S.kind and fig:Keep() or nil
		S.kind, S.fk = "spider", 0
	end
	o.pos, o.up, o.look, o.vel = at, up, look, vel
	local down = gait:Step(dt, o)
	-- (R106) the neck is wrong: it snaps over to one side, holds, and snaps back. Never twice at the same beat
	local c = os.clock()
	if o.still then
		S.tw, S.twNext = S.tw or 0, c + 0.6 -- (a statue)
	elseif c > (S.twNext or 0) then
		local was = S.tw or 0
		S.tw = was ~= 0 and math.random() < 0.6 and 0 or (math.random() < 0.5 and -1 or 1) * (26 + math.random() * 30)
		S.twNext = c + (S.tw == 0 and 0.5 + math.random() * 1.3 or 0.16 + math.random() * 0.75)
		local r = myRoot()
		if S.tw ~= was and r and (r.Position - at).Magnitude < 46 then
			Noise.Limb(at + up * 2, 0.55, true, false)
		end
	end
	S.twist = toward(S.twist or 0, S.tw or 0, 34, dt)
	if S.from then
		S.fk += dt / 0.14
		if S.fk >= 1 then
			S.from = nil
		else
			fig:From(S.from, smooth(S.fk))
		end
	end
	local root = myRoot()
	for _, c in down do
		local d = root and (root.Position - c.pos).Magnitude or 99
		if d < 130 then
			Noise.Limb(c.pos, (0.3 + 0.75 * math.clamp(1 - d / 80, 0, 1)) * (o.loud or 1), c.hand, false)
		end
		if o.landed then
			o.landed(c)
		end
	end
	return down
end
-- the stroke itself (SpiderGait.Swim), from whatever pose he is in
local function swim(dt, at, up, dir, speed)
	pose("swim", dt, 0.22, function()
		gait:Swim(dt, { pos = at, up = up, look = dir, speed = speed })
	end)
end
-- up out of a pool at its rim: both hands slam down on the concrete, he hauls himself up and looks for you, and goes under again
local function mole(floor, off, eye, dt)
	local at, t0 = floor:GetAttribute("F2Pop"), floor:GetAttribute("F2PopAt")
	local root = myRoot()
	if typeof(at) ~= "Vector3" or not t0 or t0 < (floor:GetAttribute("F2MoleAt") or 0) or not root then
		return false
	end
	local rim = floor:GetAttribute("F2PopRim") or Vector3.new(0, 0, 1) -- (the way from the pool to its rim)
	at += off
	local t = STUDIO and floor:GetAttribute("F2Freeze") or now() - t0
	local n = floor:GetAttribute("F2PopN") or 1
	if S.popAt ~= t0 then
		hide() -- (he is under the water between two pools)
		S.popAt, S.p = t0, at
		S.sunk, S.up2 = false, false
		splash(at, true)
		Fear.Kick(0.45 + 0.15 * n)
	end
	local d = flat(root.Position - at)
	Fear.Near("F2", math.max(12, d.Magnitude * 0.7), 0.5)
	M.At = at
	local up = Config.Hunt.PopUp
	if t > up + 0.5 then
		return false
	end
	if t > 0.12 and not S.up2 then
		S.up2 = true
		Noise.Play(n == 3 and "Shriek" or "Come", at + Vector3.new(0, 3, 0), 0.7 + 0.2 * n)
	end
	local k = smooth(t / 0.24) * (1 - smooth((t - up) / 0.3))
	local tilt = math.rad(38 + 10 * k)
	local side = UP:Cross(rim)
	local edge = at + rim * 2.15
	local body = at + rim * (-1.5 + 0.9 * k) + Vector3.new(0, -7.6 + 5.7 * k, 0)
	spider(dt, body, UP * math.cos(tilt) - rim * math.sin(tilt), rim * math.cos(tilt) + UP * math.sin(tilt), Vector3.zero, {
		air = 0.6,
		loud = 1.5,
		grip = t < up + 0.06 and { Left = edge + side * 1.75, Right = edge - side * 1.6 + rim * 0.35, n = UP } or nil,
	})
	show(CFrame.new(body), 2, 17, true)
	lampPart.CFrame = CFrame.new(edge + rim * 1.5 + UP * 3.4)
	look(eye, 1, dt)
	if t > up and not S.sunk then
		S.sunk = true
		splash(at, false)
	end
	S.instant = true
	return true
end
-- he runs you down. The server owns where he is: this follows it closely, along the way he really moves
local function hunt(floor, off, eye, dt, mode)
	local p0, v = floor:GetAttribute("F2Pos"), floor:GetAttribute("F2Vel") or Vector3.zero
	local root = myRoot()
	if typeof(p0) ~= "Vector3" or not root then
		return false
	end
	local want = p0 + v * math.clamp(now() - (floor:GetAttribute("F2At") or 0), 0, 0.25) + off
	local t = now() - (floor:GetAttribute("F2HuntAt") or 0)
	local leap = Config.Hunt.Leap
	S.instant = true
	if S.huntAt ~= floor:GetAttribute("F2HuntAt") then
		S.huntAt = floor:GetAttribute("F2HuntAt")
		S.p, S.dir = want, flat(root.Position - want).Unit
		S.hv, S.tilt = Vector3.zero, nil
		splash(want, true)
		Noise.Play("Shriek", want + Vector3.new(0, 4, 0), 1.2)
		Fear.Kick(1)
		if root.Position.Y - off.Y < 12 and flat(root.Position - want).Magnitude < 130 then
			word("RUN")
		end
	end
	M.At = want
	if t < leap then -- out of the water, over the rim, onto his hands
		local u = t / leap
		local to = flat(root.Position - want).Unit
		S.dir = to
		local tilt = math.rad(50 * (1 - u) - 22 * u)
		local at = want + Vector3.new(0, -6 * (1 - math.min(u * 2.6, 1)) + 4.6 * 4 * u * (1 - u), 0)
		S.tilt = tilt
		spider(dt, at, UP * math.cos(tilt) - to * math.sin(tilt), to * math.cos(tilt) + UP * math.sin(tilt), to * 8, { air = math.min(u, 0.99) })
		show(CFrame.new(at), 2.2, 18, true)
		lampPart.CFrame = CFrame.new(at + to * 4 + UP * 4)
		look(eye, 1, dt)
		S.p = want
		return true
	end
	local was = S.p or want
	if (was - want).Magnitude > 30 then
		was = want
		gait:Reset()
	end
	local p = was:Lerp(want, 1 - math.exp(-dt * 14))
	S.p = p
	local moved = (p - was) / math.max(dt, 1e-3)
	S.hv = (S.hv or moved):Lerp(moved, 1 - math.exp(-dt * 20))
	local over = p.Y - off.Y - 2.3
	local air = over > 0.5
	local d = (root.Position - p).Magnitude
	local o, vel = {}, flat(S.hv)
	if mode == "Slam" then
		local at = floor:GetAttribute("F2SlamAt")
		if S.slam ~= at then
			S.slam = at
			Noise.Play("Slam", p + Vector3.new(0, 3, 0), 1.2)
			Noise.Play("Shriek", p + Vector3.new(0, 3, 0), 0.8)
			Fear.Kick(0.9)
		end
		local to = flat(eye - p)
		S.dir = S.dir:Lerp(to.Unit, 1 - math.exp(-dt * 8)).Unit
		vel = Vector3.zero
		o.low = 0.5 + 0.35 * math.sin(now() * 5) -- (he rocks on his hands: he wants in)
	elseif vel.Magnitude > 0.5 then
		S.dir = (S.dir or vel.Unit):Lerp(vel.Unit, 1 - math.exp(-dt * 11)).Unit
	end
	if air then
		local j = floor:GetAttribute("F2JumpAt")
		o.air = j and math.clamp((now() - j) / 0.85, 0, 0.99) or 0.5
	end
	local sink, want2 = 0, air and math.clamp(v.Y / 26, -0.8, 0.8) or 0
	local dive = floor:GetAttribute("F2DiveAt")
	if mode == "Dive" and dive and dive > (S.huntAt or 0) then
		-- one jump, hands first, and the water closes
		local u = math.clamp((now() - dive) / 0.55, 0, 1)
		if S.dive ~= dive then
			S.dive = dive
			Noise.Play("Gone", p, 0.9)
		end
		if u > 0.45 and S.wetAt ~= dive then
			S.wetAt = dive
			splash(Vector3.new(p.X, off.Y + 2.1, p.Z), true)
		end
		sink, want2 = 2.4 * math.sin(math.pi * math.min(u * 1.7, 1)) - 11 * u * u, 0.5 - 1.7 * u
		o.air = math.min(0.35 + u, 0.99)
		vel = (S.dir or NORTH) * 12
		if u >= 0.62 then
			M.At = nil
			if S.dvAt ~= dive then
				S.dvAt = dive
				local dir = S.dir or NORTH
				S.dv = nil
				local q = p + Vector3.new(0, sink + 1.4, 0)
				S.dv = { p = q, v = dir * 11 - UP * 15, t = 0, floor = off.Y, top = off.Y + 2.1, dir = S.dvDir }
				S.dv.cx, S.dv.cz = math.floor((p.X - off.X) / 24 + 0.5) * 24 + off.X, math.floor((p.Z - off.Z + 88) / 24 + 0.5) * 24 - 88 + off.Z
			end
			return false
		end
	end
	S.tilt = toward(S.tilt or 0, want2, 13, dt)
	local tilt = S.tilt
	local dir = S.dir or NORTH
	local at = p + Vector3.new(0, sink, 0)
	o.landed = function(c)
		if inPool(c.pos.X - off.X, c.pos.Z - off.Z) and os.clock() > (S.wet or 0) then
			S.wet = os.clock() + 0.16
			splash(Vector3.new(c.pos.X, off.Y + 2.1, c.pos.Z), false)
		end
	end
	-- (R106, Ryan: 'he can try to swim and chase you') he does not run over the water: he goes in at the rim, swims it, and is out on his hands again
	local wet = mode == "Hunt" and not air and inPool(at.X - off.X + dir.X * 1.5, at.Z - off.Z + dir.Z * 1.5)
	S.wk = toward(S.wk or 0, wet and 1 or 0, 11, dt)
	if S.wk > 0.45 and mode == "Hunt" and not air then
		if not S.swims then
			S.swims = true
			splash(Vector3.new(at.X, off.Y + 2.1, at.Z), true)
		end
		local y = off.Y + 3.7 - 2.45 * smooth((S.wk - 0.45) / 0.45)
		at = Vector3.new(at.X, y, at.Z)
		swim(dt, at, UP, dir, vel.Magnitude)
		M.Wade = Vector3.new(at.X, off.Y + 2.1, at.Z)
		if os.clock() > (S.wet or 0) then
			S.wet = os.clock() + 0.24
			splash(M.Wade + dir * 2.2, false)
		end
	else
		if S.swims then
			S.swims = nil
			gait:Reset()
			Noise.Limb(at, 1.2, true, false)
		end
		spider(dt, at, UP * math.cos(tilt) - dir * math.sin(tilt), dir * math.cos(tilt) + UP * math.sin(tilt), vel, o)
	end
	show(CFrame.new(at), 2, 16, true)
	lampPart.CFrame = CFrame.new(at + dir * 4 + UP * 4)
	look(eye, d < 60 and 1 or 0.3, dt)
	if mode == "Hunt" then
		Fear.Near("F2", math.max(6, d), 0.3)
		Fear.From(p, 0.3)
		if os.clock() > (S.voice or 0) then
			S.voice = os.clock() + 1.6 + math.random() * 1.1
			Noise.Play(math.random() < 0.6 and "Gurgle" or "Hiss", p + Vector3.new(0, 3, 0), 0.9)
		end
	end
	return true
end

------------------------------------------------------------------ (R104) the set pieces
-- lamps he has burst (ClearwellController asks), the ring he took
M.Burst = {}
local function takeRing(floor, off, x, on)
	for _, m in floor:GetDescendants() do
		if m.Name == "Lifebuoy" and m:IsA("Model") and math.abs(m:GetPivot().X - off.X - x) < 3 then
			for _, d in m:GetChildren() do
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = on and 1 or 0
				end
			end
			return m
		end
	end
	return nil
end
-- (R106, Ryan: 'make a swimming animation, so if he jumps in the water he swims to the bottom where players can't see him, then he can disappear')
-- Whatever he jumped from, he goes on under the water: the plunge, then long strokes down into the dark. He is only taken away when nothing of him shows
local function dive(p, vel, floorY, level)
	S.dv = { p = p, v = vel.Magnitude > 34 and vel.Unit * 34 or vel, t = 0, floor = floorY, level = level }
	S.dv.top = p.Y > floorY and level or floorY + 2.1 -- (the surface he went through)
end
local function diving(eye, dt)
	local e = S.dv
	e.t += dt
	local away = flat(e.p - eye)
	away = away.Magnitude > 0.1 and away.Unit or NORTH
	local down = smooth(e.t / 0.7)
	local want = (away * (0.75 - 0.35 * down) - UP * (0.35 + 0.55 * down)).Unit * (8.5 + 3 * math.sin(e.t * 5))
	e.v = e.v:Lerp(want, 1 - math.exp(-dt * 2.6))
	local q = e.p + e.v * dt
	if q.Y < e.floor + 1.5 and e.cx then -- (inside the walls of the pool he went into)
		q = Vector3.new(math.clamp(q.X, e.cx - 5.5, e.cx + 5.5), q.Y, math.clamp(q.Z, e.cz - 5.5, e.cz + 5.5))
	end
	e.p = q
	local depth = e.top - q.Y
	if depth > 12.5 or e.t > 3.2 then
		S.dv = nil
		hide()
		return false
	end
	local dir = e.v.Unit
	e.dir = (e.dir or dir):Lerp(dir, 1 - math.exp(-dt * 9)).Unit
	local up = UP * 0.7 - away * 0.7
	up = (up - e.dir * up:Dot(e.dir)).Unit
	swim(dt, q, up, e.dir, e.v.Magnitude)
	show(CFrame.new(q), 1.1 * (1 - smooth(depth / 7)), 11, true)
	lampPart.CFrame = CFrame.new(q + up * 3)
	-- one look back at you before the dark has him
	look(eye, e.t > 0.35 and e.t < 1.3 and 0.9 or 0, dt)
	if depth < 3 then
		M.Wade = Vector3.new(q.X, e.top, q.Z)
	elseif os.clock() > (e.ring or 0) and depth < 9 then
		e.ring = os.clock() + 0.42
		splash(Vector3.new(q.X, e.top, q.Z), false) -- (his air comes up behind him)
	end
	S.instant = true
	return true
end
M.Dark = false -- the tank lamps are out (his shadow needs the dark)
local function endScare()
	M.Dark = false
	if S.ring then
		S.ring:Destroy()
		S.ring = nil
	end
	if S.back then
		S.back:Destroy()
		S.back = nil
	end
end
-- (R105) THE ONES THAT WATCH YOU: no path, they answer what you do. who = the crew member it is about (everybody sees the same thing)
local LIVE = {}
local function whoRoot(floor)
	local p = Players:GetPlayerByUserId(floor:GetAttribute("F2ScareWho") or 0)
	return p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end
-- behind a pillar: only his fingers and the edge of his face. He goes round it as you do, so he is always just behind it
function LIVE.Embrace(floor, off, eye, dt, t, first)
	local r = whoRoot(floor)
	local e = S.live
	local c = e and e.c or floor:GetAttribute("F2ScareP") + off
	if first or not e then
		local away = r and flat(c - r.Position) or NORTH
		e = { a = math.atan2(away.Z, away.X), w = 0, y = 5, up = 0, mode = "hide", side = math.random() < 0.5 and 1 or -1, nail = t + 1.2 }
		S.live = e
	end
	local R, pillar = 1.57, nil
	if e.mode ~= "leap" then
		local want = e.a
		local d = 99
		if r then
			local away = flat(c - r.Position)
			d = away.Magnitude
			want = math.atan2(away.Z, away.X) + 0.44 * e.side
		end
		local diff = (want - e.a + math.pi) % (2 * math.pi) - math.pi
		local w = math.clamp(diff * 3.2, -1.7, 1.7)
		e.w = toward(e.w, w, 7, dt)
		e.a += e.w * dt
		if e.mode == "hide" and (t > 1.6 and d < 10 or t > 12 or not r) then
			e.mode = "climb"
			Noise.Play("Joints", c + UP * e.y, 1)
			Fear.Kick(0.8)
		end
		if e.mode == "climb" then
			e.up = toward(e.up, 21, 4, dt)
			e.y += e.up * dt
			if e.y > 27 then
				-- off it, away from you, into the water between the pillars
				local n = Vector3.new(math.cos(e.a), 0, math.sin(e.a))
				local sx, sz = n.X >= 0 and 12 or -12, n.Z >= 0 and 12 or -12
				if c.Z - off.Z + sz > -80 or c.Z - off.Z + sz < -290 then
					sz = -sz
				end
				e.mode, e.from, e.to, e.t0, e.n = "leap", c + n * R + UP * e.y, Vector3.new(c.X + sx, off.Y - 3, c.Z + sz), t, n
				Noise.Play("Come", e.from, 0.9)
			end
		elseif os.clock() > (e.scratch or 0) then
			e.scratch = os.clock() + 2.4 + math.random() * 2
			Noise.Play("Nails", c + UP * 7, 0.6)
		end
		local n = Vector3.new(math.cos(e.a), 0, math.sin(e.a))
		local tan = Vector3.new(-n.Z, 0, n.X)
		local at = Vector3.new(c.X, off.Y + e.y, c.Z) + n * R
		if e.mode ~= "leap" then
			pillar = { c = Vector3.new(c.X, 0, c.Z), axis = UP, r = R }
			spider(dt, at, n, UP, tan * (e.w * R) + UP * e.up, { round = pillar, loud = e.mode == "hide" and 0.35 or 1 })
			show(CFrame.new(at), 1.5, 13, true)
			lampPart.CFrame = CFrame.new(at + UP * 4 + (r and flat(r.Position - at).Unit or n) * 4.5)
			look(eye, 1, dt)
			Fear.Near("F2", math.max(12, d), 0.4)
			return true
		end
	end
	local u = (t - e.t0) / 0.95
	if u >= 1 or e.from.Y + (e.to.Y - e.from.Y) * u + 10 * u * (1 - u) < off.Y + 1.6 then
		splash(Vector3.new(e.to.X, off.Y + 2.1, e.to.Z), true)
		if e.esc then -- (R106) he does not stay to be looked at: he comes after you, under the water
			S.live = { y = -2.5, stop = 0, v = Vector3.zero, dir = NORTH, down = 0, p = flat(e.to), esc = true, t0 = t }
			return true
		end
		dive(Vector3.new(e.to.X, off.Y + 0.8, e.to.Z), flat(e.to - e.from) / 0.95 - UP * 22, off.Y, 0)
		S.dv.cx, S.dv.cz = e.to.X, e.to.Z
		return false
	end
	local at = e.from:Lerp(e.to, u) + UP * (4 * 2.5 * u * (1 - u))
	local go2 = (flat(e.to - e.from).Unit + UP * (0.8 - 2.4 * u)).Unit
	local up = e.n:Lerp(UP, smooth(u * 1.4))
	spider(dt, at, up.Unit, go2, go2 * 20, { air = u })
	show(CFrame.new(at), 2, 16, true)
	return true
end
-- (R106) HE ONLY MOVES WHEN YOU DO NOT LOOK. Head down on a pillar, far off, dead still, his eyes on you. Look away and look back: he is on a
-- nearer one. Everybody has his own (it is about where YOU look), and nobody is hurt. Look at him up close and he goes: up it and gone
function LIVE.Still(floor, off, eye, dt, t, first)
	local root, cam = myRoot(), workspace.CurrentCamera
	local e = S.live
	if e and e.esc and not e.mode then
		return LIVE.Escort(floor, off, eye, dt, t, false)
	elseif e and e.mode then
		return LIVE.Embrace(floor, off, eye, dt, t, false)
	end
	if not root then
		return false
	end
	if first or not e then
		e = { p = floor:GetAttribute("F2ScareP") + off, n = 0, off = 0, seen = 0, y = 12.5 }
		S.live = e
	end
	local at = Vector3.new(e.p.X, off.Y + e.y, e.p.Z)
	local to = at - cam.CFrame.Position
	local d = flat(to).Magnitude
	local dot = to.Unit:Dot(cam.CFrame.LookVector)
	e.off = dot < 0.5 and e.off + dt or 0
	e.seen = dot > 0.84 and e.seen + dt or e.seen
	local bare = floor:GetAttribute("F2Lamped") or ""
	if e.off > 0.3 and e.n < 4 and d > 13 and (e.seen > 0.25 or t > 5) then
		-- the bare pillar that is nearest to where he wants to be: two thirds of the way he has left
		local goal = flat(root.Position - off) + flat(e.p - root.Position) * (e.n == 0 and 0.72 or 0.5)
		local best, score = nil, 99
		for x = -12, 132, 24 do
			for z = -100, -292, -24 do
				local q = Vector3.new(x, 0, z)
				local r = (q + off - flat(root.Position)) * Vector3.new(1, 0, 1)
				local k = (q - goal).Magnitude
				if x ~= 36 and k < score and r.Magnitude > 9 and r.Magnitude < d - 5 and not string.find(bare, ";" .. x .. "," .. z .. ";", 1, true) then
					best, score = q, k
				end
			end
		end
		if best then
			e.p = Vector3.new(best.X, 0, best.Z) + Vector3.new(off.X, 0, off.Z)
			e.n += 1
			e.y = math.max(e.y - 2.3, 6.4)
			e.off, e.seen, e.face = 0, 0, nil
			gait:Reset()
			Noise.Limb(e.p + UP * (off.Y + e.y), 0.7, true, false)
			at = Vector3.new(e.p.X, off.Y + e.y, e.p.Z)
			d = flat(at - cam.CFrame.Position).Magnitude
		else
			e.off = 0
		end
	end
	-- the side of the pillar that looks at you, chosen while you were not looking
	if not e.face then
		e.face = flat(root.Position - e.p).Unit
	end
	if e.seen > 0.05 and not e.told then
		e.told = true
		Fear.Kick(0.35)
	end
	-- he never lets you look for long: up close he is gone up the pillar, from far off he drops into the water and swims at you
	if d > 15 and e.seen > (e.n > 0 and 1.1 or 1.8) and not e.stay then
		local best, near = nil, 99
		for _, q in { { 12, 12 }, { -12, 12 }, { 12, -12 }, { -12, -12 } } do
			local c = Vector3.new(e.p.X + q[1], 0, e.p.Z + q[2])
			local far = flat(c - root.Position).Magnitude
			if inPool(c.X - off.X, c.Z - off.Z) and far < near then
				best, near = c, far
			end
		end
		if best then
			e.mode, e.esc, e.t0, e.n = "leap", true, t, e.face
			e.from, e.to = at + e.face * 1.57, Vector3.new(best.X, off.Y - 3, best.Z)
			Noise.Play("Shriek", at, 0.9)
			Fear.Kick(1)
			return true
		end
		e.stay = true
	end
	if (d < 21 and e.seen > (e.n > 0 and 0.7 or 1.4)) or t > 16 or d < 7 or root.Position.Y - off.Y > 12 then
		-- (Embrace takes it from here: up the pillar like something falling the wrong way, and over into the dark)
		e.mode, e.c, e.a, e.w, e.up, e.side = "climb", Vector3.new(e.p.X, off.Y, e.p.Z), math.atan2(e.face.Z, e.face.X), 0, 0, 1
		Noise.Play("Joints", at, 1)
		Noise.Play("Shriek", at, 0.8)
		Fear.Kick(1)
		return true
	end
	local pillar = { c = Vector3.new(e.p.X, 0, e.p.Z), axis = UP, r = 1.57 }
	local p = at + e.face * 1.57
	spider(dt, p, e.face, DOWN, Vector3.zero, { round = pillar, loud = 0, still = true })
	show(CFrame.new(p), 0.55, 13, true)
	lampPart.CFrame = CFrame.new(p + e.face * 4 - UP * 2.5)
	look(eye, 1, dt)
	Fear.Near("F2", math.max(14, d), 0.45)
	return true
end
-- under the floor, on the other side of the water, belly up, hand for hand with you. You stop: he goes on a step, and turns his face to you
function LIVE.Escort(floor, off, eye, dt, t, first)
	local e = S.live
	local r = e and e.esc and myRoot() or whoRoot(floor)
	t -= e and e.t0 or 0
	if first or not e then
		e = { y = -11, stop = 0, v = Vector3.zero, dir = NORTH, down = 0 }
		S.live = e
	end
	if r then
		local v = flat(r.AssemblyLinearVelocity)
		local moving = v.Magnitude > 2.5
		if moving then
			e.dir = e.dir:Lerp(v.Unit, 1 - math.exp(-dt * 5)).Unit
			e.stop = 0
		else
			e.stop += dt
		end
		-- the side of you where the water is
		local x, z = r.Position.X - off.X, r.Position.Z - off.Z
		local cx, cz = math.floor(x / 24 + 0.5) * 24, math.floor((z + 88) / 24 + 0.5) * 24 - 88
		local want
		if math.abs(e.dir.X) > math.abs(e.dir.Z) then
			local row = z > cz and (z - cz > 6.5 and cz + 24 or cz) or (cz - z > 6.5 and cz - 24 or cz)
			row = math.clamp(math.abs(row - z) > 16 and cz or row, -280, -88)
			want = Vector3.new(x, 0, row + math.clamp(z - row, -5, 5))
		else
			want = Vector3.new(cx + math.clamp(x - cx, -5, 5), 0, z)
		end
		want += e.dir * (moving and 1.2 or 4.2) + off
		want = Vector3.new(want.X, 0, want.Z)
		e.p = e.p or want - e.dir * 17 -- (behind you, and he is faster)
		local to = (want - e.p) * 3
		if to.Magnitude > 22 then
			to = to.Unit * 22
		end
		e.v = e.v:Lerp(to, 1 - math.exp(-dt * 6))
		e.p += e.v * dt
	end
	if not e.p then
		return false
	end
	if e.leave == nil and (not r or r.Position.Y - off.Y > 9 or e.stop > 1.9 or t > 9) then
		e.leave = true
		Noise.Play("Gurgle", e.p + UP * (off.Y + 1), 0.9)
	end
	if e.leave then
		dive(Vector3.new(e.p.X, off.Y + e.y, e.p.Z), e.v, off.Y, 0)
		S.dv.cx, S.dv.cz = math.floor((e.p.X - off.X) / 24 + 0.5) * 24 + off.X, math.floor((e.p.Z - off.Z + 88) / 24 + 0.5) * 24 - 88 + off.Z
		return false
	else
		e.y = toward(e.y, 0.95, 2.6, dt)
	end
	if e.stop > 0.9 and not e.seen then
		e.seen = true
		Noise.Play("Inhale", nil, 0.7)
		Fear.Kick(0.9)
	end
	local at = Vector3.new(e.p.X, off.Y + e.y, e.p.Z)
	local face = e.v.Magnitude > 1.5 and flat(e.v).Unit or e.dir
	S.face = (S.face or face):Lerp(face, 1 - math.exp(-dt * 7))
	S.face = S.face.Magnitude > 0.05 and S.face.Unit or face
	-- on his back, his face up at you, arm over arm
	swim(dt, at, DOWN, S.face, flat(e.v).Magnitude)
	if e.y > 0 and e.v.Magnitude > 4 then
		M.Wade = Vector3.new(at.X, off.Y + 2.1, at.Z)
		if os.clock() > (S.wet or 0) then
			S.wet = os.clock() + 0.5
			splash(Vector3.new(at.X, off.Y + 2.1, at.Z) + S.face * 1.6, false)
		end
	end
	show(CFrame.new(at), 7, 13, true)
	lampPart.CFrame = CFrame.new(at.X, off.Y + math.min(e.y + 1.6, 3.4), at.Z) + S.face * 3
	look(eye, e.stop > 0.9 and 1 or 0.25, dt)
	Fear.Near("F2", 22, 0.4)
	return true
end
-- the winch: what you pulled up pulls back
function LIVE.Tug(floor, off, eye, dt, t, first)
	local rim = floor:GetAttribute("F2ScareP") + off -- (the water's edge in front of the winch; the crew stands on its +Z side)
	if first then
		S.sunk = false
		splash(rim - NORTH * 3, true)
		Fear.Kick(1)
		Noise.Hit(rim, 0.9)
	end
	if t > 1.75 then
		return false
	end
	local up = 1.25
	local k = smooth(t / 0.2) * (1 - smooth((t - up) / 0.35))
	local tilt = math.rad(42 + 14 * k)
	local body = rim + NORTH * (-3.4 + 0.9 * k) + UP * (-7.4 + 6.2 * k)
	local side = UP:Cross(NORTH)
	spider(dt, body, UP * math.cos(tilt) - NORTH * math.sin(tilt), NORTH * math.cos(tilt) + UP * math.sin(tilt), Vector3.zero, {
		air = 0.6,
		loud = 1.6,
		grip = t < up + 0.05 and { Left = rim + side * 1.5 + NORTH * 0.35, Right = rim - side * 1.7 + NORTH * 0.7, n = UP } or nil,
	})
	show(CFrame.new(body), 2.2, 16, true)
	lampPart.CFrame = CFrame.new(rim + NORTH * 3 + UP * 4)
	look(eye, 1, dt)
	if t > up and not S.sunk then
		S.sunk = true
		splash(rim - NORTH * 3, false)
	end
	return true
end
local function scare(floor, off, eye, dt, level)
	local id, t0 = floor:GetAttribute("F2Scare"), floor:GetAttribute("F2ScareAt")
	local root = myRoot()
	if not id or not t0 or not root or S.scareDone == t0 then
		return false
	end
	local still = STUDIO and floor:GetAttribute("F2Freeze") -- (Studio only: hold one moment of it, to look at it)
	local t = still or now() - t0
	if S.scareAt ~= t0 then
		if t > 1.5 and not still then
			S.scareDone = t0
			return false
		end
		endScare()
		S.scareAt = t0
		S.live, S.face = nil, nil
		if LIVE[id] then
			S.scareFirst = true
			gait:Reset()
		end
		S.path = LIVE[id] and { len = 0 } or Scares.Build(id, floor:GetAttribute("F2ScareP"), level - off.Y, root.Position - off)
		S.seg = 0
		S.sp, S.sn, S.sl = nil, nil, nil
		gait:Reset()
		if not S.path then
			S.scareDone = t0
			return false
		end
		local at = not LIVE[id] and Scares.At(S.path, 0) + off or nil
		local _ = at and Noise.Play((id == "Under" or id == "Shadow" or id == "Above") and "Scratch" or "Shriek", at, 1)
		for _, d in skin do
			if d:IsA("BasePart") then
				d.CastShadow = true
			end
		end
		if id == "Shadow" then
			-- one hard light on the floor, him in front of it, the arches behind
			local q = Instance.new("Part")
			q.Name, q.Size, q.Transparency = "MartyF2Backlight", Vector3.one * 0.2, 1
			q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch = true, false, false, false
			q.CFrame = CFrame.lookAt(Vector3.new(96, 2.8, -288) + off, Vector3.new(96, 14, -316) + off)
			local l = Instance.new("SpotLight")
			l.Face, l.Angle, l.Range, l.Brightness, l.Shadows = Enum.NormalId.Front, 150, 60, 0, true
			l.Color = Color3.fromRGB(255, 226, 180)
			l.Parent = q
			q.Parent = workspace
			S.back = q
		end
	end
	if LIVE[id] then
		S.instant = id ~= "Escort"
		local first = S.scareFirst
		S.scareFirst = false
		if LIVE[id](floor, off, eye, dt, t, first) then
			return true
		end
		S.scareDone, S.live = t0, nil
		return false
	end
	local P = S.path
	local p, n, dir, kind, along, seg, done, e = Scares.At(P, t)
	M.Dark = (id == "Shadow" or id == "Above") and t < P.len + 0.2
	if S.back then
		local l = S.back:FindFirstChildOfClass("SpotLight")
		l.Brightness = 14 * smooth(t / 0.25) * (1 - smooth((t - P.len + 0.35) / 0.12))
	end
	if done then
		local last = P.seg[#P.seg]
		if last.tag == "over" and id ~= "Wheel" and S.sp then
			-- (he is through the surface: from here on he swims)
			local q, to = S.sp, last.b + off
			dive(q, (last.b - last.a).Unit * 20 - UP * 10, off.Y, level)
			if to.Y < off.Y + 2 or level - off.Y < 4 then
				S.dv.cx, S.dv.cz = math.floor((q.X - off.X) / 24 + 0.5) * 24 + off.X, math.floor((q.Z - off.Z + 88) / 24 + 0.5) * 24 - 88 + off.Z
			end
		end
		endScare()
		S.scareDone = t0
		return false
	end
	p += off
	-- round corners: the way out of the surface and the way he faces both take a moment
	S.sn = S.sn and S.sn:Lerp(n, 1 - math.exp(-dt * (e.round and 40 or 16))) or n
	S.sn = S.sn.Magnitude > 0.05 and S.sn.Unit or n
	dir = dir.Magnitude > 0.01 and dir.Unit or NORTH
	S.sl = S.sl and S.sl:Lerp(dir, 1 - math.exp(-dt * 14)) or dir
	S.sl = S.sl.Magnitude > 0.05 and S.sl.Unit or dir
	local face = S.sl - S.sn * S.sl:Dot(S.sn)
	if face.Magnitude < 0.08 then
		face = S.face or S.sn:Cross(Vector3.new(1, 0, 0.01))
	end
	S.face = face.Unit
	local d = (root.Position - p).Magnitude
	local vel = S.sp and (p - S.sp) / math.max(dt, 1e-3) or Vector3.zero
	S.sp = p
	if still then
		vel = S.face * 6
	end
	local round = e.round
	-- he gathers himself before he goes
	local nextOne = P.seg[seg + 1]
	local crouch = kind ~= "leap" and nextOne and nextOne.kind == "leap" and 1 - math.clamp((nextOne.t0 - t) / 0.17, 0, 1) or 0
	spider(dt, p, S.sn, S.face, vel.Magnitude < 90 and vel or Vector3.zero, {
		low = crouch * 0.9,
		air = kind == "leap" and math.min(along, 0.99) or nil,
		round = round and { c = round.c + off, axis = round.axis, r = round.r } or nil,
		landed = function(c)
			if id == "Under" then
				Noise.Duct(c.pos, 0.35, 1.3)
			elseif id == "Wheel" and kind == "crawl" and os.clock() > (S.wet or 0) then
				S.wet = os.clock() + 0.17
				splash(c.pos, false)
			end
		end,
	})
	show(CFrame.new(p), id == "Shadow" and 0 or id == "Under" and 0.7 or 2.2, 17, true)
	lampPart.CFrame = CFrame.new(p + S.sn * 4.6 + S.face * 3.2)
	look(eye, (kind == "wait" or d < 40) and 1 or 0.4, dt)
	if seg ~= S.seg then -- something begins
		S.seg = seg
		if e.tag == "cling" or e.tag == "land" or e.tag == "rail" then
			Noise.Play("Joints", p, 0.7)
		elseif e.tag == "snatch" then
			local m = takeRing(floor, off, floor:GetAttribute("F2ScareP").X, false)
			if m then
				S.ring = m:Clone()
				S.ring.Parent = workspace
				takeRing(floor, off, floor:GetAttribute("F2ScareP").X, true)
				S.grip = S.ring:GetPivot()
			end
			Noise.Play("Pipe", p, 1)
			Fear.Kick(0.7)
		elseif e.tag == "stare" then
			Noise.Play(id == "Above" and "Clicks" or "Hiss", p, 1.1)
			Fear.Kick(d < 25 and 1 or 0.7)
			if id == "Wheel" then
				Noise.Hit(p + UP * 4, 1)
			end
		elseif e.tag == "over" then
			Noise.Play("Come", p, 0.9)
			local wet, q = P.len - t, e.b + off
			if id ~= "Wheel" then
				task.delay(wet * 0.9, function()
					splash(Vector3.new(q.X, id == "Cork" and off.Y + 2.1 or id == "Arches" and off.Y + 2.1 or level, q.Z), true)
				end)
			end
		elseif e.tag == "charge" or e.tag == "rear" then
			Fear.Kick(0.6)
		end
	end
	if S.ring then
		S.ring:PivotTo(CFrame.new(fig:World("RightHand").Position) * S.grip.Rotation * CFrame.Angles(0.4, 0, t * 5))
	end
	if id == "Lamps" then
		for _, x in { 136, 104, 66 } do
			if not M.Burst[x] and p.X - off.X < x + 2.5 then
				M.Burst[x] = true
				local a = Instance.new("Attachment")
				a.Parent = workspace.Terrain
				a.WorldPosition = Vector3.new(x, 32, -53) + off
				FX.Burst(a, "Sparks", 0.4)
				local q = Instance.new("Sound")
				q.SoundId, q.Volume, q.PlaybackSpeed = Config.Sounds.smash, 1.3, 0.8 + math.random() * 0.2
				q.RollOffMinDistance, q.RollOffMaxDistance = 24, 220
				q.Parent = a
				q:Play()
				game:GetService("Debris"):AddItem(a, 5)
				Fear.Kick(0.5 + (136 - x) / 200)
			end
		end
	end
	Fear.Near("F2", math.max(10, d), 0.4)
	S.instant = true
	return true
end

-- somebody walks past in the full tank
local IN, STAND, OUT, PACE = 3.6, 1.8, 2.2, 4.1
local function passer(floor, off, eye, dt, level)
	local t0 = math.min(floor:GetAttribute("DrainAAt") or math.huge, floor:GetAttribute("DrainBAt") or math.huge)
	if t0 == math.huge or S.passDone then
		return false
	end
	local t = now() - t0 - 0.8
	local root = myRoot()
	if t < 0 or not root then
		return false
	end
	if t > IN + STAND + OUT or level - off.Y < 9 or root.Position.Y - off.Y < 19 then
		S.passDone = true
		return false
	end
	S.passX = S.passX or math.clamp(root.Position.X - off.X, -124, 124)
	S.side = S.side or (S.passX > 0 and -1 or 1)
	local stand = t >= IN and t < IN + STAND
	local x = t < IN and -PACE * (IN - t) or stand and 0 or PACE * (t - IN - STAND)
	local p, dir, foot = go(Vector3.new(off.X + S.passX + x * S.side, 0, off.Z - 67.5), dt, stand and Vector3.new(0, 0, 1) or nil)
	show(frame(Vector3.new(p.X, level - 0.35, p.Z), DOWN, dir), 1.6, 14)
	look(eye, stand and 1 or 0, dt)
	if stand and t > IN + 0.7 and not S.passHit then
		S.passHit = true
		Fear.Kick(0.6)
		Noise.Play("Inhale", root.Position + Vector3.new(0, 1.5, 3), 0.7)
	elseif foot then
		Steps.Strike(Vector3.new(p.X, off.Y + 20, off.Z - 57), Vector3.new(0, 0, 1), S.phase, 26, S.vel)
	end
	return true
end

-- the shower in the dark
local function shower(floor, off, eye, dt)
	local at = floor:GetAttribute("ChlorDarkAt")
	if not at or S.showerDone then
		return false
	end
	local t = now() - at
	S.spot = S.spot or floor:FindFirstChild("ShowerSpot", true)
	local root = myRoot()
	if not S.spot or not root or t > Config.ChlorDark - 0.6 then
		S.showerDone = t > 1
		return false
	end
	if t < 1.4 then
		return false
	end
	local d = (root.Position - S.spot.Position).Magnitude
	if d < 6.5 then -- you came right up to him: only the water is there
		S.showerDone = true
		Noise.Play("Gone", S.spot.Position + Vector3.new(0, 4, 0), 0.9)
		Fear.Kick(0.8)
		return false
	end
	pose("shower", dt, 0.4, function()
		fig:Pose("S1")
	end)
	show(frame(S.spot.Position - Vector3.new(0, 0.1, 0), UP, Vector3.new(0, 0, 1)), 0.55, 8)
	-- his head hangs, and rises as it comes round. Only his head
	local up = smooth((t - 5.2) / 1.5)
	fig:Turn("Head", "X", -20 * (1 - up))
	look(eye, t > 5.4 and 0.9 or 0, dt)
	Fear.Near("F2shower", math.max(12, d), 0.3)
	return true
end

-- under the rising water, looking up
local function watcher(floor, off, eye, dt, level)
	local root = myRoot()
	if not root or not floor:GetAttribute("RefillAt") then
		return false
	end
	local feet = root.Position.Y - 3
	if feet < level + 0.5 or level - off.Y < 9 then
		return false
	end
	S.watch = S.watch or Vector3.new(off.X + math.clamp(root.Position.X - off.X, -132, 134) + 5, 0, off.Z - 68)
	local p, dir = go(S.watch, dt, flat(eye - S.watch).Unit)
	show(frame(Vector3.new(p.X, level - 0.35, p.Z), DOWN, dir), 1.4, 13)
	look(eye, 1, dt)
	return true
end

-- up out of the black: first the top of his head, then his eyes, then his shoulders
local function rise(floor, off, eye, dt, level)
	local t = now() - (floor:GetAttribute("F2RiseAt") or now())
	S.near = toward(S.near or 0, floor:GetAttribute("F2Near") or 0, 1.1, dt)
	local root = myRoot()
	local x = root and math.clamp(root.Position.X - off.X, -16, 16) * 0.7 or 0
	S.rx = toward(S.rx or x, x, 0.5, dt)
	local at = Vector3.new(off.X + S.rx, 0, off.Z - 77 + 11 * S.near)
	local p, dir = go(at, dt, flat(eye - at).Unit)
	-- (he does not swim: he glides, upright, and the water closes round him)
	pose("wade", dt, 0.4, function()
		fig:Pose("S1")
	end)
	local up = smooth(t / 3)
	S.y = level - 8.2 + 2.2 * up + 2 * S.near + 0.07 * math.sin(os.clock() * 1.3)
	show(frame(Vector3.new(p.X, S.y, p.Z), UP, dir), 1.6, 12)
	lampPart.CFrame = CFrame.new(p.X, level + 1.6, p.Z) + dir * 4.5 -- (over the water, on his face)
	look(eye, 1, dt)
	if not S.out and t > 1.2 then
		S.out = true
		Noise.Play("Gurgle", Vector3.new(p.X, level, p.Z), 1)
		Fear.Kick(0.7)
	end
	M.Wade = Vector3.new(p.X, level, p.Z)
	Fear.Near("F2", 46 - 26 * S.near, 0.4)
	return true
end
local function come(floor, off, eye, dt, level)
	local at = leg(floor, off)
	if not at then
		return false
	end
	-- (R105) not on his feet: out of the black water, up onto the corridor's ceiling, down again at the hall, and through the flood at you
	local root = myRoot()
	local was = S.cp or flat(at)
	local p = was:Lerp(flat(at), 1 - math.exp(-dt * 9))
	S.cp = p
	local z = p.Z - off.Z
	local v = flat((p - was) / math.max(dt, 1e-3))
	S.cv = (S.cv or v):Lerp(v, 1 - math.exp(-dt * 12))
	local y, up, air, dir = 20, UP, nil, NORTH
	if z < -51 then
		local u = math.clamp((z + 67) / 16, 0, 1)
		local w = level - off.Y
		y, up, air = w - 3 + (31 - w + 3) * smooth(u), UP:Lerp(DOWN, smooth((u - 0.35) / 0.65)) + Vector3.new(0.02, 0, 0), u
		dir = (NORTH + UP * (1.6 * (1 - u))).Unit
	elseif z < -32.6 then
		y, up = 30.95, DOWN
	elseif z < -25 then
		local u = (z + 32.6) / 7.6
		y, up, air = 30.95 - 10.95 * u * u, DOWN:Lerp(UP, smooth(u)) + Vector3.new(0.02, 0, 0), math.min(u, 0.99)
	end
	S.cu = (S.cu or up):Lerp(up, 1 - math.exp(-dt * 18))
	S.y = off.Y + y
	local spot = Vector3.new(p.X, S.y, p.Z)
	spider(dt, spot, S.cu.Unit, dir, S.cv, { air = air, loud = 1.3, landed = function(c)
		if air == nil and z > -25 then
			splash(c.pos, false)
		end
	end })
	show(CFrame.new(spot), 1.9, 15, true)
	lampPart.CFrame = CFrame.new(spot + S.cu * 3.4 + NORTH * 4)
	look(eye, 1, dt)
	if not S.hit then
		S.hit = true
		Noise.Hit(Vector3.new(p.X, S.y + 5, p.Z), 1)
		Fear.Kick(1)
	end
	local d = root and (root.Position - p - Vector3.new(0, S.y, 0)).Magnitude or 99
	if p.Z - off.Z < -56 then
		M.Wade = Vector3.new(p.X, level, p.Z)
	end
	Fear.Near("F2", d, 0.3)
	return true
end

local function catch(floor, off)
	local k = player:GetAttribute("EHMartyKillAt")
	if type(k) ~= "number" or k == S.kill or floor:GetAttribute("F2KillUserId") ~= player.UserId or now() - k > 2 then
		return
	end
	S.kill = k
	local root = myRoot()
	if not root then
		return
	end
	local cam = workspace.CurrentCamera
	local back = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	back = back.Magnitude > 0.1 and back.Unit or Vector3.new(0, 0, 1)
	local feet = root.Position - Vector3.new(0, 3, 0) - back * 3.3 -- behind you: he was never in front
	local ok, on = pcall(function()
		return require(Shared.Utilities.MartyCatch).Play(k, CFrame.lookAlong(feet, back))
	end)
	if not (ok and on == true) then
		if not ok then
			warn("[F2 catch] " .. tostring(on))
		end
		local okD, err = pcall(function()
			require(Shared.Utilities.MartyDeathCut).Play(k, floor)
		end)
		if not okD then
			warn("[F2 catch] " .. tostring(err))
		end
	end
end

function M.Reset()
	endScare()
	table.clear(M.Burst)
	if fig then
		hide()
		fig:Destroy()
		fig = nil
	end
	if lampPart then
		lampPart:Destroy()
		lampPart = nil
	end
	table.clear(S)
	floorNow = nil
end
-- off = where this copy of the floor stands compared with its in-game coordinates; level = the water's height in the world
function M.Step(floor, off, level, dt)
	if floor ~= floorNow then
		M.Reset()
		floorNow = floor
	end
	catch(floor, off)
	M.Wade = nil
	if not get() then
		return
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local mode = floor:GetAttribute("F2Mode")
	local stage = floor:GetAttribute("Stage")
	local root = myRoot()
	local scene, run = nil, nil
	S.instant = false
	-- (the tank floor is lit by now, except round him while he hunts: his own light stays small, or his skin burns out)
	S.lit = (stage == "Drain" or stage == "Climb" or stage == "Outlet" or stage == "Door" or stage == "Lift" or M.Dark) and 1 or M.At and 0.35 or 0.4
	if player:GetAttribute("EHMartyKillAt") ~= nil or player:GetAttribute("EHCinematic") then
		hide()
		return
	elseif S.dv and mode ~= "Mole" and mode ~= "Hunt" and mode ~= "Come" then
		scene = S.scene
		run = function(_, _, e, d)
			return diving(e, d)
		end
	elseif mode == "Mole" then
		scene, run = "mole", mole
	elseif mode == "Hunt" or mode == "Dive" or mode == "Slam" then
		scene = "hunt"
		run = function(f, o, e, d)
			return hunt(f, o, e, d, mode)
		end
	elseif floor:GetAttribute("F2ScareAt") and (now() - floor:GetAttribute("F2ScareAt") < (floor:GetAttribute("F2ScareLen") or 8) or STUDIO and floor:GetAttribute("F2Freeze")) and S.scareDone ~= floor:GetAttribute("F2ScareAt") then
		scene, run = "scare", scare
	elseif mode == "Rise" then
		scene, run = "end", rise
	elseif mode == "Come" then
		scene, run = "end", come
	elseif stage == "Drain" or stage == "Pillars" and level - off.Y > 8 then
		scene, run = "pass", passer
	elseif stage == "Climb" or stage == "Outlet" then
		scene, run = "watch", watcher
	elseif root and root.Position.X - off.X > 152.5 then
		scene, run = "shower", shower
	end
	if scene ~= S.scene then -- another place: he is not carried across the tank
		if S.scene ~= nil then
			endScare()
			hide()
		end
		S.scene = scene
	end
	local on = run ~= nil and run(floor, off, eye, dt, level)
	if not on and S.dv and S.dv.t == 0 and fig.shown then
		on = diving(eye, dt) -- (the same frame: there is no gap between the jump and the swim)
	end
	-- (out of the water, off a wall: he is there at once. The quiet ones fade)
	S.a = math.clamp((S.a or 0) + (on and dt / (S.instant and 0.08 or 0.45) or -dt / (S.instant and 0.1 or 0.3)), 0, 1)
	if on then
		alpha(smooth(S.a))
	elseif S.a > 0 and fig.shown then
		alpha(smooth(S.a)) -- (gone in a third of a second, in the pose he had)
	else
		hide()
	end
end
-- where he is while he walks to the lift (the lamps die as he reaches them)
function M.ComeZ(floor, off)
	if floor:GetAttribute("F2Mode") == "Come" then
		local at = leg(floor, off)
		return at and at.Z - off.Z or nil
	end
	return nil
end
return M
