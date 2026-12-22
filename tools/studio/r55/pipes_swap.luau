-- R55 railings and pipework: put the YardPipes kit on the yard. DRY = true only counts and checks, and changes nothing.
local DRY = true
local SS = game:GetService("ServerStorage")
local yard = workspace.BlackwaterAuthoring.SurfaceYard
local bk = SS.BackupR46
local puts, drops, ghosts, notes, stats = {}, {}, {}, {}, {}
local function note(s) if #notes < 60 then notes[#notes + 1] = s end end
local function count(k, n) stats[k] = (stats[k] or 0) + (n or 1) end
local function put(mesh, cf, scale, parent) puts[#puts + 1] = { mesh, cf, scale, parent } count(mesh) end
local function drop(d) if not drops[d] then drops[d] = true count("drop " .. (d.Name:match("^Bake") and "Bake" or d.Name)) end end
local function ghost(d) if d.CanCollide or #d:GetChildren() > 0 then ghosts[d] = true count("ghost " .. d.Name) else drop(d) end end
local Y = Vector3.yAxis
local function axis(d) -- long axis, length, thickness
	local s, c = d.Size, d.CFrame
	if d:IsA("Part") and d.Shape == Enum.PartType.Cylinder then return c.RightVector, s.X, s.Y end
	if s.X >= s.Y and s.X >= s.Z then return c.RightVector, s.X, math.min(s.Y, s.Z) end
	if s.Z >= s.Y then return -c.LookVector, s.Z, math.min(s.X, s.Y) end
	return c.UpVector, s.Y, math.min(s.X, s.Z)
end
local function frame(pos, x, y) -- X along x, Y as near y as it can be
	x = x.Unit
	if math.abs(x:Dot(y)) > .95 then y = math.abs(x.X) > .5 and Vector3.zAxis or Vector3.xAxis end
	local z = x:Cross(y).Unit
	return CFrame.fromMatrix(pos, x, z:Cross(x).Unit, z)
end

------------------------------------------------------------------ rails
local function tube(a, b, thick, parent)
	local len = (b - a).Magnitude
	if len < .3 then return end
	local n = math.max(1, math.round(len / 6))
	for i = 1, n do put("Rail_Tube", frame(a:Lerp(b, (i - .5) / n), b - a, Y), Vector3.new(len / n / 6, thick / .22, thick / .22), parent) end
end
local function railGroup(posts, tops, mids, parent)
	local used, cells = {}, {}
	for _, p in posts do
		local top = p.Position + Y * p.Size.Y / 2
		cells[#cells + 1] = { p = p, top = top, h = p.Size.Y }
	end
	local function runs(list, level)
		for _, r in list do
			local u, len, thick = axis(r)
			local a, on = r.Position - u * len / 2, {}
			for _, c in cells do
				local at = c.top - Y * c.h / 2 * level - a
				local t = at:Dot(u)
				if t > -.3 and t < len + .3 and (at - u * t).Magnitude < .3 then on[#on + 1] = { t = t, c = c } end
			end
			table.sort(on, function(x, y) return x.t < y.t end)
			r = { r = r, u = u, a = a, len = len, thick = thick, on = on }
			coroutine.yield(r)
		end
	end
	local topRuns = {}
	for r in coroutine.wrap(function() runs(tops, 0) end) do topRuns[#topRuns + 1] = r end
	local bayMid = {} -- mid rails already drawn by bays, by post pair
	for _, r in topRuns do
		local on, flatRun = r.on, math.abs(r.u.Y) < .02
		if #on == 0 then
			note("rail without posts " .. r.r:GetFullName():sub(42))
			tube(r.a, r.a + r.u * r.len, r.thick, parent)
			continue
		end
		if on[1].t > .3 then tube(r.a, r.a + r.u * on[1].t, r.thick, parent) end
		if r.len - on[#on].t > .3 then tube(r.a + r.u * on[#on].t, r.a + r.u * r.len, r.thick, parent) end
		for i = 1, #on - 1 do
			local s, A, B = on[i + 1].t - on[i].t, on[i].c, on[i + 1].c
			local mesh, base
			if flatRun and math.abs(A.h - 3.5) < .06 and math.abs(B.h - 3.5) < .06 then
				if s >= 3.9 and s <= 6.2 then mesh, base = "Rail_Bay5", 5 elseif s >= 2.8 and s < 3.9 then mesh, base = "Rail_Bay3", 3.4 end
			end
			local from, dir = A, r.u
			if used[A] then from, dir = B, -r.u end
			if mesh and not used[from] then
				used[from] = true
				bayMid[A], bayMid[B] = bayMid[A] or {}, bayMid[B] or {}
				bayMid[A][B], bayMid[B][A] = true, true
				put(mesh, frame(from.top - Y * from.h, dir, Y), Vector3.new(s / base, from.h / 3.5, 1), parent)
				count("bay post")
			else
				tube(r.a + r.u * on[i].t, r.a + r.u * on[i + 1].t, r.thick, parent)
			end
		end
		ghost(r.r)
	end
	for r in coroutine.wrap(function() runs(mids, 1) end) do
		local on = r.on
		if #on == 0 then tube(r.a, r.a + r.u * r.len, r.thick, parent) else
			if on[1].t > .3 then tube(r.a, r.a + r.u * on[1].t, r.thick, parent) end
			if r.len - on[#on].t > .3 then tube(r.a + r.u * on[#on].t, r.a + r.u * r.len, r.thick, parent) end
			for i = 1, #on - 1 do
				local A, B = on[i].c, on[i + 1].c
				if not (bayMid[A] and bayMid[A][B]) then tube(r.a + r.u * on[i].t, r.a + r.u * on[i + 1].t, r.thick, parent) end
			end
		end
		ghost(r.r)
	end
	for _, c in cells do
		if not used[c] then
			local _, look = nil, c.p.CFrame
			put("Rail_Post", CFrame.fromMatrix(c.top - Y * c.h, look.RightVector, Y), Vector3.new(1, c.h / 3.5, 1), parent)
		end
		ghost(c.p)
	end
end
local RAIL = { RailTop = 1, HandRail = 1, RailMid = 2, KneeRail = 2 }
local function collect(root, deep, visibleOnly)
	local posts, tops, mids = {}, {}, {}
	for _, d in deep and root:GetDescendants() or root:GetChildren() do
		if d:IsA("Part") and (not visibleOnly or d.Transparency < 1) then
			if d.Name == "RailPost" and d.Size.Y > 3.3 then posts[#posts + 1] = d elseif RAIL[d.Name] == 1 then tops[#tops + 1] = d elseif RAIL[d.Name] == 2 then mids[#mids + 1] = d end
		end
	end
	return posts, tops, mids
end
-- block rails that still show
local groups = {}
for _, d in yard:GetDescendants() do
	if d:IsA("Part") and d.Name == "RailPost" and d.Transparency < 1 then groups[d.Parent] = true end
end
for g in groups do
	local p, t, m = collect(g, false, true)
	railGroup(p, t, m, g)
	for _, c in g:GetChildren() do if c.Name == "PostFlange" or c.Name == "PostFlangeCollar" then drop(c) end end
end
-- one-colour baked rails: rebuild them from the parts they were baked from
local W = yard["17_Works"]
local function dropBakes(root, names)
	for _, n in names do local m = assert(root:FindFirstChild(n, true), "no bake " .. n) drop(m) end
end
local function fromBackup(srcRoot, name, live)
	local n = 0
	for _, m in srcRoot:GetDescendants() do
		if m.Name == name and (m:IsA("Model") or m:IsA("Folder")) and m:FindFirstChild("RailPost") then
			n += 1
			local p, t, r = collect(m, false, false)
			railGroup(p, t, r, live)
		end
	end
	assert(n == 1, name .. " found " .. n .. " times in the backup")
end
local before = #puts
for i = 1, 4 do
	local pod = W.TreatmentPods["Pod" .. i]
	fromBackup(bk.YardScenery, "Pod" .. i, pod)
	drop(pod.PodRail)
end
do -- the basins sit in the backup next to the access platform, which still has its block rails
	fromBackup(bk.YardScenery, "AerationBasins", W.AerationBasins)
	drop(W.AerationBasins.BasinRail)
end
local C = W.PrimaryClarifiers
for _, k in { "A", "B" } do fromBackup(bk.YardBake, "Clarifier" .. k, C["Clarifier" .. k]) end
fromBackup(bk.YardBake, "PrimaryClarifiers", C)
dropBakes(C, { "Bake_ClarA_2", "Bake_ClarA_3", "Bake_ClarB_1", "Bake_ClarB_3", "Bake_ClarLoose_1", "Bake_ClarLoose_6" })
fromBackup(bk.YardBake2, "FilterBeds", W.FilterBeds)
dropBakes(W.FilterBeds, { "Bake_W4_FilterBedsLoose_2" })
-- backup parts are only read: they are not in the yard
local function live(t) for d in t do if not d:IsDescendantOf(yard) then t[d] = nil end end end
live(drops) live(ghosts)

------------------------------------------------------------------ pipes
local PIPE = { Pipe = 1, Riser = 1, Drop = 1, AirLeg = 1, AirDrop = 1, Downcomer = 1, Feeder = 1 }
local function tag(c)
	local r, g, b = c.R, c.G, c.B
	if r > .6 and g > .45 and b < .35 then return "Yellow" end
	if b > r * 1.6 and b > g * 1.3 then return "Blue" end
	if g > r * 1.3 and g > .3 then return "Teal" end
	if r > g * 1.35 then return "Rust" end
	return "Grey"
end
local ELB = { Grey = "Pipe_Elbow_Grey", Blue = "Pipe_Elbow_Blue", Teal = "Pipe_Elbow_Teal", Rust = "Pipe_Elbow_Grey" }
local function pipeGroup(parts, balls, corners, parent, isLive)
	local ps = {}
	for _, d in parts do
		local u, len, dia = axis(d)
		ps[#ps + 1] = { d = d, u = u, a = d.Position - u * len / 2, b = d.Position + u * len / 2, dia = dia, tag = tag(d.Color) }
	end
	local function bend(C, tol)
		local ends, through = {}, 0
		for _, p in ps do
			local off = C - p.a
			if (off - p.u * off:Dot(p.u)).Magnitude > .15 then continue end -- the pipe does not point at this corner
			if (p.a - C).Magnitude < tol then ends[#ends + 1] = { p, "a", p.u } elseif (p.b - C).Magnitude < tol then ends[#ends + 1] = { p, "b", -p.u }
			else
				local t = (C - p.a):Dot(p.u)
				if t > 0 and t < (p.b - p.a).Magnitude and (p.a + p.u * t - C).Magnitude < .1 then through += 1 end
			end
		end
		if #ends == 2 and through == 0 and math.abs(ends[1][3]:Dot(ends[2][3])) < .1 then
			local e, f = ends[1], ends[2]
			local dia = math.max(e[1].dia, f[1].dia)
			local R = .8 * dia
			for _, x in ends do x[1][x[2]] = C + x[3] * R end
			put(ELB[e[1].tag], CFrame.fromMatrix(C + e[3] * R, -e[3], f[3], (-e[3]):Cross(f[3])), Vector3.one * dia / 2, parent)
			return true
		end
		note(("tee or end at %s: %d ends, %d through"):format(tostring(C), #ends, through))
		for _, x in ends do -- a flanged branch where a pipe meets another
			if #ends + through > 1 then put("Pipe_FlangeS", frame(C + x[3] * x[1].dia, x[3], Y), Vector3.new(.9, x[1].dia / 2 + .22, x[1].dia / 2 + .22), parent) end
		end
		return false
	end
	for _, b in balls do if bend(b.Position, .9) and isLive then ghost(b) end end
	for _, c in corners do if not bend(c[1], c[2]) then note("swept elbow not matched " .. tostring(c[1])) elseif isLive then for _, s in c[3]:GetChildren() do ghost(s) end end end
	for _, p in ps do
		local len = (p.b - p.a).Magnitude
		if p.tag == "Yellow" then tube(p.a, p.b, p.dia, parent) else
			local n = math.max(1, math.round(len / (5 * p.dia)))
			for i = 1, n do put("Pipe_" .. p.tag, frame(p.a:Lerp(p.b, (i - .5) / n), p.b - p.a, Y), Vector3.new(len / n / 10, p.dia / 2, p.dia / 2), parent) end
		end
		if isLive then ghost(p.d) end
	end
	return ps
end
local function corner(m) -- where the two straight lines of a swept elbow cross
	local seg = {}
	for _, s in m:GetChildren() do if s.Name == "ElbowSegment" then seg[#seg + 1] = s end end
	local A, B, far = nil, nil, 0
	for i = 1, #seg do for j = i + 1, #seg do local r = (seg[i].Position - seg[j].Position).Magnitude if r > far then A, B, far = seg[i], seg[j], r end end end
	local function snap(v) local a = Vector3.new(math.abs(v.X), math.abs(v.Y), math.abs(v.Z)) return a.X > .9 and Vector3.xAxis or a.Y > .9 and Y or a.Z > .9 and Vector3.zAxis or v end
	local u, v = snap(A.CFrame.RightVector), snap(B.CFrame.RightVector)
	local P = A.Position * (Vector3.one - u - v) + B.Position * u + A.Position * v
	return P, (P - A.Position).Magnitude + .5
end
local function flanges(parent, src)
	for _, d in src:GetDescendants() do
		if d:IsA("Part") and d.Name == "Flange" and (src ~= parent or d.Transparency < 1) then
			local od = d.Size.Y
			put(od < 2.2 and "Pipe_FlangeS" or "Pipe_FlangeL", d.CFrame, Vector3.new(1, od / 2, od / 2), parent)
			if src == parent then ghost(d) end
		elseif d:IsA("Part") and d.Name == "EndCapFlange" and (src ~= parent or d.Transparency < 1) then
			put("Pipe_Cap", d.CFrame, Vector3.new(1, d.Size.Y / 2, d.Size.Y / 2), parent)
			if src == parent then for _, c in d.Parent:GetChildren() do ghost(c) end end
		end
	end
end
local hall, rack = yard["03_FiltrationHall"].Pipework, yard["14_Enclosure"].Pipework
local allPipes = {}
for _, g in { hall, rack, W.AerationBasins, W.TreatmentPods, yard["04_PumpHouse"].Interior } do
	local parts, balls, corners = {}, {}, {}
	for _, d in g:GetChildren() do
		if d:IsA("Part") and d.Transparency < 1 and PIPE[d.Name] and d.Shape == Enum.PartType.Cylinder then parts[#parts + 1] = d
		elseif d:IsA("Part") and d.Name == "Elbow" and d.Transparency < 1 then balls[#balls + 1] = d
		elseif d.Name == "SweptElbow" then local P, tol = corner(d) corners[#corners + 1] = { P, tol, d } end
	end
	for _, p in pipeGroup(parts, balls, corners, g, true) do allPipes[#allPipes + 1] = p end
	flanges(g, g)
end
-- valves
local mid = Vector3.new(-125, 113, -24)
for _, v in hall:GetChildren() do
	if v.Name == "Valve" then
		local best
		for _, d in hall:GetChildren() do if d.Name == "Drop" and (Vector3.new(d.Position.X, v.Position.Y, d.Position.Z) - v.Position).Magnitude < .3 then best = d end end
		assert(best, "valve without a drop")
		local side = Vector3.new(0, 0, mid.Z > v.Position.Z and 1 or -1)
		put("Pipe_Valve", frame(Vector3.new(best.Position.X, v.Position.Y, best.Position.Z), Y, side), Vector3.one * best.Size.Y / 2, hall)
		ghost(v)
	end
end
put("Pipe_Valve", frame(Vector3.new(36, rack.Handwheel.Position.Y, -60.6), Y, -Vector3.zAxis), Vector3.one * 1.1, rack)
ghost(rack.Handwheel)
for _, v in W.AerationBasins:GetChildren() do
	if v.Name == "Valve" then put("Pipe_Valve", frame(v.Position, Vector3.xAxis, Y), Vector3.one * .45, W.AerationBasins) ghost(v) end
end
-- brackets and the rack
local function saddles(d, top, parent)
	for _, p in allPipes do
		local t = (d.Position - p.a):Dot(p.u)
		local c = p.a + p.u * t
		if math.abs(p.u.Y) < .1 and t > 0 and t < (p.b - p.a).Magnitude and math.abs(c.Y - p.dia / 2 - top) < .15 and ((c - d.Position) * Vector3.new(1, 0, 1)).Magnitude < math.max(d.Size.X, d.Size.Z) / 2 then
			put("Pipe_Saddle", frame(c, p.u, Y), Vector3.new(1, p.dia / 2, p.dia / 2), parent)
		end
	end
end
for _, d in hall:GetChildren() do
	if d.Name == "WallBracket" then put("Pipe_Arm", d.CFrame, Vector3.new(1, d.Size.Y / .35, 1), hall) saddles(d, d.Position.Y + d.Size.Y / 2, hall) ghost(d)
	elseif d.Name == "BracketStrut" then for i = -1, 1, 2 do put("Pipe_Strut", CFrame.fromMatrix(d.Position + Y * i * 2.4, Y, Vector3.zAxis, Vector3.xAxis), Vector3.new(.96, 1.33, .75), hall) end ghost(d) end
end
local function beam(a, b, up_, h, w, parent)
	local len = (b - a).Magnitude
	local n = math.max(1, math.round(len / 12.5))
	for i = 1, n do put("Rack_Beam", frame(a:Lerp(b, (i - .5) / n), b - a, up_), Vector3.new(len / n / 12.5, h, w / .6), parent) end
end
for _, d in rack:GetChildren() do
	if not d:IsA("BasePart") then continue end
	local s, p = d.Size, d.Position
	if d.Name == "RackBeam" then beam(p - Vector3.xAxis * s.X / 2, p + Vector3.xAxis * s.X / 2, Y, s.Y, s.Z, rack) ghost(d)
	elseif d.Name == "RackCross" or d.Name == "RackCap" then
		beam(p - Vector3.zAxis * s.Z / 2, p + Vector3.zAxis * s.Z / 2, Y, s.Y, s.X, rack)
		if d.Name == "RackCross" then saddles(d, p.Y + s.Y / 2, rack) end
		ghost(d)
	elseif d.Name == "RackColumn" then
		local top, base = p.Y + s.Y / 2, 102.79
		put("Rack_Column", CFrame.new(p.X, base, p.Z), Vector3.new(1, (top - base) / 19, 1), rack)
		ghost(d)
	end
end
-- pipe bridges, from the parts they were baked from. Concrete feet and cable trays keep their baked mesh
for _, m in bk.YardBake.PipeBridges:GetChildren() do
	if m.Name == "BuriedServiceConnection" then continue end
	local liveM = assert(W.PipeBridges:FindFirstChild(m.Name), m.Name)
	local parts, balls, corners = {}, {}, {}
	for _, d in m:GetDescendants() do
		if d:IsA("Part") and d.Parent == m then
			if PIPE[d.Name] then parts[#parts + 1] = d
			elseif d.Name == "Elbow" then balls[#balls + 1] = d
			elseif d.Name == "BentColumn" then put("Rack_Column", CFrame.fromMatrix(d.Position - Y * d.Size.Y / 2, d.CFrame.RightVector, Y), Vector3.new(.8 / .9, d.Size.Y / 19, .8 / .9), liveM)
			elseif d.Name == "BentBeam" or d.Name == "Stringer" or d.Name == "KneeBrace" then
				local u, len, th = axis(d)
				beam(d.Position - u * len / 2, d.Position + u * len / 2, Y, th, th, liveM)
			end
		elseif d.Name == "SweptElbow" and d:IsA("Model") then local P, tol = corner(d) corners[#corners + 1] = { P, tol, d } end
	end
	pipeGroup(parts, balls, corners, liveM, false)
	flanges(liveM, m)
	for _, b in liveM:GetChildren() do
		if b.Name:match("^Bake_PB_") and b.Material ~= Enum.Material.Concrete and math.abs(b.Size.Y - .3) > .01 then drop(b) end
	end
end
live(ghosts)

------------------------------------------------------------------ report or build
local o = {}
for d in drops do if d.Name:match("^Bake") then o[#o + 1] = "bake " .. d.Name end end
for k, n in stats do o[#o + 1] = k .. " " .. n end
table.sort(o)
local head = ("puts %d, drops %d, ghosts %d\n"):format(#puts, (function() local n = 0 for _ in drops do n += 1 end return n end)(), (function() local n = 0 for _ in ghosts do n += 1 end return n end)())
if DRY then return head .. table.concat(o, "\n") .. "\nNOTES\n" .. table.concat(notes, "\n") end
local kit = SS.R55_Kits.Pipes
assert(not SS.BackupR55:FindFirstChild("YardPipes"), "already swapped")
for _, p in puts do assert(kit:FindFirstChild(p[1]), "kit has no " .. p[1]) end
local bak = Instance.new("Folder")
bak.Name = "YardPipes"
for d in drops do
	local c = d:Clone()
	c:SetAttribute("BackupOf", d:GetFullName())
	c.Parent = bak
end
bak.Parent = SS.BackupR55
local folders = {}
for i, p in puts do
	local f = folders[p[4]]
	if not f then
		f = Instance.new("Folder")
		f.Name = "R55_Pipes"
		folders[p[4]] = f
	end
	local q = kit[p[1]]:Clone()
	q.Size *= p[3]
	q.CFrame = p[2] * CFrame.new(q:GetAttribute("R55At") * p[3])
	q:SetAttribute("R55At", nil)
	q.Parent = f
	if i % 400 == 0 then task.wait() end
end
for parent, f in folders do f.Parent = parent task.wait() end
for d in ghosts do
	d:SetAttribute("R55Transparency", d.Transparency)
	d.Transparency, d.CastShadow = 1, false
	d:SetAttribute("R55Collider", true)
end
for d in drops do d:Destroy() end
game:GetService("ChangeHistoryService"):SetWaypoint("R55 rails and pipes")
return head .. "built"
