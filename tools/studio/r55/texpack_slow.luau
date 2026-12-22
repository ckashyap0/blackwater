-- Slow repair for missing TexturePacks when Studio's upload limit (429) is hit: one set at a time, one upload each.
-- The SurfaceAppearance is reset while detached, so only its finished state is uploaded. Run again until "left 0".
local SS = game:GetService("SerializationService")
local ROOTS, GAP = { workspace.BlackwaterAuthoring.Level5, workspace.BlackwaterAuthoring.Elevator }, 9
local function has(d)
	local s = buffer.tostring(SS:SerializeInstancesAsync({ d }))
	local p = s:find("TexturePackContent", 1, true)
	return p and s:sub(p, p + 90):find("rbxassetid://%d") ~= nil
end
local sets, keys, out, t0 = {}, {}, {}, os.clock()
for _, r in ROOTS do
	for _, d in r:GetDescendants() do
		if d:IsA("SurfaceAppearance") and d.ColorMap ~= "" and not has(d) then -- a normal map alone makes no pack
			local k = d.ColorMap .. d.NormalMap
			if not sets[k] then sets[k] = {} keys[#keys + 1] = k end
			table.insert(sets[k], d)
		end
	end
end
local left = #keys
for _, k in keys do
	if os.clock() - t0 > 40 then break end
	local g = sets[k]
	for _, d in g do
		local p, v = d.Parent, d.RoughnessMap
		d.Parent = nil
		d.RoughnessMap = ""
		d.RoughnessMap = v
		d.Parent = p
	end
	task.wait(GAP)
	local ok = 0
	for _, d in g do if has(d) then ok += 1 end end
	if ok == #g then left -= 1 end
	out[#out + 1] = g[1].Parent.Name .. " " .. ok .. "/" .. #g
end
return "sets " .. #keys .. " left " .. left .. "\n" .. table.concat(out, "\n")
