-- Play, client (R65): walk the real character in and out of the lift hall ten times through its three entrances and watch, every
-- frame, whether the rain sheet or the splashes reach under the hall's roof. Result in workspace.R65InOut.
local old = workspace:FindFirstChild("R65InOut") if old then old:Destroy() end
local V = Instance.new("StringValue") V.Name = "R65InOut" V.Value = "running" V.Parent = workspace
local RS = game:GetService("RunService")
pcall(function() RS:UnbindFromRenderStep("R65Walk") end)
local ch = game.Players.LocalPlayer.Character
local hum, root = ch.Humanoid, ch.HumanoidRootPart
local box = { -26.9, 38.9, -54.9, 21 }
local goal, look
local frames, wet, wetSplash, inside, stuck, falls = 0, 0, 0, 0, 0, 0
local function over(part, half)
	local p = part.Position
	return p.X + half > box[1] and p.X - half < box[2] and p.Z + half > box[3] and p.Z - half < box[4]
end
RS:BindToRenderStep("R65Walk", Enum.RenderPriority.Last.Value + 50, function()
	if goal then
		local d = Vector3.new(goal.X - root.Position.X, 0, goal.Z - root.Position.Z)
		hum:Move(d.Magnitude > 1.5 and d.Unit or Vector3.zero, false)
		local eye = root.Position + Vector3.new(0, 1.6, 0)
		workspace.CurrentCamera.CFrame = CFrame.lookAt(eye, eye + (look or Vector3.zAxis))
	end
	frames += 1
	local p = root.Position
	if p.X > box[1] and p.X < box[2] and p.Z > box[3] and p.Z < box[4] then inside += 1 end
	local s, f = workspace:FindFirstChild("LocalRainSheet"), workspace:FindFirstChild("LocalRainSplash")
	if s and over(s, 22) then local on = false for _, e in s:GetChildren() do on = on or e.Enabled end if on then wet += 1 end end
	if f and over(f, 25) then local on = false for _, e in f:GetChildren() do on = on or e.Enabled end if on then wetSplash += 1 end end
end)
task.spawn(function()
	local ways = { front = { Vector3.new(0, 0, -72), Vector3.new(0, 0, -44) }, west = { Vector3.new(-40, 0, -34), Vector3.new(-12, 0, -34) }, east = { Vector3.new(50, 0, -34), Vector3.new(30, 0, -38) } }
	local o = {}
	for _, name in { "front", "west", "east" } do
		local w = ways[name]
		root.CFrame = CFrame.new(w[1].X, root.Position.Y + 1, w[1].Z)
		task.wait(.8)
		wet, wetSplash, stuck = 0, 0, 0
		local f0, i0 = frames, inside
		for i = 1, 20 do
			goal = w[i % 2 + 1]
			look = (i % 4 < 2 and 1 or -1) * (w[2] - w[1]).Unit
			local t = os.clock()
			repeat task.wait() until Vector3.new(root.Position.X - goal.X, 0, root.Position.Z - goal.Z).Magnitude < 2.2 or os.clock() - t > 6
			if os.clock() - t > 6 then stuck += 1 end
			if root.Position.Y < 15 then falls += 1 end
		end
		table.insert(o, string.format("%s: 10 in, 10 out, %d frames (%d under the roof), rain over the hall %d, splashes in the hall %d, stuck %d, low %d", name, frames - f0, inside - i0, wet, wetSplash, stuck, falls))
		V.Value = "running\n" .. table.concat(o, "\n")
	end
	goal = nil
	RS:UnbindFromRenderStep("R65Walk")
	V.Value = "done\n" .. table.concat(o, "\n")
end)
return "started"
