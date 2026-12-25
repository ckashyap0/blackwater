--!strict
-- R65 walk recorder (Client, Play). Reads only, except for its own time code on the screen.
-- Writes into ReplicatedStorage.R65Walk: lamps (once), rows (camera per frame), seen (what is in view, 5 times a second),
-- events (Enabled, Shadows, Brightness of every yard lamp) and state (level, shadow lamps, sky). Every line starts with the
-- frame number that is drawn as black and white squares at the top, so film and log can be laid together.
local RunService = game:GetService('RunService')
local player = game.Players.LocalPlayer
local yard = workspace.Runtime:FindFirstChild('SurfaceYard', true)
local old = game.ReplicatedStorage:FindFirstChild('R65Walk')
if old then
	old:Destroy()
end
pcall(function()
	RunService:UnbindFromRenderStep('R65WalkRec')
end)
local oldGui = player.PlayerGui:FindFirstChild('R65Code')
if oldGui then
	oldGui:Destroy()
end
local out = Instance.new('Folder')
out.Name = 'R65Walk'
out.Parent = game.ReplicatedStorage
local buffers: { [string]: { string } } = { rows = {}, seen = {}, events = {}, state = {} }
local parts: { [string]: number } = {}
local function put(name: string, text: string)
	local v = Instance.new('StringValue')
	parts[name] = (parts[name] or 0) + 1
	v.Name = string.format('%s_%03d', name, parts[name])
	v.Value = text
	v.Parent = out
end
local function flush()
	for name, lines in buffers do
		if #lines > 0 then
			put(name, table.concat(lines, '\n') .. '\n')
			table.clear(lines)
		end
	end
end

local BITS, CELL, LEFT = 14, 10, 300 -- clear of Roblox's own button in the corner
local gui = Instance.new('ScreenGui')
gui.Name = 'R65Code'
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10000
gui.ResetOnSpawn = false
local function square(at: UDim2, white: boolean): Frame
	local f = Instance.new('Frame')
	f.BorderSizePixel = 0
	f.Size = UDim2.fromOffset(CELL, CELL)
	f.Position = at
	f.BackgroundColor3 = if white then Color3.new(1, 1, 1) else Color3.new()
	f.Parent = gui
	return f
end
square(UDim2.fromOffset(LEFT, 0), true) -- corner marks: they show how the film is cut or scaled
square(UDim2.new(1, -CELL, 1, -CELL), true)
local cells: { Frame } = {}
for i = 1, BITS + 1 do
	cells[i] = square(UDim2.fromOffset(LEFT + CELL * i, 0), false)
end
gui.Parent = player.PlayerGui

type Lamp = { light: Light, at: Vector3, ground: Vector3?, model: Instance, base: number, low: boolean }
local lamps: { Lamp } = {}
local frame = 0
local function event(text: string)
	table.insert(buffers.events, frame .. ' ' .. text)
end
local listed: { string } = {}
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Exclude
for _, light in yard:GetDescendants() do
	local holder = light.Parent
	if light:IsA('Light') and holder then
		local at = if holder:IsA('Attachment')
			then holder.WorldPosition
			elseif holder:IsA('BasePart') then holder.Position
			else nil
		if at then
			local model = holder.Parent :: Instance
			ray.FilterDescendantsInstances = { model, player.Character :: Instance }
			local down = workspace:Raycast(at, Vector3.new(0, -40, 0), ray)
			local id = #lamps + 1
			local shown = holder:IsA('BasePart') and holder.Transparency < 0.9
			local mark = holder:GetAttribute('Flicker')
				or holder:GetAttribute('BlinkRate')
				or holder:GetAttribute('GateStatus')
			lamps[id] = {
				light = light,
				at = at,
				ground = down and down.Position,
				model = model,
				base = light.Brightness,
				low = false,
			}
			listed[id] = table.concat({
				tostring(id),
				light.ClassName,
				(light:GetFullName():gsub('^.*SurfaceYard%.', '')),
				string.format('%.2f,%.2f,%.2f', at.X, at.Y, at.Z),
				if down then string.format('%.2f', down.Position.Y) else '-',
				string.format('%.2f', light.Brightness),
				string.format('%.0f', light.Range),
				tostring(light.Enabled),
				tostring(shown),
				tostring(mark or '-'),
			}, '|')
			light:GetPropertyChangedSignal('Enabled'):Connect(function()
				event(id .. ' Enabled=' .. tostring(light.Enabled))
			end)
			light:GetPropertyChangedSignal('Shadows'):Connect(function()
				event(id .. ' Shadows=' .. tostring(light.Shadows))
			end)
			light:GetPropertyChangedSignal('Brightness'):Connect(function()
				local low = light.Brightness < lamps[id].base * 0.6
				if low ~= lamps[id].low then
					lamps[id].low = low
					event(string.format('%d Brightness=%.2f', id, light.Brightness))
				end
			end)
		end
	end
end
put('lamps', table.concat(listed, '\n'))

local function look(camera: Camera, eye: Vector3)
	local list: { string } = {}
	ray.FilterDescendantsInstances = { player.Character :: Instance }
	for id, lamp in lamps do
		local way = lamp.at - eye
		if way.Magnitude < 260 then
			local flags = ''
			local _, on = camera:WorldToViewportPoint(lamp.at)
			if on then
				local hit = workspace:Raycast(eye, way, ray)
				if not hit or hit.Instance:IsDescendantOf(lamp.model) then
					flags = 'L'
				end
			end
			local ground = lamp.ground
			if ground then
				local _, seen = camera:WorldToViewportPoint(ground)
				if seen then
					local hit = workspace:Raycast(eye, ground + Vector3.new(0, 0.3, 0) - eye, ray)
					if not hit or (hit.Position - ground).Magnitude < 2 then
						flags ..= 'G'
					end
				end
			end
			if flags ~= '' then
				table.insert(list, id .. flags)
			end
		end
	end
	table.insert(buffers.seen, frame .. ' ' .. table.concat(list, ' '))
end

local Lighting = game:GetService('Lighting')
local started, lastSeen, lastState, span, count = os.clock(), 0, 0, 0, 0
RunService:BindToRenderStep('R65WalkRec', Enum.RenderPriority.Last.Value + 100, function(dt: number)
	frame += 1
	span += dt
	count += 1
	local parity = 0
	for i = 1, BITS do
		local bit = bit32.extract(frame, i - 1)
		parity = (parity + bit) % 2
		cells[i].BackgroundColor3 = if bit == 1 then Color3.new(1, 1, 1) else Color3.new()
	end
	cells[BITS + 1].BackgroundColor3 = if parity == 1 then Color3.new(1, 1, 1) else Color3.new()
	local camera = workspace.CurrentCamera
	local view, now = camera.CFrame, os.clock() - started
	local p, r, u = view.Position, view.RightVector, view.UpVector
	local row = string.format(
		'%d %.3f %.2f %.2f %.2f %.4f %.4f %.4f %.4f %.4f %.4f %.1f %s',
		frame,
		now,
		p.X,
		p.Y,
		p.Z,
		r.X,
		r.Y,
		r.Z,
		u.X,
		u.Y,
		u.Z,
		camera.FieldOfView,
		tostring(player:GetAttribute('EHCinematic') or '-')
	)
	table.insert(buffers.rows, row)
	if now - lastSeen >= 0.2 then
		lastSeen = now
		look(camera, p)
	end
	if now - lastState >= 0.5 then
		lastState = now
		local shadows, on = 0, 0
		for _, lamp in lamps do
			shadows += if lamp.light.Shadows then 1 else 0
			on += if lamp.light.Enabled then 1 else 0
		end
		local level = (settings() :: any).Rendering.QualityLevel.Name
		local sky = Lighting.OutdoorAmbient
		table.insert(
			buffers.state,
			string.format(
				'%d shadows %d on %d level %s ms %.1f sun %.2f exposure %.2f outdoor %.2f',
				frame,
				shadows,
				on,
				level,
				span / count * 1000,
				Lighting.Brightness,
				Lighting.ExposureCompensation,
				sky.R + sky.G + sky.B
			)
		)
		span, count = 0, 0
		if #buffers.rows > 1200 then
			flush()
		end
	end
end)
out:SetAttribute('Flush', 0)
out:GetAttributeChangedSignal('Flush'):Connect(flush)
return 'walk recorder on, lamps ' .. #lamps
