-- Client in Play, reads only (R65): which lamps over and in the lift hall keep their shadow right now.
local y = workspace.Runtime:FindFirstChild("SurfaceYard", true)
local o = {}
local function row(t, root, name)
	local on, n = 0, 0
	for _, l in root:GetDescendants() do if l:IsA("Light") and l.Parent.Name == name and l.Enabled then n += 1 if l.Shadows then on += 1 end end end
	o[#o + 1] = t .. " " .. on .. " of " .. n
end
row("head house lamps", y["02_ShaftHeadHouse"].ShaftTower.Lamps, "Lens")
row("hall lamps", y["15_ShaftHall"], "LampLight") row("floods", y["15_ShaftHall"], "FloodLight") row("fills", y["15_ShaftHall"], "FillLight")
local d = 0 for _, p in y["15_ShaftHall"].Roof:GetDescendants() do if p.Name == "Deck" and p.CastShadow then d += 1 end end
return "with shadow: " .. table.concat(o, ", ") .. " | roof decks that cast: " .. d .. " | camera " .. tostring(workspace.CurrentCamera.CFrame.Position)
