-- R55 building parts: dress the yard buildings with the YardWalls kit. DRY = true only counts and checks, and changes nothing.
-- The old wall boxes stay as backing and colliders. Strip ribs, painted streaks and square gutters go to BackupR55.YardWalls.
local DRY = true
local SS = game:GetService("ServerStorage")
local yard = workspace.BlackwaterAuthoring.SurfaceYard
local Y, RIB = Vector3.yAxis, .22
local puts, drops, ghosts, moves, faces, stats, notes = {}, {}, {}, {}, {}, {}, {}
local function count(k, n) stats[k] = (stats[k] or 0) + (n or 1) end
local function put(mesh, cf, scale, parent) puts[#puts + 1] = { mesh, cf, scale or Vector3.one, parent } count(mesh) end
local function drop(d) if not drops[d] then drops[d] = true count("drop " .. d.Name) end end
local function ghost(d) if not (d.CanCollide or #d:GetChildren() > 0) then return drop(d) end if not ghosts[d] then ghosts[d] = true count("ghost " .. d.Name) end end
local function frame(pos, n, up) -- a wall frame: -Z looks out along n
	up = up or Y
	return CFrame.fromMatrix(pos, up:Cross(-n).Unit, up, -n)
end
local function half(d, v) -- half extent of a part along a direction
	local c, s = d.CFrame, d.Size / 2
	return math.abs(c.RightVector:Dot(v)) * s.X + math.abs(c.UpVector:Dot(v)) * s.Y + math.abs(c.LookVector:Dot(v)) * s.Z
end
local X, Z = Vector3.xAxis, Vector3.zAxis
local TILE = { Clad = { "Clad_Sheet", 4, 11, .21 }, Brick = { "Brick_Panel", 7.2, 6, .12 }, Render = { "Render_Panel", 7.2, 6, .1 }, Plinth = { "Plinth_Block", 8, 4, .3 } }
local function wall(d, n, kind, far)
	local t, u = TILE[kind], Y:Cross(-n).Unit
	local w, h = half(d, u) * 2, half(d, Y) * 2
	local nx, ny = math.max(1, math.round(w / t[2])), math.max(1, math.round(h / t[3]))
	local base = d.Position + n * half(d, n) - Y * h / 2
	for i = 1, nx do for j = 1, ny do
		local mesh = kind == "Clad" and (far or base.Y + h * (j - 1) / ny > 120) and "Clad_Plain" or t[1]
		put(mesh, frame(base + u * (w * ((i - .5) / nx - .5)) + Y * (h * (j - 1) / ny), n), Vector3.new(w / nx / t[2], h / ny / t[3], 1), d.Parent)
	end end
	faces[#faces + 1] = { c = base + Y * h / 2, n = n, u = u, w = w, h = h, depth = t[4], d = d }
end
local function kids(path, name) local l = {} for _, d in path:GetChildren() do if d.Name == name and d:IsA("BasePart") then l[#l + 1] = d end end return l end
local function window(f, n, wallAt, off, w, h) -- f the old frame, wallAt a point on the wall face
	local p = f.Position - n * (f.Position - wallAt):Dot(n) + n * off
	put("Win_Steel", frame(p - Y * (h / 2 + .06), n), Vector3.new(w / 3.6, (h + .1) / 3.4, 1), f.Parent)
	ghost(f)
	for _, g in f.Parent:GetChildren() do
		if (g.Name == "Pane" or g.Name == "BrokenPane") and (g.Position - f.Position).Magnitude < 1 then moves[g] = p + Y * 0 + n * .06 count("pane") end
	end
end
local function strip(mesh, len, a, b, n, sy, parent) -- repeat a long part between two points
	local L = (b - a).Magnitude
	local k = math.max(1, math.round(L / len))
	for i = 1, k do put(mesh, frame(a:Lerp(b, (i - .5) / k), n), Vector3.new(L / k / len, sy or 1, 1), parent) end
end
local function fascia(d, n)
	local u = Y:Cross(-n).Unit
	local at, l = d.Position - n * half(d, n) - Y * half(d, Y), half(d, u)
	strip("Flash_Eaves", 8, at - u * l, at + u * l, n, half(d, Y) * 2, d.Parent)
	ghost(d)
end
local function rain(list, n, wallAt, foot) -- gutter, then pipes that step back to the wall
	local g
	for _, d in list do if d.Name == "Gutter" then g = d end end
	if not g then notes[#notes + 1] = "no gutter" return end
	local u = Y:Cross(-n).Unit
	local l = half(g, u)
	strip("Gutter", 8, g.Position - u * l, g.Position + u * l, n, 1, g.Parent)
	ghost(g)
	for _, d in list do
		if d.Name == "PipeShoe" then ghost(d) end
		if d.Name == "Downpipe" then
			local out = (d.Position - wallAt):Dot(n)
			local top, bottom = g.Position.Y - .3, d.Position.Y - half(d, Y)
			local px = d.Position - n * (out - .52)
			local a = Vector3.new(d.Position.X, top, d.Position.Z)
			a += n * (g.Position - a):Dot(n)
			local b = Vector3.new(px.X, top - math.max(.6, (g.Position - px):Dot(n) * .8), px.Z)
			local up_ = (a - b).Unit
			put("Down_Pipe", CFrame.fromMatrix(b, up_:Cross(-n).Magnitude > .1 and up_:Cross(-n).Unit or u, up_), Vector3.new(1, (a - b).Magnitude / 4, 1), d.Parent)
			local base = foot or bottom
			put("Down_Shoe", frame(Vector3.new(px.X, base, px.Z), n), nil, d.Parent)
			local h = b.Y - base - 1.1
			local k = math.max(1, math.round(h / 3.98))
			for i = 1, k do put("Down_Pipe", frame(Vector3.new(px.X, base + 1.1 + h * (i - 1) / k, px.Z), n), Vector3.new(1, h / k / 3.98, 1), d.Parent) end
			ghost(d)
		end
	end
end
local function desc(root, names) local l = {} for _, d in root:GetDescendants() do if d:IsA("BasePart") and names[d.Name] then l[#l + 1] = d end end return l end
local function corner(x, z, y0, y1, nx, nz, parent) -- nx, nz: outward signs of the two walls
	local k = math.max(1, math.round((y1 - y0) / 11))
	for i = 1, k do -- the kit corner points toward -X and -Z
		local r = nx < 0 and (nz < 0 and 0 or 90) or (nz < 0 and -90 or 180)
		put("Flash_Corner", CFrame.new(x, y0 + (y1 - y0) * (i - 1) / k, z) * CFrame.Angles(0, math.rad(r), 0), Vector3.new(1, (y1 - y0) / k / 11, 1), parent)
	end
end

------------------------------------------------------------------ shaft head house
local H = yard["02_ShaftHeadHouse"]
local out = { SideW = -X, SideE = X, FrontL = -Z, FrontR = -Z, Back = Z }
for k, n in out do wall(H.Shell[k .. "Cladding"], n, "Clad", k == "Back") wall(H.Shell[k .. "Plinth"], n, "Plinth") end
wall(H.Shell.FrontHeader, -Z, "Clad")
wall(H.ShaftTower.TowerFront, -Z, "Clad")
wall(H.ShaftTower.TowerBack, Z, "Clad")
for _, d in kids(H.ShaftTower, "TowerSide") do wall(d, d.Position.X > 0 and X or -X, "Clad") end
for _, d in desc(H, { Rib = 1, Girt = 1, Streak = 1, Grime = 1 }) do ghost(d) end
for _, f in kids(H.Facade, "WindowFrame") do window(f, -Z, Vector3.new(0, 0, -10.2), RIB, 3.6, 3) end
for _, f in kids(H.ShaftTower, "WindowFrame") do window(f, -Z, Vector3.new(0, 0, -10.2), RIB, 3.2, 4) end
for _, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
	corner(21 * c[1], c[2] < 0 and -10.2 or 21, 106, 128, c[1], c[2], H.Shell)
	corner(19.8 * c[1], c[2] < 0 and -10.2 or 17.4, 130, 164, c[1], c[2], H.ShaftTower)
end
for i = 0, 3 do put("Ladder_Cage", frame(Vector3.new(-21.21, 108.4 + 4.8 * i, 6), -X), Vector3.new(1, 1, .6), H.Facade) end
for _, d in kids(H.Facade, "Rung") do if d.Position.Y > 108.6 and d.Position.Y < 127.6 then ghost(d) end end

------------------------------------------------------------------ pump house
local P = yard["04_PumpHouse"]
for k, n in { West = -X, East = X, North = Z, South = -Z } do
	for _, d in P.Structure:GetChildren() do
		if d:IsA("BasePart") and d.Name:match("^" .. k) then wall(d, n, d.Name:match("Brick") and "Brick" or "Render") end
	end
end
wall(P.Structure.DoorHeader, -X, "Render")
for _, f in kids(P.Details, "WindowFrame") do
	if f.Size.Z < f.Size.X then window(f, -Z, Vector3.new(0, 0, -57), .1, 3.2, 3) else window(f, -X, Vector3.new(85, 0, 0), .1, 3.2, 3) end
end
for _, d in desc(P.Details, { Streak = 1, Grime = 1, Slat = 1 }) do ghost(d) end
local s = P.Structure.Shutter
put("Shutter", frame(s.Position + X * .15 - Y * s.Size.Y / 2, -X), Vector3.new(1, s.Size.Y / 4.8, 1), P.Structure) ghost(s)
local b = P.Structure.ShutterBox
put("Shutter_Box", frame(b.Position + X * .7 - Y * .75, -X), nil, P.Structure) ghost(b)
for _, d in kids(P.Structure, "Coping") do
	local w = half(d, X)
	strip("Coping", 8, d.Position - X * w - Y * .3, d.Position + X * w - Y * .3, d.Position.Z < -30 and -Z or Z, 1.6, d.Parent) ghost(d)
end

------------------------------------------------------------------ filtration hall and shaft hall
local F = yard["03_FiltrationHall"].Structure
wall(F.BackWall, -X, "Clad", true) wall(F.BackWall, X, "Clad", true)
for _, d in kids(F, "GableCladding") do wall(d, d.Position.Z < -20 and -Z or Z, "Clad", true) end
local S = yard["15_ShaftHall"]
for _, d in S.Shell:GetChildren() do
	local side = d:IsA("BasePart") and d.Name:match("^(%a+)Cladding$") or d:IsA("BasePart") and d.Name:match("^(%a+)Plinth$")
	local n = ({ West = -X, East = X, South = -Z })[side or ""]
	if n then wall(d, n, d.Name:match("Plinth") and "Plinth" or "Clad") end
end
for _, d in desc(S.Facade, { Rib = 1, PlinthCap = 1 }) do ghost(d) end
corner(-26.5, -54.5, 106, 126, -1, -1, S.Shell) corner(38.5, -54.5, 106, 126, 1, -1, S.Shell)

------------------------------------------------------------------ fascias, gutters and pipes, wherever they hang
local function outward(d) -- the thin horizontal direction, away from the building
	local v = half(d, X) < half(d, Z) and X or Z
	return v
end
for _, r in { { H, Vector3.new(0, 0, 5) }, { P, Vector3.new(113, 0, -32) }, { yard["05_ControlBooth"], Vector3.new(31, 0, .8) }, { S, Vector3.new(6, 0, -33) } } do
	for _, d in desc(r[1], { Fascia = 1 }) do local v = outward(d) fascia(d, (d.Position - r[2]):Dot(v) < 0 and -v or v) end
end
local function near(root, y0, y1) local l = {} for _, d in desc(root, { Gutter = 1, Downpipe = 1, PipeShoe = 1 }) do if d.Position.Y > y0 and d.Position.Y < y1 then l[#l + 1] = d end end return l end
local function gutterAt(root, y) for _, d in desc(root, { Gutter = 1 }) do if math.abs(d.Position.Y - y) < .5 then return d end end end
do
	local low = gutterAt(H, 128.4)
	if low then rain({ low }, -Z, Vector3.new(0, 0, -10.2)) end
	local hi, l = gutterAt(H, 164.4), {}
	for _, d in near(H, 128.6, 200) do l[#l + 1] = d end
	if hi then rain(l, -Z, Vector3.new(0, 0, -10.2)) end
	rain(near(P, 0, 999), -Z, Vector3.new(0, 0, -57))
	rain(near(yard["05_ControlBooth"], 0, 999), -X, Vector3.new(24, 0, 0))
end

------------------------------------------------------------------ things mounted flat on a dressed wall would sink into it: bring them out
local seen = {}
for d in drops do seen[d] = true end for d in ghosts do seen[d] = true end for d in moves do seen[d] = true end
for _, f in faces do seen[f.d] = true end
local all = {} -- a spatial query would skip parts with CanQuery off, and most sign pieces have it off
for _, g in yard:GetChildren() do
	if not ({ ["18"] = 1, ["20"] = 1, ["21"] = 1, ["11"] = 1, ["16"] = 1, ["01"] = 1 })[g.Name:sub(1, 2)] then for _, d in g:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 1 and not seen[d] then all[#all + 1] = d end end end
end
for _, f in faces do
	for _, d in all do
		if seen[d] then continue end
		local v = d.Position - f.c
		if math.abs(v:Dot(f.u)) > f.w / 2 or math.abs(v.Y) > f.h / 2 or math.abs(v:Dot(f.n)) > 1 then continue end
		local at = (d.Position - f.c):Dot(f.n)
		local lo, hi = at - half(d, f.n), at + half(d, f.n)
		if hi > f.depth + .25 or lo < -.12 or hi < .01 then continue end -- stands proud already, or is part of the wall
		seen[d] = true
		moves[d] = d.Position + f.n * f.depth
		count("out " .. d.Parent.Name .. "/" .. d.Name)
	end
end

-- brackets from the pipe kit sit on the hall's back wall: same depth
local np = yard["03_FiltrationHall"].Pipework:FindFirstChild("R55_Pipes")
if np then for _, d in np:GetChildren() do if d.Name == "Pipe_Strut" then moves[d] = d.Position + (d.Position.X < -112 and X or -X) * .21 count("out strut") end end end

local o = {}
for k, n in stats do o[#o + 1] = k .. " " .. n end
table.sort(o)
local tris = 0
local T = { Clad_Sheet = 696, Clad_Plain = 80, Brick_Panel = 44, Render_Panel = 44, Plinth_Block = 436, Coping = 48, Flash_Corner = 316, Flash_Eaves = 286, Win_Steel = 724, Gutter = 600, Down_Pipe = 296, Down_Shoe = 188, Louvre = 312, Shutter = 508, Shutter_Box = 864, Ladder_Cage = 712 }
for _, p in puts do tris += T[p[1]] end
local head = ("puts %d (%d triangles)\n"):format(#puts, tris)
if DRY then return head .. table.concat(o, "\n") .. "\nNOTES\n" .. table.concat(notes, "\n") end
local kit = SS.R55_Kits.Walls
assert(not SS.BackupR55:FindFirstChild("YardWalls"), "already dressed")
for _, p in puts do assert(kit:FindFirstChild(p[1]), "kit has no " .. p[1]) end
local bak = Instance.new("Folder")
bak.Name = "YardWalls"
for d in drops do local c = d:Clone() c:SetAttribute("BackupOf", d:GetFullName()) c.Parent = bak end
bak.Parent = SS.BackupR55
local folders = {}
for i, p in puts do
	local f = folders[p[4]]
	if not f then f = Instance.new("Folder") f.Name = "R55_Walls" folders[p[4]] = f end
	local q = kit[p[1]]:Clone()
	q.Size *= p[3]
	q.CFrame = p[2] * CFrame.new(q:GetAttribute("R55At") * p[3])
	q:SetAttribute("R55At", nil)
	q.Parent = f
	if i % 300 == 0 then task.wait() end
end
for parent, f in folders do f.Parent = parent task.wait() end
for d, pos in moves do d:SetAttribute("R55From", d.CFrame) d.CFrame = d.CFrame.Rotation + pos end
for d in ghosts do d:SetAttribute("R55Transparency", d.Transparency) d.Transparency, d.CastShadow = 1, false d:SetAttribute("R55Collider", true) end
for d in drops do d:Destroy() end
game:GetService("ChangeHistoryService"):SetWaypoint("R55 building parts")
return head .. "built"
