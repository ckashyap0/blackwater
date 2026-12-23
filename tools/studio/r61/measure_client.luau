-- R61 frame-rate probe, client half. Playtest only: run with execute_luau in the Client datamodel, never saved in the place.
-- Follows workspace.BWMeasure (set by measure_server.luau), holds the camera there and samples the engine's own counters.
-- Results: ReplicatedStorage.BWMeasureOut (local StringValue, JSON lines).
local RunService = game:GetService('RunService')
local Http = game:GetService('HttpService')
local Stats = game:GetService('Stats')
local RS = game:GetService('ReplicatedStorage')
assert(RunService:IsStudio() and RunService:IsRunning(), 'playtest only')
RunService:UnbindFromRenderStep('BWMeasure')
local old = RS:FindFirstChild('BWMeasureOut')
if old then
	old:Destroy()
end
local out = Instance.new('StringValue')
out.Name = 'BWMeasureOut'
out.Parent = RS

local KEYS = {
	draw = 'SceneDrawcallCount',
	tris = 'SceneTriangleCount',
	shDraw = 'ShadowsDrawcallCount',
	shTris = 'ShadowsTriangleCount',
	cpu = 'RenderCPUFrameTime',
	gpu = 'RenderGPUFrameTime',
	beat = 'HeartbeatTime',
}
local cur, frames, sums = nil, {}, {}

local function lights(eye: CFrame)
	local on, shadowed, points = 0, 0, 0
	local env = workspace:FindFirstChild('Runtime') and workspace.Runtime:FindFirstChild('DescentEnvironment')
	if env then
		for _, l in env:GetDescendants() do
			if l:IsA('Light') and l.Enabled and l.Brightness > 0.02 then
				local p = l.Parent
				local at = p:IsA('Attachment') and p.WorldPosition or p:IsA('BasePart') and p.Position
				local range = (l :: any).Range
				if at then
					local d = at - eye.Position
					-- counts a lamp whose light can reach the view: in front, or near enough to spill in
					if d.Magnitude < range or (d.Magnitude < 160 and d:Dot(eye.LookVector) > -range) then
						on += 1
						if l.Shadows then
							shadowed += 1
							if l:IsA('PointLight') then
								points += 1
							end
						end
					end
				end
			end
		end
	end
	return on, shadowed, points
end

local function finish()
	local n = #frames
	if not cur or n < 2 then
		return
	end
	table.sort(frames)
	local total = 0
	for _, f in frames do
		total += f
	end
	local on, sh, pt = lights(cur.cf)
	local rec = {
		floor = cur.floor,
		spot = cur.spot,
		kind = cur.kind,
		n = n,
		fps = n / total,
		med = frames[math.ceil(n / 2)] * 1000,
		p99 = frames[math.max(1, math.ceil(n * 0.99))] * 1000,
		lights = on,
		shadowLights = sh,
		pointShadows = pt,
		mem = Stats:GetTotalMemoryUsageMb(),
		tex = Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture),
		pos = { cur.cf.X, cur.cf.Y, cur.cf.Z },
		look = { cur.cf.LookVector.X, cur.cf.LookVector.Y, cur.cf.LookVector.Z },
	}
	for k in KEYS do
		rec[k] = (sums[k] or 0) / n
	end
	out.Value ..= Http:JSONEncode(rec) .. '\n'
end

RunService:BindToRenderStep('BWMeasure', Enum.RenderPriority.Last.Value + 50, function(dt)
	local raw = workspace:GetAttribute('BWMeasure')
	if not raw or raw == '' then
		if cur then
			finish()
			cur = nil
		end
		return
	end
	if not cur or cur.raw ~= raw then
		finish()
		local d = Http:JSONDecode(raw)
		local p = Vector3.new(d.p[1], d.p[2], d.p[3])
		cur = {
			raw = raw,
			floor = d.floor,
			spot = d.spot,
			kind = d.kind,
			cf = CFrame.lookAt(p, p + Vector3.new(d.l[1], d.l[2], d.l[3])),
			t0 = os.clock(),
			settle = d.settle,
		}
		frames, sums = {}, {}
	end
	local cam = workspace.CurrentCamera
	cam.CFrame = cur.cf
	if os.clock() - cur.t0 < cur.settle or cur.kind == 'move' then
		return
	end
	table.insert(frames, dt)
	for k, name in KEYS do
		sums[k] = (sums[k] or 0) + (Stats :: any)[name]
	end
end)
return 'client probe on'
