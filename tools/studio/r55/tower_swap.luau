-- R55: puts the baked light tower (kit Tower, art/hq/kits/yard_tower.py) at the three towers of the yard. DRY = true only counts and checks.
-- Lit Lens parts and their lights stay and are centred in the new lamp cases. Old art goes to BackupR55.YardTowers.
-- Also moves the laydown tower's three NoClimb walls: light_tower_move.luau had left them at the old place.
local DRY = true
local SS = game:GetService("ServerStorage")
local yard = workspace.BlackwaterAuthoring.SurfaceYard
local works, noClimb, kit = yard["17_Works"], yard.NoClimbColliders, SS.R55_Kits.Tower
local OLD = { Trailer = 1, Wheel = 2, Bar = 1, Head = 4, Rail_Tube = 2 }
local LAMPS, notes, towers = { -1.5, -0.5, 0.5, 1.5 }, {}, {}
local function note(...)
	local t = table.pack(...)
	for i = 1, t.n do
		t[i] = tostring(t[i])
	end
	notes[#notes + 1] = table.concat(t, " ")
end
assert(not SS.BackupR55:FindFirstChild("YardTowers"), "already placed")
assert(#kit:GetChildren() == 4, "kit incomplete")

for _, area in { works.Laydown, works.YardProps } do
	for _, tower in area:GetChildren() do
		if tower.Name == "LightTower" then
			local at = tower.Trailer.CFrame * CFrame.new(0, -1.9, 0)
			local old, count = {}, {}
			for _, p in area.R55_Props:GetChildren() do
				if p:IsA("BasePart") and OLD[p.Name] then
					local l = at:PointToObjectSpace(p.Position)
					if math.abs(l.X) < 2.2 and l.Y > 0 and l.Y < 19 and math.abs(l.Z) < 3 then
						old[#old + 1] = p
						count[p.Name] = (count[p.Name] or 0) + 1
					end
				end
			end
			for name, n in OLD do
				assert(count[name] == n, tower:GetFullName() .. " " .. name .. " " .. tostring(count[name]))
			end
			local lenses = {}
			for _, p in tower:GetChildren() do
				if p.Name == "Lens" then
					lenses[#lenses + 1] = p
				end
			end
			table.sort(lenses, function(a, b)
				return at:PointToObjectSpace(a.Position).X < at:PointToObjectSpace(b.Position).X
			end)
			assert(#lenses == 4 or #lenses == 0, "lenses " .. #lenses)
			towers[#towers + 1] = { area = area, tower = tower, at = at, old = old, lenses = lenses }
			note(area.Name, at.Position, "old parts", #old, "lenses", #lenses)
		end
	end
end
assert(#towers == 3, "towers " .. #towers)

local walls = {}
for _, w in noClimb:GetChildren() do
	if Vector3.new(w.Position.X - 80, 0, w.Position.Z - 112).Magnitude < 4 then
		walls[#walls + 1] = w
	end
end
assert(#walls == 3, "walls " .. #walls)
if DRY then
	return "DRY\n" .. table.concat(notes, "\n")
end

local backup = Instance.new("Folder")
backup.Name = "YardTowers"
backup.Parent = SS.BackupR55
for _, w in walls do
	w:SetAttribute("R55From", w.CFrame)
	w.CFrame += Vector3.new(0, 0, -26)
end
for _, t in towers do
	for _, p in t.old do
		p:SetAttribute("BackupOf", p:GetFullName())
		p.Parent = backup
	end
	for _, mesh in kit:GetChildren() do
		local m = mesh:Clone()
		m.CFrame = t.at * CFrame.new(mesh:GetAttribute("R55At"))
		m.Parent = t.area.R55_Props
	end
	-- the case is tipped 20 degrees down; its back plate is .2 in front of the middle, its rim ends at .33
	for i, x in LAMPS do
		local lens = t.lenses[i]
		if not lens then -- this tower never was lit: dark glass, no light
			lens = Instance.new("Part")
			lens.Name, lens.Anchored, lens.CanCollide, lens.CanTouch, lens.CanQuery = "DarkLens", true, false, false, false
			lens.CastShadow, lens.Material, lens.Color = false, Enum.Material.SmoothPlastic, Color3.fromRGB(38, 42, 41)
			lens.Parent = t.area.R55_Props
		else
			lens:SetAttribute("R55From", lens.CFrame)
			lens:SetAttribute("R55Size", lens.Size)
		end
		lens.Size = Vector3.new(0.84, 0.84, 0.06)
		lens.CFrame = t.at * CFrame.new(x, 18, -2) * CFrame.Angles(math.rad(-20), 0, 0) * CFrame.new(0, 0, -0.24)
	end
	local bar = noClimb.NoClimb:Clone() -- over the tow bar, as high as the other walls round this tower
	bar.Size = Vector3.new(0.95, 14, 2.75)
	bar.CFrame = t.at * CFrame.new(0, 7, -4.3)
	bar:SetAttribute("R55", "tow bar of the light tower")
	bar.Parent = noClimb
end
return "PLACED\n" .. table.concat(notes, "\n")
