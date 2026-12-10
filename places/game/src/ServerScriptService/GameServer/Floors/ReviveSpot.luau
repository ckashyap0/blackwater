--!nonstrict
-- REVIVE SPOT (Dec 4 c, Ryan: 'make respawn modular ... revive in the SAME area, wait in black until Marty is far
-- away'). Works for any floor: it only reads what every floor model already publishes.
--   * the current floor = the DescentEnvironment child with an EncounterId (TaskActive first)
--   * threats = any floor model's MartyPos + MartyState (or ThreatPos + ThreatState); calm states never count
--   * checkpoints = the floor's 'Checkpoints' folder (invisible parts, edit by hand in BlackwaterAuthoring.LevelN),
--     plus a ReviveCheckpoint CFrame attribute if the floor sets one
-- Choose(deathCF, alive) yields until a spot is safe and returns a CFrame to stand the player up at.
local M = {}
M.SAFE = 45 -- studs from every threat
M.FALLBACK = 30
M.SETTLE = 0.75 -- the spot must stay safe this long
M.MIN_BLACK = 1.2
M.MAX_WAIT = 12
M.HARD = 25
local CALM = { Hidden = true, Done = true, Vanish = true, Idle = true, Gate = true }

local function env()
	local rt = workspace:FindFirstChild('Runtime')
	return rt and rt:FindFirstChild('DescentEnvironment')
end

function M.Floor()
	local e = env()
	if not e then
		return nil
	end
	local best
	for _, m in e:GetChildren() do
		if m:GetAttribute('EncounterId') ~= nil then
			if m:GetAttribute('TaskActive') == true then
				return m
			end
			best = best or m
		end
	end
	return best
end

local function params(floor)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = {}
	for _, p in game:GetService('Players'):GetPlayers() do
		if p.Character then
			table.insert(ex, p.Character)
		end
	end
	-- (not floor: vents, Marty's own markers/colliders, things lying about, other actors)
	for _, n in { 'Ventilation', 'MartyMarkers', 'MartyF4' } do
		local v = floor and floor:FindFirstChild(n)
		if v then
			table.insert(ex, v)
		end
	end
	local rt = workspace:FindFirstChild('Runtime')
	for _, n in { 'DroppedItems', 'Actors' } do
		local v = rt and rt:FindFirstChild(n)
		if v then
			table.insert(ex, v)
		end
	end
	rp.FilterDescendantsInstances = ex
	rp.RespectCanCollide = true
	return rp
end

local function onFloor(hit, floor)
	if not hit then
		return false
	end
	if floor and hit:IsDescendantOf(floor) then
		return true
	end
	-- the lift cabin travels with you: it counts too (DescentEnvironment.Elevator / Runtime.Elevator)
	local e = env()
	local rt = workspace:FindFirstChild('Runtime')
	for _, lift in { e and e:FindFirstChild('Elevator'), rt and rt:FindFirstChild('Elevator') } do
		if lift and hit:IsDescendantOf(lift) then
			return true
		end
	end
	-- anything else that is not part of ANOTHER floor (a stray prop left in the world) is fine to stand on
	if e then
		for _, m in e:GetChildren() do
			if m ~= floor and m:GetAttribute('EncounterId') ~= nil and hit:IsDescendantOf(m) then
				return false
			end
		end
	end
	return not hit:IsDescendantOf(workspace:FindFirstChild('BlackwaterAuthoring') or workspace.Terrain)
end

-- is there solid floor of THIS floor under pos, and room for a body? -> the standing position (root height)
function M.Validate(pos, floor)
	floor = floor or M.Floor()
	local rp = params(floor)
	local hit = workspace:Raycast(pos + Vector3.new(0, 2.5, 0), Vector3.new(0, -14, 0), rp)
	if not hit or not onFloor(hit.Instance, floor) then
		return nil
	end
	local ground = hit.Position
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = rp.FilterDescendantsInstances
	op.RespectCanCollide = true
	local box = workspace:GetPartBoundsInBox(CFrame.new(ground + Vector3.new(0, 2.6, 0)), Vector3.new(2.2, 4.6, 2.2), op)
	if #box > 0 then
		return nil
	end
	return ground + Vector3.new(0, 3, 0)
end

function M.Threats()
	local out = {}
	local e = env()
	if not e then
		return out
	end
	for _, m in e:GetChildren() do
		local pos = m:GetAttribute('MartyPos') or m:GetAttribute('ThreatPos')
		local st = m:GetAttribute('MartyState') or m:GetAttribute('ThreatState')
		if typeof(pos) == 'Vector3' and st ~= nil and not CALM[st] then
			table.insert(out, pos)
		end
	end
	return out
end

function M.Checkpoints(floor)
	local out = {}
	if not floor then
		return out
	end
	local f = floor:FindFirstChild('Checkpoints')
	if f then
		for _, c in f:GetChildren() do
			if c:IsA('BasePart') then
				table.insert(out, c.CFrame)
			end
		end
	end
	local cp = floor:GetAttribute('ReviveCheckpoint')
	if typeof(cp) == 'CFrame' then
		table.insert(out, cp)
	end
	return out
end

local function clearance(pos, threats)
	local d = math.huge
	for _, t in threats do
		d = math.min(d, (Vector3.new(t.X, pos.Y, t.Z) - pos).Magnitude)
	end
	return d
end

-- face the most open way (keeps the given facing if 12+ studs are clear)
function M.Face(pos, look, floor)
	local rp = params(floor)
	local function open(dir)
		local h = workspace:Raycast(pos, dir * 30, rp)
		return h and h.Distance or 30
	end
	if look and look.Magnitude > 0.1 then
		look = Vector3.new(look.X, 0, look.Z).Unit
		if open(look) >= 12 then
			return CFrame.lookAt(pos, pos + look)
		end
	end
	local best, bd = Vector3.new(0, 0, -1), -1
	for i = 0, 7 do
		local a = i * math.pi / 4
		local d = Vector3.new(math.sin(a), 0, math.cos(a))
		local o = open(d)
		if o > bd then
			best, bd = d, o
		end
	end
	return CFrame.lookAt(pos, pos + best)
end

-- the ordered candidate list: where you fell, then checkpoints nearest to it, then the lift landing
function M.Candidates(deathPos, floor)
	local out = {}
	if deathPos then
		local v = M.Validate(deathPos, floor)
		if v then
			table.insert(out, { pos = v, kind = 'Here' })
		end
	end
	local cps = M.Checkpoints(floor)
	if deathPos then
		table.sort(cps, function(a, b)
			return (a.Position - deathPos).Magnitude < (b.Position - deathPos).Magnitude
		end)
	end
	for _, cf in cps do
		local v = M.Validate(cf.Position, floor)
		if v then
			table.insert(out, { pos = v, kind = 'Checkpoint', look = cf.LookVector })
		end
	end
	return out
end

-- yields. alive() -> false aborts (player left / the death is over). Returns CFrame or nil
function M.Choose(deathCF, alive, fallback)
	local t0 = os.clock()
	local floor = M.Floor()
	local deathPos = deathCF and deathCF.Position
	local look = deathCF and deathCF.LookVector
	local cands = M.Candidates(deathPos, floor)
	if #cands == 0 then
		return fallback
	end
	local safeSince
	while true do
		if alive and not alive() then
			return nil
		end
		local th = M.Threats()
		local el = os.clock() - t0
		local first = cands[1]
		if clearance(first.pos, th) >= M.SAFE then
			safeSince = safeSince or os.clock()
		else
			safeSince = nil
		end
		if safeSince and os.clock() - safeSince >= M.SETTLE and el >= M.MIN_BLACK then
			return M.Face(first.pos, first.look or look, floor), first.kind
		end
		if el >= M.MAX_WAIT then
			local bestC, bestD = nil, -1
			for _, c in cands do
				local d = clearance(c.pos, th)
				if d >= M.SAFE then
					return M.Face(c.pos, c.look or look, floor), c.kind
				end
				if d > bestD then
					bestC, bestD = c, d
				end
			end
			if bestC and (bestD >= M.FALLBACK or el >= M.HARD) then
				return M.Face(bestC.pos, bestC.look or look, floor), bestC.kind
			end
		end
		task.wait(0.25)
	end
end

return M
