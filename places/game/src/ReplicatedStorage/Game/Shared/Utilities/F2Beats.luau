--!nonstrict
-- THE SCENES OF FLOOR 2'S TIMELINE (R108, Ryan's own list of eighteen moments). Client only. The server says which and when (Floors.F2Cues), so the whole crew
-- sees the same second. Installed into Utilities.MartyF2Client's list like F2Strange: f(floor, off, eye, dt, t, first, level) -> true while it lasts.
-- Rule for all of them: he never stands and never stares. He is on his way, he does something, he is gone.
--   Slap    the intercom is answered: three drops, and one wet hand on the glass over your head. It slides
--   Rain    the drops go up; he is head down on a pillar, and comes down on the beam behind you               SCREAM 1
--   Crack   something races up and down inside the hollow pillar, and a hand comes out of the split
--   Stair   he comes up the steps after you, one hand on the tread under your boots, one pull, and under
--   Mirror  what turns the wheel in the water under you is not you
-- Soak(k): water over your screen (StarterGui.ClearwellSoak). Torch(seconds): your torch is out that long
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Shared = game.ReplicatedStorage.Game.Shared
local Config = require(Shared.Config.Level2)
local Figure = require(Shared.Utilities.F3Figure)
local Noise = require(Shared.Utilities.MartyNoise)
local Fear = require(Shared.Utilities.FearPulse)
local MartyFear = require(Shared.Utilities.MartyFear)
local FX = require(Shared.Utilities.SetPieceFX)
local FXC = require(Shared.Config.FX)
local Refs = require(Shared.Utilities.FloorRefs)
local Water = require(Shared.Utilities.ClearwellWater)
local Fade = require(Shared.Utilities.F2Sound)
local player = Players.LocalPlayer
local V = Vector3.new
local UP, DOWN, NORTH, SOUTH = V(0, 1, 0), V(0, -1, 0), V(0, 0, 1), V(0, 0, -1)
local WATER = 2.1
local M, L = {}, {}
local K = nil
local trash = {}
local function keep(x)
	table.insert(trash, x)
	return x
end
function M.Clear()
	for _, x in trash do
		if typeof(x) == "Instance" then
			x:Destroy()
		else
			pcall(x.Destroy, x)
		end
	end
	table.clear(trash)
end
local function clip(id, at, vol, speed, from)
	Fade.One(id, at, vol, speed, { from = from, near = 14, far = 160 }) -- (R109: up on a slope, down on a slope, dull behind a wall)
end
M.Clip = clip
local function burst(at, kind, seconds, o)
	local a = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	a.WorldPosition = at
	FX.Burst(a, kind, seconds, o)
	Debris:AddItem(a, seconds + 3)
	return a
end
M.Burst = burst
function M.Torch(seconds)
	player:SetAttribute("EHTorchCutStart", os.clock())
	player:SetAttribute("EHTorchCutEnd", os.clock() + seconds)
end
-- drops on the glass of your eyes: they hang, and run
function M.Soak(k)
	local pg = player:FindFirstChild("PlayerGui")
	local g = pg and pg:FindFirstChild("ClearwellSoak")
	if not g then
		return
	end
	g.Enabled = true
	M.soakAt = os.clock()
	local mine = M.soakAt
	local film = g:FindFirstChild("Film")
	if film then
		film.BackgroundTransparency = 1 - 0.5 * k
		TweenService:Create(film, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
	end
	for _, d in g:GetChildren() do
		if d.Name == "Drop" then
			local home = d:GetAttribute("Home") or d.Position
			d:SetAttribute("Home", home)
			d.Position, d.BackgroundTransparency = home, 1 - (0.12 + 0.2 * math.random()) * k
			local run = 0.03 + math.random() * 0.22
			TweenService:Create(d, TweenInfo.new(2.2 + math.random() * 1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Position = home + UDim2.fromScale(0, run), BackgroundTransparency = 1 }):Play()
		end
	end
	task.delay(4.4, function()
		if M.soakAt == mine then
			g.Enabled = false
		end
	end)
end
-- the pool nearest to a place on the tank floor, at least so far from it
function M.Pool(p, off, near)
	local best, d = nil, 99
	for x = -120, 120, 24 do
		for z = -88, -280, -24 do
			if K.inPool(x, z) then
				local c = V(x, 0, z) + off
				local r = K.flat(c - p).Magnitude
				if r < d and r > (near or 0) then
					best, d = c, r
				end
			end
		end
	end
	return best
end
-- the concrete beams between the pools: where there is something to stand on
local function beam(p, off)
	local x, z = p.X - off.X, p.Z - off.Z
	local bx, bz = math.floor(x / 24) * 24 + 12, math.floor((z + 16) / 24) * 24 - 4
	if not K.inPool(x, z) and math.max(math.abs(x - bx), math.abs(z - bz)) > 2.6 then
		return p
	end
	if math.abs(x - bx) < math.abs(z - bz) then
		x = bx
		z = math.abs(z - bz) < 3.4 and bz + (z < bz and -3.4 or 3.4) or z
	else
		z = bz
		x = math.abs(x - bx) < 3.4 and bx + (x < bx and -3.4 or 3.4) or x
	end
	return V(math.clamp(x, -146, 146), 0, math.clamp(z, -308, -60)) + V(off.X, 0, off.Z)
end

------------------------------------------------------------------ 0:00
function L.Slap(floor, off)
	local at = floor:GetAttribute("F2ScareP") + off
	local model = Refs.Find(floor, "SkyPrint")
	local print_ = model and model:FindFirstChildWhichIsA("BasePart", true)
	MartyFear.Duck(2, 0.04)
	for i, w in { 0.25, 0.85, 1.3 } do
		task.delay(w, clip, Config.Sounds.drip, at + V(i - 2, -9, 1), 0.7, 0.9 + 0.1 * i)
	end
	task.delay(1.75, function()
		if not floor.Parent then
			return
		end
		require(Shared.Utilities.F2Dread).Dip(at.X - off.X, at.Z - off.Z, 26, 1.5)
		Noise.Palm(at, 2.4, 0.62)
		Noise.Limb(at, 2.2, true)
		clip(Config.Sounds.splash, at, 0.9, 1.35)
		Noise.Play("Slam", at, 0.5, 0.8)
		FX.Shake(0.1, 0.45)
		Fear.Kick(1)
		burst(at - UP * 0.4, "Drip", 5, { Rate = 26 })
		if print_ then
			local home = print_.CFrame
			print_.Transparency = 0.2
			-- it is dragged a hand's width, squealing, and the water keeps the shape for a while
			task.delay(0.5, function()
				Noise.Play("Nails", at, 0.8, 0.8)
				Noise.Drag(at, 0.9, 1.3)
				TweenService:Create(print_, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = home * CFrame.new(0, 0, -0.75) }):Play()
			end)
			task.delay(9, function()
				if print_.Parent then
					TweenService:Create(print_, TweenInfo.new(14), { Transparency = 1 }):Play()
				end
			end)
		end
	end)
	return false -- (nobody to draw)
end

------------------------------------------------------------------ 3:00, SCREAM 1
local function rain(at, dir)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency = "RainUp", V(46, 0.2, 46), 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.CFrame = CFrame.new(at)
	local q = Instance.new("ParticleEmitter")
	q.Texture = FXC.Textures.Spray ~= "" and FXC.Textures.Spray or "rbxasset://textures/particles/sparkles_main.dds"
	q.Color = ColorSequence.new(Color3.fromRGB(186, 198, 194))
	q.Size = NumberSequence.new(0.24, 0.16)
	q.Squash = NumberSequence.new(1.6)
	q.Transparency = NumberSequence.new(0.15, 0.5)
	q.LightInfluence = 1
	q.EmissionDirection = dir
	q.SpreadAngle = Vector2.zero
	q.Rate = 0
	q.Parent = p
	p.Parent = workspace
	keep(p)
	return p, q
end
local small = game:GetService("UserInputService").TouchEnabled and 0.45 or 1 -- (phones: half the drops)
local GO, FALL = 4.2, 0.66
function L.Rain(floor, off, eye, dt, t, first)
	local S = K.S
	local e = S.live
	local me, who = K.myRoot(), K.whoRoot(floor) or K.myRoot()
	if not me or not who then
		return false
	end
	if first or not e then
		local P = floor:GetAttribute("F2ScareP") + off
		e = { c = P, y = 25, v = 0, drip = 0, n = K.flat(who.Position - P).Unit }
		e.part, e.up = rain(V(me.Position.X, off.Y + 2.4, me.Position.Z), Enum.NormalId.Top)
		e.up.Speed, e.up.Acceleration, e.up.Lifetime = NumberRange.new(9, 14), V(0, 5, 0), NumberRange.new(2.1, 2.5)
		S.live = e
	end
	if t < GO then
		e.up.Rate = 520 * small * K.smooth(t / 1.6)
		e.part.CFrame = CFrame.new(me.Position.X, off.Y + 2.4, me.Position.Z)
		if t > e.drip then -- (each drop on its way up: the note climbs)
			e.drip = t + math.max(0.09, 0.4 - 0.07 * t)
			clip(Config.Sounds.drip, me.Position + V(math.random(-9, 9), 1 + 3 * math.min(t, 4), math.random(-9, 9)), 0.35, 0.8 + 0.24 * t)
		end
		-- head down on the pillar in front of you. He is on his way down it already, in jerks
		if t > 1.4 then
			e.step = (e.step or 0) - dt
			if e.step < 0 then
				local go = e.v == 0
				e.step = go and 0.2 or 0.12 + 0.1 * math.random()
				e.v = go and 6.6 or 0
			end
			e.y = math.max(e.y - e.v * dt, 15)
			local pillar = { c = V(e.c.X, 0, e.c.Z), axis = UP, r = 1.57 }
			local at = V(e.c.X, off.Y + e.y, e.c.Z) + e.n * 1.57
			K.spider(dt, at, e.n, DOWN, DOWN * e.v, { round = pillar, loud = 0.5 })
			K.show(CFrame.new(at), 0.9 * K.smooth((t - 1.4) / 1.2), 13, true)
			K.lamp().CFrame = CFrame.new(at + e.n * 4 - UP * 2.5)
			K.look(eye, 1, dt)
			e.from = at
		end
		if t > GO - 0.75 and not e.held then
			e.held = true
			MartyFear.Duck(0.8, 0.03)
			e.up.TimeScale = 0.02 -- the rain stands in the air
			Noise.Play("Inhale", e.from, 1.3)
		end
		Fear.Near("F2", 24, 0.4)
		return true
	end
	if not e.b then
		-- over your head, and down on the beam behind you
		local look = K.flat(who.CFrame.LookVector)
		look = look.Magnitude > 0.1 and look.Unit or -e.n
		e.b = beam(who.Position - look * 6.8, off)
		e.b = V(e.b.X, off.Y + 2.3, e.b.Z)
		e.up.TimeScale = 1
		e.up.Rate = 0
		e.up:Clear()
		local _, q = rain(V(me.Position.X, off.Y + 22, me.Position.Z), Enum.NormalId.Bottom)
		q.Speed, q.Acceleration, q.Lifetime = NumberRange.new(16, 30), V(0, -90, 0), NumberRange.new(0.45, 0.6)
		q:Emit(math.floor(420 * small))
		Noise.Play("Shriek", e.from, 1.1)
	end
	local x = t - GO
	if x < FALL then
		local u = x / FALL
		local at = e.from:Lerp(e.b, u)
		at = V(at.X, e.from.Y + 3 * u - (e.from.Y + 3 - e.b.Y) * u * u, at.Z)
		local to = K.flat(e.b - e.from).Unit
		local tilt = -0.7 + 0.9 * K.smooth((u - 0.6) / 0.4)
		local up = e.n:Lerp(UP * math.cos(tilt) - to * math.sin(tilt), K.smooth(u * 1.5)).Unit
		K.spider(dt, at, up, (to * math.cos(tilt) + UP * math.sin(tilt)).Unit, to * 24, { air = math.min(u, 0.99), loud = 1.5 })
		K.show(CFrame.new(at), 2.2, 17, true)
		K.lamp().CFrame = CFrame.new(at + to * 3 + UP * 2)
		K.look(eye, 1, dt)
		e.dir = to
		return true
	end
	x -= FALL
	if not e.hit then
		e.hit = true
		Noise.Play("Slam", e.b, 1.3)
		Noise.Hit(e.b + UP * 2, 1.1)
		FX.Shake(0.22, 0.5, e.b)
		Fear.Kick(1)
		K.splash(e.b, true)
		e.at = e.b
	end
	local face = K.flat(who.Position - e.at)
	face = face.Magnitude > 0.2 and face.Unit or NORTH
	if x < 0.95 then -- he is round before you are, and comes at you
		e.dir = e.dir:Lerp(face, 1 - math.exp(-dt * 11))
		e.dir = e.dir.Magnitude > 0.05 and e.dir.Unit or face
		local v = x > 0.3 and K.flat(who.Position - e.at).Magnitude > 4 and 9 or 0
		e.at += e.dir * v * dt
		K.spider(dt, e.at, UP, e.dir, e.dir * v, { low = 0.8 * (1 - K.smooth(x / 0.3)), loud = 1.4 })
		if x > 0.3 and not e.cry then
			e.cry = true
			Noise.Play("Hiss", e.at + UP * 2, 1.4)
		end
	else -- and away over the water
		if not e.pool then
			e.pool = M.Pool(e.at, off, 7)
			Noise.Play("Come", e.at, 1)
		end
		local T = 0.6
		local u = (x - 0.95) / T
		local at, tilt = K.M.Arc(e.at, V(e.pool.X, off.Y - 3, e.pool.Z), u, 3.6, T)
		local go = K.flat(e.pool - e.at)
		go = go.Magnitude > 0.1 and go.Unit or face
		if u >= 1 or at.Y < off.Y + 1.2 and u > 0.5 then
			K.splash(V(at.X, off.Y + WATER, at.Z), true)
			K.dive(V(at.X, off.Y + 0.8, at.Z), go * 16 - UP * 16, off.Y, 0)
			return false
		end
		e.dir = e.dir:Lerp(go, 1 - math.exp(-dt * 16)).Unit
		local d = e.dir
		K.spider(dt, at, UP * math.cos(tilt) - d * math.sin(tilt), d * math.cos(tilt) + UP * math.sin(tilt), d * 20, { air = math.clamp(u, 0, 0.99), loud = 1.4 })
		K.show(CFrame.new(at), 2, 15, true)
		K.lamp().CFrame = CFrame.new(at + d * 3 + UP * 3)
		K.look(eye, 0.6, dt)
		return true
	end
	K.M.At = e.at
	K.show(CFrame.new(e.at), 2.2, 16, true)
	K.lamp().CFrame = CFrame.new(e.at + e.dir * 3.6 + UP * 2.6)
	K.look(eye, 1, dt * 3)
	Fear.Near("F2", 6, 0.4)
	return true
end

------------------------------------------------------------------ 5:45
-- only an arm: the rest of him is inside the pillar
local function arm()
	local f = Figure.New("S1")
	if not f then
		return nil
	end
	f.noLive = true
	for _, d in f.model:GetDescendants() do
		if d:IsA("Light") or d:IsA("ParticleEmitter") then
			d:Destroy()
		elseif d:IsA("BasePart") and d.Name ~= "Skin" and d.Name ~= "RootPart" then
			d.Transparency = 1
			d.LocalTransparencyModifier = 1
			d.CastShadow = false
		end
	end
	return keep(f)
end
function L.Crack(floor, off, eye, dt, t, first)
	local S = K.S
	local e = S.live
	local at = floor:GetAttribute("F2ScareP") + off
	if first or not e then
		local c = V(math.floor((at.X - off.X) / 24) * 24 + 12 + off.X, at.Y, math.floor((at.Z - off.Z + 16) / 24) * 24 - 4 + off.Z)
		local n = K.flat(at - c)
		e = { c = c, n = n.Magnitude > 0.1 and n.Unit or NORTH, y = 26, way = -1, tick = 0, run = 0, f = arm() }
		if e.f then
			e.f:Place(CFrame.new(c - UP * 60))
			e.f:Show(true)
		end
		S.live = e
		Noise.Play("Nails", c + UP * 18, 0.8)
	end
	local hand = floor:GetAttribute("F2CrackAt")
	hand = hand and hand > (floor:GetAttribute("F2ScareAt") or 0) - 0.1 and hand or nil
	if not hand then
		-- up and down the hollow, faster than anything that size should be, and always past your ear
		e.y += e.way * (24 + 10 * math.sin(t * 5)) * dt
		if e.y < 1.5 or e.y > 13 and e.way > 0 then
			e.way = -e.way
			Noise.Play("Joints", e.c + UP * (e.y - 6), 0.7)
		end
		e.tick -= dt
		if e.tick < 0 then
			e.tick = 0.062
			e.run += 1
			Noise.Limb(V(e.c.X, off.Y + 2.3 + e.y, e.c.Z) + e.n * 1.2, 1.25, e.run % 2 == 0, false)
		end
		if t > (e.dust or 0) then
			e.dust = t + 0.35
			burst(at, "Drip", 0.2, { Rate = 60 })
		end
		Fear.Near("F2", 16 - 6 * math.min(t / 3, 1), 0.4)
		return t < 6
	end
	local x = workspace:GetServerTimeNow() - hand
	if x > 1.35 then
		return false
	end
	if not e.out then
		e.out = true
		local me = K.myRoot()
		if me and (me.Position - at).Magnitude < 14 then
			Fear.Kick(1)
			FX.Shake(0.16, 0.4)
		end
		Noise.Hit(at, 1)
		Noise.Limb(at, 1.6, true)
		burst(at, "Spray", 0.25, { Rate = 220, Speed = NumberRange.new(8, 16) })
	end
	local f = e.f
	if not f then
		return true
	end
	-- out in a twentieth of a second, claws for you twice, finds the edge of the split, and is pulled back in
	local reach = 1.75 * K.smooth(x / 0.07) * (1 - K.smooth((x - 1.02) / 0.22))
	local side = UP:Cross(e.n)
	local grab = math.sin(math.clamp((x - 0.12) / 0.55, 0, 1) * math.pi * 3)
	local me = K.whoRoot(floor)
	local want = at + e.n * reach + side * (0.55 * grab) + UP * (0.25 * math.cos(x * 9) + 0.6 * (me and math.clamp(me.Position.Y + 1 - at.Y, -0.6, 0.6) or 0))
	if x > 0.72 then
		want = want:Lerp(at + e.n * 0.35 + side * 0.95 + UP * 0.2, K.smooth((x - 0.72) / 0.14) * (1 - K.smooth((x - 1.02) / 0.2)))
	end
	f:Pose("S1"):Place(K.frame(e.c - UP * 6, UP, UP:Cross(e.n))) -- (his right shoulder towards the split)
	local sh = f:World("RightUpperArm").Position
	local put = at - e.n * 1.75 - UP * 0.05 - sh -- (deep: what you see begins at the split)
	f:Place(f.at + put)
	f:Arm("Right", want, (UP * 0.4 - side * 0.8).Unit, (e.n + side * 0.35 * grab - UP * 0.1).Unit, 1, (-side * 0.4 - UP).Unit)
	return true
end

------------------------------------------------------------------ 14:00
local FOOT, SLOPE = V(0, 11.35, -73.9), V(0, 0.594, 0.805) -- the flight of steps: a point on it, and the way up it
function L.Stair(floor, off, eye, dt, t, first, level)
	local S = K.S
	local e = S.live
	local root = K.whoRoot(floor) or K.myRoot()
	if not root then
		return false
	end
	local along = V(0, 0.805, -0.594) -- (out of the steps)
	if first or not e then
		local x = math.clamp(root.Position.X - off.X, -143.6, -140.4)
		local s = (V(0, 0, root.Position.Z - off.Z) - V(0, 0, FOOT.Z)).Z / SLOPE.Z
		e = { p = V(x, FOOT.Y, FOOT.Z) + SLOPE * (s - 0.5) + off } -- the tread his hand comes down on: the one your boots are on
		S.live = e
		Noise.Play("Gurgle", e.p - SLOPE * 7, 1)
	end
	local u = math.clamp(t / .24, 0, 1)
	local up = K.smooth(u)
	local drag = K.smooth((t - .8) / .25)
	if t > 1.05 then -- (R109: he lets go, and he breaks up on the way back down)
		Noise.Drag(e.p - SLOPE * 3, 1.2, 1.2)
		K.splash(V(e.p.X, math.min(level, e.p.Y), e.p.Z - 7), true)
		K.leave(-SLOPE * 15)
		return false
	end
	-- he does not climb: he throws himself up the flight, one arm out
	local from = math.clamp((e.p.Y - math.max(level - 2.4, off.Y + 2.4)) / SLOPE.Y, 5, 14) -- (he starts where the water covers the steps)
	local pull = math.sin(math.pi * math.clamp((t - .42) / .33, 0, 1)) ^ 2
	local body = e.p - SLOPE * (from - (from - 3.5) * up + 1.15 * drag + .44 * pull) + along * (.1 + .14 * pull)
	local side = SLOPE:Cross(along)
	local held = t >= .20 and t < .95
	local reach = K.smooth((t - .22) / .2)
	local right = e.p + side * .9 - SLOPE * (1.1 + .62 * (1 - reach)) + along * (.16 * math.sin(math.pi * reach))
	local speed = math.min(30, (from - 3.5) * 6 * u * (1 - u) / .24) - 8 * drag
	K.spider(dt, body, along, SLOPE, SLOPE * speed, {
		loud = 1.5,
		low = .4 + .16 * pull,
		grip = held and { Left = e.p - side * .9, Right = right, n = along } or nil,
	})
	K.show(CFrame.new(body), 2, 15, true)
	K.lamp().CFrame = CFrame.new(e.p + along * 3.4 - SLOPE * 2.5)
	K.look(eye, 1, dt * 3)
	if not e.wet then
		e.wet = true
		K.splash(V(e.p.X, math.min(level, e.p.Y), e.p.Z - 6), true)
	end
	if t >= .20 and not e.hand then
		e.hand = true
		Noise.Palm(e.p, 2, 0.8)
		Noise.Duct(e.p, 1.2, 0.9)
		Fear.Kick(1)
	end
	if t > 0.42 and not e.tug then
		e.tug = true
		Noise.Play("Pipe", e.p, 1)
		Noise.Hit(e.p, 0.8)
		if floor:GetAttribute("F2ScareWho") == player.UserId and not root.Anchored then
			FX.Shake(0.3, 0.45)
			root.AssemblyLinearVelocity += V(0, 0, -13) -- one pull. You keep your feet
		end
	end
	Fear.Near("F2", 5, 0.4)
	return true
end

------------------------------------------------------------------ 14:45
function L.Mirror(floor, off, eye, dt, t, first, level)
	local S = K.S
	local e = S.live
	local x = floor:GetAttribute("F2ScareP").X
	if first or not e then
		e = { a = 0 }
		S.live = e
		MartyFear.Duck(3.4, 0.12)
		Noise.Play("Hum", nil, 0.3)
	end
	Water.ClearUntil = os.clock() + (t < 2.6 and 0.4 or 0)
	local at = V(off.X + x + (x > 0 and -3.2 or 3.2), level - 0.35, off.Z - 69.2) -- (over the rail and past the wheel, where you would look for yourself)
	local held = false
	local w = Refs.Find(floor, x < 0 and "OutletA" or "OutletB")
	if w then
		held = w:GetAttribute("EHInUseBy") ~= nil
	end
	if t < 2.55 then
		-- he stands on the underside of the water as you stand on the deck, and turns what you turn
		e.a += (held and 0.9 or 0.35) * dt * (t > 1.7 and 2.4 or 1) -- (and then a little faster than you)
		local fig = K.fig()
		K.pose("mirror", dt, 0.3, function()
			fig:Pose("S1")
		end)
		K.show(K.frame(at + UP * (0.05 * math.sin(t * 3)), DOWN, NORTH), 3.4 * K.smooth(t / 0.7), 19)
		local hub = at + DOWN * 3.5 + NORTH * 1.9
		local side = NORTH:Cross(DOWN)
		for i, n in { "Left", "Right" } do
			local a = e.a + (i == 1 and math.pi or 0) + 0.3
			fig:Arm(n, hub + side * (0.95 * math.cos(a)) + NORTH * (0.95 * math.sin(a)), (UP * 0.8 + side * (i == 1 and -0.5 or 0.5)).Unit, NORTH, 1, UP)
		end
		-- your head is down over the wheel. So is his, until it is not
		local raise = K.smooth((t - 1.75) / 0.45)
		fig:Turn("Head", "X", -24 * (1 - raise))
		if raise > 0.02 then
			fig:Look(eye, raise, 88, 22 * raise)
		end
		fig:Face({ stare = 1, smirk = raise }, 1)
		K.lamp().CFrame = CFrame.new(at + DOWN * 4.4 + NORTH * 5)
		if raise > 0 and not e.saw then
			e.saw = true
			Noise.Play("Joints", at, 1.3)
			Fear.Kick(0.6)
		end
		Fear.Near("F2", 14, 0.4)
		return true
	end
	-- up at you, and both hands on the other side of the water
	local u = t - 2.55
	local rise = K.smooth(u / 0.16)
	local under = V(at.X, level - 0.25 - 4.5 * (1 - rise) - 7 * K.smooth((u - 1) / 0.6), at.Z + 0.6)
	if u > 1.02 then
		K.leave(DOWN * 11)
		return false
	end
	local palm = V(at.X, level - 0.05, at.Z + 2.3)
	K.spider(dt, under, DOWN, NORTH, Vector3.zero, {
		loud = 1.4,
		air = u < 0.1 and 0.9 or nil,
		grip = u >= 0.06 and u < 0.98 and { Left = palm + V(1.5, 0, 0.3), Right = palm - V(1.3, 0, 0), n = DOWN } or nil,
	})
	K.show(CFrame.new(under), 2.6, 15, true)
	K.lamp().CFrame = CFrame.new(under + NORTH * 4 + DOWN * 0.4)
	K.look(eye, 1, dt * 4)
	K.M.Wade = V(at.X, level, at.Z + 1.5)
	if u > 0.13 and not e.slam then
		e.slam = true
		MartyFear.Duck(0.01, 1)
		Noise.Palm(palm, 2.6, 0.55)
		Noise.Hit(palm, 1)
		K.splash(palm, true)
		K.splash(palm + V(1.6, 0, 0), false)
		FX.Shake(0.2, 0.4, palm)
		Fear.Kick(1)
	end
	if u > 0.5 and not e.again then
		e.again = true
		Noise.Palm(palm, 2, 0.6)
		K.splash(palm - V(1.3, 0, 0), false)
	end
	Fear.Near("F2", 9, 0.4)
	return true
end

function M.Install(LIVE, kit)
	K = kit
	for id, f in L do
		LIVE[id] = f
	end
end
M.List = L
return M
