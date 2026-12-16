-- R51: place the console kit and batch 2 in Room 1 (Level2_R50 Arrival control room)
local SS = game:GetService("ServerStorage")
local CS = game:GetService("CollectionService")
local L2 = workspace.BlackwaterAuthoring.Level2_R50
local arr = L2["06_Props"].Arrival
local crs = arr.ControlRoomSet
local hq = crs.HQ_Props_R51
local kits = SS.R51_Kits
local KC, KB = kits.L2H_KitConsole, kits.L2H_KitB2
local backup = SS:FindFirstChild("BackupR51")
assert(backup, "BackupR51 missing")
assert(not hq:FindFirstChild("L2H_Console"), "already placed")
local log = {}
local function note(s) log[#log + 1] = s end

local function stash(inst)
	inst:SetAttribute("BackupOf", inst:GetFullName())
	inst:SetAttribute("R51ReplacedAt", "2026-12-16")
	inst.Name = "Replaced_" .. inst.Name
	inst.Parent = backup
end
local function copyPhys(from, to)
	to.CanCollide = from.CanCollide
	to.CanTouch = from.CanTouch
	to.CanQuery = from.CanQuery
	pcall(function() to.CollisionFidelity = from.CollisionFidelity end)
	for _, t in CS:GetTags(from) do if not t:match("^Assistant") then CS:AddTag(to, t) end end
end
local function put(kit, name, cf, parent, replaces)
	local src = kit:FindFirstChild("L2H_" .. name)
	assert(src, "kit part missing " .. name)
	local c = src:Clone()
	c:PivotTo(cf)
	if replaces then
		copyPhys(replaces, c)
		c:SetAttribute("R51Replaces", replaces.Name)
	end
	c.Parent = parent
	note(c.Name .. " at " .. tostring(c:GetPivot().Position))
	return c
end

-- console assembly (13 meshes share the floor datum of the old console)
local oldConsole = crs.L2_Console
local consoleCF = oldConsole:GetPivot()
local cm = Instance.new("Model")
cm.Name = "L2H_Console"
cm:SetAttribute("R51Built", true)
cm.Parent = hq
local CONSOLE = {"ConsoleBody", "ConsoleLedge", "ConsoleHardware", "MeterFaces", "MeterNeedle1", "MeterNeedle2", "MeterNeedle3",
	"MeterNeedle4", "MeterNeedle5", "MeterNeedle6", "MeterCovers", "ConsoleLegends", "ConsoleLenses"}
local body
for _, n in CONSOLE do
	local c = put(KC, n, consoleCF, cm, n == "ConsoleBody" and oldConsole or nil)
	if n == "ConsoleBody" then body = c end
end
cm.PrimaryPart = body
local tone = oldConsole:FindFirstChild("RoomTone")
if tone then tone.Parent = body; note("RoomTone moved to console body") end
stash(oldConsole)
for _, c in crs.KitB:GetChildren() do
	if c.Name:match("^L2B_MeterFace_") or c.Name:match("^L2B_MeterNeedle_") then stash(c) end
end

-- mimic board (wall datum)
local oldMimic = crs.L2_MimicBoard
local mimicCF = oldMimic:GetPivot()
local mm = Instance.new("Model")
mm.Name = "L2H_MimicBoardSet"
mm:SetAttribute("R51Built", true)
mm.Parent = hq
mm.PrimaryPart = put(KC, "MimicBoard", mimicCF, mm, oldMimic)
put(KC, "MimicLenses", mimicCF, mm)
stash(oldMimic)

-- batch 2: straight swaps on the old origin
local function swap(name, old, extra)
	local cf = old:GetPivot()
	if extra then cf = cf * extra end
	put(KB, name, cf, hq, old)
	stash(old)
end
swap("OperatorChair", crs.L2_ControlChair)
swap("OperatorMug", crs.L2_Mug, CFrame.Angles(0, math.pi, 0)) -- handle stays on the old side
swap("ShiftLogbook", crs.L2_LogBook)
swap("ShelfMug", crs.KitB.L2B_MugStained)
swap("BiscuitTin", crs.KitB.L2B_BiscuitTin)
swap("TeaCaddy", crs.KitB.L2B_CoffeeTin)
swap("TeaTin", crs.KitB.L2B_TeaTin)
swap("WorkJacket", hq.L2H_WorkJacket)

-- desk lamp: base and cable grommet both on the lino ledge, head over the operator side, grommet toward the console back
local ledgeY = (consoleCF * CFrame.new(0, 2.668667, 0)).Position.Y
local oldLamp = crs.L2_DeskLamp
local lampCF = CFrame.new(17.72, ledgeY, -36.30) * CFrame.Angles(0, math.rad(50), 0)
local lamp = put(KB, "DeskLamp", lampCF, hq, oldLamp)
local bulb = put(KB, "DeskLamp_Bulb", lampCF, hq)
local spot = oldLamp:FindFirstChildOfClass("SpotLight")
if spot then spot.Parent = bulb; note("lamp SpotLight moved to the bulb") end
lamp:SetAttribute("R51MovedFrom", oldLamp:GetPivot())
stash(oldLamp)

-- pencil beside the logbook (new prop)
put(KB, "Pencil", CFrame.new(17.95, ledgeY, -39.35) * CFrame.Angles(0, math.rad(80), 0), hq)

note("ledgeY " .. ledgeY)
return table.concat(log, "\n")
