--!nonstrict
-- SWIMMING (R103, Ryan: 'add a swimming animation'). Client only, this player's own body: the pose and where it is replicate by
-- themselves, so your crew sees you swim. Controllers.ClearwellController calls Step.
--   Water up to your chest lifts you off the floor and your arms and legs start to work (Roblox's own swim animations, out of the
--   character's own Animate script, so an avatar that comes with a swim of its own keeps it). It can only lift you Lift studs:
--   the water still goes over your head in the end.
--   EHFloat on the Humanoid = studs off the floor (CrouchPoseController adds it to the hip height)
--   EHSwimming on the player = the walk's camera bob makes way for a slow stroke (WalkEffect)
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local M = { Lift = 2, On = 4, Off = 3.4 }
local S = { k = 0, on = false }
local function track(char, hum, name)
	local a = char:FindFirstChild("Animate")
	local f = a and a:FindFirstChild(name)
	local anim = f and f:FindFirstChildWhichIsA("Animation")
	local an = hum:FindFirstChildOfClass("Animator")
	if not (anim and an) then
		return nil
	end
	local ok, t = pcall(an.LoadAnimation, an, anim)
	if not ok then
		return nil
	end
	t.Priority = Enum.AnimationPriority.Action
	t.Looped = true
	return t
end
local function drop()
	for _, n in { "swim", "idle" } do
		if S[n] then
			pcall(function()
				S[n]:Stop(0.25)
				S[n]:Destroy()
			end)
			S[n] = nil
		end
	end
end
-- level = the water's height where you are (world), or a very low number
function M.Step(dt, char, hum, root, level)
	if S.char ~= char then
		drop()
		S.char, S.k, S.on = char, 0, false
	end
	local lift = hum:GetAttribute("EHFloat") or 0
	local depth = level - (root.Position.Y - 3 - lift) -- over the floor you would be standing on
	local free = hum.Health > 0 and (player:GetAttribute("EHLifeState") or "Alive") == "Alive" and not root.Anchored
	S.on = free and depth > (S.on and M.Off or M.On)
	S.k += ((S.on and 1 or 0) - S.k) * (1 - math.exp(-dt * 3.2))
	if S.k < 0.01 and not S.on then
		S.k = 0
	end
	local want = S.k * (math.clamp(depth - M.Off, 0, M.Lift) + 0.1 * math.sin(os.clock() * 1.9))
	want = math.max(want, 0)
	if math.abs(want - lift) > 0.002 then
		hum:SetAttribute("EHFloat", want > 0.002 and want or nil)
	end
	if (player:GetAttribute("EHSwimming") == true) ~= S.on then
		player:SetAttribute("EHSwimming", S.on or nil)
	end
	if S.on and not S.swim and not S.idle then
		S.swim, S.idle = track(char, hum, "swim"), track(char, hum, "swimidle")
		for _, t in { S.swim, S.idle } do
			t:Play(0.35, 0.01, 1)
		end
	elseif not S.on and S.k < 0.3 then
		drop()
	end
	local v = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
	S.go = (S.go or 0) + (math.clamp(v / 4, 0, 1) - (S.go or 0)) * (1 - math.exp(-dt * 5))
	if S.swim then
		S.swim:AdjustWeight(math.max(S.k * S.go, 0.01), 0.1)
		S.swim:AdjustSpeed(math.clamp(0.55 + v / 14, 0.6, 1.5))
	end
	if S.idle then
		S.idle:AdjustWeight(math.max(S.k * (1 - S.go), 0.01), 0.1)
	end
end
-- EVERY swimmer on this screen lies forward into the stroke (the animations keep the body upright). Runs on PreSimulation, after
-- the Animator has written the joints. levelAt(position) = the water's height there
local lying = setmetatable({}, { __mode = "k" })
function M.Lie(dt, levelAt)
	for _, p in Players:GetPlayers() do
		local char = p.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hips = char and char:FindFirstChild("LowerTorso")
		local joint = hips and hips:FindFirstChild("Root")
		if root and joint then
			local e = lying[char]
			if not e then
				e = { k = 0 }
				lying[char] = e
			end
			local over = levelAt(root.Position) - (root.Position.Y - 3)
			local v = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z)
			-- (as deep as somebody who is being lifted: Off over the feet, whatever the lift has already done)
			local swims = over > M.Off - 0.2 and p:GetAttribute("EHLifeState") == "Alive" and not root.Anchored
			local want = swims and 0.2 + 0.8 * math.clamp(v.Magnitude / 5, 0, 1) or 0
			e.k += (want - e.k) * (1 - math.exp(-dt * 3.5))
			if e.k > 0.01 then
				local a = math.rad(58) * e.k
				pcall(function()
					joint.Transform = CFrame.Angles(-a, 0, 0) * joint.Transform
					local head = char:FindFirstChild("Head")
					local neck = head and head:FindFirstChild("Neck")
					if neck then
						neck.Transform = CFrame.Angles(a * 0.75, 0, 0) * neck.Transform
					end
				end)
			end
		end
	end
end
function M.Clear()
	drop()
	local hum = S.char and S.char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum:SetAttribute("EHFloat", nil)
	end
	player:SetAttribute("EHSwimming", nil)
	S.char, S.k, S.on = nil, 0, false
end
return M
