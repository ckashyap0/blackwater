-- Studio Edit, read only. One line per mesh kind under ROOT:
-- copies, triangles, closed pieces, inside-out pieces, surface (square studs), px per stud (middle, worst 10%) at TEX px, UV area over 1 = tiled or stacked.
local ROOT, TEX, MATCH = "__ROOT__", 1024, "__MATCH__"
local AS = game:GetService("AssetService")
local root: any = workspace.BlackwaterAuthoring
for n in ROOT:gmatch("[^/]+") do
	root = root:FindFirstChild(n)
	assert(root, "no " .. n)
end
local kinds, order = {}, {}
for _, d in root:GetDescendants() do
	if d:IsA("MeshPart") and d.Transparency < 1 and (MATCH == "" or d.Name:match(MATCH) or d.Parent.Name:match(MATCH)) then
		local k = kinds[d.MeshId]
		if k then
			k.n += 1
		else
			kinds[d.MeshId] = { n = 1, d = d }
			table.insert(order, d.MeshId)
		end
	end
end
local out, t0 = {}, os.clock()
for _, id in order do
	if os.clock() - t0 > 45 then
		table.insert(out, "STOPPED, out of time")
		break
	end
	local k = kinds[id]
	local d = k.d
	local ok, em = pcall(function()
		return AS:CreateEditableMeshAsync(Content.fromUri(id))
	end)
	if not ok then
		table.insert(out, d.Name .. " cannot read: " .. tostring(em):sub(1, 60))
		continue
	end
	local faces = em:GetFaces()
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	local pos, key, parent = {}, {}, {}
	for _, v in em:GetVertices() do
		local p = em:GetPosition(v)
		pos[v] = p
		lo, hi = lo:Min(p), hi:Max(p)
	end
	local ext = hi - lo
	local scale = Vector3.new(d.Size.X / math.max(ext.X, 1e-6), d.Size.Y / math.max(ext.Y, 1e-6), d.Size.Z / math.max(ext.Z, 1e-6))
	local grid = math.max(ext.X, ext.Y, ext.Z) * 2e-5
	local ids, count = {}, 0
	for v, p in pos do
		local q = string.format("%d,%d,%d", math.round(p.X / grid), math.round(p.Y / grid), math.round(p.Z / grid))
		if not ids[q] then
			count += 1
			ids[q] = count
			parent[count] = count
		end
		key[v] = ids[q]
	end
	local function find(a)
		while parent[a] ~= a do
			parent[a] = parent[parent[a]]
			a = parent[a]
		end
		return a
	end
	local area, uvArea, dens, edges = 0, 0, {}, {}
	local tri = {}
	for i, f in faces do
		local vs = em:GetFaceVertices(f)
		local a, b, c = vs[1], vs[2], vs[3]
		local pa, pb, pc = pos[a] * scale, pos[b] * scale, pos[c] * scale
		local s = (pb - pa):Cross(pc - pa).Magnitude / 2
		area += s
		local uv = em:GetFaceUVs(f)
		if #uv == 3 then
			local u, v, w = em:GetUV(uv[1]), em:GetUV(uv[2]), em:GetUV(uv[3])
			if u and v and w then
				local t = math.abs((v - u):Cross(w - u)) / 2
				uvArea += t
				if s > 1e-5 then
					table.insert(dens, { math.sqrt(t / s) * TEX, s })
				end
			end
		end
		local ka, kb, kc = key[a], key[b], key[c]
		parent[find(ka)] = find(kb)
		parent[find(kb)] = find(kc)
		tri[i] = { ka, pa:Dot(pb:Cross(pc)) / 6 }
		for _, e in { { ka, kb }, { kb, kc }, { kc, ka } } do
			local q = e[1] < e[2] and e[1] * 1e6 + e[2] or e[2] * 1e6 + e[1]
			edges[q] = (edges[q] or 0) + 1
		end
		if i % 4000 == 0 then
			task.wait()
		end
	end
	local open, vol = {}, {}
	for q, n in edges do
		if n ~= 2 then
			open[find(math.floor(q / 1e6))] = true
		end
	end
	for _, t in tri do
		local r = find(t[1])
		vol[r] = (vol[r] or 0) + t[2]
	end
	local shut, bad = 0, 0
	for r, v in vol do
		if not open[r] then
			shut += 1
			if v < 0 then
				bad += 1
			end
		end
	end
	table.sort(dens, function(a, b)
		return a[1] < b[1]
	end)
	local run, mid, worst = 0, 0, 0
	for _, x in dens do
		run += x[2]
		if worst == 0 and run > area * 0.1 then
			worst = x[1]
		end
		if run > area * 0.5 then
			mid = x[1]
			break
		end
	end
	table.insert(out, string.format("%s x%d tri %d closed %d insideout %d area %.0f px %d/%d uv %.2f", d.Name, k.n, #faces, shut, bad, area, mid, worst, uvArea))
	em:Destroy()
	task.wait()
end
return table.concat(out, "\n")
