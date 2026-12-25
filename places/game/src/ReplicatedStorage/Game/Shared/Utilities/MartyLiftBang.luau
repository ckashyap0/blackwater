--!strict
-- MARTY AT THE LIFT DOOR (Dec 23b, Ryan: 'if all players make it on time do loud banging noises and him physically banging
-- on the elevator door as it closes and you depart'; Dec 23e: 'make sure the banging Marty on the elevator door works
-- well'). Client only: how he acts it, and what the crew inside hears, sees and feels.
-- The server (Floors.MartyFloor4) writes one plan on the cabin as the doors start to close, and every screen plays it on
-- server time, so all of them get the same blows together. The cabin outlives Floor 4, so the blows go on as it leaves.
--   MartyBangAt    server time the plan counts from (the doors start to close)
--   MartyBangPlan  't:weight:kind,...'  B both fists, L / R one fist, P flat palm, S shoulder, M muffled (he is above you now)
-- Each blow: sheet metal, a low thump and a loose rattle at the door; the leaf he hit buckles and springs back, rust falls
-- from the header, the light dips (never more than twice a second, never to black). Doors that open again end it.
-- Old version: ServerStorage.BW_ScriptBackups.MartyLiftBang_Dec23e4.
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local Anim = require(script.Parent.MartyAnim) :: any
local Rig = require(script.Parent.MartyRig) :: any
local PeekPoses = require(script.Parent.Parent.Config.MartyPeekPoses) :: any
local M = {}
export type Hit = { t: number, w: number, k: string }
export type Plan = { at: number, hits: { Hit }, text: string }
local LATE = 0.3 -- a blow this late (a hitch, a late joiner) is skipped, not bunched up
local DOOR = Vector3.new(0, 25.4, -8.3) -- where the leaves meet, outside, in the cabin's fixed place
local DIP_GAP = 0.5
local BUCKLE = 0.085 -- studs the struck leaf gives at weight 1 (its inner edge; 1.3 = the hardest blow, .11)
local SPILL = 2.6 -- the cabin's light falling out through the doors onto him
local REST = 1.6 -- seconds after the last blow that everything is put back
-- (measured in Play: many of these library takes have up to 1.6 s of silence before the hit) {id, where the hit starts}
-- (Dec 23e, Ryan: 'no more of that rock sounds') only hollow metal: tank and dumpster hits; the crunchy booms are out
local SLAM = { { '9116887596', 0.26 }, { '9114204396', 0.6 } }
local BOOM = { { '9114204165', 1.56 } }
local THUD = { { '9119872797', 0.02 }, { '9119874551', 0.02 } }
local LOOSE = { { '9113763639', 0.17 }, { '9113755181', 0.34 }, { '9125434836', 0 } }
local hitNo = 0
local started = false
local plan: Plan? = nil
local nextHit = 1
local kick, kickSide, kickAt = 0, 0, -9
local dipAt, dipDepth = -9, 0
local lights: { [Light]: number } = {}
local leaves: { { model: Model, side: number, base: CFrame?, set: CFrame? } } = {}
local spill: SpotLight? = nil
local spillK = 0
local dust: ParticleEmitter? = nil
local nudged: CFrame?, nudge: CFrame? = nil, nil -- the view as we left it, and what we added to it

local function cabinNow(): Instance?
	local rt = workspace:FindFirstChild('Runtime')
	local env = rt and rt:FindFirstChild('DescentEnvironment')
	return env and env:FindFirstChild('Elevator') or nil
end

-- the plan the server has set for this ride, or nil
function M.Plan(): Plan?
	local cabin = cabinNow()
	local at = cabin and cabin:GetAttribute('MartyBangAt')
	local text = cabin and cabin:GetAttribute('MartyBangPlan')
	if type(at) ~= 'number' or type(text) ~= 'string' then
		plan = nil
		return nil
	end
	local old = plan
	if old and old.at == at and old.text == text then
		return old
	end
	local hits: { Hit } = {}
	for _, one in string.split(text, ',') do
		local p = string.split(one, ':')
		local t, w = tonumber(p[1]), tonumber(p[2])
		if t and w then
			table.insert(hits, { t = t, w = w, k = p[3] or 'B' })
		end
	end
	if #hits == 0 then
		return nil
	end
	local new: Plan = { at = at, hits = hits, text = text }
	plan = new
	nextHit = 1
	hitNo = 0 -- (the same takes in the same order on every screen)
	return new
end

local function inside(): boolean
	local me = Players.LocalPlayer
	local root = me and me.Character and me.Character:FindFirstChild('HumanoidRootPart')
	if not root or not root:IsA('BasePart') then
		return false
	end
	local p = root.Position
	return math.abs(p.X) < 9 and p.Z > -8 and p.Z < 9 and p.Y > 18 and p.Y < 33
end

------------------------------------------------------------------ HIS BODY (Dec 23e)
-- He is posed in the world, not in bone angles: hips, chest and hands run on splines through key poses timed on the plan,
-- the arms and legs reach (two-bone) to where the hands and feet must be, so a blow really lands on the leaf and a foot
-- really stays on the floor. Frame F: his spot, facing the doors (X = his right, Y = up, -Z = the doors).
local LEAF_FACE = -8.066 -- the hall side of the painted leaves (z), closed or open
local SPOT_Z = -10.45 -- his feet (= BANG_Z on the server)
local PALM, EDGE = 0.29, 0.225 -- wrist to the surface: flat palm / the side of the fist (measured on his hand mesh)
local HAND_HALF = 0.34 -- a hand is this wide: it never goes nearer to the open gap than this
type Pose = { [string]: { number } }
-- Hip {side, up, forward} studs, HipR / ChR {lean forward, turn left, roll} degrees, HL / HR {x, y, distance from the
-- leaf} studs, Md {left hand flat 0..1, right hand flat 0..1, head cock degrees}
local READY: Pose = { Hip = { 0, -0.12, 0 }, HipR = { 3, 0, 0 }, ChR = { 7, 0, 0 }, HL = { -1.2, 3.5, 1.75 }, HR = { 1.2, 3.35, 1.8 }, Md = { 0, 0, 9 } }
local function mix(over: Pose): Pose
	local o = table.clone(READY)
	for k, v in over do
		o[k] = v
	end
	return o
end
-- kinds: B both fists, L / R one fist, P flat right palm, S right shoulder. {wind-up, contact, just after}
local KEYS: { [string]: { Pose } } = {
	B = {
		mix({ Hip = { 0, -0.05, -0.1 }, HipR = { -5, 0, 0 }, ChR = { -9, 0, 0 }, HL = { -1.45, 7.5, 1.5 }, HR = { 1.45, 7.6, 1.5 }, Md = { 0, 0, 3 } }),
		mix({ Hip = { 0, -0.3, 0.64 }, HipR = { 9, 0, 0 }, ChR = { 13, 0, 0 }, HL = { -1.95, 6.2, 0 }, HR = { 1.95, 6.3, 0 }, Md = { 0, 0, -2 } }),
		mix({ Hip = { 0, -0.3, 0.66 }, HipR = { 8, 0, 0 }, ChR = { 9, 0, 0 }, HL = { -1.85, 6.0, 0.3 }, HR = { 1.85, 6.15, 0.3 }, Md = { 0, 0, -4 } }),
	},
	R = {
		mix({ Hip = { 0.05, -0.1, 0.1 }, HipR = { 0, -10, 0 }, ChR = { -4, -20, 0 }, HL = { -1.15, 5.4, 0.6 }, HR = { 1.05, 7.6, 1.6 }, Md = { 0, 0, 6 } }),
		mix({ Hip = { 0, -0.25, 0.65 }, HipR = { 7, 9, 0 }, ChR = { 11, 15, 0 }, HL = { -1.15, 5.2, 0.7 }, HR = { 0.95, 6.3, 0 }, Md = { 0, 0, -3 } }),
		mix({ Hip = { 0, -0.25, 0.6 }, HipR = { 7, 5, 0 }, ChR = { 8, 9, 0 }, HL = { -1.15, 5.2, 0.6 }, HR = { 0.95, 6.1, 0.28 }, Md = { 0, 0, -5 } }),
	},
	L = {
		mix({ Hip = { -0.05, -0.1, 0.1 }, HipR = { 0, 10, 0 }, ChR = { -4, 20, 0 }, HL = { -1.05, 7.6, 1.6 }, HR = { 1.15, 5.4, 0.6 }, Md = { 0, 0, -6 } }),
		mix({ Hip = { 0, -0.25, 0.65 }, HipR = { 7, -9, 0 }, ChR = { 11, -15, 0 }, HL = { -0.95, 6.3, 0 }, HR = { 1.15, 5.2, 0.7 }, Md = { 0, 0, 3 } }),
		mix({ Hip = { 0, -0.25, 0.6 }, HipR = { 7, -5, 0 }, ChR = { 8, -9, 0 }, HL = { -0.95, 6.1, 0.28 }, HR = { 1.15, 5.2, 0.6 }, Md = { 0, 0, 5 } }),
	},
	P = {
		mix({ Hip = { 0.05, -0.15, 0.3 }, HipR = { 3, -9, 0 }, ChR = { 0, -18, 0 }, HL = { -1.2, 5.3, 0.9 }, HR = { 1.25, 7.0, 1.25 }, Md = { 0, 1, 4 } }),
		mix({ Hip = { 0, -0.28, 0.72 }, HipR = { 8, 7, 0 }, ChR = { 11, 12, 0 }, HL = { -1.2, 5.1, 0.8 }, HR = { 1.0, 6.7, 0 }, Md = { 0, 1, 7 } }),
		mix({ Hip = { 0, -0.28, 0.72 }, HipR = { 8, 7, 0 }, ChR = { 11, 11, 0 }, HL = { -1.2, 5.1, 0.8 }, HR = { 1.0, 6.7, 0 }, Md = { 0, 1, 9 } }),
	},
	S = {
		mix({ Hip = { 0, -0.15, -0.05 }, HipR = { 0, 22, 0 }, ChR = { 2, 12, 0 }, HL = { -1.2, 4.9, 1.7 }, HR = { 0.9, 4.7, 1.35 }, Md = { 0, 0, 6 } }),
		mix({ Hip = { 0.1, -0.35, 0.95 }, HipR = { 7, 38, 0 }, ChR = { 7, 24, 0 }, HL = { -1.2, 4.8, 1.3 }, HR = { 0.85, 4.35, 0.5 }, Md = { 0, 0, -6 } }),
		mix({ Hip = { 0.1, -0.35, 0.9 }, HipR = { 7, 36, 0 }, ChR = { 6, 22, 0 }, HL = { -1.2, 4.8, 1.3 }, HR = { 0.85, 4.35, 0.5 }, Md = { 0, 0, -8 } }),
	},
}
function M.Clip(hits: { Hit }): any
	local T: { number }, K: { Pose } = { -1 }, { READY }
	local last = -1
	local function key(t: number, k: Pose)
		t = math.max(t, last + 0.03)
		table.insert(T, t)
		table.insert(K, k)
		last = t
	end
	for i, h in hits do
		local k = KEYS[h.k]
		if k then
			local room = h.t - last
			if room > 0.6 then
				if i > 1 then
					key(last + 0.16, READY)
				end
				key(h.t - 0.68, READY)
				key(h.t - 0.24, k[1])
			else
				key(h.t - math.min(0.2, room * 0.55), k[1])
			end
			key(h.t, k[2])
			key(h.t + 0.09, k[3])
		end
	end
	key(last + 0.4, READY)
	return Anim.Clip({ T = T, K = K })
end

local function turn(p: number, y: number, r: number): CFrame
	return CFrame.fromOrientation(math.rad(-p), math.rad(y), math.rad(r))
end
local function swing(a: Vector3, b: Vector3): CFrame
	local ax = a:Cross(b)
	local s = ax.Magnitude
	if s < 1e-6 then
		return CFrame.identity
	end
	return CFrame.fromAxisAngle(ax / s, math.atan2(s, a:Dot(b)))
end
local function smooth(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
-- his standing pose, measured once per rig from his feet
local function measure(A: any): any
	local T, P = A.tf.Stand, PeekPoses.Parents
	local root = A.model.PrimaryPart
	local W: { [string]: CFrame } = {}
	local rootRel = (A.feet0 or A.feet):ToObjectSpace((A.base0 or A.base) * A.model:GetPivot():ToObjectSpace(root.CFrame))
	for _, n in PeekPoses.Order do
		W[n] = (P[n] and W[P[n]] or rootRel) * A.bones[n].CFrame * T[n]
	end
	local ax = A.axes.Head
	local limb = {}
	for _, s in { 'Left', 'Right' } do
		limb[s .. 'Arm'] = { (W[s .. 'LowerArm'].Position - W[s .. 'UpperArm'].Position).Magnitude, (W[s .. 'Hand'].Position - W[s .. 'LowerArm'].Position).Magnitude }
		limb[s .. 'Leg'] = { (W[s .. 'LowerLeg'].Position - W[s .. 'UpperLeg'].Position).Magnitude, (W[s .. 'Foot'].Position - W[s .. 'LowerLeg'].Position).Magnitude }
	end
	return { W = W, limb = limb, head = CFrame.fromMatrix(Vector3.zero, ax.X, ax.Y, ax.Z):Inverse() }
end
-- one limb from its parent's world frame to an end point: the bones' new Transforms and the end's frame
local function reach(A: any, parent: CFrame, up: string, low: string, tip: string, len: { number }, goal: Vector3, pole: Vector3, rot: CFrame)
	local T = A.tf.Stand
	local bu, bl, bt = A.bones[up], A.bones[low], A.bones[tip]
	local U0 = parent * bu.CFrame * T[up]
	local L0 = U0 * bl.CFrame * T[low]
	local H = U0.Position
	local to = goal - H
	local dist = math.clamp(to.Magnitude, math.abs(len[1] - len[2]) + 0.05, len[1] + len[2] - 0.004)
	local dir = to.Unit
	pole = (pole - dir * pole:Dot(dir)).Unit
	local ca = math.clamp((len[1] ^ 2 + dist * dist - len[2] ^ 2) / (2 * len[1] * dist), -1, 1)
	local knee = H + dir * (len[1] * ca) + pole * (len[1] * math.sqrt(1 - ca * ca))
	local U1 = CFrame.new(H) * swing((L0.Position - H).Unit, (knee - H).Unit) * U0.Rotation
	local tu = (parent * bu.CFrame):ToObjectSpace(U1)
	local L1 = U1 * bl.CFrame * T[low]
	local F1 = (L1 * bt.CFrame * T[tip]).Position
	local L2 = CFrame.new(L1.Position) * swing((F1 - L1.Position).Unit, (H + dir * dist - L1.Position).Unit) * L1.Rotation
	local tl = (U1 * bl.CFrame):ToObjectSpace(L2)
	local at = L2 * bt.CFrame * T[tip]
	return tu, tl, (L2 * bt.CFrame):ToObjectSpace(CFrame.new(at.Position) * rot)
end
-- how far the open gap reaches to each side of the middle right now
local function gapNow(): number
	local cabin = cabinNow()
	local doors = cabin and cabin:FindFirstChild('Doors')
	local leaf = doors and doors:FindFirstChild('RightLeafVisual')
	local face = leaf and leaf:FindFirstChild('ElevDoorLeaf')
	if face and face:IsA('BasePart') then
		return math.max(0, face.Position.X - face.Size.X / 2)
	end
	return 0
end

-- pose him for this frame. e = seconds on the plan; since = seconds he has been at the doors (0 = the first frame);
-- eye = what he stares at. gap is only passed by tests.
function M.Act(A: any, hits: { Hit }, e: number, since: number, eye: Vector3, gap: number?)
	local L = A.liftBang
	if not L then
		L = measure(A)
		A.liftBang = L
	end
	if L.hits ~= hits then
		L.hits = hits
		L.clip = M.Clip(hits)
	end
	local B, T, W0 = A.bones, A.tf.Stand, L.W
	if since <= 0 or not L.from then
		-- where the run left him: every part goes on from there
		L.from = { hip = B.LowerTorso.TransformedWorldCFrame, LeftFoot = B.LeftFoot.TransformedWorldCFrame, RightFoot = B.RightFoot.TransformedWorldCFrame, t = {} }
		for _, n in PeekPoses.Order do
			L.from.t[n] = B[n].Transform
		end
		L.F = CFrame.lookAlong(Vector3.new(math.clamp(A.pos.X, -0.3, 0.3), A.pos.Y, SPOT_Z), Vector3.zAxis)
	end
	local F: CFrame, from = L.F, L.from
	local D = LEAF_FACE - SPOT_Z
	local c = L.clip
	local open = gap or gapNow()
	local live = os.clock()
	-- the hips drive, the chest follows them, the head a beat later
	local h, hr = c:sample('Hip', e + 0.02), c:sample('HipR', e + 0.02)
	local ch = c:sample('ChR', e + 0.005)
	local breath = math.noise(live * 0.9, 3.1) * 1.2
	local hipTurn = F.Rotation * turn(hr[1], hr[2], hr[3])
	local hip = CFrame.new(F * (W0.LowerTorso.Position + Vector3.new(h[1], h[2], -h[3]))) * hipTurn * W0.LowerTorso.Rotation
	local w = smooth(since / 0.32)
	hip = from.hip:Lerp(hip, w)
	local parent = B.LowerTorso.Parent
	B.LowerTorso.Transform = (parent.TransformedWorldCFrame * B.LowerTorso.CFrame):ToObjectSpace(hip)
	local function set(n: string, t: CFrame)
		B[n].Transform = w < 1 and from.t[n]:Lerp(t, w) or t
	end
	local cj = hip * B.UpperTorso.CFrame
	set('UpperTorso', CFrame.new(T.UpperTorso.Position) * cj.Rotation:ToObjectSpace(hipTurn * turn(ch[1] + breath, ch[2], ch[3]) * W0.UpperTorso.Rotation))
	local chest = cj * B.UpperTorso.Transform
	-- the head: a level stare at you through the gap, whatever the body does
	local md = c:sample('Md', e - 0.03)
	local hj = chest * B.Head.CFrame
	local rel = F:VectorToObjectSpace(eye - (hj.Position + Vector3.new(0, 0.55, 0)))
	local yaw = math.clamp(math.atan2(-rel.X, -rel.Z), -1.1, 1.1)
	local pitch = math.clamp(math.atan2(rel.Y, math.sqrt(rel.X ^ 2 + rel.Z ^ 2)), -0.8, 0.45)
	set('Head', CFrame.new(T.Head.Position) * hj.Rotation:ToObjectSpace(F.Rotation * CFrame.fromOrientation(pitch, yaw, math.rad(md[3])) * L.head))
	-- the hands
	local flat = c:sample('Md', e)
	for i, s in { 'Left', 'Right' } do
		local side = i == 1 and -1 or 1
		local p = c:sample(i == 1 and 'HL' or 'HR', e)
		local m = math.clamp(flat[i], 0, 1)
		local x, g = p[1] * side, math.max(p[3], 0)
		x = math.max(x, math.min(open, 2.05) + HAND_HALF) -- never in the gap: he hits the leaves, not the hole between them
		if open + HAND_HALF > x + 0.01 then
			g = math.max(g, 0.45)
		end
		local goal = F * Vector3.new(x * side, p[2], -(D - g - EDGE - (PALM - EDGE) * m))
		-- (hand mesh: Y = to the fingers, Z = to the thumb, X = out of the left palm / into the right one)
		local fist = CFrame.identity
		local palm = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, 0, side), Vector3.yAxis, Vector3.new(-side, 0, 0))
		local tilt = CFrame.Angles(math.rad(-10 * math.min(g, 1) * (1 - m)), 0, 0)
		local rot = F.Rotation * tilt * fist:Lerp(palm, m)
		local pole = F:VectorToWorldSpace(Vector3.new(side * 0.75, -0.8, 0.25))
		local tu, tl, th = reach(A, chest, s .. 'UpperArm', s .. 'LowerArm', s .. 'Hand', L.limb[s .. 'Arm'], goal, pole, rot)
		set(s .. 'UpperArm', tu)
		set(s .. 'LowerArm', tl)
		set(s .. 'Hand', th)
	end
	-- the feet: one step each into a wide stance (left foot ahead), then nailed to the floor
	for i, s in { 'Left', 'Right' } do
		local n = s .. 'Foot'
		local rest = W0[n]
		local back = i == 2
		local goal = F
			* (CFrame.new(rest.Position + Vector3.new(back and 0.12 or -0.12, back and 0.2 or 0, back and 0.6 or -0.7)) * CFrame.Angles(back and math.rad(-17) or 0, 0, 0) * rest.Rotation)
		local u = smooth((since - (back and 0.14 or 0)) / 0.3)
		local foot = from[n]:Lerp(goal, u) + Vector3.new(0, 0.32 * math.sin(math.pi * u), 0)
		local tu, tl, tf = reach(A, hip, s .. 'UpperLeg', s .. 'LowerLeg', n, L.limb[s .. 'Leg'], foot.Position, F.LookVector + F.RightVector * (back and 0.15 or -0.15), foot.Rotation)
		B[s .. 'UpperLeg'].Transform, B[s .. 'LowerLeg'].Transform, B[n].Transform = tu, tl, tf
	end
	-- the face: a dead calm stare; the lip only lifts as each blow lands
	local snarl = 0
	for _, one in hits do
		local a = e - one.t
		if a > -0.12 and a < 0.4 and KEYS[one.k] then
			snarl = math.max(snarl, a < 0 and smooth(1 + a / 0.12) or 1 - smooth(a / 0.4))
		end
	end
	Rig.FaceMix(A, { stare = 0.8, snarl = 0.5 * snarl })
end

local function calm(): boolean
	local ok, on = pcall(function()
		return game:GetService('GuiService').ReducedMotionEnabled
	end)
	return Players.LocalPlayer:GetAttribute('EHReduceMotion') == true or (ok and on == true)
end

local function blow(h: Hit, late: number)
	local ok, Fear = pcall(function()
		return require(script.Parent.MartyFear) :: any
	end)
	if not ok then
		return
	end
	local far = h.k == 'M'
	local cabin = cabinNow()
	local left = cabin and cabin:GetAttribute('TravelStartedAt')
	local up = type(left) == 'number' and math.max(0, workspace:GetServerTimeNow() - left - 0.6) * 5 or 0
	local side = h.k == 'L' and 1 or (h.k == 'R' or h.k == 'P' or h.k == 'S') and -1 or 0 -- (he faces in: his left is your right)
	local at = DOOR + Vector3.new(side * 0.9, up, 0)
	local w = h.w
	local slap = h.k == 'P' -- (a flat hand: a sharper, thinner clap of the panel, less of the low end)
	hitNo += 1
	local turnNo = hitNo
	local function play(pool: string, takes: any, vol: number, speed: number, cut: number)
		local take = takes[(turnNo - 1) % #takes + 1]
		local s = Fear.Cue(pool, { id = 'rbxassetid://' .. take[1], startAt = take[2] + late * speed, at = at, vol = vol * w, speed = speed, near = 14, far = 120, life = 3, muffle = false })
		if s and (far or cut < 0) then
			local eq = Instance.new('EqualizerSoundEffect')
			eq.HighGain = far and -34 or cut
			eq.MidGain = far and -12 or cut / 3
			eq.LowGain = far and 2 or 3
			eq.Parent = s
		end
	end
	play('metal', SLAM, far and 1.2 or 2.4, slap and 0.86 or 0.62 - 0.1 * (w - 0.8), 0)
	play('metal', BOOM, far and 0.9 or slap and 0.5 or 1.4, 0.72, 0)
	play('whomp', THUD, far and 0.7 or slap and 0.8 or 1.5, 0.55, -24)
	if not far then
		task.delay(0.045, play, 'rattle', LOOSE, 1.5, 1.05, 0)
	end
	if late < 0.2 then
		kick, kickSide, kickAt = far and w * 0.18 or w, side, os.clock() - late
		if not far then
			if os.clock() - dipAt >= DIP_GAP then
				dipAt, dipDepth = os.clock(), math.clamp(0.28 + 0.2 * w, 0, 0.55)
			end
			if dust then
				dust:Emit(math.floor(7 * w + 0.5))
			end
			if inside() then
				pcall(Fear.Beat, 0.5 + 0.7 * w)
			end
		end
	end
end

-- the cabin light spilling out at him, and the rust that shakes loose over the doors (made for the scene, gone with it)
local function dress(cabin: Instance)
	if spill then
		return
	end
	local touch = game:GetService('UserInputService').TouchEnabled
	local lamp = Instance.new('Attachment')
	lamp.Name = 'MartyLiftSpill'
	lamp.CFrame = CFrame.lookAt(Vector3.new(0, 30.2, -3.2), Vector3.new(0, 25.3, -10.6))
	local s = Instance.new('SpotLight')
	s.Angle, s.Range, s.Brightness, s.Shadows = 95, 20, 0, not touch
	s.Color = Color3.fromRGB(255, 232, 196)
	s.Parent = lamp
	lamp.Parent = workspace.Terrain
	spill, spillK = s, 0
	local p = Instance.new('Part')
	p.Name = 'MartyLiftDust'
	p.Size, p.CFrame = Vector3.new(7, 0.1, 0.5), CFrame.new(0, 31, -7.55)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	local e = Instance.new('ParticleEmitter')
	e.Enabled = false
	local ok, fx = pcall(function()
		return (require(script.Parent.Parent.Config.FX) :: any).Textures.Spark
	end)
	if ok and type(fx) == 'string' and fx ~= '' then
		e.Texture = fx
	end
	e.Color = ColorSequence.new(Color3.fromRGB(112, 84, 62), Color3.fromRGB(70, 58, 48))
	e.LightEmission, e.LightInfluence = 0, 1
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.07, 0.03), NumberSequenceKeypoint.new(1, 0.05, 0.02) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.8, 0.25), NumberSequenceKeypoint.new(1, 1) })
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Speed, e.SpreadAngle, e.Acceleration = NumberRange.new(0.3, 1.6), Vector2.new(25, 25), Vector3.new(0, -13, 0)
	e.Lifetime, e.Rotation = NumberRange.new(0.7, 1.15), NumberRange.new(0, 360)
	e.Parent = p
	p.Parent = cabin
	dust = e
end

local function settle()
	for l, b in lights do
		if l.Parent then
			l.Brightness = b
		end
	end
	table.clear(lights)
	for _, v in leaves do
		if v.base and v.set and v.model.Parent and v.model:GetPivot() == v.set then
			v.model:PivotTo(v.base)
		end
	end
	table.clear(leaves)
	if spill and spill.Parent then
		spill.Parent:Destroy()
	end
	if dust and dust.Parent then
		dust.Parent:Destroy()
	end
	spill, dust = nil, nil
end

-- the door leaves and the light, on top of whatever drew them this frame
local function shake(cabin: Instance, dt: number)
	local age = os.clock() - kickAt
	local k = kick * math.exp(-age * 11)
	if #leaves == 0 then
		for _, d in cabin:GetDescendants() do
			local name = d:IsA('Model') and d:GetAttribute('DoorVisual')
			if name then
				table.insert(leaves, { model = d :: Model, side = name == 'LeftDoor' and -1 or 1 })
			elseif d:IsA('SurfaceLight') and d.Parent and d.Parent.Name == 'Diffuser' then
				lights[d] = d.Brightness
			end
		end
	end
	for _, v in leaves do
		if v.model.Parent then
			local here = v.model:GetPivot()
			if not v.set or here ~= v.set then
				v.base = here -- (the slide moved it this frame)
			end
			local base = v.base :: CFrame
			local set = base
			local mine = (kickSide == 0 or kickSide == v.side) and 1 or 0.35 -- (the other leaf only shivers with it)
			local z = BUCKLE * k * mine * math.cos(age * 34) * (1 - math.exp(-math.max(age, 0) * 160))
			if k > 0.01 then
				-- hung at its outer edge: pushed in where he hit it, back past its rest and still
				local hinge = CFrame.new(base.X + v.side * 4, base.Y, base.Z)
				set = hinge * CFrame.Angles(0, v.side * math.asin(0.7 * z / 8), 0) * hinge:Inverse() * CFrame.new(0, 0, 0.3 * z) * base
			end
			if set ~= here then
				v.model:PivotTo(set)
			end
			v.set = v.model:GetPivot()
		end
	end
	local d = os.clock() - dipAt
	local dim = 1 - dipDepth * (d < 0.04 and d / 0.04 or math.exp(-(d - 0.04) * 6))
	for l, b in lights do
		if l.Parent then
			l.Brightness = b * dim
		end
	end
	if spill then
		spillK = math.min(1, spillK + dt / 0.5)
		spill.Brightness = SPILL * spillK * dim
	end
	local cam = workspace.CurrentCamera
	if cam and k > 0.01 and inside() and not calm() then
		local a = math.rad(0.75) * k
		local n = CFrame.new(0, 0, 0.05 * k * math.cos(age * 30))
			* CFrame.Angles(a * math.cos(age * 38), a * 0.4 * math.sin(age * 31), a * 0.6 * (kickSide == 0 and 0.5 or kickSide) * math.cos(age * 27))
		cam.CFrame *= n
		nudged, nudge = cam.CFrame, n
	end
end

function M.Start()
	if started or not RunService:IsClient() then
		return
	end
	started = true
	task.spawn(function()
		local all = {}
		for _, list in { SLAM, BOOM, THUD, LOOSE } do
			for _, take in list do
				local s = Instance.new('Sound')
				s.SoundId = 'rbxassetid://' .. tostring(take[1])
				table.insert(all, s)
			end
		end
		pcall(function()
			game:GetService('ContentProvider'):PreloadAsync(all)
		end)
	end)
	-- (Dec 24b) last frame's nudge comes off before the camera reads its own view back: it used to add up, hit after hit
	RunService:BindToRenderStep('BlackwaterMartyLiftBangBack', Enum.RenderPriority.First.Value, function()
		local cam = workspace.CurrentCamera
		if nudged and nudge and cam and cam.CFrame == nudged then
			cam.CFrame = nudged * nudge:Inverse()
		end
		nudged, nudge = nil, nil
	end)
	RunService:BindToRenderStep('BlackwaterMartyLiftBang', Enum.RenderPriority.Camera.Value + 10, function(dt: number)
		local p = M.Plan()
		local cabin = p and cabinNow()
		local e = p and workspace:GetServerTimeNow() - p.at or 0
		if not p or not cabin or e > p.hits[#p.hits].t + REST then
			if #leaves > 0 then
				settle()
			end
			return
		end
		dress(cabin)
		while p.hits[nextHit] and e >= p.hits[nextHit].t do
			local h = p.hits[nextHit]
			nextHit += 1
			if e - h.t < LATE then
				blow(h, e - h.t)
			end
		end
		shake(cabin, dt)
	end)
end

return M
