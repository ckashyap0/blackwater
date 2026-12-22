-- Finds SurfaceAppearances with no saved TexturePack (they can look flat in the live game) and makes Studio upload them again.
-- The four maps end exactly as they were. Runs in slices of 45 s: set START to where the last run stopped.
local SS, LS, t0 = game:GetService("SerializationService"), game:GetService("LogService"), os.clock()
local START, FIX = 1, true
local list = {}
for _, r in { workspace, game.ReplicatedStorage, game.ServerStorage:FindFirstChild("GameAssets") } do
	for _, d in r:GetDescendants() do if d:IsA("SurfaceAppearance") then list[#list + 1] = d end end
end
local function missing(d)
	local ok, b = pcall(SS.SerializeInstancesAsync, SS, { d })
	local s = ok and buffer.tostring(b) or ""
	local p = s:find("TexturePackContent", 1, true)
	return not (p and s:sub(p, p + 110):find("rbxassetid://%d"))
end
local sets, i, bad, o = {}, START, 0, {}
while i <= #list and os.clock() - t0 < (FIX and 22 or 45) do
	local d = list[i]
	if missing(d) then
		bad += 1
		local k = table.concat({ d.ColorMap, d.NormalMap, d.RoughnessMap, d.MetalnessMap }, "|")
		sets[k] = sets[k] or {}
		table.insert(sets[k], d)
		o[#o + 1] = d:GetFullName() .. " " .. k
	end
	if i % 80 == 0 then task.wait() end
	i += 1
end
local fixed, started = 0, os.time()
if FIX then
	for _, g in sets do
		if os.clock() - t0 > 50 then break end
		local prop = g[1].RoughnessMap ~= "" and "RoughnessMap" or g[1].NormalMap ~= "" and "NormalMap" or "ColorMap"
		local v = g[1][prop]
		for _, d in g do d[prop] = "" end
		for _, d in g do d[prop] = v end
		task.wait(2.5)
		fixed += #g
	end
end
local fails = 0
for _, h in LS:GetLogHistory() do if h.timestamp >= started and h.message:find("Failed to upload TexturePack") then fails += 1 end end
return "all " .. #list .. " checked " .. START .. ".." .. (i - 1) .. " missing " .. bad .. " re-sent " .. fixed .. " failed " .. fails .. "\n" .. table.concat(o, "\n")
