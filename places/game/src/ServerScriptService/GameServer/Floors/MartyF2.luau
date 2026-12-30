--!strict
-- MARTY ON FLOOR 2 (R104, Ryan: 'his scares are stupid, I can just freely do it'). Server only; Utilities.MartyF2Client draws him.
-- A HUNT: he goes under the water and bursts up out of three pools, each one closer to you (Mole). Out of the last he leaps and
-- runs you down on all fours (Hunt): faster than your walk, a little slower than your sprint, over the baffle walls, wide on
-- corners. He gives up after Seconds, or when nobody is left on the tank floor: then he is into the nearest pool (Dive). At the
-- door of a side room he throws himself against the frame first (Slam). Floors ask for one with WantHunt; he comes when it is time.
-- A SCARE (Scare): a set piece that every client plays (Utilities.F2Scares). Nobody is hurt by one.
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
local DOORS = { Vector3.new(148, FLOOR, -160), Vector3.new(0, FLOOR, -311) }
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
		if r and p:GetAttribute("EHMartyKillAt") == nil then
			local q = r.Position
			if math.abs(q.X) < 151.5 and q.Z < -53 and q.Z > -315.5 and q.Y < 9.5 then
				table.insert(list, { p = p, root = r, pos = Vector3.new(q.X, FLOOR, q.Z) })
			end
		end
	end
	return list
end

function M.WantHunt(self: Marty)
	self.wants = math.min(self.wants + 1, 2)
end
function M.Busy(self: Marty): boolean
	return self.mode ~= "Away" or os.clock() < self.scareUntil
end
-- a set piece for everybody. false = not now (now = it belongs to a job: it does not wait for the quiet after a hunt)
function M.Scare(self: Marty, id: string, at: Vector3, seconds: number?, who: number?, now: boolean?): boolean
	if self.stopped or self:Busy() or (os.clock() < self.quietUntil and not now) then
		return false
	end
	self.scareUntil = os.clock() + (seconds or 5) + 2.5
	self.model:SetAttribute("F2Scare", id)
	self.model:SetAttribute("F2ScareP", at)
	self.model:SetAttribute("F2ScareWho", who)
	self.model:SetAttribute("F2ScareLen", (seconds or 5) + 2)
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
function M.StartHunt(self: Marty)
	self.hunts += 1
	self.wants = math.max(0, self.wants - 1)
	self.pop = 0
	self.popAt, self.pool = nil, nil
	self.popNext = 0.2
	self.t = 0
	self.model:SetAttribute("F2MoleAt", workspace:GetServerTimeNow())
	self:_Mode("Mole")
end
function M._End(self: Marty)
	self.quietUntil = os.clock() + 9
	self.huntAfter = os.clock() + H.Gap
	self.jump = nil
	self:_Mode("Away")
end

function M.Step(self: Marty, dt: number)
	if self.stopped or self.mode == "Kill" then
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
		self.heading, self.seen, self.toDoor, self.jump = nil, nil, nil, nil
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

function M._Hunt(self: Marty, prey: { any }, dt: number)
	if self.t < H.Leap then
		return -- (the leap out of the water: the client draws it where he is)
	end
	local e = self:_Nearest(prey, self.pos)
	if e then
		self.seen = e.pos
	end
	local over = self.t > H.Seconds + H.Leap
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
	local to = self.toDoor or e.pos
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
	if e and d.Magnitude < H.Reach and math.abs(e.root.Position.Y - 3 - self.pos.Y) < 4 and not walled(self.pos, e.pos) then
		self:Kill(e.p)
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

-- back into the water: the nearest pool that lies ahead of him
function M._Dive(self: Marty)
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
	self.path = 1
	self:_Go(PATH[1], Config.Rise.Speed)
	self:_Mode("Come")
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
	for _, p in self.floor:_Crew() do
		local r = rootOf(p)
		-- (inside the lift you are out of his reach: he stops at the sill)
		if r and r.Position.Z < -8.5 and (flat(r.Position) - self.pos).Magnitude < Config.Rise.Reach and p:GetAttribute("EHMartyKillAt") == nil then
			self:Kill(p)
			return
		end
	end
end

function M.LiftBusy(self: Marty): boolean
	return self.mode == "Kill"
end

function M.Kill(self: Marty, p: any)
	local r = rootOf(p)
	if self.mode == "Kill" or not r then
		return
	end
	local last = self.mode == "Come"
	self:_Mode("Kill")
	self.jump = nil
	local t0 = workspace:GetServerTimeNow()
	self.model:SetAttribute("F2KillUserId", p.UserId)
	p:SetAttribute("EHMartyKillAt", t0)
	r.Anchored = true
	task.delay(KILL_SECONDS, function()
		if r.Parent then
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
