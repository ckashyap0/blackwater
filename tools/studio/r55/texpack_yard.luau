-- Yard only: finds paint sets with no saved TexturePack and has Studio send them again, a few per run with pauses (Roblox answers 429 when hurried).
-- Run it until it says "missing 0". Maps end exactly as they were.
local SS, LS, t0 = game:GetService("SerializationService"), game:GetService("LogService"), os.clock()
local function missing(d)
	local s = buffer.tostring(SS:SerializeInstancesAsync({ d }))
	local p = s:find("TexturePackContent", 1, true)
	return not (p and s:sub(p, p + 110):find("rbxassetid://%d"))
end
local sets, order = {}, {}
for _, r in { workspace.BlackwaterAuthoring.SurfaceYard, game.ServerStorage.R55_Kits } do
	for _, d in r:GetDescendants() do
		if d:IsA("SurfaceAppearance") then
			local k = table.concat({ d.ColorMap, d.NormalMap, d.RoughnessMap, d.MetalnessMap, d.AlphaMode.Name }, "|")
			if not sets[k] then sets[k] = {} order[#order + 1] = k end
			table.insert(sets[k], d)
		end
	end
end
local bad = {}
for i, k in order do -- the first and last part speak for the set
	if missing(sets[k][1]) or missing(sets[k][#sets[k]]) then bad[#bad + 1] = k end
	if i % 40 == 0 then task.wait() end
end
local o, sent = {}, 0
for _, k in bad do
	if os.clock() - t0 > 42 then break end
	local g = sets[k]
	local prop = g[1].RoughnessMap ~= "" and "RoughnessMap" or "NormalMap"
	local v = g[1][prop]
	for _, d in g do d[prop] = "" end
	for _, d in g do d[prop] = v end
	sent += 1
	task.wait(9)
	o[#o + 1] = g[1].Parent.Name .. " x" .. #g .. (missing(g[1]) and " still missing" or " saved")
end
return "sets " .. #order .. " missing " .. #bad .. " sent " .. sent .. "\n" .. table.concat(o, "\n")
