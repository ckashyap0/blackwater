--!strict
-- (R54) Moves the server decides and every screen draws for itself. A tween or a per-frame CFrame written on the server
-- arrives in network steps and looks choppy, so the server only stamps the end pose and each client plays the way there.
--   Move(part, to, seconds)  a lever, key, needle or wheel (Sine in-out). The server's own copy is put at `to` just after,
--                            which also covers late joiners.
--   Pose(part)               where the part is headed: use it instead of part.CFrame when one move builds on another.
--   Hold / Release           a player lifted by the neck and dropped (Floor 4 catch).
local CollectionService = game:GetService('CollectionService')
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local TweenService = game:GetService('TweenService')

local TAG = 'BWMove'
local SETTLE = 0.2 -- the server waits this much longer than the move, so its copy never lands on a screen still moving
local LIFT = 0.3
local DROP = 8 / 60

export type Hold = { a: CFrame, b: CFrame, ground: CFrame, pullAt: number, dropAt: number }

local M = { DROP = DROP }

---------------------------------------------------------------- server
local pending: { [BasePart]: { to: CFrame } } = {}

function M.Pose(part: BasePart): CFrame
	local p = pending[part]
	return if p then p.to else part.CFrame
end

function M.Move(part: BasePart, to: CFrame, seconds: number)
	local token = { to = to }
	pending[part] = token
	part:SetAttribute('BWMoveTo', to)
	part:SetAttribute('BWMoveSeconds', seconds)
	part:SetAttribute('BWMoveAt', workspace:GetServerTimeNow()) -- (last: this is what clients listen to)
	CollectionService:AddTag(part, TAG)
	task.delay(seconds + SETTLE, function()
		if pending[part] == token then
			pending[part] = nil
			if part.Parent then
				part.CFrame = to
			end
		end
	end)
end

function M.Hold(player: Player, h: Hold)
	player:SetAttribute('BWHoldA', h.a)
	player:SetAttribute('BWHoldB', h.b)
	player:SetAttribute('BWHoldGround', h.ground)
	player:SetAttribute('BWHoldPullAt', h.pullAt)
	player:SetAttribute('BWHoldDropAt', h.dropAt)
end

function M.Release(player: Player)
	for _, k in { 'BWHoldA', 'BWHoldB', 'BWHoldGround', 'BWHoldPullAt', 'BWHoldDropAt' } do
		player:SetAttribute(k, nil)
	end
end

---------------------------------------------------------------- client
local started = false

local function smooth(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

function M.Start()
	if started or not RunService:IsClient() then
		return
	end
	started = true
	local moves: { [BasePart]: { from: CFrame, to: CFrame, t0: number, seconds: number } } = {}
	local watched: { [Instance]: RBXScriptConnection } = {}

	local function begin(part: BasePart)
		local to, seconds, at =
			part:GetAttribute('BWMoveTo'), part:GetAttribute('BWMoveSeconds'), part:GetAttribute('BWMoveAt')
		if typeof(to) ~= 'CFrame' or type(seconds) ~= 'number' or type(at) ~= 'number' then
			return
		end
		-- every screen ends the move when the server does, however late the news came: a full-length move started late
		-- would still be drawing when the server's end pose lands, and pull the part back
		local left = at + seconds - workspace:GetServerTimeNow()
		if left <= 0 then
			moves[part] = nil
			if left > -SETTLE then
				part.CFrame = to
			end
			return -- (older than that: the server's copy is already there)
		end
		moves[part] = { from = part.CFrame, to = to, t0 = os.clock(), seconds = math.min(left, seconds) }
	end
	local function watch(inst: Instance)
		if watched[inst] or not inst:IsA('BasePart') then
			return
		end
		watched[inst] = inst:GetAttributeChangedSignal('BWMoveAt'):Connect(function()
			begin(inst)
		end)
		begin(inst)
	end
	CollectionService:GetInstanceAddedSignal(TAG):Connect(watch)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(inst)
		local c = watched[inst]
		if c then
			c:Disconnect()
			watched[inst] = nil
		end
		moves[inst :: BasePart] = nil
	end)
	for _, inst in CollectionService:GetTagged(TAG) do
		watch(inst)
	end

	local lifts: { [Player]: { at: number, from: Vector3, u0: number } } = {}
	local function held(p: Player)
		local at = p:GetAttribute('EHMartyHeldAt')
		local a, b, ground = p:GetAttribute('BWHoldA'), p:GetAttribute('BWHoldB'), p:GetAttribute('BWHoldGround')
		local pullAt, dropAt = p:GetAttribute('BWHoldPullAt'), p:GetAttribute('BWHoldDropAt')
		local root = p.Character and p.Character:FindFirstChild('HumanoidRootPart')
		if
			type(at) ~= 'number'
			or typeof(a) ~= 'CFrame'
			or typeof(b) ~= 'CFrame'
			or typeof(ground) ~= 'CFrame'
			or type(pullAt) ~= 'number'
			or type(dropAt) ~= 'number'
			or not root
			or not root:IsA('BasePart')
		then
			lifts[p] = nil
			return
		end
		local t = workspace:GetServerTimeNow() - at
		local lift = lifts[p]
		if not lift or lift.at ~= at then
			-- (the news arrives a moment late: the rise starts from where they are on this screen, not part-way up)
			lift = { at = at, from = root.Position, u0 = math.clamp(t / LIFT, 0, 0.9) }
			lifts[p] = lift
		end
		local pos: Vector3
		if t < LIFT then
			pos = lift.from:Lerp(a.Position, smooth((t / LIFT - lift.u0) / (1 - lift.u0)))
		elseif t < pullAt then
			pos = a.Position + Vector3.new(0, math.noise(t * 6, 1) * 0.01, 0) -- held still, only a faint tremor
		elseif t < dropAt then
			pos = a.Position:Lerp(b.Position, smooth((t - pullAt) / LIFT))
				+ Vector3.new(0, math.noise(t * 6, 2) * 0.008, 0)
		else
			local u = math.clamp((t - dropAt) / DROP, 0, 1)
			pos = b.Position:Lerp(ground.Position, u * u)
		end
		root.CFrame = CFrame.new(pos) * a.Rotation
	end

	-- before the camera, so a view riding on a moved body is never a frame behind it
	RunService:BindToRenderStep('BWClientMotion', Enum.RenderPriority.Camera.Value - 5, function()
		local now = os.clock()
		for part, m in moves do
			if not part.Parent then
				moves[part] = nil
				continue
			end
			local u = math.min((now - m.t0) / m.seconds, 1)
			part.CFrame = m.from:Lerp(m.to, TweenService:GetValue(u, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
			if u >= 1 then
				moves[part] = nil
			end
		end
		for _, p in Players:GetPlayers() do
			if p:GetAttribute('EHMartyHeldAt') ~= nil then
				held(p)
			elseif lifts[p] then
				lifts[p] = nil
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		lifts[p] = nil
	end)
end

return M
