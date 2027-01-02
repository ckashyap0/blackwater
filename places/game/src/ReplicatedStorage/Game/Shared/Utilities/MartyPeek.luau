--!nonstrict
-- Marty peeking round a corner, seen by ONE player at a time (each screen runs its own copy; nothing is
-- replicated). Markers are parts tagged "MartyPeek" inside a floor.
--
-- R40: the only Marty scare in the game (Floor 5). One model, ReplicatedStorage.MartyStages.PeekRig (M4 rig with
-- the smirk baked into the face), posed bone by bone from Config.MartyPeekPoses (four poses built in Blender:
-- A peek, B face turning in, C deep retract, D gone behind the wall).
--
-- The marker part stands at his FEET, LookVector = the way he faces (into the wall that hides him), so the wall
-- edge he peeks past is on his right: WallEdge in MartyPeekPoses (0.42 m right, 0.30 m ahead, about 1.5 and 1.08
-- studs at his 7.5-stud height). Attributes:
--   Condition  "GateReleased" (a floor attribute that must be set) or "Stage=Reboot" (attribute = value)
--   ViewMin, ViewMax  distance band (studs) from which the peek plays (default 15..42)
--   SeeDeg     how straight you must look at him (default 22)
--   HideShift  studs he stands further left while hidden (default 1.2)
--
-- What you see: you look down the hall at the corner and his head, shoulder and both hands lean out past the
-- edge and hold (he smirks). (Nov 16) His eyes glow while he is out (MartyStages.PeekRig.EyeGlow) and a few times
-- they cut out for a frame, each with an electric crackle over a low static bed. He is never grey any more.
-- (Nov 16) He only peeks once the Marty who met the crew by the lift has gone, so there are never two of him. Then he turns his face in and pulls back fast, hands last. One second after the last
-- of him is gone, the model is removed. A heartbeat starts on the first sound and runs fast, then fades out
-- slowing down. The copy only ever appears or disappears while it is hidden behind the wall from YOUR camera.
-- Once per marker per player. He never touches or chases anyone.
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local CS = game:GetService('CollectionService')
local ContentProvider = game:GetService('ContentProvider')
local SoundService = game:GetService('SoundService')

local Poses = require(game:GetService('ReplicatedStorage').Game.Shared.Config.MartyPeekPoses)

local M = {}
-- (R48) REALISM: a slower, more human peek. Fingers reach the frame first, then half his face eases out while you
-- are NOT looking straight at the corner; he freezes the instant you do, holds your stare, gives a small tilt and
-- pulls back head first with his hands sliding off last. The sting and heartbeat play only when you catch him
-- straight on: seen only from the corner of your eye, he slips away with no sound. false = the R40-R47 peek, unchanged.
local REALISM = true
-- (Dec 20 f5fix, Ryan: 'Marty peeking didn't show up... when he appears there's no effect on him') Floor 5 goes back to
-- the R40-R47 peek he approved: visible lean out, smirk, eye glow, flicks, sting + heartbeat, retreat. Other floors
-- (Floor 4's peeks) keep what they have now.
local REALISM_F5 = false
local started = false
-- (Dec 20 f5verify) was 130018094603454 (non-vetted free uploader): now APMOfficial 'Beautiful Horror - Stinger 1'
local STING = 'rbxassetid://9047014318' -- other floors only
local Floor5Audio = require(script.Parent.Floor5ScareAudio)
local BEAT = 'rbxassetid://9119872797' -- PSE "Synth Whomps 8" (licensed low thump, same as MartyFear heart; Dec 11 sound pass)
local STATIC = 'rbxassetid://9117060042' -- "Nasa Static Burst 2" (ProSoundEffects), already used by the control room
local CRACKLE = 'rbxassetid://9116279339' -- PSE Lightning Flashes Quick Electrical Bursts 52 (Dec 11 sound pass)

-- timings (seconds)
local OUT_T, HOLD_T = .55, 1.25
-- (Nov 16, Ryan: 'I ran fast enough and was able to see him') a quicker pull back, and the copy is removed the
-- instant he is behind the wall (no lingering second); running up on him while he is out makes him pull back early
local RETRACT = {{'A', 'B', .1}, {'B', 'C', .1}, {'C', 'D', .14}}
local GONE_T = 0
local RUSH = .7 -- (share of ViewMin) closer than this while he is out: he pulls back at once
local EYE = .45 -- (Nov 16, Ryan: the glow was too much) how strong his eyes glow while he peeks (0-1)
-- (R88) this used to name Rig before it was loaded: every frame of a Floor 5 peek stopped with an error right here, so he came out and stayed out
local Rig = require(script.Parent.MartyRig)
-- (R88, Ryan, Floor 5: 'make it quicker like before, then he should disappear, and his eyes should glow very, very slightly')
local FIVE = {OUT = .24, HOLD = .5, EYE = .16, HALO = .13}
local function peekEyes(a,k)
 Rig.Eyes(a,a.darkPeek and k/EYE*FIVE.EYE or k)
end
local FLICKS = {.22, .62, .98} -- grey flicks during the hold (from the end of the lean out)
local FLICK_LEN = .085
-- heartbeat: gaps between beats and their volume; fast and loud first, then fading out and slowing down
local BEAT_GAPS = {.62, .52, .46, .42, .43, .48, .56, .66, .78, .92}
local BEAT_VOL = {.95, 1, 1, .92, .78, .6, .44, .3, .18, .08}

local done = {}
local active = nil

local function smoother(u) u = math.clamp(u, 0, 1) return u * u * u * (u * (u * 6 - 15) + 10) end

local function floorOf(inst)
	local a = inst.Parent
	while a and a ~= workspace and a:GetAttribute('EncounterId') == nil do a = a.Parent end
	return (a ~= workspace) and a or nil
end

local function conditionMet(marker)
	local floor = floorOf(marker)
	if not floor then return false end
	local c = marker:GetAttribute('Condition') or ''
	local k, v = string.match(c, '^(%w+)=(%w+)$')
	if k then return tostring(floor:GetAttribute(k)) == v end
	return c ~= '' and floor:GetAttribute(c) and true or false
end

-- (Dec 4, owner: 'should only show for the player walking through that hallway corridor') a marker may hold a
-- child part named Zone: then the peek plays only for a player whose root is inside that box.
local function inZone(marker, root)
	local z = marker:FindFirstChild('Zone')
	if not (z and z:IsA('BasePart')) then return true end
	local o = z.CFrame:PointToObjectSpace(root.Position)
	local h = z.Size / 2
	return math.abs(o.X) <= h.X and math.abs(o.Y) <= h.Y and math.abs(o.Z) <= h.Z
end

local function newSound(id, vol, speed, looped)
	local s = Instance.new('Sound')
	s.SoundId = id; s.Volume = vol; s.PlaybackSpeed = speed or 1; s.Looped = looped or false
	s.Parent = SoundService
	return s
end

local function oneShot(id, vol, speed, life)
	local s = newSound(id, vol, speed); s:Play()
	task.delay(life or 6, function() s:Destroy() end)
	return s
end

local function peekCue(marker, gain)
	local floor = floorOf(marker)
	if floor and floor:GetAttribute('EncounterId') == 'Level5' then
		Floor5Audio.Play("Peek")
	else
		oneShot(STING, gain, .95, 6)
	end
end

local function heartbeat()
	local t = 0
	for i, gap in BEAT_GAPS do
		local v = BEAT_VOL[i]
		local speed = 1 + .07 * math.clamp(1 - math.abs(i - 4) / 3, 0, 1) -- a touch quicker at the fast part
		task.delay(t, function() oneShot(BEAT, v * 1.6, speed * .56, 2) end)
		t += gap
	end
end

local function sight(cam, point, ignore)
	local dir = point - cam.CFrame.Position
	if dir.Magnitude < .1 then return true, 1, 0 end
	local dot = cam.CFrame.LookVector:Dot(dir.Unit)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true -- (haze volumes and light shells do not block the view)
	local hit = workspace:Raycast(cam.CFrame.Position, dir, params)
	return (not hit) or (hit.Position - point).Magnitude < .8, dot, dir.Magnitude
end

-- Blender armature space -> the marker's local space (Roblox: X = his right, Y = up, -Z = the way he faces)
local BLEND = CFrame.fromMatrix(Vector3.zero, Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 1, 0))
local function bvec(t) return BLEND:VectorToWorldSpace(Vector3.new(t[1], t[2], t[3])) end

-- the rig copy: placed so its rest skeleton sits on the marker exactly as the Blender rig sits on its origin,
-- and every pose turned into bone Transforms once (so blending is a Lerp per bone)
-- the rig copy (Utilities.MartyRig): placed so its rest skeleton sits on the marker exactly as the Blender rig sits on
-- its origin, and every pose turned into bone Transforms once (so blending is a Lerp per bone)
local function build(marker)
	return Rig.Build(marker.CFrame, Poses.Poses)
end

local function pose(a, from, to, u)
	local A, B = a.tf[from], a.tf[to]
	for _, n in Poses.Order do a.bones[n].Transform = A[n]:Lerp(B[n], u) end
end

local function place(a, hide) -- hide 0..1: how far he stands back to his left
	local shift = a.feet.RightVector * -(a.hideShift * hide)
	a.model:PivotTo(a.base + shift)
end

-- (Nov 16, Ryan: no grey Marty) a "flick" now cuts his glowing eyes out for a frame or two instead
local function grey(a, on)
	if a.isGrey == on then return end
	a.isGrey = on
	peekEyes(a, on and 0 or EYE)
end

local function pointAt(a, which, bone, lift)
	-- a bone's position in a pose, from the pose data (no need to move the model to read it)
	local d = Poses.Poses[which][bone]
	local r = Poses.Rest[bone]
	local rot = Vector3.new(d[1] * r[1] + d[2] * r[2] + d[3] * r[3], d[4] * r[1] + d[5] * r[2] + d[6] * r[3], d[7] * r[1] + d[8] * r[2] + d[9] * r[3])
	local p = rot + Vector3.new(d[10], d[11], d[12]) + Vector3.new(0, 0, lift or 0)
	return a.feet:PointToWorldSpace(bvec({p.X, p.Y, p.Z}) * a.scale)
end

local function stopAudio(a)
	if a.static then
		local s = a.static; a.static = nil
		task.spawn(function()
			local v0 = s.Volume
			for i = 1, 12 do s.Volume = v0 * (1 - i / 12); task.wait(.03) end
			s:Destroy()
		end)
	end
end

local function finish(a)
	grey(a, false)
	if a.cc then a.cc:Destroy(); a.cc = nil end
	stopAudio(a)
	if a.model.Parent then a.model:Destroy() end
	active = nil
end

local function otherMarty(marker)
	local floor = floorOf(marker)
	for _, m in CS:GetTagged('MartyNPC') do
		if m:IsDescendantOf(workspace) and (not floor or m:IsDescendantOf(floor)) then return true end
	end
	return false
end

------------------------------------------------------------------ (R48) REALISM PATH
-- (Dec 22 n, Ryan: 'quickly, scary, natural') Floor 4's peeks are out, a look, and gone in about a second (was 3-6 s).
-- Same poses and the same order of hands, face and body: only the time between them went.
local TUNE = {
	CREEP_T = {.28, .4}, -- s for the whole creep (fingers, then half the face) at full speed
	HALF = {.6, .75}, -- how far toward pose A he leans while creeping (D = 0, A = 1): one eye, cheek and fingers
	STARE = {.34, .46}, -- s he holds your stare once caught
	STARE2 = {.3, .4}, -- s of the second stare after he leaned all the way out while you looked away
	SLIP = {.6, .9}, -- s he waits half out when nobody looks straight at him, then slips back with no sound
	RETREAT_T = {.13, .17}, -- s for the pull back (a rush makes it 0.6x)
	OLD_STYLE_CHANCE = .25, -- this share of peeks uses the old quick full lean (CREEP_FAST, half = 1)
	CREEP_FAST = {.22, .3},
	PERIPH_DEG = 65, -- the corner may be this far off the centre of view for the creep to start
	STRAIGHT_SPD = 1, -- creep speed while you look straight at the corner before he is caught (so it still plays)
	OFF_SPD = 1, -- creep speed while the corner is outside PERIPH_DEG
	CATCH_T = .05, -- s of looking straight at him (once his fingers show) before he freezes
	CATCH_MIN = .3, -- creep progress before he can be caught (something must be showing)
	AWAY_T = .3, -- s of looking away during the stare before he leans all the way out
	EXTEND_T = .25,
	TILT_T = .14, TILT_DEG = 9, -- the small head tilt before he goes
	MAX_T = 1.6, -- s from the first move: after this he always pulls back
	BREATH_DEG = .8, BREATH_HZ = .25, DRIFT_DEG = 1.6, -- micro motion so a still man is never perfectly still
	BED_VOL = .035, STARE_VOL = .09, FLICK_VOL = .34, STING_VOL = .4,
	MUFFLE = {High = -30, Mid = -12, Low = 0}, -- the static bed is low-passed while he creeps, opens when caught
}
local PERIPH_COS = math.cos(math.rad(TUNE.PERIPH_DEG))
-- reveal: arms and hands lead, hips follow, chest a fifth behind, head a third behind (shares of the move)
local LEAD = {HumanoidRootPart = .15, LowerTorso = .15, UpperTorso = .2, Head = .35,
	LeftUpperLeg = .15, LeftLowerLeg = .15, LeftFoot = .15, RightUpperLeg = .15, RightLowerLeg = .15, RightFoot = .15}
-- retreat: head first, chest and hips just behind, hands slide off the edge last
local TRAIL = {Head = 0, UpperTorso = .08, LowerTorso = .12, HumanoidRootPart = .12,
	LeftUpperLeg = .12, LeftLowerLeg = .12, LeftFoot = .12, RightUpperLeg = .12, RightLowerLeg = .12, RightFoot = .12,
	LeftUpperArm = .3, RightUpperArm = .3, LeftLowerArm = .38, RightLowerArm = .38, LeftHand = .45, RightHand = .45}
local LAYERS = type(Rig.Nudge) == 'function' and type(Rig.Rot) == 'function'

local function inOut(x) x = math.clamp(x, 0, 1) return .5 - .5 * math.cos(math.pi * x) end
local function quartInOut(x)
	x = math.clamp(x, 0, 1)
	if x < .5 then return 8 * x * x * x * x end
	local y = -2 * x + 2
	return 1 - y * y * y * y / 2
end
local function roll(rng, r) return r[1] + (r[2] - r[1]) * rng:NextNumber() end
local function approach(cur, want, rate, dt) return cur + (want - cur) * (1 - math.exp(-dt * rate)) end

-- blend every bone from `src` to `dst` (tables of bone Transforms) at progress u, each bone after its share of delay;
-- remembers the base pose in a.cur (before the micro layers) and returns the chest's own progress (drives place())
local function blendReal(a, src, dst, u, delays, ease)
	local chest = 0
	for _, n in Poses.Order do
		local dl = delays[n] or 0
		local v = ease(math.clamp((u - dl) / (1 - dl), 0, 1))
		local cf = src[n]:Lerp(dst[n], v)
		a.cur[n] = cf
		a.bones[n].Transform = cf
		if n == 'UpperTorso' then chest = v end
	end
	return chest
end
local function holdPose(a) for _, n in Poses.Order do a.bones[n].Transform = a.cur[n] end end
local function copyPose(t) return table.clone(t) end
-- what the bones show right now, micro layers and tilt included (so a new move starts without a jump)
local function liveSnap(a) local c = {} for _, n in Poses.Order do c[n] = a.bones[n].Transform end return c end

local function eyes(a, k)
	if a.eyeK and math.abs(k - a.eyeK) < .01 then return end
	a.eyeK = k; peekEyes(a, k)
end

-- slow breath in the chest (hands kept planted on the frame) and a slow head drift: k = 0 (none) .. 1
local function micro(a, now, k)
	if not LAYERS or k <= 0 then return end
	pcall(function()
		local t = now - a.bornAt
		local v = a.v
		local br = math.rad(TUNE.BREATH_DEG) * k * math.sin(2 * math.pi * TUNE.BREATH_HZ * t + v.ph)
		Rig.Nudge(a, 'UpperTorso', Rig.Rot(a, 'UpperTorso', 'X', br), {'LeftUpperArm', 'RightUpperArm'})
		local dy = math.rad(TUNE.DRIFT_DEG) * k * 2 * math.noise(t * .35, v.seed)
		local dx = math.rad(TUNE.DRIFT_DEG * .6) * k * 2 * math.noise(v.seed, t * .3)
		Rig.Nudge(a, 'Head', Rig.Rot(a, 'Head', 'Y', dy) * Rig.Rot(a, 'Head', 'X', dx))
	end)
end

-- (R48) a peek never plays over a Floor 4 scare
local f4 = nil
local function f4Busy()
	if f4 == nil then
		local m = script.Parent:FindFirstChild('MartyF4Scares')
		local ok, r = false, nil
		if m then ok, r = pcall(require, m) end
		f4 = (ok and type(r) == 'table' and type(r.Busy) == 'function') and r or false
	end
	if not f4 then return false end
	local ok, busy = pcall(f4.Busy)
	return ok and busy == true
end

-- (Dec 22, Ryan: 'too repetitive... be abstract') FLOOR 4 ONLY: which version of a peek this run gets is drawn in
-- MartyF4Scares (its deck: some markers rest). lean = as before; shape = a flat black shape, two points for eyes, no
-- sting; low = the same lean with his face at knee height; none = the frame creaks, a breath, and nobody. nil = other floors.
local F4_VARIETY = true
local LOW = 3.2 -- studs down (what is left of him is under the slab, behind the wall)
local function f4Variant(marker) -- (variant, is Floor 4)
	local floor = floorOf(marker)
	if not (F4_VARIETY and floor and floor:GetAttribute('EncounterId') == 'Level4') then return nil, false end
	f4Busy() -- (loads the module)
	if not f4 or type(f4.Variant) ~= 'function' then return nil, false end
	return f4.Variant('peek_' .. marker.Name:gsub('^Peek_', '')), true
end
local function f4Ledger() return require(script.Parent.ScareLedger) end
local function nobody(marker, cam, root, char)
	-- the build-up with nothing after it
	local at = marker.Position + marker.CFrame.LookVector * 1.1 + marker.CFrame.RightVector * 1.8 + Vector3.new(0, 5.5, 0)
	local vis, dot, d = sight(cam, at, {char})
	if not vis or dot < math.cos(math.rad(TUNE.PERIPH_DEG)) or d > (marker:GetAttribute('ViewMax') or 60) then return end
	done[marker] = true
	f4Ledger().Note('f4_peek')
	local Fear = require(script.Parent.MartyFear)
	Fear.Duck(5, .15)
	Fear.Cue('creak', {at = at, vol = .9, speed = .72, near = 6, far = 70, life = 3, fadeAfter = 1.6})
	task.delay(2.2, function() Fear.Cue('exhale', {at = at, vol = .8, speed = .85, near = 5, far = 50, life = 3}) end)
end

local function setupReal(a, marker)
	local p = marker.Position
	local rng = Random.new(math.floor(os.clock() * 1000) % 1000003 + math.floor(p.X * 7 + p.Y * 3 + p.Z * 13))
	local v = {creep = roll(rng, TUNE.CREEP_T), half = roll(rng, TUNE.HALF), stare = roll(rng, TUNE.STARE),
		retreat = roll(rng, TUNE.RETREAT_T), slip = roll(rng, TUNE.SLIP), seed = rng:NextNumber() * 100 + .37,
		ph = rng:NextNumber() * math.pi * 2}
	if rng:NextNumber() < TUNE.OLD_STYLE_CHANCE then v.creep = roll(rng, TUNE.CREEP_FAST); v.half = 1 end
	a.v = v; a.rng = rng
	a.half = {}
	for _, n in Poses.Order do a.half[n] = a.tf.D[n]:Lerp(a.tf.A[n], v.half) end
	if a.variant == 'shape' then
		local h = Instance.new('Highlight'); h.Name = 'MartyShape'; h.FillColor = Color3.fromRGB(4, 4, 5); h.OutlineColor = h.FillColor
		h.FillTransparency = 0; h.OutlineTransparency = 0; h.DepthMode = Enum.HighlightDepthMode.Occluded; h.Adornee = a.model; h.Parent = a.model
	end
	a.cur = copyPose(a.tf.D); a.hide = 1; a.bornAt = os.clock(); a.eyeK = nil
end

local function bodyHiddenFrom(a, cam, char)
	for _, p in a.mustHide do if sight(cam, p, {char, a.model}) then return false end end
	return true
end

local function beginRetreat(a, now, fast)
	a.src = liveSnap(a); a.hide0 = a.hide; a.eye0 = a.eyeK or 0
	a.phase = 'retreat'; a.t0 = now
	a.rt = a.v.retreat * (fast and .6 or 1)
	a.sTarget = 0; a.flickOn = false
end

local function caught(a, now)
	a.caught = true; a.phase = 'stare'; a.t0 = now; a.caughtAt = now; a.stareEnd = now + a.v.stare; a.awayFor = 0
	-- (Dec 22) a shape gets no sting: only your own heart
	if a.variant ~= 'shape' then peekCue(a.marker, TUNE.STING_VOL) end
	heartbeat()
	a.sTarget = TUNE.STARE_VOL; a.open = true
	-- his own smirk, eyes a little wider (only if this rig has face controls)
	if a.variant ~= 'shape' and type(Rig.HasFace) == 'function' and type(Rig.Expr) == 'function' and type(Rig.Expressions) == 'table' then
		pcall(function()
			if not Rig.HasFace(a) then return end
			local want = table.clone(Rig.Expressions.smirk or {})
			want.LeftEyeUpperLidRaiser = .55; want.RightEyeUpperLidRaiser = .55
			Rig.Expr(a, want)
		end)
	end
	-- one or two eye cut-outs during the stare (a crackle each), at random times
	a.flicks = {}
	for _ = 1, a.rng:NextInteger(1, 2) do table.insert(a.flicks, now + .15 + a.rng:NextNumber() * math.max(.05, a.v.stare - .3)) end
	table.sort(a.flicks)
	a.flickN = 1
end

local function audioReal(a, dt, now)
	local s = a.static
	if not s or not s.Parent then return end
	s.Volume = approach(s.Volume, a.flickOn and TUNE.FLICK_VOL or (a.sTarget or 0), a.flickOn and 40 or 9, dt)
	s.PlaybackSpeed = .92 + .1 * math.noise(now * 3, 1.7)
	local eq = a.eq
	if eq and eq.Parent then
		local r = a.open and 6 or 20
		eq.HighGain = approach(eq.HighGain, a.open and 0 or TUNE.MUFFLE.High, r, dt)
		eq.MidGain = approach(eq.MidGain, a.open and 0 or TUNE.MUFFLE.Mid, r, dt)
	end
end

local function stepReal(a, cam, root, char, dt, now)
	local marker = a.marker
	local d = (root.Position - marker.Position).Magnitude
	local minD = marker:GetAttribute('ViewMin') or 15
	local maxD = marker:GetAttribute('ViewMax') or 60
	local seeDeg = marker:GetAttribute('SeeDeg') or 30
	if a.phase == 'hidden' then
		if d < minD * .5 then finish(a) return end -- you got right up to the corner first: he was never seen
		local vis, dot = sight(cam, a.peekHead, {char, a.model})
		local hidden = true
		if vis and dot > PERIPH_COS then hidden = bodyHiddenFrom(a, cam, char) end
		-- the corner only has to be somewhere in view (not dead centre): people notice movement at the edge first
		if d >= minD and d <= maxD and vis and dot > PERIPH_COS and hidden and inZone(marker, root) then a.seenFor += dt else a.seenFor = math.max(0, a.seenFor - dt) end
		if a.seenFor > .1 then
			if a.f4 then f4Ledger().Note('f4_peek') end
			a.phase = 'creep'; a.cu = 0; a.spd = 1; a.startAt = now; a.catchT = 0; a.caught = false
			-- a low, muffled static bed (almost nothing) while he creeps
			a.static = newSound(STATIC, 0, .92, true)
			local eq = Instance.new('EqualizerSoundEffect')
			eq.HighGain = TUNE.MUFFLE.High; eq.MidGain = TUNE.MUFFLE.Mid; eq.LowGain = TUNE.MUFFLE.Low
			eq.Parent = a.static
			a.eq = eq; a.open = false; a.sTarget = TUNE.BED_VOL
			a.static:Play()
		end
		return
	end
	local vis, dot = sight(cam, a.peekHead, {char, a.model})
	local ang = math.deg(math.acos(math.clamp(dot, -1, 1)))
	local straight = vis and ang < seeDeg
	if a.phase ~= 'retreat' then
		if d < minD * RUSH then beginRetreat(a, now, true) -- running up on him: he pulls back at once
		elseif now - a.startAt > TUNE.MAX_T then beginRetreat(a, now, false) end
	end
	audioReal(a, dt, now)
	local ph = a.phase
	if ph == 'creep' then
		-- full speed while the corner sits at the edge of your view, slow while you look straight at it
		local want = straight and TUNE.STRAIGHT_SPD or (ang <= TUNE.PERIPH_DEG and 1 or TUNE.OFF_SPD)
		a.spd = approach(a.spd, want, 6, dt)
		a.cu = math.min(1, a.cu + dt / a.v.creep * a.spd)
		local chest = blendReal(a, a.tf.D, a.half, a.cu, LEAD, inOut)
		a.hide = 1 - a.v.half * chest; place(a, a.hide)
		eyes(a, a.v.half * chest * EYE * .4)
		micro(a, now, .5)
		if straight and a.cu >= TUNE.CATCH_MIN then a.catchT += dt else a.catchT = math.max(0, a.catchT - dt) end
		if a.catchT >= TUNE.CATCH_T then caught(a, now)
		elseif a.cu >= 1 then a.phase = 'lurk'; a.t0 = now end
	elseif ph == 'lurk' then
		holdPose(a); micro(a, now, 1)
		if straight then a.catchT += dt else a.catchT = math.max(0, a.catchT - dt) end
		if a.catchT >= TUNE.CATCH_T then caught(a, now)
		elseif now - a.t0 > a.v.slip then beginRetreat(a, now, false) end -- never caught: he slips away, no sting
	elseif ph == 'stare' then
		holdPose(a); micro(a, now, 1)
		-- the eyes come up as he is caught, and cut out for a frame or two on each flick
		local on = false
		for _, ft in a.flicks do if now >= ft and now < ft + FLICK_LEN then on = true end end
		local f = a.flicks[a.flickN]
		if f and now >= f then
			a.flickN += 1
			local c = oneShot(CRACKLE, .32, .9 + math.random() * .25, .5)
			pcall(function() c.TimePosition = math.random() * 3.5 end)
			task.delay(.14, function() if c.Parent then for _ = 1, 5 do c.Volume *= .55; task.wait(.02) end; c:Stop() end end)
		end
		a.flickOn = on
		eyes(a, on and 0 or EYE * inOut((now - a.caughtAt) / .35))
		if a.variant == 'shape' then Rig.Halo(a, on and 0 or .9 * inOut((now - a.caughtAt) / .5)) end
		-- look away and he leans the rest of the way out (once, and only if his hips and legs would stay hidden)
		if straight then a.awayFor = 0 else a.awayFor += dt end
		if a.awayFor > TUNE.AWAY_T and not a.extended and a.v.half < .98 and bodyHiddenFrom(a, cam, char) then
			a.src = liveSnap(a); a.hide0 = a.hide; a.phase = 'extend'; a.t0 = now; a.flickOn = false
		elseif now >= a.stareEnd then
			a.phase = 'tilt'; a.t0 = now; a.flickOn = false
		end
	elseif ph == 'extend' then
		local u = (now - a.t0) / TUNE.EXTEND_T
		local chest = blendReal(a, a.src, a.tf.A, u, LEAD, inOut)
		a.hide = a.hide0 * (1 - chest); place(a, a.hide)
		micro(a, now, .4)
		if u >= 1 then a.extended = true; a.phase = 'stare'; a.t0 = now; a.stareEnd = now + roll(a.rng, TUNE.STARE2) end
	elseif ph == 'tilt' then
		-- he knows you saw him: a small tilt of the head, then he goes
		holdPose(a); micro(a, now, 1)
		if LAYERS then
			local k = inOut((now - a.t0) / TUNE.TILT_T)
			pcall(function() Rig.Nudge(a, 'Head', Rig.Rot(a, 'Head', 'Z', math.rad(TUNE.TILT_DEG) * k)) end)
		end
		if now - a.t0 >= TUNE.TILT_T then beginRetreat(a, now, false) end
	elseif ph == 'retreat' then
		local u = (now - a.t0) / a.rt
		local chest = blendReal(a, a.src, a.tf.D, u, TRAIL, quartInOut)
		a.hide = a.hide0 + (1 - a.hide0) * chest; place(a, a.hide)
		-- (Dec 22, Ryan: 'his eyes should go away crisp with the rest of him') full until the wall takes them with his face
		eyes(a, a.eye0)
		if a.variant == 'shape' then Rig.Halo(a, a.caught and .9 or 0) end
		if u >= 1 then finish(a) end -- back at D behind the wall: removed out of your sight
	end
end

------------------------------------------------------------------ (Dec 23) FLOOR 4, ONE CLOCK
-- 'everyone sees it at the same exact time': the server (Floors.F4ScareSync) stamps the start, MartyF4Scares calls
-- Play on every screen, and where he is depends only on that clock. .97 s in all: out, one look, a tilt, gone.
local SYNC_T = {OUT = .3, HIT = .24, TILT = .58, TILT_T = .12, GO = .82, BACK = .15}
local pre = nil -- the copy made ready while a peek may play (never built in the frame it is needed)
local function unprep() if pre then pre.a.model:Destroy() pre = nil end end
local function prep(marker)
	if pre and pre.marker == marker then return pre.a end
	unprep()
	local a = build(marker)
	if not a then return nil end
	a.marker = marker; a.hideShift = marker:GetAttribute('HideShift') or 1.2
	a.peekHead = pointAt(a, 'A', 'Head', .12)
	a.mustHide = {pointAt(a, 'A', 'LowerTorso', .05), pointAt(a, 'A', 'RightLowerLeg'), pointAt(a, 'A', 'LeftLowerLeg'),
		pointAt(a, 'D', 'Head') - a.feet.RightVector * a.hideShift}
	pre = {marker = marker, a = a}
	return a
end
-- is this screen well placed for it: the corner near the middle of the view, and only his head and hands would show?
function M.Ready(marker)
	local cam = workspace.CurrentCamera; local char = Players.LocalPlayer.Character
	local root = char and char:FindFirstChild('HumanoidRootPart')
	if not cam or not root or active or otherMarty(marker) then return false end
	local d = (root.Position - marker.Position).Magnitude
	if d > (marker:GetAttribute('ViewMax') or 60) or d < (marker:GetAttribute('ViewMin') or 15) then return false end
	local a = prep(marker)
	if not a then return false end
	local vis, dot = sight(cam, a.peekHead, {char})
	return vis and dot > math.cos(math.rad(marker:GetAttribute('SeeDeg') or 28)) and bodyHiddenFrom(a, cam, char) and inZone(marker, root)
end
function M.Play(marker, variant, at, seed)
	if active then finish(active) end
	local a = prep(marker)
	if not a then return false end
	pre = nil
	local rng = Random.new(seed)
	a.variant = variant; a.sync = at; a.cur = copyPose(a.tf.D); a.hide = 1; a.bornAt = os.clock()
	a.v = {half = .78 + .22 * rng:NextNumber(), seed = rng:NextNumber() * 100 + .37, ph = rng:NextNumber() * math.pi * 2}
	a.half = {}
	for _, n in Poses.Order do a.half[n] = a.tf.D[n]:Lerp(a.tf.A[n], a.v.half) end
	if variant == 'low' then local dn = Vector3.new(0, -LOW, 0); a.base += dn; a.feet += dn; a.peekHead += dn end
	if variant == 'shape' then
		local h = Instance.new('Highlight'); h.Name = 'MartyShape'; h.FillColor = Color3.fromRGB(4, 4, 5); h.OutlineColor = h.FillColor
		h.FillTransparency = 0; h.OutlineTransparency = 0; h.DepthMode = Enum.HighlightDepthMode.Occluded; h.Adornee = a.model; h.Parent = a.model
	end
	pose(a, 'D', 'D', 0); place(a, 1)
	a.model.Parent = workspace.CurrentCamera
	active = a
	return true
end
function M.Playing() return active ~= nil and active.sync ~= nil end
function M.Stop() if M.Playing() then finish(active) end end
M.Unprep = unprep
local function stepSync(a, cam, char, now)
	local T = SYNC_T
	local t = workspace:GetServerTimeNow() - a.sync
	if t < 0 then return end
	if t >= T.GO + T.BACK then finish(a) return end
	if t < T.GO then
		local chest = blendReal(a, a.tf.D, a.half, t / T.OUT, LEAD, inOut)
		a.hide = 1 - a.v.half * chest; place(a, a.hide)
		micro(a, now, .6)
		if LAYERS then Rig.Nudge(a, 'Head', Rig.Rot(a, 'Head', 'Z', math.rad(TUNE.TILT_DEG) * inOut((t - T.TILT) / T.TILT_T))) end
		a.eye0 = inOut((t - .1) / .16)
		if t >= T.HIT and not a.hit then
			a.hit = true
			local vis, dot = sight(cam, a.peekHead, {char, a.model})
			if vis and dot > .5 and t < .6 then
				if a.variant ~= 'shape' then peekCue(a.marker, TUNE.STING_VOL) end
				heartbeat()
			end
		end
	else
		if not a.src then a.src = liveSnap(a); a.hide0 = a.hide end
		local chest = blendReal(a, a.src, a.tf.D, (t - T.GO) / T.BACK, TRAIL, quartInOut)
		a.hide = a.hide0 + (1 - a.hide0) * chest; place(a, a.hide)
	end
	-- (the wall takes his eyes with his face: they never fade by themselves)
	if a.variant == 'shape' then Rig.Halo(a, .9 * (a.eye0 or 0)) else eyes(a, EYE * (a.eye0 or 0)) end
end

local function tryPlace(marker, cam, root, char)
	if otherMarty(marker) then return end -- (Nov 16) never two of him
	local real = REALISM and not (not REALISM_F5 and (floorOf(marker) and floorOf(marker):GetAttribute('EncounterId')) == 'Level5') -- (Dec 20 f5fix)
	if real and f4Busy() then return end
	local maxD = marker:GetAttribute('ViewMax') or 60
	local minD = marker:GetAttribute('ViewMin') or 15
	local d = (root.Position - marker.Position).Magnitude
	if d > maxD + 25 or d < minD then return end
	local variant, on4 = f4Variant(marker)
	if on4 then
		if f4 and f4.Synced then return end -- (Dec 23) the server says when: M.Play
		if variant == nil then return end -- (the deck is not drawn yet)
		if variant == 'off' then done[marker] = true return end
		if not f4Ledger().Ready('f4_peek', Players.LocalPlayer) then return end -- (never on top of another scare)
		if variant == 'none' then nobody(marker, cam, root, char) return end
	end
	local a = build(marker)
	if not a then return end
	a.variant = variant; a.f4 = on4
	if variant == 'low' then local dn = Vector3.new(0, -LOW, 0); a.base += dn; a.feet += dn; a.model:PivotTo(a.base) end
	a.hideShift = marker:GetAttribute('HideShift') or 1.2
	pose(a, 'D', 'D', 0); place(a, 1)
	-- only if his hidden head and chest are behind something solid from this camera
	local hHead = a.bones.Head.TransformedWorldCFrame.Position
	local hChest = a.bones.UpperTorso.TransformedWorldCFrame.Position
	for _, p in {hHead, hChest} do
		if sight(cam, p, {char}) then a.model:Destroy() return end
	end
	a.model.Parent = workspace.CurrentCamera -- (local only, never replicated)
	a.marker = marker; a.phase = 'hidden'; a.seenFor = 0; a.peekHead = pointAt(a, 'A', 'Head', .12)
	-- when he leans out, only his head, shoulder and hands may show: his hips and knees must stay behind the wall
	a.mustHide = {pointAt(a, 'A', 'LowerTorso', .05), pointAt(a, 'A', 'RightLowerLeg'), pointAt(a, 'A', 'LeftLowerLeg')}
	done[marker] = true
	active = a
	a.real = real
	a.darkPeek = floorOf(marker) ~= nil and floorOf(marker):GetAttribute('EncounterId') == 'Level5'
	if a.darkPeek then Rig.Eyes(a,0) end
	if real then setupReal(a, marker) end
end

local function step(a, cam, root, char, dt, now)
	if a.sync then stepSync(a, cam, char, now) return end
	if a.real then stepReal(a, cam, root, char, dt, now) return end
	-- (Dec 22) his eyes burn while any of him is out, and the hall sinks a little round him (smooth, no flashing)
	do
		local want = (a.phase == 'out' and (a.outU or 0)) or (a.phase == 'hold' and 1) or 0
		a.glowK = (a.glowK or 0) + (want - (a.glowK or 0)) * (1 - math.exp(-dt * (want > 0 and 9 or 16)))
		if a.phase ~= 'hidden' then
   Rig.Halo(a,a.darkPeek and a.glowK*FIVE.HALO or a.isGrey and .25 or a.glowK*1.15)
			if not a.cc then a.cc = Instance.new('ColorCorrectionEffect'); a.cc.Name = 'MartyPeekShade'; a.cc.Parent = cam end
			a.cc.Brightness = -.1 * a.glowK; a.cc.Contrast = .14 * a.glowK; a.cc.Saturation = -.4 * a.glowK
		end
	end
	local marker = a.marker
	local d = (root.Position - marker.Position).Magnitude
	if a.phase == 'hidden' then
		local minD = marker:GetAttribute('ViewMin') or 15
		local maxD = marker:GetAttribute('ViewMax') or 60
		if d < minD * .5 then finish(a) return end -- you got right up to the corner first: he was never seen
		local seeCos = math.cos(math.rad(marker:GetAttribute('SeeDeg') or 30))
		local vis, dot = sight(cam, a.peekHead, {char, a.model})
		local bodyHidden = true
		if vis and dot > seeCos then
			for _, p in a.mustHide do if sight(cam, p, {char, a.model}) then bodyHidden = false break end end
		end
		if d >= minD and d <= maxD and vis and dot > seeCos and bodyHidden and inZone(marker, root) then a.seenFor += dt else a.seenFor = math.max(0, a.seenFor - dt) end
		if a.seenFor > .1 then -- (Nov 16) triggers sooner
			a.phase = 'out'; a.t0 = now
			pcall(function() require(script.Parent.MartyFear).Duck(1.6, .08) end) -- the plant goes quiet for him
			peekCue(marker, .5)
			heartbeat() -- (right on the first sound)
			a.static = newSound(STATIC, 0, 1, true); a.static:Play()
			a.crackle = nil
		end
	elseif a.phase == 'out' and d < (marker:GetAttribute('ViewMin') or 15) * RUSH then
		-- still leaning out: he slides straight back the way he came
		stopAudio(a); a.phase = 'back'; a.t0 = now; a.u0 = a.outU or 0
	elseif a.phase == 'back' then
		local u = math.max(0, (a.u0 or 0) * (1 - (now - a.t0) / .12))
		pose(a, 'D', 'A', u); place(a, 1 - u); peekEyes(a, u * EYE)
		if u <= 0 then finish(a) return end
	elseif a.phase == 'hold' and d < (marker:GetAttribute('ViewMin') or 15) * RUSH then
		grey(a, false); stopAudio(a); a.phase = 'retract'; a.t0 = now; a.seg = 1
	elseif a.phase == 'out' then
		local u = smoother((now - a.t0) / (a.darkPeek and FIVE.OUT or OUT_T)); a.outU = u
		pose(a, 'D', 'A', u); place(a, 1 - u); peekEyes(a, u * EYE)
		if a.static then a.static.Volume = .09 * u end
		if u >= 1 then a.phase = 'hold'; a.t0 = now; a.flick = 1 end
	elseif a.phase == 'hold' then
		local t = now - a.t0
		local f = FLICKS[a.flick]
		local on = false
		for _, ft in FLICKS do if t >= ft and t < ft + FLICK_LEN then on = true end end
		if f and t >= f then
			a.flick += 1
			local floor = floorOf(marker)
			local five = floor and floor:GetAttribute('EncounterId') == 'Level5'
			local c = oneShot(CRACKLE, five and .19 or .32, .9 + math.random() * .25, .5)
			pcall(function() c.TimePosition = math.random() * (five and .31 or 3.5) end)
			task.delay(.14, function() if c.Parent then for i = 1, 5 do c.Volume *= .55; task.wait(.02) end; c:Stop() end end)
		end
		grey(a, on)
		-- the static swells with each flick and settles back, and wanders a little in pitch (never cut)
		if a.static then
			local want = on and .34 or .09
			a.static.Volume += (want - a.static.Volume) * (1 - math.exp(-dt * (on and 40 or 9)))
			a.static.PlaybackSpeed = .92 + .1 * math.noise(now * 3, 1.7)
		end
		-- while he is out a little twitch in the head on each flick
		if on then a.bones.Head.Transform = a.tf.A.Head * CFrame.Angles(math.rad(math.random(-3, 3)), math.rad(math.random(-4, 4)), 0)
		else a.bones.Head.Transform = a.tf.A.Head end
		if t >= (a.darkPeek and FIVE.HOLD or HOLD_T) then grey(a, false); a.phase = 'retract'; a.t0 = now; a.seg = 1 end
	elseif a.phase == 'retract' then
		local seg = RETRACT[a.seg]
		local u = math.clamp((now - a.t0) / seg[3], 0, 1)
		local e = seg[2] == 'D' and smoother(u) or u * u * (3 - 2 * u)
		pose(a, seg[1], seg[2], e)
		if seg[2] == 'D' then place(a, e) end
		peekEyes(a, EYE)
		if a.static then a.static.Volume = .09 * (1 - (a.seg - 1 + u) / #RETRACT) end
		if u >= 1 then
			if a.seg < #RETRACT then a.seg += 1; a.t0 = now
			else a.phase = 'gone'; a.t0 = now; stopAudio(a) end
		end
	elseif a.phase == 'gone' then
		finish(a) -- (Nov 16) gone the moment he is behind the wall
	end
end

function M.Start()
	if started or not RunService:IsClient() then return end
	started = true
	local player = Players.LocalPlayer
	local nextScan = 0
	RunService.RenderStepped:Connect(function(dt)
		dt = math.min(dt, 1 / 30)
		local cam = workspace.CurrentCamera
		local char = player.Character
		local root = char and char:FindFirstChild('HumanoidRootPart')
		if not (cam and root) then return end
		local now = os.clock()
		if active then
			local a = active
			if not a.marker.Parent or not a.model.Parent then finish(a) return end
			step(a, cam, root, char, dt, now)
			return
		end
		if player:GetAttribute('EHCinematic') or now < nextScan then return end
		nextScan = now + .15
		local runtime = workspace:FindFirstChild('Runtime')
		if not runtime then return end
		for _, marker in CS:GetTagged('MartyPeek') do
			if marker:IsDescendantOf(runtime) and not done[marker] and conditionMet(marker) then
				tryPlace(marker, cam, root, char)
				if active then break end
			end
		end
	end)
end

return M
