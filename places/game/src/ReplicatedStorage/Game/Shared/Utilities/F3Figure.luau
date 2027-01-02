--!nonstrict
-- F3Figure (Dec 25, Ryan: 'custom animations of Marty, abstract scares'). One small helper for the big Floor 3 beats:
-- a copy of Marty that a beat can pose, crawl on ANY surface (wall, roof, under water, open air) and turn joint by joint.
-- Built on MartyRig + Config.MartyF3Poses; the master rig is built once and kept out of the world. Client only.
--   local f = F3Figure.New('S1')        a copy in a baked pose, not shown yet (nil if his model is missing)
--   f:Pose(name) f:Mix(a, b, u) f:Cycle('C', phase)     whole body
--   f:Turn(bone, axis, degrees, keep)   a layered turn on top ('X' his right, 'Y' up, 'Z' back); keep = bones turned back
--   f:Place(cf)                         cf = the frame at his feet: UpVector = out of the surface, LookVector = his front
--   f:Show(on) f:Destroy()
--   F3Figure.Stride                     studs his body covers in one crawl cycle (so hands never slide)
local Shared = game.ReplicatedStorage.Game.Shared
local Rig = require(Shared.Utilities.MartyRig)
local Poses = require(Shared.Config.MartyF3Poses)
local F4 = require(Shared.Config.MartyF4Poses)
local M = { Shown = 0, Frames = Poses.Frames, ARMS = Rig.ARMS or { 'LeftUpperArm', 'RightUpperArm' } }
local A = nil
function M.Master()
	if A and A.model then return A end
	local sets = {}
	for k, v in Poses.Poses do sets[k] = v end
	for i = 1, F4.RunFrames do sets['R' .. i] = F4.Poses['R' .. i] end -- (Dec 27) his sprint on two legs, Floor 4's
	for i = 1, 8 do sets['W' .. i] = F4.Poses['W' .. i] end -- (R78) and his walk
	A = Rig.Build(CFrame.new(0, -1000, 0), sets)
	if not A then return nil end
	A.model.Name = 'F3FigureMaster'
	A.model.Parent = nil
	M.Stride = Poses.Stride / (Poses.Duty or 1) * (A.scale or 3.57)
	M.RunStride = 2 * F4.RunStride * (A.scale or 3.57) -- studs in one cycle of the run (two steps)
	return A
end
-- where this copy of the floor stands compared with its authored place (dock at 0,-280,-8)
function M.Offset(floor) local d = floor:FindFirstChild('ElevatorDock', true) return d and d.Position - Vector3.new(0, -280, -8) or Vector3.zero end
-- 0..1 with a soft start and end; a quick grab; a slow settle
function M.Smooth(u) u = math.clamp(u, 0, 1) return u * u * (3 - 2 * u) end
function M.Smoother(u) u = math.clamp(u, 0, 1) return u * u * u * (u * (u * 6 - 15) + 10) end
local okG, GFX = pcall(require, Shared.Utilities.MartyGlitchFx)
local C = {}
C.__index = C
function M.New(pose)
	local a = M.Master()
	if not a then return nil end
	local m = a.model:Clone()
	m.Name = 'MartyF3Figure'
	local bones = {}
	for _, d in m:GetDescendants() do
		if d:IsA('Bone') then bones[d.Name] = d
		elseif d:IsA('BasePart') then d.Anchored = true d.CanCollide = false d.CanQuery = false d.CanTouch = false end
	end
	if okG then pcall(GFX.Bleed, bones) end -- (R84) the dark comes off him in every one of his scenes
	local f = setmetatable({ model = m, bones = bones, a = a }, C)
	f:Pose(pose or 'S1')
	return f
end
-- the same reaching and looking for a body that somebody else poses (the hunting Marty of MartyF3Client)
function M.Wrap(bones, model) return setmetatable({ bones = bones, model = model, a = {} }, C) end
function C:Pose(name)
	self.lift = nil
	for n, t in self.a.tf[name] or {} do local b = self.bones[n] if b then b.Transform = t end end
	return self
end
function C:Mix(from, to, u)
	local P, Q = self.a.tf[from], self.a.tf[to]
	if not (P and Q) then return self end
	self.lift = nil
	for n, t in P do local b = self.bones[n] if b and Q[n] then b.Transform = t:Lerp(Q[n], u) end end
	return self
end
-- the pose it has now, part of the way toward a baked one
function C:Blend(name, u)
	for n, t in self.a.tf[name] or {} do local b = self.bones[n] if b then b.Transform = b.Transform:Lerp(t, u) end end
	return self
end
-- turn it to cf's rotation and put his HEAD at a point
function C:PlaceHead(point, rot)
	self:Place(rot.Rotation + point)
	return self:Place(self.at + (point - self:Head().Position))
end
function C:Cycle(prefix, phase)
	return self:Crawl(prefix, phase)
end
-- one moment of the sprint: a smooth curve through the four keys round it, so no limb jolts from key to key
local function curve(tf, set, n, phase, put)
	local x = (phase % 1) * n
	local i = math.floor(x)
	local u = x - i
	local a0, a1, a2, a3 = tf[set .. ((i - 1) % n + 1)], tf[set .. (i % n + 1)], tf[set .. ((i + 1) % n + 1)], tf[set .. ((i + 2) % n + 1)]
	for name, p1 in a1 do
		local p0, p2, p3 = a0[name], a2[name], a3[name]
		local c1 = p1 * CFrame.identity:Lerp(p0:Inverse() * p2, 1 / 6)
		local c2 = p2 * CFrame.identity:Lerp(p3:Inverse() * p1, 1 / 6)
		local q1, q2, q3 = p1:Lerp(c1, u), c1:Lerp(c2, u), c2:Lerp(p2, u)
		put(name, q1:Lerp(q2, u):Lerp(q2:Lerp(q3, u), u))
	end
end
-- (R83, Ryan: 'fix un-smooth movement') on all fours he went from key to key in straight lines, so every limb had a corner in its path at each key
function C:Crawl(set, phase)
	self.lift = nil
	curve(self.a.tf, set, M.Frames, phase, function(n, t) local b = self.bones[n] if b then b.Transform = t end end)
	return self
end
function M.RunPose(tf, phase, put) curve(tf, 'R', F4.RunFrames, phase, put) end
-- (R80, Ryan: 'his movement is very rigid ... it needs to match Floor 4's smoothness') THE BODY ROUND THE LEGS. The keys were made to have all of
-- this on top of them, and only Floor 4 ever put it there: shoulders and elbows that work with the stride, hips and chest turning against each
-- other, a body that dips on each landing and floats between, a head that stays steady over it. phase 0 = his left foot lands, .5 = his right
local SHOULDER = { Left = Vector3.new(.954, -.204, .217).Unit, Right = Vector3.new(-.954, -.204, .217).Unit }
local ELBOW = { Left = Vector3.new(.986, -.098, .136).Unit, Right = Vector3.new(.986, .098, -.136).Unit }
local OPEN = {
	Left = { OUT = 9.5, TURN = 7, LEG = 1.2, out = Vector3.new(-.2014, -.0615, .9776).Unit, along = Vector3.new(0, -1, 0), leg = Vector3.new(-.0945, .0812, .9922).Unit },
	Right = { OUT = 10, TURN = 11, LEG = 1.2, out = Vector3.new(-.2014, .0615, -.9776).Unit, along = Vector3.new(0, 1, 0), leg = Vector3.new(-.0945, -.0812, -.9922).Unit },
}
local rad = math.rad
local axis = CFrame.fromAxisAngle
-- walk, jog, run: how much of each he is (they add up to 1). Returns how far the body is off the ground's level (studs)
local function body(want, phase, walk, jog, run)
	local ph = 2 * math.pi * (phase % 1)
	local go = jog + run
	-- the arms: the elbow comes a beat after the shoulder, the hand after the elbow
	for s, o in { Left = .5625, Right = .0625 } do
		local sw = math.cos(ph - 2 * math.pi * o)
		local late = math.cos(ph - 2 * math.pi * (o + .07 * walk))
		local sg = s == 'Left' and 1 or -1
		local u, l, h = s .. 'UpperArm', s .. 'LowerArm', s .. 'Hand'
		if want[u] then want[u] = want[u] * axis(SHOULDER[s], sg * rad(15 * walk + 16 * jog + 20 * run) * sw) end
		if want[l] then want[l] = want[l] * axis(ELBOW[s], rad((7 * late + 6) * walk + 12 * sw * jog + 16 * sw * run)) end
		if want[h] and walk > 0 then want[h] = want[h] * CFrame.Angles(rad(6) * walk * math.cos(ph - 2 * math.pi * (o + .14)), 0, 0) end
		local q = OPEN[s]
		if want[u] then want[u] = axis(q.out, rad(q.OUT) * go) * want[u] * axis(q.along, rad(q.TURN) * go) end
		local g = s .. 'UpperLeg'
		if want[g] then want[g] = axis(q.leg, rad(q.LEG) * go) * want[g] end
	end
	local swL, swR = math.cos(ph - 2 * math.pi * .5625), math.cos(ph - 2 * math.pi * .0625)
	local pelvis = rad(3.5 * walk + 5 * jog + 6 * run) * swL
	local drop = rad(1.5 * walk + 1.8 * go) * math.sin(ph)
	if want.LowerTorso then want.LowerTorso = want.LowerTorso * CFrame.Angles(0, pelvis, drop) end
	local twist = rad(5 * walk + 6 * jog + 7 * run) * swR - pelvis
	local nod = rad(1.1) * walk * math.cos(2 * ph)
	local lean = rad(1.5 * walk + 3 * jog + 5 * run) + nod
	if want.UpperTorso then want.UpperTorso = want.UpperTorso * CFrame.Angles(-lean, twist, -drop * .6) end
	if want.Head then want.Head = want.Head * CFrame.Angles(lean + rad(2) * run - nod * .4, -(twist + pelvis) * .9, -drop * .4) end
	if go <= 0 then return 0 end
	-- each step: a short landing under the body, a longer float after it
	local st = (phase * 2) % 1
	local y = st < .36 and -math.sin(math.pi * st / .36) or 4 * ((st - .36) / .64) * (1 - (st - .36) / .64) * .62
	return (.09 * jog + .12 * run) * (y + .12)
end
function C:Run(phase)
	local want = {}
	M.RunPose(self.a.tf, phase, function(n, t) want[n] = t end)
	self.lift = body(want, phase, 0, 0, 1)
	for n, t in want do local b = self.bones[n] if b then b.Transform = t end end
	return self
end
-- (R78, Ryan: 'when he's jogging or walking he should have a different animation than when he runs') THREE GAITS, by how fast he goes
-- (studs a second): under 8 he walks (Floor 4's walk), up to 14 he jogs (upright, short steps, arms low), over that he runs.
-- GaitStride = the studs one cycle covers, so his feet stay where they land; GaitPose puts the pose
M.WalkStride = 5.165
-- (R80) between the walk's keys the foot on the floor went now fast, now slow, while he moved evenly: it skated. This is how far off the beat the
-- keys are, measured along half a cycle; reading them that much earlier or later keeps the foot where it was put down
local BEAT = { 0, .0055, -.0085, -.0235, -.0305, -.0125, .006, .011, .0115, .0095, .0045, -.002 }
local function onBeat(phase)
	local x = (phase * 2) % 1 * 12
	local i = math.floor(x)
	local u = x - i
	local function b(k) return BEAT[(i + k) % 12 + 1] end
	local a, p, q, z = b(-1), b(0), b(1), b(2)
	return phase + p + .5 * u * (q - a + u * (2 * a - 5 * p + 4 * q - z + u * (3 * (p - q) + z - a)))
end
local function lerpIn(u, a, b) return M.Smooth((u - a) / (b - a)) end
function M.GaitStride(v)
	local run = 2 * F4.RunStride * 3.57
	return M.WalkStride + (run * .74 - M.WalkStride) * lerpIn(v, 7.4, 8.6) + run * .26 * lerpIn(v, 13, 15)
end
function M.GaitPose(tf, phase, v, put)
	local jog, run = lerpIn(v, 7.4, 8.6), lerpIn(v, 13, 15)
	local want = {}
	-- (R80) the walk goes through its eight keys on the same smooth curve as the run (it went from key to key in straight lines: that was the
	-- 'two frames'), and it is half a cycle on, so the same foot lands at the same moment in all three
	if jog < 1 then curve(tf, 'W', 8, onBeat(phase) + .5, function(n, t) want[n] = t end) end
	if jog > 0 then
		local rest = tf.S1
		M.RunPose(tf, phase, function(n, t)
			-- a jog is the run with some of the reach taken out of it
			if run < 1 and rest[n] then
				local k = (n:find('Leg') or n:find('Foot')) and .26 or n:find('Arm') and .3 or n:find('Hand') and .3 or n:find('Torso') and .32 or .3
				t = t:Lerp(rest[n], k * (1 - run))
			end
			want[n] = jog < 1 and want[n] and want[n]:Lerp(t, jog) or t
		end)
	end
	local lift = body(want, phase, 1 - jog, jog - run * jog, run * jog)
	for n, t in want do put(n, t) end
	return lift
end
function C:Gait(phase, v)
	self.lift = M.GaitPose(self.a.tf, phase, v, function(n, t) local b = self.bones[n] if b then b.Transform = t end end)
	return self
end
function C:Turn(bone, axis, deg, keep)
	local b = self.bones[bone]
	if not b or deg == 0 then return self end
	local d = Rig.Rot(self.a, bone, axis, math.rad(deg))
	b.Transform = b.Transform * d
	if keep then
		local inv = d:Inverse()
		for _, n in keep do local c = self.bones[n] if c then c.Transform = c.CFrame:Inverse() * inv * c.CFrame * c.Transform end end
	end
	return self
end
-- (R80: lift = how far the step he is in has him off the ground's level; the pose after it starts from the ground again)
function C:Place(cf) self.at = cf self.model:PivotTo(cf * CFrame.new(0, self.lift or 0, 0) * self.a.feet:Inverse() * self.a.base) return self end
-- (R76, Ryan: 'I shouldn't see flash frames') a rig that has just arrived is drawn once in its rest pose, arms out, before its bones move: that
-- was the flash. So he arrives unseen, and is let through two frames later, when the pose is on him. Used for every copy of him
function M.Reveal(model)
	local parts = {}
	for _, d in model:GetDescendants() do if d:IsA('BasePart') or d:IsA('Decal') then d.LocalTransparencyModifier = 1 table.insert(parts, d) end end
	task.spawn(function()
		for _ = 1, 3 do game:GetService('RunService').RenderStepped:Wait() end
		for _, d in parts do if d.Parent then d.LocalTransparencyModifier = 0 end end
	end)
end
function C:Show(on)
	local want = on ~= false
	if want ~= (self.shown == true) then
		self.shown = want M.Shown += want and 1 or -1
		self.model.Parent = want and workspace or nil
		if want then M.Reveal(self.model) end
	end
	return self
end
-- the bones as they are now; and, after a new pose, a way from there to here (k 0..1): no limb ever jumps between two poses
function C:Keep() local t = {} for n, b in self.bones do t[n] = b.Transform end return t end
function C:From(kept, k) if k < 1 then for n, t in kept do local b = self.bones[n] if b then b.Transform = t:Lerp(b.Transform, k) end end end return self end
-- (R85, Ryan: 'improve the animations') NOBODY IS THAT STILL. A held pose is a doll. So while he looks at you his head is never quite at rest: he
-- breathes, and every few seconds something in his neck lets go, a few degrees, in two frames, and is put back slowly. Off: f.noLive = true
local function live(f)
	local b = f.bones.Head
	if not b or f.noLive then return end
	local t = os.clock()
	local l = f.live
	if not l then l = { seed = math.random() * 50, at = t + 1 + math.random() * 1.5, roll = 0, yaw = 0 } f.live = l end
	if t > l.at then
		l.at = t + 1.4 + math.random() * 3.2 l.t = t
		l.roll = (5 + math.random() * 5) * (math.random() < .5 and -1 or 1) l.yaw = (math.random() - .5) * 7
	end
	local a = t - (l.t or -9)
	local k = a < .07 and M.Smooth(a / .07) or a < .2 and 1 or 1 - M.Smooth((a - .2) / .5)
	b.Transform = b.Transform * CFrame.Angles(math.rad(.9 * math.sin(t * 1.6 + l.seed)), math.rad(l.yaw * k + 1.1 * math.noise(t * .7, l.seed)), math.rad(l.roll * k))
end
-- his face, part of the way (k 0..1) toward these weights of Config.MartyFacePoses: {roar=1,stare=.5}. Call it after Place
function C:Face(weights, k)
	if not self.a.fp then return self end
	local w = {}
	for n, v in weights do w[n] = v * (k or 1) end
	pcall(Rig.FaceMix, { fp = self.a.fp, bones = self.bones }, w)
	live(self)
	return self
end
-- where his head is right now (worked out along the bones: the engine's own answer is a frame late)
function C:Head()
	local b = self.bones.Head
	if not b then return self.model:GetPivot() end
	local cf = CFrame.identity
	while b and b:IsA('Bone') do cf = b.CFrame * b.Transform * cf b = b.Parent end
	return b.CFrame * cf
end
-- any bone in the world, worked out the same way (no frame of delay)
function C:World(name)
	local b = self.bones[name]
	if not b then return self.model:GetPivot() end
	local cf = CFrame.identity
	while b and b:IsA('Bone') do cf = b.CFrame * b.Transform * cf b = b.Parent end
	return b.CFrame * cf
end
-- REACH (Dec 27): shoulder, elbow and wrist worked out so his hand really is on `at` (a rim, a rung, a door), and it stays there while
-- the body moves. pole = the way the elbow points, fingers = the way the hand points, palm = the way the palm faces, k = 0..1 how much of it. Call it after Place
local function swing(b, tip, toward, parentCF, k)
	local cur = parentCF * b.CFrame * b.Transform
	local from, to = tip - cur.Position, toward - cur.Position
	if from.Magnitude < 1e-3 or to.Magnitude < 1e-3 then return end
	from, to = from.Unit, to.Unit
	local axis = from:Cross(to)
	local ang = math.atan2(axis.Magnitude, from:Dot(to)) * (k or 1)
	if axis.Magnitude < 1e-5 or math.abs(ang) < 1e-4 then return end
	local want = CFrame.fromAxisAngle(axis.Unit, ang) * cur.Rotation + cur.Position
	b.Transform = (parentCF * b.CFrame):Inverse() * want
end
-- roll (R91): the forearm turns with the hand, as a real one does, so the wrist (and the watch on it) is never wrung out
function C:Arm(side, at, pole, fingers, k, palm, roll)
	local u, l, h = self.bones[side .. 'UpperArm'], self.bones[side .. 'LowerArm'], self.bones[side .. 'Hand']
	if not (u and l and h) then return self end
	k = k or 1
	local chest = self:World(u.Parent.Name)
	local S, E, W = (chest * u.CFrame * u.Transform).Position, self:World(side .. 'LowerArm').Position, self:World(side .. 'Hand').Position
	local a, b = (E - S).Magnitude, (W - E).Magnitude
	local d = at - S
	local len = math.clamp(d.Magnitude, math.abs(a - b) + .05, (a + b) * .995)
	local dir = d.Magnitude > 1e-3 and d.Unit or Vector3.new(0, -1, 0)
	local bend = pole - dir * pole:Dot(dir)
	bend = bend.Magnitude > 1e-3 and bend.Unit or Vector3.new(0, 0, 1)
	local c = math.clamp((a * a + len * len - b * b) / (2 * a * len), -1, 1)
	local elbow = S + dir * (a * c) + bend * (a * math.sqrt(1 - c * c))
	swing(u, E, elbow, chest, k)
	local ucf = self:World(side .. 'UpperArm')
	swing(l, self:World(side .. 'Hand').Position, S + dir * len, ucf, k)
	if fingers then
		local lcf = self:World(side .. 'LowerArm')
		local hcf = self:World(side .. 'Hand')
		swing(h, hcf.Position + hcf.UpVector, hcf.Position + fingers, lcf, k)
		if palm then
			-- turn the hand about its own fingers until the palm faces `palm`
			hcf = self:World(side .. 'Hand')
			local ax = hcf.UpVector
			local now = hcf.RightVector * (side == 'Left' and 1 or -1)
			now -= ax * now:Dot(ax)
			local want = palm - ax * palm:Dot(ax)
			if now.Magnitude > .05 and want.Magnitude > .05 then
				now, want = now.Unit, want.Unit
				local ang = math.atan2(now:Cross(want):Dot(ax), now:Dot(want)) * k
				if roll then
					local up, low = self:World(side .. 'UpperArm'), self:World(side .. 'LowerArm')
					local along = hcf.Position - low.Position
					l.Transform = (up * l.CFrame):Inverse() * (CFrame.fromAxisAngle(along.Unit, ang * roll) * low.Rotation + low.Position)
					return self:Arm(side, at, pole, fingers, k, palm)
				end
				h.Transform = (lcf * h.CFrame):Inverse() * (CFrame.fromAxisAngle(ax, ang) * hcf.Rotation + hcf.Position)
			end
		end
	end
	return self
end
-- (R87) the same for a leg: hip, knee and ankle worked out so the ankle is on `at`. pole = the way the knee points, sole = the way the foot stands (its whole
-- rotation in the world; nil = as it is). Call it after Place and after the body has been turned
function C:Leg(side, at, pole, sole, k)
	local u, l, h = self.bones[side .. 'UpperLeg'], self.bones[side .. 'LowerLeg'], self.bones[side .. 'Foot']
	if not (u and l and h) then return self end
	k = k or 1
	local hips = self:World(u.Parent.Name)
	local S, E, W = (hips * u.CFrame * u.Transform).Position, self:World(side .. 'LowerLeg').Position, self:World(side .. 'Foot').Position
	local a, b = (E - S).Magnitude, (W - E).Magnitude
	local d = at - S
	local len = math.clamp(d.Magnitude, math.abs(a - b) + .05, (a + b) * .998)
	local dir = d.Magnitude > 1e-3 and d.Unit or Vector3.new(0, -1, 0)
	local bend = pole - dir * pole:Dot(dir)
	bend = bend.Magnitude > 1e-3 and bend.Unit or Vector3.new(0, 0, 1)
	local c = math.clamp((a * a + len * len - b * b) / (2 * a * len), -1, 1)
	swing(u, E, S + dir * (a * c) + bend * (a * math.sqrt(1 - c * c)), hips, k)
	swing(l, self:World(side .. 'Foot').Position, S + dir * len, self:World(side .. 'UpperLeg'), k)
	if sole then
		local shin = self:World(side .. 'LowerLeg')
		local cur = self:World(side .. 'Foot')
		h.Transform = (shin * h.CFrame):Inverse() * (cur.Rotation:Lerp(sole, k) + cur.Position)
	end
	return self
end
-- his face toward a point, at most `max` degrees from where the pose has it, k = 0..1. roll = degrees about his own nose, after it
function C:Look(at, k, max, roll)
	local b = self.bones.Head
	if not b then return self end
	local chest = self:World(b.Parent.Name)
	local cur = chest * b.CFrame * b.Transform
	local d = at - cur.Position
	if d.Magnitude < .05 then return self end
	local from, to = cur.LookVector, d.Unit
	local axis = from:Cross(to)
	local ang = math.min(math.atan2(axis.Magnitude, from:Dot(to)), math.rad(max or 70)) * (k or 1)
	local rot = axis.Magnitude > 1e-4 and CFrame.fromAxisAngle(axis.Unit, ang) or CFrame.identity
	rot = rot * cur.Rotation * CFrame.Angles(0, 0, math.rad(roll or 0))
	b.Transform = (chest * b.CFrame):Inverse() * (rot + cur.Position)
	return self
end
function C:Destroy() self:Show(false) self.model:Destroy() end
return M
