-- R55 tanks, basins, perimeter wall and ground: put the YardTanks and YardGround kits on the yard. DRY = true only counts and checks.
-- Baked groups are rebuilt from their original part list in BackupR46, so every piece lands where the first part stood. Old art goes to BackupR55.YardTanks.
local DRY = true
local SS = game:GetService("ServerStorage")
local yard = workspace.BlackwaterAuthoring.SurfaceYard
local W, bk = yard["17_Works"], SS.BackupR46
local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
local puts, drops, ghosts, moves, clones, paint, stats, notes = {}, {}, {}, {}, {}, {}, {}, {}
local V3 = Vector3.new
local rng = Random.new(55)
local function count(k, n) stats[k] = (stats[k] or 0) + (n or 1) end
local function note(s) if #notes < 50 then notes[#notes + 1] = s end end
local function put(mesh, cf, scale, parent) puts[#puts + 1] = { mesh, cf, scale or Vector3.one, parent } count(mesh) end
local function drop(d) if d and not drops[d] then drops[d] = true count("drop " .. (d.Name:match("^Bake") and "Bake" or d.Name)) end end
local function ghost(d) if not (d.CanCollide or #d:GetChildren() > 0) then return drop(d) end if not ghosts[d] then ghosts[d] = true count("ghost " .. d.Name) end end
local function frame(pos, n, up) up = up or Y return CFrame.fromMatrix(pos, up:Cross(-n).Unit, up, -n) end -- -Z looks along n
local function yaw(pos, deg) return CFrame.new(pos) * CFrame.Angles(0, math.rad(deg), 0) end
local function flat(v) return V3(v.X, 0, v.Z).Unit end
local function half(d, v) local c, s = d.CFrame, d.Size / 2 return math.abs(c.RightVector:Dot(v)) * s.X + math.abs(c.UpVector:Dot(v)) * s.Y + math.abs(c.LookVector:Dot(v)) * s.Z end
local function axis(d) -- long axis, length, thickness
	local s, c = d.Size, d.CFrame
	if d:IsA("Part") and d.Shape == Enum.PartType.Cylinder then return c.RightVector, s.X, s.Y end
	if s.X >= s.Y and s.X >= s.Z then return c.RightVector, s.X, math.min(s.Y, s.Z) end
	if s.Z >= s.Y then return -c.LookVector, s.Z, math.min(s.X, s.Y) end
	return c.UpVector, s.Y, math.min(s.X, s.Z)
end
local function along(pos, x) -- X along x, Y up where it can be
	local y = math.abs(x.Y) > .95 and X or Y
	local z = x:Cross(y).Unit
	return CFrame.fromMatrix(pos, x, z:Cross(x).Unit, z)
end
local function run(mesh, unit, pos, u, len, sy, sz, parent) -- repeat a part that is unit long on X
	local n = math.max(1, math.round(len / unit))
	for i = 1, n do put(mesh, along(pos + u * len * ((i - .5) / n - .5), u), V3(len / n / unit, sy, sz), parent) end
end

------------------------------------------------------------------ one handler per kind of part. to = where the new art goes
local function wall(d, to)
	local h = d.Size.Y
	local u, len, t
	if d.Size.X >= d.Size.Z then u, len, t = d.CFrame.RightVector, d.Size.X, d.Size.Z else u, len, t = d.CFrame.LookVector, d.Size.Z, d.Size.X end
	if h > 3 then run("Basin_Wall", 8, d.Position - Y * h / 2, u, len, h / 4.6, t / 1.4, to) else run("Bund_Wall", 8, d.Position - Y * h / 2, u, len, h / 2, t / .7, to) end
end
local function floorPanel(d, to)
	local c, s, top = d.CFrame, d.Size, d.Position + Y * d.Size.Y / 2
	local nx, nz = math.max(1, math.round(s.X / 4)), math.max(1, math.round(s.Z / 4))
	for i = 1, nx do for j = 1, nz do
		put("Deck_Grate", CFrame.fromMatrix(top + c.RightVector * s.X * ((i - .5) / nx - .5) - c.LookVector * s.Z * ((j - .5) / nz - .5), c.RightVector, Y), V3(s.X / nx / 4, 1, s.Z / nz / 4), to)
	end end
end
local function column(d, to)
	local h, w = d.Size.Y, math.max(d.Size.X, d.Size.Z)
	local n = math.max(1, math.round(h / 19))
	for i = 1, n do put("Rack_Column", CFrame.new(d.Position + Y * h * ((i - 1) / n - .5)) * d.CFrame.Rotation, V3(w / .9, h / n / 19, w / .9), to) end
end
local function strut(d, to) local u, len, t = axis(d) run("Pipe_Strut", 5, d.Position, u, len, t / .3, t / .4, to) end
local function tone(d) local h, s = d.Color:ToHSV() return s > .5 and h < .17 and "Pipe_Rust" or h > .3 and h < .55 and s > .3 and "Pipe_Teal" or "Pipe_Grey" end
local function pipe(d, to, mesh, grow) local u, len, t = axis(d) run(mesh or tone(d), 10, d.Position, u, len * (grow or 1), t / 2, t / 2, to) end
local function tube(d, to) local u, len, t = axis(d) t = math.max(t, .19) run("Rail_Tube", 6, d.Position, u, len, t / .22, t / .22, to) end
local function post(d, to) put("Rail_Post", CFrame.new(d.Position - Y * d.Size.Y / 2) * d.CFrame.Rotation, V3(1, d.Size.Y / 3.5, 1), to) end
local function flange(d, to) local u, len, t = axis(d) put("Pipe_FlangeS", along(d.Position, d.CFrame.RightVector), V3(d.Size.X / .4, d.Size.Y / 2, d.Size.Y / 2), to) end
local function near(list, name, pos, r) local best, bd for _, p in list do if p.Name == name then local m = (p.Position - pos).Magnitude if m < (bd or r) then best, bd = p, m end end end return best end
local function tread(d, to, list)
	local nose = near(list, "Nosing", d.Position, 1.4)
	if not nose then note("tread without nosing " .. tostring(d.Position)) return end
	local n = flat(nose.Position - d.Position)
	local w, dp = half(d, Y:Cross(n).Unit) * 2, half(d, n) * 2
	put("Stair_Tread", frame(d.Position + Y * d.Size.Y / 2, n), V3(w / 3, 1, dp / 1.05), to)
end
local function stringer(d, to)
	local len = d.Size.Z
	local n = math.max(1, math.round(len / 8))
	for i = 1, n do put("Stair_Stringer", d.CFrame * CFrame.new(0, 0, len * ((i - .5) / n - .5)), V3(1, d.Size.Y / .9, len / n / 8), to) end
end
local function capEnd(d, to, list)
	local plate = near(list, "EndCapPlate", d.Position, 1)
	put("Pipe_Cap", along(d.Position, plate and (plate.Position - d.Position).Unit or d.CFrame.RightVector), V3(1, d.Size.Y / 2, d.Size.Y / 2), to)
end
local function wheelPost(d, to) put("Valve_Post", yaw(V3(d.Position.X, 107.05, d.Position.Z), rng:NextInteger(0, 3) * 90), Vector3.one, to) end
local function plainPipe(d, to) pipe(d, to) end -- handlers get the part list third, which pipe would read as a mesh name
local H = {
	BundWall = wall, WallE = wall, WallW = wall, WallN = wall, WallS = wall, CellWall = wall, Gallery = wall, BedWall = wall, Divider = wall, VatWall = wall,
	TopWalk = floorPanel, GalleryDeck = floorPanel, WalkwayGrating = floorPanel, HalfLanding = floorPanel, TopLanding = floorPanel, Deck = floorPanel, DeckNS = floorPanel, DeckEW = floorPanel,
	Column = column, SupportPost = column, LandingPost = column, Brace = strut, CrossTie = strut, TieBeam = plainPipe,
	Pipe = plainPipe, Stack = plainPipe, DosingLine = function(d, to) pipe(d, to, "Pipe_Blue") end, ElbowSegment = function(d, to) pipe(d, to, nil, 1.5) end, Flange = flange, EndCapFlange = capEnd,
	RailTop = tube, RailMid = tube, HandRail = tube, KneeRail = tube, Guard = tube, RailPost = post, Tread = tread, Stringer = stringer, Handwheel = wheelPost,
}
local SKIP = {} -- drawn as part of a bigger new mesh, or not needed any more
for n in ("Nosing PostFlange PostFlangeCollar PostBracket BasePlate EndCapPlate EndCapBolt ElbowJoint ValveStem Rung LadderRail Water Puddle Flame Indicator Quadrant BasinWall Launder FeedWell CentreColumn Truss Drive ScraperArm Skimmer DriveWheel Pivot Shell Band Cap Hatch Head Saddle Manway LevelGauge RoofSegment Wall Ringbeam GasDome Vent"):gmatch("%S+") do SKIP[n] = true end

------------------------------------------------------------------ groups that were baked in R46
local function live(p, top, root)
	local names, q = {}, p.Parent
	while q ~= top do table.insert(names, 1, q.Name) q = q.Parent end
	local at = root
	for _, n in names do at = at:FindFirstChild(n) or at end
	return at
end
local RAILED = { ClarifierA = true, ClarifierB = true, PrimaryClarifiers = true, FilterBeds = true } -- their rails went in with the pipe round
local GROUPS = { { "YardBake", "PrimaryClarifiers", W.PrimaryClarifiers }, { "YardBake", "Digesters", W.Digesters }, { "YardBake2", "BulkSilos", W.ChemicalDosing.BulkSilos }, { "YardBake2", "FilterBeds", W.FilterBeds }, { "YardBake2", "SludgeBeds", W.SludgeBeds }, { "YardBake2", "TankFarm", W.TankFarm } }
local src = {}
for _, g in GROUPS do
	local top, root = assert(bk[g[1]]:FindFirstChild(g[2]), g[2]), g[3]
	local list = {}
	for _, p in top:GetDescendants() do if p:IsA("BasePart") then list[#list + 1] = p end end
	src[g[2]] = list
	for _, d in root:GetDescendants() do if d:IsA("MeshPart") and d.Name:match("^Bake_") then drop(d) end end
	for _, p in list do
		local n = p.Name
		if p.Transparency == 1 or SKIP[n] then continue end
		local to = live(p, top, root)
		if RAILED[to.Name] and n:match("^Rail") then continue end
		if to.Name == "ScraperBridge" and n == "Deck" then continue end
		if H[n] then H[n](p, to, list) else clones[#clones + 1] = { p, to } count("keep " .. n) end
	end
end

------------------------------------------------------------------ clarifiers
for _, n in { "ClarifierA", "ClarifierB" } do
	local m = W.PrimaryClarifiers[n]
	local c = V3(m.Water.Position.X, 102, m.Water.Position.Z)
	for i = 0, 19 do put("Clar_Wall", yaw(c, i * 18), nil, m) put("Clar_Weir", yaw(c, i * 18), nil, m) end
	for q = 0, 3 do
		put("Pod_Plate", yaw(c + Y * 2.2, q * 90), V3(.9, .22, .9), m) -- feed well
		put("Pod_Plate", yaw(c, q * 90), V3(.323, .68, .323), m) -- centre column
	end
	local b = m:FindFirstChild("ScraperBridge", true)
	put("Clar_Bridge", CFrame.new(c.X, 109.4, c.Z), nil, b)
end
------------------------------------------------------------------ digesters
for _, n in { "DigesterA", "DigesterB" } do
	local wallPart for _, p in src.Digesters do if p.Name == "Wall" and p.Parent.Name == n then wallPart = p end end
	local c = V3(wallPart.Position.X, 103.2, wallPart.Position.Z)
	for i = 0, 15 do put("Dig_Wall", yaw(c, i * 22.5), nil, W.Digesters[n]) put("Dig_Roof", yaw(c + Y * 15.05, i * 22.5), nil, W.Digesters[n]) end
	put("Dig_Dome", CFrame.new(c + Y * 19.45), nil, W.Digesters[n])
end
------------------------------------------------------------------ silos
do
	local m = W.ChemicalDosing.BulkSilos
	for _, p in src.BulkSilos do
		if p.Name == "Shell" then
			local c = p.Position - Y * p.Size.X / 2
			local out = flat(V3(p.Position.X - 82.8, 0, p.Position.Z + 113.5))
			local face = frame(c, V3(0, 0, math.sign(out.Z)))
			for i = 0, 3 do for q = 0, 3 do put("Silo_Plate", yaw(c + Y * 8.5 * i, i * 37 + q * 90), nil, m) end end
			put("Silo_Foot", face, nil, m)
			put("Silo_Head", yaw(c + Y * 34, rng:NextInteger(0, 3) * 90), nil, m)
		elseif p.Name == "LevelGauge" then
			local s = near(src.BulkSilos, "Shell", p.Position, 9)
			local ax = V3(s.Position.X, 0, s.Position.Z)
			local n = flat(p.Position - s.Position)
			for i = 0, 1 do put("Tank_Gauge", frame(ax + n * 4.2 + Y * (110.4 + 10 * i), n), nil, m) end
		end
	end
	local foot = V3(82.8, 102.4, -113.5)
	for i = 0, 7 do put("Ladder_Cage", frame(foot + Y * i * 4.45, -Z), V3(1, 4.45 / 4.8, 1), m) end
	for i = 0, 1 do put("Rack_Column", CFrame.new(foot + V3(0, i * 17.75, .3)), V3(.7, 17.75 / 19, .7), m) end -- mast behind the ladder
end
------------------------------------------------------------------ tank farm
for _, p in src.TankFarm do if p.Name == "Shell" then put("Tank_Horiz", CFrame.new(p.Position), nil, W.TankFarm[p.Parent.Name] or W.TankFarm) end end
for _, d in W.TankFarm:GetDescendants() do if d.Name == "Quadrant" then moves[d] = d.Position + X * .35 end end
for i, c in clones do if c[1].Name == "Back" and c[2]:IsDescendantOf(W.TankFarm) then c[3] = X * .35 end end

------------------------------------------------------------------ treatment pods
local P = W.TreatmentPods
local mid = V3(47, 0, -229)
for _, n in { "Pod1", "Pod2", "Pod3", "Pod4" } do
	local m = P[n]
	local c = V3(m.Plinth.Position.X, 104, m.Plinth.Position.Z)
	local lad = V3(4.295, 0, 5.655).Unit
	local g = flat(m.SightFrame.Position - c)
	for i = 0, 6 do for q = 0, 3 do put("Pod_Plate", yaw(c + Y * 10 * i, i * 33 + q * 90), nil, m) end end
	for q = 0, 3 do put("Pod_Petal", yaw(c + Y * 70, q * 90), nil, m) end
	put("Pod_Top", yaw(c + Y * 70, rng:NextInteger(0, 7) * 45), nil, m)
	local best, score = X, -2 -- the door goes where it clears the ladder, the gauge and the pipe
	for a = 0, 330, 30 do
		local v = V3(math.sin(math.rad(a)), 0, math.cos(math.rad(a)))
		local s = -math.max(v:Dot(lad), v:Dot(g), v:Dot(V3(math.sign(c.X - 47), 0, 0)))
		if s + v:Dot(flat(c - mid)) * .2 > score then best, score = v, s + v:Dot(flat(c - mid)) * .2 end
	end
	put("Pod_Foot", frame(c, best), nil, m)
	for _, y in { 128, 140, 152 } do
		put("Pod_Hatch", frame(V3(c.X, y, c.Z), lad), nil, m)
		for q = 1, 3 do put("Pod_Deck", frame(V3(c.X, y, c.Z), lad) * CFrame.Angles(0, math.rad(90 * q), 0), nil, m) end
	end
	for i = 0, 9 do put("Ladder_Cage", frame(c + lad * 6.5 + Y * 4.8 * i, lad), nil, m) end
	local f = m.SightFrame
	local k = math.max(1, math.round(f.Size.Y / 10))
	for i = 0, k - 1 do put("Tank_Gauge", frame(V3(c.X, f.Position.Y - f.Size.Y / 2 + f.Size.Y / k * i, c.Z) + g * 6.5, g), V3(1, f.Size.Y / k / 10, 1), m) end
	paint[#paint + 1] = { m.SightGlass, { Color = Color3.fromRGB(96, 150, 152), Size = V3(.4, m.SightGlass.Size.Y, .3) } }
	for _, d in m:GetChildren() do
		if d.Name == "GaugeTick" or d.Name == "PodLadder" or d.Name == "PodDark" then drop(d) elseif d.Name == "SightFrame" or d.Name == "PodShell" or d.Name == "PodGrating" then ghost(d) end
	end
end
local function each(root, names) for _, d in root:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 1 and names[d.Name] and not d:FindFirstChildOfClass("SurfaceAppearance") then H[d.Name](d, d.Parent, root:GetDescendants()) ghost(d) end end end
for _, d in P:GetChildren() do if d.Name == "BundWall" then wall(d, P) ghost(d) end end
each(P.TopDeck, { Column = 1, TieBeam = 1, DeckNS = 1, DeckEW = 1 })

------------------------------------------------------------------ aeration basins and hall vats
local A = W.AerationBasins
for _, d in A:GetChildren() do if d:IsA("BasePart") and H[d.Name] and d.Transparency < 1 then H[d.Name](d, A) ghost(d) end end
each(A.AccessPlatform, { Column = 1, Deck = 1, Tread = 1, Stringer = 1, SupportPost = 1, CrossTie = 1 })
for _, d in A.AccessPlatform:GetDescendants() do if d.Name == "Nosing" or d.Name == "BasePlate" then ghost(d) end end
for _, d in yard["03_FiltrationHall"].Vats:GetChildren() do
	if d.Name == "VatWall" then wall(d, d.Parent) ghost(d) elseif d.Name == "VatCoping" or d.Name == "TideLine" then ghost(d) end -- the coping was a lid over the water
end

------------------------------------------------------------------ perimeter wall
local F = W.PerimeterWall
local posts, side = {}, 0
for _, d in F:GetChildren() do
	if d.Name == "WallPanel" then
		local u, w, foot = d.CFrame.RightVector, d.Size.X, d.Position - Y * d.Size.Y / 2
		for i = 0, 1 do
			side += 1
			put(side % 3 == 0 and "Fence_B" or "Fence_A", CFrame.fromMatrix(foot + u * w * (i / 2 - .25), rng:NextInteger(0, 1) == 0 and u or -u, Y), V3(w / 2 / 12.1, d.Size.Y / 16.5, 1), F)
		end
		ghost(d)
	elseif d.Name == "Coping" then put("Fence_Cap", CFrame.fromMatrix(d.Position - Y * d.Size.Y / 2, d.CFrame.RightVector, Y), V3(d.Size.X / 24.2, 1, 1), F) ghost(d)
	elseif d.Name == "Pilaster" then
		local n = d.CFrame.LookVector
		local p = d.Position - n * n:Dot(d.Position - V3(math.abs(n.X) > .5 and math.sign(d.Position.X) * 215 or 0, 0, math.abs(n.Z) > .5 and (d.Position.Z > 0 and 185 or -250) or 0))
		local k = ("%d,%d"):format(math.round(p.X), math.round(p.Z))
		if not posts[k] then posts[k] = true put("Fence_Post", CFrame.fromMatrix(V3(p.X, 101.95, p.Z), d.CFrame.RightVector, Y), nil, F) end
		ghost(d)
	elseif d.Name == "Grime" then ghost(d) end
end

------------------------------------------------------------------ ground
local TILE = { Asphalt = "BW_YardAsphalt", Concrete = "BW_YardSlab", Ground = "BW_YardGravel" }
local G = W.Ground
local function surface(d, shade) local v = TILE[d.Material.Name] if v and d.MaterialVariant == "" then paint[#paint + 1] = { d, { MaterialVariant = v, Color = Color3.fromRGB(shade, shade, shade) } } count("surface " .. v) end end
local function painted(d) -- road paint: worn lines
	local s, c = d.Size, d.CFrame
	local len, w = math.max(s.X, s.Z), math.min(s.X, s.Z)
	local u = s.X > s.Z and c.RightVector or c.LookVector
	local pos, long = d.Position + Y * (d.Size.Y / 2 - .015), len > 6
	local unit = long and 8 or 5
	local n = math.max(1, math.round(len / unit))
	for i = 1, n do put(long and "Line_Long" or "Line_Dash", frame(pos + u * len * ((i - .5) / n - .5), i % 2 == 0 and u or -u), V3(w / .32, 1, len / n / unit), d.Parent) end
	ghost(d)
end
for _, d in G:GetChildren() do
	if d.Name == "Kerb" then
		local u, len = axis(d)
		run("Kerb", 6, d.Position - Y * .2, u, len, 1, d.Size.X < d.Size.Z and d.Size.X / .6 or d.Size.Z / .6, G) ghost(d)
	elseif d.Name == "RoadLine" then painted(d) else surface(d, 235) end
end
for _, d in yard["01_Ground"]:GetDescendants() do
	if d:IsA("BasePart") then if d.Name:match("Line$") and d.Material == Enum.Material.SmoothPlastic or d.Name == "CentreDash" then painted(d) elseif d.Name ~= "ShaftPitCap" and d.Name ~= "Fields" then surface(d, 225) end end
end
for _, n in { "16_Approach", "18_Outskirts" } do for _, d in yard[n]:GetDescendants() do -- car park and the roads outside
	if d:IsA("BasePart") and d.Material == Enum.Material.Asphalt and d.Transparency < 1 then surface(d, 225) end
end end
for _, c in clones do local v = c[1].Material == Enum.Material.Concrete and TILE.Concrete if v then c[4] = { MaterialVariant = v, Color = Color3.fromRGB(215, 212, 204) } end end
for _, n in { "Pod1", "Pod2", "Pod3", "Pod4" } do surface(P[n].Plinth, 215) end
surface(P.Bund, 190)
local road = G
for _, q in { { 4.6, -84 }, { -5, -118 }, { 3, -190 }, { 191, -60 }, { -191, 40 }, { -90, -150 }, { 96, -150 }, { 60, 165 }, { 2.5, -300 }, { -2, -352 } } do put("Manhole", yaw(V3(q[1], 102.17, q[2]), q[1] * 7), nil, road) end
for _, q in { { 9.7, -70, 90 }, { -9.7, -100, 90 }, { 9.7, -196, 90 }, { -9.7, -222, 90 }, { -60, -144, 0 }, { 40, -144, 0 }, { 120, -156, 0 }, { -130, -156, 0 }, { 185, 20, 90 }, { -185, -20, 90 }, { 6.6, -282, 90 }, { -6.6, -330, 90 } } do put("Gully", yaw(V3(q[1], 102.16, q[2]), q[3]), nil, road) end
for _, q in { { "Patch_A", -4, -72, 12 }, { "Patch_B", 5, -108, 2 }, { "Patch_B", -5.5, -214, -4 }, { "Patch_A", 5, -178, 95 }, { "Patch_B", -40, -151, 88 }, { "Patch_A", 74, -148, 4 }, { "Patch_B", 150, -151, 93 }, { "Patch_A", -150, -149, -6 }, { "Patch_B", 192, 60, 3 }, { "Patch_A", -190, 90, 85 }, { "Patch_B", 3.8, -290, 2 }, { "Patch_A", -3.5, -322, 86 }, { "Patch_B", -3.4, -262, -3 }, { "Patch_A", 3, -366, 8 } } do put(q[1], yaw(V3(q[2], 102.155, q[3]), q[4]), nil, road) end

------------------------------------------------------------------ report or build
local o = {}
for k, n in stats do o[#o + 1] = k .. " " .. n end
table.sort(o)
local kits, tris = {}, 0
for _, k in { "Tanks", "Ground", "Walls", "Pipes" } do local f = SS.R55_Kits:FindFirstChild(k) if f then for _, m in f:GetChildren() do kits[m.Name] = m end else note("kit not in Studio yet: " .. k) end end
local head = ("puts %d clones %d paint %d\n"):format(#puts, #clones, #paint)
if DRY then return head .. table.concat(o, "\n") .. "\nNOTES\n" .. table.concat(notes, "\n") end
assert(not SS.BackupR55:FindFirstChild("YardTanks"), "already built")
for _, p in puts do assert(kits[p[1]], "no kit part " .. p[1]) end
for _, p in paint do if p[2].MaterialVariant then assert(game:GetService("MaterialService"):FindFirstChild(p[2].MaterialVariant, true), p[2].MaterialVariant) end end
local bak = Instance.new("Folder")
bak.Name = "YardTanks"
for d in drops do local c = d:Clone() c:SetAttribute("BackupOf", d:GetFullName()) c.Parent = bak end
bak.Parent = SS.BackupR55
local folders = {}
local function folder(parent) local f = folders[parent] if not f then f = Instance.new("Folder") f.Name = "R55_Tanks" folders[parent] = f end return f end
for i, p in puts do
	local q = kits[p[1]]:Clone()
	q.Size *= p[3]
	q.CFrame = p[2] * CFrame.new(q:GetAttribute("R55At") * p[3])
	q:SetAttribute("R55At", nil)
	q.Parent = folder(p[4])
	if i % 300 == 0 then task.wait() end
end
for _, c in clones do
	local q = c[1]:Clone()
	q.Anchored, q.CanCollide, q.CanTouch, q.CanQuery = true, false, false, false
	if c[3] then q.Position += c[3] end
	if c[4] then for k, v in c[4] do q[k] = v end end
	q.Parent = folder(c[2])
end
for parent, f in folders do f.Parent = parent task.wait() end
for d, pos in moves do d:SetAttribute("R55From", d.CFrame) d.CFrame = d.CFrame.Rotation + pos end
for _, p in paint do for k, v in p[2] do p[1]:SetAttribute("R55Old" .. k, p[1][k]) p[1][k] = v end end
for d in ghosts do d:SetAttribute("R55Transparency", d.Transparency) d.Transparency, d.CastShadow = 1, false d:SetAttribute("R55Collider", true) end
for d in drops do d:Destroy() end
game:GetService("ChangeHistoryService"):SetWaypoint("R55 tanks, walls and ground")
return head .. "built"
