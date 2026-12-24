--!strict
-- F4Crew (R64, items A3, A4 and A13 of tasks/R56_floor4_action_plan.md): what the server knows about each player on
-- Floor 4 besides the jobs themselves.
--   * idle: hardly moved and held nothing for IDLE_SECONDS. One idle player must not hold up the crew.
--   * working: the job a player has a hand on, published as the player attribute EHL4Working (scares and room sound read
--     it), with EHL4Steps and EHL4StepAt for the machine jobs of F4Machines
--   * spots: where an idle player is put (the core room's four slots, or inside the lift)
-- Server only. It reads positions and holds the server already has; no client sends anything here.
local M = {}
M.IDLE_SECONDS = 30
M.IDLE_STUDS = 1
M.MOVE_DELAY = 5 -- s between the warning and the move
M.MOVE_COOLDOWN = 60 -- s before the same player can be moved again
M.MARTY_NEAR = 25 -- studs: nobody is moved into the lift with him this close
M.WORK_LINGER = 6 -- s after the last hold that the job still counts as being worked on
M.WORK_RANGE = 20

type Track = { at: Vector3, since: number, movedAt: number? }
type Work = { id: string, at: number, steps: number }
export type Crew = {
	_tracks: { [Player]: Track },
	_work: { [Player]: Work },
}

local Crew = {}
Crew.__index = Crew

function M.new(): any
	return setmetatable({
		_tracks = setmetatable({}, { __mode = 'k' }),
		_work = setmetatable({}, { __mode = 'k' }),
	}, Crew)
end

function M.RootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild('HumanoidRootPart')
	return if root and root:IsA('BasePart') then root else nil
end
-- on their feet: alive, not downed, with a body
function M.Standing(player: Player): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass('Humanoid')
	local life = player:GetAttribute('EHLifeState')
	return humanoid ~= nil and humanoid.Health > 0 and M.RootOf(player) ~= nil and (life == nil or life == 'Alive')
end
function M.Holding(player: Player): string?
	local id = player:GetAttribute('EHActiveInteraction')
	return if type(id) == 'string' and player:GetAttribute('EHInteractionState') == 'Holding' then id else nil
end
-- the Floor 4 job an interaction belongs to (BW4JobUpload, BW4Breaker3, BW4DialKnob2, BW4RadioKnob, BW4WireLead1 ...)
function M.JobOf(interactionId: string?): string?
	if type(interactionId) ~= 'string' then
		return nil
	end
	local window = string.match(interactionId, '^BW4Job(%a+)$')
	if window then
		return window
	end
	for prefix, id in { BW4Breaker = 'Breakers', BW4Dial = 'Dials', BW4Radio = 'Radio', BW4Wire = 'Wires' } do
		if string.sub(interactionId, 1, #prefix) == prefix then
			return id
		end
	end
	return nil
end

------------------------------------------------------------------ idle
-- busy: a hold, being caught, or a pause the floor asks for (the restart and its cut: everybody stands still then).
-- Any of them starts the count again.
function Crew:Watch(player: Player, now: number, pause: boolean?)
	local root = M.RootOf(player)
	local busy = pause == true or M.Holding(player) ~= nil or player:GetAttribute('EHMartyKillAt') ~= nil
	local track: Track? = self._tracks[player]
	if not root or not M.Standing(player) then
		self._tracks[player] = nil
		return
	end
	if not track then
		self._tracks[player] = { at = root.Position, since = now }
	elseif busy or (root.Position - track.at).Magnitude >= M.IDLE_STUDS then
		track.at, track.since = root.Position, now
	end
end
function Crew:IsIdle(player: Player, now: number): boolean
	local track: Track? = self._tracks[player]
	return track ~= nil and now - track.since >= M.IDLE_SECONDS
end
function Crew:CanMove(player: Player, now: number): boolean
	local track: Track? = self._tracks[player]
	return track ~= nil and (track.movedAt == nil or now - track.movedAt >= M.MOVE_COOLDOWN)
end

------------------------------------------------------------------ working
-- open: the job whose window this player has open, if any. alive: this job can still be worked on.
function Crew:Work(
	player: Player,
	open: string?,
	target: (string) -> BasePart?,
	alive: (string) -> boolean,
	now: number
)
	local id = open or M.JobOf(M.Holding(player))
	local work: Work? = self._work[player]
	if id and M.Standing(player) and alive(id) then
		self:_On(player, id, now)
		return
	end
	if not work then
		return
	end
	local root, part = M.RootOf(player), target(work.id)
	local far = root == nil or part == nil or (root.Position - part.Position).Magnitude > M.WORK_RANGE
	if now - work.at >= M.WORK_LINGER or far or not alive(work.id) or not M.Standing(player) then
		self:Rest(player)
	end
end
function Crew:_On(player: Player, id: string, now: number): Work
	local work: Work? = self._work[player]
	if work and work.id == id then
		work.at = now
		return work
	end
	local fresh: Work = { id = id, at = now, steps = 0 }
	self._work[player] = fresh
	player:SetAttribute('EHL4Steps', nil)
	player:SetAttribute('EHL4StepAt', nil)
	player:SetAttribute('EHL4Working', id)
	return fresh
end
-- one step of a machine job landed: how many this player has done on it, and when (server time). Ryan's job scare needs
-- both to know that somebody is in the middle of a job that has no window
function Crew:Landed(player: Player, id: string, now: number, stamp: number)
	local work = self:_On(player, id, now)
	work.steps += 1
	player:SetAttribute('EHL4Steps', work.steps)
	player:SetAttribute('EHL4StepAt', stamp)
end
function Crew:Rest(player: Player)
	self._work[player] = nil
	for _, name in { 'EHL4Steps', 'EHL4StepAt' } do
		if player:GetAttribute(name) ~= nil then
			player:SetAttribute(name, nil)
		end
	end
	if player:GetAttribute('EHL4Working') ~= nil then
		player:SetAttribute('EHL4Working', nil)
	end
end

------------------------------------------------------------------ spots
M.ROOM = 2 -- studs to the next player for a point to count as free
local function gap(at: Vector3, others: { Player }, who: Player): number
	local least = math.huge
	for _, other in others do
		local root = other ~= who and M.Standing(other) and M.RootOf(other)
		if root then
			least = math.min(least, Vector3.new(root.Position.X - at.X, 0, root.Position.Z - at.Z).Magnitude)
		end
	end
	return least
end
-- the first free one of these points with floor under it (only the floor given counts), as a frame to stand on. With
-- none free, the one with the most room: standing close beats leaving the whole crew waiting
function M.FreeSpot(points: { Vector3 }, ground: Instance, look: Vector3, who: Player, others: { Player }): CFrame?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { ground }
	params.RespectCanCollide = true
	local best: CFrame?, bestGap = nil, -1
	for _, point in points do
		local room = gap(point, others, who)
		if room > bestGap then
			local hit = workspace:Raycast(point, Vector3.new(0, -12, 0), params)
			if hit and hit.Normal.Y > 0.5 then
				local at = hit.Position + Vector3.new(0, 3, 0)
				best, bestGap = CFrame.lookAt(at, at + look), room
				if room >= M.ROOM then
					return best
				end
			end
		end
	end
	return best
end
function Crew:Place(player: Player, frame: CFrame, now: number): boolean
	local character, root = player.Character, M.RootOf(player)
	local humanoid = character and character:FindFirstChildOfClass('Humanoid')
	if not character or not root or not humanoid then
		return false
	end
	-- (nobody is left behind in a crawl duct: same three attributes as Level5Floor:_Regroup)
	for _, name in { 'EHInVent', 'EHVentAt', 'EHVentEnd' } do
		if player:GetAttribute(name) ~= nil then
			player:SetAttribute(name, nil)
		end
	end
	local feet = frame.Position - Vector3.new(0, 3, 0)
	local up = if humanoid.RigType == Enum.HumanoidRigType.R6 then 3 else humanoid.HipHeight + root.Size.Y / 2
	character:PivotTo(frame.Rotation + feet + Vector3.new(0, up, 0))
	root.AssemblyLinearVelocity = Vector3.zero
	self._tracks[player] = { at = root.Position, since = now, movedAt = now }
	return true
end

return M
