-- R61 frame-rate probe, server half. Playtest only (execute_luau, Server datamodel), never saved in the place.
-- workspace.BWMeasureJob = {"mode":"scan"} looks round every job on the current floor;
-- {"mode":"read","spots":[{name,p,l}],"seconds":20} takes each spot twice. Progress: workspace.BWMeasureState.
local RunService = game:GetService('RunService')
local Http = game:GetService('HttpService')
local Players = game:GetService('Players')
assert(RunService:IsStudio() and RunService:IsRunning(), 'playtest only')
local job = Http:JSONDecode(workspace:GetAttribute('BWMeasureJob'))
local player = Players:GetPlayers()[1]
local env = workspace.Runtime.DescentEnvironment
local floor, id
for _, m in env:GetChildren() do
	if m:GetAttribute('EncounterId') then
		floor, id = m, m:GetAttribute('EncounterId')
	end
end
floor = floor or env:FindFirstChild('SurfaceYard')
id = job.floor or id or 'Yard'

local focus = workspace:FindFirstChild('BWMeasureFocus') or Instance.new('Part')
focus.Name = 'BWMeasureFocus'
focus.Anchored, focus.CanCollide, focus.CanQuery, focus.CanTouch, focus.Transparency = true, false, false, false, 1
focus.Size = Vector3.one
focus.Parent = workspace
player.ReplicationFocus = focus

local function show(p: Vector3, l: Vector3, spot: string, kind: string, settle: number)
	workspace:SetAttribute(
		'BWMeasure',
		Http:JSONEncode({
			floor = id,
			spot = spot,
			kind = kind,
			settle = settle,
			p = { p.X, p.Y, p.Z },
			l = { l.X, l.Y, l.Z },
		})
	)
end
local function moveTo(p: Vector3, l: Vector3, spot: string)
	focus.CFrame = CFrame.new(p)
	show(p, l, spot, 'move', 0)
	pcall(function()
		player:RequestStreamAroundAsync(p, 6)
	end)
	task.wait(2.5)
end

-- standing places beside the floor's named parts: floor under them, head room, at least 14 studs apart
local function places()
	local found, params = {}, RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { floor }
	for _, d in floor:GetDescendants() do
		if #found >= 14 then
			break
		end
		if d:IsA('BasePart') and d:GetAttribute('Ref') then
			for a = 0, 3 do
				local from = d.Position + CFrame.Angles(0, a * math.pi / 2, 0).LookVector * 6 + Vector3.new(0, 2, 0)
				local hit = workspace:Raycast(from, Vector3.new(0, -14, 0), params)
				if hit and hit.Normal.Y > 0.8 then
					local eye = hit.Position + Vector3.new(0, 5, 0)
					local clear = #workspace:GetPartBoundsInRadius(eye, 0.8) == 0
					for _, f in found do
						if (f.p - eye).Magnitude < 14 then
							clear = false
						end
					end
					if clear then
						table.insert(found, { p = eye, name = tostring(d:GetAttribute('Ref')) })
						break
					end
				end
			end
		end
	end
	return found
end

-- scan these standing places instead: {name, {x, y, z}}
local function given(list)
	local found = {}
	for _, s in list do
		table.insert(found, { name = s[1], p = Vector3.new(table.unpack(s[2])) })
	end
	return found
end

workspace:SetAttribute('BWMeasureState', 'running')
task.spawn(function()
	local ok, err = pcall(function()
		if job.mode == 'scan' then
			for _, s in if job.at then given(job.at) else places() do
				moveTo(s.p, Vector3.zAxis, s.name)
				for a = 0, 7 do
					local look = CFrame.Angles(0, a * math.pi / 4, 0).LookVector
					show(s.p, look, s.name .. '@' .. a * 45, 'scan', 0.15)
					task.wait(0.4)
				end
			end
		elseif job.mode == 'toggle' then
			-- the hall look off, on, off, on ... at each spot, in one playtest
			for _, s in job.spots do
				local p, l = Vector3.new(table.unpack(s.p)), Vector3.new(table.unpack(s.l))
				moveTo(p, l, s.name)
				for i = 1, 8 do
					local on = i % 2 == 0
					workspace:SetAttribute('BWHallLook', on)
					show(p, l, s.name .. (if on then ' ON' else ' OFF') .. i, 'read', 4)
					task.wait((job.seconds or 10) + 4)
				end
			end
			workspace:SetAttribute('BWHallLook', nil)
		else
			for _ = 1, 2 do
				for _, s in job.spots do
					local p, l = Vector3.new(table.unpack(s.p)), Vector3.new(table.unpack(s.l))
					moveTo(p, l, s.name)
					show(p, l, s.name, 'read', 2)
					task.wait((job.seconds or 20) + 2)
				end
			end
		end
	end)
	workspace:SetAttribute('BWMeasure', '')
	workspace:SetAttribute('BWMeasureState', ok and 'done' or 'error: ' .. tostring(err))
end)
return id
