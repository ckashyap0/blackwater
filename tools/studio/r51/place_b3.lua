-- R51: place batch 3 (HQ_C) in Room 1 and the landing
local SS = game:GetService("ServerStorage")
local CS = game:GetService("CollectionService")
local L2 = workspace.BlackwaterAuthoring.Level2_R50
local arr = L2["06_Props"].Arrival
local crs = arr.ControlRoomSet
local hq = crs.HQ_Props_R51
local K = SS.R51_Kits.L2H_KitC
local backup = SS.BackupR51
assert(not hq:FindFirstChild("L2H_FilingCabinet"), "already placed")
local log = {}
local function note(s) log[#log + 1] = s end

local fluoroBk = Instance.new("Folder")
fluoroBk.Name = "Room1_Fluoro_R50"
fluoroBk:SetAttribute("BackupOf", "Level2_R50.08_Lighting.ArrivalLights fittings (L2_Fluoro, _Tube, _Diffuser)")
fluoroBk.Parent = backup

local function stash(inst, folder)
	inst:SetAttribute("BackupOf", inst:GetFullName())
	inst:SetAttribute("R51ReplacedAt", "2026-12-16")
	inst.Name = "Replaced_" .. inst.Name
	inst.Parent = folder or backup
end
local function copyPhys(from, to, shadowToo)
	to.CanCollide = from.CanCollide
	to.CanTouch = from.CanTouch
	to.CanQuery = from.CanQuery
	pcall(function() to.CollisionFidelity = from.CollisionFidelity end)
	if shadowToo then to.CastShadow = from.CastShadow end
	for _, t in CS:GetTags(from) do if not t:match("^Assistant") then CS:AddTag(to, t) end end
	for k, v in from:GetAttributes() do
		if not k:match("^R51") and k ~= "BackupOf" then to:SetAttribute(k, v) end
	end
end
local function put(name, cf, parent, replaces, shadowToo)
	local src = K:FindFirstChild("L2H_" .. name)
	assert(src, "kit part missing " .. name)
	local c = src:Clone()
	c:PivotTo(cf)
	if replaces then
		copyPhys(replaces, c, shadowToo)
		c:SetAttribute("R51Replaces", replaces.Name)
	end
	c.Parent = parent
	return c
end

-- filing cabinet and bench
local cab = crs.KitB.L2B_FilingCabinet
put("FilingCabinet", cab:GetPivot(), hq, cab); stash(cab)
local bench = arr.LandingKitB.L2B_Bench
put("Bench", bench:GetPivot(), arr.LandingKitB, bench); stash(bench)

-- wall props
local nb = arr.L2_NoticeBoard
put("NoticeBoard", nb:GetPivot(), arr, nb); stash(nb)
local pl = arr.L2_Plaque
put("Plaque", pl:GetPivot(), arr, pl); stash(pl)
for _, k in {"A", "B", "C"} do
	local model = arr["Photo" .. k]
	local old = model["L2_PhotoFrame_" .. k]
	local glass = model:FindFirstChild("L2_PhotoFrame_" .. k .. "_Glass")
	put("PhotoFrame_" .. k, old:GetPivot(), model, old)
	stash(old)
	if glass then stash(glass) end
end

-- fire point: bracket and extinguisher share the wall origin
local fp = arr.FirePoint
local br, ex = fp.L2_ExtBracket, fp.L2_Extinguisher
local wallCF = br:GetPivot()
note("ext origin gap " .. (ex:GetPivot().Position - wallCF.Position).Magnitude)
put("ExtBracket", wallCF, fp, br)
put("Extinguisher", wallCF, fp, ex)
stash(br); stash(ex)

-- intercom post: lamp and button share the post origin; Refs carried over
local ip = arr.IntercomPost
local post, bar, lampOld = ip.L2_IntercomPost, ip.L2_IntercomPost_Bar, ip.L2_IntercomPost_Lamp
local postCF = post:GetPivot()
put("IntercomPost", postCF, ip, post)
local lamp = put("IntercomPost_Lamp", postCF, ip)
local button = put("IntercomPost_Button", postCF, ip)
lamp:SetAttribute("Ref", lampOld:GetAttribute("Ref") or "IntercomLamp")
button:SetAttribute("Ref", bar:GetAttribute("Ref") or "IntercomBar")
note("old intercom lamp material " .. tostring(lampOld.Material) .. " colour " .. tostring(lampOld.Color))
if lampOld.Material ~= Enum.Material.Neon then
	lamp.SurfaceAppearance.EmissiveStrength = 0 -- dark until Control calls (BWGlowEmissive keeps the lit value)
	note("intercom lamp left dark")
end
ip.PrimaryPart = ip:FindFirstChild("L2H_IntercomPost")
stash(post); stash(bar); stash(lampOld)

-- ceiling fluorescents: 12 fittings, lights moved onto the new tube, BWLamp moves from the tube to the fitting model
local AL = L2["08_Lighting"].ArrivalLights
local n = 0
for _, m in AL:GetChildren() do
	local housing = m:IsA("Model") and m:FindFirstChild("L2_Fluoro")
	if housing then
		local tube, diff = m:FindFirstChild("L2_Fluoro_Tube"), m:FindFirstChild("L2_Fluoro_Diffuser")
		local cf = housing:GetPivot()
		local nh = put("FluoroFitting", cf, m, housing, true)
		local nd = put("FluoroFitting_Diffuser", cf, m, diff, false)
		local nt = put("FluoroFitting_Tube", cf, m, tube, false)
		if CS:HasTag(nt, "BWLamp") then CS:RemoveTag(nt, "BWLamp") end
		CS:AddTag(m, "BWLamp")
		for _, l in tube:GetChildren() do if l:IsA("Light") then l.Parent = nt end end
		m.PrimaryPart = nh
		stash(housing, fluoroBk); stash(tube, fluoroBk); if diff then stash(diff, fluoroBk) end
		n += 1
	end
end
note("fluoro fittings swapped " .. n)
return table.concat(log, "\n")
