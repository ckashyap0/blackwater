--!nonstrict
-- (Dec 25, Ryan: 'no need to outline everything, just outline the outer part of the task') which parts of a thing its white
-- outline goes round. Used by ObjectiveController (the task outlines) and InteractionController (the thing you look at).
-- One part that makes up most of the thing (a housing, a desk, a console) is outlined alone: its buttons, levers and wires
-- are not. A thing with no such part keeps only the parts that stick out; whatever sits inside another part is left out.
local M = {}
local COVER = 0.5 -- the share of the whole thing's face one part has to fill to stand for it
local SLACK = 0.12 -- studs a part may stick out of another and still count as inside it

local function extents(p, frame)
	local cf, h = frame:ToObjectSpace(p.CFrame), p.Size / 2
	local x, y, z = cf.XVector, cf.YVector, cf.ZVector
	local r = Vector3.new(
		math.abs(x.X) * h.X + math.abs(y.X) * h.Y + math.abs(z.X) * h.Z,
		math.abs(x.Y) * h.X + math.abs(y.Y) * h.Y + math.abs(z.Y) * h.Z,
		math.abs(x.Z) * h.X + math.abs(y.Z) * h.Y + math.abs(z.Z) * h.Z
	)
	return cf.Position - r, cf.Position + r
end
local function face(v)
	local a = { v.X, v.Y, v.Z }
	table.sort(a)
	return a[2] * a[3]
end
function M.Outer(list)
	if #list < 2 then
		return list
	end
	local big = list[1]
	for _, p in list do
		if face(p.Size) > face(big.Size) then
			big = p
		end
	end
	local frame, box = big.CFrame, {}
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for i, p in list do
		local a, b = extents(p, frame)
		box[i] = { a, b }
		lo, hi = lo:Min(a), hi:Max(b)
	end
	if face(big.Size) >= COVER * face(hi - lo) then
		return { big }
	end
	local out = {}
	for i, p in list do
		local a, b = box[i][1] + Vector3.one * SLACK, box[i][2] - Vector3.one * SLACK
		local inside = false
		for k in list do
			if k ~= i and face(list[k].Size) > face(p.Size) then
				local c, e = box[k][1], box[k][2]
				if a.X >= c.X and a.Y >= c.Y and a.Z >= c.Z and b.X <= e.X and b.Y <= e.Y and b.Z <= e.Z then
					inside = true
					break
				end
			end
		end
		if not inside then
			table.insert(out, p)
		end
	end
	return #out > 0 and out or list
end
-- the solid, visible parts of a model
function M.Solid(model)
	local list = {}
	for _, d in model:GetDescendants() do
		if d:IsA('BasePart') and d.Transparency < 0.95 then
			local s = d.Size
			local thin = math.min(s.X, s.Y, s.Z) < 0.12 and math.max(s.X, s.Y, s.Z) < 3
			if not thin and s.X * s.Y * s.Z > 0.01 then
				table.insert(list, d)
			end
		end
	end
	return list
end
-- what one Highlight should go round for this model: its outer part, or the model itself
local known = setmetatable({}, { __mode = 'k' })
function M.Adornee(model)
	local k = known[model]
	if k and k.Parent then
		return k
	end
	-- (R89, Ryan: 'the outline is the outer car, not every detail') the car has no one part that is all of it: the biggest is its trim. One line
	-- round everything together instead
	if model:GetAttribute('OutlineWhole') then known[model] = model return model end
	local list = M.Outer(M.Solid(model))
	k = #list == 1 and list[1] or model
	known[model] = k
	return k
end
-- (Dec 25, Ryan: 'just have one main one around the whole task') what ObjectiveController outlines right now, so the
-- look-at line (InteractionController) goes round the same thing and never draws a second line over it.
M.Task = setmetatable({}, { __mode = 'k' }) -- target part -> the thing its outline goes round
M.Look = { obj = nil, k = 0, at = 0 } -- the one you are looking at: its task line stays lit up close (there is no second line)
return table.freeze(M)
