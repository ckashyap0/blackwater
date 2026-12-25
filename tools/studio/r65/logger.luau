-- R65 client logger (Studio Play, Client). Writes to StringValues in Workspace:
--   R65Skip   every change of the lift ride's skip button (text, tally, what is really drawn)
--   R65Dark   every change of anything that can darken the view: black GUI, post effects, exposure, lamp shadows
for _, n in { "R65Skip", "R65Dark" } do
	local o = workspace:FindFirstChild(n)
	if o then o:Destroy() end
end
local skipV = Instance.new("StringValue") skipV.Name = "R65Skip" skipV.Parent = workspace
local darkV = Instance.new("StringValue") darkV.Name = "R65Dark" darkV.Parent = workspace
local plr = game.Players.LocalPlayer
local pg = plr.PlayerGui
local t0 = os.clock()
local skipL, darkL, last = {}, {}, {}
local function add(list, key, text)
	if last[key] == text then return end
	last[key] = text
	table.insert(list, string.format("%.2f %s %s", os.clock() - t0, key, text))
end
local lampLast, lampAt = {}, 0
workspace:SetAttribute("R65T0", t0)
local id = "R65Log"
pcall(function() game:GetService("RunService"):UnbindFromRenderStep(id) end)
game:GetService("RunService"):BindToRenderStep(id, Enum.RenderPriority.Last.Value + 60, function()
	local hud = pg:FindFirstChild("IntroHud")
	local skip = hud and hud:FindFirstChild("Skip", true)
	if skip then
		local on = hud.Enabled and skip.Visible
		local a, c, k = skip:FindFirstChild("Action"), skip:FindFirstChild("Tally"), skip:FindFirstChild("Key")
		local function q(o) return o and o.Visible and string.format("'%s' %.1f x%d", o.Text, math.floor((1 - o.TextTransparency) * 10 + .5) / 10, math.floor(o.AbsolutePosition.X + .5)) or "-" end
		add(skipL, "skip", on and ("act " .. q(a) .. " | tally " .. q(c) .. " | key " .. q(k)) or "hidden")
	end
	local env = workspace:FindFirstChild("Runtime") and workspace.Runtime:FindFirstChild("DescentEnvironment")
	local cab = env and env:FindFirstChild("Elevator")
	if cab then add(skipL, "server", string.format("votes %s crew %s skipAt %s ride %s", tostring(cab:GetAttribute("SkipVotes")), tostring(cab:GetAttribute("SkipCrew")), tostring(cab:GetAttribute("IntroSkipAt") ~= nil), tostring(cab:GetAttribute("IntroStarted")))) end
	for _, g in pg:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled then
			for _, o in g:GetChildren() do
				if o:IsA("GuiObject") and o.Visible then
					local c = o.BackgroundColor3
					if o.BackgroundTransparency < .98 and c.R + c.G + c.B < .3 and o.AbsoluteSize.X * o.AbsoluteSize.Y > 40000 then
						add(darkL, g.Name .. "." .. o.Name, string.format("black %.1f", 1 - o.BackgroundTransparency))
					end
				end
			end
		end
	end
	for _, e in game.Lighting:GetChildren() do
		if e:IsA("ColorCorrectionEffect") then add(darkL, "cc " .. e.Name, e.Enabled and string.format("b%.2f c%.2f", e.Brightness, e.Contrast) or "off") end
		if e:IsA("Atmosphere") then add(darkL, "atm", string.format("d%.2f", e.Density)) end
	end
	local L = game.Lighting
	add(darkL, "light", string.format("exp%.2f amb%.2f out%.2f b%.2f", L.ExposureCompensation, L.Ambient.G, L.OutdoorAmbient.G, L.Brightness))
	if os.clock() - lampAt > .1 and env then
		lampAt = os.clock()
		for _, h in { "15_ShaftHall", "02_ShaftHeadHouse" } do
			local m = env:FindFirstChild(h, true)
			if m then
				for i, d in m:GetDescendants() do
					if d:IsA("Light") then
						local now = (d.Shadows and "S" or "-") .. (d.Enabled and "on" or "off") .. string.format("%.1f", d.Brightness)
						if lampLast[d] ~= now then lampLast[d] = now
							table.insert(darkL, string.format("%.2f lamp %s#%d %s", os.clock() - t0, d.Parent.Name, i, now)) end
					end
				end
			end
		end
	end
	skipV.Value = table.concat(skipL, "\n"):sub(-150000)
	darkV.Value = table.concat(darkL, "\n"):sub(-150000)
end)
return "logging"
