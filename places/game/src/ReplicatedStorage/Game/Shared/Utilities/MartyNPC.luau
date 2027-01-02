--!nonstrict
-- R34 (Nov 9), R35: Marty just inside the works gate ("MartyNPC" tag; R35 model is M1 from the vault,
-- Assets/Models/BW_Marty.fbx: six skinned parts on one R15 bone rig). Runs on each client, like FrontDeskNPC.
--  IDLE: plays the Idle clip that came with the model (Anim_Idle, a KeyframeSequence inside the model) by sampling
--    its poses straight onto the bones. No uploaded animation asset is needed, so it behaves the same in Studio
--    and in the live game.
--  TALK: while THIS player talks to him (Utilities.MartyTalk) he turns to face them, and his head moves a
--    little while his lines type out. Each screen turns him to its own player only. When the talk ends he turns
--    back to where he stood.
-- Normal form only (stage 1). He never moves off the square.
-- (R48) REALISM: an idle that reads as a person, not a looped mannequin. His head moves in quick jumps and holds
--   (saccades and fixations) instead of gliding; it tilts to your eye line; the chest takes part of a big head turn;
--   he breathes, shifts his weight, glances around when alone and notices you when you walk up. On his last
--   appearance (TalkSets L3A) he holds your eye too long after the talk, with a perfectly smooth gaze, barely
--   breathing, then looks away slowly. false = the R37 code below runs exactly as before.
local REALISM = true
local RunService = game:GetService('RunService')
local CS = game:GetService('CollectionService')
local Players = game:GetService('Players')

local M = {}
local started = false
local Sight
local pending=setmetatable({},{__mode="k"})
local okTalk, Talk = pcall(require, script.Parent:WaitForChild('MartyTalk', 5))
if not okTalk then Talk = nil end
local state = {}
CS:GetInstanceRemovedSignal('MartyNPC'):Connect(function(m) state[m] = nil end)

local function spring(x, v, target, w, dt)
	local d = x - target
	local e = math.exp(-w * dt)
	return target + (d + (v + w * d) * dt) * e, (v - (v + w * d) * w * dt) * e
end
local function wrap(a) return (a + math.pi) % (2 * math.pi) - math.pi end
local function yawOf(v) return math.atan2(-v.X, -v.Z) end

-- one clip as per-bone tracks: tracks[boneName] = {{time, cframe}, ...} in time order
local function readClip(ks)
	local tracks, length = {}, 0
	if not (ks and ks:IsA('KeyframeSequence')) then return tracks, 0 end
	for _, kf in ks:GetChildren() do
		if kf:IsA('Keyframe') then
			length = math.max(length, kf.Time)
			local function walk(pose)
				for _, p in pose:GetChildren() do
					if p:IsA('Pose') then
						local tr = tracks[p.Name]
						if not tr then tr = {}; tracks[p.Name] = tr end
						table.insert(tr, {kf.Time, p.CFrame})
						walk(p)
					end
				end
			end
			walk(kf)
		end
	end
	for _, tr in tracks do table.sort(tr, function(a, b) return a[1] < b[1] end) end
	-- (R35) a clip exported with its own rig stores poses against that rig's rest (M1's Idle: 90 degrees on
	-- the root, 180 on the limbs). Model attribute AnimRelativeToFirstFrame plays the motion relative to the
	-- clip's first frame instead, which is his standing rest pose.
	if ks.Parent and ks.Parent:GetAttribute('AnimRelativeToFirstFrame') then
		for _, tr in tracks do
			local inv = tr[1][2]:Inverse()
			for _, k in tr do k[2] = inv * k[2] end
		end
	end
	return tracks, length
end
local function sample(tr, t)
	local n = #tr
	if n == 0 then return CFrame.identity end
	if t <= tr[1][1] then return tr[1][2] end
	for i = 2, n do
		local b = tr[i]
		if t <= b[1] then
			local a = tr[i - 1]
			return a[2]:Lerp(b[2], (t - a[1]) / math.max(1e-4, b[1] - a[1]))
		end
	end
	return tr[n][2]
end

local function setup(model)
	local mesh = model.PrimaryPart or model:FindFirstChildWhichIsA('MeshPart')
	if not mesh then return nil end
	local bones = {}
	for _, d in mesh:GetDescendants() do if d:IsA('Bone') then bones[d.Name] = d end end
	local tracks, length = readClip(model:FindFirstChild('Anim_Idle'))
	-- (R35) M1 is several skinned parts on one rig: turn the whole model about its root, not one part
	local base = mesh.CFrame
	local yaw = yawOf(base.LookVector)
	local upright = CFrame.new(base.Position) * CFrame.Angles(0, yaw, 0)
	return {serial = model:GetAttribute('SpotSerial'), model = model, mesh = mesh, bones = bones, tracks = tracks, length = length, base = base,
		offset = upright:ToObjectSpace(model:GetPivot()), lastYaw = yaw,
		baseYaw = yaw, yaw = yaw, vyaw = 0, t0 = math.random() * 3, holdUntil = 0, nod = 0, vnod = 0}
end

-- (R48) ---------------------------------------------------------------- realism path (REALISM = true only)
local RAD = math.rad
local rng = Random.new()
local function rr(a, b) return a + (b - a) * rng:NextNumber() end
local function sgn() return rng:NextNumber() < .5 and -1 or 1 end
local function quart(u) u = math.clamp(u, 0, 1); if u < .5 then return 8 * u ^ 4 end return 1 - (-2 * u + 2) ^ 4 / 2 end
local function smooth(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
local LEGS = {'LeftUpperLeg', 'RightUpperLeg'}
local LAYERED = {'Head', 'UpperTorso', 'LowerTorso', 'LeftUpperLeg', 'RightUpperLeg'}
local T = {
	SacSmall = 22, SacBig = 13, BigJump = RAD(25), -- head spring rate for a quick look (small / big jumps)
	Pursuit = 9, SlowBack = 3.2, Cold = 7, -- the L3A stare follows smoothly; then a slow look away
	Recenter = RAD(5), Micro = {1, 3}, -- off target by more than this -> new look; small corrections (degrees)
	HoldTalk = {.8, 3}, HoldNear = {.4, 2.5}, Glance = {3, 8}, GlanceAway = {.9, 2.6}, GlanceYaw = {12, 40},
	LookDown = .2, PitchMax = RAD(20), Spine = .25, SpineFree = RAD(20), SpineW = 5,
	Breath = RAD(.6), BreathT = {3.6, 4.6}, Shift = RAD(1), ShiftEvery = {6, 14}, ShiftTime = 1.2,
	Drift = RAD(.5), Nod = RAD(2.2), Stare = {1.5, 2.2}, StareBreath = .3, Detail = 60,
	Blink = .13, BlinkEvery = {2, 6}, Double = .15,
}

local function parentFrame(b)
	local p = b.Parent
	if p and p:IsA('Bone') then return p.TransformedWorldCFrame * b.CFrame end
	if p and p:IsA('BasePart') then return p.CFrame * b.CFrame end
	return nil
end
-- turn a bone by a world rotation about its own origin, on top of this frame's pose (nothing adds up)
local function turnWorld(b, rot)
	local P = parentFrame(b)
	if not P then return end
	local W = P * b.Transform
	b.Transform = P:Inverse() * (CFrame.new(W.Position) * rot * W.Rotation)
end
-- put a bone back to a saved world rotation (legs stay planted while the hips roll)
local function keepRot(b, saved)
	local P = parentFrame(b)
	if not P then return end
	local W = P * b.Transform
	b.Transform = P:Inverse() * (CFrame.new(W.Position) * saved.Rotation)
end

local function blink(s, now)
	if s.face and not s.staring then s.blinkStart = now; s.blink2 = rng:NextNumber() < T.Double end
end
-- a new place to look: the head jumps there and holds
local function saccade(s, now, y, p, hold)
	local jump = math.abs(wrap(y - s.gy)) + math.abs(p - s.gp)
	s.gy, s.gp = y, p
	s.gw = jump > T.BigJump and T.SacBig or T.SacSmall
	s.nextSac = now + hold
	if jump > RAD(30) and rng:NextNumber() < .6 then blink(s, now) end -- people blink with a big gaze shift
end

local function initReal(s)
	local now = os.clock()
	s.rl = true
	s.seed = rng:NextNumber() * 500
	s.clipT = s.t0
	s.gy, s.gp, s.gw, s.nextSac = s.yaw, 0, T.SacSmall, 0 -- gaze goal: world yaw, pitch
	s.hy, s.vhy, s.hp, s.vhp = s.yaw, 0, 0, 0 -- head: world yaw, pitch
	s.spine, s.vspine = 0, 0
	s.breathU, s.breathT = rng:NextNumber(), rr(T.BreathT[1], T.BreathT[2])
	s.shiftFrom, s.shiftTo, s.shiftAt, s.nextShift = 0, 0, 0, now + rr(2, 7)
	s.nextGlance = now + rr(1.5, 4)
	s.mode, s.wasNear, s.noticeCool = 'idle', false, 0
	s.stareExtra, s.staring, s.slowUntil = rr(T.Stare[1], T.Stare[2]), false, 0
	s.face = s.model:FindFirstChildWhichIsA('FaceControls', true)
	s.blinkAt, s.blinkV = now + rr(T.BlinkEvery[1], T.BlinkEvery[2]), 0
end

local function stepReal(s, model, dt, now, player, cam, talk)
	if not s.rl then initReal(s) end
	local pos = s.mesh.Position
	local char = player.Character
	local root = char and char:FindFirstChild('HumanoidRootPart')
	local flat, dist = nil, math.huge
	if root then
		local d = root.Position - pos
		flat = Vector3.new(d.X, 0, d.Z); dist = flat.Magnitude
	end
	local near = root and (root.Position - pos).Magnitude < 25
 -- The original Floor 5 attention, gaze and look-away timings apply to both landings.
 -- his last appearance (Floor 3 arrival): the talk set is set after he is cloned, so read it every frame
	local last = string.sub(tostring(model:GetAttribute('TalkSets') or ''), 1, 3) == 'L3A'
	if talk and root and near then s.holdUntil = now + 1.5 + (last and s.stareExtra or 0) end
	local engaged = root and near and now < s.holdUntil
	local noTurn = model:GetAttribute('NoTurn') == true
	if noTurn then engaged = false end
	local staring = engaged and last and not talk
	if s.staring and not staring then s.slowUntil = now + 1.4 end
	s.staring = staring

	-- body: same rule as R36 (the head first, the body a beat later and only for big angles)
	local targetYaw = s.baseYaw
	if engaged and flat and flat.Magnitude > .5 then targetYaw = yawOf(flat) end
	local diff = wrap(targetYaw - s.yaw)
	local bodyGoal = s.yaw
	if not engaged then
		bodyGoal = s.baseYaw; s.turnAt = nil
	elseif math.abs(diff) > RAD(35) then
		-- anticipation: a small dip of the head (and a blink) just before the body goes
		if not s.turnAt then s.turnAt = now + .35; s.dipAt = now + .12; blink(s, now) end
	elseif math.abs(diff) < RAD(14) then
		s.turnAt = nil
	end
	if s.turnAt and now >= s.turnAt then bodyGoal = targetYaw - math.sign(diff) * RAD(12) end
	s.yaw, s.vyaw = spring(s.yaw, s.vyaw, s.yaw + wrap(bodyGoal - s.yaw), 2.6, dt)
	s.yaw = wrap(s.yaw)

	-- where he wants to look (world yaw, pitch to your eye line)
	local mode, want, wantP, pitch = 'idle', s.yaw, 0, 0
	if root and not noTurn then
		local hb = s.bones.Head
		local from = hb and hb.TransformedWorldCFrame.Position or (pos + Vector3.new(0, 2.5, 0))
		local ph = char:FindFirstChild('Head')
		local eye = ph and ph.Position or (root.Position + Vector3.new(0, 1.5, 0))
		local to = eye - from
		pitch = math.clamp(math.atan2(to.Y, math.max(Vector3.new(to.X, 0, to.Z).Magnitude, .5)), -T.PitchMax, T.PitchMax)
		if engaged then
			mode = staring and 'stare' or 'engaged'
			want = s.yaw + math.clamp(wrap(targetYaw - s.yaw), RAD(-60), RAD(60)); wantP = pitch
		elseif flat and dist < 12 and dist > .5 and now >= s.slowUntil then
			local off = wrap(yawOf(flat) - s.yaw)
			if math.abs(off) < RAD(100) then mode = 'follow'; want = s.yaw + math.clamp(off, RAD(-50), RAD(50)); wantP = pitch end
		end
	end
	-- the notice: you walk up (inside 25 studs) -> a quick look at you, a short hold, then back
	local in25 = root ~= nil and not noTurn and dist < 25
	if in25 and not s.wasNear and mode == 'idle' and now >= s.noticeCool and dist > .5 then
		local off = wrap(yawOf(flat) - s.yaw)
		if math.abs(off) < RAD(110) then
			s.noticeUntil = now + rr(.45, .7)
			s.noticeYaw, s.noticeP = s.yaw + math.clamp(off, RAD(-50), RAD(50)), pitch
			saccade(s, now, s.noticeYaw, s.noticeP, 1)
		end
		s.noticeCool = now + 20
	end
	s.wasNear = in25
	if mode == 'idle' and s.mode ~= 'idle' then
		if s.mode == 'stare' then
			s.gy, s.gp, s.gw = s.baseYaw, 0, T.SlowBack; s.nextGlance = now + rr(2.5, 4) -- slow, not a flick
		else
			s.nextGlance = now + rr(.25, .7)
		end
	end
	s.mode = mode

	if mode == 'stare' then
		s.gy, s.gp, s.gw = want, wantP, T.Pursuit -- too smooth, too steady: no jumps, no corrections
	elseif mode ~= 'idle' then
		local err = math.abs(wrap(want - s.gy)) + math.abs(wantP - s.gp) * .7
		if err > T.Recenter then
			saccade(s, now, want, wantP, mode == 'engaged' and rr(T.HoldTalk[1], T.HoldTalk[2]) or rr(T.HoldNear[1], T.HoldNear[2]))
		elseif now >= s.nextSac then
			local j = RAD(rr(T.Micro[1], T.Micro[2]))
			saccade(s, now, want + j * sgn(), wantP + j * .4 * sgn(), mode == 'engaged' and rr(T.HoldTalk[1], T.HoldTalk[2]) or rr(T.HoldNear[1], T.HoldNear[2]))
		end
	elseif noTurn then
		s.gy, s.gp, s.gw = s.yaw, 0, T.Cold
	elseif s.noticeUntil then
		if now >= s.noticeUntil then
			s.noticeUntil = nil
			saccade(s, now, s.baseYaw + RAD(rr(-4, 4)), RAD(rr(-3, 1)), 1)
			s.nextGlance = now + .6 + rr(.6, 2)
		end
	elseif now >= s.nextGlance then
		if rng:NextNumber() < .45 or math.abs(wrap(s.gy - s.baseYaw)) > RAD(8) then
			-- back to looking ahead (most of the time)
			saccade(s, now, s.baseYaw + RAD(rr(-4, 4)), RAD(rr(-3, 1)), 1)
			s.nextGlance = now + rr(T.Glance[1], T.Glance[2])
		else
			local p = rng:NextNumber() < T.LookDown and RAD(rr(-14, -9)) or RAD(rr(-3, 3))
			saccade(s, now, s.baseYaw + RAD(rr(T.GlanceYaw[1], T.GlanceYaw[2])) * sgn(), p, 1)
			s.nextGlance = now + rr(T.GlanceAway[1], T.GlanceAway[2])
		end
	end
	s.hy, s.vhy = spring(s.hy, s.vhy, s.hy + wrap(s.gy - s.hy), s.gw, dt)
	s.hy = wrap(s.hy)
	s.hp, s.vhp = spring(s.hp, s.vhp, s.gp, s.gw, dt)

	if math.abs(wrap(s.yaw - s.lastYaw)) > 1e-4 then
		s.lastYaw = s.yaw
		s.model:PivotTo(CFrame.new(s.base.Position) * CFrame.Angles(0, s.yaw, 0) * s.offset)
	end

	-- idle clip on the bones; its clock drifts a few percent so the loop never repeats exactly
	if s.length > 0 then
		s.clipT += dt * (1 + .12 * math.clamp(math.noise(now * .11, s.seed, 2), -.5, .5))
		local t = s.clipT % s.length
		for name, tr in s.tracks do
			local b = s.bones[name]
			if b then b.Transform = sample(tr, t) end
		end
	end
	-- bones the layers build on: with no idle key, start from rest every frame
	local bones = s.bones
	for _, name in LAYERED do
		local b = bones[name]
		if b and not (s.length > 0 and s.tracks[name]) then b.Transform = CFrame.identity end
	end

	local camDist = cam and (cam.CFrame.Position - pos).Magnitude or 0
	local detail = camDist < T.Detail
	if detail and cam and camDist > 15 then
		local _, vis = cam:WorldToViewportPoint(pos)
		detail = vis
	end
	local body = CFrame.Angles(0, s.yaw, 0)
	local fwd, right = body.LookVector, body.RightVector
	local h = math.clamp(wrap(s.hy - s.yaw), RAD(-65), RAD(65))
	local spineGoal = math.sign(h) * math.max(0, math.abs(h) - T.SpineFree) * T.Spine
	s.spine, s.vspine = spring(s.spine, s.vspine, spineGoal, T.SpineW, dt)
	local spine = 0
	if detail then
		-- weight shift: the hips roll a degree onto one leg now and then; the legs keep their angle
		if now >= s.nextShift then
			s.shiftFrom = s.shiftFrom + (s.shiftTo - s.shiftFrom) * quart((now - s.shiftAt) / T.ShiftTime)
			s.shiftTo = -math.sign(s.shiftTo ~= 0 and s.shiftTo or sgn()) * rr(.6, 1)
			if rng:NextNumber() < .25 then s.shiftTo = 0 end
			s.shiftAt, s.nextShift = now, now + rr(T.ShiftEvery[1], T.ShiftEvery[2])
		end
		local roll = T.Shift * (s.shiftFrom + (s.shiftTo - s.shiftFrom) * quart((now - s.shiftAt) / T.ShiftTime))
		local lower = bones.LowerTorso
		if lower and math.abs(roll) > 1e-4 then
			local l1, l2 = bones[LEGS[1]], bones[LEGS[2]]
			if l1 and l1.Parent ~= lower then l1 = nil end
			if l2 and l2.Parent ~= lower then l2 = nil end
			local w1, w2 = l1 and l1.TransformedWorldCFrame, l2 and l2.TransformedWorldCFrame
			turnWorld(lower, CFrame.fromAxisAngle(fwd, roll))
			if l1 then keepRot(l1, w1) end
			if l2 then keepRot(l2, w2) end
		end
		-- breathing: inhale, exhale, a pause; each breath a little different
		s.breathU += dt / s.breathT
		if s.breathU >= 1 then s.breathU -= 1; s.breathT = rr(T.BreathT[1], T.BreathT[2]) end
		local u = s.breathU
		local br = u < .4 and smooth(u / .4) or (u < .85 and 1 - smooth((u - .4) / .45) or 0)
		br *= T.Breath * (staring and T.StareBreath or 1)
		local upper = bones.UpperTorso
		if upper then
			spine = s.spine
			turnWorld(upper, CFrame.Angles(0, spine, 0) * CFrame.fromAxisAngle(right, br) * CFrame.fromAxisAngle(fwd, -.7 * roll))
		end
		-- blinks (only if the mesh has a face rig)
		if s.face then
			if staring then s.blinkAt = math.max(s.blinkAt, now + 1)
			elseif now >= s.blinkAt then blink(s, now); s.blinkAt = now + rr(T.BlinkEvery[1], T.BlinkEvery[2]) end
			local v = 0
			if s.blinkStart then
				local k = (now - s.blinkStart) / T.Blink
				if k < 1 then v = math.sin(math.pi * k)
				elseif s.blink2 and k > 1.4 and k < 2.4 then v = math.sin(math.pi * (k - 1.4))
				elseif k >= 2.4 then s.blinkStart = nil end
			end
			if math.abs(v - s.blinkV) > .02 or (v == 0 and s.blinkV ~= 0) then
				s.blinkV = v
				local face = s.face
				pcall(function() face.LeftEyeClosed = v; face.RightEyeClosed = v end)
			end
		end
	end

	local head = bones.Head
	if head then
		local yawH, p = h - spine, s.hp
		if s.dipAt and now >= s.dipAt then
			local k = (now - s.dipAt) / .3
			if k < 1 then p -= RAD(2.5) * math.sin(math.pi * k) else s.dipAt = nil end
		end
		if not staring then -- a living head never holds perfectly still
			yawH += T.Drift * math.clamp(math.noise(now * .35, s.seed, 3), -.5, .5) * 2
			p += T.Drift * .6 * math.clamp(math.noise(now * .3, s.seed, 4), -.5, .5) * 2
		end
		if math.abs(yawH) > 1e-3 or math.abs(p) > 1e-3 then
			local ax = CFrame.Angles(0, s.yaw + h, 0).RightVector -- his right as he faces now: tilt about it
			turnWorld(head, CFrame.fromAxisAngle(ax, p) * CFrame.Angles(0, yawH, 0))
		end
	end
	-- while he speaks: small, irregular head movement (noise, not a sine wobble)
	s.nod, s.vnod = spring(s.nod, s.vnod, (talk and talk.speaking and near) and 1 or 0, 6, dt)
	if head and s.nod > .001 then
		local a = T.Nod * s.nod
		local nx = math.clamp(math.noise(now * 1.6, s.seed, 5), -.5, .5) * 2
		local ny = math.clamp(math.noise(now * 1.1, s.seed, 6), -.5, .5) * 2
		head.Transform = head.Transform * CFrame.Angles(a * nx, a * .6 * ny, 0)
	end
end

function M.Start()
	if started or not RunService:IsClient() then return end
	started = true
 task.spawn(function() Sight=require(script.Parent:WaitForChild("MartySight")) end)
 local player = Players.LocalPlayer
	RunService.RenderStepped:Connect(function(dt)
		dt = math.min(dt, 1 / 30)
		local cam = workspace.CurrentCamera
		for _, model in CS:GetTagged('MartyNPC') do
			if not model:IsDescendantOf(workspace) then continue end
			local s = state[model]
			-- (R37) the server moved him to his next spot (SpotSerial): start again from where he now stands
			if s and model:GetAttribute('SpotSerial') ~= s.serial then s = nil end
			if not s then
    local set=model:GetAttribute("TalkSets")
    if set=="L4" or set=="L5" then
     -- Both landings use the same standing rig. A partially replicated clip must not be cached.
     if (pending[model] or 0)>os.clock() then continue end
     pending[model]=os.clock()+.16
     local root=model.PrimaryPart
     local idle=model:FindFirstChild("Anim_Idle")
     if not root or not root:FindFirstChildWhichIsA("Bone",true) or not idle then continue end
     local count=0
     for _,b in root:GetDescendants() do if b:IsA("Bone") then count+=1 end end
     if count<(model:GetAttribute("BWIdleBones") or 1) or #idle:GetDescendants()<(model:GetAttribute("BWIdleNodes") or 1) then continue end
    end
    s=setup(model);state[model]=s
   end
			if not s or not s.mesh.Parent then continue end
			if Sight and model:GetAttribute("TalkSets")=="L4" then Sight.Step(model,s,player,cam) end
   if cam and (cam.CFrame.Position - s.mesh.Position).Magnitude > 160 then continue end
			if REALISM then stepReal(s, model, dt, os.clock(), player, cam, Talk and Talk.State()); continue end
			local talk = Talk and Talk.State()
			local now = os.clock()
			-- face whoever on this screen is talking to him, then back to his place
			-- (R36) like a person: the head turns to you first; the body follows a beat later and more slowly,
			-- and only when the head alone can't cover the angle (it keeps the last few degrees itself)
			local targetYaw = s.baseYaw
			local root = player.Character and player.Character:FindFirstChild('HumanoidRootPart')
			local near = root and (root.Position - s.mesh.Position).Magnitude < 25
			if talk and root and near then s.holdUntil = now + 1.5 end
			local engaged = root and near and now < s.holdUntil
			-- (R41) Level 3: he is cold. With NoTurn on the model he never turns to anyone (body or head).
			local noTurn = model:GetAttribute('NoTurn') == true
			if noTurn then engaged = false end
			if engaged then
				local d = root.Position - s.mesh.Position
				if Vector3.new(d.X, 0, d.Z).Magnitude > .5 then targetYaw = yawOf(Vector3.new(d.X, 0, d.Z)) end
			end
			local diff = wrap(targetYaw - s.yaw)
			local bodyGoal = s.yaw
			if not engaged then
				bodyGoal = s.baseYaw; s.turnAt = nil
			elseif math.abs(diff) > math.rad(35) then
				s.turnAt = s.turnAt or (now + .35)
				if now >= s.turnAt then bodyGoal = targetYaw - math.sign(diff) * math.rad(12) end
			elseif math.abs(diff) < math.rad(14) then
				s.turnAt = nil
			end
			if s.turnAt and now >= s.turnAt then bodyGoal = targetYaw - math.sign(diff) * math.rad(12) end
			s.yaw, s.vyaw = spring(s.yaw, s.vyaw, s.yaw + wrap(bodyGoal - s.yaw), 2.6, dt)
			s.yaw = wrap(s.yaw)
			local headGoal = engaged and math.clamp(wrap(targetYaw - s.yaw), math.rad(-60), math.rad(60)) or 0
			-- (R37) not talking, but you are close: only his head follows you (his body stays where it is)
			if not engaged and root and not noTurn then
				local d = root.Position - s.mesh.Position
				local flat = Vector3.new(d.X, 0, d.Z)
				if flat.Magnitude < 12 and flat.Magnitude > .5 then
					local off = wrap(yawOf(flat) - s.yaw)
					if math.abs(off) < math.rad(100) then headGoal = math.clamp(off, math.rad(-50), math.rad(50)) end
				end
			end
			s.head = s.head or 0; s.vhead = s.vhead or 0
			s.head, s.vhead = spring(s.head, s.vhead, headGoal, 7, dt)
			if math.abs(wrap(s.yaw - s.lastYaw)) > 1e-4 then
				s.lastYaw = s.yaw
				s.model:PivotTo(CFrame.new(s.base.Position) * CFrame.Angles(0, s.yaw, 0) * s.offset)
			end
			-- idle clip on the bones
			if s.length > 0 then
				local t = (now + s.t0) % s.length
				for name, tr in s.tracks do
					local b = s.bones[name]
					if b then b.Transform = sample(tr, t) end
				end
			end
			local head = s.bones.Head
			-- (the turn and nod build on this frame's idle pose; with no idle key for the head, start from rest
			-- each frame so nothing adds up)
			if head and not (s.length > 0 and s.tracks.Head) then head.Transform = CFrame.identity end
			-- (R36) the head's own turn, applied about the world vertical through the head bone
			if head and math.abs(s.head) > 1e-3 and head.Parent and head.Parent:IsA('Bone') then
				local P = head.Parent.TransformedWorldCFrame * head.CFrame -- (the torso as posed this frame)
				local W = P * head.Transform
				head.Transform = P:Inverse() * (CFrame.new(W.Position) * CFrame.Angles(0, s.head, 0) * W.Rotation)
			end
			-- a small, slow head movement while he speaks
			s.nod, s.vnod = spring(s.nod, s.vnod, (talk and talk.speaking and near) and 1 or 0, 6, dt)
			if head and s.nod > .001 then
				local a = math.rad(2) * s.nod
				head.Transform = head.Transform * CFrame.Angles(a * math.sin(now * 3.1), a * .7 * math.sin(now * 1.7), 0)
			end
		end
	end)
end

return M
