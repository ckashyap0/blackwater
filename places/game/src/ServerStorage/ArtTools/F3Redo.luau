--!nonstrict
-- Floor 3 model redo (Ryan's agent, Dec 25). Edit-mode tool only; nothing in the game requires it.
-- Swap(tbl, only, dry): tbl[kit name] = entry or list of entries (list = alternates between copies).
--   entry: n = new mesh; s = number or Vector3 scale; yaw; y = bottom above the old bottom; z = 'c' centre | 'k' back edge kept (default)
--          fr = {min,max} the new mesh's box in the prop frame: placed on the old pivot instead of by the old box
--          add = more pieces {n=,s=,yaw=,at=Vector3 centre-bottom in the prop frame}; keep = old part names left alone; col=false no collider
-- Restore(kit names) undoes it. Old parts go to ServerStorage.BackupF3_Ryan, nothing is deleted.
local SS, CS = game:GetService('ServerStorage'), game:GetService('CollectionService')
local L3 = workspace.BlackwaterAuthoring.Level3
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local M = {}
M.FR = require(SS.ArtTools.F3RedoTable:Clone()).FR or {} -- boxes of the new meshes in the prop frame
local SPECIAL = {'Light','ProximityPrompt','Sound','ParticleEmitter','Beam','Trail','SurfaceGui','BillboardGui','ClickDetector','Constraint','LuaSourceContainer'}
local PLAIN = {CollideDec4=true, ZFixDec4=true}
function M.Stash() local b = SS:FindFirstChild('BackupF3_Ryan') if not b then b = Instance.new('Folder') b.Name = 'BackupF3_Ryan' b.Parent = SS end return b end
local cache = {}
function M.Kit(n)
	if cache[n] then return cache[n] end
	local function mp(k) return k and (k:IsA('MeshPart') and k or k:FindFirstChildWhichIsA('MeshPart', true)) end
	for _, f in {'BW_ModelKit_F3_ryan', 'BW_ModelKit_F5_claude56', 'BW_ModelKit_F5_place2'} do
		local r = SS:FindFirstChild(f) local k = r and (mp(r:FindFirstChild(n)) or mp(r:FindFirstChild('BW5_' .. n)) or mp(r:FindFirstChild('BW5_' .. n .. '_Model')))
		if k then cache[n] = k return k end
	end
	for _, L in {'Level4', 'Level5'} do local k = workspace.BlackwaterAuthoring[L]:FindFirstChild('BW5_' .. n, true) if k then k = mp(k) if k then cache[n] = k return k end end end
end
function M.KitName(m)
	if m.Name == 'FireExtinguisher' then return 'FireExtinguisher' end
	if m.Name:find('^EmergencyLight_') then return 'WallEmergencyLight' end
	if m.Name:find('^EyewashStation_') then return 'EyewashOld' end
	local first for _, p in m:GetChildren() do if p:IsA('MeshPart') then local a = p.Name:match('^(.-)__') if a then if first == p.Name then return end first = first or p.Name end end end if first then return first:match('^(.-)__') end
	if m:FindFirstChildWhichIsA('MeshPart') then return (m.Name:match('^(F3%a+)')) end
end
local function live(p)
	for _, t in CS:GetTags(p) do if not PLAIN[t] then return true end end
	if p:GetAttribute('Ref') then return true end
	for k in p:GetAttributes() do if k:sub(1, 2) == 'EH' then return true end end
	for _, d in p:GetDescendants() do if d:IsA('BasePart') then return true end for _, c in SPECIAL do if d:IsA(c) then return true end end end
	return false
end
M.Live = live
local function box(pv, parts)
	local lo, hi = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9)
	for _, p in parts do
		local c = pv:ToObjectSpace(p.CFrame) local h = p.Size / 2
		local r, u, l = c.RightVector * h.X, c.UpVector * h.Y, c.LookVector * h.Z
		local e = V(math.abs(r.X) + math.abs(u.X) + math.abs(l.X), math.abs(r.Y) + math.abs(u.Y) + math.abs(l.Y), math.abs(r.Z) + math.abs(u.Z) + math.abs(l.Z))
		lo = lo:Min(c.Position - e) hi = hi:Max(c.Position + e)
	end
	return lo, hi
end
M.Box = box
function M.Find(tbl, only)
	local out = {}
	for _, m in L3:GetDescendants() do if m:IsA('Model') then
		local k = m:GetAttribute('F3Kit') or M.KitName(m)
		if k and tbl[k] and (not only or table.find(only, k)) then table.insert(out, {m, k}) end
	end end
	table.sort(out, function(a, b) local p, q = a[1]:GetPivot().Position, b[1]:GetPivot().Position if a[2] ~= b[2] then return a[2] < b[2] end if math.abs(p.X - q.X) > .01 then return p.X < q.X end return p.Z < q.Z end)
	return out
end
local function piece(n, s, group)
	local p = M.Kit(n):Clone()
	for _, c in p:GetChildren() do if not c:IsA('SurfaceAppearance') then c:Destroy() end end
	for a in p:GetAttributes() do p:SetAttribute(a, nil) end for _, t in p:GetTags() do p:RemoveTag(t) end
	p.Name = 'BW5_' .. n p.Anchored = true p.CanCollide = false p.CanTouch = false p.CanQuery = false p.CastShadow = true p.Transparency = 0 p.Size = p.Size * s
	p.CollisionFidelity = Enum.CollisionFidelity.Box p.RenderFidelity = Enum.RenderFidelity.Automatic
	p:SetAttribute('F3New', true) p:SetAttribute('PlacedBy', 'claude56') return p
end
function M.Swap(tbl, only, dry)
	local log, cnt, miss = {}, {}, {}
	for i, x in M.Find(tbl, only) do
		local m, k = x[1], x[2]
		if m:GetAttribute('F3Placed') then continue end
		local e = tbl[k] if e[1] then e = e[((cnt[k] or 0) % #e) + 1] end
		if not M.Kit(e.n) then miss[e.n] = true continue end
		cnt[k] = (cnt[k] or 0) + 1
		if dry then continue end
		local pv, old, vis = m:GetPivot(), {}, {}
		local anycol, group, colbox = false, 'Default', nil
		for _, d in m:GetDescendants() do if d:IsA('BasePart') then
			table.insert(old, d)
			if d.CanCollide then anycol = true group = d.CollisionGroup if d.Name == 'Collider' then colbox = d end end
			if d.Transparency < .95 and d.Name ~= 'Collider' then table.insert(vis, d) end
		end end
		if #vis == 0 then continue end
		local lo, hi = box(pv, vis)
		local f = Instance.new('Folder') f.Name = m.Name f:SetAttribute('BackupOf', m:GetFullName())
		local ov = Instance.new('ObjectValue') ov.Name = 'Model' ov.Value = m ov.Parent = f
		if m.PrimaryPart then local pp = Instance.new('ObjectValue') pp.Name = 'Primary' pp.Value = m.PrimaryPart pp.Parent = f end
		f.Parent = M.Stash()
		for _, d in old do
			if e.keep and table.find(e.keep, d.Name) then continue end
			if d.Name == 'Collider' and e.col == 'old' then continue end
			if live(d) then
				d:SetAttribute('F3T', d.Transparency) d:SetAttribute('F3Col', d.CanCollide) d.Transparency = 1 if d.Name ~= 'Collider' then d.CanCollide = false end d.CastShadow = false
			else if d.Parent ~= m then d:SetAttribute('F3Sub', d.Parent.Name) end d.Parent = f end
		end
		m.WorldPivot = pv
		local s = e.s or 1 if type(s) == 'number' then s = V(s, s, s) end
		local p = piece(e.n, s) local yaw = math.rad(e.yaw or 0) local sz = p.Size
		local tr = (e.yaw or 0) % 180 == 90 and V(sz.Z, sz.Y, sz.X) or sz
		local c
		local fr = e.fr or (e.f and M.FR[e.n]) if e.f and not fr then error('no frame for ' .. e.n) end if e.fr then e = setmetatable({fr = e.fr}, {__index = e}) end if fr then c = (fr[1] + fr[2]) / 2 * s + (e.at or Vector3.zero)
		else
			c = V((lo.X + hi.X) / 2, lo.Y + (e.y or 0) + tr.Y / 2, e.z == 'c' and (lo.Z + hi.Z) / 2 or hi.Z - tr.Z / 2)
		end
		p.CFrame = pv * C(c) * A(0, yaw, 0) p.Parent = m
		local news = {p}
		for _, a in e.add or {} do local q = piece(a.n, typeof(a.s) == 'Vector3' and a.s or V(1, 1, 1) * (a.s or 1)) q.CFrame = pv * C(a.at + V(0, q.Size.Y / 2, 0)) * A(0, math.rad(a.yaw or 0), 0) q.Parent = m table.insert(news, q) end
		if anycol and e.col ~= false and e.col ~= 'old' then
			local live0 = colbox and colbox.Parent == m and colbox
			local q = live0 or Instance.new('Part')
			local nlo, nhi = box(pv, {p}) local z = nhi - nlo
			if not live0 then q.Name = 'Collider' q.Anchored = true q.Transparency = 1 q.CastShadow = false q.CanTouch = false q.CollisionGroup = group q:SetAttribute('F3New', true) end
			if live0 then q:SetAttribute('F3Size', q.Size) q:SetAttribute('F3CF', q.CFrame) end
			q.Size = V(z.X * .94, z.Y, z.Z * .94) q.CFrame = pv * C((nlo + nhi) / 2) q.CanCollide = true q.Parent = m
		end
		m:SetAttribute('F3Placed', e.n) m:SetAttribute('F3Kit', k)
		if i % 20 == 0 then task.wait() end
	end
	for k, n in cnt do table.insert(log, k .. ' ' .. n) end for n in miss do table.insert(log, '!! missing ' .. n) end table.sort(log)
	return table.concat(log, ', ')
end
function M.Restore(names)
	local n = 0
	for _, f in M.Stash():GetChildren() do local m = f:FindFirstChild('Model') and f.Model.Value
		if m and m:GetAttribute('F3Kit') and table.find(names, m:GetAttribute('F3Kit')) then
			for _, d in m:GetDescendants() do if d:IsA('BasePart') and d:GetAttribute('F3New') then d:Destroy() end end
			for _, d in m:GetDescendants() do if d:IsA('BasePart') then
				if d:GetAttribute('F3T') then d.Transparency = d:GetAttribute('F3T') d.CanCollide = d:GetAttribute('F3Col') d:SetAttribute('F3T', nil) d:SetAttribute('F3Col', nil) end
				if d:GetAttribute('F3Size') then d.Size = d:GetAttribute('F3Size') d.CFrame = d:GetAttribute('F3CF') d:SetAttribute('F3Size', nil) d:SetAttribute('F3CF', nil) end end end
			for _, d in f:GetChildren() do if d:IsA('BasePart') then local sub = d:GetAttribute('F3Sub') d:SetAttribute('F3Sub', nil) d.Parent = sub and m:FindFirstChild(sub, true) or m end end
			if f:FindFirstChild('Primary') then m.PrimaryPart = f.Primary.Value end
			m:SetAttribute('F3Placed', nil) m:SetAttribute('F3Kit', nil) f:Destroy() n += 1
		end
	end
	return n
end
return M
