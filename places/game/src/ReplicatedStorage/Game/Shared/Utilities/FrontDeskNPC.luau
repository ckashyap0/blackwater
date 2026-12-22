--!nonstrict
-- FrontDeskNPC v7 (Nov 3): the gatehouse attendant ("FrontDeskNPC" tag). See the vault note "NPC - Front Desk Guy".
-- Rig (BW_FrontDeskGuy2.fbx): Root / Chest / Neck / Head and, on each side, upperarm_ lowerarm_ hand_ and
-- <finger>_01_ / <finger>_02_ for index, middle, ring, pinky, thumb (bones keep Blender's local axes: X = curl).
-- His rest pose has the fingertips resting on the keys and his head looking at the CRT screen.
--
--  TYPING (v8, R55): self-taught, about six fingers, ~230 ms between letters (Aalto 136M keystrokes study, ages 50-67).
--    Each stroke lifts off the key, strikes, holds, then lets go; the click plays at contact. The wrist travels to the
--    key first, on a two-bone arm solve that keeps the hand level. Every rotation uses an axis measured on the posed
--    bone, so a positive angle always tips it DOWN. (v7 turned the bones' own X axes, which are skewed and point the
--    other way: the "lift" drove the fingers through the keys and the "press" raised them.)
--  READING: every 14-24 s he stops typing and looks down at the visitor log on the desk to his right
--    ("Prop_DocPaper") for 1-2 s, then looks back at the screen ("Prop_CRT_Screen", wherever it sits). While typing he
--    glances down at the keys about a third of the time.
--  ATTEND: while any player holds CHECK IN (their EHActiveInteraction == "StallCheckIn"), or for 2.5 s after it
--    ends, he stops typing (fingers stay on the keys), looks straight at that player and nods once.
--  TALK (v6): during the check-in conversation (Utilities.CheckInTalk) he looks at whoever is watching - on each
--    screen he looks at THAT player - and his head moves gently while his lines type out.
--  Players walking past do NOT distract him.
-- Aiming is done in world space: the rotation that turns his rest gaze (head -> CRT screen) onto the target is split
-- 40% neck / 60% head and converted into each bone's local Transform, so he looks exactly at you whatever the bone
-- axes are. Every channel runs through a critically damped spring, so nothing ever snaps.
local RunService = game:GetService('RunService')
local CS = game:GetService('CollectionService')
local Players = game:GetService('Players')

local M = {}
local started = false
local LIMIT_YAW, PDOWN, PUP = math.rad(80), math.rad(40), math.rad(35)
local okTalk, Talk = pcall(require, script.Parent:WaitForChild('CheckInTalk', 5))
if not okTalk then Talk = nil end
local state = {}
CS:GetInstanceRemovedSignal('FrontDeskNPC'):Connect(function(m) state[m] = nil end)

local function spring(x, v, target, w, dt)
	local d = x - target
	local e = math.exp(-w * dt)
	return target + (d + (v + w * d) * dt) * e, (v - (v + w * d) * w * dt) * e
end
local function wrap(a) return (a + math.pi) % (2 * math.pi) - math.pi end
local function yawOf(v) return math.atan2(-v.X, -v.Z) end
local function elevOf(v) return math.atan2(v.Y, math.sqrt(v.X * v.X + v.Z * v.Z)) end
local function ease(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end

-- STROKE (seconds, radians): lift, strike, hold, release. Strokes are timed so contact lands on the beat.
local LIFT_T, STRIKE_T, HOLD_T, RELEASE_T = .10, .06, .10, .12
local CONTACT_AT = LIFT_T + STRIKE_T
local STROKE_T = CONTACT_AT + HOLD_T + RELEASE_T
local STRAIGHTEN = math.rad(-1.5)   -- the end joint gives a little under load
local FOLLOW = .15                  -- neighbours rise a little with a lifting finger, and never press
local DIP = math.rad(.6)            -- the hand settles into each strike
local FINGERS = {'index', 'middle', 'ring', 'pinky', 'thumb'}
local LIFT = {index = math.rad(7), middle = math.rad(7), ring = math.rad(7), pinky = math.rad(5), thumb = math.rad(5)}
local NEIGHBOURS = {index = {'middle'}, middle = {'index', 'ring'}, ring = {'middle', 'pinky'}, pinky = {'ring'}, thumb = {}}
local function strokeAngle(e, from, lift, contact)
	if e < LIFT_T then return from + (-lift - from) * ease(e / LIFT_T) end
	if e < CONTACT_AT then local u = (e - LIFT_T) / STRIKE_T return -lift + (lift + contact) * u * u end
	if e < CONTACT_AT + HOLD_T then return contact end
	local u = math.clamp((e - CONTACT_AT - HOLD_T) / RELEASE_T, 0, 1)
	return contact * (1 - u) * (1 - u)
end

-- RESTING HANDS (R55): solved offline on the skinned mesh so every fingertip clears the keys by .012 studs with the
-- knuckles highest. DOWN = degrees below horizontal for each base joint, CURL = extra bend at the next joint, FAN =
-- degrees off the hand's forward line (+ is toward the thumb). The thumb's base stays as modelled; DOWN aims its knuckle.
local POSE = {
	PITCH = 14,
	YAW_IN = {l = 0, r = 4},
	FAN = {index = 6, middle = 1, ring = -6, pinky = -13, thumb = 20},
	CURL = {index = 34, middle = 38, ring = 38, pinky = 34},
	DOWN = {
		l = {index = 21.98, middle = 8.08, ring = 1.39, pinky = 3.05, thumb = 34.36},
		r = {index = 21.86, middle = 8.94, ring = 1.32, pinky = 4.01, thumb = 25.45},
	},
	-- fingertip pads in the end joint's space, left hand (X flips on the right)
	PAD = {
		index = Vector3.new(.004, .214, -.034), middle = Vector3.new(.003, .228, -.031), ring = Vector3.new(-.005, .223, -.046),
		pinky = Vector3.new(-.001, .153, -.029), thumb = Vector3.new(-.016, .271, -.061),
	},
	PRESS = .011,   -- how far a pad drops from rest to contact; the hand's dip adds the rest
}
M.Pose = POSE
-- The key tops slope a little. Normal in Prop_KB_Keys space, fitted to raycasts on the keycaps.
local KEY_NORMAL = Vector3.new(.021238, .996922, -.075474)

local function flat(v) return Vector3.new(v.X, 0, v.Z).Unit end
local function downAxis(d) return d:Cross(-Vector3.yAxis).Unit end   -- turning about this by + tips d down
local function aim(R, d)   -- local Transform that turns a bone (world rotation R) so its long axis points along d
	local cur = R.UpVector
	local ax = cur:Cross(d)
	if ax.Magnitude < 1e-6 then return CFrame.identity end
	return CFrame.fromAxisAngle(R:VectorToObjectSpace(ax.Unit), math.atan2(ax.Magnitude, cur:Dot(d)))
end

-- Base local Transform for every posed hand bone, plus the axes and contact angles the strokes use. Pure maths on the
-- bones' rest frames: it writes nothing, so it can run (and be checked) in Edit. `chest` is the Chest bone's rest frame.
function M.SolvePose(m, chest)
	local B, base, info = {}, {}, {}
	for _, b in m:GetDescendants() do if b:IsA('Bone') then B[b.Name] = b end end
	chest = chest or B.Chest.WorldCFrame
	local function posed(b)   -- world frame of a bone with its own and its parents' base Transforms applied
		if b == B.Chest then return chest end
		return posed(b.Parent) * b.CFrame * (base[b.Name] or CFrame.identity)
	end
	for _, side in {'l', 'r'} do
		local hand = B['hand_' .. side]
		if not (hand and B['index_01_' .. side] and B['pinky_01_' .. side]) then continue end
		local H = posed(hand)
		local fwd = flat(H.UpVector)
		local across = posed(B['index_01_' .. side]).Position - posed(B['pinky_01_' .. side]).Position
		across = flat(across - fwd * across:Dot(fwd))
		local level = CFrame.fromAxisAngle(fwd:Cross(across).Unit, math.rad(POSE.YAW_IN[side])) * CFrame.fromAxisAngle(downAxis(H.UpVector), -math.rad(POSE.PITCH))
		base[hand.Name] = H.Rotation:Inverse() * level * H.Rotation
		H = posed(hand); fwd = flat(H.UpVector)
		across = posed(B['index_01_' .. side]).Position - posed(B['pinky_01_' .. side]).Position
		across = flat(across - fwd * across:Dot(fwd))
		local hi = {rot = H.Rotation, home = H.Position, fwd = fwd, across = across, dipAxis = downAxis(H.UpVector), fingers = {}}
		info[side] = hi
		for _, f in FINGERS do
			local b1, b2 = B[f .. '_01_' .. side], B[f .. '_02_' .. side]
			if not (b1 and b2) then continue end
			local fan, p = math.rad(POSE.FAN[f]), math.rad(POSE.DOWN[side][f])
			local dir = fwd * math.cos(fan) + across * math.sin(fan)
			if f ~= 'thumb' then
				base[b1.Name] = aim(posed(b1).Rotation, dir * math.cos(p) - Vector3.yAxis * math.sin(p))
				p += math.rad(POSE.CURL[f])
			end
			base[b2.Name] = aim(posed(b2).Rotation, dir * math.cos(p) - Vector3.yAxis * math.sin(p))
			local w1, w2 = posed(b1), posed(b2)
			local fi = {
				b1 = b1, b2 = b2, base1 = base[b1.Name] or CFrame.identity, base2 = base[b2.Name],
				ax1 = w1.Rotation:VectorToObjectSpace(downAxis(w1.UpVector)), ax2 = w2.Rotation:VectorToObjectSpace(downAxis(w2.UpVector)),
			}
			local pad = POSE.PAD[f]
			if side == 'r' then pad = Vector3.new(-pad.X, pad.Y, pad.Z) end
			function fi.pad(a, b)   -- where the pad is with the base joint turned a and the end joint b
				if f == 'thumb' then a, b = 0, a end
				return w1 * CFrame.fromAxisAngle(fi.ax1, a) * b2.CFrame * fi.base2 * CFrame.fromAxisAngle(fi.ax2, b) * pad
			end
			local rest = fi.pad(0, 0).Y
			local lo, hi2 = 0, math.rad(12)
			for _ = 1, 16 do
				local mid = (lo + hi2) / 2
				if rest - fi.pad(mid, STRAIGHTEN).Y < POSE.PRESS then lo = mid else hi2 = mid end
			end
			fi.contact = (lo + hi2) / 2
			hi.fingers[f] = fi
		end
	end
	return base, info
end

-- ARMS: shoulder fixed, elbow kept in its rest plane, swing only (the mesh has no twist bone). Returns the two
-- Transforms and the forearm's posed frame. chestW is the chest's current frame.
local function setupArm(B, side, chest, home)
	local u, l, h = B['upperarm_' .. side], B['lowerarm_' .. side], B['hand_' .. side]
	if not (u and l and h) then return nil end
	local U = chest * u.CFrame
	return {upper = u, lower = l, hand = h, a = l.CFrame.Position.Magnitude, b = h.CFrame.Position.Magnitude,
		elbow = (U * l.CFrame).Position, home = home}
end
function M.SolveArm(arm, chestW, target)
	local U = chestW * arm.upper.CFrame
	local sh = U.Position
	local d = target - sh
	local D = math.min(d.Magnitude, (arm.a + arm.b) * .98)
	local n = d.Unit
	local cosA = math.clamp((arm.a * arm.a + D * D - arm.b * arm.b) / (2 * arm.a * D), -1, 1)
	local pole = arm.elbow - sh; pole = (pole - n * pole:Dot(n)).Unit
	local e = sh + n * (arm.a * cosA) + pole * (arm.a * math.sqrt(1 - cosA * cosA))
	local Tu = aim(U.Rotation, (e - sh).Unit)
	local L = U * Tu * arm.lower.CFrame
	local Tl = aim(L.Rotation, (sh + n * D - e).Unit)
	return Tu, Tl, L * Tl
end

-- RHYTHM: he types words from a small plan. Each entry is {f, side, gap}: strike this finger `gap` seconds after the last.
local function gaussian() return math.sqrt(-2 * math.log(1 - math.random())) * math.cos(2 * math.pi * math.random()) end
local function between(a, b) return a + math.random() * (b - a) end
local function letterGap(fast)
	if fast then return math.clamp(.185 * math.exp(.22 * gaussian()), .14, .32) end
	return math.clamp(.230 * math.exp(.30 * gaussian()), .14, .48)
end
local function pickFinger()
	local r = math.random()
	return r < .52 and 'index' or (r < .85 and 'middle' or 'ring')
end
local function planLetters(s, n, fast)
	for _ = 1, n do
		local side = math.random() < .5 and (s.lastSide == 'l' and 'r' or 'l') or s.lastSide
		local f, gap = pickFinger(), letterGap(fast)
		if f .. side == s.lastKey then gap = math.max(gap, .28) end
		s.lastSide = side; s.lastKey = f .. side
		table.insert(s.plan, {f = f, side = side, gap = gap})
	end
end
local function planWord(s, t, fast)
	local n = math.random(2, 7)
	s.words += 1
	local wait = between(.12, .35)
	if not fast then
		if t > s.nextRest then
			s.nextRest = t + between(25, 40); s.words = 0; wait = between(2.5, 5)
		elseif s.words >= s.stopAfter then
			s.words = 0; s.stopAfter = math.random(3, 6); wait = between(.7, 1.8)
		end
		if math.random() < .45 then s.keysFrom = t + math.max(wait - .3, 0); s.keysUntil = s.keysFrom + between(.6, 1.5) end
	end
	local first = #s.plan + 1
	if not fast and math.random() < .24 then
		local good = math.random(1, n)
		planLetters(s, good, fast)
		local back = math.random(1, 3)
		for i = 1, back do table.insert(s.plan, {f = 'pinky', side = 'r', gap = i == 1 and between(.6, .8) or between(.17, .2), look = i == 1}) end
		s.lastSide, s.lastKey = 'r', 'pinkyr'
		planLetters(s, n - good + back, fast)
	else
		planLetters(s, n, fast)
	end
	s.plan[first].gap += wait
	s.lastKey = 'thumbr'
	table.insert(s.plan, {f = 'thumb', side = 'r', gap = letterGap(fast) * 1.3})
end
-- Where a wrist goes for its next key, in studs from home: forward/back a row, sideways (+ is toward the other hand).
local function keyOffset(f)
	if f == 'thumb' then return Vector2.new(0, 0) end
	if f == 'pinky' then return Vector2.new(.05, -.12) end
	local r = math.random()
	local row = r < .28 and .075 or (r > .78 and -.06 or 0)
	return Vector2.new(row, math.clamp(gaussian() * .06, -.15, .08))
end

local function find(root, name) return root and root:FindFirstChild(name, true) end
local function partPos(p) if p and p:IsA('BasePart') then return p.Position end end

local function setup(m, t)
	local head = find(m, 'Head'); local neck = find(m, 'Neck'); local chest = find(m, 'Chest')
	if not (head and neck and chest) then return nil end
	local s = {chest = chest, neck = neck, head = head, bones = {},
		yaw = 0, yv = 0, pitch = 0, pv = 0, nod = 0, nv = 0,
		plan = {}, lastStrike = t + .5, strokes = {}, words = 0, stopAfter = 4, nextRest = t + between(25, 40), lastSide = 'l', lastKey = '',
		keysFrom = 0, keysUntil = 0, wrists = {}, arms = {},
		nextGlance = t + 9 + math.random() * 8, glanceEnd = 0, phase = math.random() * 10, talkAmp = 0, talkAmpV = 0}
	for _, b in m:GetDescendants() do if b:IsA('Bone') then s.bones[b.Name] = b; b.Transform = CFrame.identity end end
	s.Rc0 = chest.WorldCFrame.Rotation; s.Rn0 = neck.WorldCFrame.Rotation; s.Rh0 = head.WorldCFrame.Rotation
	s.headPos = head.WorldPosition
	s.chest0 = chest.WorldCFrame
	s.base, s.hands = M.SolvePose(m, s.chest0)
	for side, hi in s.hands do
		s.arms[side] = setupArm(s.bones, side, s.chest0, hi.home)
		s.wrists[side] = {x = 0, xv = 0, z = 0, zv = 0, y = 0, yv = 0, tx = 0, tz = 0, dip = 0, dipv = 0}
	end
	local scope = m.Parent or m
	local screen = partPos(find(scope, 'Prop_CRT_Screen'))
	local g0 = screen and (screen - s.headPos) or (head.WorldCFrame.LookVector - Vector3.new(0, .3, 0))
	s.g0 = g0.Unit
	local g0h = Vector3.new(s.g0.X, 0, s.g0.Z).Unit
	s.pitchAxis = g0h:Cross(Vector3.yAxis).Unit
	s.paper = find(scope, 'Prop_DocPaper')
	local kb = find(scope, 'Prop_KB_Keys')
	s.keysPos = partPos(kb)
	s.keyNormal = kb and kb.CFrame:VectorToWorldSpace(KEY_NORMAL).Unit or Vector3.yAxis
	local ids = string.split(m:GetAttribute('KeySoundIds') or '', ',')
	s.sounds = {}
	if kb then
		for i, id in ids do
			if id ~= '' then
				local snd = Instance.new('Sound'); snd.Name = 'KeyClick' .. i; snd.SoundId = 'rbxassetid://' .. string.gsub(id, '%D', '')
				snd.Volume = .55; snd.RollOffMode = Enum.RollOffMode.InverseTapered; snd.RollOffMinDistance = 4; snd.RollOffMaxDistance = 40
				snd.Parent = kb; table.insert(s.sounds, snd)
			end
		end
	end
	return s
end

local function click(s)
	local n = #s.sounds; if n == 0 then return end
	local snd = s.sounds[math.random(1, n)]
	snd.PlaybackSpeed = .9 + math.random() * .25
	snd.TimePosition = 0; snd:Play()
end

local function attendTarget()
	for _, p in Players:GetPlayers() do
		if p:GetAttribute('EHActiveInteraction') == 'StallCheckIn' then
			local h = p.Character and p.Character:FindFirstChild('Head')
			if h then return p, h.Position end
		end
	end
end

local function toLocal(R, D) return R:Inverse() * D * R end

local function step(dt)
	dt = math.min(dt, 1 / 20)
	local cam = workspace.CurrentCamera; if not cam then return end
	local cp = cam.CFrame.Position; local t = os.clock()
	for _, m in CS:GetTagged('FrontDeskNPC') do
		if not m:IsDescendantOf(workspace) then state[m] = nil continue end
		local s = state[m] or setup(m, t); state[m] = s
		if not s then continue end
		if (s.headPos - cp).Magnitude > 160 then continue end
		local tt = t + s.phase

		local who, target = attendTarget()
		if who then
			if s.attendFor ~= who then s.attendFor = who; s.attendStart = t end
			if who == Players.LocalPlayer then target = cp end
			s.lastAttend = t
		elseif s.attendFor and s.lastAttend and t - s.lastAttend < 2.5 and s.attendFor.Character and s.attendFor.Character:FindFirstChild('Head') then
			target = (s.attendFor == Players.LocalPlayer) and cp or s.attendFor.Character.Head.Position
		else
			s.attendFor = nil
		end
		local talk = Talk and Talk.State(m)
		local busyTyping = talk and talk.typing   -- (Nov 4) "let me add you to our system": back to the screen, typing fast
		if busyTyping then
			target = nil; s.attendFor = nil; s.lastAttend = nil
		elseif talk then
			target = cp
			if s.talkStart == nil then s.talkStart = t - talk.t; s.attendStart = s.talkStart end
		else
			s.talkStart = nil
		end
		local attending = target ~= nil
		local glancing = false
		if not attending then
			if t >= s.nextGlance and s.paper and not busyTyping and #s.plan == 0 then
				s.glanceEnd = t + 1.3 + math.random() * .9
				s.nextGlance = s.glanceEnd + 14 + math.random() * 10
			end
			if t < s.glanceEnd and s.paper then glancing = true; target = s.paper.Position end
		else
			s.glanceEnd = 0
		end

		local atKeys = not target and s.keysPos and t >= s.keysFrom and t < s.keysUntil
		local ty, tp = 0, 0
		if target then
			local g1 = (target - s.headPos)
			ty = math.clamp(wrap(yawOf(g1) - yawOf(s.g0)), -LIMIT_YAW, LIMIT_YAW)
			tp = math.clamp(elevOf(g1) - elevOf(s.g0), -PDOWN, PUP)
			if glancing then ty, tp = ty * .85, math.max(tp - math.rad(14), -PDOWN) end
		elseif atKeys then
			-- his eyes are fixed to his head, so a part turn reads as a glance and a full one as a nod
			local g1 = s.keysPos - s.headPos
			ty = wrap(yawOf(g1) - yawOf(s.g0)) * .55; tp = math.clamp(elevOf(g1) - elevOf(s.g0), -PDOWN, PUP) * .55
		else
			ty = math.rad(1.5) * math.noise(tt * .08, 1.7); tp = math.rad(1) * math.noise(tt * .1, 4.1)
		end
		local headSpeed = attending and 2.6 or ((glancing or atKeys) and 4.2 or 3.0)
		s.yaw, s.yv = spring(s.yaw, s.yv, ty, headSpeed, dt)
		s.pitch, s.pv = spring(s.pitch, s.pv, tp, headSpeed, dt)
		local nodT = 0
		if attending and s.attendStart then
			local e = (t - s.attendStart - .7) / 1.1
			if e > 0 and e < 1 then nodT = math.sin(e * math.pi) end
		end
		s.nod, s.nv = spring(s.nod, s.nv, math.rad(9) * nodT, 10, dt)
		s.talkAmp, s.talkAmpV = spring(s.talkAmp, s.talkAmpV, (talk and talk.speaking) and 1 or 0, 6, dt)
		local talkPitch = s.talkAmp * (math.rad(1.6) * math.sin(tt * 7.1) * (.6 + .4 * math.noise(tt * 1.3, 2.2)))
		local talkYaw = s.talkAmp * math.rad(1.2) * math.noise(tt * 1.7, 5.5)

		local br = math.sin(tt * 2 * math.pi / 4.8)
		local Tc = CFrame.Angles(math.rad(.45) * br, 0, 0)
		s.chest.Transform = Tc
		local Cw = s.Rc0 * Tc * s.Rc0:Inverse()

		local up = Vector3.yAxis
		local D = CFrame.fromAxisAngle(up, s.yaw) * CFrame.fromAxisAngle(s.pitchAxis, s.pitch)
		local Dn = CFrame.fromAxisAngle(up, s.yaw * .4) * CFrame.fromAxisAngle(s.pitchAxis, s.pitch * .4)
		local Dfull = CFrame.fromAxisAngle(up, s.yaw + talkYaw) * CFrame.fromAxisAngle(s.pitchAxis, s.pitch - s.nod + talkPitch)
		local roll = CFrame.fromAxisAngle(D * s.g0, math.rad(1) * math.noise(tt * .06, 7.3))
		local Rn = Cw * s.Rn0
		s.neck.Transform = toLocal(Rn, Dn)
		local Dh = roll * Dfull * Dn:Inverse()
		s.head.Transform = toLocal(Dn * Cw * s.Rh0, Dh)

		-- Past 60 studs only the head and chest move; the hands hold their last pose.
		if (s.headPos - cp).Magnitude > 60 then
			table.clear(s.plan); table.clear(s.strokes); s.lastStrike = t
			if s.handsSet then continue end
		end
		s.handsSet = true

		-- PLAN the next keys. Nothing new starts while he attends or reads the log; a stroke already started finishes.
		if busyTyping and not s.busyStart then
			s.busyStart = t; s.enterDone = false
			table.clear(s.plan); s.lastStrike = t + .3
		elseif not busyTyping then
			s.busyStart = nil
		end
		if attending or glancing then
			table.clear(s.plan)
			s.lastStrike = t + (attending and .5 or .1)
		else
			local done = s.busyStart and t - s.busyStart > 2.9
			if done and not s.enterDone then   -- one firm Enter closes the check-in entry, then he waits
				s.enterDone = true; table.clear(s.plan)
				table.insert(s.plan, {f = 'pinky', side = 'r', gap = math.max(s.busyStart + 3.4 - s.lastStrike, .3)})
			elseif #s.plan == 0 and not done and t >= s.lastStrike and (busyTyping or not s.paper or t < s.nextGlance) then
				planWord(s, t, busyTyping)
			end
			local k = s.plan[1]
			while k and t >= s.lastStrike + k.gap - .22 do
				table.remove(s.plan, 1)
				s.lastStrike = math.max(s.lastStrike + k.gap, t + CONTACT_AT)
				if k.look then s.keysFrom = t - .3; s.keysUntil = t + .5 end
				local w = s.wrists[k.side]
				if w then
					local o = keyOffset(k.f)
					w.nx, w.nz, w.moveAt = o.X, o.Y, math.max(t, (w.heldUntil or 0))
					w.heldUntil = s.lastStrike + HOLD_T * .8
				end
				table.insert(s.strokes, {key = k.f .. k.side, f = k.f, side = k.side, start = s.lastStrike - CONTACT_AT})
				k = s.plan[1]
			end
		end

		-- STROKES: at most one per finger. A new one takes over from wherever the finger is.
		local angle, dip = {}, {l = 0, r = 0}
		s.last = s.last or {}
		for i = #s.strokes, 1, -1 do
			local p = s.strokes[i]
			local e = t - p.start
			local hi = s.hands[p.side]; local fi = hi and hi.fingers[p.f]
			if e >= STROKE_T or not fi then table.remove(s.strokes, i)
			elseif e >= 0 and not angle[p.key] then
				if not p.from then p.from = s.last[p.key] or 0 end
				if e >= CONTACT_AT and not p.clicked then p.clicked = true; click(s) end
				angle[p.key] = strokeAngle(e, p.from, LIFT[p.f], fi.contact)
				if e > LIFT_T and e < CONTACT_AT + HOLD_T then dip[p.side] = 1 end
			end
		end
		s.last = angle

		for side, hi in s.hands do
			local sn = side == 'l' and 1 or 2
			local w, arm = s.wrists[side], s.arms[side]
			if attending then w.tx, w.tz, w.moveAt = 0, 0, nil
			elseif w.moveAt and t >= w.moveAt then w.tx, w.tz, w.moveAt = w.nx, w.nz, nil end
			local speed = attending and 10 or 18
			w.x, w.xv = spring(w.x, w.xv, w.tx, speed, dt)
			w.z, w.zv = spring(w.z, w.zv, w.tz, speed, dt)
			local left = math.sqrt((w.tx - w.x) ^ 2 + (w.tz - w.z) ^ 2)
			w.y, w.yv = spring(w.y, w.yv, left > .02 and math.min(left * .35, .03) or 0, 24, dt)   -- hop over the keys between them
			w.dip, w.dipv = spring(w.dip, w.dipv, dip[side], 28, dt)
			if arm then
				local off = hi.fwd * (w.x + .008 * math.noise(tt * .35, sn)) + hi.across * (w.z + .008 * math.noise(tt * .3, sn + 10))
				off += Vector3.yAxis * (w.y - off:Dot(s.keyNormal) / s.keyNormal.Y)   -- stay level with the sloping keys
				local Tu, Tl, fore = M.SolveArm(arm, s.chest0 * Tc, arm.home + off)
				arm.upper.Transform = Tu; arm.lower.Transform = Tl
				local want = CFrame.fromAxisAngle(hi.dipAxis, DIP * w.dip) * hi.rot
				arm.hand.Transform = (fore * arm.hand.CFrame).Rotation:Inverse() * want
			end
			for fi, f in FINGERS do
				local fg = hi.fingers[f]
				if not fg then continue end
				local a = angle[f .. side]
				local idle = math.rad(.5) * math.noise(tt * .6, fi * 3.1, sn)
				local a1 = a or 0
				if not a then
					for _, n in NEIGHBOURS[f] do local na = angle[n .. side]; if na and na < 0 then a1 = math.min(a1, na * FOLLOW) end end
				end
				local a2 = a1 < 0 and -.3 * a1 or STRAIGHTEN * math.min(a1 / fg.contact, 1)
				if f == 'thumb' then
					fg.b1.Transform = fg.base1
					fg.b2.Transform = fg.base2 * CFrame.fromAxisAngle(fg.ax2, a1 + idle)
				else
					fg.b1.Transform = fg.base1 * CFrame.fromAxisAngle(fg.ax1, a1 + idle)
					fg.b2.Transform = fg.base2 * CFrame.fromAxisAngle(fg.ax2, a2)
				end
			end
		end
	end
end

function M.Start()
	if started then return end
	started = true
	RunService:BindToRenderStep('FrontDeskNPC', Enum.RenderPriority.Camera.Value + 2, step)
end
return M
