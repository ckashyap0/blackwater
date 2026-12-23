--!strict
-- FLOOR 4 SCARE PLANNER (Dec 23, Ryan: 'when he scares from the door it should be on the server so everyone sees it at
-- the same exact time'; 'it shouldn't just be Marty's shadow, and pace his scares'). Server.
-- It draws the run's scares once, decides WHEN each may happen, picks the version and stamps a start time a moment ahead:
--   floor  'F4Armed'  "id:kind,..."  what may happen now. A screen that is in the right place and looking asks for it
--                                    (RemoteEvent Network.F4ScareReady, id only; everything is checked again here)
--   floor  'F4Scare'  JSON {n,id,kind,at,seed,...}  play this, from this server time. Every screen, same clock.
--   player 'F4ScareMe'  the same for a personal one (behind you)
--   floor  'F4Feed'   'marty' | 'empty'  what the camera screen in Monitoring shows this run
-- Drawing: Utilities.MartyF4Scares (and MartyPeek for the peeks). Nothing here moves, turns or hurts a player.
-- A RUN: door (keycard) -> 45-75 s of nothing -> a sign -> a sighting -> a sign -> the strong one (behind you) once three
-- jobs are done -> nothing at all until the restart -> at most one peek while it runs. Never two within MIN_GAP.
-- Marty is seen 3-4 times a run (door, one of crossing/peek, behind you, camera or core peek). At most ONE of them is a
-- shadow or a black shape, at most ONE is only the build-up. The signs are never him.
local ENABLED = true
local LEAD = 0.25 -- s between the stamp and the first frame of it (long enough to reach every screen)
local FIRST_QUIET = 30 -- s after the floor starts: nothing
local QUIET = { 45, 75 } -- s of nothing after each one (waiting for the right moment comes on top)
local MIN_GAP = 30
local STRONG_AT = 3 -- jobs done
local DOOR_READY, DOOR_WAIT = 0.7, 40 -- s after the keycard: the door is far enough open / nobody looked, drop it
local SIGN_WAIT, OPEN_WAIT = 25, 40 -- s a card waits for its moment before another takes its place
local FAKE_CHANCE, DARK_CHANCE = 0.4, 0.45
local PRINTS = { -- authored spots: {start, direction}
	{ Vector3.new(-46, -130, -67), Vector3.xAxis },
	{ Vector3.new(44, -130, -61), -Vector3.xAxis },
	{ Vector3.new(-50, -130, -131), Vector3.xAxis },
	{ Vector3.new(50, -130, -125), -Vector3.xAxis },
	{ Vector3.new(-64, -130, -80), -Vector3.zAxis },
	{ Vector3.new(64, -130, -112), Vector3.zAxis },
}
local AUTH = Vector3.new(-80, -127.5, -64) -- Checkpoint2_ServerDoor as authored (the floor plays higher)
local HALL_Z = { HallA = -64, HallB = -128 }

local HttpService = game:GetService('HttpService')
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local STUDIO = RunService:IsStudio()
local rng = Random.new()

type Run = {
	floor: Model,
	born: number,
	n: number,
	armed: { [string]: string },
	plan: { [string]: string },
	signs: { string },
	signUntil: number,
	nextAt: number,
	last: number,
	lastFor: { [Player]: number },
	behindDone: { [Player]: boolean },
	doorState: string,
	signsSince: number,
	openDone: boolean,
	openAt: number?,
	strongAt: number?,
	hushed: boolean,
	coreDone: boolean,
	info: { pos: Vector3, n: Vector3, top: number, h: number }?,
	shift: Vector3,
	force: string?,
}
local run: Run? = nil
local seenDoors: { [Player]: { [string]: boolean } } = {}

local function now(): number
	return workspace:GetServerTimeNow()
end
local function between(r: { number }): number
	return rng:NextNumber(r[1], r[2])
end
local function rootOf(p: Player): BasePart?
	local c = p.Character
	local r = c and c:FindFirstChild('HumanoidRootPart')
	return if r and r:IsA('BasePart') then r else nil
end
local function standing(r: Run): { Player }
	local out = {}
	for _, p in Players:GetPlayers() do
		local root = rootOf(p)
		local h = p.Character and p.Character:FindFirstChildOfClass('Humanoid')
		local life = p:GetAttribute('EHLifeState')
		if
			root
			and h
			and h.Health > 0
			and (life == nil or life == 'Alive')
			and (root.Position - r.floor:GetPivot().Position).Magnitude < 400
		then
			table.insert(out, p)
		end
	end
	return out
end
local function sees(p: Player, at: Vector3): boolean
	local root = rootOf(p)
	if not root then
		return false
	end
	local ex: { Instance } = {}
	for _, q in Players:GetPlayers() do
		if q.Character then
			table.insert(ex, q.Character)
		end
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = ex
	rp.RespectCanCollide = true
	local eye = root.Position + Vector3.new(0, 1.6, 0)
	return workspace:Raycast(eye, at - eye, rp) == nil
end
local function anySees(r: Run, points: { Vector3 }): boolean
	for _, p in standing(r) do
		for _, at in points do
			if sees(p, at) then
				return true
			end
		end
	end
	return false
end
local function arr(v: Vector3): { number }
	return { math.round(v.X * 100) / 100, math.round(v.Y * 100) / 100, math.round(v.Z * 100) / 100 }
end
local function publish(r: Run)
	local list = {}
	for id, kind in r.armed do
		table.insert(list, id .. ':' .. kind)
	end
	table.sort(list)
	local s = table.concat(list, ',')
	if r.floor:GetAttribute('F4Armed') ~= s then
		r.floor:SetAttribute('F4Armed', s)
	end
end
local function disarm(r: Run)
	table.clear(r.armed)
	publish(r)
end
local function stamp(r: Run, id: string, kind: string, extra: { [string]: any }?, who: Player?)
	r.n += 1
	local ev: { [string]: any } = extra or {}
	ev.n = r.n
	ev.id = id
	ev.kind = kind
	ev.at = now() + LEAD
	ev.seed = rng:NextInteger(1, 1000000)
	local s = HttpService:JSONEncode(ev)
	if who then
		who:SetAttribute('F4ScareMe', s)
		r.lastFor[who] = now()
	else
		r.floor:SetAttribute('F4Scare', s)
		r.last = now()
		r.nextAt = now() + between(QUIET)
	end
	if STUDIO then
		r.floor:SetAttribute(
			'F4ScareLog',
			(r.floor:GetAttribute('F4ScareLog') or '') .. string.format('%d %s:%s | ', now() - r.born, id, kind)
		)
	end
end

------------------------------------------------------------------ the draw
local function draw(r: Run)
	local plan = r.plan
	-- the crew's first time at this door is always the head that comes down
	local first = false
	for _, p in Players:GetPlayers() do
		if not (seenDoors[p] and seenDoors[p].drop) then
			first = true
		end
	end
	plan.door = 'drop'
	plan.open = ({ 'cross', 'peek_SupervisorDoor', 'peek_LockerDoor' })[rng:NextInteger(1, 3)]
	plan.openKind = if plan.open == 'cross' then 'walk' else ({ 'lean', 'lean', 'low' })[rng:NextInteger(1, 3)]
	plan.behind = 'turn'
	local slots = if first then { 'open', 'behind' } else { 'door', 'open', 'behind' }
	local fake = rng:NextNumber() < FAKE_CHANCE and table.remove(slots, rng:NextInteger(1, #slots)) or nil
	local dark = rng:NextNumber() < DARK_CHANCE and slots[rng:NextInteger(1, #slots)] or nil
	if fake == 'door' then
		plan.door = 'empty'
	elseif fake == 'open' then
		plan.openKind = if plan.open == 'cross' then 'steps' else 'none'
	elseif fake == 'behind' then
		plan.behind = 'breath'
	end
	if dark == 'door' then
		plan.door = if rng:NextNumber() < 0.5 then 'tall' else 'back'
	elseif dark == 'open' then
		plan.openKind = if plan.open == 'cross' then 'stand' else 'shape'
	elseif dark == 'behind' then
		plan.behind = 'shadow'
	end
	-- the last one: the camera screen or the core peek, never both (always one of them if another was only a build-up)
	local extra = fake ~= nil or rng:NextNumber() < 0.5
	local feed = rng:NextNumber() < 0.5
	plan.core = if extra and not feed then 'lean' else 'off'
	r.floor:SetAttribute('F4Feed', if extra and feed then 'marty' else 'empty')
	local signs = { 'lights', 'phone', 'prints', 'chair', 'knock', 'steps' }
	if plan.openKind == 'steps' then
		table.remove(signs)
	end
	for i = #signs, 2, -1 do
		local j = rng:NextInteger(1, i)
		signs[i], signs[j] = signs[j], signs[i]
	end
	r.signs = signs
	r.force = nil -- (Studio: a forced draw is laid over the new one)
	if STUDIO then
		r.floor:SetAttribute('F4Plan', HttpService:JSONEncode(plan) .. ' ' .. table.concat(signs, ','))
	end
end

local function begin(floor: Model): Run
	local shift = Vector3.zero
	local cp = floor:FindFirstChild('Checkpoints')
	local c2 = cp and cp:FindFirstChild('Checkpoint2_ServerDoor')
	if c2 and c2:IsA('BasePart') then
		shift = c2.Position - AUTH
	end
	local r: Run = {
		floor = floor,
		born = now(),
		n = 0,
		armed = {},
		plan = {},
		signs = {},
		signUntil = 0,
		nextAt = math.huge,
		last = -math.huge,
		lastFor = {},
		behindDone = {},
		doorState = 'shut',
		signsSince = 0,
		openDone = false,
		openAt = nil,
		strongAt = nil,
		hushed = false,
		coreDone = false,
		info = nil,
		shift = shift,
		force = nil,
	}
	-- the doorway, measured while the door is still shut
	local door = floor:FindFirstChild('ServerDoor', true)
	if door and door:IsA('Model') then
		local cf, size = door:GetBoundingBox()
		local n = if size.X < size.Z then cf.RightVector else cf.LookVector
		r.info = {
			pos = cf.Position,
			n = Vector3.new(n.X, 0, n.Z).Unit,
			top = cf.Position.Y + size.Y / 2,
			h = size.Y,
		}
	end
	for _, p in Players:GetPlayers() do
		p:SetAttribute('F4ScareMe', nil)
	end
	draw(r)
	publish(r)
	return r
end

------------------------------------------------------------------ may it happen, and stamping it
local function martyAbout(r: Run): boolean
	local st = r.floor:GetAttribute('MartyState')
	return st ~= nil and st ~= 'Hidden' and st ~= 'Gone'
end
local function gapOk(r: Run, who: Player?): boolean
	local t = now()
	if t - r.last < MIN_GAP then
		return false
	end
	if who then
		return t - (r.lastFor[who] or -math.huge) >= MIN_GAP
	end
	for _, at in r.lastFor do
		if t - at < MIN_GAP then
			return false
		end
	end
	return true
end
local function crossing(r: Run, p: Player): (Vector3?, Vector3?)
	local root = rootOf(p)
	local mf = r.floor:FindFirstChild('MartyF4')
	local list = mf and mf:FindFirstChild('Crossings')
	if not root or not list then
		return nil, nil
	end
	for _, c in list:GetChildren() do
		local to = c:GetAttribute('To')
		if c:IsA('BasePart') and typeof(to) == 'Vector3' then
			local from = c.Position
			local b = Vector3.new(to.X, from.Y, to.Z)
			local mid = (from + b) / 2
			local dx = math.abs(root.Position.X - mid.X)
			if math.abs(root.Position.Z - mid.Z) < 7 and dx > 24 and dx < 84 then
				return from, b
			end
		end
	end
	return nil, nil
end
-- a sign has played: it is never drawn again this run
local function signDone(r: Run, id: string)
	local i = table.find(r.signs, id)
	if i then
		table.remove(r.signs, i)
	end
	r.signsSince += 1
	r.signUntil = 0
end
-- true = stamped
local function fire(r: Run, id: string, p: Player): boolean
	local kind = r.armed[id]
	local root = rootOf(p)
	if not kind or not root or martyAbout(r) or p:GetAttribute('EHCinematic') or not table.find(standing(r), p) then
		return false
	end
	if id == 'door' then
		local info = r.info
		local opened = r.floor:GetAttribute('ServerDoorOpenAt')
		if not info or type(opened) ~= 'number' or now() - opened < DOOR_READY or now() - r.born < FIRST_QUIET then
			return false
		end
		local d = (root.Position - info.pos):Dot(info.n)
		local side = if d >= 0 then 1 else -1
		if math.abs(d) < 1.4 or (root.Position - info.pos).Magnitude > 46 then
			return false
		end
		for _, q in standing(r) do -- (nobody may already be under him)
			local qr = rootOf(q)
			if qr and (qr.Position - info.pos).Magnitude < 12 and (qr.Position - info.pos):Dot(info.n) * side < 1 then
				return false
			end
		end
		r.doorState = 'done'
		stamp(r, 'door', kind, { p = arr(info.pos), d = arr(info.n), side = side, top = info.top, h = info.h })
	elseif id == 'behind' then
		if r.behindDone[p] or not gapOk(r, p) then
			return false
		end
		r.behindDone[p] = true
		stamp(r, 'behind', kind, nil, p)
		return true -- (stays armed: each of the crew can get their own, once)
	elseif not gapOk(r) then
		return false
	elseif id == 'cross' then
		local from, to = crossing(r, p)
		if not from or not to then
			return false
		end
		if kind ~= 'steps' then
			local up = Vector3.new(0, 4.5, 0)
			if anySees(r, if kind == 'walk' then { from + up, to + up } else {}) then
				return false
			end
			for _, q in standing(r) do -- (nobody close to where he walks)
				local qr = rootOf(q)
				if qr and (qr.Position - (from + to) / 2).Magnitude < 20 then
					return false
				end
			end
		end
		r.openDone = true
		stamp(r, 'cross', kind, { a = arr(from), b = arr(to), l = arr(root.Position + Vector3.new(0, 1.6, 0)) })
	elseif id:sub(1, 5) == 'peek_' then
		local mf = r.floor:FindFirstChild('MartyF4')
		local peeks = mf and mf:FindFirstChild('Peeks')
		local m = peeks and peeks:FindFirstChild('P' .. id:sub(2))
		if not m or not m:IsA('BasePart') then
			return false
		end
		local dist = (root.Position - m.Position).Magnitude
		if dist > 56 or dist < 8 then
			return false
		end
		-- (a teammate on his side of the wall would see him standing there: not now)
		local at = m.Position - m.CFrame.RightVector * 1.2
		if kind ~= 'none' and anySees(r, { at + Vector3.new(0, 6.3, 0), at + Vector3.new(0, 4, 0) }) then
			return false
		end
		if id == 'peek_HallBDoor' then
			r.coreDone = true
		else
			r.openDone = true
		end
		stamp(r, id, kind)
	elseif id == 'lights' then
		local lx = root.CFrame.LookVector.X
		for hall, z in HALL_Z do
			if math.abs(root.Position.Z - z - r.shift.Z) < 7 and math.abs(lx) > 0.6 then
				stamp(r, 'lights', hall, { x = root.Position.X, dir = if lx > 0 then 1 else -1 })
				signDone(r, 'lights')
				disarm(r)
				return true
			end
		end
		return false
	elseif id == 'knock' then
		stamp(r, 'knock', kind)
		signDone(r, 'knock')
	else
		return false
	end
	disarm(r)
	return true
end

------------------------------------------------------------------ signs the server can start by itself
local function startSign(r: Run, id: string): boolean
	local crew = standing(r)
	if #crew == 0 or not gapOk(r) or martyAbout(r) then
		return false
	end
	if id == 'phone' then
		local dress = r.floor:FindFirstChild('Dressing')
		local list = {}
		if dress then
			for _, d in dress:GetDescendants() do
				if d:IsA('Model') and (d.Name == 'WallTelephone' or d.Name == 'F4DeskPhone') then
					local near = math.huge
					for _, p in crew do
						local root = rootOf(p)
						if root then
							near = math.min(near, (root.Position - d:GetPivot().Position).Magnitude)
						end
					end
					if near > 14 and near < 48 then
						table.insert(list, d:GetPivot().Position)
					end
				end
			end
		end
		if #list == 0 then
			return false
		end
		stamp(r, 'phone', 'ring', { p = arr(list[rng:NextInteger(1, #list)]) })
		return true
	elseif id == 'prints' then
		local order = table.clone(PRINTS)
		rng:Shuffle(order)
		for _, s in order do
			local a = s[1] + r.shift
			local b = a + s[2] * 14
			local far = true
			for _, p in crew do
				local root = rootOf(p)
				if root and (root.Position - (a + b) / 2).Magnitude < 20 then
					far = false
				end
			end
			local up = Vector3.new(0, 0.6, 0)
			if far and not anySees(r, { a + up, (a + b) / 2 + up, b + up }) then
				stamp(r, 'prints', 'stop', { a = arr(a), d = arr(s[2]) })
				return true
			end
		end
	elseif id == 'steps' then
		for _, p in crew do
			local from, to = crossing(r, p)
			if from and to then
				stamp(r, 'cross', 'steps', { a = arr(from), b = arr(to), l = arr(from) })
				return true
			end
		end
	elseif id == 'chair' then
		stamp(r, 'chair', if rng:NextNumber() < 0.5 then 'face' else 'wall')
		return true
	end
	return false
end

------------------------------------------------------------------ four times a second
local function jobsDone(floor: Model): number
	local s = floor:GetAttribute('JobsDone')
	if type(s) ~= 'string' or s == '' then
		return 0
	end
	return #string.split(s, ',')
end
local function studioForce(r: Run)
	-- (Studio only) workspace attribute BWF4Force='door=tall,behind=turn,open=cross,openKind=walk,core=lean' changes the draw;
	-- BWF4Now='phone' starts a sign at once, or arms 'cross:walk' / 'lights:any' / 'behind:turn' at once
	local f = workspace:GetAttribute('BWF4Force')
	if type(f) == 'string' and f ~= r.force then
		r.force = f
		for k, v in f:gmatch('(%w+)=([%w_]+)') do
			r.plan[k] = v
		end
	end
	local go = workspace:GetAttribute('BWF4Now')
	if type(go) == 'string' then
		workspace:SetAttribute('BWF4Now', nil)
		r.last = -math.huge
		table.clear(r.lastFor)
		table.clear(r.behindDone)
		local id, kind = go:match('^([%w_]+):(%w+)$')
		if id and kind then
			r.armed[id] = kind
			r.signUntil = now() + 120
			r.nextAt = now() + 120
			publish(r)
		else
			r.floor:SetAttribute('F4NowResult', tostring(startSign(r, go)))
		end
	end
end
local function step(r: Run)
	local floor = r.floor
	local t = now()
	if STUDIO then
		studioForce(r)
	end
	local opened = floor:GetAttribute('ServerDoorOpenAt')
	-- the restart: one peek at most, well after it has begun, never while the real one is about
	local started = floor:GetAttribute('RebootStartedAt')
	if type(floor:GetAttribute('BlackoutAt')) == 'number' then
		local want = r.plan.core ~= 'off'
			and not r.coreDone
			and type(started) == 'number'
			and t - started > 6
			and floor:GetAttribute('PowerBackAt') == nil
			and (tonumber(floor:GetAttribute('RebootProgress')) or 0) < 80
			and not martyAbout(r)
		if want and not r.armed.peek_HallBDoor then
			disarm(r)
			r.armed.peek_HallBDoor = r.plan.core
			publish(r)
		elseif not want and next(r.armed) then
			disarm(r)
		end
		return
	end
	if type(opened) ~= 'number' or floor:GetAttribute('Stage') ~= 'Jobs' then
		return
	end
	if r.doorState == 'shut' then
		r.doorState = 'open'
		r.armed.door = r.plan.door
		publish(r)
		return
	elseif r.doorState == 'open' then
		if t - opened > DOOR_WAIT then
			r.doorState = 'done'
			disarm(r)
			r.nextAt = t + between(QUIET) * 0.5
		end
		return
	end
	local done = jobsDone(floor)
	-- four jobs done: the building goes quiet, and nothing more is started but what is already waiting
	if done >= 4 and not r.hushed and t - r.last > 6 then
		r.hushed = true
		floor:SetAttribute('F4HushAt', t)
	end
	if r.strongAt then
		-- (nobody has stood still for it: the sighting that was not used may come instead)
		if done >= 4 and t - r.strongAt > 25 and not r.openDone and next(r.behindDone) == nil and not r.armed[r.plan.open] then
			r.armed[r.plan.open] = r.plan.openKind
			publish(r)
		end
		return
	end
	if t < r.nextAt and not (done >= 4 and t - r.last >= MIN_GAP) then
		return
	end
	if done >= STRONG_AT then
		r.strongAt = t
		disarm(r)
		r.armed.behind = r.plan.behind
		publish(r)
		return
	end
	if not r.openDone and r.signsSince >= 1 then
		if not r.openAt then
			r.openAt = t
			disarm(r)
			r.armed[r.plan.open] = r.plan.openKind
			publish(r)
		elseif t - r.openAt > OPEN_WAIT and r.plan.open ~= 'cross' and not r.armed.cross then
			-- (they never went by that door: the crossing may do it instead)
			r.armed.cross = ({ lean = 'walk', low = 'walk', shape = 'stand', none = 'steps' })[r.plan.openKind] or 'walk'
			publish(r)
		end
		return
	end
	local id = r.signs[1]
	if not id then
		r.signsSince = 1
		return
	end
	if r.signUntil < t - 1 then
		r.signUntil = t + SIGN_WAIT
		if id == 'lights' or id == 'knock' then
			r.armed[id] = if id == 'lights' then 'any' elseif rng:NextNumber() < 0.5 then 'inside' else 'swing'
			publish(r)
		end
	end
	if startSign(r, id) then
		signDone(r, id)
		disarm(r)
	elseif t >= r.signUntil then
		table.insert(r.signs, table.remove(r.signs, 1) :: string) -- (its moment did not come: the next one)
		r.signUntil = 0
		disarm(r)
	end
end

------------------------------------------------------------------ run
if ENABLED then
	local network = game:GetService('ReplicatedStorage'):WaitForChild('Game'):WaitForChild('Network')
	local remote = Instance.new('RemoteEvent')
	remote.Name = 'F4ScareReady'
	remote.Parent = network
	local lastAsk: { [Player]: number } = {}
	remote.OnServerEvent:Connect(function(p: Player, id: any, seen: any)
		if type(id) ~= 'string' or #id > 24 or os.clock() - (lastAsk[p] or 0) < 0.1 then
			return
		end
		lastAsk[p] = os.clock()
		if id == 'hello' then
			-- which door versions this player has had this session ("drop,tall"); only used to choose a version
			if type(seen) == 'string' and #seen < 60 then
				local t: { [string]: boolean } = {}
				for _, k in string.split(seen, ',') do
					t[k] = true
				end
				seenDoors[p] = t
				local r = run
				if r and r.doorState == 'shut' then
					draw(r)
				end
			end
			return
		end
		local r = run
		if r and r.floor.Parent and r.armed[id] then
			local ok, err = pcall(fire, r, id, p)
			if not ok then
				warn('[F4ScareSync] ' .. id .. ': ' .. tostring(err))
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		lastAsk[p] = nil
		seenDoors[p] = nil
		local r = run
		if r then
			r.lastFor[p] = nil
			r.behindDone[p] = nil
		end
	end)
	while true do
		task.wait(0.25)
		local rt = workspace:FindFirstChild('Runtime')
		local env = rt and rt:FindFirstChild('DescentEnvironment')
		local floor: Model? = nil
		if env then
			for _, x in env:GetChildren() do
				if x:IsA('Model') and x:GetAttribute('EncounterId') == 'Level4' then
					floor = x
				end
			end
		end
		if not floor then
			run = nil
		else
			local r = run
			if not r or r.floor ~= floor then
				r = begin(floor)
				run = r
			end
			local ok, err = pcall(step, r :: Run)
			if not ok then
				warn('[F4ScareSync] ' .. tostring(err))
			end
		end
	end
end
