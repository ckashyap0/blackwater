--!nonstrict
-- R46d Studio-only art tool: export block-built props for vault Art Pipeline/scripts/bw3_bake.py and
-- swap the baked meshes back in. Lives in ServerStorage.ArtTools (never replicated, never required by
-- game code). Collect() must give the same groups at export and swap time, so swap right after export.
local HS = game:GetService("HttpService")
local M = {}
local SKIPN = { Water = 1, RailBlock = 1, BubbleSource = 1, UnderwaterLight = 1, Pivot = 1, Flame = 1, Indicator = 1 }

local DENYA = { MartyMoved = true, Ref = true, DeskFan = true, FanOn = true, SinkId = true, WaterOn = true, VentId = true, PivotFrame = true }
local function ok(d)
	if not d:IsA("BasePart") then return false end
	if d:IsA("MeshPart") or d:IsA("UnionOperation") or d:IsA("TrussPart") then return false end
	if SKIPN[d.Name] or d.Transparency >= 0.5 or d.Material == Enum.Material.Neon or d.Material == Enum.Material.Glass then return false end
	if not d.Anchored or #d:GetTags() > 0 then return false end
	for a in d:GetAttributes() do
		if not a:match("^R%d") then return false end
	end
	for _, c in d:GetChildren() do
		if not c:IsA("JointInstance") and not c:IsA("WeldConstraint") then return false end
	end
	local p = d.Parent
	while p and p ~= workspace do
		if #p:GetTags() > 0 and not (p:IsA("Model") and p:GetAttribute("RotateRPM")) then return false end
		-- R46e: a model a script moves or reads (MartyMoved, Ref, Stage...) keeps its parts
		if p:IsA("Model") and not p:GetAttribute("RotateRPM") then
			if p.Name == "MainCore" then return false end
			for a in p:GetAttributes() do
				if DENYA[a] then return false end
			end
		end
		p = p.Parent
	end
	return true
end
M.ok = ok

local function rotorOf(d, stop)
	local p = d.Parent
	while p and p ~= stop do
		if p:IsA("Model") and p:GetAttribute("RotateRPM") and p.PrimaryPart then return p end
		p = p.Parent
	end
end

local function r2(x) return math.floor(x * 100 + 0.5) / 100 end

-- roots: list of {inst=, name=, parent=(optional mesh parent)}; returns groups
function M.Collect(roots)
	local groups = {}
	for _, r in roots do
		local st, rot = {}, {}
		local list = r.list or (r.inst:IsA("BasePart") and { r.inst } or r.inst:GetDescendants())
		for _, d in list do
			if ok(d) then
				local ro = rotorOf(d, r.inst.Parent)
				if ro then
					rot[ro] = rot[ro] or {}
					table.insert(rot[ro], d)
				else
					table.insert(st, d)
				end
			end
		end
		if #st > 0 then
			local lo, hi = Vector3.new(math.huge, math.huge, math.huge), -Vector3.new(math.huge, math.huge, math.huge)
			for _, d in st do lo = lo:Min(d.Position); hi = hi:Max(d.Position) end
			local c = (lo + hi) / 2
			table.insert(groups, { g = r.name, parent = r.parent or r.inst, origin = CFrame.new(r2(c.X), r2(c.Y), r2(c.Z)), parts = st })
		end
		local i = 0
		for ro, ps in rot do
			i += 1
			table.insert(groups, { g = r.name .. "_Rot" .. i, parent = ro, rotor = ro, origin = ro.PrimaryPart.CFrame, parts = ps })
		end
	end
	return groups
end

function M.Export(roots, tag)
	local groups = M.Collect(roots)
	local out, rep, total = {}, {}, 0
	for _, g in groups do
		local list = {}
		for _, d in g.parts do
			local shape = d:IsA("WedgePart") and "W" or d:IsA("CornerWedgePart") and "CW"
				or (d:IsA("Part") and ({ Block = "B", Cylinder = "C", Ball = "S", Wedge = "W", CornerWedge = "CW" })[d.Shape.Name]) or "B"
			local c = { g.origin:ToObjectSpace(d.CFrame):GetComponents() }
			for i = 1, 12 do c[i] = math.floor(c[i] * 10000 + 0.5) / 10000 end
			table.insert(list, { n = d.Name, s = shape, z = { d.Size.X, d.Size.Y, d.Size.Z }, c = c, m = d.Material.Name, v = d.MaterialVariant,
				k = { math.floor(d.Color.R * 255 + .5), math.floor(d.Color.G * 255 + .5), math.floor(d.Color.B * 255 + .5) } })
		end
		local p = g.origin.Position
		table.insert(out, { g = g.g, o = { p.X, p.Y, p.Z }, parts = list })
		table.insert(rep, g.g .. " " .. #list)
		total += #list
	end
	local js = HS:JSONEncode(out)
	local n = math.ceil(#js / 800)
	for i = 1, n do
		print(tag .. "|" .. i .. "|" .. n .. "|" .. js:sub((i - 1) * 800 + 1, i * 800))
		if i % 40 == 0 then task.wait() end
	end
	return string.format("%d groups, %d parts, %d chunks\n%s", #groups, total, n, table.concat(rep, "\n"))
end

-- report: "name=group|ox,oy,oz|Material|Variant|r,g,b|cx,cy,cz,sx,sy,sz;..."
-- keepAll: keep every collidable part as an invisible collider (interiors); else only those >= 2 studs
function M.Swap(roots, kit, report, backup, keepAll)
	if report:sub(1, 1) == "@" then
		-- compact form from bw3_bake.py: "@group|ox,oy,oz" then "idx|Material|Variant|r,g,b|centre,size"
		local outl, grp, org = {}, nil, nil
		for e in report:gmatch("[^;]+") do
			if e:sub(1, 1) == "@" then
				local f = string.split(e:sub(2), "|"); grp, org = f[1], f[2]
			else
				local i = e:find("|", 1, true)
				table.insert(outl, grp .. "_" .. e:sub(1, i - 1) .. "=" .. grp .. "|" .. org .. e:sub(i))
			end
		end
		report = table.concat(outl, ";")
	end
	local groups = M.Collect(roots)
	local G = {}
	for _, g in groups do G[g.g] = g end
	if backup and #backup:GetChildren() == 0 then
		local seen = {}
		for _, r in roots do
			if not seen[r.inst] then
				seen[r.inst] = true
				local c = r.inst:Clone()
				c:SetAttribute("BackupOf", r.inst:GetFullName())
				c.Parent = backup
				task.wait()
			end
		end
	end
	local placed, miss = 0, {}
	for entry in report:gmatch("[^;]+") do
		local name, rest = entry:match("^([^=]+)=(.*)$")
		local f = string.split(rest, "|")
		local g = G[f[1]]
		local src = kit:FindFirstChild(name, true)
		if not g or not src then
			table.insert(miss, name)
			continue
		end
		local o, col, cs = string.split(f[2], ","), string.split(f[5], ","), string.split(f[6], ",")
		local base = g.rotor and g.rotor.PrimaryPart.CFrame or CFrame.new(tonumber(o[1]), tonumber(o[2]), tonumber(o[3]))
		local mp = src:Clone()
		mp.Anchored = true; mp.CanCollide = false; mp.CanQuery = false; mp.CanTouch = false
		mp.Size = Vector3.new(math.max(.05, tonumber(cs[4])), math.max(.05, tonumber(cs[5])), math.max(.05, tonumber(cs[6])))
		mp.CFrame = base * CFrame.new(tonumber(cs[1]), tonumber(cs[2]), tonumber(cs[3]))
		mp.Material = Enum.Material[f[3]]; mp.MaterialVariant = f[4]
		mp.Color = Color3.fromRGB(tonumber(col[1]), tonumber(col[2]), tonumber(col[3]))
		mp.CastShadow = math.max(mp.Size.X, mp.Size.Y, mp.Size.Z) > 3
		mp:SetAttribute("R46Built", true)
		mp.Name = "Bake_" .. name
		mp.Parent = g.parent
		placed += 1
	end
	local removed, kept = 0, 0
	for _, g in groups do
		for _, d in g.parts do
			if d.CanCollide and (keepAll or math.max(d.Size.X, d.Size.Y, d.Size.Z) >= 2) then
				d.Transparency = 1; d.CastShadow = false; d:SetAttribute("R46Collider", true)
				kept += 1
			else
				d:Destroy()
				removed += 1
			end
		end
		task.wait()
	end
	return string.format("placed %d removed %d colliders %d miss %s", placed, removed, kept, table.concat(miss, ","))
end

return M
