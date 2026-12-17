-- R51 Floor 2 Room 2 (Clearwell): place batch C (outlet penstocks, TRUNK MAIN dial, alarm bell, hall beacons,
-- inlet mouth, staff gauge, silt stop + outlet bellmouth) from L2H_KitR2C in Level2_R50, with the floor-script Refs
-- (tasks/Floor2_build_sheet.md section 3). Run once in Edit after place_r2b.lua. Mounting: art/hq/out/room2_c/REPORT.md.
-- Penstocks sit at x +-24 (not +-20): the pump hall door is at x 14..18 on the east deck.
local SS = game:GetService("ServerStorage")
local A = workspace.BlackwaterAuthoring
local L = A.Level2_R50
local OLD = A.Level2["04_Interactables"]
local kit = SS.R51_Kits.L2H_KitR2C
local props = L["06_Props"].Clearwell
assert(not props:FindFirstChild("Outlet"), "already placed")
local Y0, G = -804, -780 -- tank floor, gallery deck top
local X, Z = Vector3.xAxis, Vector3.zAxis
local ARIMO = Font.new("rbxasset://fonts/families/Arimo.json", Enum.FontWeight.Bold)

local function folder(parent, name)
	local f = parent:FindFirstChild(name) or Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end
local lightF = L["08_Lighting"].Clearwell
local shellF = L["01_Shell"].Clearwell
local colF = shellF.Colliders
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
	p:SetAttribute("R51Room", 2)
	p:SetAttribute("R51Batch", "C")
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
local function emb(p) p:SetAttribute("Embedded", true) return p end
local function oldClone(name, cf)
	local o = OLD:FindFirstChild(name, true)
	assert(o, "old interactable missing " .. name)
	local c = o:Clone()
	c.CFrame = cf
	c:SetAttribute("R51From", "Level2." .. name)
	c.Parent = interF
	return c
end
local log = {}

-- 1. outlet penstocks A (Cell 1, x +24) and B (Cell 2, x -24) on the east wall: gate + door on the tank floor,
-- spindle up through the east deck, headstock on the deck, handwheel = OutletWheelProp, target + gauge cloned
local outF = folder(props, "Outlet")
for k, x in { A = 24, B = -24 } do
	local f = folder(outF, "Penstock" .. k)
	local base = Vector3.new(x, Y0, -311.97)
	local gcf = CFrame.lookAt(base, base + Z)
	emb(put("PenstockGate", gcf, f))
	emb(put("PenstockDoor", gcf, f))
	emb(put("PenstockSpindle", gcf * CFrame.new(0, 5.4, 0), f))
	emb(put("PenstockSpindle_Guides", gcf * CFrame.new(0, 5.4, 0), f))
	local hcf = gcf * CFrame.new(0, 24, -0.9)
	emb(put("Headstock", hcf, f))
	local wheel = put("PenstockWheel", hcf * CFrame.new(0, 3.2, -1.3), f)
	wheel.Name = "OutletWheelProp" .. k
	wheel:SetAttribute("Ref", "OutletWheelProp" .. k)
	oldClone("OutletWheel" .. k, wheel.CFrame)
	local gp = Vector3.new(x + 2.3, G + 4.7, -311.93)
	oldClone("GaugeOutlet" .. k, CFrame.lookAt(gp, gp + Z))
	collider("HeadstockCol" .. k, hcf * CFrame.new(0, 2.2, -0.33), Vector3.new(2.4, 4.4, 2.35))
	collider("PenstockGateCol" .. k, gcf * CFrame.new(0, 2.78, -0.63), Vector3.new(4.6, 5.56, 1.25))
end
table.insert(log, "penstocks A/B + OutletWheel/GaugeOutlet targets")

-- 2. TRUNK MAIN dial (Ref OutletGauge on a face overlay: numbers + needle) at x 0 under the sodium lamp, bell beside it
local dp = Vector3.new(0, G + 3.6, -311.97)
local dcf = CFrame.lookAt(dp, dp + Z)
emb(put("TrunkMainDial", dcf, outF))
put("TrunkMainDial_Glass", dcf, outF)
collider("TrunkDialCol", dcf * CFrame.new(0, 0.8, -0.28), Vector3.new(1.6, 3.2, 0.56))
local og = Instance.new("Part")
og.Name = "OutletGauge"
og.Anchored, og.CanCollide, og.CanQuery, og.CanTouch, og.CastShadow = true, false, false, false, false
og.Transparency = 1
og.Size = Vector3.new(1, 1, 0.02)
og.CFrame = dcf * CFrame.new(0, 1.545, -0.55)
og:SetAttribute("Ref", "OutletGauge")
og:SetAttribute("R51Room", 2)
local gui = Instance.new("SurfaceGui")
gui.Name = "Dial"
gui.Face = Enum.NormalId.Front
gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
gui.CanvasSize = Vector2.new(400, 400)
gui.LightInfluence = 1
gui.Parent = og
for i = 0, 5 do
	local a = math.rad(-135 + 54 * i)
	local t = Instance.new("TextLabel")
	t.Name = "N" .. (2 * i)
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Size = UDim2.fromOffset(70, 44)
	t.Position = UDim2.fromOffset(200 + 128 * math.sin(a), 200 - 128 * math.cos(a))
	t.Text = tostring(2 * i)
	t.FontFace = ARIMO
	t.TextSize = 38
	t.TextColor3 = Color3.fromRGB(30, 28, 26)
	t.Parent = gui
end
local unit = Instance.new("TextLabel")
unit.Name = "Unit"
unit.BackgroundTransparency = 1
unit.AnchorPoint = Vector2.new(0.5, 0.5)
unit.Size = UDim2.fromOffset(120, 34)
unit.Position = UDim2.fromOffset(200, 290)
unit.Text = "bar"
unit.FontFace = ARIMO
unit.TextSize = 28
unit.TextColor3 = Color3.fromRGB(60, 56, 50)
unit.Parent = gui
local arm = Instance.new("Frame") -- turns about its centre = the hub
arm.Name = "Needle"
arm.BackgroundTransparency = 1
arm.AnchorPoint = Vector2.new(0.5, 0.5)
arm.Size = UDim2.fromOffset(10, 340)
arm.Position = UDim2.fromOffset(200, 200)
arm.Rotation = -135 + 27 * 3.2 -- reads 3.2 bar
arm.Parent = gui
local bar = Instance.new("Frame")
bar.BorderSizePixel = 0
bar.BackgroundColor3 = Color3.fromRGB(26, 22, 20)
bar.Size = UDim2.fromOffset(10, 190)
bar.Position = UDim2.fromOffset(0, 0)
bar.Parent = arm
local hub = Instance.new("Frame")
hub.Name = "Hub"
hub.BorderSizePixel = 0
hub.BackgroundColor3 = Color3.fromRGB(40, 36, 30)
hub.AnchorPoint = Vector2.new(0.5, 0.5)
hub.Size = UDim2.fromOffset(30, 30)
hub.Position = UDim2.fromOffset(200, 200)
Instance.new("UICorner", hub).CornerRadius = UDim.new(0.5, 0)
hub.Parent = gui
og.Parent = interF
local bp = Vector3.new(2.6, G + 6.0, -311.97)
put("AlarmBell", CFrame.lookAt(bp, bp + Z), outF)
table.insert(log, "TRUNK MAIN dial + OutletGauge face, alarm bell")

-- 3. hall beacons 1..4, one per wall between the bulkhead lamps (SetPieceFX.Beacons spins 'Spinner' and lights them)
local bF = folder(lightF, "Beacons")
local spots = {
	{ Vector3.new(29, G + 7.4, -72.03), -Z },
	{ Vector3.new(114.97, G + 7.4, -192), -X },
	{ Vector3.new(53, G + 7.4, -311.97), Z },
	{ Vector3.new(-114.97, G + 7.4, -192), X },
}
for i, s in spots do
	local m = Instance.new("Model")
	m.Name = "HallBeacon" .. i
	m:SetAttribute("Ref", "HallBeacon" .. i)
	local cf = CFrame.lookAt(s[1], s[1] + s[2])
	put("AmberBeacon", cf, m)
	local dome = put("AmberBeacon_Dome", cf, m)
	local sa = dome:FindFirstChildOfClass("SurfaceAppearance")
	if sa then sa.EmissiveStrength = 0 end -- dark until the beat (BWGlowEmissive keeps the lit value)
	local spin = put("AmberBeacon_Rotor", cf, m)
	spin.Name = "Spinner"
	local sl = Instance.new("SpotLight")
	sl.Enabled = false
	sl.Brightness = 3
	sl.Range = 26
	sl.Angle = 45
	sl.Color = Color3.fromRGB(255, 150, 40)
	sl.Shadows = false
	sl.Face = Enum.NormalId.Front
	sl.Parent = spin
	m.PrimaryPart = dome
	m.Parent = bF
end
table.insert(log, "hall beacons 1-4")

-- 4. inlet mouth on the north wall in Cell 1 (z -192, under beacon 2); Ref part emits into the tank (Top = -X)
local inF = folder(props, "Inlet")
local ip = Vector3.new(114.97, Y0, -192)
local icf = CFrame.lookAt(ip, ip - X)
put("InletMouth", icf, inF)
collider("InletMouthCol", icf * CFrame.new(0, 4.56, -1.62), Vector3.new(6, 9.13, 3.25))
local im = Instance.new("Part")
im.Name = "InletMouth"
im.Anchored, im.CanCollide, im.CanQuery, im.CanTouch, im.CastShadow = true, false, false, false, false
im.Transparency = 1
im.Size = Vector3.new(5, 0.4, 5)
im.CFrame = CFrame.fromMatrix(Vector3.new(115 - 2.5, Y0 + 6, -192), Z, -X)
im:SetAttribute("Ref", "InletMouth")
im:SetAttribute("R51Room", 2)
im.Parent = interF
table.insert(log, "inlet mouth + Ref")

-- 5. staff gauge on the division wall's Cell 1 face; silt stop kerb round the sump; outlet bellmouth in the sump floor
local sF = folder(props, "Sump")
local sg = Vector3.new(2, Y0, -150)
emb(put("StaffGauge", CFrame.lookAt(sg, sg + X), sF))
local sp = Vector3.new(0, Y0, -311.97)
local scf = CFrame.lookAt(sp, sp + Z)
emb(put("SiltStop", scf, sF))
local bm = CFrame.lookAt(Vector3.new(0, -812, -304), Vector3.new(0, -812, -303))
emb(put("OutletBellmouth", bm, sF))
put("OutletBellmouth_Grating", bm, sF)
-- kerb is .75 high; the guard colliders stand 3 high so nobody walks into the 8-deep pit (it has no ladder)
for _, g in {
	{ "SumpGuardW", CFrame.new(0, 1.5, -16.3), Vector3.new(17.2, 3, 0.6) },
	{ "SumpGuardN", CFrame.new(8.3, 1.5, -8.3), Vector3.new(0.6, 3, 16.6) },
	{ "SumpGuardS", CFrame.new(-8.3, 1.5, -8.3), Vector3.new(0.6, 3, 16.6) },
} do
	collider(g[1], scf * g[2], g[3]):SetAttribute("R51Guard", true)
end
table.insert(log, "staff gauge, silt stop + guard, outlet bellmouth")
return table.concat(log, "\n")
