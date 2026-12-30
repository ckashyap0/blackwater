--!nonstrict
-- MARTY ON FLOOR 2, drawn on this player's screen (R101; R102: every movement again, Ryan: 'fix any weird looking animations').
-- The server only says where he is (Floors.MartyF2).
--   Mole / Hunt   (R104) up out of one pool after another, each one closer; then he runs you down on all fours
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
local FX = require(Shared.Utilities.SetPieceFX)
local player = Players.LocalPlayer
local M = {}
local STUDIO = game:GetService("RunService"):IsStudio()
local DOWN, UP, NORTH = Vector3.new(0, -1, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)
local fig, lampPart, light, skin = nil, nil, nil, nil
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
local function get()
	if not fig then
		fig = Figure.New("S1")
		if not fig then
			return nil
		end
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
	S.a, S.frames, S.drawn = 0, 0, nil
	S.p, S.dir, S.vel, S.y, S.kind, S.from, S.lk = nil, nil, nil, nil, nil, nil, nil
end
-- stand him in frame cf, a little light on his front so he can be read against the dark
local function show(cf, bright, range)
	S.cf = cf
	fig:Place(cf)
	S.bright = bright or 0.9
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
local function look(at, k, dt)
	S.lk = toward(S.lk or 0, k, 3.2, dt)
	if S.lk > 0.01 then
		fig:Look(at, S.lk, 62)
	end
	fig:Face({ stare = 0.7, smirk = 0.8 }, 1)
end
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
-- his body on all fours: legs and arms turn by the studs he covers
local function crawl(dt, studs)
	local before = S.phase or 0
	S.phase = before + studs / Figure.Stride
	pose("crawl", dt, 0.16, function()
		fig:Crawl("C", S.phase)
	end)
	return Steps.Contact(before, S.phase, 4)
end
-- up out of a pool, reared at you, and down again
local function mole(floor, off, eye, dt)
	local at, t0 = floor:GetAttribute("F2Pop"), floor:GetAttribute("F2PopAt")
	local root = myRoot()
	if typeof(at) ~= "Vector3" or not t0 or t0 < (floor:GetAttribute("F2MoleAt") or 0) or not root then
		return false
	end
	at += off
	local t = STUDIO and floor:GetAttribute("F2Freeze") or now() - t0
	if S.popAt ~= t0 then
		hide() -- (he is under the water between two pools)
		S.popAt, S.p = t0, at
		S.sunk = false
		S.phase = math.random()
		splash(at, true)
		Noise.Play(floor:GetAttribute("F2PopN") == 3 and "Shriek" or "Come", at + Vector3.new(0, 4, 0), 1)
		Fear.Kick(0.45 + 0.15 * (floor:GetAttribute("F2PopN") or 1))
	end
	local d = flat(root.Position - at)
	Fear.Near("F2", math.max(12, d.Magnitude * 0.7), 0.5)
	local up = Config.Hunt.PopUp
	if t > up + 0.5 then
		return false
	end
	local dir = d.Magnitude > 1 and d.Unit or Vector3.new(0, 0, 1)
	local k = smooth(t / 0.2) * (1 - smooth((t - up) / 0.32))
	local tilt = math.rad(46) -- (from the waist up: his legs stay under)
	crawl(dt, dt * 22) -- (he claws at the edge)
	show(frame(at + Vector3.new(0, -8 + 6.2 * k, 0) + dir * 1.2 * k, UP * math.cos(tilt) - dir * math.sin(tilt), dir * math.cos(tilt) + UP * math.sin(tilt)), 2.4, 18)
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
		splash(want, true)
		Noise.Play("Shriek", want + Vector3.new(0, 4, 0), 1.2)
		Fear.Kick(1)
		if root.Position.Y - off.Y < 12 and flat(root.Position - want).Magnitude < 130 then
			word("RUN")
		end
	end
	if t < leap then -- out of the water
		local u = t / leap
		local to = flat(root.Position - want).Unit
		S.dir = to
		pose("leap", dt, 0.1, function()
			fig:Mix("C1", "Land", smooth(u * 1.6))
		end)
		local tilt = math.rad(48 * (1 - u) - 14 * u)
		show(frame(want + Vector3.new(0, -5 + 5 * math.min(u * 2.5, 1) + 5.5 * 4 * u * (1 - u), 0), UP * math.cos(tilt) - to * math.sin(tilt), to), 2.2, 18)
		look(eye, 1, dt)
		S.p = want
		return true
	end
	local was = S.p or want
	if (was - want).Magnitude > 30 then
		was = want
	end
	local p = was:Lerp(want, 1 - math.exp(-dt * 14))
	S.p = p
	local moved = p - was
	local air = p.Y - off.Y > 3.4
	local d = (root.Position - p).Magnitude
	if mode == "Slam" then
		local at = floor:GetAttribute("F2SlamAt")
		if S.slam ~= at then
			S.slam = at
			Noise.Play("Slam", p + Vector3.new(0, 3, 0), 1.2)
			Noise.Play("Shriek", p + Vector3.new(0, 3, 0), 0.8)
			Fear.Kick(0.9)
		end
		local to = flat(eye - p)
		if math.abs(root.Position.X - off.X) > 152 or root.Position.Z - off.Z < -316 then
			S.dir = S.dir:Lerp(to.Unit, 1 - math.exp(-dt * 8)).Unit
		end
		pose("slam", dt, 0.15, function()
			fig:Pose("Land")
		end)
		look(eye, 1, dt)
	else
		if flat(moved).Magnitude > 1e-3 then
			local dir = flat(moved).Unit
			S.dir = S.dir and S.dir:Lerp(dir, 1 - math.exp(-dt * 11)).Unit or dir
		end
		if air then
			crawl(dt, dt * 13)
		else
			local foot = crawl(dt, flat(moved).Magnitude)
			if foot then
				Steps.Crawl(p, Vector3.new(-S.dir.Z, 0, S.dir.X), S.phase, d)
				if inPool(p.X - off.X, p.Z - off.Z) and os.clock() > (S.wet or 0) then
					S.wet = os.clock() + 0.2
					splash(Vector3.new(p.X, off.Y + 2.1, p.Z), false)
				end
			end
		end
		look(eye, d < 60 and 0.9 or 0, dt)
	end
	local sink, tilt = 0, 0
	local dive = floor:GetAttribute("F2DiveAt")
	if mode == "Dive" and dive and dive > (S.huntAt or 0) then
		local u = math.clamp((now() - dive) / 0.5, 0, 1)
		if S.dive ~= dive then
			S.dive = dive
			splash(Vector3.new(p.X, off.Y + 2.1, p.Z), true)
			Noise.Play("Gone", p, 0.9)
		end
		sink, tilt = -8 * u * u, -1 * u
		if u >= 1 then
			return false
		end
	elseif air then
		tilt = math.clamp(v.Y / 26, -0.8, 0.8)
	end
	local dir = S.dir or NORTH
	show(frame(p + Vector3.new(0, sink, 0), UP * math.cos(tilt) - dir * math.sin(tilt), dir), 2, 16)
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
		S.path = Scares.Build(id, floor:GetAttribute("F2ScareP"), level - off.Y, root.Position - off)
		S.seg, S.stud = 0, 0
		S.sp, S.sn, S.sl = nil, nil, nil
		if not S.path then
			S.scareDone = t0
			return false
		end
		local at = Scares.At(S.path, 0) + off
		Noise.Play((id == "Under" or id == "Shadow") and "Scratch" or "Shriek", at, 1)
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
	local P = S.path
	local p, n, dir, kind, stud, seg, done, e = Scares.At(P, t)
	M.Dark = id == "Shadow" and t < P.len + 0.2
	if S.back then
		local l = S.back:FindFirstChildOfClass("SpotLight")
		l.Brightness = 14 * smooth(t / 0.25) * (1 - smooth((t - P.len + 0.35) / 0.12))
	end
	if done then
		endScare()
		S.scareDone = t0
		return false
	end
	p += off
	-- round corners: the way out of the surface and the way he faces both take a moment
	S.sn = S.sn and S.sn:Lerp(n, 1 - math.exp(-dt * 16)) or n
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
	if kind == "leap" then
		crawl(dt, dt * 13) -- (all of him stretched out, still clawing)
	else
		local moved = math.max(0, stud - (S.stud or 0))
		if crawl(dt, moved) and kind == "crawl" then
			Steps.Crawl(p, S.sn:Cross(S.face), S.phase, d)
			if id == "Under" then
				Noise.Duct(p, 0.35, 1.3)
			elseif id == "Wheel" and os.clock() > (S.wet or 0) then
				S.wet = os.clock() + 0.17
				splash(p, false)
			end
		end
	end
	S.stud = stud
	show(frame(p, S.sn, S.face), id == "Shadow" and 0 or id == "Under" and 0.7 or 2.2, 17)
	look(eye, (kind == "wait" or d < 40) and 1 or 0.4, dt)
	if seg ~= S.seg then -- something begins
		S.seg = seg
		if e.tag == "cling" or e.tag == "land" or e.tag == "rail" then
			Noise.Limb(p, 1.1, true, false)
			Noise.Play("Joints", p, 0.6)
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
			Noise.Play("Hiss", p, 1.1)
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
	local root = myRoot()
	local p, dir, foot = go(at, dt)
	S.y = toward(S.y or off.Y + 20, off.Y + 20, 2.6, dt)
	show(frame(Vector3.new(p.X, S.y, p.Z), UP, dir), 1.1, 12)
	look(eye, 0.9, dt)
	if not S.hit then
		S.hit = true
		Noise.Hit(Vector3.new(p.X, S.y + 5, p.Z), 1)
		Fear.Kick(1)
	end
	local d = root and (root.Position - p - Vector3.new(0, S.y, 0)).Magnitude or 99
	if foot then
		Steps.Strike(Vector3.new(p.X, S.y, p.Z), Vector3.new(-dir.Z, 0, dir.X), S.phase, d, S.vel)
	end
	if p.Z - off.Z < -52 then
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
	if player:GetAttribute("EHMartyKillAt") ~= nil or player:GetAttribute("EHCinematic") then
		hide()
		return
	elseif mode == "Mole" then
		scene, run = "mole", mole
	elseif mode == "Hunt" or mode == "Dive" or mode == "Slam" then
		scene = "hunt"
		run = function(f, o, e, d)
			return hunt(f, o, e, d, mode)
		end
	elseif floor:GetAttribute("F2ScareAt") and (now() - floor:GetAttribute("F2ScareAt") < 8 or STUDIO and floor:GetAttribute("F2Freeze")) and S.scareDone ~= floor:GetAttribute("F2ScareAt") then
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
