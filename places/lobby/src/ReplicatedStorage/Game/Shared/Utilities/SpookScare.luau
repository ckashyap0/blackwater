--!strict
-- PEEKABOO: the Spook Token's scare (R93). Same file in the Lobby and Game places.
-- Two hands come round from behind you and shut over your eyes. Dark, one breath at your ear. The hands open and he is in
-- FRONT of you now, smiling. Then he screams. It is drawn on the player's own screen only (StarterGui.SpookToken.Stage), so
-- the camera, the body and everybody else's game are left alone. No flicker: one cut to dark, one cut back.
--   Stage: Black (behind him), View (ViewportFrame, he is in it), Fade (black over everything)
-- The model is ReplicatedStorage.Game.SpookMarty. Its Keys (Out, Cover, Front, Peek, Roar) hold every bone's pose as CFrame
-- attributes, baked in Studio, and Cam1 / Cam2 (behind you / in front of you), all from the model's own feet frame.
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")

type Beat = { close: number, dark: number, open: number, hold: number, roar: number, out: number }
-- seconds of each beat. Run = out on a floor: over sooner, nobody loses their run to a joke
local LONG: Beat = { close = 0.62, dark = 0.85, open = 0.38, hold = 0.62, roar = 0.85, out = 0.5 }
local RUN: Beat = { close = 0.4, dark = 0.35, open = 0.24, hold = 0.32, roar = 0.62, out = 0.35 }

local M = {}
local playing = false
local V = Vector3.new

local function smooth(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

-- Pro Sound Effects library takes, the same family his other scares use
local function sound(group: SoundGroup, id: string, volume: number, speed: number, from: number?)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.PlaybackSpeed = speed
	s.SoundGroup = group
	s.Parent = group
	s:Play()
	if from then
		s.TimePosition = from
	end
end

local ROAR = { "rbxassetid://9125474863", "rbxassetid://9125652949", "rbxassetid://9113985596", "rbxassetid://9119872797" }
local BREATH = "rbxassetid://9114228524"
local HANDS = "rbxassetid://9113080188"

local function template(): Model?
	local m = game:GetService("ReplicatedStorage").Game:FindFirstChild("SpookMarty")
	return if m and m:IsA("Model") then m else nil
end

-- he is loaded before anybody can spook you
function M.Preload()
	local m = template()
	if not m then
		return
	end
	local list: { Instance } = { m }
	for _, id in { ROAR[1], ROAR[2], ROAR[3], ROAR[4], BREATH, HANDS } do
		local s = Instance.new("Sound")
		s.SoundId = id
		table.insert(list, s)
	end
	pcall(ContentProvider.PreloadAsync, ContentProvider, list)
end

function M.Playing(): boolean
	return playing
end

-- stage = the authored StarterGui.SpookToken.Stage. Yields until it is over; false if it could not play
function M.Play(stage: any, short: boolean?): boolean
	local source = template()
	if playing or not source then
		return false
	end
	playing = true
	local T = if short then RUN else LONG
	local view, black, fade = stage.View :: ViewportFrame, stage.Black :: Frame, stage.Fade :: Frame
	local world = Instance.new("WorldModel")
	local him = source:Clone()
	local keys: any = him:FindFirstChild("Keys")
	local bones: { [string]: Bone } = {}
	for _, d in him:GetDescendants() do
		if d:IsA("Bone") then
			bones[d.Name] = d
		end
	end
	local fill = him:FindFirstChild("MouthFill") :: BasePart?
	local feet = him:GetPivot()
	local cam = Instance.new("Camera")
	cam.Parent = view
	view.CurrentCamera = cam
	him.Parent = world
	world.Parent = view
	local pose: { [string]: { [string]: any } } = {}
	for _, k in keys:GetChildren() do
		pose[k.Name] = k:GetAttributes()
	end
	local cam1, cam2 = feet * keys:GetAttribute("Cam1"), feet * keys:GetAttribute("Cam2")
	local function set(from: string, to: string, u: number)
		local a, b = pose[from], pose[to]
		for name, bone in bones do
			local p, q = a[name], b[name]
			if p and q then
				bone.Transform = p:Lerp(q, u)
			end
		end
		if fill then
			fill.CFrame = feet * a.Fill:Lerp(b.Fill, u)
			fill.Transparency = if (from == "Roar" or to == "Roar") and u > 0.2 then 0 else 1
		end
	end
	local group = Instance.new("SoundGroup")
	local limit = Instance.new("CompressorSoundEffect")
	limit.Threshold, limit.Ratio, limit.Attack, limit.Release, limit.GainMakeup = -12, 20, 0.002, 0.12, 0
	limit.Parent = group
	group.Volume = 0.8
	group.Parent = SoundService

	local tDark = T.close
	local tOpen = tDark + T.dark
	local tPeek = tOpen + T.open
	local tRoar = tPeek + T.hold
	local tCut = tRoar + T.roar
	local tEnd = tCut + 0.2 + T.out
	local did: { [string]: boolean } = {}
	local function once(name: string, f: () -> ())
		if not did[name] then
			did[name] = true
			f()
		end
	end
	black.BackgroundTransparency = 1
	fade.BackgroundTransparency = 1
	set("Out", "Cover", 0)
	stage.Visible = true
	local ok, err = pcall(function()
		local t0 = os.clock()
		while true do
			local t = os.clock() - t0
			if t >= tEnd or not view.Parent then
				break
			end
			if t < tOpen then
				-- his hands, from behind you, over the world you were just looking at
				once("hands", function()
					sound(group, HANDS, 0.5, 1.5)
				end)
				set("Out", "Cover", smooth(t / T.close))
				cam.CFrame = cam1
				cam.FieldOfView = 62
				view.Ambient = Color3.fromRGB(70, 60, 54)
				view.LightColor = Color3.fromRGB(150, 132, 112)
				view.LightDirection = V(0.2, -0.5, -1)
				black.BackgroundTransparency = 1 - smooth((t - T.close * 0.6) / (T.close * 0.4))
				fade.BackgroundTransparency = 1 - smooth((t - T.close * 0.85) / 0.22)
				if t > tDark + T.dark * 0.35 then
					once("breath", function()
						sound(group, BREATH, 1.1, 0.85)
					end)
				end
			elseif t < tCut then
				-- he is in front of you now
				local open = smooth((t - tOpen) / T.open)
				local go = smooth((t - tRoar) / 0.1)
				black.BackgroundTransparency = 0
				fade.BackgroundTransparency = smooth((t - tOpen) / 0.14)
				view.Ambient = Color3.fromRGB(34, 31, 30)
				view.LightColor = Color3.fromRGB(196, 176, 150)
				view.LightDirection = V(0.25, 0.75, 1)
				if t < tRoar then
					set("Front", "Peek", open)
				else
					once("roar", function()
						sound(group, ROAR[1], 1.5, 0.7, 0.44)
						sound(group, ROAR[2], 1.6, 0.74)
						sound(group, ROAR[3], 1.3, 0.6)
						sound(group, ROAR[4], 1.8, 0.4)
					end)
					set("Peek", "Roar", go)
				end
				-- he drifts closer while he smiles, then comes at you
				local late = math.clamp((t - tRoar) / T.roar, 0, 1)
				local near = 0.12 * smooth((t - tPeek) / T.hold) + (0.34 + 0.26 * late) * go
				local shake = 0.035 * go * (1 - 0.5 * late)
				cam.CFrame = cam2
					* CFrame.new(0, -0.13 * go, -near)
					* CFrame.Angles(math.noise(t * 11, 1) * shake, math.noise(t * 11, 7) * shake, math.noise(t * 9, 13) * shake)
				cam.FieldOfView = 52 + 14 * go
			else
				-- black, then your own eyes again
				set("Roar", "Roar", 0)
				view.Visible = false
				local u = smooth((t - tCut - 0.2) / T.out)
				black.BackgroundTransparency = 1
				fade.BackgroundTransparency = u
				group.Volume = 0.8 * (1 - math.clamp((t - tCut) / 0.45, 0, 1))
			end
			RunService.RenderStepped:Wait()
		end
	end)
	stage.Visible = false
	view.Visible = true
	world:Destroy()
	cam:Destroy()
	group:Destroy()
	playing = false
	if not ok then
		warn("[ElevatorHorror] Spook scare: " .. tostring(err))
	end
	return ok
end

return M
