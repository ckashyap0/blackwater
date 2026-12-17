-- R51 Floor 2 Room 4 (high-lift pump hall) concrete shell. Studio Edit, run once via studio_bridge.
-- Layout: tasks/sheets/floor2_layout.md (x 10..54, z -314..-414, floor -810, ceiling -768); brief: floor2_rooms.md section 4.
-- Entry: a door from the east gallery (deck -780) through the clearwell east wall at x 14..18. The iron galleries (+12, -798)
-- and the stairs down come with the Room 4 structure kit (provisional plan in tasks/R51_room2_handoff.md).
-- Wall/floor variants are stand-ins (R51ShellTemp) until the Room 4 kit's tiling sets arrive.
local CHS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local L = workspace.BlackwaterAuthoring.Level2_R50
local shell = L["01_Shell"]
assert(not shell:FindFirstChild("PumpHall"), "Room 4 shell exists already")
local rec = CHS:TryBeginRecording("R51_Room4Shell")
local bk = SS:FindFirstChild("BackupR51") or Instance.new("Folder", SS)
bk.Name = "BackupR51"

local F = Instance.new("Folder")
F.Name = "PumpHall"
local function box(name, x0, x1, y0, y1, z0, z1, variant, parent, room)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Material = Enum.Material.Concrete
	p.MaterialVariant = variant or "BW2_CreamBlock"
	p.Color = Color3.fromRGB(163, 162, 165)
	p.Size = Vector3.new(math.abs(x1 - x0), math.abs(y1 - y0), math.abs(z1 - z0))
	p.Position = Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p:SetAttribute("R51Room", room or 4)
	if not room then
		p:SetAttribute("R51ShellTemp", true)
	end
	p.Parent = parent or F
	return p
end

-- 1. split the clearwell east wall (z -312..-314) round the door; old part to BackupR51
local cw = shell.Clearwell
local we = cw.WallEast
local old = we:Clone()
old.Name = "Replaced_WallEast"
old:SetAttribute("BackupOf", we:GetFullName())
old:SetAttribute("R51ReplacedAt", "2026-12-16 Room 4 door")
old.Parent = bk
local T = "BW2_TankWall"
box("WallEast_S", -117, 14, -806, -766, -312, -314, T, cw, 2)
box("WallEast_N", 18, 117, -806, -766, -312, -314, T, cw, 2)
box("WallEast_DoorLow", 14, 18, -806, -780, -312, -314, T, cw, 2)
box("WallEast_DoorHead", 14, 18, -773, -766, -312, -314, T, cw, 2)
we:Destroy()

-- 2. the east-row wall panel over the door (x 0..23) to BackupR51; tiling liners; the bulkhead at x 17 moves off the doorway
local wp = L["06_Props"].Clearwell.WallPanels
for _, p in wp:GetChildren() do
	local pv = p:IsA("MeshPart") and p:GetPivot().Position
	if pv and math.abs(pv.Z + 311.97) < 0.6 and math.abs(pv.X - 11.5) < 1 then
		p:SetAttribute("BackupOf", p:GetFullName())
		p.Name = "Replaced_" .. p.Name .. "_x11"
		p.Parent = bk
	end
end
local function liner(name, x0, x1, y0, y1)
	local p = box(name, x0, x1, y0, y1, -311.97, -312, T, cw, 2)
	p.CanCollide = false
end
liner("PumpLiner_Low", 0, 23, -804, -780)
liner("PumpLiner_S", 0, 14, -780, -770)
liner("PumpLiner_N", 18, 23, -780, -770)
liner("PumpLiner_Head", 14, 18, -773, -770)
local moved = 0
for _, b in L["08_Lighting"].Clearwell:GetChildren() do
	if b.Name == "L2H_BulkheadLamp" then
		local pv = b:GetPivot()
		if math.abs(pv.Position.Z + 311.95) < 0.2 and math.abs(pv.Position.X - 17) < 0.5 then
			b:PivotTo(pv + Vector3.new(4, 0, 0))
			b:SetAttribute("R51MovedFrom", pv.Position)
			moved += 1
		end
	end
end

-- 3. the hall: under-wall below the clearwell wall, side and end walls, floor, roof slab
box("WallWest_Under", 10, 54, -811, -806, -312, -314)
box("WallSide_S", 10, 11, -811, -766, -314, -414)
box("WallSide_N", 53, 54, -811, -766, -314, -414)
box("WallEnd", 11, 53, -811, -766, -413, -414)
box("Floor", 11, 53, -811, -810, -314, -413, "BW2_TankFloor")
box("Roof", 11, 53, -768, -766, -314, -413, "BW2_Soffit")

-- the doorway opens 30 studs above the hall floor until the landing and stairs exist: block it (placeholder)
local blk = box("TempDoorBlock", 14, 18, -780, -773, -312, -314, nil, F)
blk.Transparency = 1
blk:SetAttribute("R51ShellTemp", nil)
blk:SetAttribute("R51Placeholder", "doorway blocked until the Room 4 landing and stairs are built")
F.Parent = shell
if rec then
	CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit)
end
return "Room 4 shell: " .. #F:GetChildren() .. " parts; clearwell east wall split; bulkheads moved " .. moved
