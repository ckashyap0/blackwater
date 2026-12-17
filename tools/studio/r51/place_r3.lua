-- R51 Floor 2 Room 3 (chlorine room): finishes + props from L2H_KitR3 in Level2_R50, with the floor-script Refs
-- (tasks/Floor2_build_sheet.md: CylinderValve1/2, ChlorLever + ChlorLeverHandle, ChlorLamp1/2, ChlorCorner, Paper P1/P4).
-- Run once in Edit after gen_tiling_r3.lua. Mounting: art/hq/out/room3/REPORT.md.
-- Room: x 117..131 (south face 117 = clearwell north wall, window z -174..-178 y -775..-771, door z -183..-187 to
-- y -773), z -151 (west end) .. -189 (east end), floor -777, ceiling -759. Entry pit + 6 steps at z -182..-188.
local SS = game:GetService("ServerStorage")
local MS = game:GetService("MaterialService")
local A = workspace.BlackwaterAuthoring
local L = A.Level2_R50
local OLD = A.Level2
local kit = SS.R51_Kits.L2H_KitR3
local props
local F, CEIL = -777, -759
local NX, SX, WZ, EZ = 131, 117, -151, -189 -- wall faces
local T = 0.04 -- liner thickness; props mount on the liner face
local X, Z = Vector3.xAxis, Vector3.zAxis
local ARIMO = Font.new("rbxasset://fonts/families/Arimo.json", Enum.FontWeight.Bold)
local function folder(parent, name)
	local f = parent:FindFirstChild(name) or Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end
local colF = folder(L["01_Shell"].ChlorineRoom, "Colliders")
local interF = L["04_Interactables"]

local function put(name, cf, parent, sx, sy, sz, fromKit)
	local src = (fromKit or kit):FindFirstChild("L2H_" .. name)
	assert(src, "kit part missing " .. name)
	local p = src:Clone()
	sx, sy, sz = sx or 1, sy or 1, sz or 1
	if sx ~= 1 or sy ~= 1 or sz ~= 1 then
		local s, po = p.Size, p.PivotOffset.Position
		p.Size = Vector3.new(s.X * sx, s.Y * sy, s.Z * sz)
		p.PivotOffset = CFrame.new(po.X * sx, po.Y * sy, po.Z * sz)
		p:SetAttribute("R51Scale", Vector3.new(sx, sy, sz))
	end
	p:PivotTo(cf)
	p:SetAttribute("R51Room", 3)
	p:SetAttribute("R51Batch", "R3")
	p.Parent = parent
	return p
end
local function collider(name, cf, size, truss)
	local c = truss and Instance.new("TrussPart") or Instance.new("Part")
	c.Name = name
	c.Anchored = true
	c.Transparency = 1
	c.CanCollide = true
	c.CanQuery = true
	c.CanTouch = false
	c.CastShadow = false
	c.Size = size
	c.CFrame = cf
	c:SetAttribute("R51Collider", true)
	c.Parent = colF
	return c
end
props = folder(L["06_Props"], "ChlorineRoom")
assert(not props:FindFirstChild("Drums"), "already placed")
local lampF = folder(L["08_Lighting"], "ChlorineRoom")
local finF = folder(L["01_Shell"].ChlorineRoom, "Finishes")
local shell = L["01_Shell"].ChlorineRoom
local function emb(p) p:SetAttribute("Embedded", true) return p end
local function oldClone(name, cf, parent)
	local o = OLD:FindFirstChild(name, true)
	assert(o, "old instance missing " .. name)
	local c = o:Clone()
	if c:IsA("BasePart") then c.CFrame = cf else c:PivotTo(cf) end
	c:SetAttribute("R51From", "Level2." .. name)
	c.Parent = parent or interF
	return c
end
local function mount(face, u, y) -- a CFrame on a wall face looking into the room; u = the coordinate along the wall
	if face == "N" then local p = Vector3.new(NX - T, y, u) return CFrame.lookAt(p, p - X) end
	if face == "S" then local p = Vector3.new(SX + T, y, u) return CFrame.lookAt(p, p + X) end
	if face == "W" then local p = Vector3.new(u, y, WZ - T) return CFrame.lookAt(p, p - Z) end
	local p = Vector3.new(u, y, EZ + T) return CFrame.lookAt(p, p + Z)
end
local log = {}

-- 1. finishes: banded liners on the four walls (dado 1 / tile 6 / paint to the ceiling), quarry floor, cream ceiling
local DADO = MS.BW2.BW2_ChlorDado.ColorMap
assert(DADO ~= "", "run gen_tiling_r3 first")
local FACE = { N = Enum.NormalId.Left, S = Enum.NormalId.Right, W = Enum.NormalId.Front, E = Enum.NormalId.Back }
local nl = 0
local function liner(face, u0, u1, y0, y1, kind)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	local lu, ly = math.abs(u1 - u0), y1 - y0
	local uc, yc = (u0 + u1) / 2, (y0 + y1) / 2
	if face == "N" or face == "S" then
		p.Size = Vector3.new(T, ly, lu)
		p.Position = Vector3.new(face == "N" and NX - T / 2 or SX + T / 2, yc, uc)
	else
		p.Size = Vector3.new(lu, ly, T)
		p.Position = Vector3.new(uc, yc, face == "W" and WZ - T / 2 or EZ + T / 2)
	end
	if kind == "Dado" then
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.new(1, 1, 1)
		local tx = Instance.new("Texture")
		tx.Texture = DADO
		tx.Face = FACE[face]
		tx.StudsPerTileU, tx.StudsPerTileV = 1, 1
		tx.Parent = p
	else
		p.Material = Enum.Material.Concrete
		p.MaterialVariant = kind == "Tile" and "BW2_ChlorTile" or "BW2_CreamPaint"
		p.Color = Color3.fromRGB(163, 162, 165)
	end
	p.Name = "Liner_" .. face .. "_" .. kind
	p:SetAttribute("R51Room", 3)
	p:SetAttribute("Embedded", true)
	p.Parent = finF
	nl += 1
end
local function bands(face, u0, u1)
	liner(face, u0, u1, F, F + 1, "Dado")
	liner(face, u0, u1, F + 1, F + 7, "Tile")
	liner(face, u0, u1, F + 7, CEIL, "Paint")
end
bands("N", WZ, EZ)
bands("W", SX, NX)
bands("E", SX, NX)
-- south wall: the window (z -174..-178, F+2..F+6), the door (z -183..-187 up to F+4) and the entry pit (z -181.75..-188.25)
liner("S", WZ, -181.75, F, F + 1, "Dado")
liner("S", -188.25, EZ, F, F + 1, "Dado")
liner("S", WZ, -174, F + 1, F + 7, "Tile")
liner("S", -174, -178, F + 1, F + 2, "Tile")
liner("S", -174, -178, F + 6, F + 7, "Tile")
liner("S", -178, -183, F + 1, F + 7, "Tile")
liner("S", -183, -187, F + 4, F + 7, "Tile")
liner("S", -187, EZ, F + 1, F + 7, "Tile")
liner("S", WZ, EZ, F + 7, CEIL, "Paint")
for _, p in shell:GetChildren() do
	if p:IsA("BasePart") and (p.Name:find("Floor") or p.Name:find("Step")) then
		p:SetAttribute("R51VariantFrom", p.MaterialVariant)
		p.Material, p.MaterialVariant, p.Color = Enum.Material.Concrete, "BW2_QuarryFloor", Color3.fromRGB(163, 162, 165)
		p:SetAttribute("R51ShellTemp", nil)
	elseif p:IsA("BasePart") and p.Name == "Ceiling" then
		p:SetAttribute("R51VariantFrom", p.MaterialVariant)
		p.Material, p.MaterialVariant, p.Color = Enum.Material.Concrete, "BW2_CreamPaint", Color3.fromRGB(163, 162, 165)
		p:SetAttribute("R51ShellTemp", nil)
	end
end
table.insert(log, "finishes: " .. nl .. " liners, quarry floor, cream ceiling")

-- 2. drums on scales along the north wall, valve ends to the aisle (-X); CylinderValve1/2 targets on the valves
local dF = folder(props, "Drums")
for i, z in { -159, -165 } do
	local p = Vector3.new(126.8, F, z)
	local cf = CFrame.lookAt(p, p - X)
	put("ContainerScale", cf, dF)
	local dcf = cf * CFrame.new(0, 0.38132, 0)
	put("ChlorContainer", dcf, dF)
	put("ChlorContainer_Lower", dcf, dF)
	local v = put("CylinderValve", dcf * CFrame.new(0, 1.58, -3.16), dF)
	oldClone("CylinderValve" .. i, v:GetPivot())
	collider("ChlorScaleCol" .. i, cf * CFrame.new(0, 1.8, 0), Vector3.new(3.6, 3.6, 8))
end
table.insert(log, "drums + scales + CylinderValve1/2")

-- 3. header on the north wall at hand height (F+4.5) with the isolator in a 3-stud break; ChlorLever turns the handle
local H = F + 4.5
local hF = folder(props, "Header")
for _, z in { -156, -166, -179 } do emb(put("ChlorHeader", mount("N", z, H), hF)) end
emb(put("ChlorHeader", mount("N", -186.5, H), hF, 0.5, 1, 1))
local iso = mount("N", -172.5, H)
emb(put("IsolatorLever", iso, hF))
local hm = Instance.new("Model")
hm.Name = "ChlorLeverHandle"
hm:SetAttribute("Ref", "ChlorLeverHandle")
local hinge = Instance.new("Part")
hinge.Name = "Hinge"
hinge.Anchored, hinge.CanCollide, hinge.CanQuery, hinge.CanTouch, hinge.CastShadow = true, false, false, false, false
hinge.Transparency = 1
hinge.Size = Vector3.new(0.2, 0.2, 0.2)
hinge.CFrame = iso * CFrame.new(0, 0, -0.94) -- on the spindle; local Z = the axis, +90 deg shuts
hinge.Parent = hm
put("IsolatorHandle", hinge.CFrame, hm)
hm.PrimaryPart = hinge
hm.Parent = hF
local lever = oldClone("ChlorLever", iso * CFrame.new(0, 1, -0.94))
lever:SetAttribute("LeverDeg", 90)
-- the 1962 notice above the header beside the lever; Paper P1 behind its glass
local nf = mount("N", -175.6, H + 0.45)
put("NoticeFrame", nf, hF)
put("NoticeFrame_Glass", nf, hF)
local p1 = oldClone("Paper_P1", nf * CFrame.new(0, 1.1, -0.073), hF)
p1.Size = Vector3.new(1.34, 1.94, 0.02)
p1.CanCollide = false
table.insert(log, "header, isolator + ChlorLever/ChlorLeverHandle, notice + Paper_P1")

-- 4. west end: chlorinator cabinet and the low extract grille; south wall: gas detector reading 0.0 ppm
local wF = folder(props, "Plant")
local ch = mount("W", 127, F)
put("Chlorinator", ch, wF)
put("Chlorinator_Tube", ch, wF)
collider("ChlorinatorCol", ch * CFrame.new(0, 3, -0.75), Vector3.new(3, 6, 1.5))
emb(put("ExtractGrille", mount("W", 121.5, F + 0.2), wF))
local gd = mount("S", -163, F + 4)
put("GasDetector", gd, wF)
put("GasDetector_Green", gd, wF)
local red = put("GasDetector_Red", gd, wF)
local rsa = red:FindFirstChildOfClass("SurfaceAppearance")
if rsa then rsa.EmissiveStrength = 0 end
local ov = Instance.new("Part")
ov.Name = "GasDetectorReading"
ov.Anchored, ov.CanCollide, ov.CanQuery, ov.CanTouch, ov.CastShadow = true, false, false, false, false
ov.Transparency = 1
ov.Size = Vector3.new(0.75, 0.368, 0.01)
ov.CFrame = gd * CFrame.new(0, 1.129, -0.56)
local sg = Instance.new("SurfaceGui")
sg.Face = Enum.NormalId.Front
sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
sg.CanvasSize = Vector2.new(300, 147)
sg.LightInfluence = 1
sg.Parent = ov
local tl = Instance.new("TextLabel")
tl.BackgroundTransparency = 1
tl.Size = UDim2.fromScale(1, 1)
tl.Text = "0.0 ppm"
tl.FontFace = ARIMO
tl.TextSize = 54
tl.TextColor3 = Color3.fromRGB(30, 28, 26)
tl.Parent = sg
ov:SetAttribute("R51Room", 3)
ov.Parent = wF
table.insert(log, "chlorinator, extract grille, gas detector 0.0 ppm")

-- 5. east end by the entry: PPE locker (door ajar, Paper P4 in the right cubby), gas mask; shower by the steps
local eF = folder(props, "PPE")
local lp = Vector3.new(126.5, F, EZ + T + 0.75)
local lk = CFrame.lookAt(lp, lp + Z)
put("PPELocker", lk, eF)
put("PPELockerDoor", lk * CFrame.new(-1.153, 0.334, -0.753), eF)
collider("PPELockerCol", lk * CFrame.new(0, 3, 0), Vector3.new(2.4, 6, 1.5))
local p4 = oldClone("Paper_P4", lk * CFrame.new(-0.58, 3.4, 0.66), eF)
p4.Size = Vector3.new(0.9, 1.15, 0.03)
p4.CanCollide = false
put("GasMask", mount("E", 123.6, F + 5.6), eF)
local sp = Vector3.new(117.7, F, -180.2)
put("EmergencyShower", CFrame.lookAt(sp, sp + X), eF)
table.insert(log, "PPE locker + Paper_P4, gas mask, emergency shower")

-- 6. well-glass lamps ChlorLamp1/2 (go out in beat ChlorineOff) and the dark back corner
for i, z in { -158, -176 } do
	local m = Instance.new("Model")
	m.Name = "ChlorLamp" .. i
	m:SetAttribute("Ref", "ChlorLamp" .. i)
	local p = Vector3.new(124, CEIL, z)
	local cf = CFrame.lookAt(p, p + X)
	local body = put("WellGlassLamp", cf, m)
	put("WellGlassLamp_Well", cf, m)
	local at = Instance.new("Attachment")
	at.Name = "Practical"
	at.Parent = body
	at.WorldCFrame = cf * CFrame.new(0, -1.78, 0)
	local pl = Instance.new("PointLight")
	pl.Brightness = 1.5
	pl.Range = 24
	pl.Color = Color3.fromRGB(255, 214, 170)
	pl.Shadows = false
	pl.Parent = at
	m.Parent = lampF
end
oldClone("ChlorCorner", CFrame.new(119.5, F + 3, -153.5))
table.insert(log, "ChlorLamp1/2, ChlorCorner")
return table.concat(log, "\n")
