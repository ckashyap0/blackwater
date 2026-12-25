--!nonstrict
-- THE LIFT SCENE, what you see and hear (Dec 24b, Ryan: 'after everyone gets to the elevator you hear large throbbing noises
-- from your heart, very slow, and Marty moves in slow motion... if you don't interact on time he comes in and grabs all of you
-- at once, a VERY VERY scary animation; if closed he speeds back up and bangs on the door'). Client only.
-- The server (Floors.MartyFloor4) writes the state on the floor model; this module only reads it:
--   LiftScene = nil | 'Slow' | 'Closed' | 'Grab'     LiftSceneAt / LiftSceneEnd / LiftGrabAt = server times
-- IN/OUT  (Dec 24c, Ryan: 'add a transition like a video glitch, or a blink, or both') going in, the picture tears like a bad
--         tape and you blink once: he is already slow when your eyes open. Coming out, one short snap of the same tape.
-- SLOW    a heart, very slow and huge, everything else pushed away behind it; the picture closes in on each beat, the colour
--         runs out of it, dust stands in the air, the hall lamps die behind him; he reaches for you as he comes.
-- CLOSED  it all lets go: the picture in .3 s, the sound on his first blow on the doors (Utilities.MartyLiftBang).
-- GRAB    he is in the cabin; both arms go round the whole crew, haul them off the floor to his face one after another, the light
--         goes to one swinging bulb, silence, and he roars. Black at T_BLACK, held until the screen that belongs there is up,
--         never longer than LIMIT after contact.
-- Everything it touches is written down first and put back in rest(), whichever way the scene ends. NO GORE.
local RunService = game:GetService('RunService')
local Players = game:GetService('Players')
local Lighting = game:GetService('Lighting')
local SoundService = game:GetService('SoundService')
local U = script.Parent
local M = {}
M.GRAB_LEN = 3.0 -- contact to the server's damage (Floors.MartyFloor4 reads it)

-- SOUND SLOTS (stand-ins from sounds already in the game; swap them here only). {id, starts at, volume, speed}
local SOUND = {
	-- du, dum; then the same two again higher up, so that small speakers have something to beat with (Dec 25, Ryan: 'loud, slow')
	Heart = { { '9119872797', 0.02, 6.5, 0.5 }, { '9119872797', 0.02, 5, 0.42 }, { '9119872797', 0.02, 2.6, 0.85 }, { '9119872797', 0.02, 1.9, 0.72 } },
	SlowStep = { { '9113523963', 0.06, 1.8, 0.4 } },
	SlowBreath = { { '9114555699', 0, 0.9, 0.42 } },
	Tape = { { '9117060042', 0, 1.1, 0.8 } }, -- the picture tearing
	Rush = { { '9039693361', 1.5, 1.6, 1.25 } },
	GrabImpact = { { '9116887596', 0.26, 1.6, 0.55 }, { '9119874551', 0.02, 3, 0.36 } },
	GrabRoar = { { '9125474863', 0.44, 2.6, 0.64 }, { '9125474518', 0.44, 1.8, 0.58 }, { '9125652949', 0, 2.4, 0.68 }, { '9113985596', 0, 2.2, 0.5 }, { '9119872797', 0.02, 3, 0.32 } },
}
local MUFFLE = { low = -3, mid = -15, high = -42 } -- what the rest of the world loses while his time is slow

local BEAT, BEAT_LAST, LAST = 1.27, 1.0, 2 -- seconds per beat (47 a minute), in the last LAST seconds (60)
local T_LAMP, T_HUSH, T_ROAR, T_BLACK = 0.42, 1.2, 1.5, 2.6
local LIMIT, LIFT = 6, 0.4 -- everything is back by this long after contact, whatever happened; the fade out of the black
local V, d = Vector3.new, math.rad
local player = Players.LocalPlayer

local function sat(u) return math.clamp(u, 0, 1) end
local function smooth(u) u = sat(u) return u * u * (3 - 2 * u) end
local function smoother(u) u = sat(u) return u * u * u * (u * (u * 6 - 15) + 10) end
local function mix(a, b, u) return a + (b - a) * u end
local function noise(t, s) return math.clamp(math.noise(t * 7, s) * 1.6 + math.noise(t * 15, s + 30) * 0.6, -1, 1) end
local function swing(a, b)
	local ax = a:Cross(b)
	local s = ax.Magnitude
	if s < 1e-6 then return CFrame.identity end
	return CFrame.fromAxisAngle(ax / s, math.atan2(s, a:Dot(b)))
end

------------------------------------------------------------------ his body, posed in the world
local Rig, Poses, Order, Parents
local function load()
	if Rig then return end
	Rig = require(U.MartyRig)
	Poses = require(U.Parent.Config.MartyF4Poses)
	local pk = require(U.Parent.Config.MartyPeekPoses)
	Order, Parents = pk.Order, pk.Parents
end
local function measure(A)
	local T, W = A.tf.Stand, {}
	local rootRel = A.feet:ToObjectSpace(A.base * A.model:GetPivot():ToObjectSpace(A.model.PrimaryPart.CFrame))
	for _, n in Order do W[n] = (Parents[n] and W[Parents[n]] or rootRel) * A.bones[n].CFrame * T[n] end
	local ax, len = A.axes.Head, {}
	for _, s in { 'Left', 'Right' } do
		len[s .. 'Arm'] = { (W[s .. 'LowerArm'].Position - W[s .. 'UpperArm'].Position).Magnitude, (W[s .. 'Hand'].Position - W[s .. 'LowerArm'].Position).Magnitude }
		len[s .. 'Leg'] = { (W[s .. 'LowerLeg'].Position - W[s .. 'UpperLeg'].Position).Magnitude, (W[s .. 'Foot'].Position - W[s .. 'LowerLeg'].Position).Magnitude }
	end
	return { W = W, len = len, head = CFrame.fromMatrix(Vector3.zero, ax.X, ax.Y, ax.Z):Inverse() }
end
-- two bones to a point. stretch > 1 draws the arm out longer than an arm should be
local function limb(A, parent, names, len, goal, pole, rot, stretch)
	local T, B, k = A.tf.Stand, A.bones, stretch or 1
	local bu, bl, bt = B[names[1]], B[names[2]], B[names[3]]
	local a, b = len[1] * k, len[2] * k
	local ku = CFrame.new(bl.CFrame.Rotation:Inverse() * (bl.CFrame.Position * (k - 1))) * T[names[2]]
	local kl = CFrame.new(bt.CFrame.Rotation:Inverse() * (bt.CFrame.Position * (k - 1))) * T[names[3]]
	local U0 = parent * bu.CFrame * T[names[1]]
	local H, L0 = U0.Position, U0 * bl.CFrame * ku
	local to = goal - H
	local dist = math.clamp(to.Magnitude, math.abs(a - b) + 0.05, a + b - 0.004)
	local dir = to.Unit
	pole = pole - dir * pole:Dot(dir)
	pole = pole.Magnitude > 1e-3 and pole.Unit or dir:Cross(Vector3.xAxis).Unit
	local ca = math.clamp((a * a + dist * dist - b * b) / (2 * a * dist), -1, 1)
	local knee = H + dir * (a * ca) + pole * (a * math.sqrt(1 - ca * ca))
	local U1 = CFrame.new(H) * swing((L0.Position - H).Unit, (knee - H).Unit) * U0.Rotation
	local L1 = U1 * bl.CFrame * ku
	local F1 = (L1 * bt.CFrame * kl).Position
	local L2 = CFrame.new(L1.Position) * swing((F1 - L1.Position).Unit, (H + dir * dist - L1.Position).Unit) * L1.Rotation
	local at = L2 * bt.CFrame * kl
	bu.Transform = (parent * bu.CFrame):ToObjectSpace(U1)
	bl.Transform = (U1 * bl.CFrame):ToObjectSpace(L2)
	bt.Transform = (L2 * bt.CFrame):ToObjectSpace(CFrame.new(at.Position) * (rot or at.Rotation))
end
local ARM = { Left = { 'LeftUpperArm', 'LeftLowerArm', 'LeftHand' }, Right = { 'RightUpperArm', 'RightLowerArm', 'RightHand' } }
local LEG = { Left = { 'LeftUpperLeg', 'LeftLowerLeg', 'LeftFoot' }, Right = { 'RightUpperLeg', 'RightLowerLeg', 'RightFoot' } }

------------------------------------------------------------------ THE GRAB: a pure function of time, so every screen has the same one
-- from = his feet as the burst starts. All his numbers live in the frame F: his spot in the cabin, X = his right, Y = up,
-- -Z = the way he faces (into the lift).
local Grab = {}
Grab.__index = Grab
local SLOT = { { 0 }, { -1.05, 1.05 }, { 0, -1.85, 1.85 }, { -0.95, 0.95, -2.6, 2.6 } }
local HANG, SIGHT = 5.45, 5.75 -- how high their heads hang (he looks down at them), and your eyes
-- a hand from where its fingers point and where its palm looks (hand mesh: Y fingers, X out of the left palm / into the right)
local function handRot(side, fingers, palm)
	fingers = fingers.Unit
	palm = (palm - fingers * palm:Dot(fingers)).Unit
	local x = side < 0 and palm or -palm
	return CFrame.fromMatrix(Vector3.zero, x, fingers, x:Cross(fingers))
end
function M.NewGrab(rig, from, lead)
	load()
	local S = setmetatable({ rig = rig, from = from, lead = lead, L = measure(rig), start = {}, count = 1 }, Grab)
	for _, n in Order do S.start[n] = rig.bones[n].Transform end
	-- (his face is the shared rig's and nothing else: no parts of our own in it. Only his body sinks into the dark as he roars)
	S.body = {}
	for _, n in { 'Skin', 'Outfit' } do
		local p = rig.model:FindFirstChild(n)
		local sa = p and p:FindFirstChildOfClass('SurfaceAppearance')
		if sa then S.body[sa] = sa.Color end
	end
	return S
end
-- where he plants himself: in front of the middle of them, between them and the door
function Grab:Aim(points)
	local c = Vector3.zero
	for _, p in points do c += p end
	c = #points > 0 and c / #points or V(0, 23, 1)
	local floor = self.from.Position.Y
	local spot = V(math.clamp(c.X * 0.8, -4, 4), floor, math.clamp(c.Z - 3.1, -5.2, 1.6))
	local face = V(c.X - spot.X, 0, c.Z - spot.Z)
	self.F = CFrame.lookAlong(spot, (face.Magnitude > 0.5 and face.Unit or Vector3.zAxis))
	self.reachOut = math.clamp(face.Magnitude, 2.2, 5.5)
end
-- slot i of n: where that head hangs, in F
function Grab:Slot(i, n, g)
	local x = (SLOT[n] or SLOT[4])[i] or 0
	local up = smoother((g - 0.16 * (i - 1) - 0.05) / 0.75)
	local pull = smoother((g - T_HUSH + 0.35) / 0.4) -- (drawn in the last bit to his face)
	local back = 0.3 * smoother((g - T_ROAR) / 0.14) -- (thrown back in his arms by the roar: his face never enters theirs)
	return V(x, 0, -(2.8 - 0.13 * x * x - 0.2 * pull + back)), up
end
-- g = seconds from contact (negative: the burst). eyes = the point he stares at
function Grab:Pose(g, eyes, live)
	local A, L, F, B = self.rig, self.L, self.F, self.rig.bones
	local W0, T = L.W, A.tf.Stand
	local run = sat(1 + g / self.lead) -- 0..1 through the burst
	local spot = self.from.Position:Lerp(F.Position, run ^ 1.7)
	local turn = self.from.Rotation:Lerp(F.Rotation, smooth(run * 1.4))
	local feet = CFrame.new(spot) * turn
	local st = g - T_ROAR
	local grip, haul = smoother((g + 0.1) / 0.3), smoother((g - 0.1) / 0.8)
	local hush, go = smooth((g - T_HUSH + 0.1) / 0.3), smoother(st / 0.14)
	local tr = st > 0 and (0.35 + 0.65 * math.exp(-st * 3) + 0.4 * smooth((st - 0.5) / 0.5)) * go or 0
	-- the run under him, blended out as he plants
	local plant = smoother((g + 0.16) / 0.2)
	local dist = (spot - self.from.Position).Magnitude
	Rig.Cycle(A, 'R', 24, dist / 10.7 + 0.1, { gait = false })
	A.model:PivotTo(feet * A.feet:Inverse() * A.base)
	local blend = smooth(run / 0.3)
	if blend < 1 then for _, n in Order do B[n].Transform = self.start[n]:Lerp(B[n].Transform, blend) end end
	local runFoot = { Left = B.LeftFoot.TransformedWorldCFrame, Right = B.RightFoot.TransformedWorldCFrame }
	local runHip = B.LowerTorso.TransformedWorldCFrame
	-- hips: low and driving at contact, up under the weight, then bent over them
	local slam = math.exp(-math.max(g, 0) * 7) * smooth((g + 0.05) / 0.06)
	local breath = math.noise(live * 0.8, 4) * 0.8
	local hipP = W0.LowerTorso.Position + V(0, -0.55 * grip + 0.35 * haul - 0.1 * go, -(0.35 * grip + 0.25 * slam - 0.2 * haul + 0.15 * go))
	local hipT = CFrame.fromOrientation(d(-(16 * grip - 13 * haul + 4 * go)), 0, d(2.5 * math.sin(live * 2.1) * haul))
	local hip = feet * CFrame.new(hipP) * hipT * W0.LowerTorso.Rotation
	hip = runHip:Lerp(hip, plant)
	local pw = B.LowerTorso.Parent.TransformedWorldCFrame
	B.LowerTorso.Transform = (pw * B.LowerTorso.CFrame):ToObjectSpace(hip)
	-- chest: thrown forward into them, heaves back as they come up, a breath, then curls over them for the roar
	local sip = smooth((st + 0.3) / 0.2) * (1 - go)
	local lean = 20 * grip - 27 * haul * (1 - hush) - 9 * hush - 8 * sip + 10 * go + breath + noise(live, 3) * 1.6 * tr
	local cj = hip * B.UpperTorso.CFrame
	local chestR = hip.Rotation * W0.LowerTorso.Rotation:Inverse() * CFrame.fromOrientation(d(-lean), d(3 * math.sin(live * 1.7) * haul), 0) * W0.UpperTorso.Rotation
	local chestT = CFrame.new(T.UpperTorso.Position) * cj.Rotation:ToObjectSpace(chestR)
	B.UpperTorso.Transform = B.UpperTorso.Transform:Lerp(chestT, plant)
	local chest = cj * B.UpperTorso.Transform
	-- head: never leaves you. It tips over, slowly, in the silence, and comes at you on a neck a little too long
	local hj = chest * B.Head.CFrame
	local rel = feet:VectorToObjectSpace(eyes - (hj.Position + V(0, 0.55, 0)))
	local yaw, pitch = math.clamp(math.atan2(-rel.X, -rel.Z), -1.2, 1.2), math.clamp(math.atan2(rel.Y, math.sqrt(rel.X ^ 2 + rel.Z ^ 2)), -0.9, 0.5)
	local cock = 7 * grip + 22 * smoother((g - 0.75) / 0.6) * (1 - go) - 5 * go
	local want = feet.Rotation * CFrame.fromOrientation(pitch + d(6 * go), yaw, d(cock + noise(live, 9) * 3 * tr)) * L.head
	local neck = 0.16 * hush + 0.2 * go + 0.1 * smooth((st - 0.5) / 0.5)
	local toward = (eyes - hj.Position)
	toward = toward.Magnitude > 0.1 and toward.Unit or feet.LookVector
	B.Head.Transform = hj:ToObjectSpace(CFrame.new((hj * T.Head).Position + toward * neck) * want)
	-- arms: out wide and too long through the burst, round the back of all of them, shut
	local wide, shut = smoother((run - 0.1) / 0.6), smoother((g - 0.02) / 0.42)
	local n = math.max(1, self.count)
	local span = n >= 4 and 3 or n == 3 and 2.3 or n == 2 and 1.6 or 0.75
	for i, s in { 'Left', 'Right' } do
		local side = i == 1 and -1 or 1
		local out = V(side * (span + 1.7), 5.9 + 0.4 * side, -(self.reachOut + 0.3))
		local hold = V(side * (span * 0.55 - 0.1), 4.0 + 0.4 * side + 0.45 * haul, -(3.65 - 0.2 * hush + 0.3 * go + 0.12 * side))
		local arc = V(side * 0.9, 0, -0.5) * math.sin(math.pi * shut)
		local goal = feet * (out:Lerp(hold, shut) + arc + V(0, 0.05, 0) * noise(live, 20 + i) * tr)
		-- open hands: palms in, turning round their backs
		local open = handRot(side, V(side * 0.25, 0.4, -1), V(-side, -0.2, -0.5))
		local clasp = handRot(side, V(-side, 0.12, 0.1), V(0, 0.05, 1))
		local rot = feet.Rotation * open:Lerp(clasp, shut)
		local keep = {}
		for _, b in ARM[s] do keep[b] = B[b].Transform end
		limb(A, chest, ARM[s], L.len[s .. 'Arm'], goal, feet:VectorToWorldSpace(V(side, -0.45, 0.35)), rot, 1 + (0.45 + 0.12 * math.max(0, n - 2)) * wide)
		if wide < 1 then for _, b in ARM[s] do B[b].Transform = keep[b]:Lerp(B[b].Transform, wide) end end
	end
	-- feet: from the last stride into a stance that carries the weight, then nailed
	for i, s in { 'Left', 'Right' } do
		local rest = W0[s .. 'Foot']
		local back = i == 2
		local stance = F * CFrame.new(rest.Position + V(back and 0.35 or -0.3, back and 0.12 or 0, back and 0.75 or -0.75)) * CFrame.Angles(back and d(-12) or 0, 0, 0) * rest.Rotation
		local foot = runFoot[s]:Lerp(stance, plant)
		limb(A, hip, LEG[s], L.len[s .. 'Leg'], foot.Position, feet.LookVector, foot.Rotation)
	end
	-- face: nothing at all, then a smile that is not one, then all of it
	local grin = smooth((g - 0.45) / 0.7) * (1 - go)
	Rig.FaceMix(A, { stare = 0.9 * (1 - go), grin = grin, roar = go * (1 + 0.05 * noise(live, 40)) })
	Rig.Eyes(A, 0.4)
	for sa, c in self.body do sa.Color = c:Lerp(Color3.new(0, 0, 0), smooth(go)) end
	return { feet = feet, st = st, go = go, tr = tr, hush = hush, haul = haul, face = B.Head.TransformedWorldCFrame }
end
-- the body of the one in slot i of n at g: c = {root, rel (head in the root's space)} at contact
function Grab:Victim(i, n, c, g, live)
	local slot, up = self:Slot(i, n, g)
	local F = self.F
	local head = F * V(slot.X, HANG, slot.Z)
	-- hung in his arms facing him, legs trailing behind the pull, then kicking under them
	local late = math.exp(-math.max(g - 0.2 - 0.16 * i, 0) * 3)
	local pull = math.sin(math.pi * up) * 26 + 5 * late * math.sin(live * 9 + i)
	local look = F.Position + V(0, 4.4, 0)
	local flat = V(look.X - head.X, 0, look.Z - head.Z)
	local rot = CFrame.lookAlong(Vector3.zero, flat.Magnitude > 0.05 and flat.Unit or -F.LookVector) * CFrame.Angles(0, d(slot.X * -24), 0) * CFrame.Angles(d(-pull), 0, d(-slot.X * 5 + 3 * math.sin(live * 2.6 + i * 2)))
	local turned = c.root.Rotation:Lerp(rot, smooth(up * 1.3))
	local goal = head - turned * c.rel
	local p = c.root.Position:Lerp(goal, up) + V(0, 0.35 * math.sin(math.pi * up), 0)
	return CFrame.new(p) * turned, up
end
-- your own eyes in slot i: pressed close, a little back, so you see his face and who hangs beside you
function Grab:Lens(i, n, g, live, from, calm, pose)
	local slot, up = self:Slot(i, n, g)
	local F = self.F
	local face = pose.face.Position + pose.face.Rotation * self.L.head:Inverse() * V(0, 0.42, -0.25)
	local eye = F * V(slot.X * 0.75, SIGHT, slot.Z - 0.95)
	local mouth = face - V(0, 0.18, 0)
	local close = smooth((g - T_HUSH) / 0.3) * 0.25 + 0.27 * pose.go + 0.22 * smoother((pose.st - (T_BLACK - T_ROAR - 0.22)) / 0.22)
	eye = eye:Lerp(mouth, math.min(close, 0.72))
	local u = smoother((g + 0.12) / 0.55)
	local whip = smoother((g + 0.3) / 0.34) -- (your head is dragged round to him before your body goes)
	local p = from.Position:Lerp(eye, math.max(up, u * 0.9))
	local at = CFrame.lookAt(p, face:Lerp(mouth, 0.55 * pose.go))
	local cf = CFrame.new(p) * from.Rotation:Lerp(at.Rotation, whip)
	local hit = math.exp(-math.max(g, 0) * 5) * smooth((g + 0.02) / 0.05)
	local a = (0.85 * hit + pose.tr + 0.12 * pose.haul * (1 - pose.hush)) * calm
	cf *= CFrame.Angles(d(3.4) * noise(live, 21) * a, d(3.4) * noise(live, 22) * a, d(6) * noise(live * 0.8, 23) * a + d(9) * hit * calm)
	return cf, mix(mix(72, 60, pose.hush), 82, pose.go) + 10 * hit * calm
end
M.Grab = Grab

------------------------------------------------------------------ the scene on this screen
local S = nil -- everything the running scene has made or changed
local function floorNow()
	local rt = workspace:FindFirstChild('Runtime')
	local env = rt and rt:FindFirstChild('DescentEnvironment')
	if not env then return nil end
	for _, x in env:GetChildren() do if x:GetAttribute('EncounterId') == 'Level4' then return x, env:FindFirstChild('Elevator') end end
	return nil, env:FindFirstChild('Elevator')
end
local function calmK()
	local ok, on = pcall(function() return game:GetService('GuiService').ReducedMotionEnabled end)
	return (player:GetAttribute('EHReduceMotion') == true or (ok and on == true)) and 0.3 or 1
end
local function inCabin(p) return math.abs(p.X) < 9 and p.Z > -8.2 and p.Z < 9 and p.Y > 18 and p.Y < 33 end
local function rootOf(p) local c = p.Character return c and c:FindFirstChild('HumanoidRootPart'), c end

-- one slot of the table, all its layers. at = a world point (nil = in your head)
local function sound(slot, gain, at, pick)
	local made = {}
	for i, e in SOUND[slot] do
		if not pick or pick == i then
			local s = Instance.new('Sound')
			s.Name = 'LiftScene'
			s.SoundId, s.Volume, s.PlaybackSpeed, s.TimePosition = 'rbxassetid://' .. e[1], e[3] * (gain or 1), e[4], e[2]
			s:SetAttribute('Fear', true)
			s.SoundGroup = S and S.bus
			if at then
				local a = Instance.new('Attachment')
				a.WorldPosition, a.Parent = at, workspace.Terrain
				s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance, s.Parent = Enum.RollOffMode.InverseTapered, 14, 140, a
				task.delay(6, function() a:Destroy() end)
			else
				s.Parent = SoundService
				task.delay(6, function() s:Destroy() end)
			end
			s:Play()
			s.TimePosition = e[2]
			table.insert(made, s)
		end
	end
	return made
end
-- the world behind glass: an equalizer of ours on every other sound, so nobody's volume is touched
local function muffle(k)
	for _, q in S.eqs do q.LowGain, q.MidGain, q.HighGain = math.max(-80, MUFFLE.low * k), math.max(-80, MUFFLE.mid * k), math.max(-80, MUFFLE.high * k) end
end
local function muffleOne(s)
	if S and s:IsA('Sound') and s.Name ~= 'LiftScene' and not S.eqOf[s] then
		local q = Instance.new('EqualizerSoundEffect')
		q.Name, q.Priority = 'LiftSceneMuffle', 90
		q.LowGain, q.MidGain, q.HighGain = MUFFLE.low * S.muff, MUFFLE.mid * S.muff, MUFFLE.high * S.muff
		q.Parent = s
		S.eqOf[s] = q
		table.insert(S.eqs, q)
	end
end
local function hide(x)
	local function one(p)
		if (p:IsA('BasePart') or p:IsA('Decal')) and p.LocalTransparencyModifier ~= 1 then
			if S.hid[p] == nil then S.hid[p] = p.LocalTransparencyModifier end
			p.LocalTransparencyModifier = 1
		end
	end
	one(x)
	for _, p in x:GetDescendants() do one(p) end
end
local function lampsOf(floor)
	-- the hall outside the doors
	local t = {}
	for _, l in floor:GetDescendants() do
		if l:IsA('Light') and l.Parent and not l:FindFirstAncestor('MartyF4') then
			local p = l.Parent:IsA('BasePart') and l.Parent.Position or l.Parent:IsA('Attachment') and l.Parent.WorldPosition
			if p and p.Z < -9 and p.Z > -120 and math.abs(p.X) < 14 then table.insert(t, { l = l, z = -p.Z, base = l.Brightness, k = 1 }) end
		end
	end
	return t
end
local function lamp(class, at, props)
	local a = Instance.new('Attachment')
	a.Name, a.CFrame, a.Parent = 'LiftSceneLight', at, workspace.Terrain
	local l = Instance.new(class)
	for k, v in props do l[k] = v end
	l.Brightness, l.Parent = 0, a
	return l
end
local function begin(floor, cabin)
	load()
	local s = { floor = floor, cabin = cabin, t0 = os.clock(), eqs = {}, eqOf = {}, hid = {}, conns = {}, muff = 0, k = 0, beat = 0, pulse = 0, lamps = lampsOf(floor), calm = calmK(), fovOff = 0, body = player.Character }
	S = s
	s.bus = Instance.new('SoundGroup')
	s.bus.Name = 'LiftSceneBus'
	local lim = Instance.new('CompressorSoundEffect')
	lim.Threshold, lim.Ratio, lim.Attack, lim.Release, lim.Parent = -9, 20, 0.002, 0.12, s.bus
	s.bus.Parent = SoundService
	s.grade = Instance.new('ColorCorrectionEffect')
	s.grade.Name, s.grade.Parent = 'LiftSceneGrade', Lighting
	s.blur = Instance.new('BlurEffect')
	s.blur.Name, s.blur.Size, s.blur.Parent = 'LiftSceneBlur', 0, Lighting
	local pg = player:FindFirstChild('PlayerGui')
	s.gui = pg and pg:FindFirstChild('LiftScene')
	if s.gui then s.gui.DisplayOrder = -5 s.gui.Black.BackgroundTransparency = 1 s.gui.Enabled = true end -- (under every prompt)
	-- dust, standing still in the light of the doorway
	local p = Instance.new('Part')
	p.Name, p.Size, p.CFrame, p.Transparency = 'LiftSceneDust', V(14, 9, 18), CFrame.new(0, 25.5, -7), 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	local e = Instance.new('ParticleEmitter')
	e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = 30, NumberRange.new(4, 6), NumberRange.new(0.04, 0.16), Vector2.new(180, 180)
	e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	e.Size, e.Color = NumberSequence.new(0.045), ColorSequence.new(Color3.fromRGB(214, 206, 188))
	e.LightInfluence, e.LightEmission = 1, 0
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.35), NumberSequenceKeypoint.new(0.8, 0.35), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = p
	p.Parent = workspace
	s.dust = p
	-- the light he walks into, and the one that keeps the button in sight
	s.spill = lamp('SpotLight', CFrame.lookAt(V(0, 30.2, -3.2), V(0, 24.6, -15)), { Angle = 80, Range = 34, Color = Color3.fromRGB(255, 226, 184), Shadows = false })
	s.button = lamp('PointLight', CFrame.new(3.35, 25.4, 6.6), { Range = 7, Color = Color3.fromRGB(255, 196, 120), Shadows = false })
	-- his double for the grab is built now, far below, so the grab itself never waits for it
	local ok, rig = pcall(Rig.Build, CFrame.new(0, -420, 0), Poses.Poses)
	if ok and rig then
		rig.model.Name = 'MartyDeathCut_' -- (the floor's and the scares' code leave this name alone)
		rig.model.Parent = workspace
		s.rig = rig
	end
	pcall(function() for _, x in workspace:QueryDescendants('Sound') do if x.IsPlaying then muffleOne(x) end end end)
	for _, x in SoundService:GetDescendants() do muffleOne(x) end
	for _, where in { workspace, SoundService } do
		table.insert(s.conns, where.DescendantAdded:Connect(function(x) if x:IsA('Sound') then task.defer(muffleOne, x) end end))
	end
end
-- undo last frame's lens before the camera's own code reads it back
local function lensBack()
	if S and S.fovOff ~= 0 then
		local cam = workspace.CurrentCamera
		if cam and math.abs(cam.FieldOfView - S.fovSet) < 0.02 then cam.FieldOfView = S.fovSet - S.fovOff end
		S.fovOff = 0
	end
	if S and S.camSet then
		local cam = workspace.CurrentCamera
		if cam and cam.CFrame == S.camSet then cam.CFrame = S.camWas end
		S.camSet = nil
	end
end
-- the bodies, the view and the controls
local function free(s)
	for r in s.held or {} do if r.Parent then r.Anchored = false end end
	s.held = nil
	for p, v in s.hid do if p.Parent then p.LocalTransparencyModifier = v end end
	table.clear(s.hid)
	for g in s.guis or {} do if g.Parent then g.Enabled = true end end
	s.guis = nil
	if s.locked then
		s.locked = nil
		local cam = workspace.CurrentCamera
		if player:GetAttribute('EHLifeState') ~= 'Dead' then cam.CameraType = Enum.CameraType.Custom end
		local ok, IC = pcall(require, U.Parent.Config.ImmersionConfig)
		cam.FieldOfView = ok and IC.IdleFOV or s.fov0 or 70
		player:SetAttribute('EHCinematic', nil)
	end
end
local function rest()
	local s = S
	if not s then return end
	pcall(lensBack)
	S = nil
	pcall(free, s)
	for _, c in s.conns do c:Disconnect() end
	for _, q in s.eqs do q:Destroy() end
	for _, x in s.lamps do if x.l.Parent and x.set and math.abs(x.l.Brightness - x.set) < 0.001 then x.l.Brightness = x.base end end
	for l, b in s.cabinLights or {} do if l.Parent then l.Brightness = b end end
	for _, k in { 'grade', 'blur', 'dust', 'bulb' } do if s[k] then s[k]:Destroy() end end
	for _, k in { 'spill', 'button', 'swing', 'key' } do if s[k] and s[k].Parent then s[k].Parent:Destroy() end end
	if s.rig then s.rig.model:Destroy() end
	if s.gui then
		s.gui.Enabled, s.gui.DisplayOrder = false, -5
		s.gui.Black.BackgroundTransparency, s.gui.Tape.Visible, s.gui.Lids.Visible = 1, false, false
	end
	task.delay(3, function() s.bus:Destroy() end) -- (what is ringing rings out)
end

-- him on the floor in slow motion: the run is the floor's own; here his mouth comes open and his hands come up for you
local function reachOut(k, eye)
	local m = workspace:FindFirstChild('MartyF4Local')
	if not (m and S.rig and m.PrimaryPart) then S.live = nil return nil end
	if not S.live or S.live.model ~= m then
		local bones = {}
		for _, b in m:GetDescendants() do if b:IsA('Bone') then bones[b.Name] = b end end
		S.live = { model = m, bones = bones, tf = S.rig.tf, axes = S.rig.axes, fp = S.rig.fp, L = measure(S.rig) }
	end
	local A = S.live
	local B = A.bones
	if not (B.UpperTorso and B.LeftHand and B.RightHand) then return nil end
	local at = B.UpperTorso.TransformedWorldCFrame.Position
	local to = eye - at
	local flat = V(to.X, 0, to.Z)
	local near = 1 - sat((flat.Magnitude - 4) / 8)
	local w = smooth(near) * k
	if w > 0.01 and flat.Magnitude > 0.1 then
		local face = CFrame.lookAlong(Vector3.zero, flat.Unit)
		local chest = B.UpperTorso.TransformedWorldCFrame
		for i, s in { 'Left', 'Right' } do
			local side = i == 1 and -1 or 1
			local was = {}
			for _, n in ARM[s] do was[n] = B[n].Transform end
			local drift = math.sin(os.clock() * 0.7 + i * 2) * 0.12
			local goal = at + face * V(side * (0.85 - 0.15 * w), 0.45 + 0.35 * side + drift, -2.6)
			limb(A, chest, ARM[s], A.L.len[s .. 'Arm'], goal, face * V(side * 0.8, -1, 0), face * handRot(side, V(side * 0.12, 0.5, -1), V(-side * 0.5, -0.4, -1)), 1 + 0.2 * w)
			for _, n in ARM[s] do B[n].Transform = was[n]:Lerp(B[n].Transform, w * (i == 1 and 0.75 or 1)) end
		end
	end
	Rig.FaceMix(A, { stare = 0.9 * (1 - 0.5 * near), grin = 0.35 * k * (1 - near), jaw = k * (0.15 + 0.75 * near) })
	-- a foot comes down
	local l, r = B.LeftFoot.TransformedWorldCFrame.Position, B.RightFoot.TransformedWorldCFrame.Position
	local low = l.Y < r.Y and 'L' or 'R'
	if S.foot and S.foot ~= low and math.abs(l.Y - r.Y) > 0.05 then
		S.foot = low
		sound('SlowStep', 0.6 + 0.8 * near, low == 'L' and l or r)
	end
	S.foot = S.foot or low
	return m.PrimaryPart.Position
end
-- grey, never past it: the drains of the floor's own grades add to ours, and below -1 every colour turns into its opposite
local function drain(to)
	local others = 0
	for _, where in { Lighting, workspace.CurrentCamera } do
		for _, x in where:GetChildren() do
			if x:IsA('ColorCorrectionEffect') and x.Enabled and x ~= S.grade then others += x.Saturation end
		end
	end
	S.grade.Saturation = math.clamp(math.max(to, -0.94 - others), -1, 0)
end
local function edges(k)
	if S.gui then for _, e in S.gui.Edges:GetChildren() do if e:IsA('Frame') then e.BackgroundTransparency = 1 - sat(k) end end end
end
local function picture(k, near)
	-- k = how deep in it you are; pulse = this heartbeat (1 at the beat, gone before the next)
	drain(-0.82 * k)
	S.grade.Contrast = (0.14 + 0.08 * S.pulse) * k
	S.grade.Brightness = -0.015 * k * S.pulse
	S.blur.Size = 5 * k * S.pulse * S.calm
	edges(k * (0.66 + 0.16 * near + 0.18 * S.pulse))
	local cam = workspace.CurrentCamera
	local off = (-5 * k - 3.2 * k * S.pulse) * S.calm
	if cam and math.abs(off) > 0.01 then
		cam.FieldOfView += off
		S.fovOff, S.fovSet = off, cam.FieldOfView
	end
end
-- the tape and the blink. IN: torn from 0, the lids shut at .20 and open by .42. OUT: .2 of tape, no lids. The bands are dim and
-- few and move in steps; the picture as a whole goes dark once, so nothing here flashes. Reduced motion: the lids only.
local T_IN, T_OUT = 0.42, 0.2
local function shift(kind)
	S.shift = { at = os.clock(), kind = kind }
	if S.calm == 1 then sound('Tape', kind == 'in' and 1 or 0.7) end
end
local function tape()
	local x, gui = S.shift, S.gui
	if not x then return end
	local a = os.clock() - x.at
	local len = x.kind == 'in' and T_IN or T_OUT
	local over = a >= len
	local torn = not over and S.calm == 1 and (x.kind == 'in' and 1 - smooth((a - 0.12) / 0.08) or 1 - smooth(a / len)) or 0
	if gui then
		gui.Tape.Visible = torn > 0.02
		if torn > 0.02 then
			local beat = math.floor(a / 0.05)
			for i, e in gui.Tape:GetChildren() do
				if e:IsA('Frame') then
					local h = math.abs(math.sin((beat * 7.13 + i * 3.71) * 12.9898) * 43758.5453) % 1
					e.Position = UDim2.fromScale(0.5 + (h - 0.5) * 0.16, (h * 0.93 + i * 0.137 + a * 0.5) % 1)
					e.BackgroundTransparency = 1 - (1 - (e:GetAttribute('Rest') or 0.7)) * torn
				end
			end
		end
		local shut = x.kind == 'in' and not over and smooth((a - 0.07) / 0.13) * (1 - smooth((a - 0.24) / 0.18)) or 0
		gui.Lids.Visible = shut > 0
		gui.Lids.Upper.Position = UDim2.fromScale(0, mix(-1.02, -0.16, shut))
		gui.Lids.Lower.Position = UDim2.fromScale(0, mix(1.02, 0.3, shut))
		gui.Lids.Shut.BackgroundTransparency = 1 - smooth((shut - 0.93) / 0.07)
	end
	-- the frame sticks for a moment, then jumps
	local cam = workspace.CurrentCamera
	if torn > 0.02 and cam and cam.CameraType ~= Enum.CameraType.Scriptable then
		if a < 0.07 then x.stuck = x.stuck or cam.CFrame.Rotation end
		local jump = a < 0.07 and 0 or (math.floor(a / 0.06) % 2 == 0 and 1 or -1) * torn
		local base = cam.CFrame
		cam.CFrame = CFrame.new(base.Position) * (a < 0.07 and x.stuck or base.Rotation) * CFrame.Angles(0, d(0.7) * jump, d(1.1) * jump)
		S.camSet, S.camWas = cam.CFrame, base
	end
	if over then S.shift = nil end
end
local function hallLamps(z, k, dt)
	-- every lamp he has passed goes, one after another; what is ahead of him sinks a little
	for _, x in S.lamps do
		if x.l.Parent then
			if not x.set or math.abs(x.l.Brightness - x.set) > 0.001 then x.base = x.l.Brightness end -- (its own code moved it)
			local goal = x.z > z + 3 and 1 - k or 1 - 0.45 * k
			x.k += math.clamp(goal - x.k, -dt / 0.9, dt / 0.4)
			x.l.Brightness = x.base * x.k
			x.set = x.l.Brightness
		end
	end
end

local function slow(dt, now)
	local left = (S.floor:GetAttribute('LiftSceneEnd') or now + 5) - now
	if not S.inside then
		S.inside = true
		shift('in')
	end
	-- (the grey comes down behind your lids: when they open you are in it)
	local since = S.shift and S.shift.kind == 'in' and os.clock() - S.shift.at or 1
	S.k += (1 - S.k) * (1 - math.exp(-dt * (since < 0.17 and 2 or since < 0.3 and 16 or 3.2)))
	S.muff += (1 - S.muff) * (1 - math.exp(-dt * 4))
	muffle(S.muff)
	-- du-dum
	S.beat += dt / (left < LAST and BEAT_LAST or BEAT)
	if S.beat >= 1 or not S.began then
		S.beat = S.began and S.beat - 1 or 0
		S.began, S.dum = true, false
		S.pulseAt, S.amp = os.clock(), 1
		sound('Heart', 1, nil, 1)
		sound('Heart', 1, nil, 3)
	elseif S.beat > 0.24 and not S.dum then
		S.dum, S.pulseAt, S.amp = true, os.clock(), 0.65
		sound('Heart', 1, nil, 2)
		sound('Heart', 1, nil, 4)
	end
	local a = os.clock() - (S.pulseAt or 0)
	S.pulse = (S.amp or 0) * smooth(a / 0.07) * math.exp(-math.max(a - 0.07, 0) * 4.2)
	local him = reachOut(S.k, workspace.CurrentCamera.CFrame.Position)
	local near = him and 1 - sat((-him.Z - 9) / 22) or 0
	S.breathAt = S.breathAt or os.clock() + 0.9
	if false and him and os.clock() >= S.breathAt then -- (Dec 25: only the heart and his steps)
		S.breathAt = os.clock() + 3.4
		sound('SlowBreath', 0.6 + 0.8 * near, him + V(0, 6, 0))
	end
	picture(S.k, near)
	hallLamps(him and -him.Z or 60, S.k, dt)
	S.spill.Brightness = 2.4 * S.k * (0.85 + 0.15 * S.pulse)
	S.button.Brightness = S.k * (1.1 + 0.9 * S.pulse)
end
local function closed(dt, now)
	-- let go: the picture at once, the sound on his first blow
	if not S.snapAt then
		S.snapAt = os.clock()
		S.inside = nil
		shift('out')
		sound('Rush', 0.8)
	end
	local a = os.clock() - S.snapAt
	S.k = math.min(S.k, 1 - smooth(a / 0.3))
	S.pulse *= math.exp(-dt * 12)
	picture(S.k, 1)
	hallLamps(12, S.k, dt)
	S.spill.Brightness, S.button.Brightness = 2.4 * S.k, S.k
	S.dust.ParticleEmitter.Enabled = false
	local at, planned = S.cabin and S.cabin:GetAttribute('MartyBangAt'), S.cabin and S.cabin:GetAttribute('MartyBangPlan')
	local first = type(planned) == 'string' and tonumber(planned:match('^([%d%.]+)'))
	local loud = a > 1.4
	if type(at) == 'number' and first then loud = now >= at + first - 0.02 end
	if loud or a > 3 then rest() else muffle(S.muff * (1 - 0.3 * smooth(a / 0.3))) end
end

-- who he takes: every living one of the crew in the cabin, the nearest first, the same order on every screen
local function crewNow(spot)
	local t = {}
	for _, p in Players:GetPlayers() do
		local r, c = rootOf(p)
		local h = c and c:FindFirstChild('Head')
		local life = p:GetAttribute('EHLifeState')
		if r and h and life ~= 'Dead' and life ~= 'Downed' and inCabin(r.Position) then
			table.insert(t, { p = p, id = p.UserId, r = r, char = c, root = r.CFrame, rel = r.CFrame:PointToObjectSpace(h.Position), far = math.floor((r.Position - spot).Magnitude * 2) })
		end
	end
	table.sort(t, function(a, b) if a.far ~= b.far then return a.far < b.far end return a.id < b.id end)
	return t
end
-- arms and legs of the ones he holds (after their own animations, before the frame is drawn)
local JOINT = { LeftShoulder = 1, RightShoulder = -1, LeftElbow = 1, RightElbow = -1, LeftHip = 1, RightHip = -1, LeftKnee = 1, RightKnee = -1, Neck = 0 }
local function kick(v, g, live)
	if not v.joints then
		v.joints = {}
		for _, j in v.char:GetDescendants() do if (j:IsA('Motor6D') or j:IsA('AnimationConstraint')) and JOINT[j.Name] then v.joints[j.Name] = j end end
	end
	local w = smooth((v.up or 0) * 1.6)
	local fight = (1 - 0.8 * smooth((g - T_HUSH + 0.3) / 0.3)) + (g > T_ROAR and 0.7 or 0)
	for n, j in v.joints do
		local s = JOINT[n]
		local q = math.sin(live * 11 + s * 1.5 + v.id % 7)
		local r
		if n:find('Shoulder') then r = CFrame.Angles(d(78 + 10 * q * fight), 0, d(s * -12))
		elseif n:find('Elbow') then r = CFrame.Angles(d(48 + 14 * q * fight), 0, 0)
		elseif n:find('Hip') then r = CFrame.Angles(d(8 + 30 * q * fight), 0, d(s * -4))
		elseif n:find('Knee') then r = CFrame.Angles(d(-28 - 26 * math.max(0, -q) * fight), 0, 0)
		else r = CFrame.Angles(d(16), 0, 0) end
		j.Transform = j.Transform:Lerp(CFrame.new(j.Transform.Position) * r, w)
	end
end
local function lastLight(g, live)
	-- the cabin's own lights go; one bulb is left on its wire, swinging
	local s = S
	if not s.cabinLights then
		s.cabinLights = {}
		for _, l in s.cabin and s.cabin:GetDescendants() or {} do if l:IsA('Light') and l.Enabled then s.cabinLights[l] = l.Brightness end end
		local m = Instance.new('Model')
		m.Name = 'LiftSceneBulb'
		local function part(name, size, color, mat)
			local p = Instance.new('Part')
			p.Name, p.Size, p.Color, p.Material = name, size, color, mat
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Parent = m
			return p
		end
		s.wire = part('Wire', V(0.05, 2.2, 0.05), Color3.fromRGB(24, 22, 20), Enum.Material.SmoothPlastic)
		s.glass = part('Glass', V(0.3, 0.36, 0.3), Color3.fromRGB(255, 196, 128), Enum.Material.Neon)
		m.Parent = workspace
		s.bulb = m
		s.swing = lamp('PointLight', CFrame.identity, { Range = 15, Color = Color3.fromRGB(255, 190, 122), Shadows = true })
		s.key = lamp('PointLight', CFrame.identity, { Range = 6, Color = Color3.fromRGB(226, 222, 208), Shadows = false })
	end
	local out = smooth((g - T_LAMP) / 0.22)
	for l, b in s.cabinLights do if l.Parent then l.Brightness = b * (1 - out) end end
	local F = s.grab.F
	local ang = d(24) * math.sin(live * 2.7) * math.exp(-math.max(g - 0.4, 0) * 0.12) * sat((g + 0.1) / 0.3)
	local top = V(math.clamp(F.X, -5, 5), 31.1, math.clamp((F * V(0, 0, -1.6)).Z, -6, 6))
	local hang = CFrame.new(top) * CFrame.Angles(ang * 0.4, 0, ang)
	s.wire.CFrame, s.glass.CFrame = hang * CFrame.new(0, -1.1, 0), hang * CFrame.new(0, -2.3, 0)
	s.swing.Parent.WorldPosition = s.glass.Position
	s.swing.Brightness = 1.9 * smooth((g - 0.2) / 0.3)
	s.spill.Brightness, s.button.Brightness = 2.4 * s.k * (1 - out), s.k * (1 - out)
end
local function black(g)
	-- held until the screen that belongs there is ready under it, never past LIMIT
	local s = S
	local gui = s.gui
	if not s.dark then
		s.dark = os.clock()
		if gui then gui.DisplayOrder = 64 end -- (over the HUD that comes back under it)
		if gui then gui.Black.BackgroundTransparency = 0 end
		for _, x in s.roar or {} do x:Stop() end
		if s.rig then s.rig.model:Destroy() s.rig = nil end
		s.grade.Brightness, s.grade.Saturation, s.grade.Contrast, s.blur.Size = 0, 0, 0, 0
		edges(0)
	end
	if g < M.GRAB_LEN and s.floor.Parent then return end
	if not s.freed then
		s.freed = os.clock()
		free(s)
		if gui then gui.Enabled = true end
	end
	local pg = player:FindFirstChild('PlayerGui')
	local life = player:GetAttribute('EHLifeState')
	local card, offer = pg and pg:FindFirstChild('LifeNotice'), pg and pg:FindFirstChild('ReviveOffer')
	local been = os.clock() - s.freed
	local ready
	if card and card.Enabled and card.Black.BackgroundTransparency < 0.02 then ready = true
	elseif life == 'Dead' then ready = offer and offer.Enabled and (offer.Panel.Visible or offer.Spectate.Visible)
	else ready = been > (life == 'Downed' and 1.2 or 1.5) end
	if not s.lift and (ready or g > LIMIT - LIFT) then s.lift = os.clock() end
	if s.lift then
		local u = (os.clock() - s.lift) / LIFT
		if gui then gui.Black.BackgroundTransparency = smooth(u) end
		if u >= 1 then rest() end
	end
end
local function grab(dt, now)
	local s, f = S, S.floor
	local at = f:GetAttribute('LiftGrabAt') or ((f:GetAttribute('LiftSceneAt') or now) + 0.6)
	if not s.rig then rest() return end
	if not s.grab then
		s.grabAt = at
		local m = workspace:FindFirstChild('MartyF4Local')
		local pos, yaw = f:GetAttribute('MartyPos'), f:GetAttribute('MartyYaw')
		local from = CFrame.new(typeof(pos) == 'Vector3' and V(pos.X, 20, pos.Z) or V(0, 20, -11)) * CFrame.Angles(0, type(yaw) == 'number' and yaw or math.pi, 0)
		if m and m.PrimaryPart then
			local p = m:GetPivot().Position
			from = CFrame.new(p.X, 20, p.Z) * from.Rotation
			for _, b in m:GetDescendants() do if b:IsA('Bone') and s.rig.bones[b.Name] then s.rig.bones[b.Name].Transform = b.Transform end end
		end
		s.inside = nil
		shift('out')
		s.grab = M.NewGrab(s.rig, from, math.max(0.3, at - now))
		s.fov0 = workspace.CurrentCamera.FieldOfView - s.fovOff
		sound('Rush', 1.3, from.Position + V(0, 5, 0))
	end
	local G = s.grab
	local g, live = now - s.grabAt, now % 1000
	if g < 0 or not s.crew then
		s.crew = crewNow(G.from.Position)
		local pts = {}
		for i, c in s.crew do pts[i] = c.root.Position end
		G:Aim(pts)
		G.count = #s.crew
	end
	local cam = workspace.CurrentCamera
	local mine
	for i, c in s.crew do if c.p == player then mine = i end end
	-- your sight of it: taken = from your own eyes; watching (down, or dead) = from where you already look
	local eye = cam.CFrame.Position
	if mine then
		local slot = G:Slot(mine, G.count, g)
		eye = eye:Lerp(G.F * V(slot.X * 0.75, SIGHT, slot.Z - 0.95), smooth((g + 0.2) / 0.4))
	elseif s.crew[1] then eye = G.F * V(0, 6, -2.4) end
	local pose = G:Pose(g, eye, live)
	lastLight(g, live)
	-- the world: gone behind the rush, then nothing at all in the held breath
	s.muff = math.max(s.muff, smooth((g + 0.2) / 0.3))
	muffle(s.muff * (1 + 0.9 * smooth((g - T_HUSH) / 0.12)))
	s.pulse = 0
	s.k = math.max(s.k, smooth((g + 0.3) / 0.3))
	if g >= 0 then
		if not s.hit then s.hit = true sound('GrabImpact') end
		s.held = s.held or {}
		for i, c in s.crew do
			if c.r.Parent and c.p.Parent then
				-- (held by the server: its to let go. Ours is only given back if it was free, or a late copy would pin you)
				if not c.r.Anchored then s.held[c.r] = true c.r.Anchored = true end
				local cf, up = G:Victim(i, G.count, c, g, live)
				c.r.CFrame, c.up = cf, up
			end
		end
	end
	if g >= T_ROAR and not s.roar then s.roar = sound('GrabRoar') end
	tape()
	if mine then
		if g > -0.3 then
			if not s.locked then
				s.locked = true
				player:SetAttribute('EHCinematic', true)
				player:SetAttribute('EHTorchDipAt', os.clock())
				cam.CameraType = Enum.CameraType.Scriptable
				s.eye0 = cam.CFrame
				s.guis = {}
			end
			hide(s.crew[mine].char)
			for _, x in cam:GetChildren() do if x:IsA('Model') or x:IsA('BasePart') or x:IsA('Folder') then hide(x) end end
			local pg = player:FindFirstChild('PlayerGui')
			for _, x in pg and pg:GetChildren() or {} do if x:IsA('ScreenGui') and x ~= s.gui and x.Enabled then x.Enabled = false s.guis[x] = true end end
			local cf, fov = G:Lens(mine, G.count, g, live, s.eye0, s.calm, pose)
			cam.CFrame, cam.FieldOfView = cf, fov
			s.fovOff = 0
		end
		drain(-0.7 - 0.15 * pose.go)
		s.grade.Contrast = 0.16 + 0.12 * pose.go
		s.grade.Brightness = -0.02 - 0.05 * smooth((pose.st - 0.6) / 0.5)
		s.blur.Size = 7 * math.exp(-math.max(g, 0) * 6) * smooth((g + 0.05) / 0.05) * s.calm
		edges(0.8 + 0.2 * pose.hush)
	end
	s.key.Parent.WorldPosition = pose.face.Position + G.F.LookVector * 1.2 - V(0, 0.9, 0)
	s.key.Brightness = 0.5 * smooth((g - T_LAMP) / 0.3) + 1.7 * pose.go * (1 - 0.5 * smooth((pose.st - 0.5) / 0.6))
	if g >= T_BLACK then
		if mine then black(g) elseif g > M.GRAB_LEN then rest() end
	end
end

local started, done = false, nil
-- (Dec 25, Ryan: 'during the chase do a blink or old tv glitch transition or both to transition to it') the same tape and blink,
-- once, when the final chase begins (called by Utilities.MartyFloor4). It borrows the scene's frames while no scene runs.
local C = nil
local function blinkEnd()
	local c = C
	C = nil
	if c and c.gui and not S then c.gui.Enabled, c.gui.Tape.Visible, c.gui.Lids.Visible = false, false, false end
end
function M.Blink()
	local pg = player:FindFirstChild('PlayerGui')
	local gui = pg and pg:FindFirstChild('LiftScene')
	if S or C or not gui or player:GetAttribute('EHCinematic') then return end
	gui.Black.BackgroundTransparency, gui.DisplayOrder = 1, -5
	for _, e in gui.Edges:GetChildren() do if e:IsA('Frame') then e.BackgroundTransparency = 1 end end
	C = { gui = gui, calm = calmK(), shift = { at = os.clock(), kind = 'in' }, fovOff = 0 }
	gui.Enabled = true
	if C.calm == 1 then sound('Tape', 1) end
end
local function blinkStep()
	if not C then return end
	if S then blinkEnd() return end
	S = C
	local ok = pcall(tape)
	S = nil
	if not ok or not C.shift then blinkEnd() end
end
local function blinkBack()
	if C and C.camSet then
		local cam = workspace.CurrentCamera
		if cam and cam.CFrame == C.camSet then cam.CFrame = C.camWas end
		C.camSet = nil
	end
end
local function step(dt)
	dt = math.min(dt, 1 / 20)
	local floor, cabin = floorNow()
	local state = floor and floor:GetAttribute('LiftScene')
	local now = workspace:GetServerTimeNow()
	-- while he has them the floor's own copy of him is only moved out of sight, after the floor has placed it: nothing to put
	-- back, so it can never come up where the floor has just hidden him (it did, in the lift, after a respawn). For as long as
	-- the state lasts, on every screen: under the black, and for the ones who only watch
	if state == 'Grab' and (not S or S.grab) then
		local other = workspace:FindFirstChild('MartyF4Local')
		if other then other:PivotTo(CFrame.new(0, -500, 0)) end
	end
	if S and S.grabAt and now - S.grabAt > LIMIT + 0.2 then rest() return end
	if S and S.body ~= player.Character and not S.dark then
		if S.body and not (S.locked and floor) then rest() return end
		S.body = player.Character
	end
	-- once he has you the end is played out, whatever the state does; if the floor itself goes, straight to black and out
	if S and S.dark then black(now - S.grabAt) return end
	if S and S.locked then
		if S.floor.Parent and floor == S.floor then grab(dt, now) else black(now - S.grabAt) end
		return
	end
	if not state then
		if S and S.snapAt then closed(dt, now)
		elseif S then
			-- somebody stepped out, he lost you, the floor ended: let go, softly
			if S.inside then
				S.inside = nil
				shift('out')
			end
			S.k *= math.exp(-dt * 7)
			S.muff *= math.exp(-dt * 7)
			S.pulse *= math.exp(-dt * 7)
			muffle(S.muff)
			picture(S.k, 0)
			hallLamps(999, S.k, dt)
			S.spill.Brightness, S.button.Brightness = 2.4 * S.k, S.k
			tape()
			if S.k < 0.02 or not floor then rest() end
		end
		return
	end
	if not S then
		if state == 'Closed' or done == floor:GetAttribute('LiftSceneAt') then return end -- (nothing to come back from)
		local root = rootOf(player)
		if not (root and (root.Position - V(0, 23, 0)).Magnitude < 60) then return end
		begin(floor, cabin)
	end
	if state == 'Slow' then
		S.snapAt = nil
		slow(dt, now)
		tape()
	elseif state == 'Closed' then
		closed(dt, now)
		if S then tape() end
	elseif state == 'Grab' then
		done = floor:GetAttribute('LiftSceneAt')
		grab(dt, now)
	end
	if S and os.clock() - S.t0 > 40 then rest() end -- (never stuck)
end
function M.Start()
	if started or not RunService:IsClient() then return end
	started = true
	task.spawn(function()
		local t = {}
		for _, slot in SOUND do
			for _, e in slot do
				local s = Instance.new('Sound')
				s.SoundId = 'rbxassetid://' .. e[1]
				table.insert(t, s)
			end
		end
		pcall(function() game:GetService('ContentProvider'):PreloadAsync(t) end)
	end)
	RunService:BindToRenderStep('BlackwaterLiftSceneBack', Enum.RenderPriority.First.Value, function() lensBack() blinkBack() end)
	RunService:BindToRenderStep('BlackwaterLiftScene', Enum.RenderPriority.Camera.Value + 45, function(dt)
		blinkStep()
		local ok, err = pcall(step, dt)
		if not ok then
			warn('[LiftScene] restoring: ' .. tostring(err))
			pcall(rest)
			local f = floorNow()
			done = f and f:GetAttribute('LiftSceneAt') or done
		end
	end)
	RunService.PreSimulation:Connect(function()
		if S and S.grab and S.crew and S.held and not S.freed then
			local now = workspace:GetServerTimeNow()
			for _, c in S.crew do if c.char.Parent then pcall(kick, c, now - S.grabAt, now % 1000) end end
		end
	end)
end
return M
