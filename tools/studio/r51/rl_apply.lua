local SS = game:GetService("ServerStorage")
local L = game:GetService("Lighting")
local HS = game:GetService("HttpService")
assert(not SS:FindFirstChild("_R51LightStash"), "stash exists: restore first")
local cfg = require(game.ReplicatedStorage.Game.Shared.Config.RuntimeLighting:Clone())
local function enc(v)
	local t = typeof(v)
	if t == "Color3" then return {"C3", v.R, v.G, v.B} end
	if t == "number" or t == "boolean" or t == "string" then return v end
	if t == "EnumItem" then return {"E", tostring(v.EnumType), v.Name} end
	return nil
end
local st = {L = {}, E = {}}
for k, v in cfg.Lighting do st.L[k] = enc(L[k]) end
for name, props in cfg.Effects do
	local e = L:FindFirstChild(name)
	if e then st.E[name] = {}; for k in props do st.E[name][k] = enc(e[k]) end end
end
local sv = Instance.new("StringValue"); sv.Name = "_R51LightStash"; sv.Value = HS:JSONEncode(st); sv.Parent = SS
for k, v in cfg.Lighting do pcall(function() L[k] = v end) end
for name, props in cfg.Effects do local e = L:FindFirstChild(name); if e then for k, v in props do pcall(function() e[k] = v end) end end end
return "applied " .. #sv.Value
