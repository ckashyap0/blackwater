-- Edit, read only. Every part in the yard with a visible Texture or Decal whose face has another surface less than .12 studs in
-- front of it: from some distance on Roblox draws the hidden overlay over that newer surface (the black edge in the lift hall).
local Y = workspace.BlackwaterAuthoring.SurfaceYard
local N = Enum.NormalId
local list = {}
for i, d in Y:GetDescendants() do
	if i % 4000 == 0 then task.wait() end
	if d:IsA("Decal") and d.Transparency < .95 and d.Parent:IsA("BasePart") and d.Parent.Transparency < .98 then
		local p = d.Parent
		list[p] = list[p] or {}
		list[p][d.Face] = (list[p][d.Face] or 0) + 1
	end
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.RespectCanCollide = false
local found, parts, rays, t0 = {}, 0, 0, os.clock()
for p, faces in list do
	parts += 1
	rp.FilterDescendantsInstances = { p }
	for face in faces do
		local n = Vector3.FromNormalId(face)
		local u = math.abs(n.Y) > .5 and Vector3.xAxis or Vector3.yAxis
		local v = n:Cross(u)
		local s = p.Size
		local function half(a) return math.abs(a.X) * s.X / 2 + math.abs(a.Y) * s.Y / 2 + math.abs(a.Z) * s.Z / 2 end
		local hits, gaps = {}, {}
		for a = -3, 3 do
			for b = -3, 3 do
				local lp = n * (half(n) + .12) + u * half(u) * a / 3.3 + v * half(v) * b / 3.3
				local h = workspace:Raycast(p.CFrame * lp, p.CFrame:VectorToWorldSpace(n) * -.1195, rp)
				rays += 1
				if h and h.Instance.Transparency < .98 and h.Normal:Dot(p.CFrame:VectorToWorldSpace(n)) > .98 then
					local k = h.Instance
					hits[k] = (hits[k] or 0) + 1
					gaps[k] = math.min(gaps[k] or 9, .12 - h.Distance)
				end
			end
		end
		for k, c in hits do
			local top = p
			while top.Parent ~= Y do top = top.Parent end
			local area = math.floor(half(u) * half(v) * 4)
			local key = string.format("%s | %s %s (%s) under %s (%s)", top.Name, p.Name, face.Name, p.Parent.Name, k.Name, k.Parent.Name)
			local r = found[key] or { 0, 9, 0, 0 }
			found[key] = r
			r[1] += 1
			r[2] = math.min(r[2], gaps[k])
			r[3] = math.max(r[3], area)
			r[4] = math.max(r[4], c)
		end
	end
	if os.clock() - t0 > .05 then task.wait() t0 = os.clock() end
end
local o = {}
for k, r in found do table.insert(o, { r[3] * r[4] / 49, string.format("%s: %d places, gap %.3f, face %d sq studs, %d of 49 points covered", k, r[1], r[2], r[3], r[4]) }) end
table.sort(o, function(a, b) return a[1] > b[1] end)
local lines = { parts .. " parts with overlays, " .. rays .. " rays, " .. #o .. " kinds of pairs" }
for i = 1, math.min(#o, 60) do table.insert(lines, o[i][2]) end
return table.concat(lines, "\n")
