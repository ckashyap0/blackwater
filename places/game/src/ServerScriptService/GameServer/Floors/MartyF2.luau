--!strict
-- MARTY ON FLOOR 2 (R101): the one in the reflection. Server only; Utilities.MartyF2Client draws him.
-- He walks the mirrored tank under the drained floor, along the lines of water pans (never through a column). He hears
-- feet: moving close over him for Slack seconds is a catch. Stand still and he waits under you, then walks away.
-- Published on the floor model: F2From, F2To (Vector3, in-game, y = 0), F2At, F2Dur (the leg he is on), F2Mode
-- ('Away' | 'Walk' | 'Wait' | 'Rise' | 'Come' | 'Kill'), F2KillUserId. Rise = he stands in the black water behind the rail, a little
-- nearer with every turn of the flood door's wheel (F2Near 0..1).
local Config = require(game.ReplicatedStorage.Game.Shared.Config.Level2)
local Survival = require(game.ReplicatedStorage.Game.Shared.Config.SurvivalConfig)
local W = Config.Walker
local KILL_SECONDS = 4.5 -- the length of the catch on the caught player's screen (Utilities.MartyCatch)
local XS = { -120, -96, -72, -48, -24, 0, 24, 48, 72, 96, 120 }
local ZS = { -88, -112, -136, -160, -184, -208, -232, -256, -280 }
-- he can be seen only in the pans (18 studs wide, one round every crossing of XS and ZS): under the dry strips he neither
-- waits nor takes anybody
local function inPan(p: Vector3): boolean
	return math.abs((p.X + 12) % 24 - 12) < 7.5 and math.abs((p.Z + 100) % 24 - 12) < 7.5
end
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

function M.new(floor: any, model: Model, context: any, rng: Random): Marty
	local self = setmetatable({
		floor = floor,
		model = model,
		context = context,
		rng = rng,
		mode = "Away",
		cell = { 6, 9 },
		pos = Vector3.new(0, 0, -280),
		walked = 0, -- seconds the crew has been on the tank floor with him allowed
		near = setmetatable({}, { __mode = "k" }) :: any,
		awayUntil = 0,
		leaveUntil = 0,
		stopped = false,
	}, M)
	self:_Mode("Away")
	return self
end

function M._Mode(self: Marty, mode: string)
	self.mode = mode
	self.model:SetAttribute("F2Mode", mode)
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

-- the crew members he can have: standing, on the tank floor, out of the side rooms
function M._Prey(self: Marty): { any }
	local list = {}
	for _, p in self.floor:_Crew() do
		local r = rootOf(p)
		if r and p:GetAttribute("EHMartyKillAt") == nil then
			local q = r.Position
			if math.abs(q.X) < 151.5 and q.Z < -64 and q.Z > -315.5 and q.Y < 8 then
				table.insert(list, { p = p, pos = flat(q), v = flat(r.AssemblyLinearVelocity).Magnitude })
			end
		end
	end
	return list
end

function M._Next(self: Marty, prey: { any })
	local best, bestD = nil :: any, math.huge
	for _, e in prey do
		local d = (e.pos - self.pos).Magnitude - (if e.v > 2 then 14 else 0)
		if d < bestD then
			best, bestD = e, d
		end
	end
	local leaving = os.clock() < self.leaveUntil
	local options = {}
	for _, s in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		local i, j = self.cell[1] + s[1], self.cell[2] + s[2]
		if XS[i] and ZS[j] then
			local at = Vector3.new(XS[i], 0, ZS[j])
			local score = self.rng:NextNumber(0, 9)
			if best then
				score += (best.pos - at).Magnitude * (if leaving then -1 else 1)
			end
			table.insert(options, { i = i, j = j, at = at, score = score })
		end
	end
	table.sort(options, function(a, b)
		return a.score < b.score
	end)
	local pick = options[1]
	self.cell = { pick.i, pick.j }
	local hurry = best ~= nil and best.v > 2 and (best.pos - self.pos).Magnitude < W.Hear and not leaving
	self:_Go(pick.at, if hurry then W.Hurry else W.Walk)
	self:_Mode("Walk")
end

function M.Step(self: Marty, dt: number)
	if self.stopped or self.mode == "Kill" then
		return
	end
	if self.mode == "Rise" or self.mode == "Come" then
		self:_Last(dt)
		return
	end
	local prey = self:_Prey()
	if not self.allowed then
		if self.mode ~= "Away" then
			self:_Mode("Away")
		end
		return
	end
	if #prey > 0 then
		self.walked += dt
	end
	if self.walked < W.First or os.clock() < self.awayUntil then
		if self.mode ~= "Away" then
			self:_Mode("Away")
		end
		return
	end
	if self.mode == "Away" then -- he starts in the corner furthest from everybody
		local far, farD = { 6, 9 }, -1 -- (never further than he can walk to in ten seconds)
		for i in XS do
			for j in ZS do
				local d = math.huge
				for _, e in prey do
					d = math.min(d, (e.pos - Vector3.new(XS[i], 0, ZS[j])).Magnitude)
				end
				if d < math.huge and d > farD and d < 95 then
					far, farD = { i, j }, d
				end
			end
		end
		self.cell = far
		self.pos = Vector3.new(XS[far[1]], 0, ZS[far[2]])
		self:_Next(prey)
	end
	local leg = self.leg
	if self.mode == "Walk" and leg then
		leg.t += dt
		self.pos = leg.from:Lerp(leg.to, math.clamp(leg.t / leg.dur, 0, 1))
	end
	-- who is over him
	local shown = inPan(self.pos)
	local over = nil :: any
	for _, e in prey do
		local d = (e.pos - self.pos).Magnitude
		if d < W.Reach + 5 and (over == nil or d < over.d) then
			over = { d = d, p = e.p, v = e.v }
		end
		local n = self.near[e.p] or 0
		if shown and d < W.Reach and e.v > 2.5 and self.walked > W.Grace and os.clock() > self.leaveUntil - W.Leave + 2 then
			n += dt
		else
			n = math.max(0, n - dt * 2)
		end
		self.near[e.p] = n
		if n >= W.Slack then
			self:Kill(e.p)
			return
		end
	end
	if self.mode == "Wait" then
		self.waited += dt
		if self.waited >= W.Linger then
			self.leaveUntil = os.clock() + W.Leave
			self:_Next(prey)
		end
	elseif over and shown and os.clock() > self.leaveUntil and (over.d < 5.5 or over.d < 9 and leg and leg.t > leg.dur * 0.9) then
		self.waited = 0
		self.leg = nil
		self:_Go(self.pos, 1)
		self:_Mode("Wait")
	elseif not leg or leg.t >= leg.dur then
		self:_Next(prey)
	end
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
	table.clear(self.near)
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
		self.awayUntil = os.clock() + math.max(W.After, down)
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
