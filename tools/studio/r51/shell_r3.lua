-- R51 Floor 2 Room 3 (chlorine room) concrete shell. Studio Edit, run once via studio_bridge.
-- Layout: tasks/sheets/floor2_layout.md (x 115..131, z -150..-190, floor -777, ceiling -759); brief: floor2_rooms.md section 3.
-- Door (gas-tight, opens out onto the north gallery) at z -183..-187 through the clearwell north wall at deck level (-780),
-- then a landing and 6 steps (0.5 rise) up to the room floor. Inspection window into the tank at z -174..-178, y -775..-771.
-- Wall/floor variants are stand-ins (R51ShellTemp) until the Room 3 kit's tiling sets arrive.
local CHS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local L = workspace.BlackwaterAuthoring.Level2_R50
local shell = L["01_Shell"]
assert(not shell:FindFirstChild("ChlorineRoom"), "Room 3 shell exists already")
local rec = CHS:TryBeginRecording("R51_Room3Shell")

local F = Instance.new("Folder")
F.Name = "ChlorineRoom"
local function box(name, x0, x1, y0, y1, z0, z1, variant, parent)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Material = Enum.Material.Concrete
	p.MaterialVariant = variant or "BW2_CreamBlock"
	p.Color = Color3.fromRGB(163, 162, 165)
	p.Size = Vector3.new(math.abs(x1 - x0), math.abs(y1 - y0), math.abs(z1 - z0))
	p.Position = Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p:SetAttribute("R51Room", 3)
	p:SetAttribute("R51ShellTemp", true)
	p.Parent = parent or F
	return p
end

-- 1. split the clearwell north wall (x 115..117) round the door and the window; old part to BackupR51
local wn = shell.Clearwell.WallNorth
local bk = SS:FindFirstChild("BackupR51") or Instance.new("Folder", SS)
bk.Name = "BackupR51"
local old = wn:Clone()
old.Name = "Replaced_WallNorth"
old:SetAttribute("BackupOf", wn:GetFullName())
old:SetAttribute("R51ReplacedAt", "2026-12-16 Room 3 door")
old.Parent = bk
local cw = shell.Clearwell
local T = "BW2_TankWall"
box("WallNorth_W", 115, 117, -806, -766, -72, -150, T, cw)
box("WallNorth_E", 115, 117, -806, -766, -190, -312, T, cw)
box("WallNorth_Low", 115, 117, -806, -780, -150, -190, T, cw)
box("WallNorth_C1", 115, 117, -780, -766, -150, -174, T, cw)
box("WallNorth_SillWin", 115, 117, -780, -775, -174, -178, T, cw)
box("WallNorth_HeadWin", 115, 117, -771, -766, -174, -178, T, cw)
box("WallNorth_Pier", 115, 117, -780, -766, -178, -183, T, cw)
box("WallNorth_HeadDoor", 115, 117, -773, -766, -183, -187, T, cw)
box("WallNorth_C5", 115, 117, -780, -766, -187, -190, T, cw)
for _, p in cw:GetChildren() do
	if p.Name:find("^WallNorth_") then
		p:SetAttribute("R51ShellTemp", nil) -- final Room 2 tiling already
		p:SetAttribute("R51Room", 2)
	end
end
wn:Destroy()

-- 2. the wall panel over the door/window (north row, centre z -180) to BackupR51; tiling liners round the openings
local wp = L["06_Props"].Clearwell.WallPanels
for _, p in wp:GetChildren() do
	if p:IsA("MeshPart") and math.abs(p.Position.X - 114.97) < 0.6 and math.abs(p:GetPivot().Position.Z + 180) < 1 then
		p:SetAttribute("BackupOf", p:GetFullName())
		p.Name = "Replaced_" .. p.Name .. "_z180"
		p.Parent = bk
	end
end
local function liner(name, z0, z1, y0, y1)
	local p = box(name, 114.97, 115, y0, y1, z0, z1, T, cw)
	p:SetAttribute("R51ShellTemp", nil)
	p:SetAttribute("R51Room", 2)
	p.CanCollide = false
end
liner("ChlorLiner_Low", -168, -192, -804, -780)
liner("ChlorLiner_W", -168, -174, -780, -770)
liner("ChlorLiner_Sill", -174, -178, -780, -775)
liner("ChlorLiner_HeadWin", -174, -178, -771, -770)
liner("ChlorLiner_Pier", -178, -183, -780, -770)
liner("ChlorLiner_HeadDoor", -183, -187, -773, -770)
liner("ChlorLiner_E", -187, -192, -780, -770)

-- 3. the room: upper south wall above the clearwell roof line, outer walls, floor with the stair pit, ceiling
box("WallSouthUpper", 115, 117, -766, -758, -150, -190)
box("WallNorthOuter", 131, 132, -778, -758, -150, -190)
box("WallWestEnd", 117, 131, -778, -758, -150, -151)
box("WallEastEnd", 117, 131, -778, -758, -189, -190)
box("Floor_Main", 122.5, 131, -778, -777, -151, -189, "BW2_TankFloor")
box("Floor_West", 117, 122.5, -778, -777, -151, -182, "BW2_TankFloor")
box("Floor_East", 117, 122.5, -778, -777, -188, -189, "BW2_TankFloor")
box("Ceiling", 117, 131, -759, -758, -151, -189, "BW2_Soffit")
-- stair pit: landing at deck level, 6 concrete steps (going 0.667, rise 0.5) up along +X
box("Pit_Floor", 117, 118.5, -781, -780, -182, -188, "BW2_TankFloor")
box("Pit_WallW", 117, 122.5, -781, -778, -181.5, -182, "BW2_CreamBlock") -- below the floor slab edge: no coplanar tops
box("Pit_WallE", 117, 122.5, -781, -778, -188, -188.5, "BW2_CreamBlock")
for i = 0, 5 do
	local x0 = 118.5 + 0.667 * i
	box("Step" .. (i + 1), x0, x0 + 0.667, -781, -780 + 0.5 * (i + 1), -182, -188, "BW2_TankFloor")
end
-- the door threshold is WallNorth_Low's top (-780), level with the gallery deck and the landing

F.Parent = shell
if rec then
	CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit)
end
return "Room 3 shell: " .. #F:GetChildren() .. " parts; clearwell north wall split; panel z-180 to BackupR51"
