--!nonstrict
-- MARTY ON FLOOR 2, drawn on this player's screen (R101; R102: every movement again, Ryan: 'fix any weird looking animations').
-- The server only says where he is (Floors.MartyF2).
--   Mole / Hunt   (R104) up out of one pool after another, each one closer; then he runs you down on all fours
--                 (R105) on all fours he is Utilities.SpiderGait: real hands and feet on real points, nothing slides
--   the scares    (R104) the set pieces of Utilities.F2Scares: off the walls, the pillars, the roof
--   the passer-by after the first drain valve, somebody walks past under the full tank and turns his head
--   leaving       (R109) he never fades and is never seen to swim off: he breaks up like a bad picture (Utilities.MartyExit, the glitch of Floors 5 and 4)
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
local Mono = require(Shared.Utilities.F3Mono)
local Strange = require(Shared.Utilities.F2Strange) -- (R107) the man made of water, and the duct
local Beats = require(Shared.Utilities.F2Beats) -- (R108) the scenes of the timeline: Slap, Rain, Crack, Stair, Mirror
local player = Players.LocalPlayer
local M = {}
local Refs = require(Shared.Utilities.FloorRefs)
local Exit = require(Shared.Utilities.MartyExit) -- (R109) how he goes
local Fade = require(Shared.Utilities.F2Sound)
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
local function unit(v, fallback)
	return v.Magnitude > 1e-5 and v.Unit or fallback
end
local function turn(v, target, rate, dt)
	local a = unit(flat(v or target), NORTH)
	local b = unit(flat(target), a)
	local yaw = math.atan2(a:Cross(b).Y, a:Dot(b))
	local step = math.clamp(yaw * (1 - math.exp(-rate * dt)), -dt * 9, dt * 9)
	return CFrame.fromAxisAngle(UP, step):VectorToWorldSpace(a)
end
local function frame(at, up, look)
	up = unit(up, UP)
	local ref = math.abs(up.Z) < 0.95 and NORTH or Vector3.xAxis
	look = unit(look - up * look:Dot(up), (ref - up * ref:Dot(up)).Unit)
	return CFrame.fromMatrix(at, look:Cross(up), up, -look)
end
local eyes -- (two points of light: glints)
local EYE = Vector3.new(0.135, 0.476, -0.545) -- from the head's joint to an eye
local function get()
	if not fig then
		fig = Exit.Take()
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
	S.tf, S.tfAt, S.tfT, S.twStart, S.twist, S.phase, S.walking = nil, nil, nil, nil, nil, nil, nil
end
-- (R109) whenever he goes: the figure you are looking at tears and is gone, on its way. A fresh one is ready for the next time
local function leave(vel, quiet)
	if not (fig and fig.shown) then
		return
	end
	if (S.drawn or 0) < 0.35 or not S.cf then
		hide()
		return
	end
	local f, l, p = fig, light, lampPart
	fig, light, lampPart, skin, gait = nil, nil, nil, nil, nil
	Exit.Go(f, { vel = vel or S.moved, quiet = quiet, light = l, lampPart = p })
	hide()
	S.a, S.frames, S.drawn, S.cf, S.moved, S.offT = 0, 0, nil, nil, nil, nil
	M.At = nil
	S.p, S.dir, S.vel, S.y, S.kind, S.from, S.lk = nil, nil, nil, nil, nil, nil, nil
	get()
end
-- stand him in frame cf, a little light on his front so he can be read against the dark
local function show(cf, bright, range, placed)
	if S.cf and S.dt and (cf.Position - S.cf.Position).Magnitude < 4 then
		S.moved = (cf.Position - S.cf.Position) / math.max(S.dt, 1 / 240)
	end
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
local function go(want, dt, face, drift)
	want = flat(want)
	local was = S.p or want
	local p = was:Lerp(want, 1 - math.exp(-dt * 5))
	S.p = p
	local moved = p - was
	S.vel = toward(S.vel or 0, moved.Magnitude / math.max(dt, 1e-3), 8, dt)
	-- Separate thresholds keep the feet planted while the body settles.
	local walking = S.vel > (S.walking and 0.55 or 1.05)
	S.walking = walking
	local dir = unit(face or (walking and moved or Vector3.zero), S.dir or NORTH)
	if S.dir then
		-- (a turn has a top speed, and never goes through his own back in one frame)
		local a = math.atan2(S.dir:Cross(dir).Y, S.dir:Dot(dir))
		local step = math.clamp(a * (1 - math.exp(-dt * 6)), -dt * 4.2, dt * 4.2)
		dir = CFrame.fromAxisAngle(UP, step):VectorToWorldSpace(S.dir).Unit
	end
	S.dir = dir
	if drift then return p, dir, false end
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
	Fade.One(SPLASH, at, big and 1.5 or 0.55, (big and 0.95 or 1.45) * (0.94 + math.random() * 0.12), { near = big and 26 or 12, far = big and 260 or 90, rise = 0.02, fall = 0.7 })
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
-- (R108, Ryan: 'perfect to the bone') no snap between two movements: his body turns, quickly, but it turns. Only when he is somewhere else does it start afresh
local function turned(dt, at, up, look, rate)
	local want = frame(Vector3.zero, up, look)
	local c = os.clock()
	if S.tf and S.tfAt and (S.tfAt - at).Magnitude < 7 and c - (S.tfT or 0) < 0.2 then
		local axis, ang = (S.tf:Inverse() * want):ToAxisAngle()
		if ang > 1e-3 then
			local step = math.min(ang, math.max(ang * (1 - math.exp(-dt * (rate or 21))), 2.2 * dt))
			want = S.tf * CFrame.fromAxisAngle(axis, step)
		end
	end
	S.tf, S.tfAt, S.tfT = want, at, c
	return want.UpVector, want.LookVector
end
local function spider(dt, at, up, look, vel, o)
	o = o or {}
	if S.kind ~= "spider" then
		S.from = S.kind and fig:Keep() or nil
		S.kind, S.fk = "spider", 0
		S.twStart, S.twSide = os.clock(), look.X < 0 and -23 or 23
	end
	up, look = turned(dt, at, up, look)
	o.pos, o.up, o.look, o.vel = at, up, look, vel
	local down = gait:Step(dt, o)
	-- One delayed head tilt per pursuit, with a long still beat before release.
	local c = os.clock()
	S.twStart = S.twStart or c
	local t = c - S.twStart
	local tilt = smooth((t - 0.52) / 0.31) * (1 - smooth((t - 1.46) / 0.46))
	local moving = not o.still and not o.air and not o.grip
	local target = moving and tilt * S.twSide or 0
	S.twist = toward(S.twist or 0, target, 12, dt)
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
	up, dir = turned(dt, at, up, dir, 9)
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
	if S.sunk or t > up + 0.5 then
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
		leave(-UP * 9 - rim * 4)
		return false
	end
	S.instant = true
	return true
end
-- he runs you down. The server owns where he is: this follows it closely, along the way he really moves
-- a thrown body: straight over the ground, up and down with its own weight. Returns where his chest is over, and how far his nose is up (radians)
function M.Arc(a, b, u, h, T)
	u = math.clamp(u, 0, 1)
	local p = a:Lerp(b, u) + UP * (4 * h * u * (1 - u))
	local vy, vh = ((b.Y - a.Y) + 4 * h * (1 - 2 * u)) / T, flat(b - a).Magnitude / T
	return p, math.clamp(math.atan2(vy, math.max(vh, 6)) * 0.85, -0.75, 0.85)
end
-- (R107, Ryan: 'make him jump on you and do the scare') HE HAS YOU. You go over backwards under him: the floor hits the back of your head, his hands come
-- down either side of your face, and then nothing happens. He only looks. His head turns over, slowly, further than it should, and he comes nearer. No sound but
-- water running off him. Then the last of the light goes, and the shared catch has you (catch, below)
local function pinEnd(quick)
	local c = S.pc
	if not c then
		return
	end
	S.pc = nil
	for p, v in c.hid do
		if p.Parent then
			p.LocalTransparencyModifier = v
		end
	end
	local cam = workspace.CurrentCamera
	cam.FieldOfView = c.fov
	M.Dark = false
	if c.drip then
		c.drip:Destroy()
	end
	if c.shut and not quick then -- (let go after all: the black lifts, it does not vanish)
		local g = c.shut
		game:GetService("TweenService"):Create(g.Black, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
	end
	Mono.Off(quick and 0.05 or 0.4)
	if not quick then
		cam.CameraType = Enum.CameraType.Custom
		player:SetAttribute("EHCinematic", nil)
	end
end
local function pin(floor, off, eye, dt)
	local t0, P, dir = floor:GetAttribute("F2PinAt"), floor:GetAttribute("F2PinP"), floor:GetAttribute("F2PinDir")
	if not t0 or typeof(P) ~= "Vector3" or typeof(dir) ~= "Vector3" then
		return false
	end
	local t, LEN = STUDIO and floor:GetAttribute("F2Freeze") or now() - t0, Config.Hunt.Pin
	local mine = floor:GetAttribute("F2PinUserId") == player.UserId
	local cam = workspace.CurrentCamera
	P += off
	if S.pinAt ~= t0 then
		S.pinAt = t0
		S.pinFrom, S.pinTilt = S.cf and fig.shown and (S.cf.Position - P).Magnitude < 14 and S.cf.Position or P - dir * 4, S.tilt or 0
		S.fix, S.pinRoll = 0, math.random() < 0.5 and 1 or -1
		S.pinHit = {}
		-- as far as you can fall
		local rp = RaycastParams.new()
		rp.FilterType, rp.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
		local ex = {}
		for _, p in Players:GetPlayers() do
			table.insert(ex, p.Character)
		end
		rp.FilterDescendantsInstances = ex
		local hit = workspace:Raycast(P + UP * 1.2, dir * 5, rp)
		S.fall = math.clamp((hit and hit.Distance or 5) - 1.1, 0.2, 3.4)
		if mine and not S.pc then
			S.pc = { cf = cam.CFrame, fov = cam.FieldOfView, hid = {} }
			cam.CameraType = Enum.CameraType.Scriptable
			player:SetAttribute("EHCinematic", true)
			for _, x in player.Character and player.Character:GetDescendants() or {} do
				if x:IsA("BasePart") or x:IsA("Decal") then
					S.pc.hid[x] = x.LocalTransparencyModifier
				end
			end
			Noise.Hit(P + UP * 2, 0.7)
			-- your torch is out of your hand, and the hall is dark: there is only the light he brings
			M.Dark = true
			local d = Instance.new("Attachment")
			d.Name, d.Parent = "PinDrip", workspace.Terrain
			FX.Burst(d, "Drip", LEN, { Rate = 16, Color = ColorSequence.new(Color3.fromRGB(120, 130, 126)), Size = NumberSequence.new(0.035, 0.05) })
			S.pc.drip = d
		end
		Noise.Limb(P + UP, 1.6, false)
		Noise.Cloth(P + UP, 1.3, 0.9)
		Fear.Kick(1)
	end
	if t > LEN + 2 then -- (the catch never came)
		pinEnd(false)
		return false
	end
	local function once(k, at, fn)
		if t >= at and not S.pinHit[k] then
			S.pinHit[k] = true
			fn()
		end
	end
	-- (R109, Ryan: 'he smiles, it closes up, then he does the same jumpscare ... make it one animation put together') ONE SHOT, no second scene: he has you, he
	-- looks, the smile opens, one breath in, and he ROARS into your face and comes on until there is nothing but his mouth. That is the black. When it is black it stays
	-- black, and the shared catch only does what comes after (MartyCatch, opts.black)
	local ROAR = Config.Hunt.PinRoar
	local near = smooth((t - 0.4) / (ROAR - 0.55))
	local breath = smooth((t - ROAR + 0.34) / 0.3) * (1 - smooth((t - ROAR) / 0.09)) -- (he draws back for it)
	local r = math.max(t - ROAR, 0)
	local roar = smooth(r / 0.1)
	local on = smooth((r - 0.1) / (LEN - ROAR - 0.14)) -- (and comes on)
	local lying = P + dir * S.fall + UP * 0.34 -- your eyes, on the floor
	-- him: from the end of the leap to over you. His chest stays behind his hands, his hands beside your head
	local over = Vector3.new(lying.X, P.Y, lying.Z) - dir * (3.05 - 0.35 * near + 0.3 * breath + S.fix)
	local go2 = smooth(t / 0.2)
	local at = S.pinFrom:Lerp(over, go2) + UP * (0.5 * math.sin(math.pi * math.min(t / 0.2, 1)))
	local side = UP:Cross(dir)
	local floorAt = Vector3.new(lying.X, P.Y, lying.Z) - dir * 0.1
	local tilt = math.rad(15 - 10 * near) -- (up on straight arms, and down over them)
	tilt = S.pinTilt + (tilt - S.pinTilt) * go2 + math.rad(9) * breath - math.rad(7) * roar
	at += UP * (0.22 * breath - 0.4 * on) + side * (0.05 * roar * math.sin(r * 47))
	spider(dt, at, UP * math.cos(tilt) - dir * math.sin(tilt), dir * math.cos(tilt) + UP * math.sin(tilt), Vector3.zero, {
		still = true,
		loud = 1.8,
		low = 0.12 * near * (1 - breath) + 0.2 * roar,
		air = t < 0.16 and 0.95 or nil,
		grip = t >= 0.06 and { Left = floorAt + side * 1.5, Right = floorAt - side * 1.42 + dir * 0.4, n = UP } or nil,
	})
	show(CFrame.new(at), 1, 9, true)
	for _, p in eyes or {} do
		p.Parent = nil
	end
	local target = mine and lying or lying
	-- his head goes over while he looks; the roar whips it straight, and it shakes
	local roll = S.pinRoll * 34 * smooth((t - 0.45) / 0.6) * (1 - 0.85 * roar) + 5 * roar * math.sin(r * 39)
	fig:Look(target, smooth((t - 0.02) / 0.16), 96, roll)
	fig:Face({ stare = 1, smirk = 0.8 * (1 - near) * (1 - roar), grin = 0.95 * near * (1 - roar), roar = roar * (0.94 + 0.06 * math.sin(r * 53)) }, 1)
	local head = fig:Head()
	-- (his face right over yours, whatever the pose has made of his neck)
	if t > 0.12 then
		local want = ((head * CFrame.new(0, 0.3, -0.5)).Position - lying):Dot(dir)
		S.fix = math.clamp(S.fix + math.clamp(want, -1.2, 1.2) * (1 - math.exp(-dt * 9)), -2.2, 2.2)
	end
	local dark = smooth((t - LEN + 0.16) / 0.13)
	-- one light, low beside your ear: half of his face, and the water on it
	lampPart.CFrame = CFrame.new(lying + side * (S.pinRoll * 1.5) + UP * 0.25 + dir * 0.3)
	S.bright = (0.55 + 1.5 * roar - 0.9 * on) * (1 - dark)
	light.Brightness = S.bright
	M.At = at
	if mine then
		local c = S.pc
		if c then
			c.drip.WorldPosition = (head * CFrame.new(0, -0.12, -0.5)).Position
			player:SetAttribute("EHTorchDipAt", os.clock() - 0.31 * math.min(1, t / 0.2)) -- (held at the bottom of its dip)
			for p in c.hid do
				if p.Parent then
					p.LocalTransparencyModifier = 1
				end
			end
			local k = math.clamp(t / 0.24, 0, 1)
			local start = c.cf.Position
			local x = start:Lerp(lying, 1 - (1 - k) ^ 2)
			local y = start.Y + (lying.Y - start.Y) * k * k -- (a fall)
			local after = t - 0.24
			if after > 0 then
				y += 0.3 * math.exp(-after * 9) * math.abs(math.sin(after * 17)) -- your head comes off the floor once
			end
			local calm = player:GetAttribute("EHReduceMotion") == true and 0.3 or 1
			local p = Vector3.new(x.X, y, x.Z)
			local face = (head * CFrame.new(0, 0.3 - 0.14 * roar, -0.45)).Position
			p = p:Lerp(face, 0.5 * on) -- (nearer, until it is only his mouth)
			local see = CFrame.lookAt(p, face, (dir + UP * 0.02).Unit)
			local shake = after > 0 and math.exp(-after * 7) * 0.07 * calm or 0
			local trem = (0.004 * near + 0.03 * roar * (1 - 0.4 * on)) * calm
			cam.CFrame = CFrame.new(p) * c.cf.Rotation:Lerp(see.Rotation, smooth(t / 0.2)) * CFrame.Angles(shake * math.sin(after * 41) + trem * math.sin(t * 53), trem * math.sin(t * 61 + 1), shake * math.sin(after * 33 + 1))
			cam.FieldOfView = c.fov + (56 - c.fov) * smooth((t - 0.15) / 0.9) + 20 * roar
			Mono.Set(0.6 * smooth(t / 0.25), 0.03 + 0.97 * dark)
			-- the same black the catch uses: it is shut here and nobody opens it in between
			local pg = player:FindFirstChild("PlayerGui")
			local g = pg and pg:FindFirstChild("MartyJumpscare")
			if g and dark > 0 then
				g.Enabled, g.Black.Visible = true, true
				g.Black.BackgroundTransparency = 1 - dark
				c.shut = g
			end
		end
	end
	once("floor", 0.22, function()
		Noise.Limb(lying, 1.5, false)
		Noise.Palm(floorAt + side * 1.5, 1.6)
		Noise.Palm(floorAt - side * 1.4, 1.6)
		if mine then
			require(Shared.Utilities.MartyFear).Duck(LEN, 0.08)
		end
	end)
	once("neck", 0.55, function()
		Noise.Play("Joints", head.Position, 1.1)
	end)
	once("breath", 0.8, function()
		Noise.Play("Breath", head.Position, 1.7, 0.8)
	end)
	once("in", ROAR - 0.34, function()
		Noise.Play("Inhale", head.Position, 1.8, 1.15)
	end)
	once("roar", ROAR, function()
		if mine then
			require(Shared.Utilities.MartyCatch).Roar(LEN - ROAR + 0.1)
		else
			Noise.Scream(head.Position, 0.8)
		end
		Fear.Kick(1)
	end)
	Fear.Near("F2", 4, 0.3)
	S.instant = true
	return true
end
-- (R108) HUNT 1: up a pillar, along the ceiling, and down on you (Floors.MartyF2 'Roof'). One step at a time, the same on every screen
local function high(floor, off, eye, dt, root)
	local name, a, b, at0 = floor:GetAttribute("F2High"), floor:GetAttribute("F2HighA"), floor:GetAttribute("F2HighB"), floor:GetAttribute("F2HighAt")
	if not name or typeof(a) ~= "Vector3" or typeof(b) ~= "Vector3" or not at0 then
		return false
	end
	local dur = math.max(floor:GetAttribute("F2HighDur") or 1, 0.05)
	local c = floor:GetAttribute("F2HighC")
	local x = now() - at0
	local u = math.clamp(x / dur, 0, 1)
	if S.highAt ~= at0 then
		S.highAt = at0
		S.highFrom = name == "On" and S.cf and (S.cf.Position - a - off).Magnitude < 9 and S.cf.Position or a + off
		if name == "On" then
			Noise.Play("Come", a + off + UP * 3, 1)
		elseif name == "Coil" then
			Noise.Play("Joints", b + off, 1.6)
			Noise.Play("Clicks", b + off - UP * 12, 1.4)
			Beats.Burst(b + off - UP * 0.6, "Mist", dur, { Rate = 60, Color = ColorSequence.new(Color3.fromRGB(110, 104, 92)), Size = NumberSequence.new(0.25, 0.9), EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(24, 24), Speed = NumberRange.new(3, 9), Acceleration = Vector3.new(0, -22, 0), Lifetime = NumberRange.new(1.1, 1.7) })
		elseif name == "Drop" then
			Noise.Play("Shriek", a + off, 1.4)
			Fear.Kick(0.8)
		elseif name == "Land" then
			local q = b + off
			Noise.Play("Slam", q, 1.4)
			Noise.Limb(q, 1.8, false)
			FX.Shake(0.3, 0.45, q)
			if inPool(b.X, b.Z) then
				splash(Vector3.new(q.X, off.Y + 2.1, q.Z), true)
			end
		end
	end
	local A, B = S.highFrom or a + off, b + off
	local n = typeof(c) == "Vector3" and flat(a - c).Magnitude > 0.2 and flat((name == "On" and b or a) - c).Unit or NORTH
	local go2 = flat(B - A)
	go2 = go2.Magnitude > 0.2 and go2.Unit or S.dir or NORTH
	local p, up, look2, v, o = A:Lerp(B, u), UP, go2, Vector3.zero, { loud = 1.3 }
	if name == "On" then
		p += UP * (4 * 1.2 * u * (1 - u))
		up, look2, o.air = UP:Lerp(n, smooth(u)), go2:Lerp(UP, smooth(u)), math.min(u, 0.99)
		v = go2 * 20
	elseif name == "Up" then
		-- hand over hand, and round to the corner that faces you
		local n1 = flat(b - c).Unit
		local w = math.atan2(n:Cross(n1).Y, n:Dot(n1))
		local n2 = CFrame.fromAxisAngle(UP, w * smooth(u)):VectorToWorldSpace(n)
		local r0 = 1.57
		p = Vector3.new(c.X, 0, c.Z) + flat(off) + n2 * r0 + UP * (A.Y + (B.Y - A.Y) * u)
		local round = UP:Cross(n2) * (w * r0 / dur)
		up, v = n2, UP * ((B.Y - A.Y) / dur) + round
		look2 = (UP + round * 0.06).Unit
		o.round = { c = c + off, axis = UP, r = r0 }
	elseif name == "Flare" then
		-- the head of the pillar opens like a funnel: he goes out along the inside of it, back to the floor
		local n1 = flat(b - c).Unit
		up, look2, v = (DOWN * 0.84 + n1 * 0.54).Unit, (B - A).Unit, (B - A) / dur
	elseif name == "Roof" then
		up, v = DOWN, (B - A) / dur
	elseif name == "Coil" then
		up, o.low = DOWN, 0.95 * smooth(u * 1.6)
		p += Vector3.new(math.sin(x * 47), 0, math.cos(x * 39)) * 0.05
		look2 = flat(root.Position - p).Magnitude > 0.5 and flat(root.Position - p).Unit or S.dir or NORTH
	elseif name == "Drop" then
		p = Vector3.new(p.X, A.Y - (A.Y - B.Y) * u * u, p.Z)
		up = (DOWN * (1 - smooth(u * 1.5)) + UP * smooth(u * 1.5) + go2:Cross(UP) * math.sin(math.pi * math.min(u * 1.5, 1))).Unit
		o.air, v = math.min(u, 0.99), go2 * 20
	else
		o.low = 1 - smooth(u)
		v = Vector3.zero
		look2 = S.dir or go2
	end
	up = up.Magnitude > 0.05 and up.Unit or UP
	look2 = look2 - up * look2:Dot(up)
	look2 = look2.Magnitude > 0.05 and look2.Unit or flat(up:Cross(Vector3.new(1, 0, 0.01))).Unit
	if name == "Roof" or name == "Coil" or name == "Drop" or name == "Land" then
		S.dir = flat(look2).Magnitude > 0.1 and flat(look2).Unit or S.dir
	end
	spider(dt, p, up, look2, v, o)
	show(CFrame.new(p), (name == "Roof" or name == "Coil" or name == "Flare") and 1.3 or 2.1, 16, true)
	lampPart.CFrame = CFrame.new(p + up * 4 + look2 * 3)
	look(eye, (name == "Up" or name == "Flare") and 0.4 or 1, dt)
	M.At = Vector3.new(p.X, off.Y + 2.3, p.Z)
	S.p, S.hv, S.tilt = Vector3.new(p.X, off.Y + 2.3, p.Z), Vector3.zero, 0
	Fear.Near("F2", math.max(6, flat(root.Position - p).Magnitude), 0.3)
	return true
end
-- (R108) HUNT 2: the water is over your boots, and he is under it (Floors.MartyF2 'Under'). A wake; it boils; then he is out of it beside you, and under again
local function under(floor, off, eye, dt, level)
	local root = myRoot()
	local t0, p0 = floor:GetAttribute("F2HuntAt"), floor:GetAttribute("F2Pos")
	if not root or not t0 or typeof(p0) ~= "Vector3" then
		return false
	end
	if S.floodAt ~= t0 then
		S.floodAt = t0
		S.up, S.boil, S.wp = nil, nil, nil
		Noise.Play("Groan", root.Position - UP * 3, 1.4)
		Noise.Play("Gurgle", root.Position - UP * 3, 1)
		Fear.Kick(0.7)
		if root.Position.Y - off.Y < 12 then
			word("THE WATER")
		end
	end
	local top = math.max(level, off.Y + 2.1)
	local boil, up1, P = floor:GetAttribute("F2BoilAt"), floor:GetAttribute("F2BurstAt"), floor:GetAttribute("F2Burst")
	local x = up1 and now() - up1 or 99
	if typeof(P) == "Vector3" and x < 1.15 and boil and up1 >= boil then
		if S.sunkAt == up1 then
			return false
		end
		-- straight up out of it, both arms over his head, down across the place where you were, and back
		P += off
		local to = flat(root.Position - P)
		if S.up ~= up1 then
			S.up = up1
			S.upDir = to.Magnitude > 0.3 and to.Unit or S.upDir or NORTH
			gait:Reset()
			splash(Vector3.new(P.X, top, P.Z), true)
			Noise.Play("Shriek", P + UP * 3, 1.3)
			Noise.Hit(P + UP * 2, 0.8)
			FX.Shake(0.3, 0.5, P)
			Fear.Kick(1)
			if to.Magnitude < 8 then
				Beats.Soak(0.7)
			end
		end
		local d = S.upDir
		local k = smooth(x / 0.17) * (1 - smooth((x - 0.62) / 0.42))
		local tilt = math.rad(58) * k
		-- (his knees stay on the floor: his chest goes up by what his back is long)
		local back = 2.6
		local base = Vector3.new(P.X, off.Y + 2.32, P.Z) - d * 2.2
		local at = base + (d * math.cos(tilt) + UP * math.sin(tilt)) * back + d * (1.2 * smooth((x - 0.1) / 0.3))
		local side = UP:Cross(d)
		local reach = base + d * (4.6 + 1.4 * smooth((x - 0.15) / 0.25)) + UP * (4.4 - 3.9 * smooth((x - 0.3) / 0.16))
		spider(dt, at, UP * math.cos(tilt) - d * math.sin(tilt), d * math.cos(tilt) + UP * math.sin(tilt), Vector3.zero, {
			loud = 1.4,
			low = 0.7 * (1 - k),
			grip = { Left = reach + side * 1.3, Right = reach - side * 1.2 + UP * 0.4 * k, n = UP },
		})
		show(CFrame.new(at), 2.4, 16, true)
		lampPart.CFrame = CFrame.new(P + d * 4 + UP * 6)
		look(eye, 1, dt * 4)
		M.Wade, M.At = Vector3.new(P.X, top, P.Z), P
		if x > 0.74 then
			S.sunkAt = up1
			splash(Vector3.new(P.X, top, P.Z), true)
			leave(-UP * 6 - d * 4)
			return false
		end
		Fear.Near("F2", 6, 0.3)
		S.instant = true
		return true
	end
	-- the wake
	local v = floor:GetAttribute("F2Vel") or Vector3.zero
	local want = p0 + v * math.clamp(now() - (floor:GetAttribute("F2At") or 0), 0, 0.25) + off
	if level - off.Y > 3 and now() - t0 > Config.Hunt.Fill * 0.8 then
		S.wp = S.wp and (S.wp - want).Magnitude < 14 and S.wp:Lerp(want, 1 - math.exp(-dt * 9)) or want
		local p = Vector3.new(S.wp.X, top, S.wp.Z)
		M.Wade, M.At = p, p
		if boil and S.boil ~= boil and now() - boil < 1 then
			S.boil = boil
			Noise.Play("Gurgle", p, 1.6)
			Beats.Burst(p, "Boil", Config.Hunt.Boil, { Rate = 60 })
			Beats.Burst(p, "Spray", Config.Hunt.Boil, { Rate = 46, Speed = NumberRange.new(4, 9), EmissionDirection = Enum.NormalId.Top })
			Fear.Kick(0.6)
		elseif os.clock() > (S.wakeAt or 0) and v.Magnitude > 2 then
			S.wakeAt = os.clock() + 0.3
			splash(p + v.Unit * 1.5, false)
		end
		Fear.Near("F2", math.max(7, flat(root.Position - p).Magnitude), 0.3)
		Fear.From(p, 0.3)
	end
	return false -- (nothing of him shows)
end
local function hunt(floor, off, eye, dt, mode)
	local p0, v = floor:GetAttribute("F2Pos"), floor:GetAttribute("F2Vel") or Vector3.zero
	local root = myRoot()
	if typeof(p0) ~= "Vector3" or not root then
		return false
	end
	local want = p0 + v * math.clamp(now() - (floor:GetAttribute("F2At") or 0), 0, 0.25) + off
	local t = STUDIO and floor:GetAttribute("F2Freeze") or now() - (floor:GetAttribute("F2HuntAt") or 0)
	local leap = Config.Hunt.Leap
	S.instant = true
	if S.huntAt ~= floor:GetAttribute("F2HuntAt") then
		S.huntAt = floor:GetAttribute("F2HuntAt")
		S.p, S.dir = want, unit(flat(root.Position - want), NORTH)
		S.hv, S.tilt = Vector3.zero, nil
		splash(want, true)
		Noise.Play("Shriek", want + Vector3.new(0, 4, 0), 1.2)
		Fear.Kick(1)
		if root.Position.Y - off.Y < 12 and flat(root.Position - want).Magnitude < 130 then
			word("RUN")
		end
	end
	M.At = want
	local la, lb = floor:GetAttribute("F2LeapA"), floor:GetAttribute("F2LeapB")
	if t < leap and typeof(la) == "Vector3" and typeof(lb) == "Vector3" then
		-- (R107) his hands slam down on the rim, he folds up behind them with his eyes on you, and then all of him goes at once: one arc from the water
		-- to the floor in front of you, nose up, then nose down, hands first
		local G, rim = Config.Hunt.Gather, floor:GetAttribute("F2PopRim") or NORTH
		la += off
		lb += off
		local to = flat(lb - la)
		to = to.Magnitude > 0.5 and to.Unit or flat(root.Position - la).Unit
		local side = UP:Cross(rim)
		local edge = la + rim * 2.15
		local up1 = smooth(t / 0.15)
		local fold = smooth((t - 0.14) / (G - 0.14))
		local from = la + rim * (-1.5 + 0.9 * up1 - 0.7 * fold) + Vector3.new(0, -7.6 + 5.7 * up1 - 1.3 * fold, 0)
		if t < G then
			local tilt = math.rad(48 - 14 * fold)
			S.dir, S.tilt = to, tilt
			spider(dt, from, UP * math.cos(tilt) - rim * math.sin(tilt), rim * math.cos(tilt) + UP * math.sin(tilt), Vector3.zero, {
				air = 0.6,
				low = fold,
				loud = 1.6,
				grip = { Left = edge + side * 1.75, Right = edge - side * 1.6 + rim * 0.35, n = UP },
			})
			show(CFrame.new(from), 2.2, 18, true)
			lampPart.CFrame = CFrame.new(edge + rim * 1.5 + UP * 3.4)
		else
			if S.offAt ~= S.huntAt then
				S.offAt = S.huntAt
				splash(Vector3.new(la.X, off.Y + 2.1, la.Z), true)
				Noise.Play("Come", from + UP * 3, 1.2)
			end
			local T = leap - G
			local at, tilt = M.Arc(from, lb, (t - G) / T, 3.4, T)
			S.dir, S.tilt = to, tilt
			local way = rim:Lerp(to, smooth((t - G) / (T * 0.45)))
			way = way.Magnitude > 0.1 and way.Unit or to
			spider(dt, at, UP * math.cos(tilt) - way * math.sin(tilt), way * math.cos(tilt) + UP * math.sin(tilt), way * 20, { air = math.min((t - G) / T, 0.99), loud = 1.5 })
			show(CFrame.new(at), 2.2, 18, true)
			lampPart.CFrame = CFrame.new(at + to * 4 + UP * 3)
		end
		look(eye, 1, dt)
		S.p = want
		return true
	end
	if mode == "Hunt" and high(floor, off, eye, dt, root) then
		return true
	end
	-- (R107) the pounce. First he goes down on his hands (he comes to a stop, and there is one breath in); then he is in the air
	local pa, fly, squat = floor:GetAttribute("F2PounceAt"), floor:GetAttribute("F2FlyAt"), 0
	if pa and pa > (S.huntAt or 0) and mode == "Hunt" then
		local a, b, air = floor:GetAttribute("F2PounceA"), floor:GetAttribute("F2PounceB"), Config.Hunt.Fly
		if S.pounceAt ~= pa then
			S.pounceAt = pa
			Noise.Play("Inhale", want + UP * 2, 1.3)
			Noise.Play("Joints", want + UP * 2, 0.8)
		end
		if not fly or fly < pa then
			squat = smooth((now() - pa) / 0.24)
			S.dir = turn(S.dir, root.Position - want, 12, dt)
		elseif now() - fly < air and typeof(a) == "Vector3" and typeof(b) == "Vector3" then
			if S.flyAt ~= fly then
				S.flyAt = fly
				S.flyFrom, S.flySeen = S.p or a + off, now() -- (the news comes a moment late: he starts from where he is and is down on time all the same)
				Noise.Play("Shriek", want + UP * 2, 1.3)
				Fear.Kick(0.8)
			end
			local u = (now() - S.flySeen) / math.max(fly + air - S.flySeen, 0.12)
			local to = flat(b - a)
			to = to.Magnitude > 0.1 and to.Unit or S.dir
			local at, tilt = M.Arc(S.flyFrom, b + off, u, 2.5, air)
			tilt = toward(S.tilt or 0, tilt, 16, dt)
			S.dir, S.tilt = turn(S.dir, to, 14, dt), tilt
			to = S.dir
			spider(dt, at, UP * math.cos(tilt) - to * math.sin(tilt), to * math.cos(tilt) + UP * math.sin(tilt), to * 24, { air = math.min(u, 0.99), loud = 1.6 })
			show(CFrame.new(at), 2.2, 18, true)
			lampPart.CFrame = CFrame.new(at + to * 4 + UP * 2)
			look(eye, 1, dt)
			S.p, S.hv = Vector3.new(at.X, want.Y, at.Z), to * 14
			Fear.Near("F2", 6, 0.3)
			return true
		else
			squat = 1 - smooth((now() - fly - air - 0.35) / 0.45) -- (missed: he slides on past, low, and has to gather himself again)
		end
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
	local o, vel = { low = squat }, flat(S.hv)
	if mode == "Slam" then
		local at = floor:GetAttribute("F2SlamAt")
		if S.slam ~= at then
			S.slam = at
			Noise.Play("Slam", p + Vector3.new(0, 3, 0), 1.2)
			Noise.Play("Shriek", p + Vector3.new(0, 3, 0), 0.8)
			Fear.Kick(0.9)
		end
		local to = flat(eye - p)
		S.dir = turn(S.dir, to, 8, dt)
		vel = Vector3.zero
		o.low = 0.5 + 0.35 * math.sin(now() * 5) -- (he rocks on his hands: he wants in)
	elseif vel.Magnitude > 0.5 then
		S.dir = turn(S.dir, vel, 11, dt)
	end
	if air then
		local j = floor:GetAttribute("F2JumpAt")
		o.air = j and math.clamp((now() - j) / 0.85, 0, 0.99) or 0.5
	end
	local sink, want2 = 0, air and math.clamp(v.Y / 26, -0.8, 0.8) or 0
	local dive = floor:GetAttribute("F2DiveAt")
	if mode == "Dive" and dive and dive > (S.huntAt or 0) then
		-- one jump, hands first, and the water closes
		-- (R109: and at the water's skin he breaks up. Nobody sees him swim away)
		if S.dvAt == dive then
			return false
		end
		local u = math.clamp((now() - dive) / 0.55, 0, 1)
		if S.dive ~= dive then
			S.dive = dive
			Noise.Play("Come", p, 0.7)
		end
		sink, want2 = 2.4 * math.sin(math.pi * math.min(u * 1.7, 1)) - 11 * u * u, 0.5 - 1.7 * u
		o.air = math.min(0.35 + u, 0.99)
		vel = (S.dir or NORTH) * 12
		if u >= 0.5 then
			S.dvAt = dive
			splash(Vector3.new(p.X, off.Y + 2.1, p.Z), true)
			leave((S.dir or NORTH) * 11 - UP * 13)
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
-- lamps he has burst (ClearwellController asks)
M.Burst = {}
-- the pools: the only places where he can go under. The tank floor is concrete between them
local function poolAt(x, z) -- the middle of the pool nearest to this place (in-game coordinates)
	local bx, bz, best = 0, -208, 1e9
	for px = -120, 120, 24 do
		for pz = -88, -280, -24 do
			if inPool(px, pz) then
				local d = (px - x) ^ 2 + (pz - z) ^ 2
				if d < best then
					bx, bz, best = px, pz, d
				end
			end
		end
	end
	return bx, bz, math.sqrt(best)
end
M.PoolAt = poolAt
local function dive(_, vel)
	leave(vel.Magnitude > 24 and vel.Unit * 24 or vel)
end
M.Dark = false -- the tank lamps are out (his shadow needs the dark)
local function endScare()
	M.Dark = false
	Strange.Clear()
	Beats.Clear()
end
-- (R105) THE ONES THAT WATCH YOU: no path, they answer what you do. who = the crew member it is about (everybody sees the same thing)
local LIVE = {}
local function whoRoot(floor)
	local p = Players:GetPlayerByUserId(floor:GetAttribute("F2ScareWho") or 0)
	return p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end
-- the winch: what you pulled up pulls back
function LIVE.Tug(floor, off, eye, dt, t, first)
	local rim = floor:GetAttribute("F2ScareP") + off -- (the water's edge in front of the winch; the crew stands on its +Z side)
	if first then
		S.sunk = false
		splash(rim - NORTH * 3, true)
		Fear.Kick(1)
		Noise.Hit(rim, 1.1)
		Noise.Play("Shriek", rim, 1.2)
		FX.Shake(0.34, 0.6, rim)
		local r = myRoot()
		if r and flat(r.Position - rim).Magnitude < 7 and not r.Anchored then
			r.AssemblyLinearVelocity += Vector3.new(0, 0, -15) -- (R108: you have hold of the crank, and it goes)
		end
	end
	local up = 1.25
	local k = smooth(t / 0.2) * (1 - smooth((t - up) / 0.35))
	local tilt = math.rad(42 + 14 * k)
	local wild = smooth(t / 0.2) * (1 - smooth((t - 1.1) / 0.2)) -- (he does not hang there: he hauls)
	local body = rim + NORTH * (-3.4 + 1.9 * k + 0.35 * wild * math.sin(t * 15)) + UP * (-7.4 + 7.1 * k + 0.3 * wild * math.sin(t * 19)) + Vector3.new(0.45 * wild * math.sin(t * 11), 0, 0)
	local side = UP:Cross(NORTH)
	spider(dt, body, UP * math.cos(tilt) - NORTH * math.sin(tilt), NORTH * math.cos(tilt) + UP * math.sin(tilt), Vector3.zero, {
		air = 0.6,
		loud = 1.6,
		grip = t < up + 0.05 and { Left = rim + side * 1.5 + NORTH * 0.7, Right = rim - side * 1.7 + NORTH * (t > 0.45 and 1.9 or 1), n = UP } or nil,
	})
	show(CFrame.new(body), 2.2, 16, true)
	lampPart.CFrame = CFrame.new(rim + NORTH * 3 + UP * 4)
	look(eye, 1, dt)
	if t > up then
		splash(rim - NORTH * 3, true)
		leave(-UP * 12 - NORTH * 6)
		return false
	end
	return true
end
local kit = {
	S = S,
	M = M,
	spider = spider,
	show = show,
	look = look,
	splash = splash,
	dive = dive,
	leave = leave,
	pose = pose,
	inPool = inPool,
	myRoot = myRoot,
	whoRoot = whoRoot,
	now = now,
	smooth = smooth,
	flat = flat,
	frame = frame,
	toward = toward,
	fig = function()
		return fig
	end,
	gait = function()
		return gait
	end,
	lamp = function()
		return lampPart, light
	end,
}
Strange.Install(LIVE, kit)
Beats.Install(LIVE, kit)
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
		S.path = LIVE[id] and { len = 0 } or Scares.Build(id, floor:GetAttribute("F2ScareP"), level - off.Y, floor:GetAttribute("F2ScareQ") or root.Position - off, floor:GetAttribute("F2Lamped"))
		S.seg = 0
		S.sp, S.sn, S.sl = nil, nil, nil
		gait:Reset()
		if not S.path then
			S.scareDone = t0
			return false
		end
		local at = not LIVE[id] and Scares.At(S.path, 0) + off or nil
		local _ = at and Noise.Play(id == "Shot" and "Come" or "Scratch", at, 1)
		for _, d in skin do
			if d:IsA("BasePart") then
				d.CastShadow = true
			end
		end
	end
	if LIVE[id] then
		S.instant = id ~= "Glass" and id ~= "Mirror"
		local first = S.scareFirst
		S.scareFirst = false
		if LIVE[id](floor, off, eye, dt, t, first, level) then
			return true
		end
		endScare()
		S.scareDone, S.live = t0, nil
		return false
	end
	local P = S.path
	local p, n, dir, kind, along, seg, done, e = Scares.At(P, t)
	M.Dark = id == "Above" and t < P.len + 0.2
	if done then
		local last = P.seg[#P.seg]
		if last.tag == "over" and S.sp then
			-- (he is through the surface: from here on he swims)
			local q, to = S.sp, last.b + off
			splash(Vector3.new(q.X, math.max(level, off.Y + 2.1), q.Z), true)
			dive(q, (to - q).Unit * 20)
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
			if id == "Above" then -- (what he shakes loose comes down into your face)
				FX.Shake(0.035, 0.12)
				if flat(c.pos - root.Position).Magnitude < 30 then
					Beats.Burst(c.pos - UP * 0.3, "Mist", 0.1, { Rate = 46, Color = ColorSequence.new(Color3.fromRGB(96, 90, 80)), Size = NumberSequence.new(0.3, 1.1), EmissionDirection = Enum.NormalId.Bottom, Speed = NumberRange.new(2, 6), Acceleration = Vector3.new(0, -16, 0), Lifetime = NumberRange.new(1.1, 1.9) })
				end
			end
		end,
	})
	show(CFrame.new(p), id == "Shower" and 1.1 or id == "Above" and 0.5 or 2.2, id == "Shower" and 11 or 17, true)
	lampPart.CFrame = CFrame.new(p + S.sn * 4.6 + S.face * 3.2)
	look(eye, (kind == "wait" or d < 40) and 1 or 0.4, dt)
	if seg ~= S.seg then -- something begins
		S.seg = seg
		if e.tag == "cling" then
			Noise.Play("Joints", p, 0.7)
		elseif e.tag == "past" then
			Noise.Play("Shriek", p, 1.3)
			Fear.Kick(1)
		elseif e.tag == "over" and id == "Shot" then
			-- he is level with your shoulder in this moment
			if d < 12 then
				Beats.Torch(1)
				FX.Shake(0.26, 0.4)
				Noise.Hit(p, 1)
				Noise.Cloth(p, 1.6, 1.3)
			end
		elseif e.tag == "rip" then
			local c = Refs.Find(floor, "ShowerCurtain")
			c = c and c:FindFirstChildWhichIsA("BasePart", true)
			if c and not c:GetAttribute("Open") then
				c:SetAttribute("Open", true)
				-- (torn along its rail to one side: it bunches up)
				game:GetService("TweenService"):Create(c, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(1.35, c.Size.Y, c.Size.Z * 1.5), CFrame = c.CFrame * CFrame.new(-c.Size.X / 2 + 0.68, 0, 0) }):Play()
				Noise.Cloth(c.Position, 1.8, 1.2)
				Noise.Play("Pipe", c.Position, 0.8, 1.3)
			end
			Fear.Kick(d < 40 and 0.7 or 0.3)
		elseif e.tag == "drain" then
			Noise.Play("Hiss", p, 1.2)
			Fear.Kick(d < 40 and 0.8 or 0.3)
		elseif e.tag == "gone" then
			splash(p, true)
			Noise.Play("Gone", p, 1.1)
			for n = 1, 5 do
				task.delay(0.14 * n, Noise.Duct, p - UP * 2, 1 - 0.15 * n, 0.95 - 0.05 * n)
			end
		end
	end
	Fear.Near("F2", math.max(10, d), 0.4)
	S.instant = true
	return true
end

-- somebody walks past in the full tank
local IN, STAND, OUT, PACE = 3.6, 1.05, 1.5, 4.1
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
	require(Shared.Utilities.ClearwellWater).ClearUntil = os.clock() + 0.4
	S.passX = S.passX or math.clamp(root.Position.X - off.X, -124, 124)
	S.side = S.side or (S.passX > 0 and -1 or 1)
	local stand = t >= IN and t < IN + STAND
	-- The reflection slows to a stop, then leaves while still watching the old position.
	local depart = math.max(0, t - IN - STAND)
	local left = math.max(IN - t, 0)
	local function travel(u, speed, ramp)
		return speed * (u < ramp and u * u / (2 * ramp) or u - ramp * 0.5)
	end
	local x = travel(depart, 15, .28) - travel(left, PACE, .38)
	local p, dir, foot = go(Vector3.new(off.X + S.passX + (S.passX > 0 and -3 or 3) + x * S.side, 0, off.Z - 69.8), dt, stand and Vector3.new(0, 0, 1) or nil)
	show(frame(Vector3.new(p.X, level - 0.35, p.Z), DOWN, dir), 3, 18)
	local beat = t - IN
	if beat >= .21 then
		if not S.passHit then
			S.passHit = true
			S.passEye = eye
			Fear.Kick(0.52)
			Noise.Play("Joints", Vector3.new(p.X, level, p.Z), 1.15)
		end
		-- His gaze catches up, then stays where the player used to be.
		local lock = smooth((beat - .21) / .19)
		local release = smooth((depart - .25) / .62)
		local aim = eye:Lerp(S.passEye, smooth((beat - .51) / .35))
		S.lk = lock * (1 - release)
		fig:Look(aim, S.lk, 106, 13 * S.lk)
		fig:Face({ stare = lock, smirk = smooth((beat - .49) / .32) * (1 - release) }, 1)
	else
		look(eye, 0, dt)
	end
	if stand then
		foot = false
	end
	if foot then
		Steps.Strike(Vector3.new(p.X, off.Y + 20, off.Z - 57), Vector3.new(0, 0, 1), S.phase, 26, S.vel)
	end
	return true
end

-- up out of the black: first the top of his head, then his eyes, then his shoulders
local function rise(floor, off, eye, dt, level)
	local t = now() - (floor:GetAttribute("F2RiseAt") or now())
	local open = floor:GetAttribute("DoorAt")
	if open and (S.p or S.lungeAt == open) then
		-- (R108) the wheel comes round for the last time: out of the water, and into the rail beside your elbow. It holds
		local x, me = now() - open, myRoot()
		if S.lungeAt ~= open then
			S.lungeAt = open
			S.lunge = Vector3.new(S.p.X, (S.y or level - 6) + 1.2, S.p.Z) -- (his chest starts where it was, in the water)
			local mx = me and me.Position.X - off.X or 10
			S.rail = Vector3.new(math.clamp(mx + (mx > 0 and -2.4 or 2.4), -14, 14) + off.X, off.Y + 21.4, off.Z - 63.4)
			splash(Vector3.new(S.p.X, level, S.p.Z), true)
			Noise.Play("Shriek", S.lunge, 1.3)
		end
		local T = 0.3
		if x < T then
			local at, tilt = M.Arc(S.lunge, S.rail, x / T, 1.2, T)
			spider(dt, at, UP * math.cos(tilt) - NORTH * math.sin(tilt), NORTH * math.cos(tilt) + UP * math.sin(tilt), NORTH * 26, { air = math.min(x / T, 0.99), loud = 1.6 })
			show(CFrame.new(at), 2.4, 16, true)
			look(eye, 1, dt * 4)
			M.Wade = Vector3.new(at.X, level, at.Z)
			return true
		end
		if not S.clang then
			S.clang = true
			Noise.Play("Pipe", S.rail, 1.5)
			Noise.Play("Slam", S.rail, 1.2)
			Noise.Hit(S.rail, 1.1)
			Fear.Kick(1)
			FX.Shake(0.34, 0.6, S.rail)
			splash(S.rail, true)
		end
		x -= T
		if x > 1.5 then -- (gone. He is on his way to the door)
			return false
		end
		-- Brace on the rail before reaching.
		-- One impact, a fixed palm, then the second hand reaches past the rail.
		if S.railGone then return false end
		local jerk = math.sin(x * 19) * math.exp(-x * 4)
		if x > 1.02 then
			S.railGone = true
			splash(Vector3.new(S.rail.X, level, S.rail.Z), true)
			leave(-UP * 12 - NORTH * 5)
			return false
		end
		local down = smooth((x - .81) / .21)
		local reach = smooth((x - .29) / .23) * (1 - smooth((x - .68) / .2))
		local at = S.rail + NORTH * (.32 * jerk + .22 * reach) - UP * (1.15 * down)
		local side = UP:Cross(NORTH)
		local top = Vector3.new(S.rail.X, off.Y + 23.5, off.Z - 61.95)
		local hand = top - side * (1.2 - .4 * reach) + NORTH * (1.7 * reach) + UP * (.36 * math.sin(math.pi * reach))
		spider(dt, at, (UP * 0.62 - NORTH * 0.78).Unit, (NORTH * 0.62 + UP * 0.78).Unit, Vector3.zero, {
			loud = 1.6, air = 0.4,
			grip = down < 0.42 and { Left = top + side * 1.3, Right = hand, n = UP } or nil,
		})
		show(CFrame.new(at), 2.4, 16, true)
		lampPart.CFrame = CFrame.new(at + NORTH * 4.5 + UP * 1.5)
		look(eye, 1, dt * 4)
		M.Wade = Vector3.new(at.X, level, at.Z)
		Fear.Near("F2", 5, 0.4)
		S.instant = true
		return true
	end
	S.near = toward(S.near or 0, floor:GetAttribute("F2Near") or 0, 1.1, dt)
	local root = myRoot()
	local x = root and math.clamp(root.Position.X - off.X, -16, 16) * 0.7 or 0
	S.rx = toward(S.rx or x, x, 0.5, dt)
	local at = Vector3.new(off.X + S.rx, 0, off.Z - 77 + 11 * S.near)
	local p, dir = go(at, dt, flat(eye - at), true)
	-- (he does not swim: he glides, upright, and the water closes round him)
	pose("wade", dt, 0.4, function()
		fig:Pose("S1")
	end)
	-- Hold at eye height before the shoulders break the surface.
	local breath = .105 * math.sin(t * 1.67) + .036 * math.sin(t * 3.17)
	local reveal = .76 * smooth(t / 1.65) + .24 * smooth((t - 2.43) / .68)
	S.y = level - 8.2 + 2.2 * reveal + 2 * S.near + breath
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
	local y, up, air, dir = 20, UP, nil, NORTH -- (y: the height of what he is on)
	if z < -55 then
		-- (R108: he does not rise through the air. He swims, and the wall comes first)
		local h = level - off.Y
		local at2 = Vector3.new(p.X, off.Y + h - 1.1, p.Z)
		swim(dt, at2, UP, NORTH, math.max(S.cv.Magnitude, 6))
		show(CFrame.new(at2), 1.9, 15, true)
		lampPart.CFrame = CFrame.new(at2 + UP * 3.4 + NORTH * 4)
		look(eye, 1, dt)
		M.Wade = Vector3.new(p.X, level, p.Z)
		if os.clock() > (S.wet or 0) then
			S.wet = os.clock() + 0.24
			splash(M.Wade + NORTH * 2, false)
		end
		if not S.hit then
			S.hit = true
			Noise.Hit(at2, 1)
			Fear.Kick(1)
		end
		Fear.Near("F2", root and (root.Position - at2).Magnitude or 40, 0.3)
		S.instant = true
		return true
	elseif z < -51 then
		-- one spring out of the water, hands to the underside of the lintel, and his body swings in after them
		local u = math.clamp((z + 55) / 4, 0, 1)
		local w = level - off.Y - 1.1
		if S.kind == "swim" then
			splash(Vector3.new(p.X, level, p.Z), true)
			Noise.Play("Come", p + UP * (off.Y + 26), 1)
		end
		local roll = math.pi * smooth((u - .18) / .82)
		y, up, air = w + (30.95 - w) * (1 - (1 - u) ^ 2), UP * math.cos(roll) + Vector3.xAxis * math.sin(roll), math.min(u, .99)
		dir = (NORTH + UP * (1.8 * (1 - u))).Unit
	elseif z < -32.6 then
		y, up = 30.95, DOWN
	else
		-- (R108) up over the lintel onto the ceiling of the hall, and along it over your head
		local u = math.clamp((z + 32.6) / 5, 0, 1)
		y, up = 30.95 + 5 * smooth(u), DOWN
		air = u < 1 and u or nil
		local drop = floor:GetAttribute("F2DropAt")
		if not drop and z > -16 then
			-- the doors are open and you are in there: back and forth over the way out
			S.prowl = (S.prowl or 0) + dt
			local w = 1.9
			local k = smooth(S.prowl / 0.6)
			p += Vector3.new(4.6 * k * math.sin(S.prowl * w), 0, 0)
			v = Vector3.new(4.6 * k * w * math.cos(S.prowl * w), 0, 0)
			if os.clock() > (S.voice or 0) then
				S.voice = os.clock() + 1.4 + math.random()
				Noise.Play(math.random() < 0.5 and "Clicks" or "Hiss", p + UP * (off.Y + 34), 1.1)
			end
		end
		if drop then
			-- down through the flood, in front of the doors, as they come together
			local x = now() - drop
			local bed = math.max(20, level > off.Y + 20 and 20 or 20)
			if S.dropAt ~= drop then
				S.dropAt = drop
				Noise.Play("Shriek", p + UP * (off.Y + 34), 1.4)
				Fear.Kick(1)
			end
			local w = math.clamp(x / 0.52, 0, 1)
			local roll = math.pi * smooth(w * 1.3)
			y, up, air = 35.95 - (35.95 - bed) * w * w, -UP * math.cos(roll) + Vector3.xAxis * math.sin(roll), w < 1 and math.min(w, .99) or nil
			if w >= 1 and not S.landed then
				S.landed = true
				local q = Vector3.new(p.X, off.Y + 22, p.Z)
				splash(q, true)
				splash(q + Vector3.new(2, 0, 1), true)
				Noise.Hit(q, 1.3)
				Noise.Play("Slam", q, 1.4)
				FX.Shake(0.4, 0.7, q)
				Fear.Kick(1)
			end
			if w >= 1 then
				-- both hands for the gap: he throws himself at it, again and again
				local a = (x - 0.52) * 2.6
				local hit = math.abs(math.sin(a))
				p += NORTH * (1.5 * hit) + Vector3.new(0.8 * math.sin(a * 0.5), 0, 0)
				v = NORTH * (6 * math.cos(a) * (math.sin(a) < 0 and -1 or 1))
				local n = math.floor(a / math.pi + 0.5)
				if n ~= S.bang then
					S.bang = n
					Noise.Play("Slam", p + UP * (off.Y + 22) + NORTH * 2, 0.9)
					FX.Shake(0.12, 0.25)
				end
			end
		end
	end
	S.cu = unit((S.cu or up):Lerp(up, 1 - math.exp(-dt * 18)), up)
	S.y = off.Y + y
	local spot = Vector3.new(p.X, S.y, p.Z)
	spider(dt, spot, S.cu.Unit, dir, z > -25 and v or S.cv, { air = air, loud = 1.3, landed = function(c)
		if S.landed then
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
	-- (R109) he was on top of you already, and that was the scare: it is black, and it stays black until you hit the floor. No second one
	local pinned = S.pc ~= nil
	pinEnd(true)
	local ok, on = pcall(function()
		return require(Shared.Utilities.MartyCatch).Play(k, CFrame.lookAlong(feet, back), pinned and { black = true, len = floor:GetAttribute("F2KillLen") or 2.3 } or { source = function()
			-- (R112) the one who is on you, if he is there to be seen; else he is behind you, as before
			local m = type(fig) == "table" and fig.model
			return m and m.Parent and (m:GetPivot().Position - root.Position).Magnitude < 14 and m or nil
		end })
	end)
	if not (ok and on == true) then
		if not ok then
			warn("[F2 catch] " .. tostring(on))
		end
		if pinned then
			player:SetAttribute("EHCinematic", nil)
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
	pinEnd(false)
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
	S.offNow = off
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
	if S.pc and mode ~= "Pin" and player:GetAttribute("EHMartyKillAt") == nil and now() - (S.pinAt or 0) > Config.Hunt.Pin + 0.8 then
		pinEnd(false)
	end
	if player:GetAttribute("EHMartyKillAt") ~= nil or player:GetAttribute("EHCinematic") and not S.pc then
		hide()
		return
	elseif mode == "Pin" or S.pc then
		scene, run = "hunt", pin
	elseif mode == "Mole" then
		scene, run = "mole", mole
	elseif mode == "Under" then
		scene, run = "under", under
	elseif mode == "Hunt" or mode == "Dive" or mode == "Slam" then
		scene = "hunt"
		run = function(f, o, e, d)
			return hunt(f, o, e, d, mode)
		end
	elseif floor:GetAttribute("F2ScareAt") and (now() - floor:GetAttribute("F2ScareAt") < (floor:GetAttribute("F2ScareLen") or 8) or STUDIO and floor:GetAttribute("F2Freeze")) and S.scareDone ~= floor:GetAttribute("F2ScareAt") then
		scene, run = "scare", scare
	elseif mode == "Away" and player:GetAttribute("EHInVent") ~= nil and not S.ductDone then
		scene, run = "duct", function(f, o, e, d)
			local on, done = Strange.Duct(f, o, e, d)
			S.ductDone = done
			return on
		end
	elseif mode == "Rise" then
		scene, run = "end", rise
	elseif mode == "Come" then
		scene, run = "end", come
	elseif stage == "Drain" or stage == "Pillars" and level - off.Y > 8 then
		scene, run = "pass", passer
	end
	S.dt = dt
	if scene == nil and S.scene ~= nil and fig.shown and (S.offT or 0) < 0.05 then -- (a gap of a frame or two between two scenes is not the end of one)
		S.offT = (S.offT or 0) + dt
		return
	end
	if scene ~= S.scene then -- another place: he is not carried across the tank
		if S.scene ~= nil then
			if S.scene == "scare" then -- (R107: cut short is over. It does not go on with bodies that are gone)
				S.scareDone, S.live = S.scareAt, nil
			end
			endScare()
			leave() -- (R109: he goes, he is not switched off)
			hide()
		end
		S.scene = scene
	end
	local on = run ~= nil and run(floor, off, eye, dt, level)
	-- (out of the water, off a wall: he is there at once. The quiet ones come up slowly. And he never just stops being there)
	if on then
		S.offT = 0
		S.a = math.clamp((S.a or 0) + dt / (S.instant and 0.08 or 0.45), 0, 1)
		alpha(smooth(S.a))
	elseif fig and fig.shown then
		S.offT = (S.offT or 0) + dt
		if S.offT > 0.05 then
			leave()
			hide()
		end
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
