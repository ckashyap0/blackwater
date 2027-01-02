--!nonstrict
-- HOW MARTY MOVES ON ALL FOURS (R105, Ryan: 'make sure the animations are crisp, spider Marty looks so weird').
-- It was twelve baked poses played six times a second: tiny steps, elbows folded in under his chest, hands that never touched the
-- wall he was on. Now every hand and foot is a real contact: it is put down on a point of the surface and STAYS on it, to the millimetre, while his
-- body goes past; then it is lifted, swings through and comes down where he is about to be. Elbows and knees stand up and out.
-- Shoulder, elbow, hip and knee are worked out from those points, so nothing slides, on a floor, a wall, a roof or round a pillar.
-- Every joint has one answer only (a hinge that always opens the same way), so no arm ever flips over between two frames. The stride grows with his speed: about two long strides a second at a full run.
--   local g = Gait.New(fig)           fig = an F3Figure
--   g:Step(dt, o) -> contacts         o = {pos, up, look, vel} (vel = studs a second, a vector); o.air = nil | 0..1 through a leap;
--                                     o.grip = {Left = point, Right = point, n = way out} his hands hold there (a rim), his legs hang;
--                                     o.round = {c = a point on its axis, axis = unit vector, r = radius} when he is on a pillar; o.low = 0..1 crouched
--   g:Reset()                         he is somewhere else now: put the hands and feet down fresh
-- contacts = the points where a hand or a foot came down in this frame {pos, hand = bool, right = bool}: one sound each.
local M = {}
M.__index = M
local V = Vector3.new
local LIMBS = {
	-- x, z = where it rests (his right, behind him), off = when in the stride it comes down. Diagonal pairs, the foot a moment after the hand
	{ side = "Left", hand = true, x = -1.62, z = -2.2, off = 0, s = -1 },
	{ side = "Right", hand = false, x = 1.75, z = 1.35, off = 0.07, s = 1 },
	{ side = "Right", hand = true, x = 1.62, z = -2.2, off = 0.5, s = 1 },
	{ side = "Left", hand = false, x = -1.75, z = 1.35, off = 0.57, s = -1 },
}
-- (R109, Ryan: "make his animations 10x better") FLAT OUT HE GALLOPS: both hands, then both feet driven up under him, his back opening and shutting. Under 13 studs a second
-- it is the crawl in diagonal pairs as before; in between he changes over. When each limb comes down in the gallop (same order as LIMBS)
local GALLOP = { 0, 0.62, 0.14, 0.5 }
local TAU = math.pi * 2
local WRIST, ANKLE = 0.24, 0.3 -- how high the wrist and the ankle stand over the point they are on
local function smooth(u)
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
local function mix(a, b, u)
	return a + (b - a) * u
end
local function frame(at, up, look)
	look = (look - up * look:Dot(up)).Unit
	return CFrame.fromMatrix(at, look:Cross(up), up, -look)
end
-- how far his body goes over one planted hand, and the share of the stride it is down
function M.Shape(v)
	return mix(1.4, 2.5, smooth(v / 15)), mix(0.64, 0.34, math.clamp(v / 32, 0, 1))
end
function M.Stride(v)
	local sweep, duty = M.Shape(v)
	return sweep / duty
end
-- a bone's own axes: along it, and the pin its elbow or knee turns on (the same pin for both bones of a limb)
local function hinge(along, pin)
	local y = along.Unit
	local x = (pin - y * pin:Dot(y)).Unit
	return CFrame.fromMatrix(Vector3.zero, x, y)
end
local PARTS = { [true] = { "UpperArm", "LowerArm", "Hand" }, [false] = { "UpperLeg", "LowerLeg", "Foot" } }
function M.New(fig)
	local self = setmetatable({ fig = fig, phase = 0, limbs = {}, v = 0, set = {} }, M)
	-- measured once from his standing pose: how long each bone is, and how it sits on the limb's own axes
	fig:Pose("S1"):Place(CFrame.identity)
	self.flat = { Left = fig:World("LeftFoot").Rotation, Right = fig:World("RightFoot").Rotation }
	for i, L in LIMBS do
		local n = PARTS[L.hand]
		local a, b, c = fig:World(L.side .. n[1]), fig:World(L.side .. n[2]), fig:World(L.side .. n[3])
		local pin = (c.Position - a.Position):Cross(V(0, 0, L.hand and 1 or -1)).Unit
		self.set[i] = {
			up = fig.bones[L.side .. n[1]],
			low = fig.bones[L.side .. n[2]],
			tip = fig.bones[L.side .. n[3]],
			a = (b.Position - a.Position).Magnitude,
			b = (c.Position - b.Position).Magnitude,
			ra = hinge(b.Position - a.Position, pin):Inverse() * a.Rotation,
			arm = L.hand,
			tl = CFrame.new(fig.bones[L.side .. n[2]].Transform.Position),
			tt = CFrame.new(fig.bones[L.side .. n[3]].Transform.Position),
			rb = hinge(c.Position - b.Position, pin):Inverse() * b.Rotation,
		}
	end
	return self
end
-- shoulder to wrist (or hip to ankle) so that the end is on `at`, its end turned to `rot`
function M:Reach(i, at, pole, rot)
	local fig, q = self.fig, self.set[i]
	local parent = fig:World(q.up.Parent.Name)
	local S = (parent * q.up.CFrame * q.up.Transform).Position
	local d = at - S
	local len = math.clamp(d.Magnitude, math.abs(q.a - q.b) + 0.05, (q.a + q.b) * 0.997)
	local dir = d.Unit
	local bend = pole - dir * pole:Dot(dir)
	bend = bend.Magnitude > 1e-3 and bend.Unit or V(0, 1, 0)
	local c = math.clamp((q.a * q.a + len * len - q.b * q.b) / (2 * q.a * len), -1, 1)
	local E, W = S + dir * (q.a * c) + bend * (q.a * math.sqrt(1 - c * c)), S + dir * len
	local pin = dir:Cross(bend)
	local ucf = hinge(E - S, pin) * q.ra + S
	q.up.Transform = (parent * q.up.CFrame):Inverse() * ucf
	local lcf = hinge(W - E, pin) * q.rb + (ucf * q.low.CFrame * q.tl).Position
	if q.arm then
		-- the forearm takes half of the hand's turn, so the wrist is not wrung out
		local axis, ang = (lcf:Inverse() * rot).Rotation:ToAxisAngle()
		local a = 2 * math.atan2(axis.Y * math.sin(ang / 2), math.cos(ang / 2))
		local was = q.twist or 0
		a = was + (a - was + math.pi) % (2 * math.pi) - math.pi -- (never the long way round)
		q.twist = a
		lcf = lcf * CFrame.Angles(0, math.clamp(a, -2.4, 2.4) * 0.55, 0)
	end
	q.low.Transform = (ucf * q.low.CFrame):Inverse() * lcf
	q.tip.Transform = (lcf * q.tip.CFrame):Inverse() * (rot.Rotation + (lcf * q.tip.CFrame * q.tt).Position)
end
function M:Reset()
	table.clear(self.limbs)
	self.v, self.airK = 0, 0
	self.sy, self.syv, self.was, self.v0, self.lean, self.dig, self.gal = 0, 0, nil, nil, 0, 0, 0
	for _, q in self.set do
		q.twist = nil
	end
end
-- a point given in his own frame, put on the surface he is on. Returns the point and the way out of the surface there
local function onto(cf, x, z, round)
	local p = cf * V(x, 0, z)
	if round then
		-- sideways becomes the way round the pillar
		local rel = p - round.c
		local along = round.axis * rel:Dot(round.axis)
		local mid = cf.Position - round.c
		mid -= round.axis * mid:Dot(round.axis)
		local side = rel - along - mid
		local n0 = mid.Unit
		local t = round.axis:Cross(n0)
		local a = side:Dot(t) / round.r
		local n = n0 * math.cos(a) + t * math.sin(a)
		return round.c + along + n * round.r, n
	end
	return p, cf.UpVector
end
-- (R106, Ryan: 'the back of his thigh is so deformed') his hips. Lying flat, with his knees up by his back, each thigh was turned right round in its
-- socket (171 degrees) and the cloth and the flesh over it folded up into nothing. A man who crawls like this curls his hips under him, and his thighs come
-- forward past his ribs: now they turn 60 to 100 degrees, and everything keeps its shape. k = how far he is curled up; turn = what his back does on top
local CURL, STOOP = math.rad(58), math.rad(20)
local function curl(fig, cf, k, turn)
	local b = fig.bones
	local low, chest, head = b.LowerTorso, b.UpperTorso, b.Head
	local lw, uw, hw = fig:World("LowerTorso"), fig:World("UpperTorso"), fig:World("Head")
	local right = cf.RightVector
	local parent = fig:World(low.Parent.Name)
	low.Transform = (parent * low.CFrame):Inverse() * (CFrame.fromAxisAngle(right, CURL * k) * lw.Rotation + lw.Position + (cf.LookVector * 0.2 - cf.UpVector * 0.12) * k)
	parent = fig:World("LowerTorso")
	local at = (parent * chest.CFrame * chest.Transform).Position
	chest.Transform = (parent * chest.CFrame):Inverse() * (turn * CFrame.fromAxisAngle(right, -STOOP * k) * uw.Rotation + at)
	parent = fig:World("UpperTorso")
	at = (parent * head.CFrame * head.Transform).Position
	head.Transform = (parent * head.CFrame):Inverse() * (turn * hw.Rotation + at)
end
-- UNDER WATER (R106): a swimmer's crawl. One arm pulls from far in front down past his hip while the other comes forward again close to his chest; his body
-- rolls over the pulling arm; his legs trail and beat three times to a stroke. o = {pos = the middle of his chest, up = the way his back faces, look, speed}
function M:Swim(dt, o)
	local fig = self.fig
	local cf = frame(o.pos, o.up, o.look)
	self.sw = (self.sw or 0) + dt * (0.42 + 0.045 * math.min(o.speed, 22))
	local w = self.sw * math.pi * 2
	local up, fwd = cf.UpVector, cf.LookVector
	local body = cf * CFrame.Angles(0, 0.06 * math.sin(w), 0.3 * math.sin(w)) * CFrame.new(0, -1.65, 0.6)
	fig:Pose("C1")
	fig:Place(body)
	curl(fig, body, 0, CFrame.fromAxisAngle(up, 0.12 * math.sin(w)) * CFrame.fromAxisAngle(cf.RightVector, 0.1))
	up, fwd = body.UpVector, body.LookVector
	for i, L in LIMBS do
		local q = self.set[i]
		local out = body.RightVector * L.s
		if L.hand then
			local S = body * V(0.84 * L.s, 1.62, -1.8)
			local p = (self.sw + (L.s > 0 and 0.5 or 0)) % 1
			local at, fingers, palm
			if p < 0.6 then -- the pull
				local u = p / 0.6
				local a = math.rad(mix(6, 162, u * u * (3 - 2 * u)))
				local ray = fwd * math.cos(a) - up * math.sin(a)
				at = S + ray * mix(1.98, 1.4, math.sin(math.pi * u)) + out * (0.1 + 0.3 * math.sin(math.pi * u))
				fingers, palm = (ray + out * -0.1).Unit, -fwd * math.sin(a) - up * math.cos(a)
			else -- and forward again, close in
				local e = smooth((p - 0.6) / 0.4)
				at = S + fwd * mix(-1.88, 1.97, e) - up * mix(0.61, 0.2, e) * (1 - 0.35 * math.sin(math.pi * e)) + out * (0.1 + 0.42 * math.sin(math.pi * e))
				fingers, palm = (fwd * mix(-0.4, 1, smooth(e * 1.6)) - up * (1 - e) * 0.9).Unit, -up
			end
			palm = (palm - fingers * palm:Dot(fingers)).Unit
			local rot = CFrame.fromMatrix(Vector3.zero, palm * -L.s, fingers)
			q.sw = q.sw and q.sw:Lerp(rot, 1 - math.exp(-dt * 14)) or rot
			self:Reach(i, at, out * 0.9 + up * 0.75 - fwd * 0.2, q.sw)
		else
			local beat = math.sin(w * 3 + (L.s > 0 and math.pi or 0))
			local at = body * V(0.42 * L.s, 1.6 + 0.5 * beat, 3.45)
			local bend = 0.62 + 0.1 * beat
			local toe, top = -up * bend - fwd * math.sqrt(1 - bend * bend), fwd * bend - up * math.sqrt(1 - bend * bend)
			self:Reach(i, at, -up + out * 0.15, frame(Vector3.zero, top, toe) * self.flat[L.side])
		end
	end
	return cf
end
function M:Step(dt, o)
	local fig = self.fig
	local up, look = o.up, o.look
	local cf = frame(o.pos, up, look)
	local speed = o.vel.Magnitude
	self.v = self.v + (speed - self.v) * (1 - math.exp(-dt * 14))
	local v = self.v
	local sweep, duty = M.Shape(v)
	local stride = sweep / duty
	local moving = v > 1.2 and not o.air
	local contacts = {}
	local dir = speed > 0.3 and o.vel.Unit or cf.LookVector
	if moving then
		self.phase += v * dt / stride
	end
	local landed = self.airWas and not o.air
	self.airWas = o.air ~= nil
	self.airK = (self.airK or 0) + ((o.air and 1 or 0) - (self.airK or 0)) * (1 - math.exp(-dt * 16))
	-- (R109) HIS WEIGHT: a spring. He goes down into a landing, comes up a little too far, and settles; it was a jump to the bottom and a slide back
	do
		local h = math.min(dt, 1 / 30)
		local vy = (self.syv or 0) - (landed and 11 or 0)
		vy += (-260 * (self.sy or 0) - 17 * vy) * h
		self.sy, self.syv = math.clamp((self.sy or 0) + vy * h, -0.62, 0.2), vy
	end
	-- he leans into a turn, and digs in when he starts and stops
	local was = self.was or look
	local yaw = math.atan2(was:Cross(look):Dot(up), math.clamp(was:Dot(look), -1, 1)) / math.max(dt, 1e-3)
	self.was = look
	local go = (moving and math.clamp(v / 10, 0, 1) or 0)
	self.lean = (self.lean or 0) + (math.clamp(yaw * 0.05, -0.24, 0.24) * go - (self.lean or 0)) * (1 - math.exp(-dt * 7))
	local acc = (v - (self.v0 or v)) / math.max(dt, 1e-3)
	self.v0 = v
	self.dig = (self.dig or 0) + (math.clamp(acc * 0.004, -0.09, 0.07) - (self.dig or 0)) * (1 - math.exp(-dt * 9))
	local gal = moving and not o.round and smooth((v - 12.5) / 4.5) or 0
	self.gal = (self.gal or 0) + (gal - (self.gal or 0)) * (1 - math.exp(-dt * 4))
	gal = self.gal
	local busy = 0
	for _, l in self.limbs do
		if l.u then
			busy += 1
		end
	end
	for i, L in LIMBS do
		local l = self.limbs[i]
		local rest, rn = onto(cf, L.x * (o.round and (L.hand and 0.7 or 0.6) or 1), L.z, o.round)
		if not l then
			l = { at = rest, n = rn }
			self.limbs[i] = l
		end
		local p = (self.phase + mix(L.off, GALLOP[i], gal)) % 1
		local grip = o.grip and L.hand and o.grip[L.side]
		if grip then
			-- on the rim: quickly there, and then it holds
			local was = l.held or 0
			l.held = math.min(1, was + dt / 0.11)
			if was == 0 then
				l.from = l.at
			end
			l.at, l.n = l.from:Lerp(grip, smooth(l.held)) + o.grip.n * (0.9 * math.sin(math.pi * l.held)), o.grip.n
			l.u, l.air = nil, nil
			if was < 1 and l.held >= 1 then
				table.insert(contacts, { pos = grip, hand = true, right = L.s > 0 })
			end
		elseif o.air then
			l.held = nil
			-- off the surface: thrown back at first, then all four reach for where he is going to land
			local u = o.air
			local r = smooth((u - 0.3) / 0.5)
			local goal = L.hand and V(L.x * mix(0.8, 1.05, r), mix(1.0, 0.1, r), mix(-3.2, -3.4, r)) or V(L.x * mix(0.75, 1, r), mix(1.1, 0.2, r), mix(2.9, 0.4, r))
			local now = l.lp or cf:PointToObjectSpace(l.at)
			l.lp = now:Lerp(goal, 1 - math.exp(-dt * 17))
			l.at, l.n, l.u, l.air = cf * l.lp, up, nil, true
		else
			l.held = nil
			if l.air then -- he lands on it
				l.air, l.lp = nil, nil
				local q = cf:PointToObjectSpace(l.at)
				l.at, l.n = onto(cf, q.X, q.Z, o.round)
				table.insert(contacts, { pos = l.at, hand = L.hand, right = L.s > 0 })
			end
			if moving then
				if p >= duty and not l.u then
					l.u, l.from, l.fn = 0, l.at, l.n
					l.u0 = (p - duty) / (1 - duty)
					l.jx, l.jz = (math.random() - 0.5) * 0.34, (math.random() - 0.5) * 0.5 -- (no two steps on the same line)
				elseif l.u and p < duty then
					l.u = 1
				elseif l.u then
					l.u = math.max(l.u, ((p - duty) / (1 - duty) - l.u0) / math.max(1 - l.u0, 0.05))
				end
			elseif l.u then
				l.u += dt / 0.15
			elseif busy < 2 and (l.at - rest).Magnitude > 0.42 then
				l.u, l.from, l.fn, l.u0 = 0, l.at, l.n, 0
				busy += 1
			end
			if l.u then
				local left = moving and (1 - math.min(l.u, 1)) * (1 - duty) * stride / math.max(v, 1) or 0
				local ahead = dir * (v * left + (moving and sweep * 0.5 or 0))
				local goal, gn = onto(cf + ahead, L.x * (o.round and (L.hand and 0.7 or 0.6) or 1 - 0.14 * gal) + (moving and l.jx or 0), L.z + (moving and l.jz or 0), o.round)
				local u = math.min(l.u, 1)
				local e = smooth(u)
				l.n = l.fn:Lerp(gn, e).Unit
				local lift = (L.hand and 0.55 or 0.5) * (moving and mix(0.7, 1.15, math.clamp(v / 20, 0, 1)) or 0.55)
				l.at = l.from:Lerp(goal, e) + l.n * (lift * math.sin(math.pi * u ^ 0.8))
				if l.u >= 1 then
					l.at, l.n, l.u = goal, gn, nil
					table.insert(contacts, { pos = goal, hand = L.hand, right = L.s > 0 })
				end
			end
		end
	end
	-- the body: low between the limbs, it sinks on each pair and turns its shoulders over the hand that is down
	local w = self.phase * math.pi * 2
	local run = moving and math.clamp(v / 14, 0, 1) or 0
	self.run = (self.run or 0) + (run - (self.run or 0)) * (1 - math.exp(-dt * 9))
	run = self.run
	local breath = math.sin(os.clock() * 2.1) * (1 - run)
	local trot = run * (1 - gal)
	local h = 0.1 + 0.07 * math.cos(w * 2 - 0.7) * trot + 0.1 * math.cos(w - 0.02 * TAU) * gal + 0.03 * breath + self.sy - 0.5 * (o.low or 0) - (o.round and 0.42 or 0)
	local pitch = 0.05 * math.sin(w * 2) * trot - 0.1 * math.cos(w - 0.31 * TAU) * gal - 0.1 * self.airK + self.dig
	local body = cf * CFrame.new(0, h, 0) * CFrame.new(0, 1.6, 0) * CFrame.Angles(pitch, 0.07 * math.sin(w + 0.5) * trot, 0.09 * math.sin(w + 0.5) * trot + 0.03 * math.sin(w + 0.9) * gal + self.lean) * CFrame.new(0, -1.6, 0)
	fig:Pose("C1")
	fig:Place(body)
	-- the back works against the hips, and stretches out as he leaves the ground
	curl(fig, body, 1 - 0.6 * self.airK - 0.2 * gal * math.cos(w), CFrame.fromAxisAngle(up, -0.16 * math.sin(w + 0.5) * trot + self.lean * 0.5) * CFrame.fromAxisAngle(cf.RightVector, 0.04 + 0.16 * self.airK + 0.025 * breath + 0.09 * gal * math.cos(w - 0.3)))
	for i, L in LIMBS do
		local l = self.limbs[i]
		local out = cf.RightVector * L.s
		local fwd = cf.LookVector
		local n = l.n
		fwd = (fwd - n * fwd:Dot(n)).Unit
		local side = n:Cross(fwd) * -L.s
		side = side:Dot(out) < 0 and -side or side
		local u = l.u and math.min(l.u, 1) or nil
		local curl = u and math.sin(math.pi * u) or l.air and 0.5 or 0
		if L.hand then
			local fingers = (fwd * 0.93 + side * 0.36 - n * curl * 0.7).Unit
			local palm = (-n + fingers * n:Dot(fingers) - fwd * curl * 0.4).Unit
			local x = palm * -L.s
			self:Reach(i, l.at + n * WRIST, out * 0.95 + up * 0.8 - cf.LookVector * 0.35, CFrame.fromMatrix(Vector3.zero, x, fingers))
		else
			-- up on the ball of the foot, more so as he pushes off
			local rel = cf:PointToObjectSpace(l.at).Z - L.z
			local heel = math.rad(mix(28, 62, math.clamp(rel / 2 + 0.35, 0, 1)) + 14 * curl)
			local base = CFrame.fromMatrix(Vector3.zero, fwd:Cross(n), n, -fwd)
			local sole = base * CFrame.Angles(0, -L.s * math.rad(34), 0) * CFrame.Angles(-heel, 0, 0) * self.flat[L.side]
			self:Reach(i, l.at + n * (ANKLE + 0.62 * math.sin(heel)), out + up * 0.12 + cf.LookVector * 0.95, sole)
		end
	end
	return contacts
end
-- (for the checks) where a hand or foot is, and whether it is down
function M:Limb(i)
	local l = self.limbs[i]
	return l and l.at, l and l.u == nil and not l.air
end
M.Limbs = LIMBS
return M
