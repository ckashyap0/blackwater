--!nonstrict
-- R46d: deterministic root lists for ArtTools.BakeTool (same list at export and swap time)
local BT = require(script.Parent.BakeTool)
local M = {}
local function clean(s) return (s:gsub("[^%w]", ""):sub(1, 16)) end
-- spec: { {inst=Folder/Model, pre="W", mode="children"|"self"} }
function M.Build(spec)
	local roots, i = {}, 0
	for _, sp in spec do
		if sp.mode == "self" then
			i += 1
			table.insert(roots, { inst = sp.inst, name = sp.pre .. i .. "_" .. clean(sp.inst.Name) })
		else
			local pool = {}
			for _, c in sp.inst:GetChildren() do
				if c:IsA("BasePart") then
					if BT.ok(c) then table.insert(pool, c) end
				else
					local n, list = 0, {}
					for _, d in c:GetDescendants() do
						if BT.ok(d) then n += 1; table.insert(list, d) end
					end
					if n >= 12 then
						i += 1
						table.insert(roots, { inst = c, name = sp.pre .. i .. "_" .. clean(c.Name) })
					else
						for _, d in list do table.insert(pool, d) end
					end
				end
			end
			if #pool > 0 then
				i += 1
				table.insert(roots, { inst = sp.inst, list = pool, parent = sp.inst, name = sp.pre .. i .. "_" .. clean(sp.inst.Name) .. "Loose" })
			end
		end
	end
	return roots
end
function M.Batch2()
	local Y = workspace.BlackwaterAuthoring.SurfaceYard
	local spec = {}
	for _, n in { "ChemicalDosing", "FilterBeds", "SludgeBeds", "TankFarm", "Workshop", "Laydown", "YardProps" } do
		table.insert(spec, { inst = Y["17_Works"][n], pre = "W" })
	end
	for _, n in { "Compounds", "Industry", "Shacks", "YardProps", "Utility" } do
		table.insert(spec, { inst = Y["21_Borderlands"][n], pre = "B" })
	end
	return M.Build(spec)
end
function M.BatchF5()
	local L5 = workspace.BlackwaterAuthoring.Level5
	local spec = {}
	for _, d in L5.MaintenanceZones:GetDescendants() do
		if d.Name == "VentilationDuct" then table.insert(spec, { inst = d, pre = "D", mode = "self" }) end
	end
	table.insert(spec, { inst = L5.Machinery.Ventilation, pre = "V" })
	return M.Build(spec)
end
-- R46e: split ok parts of a folder into cells so each mesh stays near its parts (Floor 4 CCTV clones by position)
function M.Cells(spec, cell)
	local roots, i = {}, 0
	for _, sp in spec do
		local cells, order = {}, {}
		for _, d in sp.inst:GetDescendants() do
			if BT.ok(d) then
				local p = d.Position
				local k = math.floor(p.X / cell) .. "_" .. math.floor(p.Y / (cell * 2)) .. "_" .. math.floor(p.Z / cell)
				if not cells[k] then cells[k] = {}; table.insert(order, k) end
				table.insert(cells[k], d)
			end
		end
		table.sort(order)
		for _, k in order do
			i += 1
			table.insert(roots, { inst = sp.inst, list = cells[k], parent = sp.inst, name = sp.pre .. i .. "_" .. clean(sp.inst.Name):sub(1, 8) })
		end
	end
	return roots
end
function M.BatchF5b()
	local L5 = workspace.BlackwaterAuthoring.Level5
	return M.Cells({
		{ inst = L5.PropCollections, pre = "P" },
		{ inst = L5.Machinery.Pipework, pre = "Q" },
		{ inst = L5.Machinery.Electrical, pre = "E" },
		{ inst = L5.Machinery.CableTrays, pre = "C" },
		{ inst = L5.Architecture, pre = "A" },
		{ inst = L5.MaintenanceZones, pre = "Z" },
	}, 32)
end
function M.BatchF4()
	local L4 = workspace.BlackwaterAuthoring.Level4
	return M.Cells({
		{ inst = L4.Dressing, pre = "D" },
		{ inst = L4.Dressing_Nov26, pre = "N" },
		{ inst = L4.RoomPipework, pre = "R" },
		{ inst = L4.Architecture, pre = "A" },
	}, 16)
end
-- R47: distant yard scenery (Horizon, Outskirts, PowerGrid). Power lines in 256-stud cells, the rest by child.
function M.BatchR47()
	local Y = workspace.BlackwaterAuthoring.SurfaceYard
	local H, O = Y["20_Horizon"], Y["18_Outskirts"]
	-- (a MeshPart is at most 2048 studs on any axis, so long runs are cut into cells too)
	local roots = M.Cells({
		{ inst = H.PowerGrid.WestLine, pre = "PW" },
		{ inst = H.PowerGrid.SouthEastLine, pre = "PS" },
		{ inst = H.PowerGrid.NorthLine, pre = "PN" },
		{ inst = H.CitySkyline, pre = "HC" },
		{ inst = H.Viaducts, pre = "HV" },
		{ inst = O.HighwayFurniture, pre = "FH" },
	}, 256)
	local spec = { { inst = H.ProcessingPlants, pre = "H" } }
	table.insert(spec, { inst = H.GridSubstation, pre = "G", mode = "self" })
	for _, n in { "DistantIndustry", "SiteFence", "OutsideSubstation" } do
		table.insert(spec, { inst = O[n], pre = "O", mode = "self" })
	end
	for _, r in M.Build(spec) do
		table.insert(roots, r)
	end
	return roots
end
return M
