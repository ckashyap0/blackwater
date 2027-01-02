--!nonstrict
-- GLIDE, the client half (server: Floors.Glide). Plays every player's path from their EHGlide attribute: the body moves
-- smoothly, your view turns with it, closet doors swing open and shut, a table's canvas lifts, a ladder is climbed rung by
-- rung (Roblox's own climb animation, the character's own Animate script). Presentation only. Started by MartyF3Client.
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local HttpService = game:GetService('HttpService')
local CollectionService = game:GetService('CollectionService')
local Debris = game:GetService('Debris')
local Shared = game.ReplicatedStorage.Game.Shared
local Config = require(Shared.Config.Level3)
local me = Players.LocalPlayer
local M = {}
local SWING, OPEN_AT, SHUT_AT = 82, .34, .66 -- degrees; when the doors are open and start to shut (0..1 of the move)

local function smooth(u) u = math.clamp(u, 0, 1) return u * u * (3 - 2 * u) end
-- (R85) starts and stops with no jerk at all: the way a hand or a head really moves
local function smoother(u) u = math.clamp(u, 0, 1) return u * u * u * (u * (u * 6 - 15) + 10) end
local function turn(a, b, u) return a + math.atan2(math.sin(b - a), math.cos(b - a)) * u end
local function sound(key, at, vol, speed)
	local id = Config.Sounds[key]
	if not id then return end
	local p = Instance.new('Attachment')
	p.WorldPosition = at
	p.Parent = workspace.Terrain
	local s = Instance.new('Sound')
	s.SoundId = id s.Volume = vol s.PlaybackSpeed = speed * (.96 + math.random() * .08) s.RollOffMaxDistance = 60 s.Parent = p
	s:Play()
	Debris:AddItem(p, 3)
end
-- a spot's moving parts: door leaves (attribute Leaf = -1 / 1, pivot on the hinge) or a canvas (Leaf = 0)
local function leaves(id)
	for _, m in CollectionService:GetTagged('BWHideSpot') do
		if m:GetAttribute('HideId') == id and m:IsDescendantOf(workspace) then
			local t = {}
			for _, d in m:GetDescendants() do
				local side = d:IsA('BasePart') and d:GetAttribute('Leaf')
				if type(side) == 'number' then
					local rest = d:GetAttribute('LeafRest')
					if typeof(rest) ~= 'CFrame' then rest = d:GetPivot() d:SetAttribute('LeafRest', rest) end
					table.insert(t, { d = d, side = side, rest = rest })
				end
			end
			return t
		end
	end
	return {}
end
local function swing(list, k)
	for _, e in list do
		if e.d.Parent then e.d:PivotTo(e.rest * (e.side == 0 and CFrame.Angles(math.rad(26 * k), 0, 0) or CFrame.Angles(0, math.rad(SWING * k) * e.side, 0))) end
	end
end
local active = {}
local function finish(p)
	local g = active[p]
	if not g then return end
	active[p] = nil
	swing(g.leaves, 0)
	if g.track then g.track:Stop(.2) end
	if g.root.Parent and g.root.Anchored then g.root.CFrame = g.last end
end
local function begin(p, text)
	local ok, d = pcall(HttpService.JSONDecode, HttpService, text)
	if not ok or type(d) ~= 'table' or type(d.p) ~= 'table' or #d.p < 2 then return end
	local char = p.Character
	local root = char and char:FindFirstChild('HumanoidRootPart')
	if not root or workspace:GetServerTimeNow() - d.t > d.d then return end
	finish(p)
	local pts = {}
	for i, q in d.p do pts[i] = { v = Vector3.new(q[1], q[2], q[3]), y = q[4] } end
	local z = pts[#pts]
	local g = { p = p, root = root, k = d.k, t0 = os.clock(), d = math.max(d.d, .1), pts = pts, leaves = d.id and leaves(d.id) or {}, step = -1,
		last = CFrame.new(z.v) * CFrame.Angles(0, z.y, 0) }
	-- the ladder: where each leg of the path begins, by length
	local len = { 0 }
	for i = 2, #pts do len[i] = len[i - 1] + (pts[i].v - pts[i - 1].v).Magnitude end
	g.len = len
	if d.k == 'ladder' and p == me then
		local a = char:FindFirstChild('Animate')
		local c = a and a:FindFirstChild('climb')
		local anim = c and c:FindFirstChildWhichIsA('Animation')
		local h = char:FindFirstChildOfClass('Humanoid')
		local an = h and h:FindFirstChildOfClass('Animator')
		if anim and an then
			local okT, track = pcall(an.LoadAnimation, an, anim)
			if okT then g.track = track track.Priority = Enum.AnimationPriority.Action track.Looped = true track:Play(.15) end
		end
	end
	local N = require(Shared.Utilities.MartyNoise)
	if d.k == 'slideout' then
		-- (R85, Ryan: 'a different sfx for exiting a table underneath') getting up: your clothes, a hand on the floor, and then a boot (in step)
		N.Cloth(root.Position - Vector3.new(0, 1.4, 0), 1.15, 1.05)
		task.delay(.12, N.Palm, root.Position - Vector3.new(0, 2, 0), .55, 1)
	elseif d.k == 'slide' then
		-- (R75) no door to creak: work clothes over concrete, and a hand going down
		N.Drag(root.Position - Vector3.new(0, 2, 0), .9, 1.35)
		sound('crawl', root.Position - Vector3.new(0, 2, 0), .8, 1.25)
	elseif d.k ~= 'ladder' then sound('creak', root.Position, .35, d.k == 'leave' and 1.45 or 1.7) task.delay(.1, N.Cloth, root.Position, .5, 1.1) end
	active[p] = g
end
local function step(g, dt)
	local u = (os.clock() - g.t0) / g.d
	if u >= 1 or not g.root.Parent then finish(g.p) return end
	local pts, v, yaw = g.pts, nil, nil
	if g.k == 'ladder' then
		-- (R78, Ryan: 'the ladder animation a tad slower and much, much smoother') one line with no corners in it: every point is the middle
		-- of a stretch of the path round it, so you swing on, climb and step off in one move. No sideways bob
		local len = g.len
		local total = len[#len]
		local e = math.clamp(u, 0, 1)
		e = .25 * e + .75 * e * e * e * (e * (e * 6 - 15) + 10) -- (a slow start and end, and an even climb between them)
		local s = total * e
		local function on(d)
			d = math.clamp(d, 0, total)
			local i = 2
			while i < #pts and d > len[i] do i += 1 end
			return pts[i - 1].v:Lerp(pts[i].v, math.clamp((d - len[i - 1]) / math.max(len[i] - len[i - 1], .01), 0, 1))
		end
		local w = math.min(2.6, s, total - s) -- (the stretch closes at both ends, so it starts and stops exactly where it should)
		local sum = Vector3.zero
		for n = -4, 4 do sum += on(s + w * n / 4) end
		v = sum / 9
		yaw = turn(pts[1].y, pts[2].y, smooth(u * 3.2))
		local rung = math.floor(v.Y / 2)
		if rung ~= g.step then if g.step ~= -1 then sound('clunk', v, .13, 1.7) end g.step = rung end
	elseif g.k == 'slide' or g.k == 'slideout' then
		-- (R75) THE SLIDE. In: two quick steps' worth of speed, your weight drops at the edge, you go under leaning back and the floor
		-- slows you down. Out: the same, backwards, and up on your feet at the end
		local out = g.k == 'slideout'
		-- (R85) in: off at once, and a long soft stop. Out: no jerk at either end
		local e = out and smoother(u) or smoother(math.clamp(u, 0, 1) ^ .82)
		local a, b, c = pts[1].v, pts[2].v, pts[#pts].v
		v = a:Lerp(b, e):Lerp(b:Lerp(c, e), e)
		-- height on its own clock: down before the table's edge, up only once you are past it
		local h = out and smoother((u - .4) / .6) or smoother(u / .5)
		v = Vector3.new(v.X, a.Y + (c.Y - a.Y) * h, v.Z)
		yaw = turn(pts[1].y, pts[#pts].y, smoother(out and u or (u - .12) / .88))
		swing(g.leaves, math.sin(math.pi * math.clamp((u - .06) / .9, 0, 1)) ^ 2)
		local lean = math.sin(math.pi * math.clamp(u, 0, 1)) ^ 2
		g.tilt = CFrame.Angles(math.rad((out and -9 or 21) * lean), 0, math.rad((out and -4 or 8) * lean))
		g.nod = (out and 7 or -11) * lean
		if out and u > .74 and g.step ~= 1 then g.step = 1 require(Shared.Utilities.MartyNoise).Boot(v - Vector3.new(0, 2.6, 0), .55, 1.05, false, .12) end
	else
		-- (R85) the doors are on their way before you are, and shut behind you while you settle
		local e = smoother((u - .05) / .95)
		if #pts >= 3 then
			local a, b, c = pts[1].v, pts[2].v, pts[3].v
			v = a:Lerp(b, e):Lerp(b:Lerp(c, e), e)
		else v = pts[1].v:Lerp(pts[#pts].v, e) end
		yaw = turn(pts[1].y, pts[#pts].y, smoother((u - .1) / .9))
		swing(g.leaves, u < OPEN_AT and smoother(u / OPEN_AT) or 1 - smoother((u - SHUT_AT) / (1 - SHUT_AT)))
		g.nod = -3.5 * math.sin(math.pi * math.clamp(u, 0, 1)) ^ 2
		if u > .9 and g.step ~= 1 then g.step = 1 sound('clunk', v, .3, 1.35) end
	end
	g.root.CFrame = CFrame.new(v) * CFrame.Angles(0, yaw, 0) * (g.tilt or CFrame.identity)
	if g.p == me and g.k == 'ladder' then -- (Dec 27, Ryan: 'don't turn around instantly') your view eases to the rungs while you take hold, then it is yours
		local cam, t = workspace.CurrentCamera, os.clock() - g.t0
		if cam and t < 1 then
			local look = cam.CFrame.LookVector
			local flat = math.sqrt(look.X * look.X + look.Z * look.Z)
			local now = math.atan2(-look.X, -look.Z)
			local y = turn(now, pts[2].y, 1 - math.exp(-4.2 * smooth(t / .3) * math.min(dt or 1 / 60, .05)))
			cam.CFrame = CFrame.lookAlong(cam.CFrame.Position, Vector3.new(-math.sin(y) * flat, look.Y, -math.cos(y) * flat))
		end
	elseif g.p == me then -- your view turns with the body; you can still look up and down
		local cam = workspace.CurrentCamera
		if cam then
			local look = cam.CFrame.LookVector
			local flat = math.sqrt(look.X * look.X + look.Z * look.Z)
			local now = math.atan2(-look.X, -look.Z)
			-- (R85) it used to chase the body a share a frame, so it ran late and unevenly. Now it is one curve from where you were looking to where
			-- you end up, the same at any frame rate; what your own hand does with the mouse is added on top
			g.view0 = g.view0 or now
			g.hand = (g.hand or 0) + (g.viewed and math.atan2(math.sin(now - g.viewed), math.cos(now - g.viewed)) or 0)
			local y = turn(g.view0, pts[#pts].y, smoother(u)) + g.hand
			g.viewed = y
			local pitch = math.clamp(math.asin(math.clamp(look.Y, -1, 1)) + math.rad((g.nod or 0) - (g.nodded or 0)), -1.35, 1.35)
			g.nodded = g.nod or 0
			cam.CFrame = CFrame.lookAlong(cam.CFrame.Position, Vector3.new(-math.sin(y) * math.cos(pitch), math.sin(pitch), -math.cos(y) * math.cos(pitch)))
		end
	end
end
-- (R85) what the others see: somebody under a table is folded up under it, not standing through the top of it. Joints only, over whatever is playing
local FOLD = { LeftHip = 84, RightHip = 96, LeftKnee = -118, RightKnee = -104, LeftAnkle = 26, RightAnkle = 18, Waist = -20, Neck = 12, LeftShoulder = 30, RightShoulder = 38 }
local folded = {}
local function underTable(p)
	local id = p:GetAttribute('EHHiding')
	if not id then return false end
	for _, m in CollectionService:GetTagged('BWHideSpot') do if m:GetAttribute('HideId') == id then return m:GetAttribute('HideSpot') == 'Table' end end
	return false
end
local function fold(dt)
	for _, p in Players:GetPlayers() do
		local f = folded[p]
		if p ~= me and (f or p:GetAttribute('EHHiding')) then
			if not f then f = { k = 0 } folded[p] = f end
			if f.id ~= p:GetAttribute('EHHiding') then f.id = p:GetAttribute('EHHiding') f.on = underTable(p) end
			if f.char ~= p.Character then
				f.char = p.Character f.j = {}
				if f.char then for _, d in f.char:GetDescendants() do if FOLD[d.Name] and (d:IsA('Motor6D') or d:IsA('AnimationConstraint')) then table.insert(f.j, d) end end end
			end
			f.k = math.clamp(f.k + (f.on and dt or -dt) / .45, 0, 1)
			if f.k <= 0 and not f.on then folded[p] = nil
			else local k = smoother(f.k) for _, d in f.j do if d.Parent then d.Transform = d.Transform:Lerp(CFrame.Angles(math.rad(FOLD[d.Name]), 0, 0), k) end end end
		end
	end
end
function M.Start(scope)
	scope:Add(RunService.PreSimulation:Connect(fold))
	local conns = {}
	local function watch(p)
		conns[p] = p:GetAttributeChangedSignal('EHGlide'):Connect(function()
			local s = p:GetAttribute('EHGlide')
			if type(s) == 'string' then local ok, e = pcall(begin, p, s) if not ok then warn('[ElevatorHorror] glide: ' .. tostring(e)) end end
		end)
	end
	for _, p in Players:GetPlayers() do watch(p) end
	scope:Add(Players.PlayerAdded:Connect(watch))
	scope:Add(Players.PlayerRemoving:Connect(function(p) active[p] = nil folded[p] = nil if conns[p] then conns[p]:Disconnect() conns[p] = nil end end))
	RunService:BindToRenderStep('BWGlide', Enum.RenderPriority.Camera.Value - 1, function(dt)
		for p, g in active do
			if (p:GetAttribute("EHLifeState") or "Alive") ~= "Alive" then finish(p) else step(g, dt) end
		end
	end)
	scope:Add(function() RunService:UnbindFromRenderStep('BWGlide') for p in active do finish(p) end for _, c in conns do c:Disconnect() end end)
end
return M
