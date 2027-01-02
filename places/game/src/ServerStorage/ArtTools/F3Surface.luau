--!nonstrict
-- Floor 3 wall, floor and ceiling finishes (Ryan's agent, Dec 25). Edit mode only.
-- Every wall part is one slab shared by two rooms: its own material is the finish of one side, and a .03 thick
-- F3Face sheet carries the other side's finish. Old look is in the attributes F3Mat / F3Var / F3Col. Restore() undoes all of it.
local MS = game:GetService('MaterialService')
local L3 = workspace.BlackwaterAuthoring.Level3
local S = L3['01_Shell']
local V = Vector3.new
local M = {}
-- room boxes x0,x1,y0,y1,z0,z1 and finishes wall, dado, floor, ceiling = {variant, tint}
M.Rooms = {
	Concourse = {-50,50,-280,-264,-80,-30, {'BW4N_TanPlaster'},{'BW4N_DadoBrown'},{'BW4N_HallFloor'},{'BW4N_PaintedSoffit'}},
	Landing = {-19,19,-280,-264,-30,-8, {'BW4N_TanPlaster'},{'BW4N_DadoBrown'},{'BW4N_HallFloor'},{'BW4N_PaintedSoffit'}},
	Lab = {50,130,-280,-264,-80,-30, {'BW4N_WallTile'},{'BW4N_DadoTile'},{'BW4N_VinylTile'},{'BW4N_FibreCeiling'}},
	Office = {130,200,-280,-264,-80,-30, {'BW4N_OfficePaper'},{'BW4N_DadoBrown','e0d6ce'},{'BW4N_LinoBrown'},{'BW4N_FibreCeiling','f4eee4'}},
	Dosing = {-130,-50,-280,-264,-80,-30, {'BW4N_BoardTile'},{'BW4N_DadoGrey'},{'BW4N_PlantFloor'},{'BW4N_SprayedSoffit'}},
	FanRoom = {-200,-130,-280,-264,-80,-30, {'BW4N_CastRepair'},{'BW4N_DadoNavy'},{'BW4N_PlantFloor','e6e2dc'},{'BW4N_SprayedSoffit','e8e6e2'}},
	Hall = {-150,150,-292.5,-238,-280,-80, {'BW3N_HallConc'},{'BW4N_DadoGrey','8f979c'},{'BW3N_BigFloor'},nil},
	Store = {-200,-150,-292.5,-268,-280,-80, {'BW3N_PlantBlock','e9e4da'},{'BW4N_DadoBrown','d8cec6'},{'BW3N_BigFloor','eee9e2'},{'BW4N_SprayedSoffit'}},
	Pumps = {150,200,-292.5,-268,-280,-80, {'BW3N_PlantBlock','dfe4e4'},{'BW4N_DadoNavy','e4e8ec'},{'BW3N_BigFloor'},{'BW4N_SprayedSoffit','eef0f2'}},
}
local I = {Wall = 7, Pilaster = 7, LowerPaint = 8, Floor = 9, Slab = 9, Ceiling = 10}
function M.Room(p) for n, r in M.Rooms do if p.X > r[1] and p.X < r[2] and p.Y > r[3] - .3 and p.Y < r[4] + .3 and p.Z > r[5] and p.Z < r[6] then return n end end end
local function set(p, f)
	local v = f and MS:FindFirstChild(f[1], true) if not v then return false end
	if not p:GetAttribute('F3Face') and p:GetAttribute('F3Var') == nil then p:SetAttribute('F3Mat', p.Material.Name) p:SetAttribute('F3Var', p.MaterialVariant) p:SetAttribute('F3Col', p.Color) end
	p.Material = v.BaseMaterial p.MaterialVariant = v.Name p.Color = Color3.fromHex(f[2] or 'ffffff') return true
end
-- room sides of a wall made of several slabs round openings: full-height sheets where the wall is solid, so the pattern runs through
function M.Sides()
	local groups, made = {}, 0
	for _, p in S:GetDescendants() do if p:IsA('BasePart') and p.Name == 'Wall' and not p:IsDescendantOf(S:FindFirstChild('Chamber')) and not p:IsDescendantOf(S:FindFirstChild('PumpPit')) then
		local along = p.Size.X < p.Size.Z and 'Z' or 'X' local n = along == 'Z' and 'X' or 'Z'
		local k = p.Parent:GetFullName() .. n .. math.round(p.Position[n] * 20) groups[k] = groups[k] or {n = n, along = along, parent = p.Parent} table.insert(groups[k], p)
	end end
	for _, g in groups do for _, sd in {1, -1} do
		local face = g[1].Position[g.n] + sd * g[1].Size[g.n] / 2
		for rn, r in M.Rooms do
			local lo, hi = g.along == 'X' and r[1] or r[5], g.along == 'X' and r[2] or r[6] local y0, y1 = r[3], r[4]
			local nlo, nhi = g.along == 'X' and r[5] or r[1], g.along == 'X' and r[6] or r[2]
			if face + sd * .7 > nhi or face + sd * .7 < nlo then continue end
			local cuts, ps = {lo, hi}, {}
			for _, p in ipairs(g) do local a0, a1 = math.max(lo, p.Position[g.along] - p.Size[g.along] / 2), math.min(hi, p.Position[g.along] + p.Size[g.along] / 2) local b0, b1 = math.max(y0, p.Position.Y - p.Size.Y / 2), math.min(y1, p.Position.Y + p.Size.Y / 2)
				if a1 - a0 > .05 and b1 - b0 > .05 then table.insert(ps, {a0, a1, b0, b1}) table.insert(cuts, a0) table.insert(cuts, a1) end end
			if #ps == 0 then continue end
			table.sort(cuts) local cols = {}
			for i = 1, #cuts - 1 do if cuts[i + 1] - cuts[i] > .02 then
				local mid = (cuts[i] + cuts[i + 1]) / 2 local iv = {}
				for _, q in ps do if q[1] < mid and q[2] > mid then table.insert(iv, {q[3], q[4]}) end end table.sort(iv, function(u, w) return u[1] < w[1] end)
				local un = {} for _, q in iv do local l = un[#un] if l and q[1] <= l[2] + .12 then l[2] = math.max(l[2], q[2]) else table.insert(un, {q[1], q[2]}) end end
				local key = '' for _, q in un do key ..= string.format('%.1f_%.1f;', q[1], q[2]) end
				local last = cols[#cols] if last and last.key == key and math.abs(last.x1 - cuts[i]) < .03 then last.x1 = cuts[i + 1] else table.insert(cols, {x0 = cuts[i], x1 = cuts[i + 1], key = key, un = un}) end
			end end
			for _, c in cols do for _, q in c.un do
				local w = Instance.new('Part') w.Name = 'WallFace' w.Anchored = true w.CanCollide = false w.CanQuery = false w.CanTouch = false w.CastShadow = false
				local x, y, z = (c.x0 + c.x1) / 2, (q[1] + q[2]) / 2, face + sd * .015
				w.Size = g.along == 'X' and V(c.x1 - c.x0, q[2] - q[1], .03) or V(.03, q[2] - q[1], c.x1 - c.x0)
				w.CFrame = CFrame.new(g.along == 'X' and V(x, y, z) or V(z, y, x)) w:SetAttribute('F3Face', rn)
				if set(w, r[7]) then w.Parent = g.parent made += 1 end
			end end
		end
	end end
	return made
end
function M.Apply()
	for _, d in S:GetDescendants() do if d:GetAttribute('F3Face') then d.Parent = nil end end
	local n, faces, none = 0, 0, {}
	for _, p in S:GetDescendants() do
		local i = p:IsA('BasePart') and p.Transparency < .9 and I[p.Name] if not i or p:IsDescendantOf(S:FindFirstChild('Chamber')) or p:IsDescendantOf(S:FindFirstChild('PumpPit')) then continue end
		if i == 7 or i == 8 then
			local ax = p.Size.X < p.Size.Z and V(1, 0, 0) or V(0, 0, 1) if p.Name == 'Pilaster' then ax = math.abs(p.Position.X) > 148 and V(1,0,0) or V(0,0,1) end
			local half = (p.Size.X < p.Size.Z and p.Size.X or p.Size.Z) / 2
			if p.Name == 'Pilaster' then set(p, M.Rooms.Hall[7]) n += 1 continue end
			if p.Parent.Name == 'WallN_Up' then
				local z = p.Position.Z
				if i == 7 or z < -80 then if set(p, M.Rooms.Hall[i]) then n += 1 end end
				if i == 8 and z > -80 then for rn, r in M.Rooms do if r[5] == -80 then
					local x0, x1 = math.max(p.Position.X - p.Size.X / 2, r[1]), math.min(p.Position.X + p.Size.X / 2, r[2])
					if x1 - x0 > .05 then
						local q = Instance.new('Part') q.Name = 'WallFace' q.Anchored = true q.CanCollide = false q.CanQuery = false q.CanTouch = false q.CastShadow = false
						local t = i == 7 and .03 or .02 q.Size = V(x1 - x0, p.Size.Y, t) q.CFrame = CFrame.new((x0 + x1) / 2, p.Position.Y, z + p.Size.Z / 2 + t / 2) q:SetAttribute('F3Face', rn)
						if set(q, r[i]) then q.Parent = p.Parent faces += 1 end
					end
				end end end
				continue
			end
			local a, b = M.Room(p.Position + ax * (half + .7)), M.Room(p.Position - ax * (half + .7))
			if i == 8 then -- a dado sheet: the side it shows is the one with air in front
				local f = a and M.Room(p.Position + ax * .35) == a and a or b if a and b then f = nil
					for _, q in {{a, 1}, {b, -1}} do local rp = RaycastParams.new() rp.FilterDescendantsInstances = {p} local h = workspace:Raycast(p.Position, ax * q[2] * .45, rp) if not h or h.Instance.Name ~= 'Wall' then f = q[1] end end end
				if f then if set(p, M.Rooms[f][8]) then n += 1 end else table.insert(none, p:GetFullName()) end
			else
				if not a and not b then table.insert(none, p:GetFullName()) continue end
				local own = a or b local other = a and b and b ~= a and b
				if set(p, M.Rooms[own][7]) then n += 1 end
				if false then
					local q = Instance.new('Part') q.Name = 'WallFace' q.Anchored = true q.CanCollide = false q.CanQuery = false q.CanTouch = false q.CastShadow = false
					q.Size = ax.X == 1 and V(.03, p.Size.Y, p.Size.Z) or V(p.Size.X, p.Size.Y, .03) q.CFrame = CFrame.new(p.Position - ax * (half + .015)) q:SetAttribute('F3Face', other)
					if set(q, M.Rooms[other][7]) then q.Parent = p.Parent faces += 1 end
				end
			end
		else
			local r = M.Room(p.Position + V(0, i == 9 and p.Size.Y / 2 + 1 or -p.Size.Y / 2 - 1, 0))
			if r and M.Rooms[r][i] and set(p, M.Rooms[r][i]) then n += 1 elseif not r then table.insert(none, p:GetFullName()) end
		end
	end
	return n, faces + M.Sides(), none
end
function M.Restore() for _, p in S:GetDescendants() do if p:GetAttribute('F3Face') then p.Parent = nil elseif p:IsA('BasePart') and p:GetAttribute('F3Var') ~= nil then p.Material = Enum.Material[p:GetAttribute('F3Mat')] p.MaterialVariant = p:GetAttribute('F3Var') p.Color = p:GetAttribute('F3Col') p:SetAttribute('F3Mat', nil) p:SetAttribute('F3Var', nil) p:SetAttribute('F3Col', nil) end end end
return M
