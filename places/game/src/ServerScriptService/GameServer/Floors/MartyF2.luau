--!strict
-- MARTY ON FLOOR 2 (R104, Ryan: 'his scares are stupid, I can just freely do it'). Server only; Utilities.MartyF2Client draws him.
-- A HUNT: he goes under the water and bursts up out of three pools, each one closer to you (Mole). Out of the last he leaps and
-- runs you down on all fours (Hunt): faster than your walk, a little slower than your sprint, over the baffle walls, wide on
-- corners. He gives up after Seconds, or when nobody is left on the tank floor: then he is into the nearest pool (Dive). At the
-- door of a side room he throws himself against the frame first (Slam). Floors ask for one with WantHunt; he comes when it is time.
-- A SCARE (Scare): a set piece that every client plays (Utilities.F2Scares). Nobody is hurt by one.
-- (R108) THE TWO HUNTS ARE NOT THE SAME HUNT (self.kind):
--   Roof   (the last lamp) after the leap he goes up a pillar, along the ceiling and comes down on you. Look up. You hear his joints and see the dust first
--   Flood  (the second sample) the water comes up over the floor and slows you; he is under it (mode 'Under'), a wake, then he bursts up at your boots
--   published: F2High, F2HighA, F2HighB, F2HighC, F2HighAt, F2HighDur (one step of the climb); F2Burst, F2BurstAt, F2BoilAt
-- Published on the floor model: F2Mode ('Away' | 'Mole' | 'Hunt' | 'Dive' | 'Slam' | 'Rise' | 'Come' | 'Kill'); F2Pos, F2Vel, F2At (in-game, Y = his
-- soles); F2Pop, F2PopAt; F2HuntAt; F2Scare, F2ScareP, F2ScareAt; F2KillUserId. The last walk (Come) uses F2From, F2To, F2At, F2Dur.
local Config = require(game.ReplicatedStorage.Game.Shared.Config.Level2)
local Survival = require(game.ReplicatedStorage.Game.Shared.Config.SurvivalConfig)
local H = Config.Hunt
local KILL_SECONDS = 4.5 -- the length of the catch on the caught player's screen (Utilities.MartyCatch)
local XS = { -120, -96, -72, -48, -24, 0, 24, 48, 72, 96, 120 }
local ZS = { -88, -112, -136, -160, -184, -208, -232, -256, -280 }
local FLOOR = 2.3
local function isPool(x: number, z: number): boolean
	return (Config.NoPool :: any)[x .. "," .. z] == nil
end
-- the two walls across the tank: x, z from, z to, height (art/r101 Floor2Builder)
local BAFFLES = { { -36, -316, -97 }, { 36, -271, -52 } }
local TOP = 13.4
-- the doorways he stops at
local DOORS = { Vector3.new(148, FLOOR, -160), Vector3.new(0, FLOOR, -311), Vector3.new(147, FLOOR, -256), Vector3.new(96, FLOOR, -310.5) }
-- (R107) and the mouths of the crawl ducts (Level2.Ventilation: the last two): you got in, he did not
local COIL, FLY, PIN = H.Coil, H.Fly, H.Pin
local cabinNext = 0
local M = {}
M.__index = M
export type Marty = typeof(setmetatable({} :: any, M))

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function rootOf(p: any): BasePart?
	local c = p.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end
-- is there a baffle between a and b
local function walled(a: Vector3, b: Vector3): boolean
	for _, w in BAFFLES do
		if (a.X - w[1]) * (b.X - w[1]) < 0 then
			local z = a.Z + (b.Z - a.Z) * (w[1] - a.X) / (b.X - a.X)
			if z > w[2] and z < w[3] then
				return true
			end
		end
	end
	return false
end
M.Walled = walled

function M.new(floor: any, model: Model, context: any, rng: Random): Marty
	local self = setmetatable({
		floor = floor,
		model = model,
		context = context,
		rng = rng,
		mode = "Away",
		pos = Vector3.new(0, FLOOR, -280),
		vel = Vector3.zero,
		below = 0, -- seconds the crew has been on the tank floor with him allowed
		hunts = 0,
		wants = 0,
		quietUntil = 0, -- no hunt and no scare before this
		scareUntil = 0,
		lastPub = 0,
		stopped = false,
	}, M)
	self:_Mode("Away")
	return self
end

function M._Mode(self: Marty, mode: string)
	self.mode = mode
	self.model:SetAttribute("F2Mode", mode)
end
function M._Publish(self: Marty, force: boolean?)
	local t = os.clock()
	if not force and t - self.lastPub < 1 / 15 then
		return
	end
	self.lastPub = t
	self.model:SetAttribute("F2Pos", self.pos)
	self.model:SetAttribute("F2Vel", self.vel)
	self.model:SetAttribute("F2At", workspace:GetServerTimeNow())
end
function M._Go(self: Marty, to: Vector3, speed: number)
	local from = self.pos
	local seconds = math.max((to - from).Magnitude / speed, 0.05)
	self.leg = { from = from, to = to, t = 0, dur = seconds }
	self.model:SetAttribute("F2From", from)
	self.model:SetAttribute("F2To", to)
	self.model:SetAttribute("F2Dur", seconds)
	self.model:SetAttribute("F2At", workspace:GetServerTimeNow())
end

-- the crew members he can have: standing, on the tank floor, out of the side rooms, not up the stairs
function M._Prey(self: Marty): { any }
	local list = {}
	for _, p in self.floor:_Crew() do
		local r = rootOf(p)
		if r and p:GetAttribute("EHMartyKillAt") == nil and p:GetAttribute("EHInVent") == nil then
			local q = r.Position
			if math.abs(q.X) < 151.5 and q.Z < -53 and q.Z > -315.5 and q.Y < 9.5 then
				table.insert(list, { p = p, root = r, pos = Vector3.new(q.X, FLOOR, q.Z) })
			end
		end
	end
	return list
end

function M.WantHunt(self: Marty, kind: string?)
	self.wants = math.min(self.wants + 1, 2)
	self.kinds = self.kinds or {}
	table.insert(self.kinds, kind or "Run")
end
function M.Busy(self: Marty): boolean
	return self.mode ~= "Away" or os.clock() < self.scareUntil
end
-- a set piece for everybody. false = not now (now = it belongs to a job: it does not wait for the quiet after a hunt)
function M.Scare(self: Marty, id: string, at: Vector3, seconds: number?, who: number?, now: boolean?, from: Vector3?): boolean
	if self.stopped or self:Busy() or (os.clock() < self.quietUntil and not now) then
		return false
	end
	self.scareUntil = os.clock() + (seconds or 5) + 1
	self.model:SetAttribute("F2ScareQ", from) -- (where that player stood: every screen works from the same place)
	self.model:SetAttribute("F2Scare", id)
	self.model:SetAttribute("F2ScareP", at)
	self.model:SetAttribute("F2ScareWho", who)
	self.model:SetAttribute("F2ScareLen", (seconds or 5) + 5)
	self.model:SetAttribute("F2ScareAt", workspace:GetServerTimeNow())
	return true
end

-- the pool nearest to this far from him, where he is looking if it can be, on his side of the walls
function M._Pool(self: Marty, e: any, far: number, last: Vector3?): Vector3
	local look = flat(e.root.CFrame.LookVector)
	local best, score = Vector3.new(0, FLOOR, -208), math.huge
	for _, x in XS do
		for _, z in ZS do
			local at = Vector3.new(x, FLOOR, z)
			if not isPool(x, z) then
				continue
			end
			local d = at - e.pos
			local s = math.abs(d.Magnitude - far) + self.rng:NextNumber(0, 6)
			s += 16 * (1 - look:Dot(d.Magnitude > 1 and d.Unit or look))
			if walled(e.pos, at) then
				s += 45
			end
			if d.Magnitude < 24 or (last and last == at) then
				s += 200 -- (never right under you, and never twice in the same one)
			end
			if s < score then
				best, score = at, s
			end
		end
	end
	return best
end
function M._Nearest(self: Marty, prey: { any }, from: Vector3): any
	local best, d = nil :: any, math.huge
	for _, e in prey do
		local q = (e.pos - flat(from) - Vector3.new(0, FLOOR, 0)).Magnitude + (walled(from, e.pos) and 25 or 0)
		if q < d then
			best, d = e, q
		end
	end
	return best
end
function M.StartHunt(self: Marty, kind: string?)
	self.hunts += 1
	self.wants = math.max(0, self.wants - 1)
	self.kind = kind or self.kinds and table.remove(self.kinds, 1) or "Run"
	self.high, self.highNext, self.drops, self.climb = nil, 0, 0, nil
	self.model:SetAttribute("F2Kind", self.kind)
	if self.kind == "Flood" then
		self:_FloodHunt()
		return
	end
	self.pop = 0
	self.popAt, self.pool = nil, nil
	self.popNext = 0.2
	self.t = 0
	self.model:SetAttribute("F2MoleAt", workspace:GetServerTimeNow())
	self:_Mode("Mole")
end
function M._End(self: Marty)
	self:_Dry(8)
	self.high, self.under = nil, nil
	self.quietUntil = os.clock() + 9
	self.huntAfter = os.clock() + H.Gap
	self.jump = nil
	self:_Mode("Away")
end

function M.Step(self: Marty, dt: number)
	if self.stopped or self.mode == "Kill" or self.mode == "Pin" then
		return
	end
	if self.mode == "Rise" or self.mode == "Come" then
		self:_Last(dt)
		return
	end
	if not self.allowed then
		if self.mode ~= "Away" then
			self:_End()
		end
		return
	end
	local prey = self:_Prey()
	self.t = (self.t or 0) + dt
	if self.mode == "Under" then
		self:_Under(prey, dt)
		return
	end
	if self.mode == "Away" then
		if #prey > 0 then
			self.below += dt
		end
		if self.wants > 0 and #prey > 0 and self.hunts < H.Max and self.below > H.First and os.clock() > (self.huntAfter or 0) and os.clock() > self.quietUntil and not self:Busy() then
			self:StartHunt()
		end
	elseif self.mode == "Mole" then
		self:_Mole(prey)
	elseif self.mode == "Hunt" then
		self:_Hunt(prey, dt)
	elseif self.mode == "Slam" then
		if self.t > H.Slam then
			self:_Dive()
		end
	elseif self.mode == "Dive" then
		if self.diveTo then
			local d = self.diveTo - self.pos
			d = flat(d)
			if d.Magnitude < 2 or self.t > 2.5 then
				self.diveTo = nil
				self.vel = Vector3.zero
				self.model:SetAttribute("F2DiveAt", workspace:GetServerTimeNow())
				self:_Publish(true)
				self.t = 0
			else
				self.vel = d.Unit * H.Speed
				self.pos = Vector3.new(self.pos.X, FLOOR, self.pos.Z) + self.vel * math.min(dt, d.Magnitude / H.Speed)
				self:_Publish()
			end
		elseif self.t > 1 then
			self:_End()
		end
	end
end

function M._Mole(self: Marty, prey: { any })
	if #prey == 0 then
		self:_End() -- (everybody got off the floor in time)
		return
	end
	if self.t < self.popNext then
		return
	end
	self.popNext = self.t + H.PopGap
	self.pop += 1
	if self.pop > #H.Pops then -- out of the last one
		self.pos = self.popAt
		self.heading, self.seen, self.toDoor, self.jump, self.pounce = nil, nil, nil, nil, nil
		-- (R107, Ryan: 'when he first jumps it is so unrealistic') the leap goes somewhere: off the rim, through the air, and down in front of you
		local who = self:_Nearest(prey, self.popAt)
		local d = flat(who.pos - self.popAt)
		local far = math.clamp(d.Magnitude - 13, 0, 17)
		while far > 0 and not self:_Clear(self.popAt, self.popAt + d.Unit * far) do
			far = far > 3 and far - 3 or 0
		end
		self.leapA, self.leapB = self.popAt, self.popAt + (d.Magnitude > 0.1 and d.Unit or Vector3.zAxis) * far
		self.model:SetAttribute("F2LeapA", self.leapA)
		self.model:SetAttribute("F2LeapB", self.leapB)
		self.vel = Vector3.zero
		self.t = 0
		self.model:SetAttribute("F2HuntAt", workspace:GetServerTimeNow())
		self:_Publish(true)
		self:_Mode("Hunt")
		return
	end
	local e = self:_Nearest(prey, self.popAt or prey[self.rng:NextInteger(1, #prey)].pos)
	self.pool = self:_Pool(e, H.Pops[self.pop], self.pool)
	-- at the rim of it that is nearest to you, so his hands have something to come down on
	local to = e.pos - self.pool
	local rim = math.abs(to.X) > math.abs(to.Z) and Vector3.new(math.sign(to.X), 0, 0) or Vector3.new(0, 0, to.Z >= 0 and 1 or -1)
	local along = math.abs(rim.X) > 0 and Vector3.new(0, 0, math.clamp(to.Z, -4, 4)) or Vector3.new(math.clamp(to.X, -4, 4), 0, 0)
	self.popAt = self.pool + rim * 7 + along
	self.model:SetAttribute("F2PopRim", rim)
	self.model:SetAttribute("F2Pop", self.popAt)
	self.model:SetAttribute("F2PopAt", workspace:GetServerTimeNow())
	self.model:SetAttribute("F2PopN", self.pop)
end

-- nothing stands between a and b that he would go through
function M._Clear(self: Marty, a: Vector3, b: Vector3): boolean
	local d = flat(b - a)
	if walled(a, b) or math.abs(b.X) > 146 or b.Z > -55 or b.Z < -310 then
		return false
	end
	local n = math.max(1, math.ceil(d.Magnitude / 1.5))
	for i = 0, n do
		local p = a:Lerp(b, i / n)
		local cx, cz = math.floor(p.X / 24) * 24 + 12, math.floor((p.Z + 4 + 12) / 24) * 24 - 4
		if (p.X - cx) ^ 2 + (p.Z - cz) ^ 2 < 2.9 ^ 2 then
			return false
		end
		for _, o in Config.Stands do
			if (p.X - o[1]) ^ 2 + (p.Z - o[2]) ^ 2 < (o[3] + 1) ^ 2 then
				return false
			end
		end
	end
	return true
end
-- (R107) THE POUNCE. He is close and in line: he sinks onto his hands (Coil: you hear it, and this is when you can still get out of the way), springs where
-- you are going to be, and comes down on you. Out of the way in time: he slides past on his chest, and has to turn
function M._Pounce(self: Marty, prey: { any }, dt: number)
	local P = self.pounce
	P.t += dt
	if P.t < COIL then
		self.vel *= math.exp(-dt * 7)
		self.pos += self.vel * dt
	elseif not P.b then
		local r = P.who.root
		local v = r.Parent and r.AssemblyLinearVelocity or Vector3.zero
		local at = r.Parent and Vector3.new(r.Position.X, FLOOR, r.Position.Z) + flat(v) * FLY * 0.8 or P.who.pos
		local d = flat(at - self.pos)
		if d.Magnitude > 18 then
			at = self.pos + d.Unit * 18
		end
		if not self:_Clear(self.pos, at) then
			self.pounce, self.pounceNext = nil, os.clock() + 1
			self.model:SetAttribute("F2PounceAt", nil)
			return
		end
		P.a, P.b, P.t0 = self.pos, at, P.t
		P.dir = d.Magnitude > 0.1 and d.Unit or self.heading or Vector3.zAxis
		self.model:SetAttribute("F2PounceA", P.a)
		self.model:SetAttribute("F2PounceB", P.b)
		self.model:SetAttribute("F2FlyAt", workspace:GetServerTimeNow())
	elseif P.t < P.t0 + FLY then
		self.pos = P.a:Lerp(P.b, (P.t - P.t0) / FLY)
		self.vel = (P.b - P.a) / FLY
	else
		if not P.down then
			P.down = P.t
			self.pos, self.heading = P.b, P.dir
			for _, e in prey do
				if flat(e.pos - P.b).Magnitude < H.Reach + 0.3 and math.abs(e.root.Position.Y - 3 - FLOOR) < 3.5 and not walled(P.b, e.pos) then
					self.pounce = nil
					self:Pin(e.p, P.a)
					return
				end
			end
		end
		local x = P.t - P.down
		self.vel = P.dir * 13 * math.max(0, 1 - x / 0.4)
		local to = self.pos + self.vel * dt
		if self:_Clear(self.pos, to) then
			self.pos = to
		end
		if x > 0.8 then
			self.pounce, self.pounceNext = nil, os.clock() + 2.4
			self.seen = nil
		end
	end
	self:_Publish()
end

function M._Hunt(self: Marty, prey: { any }, dt: number)
	if self.t < H.Leap then
		-- (off the rim after Gather, down at Leap: the client draws the arc between the same two points)
		local u = math.clamp((self.t - H.Gather) / (H.Leap - H.Gather), 0, 1)
		self.pos = self.leapA:Lerp(self.leapB, u)
		local d = flat(self.leapB - self.leapA)
		self.heading = d.Magnitude > 0.5 and d.Unit or self.heading
		self.vel = u > 0 and d / (H.Leap - H.Gather) or Vector3.zero
		self:_Publish()
		return
	end
	if self.pounce then
		self:_Pounce(prey, dt)
		return
	end
	if self.high then
		self:_High(prey, dt)
		return
	elseif self.kind == "Roof" and not self.jump and self:_Up(prey) then
		return
	end
	local e = self:_Nearest(prey, self.pos)
	if e then
		self.seen = e.pos
	end
	local over = self.t > (self.kind == "Roof" and (self.drops >= H.Drops and 0 or H.RoofSeconds) or H.Seconds) + H.Leap
	-- in the air over a baffle wall
	local j = self.jump
	if j then
		j.t += dt
		local u = math.clamp(j.t / j.dur, 0, 1)
		local p = j.a:Lerp(j.b, u)
		self.pos = Vector3.new(p.X, FLOOR + 4 * j.h * u * (1 - u), p.Z)
		self.vel = Vector3.new((j.b.X - j.a.X) / j.dur, 4 * j.h * (1 - 2 * u) / j.dur, (j.b.Z - j.a.Z) / j.dur)
		if u >= 1 then
			self.jump = nil
			self.pos = Vector3.new(p.X, FLOOR, p.Z)
			self.vel = flat(self.vel)
		end
		self:_Publish()
		return
	end
	if not e or over then
		if not e and self.seen then
			for _, d in DOORS do
				if (d - self.seen).Magnitude < 26 and (d - self.pos).Magnitude < 60 and not over and not walled(self.pos, d) then
					self.toDoor = d
				end
			end
		end
		if not self.toDoor then
			self:_Dive()
			return
		end
	else
		self.toDoor = nil
	end
	local to = self.toDoor or self.climb or e.pos
	local d = flat(to - self.pos)
	if self.toDoor and d.Magnitude < 2.5 then
		self.toDoor = nil
		self.seen = nil
		self.vel = Vector3.zero
		self.model:SetAttribute("F2SlamAt", workspace:GetServerTimeNow())
		self:_Publish(true)
		self.t = 0
		self:_Mode("Slam")
		return
	end
	if e and not self.climb and d.Magnitude < H.Reach and math.abs(e.root.Position.Y - 3 - self.pos.Y) < 4 and not walled(self.pos, e.pos) then
		self:Pin(e.p, self.pos)
		return
	end
	if e and not over and not self.toDoor and not self.climb and d.Magnitude > 8 and d.Magnitude < 15.5 and self.t > H.Leap + 0.45 and os.clock() > (self.pounceNext or 0) and self.heading and self.heading:Dot(d.Unit) > 0.9 and math.abs(e.root.Position.Y - 3 - FLOOR) < 2.5 and self:_Clear(self.pos, e.pos) then
		self.pounce = { t = 0, who = e }
		self.model:SetAttribute("F2PounceAt", workspace:GetServerTimeNow())
		return
	end
	local want = d.Magnitude > 0.01 and d.Unit or Vector3.new(0, 0, 1)
	-- round the pillars
	for _, cx in { math.floor((self.pos.X + 12) / 24) * 24 - 12, math.floor((self.pos.X + 12) / 24) * 24 + 12 } do
		for _, cz in { math.floor((self.pos.Z + 4) / 24) * 24 - 4, math.floor((self.pos.Z + 4) / 24) * 24 + 20 } do
			local c = Vector3.new(cx, 0, cz) - flat(self.pos)
			local along = c:Dot(want)
			local side = c - want * along
			if along > 0 and along < 9 and along < d.Magnitude and side.Magnitude < 3 then
				local away = side.Magnitude > 0.05 and -side.Unit or Vector3.new(-want.Z, 0, want.X)
				want = (want + away * (3.2 - side.Magnitude) * 0.42).Unit
			end
		end
	end
	-- and round what stands on the floor
	for _, o in Config.Stands do
		local c = Vector3.new(o[1], 0, o[2]) - flat(self.pos)
		local along = c:Dot(want)
		local side = c - want * along
		local wide = o[3] + 1.4
		if along > -1 and along < 8 + wide and along < d.Magnitude + 1 and side.Magnitude < wide then
			local away = side.Magnitude > 0.05 and -side.Unit or Vector3.new(-want.Z, 0, want.X)
			want = (want + away * (wide + 0.4 - side.Magnitude) * 0.3).Unit
		end
	end
	-- he cannot turn on the spot
	local heading = self.heading or want
	local a = math.atan2(heading:Cross(want).Y, heading:Dot(want))
	heading = CFrame.fromAxisAngle(Vector3.yAxis, math.clamp(a, -H.Turn * dt, H.Turn * dt)):VectorToWorldSpace(heading).Unit
	self.heading = heading
	local speed = H.Speed * math.clamp((self.t - H.Leap) / 0.5, 0.35, 1) * (1 - 0.45 * math.clamp(math.abs(a) / 2.4, 0, 1))
	self.vel = heading * speed
	local p = self.pos + self.vel * dt
	for _, w in BAFFLES do
		local side = self.pos.X > w[1] and 1 or -1
		local gap = (p.X - w[1]) * side
		if p.Z > w[2] - 1 and p.Z < w[3] + 1 and gap < 6.5 then
			if walled(self.pos, to) then -- over it
				local z = math.clamp(p.Z, w[2] + 6, w[3] - 1)
				local col = math.floor((z + 4) / 24 + 0.5) * 24 - 4 -- (not through a pillar)
				if math.abs(z - col) < 4 then
					z = col + (z < col and -4 or 4)
				end
				self.jump = { a = self.pos, b = Vector3.new(w[1] - side * 6.5, FLOOR, z), t = 0, dur = 0.85, h = TOP - FLOOR + 1.6 }
				self.heading = Vector3.new(-side, 0, 0)
				self.model:SetAttribute("F2JumpAt", workspace:GetServerTimeNow())
				return
			elseif gap < 1.8 then
				p = Vector3.new(w[1] + side * 1.8, p.Y, p.Z)
			end
		end
	end
	self.pos = Vector3.new(math.clamp(p.X, -147, 147), FLOOR, math.clamp(p.Z, -311.5, -54))
	self:_Publish()
end

-- HUNT 1: UP. One step at a time, each with its two ends and its length, so every screen draws the same one
local CEIL = 37.9
function M._Leg(self: Marty, name: string, to: Vector3, dur: number, c: Vector3?)
	local h = self.high
	h.name, h.a, h.b, h.t, h.dur = name, self.pos, to, 0, dur
	self.model:SetAttribute("F2HighA", self.pos)
	self.model:SetAttribute("F2HighB", to)
	self.model:SetAttribute("F2HighC", c)
	self.model:SetAttribute("F2HighDur", dur)
	self.model:SetAttribute("F2High", name)
	self.model:SetAttribute("F2HighAt", workspace:GetServerTimeNow())
end
-- is it time to go up, and is there a pillar for it. He runs at one first, and jumps at it from close by
function M._Up(self: Marty, prey: { any }): boolean
	if self.drops >= H.Drops or os.clock() < self.highNext or self.t < H.Leap + 1.1 or self.pos.X < -30 or self.pos.Y > FLOOR + 0.5 then
		self.climb = nil
		return false
	end
	local e = self:_Nearest(prey, self.pos)
	if not e or e.pos.X < -33 or (e.pos - self.pos).Magnitude < 9 then
		self.climb = nil
		return false
	end
	local best, score = nil :: Vector3?, 1e9
	for x = -12, 132, 24 do
		for z = -100, -292, -24 do
			local c = Vector3.new(x, FLOOR, z)
			local d = (c - self.pos).Magnitude
			if x ~= 36 and d < 30 and d > 4 and not self.floor.Lamped[x .. "," .. z] and not walled(self.pos, c) then
				local s = d + 0.7 * (c - e.pos).Magnitude + (self.heading and 8 * (1 - self.heading:Dot((c - self.pos).Unit)) or 0)
				if s < score then
					best, score = c, s
				end
			end
		end
	end
	if not best then
		self.climb = nil
		return false
	end
	local d = (best - self.pos).Magnitude
	if d > 9 then
		self.climb = best
		return false
	end
	self.climb = nil
	local n = flat(self.pos - best).Unit
	self.high = { c = best, n = n, cells = 0 }
	self:_Leg("On", best + n * 1.57 + Vector3.new(0, 4.4, 0), math.clamp(d / 24, 0.24, 0.38), best)
	return true
end
function M._High(self: Marty, prey: { any }, dt: number)
	local h = self.high
	h.t += dt
	self.pos = h.a:Lerp(h.b, math.clamp(h.t / h.dur, 0, 1))
	self.vel = Vector3.zero
	self:_Publish()
	if h.t < h.dur then
		return
	end
	self.pos = h.b
	local e = self:_Nearest(prey, self.pos)
	if h.name == "On" then
		-- up, and round to the corner that looks at you; out along the flare of the pillar's head; then he is on the ceiling. He never lets go
		local ref = e and e.pos or h.c - h.n
		h.nd = Vector3.new(ref.X >= h.c.X and 0.7071 or -0.7071, 0, ref.Z >= h.c.Z and 0.7071 or -0.7071)
		self:_Leg("Up", Vector3.new(h.c.X, 32, h.c.Z) + h.nd * 1.6, 1, h.c)
	elseif h.name == "Up" then
		self:_Leg("Flare", Vector3.new(h.c.X, 36.7, h.c.Z) + h.nd * 8.2, 0.42, h.c)
	elseif h.name == "Flare" then
		self:_Leg("Roof", Vector3.new(h.c.X, CEIL, h.c.Z) + h.nd * 16.97, 0.42)
	elseif h.name == "Roof" then
		-- the square of the roof that is nearest to you; one square at a time
		local at = Vector3.new(self.pos.X, CEIL, self.pos.Z)
		local goal = e and Vector3.new(math.clamp(math.floor(e.pos.X / 24 + 0.5) * 24, -24, 144), CEIL, math.clamp(math.floor((e.pos.Z + 88) / 24 + 0.5) * 24 - 88, -304, -64))
		if goal and h.cells < 4 and (goal - at).Magnitude > 2 then
			local d = goal - at
			h.cells += 1
			local to = math.abs(d.X) > math.abs(d.Z) and at + Vector3.new(24 * math.sign(d.X), 0, 0) or at + Vector3.new(0, 0, 24 * math.sign(d.Z))
			self:_Leg("Roof", to, 0.92)
			return
		end
		self:_Leg("Coil", at, H.Warn)
	elseif h.name == "Coil" then
		-- down on where you are now. Not where you are going: move, and he misses
		local to = Vector3.new(self.pos.X, FLOOR, self.pos.Z)
		if e then
			local d = flat(e.pos - self.pos)
			d = d.Magnitude > 17 and d.Unit * 17 or d
			to += d
			local cx, cz = math.floor(to.X / 24) * 24 + 12, math.floor((to.Z + 16) / 24) * 24 - 4
			local c = flat(to) - Vector3.new(cx, 0, cz)
			if c.Magnitude < 3.2 then -- (not into a pillar)
				to = Vector3.new(cx, FLOOR, cz) + (c.Magnitude > 0.1 and c.Unit or Vector3.xAxis) * 3.2
			end
			if walled(self.pos, to) then
				to = Vector3.new(self.pos.X, FLOOR, self.pos.Z)
			end
		end
		h.from = self.pos
		self:_Leg("Drop", to, H.Drop)
	elseif h.name == "Drop" then
		self.drops += 1
		for _, q in prey do
			if flat(q.pos - self.pos).Magnitude < H.Under and math.abs(q.root.Position.Y - 3 - FLOOR) < 3.5 then
				self.high = nil
				self.model:SetAttribute("F2High", nil)
				local side = flat(h.b - h.from)
				self:Pin(q.p, q.pos - (side.Magnitude > 0.5 and side.Unit or Vector3.zAxis) * 5)
				return
			end
		end
		self:_Leg("Land", self.pos, 0.7)
	else
		self.high = nil
		self.model:SetAttribute("F2High", nil)
		self.highNext = os.clock() + 2.6
		self.heading = e and flat(e.pos - self.pos).Magnitude > 0.5 and flat(e.pos - self.pos).Unit or self.heading
		self.t = math.max(self.t, H.Leap + 0.5)
	end
end

-- HUNT 2: THE WATER COMES UP. He is under it; what you see is his wake
function M._FloodHunt(self: Marty)
	self.t = 0
	self.wet = true
	if self.floor._flood then
		self.floor._flood:ToHeight(H.Flood, H.Fill)
	end
	self.under = { step = "Fill", t = 0, n = 0 }
	self.pos = Vector3.new(0, FLOOR, -280)
	self.model:SetAttribute("F2HuntAt", workspace:GetServerTimeNow())
	self.model:SetAttribute("F2Burst", nil)
	self.model:SetAttribute("F2BoilAt", nil)
	self.model:SetAttribute("F2BurstAt", nil)
	self:_Publish(true)
	self:_Mode("Under")
end
function M._Dry(self: Marty, seconds: number)
	if self.wet then
		self.wet = false
		if self.floor._flood and self.floor._stage ~= "Climb" then
			self.floor._flood:ToHeight(0, seconds)
		end
	end
end
function M._Under(self: Marty, prey: { any }, dt: number)
	local u = self.under
	u.t += dt
	local e = self:_Nearest(prey, self.pos)
	if not e then
		u.empty = (u.empty or 0) + dt
		if u.empty > 5 then -- (everybody is out of the water)
			self:_End()
		end
		return
	end
	u.empty = 0
	if u.step == "Fill" then
		if u.t > H.Fill * 0.8 then
			local from = self:_Pool(e, 46)
			self.pos = from
			u.step, u.t = "Wake", 0
			self:_Publish(true)
		end
	elseif u.step == "Wake" then
		local d = flat(e.pos - self.pos)
		if d.Magnitude < 5.5 or u.t > 7 then
			u.step, u.t = "Boil", 0
			local v = e.root.AssemblyLinearVelocity
			self.pos = Vector3.new(e.pos.X, FLOOR, e.pos.Z) + flat(v) * 0.22
			self.vel = Vector3.zero
			self:_Publish(true)
			self.model:SetAttribute("F2Burst", self.pos)
			self.model:SetAttribute("F2BoilAt", workspace:GetServerTimeNow())
			return
		end
		-- (he swims round the pillars and the walls: a wake has no trouble with either, it only bends)
		local side = Vector3.new(-d.Unit.Z, 0, d.Unit.X) * math.sin(u.t * 2.1) * 0.45
		self.vel = (d.Unit + side).Unit * H.Wake
		self.pos += self.vel * dt
		self:_Publish()
	elseif u.step == "Boil" then
		if u.t > H.Boil then
			u.step, u.t = "Burst", 0
			u.n += 1
			self.model:SetAttribute("F2BurstN", u.n)
			self.model:SetAttribute("F2BurstAt", workspace:GetServerTimeNow())
			for _, q in prey do
				if flat(q.pos - self.pos).Magnitude < H.Grab then
					self:_Dry(8)
					self.under = nil
					self:Kill(q.p)
					return
				end
			end
		end
	elseif u.t > 1.15 then
		if u.n >= H.Bursts or self.t > 34 then
			self:_End()
			return
		end
		local a = self.rng:NextNumber(0, math.pi * 2)
		self.pos = Vector3.new(math.clamp(self.pos.X + math.cos(a) * 24, -140, 140), FLOOR, math.clamp(self.pos.Z + math.sin(a) * 24, -300, -70))
		u.step, u.t = "Wake", 0
		self:_Publish(true)
	end
end

-- back into the water. (R109, Ryan: 'a smart algorithm to swim away from the other players') not the nearest pool: the one where he is out of everybody's way soonest.
-- Every pool costs the way to it; being close to somebody, in the middle of somebody's view, or having to run past somebody, costs more
function M._Dive(self: Marty)
	local crew = {}
	for _, p in self.floor:_Crew() do
		local r = rootOf(p)
		if r then
			table.insert(crew, { at = Vector3.new(r.Position.X, FLOOR, r.Position.Z), look = flat(r.CFrame.LookVector) })
		end
	end
	local best, score = nil :: any, math.huge
	for _, x in XS do
		for _, z in ZS do
			local at = Vector3.new(x, FLOOR, z)
			if not isPool(x, z) then
				continue
			end
			local d = at - self.pos
			local s = d.Magnitude + (walled(self.pos, at) and 200 or 0)
			if self.heading and d.Magnitude > 4 and d.Unit:Dot(self.heading) < 0 then
				s += 12
			end
			for _, c in crew do
				local e = at - c.at
				s += 1.9 * math.max(0, 26 - e.Magnitude)
				if e.Magnitude > 1 and c.look.Magnitude > 0.1 and not walled(c.at, at) then
					s += 11 * math.max(0, c.look.Unit:Dot(e.Unit))
				end
				local u = d.Magnitude > 1 and math.clamp((c.at - self.pos):Dot(d) / d:Dot(d), 0, 1) or 0
				s += 3 * math.max(0, 9 - (self.pos + d * u - c.at).Magnitude) * math.min(u * 4, 1)
			end
			if s < score then
				best, score = at, s
			end
		end
	end
	self.diveTo = best
	self.jump, self.toDoor, self.seen = nil, nil, nil
	self.t = 0
	self:_Mode("Dive")
end

-- the last walk: up out of the tank, over the rail, down the corridor to the lift
local PATH = { Vector3.new(0, 0, -57), Vector3.new(0, 0, -33), Vector3.new(0, 0, -12.5) }
function M.Rise(self: Marty)
	if self.stopped then
		return
	end
	self.pos = Vector3.new(0, 0, -67)
	self.model:SetAttribute("F2RiseAt", workspace:GetServerTimeNow())
	self:_Mode("Rise")
end
function M.Come(self: Marty, from: Vector3?)
	if self.stopped or self.mode == "Kill" then
		return
	end
	self.pos = from or Vector3.new(0, 0, -67)
	self.dropped, self.rush, self.waits = nil, nil, nil
	self.model:SetAttribute("F2DropAt", nil)
	self.path = 1
	self:_Go(PATH[1], Config.Rise.Speed)
	self:_Mode("Come")
end
-- the lift's doors: he does not let them shut on nothing
local cabin: Instance? = nil
local function shutting(): boolean
	if not (cabin and cabin.Parent) then
		cabin = nil
		if os.clock() < cabinNext then -- (R109: it went through the whole place every frame until it found one)
			return false
		end
		cabinNext = os.clock() + 1
		for _, d in workspace:GetDescendants() do
			if d.Name == "Elevator" and d:GetAttribute("DoorState") ~= nil then
				cabin = d
				break
			end
		end
	end
	return cabin ~= nil and cabin:GetAttribute("DoorState") == "Closing"
end
function M._Last(self: Marty, dt: number)
	local leg = self.leg
	if self.mode == "Rise" then
		return
	end
	if leg then
		leg.t += dt
		self.pos = leg.from:Lerp(leg.to, math.clamp(leg.t / leg.dur, 0, 1))
		if leg.t >= leg.dur then
			self.path += 1
			local to = PATH[self.path]
			self.leg = nil
			if to then
				self:_Go(to, Config.Rise.Speed)
			end
		end
	end
	if self.mode == "Come" and not self.dropped then
		-- (R108) along the ceiling to the lift, and down through the flood as the doors come together
		local shut = shutting()
		if shut and not self.rush then
			self.rush = true
			self.path = #PATH
			self:_Go(PATH[#PATH], 34)
		end
		if not self.leg and self.path > #PATH then
			self.waits = (self.waits or 0) + dt
			if shut or self.rush or self.waits > 6 then
				self.dropped = true
				self.model:SetAttribute("F2DropAt", workspace:GetServerTimeNow())
			end
		end
	end
	for _, p in self.floor:_Crew() do
		local r = rootOf(p)
		-- (inside the lift you are out of his reach: he stops at the sill)
		if r and r.Position.Z < -8.5 and (flat(r.Position) - self.pos).Magnitude < Config.Rise.Reach and p:GetAttribute("EHMartyKillAt") == nil then
			self:Kill(p)
			return
		end
	end
end

-- (R107, Ryan: 'make him jump on you and do the scare') HE HAS YOU: you go over backwards with him on top, his hands come down either side of your head, and he
-- looks at you (Utilities.MartyF2Client, pin). PIN seconds of that, then the shared catch. In the water, or with nowhere to fall, it is the old catch at once
function M.Pin(self: Marty, p: any, from: Vector3)
	local r = rootOf(p)
	if self.mode == "Kill" or self.mode == "Pin" or not r then
		return
	end
	if r.Position.Y - 3 < FLOOR - 1 or p:GetAttribute("EHInVent") ~= nil then
		self:Kill(p)
		return
	end
	local dir = flat(r.Position - from)
	dir = dir.Magnitude > 0.2 and dir.Unit or -flat(r.CFrame.LookVector).Unit
	self.jump, self.pounce = nil, nil
	local stood = r.CFrame
	local feet = Vector3.new(r.Position.X, FLOOR, r.Position.Z)
	self.pinned = { p = p, r = r, stood = stood }
	self.model:SetAttribute("F2PinUserId", p.UserId)
	self.model:SetAttribute("F2PinP", feet)
	self.model:SetAttribute("F2PinDir", dir)
	self.model:SetAttribute("F2PinAt", workspace:GetServerTimeNow())
	self:_Mode("Pin")
	r.Anchored = true
	-- what the others see: you go down on your back
	task.spawn(function()
		local lying = CFrame.fromMatrix(feet + dir * 1.5 + Vector3.new(0, 0.8, 0), dir:Cross(-Vector3.yAxis), dir, -Vector3.yAxis)
		local t = 0
		while t < 0.2 and self.mode == "Pin" and r.Parent do
			t += task.wait()
			local u = math.clamp(t / 0.2, 0, 1)
			r.CFrame = stood:Lerp(lying, u * u)
		end
	end)
	task.delay(PIN, function()
		self.pinned = nil
		if self.stopped then
			if r.Parent then
				r.CFrame, r.Anchored = stood, false
			end
			return
		end
		if p.Parent and r.Parent and rootOf(p) == r then
			self:Kill(p, H.PinDown, stood) -- (R109: the others do not see you jump back onto your feet)
		else
			if r.Parent then
				r.CFrame, r.Anchored = stood, false
			end
			self:_End()
		end
	end)
end

function M.LiftBusy(self: Marty): boolean
	return self.mode == "Kill"
end

function M.Kill(self: Marty, p: any, seconds: number?, stood: CFrame?)
	local r = rootOf(p)
	if self.mode == "Kill" or not r then
		return
	end
	local last = self.mode == "Come"
	self:_Dry(8)
	self.high, self.under = nil, nil
	self:_Mode("Kill")
	self.jump = nil
	local t0 = workspace:GetServerTimeNow()
	self.model:SetAttribute("F2KillLen", seconds)
	self.model:SetAttribute("F2KillUserId", p.UserId)
	p:SetAttribute("EHMartyKillAt", t0)
	r.Anchored = true
	self.held = stood and { r = r, stood = stood } or nil
	task.delay(seconds or KILL_SECONDS, function()
		self.held = nil
		if r.Parent then
			if stood then
				r.CFrame = stood
			end
			r.Anchored = false
		end
		local down = 0
		if not self.stopped and p.Parent then
			local ok, code = self.context.Damage({ targetUserId = p.UserId, sourceId = "MartyF2", damageType = "Attack", lethal = true, bypassDowned = false })
			if not ok then
				warn("[ElevatorHorror] Marty F2 catch not applied: " .. tostring(code))
			elseif code == "Downed" then
				down = Survival.DownedSeconds
			end
		end
		if p:GetAttribute("EHMartyKillAt") == t0 then
			p:SetAttribute("EHMartyKillAt", nil)
		end
		self.model:SetAttribute("F2KillUserId", nil)
		if self.stopped then
			return
		end
		self.quietUntil = os.clock() + math.max(H.After, down)
		self.huntAfter = os.clock() + math.max(H.Gap, down)
		self:_Mode("Away")
		if last then
			-- a friend has time to get them up; then he is back in the corridor's mouth
			task.delay(math.max(8, down), function()
				if not self.stopped and self.mode == "Away" then
					self:Come()
				end
			end)
		end
	end)
end

function M.Stop(self: Marty)
	self.stopped = true
	self.model:SetAttribute("F2Mode", "Away")
	local pinned = self.pinned or self.held
	if pinned and pinned.r.Parent then
		pinned.r.CFrame = pinned.stood
		pinned.r.Anchored = false
	end
	for _, p in game:GetService("Players"):GetPlayers() do
		if self.model:GetAttribute("F2KillUserId") == p.UserId then
			p:SetAttribute("EHMartyKillAt", nil)
			local r = rootOf(p)
			if r then
				r.Anchored = false
			end
		end
	end
end
return M
