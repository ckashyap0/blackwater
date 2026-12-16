local SS = game:GetService("ServerStorage")
local L = game:GetService("Lighting")
local HS = game:GetService("HttpService")
local sv = SS:FindFirstChild("_R51LightStash")
if not sv then return "no stash" end
local st = HS:JSONDecode(sv.Value)
local function dec(v)
	if type(v) == "table" then
		if v[1] == "C3" then return Color3.new(v[2], v[3], v[4]) end
		if v[1] == "E" then return Enum[v[2]:gsub("^Enum%.", "")][v[3]] end
	end
	return v
end
local n = 0
for k, v in st.L do if pcall(function() L[k] = dec(v) end) then n += 1 end end
for name, props in st.E do local e = L:FindFirstChild(name); if e then for k, v in props do pcall(function() e[k] = dec(v) end) end end end
sv:Destroy()
return "restored " .. n
