--!nonstrict
-- THE FLOOD TAKES YOU (R106, Ryan: 'when players go they shouldn't just walk on water, something should happen'). Client only.
-- The moment the flood door is up, the whole tank wants through a doorway 14 studs wide. Whoever is near the door is drawn into it, taken off
-- their feet and carried down the corridor to the lift, with what the water tore loose on the way. You can still steer, and swim ahead of it.
--   Surge.Pull(p, t)            -> how the water runs at an in-game place, t seconds after the door opened (the checks use it)
--   Surge.Step(dt, b, char, hum, root, depth)   every frame (Controllers.ClearwellController); returns how much of you it has, 0..1
--   Surge.Push(dt)              before the physics step: your own body goes with it (your body is yours to move, so your crew sees it too)
-- No camera shake, no fade: it is the water that moves you.
local Shared = game.ReplicatedStorage.Game.Shared
local Config = require(Shared.Config.Level2)
local Water = require(Shared.Utilities.ClearwellWater)
local FX = require(Shared.Utilities.SetPieceFX)
local FXC = require(Shared.Config.FX)
local V = Vector3.new
local M = {}
local S = {}
local function smooth(u)
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
function M.Pull(p, t)
	local X = Config.Flood
	if t < 0.25 then
		return Vector3.zero
	end
	local head = math.clamp((t - 0.25) / 0.6, 0, 1) * math.clamp((26 - t) / 6, 0, 1)
	if p.Z < -50.5 then -- the tank: everything within Mouth studs is drawn to the doorway
		local to = V(0, 0, -49) - V(p.X, 0, p.Z)
		local k = smooth(1 - (to.Magnitude - 4) / X.Mouth)
		return k > 0 and to.Unit * (X.Carry * (0.35 + 0.4 * k) * k * head) or Vector3.zero
	elseif p.Z < -9 and math.abs(p.X) < 14.5 then
		if p.Z > -52 + X.Front * t + 1.5 then
			return Vector3.zero -- (it has not come this far yet)
		end
		-- the corridor: straight down it, a little faster in the middle. The hall: it spreads, and lets go of you at the lift
		local fade = p.Z < -30 and 1 or math.clamp((-10 - p.Z) / 20, 0.18, 1)
		return V(-p.X * 0.9, 0, X.Carry * fade * head)
	end
	return Vector3.zero
end

-- what floats past: pieces of this very floor
local LOOSE = { "Lifebuoy", "HazardCone", "F3SpillKit", "Bench", "SandBuckets", "WetFloorSign", "F3SampleBottle", "GasMask" }
local function wreck(b)
	S.junk = {}
	local rng = Random.new()
	local from = {}
	for _, n in LOOSE do
		local m = b.floor:FindFirstChild(n, true)
		if m and m:IsA("Model") then
			table.insert(from, m)
		end
	end
	for i = 1, #from > 0 and 15 or 0 do
		local m = from[(i - 1) % #from + 1]:Clone()
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				if d.Name == "Solid" or d.Transparency >= 1 then
					d:Destroy()
				else
					d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
				end
			elseif d:IsA("SurfaceGui") or d:IsA("Light") then
				d:Destroy()
			end
		end
		for k in m:GetAttributes() do
			m:SetAttribute(k, nil)
		end
		local c, size = m:GetBoundingBox()
		m.WorldPivot = c
		m.Name = "FloodWreck"
		m.Parent = workspace
		table.insert(S.junk, {
			m = m,
			z = -54 - rng:NextNumber(0, 34),
			x = rng:NextNumber(-5.2, 5.2),
			k = rng:NextNumber(0.72, 1.08),
			sink = math.min(size.X, size.Y, size.Z) * 0.22,
			turn = CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), rng:NextNumber(0, 6)),
			spin = V(rng:NextNumber(-1.5, 1.5), rng:NextNumber(-1.1, 1.1), rng:NextNumber(-1.5, 1.5)),
			seed = rng:NextNumber(0, 9),
		})
	end
end
-- the front itself: a ragged wall of white water, as wide as the place it is in
local function crest()
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency = "FloodCrest", V(13, 1.2, 1), 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	for i, e in { { FXC.Textures.Spray, 0.7, 2.6, 15, 26 }, { FXC.Textures.Foam, 1.6, 4.4, 5, 12 }, { FXC.Textures.Mist, 2.4, 6, 3, 9 } } do
		local q = Instance.new("ParticleEmitter")
		q.Name = "Crest" .. i
		q.Texture = e[1]
		q.Color = ColorSequence.new(Color3.fromRGB(150, 158, 154))
		q.LightInfluence = 1
		q.Size = NumberSequence.new(e[2], e[3])
		q.Lifetime = NumberRange.new(0.35, 0.8)
		q.Speed = NumberRange.new(e[4], e[5])
		q.EmissionDirection = Enum.NormalId.Back
		q.SpreadAngle = Vector2.new(38, 30)
		q.Acceleration = V(0, -34, 0)
		q.Rotation = NumberRange.new(0, 360)
		q.RotSpeed = NumberRange.new(-120, 120)
		q.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.6, 0.45), NumberSequenceKeypoint.new(1, 1) })
		q.Rate = 0
		q.Parent = p
	end
	p.Parent = workspace
	return p
end
function M.Step(dt, b, char, hum, root, level)
	local open = b.floor:GetAttribute("DoorAt")
	S.k = S.k or 0
	S.want = Vector3.zero
	if not open then
		return 0
	end
	local t = workspace:GetServerTimeNow() - open
	if not S.crest then
		S.crest = crest()
		wreck(b)
	end
	local front = -52 + Config.Flood.Front * t
	S.crest.Size = V(front > -32 and 27 or 13, 1.2, 1)
	S.crest.CFrame = CFrame.new(b.off + V(0, 21.4, math.min(front, -10)))
	for i, r in { 260, 120, 90 } do
		S.crest["Crest" .. i].Rate = front < -9 and r or 0
	end
	for _, e in S.junk do
		local at = V(e.x, 0, e.z)
		local v = M.Pull(at, t)
		if e.z < -50.5 then
			v = V(0, 0, t > 0.2 and Config.Flood.Carry * 0.9 or 0)
		end
		e.z = math.min(e.z + v.Z * e.k * dt, -12.5 + e.seed * 0.3)
		e.x += (e.z > -31 and e.seed - 4.5 or 0) * dt * 1.6
		local h = Water.At(b.floor, b.folder, V(e.x, 0, e.z))
		local shown = h > 0 and t < 40
		local bob = math.sin(t * 2.3 + e.seed) * 0.16
		local w = e.spin * math.max(0.25, 1.6 - t * 0.2)
		e.turn = CFrame.Angles(w.X * dt, w.Y * dt, w.Z * dt) * e.turn
		e.m:PivotTo(CFrame.new(b.off + V(e.x, shown and h - e.sink + bob or -60, e.z)) * e.turn.Rotation)
	end
	if not (root and hum) or root.Anchored or hum.Health <= 0 then
		S.k = 0
		return 0
	end
	local pull = M.Pull(root.Position - b.off, t)
	local deep = level - (root.Position.Y - 3 - (hum:GetAttribute("EHFloat") or 0))
	local has = pull.Magnitude > 1 and deep > 0.5 and (game.Players.LocalPlayer:GetAttribute("EHLifeState") or "Alive") == "Alive"
	S.k += ((has and 1 or 0) - S.k) * (1 - math.exp(-dt * (has and 7 or 3)))
	S.root, S.want = root, has and pull or Vector3.zero
	if has and not S.hit then
		S.hit = true
		local a = Instance.new("Attachment")
		a.WorldPosition = root.Position
		a.Parent = workspace.Terrain
		FX.Burst(a, "Spray", 0.5, { Rate = 160 })
		local s = Instance.new("Sound")
		s.SoundId, s.Volume, s.PlaybackSpeed = Config.Sounds.splash, 1.4, 0.7
		s.Parent = a
		s:Play()
		game:GetService("Debris"):AddItem(a, 5)
	end
	return S.k
end
function M.Push()
	local r, c = S.root, S.pull
	if not (r and r.Parent and S.k and S.k > 0.05) or S.want.Magnitude < 1 then
		if c then
			c.Enabled = false
		end
		return
	end
	-- a Humanoid brakes hard on anything it did not do itself, so the water holds you with a constraint. What you swim is on top of it
	if not c or c.Parent ~= r then
		if c then
			c:Destroy()
		end
		local a = Instance.new("Attachment")
		a.Name, a.Parent = "FloodHold", r
		c = Instance.new("LinearVelocity")
		c.Name, c.Attachment0 = "FloodPull", a
		c.RelativeTo = Enum.ActuatorRelativeTo.World
		c.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		c.PrimaryTangentAxis, c.SecondaryTangentAxis = V(1, 0, 0), V(0, 0, 1)
		c.Parent = r
		S.pull = c
	end
	local hum = r.Parent:FindFirstChildOfClass("Humanoid")
	local swim = hum and hum.MoveDirection * 6 or Vector3.zero
	local v = S.want * S.k + swim
	c.MaxForce = 60000 * S.k
	c.PlaneVelocity = Vector2.new(v.X, v.Z)
	c.Enabled = true
end
function M.Clear()
	if S.crest then
		S.crest:Destroy()
	end
	if S.pull then
		if S.pull.Attachment0 then
			S.pull.Attachment0:Destroy()
		end
		S.pull:Destroy()
	end
	for _, e in S.junk or {} do
		e.m:Destroy()
	end
	S = {}
end
return M
