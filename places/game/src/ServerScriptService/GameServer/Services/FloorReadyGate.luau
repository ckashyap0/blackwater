--!strict
-- (Dec 23, Ryan: no grey textures, ever) The lift ride goes on until every player's game has said that the floor's
-- models and textures are loaded (AssetWarmupController:_FloorReady), and never longer than LIMIT seconds counted from
-- the moment the floor is in place. A client's word can only make the doors open earlier, nothing else.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LIMIT = 20
local M = { LIMIT = LIMIT }
local weak = { __mode = "k" }
local said: { [Instance]: { [Player]: boolean } } = setmetatable({}, weak) :: any
local since: { [Instance]: number } = setmetatable({}, weak) :: any
local crew: { [Instance]: { Player } } = setmetatable({}, weak) :: any
local lastAt: { [Player]: number } = setmetatable({}, weak) :: any

local network = ReplicatedStorage:WaitForChild("Game"):WaitForChild("Network")
local remote = (network:FindFirstChild("FloorWarm") or Instance.new("RemoteEvent")) :: RemoteEvent
remote.Name = "FloorWarm"
remote.Parent = network
remote.OnServerEvent:Connect(function(player: Player, model: any)
	if os.clock() - (lastAt[player] or 0) < 0.5 then
		return
	end
	lastAt[player] = os.clock()
	if typeof(model) ~= "Instance" or not model:IsA("Model") or model:GetAttribute("EncounterId") == nil then
		return
	end
	local runtime = workspace:FindFirstChild("Runtime")
	if model.Parent ~= (runtime and runtime:FindFirstChild("DescentEnvironment")) then
		return
	end
	local set = said[model] or {}
	said[model] = set
	set[player] = true
end)

local function waitsFor(snapshot: any, p: any): boolean
	if typeof(p) ~= "Instance" or not p:IsA("Player") or p.Parent ~= Players then
		return false
	end
	local r = snapshot and snapshot.participants and snapshot.participants[tostring(p.UserId)]
	if not r or r.connectionState ~= "Connected" or r.lifeState ~= "Alive" then
		return false
	end
	local human = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	return human ~= nil and human.Health > 0
end

local function hasLists(name: string): boolean
	local config = (ReplicatedStorage :: any).Game.Shared.Config
	local module = config:FindFirstChild("FloorPackManifest")
	return module ~= nil and (require(module) :: any)[name] ~= nil
end

-- true once the doors may open. Called every frame from the moment the floor is in place.
function M.Clear(model: Instance, snapshot: any, players: any): boolean
	local start = since[model]
	if not start then
		start = os.clock()
		since[model] = start
		local list: { Player } = {}
		if hasLists(model.Name) then
			for _, p in players:GetPlayers() do
				if waitsFor(snapshot, p) then
					table.insert(list, p)
				end
			end
		end
		crew[model] = list -- (whoever joins later never holds the doors)
	end
	if os.clock() - start >= LIMIT then
		return true
	end
	local set = said[model]
	for _, p in crew[model] do
		if not (set and set[p]) and waitsFor(snapshot, p) then
			return false
		end
	end
	return true
end

return M
