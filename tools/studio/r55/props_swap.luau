-- R55 yard props and small buildings: containers, totes, transformers, workshop, dosing house, booth, substation, generator, headframe. DRY = true only counts and checks.
-- Baked groups are rebuilt from their original part list in BackupR46, so every piece lands where the first part stood. Old art goes to BackupR55.YardProps.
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

------------------------------------------------------------------ helpers
local yardAt = { W.ChemicalDosing.DosingHouse, W.Workshop, W.Laydown, W.YardProps }
local function list(root, name) local l = {} for _, d in root:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 1 and (not name or d.Name == name) then l[#l + 1] = d end end return l end
local function near(l, name, pos, r) local best, bd for _, p in l do if p.Name == name then local m = (p.Position - pos).Magnitude if m < (bd or r) then best, bd = p, m end end end return best end
local function sheet(mesh, tw, th, d, n, to, y0, y1) -- cover one face of a wall box with panels
	local u, hu = Y:Cross(-n).Unit, 0
	hu = half(d, u) * 2
	local lo, hi = y0 or d.Position.Y - d.Size.Y / 2, y1 or d.Position.Y + half(d, Y)
	local nx, ny = math.max(1, math.round(hu / tw)), math.max(1, math.round((hi - lo) / th))
	local base = d.Position + n * half(d, n)
	for i = 1, nx do for j = 1, ny do put(mesh, frame(V3(base.X, lo + (hi - lo) * (j - 1) / ny, base.Z) + u * hu * ((i - .5) / nx - .5), n), V3(hu / nx / tw, (hi - lo) / ny / th, 1), to) end end
end
local function brick(d, n, to, y0, y1) sheet("Brick_Panel", 7.2, 6, d, n, to, y0, y1) end
local function render(d, n, to, y0, y1) sheet("Render_Panel", 7.2, 6, d, n, to, y0, y1) end
local function clad(d, n, to, y0, y1) sheet("Clad_Sheet", 4, 11, d, n, to, y0, y1) end
local function rack(d, to) local u, len, t = axis(d) local n = math.max(1, math.round(len / 19)) -- column section along any axis
	local x = math.abs(u.Y) > .95 and X or u:Cross(Y).Unit
	for i = 1, n do put("Rack_Column", CFrame.fromMatrix(d.Position + u * len * ((i - 1) / n - .5), x, u), V3(t / .9, len / n / 19, t / .9), to) end end
local function strut(d, to) local u, len, t = axis(d) run("Pipe_Strut", 5, d.Position, u, len, t / .3, t / .4, to) end
local function tube(d, to) local u, len, t = axis(d) t = math.max(t, .16) run("Rail_Tube", 6, d.Position, u, len, t / .22, t / .22, to) end
local function pipe(d, to, mesh) local u, len, t = axis(d) run(mesh, 10, d.Position, u, len, t / 2, t / 2, to) end
local function drum(d, to) local u = d.CFrame.RightVector if u.Y < -.5 then u = -u end local x = math.abs(u.Y) > .95 and X or u:Cross(Y).Unit
	put("Drum", CFrame.fromMatrix(d.Position - u * d.Size.X / 2, x, u) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), V3(d.Size.Y / 2.2, d.Size.X / 3, d.Size.Z / 2.2), to) end
local function hue(c) local h, s = c:ToHSV() return h < .06 and "R" or h < .19 and "O" or h < .45 and "G" or "B" end
local function container(box, door, to)
	local s, c = box.Size, box.CFrame
	local u, len, wide = s.X > s.Z and c.RightVector or c.LookVector, math.max(s.X, s.Z), math.min(s.X, s.Z)
	if door and (door - box.Position):Dot(u) < 0 then u = -u end
	local k, v, p = hue(box.Color), u:Cross(Y).Unit, box.Position - Y * s.Y / 2
	local sy = s.Y / 8.5
	for _, a in { v, -v } do for _, q in { -1, 1 } do put("Cont_Side_" .. k, frame(p + a * (wide / 2 - .04) + u * len / 4 * q, a), V3(len / 20, sy, 1), to) end end
	for _, q in { -1, 1 } do put("Cont_Roof_" .. k, CFrame.fromMatrix(p + Y * (s.Y - .1) + u * len / 4 * q, u, Y), V3(len / 20, 1, wide / 8), to) end
	put("Cont_Door_" .. k, frame(p + u * len / 2, u), V3(wide / 8, sy, 1), to)
	put("Cont_End_" .. k, frame(p - u * len / 2, -u), V3(wide / 8, sy, 1), to)
end
local function transformer(pos, dir, size, to) put("Transformer", CFrame.fromMatrix(pos, dir, Y), V3(size, size, size), to) end
local function concrete(d, shade) if d.MaterialVariant == "" then paint[#paint + 1] = { d, { MaterialVariant = "BW_YardSlab", Color = Color3.fromRGB(shade, shade, shade) } } count("surface") end end
local function keep(p, to) clones[#clones + 1] = { p, to, nil, p.Material == Enum.Material.Concrete and { MaterialVariant = "BW_YardSlab", Color = Color3.fromRGB(205, 202, 194) } or nil } count("keep " .. p.Name) end

------------------------------------------------------------------ groups baked in R46, by the kind of model
local kinds = {}
function kinds.ShippingContainer(l, to) local box, bar for _, p in l do if p.Name == "Box" then box = p elseif p.Name == "DoorBars" then bar = p end end container(box, bar and bar.Position, to) end
function kinds.IBCTote(l, to) for _, p in l do if p.Name == "Base" then put("IBC", CFrame.new(p.Position - Y * p.Size.Y / 2) * p.CFrame.Rotation, V3(p.Size.X / 3.9, 1, p.Size.Z / 3.4), to) end end end
function kinds.Transformer(l, to)
	local plinth, tank, cons for _, p in l do if p.Name == "Plinth" then plinth = p elseif p.Name == "Tank" then tank = p elseif p.Name == "Conservator" then cons = p end end
	transformer(plinth.Position - Y * plinth.Size.Y / 2, flat(cons.Position - tank.Position), math.max(plinth.Size.X, plinth.Size.Z) / 9.4, to)
end
function kinds.SpillTray(l, to) for _, p in l do if p.Name == "Drum" then drum(p, to) elseif p.Name == "Sump" then put("Spill_Tray", CFrame.new(p.Position - Y * p.Size.Y / 2) * p.CFrame.Rotation, nil, to) end end end
function kinds.Crate(l, to) for _, p in l do if p.Name == "Box" then put("Crate", CFrame.new(p.Position - Y * p.Size.Y / 2) * p.CFrame.Rotation, p.Size / 4, to) end end end
function kinds.CableDrum(l, to) for _, p in l do if p.Name == "Core" then local f = near(l, "Flange", p.Position, 3) put("Cable_Drum", p.CFrame, V3((p.Size.X + .4) / 2.9, f.Size.Y / 6, f.Size.Z / 6), to) end end end
function kinds.PipeStack(l, to) for _, p in l do if p.Name == "PipeSection" then pipe(p, to, hue(p.Color) == "B" and "Pipe_Blue" or "Pipe_Rust") else keep(p, to) end end end
function kinds.Pallet(l, to)
	local lo, hi = V3(1e9, 1e9, 1e9), -V3(1e9, 1e9, 1e9)
	for _, p in l do local h = V3(half(p, X), half(p, Y), half(p, Z)) lo, hi = lo:Min(p.Position - h), hi:Max(p.Position + h) end
	put("Pallet", CFrame.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2), V3((hi.X - lo.X) / 4, 1, (hi.Z - lo.Z) / 3.4), to)
end
local LOOSE = {}
local SKIP = { DrumRib = 1, Band = 1, WindowJamb = 1, WindowSill = 1, WindowHead = 1, DoorSlat = 1, StringCourse = 1, WindowHeadWall = 1, WindowSillWall = 1, WindowPier = 1, Window = 1, HighBay = 1, Lens = 1 }
local hc = V3(130, 0, -112.5) -- middle of the dosing house
local function outside(d, c) local dx, dz = d.Position.X - c.X, d.Position.Z - c.Z return half(d, X) < half(d, Z) and V3(math.sign(dx), 0, 0) or V3(0, 0, math.sign(dz)) end
for _, n in { "WallW_A", "WallW_B", "WallW_Head", "WallE", "WallS_B", "WallS_Head" } do LOOSE[n] = function(d, to) brick(d, outside(d, hc), to) keep(d, to) end end
function LOOSE.Parapet(d, to)
	local n = outside(d, hc)
	render(d, n, to) render(d, -n, to) keep(d, to)
	local u = Y:Cross(-n).Unit local l = half(d, u) * 2 local k = math.max(1, math.round(l / 8))
	for i = 1, k do put("Coping", frame(d.Position + Y * 1 + u * l * ((i - .5) / k - .5), n), V3(l / k / 8, 1, 1), to) end
end
function LOOSE.Plinth(d, to) local n = outside(d, hc) local u = Y:Cross(-n).Unit local l = half(d, u) * 2 local k = math.max(1, math.round(l / 8)) for i = 1, k do put("Plinth_Block", frame(d.Position - n * half(d, n) - Y * d.Size.Y / 2 + u * l * ((i - .5) / k - .5), n), V3(l / k / 8, d.Size.Y / 4, 1), to) end end
function LOOSE.RollerDoor(d, to) for i = 0, 1 do put("Shutter", frame(d.Position + V3(.15, d.Size.Y * (i / 2 - .5), 0), -X), V3(1, d.Size.Y / 2 / 4.8, 1), to) end end
function LOOSE.DoorBox(d, to) put("Shutter_Box", frame(d.Position + V3(.3, -.75, 0), -X), nil, to) end
function LOOSE.Louvre(d, to) local n = outside(d, d.Position.X > 140 and d.Position.Z > -50 and V3(162, 0, -10) or hc) put("Louvre", frame(d.Position - Y * half(d, Y) - n * half(d, n), n), V3(half(d, Y:Cross(n).Unit) / 2, half(d, Y) / 1.5, 1), to) end
function LOOSE.ExhaustStack(d, to) pipe(d, to, "Pipe_Rust") end
function LOOSE.RoofUnit(d, to) keep(d, to) for _, n in { X, -X, Z, -Z } do local u = Y:Cross(-n).Unit local w = half(d, u) * 2 local k = math.max(1, math.round(w / 4)) for i = 1, k do put("Louvre", frame(d.Position + n * half(d, n) - Y * 1.6 + u * w * ((i - .5) / k - .5), n), V3(w / k / 4.1, 3.2 / 3, 1), to) end end end
for _, n in { "BackWall", "GableN", "GableS_Low", "GableS_High" } do LOOSE[n] = function(d, to) local v = outside(d, V3(162, 0, -10)) clad(d, v, to) clad(d, -v, to) keep(d, to) end end
function LOOSE.RoofSheet(d, to)
	keep(d, to)
	local up = d.CFrame.RightVector if up.Y < 0 then up = -up end
	local n, len, w = d.CFrame.UpVector, d.Size.X, d.Size.Z
	local u = up:Cross(-n).Unit
	for i = 1, 15 do for j = 1, 2 do put("Clad_Sheet", frame(d.Position + n * .1 + u * w * ((i - .5) / 15 - .5) + up * len * ((j - 1) / 2 - .5), n, up), V3(w / 15 / 4, len / 2 / 11, 1), to) end end
end
function LOOSE.Rafter(d, to) run("Rack_Beam", 12.5, d.Position, d.CFrame.RightVector, d.Size.X, 1, 1, to) end
LOOSE.PortalColumn = rack LOOSE.Drum = drum LOOSE.FencePost = tube LOOSE.TopRail = tube LOOSE.DropRod = tube LOOSE.Mast = tube LOOSE.CanopyStrut = tube

local groups = {}
for _, top in bk.YardBake2:GetChildren() do
	local of = top:GetAttribute("BackupOf") or ""
	local root = of:find("DosingHouse") and yardAt[1] or of:find("17_Works.Workshop") and yardAt[2] or of:find("17_Works.Laydown") and yardAt[3] or of:find("17_Works.YardProps") and yardAt[4]
	if root and not kinds[top.Name] then -- single models are in the backup a second time, inside their group
		local by = {}
		for _, p in list(top) do local m = p.Parent if not by[m] then by[m] = {} end table.insert(by[m], p) end
		for m, l in by do
			if kinds[m.Name] then kinds[m.Name](l, root)
			else for _, p in l do if LOOSE[p.Name] then LOOSE[p.Name](p, root) elseif not SKIP[p.Name] then keep(p, root) end end end
		end
	end
end
for _, r in yardAt do for _, d in r:GetDescendants() do if d:IsA("MeshPart") and d.Name:match("^Bake_") then drop(d) end end end

------------------------------------------------------------------ dosing house front and back, where the live parts stand
do
	local D = yardAt[1]
	for _, d in D:GetChildren() do
		if not d:IsA("BasePart") or d.Transparency == 1 then continue end
		local n = V3(0, 0, d.Position.Z > -112 and 1 or -1)
		if d.Name == "WindowSillWall" then brick(d, n, D)
		elseif d.Name == "WindowPier" then brick(d, n, D, 113, 118)
		elseif d.Name == "Window" then
			local face = V3(d.Position.X, 0, n.Z > 0 and -95 or -130)
			put("Render_Panel", frame(face + Y * 116, n), V3(4.4 / 7.2, 2 / 6, 1), D) -- concrete lintel
			put("Win_Steel", frame(face + Y * (d.Position.Y - 1.56) + n * .1, n), V3(4.4 / 3.6, 3.1 / 3.4, 1), D)
			paint[#paint + 1] = { d, { Size = V3(4.4, 3, .06) } }
			moves[d] = V3(d.Position.X, d.Position.Y, face.Z) + n * .16
		elseif d.Name:match("^Window") then ghost(d) if d.Name == "WindowHeadWall" then ghosts[d] = nil end end
	end
end

------------------------------------------------------------------ back yard
do
	local S, G, T = yard["09_BackYard"].Substation, yard["09_BackYard"].Generator, yard["09_BackYard"].Storage
	for _, d in list(S) do
		local n = d.Name
		if n == "TransformerTank" then local pad = near(list(S), "TransformerPad", d.Position, 6) transformer(pad.Position - Y * .3, Z, .82, S) ghost(d)
		elseif n == "TransformerPad" or n == "Radiator" or n == "Bushing" or n == "Shed" then ghost(d)
		elseif n == "GantryLeg" then rack(d, S) ghost(d)
		elseif n == "GantryBeam" then run("Rack_Beam", 12.5, d.Position, d.CFrame.RightVector, d.Size.X, 1, 2, S) ghost(d)
		elseif n == "FencePost" then tube(d, S) ghost(d)
		elseif n == "Gravel" then paint[#paint + 1] = { d, { MaterialVariant = "BW_YardGravel", Color = Color3.fromRGB(225, 225, 225) } } end
	end
	for _, d in list(G) do
		local n = d.Name
		if n == "Walls" then for _, v in { X, -X, Z, -Z } do render(d, v, G) end
		elseif n == "Louvre" then put("Louvre", frame(d.Position - Y * 2 + X * .05, -X), V3(.8, 4 / 3, 1), G) ghost(d)
		elseif n == "Stack" then pipe(d, G, "Pipe_Rust") ghost(d)
		elseif n == "Flue" then pipe(d, G, "Pipe_Grey") ghost(d)
		elseif n == "StackBand" then put("Pipe_FlangeL", along(d.Position, Y), V3(1, 1.62, 1.62), G) ghost(d)
		elseif n == "Roof" or n == "StackBase" then concrete(d, 200) end
	end
	for _, d in list(T) do
		local n = d.Name
		if n == "Container" then container(d, nil, T) ghost(d) elseif n == "Rib" then ghost(d)
		elseif n == "Drum" then drum(d, T) ghost(d)
		elseif n == "Skip" then put("Skip", CFrame.new(d.Position - Y * d.Size.Y / 2) * d.CFrame.Rotation, d.Size / V3(10, 4, 6), T) ghost(d)
		elseif n == "Pallet" then for i = 0, math.round(d.Size.Y / .6) - 1 do put("Pallet", CFrame.new(d.Position - Y * (d.Size.Y / 2 - .6 * i)) * CFrame.Angles(0, rng:NextNumber(-.05, .05), 0), V3(.5, 1.09, 2.4 / 3.4), T) end ghost(d) end
	end
end

------------------------------------------------------------------ control booth and its stair
do
	local B, A = yard["05_ControlBooth"].Structure, yard["05_ControlBooth"].Access
	local c = V3(31, 0, 1)
	for _, d in list(B) do
		local n = d.Name
		if n == "WallLow" or n == "WallMid" or n == "Header" or n == "WallEast" or n == "DoorHead" then sheet("Booth_Panel", 4.7, 3.2, d, outside(d, c), B)
		elseif n == "Leg" then rack(d, B) ghost(d) elseif n == "Brace" then strut(d, B) ghost(d) elseif n == "LegFoot" then concrete(d, 205) end
	end
	local l = list(A)
	for _, d in l do
		local n = d.Name
		if n == "PlatformLeg" or n == "SupportPost" then rack(d, A) ghost(d)
		elseif n == "CrossTie" then strut(d, A) ghost(d) elseif n == "LampPost" or n == "LampArm" then tube(d, A) ghost(d)
		elseif n == "Tread" then
			local nose = near(l, "Nosing", d.Position, 1.4)
			put("Stair_Tread", frame(d.Position + Y * d.Size.Y / 2, flat(nose.Position - d.Position)), V3(half(d, X) * 2 / 3, 1, half(d, Z) * 2 / 1.05), A) ghost(d)
		elseif n == "Nosing" or n == "BasePlate" then ghost(d)
		elseif n == "Stringer" then for i = 1, 2 do put("Stair_Stringer", d.CFrame * CFrame.new(0, 0, d.Size.Z * (i / 2 - .75)), V3(1, 1, d.Size.Z / 16), A) end ghost(d) end
	end
end

------------------------------------------------------------------ headframe over the shaft, gate piers
do
	local H, E = yard["02_ShaftHeadHouse"].Headframe, yard["14_Enclosure"].Gate
	for _, d in list(H) do
		local n = d.Name
		if n == "Leg" or n == "Backstay" then rack(d, H) ghost(d) elseif n == "Brace" or n == "Ring" or n == "StayTie" then strut(d, H) ghost(d) elseif n == "BackstayFooting" then concrete(d, 200) end
	end
	for _, d in list(E) do if d.Name == "GatePier" then render(d, X, E) render(d, -X, E) render(d, Z, E) render(d, -Z, E) end end
end

------------------------------------------------------------------ report or build
local o = {}
for k, n in stats do o[#o + 1] = k .. " " .. n end
table.sort(o)
local kits, tris = {}, 0
for _, k in { "Tanks", "Ground", "Walls", "Pipes", "Props" } do local f = SS.R55_Kits:FindFirstChild(k) if f then for _, m in f:GetChildren() do kits[m.Name] = m end else note("kit not in Studio yet: " .. k) end end
local head = ("puts %d clones %d paint %d\n"):format(#puts, #clones, #paint)
if DRY then return head .. table.concat(o, "\n") .. "\nNOTES\n" .. table.concat(notes, "\n") end
assert(not SS.BackupR55:FindFirstChild("YardProps"), "already built")
for _, p in puts do assert(kits[p[1]], "no kit part " .. p[1]) end
for _, p in paint do if p[2].MaterialVariant then assert(game:GetService("MaterialService"):FindFirstChild(p[2].MaterialVariant, true), p[2].MaterialVariant) end end
local bak = Instance.new("Folder")
bak.Name = "YardProps"
for d in drops do local c = d:Clone() c:SetAttribute("BackupOf", d:GetFullName()) c.Parent = bak end
bak.Parent = SS.BackupR55
local folders = {}
local function folder(parent) local f = folders[parent] if not f then f = Instance.new("Folder") f.Name = "R55_Props" folders[parent] = f end return f end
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
game:GetService("ChangeHistoryService"):SetWaypoint("R55 yard props")
return head .. "built"
