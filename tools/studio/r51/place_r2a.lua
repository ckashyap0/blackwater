-- R51 Floor 2 Room 2 (Clearwell): place the structure kit L2H_KitR2A in Level2_R50.
-- Run once in Edit (tools/studio/studio_bridge.py luau place_r2a.lua). Coordinates: tasks/sheets/floor2_layout.md.
local SS = game:GetService("ServerStorage")
local CS = game:GetService("CollectionService")
local L = workspace.BlackwaterAuthoring.Level2_R50
local kit = SS.R51_Kits.L2H_KitR2A
assert(not L["06_Props"]:FindFirstChild("Clearwell"), "already placed")
local Y0, G = -804, -780

local function folder(parent, name)
	local f = parent:FindFirstChild(name) or Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end
local props = folder(L["06_Props"], "Clearwell")
local galF = folder(L["02_Gallery"], "Clearwell")
local lightF = folder(L["08_Lighting"], "Clearwell")
local colF = folder(L["01_Shell"].Clearwell, "Colliders")

local function put(name, cf, parent, sx, sy, sz)
	local src = kit:FindFirstChild("L2H_" .. name)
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
	p:SetAttribute("R51Room", 2)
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
local report = {}
local function note(s)
	report[#report + 1] = s
end

-- 1. Columns: 12 x 12 grid, front (stencil face) toward the arrival gallery (+Z)
local XS = { -99, -81, -63, -45, -27, -9, 9, 27, 45, 63, 81, 99 }
local LET = { "A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", "M" }
local colsF = folder(props, "Columns")
local ARIMO = Font.new("rbxasset://fonts/families/Arimo.json", Enum.FontWeight.Bold)
local nCol = 0
for i, x in XS do
	for j = 1, 12 do
		local z = -90 - 18 * (j - 1)
		local pos = Vector3.new(x, Y0, z)
		local cf = CFrame.lookAt(pos, pos + Vector3.zAxis)
		local c = put("Column", cf, colsF)
		c.Name = "L2H_Column_" .. LET[i] .. j
		c:SetAttribute("GridRef", LET[i] .. j)
		collider("ColumnCol", CFrame.new(x, Y0 + 15.35, z), Vector3.new(2.5, 30.7, 2.5))
		local s = Instance.new("Part")
		s.Name = "Stencil"
		s.Anchored = true
		s.CanCollide = false
		s.CanQuery = false
		s.CanTouch = false
		s.CastShadow = false
		s.Transparency = 1
		s.Size = Vector3.new(1.5, 1.5, 0.05)
		s.CFrame = cf * CFrame.new(0, 25.75, -1.25 - 0.03)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 80
		gui.MaxDistance = 70
		gui.LightInfluence = 1
		local t = Instance.new("TextLabel")
		t.Name = "Label"
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.FontFace = ARIMO
		t.TextScaled = true
		t.Text = LET[i] .. j
		t.TextColor3 = Color3.fromRGB(30, 28, 26)
		t.TextTransparency = 0.22
		t.Parent = gui
		gui.Parent = s
		s.Parent = c
		nCol += 1
	end
	task.wait()
end
note("columns " .. nCol)

-- 2. Depth gauges on the rows nearest each gallery (every other column), on the face toward the gallery
local gF = folder(props, "DepthGauges")
local nG = 0
local function gauge(x, z, n)
	local p = Vector3.new(x, Y0, z) + n * 1.255
	put("DepthGauge", CFrame.lookAt(p, p + n), gF)
	nG += 1
end
for i = 1, 12, 2 do
	gauge(XS[i], -90, Vector3.zAxis)
	gauge(XS[i + 1], -288, -Vector3.zAxis)
end
for j = 1, 12, 2 do
	gauge(99, -90 - 18 * (j - 1), Vector3.xAxis)
end
note("gauges " .. nG)
task.wait()

-- 3. Wall panels, 0.03 proud of the wall Parts; the two west panels round the corridor door become a TankWall liner
local wF = folder(props, "WallPanels")
local nW = 0
local function panelRow(start, along, n, width, look, skip)
	for i = 0, n - 1 do
		if not (skip and skip[i]) then
			local c = start + along * (width * (i + 0.5))
			local wp = put(i % 2 == 0 and "WallPanel" or "WallPanelB", CFrame.lookAt(c, c + look), wF, width / 24, 1, 1)
			wp:SetAttribute("Embedded", true) -- kit note: face on the wall plane, returns recessed 0.5 into the wall
			nW += 1
		end
	end
end
panelRow(Vector3.new(-115, Y0, -72.03), Vector3.xAxis, 10, 23, -Vector3.zAxis, { [4] = true, [5] = true })
panelRow(Vector3.new(-115, Y0, -311.97), Vector3.xAxis, 10, 23, Vector3.zAxis)
panelRow(Vector3.new(114.97, Y0, -72), -Vector3.zAxis, 10, 24, -Vector3.xAxis)
panelRow(Vector3.new(-114.97, Y0, -72), -Vector3.zAxis, 10, 24, Vector3.xAxis)
local function liner(name, x0, x1, y0, y1)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Material = Enum.Material.Concrete
	p.MaterialVariant = "BW2_TankWall"
	p.Color = Color3.fromRGB(150, 148, 142)
	p.Size = Vector3.new(x1 - x0, y1 - y0, 0.03)
	p.Position = Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, -72.015)
	p:SetAttribute("R51Room", 2)
	p.Parent = L["01_Shell"].Clearwell -- wall surface, so PropCheck counts it as structure
end
liner("DoorLiner_Low", -23, 23, -804, -780)
liner("DoorLiner_S", -23, -4, -780, -770)
liner("DoorLiner_N", 4, 23, -780, -770)
liner("DoorLiner_Head", -4, 4, -772, -770)
note("wall panels " .. nW)
task.wait()

-- 4. Gallery decks (deck top -780; origin on the wall line, LookVector away from the wall)
local nD = 0
local function decks(from, to, n, look)
	local d = to - from
	local w = d.Magnitude / n
	local u = d.Unit
	for i = 0, n - 1 do
		local c = from + u * (w * (i + 0.5))
		local cf = CFrame.lookAt(c, c + look)
		put("GalleryDeck", cf, galF, w / 12, 1, 1)
		collider("DeckCol", cf * CFrame.new(0, -0.2, -4), Vector3.new(w, 0.4, 8))
		nD += 1
	end
end
decks(Vector3.new(-115, G, -72), Vector3.new(107, G, -72), 18, -Vector3.zAxis)
decks(Vector3.new(115, G, -80), Vector3.new(115, G, -304), 19, -Vector3.xAxis)
decks(Vector3.new(107, G, -312), Vector3.new(-115, G, -312), 18, Vector3.zAxis)
local corner1 = CFrame.fromMatrix(Vector3.new(115, G, -72), Vector3.new(0, 0, -1), Vector3.yAxis)
local corner2 = CFrame.fromMatrix(Vector3.new(115, G, -312), Vector3.new(-1, 0, 0), Vector3.yAxis)
put("GalleryDeckCorner", corner1, galF)
put("GalleryDeckCorner", corner2, galF)
collider("DeckCol", CFrame.new(111, G - 0.2, -76), Vector3.new(8, 0.4, 8))
collider("DeckCol", CFrame.new(111, G - 0.2, -308), Vector3.new(8, 0.4, 8))
put("HandrailCorner", corner1 * CFrame.new(7.9, 0, -7.9), galF)
put("HandrailCorner", corner2 * CFrame.new(7.9, 0, -7.9), galF)
note("decks " .. nD .. " + 2 corners")
task.wait()

-- 5. Handrails (rail line 7.9 from the wall). Gaps: stair top (x 15.5..20.5, west), division walk (x -2.5..2.5, west and east)
local nR = 0
local function rails(from, to, look)
	local d = to - from
	local len = d.Magnitude
	local n = math.max(1, math.floor(len / 12 + 0.5))
	local w = len / n
	local u = d.Unit
	for i = 0, n - 1 do
		local c = from + u * (w * (i + 0.5))
		put("Handrail", CFrame.lookAt(c, c + look), galF, w / 12, 1, 1)
		nR += 1
	end
	local mid = (from + to) / 2
	collider("RailCol", CFrame.lookAt(mid, mid + look) * CFrame.new(0, 1.85, 0), Vector3.new(len, 3.7, 0.3))
end
local function railEnd(p, u, look)
	local right = look:Cross(Vector3.yAxis)
	local flipped = right:Dot(u) < 0
	local e = put("HandrailEnd", CFrame.lookAt(p, p + (flipped and -look or look)), galF)
	if flipped then
		e:SetAttribute("R51FlippedEnd", true) -- shoe sits on the deck side; needs a mirrored end piece (batch B)
	end
end
local zW, xN, zE = -79.9, 107.1, -304.1
local X, Z = Vector3.xAxis, Vector3.zAxis
-- west gallery (look -Z)
rails(Vector3.new(-114.95, G, zW), Vector3.new(-3.5, G, zW), -Z)
railEnd(Vector3.new(-2.5, G, zW), -X, -Z)
railEnd(Vector3.new(2.5, G, zW), X, -Z)
rails(Vector3.new(3.5, G, zW), Vector3.new(14.5, G, zW), -Z)
railEnd(Vector3.new(15.5, G, zW), -X, -Z)
railEnd(Vector3.new(20.5, G, zW), X, -Z)
rails(Vector3.new(21.5, G, zW), Vector3.new(106.1, G, zW), -Z)
-- north gallery (look -X)
rails(Vector3.new(xN, G, -80.9), Vector3.new(xN, G, -303.1), -X)
-- east gallery (look +Z)
rails(Vector3.new(106.1, G, zE), Vector3.new(3.5, G, zE), Z)
railEnd(Vector3.new(2.5, G, zE), X, Z)
railEnd(Vector3.new(-2.5, G, zE), -X, Z)
rails(Vector3.new(-3.5, G, zE), Vector3.new(-114.95, G, zE), Z)
note("rail sections " .. nR)
task.wait()

-- 6. Stair from the west gallery into Cell 1 (x 18), walk ramps from the manifest
local stairCF = CFrame.lookAt(Vector3.new(18, G, -80), Vector3.new(18, G, -81))
local stF = folder(galF, "Stair")
for _, nm in { "Stair", "Stair_Grating", "Stair_Guard" } do
	put(nm, stairCF, stF)
end
local a = math.atan2(12, 16)
collider("StairRamp1", stairCF * CFrame.new(0, -6, -8) * CFrame.Angles(-a, 0, 0) * CFrame.new(0, -0.2, 0), Vector3.new(3.5, 0.4, 20))
collider("StairLanding", stairCF * CFrame.new(0, -12.2, -18), Vector3.new(3.5, 0.4, 4))
collider("StairRamp2", stairCF * CFrame.new(0, -18, -28) * CFrame.Angles(-a, 0, 0) * CFrame.new(0, -0.2, 0), Vector3.new(3.5, 0.4, 20))

-- 7. Main ladder on the Cell 1 face of the division wall, up to the walk (26 above the floor)
local ladCF = CFrame.lookAt(Vector3.new(2, Y0, -100), Vector3.new(3, Y0, -100))
put("FixedLadder", ladCF, galF, 1, 26 / 24, 1).Name = "L2H_FixedLadder_Main"
collider("LadderTruss", CFrame.new(2.9, Y0 + 13, -100), Vector3.new(2, 26, 2), true)
-- second ladder (brief: "the stair and two ladders down into Cell 1"), same face near the sump end
local lad2CF = CFrame.lookAt(Vector3.new(2, Y0, -280), Vector3.new(3, Y0, -280))
put("FixedLadder", lad2CF, galF, 1, 26 / 24, 1).Name = "L2H_FixedLadder_South"
collider("LadderTruss_South", CFrame.new(2.9, Y0 + 13, -280), Vector3.new(2, 26, 2), true)

-- 8. Division walk ends: ramp up from the west deck, a temporary bridge over the outlet sump to the east deck
local function plate(name, cf, size, wedge)
	local p = wedge and Instance.new("WedgePart") or Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Material = Enum.Material.DiamondPlate
	p.MaterialVariant = "BW3_CheckerPlate"
	p.Color = Color3.fromRGB(120, 122, 122)
	p.Size = size
	p.CFrame = cf
	p:SetAttribute("R51Placeholder", "batch B: steel steps and sump bridge")
	p.Parent = galF
end
plate("WalkRampWest", CFrame.new(0, G + 1, -77) * CFrame.Angles(0, math.pi, 0), Vector3.new(4, 2, 6), true)
plate("SumpBridge", CFrame.new(0, -778.2, -300), Vector3.new(4, 0.4, 8), false)
plate("WalkRampEast", CFrame.new(0, G + 1, -307), Vector3.new(4, 2, 6), true)
task.wait()

-- 9. Lights: bulkheads on the gallery walls (2 of 3 lit), festoon lines in Cell 1 (1 in 2 lit), division-walk bulkheads, one hero shadow at the stair
local nL, nLit = 0, 0
local function bulk(p, look, lit)
	local b = put("BulkheadLamp", CFrame.lookAt(p, p + look), lightF)
	nL += 1
	local sa = b:FindFirstChildOfClass("SurfaceAppearance")
	if lit then
		local l = Instance.new("PointLight")
		l.Range = 16
		l.Brightness = 0.9
		l.Color = Color3.fromRGB(255, 214, 170)
		l.Shadows = false
		l.Parent = b
		CS:AddTag(b, "BWLamp")
		nLit += 1
	else
		if sa then
			sa.EmissiveStrength = 0
		end
		b:SetAttribute("R51Dead", true)
	end
end
local hy = G + 7
for k = 0, 9 do
	bulk(Vector3.new(-115 + 12 + 24 * k, hy, -72.05), -Z, k % 3 ~= 2)
	bulk(Vector3.new(114.95, hy, -84 - 24 * k), -X, k % 3 ~= 1)
	bulk(Vector3.new(-115 + 12 + 24 * k, hy, -311.95), Z, k % 3 ~= 0)
end
local fF = folder(lightF, "Festoons")
local nF = 0
for _, x in { 27, 63 } do
	for s = 0, 10 do
		-- tie eyes on the column faces (shaft radius 1.25), not the column centres: span 15.5 of the kit's 18
		local K = 15.5 / 18
		local p1 = Vector3.new(x, Y0 + 12, -90 - 18 * s - 1.25)
		local cf = CFrame.lookAt(p1, p1 + X)
		put("FestoonCable", cf, fF, K, 1, 1):SetAttribute("R51FaceToFace", true)
		local lamp = put("FestoonLamp", cf * CFrame.new(-9 * K, -1.1, 0), fF)
		nF += 1
		local sa = lamp:FindFirstChildOfClass("SurfaceAppearance")
		-- every other lamp lit (R51 captures: 1 in 3 left ~40 studs of dark; brief allows ~20)
		if (s + (x == 63 and 1 or 0)) % 2 == 0 then
			local l = Instance.new("PointLight")
			l.Range = 18
			l.Brightness = 0.8
			l.Color = Color3.fromRGB(255, 196, 140)
			l.Shadows = false
			l.Parent = lamp
			CS:AddTag(lamp, "BWLamp")
			nLit += 1
		else
			if sa then
				sa.EmissiveStrength = 0
			end
			lamp:SetAttribute("R51Dead", true)
		end
	end
end
-- division-wall walk: bulkheads on the walk-facing faces of the x +-9 columns, 3.5 above the walk, above full water
local wlF = folder(lightF, "WalkLamps")
for k = 0, 10, 2 do
	local sx = (k % 4 == 0) and 1 or -1
	local pos = Vector3.new(sx * (9 - 1.25), G + 2 + 3.5, -90 - 18 * k)
	local b = put("BulkheadLamp", CFrame.lookAt(pos, pos + Vector3.new(-sx, 0, 0)), wlF)
	local l = Instance.new("PointLight")
	l.Range = 16
	l.Brightness = 0.9
	l.Color = Color3.fromRGB(255, 214, 170)
	l.Shadows = false
	l.Parent = b
	CS:AddTag(b, "BWLamp")
	nL += 1
	nLit += 1
end
local hero = Instance.new("Part")
hero.Name = "L2H_StairHeroLight"
hero.Anchored = true
hero.CanCollide = false
hero.CanQuery = false
hero.CanTouch = false
hero.CastShadow = false
hero.Transparency = 1
hero.Size = Vector3.new(0.2, 0.2, 0.2)
hero.CFrame = CFrame.lookAt(Vector3.new(18, G + 8, -73), Vector3.new(18, Y0 + 6, -100))
local sp = Instance.new("SpotLight")
sp.Face = Enum.NormalId.Front
sp.Angle = 70
sp.Range = 40
sp.Brightness = 1.4
sp.Color = Color3.fromRGB(255, 210, 165)
sp.Shadows = true
sp:SetAttribute("BWHeroShadow", true)
sp.Parent = hero
hero.Parent = lightF
note("bulkheads " .. nL .. ", festoon lamps " .. nF .. ", lit " .. nLit .. " + 1 hero spot")

-- 10. The temporary gallery stub goes (decks replace it)
local stub = L["01_Shell"]:FindFirstChild("TempGalleryStub")
if stub then
	stub.Parent = SS:FindFirstChild("BackupR51") or SS
	stub.Name = "Replaced_TempGalleryStub"
	stub:SetAttribute("BackupOf", "Workspace.BlackwaterAuthoring.Level2_R50.01_Shell.TempGalleryStub")
	stub:SetAttribute("R51ReplacedAt", "2026-12-16")
end
return table.concat(report, "\n")
