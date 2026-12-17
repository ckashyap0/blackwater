-- R51 Floor 2 Room 2 (Clearwell): place batch B (hero props + missing structure) from L2H_KitR2B in Level2_R50.
-- Run once in Edit (tools/studio/studio_bridge.py luau place_r2b.lua). Needs place_r2a.lua placed first.
-- Coordinates: tasks/sheets/floor2_layout.md. Mounting numbers: art/hq/out/room2_b/REPORT.md (batch B manifest).
local SS = game:GetService("ServerStorage")
local CS = game:GetService("CollectionService")
local GS = game:GetService("GeometryService")
local A = workspace.BlackwaterAuthoring
local L = A.Level2_R50
local kit = SS.R51_Kits.L2H_KitR2B
local kitA = SS.R51_Kits.L2H_KitR2A
local props = L["06_Props"].Clearwell
assert(not props:FindFirstChild("DrainValves"), "already placed")
local backup = SS.BackupR51
local Y0, G, W = -804, -780, -778 -- tank floor, gallery deck top, division walk top
local X, Z = Vector3.xAxis, Vector3.zAxis
local TODAY = "2026-12-17"

local function folder(parent, name)
	local f = parent:FindFirstChild(name) or Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end
local galF = L["02_Gallery"].Clearwell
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
	p:SetAttribute("R51Batch", "B")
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
local function retire(inst)
	local full = inst:GetFullName()
	inst:SetAttribute("BackupOf", full)
	inst:SetAttribute("R51ReplacedAt", TODAY)
	inst.Name = "Replaced_" .. inst.Name
	inst.Parent = backup
end
local function box(name, x0, x1, y0, y1, z0, z1, variant, parent)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Material = Enum.Material.Concrete
	p.MaterialVariant = variant
	p.Color = Color3.fromRGB(150, 148, 142)
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	p.Position = Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p:SetAttribute("R51Room", 2)
	p.Parent = parent
	return p
end
local function lightPart(name, cf, parent)
	local h = Instance.new("Part")
	h.Name = name
	h.Anchored = true
	h.CanCollide = false
	h.CanQuery = false
	h.CanTouch = false
	h.CastShadow = false
	h.Transparency = 1
	h.Size = Vector3.new(0.2, 0.2, 0.2)
	h.CFrame = cf
	h.Parent = parent
	return h
end
local report = {}
local function note(s)
	report[#report + 1] = s
end

-- 1. Open deck edges: GalleryDeckBare where the walk steps, the sump bridge and the stair leave the decks,
--    with ToeBoard pieces only along the protected edges (rail ends at x +-2.5, stair gap x 15.5..20.5)
local nDeck = 0
local function bare(wallZ, cx)
	for _, d in galF:GetChildren() do
		if d.Name == "L2H_GalleryDeck" then
			local pv = d:GetPivot()
			if math.abs(pv.Position.Z - wallZ) < 0.1 and math.abs(pv.Position.X - cx) < 0.2 then
				local s = d:GetAttribute("R51Scale") or Vector3.one
				put("GalleryDeckBare", pv, galF, s.X, s.Y, s.Z)
				retire(d)
				nDeck += 1
				return
			end
		end
	end
	error("deck not found at x " .. cx .. " z " .. wallZ)
end
local SEC = 222 / 18 -- deck pitch (place_r2a: 18 sections from x -115 to 107)
bare(-72, -115 + SEC * 8.5)
bare(-72, -115 + SEC * 9.5)
bare(-72, -115 + SEC * 10.5)
bare(-312, 107 - SEC * 8.5)
bare(-312, 107 - SEC * 9.5)
local function toe(x0, x1, wallZ, look)
	local c = Vector3.new((x0 + x1) / 2, G, wallZ)
	put("ToeBoard", CFrame.lookAt(c, c + look) * CFrame.new(0, 0, -7.6375), galF, math.abs(x1 - x0) / 12, 1, 1)
end
toe(-115 + SEC * 8, -2.5, -72, -Z)
toe(2.5, 15.5, -72, -Z)
toe(2.5, 107 - SEC * 8, -312, Z)
toe(-2.5, 107 - SEC * 10, -312, Z)
note("bare decks " .. nDeck .. " + 4 toe boards")

-- 2. Mirrored rail ends where place_r2a had to turn a HandrailEnd round
local nEnd = 0
for _, e in galF:GetChildren() do
	if e.Name == "L2H_HandrailEnd" and e:GetAttribute("R51FlippedEnd") then
		put("HandrailEndR", e:GetPivot() * CFrame.Angles(0, math.pi, 0), galF)
		retire(e)
		nEnd += 1
	end
end
note("mirrored rail ends " .. nEnd)
task.wait()

-- 3. West door: WallPanelDoor replaces the four flat DoorLiner Parts. Raised .02 so its sill and head returns are
--    not coplanar with WallWest_Low / WallWest_LinerHead; the side liners step back .02 from the panel's reveal returns.
local doorCF = CFrame.lookAt(Vector3.new(0, Y0 + 0.02, -72.03), Vector3.new(0, Y0 + 0.02, -73.03))
for _, nm in { "WallPanelDoor", "WallPanelDoor_Right" } do
	put(nm, doorCF, props.WallPanels):SetAttribute("Embedded", true)
end
for _, nm in { "DoorLiner_Low", "DoorLiner_S", "DoorLiner_N", "DoorLiner_Head" } do
	retire(shellF[nm])
end
for nm, dx in { WallWest_LinerS = -0.02, WallWest_LinerN = 0.02 } do
	local p = shellF[nm]
	p:SetAttribute("R51From", p.CFrame)
	p.Size -= Vector3.new(0.02, 0, 0)
	p.CFrame += Vector3.new(dx / 2, 0, 0) -- S becomes x -7..-4.02, N 4.02..7
end
note("door panel placed, 4 liners retired")

-- 4. Division walk: steps up from the west deck, bridge over the outlet sump down to the east deck
local stepsCF = CFrame.lookAt(Vector3.new(0, G, -77), Vector3.new(0, G, -78))
local stF = folder(galF, "WalkSteps")
for _, nm in { "WalkSteps", "WalkSteps_Grating", "WalkSteps_Guard" } do
	put(nm, stepsCF, stF)
end
local a = math.atan2(2, 3)
collider("WalkStepsRamp", stepsCF * CFrame.new(0, 1, -1.5) * CFrame.Angles(a, 0, 0) * CFrame.new(0, -0.2, 0), Vector3.new(3.5, 0.4, math.sqrt(13)))
local brCF = CFrame.lookAt(Vector3.new(0, W, -296), Vector3.new(0, W, -297))
local brF = folder(galF, "SumpBridge")
for _, nm in { "SumpBridge", "SumpBridge_Grating", "SumpBridge_Guard" } do
	put(nm, brCF, brF)
end
collider("SumpBridgeDeck", brCF * CFrame.new(0, -0.2, -2.5), Vector3.new(3.5, 0.4, 5))
collider("SumpBridgeRamp", brCF * CFrame.new(0, -1, -6.5) * CFrame.Angles(-a, 0, 0) * CFrame.new(0, -0.2, 0), Vector3.new(3.5, 0.4, math.sqrt(13)))
for _, nm in { "WalkRampWest", "SumpBridge", "WalkRampEast" } do
	local p = galF:FindFirstChild(nm)
	if p and p:GetAttribute("R51Placeholder") then
		retire(p)
	end
end
note("walk steps + sump bridge, placeholders retired")
task.wait()

-- 5. Drain valves A/B on the north gallery (deck x 107..115). Stand faces the rail (-X); the operator stands
--    between the stand and the rail. Wheel is the SpinRef (axle = its local Y, pivot = bbox centre = hub).
local dvF = folder(props, "DrainValves")
local oldI = A:FindFirstChild("Level2") and A.Level2:FindFirstChild("04_Interactables")
for k, z in { A = -144, B = -240 } do
	local base = Vector3.new(111.5, G, z)
	local cf = CFrame.lookAt(base, base - X)
	local m = folder(dvF, "DrainValve" .. k)
	put("DrainValveStand", cf, m)
	local wheel = put("Handwheel", cf * CFrame.new(0, 3.52, 0), m)
	wheel.Name = "DrainWheelProp" .. k
	wheel:SetAttribute("Ref", "DrainWheelProp" .. k)
	put("StandGauge", cf * CFrame.new(1.9, 0, 0.35), m) -- beside the stand (local +X = world -Z), dial toward the rail
	put("StandGauge_Glass", cf * CFrame.new(1.9, 0, 0.35), m)
	collider("DrainStandCol" .. k, cf * CFrame.new(0, 1.85, 0), Vector3.new(1.3, 3.7, 1.3))
	collider("DrainGaugeCol" .. k, cf * CFrame.new(1.9, 1.6, 0.35), Vector3.new(0.5, 3.2, 0.5))
	-- gameplay target + StepHold gauge panel (authored UI copied from the old Level2's)
	local t
	if oldI and oldI:FindFirstChild("DrainValve" .. k) then
		t = oldI["DrainValve" .. k]:Clone()
	else
		t = Instance.new("Part")
		t.Transparency = 1
		t:SetAttribute("EHInteractionLabel", "OPEN DRAIN")
	end
	t.Name = "DrainValve" .. k
	t.Anchored = true
	t.CanCollide = false
	t.Size = Vector3.new(2.3, 0.8, 2.3)
	t.CFrame = wheel.CFrame
	t:SetAttribute("Ref", "DrainValve" .. k)
	t:SetAttribute("SpinRef", "DrainWheelProp" .. k)
	t:SetAttribute("SpinAxis", "Y")
	t:SetAttribute("R51Room", 2)
	t.Parent = interF
	local gsrc = oldI and oldI:FindFirstChild("GaugeDrain" .. k)
	if gsrc then
		local g = gsrc:Clone()
		g.CFrame = CFrame.lookAt(Vector3.new(114.92, G + 4.7, z), Vector3.new(113.92, G + 4.7, z))
		g:SetAttribute("R51Room", 2)
		g.Parent = interF
	else
		note("WARNING no GaugeDrain" .. k .. " template")
	end
end
note("drain valves A/B + gauges")
task.wait()

-- 6. Level board on the west wall beside the door (seen on arrival), stilling tube below it into Cell 1
local lbF = folder(props, "LevelBoard")
local lbCF = CFrame.lookAt(Vector3.new(9, G, -72.03), Vector3.new(9, G, -73.03))
put("LevelBoard", lbCF, lbF)
local FULL_M = 6 -- the tank starts full (20 studs = 6.0 m); the counterweight reads inverted
local ptr = put("LevelPointer", lbCF * CFrame.new(-0.59, 7.30 - 1.10 * FULL_M, -0.17), lbF)
ptr:SetAttribute("R51LevelPointer", true)
ptr:SetAttribute("ZeroCF", lbCF * CFrame.new(-0.59, 7.30, -0.17)) -- 0 m; slide -1.10 studs per metre on local Y
put("StillingTube", lbCF * CFrame.new(-1.16, 0, 0), lbF)
collider("LevelBoardCol", lbCF * CFrame.new(-0.35, 4.21, -0.41), Vector3.new(2.3, 8.4, 0.8))
collider("StillingTubeCol", lbCF * CFrame.new(-1.16, -11.5, -0.8), Vector3.new(0.8, 23, 0.8))

-- 7. Overflow bellmouth on the south wall (Cell 2, lip at 21 just over the water); balancing flap low on the
--    Cell 1 face of the division wall (Cell 2 stays full behind it)
local ovF = folder(props, "Overflow")
local ovCF = CFrame.lookAt(Vector3.new(-114.97, Y0, -180), Vector3.new(-113.97, Y0, -180))
put("OverflowBox", ovCF, ovF):SetAttribute("Embedded", true)
put("OverflowBox_Foot", ovCF, ovF):SetAttribute("Embedded", true)
local flapP = Vector3.new(2, Y0 + 1.3, -190)
put("FlapValve", CFrame.lookAt(flapP, flapP + X), ovF)
collider("FlapValveCol", CFrame.new(2.2, Y0 + 1.3, -190), Vector3.new(0.4, 1.9, 1.9))
task.wait()

-- 8. Roof manholes: two per cell, one open with a work lamp in a small roof void. The slab is cut by CSG
--    (one object, so the soffit tiling has no seams); the original goes to BackupR51.
local MH = { { 36, -135, true }, { 72, -243 }, { -36, -135 }, { -72, -243 } }
local slab = shellF.RoofSlab
local holes = {}
for _, m in MH do
	local h = Instance.new("Part")
	h.Anchored = true
	h.Size = Vector3.new(3.08, 6, 3.08)
	h.Position = Vector3.new(m[1], -768, m[2])
	holes[#holes + 1] = h
end
local ok, res = pcall(function()
	return GS:SubtractAsync(slab, holes, { CollisionFidelity = Enum.CollisionFidelity.Default, SplitApart = false })
end)
assert(ok and res and res[1], "slab subtract failed: " .. tostring(res))
local cut = res[1]
cut.Name = "RoofSlab"
cut.Anchored = true
cut.Material = slab.Material
cut.MaterialVariant = slab.MaterialVariant
cut.Color = slab.Color
cut.UsePartColor = true
for k, v in slab:GetAttributes() do
	cut:SetAttribute(k, v)
end
cut:SetAttribute("R51ManholeCut", 4)
retire(slab)
cut.Parent = shellF
local mhF = folder(props, "Manholes")
for i, m in MH do
	local fcf = CFrame.new(m[1], -770, m[2])
	local f = folder(mhF, "Manhole" .. i)
	put("ManholeFrame", fcf, f)
	if m[3] then
		put("HatchLidOpen", fcf * CFrame.new(0, 4.08, 1.66), f)
	else
		put("ManholeCover", fcf * CFrame.new(0, 4, 0), f)
	end
end
-- roof void over the open hatch (-766..-758, layout sheet), lit by a bulkhead; the shaft spot sits in the sleeve
local o = MH[1]
local vF = folder(shellF, "RoofVoid1")
local vx, vz = o[1], o[2]
box("VoidWallW", vx - 5.5, vx + 5.5, -766, -758, vz + 5, vz + 5.5, "BW2_TankWall", vF)
box("VoidWallE", vx - 5.5, vx + 5.5, -766, -758, vz - 5.5, vz - 5, "BW2_TankWall", vF)
box("VoidWallS", vx - 5.5, vx - 5, -766, -758, vz - 5, vz + 5, "BW2_TankWall", vF)
box("VoidWallN", vx + 5, vx + 5.5, -766, -758, vz - 5, vz + 5, "BW2_TankWall", vF)
box("VoidLid", vx - 5.5, vx + 5.5, -758, -757.5, vz - 5.5, vz + 5.5, "BW2_TankSoffit", vF)
local vb = put("BulkheadLamp", CFrame.lookAt(Vector3.new(vx, -761.5, vz - 4.99), Vector3.new(vx, -761.5, vz - 3.99)), lightF, 1, 1, 1, kitA)
vb.Name = "L2H_RoofVoidLamp"
local vl = Instance.new("PointLight")
vl.Range = 10
vl.Brightness = 0.8
vl.Color = Color3.fromRGB(255, 205, 150)
vl.Shadows = false
vl.Parent = vb
CS:AddTag(vb, "BWLamp")
local shaft = lightPart("L2H_HatchShaftLight", CFrame.lookAt(Vector3.new(vx, -767.2, vz), Vector3.new(vx, Y0, vz)), lightF)
local sp = Instance.new("SpotLight")
sp.Face = Enum.NormalId.Front
sp.Angle = 32
sp.Range = 45
sp.Brightness = 2.6
sp.Color = Color3.fromRGB(255, 200, 145)
sp.Shadows = false
sp.Parent = shaft
CS:AddTag(shaft, "BWLamp")
note("manholes 4 (1 open + roof void), slab cut by CSG")
task.wait()

-- 9. Sampling points over Cell 2 on the west gallery. The riser's clamps bolt to a wall 0.8 behind the pipe, so the
--    riser runs down the tank wall through the deck plate; the tap's two saddles grip a 48 mm upright at local +.326 X
--    (a galvanised post bolted to the deck, made here: there is no handrail post at the wall).
local smF = folder(props, "Sampling")
for _, x in { -40, -76 } do
	local p = Vector3.new(x, G, -72.03 - 0.8)
	local cf = CFrame.lookAt(p, p - Z)
	put("SamplingTap", cf, smF)
	put("SampleRiser", cf, smF):SetAttribute("Embedded", true) -- runs into a floor socket under Cell 2's water
	local up = Instance.new("Part")
	up.Name = "SamplingPost"
	up.Shape = Enum.PartType.Cylinder
	up.Anchored = true
	up.CanCollide = false
	up.CanQuery = false
	up.Material = Enum.Material.Metal
	up.Color = Color3.fromRGB(128, 130, 128)
	up.Size = Vector3.new(1.8, 0.16, 0.16)
	up.CFrame = cf * CFrame.new(0.326, 0.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
	up:SetAttribute("R51Room", 2)
	up.Parent = smF
end

-- 10. Low-pressure sodium lantern on the east wall over the outlet sump: the landmark down the walk
local sodCF = CFrame.lookAt(Vector3.new(0, G + 8.2, -311.97), Vector3.new(0, G + 8.2, -310.97))
local sod = put("SodiumLamp", sodCF, lightF)
local bowl = put("SodiumLamp_Bowl", sodCF, lightF) -- bowl centre is the kit's light point (0,-.55,-2.1)
local pl = Instance.new("PointLight")
pl.Range = 26
pl.Brightness = 1.1
pl.Color = Color3.fromRGB(255, 150, 60)
pl.Shadows = false
pl.Parent = bowl
CS:AddTag(sod, "BWLamp")
CS:AddTag(bowl, "BWLamp")

-- 11. Lost items on the drained Cell 1 floor (dropped when the cell was last drained)
local liF = folder(props, "LostItems")
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { shellF }
for _, it in { { "HardHat", 25, -131, 35 }, { "Glove1974", 52, -170, 110 }, { "HandLamp", 5.6, -112, -20 } } do
	local hit = workspace:Raycast(Vector3.new(it[2], -795, it[3]), Vector3.new(0, -20, 0), rp)
	local y = hit and hit.Position.Y or Y0
	put(it[1], CFrame.new(it[2], y, it[3]) * CFrame.Angles(0, math.rad(it[4]), 0), liF)
end
note("level board, overflow + flap, sampling x2, sodium lamp, lost items 3")
return table.concat(report, "\n")
