--!nonstrict
-- FLOOR 2: THE MAN MADE OF WATER, AND THE DUCT (R107; R108: Ryan's timeline). Client only; Floors.F2Cues says when, Utilities.MartyF2Client gives them his body.
--   Glass   he gets up off a pool, made of water, sprints straight at you and bursts in your face
--   Duct    (no cue: the first time you crawl one of the ducts) something comes round the bend and is drawn back
-- The older ones (Stop, Heads, Rain) are in ServerStorage.BW_ScriptBackups.BackupR108
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local Shared = game.ReplicatedStorage.Game.Shared
local Config = require(Shared.Config.Level2)
local Figure = require(Shared.Utilities.F3Figure)
local Noise = require(Shared.Utilities.MartyNoise)
local Fear = require(Shared.Utilities.FearPulse)
local MartyFear = require(Shared.Utilities.MartyFear)
local FX = require(Shared.Utilities.SetPieceFX)
local FXC = require(Shared.Config.FX)
local Steps = require(Shared.Utilities.MartyRunSteps)
local player = Players.LocalPlayer
local V = Vector3.new
local UP, DOWN = V(0, 1, 0), V(0, -1, 0)
local M = {}
local K = nil -- his body and the helpers of MartyF2Client
local trash = {} -- what a scene has put into the world
local WATER = 2.1 -- how high the pools stand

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
	if K then
		K.M.At = nil
	end
end
local function hush(seconds)
	MartyFear.Duck(seconds, 0.03)
end
local function unhush()
	SoundService:SetAttribute("FearDuckUntil", os.clock())
end
local function ghost(name, size)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency = name, size, 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end
local function sees(p)
	local cam = workspace.CurrentCamera.CFrame
	return (p - cam.Position).Unit:Dot(cam.LookVector)
end
local function poolOf(p, off)
	return V(math.floor((p.X - off.X) / 24 + 0.5) * 24, 0, math.floor((p.Z - off.Z + 88) / 24 + 0.5) * 24 - 88) + off
end

local L = {}
------------------------------------------------------------------ the man made of water
function L.Glass(floor, off, eye, dt, t, first)
	local S = K.S
	local e = S.live
	local root = K.whoRoot(floor) or K.myRoot()
	if not root then
		return false
	end
	if first or not e then
		local f = Figure.New("S1")
		if not f then
			return false
		end
		keep(f)
		f.noLive = true
		e = { f = f, home = floor:GetAttribute("F2ScareP") + off, skin = {}, v = 0, phase = 0, y = -8.6 }
		e.p = V(e.home.X, 0, e.home.Z)
		for _, d in f.model:GetDescendants() do
			if d:IsA("SurfaceAppearance") or d:IsA("ParticleEmitter") or d:IsA("Light") then
				d:Destroy()
			end
		end
		for _, d in f.model:GetDescendants() do
			if d:IsA("BasePart") then
				local body = d.Name == "Skin" or d.Name == "Outfit" or d.Name == "Face"
				d.Material, d.Color, d.Reflectance = Enum.Material.Glass, Color3.fromRGB(58, 72, 68), 0
				d.Transparency = body and 0.42 or 1
				d.CastShadow = false
				if d:IsA("MeshPart") then
					d.TextureID = ""
				end
				if body then
					table.insert(e.skin, d)
				end
			end
		end
		-- it runs off him all the time
		local wet = keep(ghost("GlassWet", V(1.6, 4, 1)))
		wet.Parent = workspace
		e.wet = wet
		e.stop = FX.Burst(wet, "Drip", nil, { Rate = 70, Size = NumberSequence.new(0.16, 0.1), Color = ColorSequence.new(Color3.fromRGB(150, 162, 158)), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume })
		f:Place(CFrame.new(e.p + UP * -30))
		f:Show(true)
		S.live = e
		Noise.Play("Gurgle", V(e.home.X, off.Y + 2, e.home.Z), 1.1)
	end
	local f = e.f
	local to = K.flat(root.Position - e.p)
	local d = to.Magnitude
	if not e.fell then
		e.dir = (e.dir or to.Unit):Lerp(to.Unit, 1 - math.exp(-dt * 7))
		e.dir = e.dir.Magnitude > 0.05 and e.dir.Unit or to.Unit
		-- up out of the surface as if somebody were pouring him, and then he stands on it
		local up = K.smooth((t - 0.2) / 1.15)
		e.y = -8.6 + 8.6 * up
		-- (R108: he does not walk. He is running before he is all there, straight at you)
		local go = t > 1.15 and 23 or 0
		e.v = K.toward(e.v, go, 5, dt)
		if go > 0 and not e.cry then
			e.cry = true
			Noise.Play("Come", e.p + UP * (off.Y + 5), 1.4)
			Fear.Kick(0.7)
		end
		local before = e.phase
		e.p += e.dir * e.v * dt
		if e.v > 0.4 then
			e.phase += e.v * dt / math.max(Figure.GaitStride(e.v), 1)
			local kept = f:Keep()
			f:Gait(e.phase, math.max(e.v, 2))
			f:From(kept, math.min(1, dt * 14))
			if Steps.Contact(before, e.phase) then
				Noise.Step(e.p + UP * (off.Y + 2.3), 0.7, 0.8)
				K.splash(e.p + UP * (off.Y + 2.3), false)
			end
		else
			f:Pose("S1")
		end
		if t > 1.3 and (d < 4.2 or t > 7) then
			e.fell = t
			e.stop()
			local p = e.p + UP * (off.Y + 5)
			local a = keep(ghost("GlassBurst", V(2, 5, 1.6)))
			a.CFrame = CFrame.lookAlong(p, e.dir)
			a.Parent = workspace
			FX.Burst(a, "Spray", 0.2, { Rate = 900, Size = NumberSequence.new(0.42, 0.12), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(55, 55), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume })
			K.splash(p - UP * 2, true)
			Noise.Hit(p, 1.1)
			Fear.Kick(1)
			FX.Shake(0.3, 0.5, p)
			local me = K.myRoot()
			if me and (me.Position - p).Magnitude < 11 then
				require(Shared.Utilities.F2Beats).Soak(1) -- all of him, in your face
			end
		end
	end
	local gone = e.fell and math.clamp((t - e.fell) / 0.24, 0, 1) or 0
	if gone < 1 then
		local wobble = 0.05 * math.sin(t * 7)
		f:Place(K.frame(V(e.p.X, off.Y + 2.25 + e.y - 5.5 * gone * gone, e.p.Z), (UP + e.dir:Cross(UP) * wobble).Unit, e.dir))
		f:Look(eye, 1, 65, 0)
		for _, p in e.skin do
			p.Transparency = 0.42 + 0.58 * gone
		end
		K.M.At = e.p + UP * off.Y
		e.wet.CFrame = CFrame.new(e.p + UP * (off.Y + 5 + e.y))
		Fear.Near("F2", math.max(8, d), 0.4)
		return true
	end
	f:Show(false)
	return t - e.fell < 0.4
end

------------------------------------------------------------------ in the duct
local D = nil
-- returns: is he drawn, is it over for this run
function M.Duct(floor, off, eye, dt)
	local id, stamp = player:GetAttribute("EHInVent"), player:GetAttribute("EHVentAt")
	local root = K.myRoot()
	if not D or D.stamp ~= stamp or D.floor ~= floor then
		local v = floor:FindFirstChild("Ventilation")
		local route = nil
		for _, m in v and v:GetChildren() or {} do
			if m:GetAttribute("VentId") == id then
				route = m
			end
		end
		if not route or not route:GetAttribute("Corner") then
			return false, false
		end
		local ahead = player:GetAttribute("EHVentEnd") == "A" and "B" or "A"
		D = { stamp = stamp, floor = floor, corner = route:GetAttribute("Corner") + off, mouth = route:GetAttribute("Mouth" .. ahead) + off, out = route:GetAttribute("Out" .. ahead), t = 0, up = 0 }
	end
	if not root then
		return false, false
	end
	D.t += dt
	-- round the bend, at the height of the floor: first nothing, then his fingers, then his face, sideways. He looks at you, and is drawn back in the way he came.
	-- When you get there it is empty, and something goes along on top of you
	local on = K.flat(D.mouth - D.corner).Unit
	local d = K.flat(D.corner - root.Position).Magnitude
	if not D.at then
		if D.t < 1.5 or d > 11.5 or d < 4 or math.abs(K.flat(root.Position - D.corner):Dot(on)) > 2.5 then
			return false, false
		end
		D.at, D.seen, D.v = 7.5, 0, 0
		K.gait():Reset()
		Noise.Play("Breath", D.corner, 1.4, 0.8)
		Noise.Limb(D.corner + on * 5, 0.7, true, false)
	end
	local was = D.at
	if not D.left then
		D.at = K.toward(D.at, 3.15, 3.4, dt)
		if D.at < 3.7 then
			if D.seen == 0 then
				Fear.Kick(1)
				Noise.Play("Joints", D.corner, 1.2)
			end
			D.seen += dt
		end
		if D.seen > 1.25 or D.at < 5 and d < 6 then
			D.left = true
			Noise.Play("Hiss", D.corner, 1.2)
			-- away down the rest of it, and out
			for n = 1, 7 do
				task.delay(0.13 * n, Noise.Duct, D.corner:Lerp(D.mouth, n / 7) + UP, 1.1 - 0.08 * n, 0.95 + 0.03 * n)
			end
		end
	else
		D.v = math.min(D.v + 60 * dt, 24)
		D.at += D.v * dt
		if D.at > 12 then
			-- .. and later, over your head
			task.delay(3.5, function()
				local r = K.myRoot()
				if r and player:GetAttribute("EHInVent") then
					local from = r.Position + UP * 2
					for n = 0, 8 do
						task.delay(n * 0.3, Noise.Duct, from + on * (9 - 2.7 * n), 0.7 + 0.08 * math.min(n, 5), 0.9)
					end
				end
			end)
			return false, true
		end
	end
	local at = V(D.corner.X, D.corner.Y - 1.58, D.corner.Z) + on * D.at
	K.spider(dt, at, UP, -on, on * ((D.at - was) / math.max(dt, 1e-3)), { loud = 0.9, low = 0.85, still = D.seen > 0 and not D.left })
	K.show(CFrame.new(at), 0.8, 7, true)
	local lamp = K.lamp()
	lamp.CFrame = CFrame.new(D.corner - on * 1.2 - UP * 1.1)
	K.fig():Look(eye, 1, 88, 24)
	K.fig():Face({ stare = 1, grin = D.left and 0 or 0.9 * K.smooth(D.seen / 0.6) }, 1)
	Fear.Near("F2", 9, 0.4)
	K.S.instant = true
	return true, false
end

-- LIVE = MartyF2Client's list of scenes; kit = his body and its helpers
function M.Install(LIVE, kit)
	K = kit
	for id, f in L do
		LIVE[id] = f
	end
end
M.List = L
return M
