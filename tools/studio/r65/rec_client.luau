-- R65 recorder (Client, Play). Reads only. Writes text into ReplicatedStorage.R65Rec.* (drive.py collects it).
-- Sampled on Heartbeat: that is the state of the frame that was just drawn.
local RS = game:GetService("RunService")
local P = game.Players.LocalPlayer
local pg = P:WaitForChild("PlayerGui")
local old = game.ReplicatedStorage:FindFirstChild("R65Rec")
if old then
	old:Destroy()
end
local out = Instance.new("Folder")
out.Name = "R65Rec"
local function box(n)
	local v = Instance.new("StringValue")
	v.Name = n
	v.Parent = out
	return v
end
local vEv, vUi, vCar, vFrame = box("events"), box("ui"), box("car"), box("frames")
out.Parent = game.ReplicatedStorage
local ev, ui, fr = {}, {}, {}
local T0 = os.clock()
local function now()
	return os.clock() - T0
end
local function E(s)
	ev[#ev + 1] = string.format("%.3f %s", now(), s)
end
local carPos = Vector3.zero
-- lights: every change of Enabled / Shadows; brightness changes near the car are counted per second
local watched, bright = {}, {}
local function where(l)
	local p = l.Parent
	if p and p:IsA("Attachment") then
		return p.WorldPosition
	elseif p and p:IsA("BasePart") then
		return p.Position
	end
	return Vector3.zero
end
local function nameOf(l)
	return (l.Parent and l.Parent.Parent and l.Parent.Parent.Name or "?") .. "/" .. (l.Parent and l.Parent.Name or "?")
end
local function watch(l)
	if not l:IsA("Light") or watched[l] then
		return
	end
	watched[l] = true
	for _, k in { "Enabled", "Shadows" } do
		l:GetPropertyChangedSignal(k):Connect(function()
			if l.Parent then
				local c = workspace.CurrentCamera.CFrame.Position
				E(string.format("LIGHT %s %s=%s %s car %.0f cam %.0f rng %.0f br %.2f", l.ClassName, k, tostring(l[k]), nameOf(l), (where(l) - carPos).Magnitude, (where(l) - c).Magnitude, l.Range, l.Brightness))
			end
		end)
	end
	l:GetPropertyChangedSignal("Brightness"):Connect(function()
		if (where(l) - carPos).Magnitude < 45 then
			local k = math.floor(now()) .. " " .. nameOf(l)
			local b = bright[k] or { 9e9, -9e9, 0 }
			bright[k] = { math.min(b[1], l.Brightness), math.max(b[2], l.Brightness), b[3] + 1 }
		end
	end)
end
task.spawn(function()
	for i, d in workspace:GetDescendants() do
		if d:IsA("Light") then
			watch(d)
		end
		if i % 8000 == 0 then
			task.wait()
		end
	end
end)
workspace.DescendantAdded:Connect(function(d)
	if d:IsA("Light") then
		watch(d)
	end
end)
local Lt = game:GetService("Lighting")
local ltN = {}
local function lt(o)
	o.Changed:Connect(function(k)
		local s = math.floor(now()) .. " " .. o.Name .. "." .. tostring(k)
		ltN[s] = (ltN[s] or 0) + 1
	end)
end
lt(Lt)
for _, d in Lt:GetDescendants() do
	lt(d)
end
for _, a in { "EHCinematic", "EHWarmHold", "EHWarmReady", "EHInCar", "EHArrivalReady" } do
	P:GetAttributeChangedSignal(a):Connect(function()
		E("ATTR " .. a .. "=" .. tostring(P:GetAttribute(a)))
	end)
end
pg.ChildAdded:Connect(function(c)
	if c:IsA("ScreenGui") then
		E("GUI+ " .. c.Name .. " order " .. c.DisplayOrder)
	end
end)
pg.ChildRemoved:Connect(function(c)
	if c:IsA("ScreenGui") then
		E("GUI- " .. c.Name)
	end
end)
-- the moving car: offsets, wheels, road
local WH = { "FL", "FR", "RL", "RR" }
local maxPos, maxAng, hub0, hubD, lo, hi, loW, hiW = {}, {}, {}, {}, {}, {}, {}, {}
local rootLag, carN = 0, 0
local orig, lastCam, copyWas = nil, nil, nil
local function yardOf()
	local rt = workspace:FindFirstChild("Runtime")
	return rt and rt:FindFirstChild("SurfaceYard", true)
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local function ang(cf)
	local _, a = cf:ToAxisAngle()
	return math.deg(math.abs(a))
end
local function copyChanged(copy)
	local y = yardOf()
	orig = orig or (y and y:FindFirstChild("ArrivalCar", true))
	local n = 0
	for _, d in workspace:GetDescendants() do
		if d.Name == "Car_Body" and d.Parent.Name ~= "ParkedCar" then
			n += 1
		end
	end
	E("COPY " .. (copy and "made" or "gone") .. ", car bodies that are not parked cars: " .. n)
	if orig then
		local b, bo = 0, 0
		for _, d in orig:GetDescendants() do
			if d:IsA("Beam") then
				b += 1
				bo += d.Enabled and 1 or 0
			end
		end
		E(string.format("original: body LTM %.1f, beams %d, beams enabled %d", orig.Car_Body.LocalTransparencyModifier, b, bo))
	end
end
local function measureCar(f, copy, t)
	local body = copy.Car_Body
	local base = body.CFrame * body:GetAttribute("CarLocal"):Inverse()
	carPos = base.Position
	carN += 1
	rootLag = math.max(rootLag, (copy.CarRoot.Position - base.Position).Magnitude)
	for _, p in copy:GetChildren() do
		local l = p:IsA("BasePart") and p:GetAttribute("CarLocal")
		if l then
			local e = base:ToObjectSpace(p.CFrame)
			maxPos[p.Name] = math.max(maxPos[p.Name] or 0, (e.Position - l.Position).Magnitude)
			maxAng[p.Name] = math.max(maxAng[p.Name] or 0, ang(l:Inverse() * e))
		end
	end
	for _, k in WH do
		local ty = copy["Car_Tyre" .. k]
		local r = ty.CFrame:ToObjectSpace(copy["Car_Hub" .. k].CFrame)
		hub0[k] = hub0[k] or r
		hubD[k] = math.max(hubD[k] or 0, (r.Position - hub0[k].Position).Magnitude + math.rad(ang(hub0[k]:Inverse() * r)))
		if carN % 6 == 0 then
			rp.FilterDescendantsInstances = { f, orig, P.Character }
			local hit = workspace:Raycast(ty.Position, Vector3.new(0, -6, 0), rp)
			local g = hit and (ty.Position.Y - 1.2 - hit.Position.Y) or 9
			local w = string.format("t %.1f x %.0f z %.0f %s", t, ty.Position.X, ty.Position.Z, hit and hit.Instance.Name or "none")
			if g < (lo[k] or 99) then
				lo[k], loW[k] = g, w
			end
			if g > (hi[k] or -99) then
				hi[k], hiW[k] = g, w
			end
		end
	end
end
RS.Heartbeat:Connect(function(dt)
	local t = now()
	local f = workspace:FindFirstChild("ArrivalDriveLocal")
	local copy = f and f:FindFirstChild("ArrivalDriveCar")
	if copy ~= copyWas then
		copyWas = copy
		copyChanged(copy)
	end
	local cam = workspace.CurrentCamera.CFrame
	if lastCam and (cam.Position - lastCam).Magnitude > 6 then
		E(string.format("CUT cam %.0f,%.0f,%.0f", cam.X, cam.Y, cam.Z))
	end
	lastCam = cam.Position
	if copy and copy:FindFirstChild("Car_Body") then
		measureCar(f, copy, t)
	end
	-- the screen: black, skip prompt, line
	local g = pg:FindFirstChild("ArrivalDrive") or pg:FindFirstChild("ArrivalGate")
	local pr
	for _, s in pg:GetChildren() do
		if s.Name ~= "ArrivalText" and s:FindFirstChild("SkipPrompt") then
			pr = s.SkipPrompt
		end
	end
	-- the same clock and the button's own value, written into the film: film time and game time do not agree
	local clock = pg:FindFirstChild("R65Clock")
	if clock then
		local seen = {}
		for _, s in pg:GetChildren() do
			local p = s:IsA("ScreenGui") and s.Enabled and s:FindFirstChild("SkipPrompt")
			if p then
				seen[#seen + 1] = string.format("%s %.2f", s.Name, p.Button.Label.TextTransparency)
			end
		end
		clock.T.Text = string.format("%.3f  %s", t, #seen > 0 and table.concat(seen, " | ") or "none")
	end
	if g or pr then
		local b = g and g:FindFirstChild("Black")
		local ln
		if g then
			for _, c in g:GetChildren() do
				if c:IsA("TextLabel") and c.Visible then
					ln = c
				end
			end
		end
		ui[#ui + 1] = string.format(
			"%.3f,%.1f,%s,%s,%s,%s,%s",
			t,
			dt * 1000,
			b and string.format("%.2f", b.BackgroundTransparency) or "-",
			pr and string.format("%.3f", pr.Button.Label.TextTransparency) or "-",
			pr and string.format("%.1f:%.1f:%.1f", pr.AbsolutePosition.X, pr.AbsolutePosition.Y, pr.AbsoluteSize.X) or "-",
			pr and pr.Parent.Name or "-",
			ln and string.format("%s:%.2f", ln.Name, ln.TextTransparency) or "-"
		)
	end
	fr[#fr + 1] = string.format("%.1f", dt * 1000)
end)
task.spawn(function()
	while out.Parent do
		task.wait(1)
		vEv.Value = table.concat(ev, "\n"):sub(-190000)
		vUi.Value = table.concat(ui, "\n"):sub(-190000)
		local c = { string.format("frames %d, CarRoot of the copy away from the car by up to %.2f", carN, rootLag) }
		for n, d in maxPos do
			c[#c + 1] = string.format("%s pos %.5f ang %.3f", n, d, maxAng[n])
		end
		for _, k in WH do
			if lo[k] then
				c[#c + 1] = string.format("wheel %s hub/tyre drift %.5f, tyre above road %.3f (%s) to %.3f (%s)", k, hubD[k], lo[k], loW[k], hi[k], hiW[k])
			end
		end
		for k, x in bright do
			c[#c + 1] = string.format("BR %s %.2f..%.2f x%d", k, x[1], x[2], x[3])
		end
		for k, x in ltN do
			c[#c + 1] = "LT " .. k .. " x" .. x
		end
		vCar.Value = table.concat(c, "\n"):sub(1, 190000)
		vFrame.Value = table.concat(fr, ","):sub(-190000)
	end
end)
return "recording"
